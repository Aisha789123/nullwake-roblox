local Config = require(game.ReplicatedStorage.NullwakeConfig)
local Wisps = {}
Wisps.rarityNames = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"}
Wisps.species = {
 {id="bead", name="Bead", rarity=1, color=0x75EFED, form="Orbit"},
 {id="pip", name="Pip", rarity=1, color=0xA8EF86, form="Wings"},
 {id="glimmer", name="Glimmer", rarity=1, color=0xF9B47C, form="Crown"},
 {id="nib", name="Nib", rarity=1, color=0xB4BFFC, form="Tail"},
 {id="fizz", name="Fizz", rarity=1, color=0xEBA8DF, form="Orbit"},
 {id="cricket", name="Cricket", rarity=1, color=0x71D2AD, form="Crown"},
 {id="skip", name="Skip", rarity=1, color=0xFFD878, form="Wings"},
 {id="spindle", name="Spindle", rarity=2, color=0x46CF90, form="Crown"},
 {id="loom", name="Loom", rarity=2, color=0x96E4A1, form="Orbit"},
 {id="tuft", name="Tuft", rarity=2, color=0x50FADA, form="Tail"},
 {id="drift", name="Drift", rarity=2, color=0x7FD5FA, form="Wings"},
 {id="parallax", name="Parallax", rarity=3, color=0x4FA6FF, form="Orbit"},
 {id="frostfin", name="Frostfin", rarity=3, color=0x91E9FF, form="Wings"},
 {id="pulsar", name="Pulsar", rarity=3, color=0x7489FF, form="Crown"},
 {id="afterglow", name="Afterglow", rarity=4, color=0xF675C9, form="Tail"},
 {id="velvet", name="Velvet", rarity=4, color=0xB775FF, form="Orbit"},
 {id="quill", name="Quill", rarity=4, color=0xDE91FF, form="Crown"},
 {id="sunlace", name="Sunlace", rarity=5, color=0xFFD478, form="Wings"},
 {id="cinderwake", name="Cinderwake", rarity=5, color=0xFF8A58, form="Tail"},
 {id="umbrafold", name="Umbrafold", rarity=6, color=0xFF88A5, form="Crown"},
}

local byRarity = {}
for _, species in ipairs(Wisps.species) do
 local pool = byRarity[species.rarity] or {}
 table.insert(pool, species)
 byRarity[species.rarity] = pool
end

-- Conditioning on the minimum rarity keeps upper tiers rare even in the vault.
function Wisps.roll(random, minimumRarity)
 local first = minimumRarity or 1
 local total = 0
 for rarity = first, #Config.RarityWeights do total += Config.RarityWeights[rarity] end
 local roll = random:NextInteger(1, total)
 local rarity = first
 while roll > Config.RarityWeights[rarity] do
  roll -= Config.RarityWeights[rarity]
  rarity += 1
 end
 local pool = byRarity[rarity]
 local species = pool[random:NextInteger(1, #pool)]
 local shiny = random:NextNumber() < Config.ShinyChance
 return species.id .. (shiny and ":shiny" or ""), species, shiny
end

local rarityColors = {0xC8D4DE, 0x68EDAE, 0x65B4FF, 0xCD8CFF, 0xFFC660, 0xFF75A4}
function Wisps.describe(key)
 if type(key) ~= "string" then return end
 local id, shiny = key:match("^([%a]+)(:shiny)$")
 id = id or key
 for index, info in ipairs(Wisps.species) do
  if info.id == id then return info, shiny ~= nil, index end
 end
end

function Wisps.rarityColor(rarity)
 return Color3.fromHex(string.format("%06X", rarityColors[rarity]))
end

function Wisps.model(key)
 local info, shiny, index = Wisps.describe(key)
 if not info then return end
 local model = Instance.new("Model")
 model.Name = (shiny and "Shiny " or "") .. info.name
 local color = Color3.fromHex(string.format("%06X", shiny and 0xFFD66B or info.color))
 local function part(name, size, offset, shape)
  local p = Instance.new("Part")
  p.Name, p.Size, p.CFrame, p.Shape = name, size, offset, shape or Enum.PartType.Block
  p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
  p.Color, p.Material = color, Enum.Material.Neon
  p.Parent = model
  return p
 end
 model.PrimaryPart = part("Core", Vector3.one * (1.1 + (index % 4) * .14), CFrame.identity, Enum.PartType.Ball)
 for sign = -1, 1, 2 do
  if info.form == "Wings" then
   part("Fin", Vector3.new(.23, .95, .65), CFrame.new(sign * .9, .06, 0) * CFrame.Angles(0, 0, sign * .55))
  elseif info.form == "Crown" then
   part("Spike", Vector3.new(.24, .65, .25), CFrame.new(sign * .38, .68, 0) * CFrame.Angles(0, 0, -sign * .25), Enum.PartType.Wedge)
  elseif info.form == "Tail" then
   part("Tail tip", Vector3.one * (.25 + (sign + 1) * .1), CFrame.new(0, -.2 + sign * .12, 1 + sign * .22), Enum.PartType.Ball)
  else
   part("Satellite", Vector3.one * .32, CFrame.new(sign, sign * .27, 0), Enum.PartType.Ball)
  end
 end
 return model
end

return Wisps
