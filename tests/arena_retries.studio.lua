-- Studio command bar, Edit mode. Private clone with fake transport and in-memory rewards.
local folder=Instance.new("Folder")
local function run(private)
	local src=game.ServerScriptService.DungeonServer:Clone()
	src.Parent=folder
	local m=src.DungeonService
	local code=m.Source
	local function swap(a,b)
		local i,j=code:find(a,1,true)
		assert(i,a)
		code=code:sub(1,i-1)..b..code:sub(j+1)
	end
	swap("local function prompt","local prompts={} local function prompt")
	swap("p.Triggered:Connect(callback)","prompts[part]=callback")
	swap('local remote=Instance.new("RemoteEvent")','local remote={FireClient=function() end,OnServerEvent={Connect=function() end},Destroy=function() end}')
	swap("local portal=workspace.Phase01Courtyard.TrailMap","local portal=Instance.new('Part')")
	local world=Instance.new("WorldModel",folder)
	swap("r.folder.Parent=workspace","r.folder.Parent=script.Parent.TestWorld.Value")
	swap("workspace:Raycast(r.origin","script.Parent.TestWorld.Value:Raycast(r.origin")
	local ref=Instance.new("ObjectValue",src)
	ref.Name,ref.Value="TestWorld",world
	folder.Parent=game.ServerStorage
	swap("return {incoming=","return {confirm=confirm,enter=enter,prompts=prompts,incoming=")
	m.Source=code:gsub("workspace:GetServerTimeNow%(%)","os.clock()")
	local char=Instance.new("Model")
	local hum=Instance.new("Humanoid",char)
	local root=Instance.new("Part",char)
	root.Name,root.Anchored="HumanoidRootPart",true
	char.PrimaryPart=root
	char.Parent=folder
	local p={Character=char,UserId=7,Presence=Enum.PlayerPresence.Connected}
	local def=require(src.RuinsConfig)
	local receipts={}
	local stats=require(src.StatService)
	local create=require(src.EncounterModels)
	local arena={slots={},stepOne=function() end,spawn=function(parent,spec,pos,group)
		local model,display=create(parent,spec,pos)
		return {model=model,display=display,group=group,spec=spec,hp=spec.health,pos=pos,home=pos,look=Vector3.zAxis,state="Idle",untilTime=0}
	end}
	local paid=0
	local profile={level=5,items={{uid="a"}},equipped="a",clearedArena=0}
	local function noop() end
	local attempts=0
	local pilot={forest=true,begin=function()
		attempts+=1
		return {run="test"..attempts}
	end}
	local service=require(m)({pilot=private and pilot or nil,profiles={get=function() return profile end},reward=function(_,receipt,spec,id)
		assert(not receipts[receipt],"duplicate receipt") receipts[receipt]=true
		assert(id and spec==def.rewards.exit)
		paid+=1
		return {gold=65,essence=10,xp=100,item=id}
	end},function() return true end,noop,noop,{FireClient=noop},arena,stats)
	service.enter(p,def) assert(not service.get(p))
	local previous
	if private then root.Anchored=false end
	for index,letter in string.split(if private then "fff" else "ffrrfrfrfrfrffrrfrfrfrfr","") do
	local ruins=letter=="r"
	def=require(if ruins then src.RuinsConfig else src.DungeonConfig)
	profile.clearedArena=1
	service.enter(p,def)
	local r=assert(service.get(p),"entry")
	assert(not previous or not previous.Parent)
	assert(r.landing==root and root.Anchored and r.folder:GetAttribute("RunId")==r.id)
	service.confirm(p,"stale")
	assert(r.landing==root)
	service.confirm(p,r.id)
	assert(not r.landing and root.Anchored==not private)
	service.confirm(p,r.id)
	local now=1
	local function tick()
		now+=2
		service.step(now,.1,function()
			assert(service.allowed(p,root.Position),"bounds")
			return {character=char,hum=hum,pos=root.Position,defence=12}
		end)
		assert(service.get(p),"unexpected end")
	end
	local function kill(group)
		for _,e in r.slots do
			if not e.dead and e.group==group then
				e.dead=true
				service.kill(r,e)
			end
		end
	end
	for i,room in def.rooms do
		if i>1 then
			local prev=def.rooms[i-1]
			root.Position=r.origin+Vector3.new(prev.x,(def.terraces or {0,0,0,0,0,0})[i-1]+3,prev.z-50)
			tick()
		end
		assert(r.index==i,"wave "..i)
		root.Position=r.origin+Vector3.new(room.x+9,(def.terraces or {0,0,0,0,0,0})[i]+3,room.z+8)
		tick()
		tick()
		if ruins and i==2 then assert(#r.shots>0,"projectiles") end
		if ruins and i==6 then
			assert(r.boss.state=="Awakening" and r.boss.invulnerable,"awakening")
			assert(not r.boss.model.PrimaryPart.Vitals.Enabled and not r.portal:FindFirstChildOfClass("ProximityPrompt") and r.beacon[#r.beacon].Transparency==1,"early health or exit")
			root.Position=r.altar.Position
			service.prompts[r.altar](p)
			assert(r.boss.invulnerable,"early dispel")
			for j=1,12 do if r.ring then break end tick() end
			assert(not r.boss.invulnerable and r.ring,"slam")
			assert(r.boss.model.PrimaryPart.Vitals.Enabled and not r.restore and r.shattered and not r.seat[1].Parent,"landing")
			r.boss.hp=1000
			tick()
			assert(r.boss.invulnerable)
			root.Position=r.altar.Position
			service.prompts[r.altar](p)
			assert(r.boss.invulnerable)
			kill("crystal")
			tick()
			assert(r.boss.invulnerable)
			service.prompts[r.altar](p)
			assert(not r.boss.invulnerable)
			r.boss.hp=300
			for j=1,6 do tick() end
			assert(require(src.DungeonRules).remaining(r.slots,"path")>=3,"summon")
		end
		kill("path")
		tick()
		if not ruins then
			kill("path") tick()
			local shrine=r.shrines[i]
			if shrine then root.Position=shrine.Position service.prompts[shrine](p) tick() end
		end
		if ruins and i==3 then
			assert(not r.open)
			for _,glyph in r.glyphs do root.Position=glyph.Position service.prompts[glyph](p) end
			tick()
		end
		assert(r.open and not r.gates[i].Parent,"locked "..i)
	end
	if ruins then
	assert(r.beacon[#r.beacon].Transparency<1 and r.shattered and not r.seat[2].Parent,"exit reveal")
	root.Position=r.portal.Position+Vector3.new(7,0,0)
	tick()
	assert(paid==index-1,"outside portal")
	root.Position=r.portal.Position+Vector3.new(0,0,3)
	for _=1,2 do
		service.step(now+1,.1,function() return {character=char,hum=hum,pos=root.Position,defence=12} end)
	end
	else
		for part,fn in service.prompts do
			local prompt=part:FindFirstChildOfClass("ProximityPrompt")
			if prompt and prompt.ActionText=="Finish area" then root.Position=part.Position fn(p) fn(p) break end
		end
	end
	assert(paid==index and not service.get(p))
	if private then
		assert(r.folder.Parent==world and root.Anchored and root.Position.Magnitude>48)
		for part in service.prompts do
			local button=part:FindFirstChildOfClass("ProximityPrompt")
			if button and part:IsDescendantOf(r.folder) then
				assert(not button.Enabled)
				if button.ActionText=="Finish area" then assert(root.Position==part.Position) end
			end
		end
		previous=r.folder
	else
		assert(not r.folder.Parent)
	end
	table.clear(service.prompts)
	end
	if private then
		service.stop()
		assert(not previous.Parent and not root.Anchored)
		return
	end
	-- Lost readiness must release the character and expire without another payout.
	root.Anchored=false
	service.enter(p,def)
	local pending=assert(service.get(p))
	assert(root.Anchored)
	pending.start=os.clock()-21
	service.step(os.clock(),.1,function() return nil end)
	assert(not root.Anchored and not service.get(p) and paid==24 and not pending.folder.Parent)
	service.stop()
	return "PASS six waves, lock, projectiles, runes, shield, summon, one payout"
end
local ok,result=pcall(function() run(false) run(true) end)
folder:Destroy()
assert(ok,result)
return "PASS 24 local clears and 3 private clears, trailstone hold, cleanup and single payouts"
