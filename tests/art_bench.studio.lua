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
assert(not workspace:FindFirstChild(name))
local link=remote.OnClientEvent:Connect(function(k,x) if k=="Start" then id=x elseif k=="Result" then done=x end end)
local t=os.clock()
remote:FireServer("Enter",area)
local ready=waitFor(function() return id and workspace:FindFirstChild(name) and workspace[name]:GetAttribute("KitReady") end)
if not ready then link:Disconnect() return "start timeout" end
local folder=workspace[name]
frame()
local row=measure(folder,t)

c.CameraType=old
remote:FireServer("Leave",id)
row.left=waitFor(function() return done and not folder.Parent end)
link:Disconnect()
task.wait(1)
row.after=sample()
row.stats=lib:GetAttributes()
return game:GetService("HttpService"):JSONEncode(row)
