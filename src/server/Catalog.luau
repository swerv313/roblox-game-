--!strict
-- Only normalized public rows are sent to clients.
export type Rarity = {id: string, weight: number, color: string, enabled: boolean}
export type Item = {id: string, name: string, rarity: string, power: number, speed: number, weight: number}
export type Row = {id: string, name: string, rarity: string, power: number, speed: number,
	color: string, chance: number, rarityChance: number, upper: number}
local rarities: {Rarity} = {
	{id="Common", weight=7374749, color="CAD9E6", enabled=true},
	{id="Uncommon", weight=2000000, color="74E7A4", enabled=true},
	{id="Rare", weight=500000, color="75C6FF", enabled=true},
	{id="Epic", weight=100000, color="C4A0FF", enabled=true},
	{id="Legendary", weight=20000, color="FFD174", enabled=true},
	{id="Mythical", weight=4000, color="FF7995", enabled=true},
	{id="Divine", weight=1000, color="62F4ED", enabled=true},
}
local items: {Item} = {
	{id="reed", name="Reed Sabre", rarity="Common", power=8, speed=1.4, weight=2},
	{id="flint", name="Flint Edge", rarity="Common", power=11, speed=1, weight=2},
	{id="ash", name="Ash Longblade", rarity="Common", power=14, speed=0.8, weight=1},
	{id="vale", name="Vale Thorn", rarity="Uncommon", power=10, speed=1.6, weight=1},
	{id="rain", name="Rainsteel", rarity="Uncommon", power=16, speed=1, weight=1},
	{id="mist", name="Mist Carver", rarity="Rare", power=12, speed=1.8, weight=1},
	{id="tide", name="Tidebreaker", rarity="Rare", power=25, speed=0.9, weight=1},
	{id="veil", name="Veil Needle", rarity="Epic", power=15, speed=2, weight=1},
	{id="gale", name="Gale Shard", rarity="Epic", power=24, speed=1.3, weight=1},
	{id="sun", name="Sun Reliquary", rarity="Legendary", power=35, speed=1.2, weight=1},
	{id="rose", name="Rose Eclipse", rarity="Mythical", power=34, speed=1.6, weight=1},
	{id="sky", name="Sky Testament", rarity="Divine", power=42, speed=1.7, weight=1},
}

local function positive(n: number): boolean
	return type(n) == "number" and n > 0 and n < math.huge
end

local function compile(tiers: {Rarity}, definitions: {Item})
	local sums: {[string]: number} = {}
	local ids: {[string]: boolean} = {}
	for _, r in tiers do
		assert(type(r.id)=="string" and #r.id>0 and not sums[r.id], "duplicate or invalid rarity")
		assert(positive(r.weight) and type(r.enabled)=="boolean" and type(r.color)=="string"
			and r.color:match("^%x%x%x%x%x%x$"), "invalid rarity: "..r.id)
		sums[r.id] = 0
	end
	for _, item in definitions do
		assert(type(item.id)=="string" and #item.id>0 and not ids[item.id], "duplicate or invalid item")
		assert(sums[item.rarity] and positive(item.weight) and positive(item.power) and positive(item.speed)
			and type(item.name)=="string" and #item.name>0, "invalid item: "..item.id)
		ids[item.id] = true
		sums[item.rarity] += item.weight
	end
	local total = 0
	for _, r in tiers do
		if r.enabled and sums[r.id]>0 then total += r.weight end
	end
	assert(positive(total), "empty pool or overflow")
	local rows: {Row} = {}
	local byId: {[string]: Row} = {}
	local cursor = 0
	for _, r in tiers do
		if not r.enabled then continue end
		for _, item in definitions do
			if item.rarity ~= r.id then continue end
			local chance = r.weight / total * (item.weight / sums[r.id])
			assert(cursor + chance > cursor, "weight below numeric precision")
			cursor += chance
			local row: Row = {id=item.id, name=item.name, rarity=r.id, color=r.color, power=item.power,
				speed=item.speed, chance=chance, rarityChance=r.weight/total, upper=cursor}
			table.insert(rows, row)
			byId[row.id] = row
		end
	end
	rows[#rows].upper = 1
	for _, row in rows do table.freeze(row) end
	return {rows=table.freeze(rows), byId=table.freeze(byId)}
end

local function draw(rows: {Row}, unit: number): Row
	assert(unit >= 0 and unit <= 1, "invalid random sample")
	for _, row in rows do
		if unit < row.upper then return row end
	end
	return rows[#rows]
end

-- Higher tiers have progressively greater sensitivity. Common stays at base weight.
local ruins={
	{"cleaver","Ruined Cleaver","Epic","C4A0FF",32,1.12},
	{"longbow","Forgotten Longbow","Epic","C4A0FF",24,1.42},
	{"runestaff","Runebound Staff","Legendary","FFB842",36,1.15},
	{"sentinelBlade","Sentinel's Blade","Legendary","FFB842",31,1.58},
	{"colossus","Ancient Colossus","Mythical","FF7995",58,.92},
}
local exclusive: {[string]: Row}={}
for _,a in ruins do
	local row: any={id=a[1],name=a[2],rarity=a[3],color=a[4],power=a[5],speed=a[6],chance=0,rarityChance=0,upper=0}
	exclusive[row.id]=table.freeze(row)
end
table.freeze(exclusive)
local function forLuck(luck: number)
	assert(luck>=1 and luck<=10, "luck outside supported range")
	local adjusted: {Rarity} = {}
	for i, rarity in rarities do
		local r = table.clone(rarity)
		r.weight *= luck ^ ((i-1)/(#rarities-1))
		table.insert(adjusted, r)
	end
	local pool=compile(adjusted,items)
	local byId=table.clone(pool.byId)
	for id,item in exclusive do byId[id]=item end
	byId.thorn=table.freeze({id="thorn",name="Thornblade",rarity="Epic",color="C4A0FF",
		power=22,speed=1.5,chance=0,rarityChance=0,upper=0})
	return {rows=pool.rows,byId=table.freeze(byId)}
end
local active = forLuck(1)
assert(active.byId.reed, "starter must be enabled")
return table.freeze({exclusive=exclusive,active=active, forLuck=forLuck, compile=compile, draw=draw})
