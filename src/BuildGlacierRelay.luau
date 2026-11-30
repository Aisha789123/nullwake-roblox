local world = workspace:WaitForChild("Nullwake")
assert(not world:FindFirstChild("Glacier Relay"), "Glacier Relay already exists")
local glacier = Instance.new("Model")
glacier.Name = "Glacier Relay"
local function folder(name)
 local object = Instance.new("Folder")
 object.Name = name
 object.Parent = glacier
 return object
end
local terrain = folder("Terrain")
local salvage = folder("Salvage")
local relays = folder("Relays")
local gates = folder("Gates")
local stations = folder("Signal Stations")
local ice = Color3.fromRGB(122, 170, 208)
local snow = Color3.fromRGB(196, 222, 238)
local hull = Color3.fromRGB(44, 59, 76)
local orange = Color3.fromRGB(255, 114, 70)
local cyan = Color3.fromRGB(89, 232, 243)
local violet = Color3.fromRGB(182, 125, 251)
local origin = Vector3.new(450, 0, 480)

local function part(parent, name, x, y, z, sx, sy, sz, color, material)
 local object = Instance.new("Part")
 object.Name = name
 object.Size = Vector3.new(sx, sy, sz)
 object.Position = origin + Vector3.new(x, y, z)
 object.Color = color
 object.Material = material or Enum.Material.Metal
 object.Anchored = true
 object.Parent = parent
 return object
end

local function light(parent, name, x, y, z, sx, sy, sz, color)
 local object = part(parent, name, x, y, z, sx, sy, sz, color, Enum.Material.Neon)
 object.CanCollide = false
 return object
end

local function sign(object, title, color, face)
 local gui = Instance.new("SurfaceGui")
 gui.Face = face
 gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
 gui.CanvasSize = Vector2.new(700, 120)
 gui.Parent = object
 local label = Instance.new("TextLabel")
 label.Size = UDim2.fromScale(.9, .85)
 label.Position = UDim2.fromScale(.05, .07)
 label.BackgroundTransparency = 1
 label.TextColor3 = color
 label.Font = Enum.Font.GothamBold
 label.TextScaled = true
 label.Text = title
 label.Parent = gui
end

part(terrain, "Packed ice shelf", 0, -2, 0, 230, 4, 258, snow, Enum.Material.Snow)
local random = Random.new(306)
for _, side in ipairs({-1, 1}) do
 part(terrain, "Glacial fault wall", side * 112, 8, 0, 6, 16, 258, ice, Enum.Material.Glacier)
 for z = -116, 116, 12 do
  local width = random:NextNumber(7, 16)
  local height = random:NextNumber(9, 30)
  local pillar = part(terrain, "Ice fracture", side * random:NextNumber(97, 110), height * .45, z, width, height, 10, ice, Enum.Material.Glacier)
  pillar.CFrame *= CFrame.Angles(0, random:NextNumber(-.4, .4), side * random:NextNumber(.08, .28))
  local snowCap = part(terrain, "Snow crust", side * random:NextNumber(98, 107), height * .4, z + 3, 8, height * .4, 8, snow, Enum.Material.Snow)
  snowCap.CFrame *= CFrame.Angles(0, 0, side * .21)
 end
end
for _, z in ipairs({-129, 129}) do
 part(terrain, "Glacial fault closure", 0, 7, z, 229, 14, 3, ice, Enum.Material.Glacier)
end

for _, z in ipairs({-115,-95,-70,-35,0,35,70,95,115}) do
 for _, x in ipairs({-20,20}) do
  light(terrain, "Crevasse warning", x, .09, z, 1, .17, 11, orange)
 end
end
part(terrain, "Central trough", 0, .05, 0, 37, .1, 176, ice, Enum.Material.Ice)

local bunkers = {
 {x=-57,z=-64,name="01 / GEOPHYSICS"},
 {x=57,z=-51,name="02 / SEISMIC WATCH"},
 {x=-65,z=38,name="03 / SAMPLE STORAGE"},
 {x=61,z=64,name="04 / WINTER OPERATIONS"},
}
for index, site in ipairs(bunkers) do
 local x,z=site.x,site.z
 local accent = index % 2 == 0 and orange or cyan
 part(terrain, "Raised raft", x, .15, z, 46, .3, 37, hull, Enum.Material.DiamondPlate)
 for _, side in ipairs({-1, 1}) do
  local rib = part(terrain, "Shelter side", x + side*20, 5, z, 2, 10, 33, hull)
  part(terrain, "Storm brace", x+side*22, 5, z-7, 2.5, 10, 5, hull).CFrame = rib.CFrame * CFrame.new(side*2,0,-7) * CFrame.Angles(0,0,side*.19)
  part(terrain, "Entrance flank", x+side*15, 5, z-16, 11, 10, 2, hull)
  light(terrain, "Entrance tracer", x+side*9.5, 4.8, z-17, .22, 8.5, .3, accent)
 end
 part(terrain, "Insulated ceiling", x, 11, z, 45, 2, 35, hull)
 part(terrain, "Snow-covered roof", x, 12.1, z, 39, .75, 30, snow, Enum.Material.Snow)
 part(terrain, "Shelter back", x, 5, z+16, 41, 10, 2, hull)
 sign(part(terrain, "Shelter directory", x, 9, z-17, 19, 2.5, .45, hull), site.name, accent, Enum.NormalId.Front)
 for _, off in ipairs({-12,12}) do
  part(terrain, "Sample bench", x+off, 1.3, z+7, 9, 2.6, 5, hull)
  light(terrain, "Sample bench display", x+off, 2.65, z+7, 6, .15, 1.5, accent)
 end
 for item = 1, 5 do
  local crystal = light(salvage, "Crystal", x+(item-3)*6, 2.2, z+(item%2==0 and -5 or 3), 1.75, 3.3, 1.75, cyan)
  crystal.CFrame *= CFrame.Angles(0, item*.32, .22)
 end
 if index <= 3 then light(relays, "Relay " .. index, x, 2.6, z+9, 3.5, 5, 3.5, orange) end
end

part(terrain, "Meteorological vault", 0, 1, 0, 17, 2, 16, hull)
for x=-5,5,5 do
 local artifact=light(salvage, "Artifact", x, 4, 0, 2.7, 2.7, 2.7, violet)
 artifact.Shape=Enum.PartType.Ball
end
for _, x in ipairs({-16,16}) do
 part(terrain, "Cryogenic pylon", x, 12, 0, 4, 24, 4, hull)
 light(terrain, "Reactor signal", x, 24.2, 0, 4.5, .55, 4.5, orange)
end
part(terrain, "Cryogenic beam", 0, 21, 0, 31, 2, 3, hull)
sign(part(terrain, "Vault sign", 0, 16, -2, 24, 3, .5, hull), "CRYOGENIC VAULT", cyan, Enum.NormalId.Front)

for _, z in ipairs({-110,110}) do
 local north = z < 0
 local name = north and "NORTH GATE" or "SOUTH GATE"
 local tint = north and cyan or violet
 part(gates, name, 0, 1, z, 16, 2, 11, hull)
 for side=-1,1,2 do
  part(gates, "Gate flange", side*7, 6, z, 2.8, 12, 3, hull)
  light(gates, "Gate filament", side*5.9, 6.5, z-.4, .4, 10, 2.8, tint)
 end
 part(gates, "Gate lintel", 0, 12, z, 17, 2, 3, hull)
 local membrane=light(gates, "Overloaded membrane", 0, 6.4, z, 11.4, 9, .24, tint)
 membrane.Transparency=.6
 sign(part(gates, "Gate name", 0, 14.5, z, 20, 3.8, .45, hull), name, tint,
  north and Enum.NormalId.Back or Enum.NormalId.Front)
end

for _, site in ipairs({{name="West Repeater",x=-75,z=-7},{name="East Repeater",x=78,z=4}}) do
 local station=Instance.new("Model")
 station.Name=site.name
 part(station, "Repeater deck",site.x,.2,site.z,14,.4,12,hull,Enum.Material.DiamondPlate)
 part(station, "Antenna",site.x,6,site.z+3,1.1,12,1.1,hull)
 light(station,"Signal arm",site.x,11.9,site.z+3,6,.42,1,violet)
 part(station,"Console",site.x,2.4,site.z,4,4.8,3,hull)
 sign(part(station,"Station plate",site.x,4.4,site.z+1.55,4.2,1,.2,hull),string.upper(site.name),violet,Enum.NormalId.Back)
 station.Parent=stations
end

glacier.Parent=world
return "Glacier Relay installed (" .. #glacier:GetDescendants() .. " objects)"
