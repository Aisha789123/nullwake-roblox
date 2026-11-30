local Party = {}

local MODES = {Solo = 1, Duo = 2, Squad = 4}
local MODE_ORDER = {"Solo", "Duo", "Squad"}
local groups = {}
local invitations = {}
local nextGroupId = 0

Party.modes = MODES
Party.modeOrder = MODE_ORDER

function Party.members(player)
 local group = groups[player]
 return group and group.members or {player}
end

function Party.leader(player)
 local group = groups[player]
 return group and group.leader or player
end

local function publish(group)
 for _, member in ipairs(group.members) do
  member:SetAttribute("NW_PartyId", group.id)
  member:SetAttribute("NW_PartyLeader", group.leader.UserId)
  member:SetAttribute("NW_PartySize", #group.members)
 end
end

local function clearFields(player)
 player:SetAttribute("NW_PartyId", nil)
 player:SetAttribute("NW_PartyLeader", nil)
 player:SetAttribute("NW_PartySize", nil)
end

local function clearInvite(player)
 invitations[player] = nil
 player:SetAttribute("NW_PartyInvite", nil)
end

local function available(player)
 return player:GetAttribute("NW_Status") == "Lobby"
end

local function availableGroup(player)
 for _, member in ipairs(Party.members(player)) do
  if not available(member) then return false end
 end
 return true
end

function Party.invite(player, target)
 if player == target or not target or not availableGroup(player) or not available(target) then
  return "Both operators must be in the lobby."
 end
 if Party.leader(player) ~= player then return "Only the party leader can invite." end
 if groups[target] then return "That operator is already in a party." end
 if #Party.members(player) >= MODES.Squad then return "Your party is full." end
 if invitations[target] then return "That operator already has an invitation." end

 local invitation = {sender = player, target = target}
 invitations[target] = invitation
 target:SetAttribute("NW_PartyInvite", player.UserId)
 task.delay(25, function()
  if invitations[target] == invitation then clearInvite(target) end
 end)
 return "Invitation sent to " .. target.DisplayName .. "."
end

function Party.accept(player)
 local invitation = invitations[player]
 if not invitation then return "The invitation expired." end
 clearInvite(player)
 local sender = invitation.sender
 if not sender.Parent or not availableGroup(sender) or not available(player)
  or Party.leader(sender) ~= sender or groups[player] then
  return "That party is no longer available."
 end
 local group = groups[sender]
 if group and #group.members >= MODES.Squad then return "That party is full." end
 if not group then
  nextGroupId += 1
  group = {id = nextGroupId, leader = sender, members = {sender}}
  groups[sender] = group
 end
 table.insert(group.members, player)
 groups[player] = group
 publish(group)
 sender:SetAttribute("NW_PartyNotice", player.DisplayName .. " joined the party.")
 return "Joined " .. sender.DisplayName .. "'s party."
end

function Party.decline(player)
 if not invitations[player] then return "There is no invitation to decline." end
 clearInvite(player)
 return "Invitation declined."
end

function Party.leave(player, disconnected)
 local group = groups[player]
 if not group then return "You are not in a party." end
 if not disconnected and not availableGroup(player) then return "Leave the queue or finish your run first." end
 groups[player] = nil
 clearFields(player)
 table.remove(group.members, table.find(group.members, player))
 if #group.members == 1 then
  local remaining = group.members[1]
  groups[remaining] = nil
  clearFields(remaining)
  remaining:SetAttribute("NW_PartyNotice", "Your party was dissolved.")
 elseif #group.members > 1 then
  if group.leader == player then group.leader = group.members[1] end
  publish(group)
 end
 return "Left the party."
end

function Party.remove(player)
 clearInvite(player)
 for recipient, invitation in pairs(invitations) do
  if invitation.sender == player then clearInvite(recipient) end
 end
 Party.leave(player, true)
end

local function findFit(entries, start, remaining, selection)
 if remaining == 0 then return true end
 for index = start, #entries do
  local entry = entries[index]
  local size = #entry.members
  if size <= remaining then
   table.insert(selection, index)
   if findFit(entries, index + 1, remaining - size, selection) then return true end
   table.remove(selection)
  end
 end
 return false
end

function Party.formTeams(queue, mode)
 local entries = {}
 for _, entry in pairs(queue) do
  if entry.mode == mode then table.insert(entries, entry) end
 end
 table.sort(entries, function(left, right) return left.sequence < right.sequence end)

 local teams = {}
 while #entries > 0 do
  local chosen = {}
  if not findFit(entries, 1, MODES[mode], chosen) then break end
  local team = {entries = {}, members = {}, sequence = entries[chosen[1]].sequence}
  for _, index in ipairs(chosen) do
   local entry = entries[index]
   table.insert(team.entries, entry)
   for _, member in ipairs(entry.members) do table.insert(team.members, member) end
  end
  for index = #chosen, 1, -1 do table.remove(entries, chosen[index]) end
  table.insert(teams, team)
 end
 return teams
end

return Party
