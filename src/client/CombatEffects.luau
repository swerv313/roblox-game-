--!nonstrict
local Debris=game:GetService("Debris")
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local localPlayer=game:GetService("Players").LocalPlayer
local vec=Vector3.new
local gold=Color3.fromHex("FFD27C")
local ice=Color3.fromHex("62F1FF")
local red=Color3.fromHex("FF5966")
local function part(size,cf,tint,ttl)
	local p=Instance.new("Part")
	p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
	p.Material,p.Size,p.Color,p.CFrame=Enum.Material.Neon,size,tint,cf
	p.Name="TransientCombatFX"
	p.Parent=workspace
	Debris:AddItem(p,ttl+0.1)
	return p
end
local function tween(obj,duration,props)
	Tween:Create(obj,TweenInfo.new(duration,Enum.EasingStyle.Quad),props):Play()
end
-- Limit simultaneous cues from multi-target swings and overlapping bursts.
local lastSound={}
local function sound(parent,name,pitch,volume)
	local now=os.clock()
	if now-(lastSound[name] or -1)<0.09 then return end
	lastSound[name]=now
	local s=Instance.new("Sound")
	s.SoundId="rbxasset://sounds/"..name
	s.PlaybackSpeed,s.Volume,s.RollOffMaxDistance=pitch,volume,60
	s.Parent=parent
	Debris:AddItem(s,2)
	s:Play()
end
local function ring(pos,radius,color,ttl)
	local cf=CFrame.new(pos.X,0.18,pos.Z)*CFrame.Angles(0,0,math.pi/2)
	local p=part(vec(0.08,1,1),cf,color,ttl)
	p.Shape=Enum.PartType.Cylinder
	p.Transparency=0.38
	tween(p,ttl,{Size=vec(0.08,2*radius,2*radius),Transparency=0.94})
end
-- Keep a small pool of screen-space labels. Positions follow the world hit
-- as the camera moves, with no world-space occlusion or per-hit connections.
local overlay=Instance.new("ScreenGui")
overlay.Name="DamageFeedback"
overlay.ResetOnSpawn=false
overlay.ScreenInsets=Enum.ScreenInsets.None
overlay.DisplayOrder=0
overlay.Parent=localPlayer:WaitForChild("PlayerGui")
local labels={}
local cursor=0
local rendering
local function renderNumbers()
	local now=os.clock()
	local active=false
	local camera=workspace.CurrentCamera
	for _,entry in labels do
		local t=now-entry.start
		local txt=entry.text
		if t>=1.12 or not camera then
			txt.Visible=false
		else
			active=true
			local point,visible=camera:WorldToViewportPoint(entry.pos)
			txt.Visible=visible
			if visible then
				local alpha=math.clamp((t-0.68)/0.44,0,1)
				txt.TextTransparency=alpha
				txt.TextStrokeTransparency=0.05+0.95*alpha
				txt.Position=UDim2.fromOffset(point.X+entry.offset,point.Y-12-36*math.min(t,1))
			end
		end
	end
	if not active and rendering then rendering:Disconnect() rendering=nil end
end
local function numberAt(pos,amount,crit,color)
	cursor=cursor%16+1
	local entry=labels[cursor]
	if not entry then
		local text=Instance.new("TextLabel")
		text.Name="Damage"
		text.Size=UDim2.fromOffset(156,44)
		text.AnchorPoint=Vector2.new(.5,.5)
		text.BackgroundTransparency=1
		text.TextStrokeColor3=Color3.fromHex("101622")
		text.Font=Enum.Font.GothamBold
		text.Visible=false
		text.Parent=overlay
		entry={text=text}
		labels[cursor]=entry
	end
	entry.start,entry.pos,entry.offset=os.clock(),pos+vec(0,1.6,0),if cursor%2==0 then -32 else 32
	local txt=entry.text
	txt.TextColor3,txt.TextSize=color,if crit then 28 else 23
	txt.Text=(if crit then "CRIT  " else "")..tostring(amount)
	if not rendering then rendering=Run.RenderStepped:Connect(renderNumbers) end
end
local function hit(pos,amount,crit,kind)
	local color=if kind=="Incoming" then red elseif crit then gold else Color3.new(1,1,1)
	local p=part(vec(0.4,0.4,0.4),CFrame.new(pos),color,1.18)
	p.Shape=Enum.PartType.Ball
	tween(p,0.2,{Transparency=1,Size=vec(3,3,3)})
	numberAt(pos,amount,crit,color)
	sound(p,if kind=="Defeat" then "impact_explosion_03.mp3" else "action_jump_land.mp3",
		if crit then 1.8 else 1.35,if kind=="Defeat" then 0.045 else 0.33)
end

-- Layer a short procedural shoulder swing over the normal avatar animation.
local swings={}
local function animate(player,seconds)
	local char=player.Character
	if not char then return end
	local shoulder=char:FindFirstChild("RightShoulder",true) or char:FindFirstChild("Right Shoulder",true)
	if not shoulder or not (shoulder:IsA("AnimationConstraint") or shoulder:IsA("Motor6D")) then return end
	swings[shoulder]={start=os.clock(),duration=math.clamp(seconds*0.72,0.22,0.52)}
end
Run.PreAnimation:Connect(function()
	for joint,s in swings do
		if joint.Parent and s.base then joint.Transform=s.base end
	end
end)
Run.PreSimulation:Connect(function()
	for joint,s in swings do
		local u=(os.clock()-s.start)/s.duration
		if not joint.Parent or u>=1 then swings[joint]=nil; continue end
		local weight=math.sin(u*math.pi)
		s.base=joint.Transform
		local angle=(u-0.45)*3.8*weight
		joint.Transform=s.base*CFrame.Angles(1.15*weight,angle,-0.38*weight)
	end
end)

local function swing(player,shape,from,to,range,cooldown)
	if player~=localPlayer then animate(player,cooldown) end
	local delta=to-from
	if delta.Magnitude<0.1 then return end
	if shape=="bolt" then
		local p=part(vec(0.22,0.22,delta.Magnitude),CFrame.lookAt(from+delta/2,to),ice,0.45)
		tween(p,0.34,{Transparency=1,Size=vec(0.06,0.06,delta.Magnitude)})
		sound(p,"action_jump.mp3",1.85,0.35)
	elseif shape=="ring" then
		ring(from,range,ice,0.38)
		local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then sound(root,"impact_explosion_03.mp3",1.8,0.035) end
	else
		local flat=Vector3.new(delta.X,0,delta.Z)
		local center=CFrame.lookAt(from,from+(if flat.Magnitude>0.01 then flat.Unit else Vector3.zAxis))
		local r=math.min(range*0.65,5.6)
		for i=-4,4 do
			local cf=center*CFrame.Angles(0,i*0.22,0)*CFrame.new(0,i*0.13,-r)
			local p=part(vec(r*0.26,0.12,0.25),cf,gold,0.25)
			tween(p,0.2,{Transparency=1,CFrame=cf*CFrame.new(0,0,-0.9)})
		end
		local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then sound(root,"action_swim.mp3",2.35,0.4) end
	end
end
return {animate=animate,Swing=swing,Hit=hit,Warn=function(pos,radius,duration)
	local cf=CFrame.new(pos.X,0.35,pos.Z)*CFrame.Angles(0,0,math.pi/2)
	local edge=part(vec(0.04,2*radius,2*radius),cf,red,duration)
	edge.Shape=Enum.PartType.Cylinder
	edge.Transparency=0.8
	tween(edge,duration,{Transparency=0.52})
	ring(pos,radius,red,duration)
end}
