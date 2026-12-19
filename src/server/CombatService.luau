--!nonstrict
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local config=require(script.Parent.CombatConfig)
local stats=require(script.Parent.StatService)
local rules=require(script.Parent.AbilityService)
local EnemyService=require(script.Parent.EnemyService)

return function(engine,catalog,canAct,send)
	local storage=game:GetService("ReplicatedStorage")
	assert(not storage:FindFirstChild("DungeonCombat") and not workspace:FindFirstChild("CourtyardEncounters"))
	for id in catalog.active.byId do
		local kit=config.weapons[id]
		assert(kit and config.actions[kit.style] and config.actions[kit.ability],"Incomplete weapon "..id)
	end
	for _,spec in config.enemies do
		local sum=0
		for _,row in spec.drops or {} do
			assert(catalog.active.byId[row.id] and row.chance>0)
			sum+=row.chance
		end
		assert(sum<=1)
	end
	local fx=Instance.new("RemoteEvent")
	fx.Name="DungeonCombat"
	local states={}
	local rng=Random.new()
	local arena
	local function clear(from,to,character,targetModel)
		local params=RaycastParams.new()
		params.FilterType=Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances={arena.folder,character,targetModel}
		params.RespectCanCollide=true
		return not workspace:Raycast(from,to-from,params)
	end
	arena=EnemyService.new(config,fx,stats,function() return HttpService:GenerateGUID(false) end,clear)
	local function forget(player)
		local state=states[player]
		if state and state.died then state.died:Disconnect() end
		states[player]=nil
		for _,e in arena.slots do e.credit[player]=nil end
	end
	local function refresh(player,p)
		local char=player.Character
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health<=0 then return end
		local item=stats.equipped(p)
		local s=states[player]
		if not s or s.character~=char then
			forget(player)
			s={character=char,rate=0,defence=0}
			states[player]=s
			s.died=hum.Died:Connect(function() forget(player) end)
		end
		local boost=engine.testBoosts[player]
		if boost then hum.WalkSpeed=boost.walkSpeed end
		local v=stats.calculate(config,p.level,item,boost)
		s.defence=v.defence
		if hum.MaxHealth~=v.hp then
			local missing=hum.MaxHealth-hum.Health
			hum.MaxHealth=v.hp
			hum.Health=math.clamp(v.hp-missing,1,v.hp)
		end
		char:SetAttribute("WeaponStyle",v.style)
		char:SetAttribute("CanFight",item~=nil)
	end
	local dungeon=require(script.Parent.DungeonService)(engine,canAct,send,refresh,fx,arena,stats)
	local function living(player)
		local s=states[player]
		if not s or s.character~=player.Character or not canAct(player) or not engine.profiles.ready(player.UserId) then return end
		local root=s.character:FindFirstChild("HumanoidRootPart")
		local hum=s.character:FindFirstChildOfClass("Humanoid")
		if not root or not hum or not (hum.Health>0) or not dungeon.allowed(player,root.Position) then return end
		return {pos=root.Position,hum=hum,character=s.character,defence=s.defence}
	end
	local function defeat(e,now)
		e.model:Destroy()
		-- Do not retain the old GUI through its display closure during respawn.
		e.model,e.display,e.target=nil,nil,nil
		if e.spec.kind=="dummy" then return end
		for player,credit in e.credit do
			local t=living(player)
			if t and (t.pos-e.pos).Magnitude<=60 and rules.eligible(config,e.spec,credit,now) then
				local drop=rules.drop(e.spec,rng:NextNumber())
				local result,reason=engine.reward(player.UserId,e.id,e.spec,drop)
				if result then
					refresh(player,engine.profiles.get(player.UserId))
					send(player,"Progress")
					fx:FireClient(player,"Reward",result)
				else
					warn("[Combat] Reward refused",reason)
				end
			end
		end
		e.credit={}
	end
	local function targetList(t,aim,move,range,run)
		local matches={}
		for _,e in (if run then run.slots else arena.slots) do
			if e.dead or e.invulnerable or e.state=="Return" then continue end
			if e.spec.kind~="dummy" and Vector3.new(t.pos.X,0,t.pos.Z).Magnitude<=config.sanctuary then continue end
			local delta=e.pos-t.pos
			local flat=Vector3.new(delta.X,0,delta.Z)
			local dot=if flat.Magnitude<0.1 then 1 else flat.Unit:Dot(aim)
			local dist=delta.Magnitude
			if dist<=range and rules.allowed(move,range,dist,dot,math.abs(delta.Y),config.maxHeight,
				clear(t.pos,e.pos,t.character,e.model)) then
				table.insert(matches,{enemy=e,score=if move.shape=="bolt" then (1-dot)*120+dist*0.04 else dist})
			end
		end
		table.sort(matches,function(a,b) return a.score<b.score end)
		return matches
	end
	local attack=fx.OnServerEvent:Connect(function(player,action,aim,...)
		local current=dungeon.get(player)
		if current and current.restore then return end
		local s=states[player]
		local now=workspace:GetServerTimeNow()
		if not s or now<s.rate then return end
		s.rate=now+0.08
		if select("#",...)>0 or (action~="Basic" and action~="Skill") or typeof(aim)~="Vector3" then return end
		if not (aim.Magnitude>0.98 and aim.Magnitude<1.02 and math.abs(aim.Y)<0.01) then return end
		local t=living(player)
		if not t or (s.blockedUntil or 0)>now then return end
		if s.previous and (t.pos-s.previous).Magnitude>12 then return end
		local p=engine.profiles.get(player.UserId)
		if not p then return end
		local v=stats.calculate(config,p.level,stats.equipped(p),engine.testBoosts[player])
		local move,range=rules.begin(config,s,v,action,now)
		if not move then return end
		aim=Vector3.new(aim.X,0,aim.Z).Unit
		local run=dungeon.get(player)
		local matches=targetList(t,aim,move,range,run)
		local fx=if run then run.fx else fx
		local endpoint=if matches[1] then matches[1].enemy.pos else t.pos+aim*range
		fx:FireAllClients("Swing",player,move.shape,t.pos,endpoint,range,v.cooldown)
		for i=1,math.min(move.limit,#matches) do
			local e=matches[i].enemy
			local amount,critical=stats.damage(v.damage,move.mult,e.spec.defence,v.crit,rng:NextNumber())
			if run and run.ruins then amount=dungeon.incoming(run,e,amount) end
			local hit,killed=rules.strike(e,amount,player,now)
			if hit>0 then
				if e.spec.kind=="dummy" and not killed then e.untilTime=now+5 end
				e.display(e.hp,e.state)
				fx:FireAllClients("Hit",e.pos,hit,critical,if killed then "Defeat" else "Strike")
				if killed then
					if run then dungeon.kill(run,e) else defeat(e,now) end
				end
			end
		end
	end)
	fx.Parent=storage
	local targets={}
	local elapsed=0
	local heartbeat=RunService.Heartbeat:Connect(function(dt)
		elapsed+=dt
		if elapsed<config.tickSeconds then return end
		local now=workspace:GetServerTimeNow()
		for player,s in states do
			local t=living(player)
			if t then
				if s.previous and (s.previous-t.pos).Magnitude>math.max(12,elapsed*38) then s.blockedUntil=now+0.6 end
				s.previous=t.pos
				if not dungeon.get(player) then targets[player]=t end
			end
		end
		dungeon.step(now,math.min(elapsed,0.25),living)
		arena.step(targets,now,math.min(elapsed,0.25))
		table.clear(targets)
		elapsed=0
	end)
	return {refresh=refresh,forget=forget,stop=function()
		heartbeat:Disconnect()
		dungeon.stop()
		attack:Disconnect()
		for player in states do forget(player) end
	end}
end
