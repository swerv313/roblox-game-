-- Studio Client only. Start in lobby with both arenas unlocked. No claims or simulated rewards.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsClient())
local p=game.Players.LocalPlayer
assert(not workspace:FindFirstChild("Forest_"..p.UserId))
local remote=game.ReplicatedStorage.DungeonRun
local root=p.Character.HumanoidRootPart
local name="Forest_"..p.UserId
local results={}
local id,area
local link=remote.OnClientEvent:Connect(function(k,a,b,c,d,e) if k=="Start" then id,area=a,e elseif k=="Result" then id=nil end end)
local function waitUntil(check)
 local limit=os.clock()+7
 repeat task.wait() until check() or os.clock()>limit
 assert(check(),"transition timeout "..#results)
end
local ok,err=pcall(function()
for _,key in string.split("ffrrfr","") do
 local target=if key=="r" then "overgrownRuins" else "forestEntrance"
 local y=if key=="r" then 180 else 0
 local before=os.clock()
 remote:FireServer("Enter",target)
 waitUntil(function() return id~=nil end)
 assert(area==target)
 waitUntil(function() return not root.Anchored and root.Position.Y>y+1 and root.Position.X>800 end)
 local floor=math.huge before=os.clock()
 repeat
  game.RunService.Heartbeat:Wait()
  floor=math.min(floor,root.Position.Y-y)
  assert(floor>1 and id,"fall "..#results)
 until os.clock()-before>1.6
 local folder=workspace:FindFirstChild(name)
 waitUntil(function() floor=math.min(floor,root.Position.Y-y) return folder and folder:GetAttribute("RunId")==id and folder:GetAttribute("KitReady") end) assert(floor>1 and math.abs(root.Position.Y-y-2.8)<.5,"not settled")
 table.insert(results,math.floor(floor*100)/100)
 remote:FireServer("Leave",id)
 waitUntil(function() return not id and not folder.Parent and root.Position.Magnitude<48 end)
 task.wait(.07)
end
end)
link:Disconnect()
return game.HttpService:JSONEncode({ok=ok,err=err,mins=results})
