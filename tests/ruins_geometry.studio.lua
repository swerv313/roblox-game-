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
	for z=10,-1270,-2 do
		local p=Vector3.new(rules.center(def,z),70,z)
		for _,dx in {-1,1} do
			assert(world:Raycast(p,Vector3.new(dx*50,0,0),params),"Wall "..z)
		end
		assert(world:Raycast(p,Vector3.new(0,30,0),params),"Ceiling "..z)
	end
	for i,room in def.rooms do
		local start=Vector3.new(room.x+room.gate,4,room.z-36)
		local step=Vector3.new(0,0,-14)
		assert(world:Raycast(start,step,params),"Missing gate")
		r.gates[i]:Destroy()
		task.wait()
		assert(not world:Raycast(start,step,params),"Blocked gate "..i)
	end
	assert(#r.glyphs==3 and exit and r.cache and r.altar)
	return "PASS six gates, roof, 1282 wall casts, interaction anchors"
end
local ok,msg=pcall(probe)
world:Destroy()
src:Destroy()
assert(ok,msg)
return msg
