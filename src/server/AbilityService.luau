--!nonstrict
-- Pure combat rules. CombatService supplies time, validated stats and geometry.
local function begin(config,state,stats,action,now)
	if not stats or not stats.ability or (action~="Basic" and action~="Skill") then return nil end
	local skill=action=="Skill"
	local move=config.actions[if skill then stats.ability else stats.style]
	if not move or now<(state[action] or 0) or now<(state.lock or 0) then return nil end
	state[action]=now+(move.cooldown or stats.cooldown)
	state.lock=now+0.2
	return move,move.range or stats.range
end
local function allowed(move,range,distance,dot,height,cap,clear)
	return clear and distance>=0 and distance<=range and dot>=move.dot and height>=0 and height<=cap
end
local function strike(enemy,amount,player,now)
	if enemy.dead or enemy.hp<=0 or enemy.state=="Return" or not (amount>0 and amount<=100000) then return 0,false end
	local actual=math.min(enemy.hp,amount)
	enemy.hp-=actual
	if enemy.spec.kind~="dummy" then
		local prior=enemy.credit[player]
		enemy.credit[player]={damage=(if prior then prior.damage else 0)+actual,time=now}
	end
	if enemy.hp<=0 then
		enemy.dead=true
		enemy.state="Dead"
		enemy.untilTime=now+enemy.spec.respawn
		return actual,true
	end
	return actual,false
end
local function eligible(config,spec,contribution,now)
	return spec.kind~="dummy" and contribution.damage>=spec.health*config.contribution
		and now-contribution.time<=config.creditSeconds
end
local function drop(spec,sample)
	local total=0
	for _,row in spec.drops do
		total+=row.chance
		if sample<total then return row.id end
	end
	return nil
end
return table.freeze({begin=begin,allowed=allowed,strike=strike,eligible=eligible,drop=drop})
