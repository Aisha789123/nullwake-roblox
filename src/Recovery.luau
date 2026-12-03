local Recovery = {}
Recovery.__index = Recovery

local REVIVE_WINDOW = 15

function Recovery.new()
 return setmetatable({downed = {}, bags = {}}, Recovery)
end

function Recovery:down(playerId, teamId, timestamp)
 if not teamId or self.downed[playerId] or self.bags[playerId] then return false end
 self.downed[playerId] = {teamId = teamId, deadline = timestamp + REVIVE_WINDOW}
 return self.downed[playerId].deadline
end

function Recovery:cancel(playerId)
 self.downed[playerId] = nil
end

function Recovery:revive(playerId, helperId, helperTeamId, timestamp)
 local entry = self.downed[playerId]
 if not entry or playerId == helperId or entry.teamId ~= helperTeamId or timestamp >= entry.deadline then
  return false
 end
 self.downed[playerId] = nil
 return true
end

function Recovery:eliminate(playerId, timestamp, cargo)
 local entry = self.downed[playerId]
 if not entry or timestamp < entry.deadline then return false end
 self.downed[playerId] = nil
 self.bags[playerId] = {teamId = entry.teamId, cargo = cargo}
 return true
end

function Recovery:claim(playerId, helperId, helperTeamId)
 local bag = self.bags[playerId]
 if not bag or playerId == helperId or bag.teamId ~= helperTeamId then return nil end
 -- Clear ownership before the caller applies the cargo to the surviving run.
 self.bags[playerId] = nil
 return bag.cargo
end

return Recovery
