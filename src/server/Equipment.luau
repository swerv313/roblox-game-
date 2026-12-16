--!nonstrict
-- Composes the small inventory, equipment and RNG rules for this single-slot milestone.
local settings = table.freeze({capacity=30, cooldown=3, baseLuck=1, starter="reed"})
local function create(catalog, data, currency, adapter, nextId, sample)
	local pool = catalog.active
	local function insert(p, id)
		local uid = nextId()
		table.insert(p.items, {uid=uid, id=id})
		p.discovered[id] = true
		return uid
	end
	local function fresh(owner)
		local p = {version=1, owner=owner, gold=0, essence=0, rolls=0, items={},
			discovered={}, settings={compact=false}, nextRoll=0}
		p.equipped = insert(p, settings.starter)
		return p
	end
	local function validate(p, owner)
		assert(p.version==1 and p.owner==owner, "unsupported schema or owner")
		assert(currency.valid(p.gold) and currency.valid(p.essence) and currency.valid(p.rolls))
		assert(type(p.settings.compact)=="boolean" and type(p.nextRoll)=="number"
			and p.nextRoll>=0 and p.nextRoll<math.huge)
		assert(#p.items==1+p.rolls and #p.items<=settings.capacity and p.items[1].id==settings.starter)
		local owned, found = {}, {}
		for index, entry in p.items do
			assert(type(index)=="number" and index%1==0 and index>=1 and index<=#p.items)
			assert(type(entry.uid)=="string" and #entry.uid>0 and #entry.uid<=64 and not owned[entry.uid])
			assert(pool.byId[entry.id] and p.discovered[entry.id]==true)
			owned[entry.uid], found[entry.id] = true, true
		end
		for id, flag in p.discovered do assert(found[id] and flag==true) end
		assert(p.equipped==nil or owned[p.equipped])
	end
	local profiles = data.new(adapter, validate, fresh)
	local function request(owner, action, uid, slot, now)
		return profiles.update(owner, function(p)
			if action=="Roll" and uid==nil and slot==nil then
				if #p.items>=settings.capacity then return "Inventory full · no roll used" end
				if now<p.nextRoll then return "Roll is cooling down" end
				local result = catalog.draw(pool.rows, sample())
				insert(p, result.id)
				p.rolls += 1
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
	return {profiles=profiles, request=request, settings=settings}
end
return create
