--!nonstrict
local function finite(n)
	return type(n)=="number" and n==n and n>-math.huge and n<math.huge
end
local function equipped(profile)
	if not profile.equipped then return nil end
	for _,v in profile.items do if v.uid==profile.equipped then return v end end
	return nil
end
local function calculate(config,level,item,boost)
	assert(finite(level) and level%1==0 and level>=1 and level<=100)
	local bonus=level-1
	local stats={level=level,hp=100+bonus*5,defence=math.min(40,bonus*2),damage=0,
		speed=0,range=0,crit=0,cooldown=0,style="Unarmed"}
	if not item then return stats end
	local kit=config.weapons[item.id]
	assert(kit and finite(item.power) and item.power>0 and finite(item.speed) and item.speed>0)
	assert(finite(kit.reach) and finite(kit.crit))
	stats.damage=math.clamp(math.round(item.power+bonus*2),1,10000)
	if boost then stats.damage=math.min(10000,math.round(stats.damage*boost.damageScale)) end
	stats.speed=math.clamp(item.speed,0.4,3)
	stats.cooldown=1/stats.speed
	stats.range=math.clamp(kit.reach,2,60)
	stats.crit=math.clamp(kit.crit+bonus*0.001,0,0.5)
	stats.style,stats.ability=kit.style,kit.ability
	stats.skillCooldown=config.actions[kit.ability].cooldown
	return stats
end
local function damage(power,scale,defence,crit,sample)
	assert(finite(power) and finite(scale) and finite(defence) and finite(crit) and finite(sample))
	assert(power>0 and scale>0 and defence>=0 and sample>=0 and sample<=1)
	local critical=sample<math.clamp(crit,0,0.5)
	local amount=math.min(power,10000)*math.min(scale,10)*(if critical then 1.75 else 1)
	return math.clamp(math.round(amount*100/(100+math.min(defence,1000))),1,100000),critical
end
return table.freeze({calculate=calculate,equipped=equipped,damage=damage,finite=finite})
