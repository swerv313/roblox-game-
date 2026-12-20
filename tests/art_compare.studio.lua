-- See docs/ASSET_PIPELINE.md for fixture setup and timing.
-- Studio Client only. Use an unlocked Development tester in the lobby. Leaves each run.
local p=game.Players.LocalPlayer
local lib=p.PlayerScripts.DungeonClient.ArtLibrary
local run=game:GetService("RunService")
assert(run:IsStudio())
local stats=game:GetService("Stats")
local area="forestEntrance"
local remote=game.ReplicatedStorage.DungeonRun
local name="Forest_"..p.UserId
local id,done
local function sample()
	return {stats:GetTotalMemoryUsageMb(),stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsMeshParts),stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)}
end
local function waitFor(test)
	local stop=os.clock()+12
	repeat task.wait(.08) until test() or os.clock()>stop
	return test()
end
local function measure(folder,start)
	local row={area=area,ms=math.round(1000*(os.clock()-start)),counts={}}
	local t=os.clock()
	local frames=0
	repeat run.RenderStepped:Wait() frames+=1 until os.clock()-t>=1.5
	row.fps=frames/(os.clock()-t)
	row.mb=sample()
	local unique={}
	row.refs=0
	for _,m in folder:GetDescendants() do
		if m:IsA("MeshPart") then
			row.counts[m.Name]=(row.counts[m.Name] or 0)+1
			local obj=m.MeshContent.Object
			if obj and not unique[obj] then unique[obj]=true row.refs+=1 end
		end
	end
	return row
end
local c=workspace.CurrentCamera
local old=c.CameraType
local y=if area=="forestEntrance" then 0 else 180
local function frame()
	c.CameraType=Enum.CameraType.Scriptable
	c.CFrame=CFrame.lookAt(Vector3.new(900,y+11,12),Vector3.new(890,y+6,-35))
	c.Focus=CFrame.new(890,y+6,-35)
end
local modules=p.Tests30
local baseline=true
local kit=if baseline then modules else lib.Parent
local forest=area=="forestEntrance"
local a=require(if forest then kit.ForestArt else kit.RuinsArt)
local wood=require(kit.Twistwood)
local f=modules[area]:Clone()
local api=require(lib)
frame()
local t=os.clock()
f.Parent=workspace
if baseline then
	require(if forest then kit.RuinsArt else kit.ForestArt)(false)
	task.spawn(a,f)
	wood(f)
else
	task.spawn(api.start,f,a,wood)
end
local n,stable=0,0
repeat
	task.wait(.1)
	local total=0
	for _,m in f:GetDescendants() do if m:IsA("MeshPart") then total+=1 end end
	stable=if total==n and n>0 then stable+1 else 0
	n=total
until stable>=4 or os.clock()-t>10
local row=measure(f,t)
f:Destroy()
if not baseline then api.stop() end
c.CameraType=old
task.wait(.75)
row.after=sample()
return game:GetService("HttpService"):JSONEncode(row)
