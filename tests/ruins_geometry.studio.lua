-- Edit-mode map smoke test, isolated from players and DataStores.
local src=game.ServerScriptService.DungeonServer:Clone()
local world=Instance.new("WorldModel")
world.Parent=game.ServerStorage
local function probe()
	local def=require(src.RuinsConfig)
	local rules=require(src.DungeonRules)
	local r={folder=world,origin=Vector3.zero,gates={}}
	local exit=require(src.RuinsMap)(r,def,Random.new(12))
	task.wait()
	local params=RaycastParams.new()
	params.RespectCanCollide=true
	for z=10,-1300,-2 do
		local p=Vector3.new(rules.center(def,z),70,z)
		for _,dx in {-1,1} do
			assert(world:Raycast(p,Vector3.new(dx*75,0,0),params),"Wall "..z)
		end
		assert(world:Raycast(p,Vector3.new(0,30,0),params),"Ceiling "..z)
	end
	for i,room in def.rooms do
		local start=Vector3.new(room.x+room.gate,def.terraces[i]+(if i==6 then 18 else 4),room.z-rules.gateDepth(def,i)+7)
		local step=Vector3.new(0,0,-14)
		assert(world:Raycast(start,step,params),"Missing gate")
		r.gates[i]:Destroy()
		task.wait()
		assert(not world:Raycast(start,step,params),"Blocked gate "..i)
	end
	for z=12,-1239,-1 do
		local y=rules.floorAt(def,z-.5)
		local p=Vector3.new(rules.path(def,z-.5),y+.8,z-.5)
		assert(world:Raycast(p,Vector3.new(0,-1,0),params),"Missing floor "..z)
		assert(math.abs(y-rules.floorAt(def,z+.5))<=.56,"Step "..z)
	end
	for z=-714,-1146,-3 do
		local y=rules.floorAt(def,z)
		for _,side in {-1,1} do
			assert(world:Raycast(Vector3.new(28,y+1,z),Vector3.new(21*side,0,0),params),"rail "..z)
		end
	end
	-- Exclude invisible blockers: the bend must have actual stone on both sides.
	local backing=RaycastParams.new()
	backing.FilterType=Enum.RaycastFilterType.Include
	local stones={}
	local pairs=0
	for _,obj in world:GetChildren() do
		if obj.Name=="Bridge return" and obj.CanCollide and obj.Transparency==0 then table.insert(stones,obj) end
		if obj.Name=="Bastion" then
			assert(obj.Position.Z+obj.Size.Z/2< -714 and obj.Position.Z-obj.Size.Z/2> -1146,"Bastion clips rail")
			if obj.Position.Z> -770 then pairs+=1 end
		end
	end
	assert(pairs==2)
	backing.FilterDescendantsInstances=stones
	for z=-672,-712,-1 do
		for _,side in {-1,1} do
			for _,h in {2,10,16} do
				local eye=Vector3.new(rules.center(def,z),rules.floorAt(def,z)+h,z)
				assert(world:Raycast(eye,Vector3.new(90*side,0,0),backing),"Sky gap "..side.." at "..z)
			end
		end
	end
	local roots=0
	for _,obj in world:GetDescendants() do
		if obj.Name=="Buttress" then assert(obj.CanCollide and obj.CanQuery) roots+=1 end
		if obj.Name=="Bough" then assert(obj.CanCollide and obj.Size.X>=7,"trunk") end
	end
	assert(roots>=100 and #r.leaves==2 and #r.seat==4,"roots or stage")
	local helmets,lanterns=0,0
	for _,a in world:GetDescendants() do
		if a.Name=="WatchHelm" and a.Size.X>3 then
			assert((a.Position.X-28)*a.CFrame.ZVector.X<0,"inward helmet")
			helmets+=1
		elseif a.Name=="Vigil" then lanterns+=1
		elseif a.Name=="Rootstock" then
			local k=a.Size.X
			local pos=a.Position+Vector3.yAxis*9*k
			for _,part in world:GetPartBoundsInBox(CFrame.new(pos),Vector3.new(8*k,17*k,8*k)) do
				if part.Name=="Bridge return" or part.Name=="Grove shelf" or part.Name=="Ridge outcrop" or part.Name=="Crag" or part.Name=="Court wall" or part.Name=="Ravine" or part.Name=="Court backdrop" or part.Name=="Ravine backdrop" or part.Name=="Entrance bluff" then
					error("Buried tree "..tostring(a.Position).." in "..part.Name)
				end
			end
		elseif a.Name=="Bough" then
			for _,room in def.rooms do
				if room.z>-700 or room.z< -1150 then assert(math.abs(a.Position.Z-room.z-3)>=32,"waterfall tree") end
			end
		end
	end
	assert(helmets==12 and lanterns>=34,"bridge art")
	for _,seat in r.seat do seat:Destroy() end
	task.wait()
	assert(not world:Raycast(exit.Position+Vector3.new(0,0,12),Vector3.new(0,0,-15),params),"portal blocked")
	assert(#r.glyphs==3 and exit and r.cache and r.altar)
	return "PASS six gates, roof, 1312 wall casts, 1252 floor and riser samples, 290 rail casts, roots and anchors"
end
local ok,msg=pcall(probe)
world:Destroy()
src:Destroy()
assert(ok,msg)
return msg
