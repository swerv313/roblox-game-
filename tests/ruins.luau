local def=require("../src/server/RuinsConfig")
local first=require("../src/server/DungeonConfig")
local catalog=require("../src/server/Catalog")
local combat=require("../src/server/RuinsCombat")
local data=require("../src/server/PlayerDataService")
local store=data.memory()
local uid=0
local engine=require("../src/server/Equipment")(catalog,data,require("../src/server/CurrencyService"),store,function() uid+=1 return tostring(uid) end,function() return 0 end)
local profile=engine.profiles
assert(profile.open(17).clearedArena==0)
local counts={}
local drop=require("../src/server/AbilityService").drop
for i=1,10000 do
	local id=drop(def.rewards.exit,(i-.5)/10000)
	assert(catalog.active.byId[id])
	counts[id]=(counts[id] or 0)+1
end
for id,n in {cleaver=1500,longbow=800,runestaff=500,sentinelBlade=200,colossus=50} do
	assert(counts[id]==n and catalog.forLuck(10).byId[id])
	for _,row in catalog.active.rows do assert(row.id~=id) end
end
assert(engine.reward(17,"first",first.rewards.exit,"vale"))
assert(profile.get(17).clearedArena==1)
assert(engine.reward(17,"ruins",def.rewards.exit,"colossus"))
assert(not engine.reward(17,"ruins",def.rewards.exit,"longbow"))
profile.close(17)
local p=profile.open(17)
assert(p.clearedArena==2 and p.gold==105 and p.essence==16 and #p.items==3)
assert(engine.reward(17,"again",first.rewards.exit,"ash"))
assert(profile.get(17).clearedArena==2 and profile.get(17).gold==145)
local boss={spec=def.enemies.boss,hp=1550}
assert(combat.incoming({},boss,9999)==1550-math.floor(1550*.7))
boss.invulnerable=true
assert(combat.incoming({},boss,500)==0)
print("PASS ruins odds, persistent unlock, no streak reward, duplicate and barrier checks")
