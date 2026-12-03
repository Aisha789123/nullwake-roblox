local TweenService = game:GetService("TweenService")

local Drone = {}
Drone.__index = Drone

local COLORS = {
 Patrol = Color3.fromRGB(67, 242, 226),
 Warning = Color3.fromRGB(255, 190, 85),
 Pursuit = Color3.fromRGB(255, 97, 109),
 Offline = Color3.fromRGB(141, 158, 183),
}
local LABELS = {Patrol = "NULL DRONE", Warning = "SCAN LOCK", Pursuit = "PURSUING", Offline = "EMP DISABLED"}
local DETECTION_RANGE = 67
local WARNING_TIME = 2
local DISABLE_TIME = 16

local function piece(model, root, name, size, offset, color, material)
 local part = Instance.new("Part")
 part.Name = name
 part.Size = size
 part.CFrame = root.CFrame * offset
 part.CanCollide = false
 part.CanQuery = false
 part.CanTouch = false
 part.Massless = true
 part.Color = color
 part.Material = material
 part.Parent = model
 local weld = Instance.new("WeldConstraint")
 weld.Part0 = root
 weld.Part1 = part
 weld.Parent = part
 return part
end

function Drone.new(map)
 local center = map.hazardCenter
 local model = Instance.new("Model")
 model.Name = "Null Drone"
 local root = Instance.new("Part")
 root.Name = "Chassis"
 root.Size = Vector3.new(4.4, 1.4, 3.2)
 root.CFrame = CFrame.new(center + Vector3.new(-38, 8, -19))
 root.Anchored = true
 root.CanCollide = false
 root.CanQuery = false
 root.CanTouch = false
 root.Color = Color3.fromRGB(51, 67, 91)
 root.Material = Enum.Material.Metal
 root.Parent = model
 model.PrimaryPart = root
 piece(model, root, "Upper shell", Vector3.new(2.4, .55, 2.45), CFrame.new(0, .94, 0), Color3.fromRGB(28, 38, 56), Enum.Material.Metal)
 local lamps = {}
 table.insert(lamps, piece(model, root, "Scanner eye", Vector3.new(1.7, .4, .18), CFrame.new(0, .15, -1.65), COLORS.Patrol, Enum.Material.Neon))
 for _, side in ipairs({-1, 1}) do
  piece(model, root, "Thruster", Vector3.new(1, .7, 2.6), CFrame.new(side * 2.9, -.17, 0), root.Color, Enum.Material.Metal)
  table.insert(lamps, piece(model, root, "Thrust lamp", Vector3.new(.73, .15, 2), CFrame.new(side * 2.9, -.58, 0), COLORS.Patrol, Enum.Material.Neon))
 end
 local board = Instance.new("BillboardGui")
 board.Size = UDim2.fromOffset(112, 22)
 board.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
 board.MaxDistance = 70
 board.Parent = root
 local label = Instance.new("TextLabel")
 label.Size = UDim2.fromScale(1, 1)
 label.BackgroundColor3 = Color3.fromRGB(14, 24, 40)
 label.BackgroundTransparency = .2
 label.Font = Enum.Font.GothamBold
 label.TextSize = 11
 label.Parent = board
 model.Parent = map.terrain

 local panel = Instance.new("Part")
 panel.Name = "Drone EMP panel"
 panel.Size = Vector3.new(3, 4.5, 2.2)
 panel.Position = center + Vector3.new(48, 2.25, -35)
 panel.Anchored = true
 panel.Color = Color3.fromRGB(182, 125, 251)
 panel.Material = Enum.Material.Neon
 panel.Parent = map.terrain

 local ray = RaycastParams.new()
 ray.FilterType = Enum.RaycastFilterType.Include
 ray.FilterDescendantsInstances = {map.terrain}
 local self = setmetatable({
  model = model, root = root, label = label, lamps = lamps, panel = panel, ray = ray,
  center = center, patrolIndex = 1, offlineUntil = 0, warnUntil = 0, lastHit = 0,
  patrol = {Vector3.new(-38, 8, -19), Vector3.new(36, 8, -19), Vector3.new(36, 8, 24), Vector3.new(-38, 8, 24)},
 }, Drone)
 self:setMode("Patrol")
 return self
end

function Drone:setMode(mode)
 if self.mode == mode then return end
 self.mode = mode
 self.model:SetAttribute("Mode", mode)
 self.label.Text = LABELS[mode]
 self.label.TextColor3 = COLORS[mode]
 for _, lamp in ipairs(self.lamps) do lamp.Color = COLORS[mode] end
end

function Drone:disable(timestamp)
 if timestamp < self.offlineUntil then return false end
 self.offlineUntil = timestamp + DISABLE_TIME
 self.target = nil
 self.model:SetAttribute("TargetUserId", nil)
 self.panel.Color = COLORS.Offline
 self:setMode("Offline")
 return true
end

function Drone:move(goal, speed)
 local here = self.root.Position
 local direction = goal - here
 if direction.Magnitude < .05 then return end
 local nextPosition = here + direction.Unit * math.min(direction.Magnitude, speed * .25)
 local forward = Vector3.new(direction.X, 0, direction.Z)
 if forward.Magnitude < .05 then forward = self.root.CFrame.LookVector end
 if self.motion then self.motion:Cancel() end
 self.motion = TweenService:Create(self.root, TweenInfo.new(.24, Enum.EasingStyle.Linear),
  {CFrame = CFrame.lookAt(nextPosition, nextPosition + forward)})
 self.motion:Play()
end

function Drone:step(timestamp, candidates, hit)
 if timestamp < self.offlineUntil then return end
 self.panel.Color = Color3.fromRGB(182, 125, 251)
 local position = self.root.Position
 local nearest, nearestDistance
 for _, candidate in ipairs(candidates) do
  local delta = candidate.root.Position - position
  local distance = delta.Magnitude
  if distance <= DETECTION_RANGE and (not nearestDistance or distance < nearestDistance)
   and not workspace:Raycast(position, delta, self.ray) then
   nearest, nearestDistance = candidate, distance
  end
 end

 if nearest then
  if self.target ~= nearest.player then
   self.target = nearest.player
   self.model:SetAttribute("TargetUserId", nearest.player.UserId)
   self.warnUntil = timestamp + WARNING_TIME
  end
  if timestamp < self.warnUntil then
   self:setMode("Warning")
   return
  end
  self:setMode("Pursuit")
  self:move(nearest.root.Position + Vector3.new(0, 4, 0), 12)
  if nearestDistance <= 9 and timestamp - self.lastHit >= 3.3 then
   self.lastHit = timestamp
   hit(nearest.player, nearest.humanoid)
  end
  return
 end

 self.target = nil
 self.model:SetAttribute("TargetUserId", nil)
 self:setMode("Patrol")
 local goal = self.center + self.patrol[self.patrolIndex]
 if (goal - position).Magnitude < 3 then
  self.patrolIndex = self.patrolIndex % #self.patrol + 1
  goal = self.center + self.patrol[self.patrolIndex]
 end
 self:move(goal, 8)
end

function Drone:destroy()
 if self.motion then self.motion:Cancel() end
 self.model:Destroy()
 self.panel:Destroy()
end

return Drone
