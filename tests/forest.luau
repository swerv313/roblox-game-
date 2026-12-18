--!nonstrict
local catalog = require("../src/server/Catalog")
local data = require("../src/server/PlayerDataService")
local currency = require("../src/server/CurrencyService")
local create = require("../src/server/Equipment")
local checks = 0
local function check(ok, label)
	assert(ok, label)
	checks += 1
end

local stats=require("../src/server/StatService")
local rules=require("../src/server/AbilityService")
local config=require("../src/server/CombatConfig")
local i=0
local store=data.memory()
local engine=create(catalog,data,currency,store,function() i+=1; return tostring(i) end,function() return 0.2 end)
local db=engine.profiles
local def=require("../src/server/DungeonConfig")
local route=require("../src/server/DungeonRules")
math.randomseed(37)
local seen={}
for seed=1,500 do
	local plan=route.plan(def,math.random,math.random)
	local caches={}
	for j,r in plan do
		check(#r.wave>=def.rooms[j].min and #r.wave<=def.rooms[j].max,"count")
		for _,k in r.wave do assert(def.enemies[k]) end
		if r.cache then
			assert(def.rooms[j].cave and not caches[r.cache])
			caches[r.cache]=j
			seen[j]=true
		end
	end
	assert(caches.guarded and caches.quiet)
	local j=caches.guarded
	local r={index=j,slots={{group=j}},paid={},plan=plan}
	check(not route.canOpen(r,j,4),"locked")
	r.slots[1].dead=true
	check(route.canOpen(r,j,4) and not route.canOpen(r,j,15),"nearby")
	r.paid["chest"..j]=true
	check(not route.canOpen(r,j,4),"consumed")
end
assert(seen[2] and seen[4] and seen[5])
for _,r in def.rooms do
	assert(route.center(def,r.z)==r.x and route.center(def,r.z-43)==r.x)
end
for z=-945,10 do assert(math.abs(route.center(def,z+1)-route.center(def,z))<2) end
for _,u in {0,0.18,0.9} do
	local plan=route.plan(def,math.random,function() return u end)
	local n=0
	for _,r in plan do for _,k in r.wave do if k=="scout" then n+=1 end end end
	assert(n==(if u<0.18 then 1 else 0))
end
local chest=def.rewards.chest
assert(rules.drop(chest,0.019999)=="thorn" and rules.drop(chest,0.02)==nil)
for luck=1,10 do
	for _,row in catalog.forLuck(luck).rows do assert(row.id~="thorn") end
end
db.open(4)
assert(engine.reward(4,"test",chest,"thorn"))
assert(not engine.reward(4,"test",chest,"thorn"))
db.close(4)
local p=db.open(4)
assert(p.gold==18 and p.discovered.thorn and p.items[2].id=="thorn" and #p.items==2)
assert(stats.calculate(config,1,p.items[2]).ability=="Burst")
print("Forest checks",checks,"plus drop, receipt, memory reopen and kit")

local exit=def.rewards.exit
assert(exit.guaranteed and rules.drop(exit,0)=="ash" and rules.drop(exit,.5)=="vale")
assert(rules.drop(exit,.75)=="rain" and rules.drop(exit,.95)=="tide")
for j=0,9999 do assert(catalog.active.byId[rules.drop(exit,j/10000)]) end
assert(not engine.reward(4,"missing",exit,nil))
assert(engine.reward(4,"clear",exit,"ash").item=="Ash Longblade")
assert(not engine.reward(4,"clear",exit,"rain"))
assert(engine.tune(3,1,1))
for j=1,3 do
	local result=engine.reward(4,"full"..j,exit,"tide")
	assert(result.item=="Tidebreaker" and result.essence==6)
end
assert(not engine.reward(4,"full3",exit,"tide"))
db.close(4)
local saved=db.open(4)
assert(#saved.items==4 and saved.items[4].clearCopies==3 and saved.items[3].id=="ash")
assert(saved.gold==178 and saved.essence==27)
print("PASS guaranteed clear pool, retries and full-bag stack reopen")

for i,room in def.rooms do
	for _,y in {2,16,17,18,32,58,route.canopy} do
		local q={X=room.x,Y=y,Z=room.z}
		assert(route.inBounds(def,i,false,q))
		q.Z=room.z-48
		assert(not route.inBounds(def,i,false,q))
		assert(route.inBounds(def,i,true,q))
	end
	assert(not route.inBounds(def,i,true,{X=room.x,Y=route.canopy+10,Z=room.z}))
	assert(not route.inBounds(def,i,true,{X=room.x+85,Y=3,Z=room.z}))
end
print("PASS exploration heights and seal restrictions")
