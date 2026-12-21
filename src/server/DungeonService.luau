-- Solo, server-owned route. A client can only start or leave its own session.
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local forest=if script.Parent:FindFirstChild("DungeonConfig") then require(script.Parent.DungeonConfig) else nil
local ruins=if script.Parent:FindFirstChild("RuinsConfig") then require(script.Parent.RuinsConfig) else nil
local buildRuins=if script.Parent:FindFirstChild("RuinsMap") then require(script.Parent.RuinsMap) else nil
local combat=if script.Parent:FindFirstChild("RuinsCombat") then require(script.Parent.RuinsCombat) else nil
local rules=require(script.Parent.DungeonRules)
local map=if script.Parent:FindFirstChild("ForestMap") then require(script.Parent.ForestMap) else nil
local drop=require(script.Parent.AbilityService).drop
local v=Vector3.new
local function prompt(part,action,title,callback)
	local p=Instance.new("ProximityPrompt")
	p.ObjectText,p.ActionText=title,action
	p.MaxActivationDistance,p.HoldDuration,p.RequiresLineOfSight=8,0.25,false
	p.Triggered:Connect(callback)
	p.Parent=part
	return p
end
return function(engine,canAct,send,refresh,fx,arena,stats)
	local pilot=engine.pilot
	local remote=Instance.new("RemoteEvent")
	remote.Name="DungeonRun"
	local runs,occupied,rate={},{},{}
	local rng=Random.new()
	local function allowed(player,pos)
		local r=runs[player]
		if not r then return pos.Magnitude<90 end
		return rules.inBounds(r.def,r.index,r.open,pos-r.origin)
	end
	local function valid(r,part)
		local p=r.player
		local root=r.char:FindFirstChild("HumanoidRootPart")
		return runs[p]==r and not r.ending and p.Character==r.char and root and r.hum.Health>0 and canAct(p)
			and allowed(p,root.Position) and (part.Position-root.Position).Magnitude<=9
	end
	local function release(r)
		local root=r.landing
		if not root then return end
		r.landing=nil
		if root.Parent then
			root.AssemblyLinearVelocity=Vector3.zero
			root.AssemblyAngularVelocity=Vector3.zero
			root.Anchored=r.wasAnchored
		end
	end
	local function confirm(p,id)
		local r=runs[p]
		if not r or r.id~=id or not r.landing or p.Character~=r.char or r.hum.Health<=0 then return end
		local params=RaycastParams.new()
		params.FilterType=Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances={r.folder}
		params.RespectCanCollide=true
		local hit=workspace:Raycast(r.origin+v(0,5,0),v(0,-6,0),params)
		if hit and math.abs(hit.Position.Y-r.origin.Y)<.7 then release(r) end
	end
	-- Retain only the finished scene, never an active combat session.
	local completed={}
	local function clearCompleted(p)
		local scene=completed[p]
		if not scene then return end
		completed[p],occupied[scene.slot]=nil,nil
		if scene.root.Parent then scene.root.Anchored=scene.anchored end
		scene.folder:Destroy()
	end
	local function finish(r,outcome)
		local p=r.player
		if runs[p]~=r then return end
		runs[p],occupied[r.slot]=nil,nil
		if r.restore then r.restore() end
		release(r)
		local alive=p.Character==r.char and r.hum.Health>0
		local root=alive and r.char:FindFirstChild("HumanoidRootPart")
		local hold=(outcome=="Trail cleared" or (r.arrival~=nil and outcome=="Left early")) and root~=nil and alive
		if hold then
			occupied[r.slot]=true
			completed[p]={slot=r.slot,folder=r.folder,root=root,anchored=if r.beforeEnding==nil then root.Anchored else r.beforeEnding,cleared=outcome=="Trail cleared",ruins=r.ruins}
			root.Anchored=true
			for _,obj in r.folder:GetDescendants() do
				if obj:IsA("ProximityPrompt") then obj.Enabled=false end
			end
		else
			r.folder:Destroy()
			if root and r.beforeEnding~=nil then root.Anchored=r.beforeEnding end
			if not outcome then return end
			if alive then r.char:PivotTo(CFrame.new(0,5,4)) end
		end
		remote:FireClient(p,"Result",outcome,r.total,workspace:GetServerTimeNow()-r.start,hold)
	end
	local function grant(r,key,spec)
		if r.paid[key] or runs[r.player]~=r then return false end
		local p=r.player
		local proof=if key=="exit" then r.arrival else nil
		local receipt=if proof then r.id..".exit" else r.id..key
		local result=engine.reward(p.UserId,receipt,spec,r.drops[key],proof)
		if not result then
			remote:FireClient(p,"Note","Save unavailable · try again")
			return false
		end
		r.paid[key]=true
		for _,k in {"gold","xp","essence"} do r.total[k]+=result[k] end
		if result.item then table.insert(r.total.items,result.item) end
		refresh(p,engine.profiles.get(p.UserId))
		send(p,"Progress")
		if key~="exit" then fx:FireClient(p,"Reward",result) end
		return true
	end
	local function spawn(r,kind,x,z,group)
		local e=arena.spawn(r.folder,r.def.enemies[kind],r.origin+v(x,rules.floorAt(r.def,z)+(if kind=="slime" then 1.55 else 2.9),z),group)
		table.insert(r.slots,e)
		return e
	end
	local function wave(r,i)
		local def=r.def
		r.index,r.open,r.reinforce=i,false,def.rooms[i].reinforce
		r.attuned=false
		local room,plan=def.rooms[i],r.plan[i]
		if r.ruins then
			for j,kind in room.wave do
				local x=(j-(#room.wave+1)/2)*(if i==4 or i==5 then 4 else 6)
				local z=if i==6 then 0 else (j%3-1)*10
				local e=spawn(r,kind,room.x+x,room.z+z,"path")
				if i==6 then
					r.boss=e
					e.invulnerable=true
					e.state="Dormant"
					e.pos=e.home+v(0,14,-52)
					e.model:PivotTo(CFrame.lookAt(e.pos-v(0,1,0),e.pos-v(0,1,0)+Vector3.zAxis)*CFrame.Angles(-.32,0,0))
					e.model.PrimaryPart.Vitals.Enabled=false
					e.model:SetAttribute("State",e.state)
				end
			end
			if i<4 then r.note(room.name) end
			return
		end
		for j,kind in plan.wave do
			spawn(r,kind,room.x+(j-(#plan.wave+1)/2)*5+rng:NextNumber(-2,2),room.z+rng:NextNumber(-12,9),"path")
		end
		if plan.cache=="guarded" then
			local e=spawn(r,"slime",room.x+room.cave*55,room.z-3,i)
			e.spec=table.clone(e.spec)
			e.spec.detect,e.spec.leash=20,24
		end
		if plan.carrier then
			local e=spawn(r,"carrier",room.x,room.z+12,"bonus")
			e.center=r.origin+v(room.x,2.9,room.z)
		end
	end
	local function start(r)
		local def=r.def
		local p=r.player
		r.folder.Name="Forest_"..p.UserId
		r.plan=if r.ruins then {} else rules.plan(def,function(a,b) return rng:NextInteger(a,b) end,function() return rng:NextNumber() end)
		r.theme=def.themes[rng:NextInteger(1,#def.themes)]
		r.fx={FireAllClients=function(_,...) fx:FireClient(p,...) end}
		local exit=(if r.ruins then buildRuins else map)(r,def,rng)
		if r.ruins then
			r.shots={}
			local remaining=3
			for _,glyph in r.glyphs do
				local button
				button=prompt(glyph,"Attune","Ancient rune",function(who)
					if who~=p or not button.Enabled or r.index~=3 or not valid(r,glyph) then return end
					button.Enabled=false
					for _,a in glyph:GetChildren() do
						if a:IsA("PointLight") or a:IsA("BasePart") then a.Color=Color3.fromHex("59FFDD") end
					end
					remaining-=1
					r.attuned=remaining==0
					r.note("Temple runes  ·  "..(3-remaining).." / 3")
				end)
			end
			local lift
			lift=prompt(r.altar,"Dispel","Central rune",function(who)
				if who~=p or not r.shell or not r.boss or not r.boss.invulnerable or not valid(r,r.altar) then return end
				if rules.remaining(r.slots,"crystal")>0 then r.note("Break the remaining crystals") return end
				r.boss.invulnerable=false
				r.shell:Destroy()
				r.shell=nil
				lift.Enabled=false
				r.note("Barrier shattered")
			end)
			lift.Enabled=false
			r.dispel=lift
			r.drops.relic=drop(def.rewards.chest,rng:NextNumber())
			local mimic=rng:NextNumber()<def.mimicChance
			local button
			button=prompt(r.cache,"Open","Sunken reliquary",function(who)
				if who~=p or not button.Enabled or r.index<3 or not valid(r,r.cache) then return end
				if mimic then
					mimic=false
					local q=r.cache.Position-r.origin
					spawn(r,"mimic",q.X,q.Z+6,"mimic")
					r.note("Stone Mimic · defeat it to claim the cache")
				elseif rules.remaining(r.slots,"mimic")==0 and grant(r,"relic",def.rewards.chest) then
					button.Enabled=false
					r.total.chests+=1
					r.cache:Destroy()
				end
			end)
		end
		for i,room in def.rooms do
			if room.cave then
				assert((r.plan[i].cache~=nil)==(r.chests[i]~=nil),"Cave layout mismatch")
				if game:GetService("RunService"):IsStudio() then
					print(("[Forest] Clearing %d cave: %s"):format(i,r.plan[i].cache or "crystals"))
				end
			end
		end
		for i,shrine in r.shrines do
			local activate
			activate=prompt(shrine,"Awaken","Moonwell",function(who)
				if who~=p or not valid(r,shrine) or r.index~=i then return end
				if rules.remaining(r.slots,"path")~=0 then
					remote:FireClient(p,"Note","Clear the glade first")
					return
				end
				r.attuned=true
				activate.Enabled=false
				shrine.Color=Color3.fromHex("74FFF4")
			end)
		end
		for i,stone in r.keys do
			local wake
			wake=prompt(stone,"Touch rune","Whispering stone",function(who)
				if who~=p or not valid(r,stone) or not r.doors[i].Parent or r.index<i then return end
				wake.Enabled=false
				local gate=r.doors[i]
				if gate:GetAttribute("Opening") then return end
				gate:SetAttribute("Opening",true)
				local tween=game:GetService("TweenService")
				local info=TweenInfo.new(1.15,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut)
				local function lift(part)
					tween:Create(part,info,{CFrame=part.CFrame+Vector3.yAxis*16}):Play()
				end
				for _,rib in gate:GetChildren() do lift(rib) end
				lift(gate)
				task.delay(info.Time,function()
					if gate.Parent then gate:Destroy() end
				end)
				remote:FireClient(p,"Note",rules.caveHint(r.plan[i].cache))
			end)
		end
		for i,chest in r.chests do
			local key="chest"..i
			r.drops[key]=drop(def.rewards.chest,rng:NextNumber())
			local button
			button=prompt(chest,"Open","Hidden cache",function(who)
				if who~=p or not valid(r,chest) then return end
				if r.doors[i].Parent then return end
				if not rules.canOpen(r,i,(r.char.HumanoidRootPart.Position-chest.Position).Magnitude) then
					remote:FireClient(p,"Note","Defeat the cave guard first")
					return
				end
				if grant(r,key,def.rewards.chest) then
					button.Enabled=false
					chest.Color=Color3.fromHex("344558")
					r.total.chests+=1
				end
			end)
		end
		if not r.ruins then r.drops.carrier=drop(def.rewards.carrier,rng:NextNumber()) end
		-- Roll once per instance. Retry the same item if the transaction fails.
		r.drops.exit=assert(drop(def.rewards.exit,rng:NextNumber()) or def.rewards.exit.drops[#def.rewards.exit.drops].id)
		if r.ruins then
			r.portal=exit
			r.cinematic=function(origin,time)
				r.revealed=true
				r.lastIndex=nil
				remote:FireClient(p,"Awaken",origin,time,r.id)
			end
		end
		wave(r,1)
		r.folder:SetAttribute("RunId",r.id)
		r.folder.Parent=workspace
		local root=assert(r.char:FindFirstChild("HumanoidRootPart"))
		r.landing,r.wasAnchored=root,root.Anchored
		root.Anchored=true
		root.AssemblyLinearVelocity=Vector3.zero
		root.AssemblyAngularVelocity=Vector3.zero
		r.char:PivotTo(CFrame.new(r.origin+v(0,4,0)))
		for _,e in arena.slots do e.credit[p]=nil end
		r.start=workspace:GetServerTimeNow()
		remote:FireClient(p,"Start",r.id,r.start,r.theme,#def.rooms,def.id,r.origin)
	end
	local function enter(p,def,travel)
		if runs[p] or not canAct(p) or p.Presence~=Enum.PlayerPresence.Connected then return end
		local char=p.Character
		local hum=char and char:FindFirstChildOfClass("Humanoid")
		local root=char and char:FindFirstChild("HumanoidRootPart")
		local profile=engine.profiles.get(p.UserId)
		if not root or not hum or hum.Health<=0 or (root.Position.Magnitude>48 and not completed[p]) or not profile
			or profile.level<def.level or not stats.equipped(profile) then
			remote:FireClient(p,"Note","Return to the lobby with a weapon equipped")
			return
		end
		if def==ruins and (profile.clearedArena or 0)<1 then
			remote:FireClient(p,"Note","Clear Forest Entrance first")
			return
		end
		if travel then
			if pilot and not pilot.forest and def==forest then pilot.travel(p) end
			return
		end
		local arrival
		if pilot and pilot.forest then
			arrival=pilot.begin(p)
			if not arrival then return end
		end
		clearCompleted(p)
		local slot=1
		while occupied[slot] do slot+=1 end
		local r={def=def,ruins=def==ruins,player=p,char=char,hum=hum,slot=slot,origin=v(600+slot*300,if def==ruins then 180 else 0,0),arrival=arrival,id=if arrival then arrival.run else Http:GenerateGUID(false),
			slots={},shrines={},keys={},doors={},chests={},gates={},paid={},drops={},folder=Instance.new("Folder"),
			total={gold=0,xp=0,essence=0,kills=0,chests=0,items={}}}
		r.note=function(msg) remote:FireClient(p,"Note",msg) end
		occupied[slot],runs[p]=true,r
		local ok,err=pcall(start,r)
		if not ok then
			warn(err)
			r.start=workspace:GetServerTimeNow()
			finish(r,"Entry failed")
		end
	end
	if script.Parent:FindFirstChild("Lobby") then
	local portal=workspace.Phase01Courtyard.TrailMap
	prompt(portal,"Inspect","Forgotten Forest",function(p)
		local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if root and not runs[p] and (root.Position-portal.Position).Magnitude<=10 then remote:FireClient(p,"Preview") end
	end)
	end
	remote.OnServerEvent:Connect(function(p,action,id,...)
		if select("#",...)>0 then return end
		if action=="FloorReady" then confirm(p,id) return end
		if action=="Enter" or action=="Pilot" or action=="Return" or action=="Continue" then
			if os.clock()<(rate[p] or 0) then return end
			rate[p]=os.clock()+0.45
		end
		local scene=completed[p]
		if action=="Continue" and scene and scene.cleared and not scene.ruins then
			if pilot and pilot.forest then pilot.travel(p,true)
			elseif ruins then enter(p,ruins) end
		elseif action=="Return" and scene and not (pilot and pilot.forest) then
			if p.Character and scene.root.Parent==p.Character then p.Character:PivotTo(CFrame.new(0,5,4)) end
			clearCompleted(p)
			remote:FireClient(p,"Returned")
		elseif action=="Pilot" and forest and not scene then enter(p,forest,true)
		elseif action=="Return" and pilot and pilot.forest and not runs[p] then pilot.travel(p)
		elseif action=="Enter" and forest and id==forest.id then enter(p,forest)
		elseif action=="Enter" and ruins and id==ruins.id then enter(p,ruins)
		elseif action=="Leave" and runs[p] and not runs[p].ending and runs[p].id==id then finish(runs[p],"Left early") end
	end)
	remote.Parent=game.ReplicatedStorage
	local removing=Players.PlayerRemoving:Connect(function(p)
		if runs[p] then finish(runs[p]) end
		clearCompleted(p)
		rate[p]=nil
	end)
	local function flee(r,e,t,now,dt)
		local delta=(e.pos-t.pos)*v(1,0,1)
		if not e.escape and (delta.Magnitude<23 or e.hp<e.spec.health) then
			e.escape=now+r.def.escapeSeconds
			remote:FireClient(r.player,"Note","Treasure Carrier fleeing!  20 seconds")
		end
		if not e.escape then return end
		if now>=e.escape then
			e.model:Destroy()
			e.dead=true
			remote:FireClient(r.player,"Note","The carrier escaped")
			return
		end
		local d=e.pos-e.center
		local dir=if d.Magnitude>18 then -d+v(-d.Z,0,d.X)*1.4 else delta
		if dir.Magnitude>0.01 then
			e.pos+=dir.Unit*dt*e.spec.speed
			e.model:PivotTo(CFrame.lookAt(e.pos,e.pos+dir))
			if e.pose then e.pose("Pursue",0,now) end
		end
	end
	local function settle(r,now)
		if r.claiming or r.paid.exit or now<(r.retryAt or 0) then return end
		r.claiming=true
		local ok,paid=pcall(grant,r,"exit",r.def.rewards.exit)
		r.claiming=false
		if not ok then warn(paid) end
		if not r.paid.exit then
			r.retryAt=now+2
			r.note("Saving rewards… retrying automatically")
		end
	end
	local function step(r,t,now,dt)
		local p=r.player
		if p.Character~=r.char or not r.folder.Parent or r.hum.Health<=0 then
			finish(r,"Run ended")
			return
		end
		if r.ending then
			settle(r,now)
			if now>=r.ending and r.paid.exit and not r.claiming then
				r.fallen:Destroy()
				finish(r,"Trail cleared")
			end
			return
		end
		if r.landing then
			if workspace:GetServerTimeNow()-r.start>20 then finish(r,"Floor load timed out — retry") end
			return
		end
		-- A rejected movement sample is not a death. Keep the same run, pose,
		-- gates and receipts, and resume on the next valid combat sample.
		if not t then return end
		local def=r.def
		local room=def.rooms[r.index]
		if r.open and r.index<#def.rooms and t.pos.Z<room.z-46 then wave(r,r.index+1) end
		if r.ruins then
			if r.index>=4 and not r.onBridge and (t.pos-r.origin).Z<=-707 then
				r.onBridge=true
				r.note("The Bridge")
				r.lastIndex=nil
			end
			combat.update(r,t,dt)
		end
		local fighting=false
		for _,e in r.slots do
			if e.dead then continue end
			if not e.model.Parent or not e.model.PrimaryPart then finish(r,"Encounter interrupted") return end
			if r.ruins and combat.tickEnemy(r,e,t,now,dt,spawn) then
				if e.state=="Windup" then fighting=true end
			elseif e.group=="bonus" then flee(r,e,t,now,dt)
			else
				arena.stepOne(e,{[p]=t},now,dt,r.fx)
				if e.state~="Idle" and e.state~="Return" then fighting=true end
			end
		end
		local n=rules.remaining(r.slots,"path")
		if n==0 and r.reinforce and t.hum.Health>0 then
			local zone=def.rooms[r.index]
			for j=1,r.reinforce do
				local kind=zone.pool[rng:NextInteger(1,#zone.pool)]
				spawn(r,kind,zone.x+(j-2)*7,zone.z-16+rng:NextNumber(-3,3),"path")
			end
			n,r.reinforce=r.reinforce,nil
			remote:FireClient(p,"Note","Reinforcements at the arch!")
		end
		local needsRune=(if r.ruins then r.index==3 else n==0 and def.rooms[r.index].shrine) and not r.attuned
		if n==0 and not needsRune and not r.open and t.hum.Health>0 then
			r.open=true
			r.gates[r.index]:Destroy()
			t.hum.Health=math.min(t.hum.MaxHealth,t.hum.Health+12)
		end
		local shield=r.shell and r.boss and r.boss.invulnerable and (rules.remaining(r.slots,"crystal")+1) or 0
		if r.lastShield~=shield or r.lastOpen~=r.open or r.lastN~=n or r.fighting~=fighting or r.lastIndex~=r.index then
			r.lastN,r.fighting,r.lastIndex,r.lastOpen=n,fighting,r.index,r.open
			r.lastShield=shield
			local title=def.rooms[r.index].name
			if r.ruins and r.index>=4 and not r.revealed then
				title=if r.onBridge then "The Bridge" else "Temple of Runes"
			end
			remote:FireClient(p,"Progress",r.index,n,fighting,needsRune,title,shield)
		end
	end
	return {incoming=combat and combat.incoming,get=function(p) return runs[p] end,allowed=allowed,
		kill=function(r,e)
			local p=r.player
			if runs[p]~=r or r.ending then return end
			r.total.kills+=1
			if r.index==#r.def.rooms and (e==r.boss or e.spec.kind=="sentinel") then
				local now=workspace:GetServerTimeNow()
				r.ending,r.fallen=now+2.65,e.model
				local root=r.char:FindFirstChild("HumanoidRootPart")
				if root then
					r.beforeEnding=root.Anchored
					root.Anchored=true
				end
				r.open=true
				r.gates[r.index]:Destroy()
				for _,enemy in r.slots do
					if enemy~=e and not enemy.dead then enemy.dead=true enemy.model:Destroy() end
				end
				for _,shot in r.shots or {} do shot.a:Destroy() end
				if r.ring then for _,part in r.ring.parts do part:Destroy() end end
				for _,obj in e.model:GetDescendants() do
					if obj:IsA("BillboardGui") then obj.Enabled=false end
				end
				if r.ruins then
					for _,a in r.beacon do
						if a.Name=="Veil" then a.Transparency=.48
						else a.Color=Color3.fromHex("AEEBFF") end
					end
					local glow=Instance.new("PointLight",r.portal)
					glow.Range,glow.Brightness,glow.Color=28,3,Color3.fromHex("BC83FF")
				end
				remote:FireClient(p,"Defeat",r.id,e.model,r.ruins,now)
				settle(r,now)
				return
			end
			e.model:Destroy()
			if e.group=="bonus" then grant(r,"carrier",r.def.rewards.carrier) end
		end,
		step=function(now,dt,living)
			for p,r in runs do
				local ok,err=pcall(step,r,living(p),now,dt)
				if not ok then warn(err) finish(r,"Encounter interrupted") end
			end
		end,
		stop=function()
			removing:Disconnect()
			remote:Destroy()
			for _,r in runs do finish(r) end
			for p in completed do clearCompleted(p) end
		end}
end
