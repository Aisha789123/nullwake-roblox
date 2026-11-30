local world = workspace:WaitForChild("Nullwake")
assert(not world:FindFirstChild("Training"), "Training deck already exists")
local deck = Instance.new("Model")
deck.Name = "Training"
local steel = Color3.fromRGB(43, 60, 79)
local dark = Color3.fromRGB(21, 31, 47)
local teal = Color3.fromRGB(67, 242, 226)
local function part(name, position, size, color, material)
 local object = Instance.new("Part")
 object.Name = name
 object.Anchored = true
 object.Position = position
 object.Size = size
 object.Color = color
 object.Material = material or Enum.Material.Metal
 object.Parent = deck
 return object
end
part("Practice deck", Vector3.new(0,-1,-105), Vector3.new(46,2,68), dark, Enum.Material.DiamondPlate)
for _, x in ipairs({-23, 23}) do
 part("Bulkhead", Vector3.new(x,5,-105), Vector3.new(2,10,68), steel)
 local rail = part("Guide rail", Vector3.new(x * .55,.1,-105), Vector3.new(.3,.2,65), teal, Enum.Material.Neon)
 rail.CanCollide = false
end
for _, z in ipairs({-139,-71}) do
 part("End wall", Vector3.new(0,5,z), Vector3.new(46,10,2), steel)
end
for _, z in ipairs({-80,-100,-120,-135}) do
 part("Ceiling rib", Vector3.new(0,11,z), Vector3.new(46,1,2), steel)
end
local sample = part("Practice sample", Vector3.new(0,3,-100), Vector3.new(2,3,2), teal, Enum.Material.Neon)
sample.CanCollide = false
sample.CFrame *= CFrame.Angles(0,0,math.rad(18))
part("Sample plinth", Vector3.new(0,1,-100), Vector3.new(6,2,6), steel)
part("Practice extraction", Vector3.new(0,3,-126), Vector3.new(4,6,3), steel)
part("Gate glow", Vector3.new(0,6.1,-126), Vector3.new(14,.5,2), teal, Enum.Material.Neon)
local sign = part("Training signage", Vector3.new(0,9,-128), Vector3.new(24,3,.8), dark)
local surface = Instance.new("SurfaceGui", sign)
surface.Face = Enum.NormalId.Back
local label = Instance.new("TextLabel", surface)
label.BackgroundTransparency = 1
label.Size = UDim2.fromScale(1,1)
label.Text = "SIMULATION  /  PRACTICE EXTRACTION"
label.Font = Enum.Font.GothamBold
label.TextColor3 = teal
label.TextScaled = true
deck.Parent = world
return "Training deck installed"
