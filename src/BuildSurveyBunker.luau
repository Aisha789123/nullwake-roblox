local root = workspace:WaitForChild("Nullwake")
assert(not root:FindFirstChild("Survey Bunker"), "Survey Bunker already exists")
local bunker = Instance.new("Model")
bunker.Name = "Survey Bunker"
local metal = Color3.fromRGB(45, 52, 67)
local trim = Color3.fromRGB(255, 163, 77)
local function buildPart(name, position, size, color, material)
 local part = Instance.new("Part")
 part.Name = name
 part.Anchored = true
 part.Position = position
 part.Size = size
 part.Color = color
 part.Material = material or Enum.Material.Metal
 part.Parent = bunker
 return part
end
buildPart("Survey platform", Vector3.new(139, .2, 518), Vector3.new(25, .4, 32), metal, Enum.Material.DiamondPlate)
buildPart("Eastern blast wall", Vector3.new(153, 5, 518), Vector3.new(2, 10, 29), metal)
buildPart("Western blast wall", Vector3.new(125, 5, 518), Vector3.new(2, 10, 29), metal)
buildPart("Bunker back", Vector3.new(139, 5, 532), Vector3.new(28, 10, 2), metal)
buildPart("Bunker roof", Vector3.new(139, 10.5, 520), Vector3.new(31, 1, 32), metal)
for _, x in ipairs({128, 150}) do
 buildPart("Entry cheek", Vector3.new(x, 5, 504), Vector3.new(7, 10, 2), metal)
 buildPart("Amber guide", Vector3.new(x == 128 and 132 or 146, .5, 499), Vector3.new(.35, .15, 12), trim, Enum.Material.Neon)
end
local header = buildPart("Survey bunker sign", Vector3.new(139, 8.4, 503), Vector3.new(14, 2.5, .5), metal)
local surface = Instance.new("SurfaceGui")
surface.Face = Enum.NormalId.Front
surface.Parent = header
local text = Instance.new("TextLabel")
text.Size = UDim2.fromScale(1, 1)
text.BackgroundTransparency = 1
text.TextColor3 = trim
text.Font = Enum.Font.GothamBold
text.TextScaled = true
text.Text = "SURVEY BUNKER"
text.Parent = surface
for _, x in ipairs({133, 145}) do
 buildPart("Sample rack", Vector3.new(x, 1.4, 523), Vector3.new(5, 2.5, 7), metal)
 local crystal = buildPart("Crystal", Vector3.new(x, 3.8, 523), Vector3.new(2.2, 3.2, 2.2), trim, Enum.Material.Neon)
 crystal.CFrame *= CFrame.Angles(0, math.rad(24), math.rad(14))
 crystal.CanCollide = false
 crystal:SetAttribute("CacheSalvage", true)
end
local fixture = buildPart("Bunker luminaire", Vector3.new(139, 9.8, 516), Vector3.new(16, .2, 1), trim, Enum.Material.Neon)
local light = Instance.new("PointLight")
light.Color = trim
light.Range = 22
light.Brightness = 1.3
light.Parent = fixture
bunker.Parent = root
return "Survey Bunker installed"
