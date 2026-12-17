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

local rows = catalog.active.rows
local sum, lower = 0, 0
local total = 7374749+2000000+500000+100000+20000+4000+1000
for _, row in rows do
	sum += row.chance
	check(catalog.draw(rows,lower).id==row.id, "lower boundary "..row.id)
	check(math.abs(row.upper-lower-row.chance)<1e-12, "interval width matches displayed probability")
	lower = row.upper
end
check(math.abs(sum-1)<1e-12 and #rows==12,"normalized active pool")
check(math.abs(rows[1].chance-7374749/total*0.4)<1e-12,"weighted Common")
check(math.abs(rows[12].chance-1000/total)<1e-12,"exact rarest item")
check(catalog.draw(rows,1).id=="sky","endpoint")
local function tier(id,weight,enabled)
	return {id=id, color="FFFFFF", enabled=enabled, weight=weight}
end
local function sample(id,rarity,weight)
	return {id=id, name=id, power=1, speed=1, rarity=rarity, weight=weight}
end
local tiers = {tier("active",2,true),tier("empty",8,true),tier("off",9,false)}
local one = sample("only","active",1)
local pool = catalog.compile(tiers,{one,sample("hidden","off",2)})
check(#pool.rows==1 and pool.rows[1].chance==1,"disabled and empty excluded")
for _, items in {{}, {one,one}, {sample("bad","missing",1)}, {sample("bad","active",0)},
	{sample("bad","active",math.huge)}, {sample("bad","active",0/0)}} do
	check(not pcall(catalog.compile,tiers,items),"bad definition")
end
check(not pcall(catalog.compile,{tiers[1],tiers[1]},{one}),"duplicate tier")
check(not pcall(catalog.compile,{tier("active",-1,true)},{one}),"invalid tier")
math.randomseed(421)
local counts, n = {}, 200000
for _=1,n do
	local id = catalog.draw(rows,math.random()).id
	counts[id] = (counts[id] or 0)+1
end
for _, row in rows do
	local expected = row.chance*n
	check(math.abs((counts[row.id] or 0)-expected)<=6*math.sqrt(expected*(1-row.chance))+1,row.id)
end
print("PASS seeded distribution",n,"draws, rarest",counts.sky)

local wallet = {gold=0,essence=4}
check(currency.grant(wallet,"gold",20) and currency.spend(wallet,"gold",19) and wallet.gold==1,"wallet")
for _, value in {0,-1,1.2,math.huge,0/0,1000000000} do
	check(not currency.grant(wallet,"gold",value) and wallet.gold==1,"invalid grant")
end
check(not currency.spend(wallet,"essence",5) and wallet.essence==4,"insufficient balance")
check(not currency.grant(wallet,"rolls",2),"unknown currency")

local serial = 0
local function nextId()
	serial += 1
	return "test-"..serial
end
local store = data.memory()
local engine
local nested = false
local function draw()
	if not nested then
		nested = true
		local p, err = engine.request(21,"Roll",nil,nil,100)
		assert(not p and err=="Request already in progress")
	end
	return 0.999999
end
engine = create(catalog,data,currency,store,nextId,draw)
local db, request = engine.profiles, engine.request
check(not request(21,"Roll",nil,nil,100),"load gate")
local first = db.open(21)
check(first.version==3 and first.starterClaimed and first.gold==0 and first.essence==0 and first.rolls==0,"new profile")
check(#first.items==1 and first.items[1].id=="reed" and first.equipped==first.items[1].uid,"starter")
check(not db.open(21),"duplicate session")
local other = db.open(22)
check(not request(21,"Equip",other.equipped,"Weapon",100),"foreign item")
check(not request(21,"Equip","unknown","Weapon",100),"missing item")
check(not request(21,"Equip",first.equipped,"Head",100),"invalid slot")
check(not request(21,"Roll","sky",nil,100),"client result")
check(not request(21,"Equip",{},"Weapon",100),"invalid type")
local p = request(21,"Roll",nil,nil,100)
check(nested and p.rolls==1 and #p.items==2 and p.discovered.sky,"one commit under reentry")
check(not request(21,"Roll",nil,nil,102.999),"cooldown")
check(request(21,"Roll",nil,nil,103).rolls==2,"boundary")
check(request(21,"Equip",p.items[2].uid,"Weapon",103).equipped==p.items[2].uid,"equip")
check(request(21,"Unequip",nil,"Weapon",103).equipped==nil,"unequip")
check(db.get(22).rolls==0 and #db.get(22).items==1,"isolated profiles")
first.items[1].uid = "fake"
check(db.get(21).items[1].uid~="fake","defensive snapshot")
db.close(21)
local back = db.open(21)
check(#back.items==3 and back.rolls==2 and back.items[1].uid==p.items[1].uid,"rejoin without extra starter")
for i=4,engine.settings.capacity do assert(request(21,"Roll",nil,nil,103+i*3)) end
local before = db.get(21)
local seq = serial
check(not request(21,"Roll",nil,nil,500),"full")
local after = db.get(21)
check(after.rolls==before.rolls and after.nextRoll==before.nextRoll and seq==serial,"full consumes nothing")

local writes = 0
local function failWrite() writes+=1; error("offline") end
for _, read in {
	function() error("load failed") end,
	function() return {version=7} end,
	function() local x=store.read(21); x.version=4; return x end,
	function() return store.read(22) end,
} do
	local bad = create(catalog,data,currency,{read=read,write=failWrite},nextId,draw)
	check(not bad.profiles.open(21) and not bad.profiles.get(21) and writes==0,"invalid load never saved")
end
local flaky = data.memory()
local broken = create(catalog,data,currency,flaky,nextId,draw)
assert(broken.profiles.open(44))
flaky.write = failWrite
check(not broken.request(44,"Roll",nil,nil,100) and broken.profiles.get(44).rolls==0
	and flaky.read(44).rolls==0 and writes==1,"save failure rollback")
local collide = create(catalog,data,currency,data.memory(),function() return "same" end,draw)
assert(collide.profiles.open(9))
check(not collide.request(9,"Roll",nil,nil,100) and collide.profiles.get(9).rolls==0,"duplicate UID refused")
print("PASS Phase 01 checks",checks)
