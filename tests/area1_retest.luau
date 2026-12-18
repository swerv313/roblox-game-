-- Exhaust all six equally likely ordered selections of quiet and guarded caves.
local def=require("../src/server/DungeonConfig")
local rules=require("../src/server/DungeonRules")
local empty={}
for first=1,3 do
	for second=1,2 do
		local picks={first,second}
		local plan
		local count=0
		local function integer(a,b)
			count+=1
			return a
		end
		rules.plan(def,integer,function() return 1 end)
		local n=0
		plan=rules.plan(def,function(a,b)
			n+=1
			if n>count-2 then return picks[n-count+2] end
			return a
		end,function() return 1 end)
		local missing=0
		for _,i in {2,4,5} do
			local kind=plan[i].cache
			if not kind then
				missing+=1
				empty[i]=(empty[i] or 0)+1
				assert(rules.caveHint(kind):find("no chest"))
			elseif kind=="guarded" then assert(rules.caveHint(kind):find("guard"))
			else assert(rules.caveHint(kind):find("chest")) end
		end
		assert(missing==1)
	end
end
for _,i in {2,4,5} do assert(empty[i]==2) end
local spec=def.enemies.sentinel
assert(spec.windup*16>spec.reach and spec.windup*spec.haste*16>spec.reach)
assert(spec.followWindup*16>spec.radius and spec.health==860 and spec.damage==26)
print("PASS six cache permutations, rune messages and Sentinel timing bounds")
