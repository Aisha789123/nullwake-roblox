local Config = require(game.ReplicatedStorage.NullwakeConfig)
local Drones = {}
Drones.__index = Drones

function Drones.new(random, lineEffect, awardDrop)
 return setmetatable({random = random, lineEffect = lineEffect, awardDrop = awardDrop, drones = {}, count = 0}, Drones)
end

function Drones:add(part, role)
 if self.count >= Config.DroneCap or self.drones[part] then return false end
 local health = role == "Warden" and Config.WardenHealth or role == "Elite" and Config.EliteHealth
  or role == "Swarmer" and Config.SwarmerHealth or Config.ScoutHealth
 self.drones[part] = {health = health, maxHealth = health, role = role, nextAttack = 0}
 self.count += 1
 part:SetAttribute("Health", health)
 return true
end

local function showDamage(part, drone)
 local fill = drone.damageFill
 if not fill then
  local display = Instance.new("BillboardGui")
  display.Name = "DamageMeter"
  display.Adornee = part
  display.AlwaysOnTop = true
  display.MaxDistance = 65
  display.Size = UDim2.fromOffset(48, 7)
  display.StudsOffsetWorldSpace = Vector3.new(0, part.Size.Y * .5 + .55, 0)
  display.Parent = part
  local track = Instance.new("Frame")
  track.Name = "Track"
  track.BorderSizePixel = 0
  track.BackgroundColor3 = Color3.fromRGB(16, 25, 39)
  track.Size = UDim2.fromScale(1, 1)
  track.Parent = display
  fill = Instance.new("Frame")
  fill.Name = "Fill"
  fill.BorderSizePixel = 0
  fill.Parent = track
  drone.damageFill = fill
 end
 local fraction = drone.health / drone.maxHealth
 fill.Size = UDim2.fromScale(fraction, 1)
 fill.BackgroundColor3 = fraction <= .3 and Color3.fromRGB(255, 104, 104) or Color3.fromRGB(255, 205, 97)
end

function Drones:hit(player, part, damage)
 local drone = self.drones[part]
 if not drone or not part.Parent then return false end
 drone.health = math.max(0, drone.health - damage)
 part:SetAttribute("Health", drone.health)
 if drone.health > 0 then showDamage(part, drone) end
 if drone.health == 0 then
  local origin = part.Position
  self.drones[part] = nil
  self.count -= 1
  part.Parent = nil
  local amber = self.random:NextNumber() < Config.DroneAmberChance
  local chance = drone.role == "Warden" and Config.WardenCoreChance or Config.DroneCoreChance
  local minimumRarity = drone.role == "Elite" and 3
   or (self.random:NextNumber() < chance and (drone.role == "Warden" and 4 or 1))
  self.awardDrop(player, origin, amber and Config.DroneAmberCargo or Config.DroneCargo, minimumRarity)
 end
 return true
end

local function visibleTarget(part, player, limit)
 local character = player.Character
 local root = character and character:FindFirstChild("HumanoidRootPart")
 if not root then return end
 local offset = root.Position - part.Position
 local distance = offset.Magnitude
 if distance > limit then return end
 local filter = RaycastParams.new()
 filter.FilterType = Enum.RaycastFilterType.Exclude
 filter.FilterDescendantsInstances = {part}
 local hit = workspace:Raycast(part.Position, offset, filter)
 if not hit or hit.Instance:IsDescendantOf(character) then return root, distance end
end

function Drones:update(timestamp, activePlayers, canAttack, harm, evade)
 for part, drone in pairs(self.drones) do
  if drone.target and timestamp >= drone.nextAttack then
   local target = drone.target
   local aim = drone.aim
   local warningStarted = drone.nextAttack - Config.DroneWarningTime
   drone.target, drone.aim = nil, nil
   self.lineEffect(part.Position, aim, false)
   drone.nextAttack = timestamp + Config.DroneAttackInterval
   if activePlayers[target] and canAttack(target) then
    local root = visibleTarget(part, target, Config.DroneAttackRange)
    if root and (root.Position - aim).Magnitude <= Config.DroneAimRadius then
     harm(target, Config.DroneAttackDamage)
    elseif root and evade then
     evade(target, warningStarted)
    end
   end
  elseif not drone.target and timestamp >= drone.nextAttack then
   local closest, targetRoot, range = nil, nil, Config.DroneAttackRange
   for player in pairs(activePlayers) do
    if canAttack(player) then
     local root, distance = visibleTarget(part, player, range)
     if root then closest, targetRoot, range = player, root, distance end
    end
   end
   if closest then
    drone.target = closest
    drone.aim = targetRoot.Position
    drone.nextAttack = timestamp + Config.DroneWarningTime
    self.lineEffect(part.Position, targetRoot.Position, true)
   end
  end
 end
end

-- The expedition owns spawn positions and disposes its session-only parts.
return Drones
