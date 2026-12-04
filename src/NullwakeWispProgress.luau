local Config = require(game.ReplicatedStorage.NullwakeConfig)
local Progress = {}

local function count(value)
 if type(value) ~= "number" or value < 0 or value >= math.huge or value ~= value then return 0 end
 return math.floor(value)
end

function Progress.read(source)
 local data = {wisps = {}, stars = {}, daily = {day = 0, counts = {}, claimed = {}}, loginDay = 0, streak = 0}
 if type(source) ~= "table" then return data end
 if type(source.wisps) == "table" then
  for id, quantity in pairs(source.wisps) do
   if type(id) == "string" and count(quantity) > 0 then data.wisps[id] = count(quantity) end
  end
 end
 if type(source.stars) == "table" then
  for id, stars in pairs(source.stars) do
   if data.wisps[id] then data.stars[id] = math.min(3, count(stars)) end
  end
 end
 if type(source.equippedWisp) == "string" and data.wisps[source.equippedWisp] then
  data.equippedWisp = source.equippedWisp
 end
 local daily = type(source.daily) == "table" and source.daily or {}
 data.daily.day = count(daily.day)
 for key in pairs(Config.DailyGoals) do
  data.daily.counts[key] = count(type(daily.counts) == "table" and daily.counts[key] or nil)
  data.daily.claimed[key] = type(daily.claimed) == "table" and daily.claimed[key] == true
 end
 data.loginDay = count(source.loginDay)
 data.streak = count(source.streak)
 data.loginRewardToken = type(source.loginRewardToken) == "string" and source.loginRewardToken or nil
 return data
end

-- Apply within ProfileData.merge so a retried receipt cannot pay twice.
function Progress.apply(data, operation)
 local reward, rareCore = 0, false
 if operation.kind == "wispLogin" and operation.day > data.loginDay then
  data.streak = operation.day == data.loginDay + 1 and data.streak % Config.LoginCycle + 1 or 1
  data.loginDay = operation.day
  data.loginRewardToken = operation.dailyToken
  reward = data.streak * Config.LoginCreditsPerDay
  rareCore = data.streak == Config.LoginCycle
  if rareCore then
   -- The same server-selected key must be reused if this receipt is retried.
   local id = operation.rareCoreWisp
   if type(id) == "string" then data.wisps[id] = (data.wisps[id] or 0) + 1 end
  end
 elseif operation.kind == "wispEquip" then
  if data.wisps[operation.id] then data.equippedWisp = operation.id end
 elseif operation.kind == "wispFuse" then
  local id = operation.id
  local stars = data.stars[id] or 0
  if stars == operation.expected and stars < 3 and (data.wisps[id] or 0) >= 3 then
   data.wisps[id] -= 2
   data.stars[id] = stars + 1
  end
 elseif operation.kind == "wispBank" then
  for id, quantity in pairs(operation.wisps) do
   data.wisps[id] = (data.wisps[id] or 0) + count(quantity)
  end
  if operation.day and operation.day >= data.daily.day then
   if operation.day > data.daily.day then
    data.daily = {day = operation.day, counts = {}, claimed = {}}
   end
   for key, goal in pairs(Config.DailyGoals) do
    local progress = (data.daily.counts[key] or 0) + count(operation.progress[key])
    data.daily.counts[key] = math.min(goal.target, progress)
    if progress >= goal.target and not data.daily.claimed[key] then
     data.daily.claimed[key] = true
     reward += goal.credits
    end
   end
  end
 end
 return reward, rareCore
end

return Progress
