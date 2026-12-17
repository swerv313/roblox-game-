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
	local a=table.remove(caves,integer(1,#caves))
	plan[a].cache="quiet"
	plan[caves[integer(1,#caves)]].cache="guarded"
	if unit()<def.carrierChance then plan[integer(2,#plan)].carrier=true end
	return plan
end
function Rules.remaining(slots,group)
	local n=0
	for _,e in slots do
		if e.group==group and not e.dead then n+=1 end
	end
	return n
end
function Rules.canOpen(run,room,distance)
	return run.index>=room and run.plan[room].cache and not run.paid["chest"..room]
		and distance<=9 and Rules.remaining(run.slots,room)==0
end
return Rules
