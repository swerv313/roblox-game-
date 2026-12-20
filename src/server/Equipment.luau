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
		if p.version==2 then
			assert(#p.items==p.rolls+1,"Invalid v2 roll count")
			if p.level==nil then p.level=1 end
			if p.xp==nil then p.xp=0 end
			if p.dropCount==nil then p.dropCount=0 end
			if p.receipts==nil then p.receipts={} end
			p.version=3
		end
		assert(p.version==3,"Unsupported version")
		-- Earlier forest clears have server-generated GUID + exit receipts.
		if p.clearedArena==nil then
			p.clearedArena=0
			for _,key in p.receipts do
				if #key==40 and key:sub(-4)=="exit" then p.clearedArena=1 break end
			end
		end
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
		local p = {version=3, clearedArena=0, level=1, xp=0, dropCount=0, receipts={}, starterClaimed=true, luck={multiplier=1,modifiers={}}, owner=owner, gold=0, essence=0, rolls=0, items={},
			discovered={}, settings={compact=false}, nextRoll=0}
		p.equipped = insert(p, settings.starter)
		return p
	end
	local function validate(p, owner)
		assert(p.version==3 and p.starterClaimed==true and p.owner==owner, "unsupported schema or owner")
		assert(currency.valid(p.clearedArena) and p.clearedArena<=2)
		assert(type(p.luck.multiplier)=="number" and p.luck.multiplier>=1 and p.luck.multiplier<=10)
		for key,value in p.luck.modifiers do
			assert(type(key)=="string" and #key>0 and type(value)=="number" and value>=1 and value<=10)
		end
		assert(currency.valid(p.gold) and currency.valid(p.essence) and currency.valid(p.rolls))
		assert(type(p.settings.compact)=="boolean" and type(p.nextRoll)=="number"
			and p.nextRoll>=0 and p.nextRoll<math.huge)
		assert(currency.valid(p.level) and p.level>=1 and p.level<=100 and currency.valid(p.xp))
		assert(p.xp<40+20*p.level and currency.valid(p.dropCount))
		assert(type(p.receipts)=="table" and #p.receipts<=64)
		for i,receipt in p.receipts do
			assert(type(i)=="number" and type(receipt)=="string" and #receipt<=64)
		end
		assert(#p.items==1+p.rolls+p.dropCount and p.items[1].id==settings.starter)
		if p.lastRoll~=nil then
			assert(type(p.lastRoll)=="number" and p.lastRoll>=0 and p.lastRoll<math.huge)
		end
		local owned = {}
		local overflow,extra={},0
		local count=0
		for index, entry in p.items do
			assert(type(index)=="number" and index%1==0 and index>=1 and index<=#p.items)
			assert(type(entry.uid)=="string" and #entry.uid>0 and #entry.uid<=64 and not owned[entry.uid])
			assert(pool.byId[entry.id] and p.discovered[entry.id]==true)
			if entry.clearCopies~=nil then
				assert(currency.valid(entry.clearCopies) and entry.clearCopies>=1 and not overflow[entry.id])
				overflow[entry.id]=true
				extra+=1
			end
			assert(type(entry.power)=="number" and entry.power>0 and entry.power<=1000000)
			assert(type(entry.speed)=="number" and entry.speed>0 and entry.speed<=1000)
			local known=false
			for _, row in pool.rows do if row.rarity==entry.rarity then known=true; break end end
			assert(known)
			count+=1
			owned[entry.uid] = true
		end
		assert(count==#p.items and count-extra<=200)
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
	-- Internal only. The live encounter seals its death before invoking this transaction.
	local function reward(owner,receipt,spec,dropId,arrival)
		if spec.guaranteed and not pool.byId[dropId] then return nil,"Missing clear gear" end
		local result={}
		local saved,reason=profiles.update(owner,function(p)
			-- Offline transfer pilot. Bind the clear and the grant to the same draft.
			if arrival or (p.pilotRun and spec.guaranteed) then
				local run=p.pilotRun
				if not run or not arrival or not spec.guaranteed or run.settled or run.generation~=arrival.generation
					or run.id~=arrival.run or receipt~=run.id..".exit" then return "Invalid settlement" end
				run.settled=true
			end
			if table.find(p.receipts,receipt) then return "Already rewarded" end
			assert(type(receipt)=="string" and #receipt>0 and spec.kind~="dummy")
			assert(currency.valid(spec.xp) and spec.xp>0)
			local function grant(key,amount)
				assert(currency.valid(amount))
				local delta=math.min(amount,1000000000-p[key])
				if delta>0 then assert(currency.grant(p,key,delta)) end
				result[key]=delta
			end
			grant("gold",spec.gold)
			grant("essence",spec.essence+((dropId and not spec.guaranteed and #p.items>=settings.capacity) and 2 or 0))
			local level=p.level
			local remaining=spec.xp
			result.xp=0
			while remaining>0 and p.level<100 do
				local need=40+20*p.level
				local add=math.min(remaining,need-p.xp)
				p.xp+=add
				result.xp+=add
				remaining-=add
				if p.xp==need then p.level+=1; p.xp=0 end
			end
			if p.level>level then result.level=p.level end
			if dropId then
				assert(pool.byId[dropId])
				if spec.guaranteed or #p.items<settings.capacity then
					-- One equippable overflow stack per weapon, independent of normal rolls.
					local stack
					if spec.guaranteed then
						for _,entry in p.items do
							if entry.id==dropId and entry.clearCopies then stack=entry break end
						end
					end
					if stack then
						stack.clearCopies+=1
					else
						local overflow=spec.guaranteed and #p.items>=settings.capacity
						insert(p,dropId)
						p.dropCount+=1
						if overflow then p.items[#p.items].clearCopies=1 end
					end
					result.item=pool.byId[dropId].name
				else
					result.full=true
				end
			end
			if spec.arena then p.clearedArena=math.max(p.clearedArena,spec.arena) end
			if #p.receipts==64 then table.remove(p.receipts,1) end
			table.insert(p.receipts,receipt)
			return nil
		end)
		if not saved then return nil,reason end
		return result
	end
	local function snapshot(owner)
		local p = profiles.get(owner)
		if p then p.nextRoll = deadline(p) end
		return p
	end
	return {profiles=profiles, reward=reward, request=request, settings=settings, tune=tune, snapshot=snapshot,
		rows=function(p) return if p then personal(p).rows else pool.rows end,
		luck=effectiveLuck}
end
return create
