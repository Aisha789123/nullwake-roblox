local ProfileData = {}
local WispProgress = require(script.Parent.NullwakeWispProgress)

local RECEIPT_LIFETIME = 7 * 24 * 60 * 60
local STATS = {"xp", "credits", "extracts", "artifacts", "best", "contracts", "dailyDay"}

function ProfileData.read(stored)
 local data = {owned = {}, collection = {}}
 local source = type(stored) == "table" and stored or {}
 data.wispProgress = WispProgress.read(source.wispProgress)
 data.blasterSkin = type(source.blasterSkin) == "string" and source.blasterSkin or nil
 data.dailyToken = type(source.dailyToken) == "string" and source.dailyToken or nil
 for _, name in ipairs(STATS) do
  local value = source[name]
  data[name] = type(value) == "number" and value >= 0 and value < math.huge and math.floor(value) or 0
 end
 if type(source.owned) == "table" then
  for item, owned in pairs(source.owned) do
   if type(item) == "string" and owned == true then data.owned[item] = true end
  end
 end
 if type(source.collection) == "table" then
  for artifact, count in pairs(source.collection) do
   if type(artifact) == "string" and type(count) == "number" and count >= 0 and count < math.huge then
    data.collection[artifact] = math.floor(count)
   end
  end
 end
 return data
end

function ProfileData.apply(data, operation)
 local dailyBonus = 0
 if operation.kind == "wispFuse" or operation.kind == "wispEquip" or operation.kind == "wispLogin" or operation.kind == "wispBank" then
  local reward = WispProgress.apply(data.wispProgress, operation)
  data.credits += reward
 elseif operation.kind == "bank" then
  local reward = WispProgress.apply(data.wispProgress, {
   kind = "wispBank", day = operation.wispGoals and operation.day,
   wisps = operation.wisps or {}, progress = operation.wispGoals,
  })
  data.credits += reward
  data.xp += operation.score * 2
  data.credits += operation.score
  data.extracts += 1
  data.artifacts += operation.artifacts
  data.best = math.max(data.best, operation.score)
  for artifact, count in pairs(operation.collection) do
   data.collection[artifact] = (data.collection[artifact] or 0) + count
  end
  if operation.contract then data.contracts += 1 end
  if type(operation.day) == "number" and operation.day > data.dailyDay then
   dailyBonus = 50
   data.dailyDay = operation.day
   data.dailyToken = operation.dailyToken
   data.xp += dailyBonus
  end
 elseif operation.kind == "skinSelect" then
  local asset = "skin:" .. operation.id
  if operation.cost and not data.owned[asset] and data.credits >= operation.cost then
   data.credits -= operation.cost
   data.owned[asset] = true
  end
  if not operation.cost or data.owned[asset] then data.blasterSkin = operation.id end
 elseif operation.kind == "buy" and not data.owned[operation.item] and data.credits >= operation.cost then
  data.credits -= operation.cost
  data.owned[operation.item] = true
 end
 return dailyBonus
end

function ProfileData.merge(stored, sessionId, pending, timestamp)
 local data = ProfileData.read(stored)
 local receipts = {}
 local previousReceipts = type(stored) == "table" and stored.receipts
 if type(previousReceipts) == "table" then
  for id, receipt in pairs(previousReceipts) do
   if type(id) == "string" and type(receipt) == "table" and type(receipt.updatedAt) == "number"
    and type(receipt.sequence) == "number" and (id == sessionId or timestamp - receipt.updatedAt < RECEIPT_LIFETIME) then
    receipts[id] = receipt
   end
  end
 end
 local lastSequence = receipts[sessionId] and receipts[sessionId].sequence or 0
 for _, entry in ipairs(pending) do
  if entry.sequence > lastSequence then
   ProfileData.apply(data, entry.operation)
   lastSequence = entry.sequence
  end
 end
 -- UpdateAsync can commit even if the caller never receives an acknowledgement.
 receipts[sessionId] = {sequence = lastSequence, updatedAt = timestamp}
 data.receipts = receipts
 return data
end

function ProfileData.retry(operation, pause, shouldContinue)
 local success, result
 for attempt = 1, 3 do
  if shouldContinue and not shouldContinue() then return false, "Cancelled" end
  success, result = pcall(operation)
  if success then return true, result end
  if attempt < 3 then pause(2 ^ (attempt - 1)) end
 end
 return false, result
end

return ProfileData
