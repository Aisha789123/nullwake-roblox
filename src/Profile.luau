local DataStoreService=game:GetService("DataStoreService")
local store=not game:GetService("RunService"):IsStudio() and DataStoreService:GetDataStore("NullwakeProfiles_v1")
local Profile={}
local sessions={}
local function fresh()
 return {xp=0,credits=0,extracts=0,artifacts=0,best=0,owned={},collection={},contracts=0}
end
function Profile.load(player)
 local data=fresh()
 local ready=true
 if store then
  local ok,result=pcall(function() return store:GetAsync(tostring(player.UserId)) end)
  ready=ok
  if ok and type(result)=="table" then
   for key,value in pairs(data) do if typeof(result[key])==typeof(value) then data[key]=result[key] end end
  elseif not ok then
   warn("Nullwake load failed for",player.UserId)
  end
 end
 if not player.Parent then return end
 sessions[player]={data=data,ready=ready,ops={},busy=false}
end
function Profile.get(player)
 local entry=sessions[player]
 return entry and entry.data
end
local function apply(data,op)
 if op.kind=="bank" then
  data.xp+=op.score*2
  data.credits+=op.score
  data.extracts+=1
  data.artifacts += op.artifacts
  for artifactId, count in pairs(op.collection) do
   local previous = data.collection[artifactId]
   data.collection[artifactId] = (type(previous) == "number" and previous or 0) + count
  end
  if op.contract then data.contracts += 1 end
  data.best=math.max(data.best,op.score)
 elseif op.kind=="buy" and not data.owned[op.item] and data.credits>=op.cost then
  data.credits-=op.cost
  data.owned[op.item]=true
 end
end
function Profile.change(player,op)
 local entry=sessions[player]
 if not entry or not entry.ready then return false end
 apply(entry.data,op)
 if store then table.insert(entry.ops,op) end
 return true
end
function Profile.save(player)
 local entry=sessions[player]
 if not store or not entry then return true end
 while entry.busy do task.wait() end
 if #entry.ops==0 then return true end
 entry.busy=true
 local count=#entry.ops
 local ops=table.move(entry.ops,1,count,1,{})
 local ok=pcall(function()
  store:UpdateAsync(tostring(player.UserId),function(old)
   local data=fresh()
   if type(old)=="table" then
    for key,value in pairs(data) do if typeof(old[key])==typeof(value) then data[key]=old[key] end end
   end
   data.owned=table.clone(data.owned)
   data.collection = table.clone(data.collection)
   for _,op in ipairs(ops) do apply(data,op) end
   return data
  end)
 end)
 if ok then
  for _=1,count do table.remove(entry.ops,1) end
 else
  warn("Nullwake save failed for",player.UserId)
 end
 entry.busy=false
 return ok
end
function Profile.close(player)
 for _=1,3 do
  if Profile.save(player) then break end
  task.wait(1)
 end
 sessions[player]=nil
end
return Profile
