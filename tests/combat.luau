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
local legacy=db.open(3)
db.close(3)
legacy.version=2
legacy.level,legacy.xp,legacy.dropCount,legacy.receipts=nil,nil,nil,nil
legacy.gold=10
store.write(3,legacy)
local p=db.open(3)
check(p.version==3 and p.equipped==legacy.equipped and p.gold==10 and p.level==1,"v2 preserves owner")
local v=stats.calculate(config,1,stats.equipped(p))
check(v.style=="Sabre" and v.damage==p.items[1].power,"starter")
for _,row in catalog.active.rows do
	local s=stats.calculate(config,5,row)
	check(s.damage==row.power+8 and s.hp==120 and s.defence==8 and s.cooldown==1/row.speed,"kit "..row.id)
end
for _,bad in {0/0,math.huge,-1,0} do
	check(not pcall(stats.damage,bad,1,0,0,0),"invalid damage")
	check(not pcall(stats.calculate,config,1,{id="reed",power=bad,speed=1}),"invalid weapon")
end
check(stats.damage(100,1,0,0.1,0)==175 and stats.damage(100,1,100,0,0)==50,"crit and armour")
local state={}
local move,range=rules.begin(config,state,v,"Basic",1)
check(move.shape=="arc" and range==9,"melee")
check(not rules.begin(config,state,v,"Basic",1.1) and not rules.begin(config,state,v,"Skill",1.1),"lock")
check(not rules.begin(config,state,v,"Basic",1.25),"rate")
check(rules.begin(config,state,v,"Skill",1.3).shape=="bolt","magic")
check(not rules.begin(config,state,v,"Skill",4),"skill cooldown")
check(not rules.begin(config,state,v,"Reward",10),"spoof")
check(not rules.begin(config,state,stats.calculate(config,1,nil),"Basic",10),"unarmed")
check(rules.allowed(move,9,9,1,1,8,true),"boundary")
for _,args in {{10,1,1,8,true},{5,-1,1,8,true},{5,1,9,8,true},{5,1,1,8,false},{0/0,1,1,8,true}} do
	check(not rules.allowed(move,9,table.unpack(args)),"bounds")
end
local slime=config.enemies.slime
local e={spec=slime,hp=42,credit={}}
check(rules.strike(e,-1,3,1)==0,"negative")
check(rules.strike(e,10,3,2)==10 and e.hp==32,"damage")
local hit,killed=rules.strike(e,100,4,3)
check(killed and hit==32 and e.dead and e.untilTime==10,"seal")
check(rules.strike(e,1,4,4)==0,"duplicate")
check(rules.eligible(config,slime,e.credit[3],4) and not rules.eligible(config,slime,e.credit[3],20),"expiry")
check(not rules.eligible(config,config.enemies.dummy,e.credit[4],4),"practice")
check(rules.drop(slime,0)=="rain" and rules.drop(slime,0.4)==nil,"loot")
check(not engine.request(3,"Reward",nil,nil,1),"no award remote")
local r=engine.reward(3,"first",slime,"rain")
check(r and r.item and r.gold==8 and r.xp==22,"grant")
check(not engine.reward(3,"first",slime,"rain"),"replay")
p=db.get(3)
check(p.gold==18 and p.dropCount==1 and p.rolls==0 and #p.items==2,"atomic")
engine.request(3,"Equip",p.items[2].uid,"Weapon",2)
check(stats.calculate(config,1,stats.equipped(db.get(3))).style=="Focus","recalc")
engine.tune(3,2,1)
r=engine.reward(3,"next",config.enemies.warden,"ash")
check(r.full and r.essence==5 and r.level==2,"bag conversion and level")
db.close(3)
p=db.open(3)
check(p.level==2 and p.xp==4 and p.gold==36 and p.essence==6 and p.dropCount==1 and #p.items==2,"reload")
check(not engine.reward(3,"next",slime,nil),"receipt after reload")
for n=1,80 do assert(engine.reward(3,"extra"..n,slime,nil)) end
check(#db.get(3).receipts==64,"bounded receipts")
print("PASS combat",checks)
