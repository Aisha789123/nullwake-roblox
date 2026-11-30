local staging = workspace:WaitForChild("Nullwake"):WaitForChild("Staging")
assert(not staging:FindFirstChild("Operations Wing"), "Operations wing already exists")
local wing = Instance.new("Model")
wing.Name = "Operations Wing"

local hull = Color3.fromRGB(34, 45, 68)
local steel = Color3.fromRGB(61, 77, 101)
local cyan = Color3.fromRGB(67, 242, 226)
local amber = Color3.fromRGB(255, 180, 105)
local slate = Color3.fromRGB(21, 34, 52)

local function part(name, position, size, color, material)
 local object = Instance.new("Part")
 object.Name = name
 object.Size = size
 object.Position = position
 object.Color = color
 object.Material = material or Enum.Material.Metal
 object.Anchored = true
 object.Parent = wing
 return object
end

local function display(name, x, z, title, copy, tint)
 local board = part(name, Vector3.new(x, 6.5, z), Vector3.new(20, 7, .6), slate)
 local gui = Instance.new("SurfaceGui")
 gui.Face = Enum.NormalId.Back
 gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
 gui.CanvasSize = Vector2.new(800, 260)
 gui.Parent = board
 local function line(text, y, height, font, color)
  local label = Instance.new("TextLabel")
  label.BackgroundTransparency = 1
  label.Position = UDim2.fromScale(.075, y)
  label.Size = UDim2.fromScale(.85, height)
  label.TextXAlignment = Enum.TextXAlignment.Left
  label.Font = font
  label.TextColor3 = color
  label.TextScaled = true
  label.Text = text
  label.Parent = gui
 end
 line(title, .13, .32, Enum.Font.GothamBold, tint)
 line(copy, .56, .17, Enum.Font.GothamMedium, Color3.fromRGB(201, 221, 234))
 part(name .. " header", Vector3.new(x, 10.1, z), Vector3.new(20, .22, .9), tint, Enum.Material.Neon)
end

display("Crew dispatch", -31, -16, "CREW DISPATCH", "INVITE  /  SELECT MODE  /  QUEUE", cyan)
display("Field guide", 31, 10, "FIELD TRAINING", "GUIDE  /  START TRAINING", amber)
for _, x in ipairs({-36, 36}) do
 local tint = x < 0 and cyan or amber
 part("Station platform", Vector3.new(x, .08, .5), Vector3.new(22, .16, 45), steel, Enum.Material.DiamondPlate)
 for _, z in ipairs({-15, 20}) do
  local desk = part("Equipment console", Vector3.new(x, 1.9, z), Vector3.new(16, 3.8, 4), hull)
  part("Console lip", desk.Position + Vector3.new(0, 1.65, 2.13), Vector3.new(13, .42, .25), tint, Enum.Material.Neon)
 end
 for _, z in ipairs({-24, -3, 18}) do
  local strip = part("Floor signal", Vector3.new(x > 0 and x - 12 or x + 12, .075, z),
   Vector3.new(.5, .15, 11), tint, Enum.Material.Neon)
  strip.CanCollide = false
 end
 for _, z in ipairs({-11, 12}) do
  local fixture = part("Overhead task light", Vector3.new(x, 12, z), Vector3.new(15, .28, .85), steel, Enum.Material.Neon)
  local light = Instance.new("SurfaceLight")
  light.Face = Enum.NormalId.Bottom
  light.Color = tint
  light.Range = 18
  light.Brightness = .85
  light.Angle = 105
  light.Parent = fixture
 end
 for _, z in ipairs({-1, 5, 11}) do
  part("Storage module", Vector3.new(x * 1.34, 2, z), Vector3.new(7, 4, 5.5), hull)
  part("Storage clasp", Vector3.new(x * 1.34 + (x < 0 and 3.6 or -3.6), 2.5, z),
   Vector3.new(.22, .42, 2.8), steel)
 end
end

local titleColumn = part("Drop route marker", Vector3.new(0, .13, 9), Vector3.new(13, .26, .8), cyan, Enum.Material.Neon)
titleColumn.CanCollide = false
wing.Parent = staging
return "Installed crew dispatch and field training stations"
