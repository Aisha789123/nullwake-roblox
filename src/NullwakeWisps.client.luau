local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Actions = game:GetService("ContextActionService")
local Input = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Wisps = require(Storage:WaitForChild("NullwakeWisps"))
local player = Players.LocalPlayer
local remote = Storage:WaitForChild("NullwakeAction")
local gui = Instance.new("ScreenGui")
gui.Name = "NullwakeWispCollection"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5
gui.Parent = player:WaitForChild("PlayerGui")

local function label(class, name, size, pos, parent)
 local item = Instance.new(class)
 item.Name, item.Size, item.Position = name, size, pos
 item.Text = name
 item.Font = Enum.Font.GothamBold
 item.TextSize = 14
 item.TextWrapped = true
 item.TextColor3 = Color3.fromRGB(228, 245, 255)
 item.BackgroundColor3 = Color3.fromRGB(19, 34, 52)
 item.Parent = parent
 Instance.new("UICorner", item).CornerRadius = UDim.new(0, 7)
 return item
end

local Config = require(Storage:WaitForChild("NullwakeConfig"))
local dailyButton = label("TextButton", "Daily", UDim2.fromOffset(93, 42), UDim2.new(1, -105, 0, 60), gui)
local dailyPanel = label("TextLabel", "", UDim2.new(.75, 0, 0, 164), UDim2.fromScale(.5, .47), gui)
dailyPanel.Name = "DailyGoals"
dailyPanel.AnchorPoint = Vector2.new(.5, .5)
dailyPanel.Visible = false
local function drawDaily()
 local valid, counts = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("NW_WispDaily") or "{}")
 if not valid then counts = {} end
 local lines = {"LOGIN STREAK  " .. (player:GetAttribute("NW_WispLoginStreak") or 0) .. " / " .. Config.LoginCycle}
 for _, item in ipairs({{"drones", "Destroy drones"}, {"extracts", "Extract"}, {"rareWisps", "Extract a Rare or better Wisp"}}) do
  local goal = Config.DailyGoals[item[1]]
  local done = counts[item[1]] or 0
  table.insert(lines, string.format("%s  %d/%d  ·  %s", item[2], done, goal.target,
   done >= goal.target and "Paid" or ("+" .. goal.credits .. " credits")))
 end
 table.insert(lines, "Day 7: Rare or better Wisp")
 dailyPanel.Text = table.concat(lines, "\n")
end

local open = label("TextButton", "Wisps", UDim2.fromOffset(93, 42), UDim2.new(1, -105, 0, 12), gui)
local carried = label("TextLabel", "WISPS  0", UDim2.fromOffset(93, 32), UDim2.new(1, -105, 0, 12), gui)
local grid = Instance.new("ScrollingFrame")
grid.Name = "Collection"
grid.Size = UDim2.new(.86, 0, .56, 0)
grid.Position = UDim2.fromScale(.5, .47)
grid.AnchorPoint = Vector2.new(.5, .5)
grid.BackgroundColor3 = Color3.fromRGB(12, 24, 39)
grid.CanvasSize = UDim2.new()
grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
grid.Visible = false
grid.Parent = gui
local layout = Instance.new("UIGridLayout")
layout.CellSize = UDim2.new(.31, 0, 0, 54)
layout.CellPadding = UDim2.new(.018, 0, 0, 6)
layout.Parent = grid
local indexButton = label("TextButton", "Wisp Index", UDim2.fromOffset(93, 42), UDim2.new(1, -105, 0, 108), gui)
local indexPanel = Instance.new("Frame")
indexPanel.Name = "WispIndex"
indexPanel.Size = UDim2.new(.86, 0, .66, 0)
indexPanel.Position = UDim2.fromScale(.5, .47)
indexPanel.AnchorPoint = Vector2.new(.5, .5)
indexPanel.BackgroundColor3 = Color3.fromRGB(12, 24, 39)
indexPanel.Visible = false
indexPanel.Parent = gui
local indexSize = Instance.new("UISizeConstraint")
indexSize.MaxSize = Vector2.new(560, 460)
indexSize.Parent = indexPanel
Instance.new("UICorner", indexPanel).CornerRadius = UDim.new(0, 9)
local indexed = label("TextLabel", "Discovered", UDim2.new(1, -64, 0, 40), UDim2.fromOffset(5, 5), indexPanel)
local closeIndex = label("TextButton", "Close", UDim2.fromOffset(51, 40), UDim2.new(1, -56, 0, 5), indexPanel)
local speciesList = Instance.new("ScrollingFrame")
speciesList.Name = "Species"
speciesList.Size = UDim2.new(1, -12, 1, -54)
speciesList.Position = UDim2.fromOffset(6, 48)
speciesList.BackgroundTransparency = 1
speciesList.BorderSizePixel = 0
speciesList.CanvasSize = UDim2.new()
speciesList.AutomaticCanvasSize = Enum.AutomaticSize.Y
speciesList.ScrollingDirection = Enum.ScrollingDirection.Y
speciesList.ScrollBarThickness = 4
speciesList.Parent = indexPanel
local speciesLayout = Instance.new("UIGridLayout")
speciesLayout.CellSize = UDim2.new(.48, 0, 0, 59)
speciesLayout.CellPadding = UDim2.new(.025, 0, 0, 6)
speciesLayout.FillDirectionMaxCells = 2
speciesLayout.SortOrder = Enum.SortOrder.LayoutOrder
speciesLayout.Parent = speciesList
local indexTiles = {}
for position, info in ipairs(Wisps.species) do
 local tile = label("TextLabel", info.id, UDim2.new(), UDim2.new(), speciesList)
 tile.LayoutOrder = position
 tile.TextColor3 = Wisps.rarityColor(info.rarity)
 indexTiles[info.id] = tile
end

local function drawIndex()
 local valid, collection = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("NW_WispCollection") or "{}")
 if not valid or type(collection) ~= "table" then collection = {} end
 local discovered, shinySpecies = 0, 0
 for _, info in ipairs(Wisps.species) do
  local regular = collection[info.id] or 0
  local shiny = collection[info.id .. ":shiny"] or 0
  local tile = indexTiles[info.id]
  if regular + shiny > 0 then
   discovered += 1
   tile.Text = info.name .. " ×" .. (regular + shiny) .. "\n" .. Wisps.rarityNames[info.rarity]
   if shiny > 0 then
    shinySpecies += 1
    tile.Text ..= " · Shiny ×" .. shiny
   end
  else
   local lead = info.rarity < 3 and "Scout or Swarmer" or "Vault or Elite"
   tile.Text = "??? · " .. Wisps.rarityNames[info.rarity] .. "\n" .. lead
  end
 end
 indexed.Text = string.format("WISP INDEX  %d/%d  ·  SHINY %d", discovered, #Wisps.species, shinySpecies)
end

local notice = label("TextLabel", "", UDim2.new(.8, 0, 0, 58), UDim2.fromScale(.5, .07), gui)
notice.AnchorPoint = Vector2.new(.5, 0)
notice.Visible = false
local chime = Instance.new("Sound")
chime.Name = "WispCue"
chime.SoundId = Config.FeedbackAsset
chime.Volume = .32
chime.Parent = gui

local function redraw()
 local selected = GuiService.SelectedObject
 local selectedName = selected and selected:IsDescendantOf(grid) and selected.Name
 open.NextSelectionRight = nil
 for _, child in grid:GetChildren() do
  if child:IsA("GuiObject") then child.Parent = nil end
 end
 local raw = player:GetAttribute("NW_WispCollection")
 local valid, collection = pcall(HttpService.JSONDecode, HttpService, raw or "{}")
 if not valid then return end
 local _, stars = pcall(HttpService.JSONDecode, HttpService, player:GetAttribute("NW_WispStars") or "{}")
 if type(stars) ~= "table" then stars = {} end
 local keys = {}
 for key in pairs(collection) do table.insert(keys, key) end
 table.sort(keys)
 if #keys == 0 then label("TextLabel", "Extract with a Wisp Core", UDim2.new(), UDim2.new(), grid) end
 for _, key in ipairs(keys) do
  local info, shiny = Wisps.describe(key)
  if info then
   local equipped = player:GetAttribute("NW_EquippedWisp") == key
   local text = (shiny and "Shiny " or "") .. info.name .. " ×" .. collection[key]
   local tile = label("TextButton", text .. "\n" .. (equipped and "Equipped" or Wisps.rarityNames[info.rarity]), UDim2.new(), UDim2.new(), grid)
   tile.Name = "Equip_" .. key
   tile.TextColor3 = Wisps.rarityColor(info.rarity)
   if not open.NextSelectionRight then
    open.NextSelectionRight = tile
    tile.NextSelectionUp = open
   end
   local current = stars[key] or 0
   if current > 0 then tile.Text ..= "  " .. string.rep("★", current) end
   tile.Activated:Connect(function() remote:FireServer("EquipWisp", key) end)
   if collection[key] >= 3 and current < 3 then
    local fuse = label("TextButton", "Fuse 3 " .. info.name .. "\nEarn ★", UDim2.new(), UDim2.new(), grid)
    fuse.Name = "Fuse_" .. key
    tile.NextSelectionRight = fuse
    fuse.NextSelectionLeft = tile
    fuse.Activated:Connect(function()
     remote:FireServer("FuseWisp", {id = key, stars = current})
    end)
   end
  end
 end
 if Input.GamepadEnabled and selectedName then
  GuiService.SelectedObject = grid:FindFirstChild(selectedName) or open.NextSelectionRight or open
 end
end

grid:GetPropertyChangedSignal("Visible"):Connect(function()
 if grid.Visible then
  redraw()
  if Input.GamepadEnabled then GuiService.SelectedObject = open.NextSelectionRight or open end
 else
  open.NextSelectionRight = nil
 end
end)

local function status()
 local state = player:GetAttribute("NW_Status")
 open.Visible = state == "Lobby"
 carried.Visible = false
 carried.Text = "WISPS  " .. (player:GetAttribute("NW_CarriedWisps") or 0)
 dailyButton.Visible = open.Visible
 indexButton.Visible = open.Visible
 if not open.Visible then
  indexPanel.Visible = false
  grid.Visible = false
  dailyPanel.Visible = false
 end
end
open.Activated:Connect(function()
 dailyPanel.Visible = false
 indexPanel.Visible = false
 grid.Visible = not grid.Visible
end)
dailyButton.Activated:Connect(function()
 grid.Visible = false
 indexPanel.Visible = false
 dailyPanel.Visible = not dailyPanel.Visible
 if dailyPanel.Visible then drawDaily() end
end)
local function toggleIndex()
 if not indexButton.Visible then return end
 grid.Visible = false
 dailyPanel.Visible = false
 indexPanel.Visible = not indexPanel.Visible
 if indexPanel.Visible then speciesList.CanvasPosition = Vector2.zero end
 if Input.GamepadEnabled then GuiService.SelectedObject = indexPanel.Visible and closeIndex or indexButton end
end
indexButton.Activated:Connect(toggleIndex)
closeIndex.Activated:Connect(toggleIndex)
Actions:BindAction("NullwakeIndex", function(_, state)
 if state == Enum.UserInputState.Begin and indexButton.Visible then
  toggleIndex()
  return Enum.ContextActionResult.Sink
 end
 return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.ButtonL1)
Actions:BindAction("NullwakeCollectionBack", function(_, state)
 if state ~= Enum.UserInputState.Begin or not open.Visible then return Enum.ContextActionResult.Pass end
 local focus = indexPanel.Visible and indexButton or grid.Visible and open or dailyPanel.Visible and dailyButton
 if not focus then return Enum.ContextActionResult.Pass end
 indexPanel.Visible, grid.Visible, dailyPanel.Visible = false, false, false
 if Input.GamepadEnabled then GuiService.SelectedObject = focus end
 return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.ButtonB)

task.spawn(function()
 local console = player.PlayerGui:WaitForChild("NullwakeConsole", 10)
 local bar = console and console:WaitForChild("ExpeditionQueue", 10)
 local play = bar and bar:WaitForChild("Play", 10)
 if not play then return end
 play.NextSelectionRight = open
 open.NextSelectionLeft = play
 dailyButton.NextSelectionLeft = play
 indexButton.NextSelectionLeft = play
end)

open.NextSelectionDown = dailyButton
dailyButton.NextSelectionUp = open
dailyButton.NextSelectionDown = indexButton
indexButton.NextSelectionUp = dailyButton
player:GetAttributeChangedSignal("NW_WispCollection"):Connect(drawIndex)
drawIndex()

for _, attr in ipairs({"NW_WispDaily", "NW_WispLoginStreak"}) do
 player:GetAttributeChangedSignal(attr):Connect(function() if dailyPanel.Visible then drawDaily() end end)
end
for _, attr in ipairs({"NW_WispCollection", "NW_EquippedWisp", "NW_WispStars"}) do
 player:GetAttributeChangedSignal(attr):Connect(function() if grid.Visible then redraw() end end)
end
player:GetAttributeChangedSignal("NW_Status"):Connect(status)
player:GetAttributeChangedSignal("NW_CarriedWisps"):Connect(status)
status()

local noticeId = 0
local flash = Instance.new("Frame")
flash.Name = "RareWispFlash"
flash.Size = UDim2.fromScale(1, 1)
flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0
flash.ZIndex = 0
flash.Parent = gui
local tweenService = game:GetService("TweenService")
local function announce(message, rarity, playSound, special, pitch)
 noticeId += 1
 local id = noticeId
 notice.Text, notice.TextColor3 = message, Wisps.rarityColor(rarity)
 local large = special or rarity >= 5
 notice.TextSize = large and 23 or 16
 if large then
  flash.BackgroundColor3 = special and Color3.fromRGB(255, 215, 106) or Wisps.rarityColor(rarity)
  flash.BackgroundTransparency = .72
  tweenService:Create(flash, TweenInfo.new(.6), {BackgroundTransparency = 1}):Play()
 end
 notice.Visible = true
 if playSound then
  chime.PlaybackSpeed = pitch or Config.HatchPitches[rarity]
  chime:Play()
 end
 task.delay(rarity >= 5 and 4 or 2.8, function() if id == noticeId then notice.Visible = false end end)
end
local seenLoginHatch
local function showLoginHatch()
 local key = player:GetAttribute("NW_LoginWispHatch")
 if not key or key == seenLoginHatch or player:GetAttribute("NW_Status") ~= "Lobby" then return end
 local info, shiny = Wisps.describe(key)
 if not info then return end
 seenLoginHatch = key
 announce("DAY 7 HATCH  /  " .. (shiny and "Shiny " or "") .. info.name .. "  ·  " .. Wisps.rarityNames[info.rarity], info.rarity, true)
end
player:GetAttributeChangedSignal("NW_LoginWispHatch"):Connect(showLoginHatch)
player:GetAttributeChangedSignal("NW_Status"):Connect(showLoginHatch)
showLoginHatch()

Storage:WaitForChild("NullwakeFeedback").OnClientEvent:Connect(function(kind, first, second, finderId)
 if kind == "WispCore" then
  announce("WISP CORE  /  EXTRACT TO KEEP", 3, true, false, Config.CorePitch)
 elseif kind == "WispHatch" then
  local best, rarest, shiny, count
  for key, quantity in pairs(first) do
   local info, golden = Wisps.describe(key)
   count = (count or 0) + quantity
   if info and (not best or info.rarity > rarest) then best, rarest, shiny = info.name, info.rarity, golden end
  end
  if best then announce("HATCHED  /  " .. (shiny and "Shiny " or "") .. best .. "  ·  " .. Wisps.rarityNames[rarest] .. (count > 1 and ("  +" .. (count - 1) .. " more") or ""), rarest, true, shiny) end
 elseif kind == "WispFound" and finderId ~= player.UserId then
  local info, shiny = Wisps.describe(second)
  if info then announce(first .. " hatched " .. (shiny and "Shiny " or "") .. info.name, info.rarity, true, shiny) end
 end
end)

local function wispName(info, shiny, stars)
 return (shiny and "Shiny " or "") .. info.name .. (stars > 0 and ("  " .. string.rep("★", stars)) or "")
end

local function nameplate(parent, adornee, name, rarity, height)
 local board = Instance.new("BillboardGui")
 board.Name = "WispNameplate"
 board.Adornee = adornee
 board.AlwaysOnTop = true
 board.Size = UDim2.fromOffset(168, 35)
 board.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
 board.MaxDistance = 70
 board.Parent = parent
 local title = label("TextLabel", name, UDim2.fromScale(1, 1), UDim2.new(), board)
 title.BackgroundTransparency = .24
 title.TextColor3 = Wisps.rarityColor(rarity)
end

local function brighten(model, stars)
 if stars == 0 then return end
 model:ScaleTo(1 + .18 * stars)
 local light = Instance.new("PointLight")
 light.Color = model.PrimaryPart.Color
 light.Brightness = .7 + .45 * stars
 light.Range = 5 + 2 * stars
 light.Parent = model.PrimaryPart
end

local hall = Instance.new("Folder")
hall.Name = "Hall of Wisps"
hall.Parent = workspace
local plinths, displays = {}, {}
for slot = 1, 3 do
 local pedestal = Instance.new("Part")
 pedestal.Name = "Wisp Plinth"
 pedestal.Anchored, pedestal.CanCollide, pedestal.CanTouch, pedestal.CanQuery = true, false, false, false
 pedestal.Material = Enum.Material.Metal
 pedestal.Color = Color3.fromRGB(31, 51, 72)
 pedestal.Size = Vector3.new(4.5, 1.6, 4)
 pedestal.Position = Vector3.new(-35 + (slot - 2) * 5, 1, 34)
 pedestal.Parent = hall
 plinths[slot] = pedestal
end
nameplate(hall, plinths[2], "HALL OF WISPS", 3, 5)
task.spawn(function()
 while gui.Parent do
  local lobby = player:GetAttribute("NW_Status") == "Lobby"
  hall.Parent = lobby and workspace or nil
  if lobby then
   local entries = {}
   for _, other in ipairs(Players:GetPlayers()) do
    local key = other:GetAttribute("NW_HallWisp")
    local stars = other:GetAttribute("NW_HallWispStars") or 0
    local info, shiny = Wisps.describe(key)
    if info then table.insert(entries, {player = other, key = key, stars = stars, info = info, shiny = shiny,
     score = info.rarity * 10 + (shiny and 5 or 0) + stars}) end
   end
   table.sort(entries, function(a, b)
    if a.score == b.score then return a.player.UserId < b.player.UserId end
    return a.score > b.score
   end)
   for slot, plinth in ipairs(plinths) do
    local entry = entries[slot]
    local old = displays[slot]
    local signature = entry and (entry.player.UserId .. ":" .. entry.key .. ":" .. entry.stars)
    if old and signature ~= old.signature then old.model.Parent = nil; displays[slot] = nil; old = nil end
    if entry and not old then
     local model = Wisps.model(entry.key)
     brighten(model, entry.stars)
     model:PivotTo(CFrame.new(plinth.Position + Vector3.new(0, 2.2, 0)))
     model.Parent = hall
     nameplate(model, model.PrimaryPart, wispName(entry.info, entry.shiny, entry.stars) .. "\n" .. entry.player.DisplayName,
      entry.info.rarity, 2.1)
     displays[slot] = {model = model, signature = signature}
    end
   end
  end
  task.wait(1)
 end
end)

local followers = {}
local function hideFollower(other)
 local entry = followers[other]
 if not entry then return end
 entry.model.Parent = nil
 followers[other] = nil
end
Players.PlayerRemoving:Connect(hideFollower)
RunService.RenderStepped:Connect(function(dt)
 local time = os.clock()
 for _, other in ipairs(Players:GetPlayers()) do
  local key = other:GetAttribute("NW_EquippedWisp")
  local stars = other:GetAttribute("NW_EquippedWispStars") or 0
  local root = other.Character and other.Character:FindFirstChild("HumanoidRootPart")
  if not key or not root or other:GetAttribute("NW_Status") ~= "Lobby" then
   hideFollower(other)
  else
   local goal = root.CFrame * CFrame.new(2.4, .6 + math.sin(time * 3) * .28, 2.5)
   local entry = followers[other]
   if entry and (entry.key ~= key or entry.stars ~= stars or entry.root ~= root) then hideFollower(other); entry = nil end
   if not entry then
    local model = Wisps.model(key)
    if model then
     brighten(model, stars)
     model:PivotTo(goal)
     model.Parent = workspace
     local info, shiny = Wisps.describe(key)
     nameplate(model, root, wispName(info, shiny, stars), info.rarity, 4.1)
     entry = {key = key, stars = stars, root = root, model = model}
     followers[other] = entry
    end
   end
   if entry then entry.model:PivotTo(entry.model:GetPivot():Lerp(goal, math.min(1, dt * 10))) end
  end
 end
end)
