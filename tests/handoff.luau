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

local transfer=require("../src/server/TransferService")
local reward=require("../src/server/DungeonConfig").rewards.exit
local tickets={}
local function atomic(key,fn)
	local change=fn(clone(tickets[key]))
	if change then tickets[key]=clone(change) end
	return change
end
local a,b=make(),make()
local src,dst=a.profiles,b.profiles
local from=transfer(src,atomic,io.now,"Development")
local to=transfer(dst,atomic,io.now,"Development")
assert(src.open(7))
assert(a.reward(7,"run.exit",reward,"ash"))
hook=function() assert(not from.prepare(7,"run","busy","Forest","reserved")) end
tick(src,61)
failures=4
assert(not from.prepare(7,"run","failed","Forest","reserved"))
assert(not src.ready(7) and not tickets.failed)
assert(from.cancel(7,"failed") and src.ready(7))
assert(from.prepare(7,"run","old","Forest","reserved"))
assert(not to.arrive(7,"run","old","Forest","reserved","early"))
assert(from.cancel(7,"old"))
local offline=transfer(src,function() error("offline") end,io.now,"Development")
assert(not offline.prepare(7,"run","offline","Forest","reserved"))
assert(not offline.cancel(7,"offline") and not src.ready(7))
assert(from.cancel(7,"offline"))
ackLost=1
local ticket=assert(from.prepare(7,"next","new","Forest","reserved"))
assert(not from.cancel(7,"old") and not src.ready(7))
assert(not a.reward(7,"extra",reward,"ash"))
assert(not to.arrive(7,"run","old","Forest","reserved","B"))
assert(not to.arrive(8,"next","new","Forest","reserved","B"))
assert(not to.arrive(7,"next","new","Forest","other","B"))
assert(not to.arrive(7,"next","new","Lobby","reserved","B"))
local _,issue=to.arrive(7,"next","new","Forest","reserved","B")
assert(issue=="locked")
assert(src.close(7))
assert(not to.arrive(7,"next","new","Forest","reserved","C"))
ackLost=1
local rev=records[7].revision
local p=assert(to.arrive(7,"next","new","Forest","reserved","B"))
assert(#p.items==2 and not p.transfer and records[7].revision==rev+1)
assert(not b.reward(7,"run.exit",reward,"ash"))
assert(not b.reward(7,"other.exit",reward,"ash",ticket.proof))
assert(not b.reward(7,"run.exit",reward,"ash",ticket.proof))
assert(b.reward(7,"next.exit",reward,"ash",ticket.proof))
assert(dst.update(7,function(draft) draft.receipts={} end))
assert(not b.reward(7,"next.exit",reward,"ash",ticket.proof))
ackLost=1
assert(dst.close(7))
assert(not dst.open(7,ticket.proof))
assert(not dst.open(999,ticket.proof) and not records[999])
assert(src.open(7))
assert(not a.reward(7,"next.exit",reward,"ash",ticket.proof))
local exp=assert(from.prepare(7,"run2","late","Lobby","lobby"))
now+=91
assert(not to.arrive(7,"run2","late","Lobby","lobby","D"))
assert(src.close(7))
assert(not dst.open(7,exp.proof))
assert(#dst.open(7).items>=2)
assert(dst.close(7))
assert(src.open(7))
hook=function() src.close(7) end
assert(not from.prepare(7,"run","disconnect","Forest","reserved"))
assert(not tickets.disconnect and #dst.open(7).items>=2)
print("PASS simulated handoff, reservations, save failures, cancellation, stale arrivals and receipts")

-- Run the actual pilot controller with two servers, isolated profiles and fake transport.
local controller=require("../src/server/ForestPilot")
local route={lobby=11,forest=12,universe=8,tester=17}
local function nonce() serial+=1 return string.format("%036d",serial) end
local join={}
local player={UserId=17,SetAttribute=function(self,key,value) self[key]=value end,GetJoinData=function() return join end}
local registry={UpdateAsync=function(_,key,fn,ttl) assert(ttl==150) return atomic(key,fn) end,
	GetAsync=function(_,key) return clone(tickets[key]) end}
local sent,timeout,fail
local function host(place)
	return {registry=registry,place=place,job=tostring(place),private="",owner=0,
		guid=nonce,now=io.now,active=function() return true end,notify=function() end,
		wait=function() error("unexpected wait") end,
		delay=function(_,fn) timeout=fn end,
		send=function(_,target,key,reservation)
			if fail then error("init failed") end
			sent={target=target,key=key,reservation=reservation}
			join={SourceGameId=8,SourcePlaceId=place,TeleportData=key}
		end}
end
local l,h=host(11),host(12)
local lobby,arena=controller(src,transfer,route,l),controller(dst,transfer,route,h)
assert(not arena.open(player) and not arena.open({UserId=22}))
assert(lobby.open(player))
lobby.travel(player)
assert(not sent and not lobby.eligible(player) and src.ready(17))
route.enabled=true
assert(lobby.eligible(player))
fail=true
lobby.travel(player)
assert(src.ready(17) and not lobby.busy(player))
fail=false
lobby.travel(player)
local old=sent
lobby.travel(player)
assert(old==sent and sent.target==12 and not src.ready(17))
lobby.failed(player,12,nonce())
assert(lobby.busy(player))
lobby.failed(player,12,sent.key)
assert(src.ready(17))
lobby.travel(player)
timeout()
assert(src.ready(17))
lobby.travel(player)
assert(not arena.open(player))
h.private=sent.reservation
join.SourceGameId=9
assert(not arena.open(player))
join.SourceGameId=8
h.wait=function() assert(src.close(17)) lobby.forget(player) end
local before=assert(arena.open(player))
for i=1,10 do
	local proof=assert(arena.begin(player))
	assert(b.reward(17,proof.run..".exit",reward,"ash",proof))
	assert(not b.reward(17,proof.run..".exit",reward,"ash",proof))
end
local saved=dst.get(17)
assert(saved.gold==before.gold+reward.gold*10)
route.enabled=false -- drain still allows return
arena.travel(player,true)
assert(sent.target==11 and not sent.reservation and not arena.begin(player))
assert(dst.close(17))
arena.forget(player)
local home=assert(lobby.open(player))
assert(player.ContinueRuins,"onward intent lost")
assert(not home.pilotRun and home.gold==saved.gold and home.level==saved.level and home.xp==saved.xp)
assert(home.essence==saved.essence and home.equipped==saved.equipped and home.clearedArena==1)
for i,item in saved.items do assert(home.items[i].uid==item.uid) end
assert(src.close(17) and not lobby.open(player))
print("PASS private Forest pilot failures, timeout, lock wait, admission, 10 clears, return and replay rejection")

-- Simulate a destination losing its connection immediately after admission.
-- A competing device must not obtain a second writer, even with the same proof.
local device=make().profiles
local function checkInventory(expected,current)
	assert(current.gold==expected.gold and current.xp==expected.xp and current.level==expected.level)
	assert(current.essence==expected.essence and current.equipped==expected.equipped)
	assert(#expected.items==#current.items)
	local seen={}
	for i,item in current.items do
		local original=expected.items[i]
		assert(not seen[item.uid] and original.uid==item.uid and original.id==item.id and original.clearCopies==item.clearCopies)
		seen[item.uid]=true
	end
end
assert(src.open(27))
assert(a.reward(27,"first.exit",reward,"ash"))
local baseline=src.get(27)
local interrupted=assert(from.prepare(27,"fresh","arrival","Forest","server"))
assert(src.close(27))
local received=assert(to.arrive(27,"fresh","arrival","Forest","server","job"))
checkInventory(baseline,received)
assert(not device.open(27) and not device.open(27,interrupted.proof))
assert(not to.arrive(27,"fresh","arrival","Forest","server","secondJob"))
-- No close callback. Allow the abandoned destination lease to expire.
now+=cfg.leaseSeconds+5
checkInventory(baseline,assert(device.open(27)))
assert(not device.open(27,interrupted.proof))
assert(device.close(27))
checkInventory(baseline,assert(src.open(27)))
assert(src.close(27))
print("PASS interrupted destination, simultaneous device exclusion, lease expiry and item identity recovery")

-- Every pass changes the reserved job, including after a failed run.
route.enabled=true
route.tester=37
player.UserId=37
join={}
local seen={}
local current=assert(lobby.open(player))
for i=1,10 do
	player.ContinueRuins=nil
	lobby.travel(player)
	local departed=sent
	assert(departed.target==12 and not seen[departed.reservation])
	seen[departed.reservation]=true
	assert(src.close(37))
	lobby.forget(player)
	h.private=departed.reservation
	h.job="reserved-"..i
	checkInventory(current,assert(arena.open(player)))
	local abandoned=assert(arena.begin(player))
	local proof=assert(arena.begin(player))
	assert(abandoned.run~=proof.run)
	assert(not b.reward(37,abandoned.run..".exit",reward,"ash",abandoned))
	local receipt=proof.run..".exit"
	assert(b.reward(37,receipt,reward,"ash",proof))
	assert(not b.reward(37,receipt,reward,"ash",proof))
	local settled=dst.get(37)
	assert(settled.gold==current.gold+reward.gold)
	arena.travel(player,i%2==0)
	assert(sent.target==11)
	assert(dst.close(37))
	arena.forget(player)
	l.job="home-"..i
	current=assert(lobby.open(player))
	assert((player.ContinueRuins==true)==(i%2==0))
	assert(not current.pilotRun and current.clearedArena==1)
	checkInventory(settled,current)
	assert(not a.reward(37,receipt,reward,"ash"))
end
assert(src.close(37))
checkInventory(current,assert(device.open(37)))
assert(device.close(37))
print("PASS ten simulated private round trips, fresh reservations, restarts, replay denial and final rejoin")
