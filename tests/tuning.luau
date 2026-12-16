--!nonstrict
local catalog = require("../src/server/Catalog")
local data = require("../src/server/PlayerDataService")
local create = require("../src/server/Equipment")
local currency = require("../src/server/CurrencyService")
local seq = 0
local function nextId()
	seq+=1
	return tostring(seq)
end
local function make()
	return create(catalog,data,currency,data.memory(),nextId,function() return 0.68 end)
end
local engine = make()
local owner = 42
assert(engine.profiles.open(owner))
local first = engine.request(owner,"Roll",nil,nil,100)
assert(first.nextRoll==103 and #first.items==2)
local original = engine.rows()
for _, args in {{0,5,1},{61,5,1},{1,0,1},{1,201,1},{1,2.5,1},{1,5,0},{1,5,11},
	{0/0,5,1},{1,math.huge,1},{1,5,0/0},{"3",1,1},{1,{},1},{1,1,false}} do
	assert(not engine.tune(table.unpack(args)))
	assert(engine.rows()==original and engine.settings.cooldown==3)
end
assert(engine.tune(0.25,1,10))
local boosted = engine.rows()
assert(boosted[1].chance<original[1].chance and boosted[12].chance>original[12].chance)
local sum=0
for _, row in boosted do sum+=row.chance end
assert(math.abs(sum-1)<1e-12)
assert(not engine.request(owner,"Roll",nil,nil,110))
local uid = first.items[2].uid
assert(engine.request(owner,"Equip",uid,"Weapon",110).equipped==uid)
engine.profiles.close(owner)
assert(#engine.profiles.open(owner).items==2)
assert(engine.tune(60,200,1))
assert(engine.snapshot(owner).nextRoll==160 and not engine.request(owner,"Roll",nil,nil,115))
assert(engine.tune(0.25,200,10))
assert(engine.snapshot(owner).nextRoll==100.25)
local after = engine.request(owner,"Roll",nil,nil,115)
assert(after.items[3].id==catalog.draw(boosted,0.68).id)
assert(not engine.request(owner,"Roll",nil,nil,115.24))
assert(engine.request(owner,"Roll",nil,nil,115.25))
assert(make().settings.capacity==30)
assert(engine.tune(3,30,1) and engine.rows()[12].chance==original[12].chance)
print("PASS tuning bounds, rollback, odds, over-capacity gear, rejoin, timing, isolation and reset")
