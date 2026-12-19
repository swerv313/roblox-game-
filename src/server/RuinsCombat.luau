local def=if script then require(script.Parent.RuinsConfig) else require('./RuinsConfig')
local v=if Vector3 then Vector3.new else vector.create
local function effect(r,name,p,size,hex)
	local a=Instance.new("Part")
	a.Anchored,a.CanCollide,a.CanQuery,a.CanTouch=true,false,false,false
	a.Name,a.Color,a.Size,a.Position=name,Color3.fromHex(hex),size,p
	a.Material=Enum.Material.Neon
	a.Parent=r.folder
	return a
end
local function harm(r,t,power)
	if t.hum.Health<=0 or t.character:FindFirstChildOfClass("ForceField") then return end
	local damage=math.max(1,math.round(power*100/(100+t.defence)))
	t.hum:TakeDamage(damage)
	r.fx:FireAllClients("Hit",t.pos,damage,false,"Incoming")
end
local function shot(r,e,dest,angle,speed)
	local dir=dest-e.pos
	if dir.Magnitude<.01 then return end
	local arrow=e.spec.kind=="archer"
	local a=effect(r,"Rune bolt",e.pos,if arrow then v(.32,.32,3) else v(1.5,1.5,1.5),if arrow then "FFBD64" else "D78AFF")
	if not arrow then a.Shape=Enum.PartType.Ball end
	local velocity=CFrame.Angles(0,angle,0):VectorToWorldSpace(dir.Unit)*speed
	a:SetAttribute("Launch",e.pos)
	a:SetAttribute("Velocity",velocity)
	a:SetAttribute("Born",workspace:GetServerTimeNow())
	table.insert(r.shots,{a=a,velocity=velocity,
		life=2.6,damage=e.spec.damage,source=e.model})
end
local function update(r,t,dt)
	local params=RaycastParams.new()
	params.RespectCanCollide=true
	for i=#r.shots,1,-1 do
		local b=r.shots[i]
		local delta=b.velocity*dt
		local p=b.a.Position
		local offset=t.pos-p
		local along=math.clamp(offset:Dot(delta.Unit),0,delta.Magnitude)
		params.FilterDescendantsInstances={b.source,t.character}
		local hit=workspace:Raycast(p,delta,params)
		local landed=(offset-delta.Unit*along).Magnitude<2.1 and (not hit or hit.Distance>=along)
		b.life-=dt
		if landed then harm(r,t,b.damage) end
		if landed or hit or b.life<=0 then
			b.a:Destroy()
			table.remove(r.shots,i)
		else b.a.CFrame=CFrame.lookAt(p+delta,p+delta*2) end
	end
	local ring=r.ring
	if ring then
		ring.radius+=dt*26
		for i,a in ring.parts do
			local angle=i*math.pi/16
			a.CFrame=CFrame.new(ring.pos+v(math.sin(angle),0,math.cos(angle))*ring.radius)*CFrame.Angles(0,angle,0)
			a.Size=v(ring.radius*.2,.48,1.4)
		end
		local d=t.pos-ring.pos
		if not ring.hit and d.Y<5 and math.abs(v(d.X,0,d.Z).Magnitude-ring.radius)<2.7 then
			ring.hit=true
			harm(r,t,26)
		end
		if ring.radius>39 then
			for _,a in ring.parts do a:Destroy() end
			r.ring=nil
		end
	end
end
local function tickEnemy(r,e,t,now,dt,spawn)
	local k=e.spec.kind
	if k=="crystal" then return true end
	if k~="ruined" and k~="spirit" and k~="archer" and k~="keeper" then return false end
	local boss=k=="ruined"
	if boss then
		for _,part in e.model:GetChildren() do
			if part.Name=="Mantle" then
				local rest=part:GetAttribute("Rest")
				part.CFrame=e.model.PrimaryPart.CFrame*CFrame.new(0,math.sin(now*2.2+rest.X)*.55,0)*rest
			end
		end
	end
	if boss and (e.state=="Dormant" or e.state=="Awakening") then
		local d=t.pos-e.home
		if e.state=="Dormant" then
			if v(d.X,0,d.Z).Magnitude>83 then return true end
			local root=r.char.HumanoidRootPart
			local fixed=root.Anchored
			local rotate=r.hum.AutoRotate
			r.approach=root.Position
			r.hum.AutoRotate=false
			root.Anchored=true
			r.restore=function()
				if root.Parent then root.Anchored=fixed end
				if r.hum.Parent then r.hum.AutoRotate=rotate end
				r.restore=nil
			end
			r.cinematic(e.home,now)
			e.model:SetAttribute("Rising",now)
			e.model:SetAttribute("ThroneOrigin",e.home)
			e.awake=now
			e.state="Awakening"
			e.model:SetAttribute("State",e.state)
			
		end
		local age=now-e.awake
		local function ease(t)
			t=math.clamp(t,0,1)
			return t*t*(3-2*t)
		end
		local door=ease(age/1.6)
		for i,a in r.leaves do
			local side=if i==1 then -1 else 1
			local q=e.home+v(side*(8+door*17),14.1,68)
			local delta=q-a.Position
			a.Position=q
			for _,trim in a:GetChildren() do trim.Position+=delta end
		end
		local target=e.home+v(0,.2,29)
		local root=r.char.HumanoidRootPart
		local t0=ease(age/1.55)
		local start=r.approach:Lerp(e.home+v(0,.2,73),t0)
		local pos=start:Lerp(target,math.clamp((age-1.55)/3,0,1))
		root.CFrame=CFrame.lookAt(pos,pos-Vector3.zAxis)
		local sit=1-ease((age-4.7)/3.25)
		local walk=math.clamp((age-8)/5.4,0,1)
		if age>=9.55 and not r.shattered then
			r.shattered=true
			for _,a in r.seat do a:Destroy() end
			for j=1,12 do
				local a=effect(r,"Shattered stone",e.home+v(math.sin(j*2.4)*5,11.7,-52+math.cos(j*2.4)*2.4),v(2,1.6,2),"445060")
				a.Material=Enum.Material.Slate
				a.CFrame*=CFrame.Angles(.3,j,.5)
			end
		end
		local stride=walk*math.pi*12
		local distance=52*(1-walk)
		local y=14*math.clamp((distance-24)/24,0,1)
		e.pos=e.home+v(0,y-sit+math.abs(math.sin(stride))*.48,-distance)
		e.model:PivotTo(CFrame.lookAt(e.pos,e.pos+v(0,0,1))*CFrame.Angles(-.32*sit,0,.035*math.sin(stride)))
		for _,a in e.model:GetChildren() do
			local rest=a:GetAttribute("Stride")
			if rest then
				local side=math.sign(rest.X)
				local k=math.sin(stride)*side
				
				a.CFrame=e.model.PrimaryPart.CFrame*CFrame.new(0,math.max(0,k)*.75+sit*1.7,-1.6*k-2.4*sit)*rest
			end
		end
		if walk==1 then
			r.restore()
			e.model.PrimaryPart.Vitals.Enabled=true
			e.state,e.invulnerable,e.untilTime="Idle",false,now+.65
			e.model:SetAttribute("State","Idle")
		end
		return true
	end
	if boss and not r.barrier and e.hp<=e.spec.health*def.shieldAt then
		r.barrier=true
		r.dispel.Enabled=true
		e.state="Shielded"
		e.model:SetAttribute("State",e.state)
		e.display(e.hp,e.state)
		e.invulnerable=true
		r.shell=effect(r,"Ancient Barrier",e.pos+v(0,4,0),v(23,23,23),"46FBF1")
		r.shell.Shape,r.shell.Transparency=Enum.PartType.Ball,.66
		local room=def.rooms[6]
		for _,off in {{-18,10},{18,10},{0,-22}} do spawn(r,"shard",room.x+off[1],room.z+off[2],"crystal") end
		r.note("Destroy three crystals, then use the central rune")
	end
	if e.invulnerable then return true end
	if e.state=="Shielded" then e.state="Idle" e.untilTime=now+.55 end
	local delta=t.pos-e.pos
	local flat=v(delta.X,0,delta.Z)
	if flat.Magnitude>61 then return true end
	local fury=boss and e.hp<=e.spec.health*def.overload
	if flat.Magnitude>.1 then e.look=flat.Unit end
	if e.state=="Windup" then
		if now>=e.untilTime then
			if e.attack==1 then
				local ring={pos=e.pos-v(0,2.45,0),radius=0,parts={}}
				for j=1,32 do
					local a=effect(r,"Seismic wave",ring.pos,v(1,1,1),"FF7454")
					a:SetAttribute("Launch",ring.pos)
					a:SetAttribute("Angle",j*math.pi/16)
					a:SetAttribute("Born",workspace:GetServerTimeNow())
					ring.parts[j]=a
				end
				r.ring=ring
			elseif e.attack==3 then
				local room=def.rooms[6]
				local live=0
				for _,slot in r.slots do if slot.spec.kind=="add" and not slot.dead then live+=1 end end
				if live<3 then
					for _,side in {-1,1} do spawn(r,"add",room.x+side*12,room.z-10,"path") end
				end
			else
				local n=if boss then (if fury then 3 else 2) elseif k=="spirit" then 1 else 0
				for j=-n,n do shot(r,e,e.aim,j*.19,if k=="archer" then 48 else 31) end
			end
			e.state,e.untilTime="Recover",now+e.spec.recover*(if fury then .56 else 1)
		end
	elseif now>=e.untilTime then
		if flat.Magnitude>e.spec.reach and not boss then
			e.state="Pursue"
			local shift=e.look*dt*e.spec.speed
			local params=RaycastParams.new()
			params.RespectCanCollide=true
			params.FilterDescendantsInstances={e.model,t.character}
			if not workspace:Raycast(e.pos,shift+e.look*1.6,params) then e.pos+=shift end
		else
			e.attack=if boss then (e.cycle or 0)%4+1 else 2
			e.cycle=(e.cycle or 0)+1
			local duration=e.spec.windup*(if fury then .62 else 1)
			e.state,e.untilTime,e.aim="Windup",now+duration,t.pos
			r.fx:FireAllClients("Warn",if e.attack==1 then e.pos else t.pos,if e.attack==1 then 16 else 4,duration)
			if boss then r.note(({ "Seismic slam · jump the wave","Rune barrage · sidestep","Guardian summon","Rune barrage · sidestep" })[e.attack]..(if fury then " · Overload" else "")) end
		end
	end
	e.model:PivotTo(CFrame.lookAt(e.pos,e.pos+e.look))
	e.display(e.hp,e.state)
	e.model:SetAttribute("State",e.state)
	return true
end
local function incoming(r,e,amount)
	if e.invulnerable then return 0 end
	if e.spec.kind=="ruined" and not r.barrier then
		return math.min(amount,math.max(0,e.hp-math.floor(e.spec.health*def.shieldAt)))
	end
	for _,other in r.slots do
		if other~=e and not other.dead and other.spec.kind=="keeper" and (other.pos-e.pos).Magnitude<=def.keeperRange then
			return math.max(1,math.round(amount*.6))
		end
	end
	return amount
end
return {update=update,tickEnemy=tickEnemy,incoming=incoming}
