local Actions = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local Config = require(Storage:WaitForChild("NullwakeConfig"))
local player = Players.LocalPlayer
local remote = Storage:WaitForChild("NullwakeAction")

local function fire(_, state, input)
 if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
 local camera = workspace.CurrentCamera
 if not camera then return Enum.ContextActionResult.Pass end
 local point = camera.ViewportSize / 2
 if input.UserInputType == Enum.UserInputType.MouseButton1 then
  local mouse = player:GetMouse()
  point = Vector2.new(mouse.X, mouse.Y)
 end
 local ray = camera:ViewportPointToRay(point.X, point.Y)
 remote:FireServer("FireBlaster", ray.Origin + ray.Direction * Config.BlasterRange)
 return Enum.ContextActionResult.Sink
end

local function dash(_, state)
 if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
 remote:FireServer("Dash")
 return Enum.ContextActionResult.Sink
end

local function update()
 local status = player:GetAttribute("NW_Status")
 local canPlay = (status == "Expedition" or status == "Training") and not player:GetAttribute("NW_DownedUntil")
 if canPlay then
  Actions:BindAction("NullwakeFire", fire, true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
  Actions:SetTitle("NullwakeFire", "Fire")
  Actions:SetPosition("NullwakeFire", UDim2.fromScale(.72, .32))
  Actions:BindAction("NullwakeDash", dash, true, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonB)
  Actions:SetTitle("NullwakeDash", "Dash")
  Actions:SetPosition("NullwakeDash", UDim2.fromScale(.44, .32))
  for _, name in ipairs({"NullwakeFire", "NullwakeDash"}) do
   local button = Actions:GetButton(name)
   if button then button.Size = UDim2.fromOffset(50, 50) end
  end
 else
  Actions:UnbindAction("NullwakeFire")
  Actions:UnbindAction("NullwakeDash")
 end
end

player:GetAttributeChangedSignal("NW_Status"):Connect(update)
player:GetAttributeChangedSignal("NW_DownedUntil"):Connect(update)
update()

local spareShotBeams = {}
local palettes = {}
for _, skin in ipairs(Config.BlasterSkins) do palettes[skin.id] = Color3.fromHex(string.format("%06X", skin.color)) end
local defaultColor = Color3.fromRGB(111, 255, 222)
local function weaponColor(operator)
 return operator and palettes[operator:GetAttribute("NW_BlasterSkin")] or defaultColor
end

local weapons = {}
local function hideWeapon(operator)
 local model = weapons[operator]
 if not model then return end
 model.Parent = nil
 weapons[operator] = nil
end
Players.PlayerRemoving:Connect(hideWeapon)
game:GetService("RunService").RenderStepped:Connect(function()
 for _, operator in ipairs(Players:GetPlayers()) do
  local character = operator.Character
  local hand = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
  local status = operator:GetAttribute("NW_Status")
  if not hand or (status ~= "Expedition" and status ~= "Training") then
   hideWeapon(operator)
  else
   local model = weapons[operator]
   if not model then
    model = Instance.new("Part")
    model.Name = "Null Blaster"
    model.Size = Vector3.new(.45, .5, 1.4)
    model.Anchored, model.CanCollide, model.CanTouch, model.CanQuery = true, false, false, false
    model.Material = Enum.Material.Neon
    model.Parent = character
    weapons[operator] = model
   end
   model.Color = weaponColor(operator)
   model.CFrame = hand.CFrame * CFrame.new(0, -.18, -.56)
  end
 end
end)
local overlay = Instance.new("ScreenGui")
overlay.Name = "NullwakeBlaster"
overlay.ResetOnSpawn = false
overlay.Parent = player:WaitForChild("PlayerGui")
local function layoutTouchActions(dashButton)
 local touchGui = player.PlayerGui:FindFirstChild("TouchGui")
 local jump = touchGui and touchGui:FindFirstChild("JumpButton", true)
 local fireButton = Actions:GetButton("NullwakeFire")
 local parent = dashButton.Parent
 if not jump or not jump.Visible or not fireButton or not parent then return end
 local top = math.max(8, jump.AbsolutePosition.Y - dashButton.AbsoluteSize.Y - 8)
 local offset = top - parent.AbsolutePosition.Y
 local dashPosition = UDim2.new(.44, 0, 0, offset)
 local firePosition = UDim2.new(.72, 0, 0, offset)
 if dashButton.Position ~= dashPosition then Actions:SetPosition("NullwakeDash", dashPosition) end
 if fireButton.Position ~= firePosition then Actions:SetPosition("NullwakeFire", firePosition) end
end

task.spawn(function()
 local previousTitle
 while script.Parent do
  local status = player:GetAttribute("NW_Status")
  local inExpedition = (status == "Expedition" or status == "Training") and not player:GetAttribute("NW_DownedUntil")
  local dashButton = inExpedition and Actions:GetButton("NullwakeDash")
  if dashButton then
   layoutTouchActions(dashButton)
   local remaining = math.max(0, math.ceil((player:GetAttribute("NW_DashReadyAt") or 0) - workspace:GetServerTimeNow()))
   local title = remaining > 0 and ("Dash " .. remaining) or "Dash"
   if title ~= previousTitle then Actions:SetTitle("NullwakeDash", title); previousTitle = title end
  else
   previousTitle = nil
  end
  task.wait(.12)
 end
end)

local marker = Instance.new("TextLabel")
marker.Name = "HitMarker"
marker.Size = UDim2.fromOffset(48, 48)
marker.AnchorPoint = Vector2.new(.5, .5)
marker.Position = UDim2.fromScale(.5, .5)
marker.BackgroundTransparency = 1
marker.Text = "✚"
marker.TextColor3 = Color3.fromRGB(255, 232, 161)
marker.TextSize = 34
marker.Visible = false
marker.Parent = overlay

local music = Instance.new("Sound")
music.Name = "Staging Motif"
music.SoundId = "rbxassetid://4110925712"
music.Volume = Config.LobbyMusicVolume
music.Parent = game:GetService("SoundService")
player:GetAttributeChangedSignal("NW_Status"):Connect(function()
 if player:GetAttribute("NW_Status") ~= "Lobby" then music:Stop() end
end)
task.spawn(function()
 while script.Parent do
  for _, note in ipairs(Config.LobbyMusicNotes) do
   if player:GetAttribute("NW_Status") == "Lobby" then
    music.PlaybackSpeed = note
    music:Play()
   end
   task.wait(Config.LobbyMusicTempo)
  end
 end
end)
local sound = Instance.new("Sound")
sound.Name = "NullwakeBlasterCue"
sound.SoundId = Config.FeedbackAsset
sound.Volume = .35
sound.Parent = game:GetService("SoundService")
Storage:WaitForChild("NullwakeFeedback").OnClientEvent:Connect(function(kind, origin, impact, shooter, hit)
 if kind ~= "Blaster" then return end
 local length = (impact - origin).Magnitude
 if length < .01 then return end
 local beam = table.remove(spareShotBeams) or Instance.new("Part")
 beam.Name = hit and "Null Blaster Hit" or "Null Blaster Beam"
 beam.Anchored = true
 beam.CanCollide = false
 beam.CanTouch = false
 beam.CanQuery = false
 beam.Material = Enum.Material.Neon
 beam.Color = weaponColor(shooter)
 beam.Size = Vector3.new(.23, .23, length)
 beam.CFrame = CFrame.lookAt((origin + impact) / 2, impact)
 beam.Parent = workspace
 task.delay(.19, function()
  beam.Parent = nil
  if #spareShotBeams < 12 then table.insert(spareShotBeams, beam) end
 end)
 if shooter == player then
  sound.PlaybackSpeed = hit and Config.BlasterHitPitch or Config.BlasterShotPitch
  sound:Play()
  if hit then
   marker.Visible = true
   task.delay(.18, function() marker.Visible = false end)
  end
 end
end)
