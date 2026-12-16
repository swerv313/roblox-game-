--!nonstrict
-- Composes the small inventory, equipment and RNG rules for this single-slot milestone.
local defaults = table.freeze({capacity=30, cooldown=3, baseLuck=1, starter="reed"})
local function create(catalog, data, currency, adapter, nextId, sample)
	local settings = table.clone(defaults)
	local pool = catalog.active
	local function tune(seconds, capacity, luck)
		if type(seconds)~="number" or not (seconds>=0.25 and seconds<=60)
			or type(capacity)~="number" or not (capacity>=1 and capacity<=200 and capacity%1==0)
			or type(luck)~="number" or not (luck>=1 and luck<=10) then
			return false
		end
		local updated = catalog.forLuck(luck)
		pool = updated
		settings.cooldown, settings.capacity, settings.baseLuck = seconds, capacity, luck
		return true
	end
	local function deadline(p)
		if p.lastRoll then return p.lastRoll + settings.cooldown end
		return p.nextRoll
	end
	local function effectiveLuck(p)
		local luck=settings.baseLuck*p.luck.multiplier
		for _,multiplier in p.luck.modifiers do luck*=multiplier end
		return math.clamp(luck,1,10)
	end
	local function personal(p)
		local luck=effectiveLuck(p)
		if luck==settings.baseLuck then return pool end
		return catalog.forLuck(luck)
	end
	local function enrich(entry)
		local row=pool.byId[entry.id]
		assert(row,"Unknown equipment definition")
		if entry.power==nil then entry.power=row.power end
		if entry.speed==nil then entry.speed=row.speed end
		if entry.rarity==nil then entry.rarity=row.rarity end
	end
	local function migrate(p)
		if p.version==1 then
			assert(p.items[1].id==settings.starter and p.starterClaimed~=false)
			for _, entry in p.items do enrich(entry) end
			if p.luck==nil then p.luck={multiplier=1,modifiers={}} end
			p.starterClaimed=true
			p.version=2
		end
		assert(p.version==2,"Unsupported version")
	end
	local function insert(p, id)
		local uid = nextId()
		local entry={uid=uid,id=id}
		enrich(entry)
		table.insert(p.items,entry)
		p.discovered[id] = true
		return uid
	end
	local function fresh(owner)
		local p = {version=2, starterClaimed=true, luck={multiplier=1,modifiers={}}, owner=owner, gold=0, essence=0, rolls=0, items={},
			discovered={}, settings={compact=false}, nextRoll=0}
		p.equipped = insert(p, settings.starter)
		return p
	end
	local function validate(p, owner)
		assert(p.version==2 and p.starterClaimed==true and p.owner==owner, "unsupported schema or owner")
		assert(type(p.luck.multiplier)=="number" and p.luck.multiplier>=1 and p.luck.multiplier<=10)
		for key,value in p.luck.modifiers do
			assert(type(key)=="string" and #key>0 and type(value)=="number" and value>=1 and value<=10)
		end
		assert(currency.valid(p.gold) and currency.valid(p.essence) and currency.valid(p.rolls))
		assert(type(p.settings.compact)=="boolean" and type(p.nextRoll)=="number"
			and p.nextRoll>=0 and p.nextRoll<math.huge)
		assert(#p.items==1+p.rolls and #p.items<=200 and p.items[1].id==settings.starter)
		if p.lastRoll~=nil then
			assert(type(p.lastRoll)=="number" and p.lastRoll>=0 and p.lastRoll<math.huge)
		end
		local owned = {}
		local count=0
		for index, entry in p.items do
			assert(type(index)=="number" and index%1==0 and index>=1 and index<=#p.items)
			assert(type(entry.uid)=="string" and #entry.uid>0 and #entry.uid<=64 and not owned[entry.uid])
			assert(pool.byId[entry.id] and p.discovered[entry.id]==true)
			assert(type(entry.power)=="number" and entry.power>0 and entry.power<=1000000)
			assert(type(entry.speed)=="number" and entry.speed>0 and entry.speed<=1000)
			local known=false
			for _, row in pool.rows do if row.rarity==entry.rarity then known=true; break end end
			assert(known)
			count+=1
			owned[entry.uid] = true
		end
		assert(count==#p.items)
		for id, flag in p.discovered do assert(type(id)=='string' and #id>0 and flag==true) end
		assert(p.equipped==nil or owned[p.equipped])
	end
	local profiles = data.new(adapter, validate, fresh, migrate)
	local function request(owner, action, uid, slot, now)
		return profiles.update(owner, function(p)
			if action=="Roll" and uid==nil and slot==nil then
				if #p.items>=settings.capacity then return "Inventory full · no roll used" end
				if now<deadline(p) then return "Roll is cooling down" end
				local result = catalog.draw(personal(p).rows, sample())
				insert(p, result.id)
				p.rolls += 1
				p.lastRoll = now
				p.nextRoll = now + settings.cooldown
			elseif action=="Equip" and slot=="Weapon" and type(uid)=="string" and #uid<=64 then
				for _, entry in p.items do
					if entry.uid==uid then
						p.equipped = uid
						return nil
					end
				end
				return "Item not owned"
			elseif action=="Unequip" and slot=="Weapon" and uid==nil then
				p.equipped = nil
			else
				return "Invalid equipment request"
			end
			return nil
		end)
	end
	local function snapshot(owner)
		local p = profiles.get(owner)
		if p then p.nextRoll = deadline(p) end
		return p
	end
	return {profiles=profiles, request=request, settings=settings, tune=tune, snapshot=snapshot,
		rows=function(p) return if p then personal(p).rows else pool.rows end,
		luck=effectiveLuck}
end
return create
