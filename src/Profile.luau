local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ProfileData = require(script.Parent.NullwakeProfileData)

local store = not RunService:IsStudio() and DataStoreService:GetDataStore("NullwakeProfiles_v1")
local Profile = {}
local sessions = {}

function Profile.load(player)
 if sessions[player] then return true end
 local stored
 if store then
  local success, result = ProfileData.retry(function()
   return store:GetAsync(tostring(player.UserId))
  end, task.wait, function()
   return player.Parent ~= nil
  end)
  if not success then
   if player.Parent then warn("Nullwake could not load profile", player.UserId) end
   return false
  end
  stored = result
 end
 if not player.Parent then return false end
 sessions[player] = {
  id = HttpService:GenerateGUID(false),
  sequence = 0,
  data = ProfileData.read(stored),
  pending = {},
  saving = false,
 }
 return true
end

function Profile.get(player)
 local session = sessions[player]
 return session and session.data
end

function Profile.change(player, operation)
 local session = sessions[player]
 if not session then return false end
 session.sequence += 1
 if operation.day then operation.dailyToken = session.id .. ":" .. session.sequence end
 local dailyBonus = ProfileData.apply(session.data, operation)
 if store then
  table.insert(session.pending, {sequence = session.sequence, operation = operation})
 end
 return true, dailyBonus, operation.dailyToken
end

function Profile.save(player)
 local session = sessions[player]
 if not store or not session then return true end
 while session.saving do task.wait() end
 local count = #session.pending
 if count == 0 then return true end
 session.saving = true
 local batch = table.move(session.pending, 1, count, 1, {})
 local timestamp = os.time()
 local success, stored = ProfileData.retry(function()
  return store:UpdateAsync(tostring(player.UserId), function(previous)
   return ProfileData.merge(previous, session.id, batch, timestamp)
  end)
 end, task.wait)
 if success then
  for _ = 1, count do table.remove(session.pending, 1) end
  -- Mutations may arrive while UpdateAsync is yielding. Keep them visible locally.
  session.data = ProfileData.read(stored)
  for _, entry in ipairs(session.pending) do ProfileData.apply(session.data, entry.operation) end
 else
  warn("Nullwake could not save profile", player.UserId)
 end
 session.saving = false
 return success
end

function Profile.close(player)
 Profile.save(player)
 sessions[player] = nil
end

return Profile
