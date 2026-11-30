local root = Instance.new("Folder")
root.Name = "Nullwake"
root.Parent = workspace
local dark = Color3.fromRGB(22,31,47)
local steel = Color3.fromRGB(51,68,90)
local cyan = Color3.fromRGB(67,242,226)
local violet = Color3.fromRGB(167,106,255)
local amber = Color3.fromRGB(255,182,82)
local function folder(name)
 local f=Instance.new("Folder")
 f.Name=name
 f.Parent=root
 return f
end
local lobby=folder("Staging")
local field=folder("Meridian")
local loot=folder("Salvage")
local relays=folder("Relays")
local gates=folder("Gates")
local function part(parent,name,x,y,z,w,h,d,color,material)
 local p=Instance.new("Part")
 p.Name=name
 p.Anchored=true
 p.Size=Vector3.new(w,h,d)
 p.Position=Vector3.new(x,y,z)
 p.Color=color
 p.Material=material or Enum.Material.Metal
 p.TopSurface=Enum.SurfaceType.Smooth
 p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=parent
 return p
end
local function glow(parent,name,x,y,z,w,h,d,color)
 local p=part(parent,name,x,y,z,w,h,d,color,Enum.Material.Neon)
 p.CanCollide=false
 return p
end
local function sign(p,title,subtitle,color,face)
 local ui=Instance.new("SurfaceGui")
 ui.Face=face or Enum.NormalId.Front
 ui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
 ui.CanvasSize=Vector2.new(720,180)
 ui.Parent=p
 for i,label in ipairs({title,subtitle}) do
  local t=Instance.new("TextLabel")
  t.BackgroundTransparency=1
  t.Text=label
  t.TextColor3=i==1 and color or Color3.fromRGB(205,218,232)
  t.Font=i==1 and Enum.Font.GothamBold or Enum.Font.Gotham
  t.TextScaled=true
  t.Size=UDim2.fromScale(.94,i==1 and .5 or .25)
  t.Position=UDim2.fromScale(.03,i==1 and .12 or .64)
  t.Parent=ui
 end
end
local function portal(parent,name,x,z,color,sub)
 local base=part(parent,name,x,1,z,20,2,12,steel)
 for i=0,11 do
  local angle=math.pi*2*i/12
  local position=Vector3.new(x+math.cos(angle)*8,9+math.sin(angle)*8,z)
  local rib=part(parent,"Portal segment",position.X,position.Y,position.Z,3,4.5,3,steel)
  rib.CFrame=CFrame.new(position)*CFrame.Angles(0,0,angle)
  local strip=glow(parent,"Conduit",position.X,position.Y,position.Z-1.6,1,3.9,.3,color)
  strip.CFrame=CFrame.new(strip.Position)*CFrame.Angles(0,0,angle)
 end
 local surface=glow(parent,"Portal membrane",x,9,z,13,13,.3,color)
 surface.Shape=Enum.PartType.Cylinder
 surface.Size=Vector3.new(.3,13,13)
 surface.CFrame=CFrame.new(surface.Position)*CFrame.Angles(0,math.pi/2,0)
 surface.Transparency=.62
 sign(part(parent,"Gate signage",x,19,z,24,4,1,dark),name,sub,color,z==606 and Enum.NormalId.Front or Enum.NormalId.Back)
 return base
end
part(lobby,"Staging deck",0,-1,0,112,2,80,dark)
for _,x in ipairs({-54,54}) do
 part(lobby,"Observation bulkhead",x,6,0,2,14,80,steel)
 glow(lobby,"Light strip",x,8,0,2.1,.4,78,cyan)
end
part(lobby,"Hangar wall",0,7,39,112,16,2,steel)
part(lobby,"Hangar wall",0,7,-39,112,16,2,steel)
for x=-45,45,15 do
 part(lobby,"Support rib",x,8,37,2,16,4,dark)
 part(lobby,"Ceiling truss",x,16,0,2,2,78,steel)
end
for _,x in ipairs({-12,12}) do glow(lobby,"Runway",x,.08,4,.3,.12,57,cyan) end
local spawn=Instance.new("SpawnLocation")
spawn.Name="StagingSpawn"
spawn.Transparency=1
spawn.CanCollide=false
spawn.Anchored=true
spawn.Position=Vector3.new(0,1,23)
spawn.Parent=lobby
portal(lobby,"NULLWAKE",0,-22,cyan,"MERIDIAN ARRAY  /  EXPEDITION 01")
local deck=part(lobby,"Briefing screen",26,6,-11,23,8,1,dark)
sign(deck,"FLIGHT OPERATIONS","ENTER. DISCOVER. SURVIVE. ESCAPE.",cyan,Enum.NormalId.Back)
part(field,"Array foundation",0,-1,480,340,2,308,dark,Enum.Material.Slate)
for _,x in ipairs({-169,169}) do
 part(field,"Perimeter",x,5,480,2,12,308,steel)
 glow(field,"Perimeter lighting",x,8,480,2.1,.28,304,violet)
end
for _,z in ipairs({327,633}) do part(field,"Perimeter",0,5,z,340,12,2,steel) end
for i=-6,6 do
 local z=480+i*22
 for _,x in ipairs({-17,17,-119,119}) do
  glow(field,"Route marker",x,.07,z,.45,.1,10,math.abs(x)==17 and amber or cyan)
 end
end
for i,site in ipairs({{-85,390,"01  SPECTROMETRY"},{85,390,"02  TELEMETRY"},{-85,480,"03  ARCHIVE"},{85,480,"04  ARRIVAL CONTROL"},{-85,570,"05  RESONANCE"},{85,570,"06  CRYOGENICS"}}) do
 local x,z,name=table.unpack(site)
 local accent=i%2==0 and violet or cyan
 part(field,"Lab decking",x,.04,z,60,.08,48,steel,Enum.Material.DiamondPlate)
 part(field,"Cantilever roof",x,15,z,65,2,53,steel)
 part(field,"Rear bulkhead",x,7,z+23,60,14,2,dark)
 for _,side in ipairs({-1,1}) do
  part(field,"Side wall",x+side*29,7,z,2,14,48,dark)
  part(field,"Entrance pier",x+side*21,7,z-23,15,14,2,steel)
  glow(field,"Lab entrance trim",x+side*13,7,z-24,.3,13,.35,accent)
  for _,off in ipairs({-14,0,14}) do part(field,"Structural fin",x+side*31,8,z+off,5,16,2,steel) end
 end
 sign(part(field,"Lab sign",x,12,z-24,26,4,1,dark),name,"MERIDIAN ARRAY",accent)
 for _,off in ipairs({-17,17}) do
  part(field,"Instrument bench",x+off,2,z+10,11,4,6,dark)
  glow(field,"Instrument display",x+off,4.2,z+10,8,.2,3,accent)
  glow(field,"Ceiling fixture",x+off,13.8,z,2,.2,31,accent)
 end
 if i<=3 then glow(relays,"Relay "..i,x+18,2.5,z-4,3,5,3,amber).CanCollide=true end
 for j=1,5 do
  local crystal=glow(loot,"Crystal",x+(j-3)*8,2,z+(j%2==0 and -11 or 4),2.2,3.2,2.2,accent)
  crystal.CFrame*=CFrame.Angles(0,math.rad(j*19),math.rad(16))
 end
end
for i=0,11 do
 local a=i*math.pi/6
 local x,z=math.cos(a)*29,480+math.sin(a)*29
 local p=part(field,"Reactor pylon",x,11,z,4,22,4,steel)
 p.CFrame*=CFrame.Angles(0,-a,0)
 glow(field,"Reactor signal",x,22.4,z,4,.45,4,amber)
end
part(field,"Vault plinth",0,1,480,17,2,17,steel)
for i=-1,1 do
 glow(loot,"Artifact",i*4,3.6,480,2.4,3,2.4,amber).Shape=Enum.PartType.Ball
end
portal(gates,"NORTH GATE",0,354,cyan,"EXTRACTION")
portal(gates,"SOUTH GATE",0,606,violet,"EXTRACTION")
for _,z in ipairs({354,606}) do
 for _,x in ipairs({-34,34}) do
  part(field,"Gate barricade",x,2,z,12,4,4,steel)
  glow(field,"Gate marker",x,4.1,z,11,.2,3,cyan)
 end
end
for _,name in ipairs({"Baseplate","SpawnLocation"}) do
 local old=workspace:FindFirstChild(name)
 if old and old:IsA("BasePart") then
  old.Transparency=1
  old.CanCollide=false
  if old:IsA("SpawnLocation") then
   old.Enabled=false
   for _,child in old:GetChildren() do if child:IsA("Decal") then child.Transparency=1 end end
  end
 end
end
local lighting=game:GetService("Lighting")
lighting.ClockTime=17.2
lighting.Brightness=2.4
lighting.ExposureCompensation=.2
lighting.Ambient=Color3.fromRGB(127,137,166)
lighting.OutdoorAmbient=Color3.fromRGB(120,130,155)
local atmosphere=Instance.new("Atmosphere")
atmosphere.Name="NullwakeHaze"
atmosphere.Density=.25
atmosphere.Color=Color3.fromRGB(125,150,187)
atmosphere.Decay=Color3.fromRGB(85,67,122)
atmosphere.Parent=lighting
local bloom=Instance.new("BloomEffect")
bloom.Name="NullwakeBloom"
bloom.Intensity=.3
bloom.Size=24
bloom.Threshold=1.18
bloom.Parent=lighting
workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(25,24,32),Vector3.new(0,7,-20))
return #root:GetDescendants()
