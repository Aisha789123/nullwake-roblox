local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local GuiService=game:GetService("GuiService")
local UserInputService=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local state=ReplicatedStorage:WaitForChild("NullwakeState")
local Config = require(ReplicatedStorage:WaitForChild("NullwakeConfig"))
local remote=ReplicatedStorage:WaitForChild("NullwakeAction")
local cyan=Color3.fromRGB(92,247,227)
local white=Color3.fromRGB(229,239,248)
local muted=Color3.fromRGB(162,181,205)
local navy=Color3.fromRGB(12,21,34)
local violet=Color3.fromRGB(191,151,255)
local gui=Instance.new("ScreenGui")
gui.Name="NullwakeConsole"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local function frame(parent,size,position,className)
 local f=Instance.new(className or "Frame")
 f.BackgroundColor3=navy
 f.BackgroundTransparency=.09
 f.BorderSizePixel=0
 f.Size=size
 f.Position=position
 f.Parent=parent
 local c=Instance.new("UICorner",f)
 c.CornerRadius=UDim.new(0,9)
 local stroke=Instance.new("UIStroke",f)
 stroke.Color=Color3.fromRGB(56,76,105)
 return f
end
local function label(parent,value,y,height,size,color,bold)
 local t=Instance.new("TextLabel")
 t.BackgroundTransparency=1
 t.Position=UDim2.new(0,14,0,y)
 t.Size=UDim2.new(1,-28,0,height)
 t.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham
 t.TextSize=size
 t.TextColor3=color
 t.Text=value
 t.TextWrapped=true
 t.TextXAlignment=Enum.TextXAlignment.Left
 t.Parent=parent
 return t
end
local function button(parent,value,y,callback,x,width)
 local b=Instance.new("TextButton")
 b.Size=UDim2.new(width or 1,width and -19 or -28,0,38)
 b.Position=UDim2.new(x or 0,14,0,y)
 b.BackgroundColor3=Color3.fromRGB(30,61,77)
 b.TextColor3=cyan
 b.TextSize=14
 b.Font=Enum.Font.GothamBold
 b.Text=value
 b.Parent=parent
 Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
 b.Activated:Connect(callback)
 return b
end
local playBar = frame(gui, UDim2.new(1, -24, 0, 100), UDim2.fromOffset(12, 12))
playBar.Name = "ExpeditionQueue"
Instance.new("UISizeConstraint", playBar).MaxSize = Vector2.new(360, 100)
local queueStatus = label(playBar, "", 51, 42, 13, white, false)
queueStatus.Name = "Status"
local pendingRequest, queueError
local requestSequence = 0
local pendingUntil = 0
local function requestQueue(action)
 if pendingRequest then return end
 requestSequence += 1
 pendingRequest = requestSequence
 pendingUntil = os.clock() + 4
 queueError = nil
 queueStatus.Text = action == "Queue" and "Joining queue…" or "Leaving queue…"
 remote:FireServer(action, requestSequence)
end
remote.OnClientEvent:Connect(function(kind, sequence, reason)
 if kind ~= "QueueReply" or sequence ~= pendingRequest then return end
 pendingRequest = nil
 queueError = reason
end)

local play = button(playBar, "Play Solo", 9, function() requestQueue("Queue") end)
play.Name = "Play"
local cancelQueue = button(playBar, "Cancel", 9, function() requestQueue("LeaveQueue") end, .67, .33)
cancelQueue.Name = "Cancel"

local panel = frame(gui, UDim2.new(1, -24, 1, -136), UDim2.fromOffset(12, 122), "ScrollingFrame")
panel.Name = "LobbyConsole"
panel.CanvasSize = UDim2.fromOffset(0, 341)
panel.ScrollingDirection = Enum.ScrollingDirection.Y
panel.ScrollBarThickness = 4
panel.ScrollBarImageColor3 = cyan
panel.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
Instance.new("UISizeConstraint", panel).MaxSize = Vector2.new(360, 341)
local glyph=label(panel,"◈  EXPEDITION CONTROL",12,20,12,cyan,true)
local title=label(panel,"NULLWAKE",32,47,34,white,true)
local subtitle=label(panel,"MERIDIAN ARRAY",80,22,15,violet,true)
local copy=label(panel,"",110,63,14,muted,false)
local page="Briefing"
local inviteTargetIndex = 1
local selectedOperator
local modeCycle = {Solo = "Duo", Duo = "Squad", Squad = "Solo"}
local partyButton = button(panel, "Party", 277, function()
 page = page == "Party" and "Briefing" or "Party"
end, 0, .5)
local modeButton = button(panel, "Mode: Solo", 277, function()
 if page == "Party" then
  inviteTargetIndex += 1
 else
  local current = player:GetAttribute("NW_Mode") or "Solo"
  queueError = nil
  remote:FireServer("SelectMode", modeCycle[current])
 end
end, .5, .5)
local partyPrimary = button(panel, "Invite", 181, function()
 if player:GetAttribute("NW_PartyInvite") then
  remote:FireServer("AcceptParty")
 elseif selectedOperator then
  remote:FireServer("Invite", selectedOperator.UserId)
 end
end, 0, .5)
local partySecondary = button(panel, "Leave party", 181, function()
 remote:FireServer(player:GetAttribute("NW_PartyInvite") and "DeclineParty" or "LeaveParty")
end, .5, .5)
local function getSelectedOperator()
 local candidates = {}
 for _, operator in ipairs(Players:GetPlayers()) do
  if operator ~= player and operator:GetAttribute("NW_Status") == "Lobby" and not operator:GetAttribute("NW_PartyId") then
   table.insert(candidates, operator)
  end
 end
 table.sort(candidates, function(left, right) return left.UserId < right.UserId end)
 if #candidates == 0 then return nil, 0 end
 return candidates[(inviteTargetIndex - 1) % #candidates + 1], #candidates
end

local retryProfile = button(panel, "Retry profile", 181, function()
 remote:FireServer("RetryProfile")
end)
local rankingsButton = button(panel, "View server rankings", 181, function()
 page = page == "Rankings" and "Profile" or "Rankings"
end)
local rankingDirty = true
local rankConnections = {}
local rankingText = "No extractions recorded on this server."
local function invalidateRankings()
 rankingDirty = true
end

local function watchRankings(crewMember)
 rankConnections[crewMember] = {
  crewMember:GetAttributeChangedSignal("NW_best"):Connect(invalidateRankings),
  crewMember:GetAttributeChangedSignal("NW_extracts"):Connect(invalidateRankings),
 }
 invalidateRankings()
end

Players.PlayerAdded:Connect(watchRankings)
Players.PlayerRemoving:Connect(function(crewMember)
 for _, connection in ipairs(rankConnections[crewMember] or {}) do connection:Disconnect() end
 rankConnections[crewMember] = nil
 invalidateRankings()
end)
for _, crewMember in ipairs(Players:GetPlayers()) do watchRankings(crewMember) end

local function getRankingText()
 if not rankingDirty then return rankingText end
 rankingDirty = false
 local entries = {}
 for crewMember in pairs(rankConnections) do
  local extractions = crewMember:GetAttribute("NW_extracts") or 0
  if extractions > 0 then
   table.insert(entries, {
    player = crewMember, score = crewMember:GetAttribute("NW_best") or 0, extractions = extractions,
   })
  end
 end
 table.sort(entries, function(left, right)
  if left.score ~= right.score then return left.score > right.score end
  if left.extractions ~= right.extractions then return left.extractions > right.extractions end
  return left.player.UserId < right.player.UserId
 end)
 local lines = {}
 for index = 1, math.min(3, #entries) do
  local entry = entries[index]
  table.insert(lines, string.format("%d. %s  ·  %d cargo", index, entry.player.DisplayName, entry.score))
 end
 rankingText = #lines > 0 and table.concat(lines, "\n") or "No extractions recorded on this server."
 return rankingText
end

local profile=button(panel,"Profile",232,function() page=(page=="Profile" or page=="Rankings") and "Briefing" or "Profile" end,0,.25)
local shop=button(panel,"Locker",232,function() page=page=="Locker" and "Briefing" or "Locker" end,.25,.25)
local exhibitIndex = 1
local exhibitItems = {{"phaseLens", "Phase Lens"}, {"signalArchive", "Signal Archive"}, {"fluxCompass", "Flux Compass"}}
local nextExhibit = button(panel, "Next artifact", 181, function() exhibitIndex = exhibitIndex % #exhibitItems + 1 end, 0, .5)
local showExhibit = button(panel, "Display favorite", 181, function()
 remote:FireServer("DisplayArtifact", exhibitItems[exhibitIndex][1])
end, .5, .5)
local inventoryButton = button(panel, "Inventory", 232, function() page = page == "Inventory" and "Briefing" or "Inventory" end, .5, .25)
local guideButton = button(panel, "Guide", 232, function() page = page == "Guide" and "Briefing" or "Guide" end, .75, .25)
local trainingButton = button(panel, "Start training", 181, function() remote:FireServer("Training") end)
local skinIndex = 1
local nextSkin = button(panel, "Next skin", 277, function() skinIndex = skinIndex % #Config.BlasterSkins + 1 end, 0, .5)
local equipSkin = button(panel, "Equip skin", 277, function() remote:FireServer("SelectSkin", Config.BlasterSkins[skinIndex].id) end, .5, .5)
local ion = button(panel, "Ion trail", 181, function() remote:FireServer("Ion") end, 0, .5)
local ribbon = button(panel, "Glacier ribbon", 181, function() remote:FireServer("Ribbon") end, .5, .5)
local scanButton = button(gui, "Scan loot", 0, function() remote:FireServer("Scan") end)
scanButton.AnchorPoint = Vector2.new(.5, 1)
scanButton.Position = UDim2.fromScale(.5, .94)
scanButton.Size = UDim2.fromOffset(154, 38)
scanButton.Visible = false
UserInputService.InputBegan:Connect(function(input, processed)
 if not processed and scanButton.Visible and scanButton.Active
  and (input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonY) then
  remote:FireServer("Scan")
 end
end)
local hud=frame(gui,UDim2.new(1,-24,0,153),UDim2.fromOffset(12,12))
Instance.new("UISizeConstraint",hud).MaxSize=Vector2.new(405,153)
local timer=label(hud,"",8,29,22,cyan,true)
local inventory=label(hud,"",37,25,15,white,true)
local alert=label(hud,"",64,29,13,Color3.fromRGB(255,189,109),true)
local contract = label(hud, "", 91, 33, 12, violet, true)
local greedTrack = frame(hud, UDim2.new(1, -28, 0, 5), UDim2.fromOffset(14, 99))
local greedFill = Instance.new("Frame")
greedFill.BackgroundColor3 = Color3.fromRGB(255, 166, 83)
greedFill.BorderSizePixel = 0
greedFill.Parent = greedTrack
local signal = label(hud, "", 120, 29, 12, violet, true)
local weatherCorrection = Instance.new("ColorCorrectionEffect")
weatherCorrection.Name = "NullwakeWeather"
weatherCorrection.Parent = game:GetService("Lighting")
local lastWeatherLook = ""
local weatherTween
local exitTraining = button(hud, "Return to lobby", 92, function() remote:FireServer("Training") end)
exitTraining.Size = UDim2.new(1, -28, 0, 30)
local world = workspace:WaitForChild("Nullwake")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local feedback = ReplicatedStorage:WaitForChild("NullwakeFeedback")
local feedbackSound = Instance.new("Sound")
feedbackSound.Name = "NullwakeFeedbackChime"
feedbackSound.SoundId = Config.FeedbackAsset
feedbackSound.Volume = .32
feedbackSound.Parent = SoundService

local extractionGlow = Instance.new("Frame")
extractionGlow.Name = "ExtractionGlow"
extractionGlow.BackgroundColor3 = cyan
extractionGlow.BackgroundTransparency = 1
extractionGlow.Size = UDim2.fromScale(1, 1)
extractionGlow.ZIndex = 0
extractionGlow.Parent = gui

local function showCargo(value, position)
 local anchor = Instance.new("Attachment")
 anchor.Name = "NullwakeCargoFeedback"
 anchor.Parent = workspace.Terrain
 anchor.WorldPosition = position
 local board = Instance.new("BillboardGui")
 board.Adornee = anchor
 board.AlwaysOnTop = true
 board.Size = UDim2.fromOffset(130, 32)
 board.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
 board.Parent = anchor
 local title = Instance.new("TextLabel")
 title.Size = UDim2.fromScale(1, 1)
 title.BackgroundTransparency = 1
 title.TextColor3 = cyan
 title.TextStrokeTransparency = .25
 title.Font = Enum.Font.GothamBold
 title.TextSize = 19
 title.Text = string.format("+%d CARGO", value)
 title.Parent = board
 local info = TweenInfo.new(.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
 TweenService:Create(board, info, {StudsOffsetWorldSpace = Vector3.new(0, 5.5, 0)}):Play()
 TweenService:Create(title, info, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
 Debris:AddItem(anchor, .95)
end

local function shakeCamera()
 local started = os.clock()
 RunService:BindToRenderStep("NullwakePulse", Enum.RenderPriority.Camera.Value + 1, function()
  local elapsed = os.clock() - started
  local camera = workspace.CurrentCamera
  if elapsed >= .27 or not camera then
   RunService:UnbindFromRenderStep("NullwakePulse")
   return
  end
  local strength = 1 - elapsed / .27
  camera.CFrame *= CFrame.Angles(math.sin(elapsed * 58) * .007 * strength, 0, math.cos(elapsed * 46) * .005 * strength)
 end)
end

local eventBanner = frame(gui, UDim2.new(.86, 0, 0, 44), UDim2.new(.5, 0, .28, 0))
eventBanner.Name = "ExpeditionEvent"
eventBanner.AnchorPoint = Vector2.new(.5, 0)
eventBanner.ZIndex = 3
eventBanner.Visible = false
Instance.new("UISizeConstraint", eventBanner).MaxSize = Vector2.new(340, 44)
local eventText = label(eventBanner, "", 0, 44, 14, cyan, true)
eventText.ZIndex = 4
eventText.TextXAlignment = Enum.TextXAlignment.Center
local bannerSequence = 0
local function announce(message, color)
 bannerSequence += 1
 local sequence = bannerSequence
 eventText.Text = message
 eventText.TextColor3 = color
 eventBanner.Visible = true
 task.delay(2.4, function()
  if sequence == bannerSequence then eventBanner.Visible = false end
 end)
end
local overloadAlarm = Instance.new("Sound")
overloadAlarm.Name = "NullwakeOverloadAlarm"
overloadAlarm.SoundId = Config.FeedbackAsset
overloadAlarm.PlaybackSpeed = Config.AlarmPitch
overloadAlarm.Volume = .18
overloadAlarm.Looped = true
overloadAlarm.Parent = SoundService
local chimeSpeed = {Cargo = 1.24, Synchronized = .92, VaultOpened = .82, Relic = 1.08, SupplyBreak = 1.02,
 Extracted = Config.ExtractPitch, DroneDown = Config.DroneDownPitch}
feedback.OnClientEvent:Connect(function(kind, value, position, artifactName)
 local speed = chimeSpeed[kind]
 if speed then
  feedbackSound.PlaybackSpeed = speed
  feedbackSound:Stop()
  feedbackSound:Play()
 end
 if kind == "Cargo" or kind == "Relic" then
  showCargo(value, position)
  if kind == "Relic" and artifactName then announce(artifactName .. " recovered · Extract to keep it", violet) end
 elseif kind == "SupplyBreak" then
  announce("CACHE OPEN  /  RECOVER " .. value .. " CARGO", cyan)
 elseif kind == "Overload" then
  announce("OVERLOAD  /  DRONES GUARD THE FINAL GATE", Color3.fromRGB(255, 105, 105))
 elseif kind == "Synchronized" then
  local total = state:GetAttribute("RelayTarget") or 3
  local synchronized = value or state:GetAttribute("Relays") or 0
  if synchronized < total then
   announce(string.format("RELAY SYNCED  /  %d LEFT", total - synchronized), cyan)
  end
 elseif kind == "SkinNotice" then
  announce(value, cyan)
 elseif kind == "DroneEvade" then
  announce("LASER DODGED", cyan)
 elseif kind == "DroneCombo" then
  announce("x" .. value .. "  DRONE COMBO", cyan)
 elseif kind == "VaultOpened" then
  announce("VAULT OPEN  /  RELICS AVAILABLE", violet)
 elseif kind == "Pulse" then
  shakeCamera()
 elseif kind == "Extracted" then
  announce(string.format("EXTRACTED  /  %d CARGO SECURED", value or 0), cyan)
  extractionGlow.BackgroundTransparency = .76
  TweenService:Create(extractionGlow, TweenInfo.new(.55), {BackgroundTransparency = 1}):Play()
 end
end)
local waypoints = {}
local relayColor = Color3.fromRGB(255, 182, 82)
local contractColor = Color3.fromRGB(255, 163, 77)
local function waypoint(target)
 local entry = waypoints[target]
 if entry then return entry end
 local board = Instance.new("BillboardGui")
 board.Name = "NullwakeWaypoint"
 board.ResetOnSpawn = false
 board.AlwaysOnTop = true
 board.LightInfluence = 0
 board.Size = UDim2.fromOffset(170, 24)
 board.StudsOffsetWorldSpace = Vector3.new(0, string.find(target.Name, "GATE") and 9 or 5, 0)
 board.Adornee = target
 board.Enabled = false
 board.Parent = player.PlayerGui
 local text = Instance.new("TextLabel")
 text.Size = UDim2.fromScale(1, 1)
 text.BackgroundColor3 = navy
 text.BackgroundTransparency = .25
 text.Font = Enum.Font.GothamBold
 text.TextSize = 12
 text.Parent = board
 Instance.new("UICorner", text).CornerRadius = UDim.new(0, 6)
 entry = {board = board, text = text}
 waypoints[target] = entry
 return entry
end

-- Marks the next objective in the world so new players know where to go.
local function updateWaypoints(active, gatesOpen, preferExtraction)
 local wanted = {}
 local mapName = state:GetAttribute("MapName")
 local map = world
 if mapName == "Glacier Relay" then map = world:FindFirstChild("Glacier Relay") end
 if active and map then
  local relayCount = state:GetAttribute("Relays") or 0
  local relayTarget = state:GetAttribute("RelayTarget") or 3
  local relays = map:FindFirstChild("Relays")
  local salvage = map:FindFirstChild("Salvage")
  local gateFolder = map:FindFirstChild("Gates")
  if relays and not state:GetAttribute("VaultOpen") and relayCount < relayTarget then
   for _, relay in ipairs(relays:GetChildren()) do
    if relay:IsA("BasePart") and relay:GetAttribute("Synchronized") ~= true then
     local remaining = Config.RelayShots - (relay:GetAttribute("ShotCharges") or 0)
     wanted[relay] = {"RELAY / SHOOT ×" .. math.max(1, remaining), relayColor}
    end
   end
  elseif salvage then
   for _, item in ipairs(salvage:GetChildren()) do
    if item.Name == "Artifact" and item:IsA("BasePart") and item.Transparency < 1 then
     local recovery = item:FindFirstChildWhichIsA("ProximityPrompt")
     local title = recovery and string.upper(recovery.ObjectText) or "VAULT ARTIFACT"
     wanted[item] = {title, item:GetAttribute("ArtifactId") == "fluxCompass" and contractColor or violet}
    end
   end
  end
  if Config.LegacyRepeaterEnabled and mapName == "Meridian Array" and player:GetAttribute("NW_RepeaterChoice") ~= "Survey"
   and (player:GetAttribute("NW_Cargo") or 0) > 0
   and (player:GetAttribute("NW_SignalProgress") or 0) < (player:GetAttribute("NW_SignalRequired") or 1) then
   local repeaters = map:FindFirstChild("Signal Stations")
   for _, station in ipairs(repeaters and repeaters:GetChildren() or {}) do
    local console = station:FindFirstChild("Console")
    if console then
     local credits = player:GetAttribute("NW_RepeaterChoice") == "Credits"
     wanted[console] = {credits and "FINISH CREDIT CALIBRATION" or "REPEATER / CREDITS OR SCAN", violet, 2}
    end
   end
  end
  if mapName == "Meridian Array" and (player:GetAttribute("NW_SurveyUntil") or 0) > workspace:GetServerTimeNow() then
   local bunker = world:FindFirstChild("Survey Bunker")
   for _, item in ipairs(bunker and bunker:GetChildren() or {}) do
    if item:IsA("BasePart") and item:GetAttribute("CacheSalvage") and item.Transparency < 1 then
     wanted[item] = {"SURVEY BUNKER / AMBER +18", contractColor, -2}
    end
   end
  end
  if mapName == "Glacier Relay" then
   local terrain = map:FindFirstChild("Terrain")
   local character = player.Character
   local position = character and character:GetPivot().Position
   local weather = state:GetAttribute("Weather")
   if terrain and position and (weather == "Warning" or weather == "Active")
    and not player:GetAttribute("NW_SnowSheltered") then
    local closest, distance
    for _, part in ipairs(terrain:GetChildren()) do
     if part.Name == "Insulated ceiling" then
      local gap = (part.Position - position).Magnitude
      if not distance or gap < distance then closest, distance = part, gap end
     end
    end
    if closest then wanted[closest] = {"WHITEOUT SHELTER", cyan, -2} end
   end
   local vaultSign = terrain and terrain:FindFirstChild("Vault sign")
   if vaultSign and state:GetAttribute("VaultOpen") and (state:GetAttribute("RelicsRemaining") or 0) > 0 then
    wanted[vaultSign] = {"CRYOGENIC VAULT / EXPOSED ROUTE", violet, 2}
   end
  end
  if gatesOpen and gateFolder then
   local contractGate = state:GetAttribute("ContractGate")
   for _, gate in ipairs(gateFolder:GetChildren()) do
    if gate:IsA("BasePart") and gate:GetAttribute("ExtractionOpen") then
     local isContract = Config.LegacyAmberContractsEnabled and gate.Name == contractGate
     wanted[gate] = {"EXTRACT  /  " .. gate.Name .. (isContract and "  ★" or ""), isContract and contractColor or cyan}
    end
   end
  end
 end
 local character = player.Character
 local root = character and character:FindFirstChild("HumanoidRootPart")
 local field = active and root and world:FindFirstChild("Expedition Drones")
 if field then
  local closest, distance = nil, 65
  for _, drop in ipairs(field:GetChildren()) do
   if drop:IsA("BasePart") and drop.Name == "Wisp Core" then
    local gap = (drop.Position - root.Position).Magnitude
    if gap < distance then closest, distance = drop, gap end
   end
  end
  if closest then
   local carrying = (player:GetAttribute("NW_CarriedWisps") or 0) > 0
   local secondsLeft = (state:GetAttribute("Ends") or 0) - workspace:GetServerTimeNow()
   wanted[closest] = {"WISP CORE / RECOVER", violet, (carrying or secondsLeft <= 25) and 2 or -.75}
  end
 end
 local supply
 if active and root and not gatesOpen then
  local crate = field and field:FindFirstChild("Supply Cache")
  local drop = field and field:FindFirstChild("Supply cargo")
  if drop and (drop.Position - root.Position).Magnitude <= 42 then
   wanted[drop] = {"RECOVER SUPPLY CARGO", cyan, -2}
  end
  if crate and (crate.Position - root.Position).Magnitude <= 42 then
   supply = crate
   wanted[crate] = {"SHOOT SUPPLY CACHE", cyan, -.5}
  end
 end
 local starter
 if active and root and map and (player:GetAttribute("NW_Cargo") or 0) == 0 then
  local salvage = map:FindFirstChild("Salvage")
  local meridian = map == world
  local nearest = meridian and 35 or 42
  for _, item in ipairs(salvage and salvage:GetChildren() or {}) do
   local starterCrystal = (meridian and item:GetAttribute("DropCache")) or (not meridian and item.Name == "Crystal")
   if starterCrystal and item:IsA("BasePart") and item.Transparency < 1 then
    local distance = (item.Position - root.Position).Magnitude
    if distance < nearest then
     starter, nearest = item, distance
    end
   end
  end
  if starter then wanted[starter] = {"FIRST SALVAGE  /  RECOVER", cyan} end
 end
 local best, bestDistance, bestPriority
 for target in pairs(wanted) do
  waypoint(target)
  if root then
   local isGate = target:GetAttribute("ExtractionOpen") == true
   local priority = target == starter and -1 or (isGate == preferExtraction and 0 or 1)
   priority = wanted[target][3] or priority
   local distance = (root.Position - target.Position).Magnitude
   if not best or priority < bestPriority or (priority == bestPriority and distance < bestDistance) then
    best, bestDistance, bestPriority = target, distance, priority
   end
  end
 end
 if active and root and map and (player:GetAttribute("NW_ScanUntil") or 0) > workspace:GetServerTimeNow() then
  local hits = {}
  local function gather(folder, isCombatField)
   if not folder then return end
   for _, item in folder:GetChildren() do
    local dropped = isCombatField and (item.Name == "Drone salvage" or item:GetAttribute("SupplyDrop") == true)
    if item:IsA("BasePart") and (dropped or item.Name == "Crystal") and item.Transparency < 1 then
     local distance = (item.Position - root.Position).Magnitude
     if distance <= 58 then table.insert(hits, {item = item, distance = distance, dropped = dropped}) end
    end
   end
  end
  gather(map:FindFirstChild("Salvage"))
  if map == world then gather(map:FindFirstChild("Survey Bunker")) end
  gather(field, true)
  table.sort(hits, function(left, right)
   if left.dropped ~= right.dropped then return left.dropped == true end
   return left.distance < right.distance
  end)
  for index = 1, math.min(5, #hits) do
   local hit = hits[index]
   local caption = hit.dropped and "DROPPED SALVAGE" or "SALVAGE"
   wanted[hit.item] = wanted[hit.item] or {string.format("%s · %d st", caption, math.floor(hit.distance + .5)), cyan}
   waypoint(hit.item)
  end
 end
 for target, entry in pairs(waypoints) do
  local goal = wanted[target]
  if not target.Parent then
   entry.board:Destroy()
   waypoints[target] = nil
  elseif goal then
   local primary = target == best
   entry.text.Text = primary and string.format("%s · %d st", goal[1], math.floor(bestDistance + .5)) or goal[1]
   entry.text.TextColor3 = goal[2]
   entry.text.BackgroundTransparency = primary and .06 or .46
   entry.text.TextSize = primary and 12 or 11
   entry.board.Size = UDim2.fromOffset(primary and 229 or 164, 24)
   entry.board.Enabled = true
  else
   entry.board.Enabled = false
  end
 end
 if best then
  local camera = workspace.CurrentCamera
  if camera then
   local screen, visible = camera:WorldToViewportPoint(best.Position)
   if not visible or screen.Z <= 0 then
    local offset = camera.CFrame:PointToObjectSpace(best.Position)
    local direction = offset.X < 0 and "← TURN LEFT" or "TURN RIGHT →"
    if screen.Z <= 0 and math.abs(offset.X) < 10 then direction = "TURN AROUND" end
    return direction .. "  /  " .. wanted[best][1], supply ~= nil
   end
  end
 end
 return nil, supply ~= nil
end
local resultShade = Instance.new("Frame")
resultShade.Size = UDim2.fromScale(1, 1)
resultShade.BackgroundColor3 = Color3.fromRGB(5, 9, 17)
resultShade.BackgroundTransparency = .24
resultShade.BorderSizePixel = 0
resultShade.Visible = false
resultShade.Parent = gui

local result = frame(resultShade, UDim2.new(.94, 0, 1, -24), UDim2.fromScale(.5, .5))
result.Name = "ExpeditionResults"
result.AnchorPoint = Vector2.new(.5, .5)
Instance.new("UISizeConstraint", result).MaxSize = Vector2.new(405, 282)
local resultDetails = Instance.new("ScrollingFrame")
resultDetails.Name = "Details"
resultDetails.Size = UDim2.new(1, -5, 1, -55)
resultDetails.CanvasSize = UDim2.fromOffset(0, 226)
resultDetails.BackgroundTransparency = 1
resultDetails.BorderSizePixel = 0
resultDetails.ScrollingDirection = Enum.ScrollingDirection.Y
resultDetails.ScrollBarImageColor3 = cyan
resultDetails.ScrollBarThickness = 4
resultDetails.Parent = result
local resultHeader = label(resultDetails, "", 12, 21, 12, violet, true)
local summary = label(resultDetails, "", 32, 38, 27, cyan, true)
local cargoResult = label(resultDetails, "", 77, 34, 16, white, true)
local artifactResult = label(resultDetails, "", 111, 44, 15, white, true)
local wispResult = label(resultDetails, "", 156, 42, 14, violet, true)
wispResult.Name = "WispResult"
local earnings = label(resultDetails, "", 158, 33, 17, cyan, true)
local contribution = label(resultDetails, "", 194, 31, 12, muted, false)
local replay = button(result, "Queue again", 0, function() requestQueue("Queue") end, 0, .5)
replay.Name = "Replay"
replay.Position = UDim2.new(0, 14, 1, -48)
replay.BackgroundColor3 = cyan
replay.TextColor3 = navy
local dismiss = button(result, "Return to lobby", 0, function() remote:FireServer("Dismiss") end, .5, .5)
local resultArtifacts = {
 {"phaseLens", "Phase Lens"}, {"signalArchive", "Signal Archive"}, {"fluxCompass", "Flux Compass"},
}
local function attr(key) return player:GetAttribute("NW_"..key) end
local previousStatus
local previousResult
local function draw()
 local status=attr("Status")
 local active=status=="Expedition"
 local downedUntil = attr("DownedUntil")
 local training = status == "Training"
 local profileUnavailable = status == "Profile unavailable"
 local phase=state:GetAttribute("Phase")
 local remain=math.max(0,math.ceil((state:GetAttribute("Ends") or 0)-workspace:GetServerTimeNow()))
 local clock=string.format("%02d:%02d",math.floor(remain/60),remain%60)
 local gates=state:GetAttribute("Gates")
 local mode = attr("Mode") or "Solo"
 local queuedMode = attr("QueuedMode")
 local partyId = attr("PartyId")
 local partyLeader = attr("PartyLeader")
 local invitation = attr("PartyInvite")
 local partyOpen = page == "Party" and not training and not profileUnavailable
 local availableOperators = 0
 if partyOpen then selectedOperator, availableOperators = getSelectedOperator() end
 local phaseMode = state:GetAttribute("MatchMode")
 local weatherName = state:GetAttribute("Weather")
 local snowMap = state:GetAttribute("MapName") == "Glacier Relay"
 local overloaded = active and state:GetAttribute("Overload") == true
 if overloaded and not overloadAlarm.IsPlaying then
  overloadAlarm:Play()
 elseif not overloaded and overloadAlarm.IsPlaying then
  overloadAlarm:Stop()
 end
 local weatherLook = overloaded and "Overload" or (active and weatherName == "Active" and (snowMap and "Snow" or "Dark") or "")
 if weatherLook ~= lastWeatherLook then
  lastWeatherLook = weatherLook
  if weatherTween then weatherTween:Cancel() end
  local correction = {Brightness = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1)}
  if weatherLook == "Overload" then
   correction.TintColor = Color3.fromRGB(255, 150, 150)
   correction.Contrast = .08
  elseif weatherLook == "Snow" then
   correction = {Brightness = .07, Saturation = -.38, TintColor = Color3.fromRGB(190, 219, 255)}
  elseif weatherLook == "Dark" then
   correction = {Brightness = -.18, Saturation = -.24, TintColor = Color3.fromRGB(199, 205, 230)}
  end
  weatherTween = TweenService:Create(weatherCorrection, TweenInfo.new(.6), correction)
  weatherTween:Play()
 end
 local mapName = string.upper(state:GetAttribute("MapName") or "Meridian Array")
 local relayTarget = state:GetAttribute("RelayTarget") or 3
 local showCountdown = status == "Queued" and phase == "Countdown" and attr("QueueCountdown") == true
 local outcome = attr("Result")
 local showResult = outcome ~= nil and status == "Lobby"
 local canReplay = showResult and outcome ~= "Training complete" and (not partyLeader or partyLeader == player.UserId)
 panel.Visible=not active and not training and not showResult
 hud.Visible=active or training
 scanButton.Visible = active and not downedUntil
 local scanNow = workspace:GetServerTimeNow()
 local scanWait = math.max(0, math.ceil((attr("ScanReadyAt") or 0) - scanNow))
 scanButton.Active = scanWait == 0
 scanButton.Text = (attr("ScanUntil") or 0) > scanNow and "Scanning loot..."
  or (scanWait > 0 and ("Scan in " .. scanWait .. "s") or ("Scan loot" .. (UserInputService.KeyboardEnabled and " [Q]" or "")))
 contract.Visible=active and Config.LegacyVaultTimingEnabled
 signal.Visible = active and Config.LegacyRepeaterEnabled
 hud.Size = UDim2.new(1, -24, 0, training and 129 or 108)
 exitTraining.Visible=training
 resultShade.Visible = showResult
 playBar.Visible = panel.Visible
 replay.Visible = canReplay
 replay.Active = not pendingRequest
 replay.Text = pendingRequest and "Joining…" or "Queue again"
 dismiss.Position = UDim2.new(canReplay and .5 or 0, 14, 1, -48)
 dismiss.Size = canReplay and UDim2.new(.5, -19, 0, 38) or UDim2.new(1, -28, 0, 38)
 if showResult and outcome ~= previousResult then
  resultDetails.CanvasPosition = Vector2.zero
  result.Position = UDim2.new(.5, 0, .5, 12)
  TweenService:Create(result, TweenInfo.new(.23, Enum.EasingStyle.Quad), {Position = UDim2.fromScale(.5, .5)}):Play()
 end
 if (status~=previousStatus or outcome~=previousResult) and UserInputService.GamepadEnabled then
  GuiService.SelectedObject=showResult and (canReplay and replay or dismiss) or (training and exitTraining or (panel.Visible and (profileUnavailable and retryProfile or play) or nil))
 end
 if status == "Queued" or (showResult and outcome ~= "Extracted") then eventBanner.Visible = false end
 previousStatus=status
 previousResult=outcome
 if showResult then
  local success = outcome == "Extracted"
  local trainingComplete = outcome == "Training complete"
  local cargo = attr("ResultCargo") or 0
  local score = attr("Banked") or 0
  resultHeader.Text = trainingComplete and "FIELD TRAINING" or string.upper(
   (attr("ResultMap") or "Expedition") .. "  /  " .. (attr("ResultMode") or mode))
  summary.Text = success and "Extraction complete" or outcome
  summary.TextColor3 = (success or trainingComplete) and cyan or Color3.fromRGB(255, 171, 120)
  cargoResult.Text = trainingComplete and "Practice route complete." or string.format(
   "%d cargo %s  ·  %d artifact%s %s", cargo, success and "secured" or "lost",
   attr("ResultArtifactCount") or 0, (attr("ResultArtifactCount") or 0) == 1 and "" or "s",
   success and "secured" or "lost")
  local wispCount = attr("ResultWispCount") or 0
  local hasWisps = wispCount > 0 and not trainingComplete
  wispResult.Visible = hasWisps
  wispResult.Text = success and ("Wisp secured: " .. (attr("ResultWispNames") or ""))
   or (wispCount .. (wispCount == 1 and " Wisp Core lost" or " Wisp Cores lost"))
  local offset = hasWisps and 44 or 0
  earnings.Position = UDim2.fromOffset(14, 158 + offset)
  contribution.Position = UDim2.fromOffset(14, 194 + offset)
  resultDetails.CanvasSize = UDim2.fromOffset(0, 226 + offset)
  local artifacts = {}
  for _, artifact in ipairs(resultArtifacts) do
   local count = attr("Result_" .. artifact[1]) or 0
   if count > 0 then table.insert(artifacts, artifact[2] .. (count > 1 and (" ×" .. count) or "")) end
  end
  artifactResult.Text = trainingComplete and "Recover a sample and use the extraction control." or
   (#artifacts > 0 and ("Secured: " .. table.concat(artifacts, "  ·  ")) or "No artifacts recovered.")
  if not success and not trainingComplete then
   artifactResult.Text = #artifacts > 0 and ("Lost: " .. table.concat(artifacts, "  ·  "))
    or "Only cargo extracted through an open gate is kept."
  end
  earnings.Text = trainingComplete and "" or string.format("+%d credits   ·   +%d XP", score, score * 2 + (attr("DailyBonus") or 0))
  local notes = {}
  if not trainingComplete then
   local relays = attr("ResultRelays") or 0
   if relays > 0 then table.insert(notes, string.format("Synchronized %d relay%s", relays, relays == 1 and "" or "s")) end
   local dailyBonus = attr("DailyBonus") or 0
   if dailyBonus > 0 then table.insert(notes, "+" .. dailyBonus .. " daily XP") end
   local revives = attr("ResultRevives") or 0
   if revives > 0 then table.insert(notes, string.format("Revived %d teammate%s", revives, revives == 1 and "" or "s")) end
   local bonus = attr("ContractBonus") or 0
   if bonus > 0 then table.insert(notes, "+" .. bonus .. " contract") end
   local greedBonus = attr("GreedBonus") or 0
   if greedBonus > 0 then table.insert(notes, "+" .. greedBonus .. " greed") end
   local signalBonus = attr("SignalBonus") or 0
   if signalBonus > 0 then table.insert(notes, "+" .. signalBonus .. " repeater") end
   if #notes == 0 then table.insert(notes, success and "Cargo deposited in staging." or "Unbanked cargo was lost.") end
  end
  contribution.Text = queueError or (pendingRequest and "Joining queue…") or table.concat(notes, "  ·  ")
 end
 timer.Text=clock.."  /  "..(gates and "GATES OPEN" or "GATES OPEN IN "..math.max(0, math.ceil((state:GetAttribute("GateOpensAt") or 0) - workspace:GetServerTimeNow())).."s")
 local teamId = attr("TeamId")
 local teammates = 0
 if active and teamId then
  for _, operator in ipairs(Players:GetPlayers()) do
   if operator ~= player and operator:GetAttribute("NW_TeamId") == teamId then teammates += 1 end
  end
 end
 inventory.Text = string.format("CARGO %d  /  RELAYS %d OF %d  /  %s%s",
  attr("Cargo") or 0, state:GetAttribute("Relays") or 0, relayTarget, phaseMode or "Solo",
  teammates > 0 and (" +" .. teammates) or "")
 local relayCount = state:GetAttribute("Relays") or 0
 local objective
 local preferExtraction = gates and (remain <= 90 or (attr("Cargo") or 0) > 0) or false
 if preferExtraction then
  objective = "Follow an open gate to bank your cargo. Stay longer for more loot."
 elseif relayCount < relayTarget then
  objective = "Follow SYNC RELAY or collect crystals. Sync all relays to open the vault."
 else
  objective = "Vault open. Recover an artifact or take an open gate."
 end
 local closingGate = state:GetAttribute("ClosingGate")
 local gateClosesAt = state:GetAttribute("GateClosesAt")
 local closingNotice
 if closingGate and gateClosesAt then
  local gateSeconds = math.max(0, math.ceil(gateClosesAt - workspace:GetServerTimeNow()))
  if gateSeconds > 0 then
   closingNotice = string.format("%s closes in %ds. %s stays open.", closingGate, gateSeconds, state:GetAttribute("ContractGate"))
  else
   closingNotice = string.format("%s closed. Extract at %s.", closingGate, state:GetAttribute("ContractGate"))
  end
 end
 local hazardText = state:GetAttribute("Hazard") or ""
 local meridian = mapName == "MERIDIAN ARRAY"
 local vaultOpen = state:GetAttribute("VaultOpen")
 if meridian then
  if vaultOpen then
   if state:GetAttribute("CompassAvailable") then
    objective = "Vault open. Take the Compass, or bank what you have."
   elseif (state:GetAttribute("RelicsRemaining") or 0) > 0 then
    objective = "Compass claimed. Other vault relics are still available."
   else
    objective = "Vault empty. Recover field salvage, calibrate repeaters, or extract."
   end
  elseif (attr("Cargo") or 0) == 0 then
   objective = "Find a crystal and hold Recover to pick it up."
  elseif not gates then
   objective = "Cargo only counts after Extract. Watch the gate timer."
  else
   objective = "Hold Extract at an open gate, or follow gold to the vault."
  end
 elseif (attr("Cargo") or 0) == 0 then
  objective = "Hold Recover at a crystal, or follow SYNC RELAY to the vault."
 elseif not gates then
  objective = "Open gates secure cargo. While you wait, you can synchronize relays."
 end
 local routeHint, nearbySupply = updateWaypoints(active and not downedUntil, gates, preferExtraction)
 if downedUntil then
  alert.Text = string.format("DOWNED  /  TEAMMATE CAN REVIVE IN %ds",
   math.max(0, math.ceil(downedUntil - workspace:GetServerTimeNow())))
 else
  alert.Text = hazardText ~= "" and hazardText or attr("DroneNotice") or (meridian and objective or routeHint or objective)
 end
 contract.Text = string.format(
  "%s  •  CONTRACT: %d/2 AMBER → %s",
  state:GetAttribute("Condition") or "",
  attr("Rare") or 0,
  state:GetAttribute("ContractGate") or ""
 )
 if meridian then
  if vaultOpen then
   contract.Text = state:GetAttribute("CompassAvailable") and "VAULT OPEN   /   FLUX COMPASS +90"
    or string.format("COMPASS CLAIMED   /   %d RELICS LEFT", state:GetAttribute("RelicsRemaining") or 0)
  else
   local fast = (state:GetAttribute("Relays") or 0) == relayTarget
   local at = state:GetAttribute(fast and "VaultAt" or "VaultFailsafeAt") or 0
   local countdown = math.max(0, math.ceil(at - workspace:GetServerTimeNow()))
   contract.Text = string.format("VAULT IN %ds   /   %s", countdown, fast and "RELAYS READY" or "SYNC ALL 3 FOR EARLY ACCESS")
  end
 end
 local signalProgress = attr("SignalProgress") or 0
 local signalRequired = attr("SignalRequired") or 1
 local repeaterChoice = attr("RepeaterChoice")
 local repeaters = world:FindFirstChild("Signal Stations")
 for _, station in ipairs(repeaters and repeaters:GetChildren() or {}) do
  local console = station:FindFirstChild("Console")
  local credits = console and console:FindFirstChild("CreditChoice")
  local survey = console and console:FindFirstChild("SurveyChoice")
  if credits then credits.Enabled = active and meridian and repeaterChoice ~= "Survey" and signalProgress < signalRequired end
  if survey then survey.Enabled = active and meridian and not repeaterChoice end
 end
 local signalExpires = attr("SignalExpires")
 if closingNotice then
  signal.Text = closingNotice
 elseif weatherName == "Warning" or weatherName == "Active" then
  local weatherDeadline = state:GetAttribute(weatherName == "Warning" and "WeatherAt" or "WeatherEnds")
  local timeLeft = math.max(0, math.ceil((weatherDeadline or workspace:GetServerTimeNow()) - workspace:GetServerTimeNow()))
  if weatherName == "Warning" then
   signal.Text = string.format("%s IN %ds", snowMap and "WHITEOUT" or "GRID OUTAGE", timeLeft)
  elseif snowMap then
   signal.Text = attr("SnowSheltered") and string.format("IN SHELTER  /  WHITEOUT ENDS IN %ds", timeLeft)
    or string.format("WHITEOUT %ds  /  TAKE COVER OR CROSS SLOWER", timeLeft)
  else
   signal.Text = string.format("GRID OUTAGE  %ds  /  FOLLOW THE ROUTE LIGHTS", timeLeft)
  end
 elseif meridian and attr("RepeaterChoice") == "Survey" then
  local remaining = math.ceil((attr("SurveyUntil") or 0) - workspace:GetServerTimeNow())
  signal.Text = remaining > 0 and string.format("BUNKER ROUTE  %ds  /  RECOVER AMBER", remaining)
   or "SURVEY USED  /  EXTRACT TO KEEP AMBER"
 elseif signalProgress == signalRequired then
  signal.Text = string.format("REPEATERS CALIBRATED  /  +%d IF EXTRACTED", state:GetAttribute("SignalReward") or 15)
 elseif signalExpires then
  signal.Text = string.format("REPEATERS  %d/%d  /  %ds TO SYNC", signalProgress, signalRequired,
   math.max(0, math.ceil(signalExpires - workspace:GetServerTimeNow())))
 else
  signal.Text = meridian and "REPEATER  /  +25 ON EXTRACT OR 40s BUNKER SCAN"
   or string.format("OPTIONAL  /  CALIBRATE REPEATERS  %d/%d", signalProgress, signalRequired)
 end
 greedTrack.Visible = false
 if active then
  local greed = state:GetAttribute("Greed") or 1
  local gateWait = math.max(0, math.ceil((state:GetAttribute("GateOpensAt") or 0) - workspace:GetServerTimeNow()))
  timer.Text = string.format("%s   ×%.2f%s", clock, greed, gates and "" or ("   GATE " .. gateWait .. "s"))
  greedTrack.Visible = true
  greedFill.Size = UDim2.fromScale(math.clamp((greed - 1) / Config.GreedMaximumBonus, 0, 1), 1)
  local cargo = attr("Cargo") or 0
  local bonus = Config.GreedBonus(cargo, greed)
  local quote = bonus > 0 and ("  →  " .. (cargo + bonus)) or ""
  inventory.Text = "CARGO  " .. cargo .. quote .. "    /    WISPS  " .. (attr("CarriedWisps") or 0)
  if downedUntil then
   alert.Text = "Stay still. A teammate can revive you."
  elseif closingNotice then
   alert.Text = closingNotice
  elseif hazardText ~= "" then
   alert.Text = hazardText
  elseif overloaded then
   alert.Text = "OVERLOAD. Grab loot or extract."
  elseif weatherName == "Active" and snowMap then
   alert.Text = attr("SnowSheltered") and "In shelter. Wait or cross." or "Whiteout. Find cover."
  elseif attr("FirstExpedition") and Config.RoundDuration - remain < Config.FirstTipsDuration then
   local tipTime = Config.RoundDuration - remain
   local step = math.floor(tipTime * 3 / Config.FirstTipsDuration)
   local inputTip = UserInputService.TouchEnabled and "Tap Fire to shoot."
    or (UserInputService.GamepadEnabled and "Press RT to shoot." or "Click to shoot.")
   local shootingTip = nearbySupply and (routeHint and routeHint:find("SUPPLY CACHE", 1, true) and routeHint or inputTip .. " Try the cache.") or inputTip
   alert.Text = ({shootingTip, "Grab loot.", "Extract to keep it."})[step + 1]
  elseif nearbySupply then
   alert.Text = "Shoot the supply cache before the gate opens."
  elseif (attr("CarriedWisps") or 0) > 0 then
   alert.Text = "Extract to keep your Wisp."
  elseif vaultOpen then
   alert.Text = routeHint and routeHint:find("WISP CORE", 1, true) and routeHint or "Open vault. Grab a Core or extract."
  elseif (attr("Cargo") or 0) == 0 then
   alert.Text = routeHint or "Grab loot."
  elseif gates then
   alert.Text = string.format("Extract or sync %d more relays.", math.max(1, (state:GetAttribute("RelayTarget") or 3) - relayCount))
  else
   alert.Text = string.format("Sync %d more relays to open the vault.", math.max(1, (state:GetAttribute("RelayTarget") or 3) - relayCount))
  end
 end
 if pendingRequest and os.clock() >= pendingUntil then
  pendingRequest = nil
  queueError = "No response from the server. Try again."
 end
 local queued = status == "Queued"
 local canQueue = status == "Lobby" and (not partyLeader or partyLeader == player.UserId) and not pendingRequest
 play.Size = UDim2.new(queued and .66 or 1, queued and -19 or -28, 0, 38)
 cancelQueue.Visible = queued
 cancelQueue.Active = not pendingRequest
 if not pendingRequest then
  local groupMode = queuedMode or mode
  local needed = groupMode == "Duo" and 2 or (groupMode == "Squad" and 4 or 1)
  local count = state:GetAttribute("Queued" .. groupMode) or 0
  if queueError and not queued then
   queueStatus.Text = queueError
  elseif showCountdown then
   queueStatus.Text = "In queue · starting in " .. clock
  elseif queued and phase == "Expedition" then
   local wait = count < needed and string.format(" · %d/%d players", count, needed) or ""
   queueStatus.Text = "In queue · waiting for the current round to end" .. wait
  elseif queued and phase == "Countdown" and phaseMode ~= groupMode and count >= needed then
   queueStatus.Text = "In queue · waiting for the next expedition"
  elseif queued then
   queueStatus.Text = count < needed and string.format("In queue · waiting for players (%d/%d)", count, needed)
    or "In queue · waiting for a compatible team"
  elseif partyLeader and partyLeader ~= player.UserId then
   queueStatus.Text = "Your party leader starts matchmaking."
  elseif status == "Loading" or profileUnavailable then
   queueStatus.Text = profileUnavailable and "Retry your profile first." or "Loading your profile…"
  else
   queueStatus.Text = "Ready to deploy."
  end
 end
 partyButton.Visible = not training and not profileUnavailable
 partyButton.Text = invitation and "Party invitation" or (partyOpen and "Close party" or "Party")
 modeButton.Visible = partyButton.Visible and (not partyOpen or (availableOperators > 1 and not invitation))
 modeButton.Active = status == "Lobby"
 modeButton.Text = partyOpen and "Next operator" or ("Mode: " .. mode)
 partyPrimary.Visible = partyOpen and (invitation ~= nil or (selectedOperator ~= nil and (not partyLeader or partyLeader == player.UserId)))
 partyPrimary.Text = invitation and "Accept invitation" or "Invite operator"
 partySecondary.Visible = partyOpen and (invitation ~= nil or partyId ~= nil)
 partySecondary.Text = invitation and "Decline" or "Leave party"
 trainingButton.Visible = page == "Guide" and status == "Lobby"
 rankingsButton.Visible = not training and not profileUnavailable and (page == "Profile" or page == "Rankings")
 rankingsButton.Text = page == "Rankings" and "Back to profile" or "View server rankings"
 retryProfile.Visible = profileUnavailable
 profile.Visible = not training and not profileUnavailable
 shop.Visible = not training and not profileUnavailable
 play.Active=canQueue
 play.TextColor3=canQueue and cyan or muted
 play.Text = pendingRequest and "Working…" or (queued and "Queued" or (mode == "Solo" and "Play Solo" or "Queue " .. mode))
 inventoryButton.Visible = not training and not profileUnavailable
 local selectedExhibit = exhibitItems[exhibitIndex]
 nextExhibit.Visible = page == "Inventory" and status == "Lobby"
 showExhibit.Visible = nextExhibit.Visible and (attr(selectedExhibit[1]) or 0) > 0
 showExhibit.Text = attr("DisplayArtifact") == selectedExhibit[1] and "Displayed" or "Display favorite"
 guideButton.Visible = not training and not profileUnavailable
 local lockerOpen = not profileUnavailable and not training and page=="Locker"
 nextSkin.Visible, equipSkin.Visible = lockerOpen, lockerOpen
 if lockerOpen then
  local skin = Config.BlasterSkins[skinIndex]
  local owned = attr("Skin_" .. skin.id)
  nextSkin.Text = "Skin: " .. skin.name
  equipSkin.Text = attr("BlasterSkin") == skin.id and "Equipped"
   or (skin.cost and not owned and (skin.cost .. " credits") or (skin.level and ("Equip · Lv " .. skin.level) or (skin.index and "Equip · Index 20/20" or "Equip")))
 end
 ion.Visible=lockerOpen
 ribbon.Visible = ion.Visible
 local ribbonReady = (attr("xp") or 0) >= 200
 ribbon.Active = ribbonReady
 ribbon.TextColor3 = ribbonReady and cyan or muted
 ribbon.Text = ribbonReady and (attr("RibbonEquipped") and "Unequip ribbon" or "Equip ribbon") or "Ribbon · Level 3"
 local canAfford=attr("Trail") or (attr("credits") or 0)>=30
 ion.Active=canAfford
 ion.TextColor3=canAfford and cyan or muted
 ion.Text=attr("Trail") and (attr("Equipped") and "Unequip ion trail" or "Equip ion trail") or "Ion trail · 30 cr"
 if training then
  local recovered = attr("TrainingStep") == 2
  timer.Text = "TRAINING DECK"
  inventory.Text = recovered and "2 / 2    PRACTICE EXTRACTION" or "1 / 2    RECOVER A SAMPLE"
  alert.Text = recovered and "Hold Extract at the far terminal."
   or (attr("TrainingTargetHit") and "Nice shot. Recover the cyan sample." or "Shoot the amber target or recover the sample.")
 end
 if profileUnavailable then
  subtitle.Text = "PROFILE UNAVAILABLE"
  copy.Text = "Your profile could not be loaded. Retry to reconnect before starting an expedition."
 elseif partyOpen then
  subtitle.Text = "PARTY  /  " .. tostring(attr("PartySize") or 1) .. " OF 4"
  local sender = invitation and Players:GetPlayerByUserId(invitation)
  local notice = attr("PartyNotice")
  if sender then
   copy.Text = sender.DisplayName .. " invited you to a party."
  elseif selectedOperator and (not partyLeader or partyLeader == player.UserId) then
   copy.Text = "Invite " .. selectedOperator.DisplayName .. (notice and ("\n" .. notice) or "")
  else
   copy.Text = notice or (partyId and "The party leader selects a mode and queues the group." or "No available operators in this server.")
  end
 elseif page == "Rankings" then
  subtitle.Text = "SERVER RANKINGS  /  BEST CARGO"
  copy.Text = getRankingText()
 elseif page=="Profile" then
  subtitle.Text="OPERATOR PROFILE"
  copy.Text=string.format("Level %d  •  %d XP  •  %d credits\n%d extractions  •  %d artifacts  •  best cargo %d",1+math.floor((attr("xp") or 0)/100),attr("xp") or 0,attr("credits") or 0,attr("extracts") or 0,attr("artifacts") or 0,attr("best") or 0)
 elseif page=="Locker" then
  subtitle.Text="COSMETIC LOCKER"
  copy.Text=string.format("%d credits available. Glacier ribbon unlocks at level 3.",attr("credits") or 0)
 elseif page == "Inventory" then
  subtitle.Text = "CREW COLLECTION"
  local count = attr(selectedExhibit[1]) or 0
  local display = attr("DisplayArtifact") == selectedExhibit[1] and "Displayed at the rear-right of staging."
   or (count > 0 and "Display this find in the crew gallery." or "Extract with this artifact to display it.")
  copy.Text = string.format("%s  ×%d\n%s", selectedExhibit[2], count, display)
 elseif page=="Guide" then
  subtitle.Text="FIELD GUIDE"
  copy.Text="Recover crystals and activate three relays to unlock the vault. Bank two amber crystals at the contract gate for bonus credits."
 else
  subtitle.Text=mapName
  local queueLabel = queuedMode or mode
  local notice = attr("PartyNotice")
  copy.Text = string.format("%s  /  %d in queue%s", queueLabel, state:GetAttribute("Queued" .. queueLabel) or 0,
   notice and ("\n" .. notice) or (phase == "Expedition" and "\nCurrent expedition in progress." or ((attr("extracts") or 0) == 0 and "\nTake a quick haul or stay for the vault. Training is optional in Guide." or "\nRecover cargo. Extract to keep it.")))
 end
end
draw()
while task.wait(.15) do draw() end
