local Artifacts = {}
Artifacts.catalog = {
 {id = "phaseLens", name = "Phase Lens", value = 35, color = Color3.fromRGB(91, 233, 255)},
 {id = "signalArchive", name = "Signal Archive", value = 45, color = Color3.fromRGB(182, 136, 255)},
 {id = "fluxCompass", name = "Flux Compass", value = 90, color = Color3.fromRGB(255, 197, 89)},
}

function Artifacts.sculpt(parent, definition, pivot, scale)
 local model = Instance.new("Model")
 model.Name = definition.name
 local color = definition.color
 local shell = Color3.fromRGB(46, 60, 84)
 local function part(name, size, offset, material, tint, shape)
  local p = Instance.new("Part")
  p.Name = name
  p.Size = size * scale
  p.CFrame = pivot * (CFrame.new(offset.Position * scale) * offset.Rotation)
  p.Anchored = true
  p.CanCollide = false
  p.CanTouch = false
  p.CanQuery = false
  p.Material = material
  p.Color = tint
  if shape then p.Shape = shape end
  p.Parent = model
  return p
 end
 if definition.id == "phaseLens" then
  local glass = part("Lens", Vector3.new(.45, 2.7, 2.7), CFrame.Angles(0, math.pi / 2, 0), Enum.Material.Neon, color, Enum.PartType.Cylinder)
  glass.Transparency = .12
  for index = 0, 7 do
   local angle = index * math.pi / 4
   part("Lens mount", Vector3.new(1.05, .34, .72), CFrame.Angles(0, 0, angle) * CFrame.new(0, 1.52, 0), Enum.Material.Metal, shell)
  end
 elseif definition.id == "signalArchive" then
  local tilt = CFrame.Angles(.3, .5, math.pi / 4)
  part("Archive housing", Vector3.new(1.92, 1.92, 1.92), tilt, Enum.Material.Metal, shell)
  for _, y in ipairs({-.61, 0, .61}) do
   part("Memory band", Vector3.new(2.07, .19, 2.07), tilt * CFrame.new(0, y, 0), Enum.Material.Neon, color)
  end
 else
  for index = 0, 5 do
   local angle = index * math.pi / 3
   part("Compass crown", Vector3.new(1.7, .23, .42), CFrame.Angles(0, 0, angle) * CFrame.new(0, 1.66, 0), Enum.Material.Neon, color)
  end
  part("Compass core", Vector3.new(.8, 2.8, .8), CFrame.Angles(0, 0, -.38), Enum.Material.Neon, color)
  local point = part("Compass needle point", Vector3.new(1.05, 1.15, .34),
   CFrame.Angles(0, 0, -.38) * CFrame.new(0, 1.08, .3), Enum.Material.Neon, Color3.fromRGB(255, 242, 188))
  point.Shape = Enum.PartType.Wedge
  part("Gyroscope mount", Vector3.new(2.9, .18, .24), CFrame.Angles(0, 0, -.38), Enum.Material.Metal, shell)
 end
 model.Parent = parent
 return model
end

function Artifacts.stage(world)
 local staging = Instance.new("Folder")
 staging.Name = "Crew Collection"
 staging.Parent = world.Staging

 local function build(parent, name, size, position, color, neon)
  local part = Instance.new("Part")
  part.Name = name
  part.Size = size
  part.Position = position
  part.Anchored = true
  part.Color = color
  part.Material = neon and Enum.Material.Neon or Enum.Material.Metal
  part.CanCollide = false
  part.CanTouch = false
  part.Parent = parent
  return part
 end
 local hull = Color3.fromRGB(25, 40, 59)
 local aqua = Color3.fromRGB(91, 233, 255)
 local gold = Color3.fromRGB(255, 197, 89)
 local function placard(part, lines, face, tint)
  local gui = Instance.new("SurfaceGui")
  gui.Face = face
  gui.CanvasSize = Vector2.new(640, 130)
  gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
  gui.Parent = part
  local label = Instance.new("TextLabel")
  label.Text = lines
  label.TextColor3 = tint
  label.TextScaled = true
  label.Font = Enum.Font.GothamBold
  label.Size = UDim2.fromScale(.94, .88)
  label.Position = UDim2.fromScale(.03, .06)
  label.BackgroundTransparency = 1
  label.Parent = gui
  return label
 end
 local gallery = build(staging, "Collection sign", Vector3.new(38, 4, .45), Vector3.new(35, 7.6, 34), hull)
 placard(gallery, "CREW COLLECTION   /   INVENTORY → DISPLAY FAVORITE", Enum.NormalId.Front, aqua)
 local stands = {}
 for index = 1, 8 do
  local x = 35 + (index - 4.5) * 4.9
  local stand = build(staging, "Display " .. index, Vector3.new(4.5, 2.2, 3.2), Vector3.new(x, 1.1, 33), hull)
  build(staging, "Display edge", Vector3.new(4.4, .17, .24), Vector3.new(x, 2.17, 31.32), aqua, true)
  local label = placard(stand, "", Enum.NormalId.Front, aqua)
  stands[index] = {point = CFrame.new(x, 3.9, 33), label = label}
 end

 local meridian = world.Meridian
 local vault = Instance.new("Folder")
 vault.Name = "Vault Approach"
 vault.Parent = meridian
 local vaultSign = build(vault, "Vault operation sign", Vector3.new(29, 4, .4), Vector3.new(0, 11, 448), hull)
 local vaultText = placard(vaultSign, "REACTOR VAULT  /  FLUX COMPASS", Enum.NormalId.Front, gold)
 local laneSign = build(vault, "Drop choices", Vector3.new(28, 4, .4), Vector3.new(0, 8, 424), hull)
 placard(laneSign, "SALVAGE ←    |    VAULT ↑    |    → SALVAGE", Enum.NormalId.Back, aqua)
 local beacons = {}
 for _, x in ipairs({-4, 4}) do
  for _, z in ipairs({441, 449, 457, 465}) do
   table.insert(beacons, build(vault, "Vault lane signal", Vector3.new(.45, .16, 5), Vector3.new(x, .18, z), gold, true))
  end
 end
 local caches = {}
 for _, x in ipairs({-22, -13, 13, 22}) do
  build(vault, "Salvage pallet", Vector3.new(5, .7, 3.2), Vector3.new(x, .35, 428), hull)
  local crystal = build(world.Salvage, "Crystal", Vector3.new(1.4, 2.75, 1.4), Vector3.new(x, 2, 428), aqua, true)
  crystal.CFrame *= CFrame.Angles(0, .6, .29)
  crystal:SetAttribute("DropCache", true)
  table.insert(caches, crystal)
 end
 return stands, vaultText, beacons, caches
end

return Artifacts
