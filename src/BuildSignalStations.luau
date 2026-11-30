local world = workspace:WaitForChild("Nullwake")
assert(not world:FindFirstChild("Signal Stations"), "Signal stations already exist")
local stations = Instance.new("Folder")
stations.Name = "Signal Stations"

local function addPart(model, name, position, size, color, material)
 local part = Instance.new("Part")
 part.Name = name
 part.Size = size
 part.Position = position
 part.Color = color
 part.Material = material or Enum.Material.Metal
 part.Anchored = true
 part.Parent = model
 return part
end

local positions = {
 {name = "West Repeater", position = Vector3.new(-132, 0, 450)},
 {name = "East Repeater", position = Vector3.new(132, 0, 487)},
}

for _, station in ipairs(positions) do
 local model = Instance.new("Model")
 model.Name = station.name
 local anchor = station.position
 local steel = Color3.fromRGB(49, 59, 83)
 local violet = Color3.fromRGB(178, 131, 255)
 addPart(model, "Deck", anchor + Vector3.new(0, .15, 0), Vector3.new(18, .3, 12), steel, Enum.Material.DiamondPlate)
 addPart(model, "Antenna", anchor + Vector3.new(0, 5, 3), Vector3.new(1.4, 10, 1.4), steel)
 addPart(model, "Antenna ring", anchor + Vector3.new(0, 10.2, 3), Vector3.new(7, .5, 1.2), violet, Enum.Material.Neon)
 for _, x in ipairs({-7, 7}) do
  addPart(model, "Reflector", anchor + Vector3.new(x, .7, 0), Vector3.new(.6, 1.1, 10), violet, Enum.Material.Neon)
 end
 local console = addPart(model, "Console", anchor + Vector3.new(0, 2, 0), Vector3.new(4, 4, 3), steel)
 addPart(model, "Readout", anchor + Vector3.new(0, 3.1, -1.51), Vector3.new(2.6, .5, .12), violet, Enum.Material.Neon)
 local sign = Instance.new("BillboardGui")
 sign.Size = UDim2.fromOffset(178, 26)
 sign.StudsOffset = Vector3.new(0, 3, 0)
 sign.MaxDistance = 55
 sign.Parent = console
 local label = Instance.new("TextLabel")
 label.Size = UDim2.fromScale(1, 1)
 label.BackgroundColor3 = Color3.fromRGB(14, 24, 40)
 label.BackgroundTransparency = .16
 label.Font = Enum.Font.GothamBold
 label.TextColor3 = violet
 label.TextScaled = true
 label.Text = string.upper(station.name)
 label.Parent = sign
 model.Parent = stations
end

stations.Parent = world
return "Two signal repeaters installed"
