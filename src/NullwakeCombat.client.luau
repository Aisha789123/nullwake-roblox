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
 local canPlay = player:GetAttribute("NW_Status") == "Expedition" and not player:GetAttribute("NW_DownedUntil")
 if canPlay then
  Actions:BindAction("NullwakeFire", fire, true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
  Actions:SetTitle("NullwakeFire", "Fire")
  Actions:SetPosition("NullwakeFire", UDim2.fromScale(.82, .33))
  Actions:BindAction("NullwakeDash", dash, true, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonB)
  Actions:SetTitle("NullwakeDash", "Dash")
  Actions:SetPosition("NullwakeDash", UDim2.fromScale(.62, .53))
 else
  Actions:UnbindAction("NullwakeFire")
  Actions:UnbindAction("NullwakeDash")
 end
end

player:GetAttributeChangedSignal("NW_Status"):Connect(update)
player:GetAttributeChangedSignal("NW_DownedUntil"):Connect(update)
update()

local Debris = game:GetService("Debris")
local overlay = Instance.new("ScreenGui")
overlay.Name = "NullwakeBlaster"
overlay.ResetOnSpawn = false
overlay.Parent = player:WaitForChild("PlayerGui")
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
sound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
sound.Volume = .35
sound.Parent = game:GetService("SoundService")
Storage:WaitForChild("NullwakeFeedback").OnClientEvent:Connect(function(kind, origin, impact, shooter, hit)
 if kind ~= "Blaster" then return end
 local length = (impact - origin).Magnitude
 if length < .01 then return end
 local beam = Instance.new("Part")
 beam.Name = hit and "Null Blaster Hit" or "Null Blaster Beam"
 beam.Anchored = true
 beam.CanCollide = false
 beam.CanTouch = false
 beam.CanQuery = false
 beam.Material = Enum.Material.Neon
 beam.Color = hit and Color3.fromRGB(255, 215, 120) or Color3.fromRGB(111, 255, 222)
 beam.Size = Vector3.new(.23, .23, length)
 beam.CFrame = CFrame.lookAt((origin + impact) / 2, impact)
 beam.Parent = workspace
 Debris:AddItem(beam, .19)
 if shooter == player then
  sound.PlaybackSpeed = hit and 1.65 or 1
  sound:Play()
  if hit then
   marker.Visible = true
   task.delay(.18, function() marker.Visible = false end)
  end
 end
end)
