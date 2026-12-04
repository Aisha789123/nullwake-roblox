local Config = require(game.ReplicatedStorage.NullwakeConfig)
local Combat = {}

local function liveRoot(player)
 local character = player.Character
 local root = character and character:FindFirstChild("HumanoidRootPart")
 local humanoid = character and character:FindFirstChildOfClass("Humanoid")
 if root and humanoid and humanoid.Health > 0 and not root.Anchored then return root end
end

function Combat.fire(player, run, aim, timestamp, damageDrone)
 if typeof(aim) ~= "Vector3" or not (aim.Magnitude < math.huge) then return end
 if timestamp < (run.nextShotAt or 0) then return end
 local root = liveRoot(player)
 if not root then return end
 local origin = root.Position + Vector3.new(0, 1.5, 0)
 local offset = aim - origin
 if offset.Magnitude < .05 then return end
 run.nextShotAt = timestamp + Config.BlasterCooldown
 local direction = offset.Unit * Config.BlasterRange
 local params = RaycastParams.new()
 params.FilterType = Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances = {player.Character}
 local hit = workspace:Raycast(origin, direction, params)
 -- Only the round's registered drone service may grant damage or loot.
 local damaged = hit and damageDrone and damageDrone(player, hit.Instance, Config.BlasterDamage) or false
 return origin, hit and hit.Position or (origin + direction), damaged
end

function Combat.dash(player, run, timestamp)
 if timestamp < (run.nextDashAt or 0) then return false end
 local root = liveRoot(player)
 if not root then return false end
 local forward = root.CFrame.LookVector
 local flat = Vector3.new(forward.X, 0, forward.Z)
 if flat.Magnitude < .01 then return false end
 run.nextDashAt = timestamp + Config.DashCooldown
 local attachment = Instance.new("Attachment")
 attachment.Parent = root
 local mover = Instance.new("LinearVelocity")
 mover.Attachment0 = attachment
 mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
 mover.PrimaryTangentAxis = Vector3.xAxis
 mover.SecondaryTangentAxis = Vector3.zAxis
 mover.PlaneVelocity = Vector2.new(flat.Unit.X, flat.Unit.Z) * Config.DashSpeed
 mover.MaxForce = root.AssemblyMass * 800
 mover.Parent = attachment
 game:GetService("Debris"):AddItem(attachment, Config.DashDuration)
 return true
end

return Combat
