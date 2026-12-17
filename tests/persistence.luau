--!nonstrict
-- Simulated atomic datastore. No network or real account access.
local policy=require("../src/server/SessionStore")
local data=require("../src/server/PlayerDataService")
local currency=require("../src/server/CurrencyService")
local create=require("../src/server/Equipment")
local catalog=require("../src/server/Catalog")
local checks=0
local function check(condition,name)
	assert(condition,name)
	checks+=1
end
local cfg={mode="Development",productionUniverse=9,developmentUniverse=8,autosaveSeconds=60,leaseSeconds=180}
local function choose(mode,studio,id)
	local c=table.clone(cfg)
	c.mode=mode
	return policy.namespace(c,studio,id)
end
check(choose("Memory",true,0)==nil,"memory offline")
check(choose("Development",true,7)~=choose("Production",false,9),"separate stores")
check(choose("Development",false,8)=="DungeonRNG_Dev_Profiles","approved private test server")
for _,args in {{"Production",true,9},{"Production",false,8},{"Production",false,0},{"Development",false,7},
	{"Development",true,9},{"Development",true,0},{"typo",true,8}} do
	check(not pcall(choose,table.unpack(args)),"environment guard")
end
local serial=0
local function guid() serial+=1; return "guid-"..serial end
local now,requests,writes,delays=1000,0,0,0
local records={}
local failures,ackLost,budget=0,0,true
local hook
local function clone(x)
	if type(x)~="table" then return x end
	local out={}
	for k,v in x do out[k]=clone(v) end
	return out
end
local io={
	guid=guid,now=function() return now end,
	wait=function(seconds) now+=seconds; delays+=1 end,
	budget=function() return budget end,
	report=function() end,
	update=function(id,fn)
		requests+=1
		if failures>0 then failures-=1; error("service down") end
		if hook then
			local run=hook
			hook=nil
			run()
		end
		local value,users=fn(clone(records[id]))
		if not value then return nil end
		assert(users[1]==id)
		writes+=1
		records[id]=clone(value)
		if ackLost>0 then ackLost-=1; error("acknowledgement lost") end
		return clone(value)
	end,
}
local function make()
	return create(catalog,data,currency,policy.new(cfg,io),guid,function() return 0.8 end)
end
local function run(fn,...) fn(...) end
local function tick(db,delta)
	now+=delta
	db.tick(run)
end

local e=make()
local db=e.profiles
local seen={}
db.onStatus(function(_,s) seen[s]=true end)
local p=db.open(5)
check(p.version==3 and p.starterClaimed and #p.items==1,"genuine new profile")
local starter=p.items[1].uid
check(seen["Loading profile"] and seen["Data loaded"] and not seen.Saved,"initial statuses")
check(not make().profiles.open(5) and writes==1,"lock conflict")
local nextItem=e.request(5,"Roll",nil,nil,now).items[2]
check(nextItem.power and nextItem.speed and nextItem.rarity,"individual stats")
assert(e.request(5,"Equip",nextItem.uid,"Weapon",now))
assert(db.update(5,function(draft)
	assert(currency.grant(draft,"gold",110))
	assert(currency.grant(draft,"essence",13))
	draft.settings.compact=true
	draft.luck.multiplier=1.25
	draft.luck.modifiers.quest=1.2
	draft.future={level=6,xp=110}
	draft.items[2].power=52
	draft.items[2].speed=1.75
	draft.items[2].rarity="Epic"
end))
check(writes==1 and db.status(5)=="Pending save","no per-roll write")
check(not db.update(5,function(d) d.items[2].uid=starter end),"invalid edit refused")
check(not db.update(5,function() coroutine.yield() end),"yielding callback refused")
tick(db,59)
check(writes==1,"batch interval")
failures=2
tick(db,1)
check(writes==2 and delays==2 and seen.Saving and seen.Saved,"automatic save with retries")
check(records[5].profile.rolls==1 and records[5].profile.gold==110,"saved snapshot")
local snap=db.get(5)
snap.future.level=0
check(db.get(5).future.level==6,"nested snapshot isolation")
local before=writes
tick(db,60)
check(writes==before,"skip clean save")
tick(db,31)
check(writes==before+1,"clean lease heartbeat")
assert(db.update(5,function(d) d.gold+=1 end))
check(db.close(5) and not records[5].token and records[5].profile.gold==111,"departure flush and release")
local e2=make()
local again=e2.profiles.open(5)
check(again.items[1].uid==starter and #again.items==2 and again.rolls==1,"single starter after reconnect")
check(again.items[2].uid==nextItem.uid and again.equipped==nextItem.uid,"UID and equipped")
check(again.items[2].power==52 and again.items[2].speed==1.75 and again.items[2].rarity=="Epic","stats and rarity")
check(again.gold==111 and again.essence==13 and again.settings.compact,"wallet and settings")
check(again.discovered[nextItem.id] and again.future.level==6 and e2.luck(again)==1.5,"discoveries and permanent luck")
print("PASS creation, session lock, autosave, departure, restoration")

local legacy=clone(again)
legacy.version=1
legacy.owner=6
legacy.starterClaimed=nil
legacy.luck=nil
for _,entry in legacy.items do entry.power=nil; entry.rarity=nil; entry.speed=nil end
records[6]=legacy
local migrated=db.open(6)
check(migrated.version==3 and migrated.starterClaimed and migrated.gold==111 and migrated.future.level==6,"migration")
check(migrated.items[2].power==catalog.active.byId[nextItem.id].power and migrated.equipped==nextItem.uid,"derive missing stats only")
db.close(6)
for _,damage in {
	function(r) r.profile.owner=1 end,
	function(r) r.profile.version=99 end,
	function(r) r.profile.gold=-1 end,
	function(r) r.profile.items[2].uid=r.profile.items[1].uid end,
	function(r) r.profile.starterClaimed=false end,
	function(r) r.profile.items[1].speed=math.huge end,
	function(r) r.profile=nil end,
	function(r) r.expires="bad" end,
} do
	local copy=clone(records[6])
	damage(copy)
	records[6]=copy
	local n=writes
	check(not db.open(6) and writes==n and not db.get(6),"invalid load no write")
	records[6]=clone(legacy)
	records[6].owner=6
	assert(db.open(6))
	db.close(6)
end
local n=writes
failures=4
check(not db.open(6) and writes==n and not e.request(6,"Roll",nil,nil,now),"load error no replacement")
budget=false
local calls=requests
check(not db.open(6) and requests==calls,"zero budget")
budget=true
print("PASS migration and corrupt, failed or out-of-budget loads")

local fault=make()
local fs=fault.profiles
assert(fs.open(10))
assert(fault.request(10,"Roll",nil,nil,now))
failures=4
tick(fs,60)
check(fs.status(10)=="Save delayed" and fs.get(10).rolls==1 and records[10].profile.rolls==0,"retain dirty data")
tick(fs,8)
check(fs.status(10)=="Saved" and records[10].profile.rolls==1,"delayed recovery")
assert(fault.request(10,"Roll",nil,nil,now))
ackLost=1
local rev=records[10].revision
tick(fs,60)
check(records[10].revision==rev+1 and records[10].profile.rolls==2,"idempotent acknowledgement retry")
assert(fault.request(10,"Roll",nil,nil,now))
local initial=writes
hook=function()
	assert(fs.status(10)=="Saving")
	assert(fault.request(10,"Roll",nil,nil,now))
	fs.tick(run)
end
tick(fs,60)
check(writes==initial+1 and fs.status(10)=="Pending save" and records[10].profile.rolls==3,"no overlapping save")
tick(fs,60)
check(records[10].profile.rolls==4,"mid-save updates retained")
assert(fault.request(10,"Roll",nil,nil,now))
hook=function() fs.close(10) end
tick(fs,60)
check(not fs.pending() and not records[10].token and records[10].profile.rolls==5,"leave during save")
hook=function() fs.close(11) end
check(not fs.open(11) and not fs.pending() and not records[11].token,"leave during load")
assert(fs.open(12))
assert(fault.request(12,"Roll",nil,nil,now))
now+=181
local takeover=make()
assert(takeover.profiles.open(12))
check(not fs.close(12) and records[12].profile.rolls==0,"expired stale session blocked")
local newer=takeover.profiles
assert(takeover.request(12,"Roll",nil,nil,now))
records[12].token=guid()
local previous=writes
tick(newer,60)
check(writes==previous and not newer.get(12) and not takeover.request(12,"Roll",nil,nil,now),"wrong lock fenced")
local final=make()
for _,id in {21,22,23} do
	assert(final.profiles.open(id))
	assert(final.request(id,"Roll",nil,nil,now))
end
failures=4
final.profiles.shutdown(run)
check(final.profiles.pending(),"failed final remains pending")
tick(final.profiles,9)
for _,id in {21,22,23} do check(not records[id].token and records[id].profile.rolls==1,"shutdown save") end
check(not final.profiles.pending(),"shutdown drained")
local combat=make()
local enemy=require("../src/server/CombatConfig").enemies.warden
local old=assert(combat.profiles.open(41))
assert(combat.profiles.close(41))
local v2=records[41].profile
v2.version=2
v2.level,v2.xp,v2.dropCount,v2.receipts=nil,nil,nil,nil
local upgraded=assert(combat.profiles.open(41))
check(upgraded.version==3 and upgraded.equipped==old.equipped and upgraded.xp==0,"persistent v2 migration")
assert(combat.reward(41,"one",enemy,"ash"))
ackLost=1
tick(combat.profiles,61)
check(records[41].profile.gold==18 and records[41].profile.dropCount==1,"reward saved once after lost ack")
check(not make().profiles.open(41),"competing combat session")
assert(combat.reward(41,"two",enemy,nil))
assert(combat.profiles.close(41))
local rejoin=make()
local restored=assert(rejoin.profiles.open(41))
check(restored.level==2 and restored.xp==24 and restored.gold==36 and restored.essence==6,"reward reload")
check(restored.items[2].id=="ash" and restored.rolls==0 and restored.dropCount==1,"permanent loot")
check(not rejoin.reward(41,"one",enemy,"ash") and not rejoin.reward(41,"two",enemy,nil),"persistent dedup")
assert(rejoin.profiles.close(41))
print("PASS simulated persistence",checks,"checks")
