-- Run in Studio edit mode with DungeonServer installed. Uses an isolated WorldModel.
local function run(seed)
	local src=game.ServerScriptService.DungeonServer:Clone()
	local def=require(src.DungeonConfig)
	local map=require(src.ForestMap)
	local create=require(src.EncounterModels)
	local rng=Random.new(seed)
	local world=Instance.new("WorldModel")
	world.Parent=game:GetService("ServerStorage")
	local r={folder=world,origin=Vector3.zero,keys={},doors={},chests={},gates={},shrines={},plan=require(src.DungeonRules).plan(def,function(a,b)return rng:NextInteger(a,b)end,function() return rng:NextNumber()end)}
	map(r,def,rng)
	task.wait()
	local v=Vector3.new
	local report={}
	local function check(p,size,allow)
	 for _,a in world:GetPartBoundsInBox(CFrame.new(p),size) do
	 if a.CanCollide and not allow[a.Name] then table.insert(report,a.Name.." near "..tostring(p)) end
	 end
	end
	local ray=RaycastParams.new()
	ray.RespectCanCollide=true
	local lamps,trees,rocks=0,0,0
	for _,a in world:GetChildren() do
	 if a.Name=="Rootstock" then
			trees+=1
			local found=false
			for _,h in world:GetPartBoundsInBox(a.CFrame*CFrame.new(0,3,0),v(.5,.5,.5)) do
				if h.Name=="Rootstock hull" and h.CanCollide then found=true end
			end
			assert(found)
		elseif a.Name=="Geode" or a.Name=="Bank" or a.Name=="Basalt" then
			rocks+=1
			local found=false
			for _,h in world:GetPartBoundsInBox(a.CFrame,v(.2,.2,.2)) do
				if h.Name==a.Name.." hull" and h.CanCollide and h.Size==a.Size then found=true end
			end
			assert(found)
		elseif a.Name=="Amber" then
	 lamps+=1
	 check(a.Position,v(1.6,1.7,1.6),{["Plinth hull"]=true})
	 end
	end
	-- Sweep the walking corridor after opening gates, including the bridge landings.
	local trail={}
	for _,a in world:GetChildren() do
		if a.Name=="Worn earth" or a.Name=="Causeway" then table.insert(trail,a) end
		if a.Name=="Rampart" or a.Name=="Pier" or a.Name=="Cliff" or a.Name=="Cave lining" or a.Name=="Crag" or a.Name=="Ruin" or a.Name=="Parapet" then
			assert(a.CanCollide and a.CanQuery,a.Name)
		end
	end
	table.sort(trail,function(a,b) return a.Position.Z>b.Position.Z end)
	local rules=require(src.DungeonRules)
	local perimeter=RaycastParams.new()
	perimeter.FilterType=Enum.RaycastFilterType.Include
	local walls={}
	for _,a in world:GetDescendants() do
		if a.Name=="Boundary" and a.CanCollide then table.insert(walls,a) end
	end
	perimeter.FilterDescendantsInstances=walls
	for z=12,def.rooms[#def.rooms].z-61,-2 do
		local q=v(rules.center(def,z),80,z)
		for _,side in {-1,1} do
			assert(world:Raycast(q,v(side*45,0,0),perimeter),"High edge gap at "..z)
		end
	end
	assert(world:Raycast(v(0,65,0),v(0,40,0),perimeter))
	for i,room in def.rooms do
	 local gate=v(room.x+room.gate,3,room.z-43)
	 check(gate,v(7,5,15),{Seal=true})
	 local high=gate+v(0,67,6)
	 local hit=world:Raycast(high,v(0,0,-12),perimeter)
	 assert(hit and hit.Instance.Parent==r.gates[i])
	 r.gates[i]:Destroy()
	 assert(not world:Raycast(high,v(0,0,-12),perimeter))
	 if room.cave then
	 local c=v(room.x+room.cave*39,3,room.z)
	 assert(r.doors[i].CanCollide)
	 for x=30,67 do
		for _,side in {-1,1} do
			local start=v(room.x+room.cave*x,4,room.z+side*5)
			local hit=world:Raycast(start,v(0,0,side*9),ray)
			assert(hit and hit.Instance.CanCollide,"Cave wall gap "..i.." / "..x)
		end
	 end
	 check(c,v(37,5,6),{["Briar veil"]=true})
	 end
	end
	for j,a in trail do
		local p=a.Position
		local q=if j==1 then p else trail[j-1].Position
		for step=1,4 do
			local at=q:Lerp(p,step/4)
			local h=math.max(0,at.Y+1)
			local pos=v(at.X,math.max(0,h-.65)+3.4,at.Z)
			check(pos,v(4.2,4.4,3),{Causeway=true})
			local ground=world:Raycast(pos,v(0,-7,0),ray)
			assert(ground and (ground.Instance.Name=="Forest floor" or ground.Instance.Name=="Causeway"),"Bad footing "..tostring(pos).." "..tostring(ground and ground.Instance))
		end
	end
	for k,s in def.enemies do
	 local m,_,pose=create(world,s,v(0,3,0))
	 local a=m:FindFirstChild("Heartwood") or m:GetChildren()[2]
	 if k=="sentinel" then assert(m["Sentinel body"].CanCollide) end
	 local start=a.CFrame
	 pose("Windup",.95,1)
	 assert((a.Position-start.Position).Magnitude>.01,k)
	 pose("Recover",0,2)
	 pose("Idle",0,3)
	 assert((a.Position-start.Position).Magnitude<.001 and m.PrimaryPart.Position==v(0,3,0),k)
	end
	local count=#world:GetChildren()
	world:Destroy() src:Destroy()
	assert(#report==0,table.concat(report,", "):sub(1,560))
	assert(lamps==32 and trees>0 and rocks>0)
	return "parts "..count.." lamps "..lamps.." overlaps "..#report.." "..table.concat(report,", "):sub(1,800)
end
for _,seed in {1,2,7,47,92,115} do print(seed,run(seed)) end
