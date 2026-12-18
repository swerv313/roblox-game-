-- Server-only random plan. One peaceful and one guarded cache without replacement.
local Rules={}
function Rules.plan(def,integer,unit)
	local caves,plan={},{}
	for i,r in def.rooms do
		local wave={}
		for j=1,integer(r.min,r.max) do
			wave[j]=r.pool[integer(1,#r.pool)]
		end
		if r.cave then table.insert(caves,i) end
		plan[i]={wave=wave}
	end
	if unit()<def.scoutChance then plan[integer(2,#plan-1)].wave[1]="scout" end
	local a=table.remove(caves,integer(1,#caves))
	plan[a].cache="quiet"
	plan[caves[integer(1,#caves)]].cache="guarded"
	if unit()<def.carrierChance then plan[integer(2,#plan-1)].carrier=true end
	return plan
end
-- Keep clearings level and ease around the bluffs between them.
function Rules.center(def,z)
	local px,pz=0,5
	for _,room in def.rooms do
		if z>=room.z+36 then
			local t=math.clamp((pz-z)/(pz-room.z-36),0,1)
			return px+(room.x-px)*t*t*(3-2*t)
		end
		if z>=room.z-46 then return room.x end
		px,pz=room.x,room.z-46
	end
	return px
end
-- The play volume is enclosed physically. This check only gates gameplay actions.
Rules.canopy=96
function Rules.inBounds(def,index,open,q)
	local room=def.rooms[index]
	return q.Y>=-6 and q.Y<=Rules.canopy+2 and q.Z<17
		and q.Z>=(if open then room.z-67 else room.z-44)
		and math.abs(q.X-Rules.center(def,q.Z))<76
end
function Rules.remaining(slots,group)
	local n=0
	for _,e in slots do
		if e.group==group and not e.dead then n+=1 end
	end
	return n
end
function Rules.caveHint(kind)
	if kind=="guarded" then return "Defeat the guard to open the chest" end
	if kind=="quiet" then return "A chest waits beyond the roots" end
	return "Only crystals here · no chest this run"
end
function Rules.canOpen(run,room,distance)
	return run.index>=room and run.plan[room].cache and not run.paid["chest"..room]
		and distance<=9 and Rules.remaining(run.slots,room)==0
end
return Rules
