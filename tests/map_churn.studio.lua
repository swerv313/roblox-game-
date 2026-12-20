-- Solo Studio Server command bar only, with tester in lobby. Toggle replicate between sessions.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
assert(#game.Players:GetPlayers()==1)
local replicate=false
local stats=game:GetService("Stats")
local function memory()
 local o={total=math.round(stats:GetTotalMemoryUsageMb()),instances=stats.InstanceCount,descendants=#game:GetDescendants(),luaKB=math.round(gcinfo())}
 for _,tag in Enum.DeveloperMemoryTag:GetEnumItems() do
  local x=stats:GetMemoryUsageMbForTag(tag)
  if x>.01 then o[tag.Name]=math.round(x*10)/10 end
 end
 return o
end
local src=game.ServerScriptService.DungeonServer
local rows={memory()}
for i=1,8 do
 local forest=i%2==1
 local def=require(if forest then src.DungeonConfig else src.RuinsConfig)
 local map=require(if forest then src.ForestMap else src.RuinsMap)
 local rng=Random.new(12)
 local world=Instance.new("Folder")
 local r={folder=world,origin=Vector3.new(-420,if forest then 125 else 305,0),keys={},doors={},chests={},gates={},shrines={}}
 if forest then r.plan=require(src.DungeonRules).plan(def,function(a,b)return rng:NextInteger(a,b)end,function() return rng:NextNumber()end) end
 map(r,def,rng)
 if replicate then world.Name="IsolatedMapSample" world.Parent=workspace task.wait(1) end
 local n=#world:GetDescendants()
 world:Destroy()
 task.wait(.65)
 local v=memory() v.parts=n table.insert(rows,v)
end
return game:GetService("HttpService"):JSONEncode(rows)
