local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Profiles=require(script.Parent.NullwakeProfile)
local Party = require(script.Parent.NullwakeParty)
local Combat = require(script.Parent.NullwakeCombat)
local Threats = require(script.Parent.NullwakeThreats)
local Config = require(ReplicatedStorage.NullwakeConfig)
local Wisps = require(ReplicatedStorage.NullwakeWisps)
local HttpService = game:GetService("HttpService")
local Recovery = require(script.Parent.NullwakeRecovery)
local Drone = require(script.Parent.NullwakeDrone)
local Artifacts = require(script.Parent.NullwakeArtifacts)
local world=workspace:WaitForChild("Nullwake")
local remote=Instance.new("RemoteEvent")
remote.Name="NullwakeAction"
remote.Parent=ReplicatedStorage
local feedback = Instance.new("RemoteEvent")
feedback.Name = "NullwakeFeedback"
feedback.Parent = ReplicatedStorage
local joinedExpedition = {}
local state=Instance.new("Folder")
state.Name="NullwakeState"
state.Parent=ReplicatedStorage
local random=Random.new()
local queue = {}
local queuedByPlayer = {}
local removeQueueEntry
local nextQueueSequence = 0
local nextTeamId = 0
local matchMode
local signalChallenges = {}
local SIGNAL_BONUS = 15
local MERIDIAN_SIGNAL_BONUS = 25
local PAIR_WINDOW = 40
local active={}
local recentBank = {}
local recovery = Recovery.new()
local downed = {}
local recoveryBags = {}
local lastAction={}
local glacier = world:WaitForChild("Glacier Relay")
local maps = {
 {
  name = "Meridian Array", loot = world.Salvage:GetChildren(), relays = world.Relays:GetChildren(),
  gates = world.Gates, repeaters = world["Signal Stations"], terrain = world.Meridian,
  spawn = Vector3.new(0, 5, 435), hazardCenter = Vector3.new(0, 0, 480),
  normalWidth = 50, wideWidth = 63, hazardDepth = 53, hazardDamage = 45,
  hazardName = "REACTOR PULSE", wideCondition = "WIDE REACTOR PULSES",
 },
 {
  name = "Glacier Relay", loot = glacier.Salvage:GetChildren(), relays = glacier.Relays:GetChildren(),
  gates = glacier.Gates, repeaters = glacier["Signal Stations"], terrain = glacier.Terrain,
  spawn = Vector3.new(450, 5, 415), hazardCenter = Vector3.new(450, 0, 480),
  normalWidth = 28, wideWidth = 39, hazardDepth = 68, hazardDamage = 38,
  hazardName = "CRYOGENIC SURGE", wideCondition = "WIDE CRYOGENIC SURGES",
 },
}
local gallery, vaultText, vaultLights, dropCaches = Artifacts.stage(world)
for _, cache in ipairs(dropCaches) do table.insert(maps[1].loot, cache) end
local exhibits = {}
local vaultOpen = false
local vaultReadyAt = 0
local vaultFailsafeAt = 0

local function clearExhibit(player)
 local stand = exhibits[player]
 if not stand then return end
 if stand.model then stand.model:Destroy() stand.model = nil end
 stand.player = nil
 stand.label.Text = ""
 exhibits[player] = nil
end

local function exhibit(player, artifactId, profile)
 for _, item in ipairs(Artifacts.catalog) do
  if item.id == artifactId and (profile.collection[artifactId] or 0) > 0 then
   local stand = exhibits[player]
   if not stand then
    for _, candidate in ipairs(gallery) do
     if not candidate.player then stand = candidate break end
    end
   end
   if not stand then return end
   if stand.model then stand.model:Destroy() end
   stand.player = player
   stand.model = Artifacts.sculpt(stand.label.Parent.Parent, item, stand.point, 1)
   stand.model:SetAttribute("OwnerUserId", player.UserId)
   stand.label.Text = player.DisplayName .. "  /  " .. item.name
   exhibits[player] = stand
   player:SetAttribute("NW_DisplayArtifact", artifactId)
   return
  end
 end
end

local mapCursor = 1
local activeMap
local drone
local warnedOperator
local loot, relays, stock, switches, doors
local phase="Lobby"
local deadline=0
local relayCount=0
local gatesOpen=false
local hazard=""
local conditionName = ""
local requiredGate = ""
local gateOpensAt = 0
local roundStartedAt = 0
local overload = false
local function greedAt(timestamp)
 local progress = math.clamp((timestamp - roundStartedAt) / Config.RoundDuration, 0, 1)
 return math.floor((1 + progress * Config.GreedMaximumBonus) * 100) / 100
end
local closingGate
local gateClosesAt = 0
local closingAnnounced = false
local weatherPhase = ""
local weatherAt = 0
local weatherEnds = 0
local weatherSlow = {}
local pulseWidth = 50
local RARE_TARGET = 2
local CONTRACT_BONUS = 20
local commonColor = Color3.fromRGB(67, 242, 226)
local rareColor = Color3.fromRGB(255, 163, 77)
local salvageCache = world:FindFirstChild("Survey Bunker")
if salvageCache then
 for _, item in ipairs(salvageCache:GetChildren()) do
  if item:GetAttribute("CacheSalvage") then table.insert(maps[1].loot, item) end
 end
end
local nextPulse=0
local pulseAt=0
for _, map in ipairs(maps) do
 map.pulsePanels = {}
 for _, part in ipairs(map.terrain:GetChildren()) do
  if part.Name == "Reactor signal" then table.insert(map.pulsePanels, part) end
 end
end
local function signal(activePulse)
 local map = activeMap
 if not map.hazardBorder then
  map.hazardBorder = {}
  for index = 1, 4 do
   local strip = Instance.new("Part")
   strip.Name = "Surge boundary"
   strip.Anchored = true
   strip.CanCollide = false
   strip.CanTouch = false
   strip.CanQuery = false
   strip.Material = Enum.Material.Neon
   strip.Color = Color3.fromRGB(255, 76, 83)
   strip.Transparency = 1
   strip.Parent = map.terrain
   map.hazardBorder[index] = strip
  end
 end
 local center = map.hazardCenter + Vector3.new(0, .24, 0)
 for index, strip in ipairs(map.hazardBorder) do
  local direction = index % 2 == 0 and 1 or -1
  if index <= 2 then
   strip.Size = Vector3.new(2 * pulseWidth, .14, .8)
   strip.Position = center + Vector3.new(0, 0, direction * map.hazardDepth)
  else
   strip.Size = Vector3.new(.8, .14, 2 * map.hazardDepth)
   strip.Position = center + Vector3.new(direction * pulseWidth, 0, 0)
  end
  strip.Transparency = activePulse and .24 or 1
 end
 for _,part in ipairs(activeMap.pulsePanels) do
  part.Color=activePulse and Color3.fromRGB(255,76,83) or Color3.fromRGB(255,182,82)
 end
end
local function now() return workspace:GetServerTimeNow() end
local function attr(player,key,value) player:SetAttribute("NW_"..key,value) end
local function publish()
 state:SetAttribute("Phase",phase)
 state:SetAttribute("Ends",deadline)
 state:SetAttribute("Relays",relayCount)
 state:SetAttribute("Gates",gatesOpen)
 state:SetAttribute("VaultOpen", vaultOpen)
 state:SetAttribute("SignalReward", activeMap == maps[1] and MERIDIAN_SIGNAL_BONUS or SIGNAL_BONUS)
 local compassAvailable = false
 local relicsRemaining = 0
 if vaultOpen and stock then
  for item, prompt in pairs(stock) do
   if item.Name == "Artifact" and prompt.Enabled then
    relicsRemaining += 1
    if item:GetAttribute("ArtifactId") == "fluxCompass" then compassAvailable = true end
   end
  end
 end
 state:SetAttribute("CompassAvailable", compassAvailable)
 state:SetAttribute("RelicsRemaining", relicsRemaining)
 state:SetAttribute("VaultAt", vaultReadyAt)
 state:SetAttribute("VaultFailsafeAt", vaultFailsafeAt)
 state:SetAttribute("Hazard",hazard)
 state:SetAttribute("Condition",conditionName)
 state:SetAttribute("ContractGate",requiredGate)
 state:SetAttribute("GateOpensAt",gateOpensAt)
 state:SetAttribute("ClosingGate", closingAnnounced and closingGate or nil)
 state:SetAttribute("GateClosesAt", closingAnnounced and gateClosesAt or nil)
 state:SetAttribute("MatchMode", matchMode)
 state:SetAttribute("Weather", weatherPhase)
 state:SetAttribute("WeatherAt", weatherPhase == "Warning" and weatherAt or nil)
 state:SetAttribute("WeatherEnds", weatherPhase == "Active" and weatherEnds or nil)
 state:SetAttribute("MapName", (activeMap or maps[mapCursor]).name)
 state:SetAttribute("RelayTarget", #(activeMap or maps[mapCursor]).relays)
 local counts = {Solo = 0, Duo = 0, Squad = 0}
 for _, entry in pairs(queue) do counts[entry.mode] += #entry.members end
 for mode, count in pairs(counts) do state:SetAttribute("Queued" .. mode, count) end
 local ready = {}
 if phase == "Countdown" and matchMode then
  for _, team in ipairs(Party.formTeams(queue, matchMode)) do
   for _, member in ipairs(team.members) do ready[member] = true end
  end
 end
 for member in pairs(queuedByPlayer) do
  attr(member, "QueueCountdown", ready[member] == true)
 end
end
local function utcDay()
 return math.floor(os.time() / 86400)
end

local function sendProfile(player)
 local data=Profiles.get(player)
 if not data then return end
 for _,key in ipairs({"xp","credits","extracts","artifacts","best"}) do attr(player,key,data[key]) end
 attr(player,"Trail",data.owned.ion==true)
 for _, artifactId in ipairs({"phaseLens", "signalArchive", "fluxCompass"}) do
  attr(player, artifactId, data.collection[artifactId] or 0)
 end
 attr(player, "contracts", data.contracts)
 attr(player, "WispCollection", HttpService:JSONEncode(data.wispProgress.wisps))
 attr(player, "EquippedWisp", data.wispProgress.equippedWisp)
 local equipped = data.wispProgress.equippedWisp
 attr(player, "BlasterSkin", data.blasterSkin)
 for _, skin in ipairs(Config.BlasterSkins) do
  attr(player, "Skin_" .. skin.id, data.owned["skin:" .. skin.id] == true)
 end
 attr(player, "WispStars", HttpService:JSONEncode(data.wispProgress.stars))
 attr(player, "EquippedWispStars", equipped and data.wispProgress.stars[equipped] or 0)
 local best, score
 for key, quantity in pairs(data.wispProgress.wisps) do
  local info, shiny = Wisps.describe(key)
  if info and quantity > 0 then
   local priority = info.rarity * 10 + (shiny and 5 or 0) + (data.wispProgress.stars[key] or 0)
   if not score or priority > score or (priority == score and key < best) then best, score = key, priority end
  end
 end
 attr(player, "HallWisp", best)
 attr(player, "HallWispStars", best and data.wispProgress.stars[best] or 0)
 local progress = data.wispProgress
 attr(player, "WispLoginStreak", progress.streak)
 attr(player, "WispDaily", HttpService:JSONEncode(progress.daily.day == utcDay() and progress.daily.counts or {}))
end
local function trail(player)
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not root then return end
 local old=root:FindFirstChild("IonTrail")
 local ribbon = player:GetAttribute("NW_RibbonEquipped") == true
 local enabled = ribbon or player:GetAttribute("NW_Equipped") == true
 local color = ribbon and ColorSequence.new(Color3.fromRGB(191, 224, 255), Color3.fromRGB(165, 121, 255))
  or ColorSequence.new(Color3.fromRGB(67, 242, 226))
 if old then
  old.Enabled = enabled
  old.Color = color
  return
 end
 if not enabled then return end
 local top=Instance.new("Attachment",root)
 top.Position=Vector3.new(0,.7,.6)
 local bottom=Instance.new("Attachment",root)
 bottom.Position=Vector3.new(0,-1,.6)
 local effect=Instance.new("Trail")
 effect.Name="IonTrail"
 effect.Attachment0=top
 effect.Attachment1=bottom
 effect.Lifetime=.22
 effect.Color = color
 effect.Transparency=NumberSequence.new(.25,1)
 effect.Parent=root
end
local function position(player,destination)
 local character=player.Character
 if character then character:PivotTo(CFrame.new(destination)) end
end
local function clearSnowSlow(player)
 local effect = weatherSlow[player]
 if not effect then return end
 weatherSlow[player] = nil
 if effect.humanoid.Parent then effect.humanoid.WalkSpeed = effect.speed end
end

local function clearDowned(player)
 local entry = downed[player]
 if not entry then return end
 downed[player] = nil
 entry.prompt:Destroy()
 if entry.root.Parent then entry.root.Anchored = entry.wasAnchored end
 player:SetAttribute("NW_DownedUntil", nil)
 recovery:cancel(player.UserId)
end

local function finish(player,reason,gateName)
 local run=active[player]
 if not run then return end
 clearDowned(player)
 clearSnowSlow(player)
 attr(player, "SnowSheltered", nil)
 active[player]=nil
 local contractCompleted = Config.LegacyAmberContractsEnabled and reason == "Extracted" and gateName == requiredGate and run.rare >= RARE_TARGET
 local score = reason == "Extracted" and run.score or 0
 local greedBonus = Config.GreedBonus(score, greedAt(now()))
 score += greedBonus
 attr(player, "GreedBonus", greedBonus)
 if contractCompleted then score += CONTRACT_BONUS end
 local signalChallenge = signalChallenges[run.teamId]
 local signalCompleted = reason == "Extracted" and signalChallenge and signalChallenge.completed
 local signalBonus = signalCompleted and (activeMap == maps[1] and MERIDIAN_SIGNAL_BONUS or SIGNAL_BONUS) or 0
 score += signalBonus
 local credited, dailyBonus, receipt = true, 0, nil
 if reason == "Extracted" then
  local rareWisps = 0
  for key, quantity in pairs(run.wisps) do
   local species = Wisps.describe(key)
   if species and species.rarity >= 3 then rareWisps += quantity end
  end
  credited, dailyBonus, receipt = Profiles.change(player, {
   kind = "bank", score = score, artifacts = run.artifacts, collection = run.collection,
   wisps = run.wisps, wispGoals = {extracts = 1, rareWisps = rareWisps},
   contract = contractCompleted, day = utcDay(),
  })
  recentBank[player] = receipt
 end
 attr(player, "CarriedWisps", 0)
 attr(player, "DashReadyAt", nil)
 if reason == "Extracted" and credited and next(run.wisps) then
  feedback:FireClient(player, "WispHatch", run.wisps)
  for key in pairs(run.wisps) do
   local species, shiny = Wisps.describe(key)
   if species and (species.rarity >= 5 or shiny) then
    feedback:FireAllClients("WispFound", player.DisplayName, key, player.UserId)
   end
  end
 end
 attr(player, "DailyBonus", dailyBonus or 0)
 attr(player, "ScanUntil", nil)
 attr(player, "RepeaterChoice", nil)
 attr(player, "SurveyUntil", nil)
 attr(player, "ScanReadyAt", nil)
 sendProfile(player)
 attr(player,"Status","Lobby")
 attr(player, "TeamId", nil)
 attr(player,"Cargo",0)
 local banked = credited and reason == "Extracted"
 attr(player, "ResultMap", activeMap.name)
 attr(player, "ResultMode", matchMode)
 attr(player, "ResultCargo", run.score)
 attr(player, "ResultArtifactCount", run.artifacts)
 local wispNames, wispCount = {}, 0
 for key, quantity in pairs(run.wisps) do
  local info, shiny = Wisps.describe(key)
  if info then
   wispCount += quantity
   table.insert(wispNames, (shiny and "Shiny " or "") .. info.name .. (quantity > 1 and (" ×" .. quantity) or ""))
  end
 end
 table.sort(wispNames)
 local extra = #wispNames > 3 and (" +" .. (#wispNames - 3) .. " more") or ""
 attr(player, "ResultWispCount", wispCount)
 attr(player, "ResultWispNames", banked and (table.concat(wispNames, " · ", 1, math.min(3, #wispNames)) .. extra) or nil)
 attr(player, "ResultRelays", run.relays or 0)
 attr(player, "ResultRevives", run.revives or 0)
 for _, artifactId in ipairs({"phaseLens", "signalArchive", "fluxCompass"}) do
  attr(player, "Result_" .. artifactId, run.collection[artifactId] or 0)
 end
 attr(player,"Banked",credited and score or 0)
 attr(player,"ContractBonus",credited and contractCompleted and CONTRACT_BONUS or 0)
 attr(player, "SignalBonus", credited and signalBonus or 0)
 attr(player, "SignalProgress", nil)
 attr(player, "SignalRequired", nil)
 attr(player, "SignalExpires", nil)
 attr(player,"Rare",0)
 attr(player, "DroneNotice", nil)
 attr(player, "Result", banked and "Extracted" or (credited and reason or "Profile unavailable"))
 if banked then
  task.spawn(function()
   if Profiles.save(player) and player.Parent and recentBank[player] == receipt then
    local saved = Profiles.get(player)
    if saved and dailyBonus > 0 and saved.dailyToken ~= receipt then attr(player, "DailyBonus", 0) end
    sendProfile(player)
   end
  end)
 end
 if reason == "Extracted" and credited then feedback:FireClient(player, "Extracted", run.score) end
 if reason~="Signal lost" then position(player,Vector3.new(0,5,23)) end
end
local function loadProfile(player)
 attr(player, "Status", "Loading")
 local loaded = Profiles.load(player)
 if not player.Parent then return end
 if loaded then
  local data = Profiles.get(player)
  local today = utcDay()
  if today > data.wispProgress.loginDay then
   local key = Wisps.roll(random, 3)
   local upcoming = today == data.wispProgress.loginDay + 1 and data.wispProgress.streak % Config.LoginCycle + 1 or 1
   local changed, _, token = Profiles.change(player, {kind = "wispLogin", day = today, rareCoreWisp = key})
   task.spawn(function()
    if not changed or not Profiles.save(player) or not player.Parent then return end
    local saved = Profiles.get(player)
    if upcoming == Config.LoginCycle and saved and saved.wispProgress.loginRewardToken == token then
     attr(player, "LoginWispHatch", key)
    end
    sendProfile(player)
   end)
  end
  sendProfile(player)
 end
 attr(player, "Status", loaded and "Lobby" or "Profile unavailable")
end

local function setupPlayer(player)
 attr(player, "Mode", "Solo")
 local function characterAdded(character)
  local humanoid=character:WaitForChild("Humanoid")
  humanoid.Died:Connect(function()
   local queuedEntry = queuedByPlayer[player]
   if queuedEntry then
    removeQueueEntry(queuedEntry)
    publish()
   end
   if player:GetAttribute("NW_Status") == "Training" then
    attr(player, "Status", "Lobby")
    attr(player, "TrainingStep", nil)
   else
    finish(player, "Signal lost")
   end
  end)
  character:WaitForChild("HumanoidRootPart")
  trail(player)
 end
 player.CharacterAdded:Connect(characterAdded)
 if player.Character then task.spawn(characterAdded,player.Character) end
 loadProfile(player)
end
Players.PlayerAdded:Connect(setupPlayer)
for _,player in ipairs(Players:GetPlayers()) do task.spawn(setupPlayer,player) end
function removeQueueEntry(entry)
 queue[entry.leader] = nil
 for _, member in ipairs(entry.members) do
  queuedByPlayer[member] = nil
  if member.Parent then
   attr(member, "Status", "Lobby")
   attr(member, "QueuedMode", nil)
   attr(member, "QueueCountdown", nil)
  end
 end
end

Players.PlayerRemoving:Connect(function(player)
 clearExhibit(player)
 local entry = queuedByPlayer[player]
 if entry then removeQueueEntry(entry) end
 Party.remove(player)
 clearDowned(player)
 clearSnowSlow(player)
 active[player]=nil
 publish()
 lastAction[player]=nil
 recentBank[player] = nil
 joinedExpedition[player] = nil
 Profiles.close(player)
end)
game:BindToClose(function()
 local pending=0
 for _,player in ipairs(Players:GetPlayers()) do
  pending+=1
  task.spawn(function() Profiles.close(player) pending-=1 end)
 end
 while pending>0 do task.wait() end
end)
local function nearby(player,position)
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 return root and humanoid and humanoid.Health>0 and (root.Position-position).Magnitude<=13
end
local function prompt(part,action,hold,callback,anchor,map)
 local p=Instance.new("ProximityPrompt")
 p.ActionText=action
 p.ObjectText=part.Name
 p.HoldDuration=hold
 p.MaxActivationDistance=11
 p.RequiresLineOfSight=false
 p.Parent=anchor or part
 p.Triggered:Connect(function(player)
  if (not map or activeMap == map) and p.Enabled and active[player] and not downed[player] and nearby(player,anchor and anchor.WorldPosition or part.Position) then callback(player,p) end
 end)
 return p
end
local function spawnRecoveryBag(player, run, position)
 if run.score == 0 then return end
 local ownerId = player.UserId
 local map = activeMap
 local bag = Instance.new("Part")
 bag.Name = "Dropped cargo"
 bag.Anchored = true
 bag.CanCollide = false
 bag.Size = Vector3.new(2.4, 1.65, 1.4)
 bag.Color = Color3.fromRGB(182, 125, 251)
 bag.Material = Enum.Material.Neon
 bag.Position = Vector3.new(position.X, math.max(.85, position.Y - 2), position.Z)
 bag.Parent = map.terrain
 recoveryBags[bag] = true
 prompt(bag, "Recover cargo", 1.25, function(helper, interaction)
  local survivor = active[helper]
  local cargo = recovery:claim(ownerId, helper.UserId, survivor.teamId)
  if not cargo then return end
  interaction.Enabled = false
  recoveryBags[bag] = nil
  survivor.score += cargo.score
  survivor.rare += cargo.rare
  survivor.artifacts += cargo.artifacts
  for artifactId, count in pairs(cargo.collection) do
   survivor.collection[artifactId] = (survivor.collection[artifactId] or 0) + count
  end
  attr(helper, "Cargo", survivor.score)
  attr(helper, "Rare", survivor.rare)
  feedback:FireClient(helper, "Cargo", cargo.score, bag.Position)
  bag:Destroy()
 end, nil, map)
end

local function findRescuer(player, run)
 for helper, candidate in pairs(active) do
  local humanoid = helper.Character and helper.Character:FindFirstChildOfClass("Humanoid")
  if helper ~= player and candidate.teamId == run.teamId and not downed[helper] and humanoid and humanoid.Health > 0 then
   return true
  end
 end
 return false
end

local function tryDown(player, humanoid)
 local run = active[player]
 local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if matchMode == "Solo" or not root or not run or not findRescuer(player, run) then return false end
 local expires = recovery:down(player.UserId, run.teamId, now())
 if not expires then return false end

 local revive = Instance.new("ProximityPrompt")
 revive.Name = "RevivePrompt"
 revive.ObjectText = player.DisplayName
 revive.ActionText = "Revive"
 revive.HoldDuration = 2
 revive.MaxActivationDistance = 11
 revive.RequiresLineOfSight = false
 local entry = {root = root, wasAnchored = root.Anchored, prompt = revive}
 downed[player] = entry
 humanoid.Health = 1
 root.Anchored = true
 attr(player, "DownedUntil", expires)
 revive.Parent = root

 revive.Triggered:Connect(function(helper)
  local survivor = active[helper]
  if not survivor or downed[helper] or downed[player] ~= entry or not nearby(helper, root.Position) then return end
  if not recovery:revive(player.UserId, helper.UserId, survivor.teamId, now()) then return end
  clearDowned(player)
  humanoid.Health = math.max(1, humanoid.MaxHealth * .4)
  survivor.revives = (survivor.revives or 0) + 1
 end)

 task.delay(math.max(0, expires - now()) + .04, function()
  if downed[player] ~= entry or active[player] ~= run then return end
  if not recovery:eliminate(player.UserId, now(), run) then return end
  local dropPosition = root.Position
  clearDowned(player)
  spawnRecoveryBag(player, run, dropPosition)
  finish(player, "Signal lost")
  humanoid.Health = 0
 end)
 return true
end

local function applyHazardDamage(player, humanoid, damage)
 if downed[player] then return end
 local character = player.Character
 if character and character:FindFirstChildOfClass("ForceField") then return end
 feedback:FireClient(player, "Pulse")
 if humanoid.Health <= damage and tryDown(player, humanoid) then return end
 humanoid:TakeDamage(damage)
end

local threats, threatFolder, nextReinforcement
local spareDroneBeams = {}
local roundSupply
local function droneLine(from, to, warning)
 local distance = (to - from).Magnitude
 if distance < .05 or not threatFolder then return end
 local owner = threatFolder
 local beam = table.remove(spareDroneBeams) or Instance.new("Part")
 beam.Name = warning and "Drone warning" or "Drone laser"
 beam.Anchored, beam.CanCollide, beam.CanQuery, beam.CanTouch = true, false, false, false
 beam.Material = Enum.Material.Neon
 beam.Color = warning and Color3.fromRGB(255, 68, 96) or Color3.fromRGB(255, 217, 180)
 local width = warning and .11 or .35
 beam.Size = Vector3.new(width, width, distance)
 beam.CFrame = CFrame.lookAt((from + to) / 2, to)
 beam.Transparency = 0
 beam.Parent = owner
 task.delay(warning and Config.DroneWarningTime or .14, function()
  if threatFolder ~= owner then return end
  beam.Name = "Idle drone beam"
  beam.Transparency = 1
  table.insert(spareDroneBeams, beam)
 end)
end

local function droneDrop(shooter, origin, cargo, minimumRarity, fromSupply)
 if shooter then
  feedback:FireClient(shooter, "DroneDown")
  local run = active[shooter]
  local timestamp = now()
  if run then
   run.combo = timestamp < (run.comboUntil or 0) and math.min((run.combo or 1) + 1, Config.ComboLimit) or 1
   run.comboUntil = timestamp + Config.ComboWindow
   if run.combo > 1 then
    cargo += (run.combo - 1) * Config.ComboCargo
    feedback:FireClient(shooter, "DroneCombo", run.combo)
   end
  end
  Profiles.change(shooter, {kind = "wispBank", day = utcDay(), wisps = {}, progress = {drones = 1}})
  sendProfile(shooter)
 end
 local pickup = Instance.new("Part")
 pickup.Name = fromSupply and "Supply cargo" or (minimumRarity and "Wisp Core" or "Drone salvage")
 pickup.Anchored, pickup.CanCollide, pickup.CanTouch = true, false, false
 pickup.Material = Enum.Material.Neon
 pickup.Color = minimumRarity and Color3.fromRGB(209, 146, 255) or (cargo == Config.DroneAmberCargo and rareColor or commonColor)
 pickup.Size = Vector3.new(2, 1.4, 2)
 pickup.Position = Vector3.new(origin.X, 2, origin.Z)
 pickup:SetAttribute("CoreRarity", minimumRarity)
 pickup.Parent = threatFolder
 local action = prompt(pickup, minimumRarity and "Recover Wisp Core" or "Recover cargo", .35, function(player, interaction)
  interaction.Enabled = false
  local run = active[player]
  run.score += cargo
  attr(player, "Cargo", run.score)
  if cargo > 0 then feedback:FireClient(player, "Cargo", cargo, pickup.Position) end
  if minimumRarity then
   local key = Wisps.roll(random, minimumRarity)
   run.wisps[key] = (run.wisps[key] or 0) + 1
   attr(player, "CarriedWisps", (player:GetAttribute("NW_CarriedWisps") or 0) + 1)
   feedback:FireClient(player, "WispCore")
  end
  pickup.Parent = nil
 end, nil, activeMap)
 action.ObjectText = minimumRarity and "Extract to keep it" or ("+" .. cargo .. " cargo")
 if fromSupply then pickup:SetAttribute("SupplyDrop", true) end
end

local function installRoundSupply()
 local north = activeMap.gates:FindFirstChild("NORTH GATE")
 if not north then return end
 local direction = random:NextInteger(0, 1) == 1 and 1 or -1
 local crate = Instance.new("Part")
 crate.Name = "Supply Cache"
 crate.Anchored, crate.CanCollide, crate.CanTouch = true, false, false
 crate.Size = Vector3.new(3, 3, 3)
 crate.Material = Enum.Material.Neon
 crate.Color = Color3.fromRGB(100, 216, 203)
 crate.Position = Vector3.new(north.Position.X + direction * 11, 2, north.Position.Z + 21)
 crate.Parent = threatFolder
 roundSupply = crate
 local board = Instance.new("BillboardGui")
 board.Size = UDim2.fromOffset(168, 30)
 board.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
 board.AlwaysOnTop = true
 board.MaxDistance = 60
 board.Parent = crate
 local text = Instance.new("TextLabel")
 text.Size = UDim2.fromScale(1, 1)
 text.BackgroundColor3 = Color3.fromRGB(19, 34, 52)
 text.TextColor3 = crate.Color
 text.Font = Enum.Font.GothamBold
 text.TextSize = 13
 text.Text = "SHOOT FOR CARGO"
 text.Parent = board
end

local function hitRoundSupply(player, part)
 if not roundSupply or part ~= roundSupply then return false end
 roundSupply = nil
 local position = part.Position
 part.Parent = nil
 droneDrop(nil, position, Config.SupplyCargo, nil, true)
 feedback:FireClient(player, "SupplyBreak", Config.SupplyCargo, position)
 return true
end

local function spawnThreat(index, role, offset, overrideHome)
 local warden = role == "Warden"
 local elite, swarmer = role == "Elite", role == "Swarmer"
 local center = activeMap.hazardCenter
 local radius = warden and 12 or 39 + (index % 2) * 11
 local angle = (index % 5) * math.pi * .24
 local home = center + Vector3.new(math.cos(angle) * radius, warden and 8 or 6, math.sin(angle) * radius)
 local part = Instance.new("Part")
 part.Name = warden and "Vault Warden" or (role .. " Drone")
 part.Shape = warden and Enum.PartType.Block or Enum.PartType.Ball
 part.Size = warden and Vector3.new(5, 3, 5) or (swarmer and Vector3.new(1.7, 1.3, 1.7) or Vector3.new(3, 2, 3))
 part.Anchored, part.CanCollide, part.CanTouch = true, false, false
 part.Material = Enum.Material.Neon
 part.Color = warden and Color3.fromRGB(255, 114, 81) or Color3.fromRGB(255, 72, 136)
 if overrideHome then home = overrideHome end
 if offset then home += offset end
 part:SetAttribute("ExitGuard", overrideHome ~= nil)
 if elite then
  part.Color = Color3.fromRGB(255, 215, 91)
  local crown = Instance.new("BillboardGui")
  crown.Name = "EliteCrown"
  crown.Size = UDim2.fromOffset(62, 33)
  crown.StudsOffsetWorldSpace = Vector3.new(0, 3.2, 0)
  crown.AlwaysOnTop = true
  crown.Parent = part
  local icon = Instance.new("TextLabel")
  icon.Size = UDim2.fromScale(1, 1)
  icon.BackgroundTransparency = 1
  icon.Text = "♛"
  icon.TextColor3 = part.Color
  icon.TextScaled = true
  icon.Parent = crown
 end
 part.Position = home
 part:SetAttribute("PatrolHome", home)
 part:SetAttribute("PatrolPhase", angle)
 part.Parent = threatFolder
 threats:add(part, role)
end

local function startThreats(timestamp)
 threatFolder = Instance.new("Folder")
 threatFolder.Name = "Expedition Drones"
 threatFolder.Parent = world
 threats = Threats.new(random, droneLine, droneDrop)
 installRoundSupply()
 for index = 1, Config.DroneInitialCount do spawnThreat(index, index == Config.DroneInitialCount and "Warden" or "Scout") end
 spawnThreat(Config.DroneInitialCount + 1, "Elite")
 nextReinforcement = timestamp + Config.DroneReinforcementInterval
end

local function updateThreats(timestamp)
 if not threats then return end
 if not overload and timestamp - roundStartedAt >= Config.OverloadAt then
  overload = true
  state:SetAttribute("Overload", true)
  nextReinforcement = timestamp
  local gate = activeMap.gates:FindFirstChild(requiredGate)
  if gate and threats.count < Config.DroneCap then
   local approach = requiredGate == "NORTH GATE" and Config.OverloadGuardApproach or -Config.OverloadGuardApproach
   local home = gate.Position + Vector3.new(0, 5, approach)
   spawnThreat(threats.count + 1, "Scout", nil, home)
  end
  for player in pairs(active) do feedback:FireClient(player, "Overload") end
 end
 local greed = greedAt(timestamp)
 if state:GetAttribute("Greed") ~= greed then state:SetAttribute("Greed", greed) end
 if timestamp >= nextReinforcement then
  local available = Config.DroneCap - (overload and 0 or 1) - threats.count
  if available >= Config.SwarmerGroup then
   local groupIndex = threats.count + 1
   for slot = 1, Config.SwarmerGroup do
    spawnThreat(groupIndex, "Swarmer", Vector3.new((slot - 2) * 4, 0, (slot - 2) * 3))
   end
  elseif available > 0 then
   spawnThreat(threats.count + 1, "Scout")
  end
  nextReinforcement += overload and Config.OverloadReinforcementInterval or Config.DroneReinforcementInterval
 end
 for part, droneEntry in pairs(threats.drones) do
  if not droneEntry.target then
   local angle = timestamp * (droneEntry.role == "Swarmer" and 2.8 or .9) + part:GetAttribute("PatrolPhase")
   part.Position = part:GetAttribute("PatrolHome") + Vector3.new(math.cos(angle) * 4, math.sin(angle * 2), math.sin(angle) * 4)
  end
 end
 threats:update(timestamp, active, function(player)
  local character = player.Character
  local humanoid = character and character:FindFirstChildOfClass("Humanoid")
  return humanoid and humanoid.Health > 0 and not downed[player]
 end, function(player, damage)
  applyHazardDamage(player, player.Character:FindFirstChildOfClass("Humanoid"), damage)
 end, function(player, warningStarted)
  local run = active[player]
  if not run or not run.nextDashAt or run.nextDashAt - Config.DashCooldown < warningStarted then return end
  if run.lastEvadeDash == run.nextDashAt then return end
  run.lastEvadeDash = run.nextDashAt
  feedback:FireClient(player, "DroneEvade")
 end)
end

local function updateDrone(timestamp)
 if not drone then return end
 local candidates = {}
 for player, run in pairs(active) do
  local character = player.Character
  local root = character and character:FindFirstChild("HumanoidRootPart")
  local humanoid = character and character:FindFirstChildOfClass("Humanoid")
  if run.artifacts > 0 and not downed[player] and root and humanoid and humanoid.Health > 0 then
   table.insert(candidates, {player = player, root = root, humanoid = humanoid})
  end
 end
 drone:step(timestamp, candidates, function(player, humanoid) applyHazardDamage(player, humanoid, 12) end)
 if drone.mode ~= "Offline" and not drone.interaction.Enabled then drone.interaction.Enabled = true end
 local target = drone.target
 if warnedOperator ~= target then
  if warnedOperator and warnedOperator.Parent then attr(warnedOperator, "DroneNotice", nil) end
  warnedOperator = target
 end
 if target then
  local notice = drone.mode == "Warning" and "DRONE SCAN LOCK  /  BREAK LINE OF SIGHT" or "DRONE PURSUIT  /  USE THE EMP PANEL"
  if target:GetAttribute("NW_DroneNotice") ~= notice then attr(target, "DroneNotice", notice) end
 end
end

local function installSalvage(map)
 map.stock = {}
 for _, part in ipairs(map.loot) do
 local artifact = part.Name == "Artifact"
 local p=prompt(part,"Recover",artifact and 1.5 or .35,function(player,interaction)
  if artifact and not vaultOpen then return end
  interaction.Enabled=false
  part.Transparency=1
  local run=active[player]
  local tier = part:GetAttribute("SalvageTier")
  local value = part:GetAttribute("SalvageValue") or 8
  run.score += value
  if artifact then
   run.artifacts += 1
   local artifactId = part:GetAttribute("ArtifactId")
   if artifactId then run.collection[artifactId] = (run.collection[artifactId] or 0) + 1 end
  end
  if tier == "Rare" then
   run.rare += 1
   attr(player, "Rare", run.rare)
  end
  attr(player,"Cargo",run.score)
  feedback:FireClient(player, artifact and "Relic" or "Cargo", value, part.Position, artifact and part:GetAttribute("ArtifactName"))
  if artifact then
   if activeMap == maps[1] and part:GetAttribute("ArtifactId") == "fluxCompass" then
    vaultText.Text = "COMPASS CLAIMED   /   CHECK REMAINING RELICS"
   end
   publish()
  end
  end, nil, map)
  p.Enabled = false
  map.stock[part] = p
 end
end

local function publishSignal(teamId, challenge)
 for player, run in pairs(active) do
  if run.teamId == teamId then
   attr(player, "SignalProgress", challenge.count)
   attr(player, "SignalRequired", challenge.required)
   attr(player, "SignalExpires", challenge.expiration)
   attr(player, "RepeaterChoice", challenge.choice)
   attr(player, "SurveyUntil", challenge.surveyUntil)
  end
 end
end

local function installRepeaters(map)
 for _, station in ipairs(map.repeaters:GetChildren()) do
 local interaction = prompt(station.Console, "Calibrate", 1.2, function(player)
  local teamId = active[player].teamId
  local challenge = signalChallenges[teamId]
  if challenge.completed or challenge.choice == "Survey" then return end
  local timestamp = now()
  if challenge.expiration and timestamp >= challenge.expiration then
   challenge.operators = {}
   challenge.stations = {}
   challenge.count = 0
   challenge.expiration = nil
  end
  if challenge.operators[player] or challenge.stations[station] then return end
  if map == maps[1] then challenge.choice = "Credits" end
  challenge.operators[player] = true
  challenge.stations[station] = true
  challenge.count += 1
  challenge.completed = challenge.count == challenge.required
  if challenge.completed then
   challenge.expiration = nil
  else
   challenge.expiration = challenge.expiration or timestamp + PAIR_WINDOW
  end
  publishSignal(teamId, challenge)
  end, nil, map)
  interaction.ObjectText = map == maps[1] and "+25 credits if extracted" or station.Name
  if map == maps[1] then
   interaction.Name = "CreditChoice"
   interaction.ActionText = "Choose credits"
   local survey = prompt(station.Console, "Reveal bunker route", 1.2, function(player)
    local teamId = active[player].teamId
    local challenge = signalChallenges[teamId]
    if challenge.choice then return end
    challenge.choice = "Survey"
    challenge.surveyUntil = now() + 40
    publishSignal(teamId, challenge)
   end, nil, map)
   survey.Name = "SurveyChoice"
   survey.ObjectText = "Survey Bunker · 40s scan"
   survey.KeyboardKeyCode = Enum.KeyCode.F
   survey.GamepadKeyCode = Enum.KeyCode.ButtonX
  end
 end
end

local function openVault()
 if vaultOpen then return end
 vaultOpen = true
 for item,itemPrompt in pairs(stock) do
  if item.Name == "Artifact" then
   item.Transparency = .99
   itemPrompt.Enabled = true
  end
 end
 if activeMap == maps[1] then
  vaultText.Text = "VAULT OPEN   /   FLUX COMPASS +90"
  for _, light in ipairs(vaultLights) do light.Color = Color3.fromRGB(91, 233, 255) end
 end
 publish()
 droneDrop(nil, activeMap.hazardCenter + Vector3.new(0, 0, -6), 0, 3)
 for player in pairs(active) do feedback:FireClient(player, "VaultOpened") end
end

local function synchronizeRelay(player, part, interaction, map)
 if not interaction.Enabled then return end
 interaction.Enabled = false
 local run = active[player]
 run.relays = (run.relays or 0) + 1
 part.Color = Color3.fromRGB(67, 242, 226)
 part:SetAttribute("Synchronized", true)
 relayCount += 1
 for operator in pairs(active) do feedback:FireClient(operator, "Synchronized", relayCount) end
 if relayCount == #relays and (map ~= maps[1] or now() >= vaultReadyAt) then openVault() end
 publish()
end

local function hitRelay(player, part)
 local interaction = switches and switches[part]
 if not interaction or not interaction.Enabled then return false end
 local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not root or (root.Position - part.Position).Magnitude > Config.RelayShotRange then return false end
 local charges = (part:GetAttribute("ShotCharges") or 0) + 1
 part:SetAttribute("ShotCharges", charges)
 if charges == Config.RelayShots then synchronizeRelay(player, part, interaction, activeMap) end
 return true
end

local function installRelays(map)
 map.switches = {}
 map.relayHomes = {}
 for _, part in ipairs(map.relays) do
  map.relayHomes[part] = part.CFrame
  local p = prompt(part, "Synchronize", 1.5, function(player, interaction)
   synchronizeRelay(player, part, interaction, map)
  end, nil, map)
  p.Enabled = false
  if map == maps[2] then
   p.KeyboardKeyCode = Enum.KeyCode.F
   p.GamepadKeyCode = Enum.KeyCode.ButtonX
  end
  map.switches[part] = p
 end
end

local function installGateApproach(gate)
 local outward = gate.Name == "NORTH GATE" and 1 or -1
 local lights = {}
 for index = 1, 4 do
  local stripe = Instance.new("Part")
  stripe.Name = "Extraction approach light"
  stripe.Size = Vector3.new(9 - index, .12, .65)
  stripe.Position = Vector3.new(gate.Position.X, .23, gate.Position.Z + outward * (8 + 4 * index))
  stripe.Anchored = true
  stripe.CanCollide = false
  stripe.CanTouch = false
  stripe.CanQuery = false
  stripe.Material = Enum.Material.Neon
  stripe.Parent = gate
  lights[index] = stripe
 end
 local board = Instance.new("BillboardGui")
 board.Name = "Extraction status"
 board.Size = UDim2.fromOffset(137, 26)
 board.StudsOffsetWorldSpace = Vector3.new(0, 6, 0)
 board.MaxDistance = 70
 board.Parent = gate
 local label = Instance.new("TextLabel")
 label.Size = UDim2.fromScale(1, 1)
 label.BackgroundColor3 = Color3.fromRGB(19, 30, 48)
 label.Font = Enum.Font.GothamBold
 label.TextSize = 12
 label.Parent = board
 local function refresh()
  local open = gate:GetAttribute("ExtractionOpen")
  local closed = gate:GetAttribute("ExtractionClosed")
  local color = open and Color3.fromRGB(67, 242, 226)
   or (closed and Color3.fromRGB(255, 105, 117) or Color3.fromRGB(255, 185, 102))
  label.Text = open and "EXTRACTION OPEN" or (closed and "GATE SEALED" or "GATE STANDBY")
  label.TextColor3 = color
  for _, stripe in ipairs(lights) do stripe.Color = color end
 end
 gate:GetAttributeChangedSignal("ExtractionOpen"):Connect(refresh)
 gate:GetAttributeChangedSignal("ExtractionClosed"):Connect(refresh)
 refresh()
end

local function installGates(map)
 map.doors = {}
 for _, part in ipairs(map.gates:GetChildren()) do
 if part.Name=="NORTH GATE" or part.Name=="SOUTH GATE" then
  installGateApproach(part)
  local anchor=Instance.new("Attachment")
  anchor.Name="ExtractionControl"
  anchor.Position=Vector3.new(0,4,part.Name=="NORTH GATE" and 6 or -6)
  anchor.Parent=part
  local interaction=prompt(part,"Extract",2.5,function(player)
   local timestamp = now()
   if gatesOpen and timestamp < deadline and (part.Name ~= closingGate or timestamp < gateClosesAt) then
    finish(player, "Extracted", part.Name)
   end
   end, anchor, map)
   interaction.Enabled = false
   map.doors[part.Name] = interaction
  end
 end
end

for _, map in ipairs(maps) do
 installSalvage(map)
 if Config.LegacyRepeaterEnabled then installRepeaters(map) end
 installRelays(map)
 installGates(map)
end

local function setNotice(player, notice)
 attr(player, "PartyNotice", notice)
end

local function joinQueue(player)
 if queuedByPlayer[player] then return end
 local status = player:GetAttribute("NW_Status")
 if not Profiles.get(player) then return "Your profile is not ready. Try again from the lobby." end
 if status ~= "Lobby" then return "Return to the lobby before joining the queue." end
 if Party.leader(player) ~= player then return "Only the party leader can queue the group." end
 local entry
 local mode = player:GetAttribute("NW_Mode") or "Solo"
 local members = Party.members(player)
 if #members > Party.modes[mode] then
  return "Select a mode that fits your party."
 end
 for _, member in ipairs(members) do
  local humanoid = member.Character and member.Character:FindFirstChildOfClass("Humanoid")
  if member:GetAttribute("NW_Status") ~= "Lobby" or not Profiles.get(member) or not humanoid or humanoid.Health <= 0 then
   return #members == 1 and "Wait for your character to respawn." or "Every party member must be ready in the lobby."
  end
 end

 nextQueueSequence += 1
 entry = {leader = player, members = table.clone(members), mode = mode, sequence = nextQueueSequence}
 queue[player] = entry
 for _, member in ipairs(entry.members) do
  queuedByPlayer[member] = entry
  attr(member, "Status", "Queued")
  attr(member, "QueuedMode", mode)
  attr(member, "Result", nil)
  setNotice(member, nil)
 end
 publish()
end

local function leaveQueue(player)
 local entry = queuedByPlayer[player]
 if not entry then return end
 removeQueueEntry(entry)
 publish()
end

local function pickMode()
 local chosenMode, oldest
 for _, mode in ipairs(Party.modeOrder) do
  local teams = Party.formTeams(queue, mode)
  if teams[1] and (not oldest or teams[1].sequence < oldest) then
   chosenMode = mode
   oldest = teams[1].sequence
  end
 end
 return chosenMode
end
local stagingPortal=world.Staging:FindFirstChild("NULLWAKE")
local stagingAnchor=Instance.new("Attachment",stagingPortal)
stagingAnchor.Position=Vector3.new(0,4,6)
local launch=Instance.new("ProximityPrompt")
launch.ActionText="Toggle queue"
launch.ObjectText="Expedition portal"
launch.RequiresLineOfSight=false
launch.Parent=stagingAnchor
launch.Triggered:Connect(function(player)
 if not launch.Enabled or not nearby(player, stagingAnchor.WorldPosition) then return end
 if queuedByPlayer[player] then
  leaveQueue(player)
 else
  local reason = joinQueue(player)
  if reason then setNotice(player, reason) end
 end
end)
local trainingCombat = setmetatable({}, {__mode = "k"})
local function returnFromTraining(player, completed)
 trainingCombat[player] = nil
 attr(player, "TrainingTargetHit", nil)
 attr(player, "DashReadyAt", nil)
 attr(player, "Status", "Lobby")
 attr(player, "TrainingStep", nil)
 if completed then attr(player, "Result", "Training complete") end
 position(player, Vector3.new(0, 5, 23))
end

local function trainingPrompt(part, actionText, duration, callback)
 local interaction = Instance.new("ProximityPrompt")
 interaction.ActionText = actionText
 interaction.ObjectText = part.Name
 interaction.HoldDuration = duration
 interaction.MaxActivationDistance = 10
 interaction.RequiresLineOfSight = false
 interaction.Parent = part
 interaction.Triggered:Connect(function(player)
  if player:GetAttribute("NW_Status") == "Training" and nearby(player, part.Position) then
   callback(player)
  end
 end)
end

local training = world:WaitForChild("Training")
local practiceTarget = Instance.new("Part")
practiceTarget.Name = "Practice Blaster Target"
practiceTarget.Shape = Enum.PartType.Ball
practiceTarget.Size = Vector3.one * 3
practiceTarget.Position = Vector3.new(8, 4, -93)
practiceTarget.Anchored, practiceTarget.CanCollide, practiceTarget.CanTouch = true, false, false
practiceTarget.Material = Enum.Material.Neon
practiceTarget.Color = Color3.fromRGB(255, 171, 106)
practiceTarget.Parent = training
local targetSign = Instance.new("BillboardGui")
targetSign.Size = UDim2.fromOffset(144, 28)
targetSign.StudsOffsetWorldSpace = Vector3.new(0, 2.8, 0)
targetSign.MaxDistance = 35
targetSign.Parent = practiceTarget
local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.fromScale(1, 1)
targetLabel.BackgroundColor3 = Color3.fromRGB(19, 34, 52)
targetLabel.TextColor3 = practiceTarget.Color
targetLabel.TextSize = 14
targetLabel.Font = Enum.Font.GothamBold
targetLabel.Text = "SHOOT TARGET"
targetLabel.Parent = targetSign
trainingPrompt(training["Practice sample"], "Recover", .35, function(player)
 if player:GetAttribute("NW_TrainingStep") == 1 then attr(player, "TrainingStep", 2) end
end)
trainingPrompt(training["Practice extraction"], "Extract", 2.5, function(player)
 if player:GetAttribute("NW_TrainingStep") == 2 then returnFromTraining(player, true) end
end)

remote.OnServerEvent:Connect(function(player,action,target)
 if action == "FireBlaster" or action == "Dash" then
  local practice = trainingCombat[player]
  if practice and player:GetAttribute("NW_Status") == "Training" then
   if action == "Dash" then
    if Combat.dash(player, practice, now()) then attr(player, "DashReadyAt", practice.nextDashAt) end
   else
    local from, impact, hit = Combat.fire(player, practice, target, now(), function(_, part)
     if part ~= practiceTarget then return false end
     attr(player, "TrainingTargetHit", true)
     return true
    end)
    if from then feedback:FireClient(player, "Blaster", from, impact, player, hit) end
   end
   return
  end
  local run = active[player]
  if not run or downed[player] then return end
  if action == "Dash" then
   if Combat.dash(player, run, now()) then attr(player, "DashReadyAt", run.nextDashAt) end
  else
   local origin, impact, hit = Combat.fire(player, run, target, now(), function(shooter, part, damage)
    return hitRoundSupply(shooter, part) or hitRelay(shooter, part) or (threats and threats:hit(shooter, part, damage))
   end)
   if origin then feedback:FireAllClients("Blaster", origin, impact, player, hit) end
  end
  return
 end
 if action == "Queue" or action == "LeaveQueue" then
  local reason
  if action == "Queue" then reason = joinQueue(player) else leaveQueue(player) end
  if type(target) == "number" then remote:FireClient(player, "QueueReply", target, reason) end
  return
 end
 if action == "SelectMode" then
  if type(target) == "string" and Party.modes[target] and Profiles.get(player)
   and player:GetAttribute("NW_Status") == "Lobby" then
   attr(player, "Mode", target)
   setNotice(player, nil)
  end
  return
 end
 local t=now()
 if typeof(action)~="string" or t-(lastAction[player] or 0)<.25 then return end
 lastAction[player]=t
 if action == "RetryProfile" and player:GetAttribute("NW_Status") == "Profile unavailable" then
  loadProfile(player)
  return
 end
 local profile=Profiles.get(player)
 if not profile then return end
 if action == "Invite" and type(target) == "number" and target == target and math.abs(target) < 2^53 and target % 1 == 0 then
  setNotice(player, Party.invite(player, Players:GetPlayerByUserId(target)))
 elseif action == "AcceptParty" then
  setNotice(player, Party.accept(player))
 elseif action == "DeclineParty" then
  setNotice(player, Party.decline(player))
 elseif action == "LeaveParty" then
  setNotice(player, Party.leave(player, false))
 elseif action == "Training" then
  local status = player:GetAttribute("NW_Status")
  if status == "Training" then
   returnFromTraining(player, false)
  elseif status == "Lobby" then
   attr(player, "Result", nil)
   trainingCombat[player] = {}
   attr(player, "TrainingTargetHit", nil)
   attr(player, "TrainingStep", 1)
   attr(player, "Status", "Training")
   position(player, Vector3.new(0, 5, -81))
  end
 elseif action=="Dismiss" then
  attr(player,"Result",nil)
 elseif action == "SelectSkin" and player:GetAttribute("NW_Status") == "Lobby" then
  for _, skin in ipairs(Config.BlasterSkins) do
   if skin.id == target then
    local requirement
    if skin.cost and not profile.owned["skin:" .. skin.id] and profile.credits < skin.cost then
     requirement = "Need " .. (skin.cost - profile.credits) .. " more credits."
    elseif skin.level and 1 + math.floor(profile.xp / 100) < skin.level then
     requirement = "Unlocks at level " .. skin.level .. "."
    elseif skin.index then
     for _, info in ipairs(Wisps.species) do
      if not profile.wispProgress.wisps[info.id] and not profile.wispProgress.wisps[info.id .. ":shiny"] then
       requirement = "Discover all " .. #Wisps.species .. " Wisp species."
       break
      end
     end
    end
    if requirement then
     feedback:FireClient(player, "SkinNotice", requirement)
    else
     if profile.blasterSkin ~= skin.id then
      Profiles.change(player, {kind = "skinSelect", id = skin.id, cost = skin.cost})
      sendProfile(player)
     end
     feedback:FireClient(player, "SkinNotice", skin.name .. " equipped.")
    end
    break
   end
  end
 elseif action == "FuseWisp" and player:GetAttribute("NW_Status") == "Lobby"
  and type(target) == "table" and type(target.id) == "string" and type(target.stars) == "number"
  and Wisps.describe(target.id) and (profile.wispProgress.wisps[target.id] or 0) >= 3 then
  Profiles.change(player, {kind = "wispFuse", id = target.id, expected = target.stars})
  sendProfile(player)
 elseif action == "EquipWisp" and player:GetAttribute("NW_Status") == "Lobby"
  and type(target) == "string" and profile.wispProgress.wisps[target] and Wisps.describe(target) then
  Profiles.change(player, {kind = "wispEquip", id = target})
  sendProfile(player)
 elseif action == "DisplayArtifact" and player:GetAttribute("NW_Status") == "Lobby" and type(target) == "string" then
  exhibit(player, target, profile)
 elseif action == "Scan" and active[player] and not downed[player] then
  local timestamp = now()
  if timestamp >= (player:GetAttribute("NW_ScanReadyAt") or 0) then
   attr(player, "ScanUntil", timestamp + 7)
   attr(player, "ScanReadyAt", timestamp + 25)
  end
 elseif action == "Ribbon" and not active[player] and profile.xp >= 200 then
  attr(player, "RibbonEquipped", not player:GetAttribute("NW_RibbonEquipped"))
  attr(player, "Equipped", false)
  trail(player)
 elseif action=="Ion" and not active[player] then
  if not profile.owned.ion and profile.credits>=30 then
   Profiles.change(player,{kind="buy",item="ion",cost=30})
   sendProfile(player)
   task.spawn(Profiles.save,player)
  end
  if profile.owned.ion then
   attr(player,"Equipped",not player:GetAttribute("NW_Equipped"))
   attr(player, "RibbonEquipped", false)
   trail(player)
  end
 end
end)
local function begin(teams)
 activeMap = maps[mapCursor]
 mapCursor = mapCursor % #maps + 1
 loot, relays = activeMap.loot, activeMap.relays
 stock, switches, doors = activeMap.stock, activeMap.switches, activeMap.doors
 phase="Expedition"
 local startedAt = now()
 roundStartedAt, overload = startedAt, false
 state:SetAttribute("Greed", 1)
 state:SetAttribute("Overload", false)
 startThreats(startedAt)
 local meridian = activeMap == maps[1]
 deadline = startedAt + Config.RoundDuration
 vaultOpen = false
 vaultReadyAt = Config.LegacyVaultTimingEnabled and meridian and startedAt + 72 or 0
 vaultFailsafeAt = Config.LegacyVaultTimingEnabled and meridian and startedAt + 96 or 0
 if meridian then
  vaultText.Text = "REACTOR VAULT   /   FLUX COMPASS +90"
  for _, light in ipairs(vaultLights) do light.Color = Color3.fromRGB(255, 197, 89) end
 end
 local unstable = random:NextInteger(1, 2) == 1
 conditionName = unstable and activeMap.wideCondition or "EARLY EXTRACTION"
 pulseWidth = unstable and activeMap.wideWidth or activeMap.normalWidth
 gateOpensAt = startedAt + Config.GateWarmup
 weatherAt = startedAt + random:NextInteger(72, 98)
 weatherEnds = weatherAt + (activeMap.name == "Glacier Relay" and 24 or 18)
 weatherPhase = ""
 requiredGate = random:NextInteger(1, 2) == 1 and "NORTH GATE" or "SOUTH GATE"
 closingGate = requiredGate == "NORTH GATE" and "SOUTH GATE" or "NORTH GATE"
 gateClosesAt = deadline - 30
 closingAnnounced = false
 for _, prompt in pairs(doors) do
  local gate = prompt.Parent.Parent
  gate:SetAttribute("ExtractionOpen", false)
  gate:SetAttribute("ExtractionClosed", false)
 end
 nextPulse = startedAt + random:NextInteger(28, 40)
 relayCount=0
 gatesOpen=false
 hazard=""
 local crystals = {}
 for _, item in ipairs(loot) do
  if item.Name == "Crystal" and not item:GetAttribute("CacheSalvage") and not item:GetAttribute("DropCache") then table.insert(crystals, item) end
 end
 for index = #crystals, 2, -1 do
  local swapIndex = random:NextInteger(1, index)
  crystals[index], crystals[swapIndex] = crystals[swapIndex], crystals[index]
 end
 local rareCrystals = {}
 for index = 1, math.min(6, #crystals) do rareCrystals[crystals[index]] = true end
 local artifacts = {}
 for _, item in ipairs(loot) do
  if item.Name == "Artifact" then table.insert(artifacts, item) end
 end
 table.sort(artifacts, function(left, right) return left.Position.X < right.Position.X end)
 local definitions = {
  phaseLens = 35, signalArchive = 40, fluxCompass = 45,
 }
 for index, item in ipairs(artifacts) do
  local definition = Artifacts.catalog[index]
  if definition then
   item:SetAttribute("ArtifactId", definition.id)
   local value = meridian and definition.value or definitions[definition.id]
   item:SetAttribute("ArtifactName", definition.name)
   item:SetAttribute("SalvageValue", value)
   stock[item].ObjectText = string.format("%s · +%d", definition.name, value)
   if not item:FindFirstChild(definition.name) then
    local model = Artifacts.sculpt(item, definition, CFrame.new(item.Position), 1.15)
    for _, piece in model:GetChildren() do piece:SetAttribute("OpenTransparency", piece.Transparency) end
    local function refresh()
     for _, piece in model:GetChildren() do
      piece.Transparency = item.Transparency >= 1 and 1 or piece:GetAttribute("OpenTransparency")
     end
    end
    item:GetPropertyChangedSignal("Transparency"):Connect(refresh)
    refresh()
   end
  end
 end
 for _, item in ipairs(loot) do
  local itemPrompt = stock[item]
  local available = false
  if item.Name ~= "Artifact" then
   local isRare = rareCrystals[item] or item:GetAttribute("CacheSalvage") == true
   available = item:GetAttribute("DropCache") or isRare or random:NextNumber() < .84
   item.Color = isRare and rareColor or commonColor
   item:SetAttribute("SalvageTier", isRare and "Rare" or "Common")
   item:SetAttribute("SalvageValue", isRare and 18 or 8)
   itemPrompt.ObjectText = isRare and "Amber crystal · +18" or "Cyan crystal · +8"
  end
  item.Transparency = available and 0 or 1
  itemPrompt.Enabled = available
 end
 for item,p in pairs(switches) do
  if activeMap.name == "Glacier Relay" then
   -- All three offsets lie in the same open aisle between the sample benches.
   local offsets = {-4, 0, 4}
   item.CFrame = activeMap.relayHomes[item] + Vector3.new(offsets[random:NextInteger(1, #offsets)], 0, 0)
  end
  item.Color=Color3.fromRGB(255,182,82)
  item:SetAttribute("Synchronized", false)
  item:SetAttribute("ShotCharges", 0)
  p.Enabled=true
 end
 if activeMap.name == "Meridian Array" then
  drone = Drone.new(activeMap)
  drone.interaction = prompt(drone.panel, "Disrupt drone", 1.35, function(_, interaction)
   if drone:disable(now()) then interaction.Enabled = false end
  end, nil, activeMap)
 end
 local spawnIndex = 0
 for _, team in ipairs(teams) do
  nextTeamId += 1
  signalChallenges[nextTeamId] = {required = math.min(2, #team.members), count = 0, operators = {}, stations = {}}
  for _, entry in ipairs(team.entries) do removeQueueEntry(entry) end
  for _, player in ipairs(team.members) do
   local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
   if humanoid and humanoid.Health > 0 then
    active[player] = {score = 0, artifacts = 0, rare = 0, collection = {}, wisps = {}, teamId = nextTeamId}
    attr(player, "CarriedWisps", 0)
    attr(player, "Rare", 0)
    attr(player, "TeamId", nextTeamId)
    attr(player, "SignalProgress", 0)
    attr(player, "SignalRequired", signalChallenges[nextTeamId].required)
    attr(player, "SignalExpires", nil)
    attr(player, "RepeaterChoice", nil)
    attr(player, "SurveyUntil", nil)
    local profile = Profiles.get(player)
    attr(player, "FirstExpedition", not joinedExpedition[player] and profile.extracts == 0)
    joinedExpedition[player] = true
    attr(player, "Status", "Expedition")
    attr(player, "Cargo", 0)
    for _, key in ipairs({"Banked", "GreedBonus", "ContractBonus", "SignalBonus", "ResultCargo", "ResultArtifactCount", "ResultWispCount", "ResultRelays",
     "Result_phaseLens", "Result_signalArchive", "Result_fluxCompass", "ResultRevives", "DailyBonus"}) do
     attr(player, key, 0)
    end
    attr(player, "ResultWispNames", nil)
    attr(player, "ResultMap", nil)
    attr(player, "ResultMode", nil)
    position(player, activeMap.spawn + Vector3.new((spawnIndex % 8 - 3.5) * 5, 0, math.floor(spawnIndex / 8) * 5))
    spawnIndex += 1
   end
  end
 end
 publish()
end
local function updateWeather(timestamp)
 if weatherPhase == "" and timestamp >= weatherAt - 6 then
  weatherPhase = "Warning"
  publish()
 end
 if weatherPhase == "Warning" and timestamp >= weatherAt then
  weatherPhase = "Active"
  publish()
 end
 if weatherPhase == "Active" and timestamp >= weatherEnds then
  for player in pairs(weatherSlow) do clearSnowSlow(player) end
  for player in pairs(active) do attr(player, "SnowSheltered", nil) end
  weatherPhase = "Cleared"
  publish()
 end
 if weatherPhase ~= "Active" or activeMap.name ~= "Glacier Relay" then return end

 local cover = activeMap.coverRay
 if not cover then
  cover = RaycastParams.new()
  cover.FilterType = Enum.RaycastFilterType.Include
  cover.FilterDescendantsInstances = {activeMap.terrain}
  activeMap.coverRay = cover
 end
 for player in pairs(active) do
  local character = player.Character
  local root = character and character:FindFirstChild("HumanoidRootPart")
  local humanoid = character and character:FindFirstChildOfClass("Humanoid")
  local sheltered = root and workspace:Raycast(root.Position, Vector3.new(0, 24, 0), cover)
  local underCover = sheltered ~= nil
  if player:GetAttribute("NW_SnowSheltered") ~= underCover then attr(player, "SnowSheltered", underCover) end
  if root and humanoid and humanoid.Health > 0 and not sheltered and not downed[player] then
   if not weatherSlow[player] then
    weatherSlow[player] = {humanoid = humanoid, speed = humanoid.WalkSpeed}
    humanoid.WalkSpeed *= .75
   end
  else
   clearSnowSlow(player)
  end
 end
end

local function endRound()
 overload = false
 state:SetAttribute("Overload", false)
 state:SetAttribute("Greed", 1)
 if threatFolder then threatFolder.Parent = nil end
 threatFolder, threats, roundSupply = nil, nil, nil
 table.clear(spareDroneBeams)
 for player in pairs(active) do finish(player,"Window expired") end
 table.clear(signalChallenges)
 if drone then drone:destroy() drone = nil end
 warnedOperator = nil
 for bag in pairs(recoveryBags) do bag:Destroy() end
 table.clear(recoveryBags)
 recovery = Recovery.new()
 for p in pairs(stock) do stock[p].Enabled=false end
 for _,p in pairs(switches) do p.Enabled=false end
 for _, prompt in pairs(doors) do
  prompt.Enabled = false
  prompt.Parent.Parent:SetAttribute("ExtractionOpen", false)
  prompt.Parent.Parent:SetAttribute("ExtractionClosed", false)
 end
 phase="Lobby"
 vaultOpen = false
 vaultReadyAt = 0
 vaultFailsafeAt = 0
 weatherPhase = ""
 weatherAt = 0
 weatherEnds = 0
 matchMode = nil
 gatesOpen=false
 deadline=0
 gateOpensAt = 0
 conditionName = ""
 requiredGate = ""
 closingGate = nil
 gateClosesAt = 0
 closingAnnounced = false
 hazard=""
 pulseAt=0
 signal(false)
 activeMap = nil
 publish()
end
publish()
while task.wait(.25) do
 local t=now()
 if phase == "Lobby" and next(queue) then
  matchMode = pickMode()
  if matchMode then
   phase = "Countdown"
   deadline = t + (maps[mapCursor] == maps[1] and 6 or 12)
   publish()
  end
 elseif phase == "Countdown" then
  local teams = Party.formTeams(queue, matchMode)
  if #teams == 0 then
   phase = "Lobby"
   matchMode = nil
   deadline = 0
   publish()
  elseif t >= deadline then
   begin(teams)
  end
 elseif phase=="Expedition" then
  for teamId, challenge in pairs(signalChallenges) do
   if not challenge.completed and challenge.expiration and t >= challenge.expiration then
    challenge.operators = {}
    challenge.stations = {}
    challenge.count = 0
    challenge.expiration = nil
    publishSignal(teamId, challenge)
   end
  end
  if t>=deadline or not next(active) then
   endRound()
  else
   updateWeather(t)
   updateThreats(t)
   if Config.LegacyVaultTimingEnabled and activeMap == maps[1] and not vaultOpen
    and ((relayCount == #relays and t >= vaultReadyAt) or t >= vaultFailsafeAt) then
    openVault()
   end
   updateDrone(t)
   if not gatesOpen and t >= gateOpensAt then
    gatesOpen=true
    for name, prompt in pairs(doors) do
     local open = name ~= closingGate or t < gateClosesAt
     prompt.Enabled = open
     prompt.Parent.Parent:SetAttribute("ExtractionOpen", open)
    end
    publish()
   end
   if not closingAnnounced and t >= deadline - 60 then
    closingAnnounced = true
    publish()
   end
   local closingPrompt = doors[closingGate]
   if closingPrompt.Enabled and t >= gateClosesAt then
    closingPrompt.Enabled = false
    closingPrompt.Parent.Parent:SetAttribute("ExtractionOpen", false)
    closingPrompt.Parent.Parent:SetAttribute("ExtractionClosed", true)
   end
   if pulseAt==0 and t>=nextPulse then
    pulseAt=t+8
    signal(true)
    hazard = activeMap.hazardName .. " IN 8 SEC  /  LEAVE THE CENTER"
    publish()
   elseif pulseAt>0 and t>=pulseAt then
    for player in pairs(active) do
     local char=player.Character
     local root=char and char:FindFirstChild("HumanoidRootPart")
     local humanoid=char and char:FindFirstChildOfClass("Humanoid")
     if root and humanoid and math.abs(root.Position.X - activeMap.hazardCenter.X) < pulseWidth
      and math.abs(root.Position.Z - activeMap.hazardCenter.Z) < activeMap.hazardDepth then
      applyHazardDamage(player, humanoid, activeMap.hazardDamage)
     end
    end
    pulseAt=0
    signal(false)
    nextPulse=t+random:NextInteger(34,60)
    hazard=""
    publish()
   end
  end
 end
end
