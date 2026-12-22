-- Area playtest. Environment changes are local to the participant.
local art=require(script.Parent.ArtLibrary)
local light=game:GetService("Lighting")
local remote=game.ReplicatedStorage:WaitForChild("DungeonRun")
local rgb=Color3.fromHex
local mint,gold,pale,ink=rgb("8AF5C7"),rgb("FFD584"),rgb("F1F7EA"),rgb("112C30")
-- Keep the scenery visible and bring the camera inside the nearest solid.
local function cameraClearance(folder,player)
	local run=game:GetService("RunService")
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances={folder}
	params.RespectCanCollide=true
	run:BindToRenderStep("ForestClearance",Enum.RenderPriority.Camera.Value+1,function()
		local cam=workspace.CurrentCamera
		if not cam or not folder.Parent or not player.Character or
			cam.CameraSubject~=player.Character:FindFirstChildOfClass("Humanoid") or
			cam.CameraType~=Enum.CameraType.Custom or game:GetService("VRService").VREnabled then return end
		local focus=cam.Focus.Position
		local delta=cam.CFrame.Position-focus
		if delta.Magnitude<.55 then return end
		local hit=workspace:Spherecast(focus,.42,delta,params)
		if hit then
			cam.CFrame=CFrame.new(focus+delta.Unit*math.max(.1,hit.Distance-.08))*cam.CFrame.Rotation
		end
	end)
	return function() run:UnbindFromRenderStep("ForestClearance") end
end
local function timeText(t)
	return ("%02d:%02d"):format(math.floor(t/60),math.floor(t%60))
end
local function score(parent)
	local output=Instance.new("AudioDeviceOutput",parent)
	local function voice(name,vol,pitch,loop)
		local a=Instance.new("AudioPlayer",output)
		a.Asset="rbxasset://sounds/"..name
		a.Volume,a.PlaybackSpeed,a.Looping=vol,pitch,loop
		local wire=Instance.new("Wire",a)
		wire.SourceInstance,wire.TargetInstance=a,output
		if loop then a:Play() end
		return a
	end
	voice("action_falling.ogg",0.08,0.57,true)
	voice("action_swim.mp3",0.045,0.54,true)
	local breeze=voice("action_falling.ogg",0.013,0.32,true)
	local tween=game:GetService("TweenService")
	return function(active)
		tween:Create(breeze,TweenInfo.new(2),{Volume=if active then 0.12 else 0.013,
			PlaybackSpeed=if active then 0.44 else 0.32}):Play()
	end,function() output:Destroy() end
end
return function(gui,top,bar,bag,resize,panel,label,button)
	local launch=button(top,"Forest",168,112,156,42,ink,mint)
	local card=panel("ForestBrief",428,322)
	card.AnchorPoint,card.Position=Vector2.new(0.5,0.5),UDim2.fromScale(0.5,0.5)
	card.Visible=false
	label(card,"INTO THE FOREST    /    EASY    •    SOLO",20,14,390,25,13,mint)
	local title=label(card,"",20,42,390,40,26,gold)
	local body=label(card,"",20,85,390,158,16,pale)
	body.TextWrapped,body.TextTruncate=true,Enum.TextTruncate.None
	local enter=button(card,"Enter",16,250,126,50,mint,ink)
	local close=button(card,"Lobby",292,250,120,50,ink,pale)
	local hud=panel("Trail",344,90)
	hud.Visible=false
	local header=label(hud,"",13,7,250,23,13,mint)
	local objective=label(hud,"",13,31,252,25,15,pale)
	local clock=label(hud,"",13,58,312,22,13,gold)
	local leave=button(hud,"Leave",265,10,68,42,ink,pale)
	local toast=panel("TrailNote",340,42)
	toast.Visible=false
	toast.AnchorPoint,toast.Position=Vector2.new(0.5,0),UDim2.fromScale(0.5,0.25)
	local note=label(toast,"",6,0,328,42,14,gold,true)
	local player=game.Players.LocalPlayer
	local stopClearance
	local muted={}
	local rays,brightness,soft,shadows
	local previousAmbient,skyFog,outdoor,bloom
	local zoom,oldFog,oldStart,oldColor
	local id,start,theme,count,tint,music,stop,oldTime
	local serial=0
	local nextArena=button(card,"Ruins",150,250,134,50,ink,gold)
	local endScene,sky,stars,bodies
	local selected="forestEntrance"
	local previewOnly=game.ReplicatedStorage:GetAttribute("ForestPreview")==true
	if previewOnly then close.Text="Close" end
	-- A private server has no courtyard behind the card after character death.
	local backdrop
	local function coverPad(show)
		if not show then
			if backdrop then backdrop:Destroy() backdrop=nil end
			return
		end
		if backdrop then return end
		local layer=Instance.new("ScreenGui")
		layer.Name="ForestRecovery"
		layer.DisplayOrder=gui.DisplayOrder-1
		layer.IgnoreGuiInset=true
		layer.ResetOnSpawn=false
		local fill=Instance.new("Frame",layer)
		fill.Size=UDim2.fromScale(1,1)
		fill.BorderSizePixel=0
		fill.BackgroundColor3=Color3.new(1,1,1)
		local shade=Instance.new("UIGradient",fill)
		shade.Color=ColorSequence.new(ink,rgb("0B1020"))
		shade.Rotation=90
		backdrop=layer
		layer.Parent=gui.Parent
	end
	gui.Destroying:Connect(function() coverPad(false) end)
	local results,held,canContinue=false,false,false
	local trial=button(card,"Private pilot",278,8,134,32,ink,gold)
	trial.Visible=false
	local function travel(action)
		local screen=Instance.new("ScreenGui")
		screen.IgnoreGuiInset=true
		local message=Instance.new("TextLabel",screen)
		message.Size=UDim2.fromScale(1,1)
		message.BackgroundColor3,message.TextColor3=ink,mint
		message.Font,message.TextSize=Enum.Font.GothamMedium,22
		message.Text=if action=="Pilot" then "Forest Entrance  ·  Crossing the veil" elseif action=="Continue" then "Overgrown Ruins  ·  Crossing the veil" else "Returning to the courtyard"
		game:GetService("TeleportService"):SetTeleportGui(screen)
		remote:FireServer(action)
	end
	trial.Activated:Connect(function() travel("Pilot") end)
	local function preview()
		if id or bag.Visible or not bar.Visible then return end
		card.Visible=true
		results=false
		close.Text=if previewOnly then "Close" else "Lobby"
		nextArena.Active,nextArena.AutoButtonColor,nextArena.TextColor3=true,true,gold
		trial.Visible=player:GetAttribute("ForestPilot")=="Lobby"
		selected="forestEntrance"
		nextArena.Visible=not previewOnly and player:GetAttribute("ForestPilot")~="Forest"
		nextArena.Text=if (gui:GetAttribute("ClearedArena") or 0)>=1 then "Ruins" else "Ruins locked"
		title.Text="Forest Entrance"
		body.Text="Arena 1   /   Level 1+   /   2–4 min\n\nClear six seals and face the Briar Sentinel.\nRewards appear when the boss falls.\n\nOne weapon  ·  40 Gold  ·  6 Essence  ·  65 XP\nSecret caches  ·  2% Epic Thornblade each"
		enter.Text="Enter forest"
		resize()
	end
	launch.Activated:Connect(preview)
	close.Activated:Connect(function()
		if player:GetAttribute("ForestPilot")=="Forest" then travel("Return") return end
		if held then remote:FireServer("Return") return end
		card.Visible=false resize()
	end)
	enter.Activated:Connect(function() remote:FireServer("Enter",selected) end)
	nextArena.Activated:Connect(function()
		if results then
			if canContinue then
				if player:GetAttribute("ForestPilot")=="Forest" then travel("Continue") else remote:FireServer("Continue") end
			end
			return
		end
		if (gui:GetAttribute("ClearedArena") or 0)<1 then
			title.Text="Clear Forest Entrance first"
			return
		end
		trial.Visible=false
		selected="overgrownRuins"
		title.Text="Overgrown Ruins"
		body.Text="Arena 2   /   4–6 min   /   The Ruined Sentinel\n\nOne weapon  ·  65 Gold  ·  10 Essence  ·  100 XP\nRuined Cleaver 15%   ·   Forgotten Longbow 8%\nRunebound Staff 5%   ·   Sentinel's Blade 2%\nAncient Colossus 0.5%   ·   Standard 69.5%"
		enter.Text="Enter ruins"
		nextArena.Visible=false
	end)
	leave.Activated:Connect(function() if id then remote:FireServer("Leave",id) end end)
	local function clearScene()
		art.stop()
		if endScene then endScene() end
		if sky then sky.StarCount,sky.CelestialBodiesShown=stars,bodies sky=nil end
		if stopClearance then stopClearance() stopClearance=nil end
		if tint then
			tint:Destroy()
			stop()
			light.ClockTime=oldTime
			light.Ambient,light.OutdoorAmbient=previousAmbient,outdoor
			bloom:Destroy()
			if rays then
				for _,a in muted do if a.Parent then a.Enabled=true end end
				table.clear(muted)
				rays:Destroy()
				rays=nil
				light.Brightness,light.ShadowSoftness,light.GlobalShadows=brightness,soft,shadows
			end
			player.CameraMaxZoomDistance=zoom
			if skyFog then skyFog.Parent=light end
			light.FogStart,light.FogEnd,light.FogColor=oldStart,oldFog,oldColor
			tint=nil
		end
	end
	remote.OnClientEvent:Connect(function(action,a,b,c,d,e,f)
		if action=="Returned" then
			coverPad(false)
			clearScene()
			held,results,card.Visible=false,false,false
			resize()
		elseif action=="Defeat" and id==a then
			leave.Visible,toast.Visible=false,false
			objective.Text="Sentinel defeated"
			music(false)
			if not b or not b.Parent then return end
			-- Stagger, fold forward, then shed the stone plates or branches.
			local origin=b:GetPivot()
			local pieces={}
			for _,part in b:GetDescendants() do
				if part:IsA("BasePart") and part.Transparency<1 then
					local localPose=origin:ToObjectSpace(part.CFrame)
					local offset=localPose.Position
					local drift=Vector3.new(offset.X*.4,if c then -2 else 3,offset.Z*.4)
					table.insert(pieces,{part,localPose,drift})
				end
			end
			local connection
			connection=game:GetService("RunService").RenderStepped:Connect(function()
				local t=math.max(0,workspace:GetServerTimeNow()-d)
				if id~=a or not b.Parent or t>=2.65 then connection:Disconnect() return end
				local fall=math.clamp((t-.38)/1.15,0,1)
				fall=fall*fall*(3-2*fall)
				local fade=math.clamp((t-1.45)/1.05,0,1)
				local recoil=math.sin(math.min(t/.65,1)*math.pi)
				local pose=origin*CFrame.new(0,-fall*1.65,-fall*1.4)*CFrame.Angles(.19*recoil-1.18*fall,0,.08*fall)
				for i,row in pieces do
					local part=row[1]
					if part.Parent then
						part.CFrame=pose*CFrame.new(row[3]*fade)*row[2]*CFrame.Angles(fade*math.sin(i),0,fade*math.cos(i))
						part.LocalTransparencyModifier=fade
					end
				end
			end)
		elseif action=="Awaken" and id and id==c then
			if endScene then return end
			local home,stamp=a,b
			local cam=workspace.CurrentCamera
			local vr=game:GetService("VRService").VREnabled
			local angle=cam.FieldOfView
			local stage=Instance.new("Folder",workspace)
			stage.Name="Throne dust"
			local rumble=Instance.new("Sound",stage)
			rumble.SoundId="rbxasset://sounds/action_falling.ogg"
			rumble.Volume,rumble.PlaybackSpeed,rumble.Looped=.29,.27,true
			rumble:Play()
			local v=Vector3.new
			local stones={}
			local rng=Random.new(441)
			for j=1,21 do
				local rock=Instance.new("Part")
				local hero=j==1
				rock.Anchored,rock.CanCollide,rock.CanQuery,rock.CanTouch=true,false,false,false
				rock.Material,rock.Color=Enum.Material.Slate,rgb("58647E")
				rock.Size=if hero then v(14,14,14) else Vector3.one*rng:NextNumber(.45,2.6)
				rock.Transparency=1
				rock.Parent=stage
				stones[j]={rock,if hero then 8.48 else rng:NextNumber(3.7,9.4),if hero then v(0,17,-55) else v(rng:NextNumber(-16,16),11,-52+rng:NextNumber(-3,4))}
			end
			local track
			pcall(function()
				local char=player.Character
				local anim=char.Animate.walk:FindFirstChildWhichIsA("Animation")
				track=char.Humanoid.Animator:LoadAnimation(anim)
				track.Priority=Enum.AnimationPriority.Action
				track:Play(.2)
			end)
			local hit=false
			local run=game:GetService("RunService")
			if not vr then cam.CameraType=Enum.CameraType.Scriptable end
			local owner=gui:FindFirstChild("OwnerControls")
			if owner then owner.Visible=false end
			hud.Visible,toast.Visible,bar.Visible=false,false,false
			endScene=function()
				run:UnbindFromRenderStep("RuinsReveal")
				if track then track:Stop(.1) end
				stage:Destroy()
				if not vr then cam.CameraType,cam.FieldOfView=Enum.CameraType.Custom,angle end
				endScene=nil
				hud.Visible=id~=nil
				resize()
			end
			run:BindToRenderStep("RuinsReveal",Enum.RenderPriority.Camera.Value+5,function()
				local t=math.max(0,workspace:GetServerTimeNow()-stamp)
				if t>=13.4 or not id or not player.Character then endScene() return end
				if t>4.55 and track then track:Stop(.2) track=nil end
				for j,row in stones do
					local age=(t-row[2])/1.07
					local rock=row[1]
					if age>=0 and age<1.24 then
						rock.Transparency=math.clamp((age-1)*4.2,0,1)
						rock.CFrame=CFrame.new(home+row[3]+v(0,48*math.max(0,1-age*age),0))*CFrame.Angles(age,age*j,age*.5)
					else rock.Transparency=1 end
				end
				if t>=9.55 and not hit then
					hit=true
					local impact=Instance.new("Sound",stage)
					impact.SoundId="rbxasset://sounds/collide.wav"
					impact.PlaybackSpeed,impact.Volume=.43,.22
					impact:Play()
					local dust=Instance.new("Smoke",stones[1][1])
					dust.Size,dust.RiseVelocity,dust.Opacity=18,5,.55
					dust.Color=rgb("A1A7BE")
				end
				if vr then return end
				local eye,aim
				if t<4.6 then
					local z=if t<1.55 then 94-5*t else 86-(t-1.55)*14.67
					eye,aim=v(-5,5,z),v(0,4,z-24)
				elseif t<8 then
					eye,aim=v(11-(t-4.6)*3,15,-29),v(0,18+(t-4.6)*.8,-52)
				elseif t<10.45 then
					eye,aim=v(-19,21,-27),v(0,19,-47)
				else
					local k=(t-10.45)/2.95
					eye,aim=v(13*(1-k),6,4+37*k),v(0,5,-24+23*k)
				end
				local shake=if hit then math.max(0,.7-(t-9.55)*1.35) elseif t>3.8 then .095 else .02
				cam.FieldOfView=58
				cam.CFrame=CFrame.lookAt(home+eye+v(math.noise(t*17,1),math.noise(2,t*16),0)*shake,home+aim)
				cam.Focus=CFrame.new(home+aim)
			end)
		elseif action=="Preview" then preview()
		elseif action=="Note" then
			serial+=1
			local n=serial
			note.Text,toast.Visible=a,true
			task.delay(3,function() if n==serial then toast.Visible=false end end)
		elseif action=="Start" then
			if tint then clearScene() end
			held,results,leave.Visible=false,false,true
			selected=e or "forestEntrance"
			id,start,theme,count=a,b,c,d
			card.Visible,hud.Visible,bag.Visible=false,true,false
			task.spawn(function()
				-- A previous run can still be replicating out under the same folder name.
				local origin=f
				local folder
				local params=RaycastParams.new()
				params.FilterType=Enum.RaycastFilterType.Include
				params.RespectCanCollide=true
				local function ready()
					local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
					if not root or (root.Position-origin).Magnitude>8 then return false end
					for _,child in workspace:GetChildren() do
						if child.Name=="Forest_"..player.UserId and child:GetAttribute("RunId")==a then
							folder=child
							break
						end
					end
					if not folder or not folder.Parent then return false end
					params.FilterDescendantsInstances={folder}
					for _,offset in {Vector3.zero,Vector3.xAxis*2,-Vector3.xAxis*2,Vector3.zAxis*2,-Vector3.zAxis*2} do
						local hit=workspace:Raycast(origin+offset+Vector3.yAxis*5,-Vector3.yAxis*6,params)
						if not hit or math.abs(hit.Position.Y-origin.Y)>.7 then return false end
					end
					return true
				end
				local deadline=os.clock()+20
				while id==a and os.clock()<deadline do
					if ready() then
						game:GetService("RunService").Heartbeat:Wait()
						if id==a and ready() then break end
					end
					task.wait(.06)
				end
				if id==a and ready() then
					coverPad(false)
					remote:FireServer("FloorReady",a)
					stopClearance=cameraClearance(folder,player)
					local ruins=selected=="overgrownRuins"
					local renderer=require(if ruins then script.Parent.RuinsArt else script.Parent.ForestArt)
					local wood=require(script.Parent.Twistwood)
					if id==a and folder.Parent then art.start(folder,renderer,wood) end
				end
			end)
			oldTime=light.ClockTime
			previousAmbient=light.Ambient
			outdoor=light.OutdoorAmbient
			light.Ambient,light.OutdoorAmbient=rgb("9299A5"),rgb("ABBCC8")
			bloom=Instance.new("BloomEffect")
			bloom.Intensity,bloom.Size,bloom.Threshold,bloom.Parent=0.09,18,1.6,light
			zoom=player.CameraMaxZoomDistance
			player.CameraMaxZoomDistance=math.min(zoom,15)
			local camera=workspace.CurrentCamera
			if camera and player.Character and camera.CameraSubject==player.Character:FindFirstChildOfClass("Humanoid") and not game:GetService("VRService").VREnabled then
				camera.CFrame=CFrame.lookAt(camera.CFrame.Position,camera.CFrame.Position+Vector3.new(-0.51,-0.21,-1))
			end
			skyFog=light:FindFirstChildOfClass("Atmosphere")
			if skyFog then skyFog.Parent=nil end
			oldFog,oldStart,oldColor=light.FogEnd,light.FogStart,light.FogColor
			light.FogStart,light.FogEnd,light.FogColor=28,191,rgb("76ACD4")
			tint=Instance.new("ColorCorrectionEffect",light)
			if selected=="overgrownRuins" then
				brightness,soft,shadows=light.Brightness,light.ShadowSoftness,light.GlobalShadows
				sky=light:FindFirstChildOfClass("Sky")
				if sky then
					stars,bodies=sky.StarCount,sky.CelestialBodiesShown
					sky.StarCount,sky.CelestialBodiesShown=9500,true
				end
				light.ClockTime=.65
				light.Brightness,light.ShadowSoftness,light.GlobalShadows=2.6,.45,true
				light.Ambient,light.OutdoorAmbient=rgb("554278"),rgb("9170BB")
				light.FogStart,light.FogEnd,light.FogColor=52,660,rgb("513870")
				for _,a in light:GetChildren() do
					if a~=bloom and (a:IsA("BloomEffect") or a:IsA("SunRaysEffect")) and a.Enabled then
						a.Enabled=false
						table.insert(muted,a)
					end
				end
				rays=Instance.new("SunRaysEffect")
				rays.Intensity,rays.Spread,rays.Parent=.085,.8,light
				bloom.Intensity,bloom.Threshold=.105,1.75
				player.CameraMaxZoomDistance=math.min(zoom,20)
			end
			music,stop=score(gui)
			resize()
			task.spawn(function()
				while id==a do
					clock.Text=theme.."    /    Easy    /    "..timeText(workspace:GetServerTimeNow()-start)
					task.wait(0.25)
				end
			end)
		elseif action=="Progress" and id then
			header.Text=("FOREST ENTRANCE    /    %d OF %d"):format(a,count)
			objective.Text=if d then "Awaken the blue Moonwell" elseif a==count and b>0 then "Defeat the Briar Sentinel" elseif b>0 then "Break the seal  ·  "..b..(if b==1 then " enemy" else " enemies") elseif a<count then "Gate open  ·  follow the path" else "Sentinel defeated"
			if selected=="overgrownRuins" then
				header.Text=if a>=4 then e else ("%d/6   %s"):format(a,e)
				if f>0 then objective.Text=if f==1 then "Use the violet rune by the entry" else "Break crystals  ·  "..(f-1).." left"
				elseif d then objective.Text="Activate all three amber runes"
				elseif a==6 and b==0 then objective.Text="Sentinel defeated"
				elseif a==6 and e=="The Bridge" then objective.Text="Approach the sealed doors"
				elseif a==6 and b>0 then objective.Text="Defeat the Ruined Sentinel"
				elseif a==5 and b>0 then objective.Text="Break the Keeper’s protection" end
			end
			local t=(a-1)/math.max(1,count-1)
			light.ClockTime=({Sunlit=13.2,Mystical=14.6,Twilight=16.2})[theme]+t*0.6
			tint.TintColor=rgb(({Sunlit="FFF4D8",Mystical="C7EEFF",Twilight="F4DEFF"})[theme]):Lerp(rgb("EFBDFF"),t*0.68)
			tint.Contrast=0.06+t*0.07
			if rays then
				light.ClockTime=.65+t*.6
				tint.TintColor,tint.Contrast,tint.Saturation=rgb("FFF9EE"),.09,.19
			end
			music(c)
		elseif action=="Result" then
			coverPad(not d and player:GetAttribute("ForestPilot")=="Forest")
			if d then music(false) else clearScene() end
			id=nil
			hud.Visible,card.Visible=false,true
			title.Text=a
			results=true
			trial.Visible=false
			held=d==true
			local won=a=="Trail cleared"
			canContinue=won and not previewOnly and selected=="forestEntrance"
			nextArena.Visible=won
			nextArena.Text="Continue"
			nextArena.Active,nextArena.AutoButtonColor=canContinue,canContinue
			nextArena.TextColor3=if canContinue then gold else rgb("84929F")
			close.Text=if previewOnly then "Close" else "Back to Lobby"
			close.TextSize=13
			toast.Visible=false
			body.Text=("%s   /   %s\n\n%d defeated    ·    %d caches opened\n%d XP    ·    %d Gold    ·    %d Essence\n\n%s"):format(if selected=="overgrownRuins" then "Overgrown Ruins" else "Forest Entrance",timeText(c),b.kills,b.chests,b.xp,b.gold,b.essence,if #b.items>0 then table.concat(b.items,", ") else "No equipment found")
			enter.Text="Restart"
			if won then
				title.Text=if selected=="forestEntrance" then "Briar Sentinel defeated" else "Ruined Sentinel defeated"
				body.Text..=if canContinue then "\nNext  ·  Overgrown Ruins" else "\nNo further arena available"
				card.Position=UDim2.new(.5,0,.5,25)
				game:GetService("TweenService"):Create(card,TweenInfo.new(.35,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Position=UDim2.fromScale(.5,.5)}):Play()
			end
			resize()
		end
	end)
	local arriving=false
	local function arrival()
		local onward=player:GetAttribute("ContinueRuins")==true
		if arriving or (not onward and player:GetAttribute("ForestPilot")~="Forest") then return end
		arriving=true
		task.spawn(function()
			for _=1,40 do
				task.wait(.5)
				if id or results then return end
				local char=player.Character
				if char and char:FindFirstChild("HumanoidRootPart") then
					remote:FireServer("Enter",if onward then "overgrownRuins" else "forestEntrance")
					break
				end
			end
			task.wait(6)
			if not id and not results then preview() end
		end)
	end
	player:GetAttributeChangedSignal("ContinueRuins"):Connect(arrival)
	player:GetAttributeChangedSignal("ForestPilot"):Connect(arrival)
	arrival()
	local bg=bar.BackgroundTransparency
	return function(size,compact,scale,bottom)
		card.UIScale.Scale=math.min(1,(size.X-16)/428,(size.Y-16)/322)
		hud.UIScale.Scale=if compact then math.min(scale,(size.X-24)/660) else math.min(1,(size.X-24)/344)
		hud.Position=UDim2.fromOffset(10,10)
		toast.UIScale.Scale=hud.UIScale.Scale
		if card.Visible then bar.Visible=false end
		if card.Visible or id then top.Visible=false end
		local owner=gui:FindFirstChild("OwnerControls")
		if owner then
			local drawer=gui:FindFirstChild("ServerTuning")
			owner.Visible=not endScene and not card.Visible and not bag.Visible and not (drawer and drawer.Visible)
		end
		bar.BackgroundTransparency=if id then 1 else bg
		for _,child in bar:GetChildren() do
			if child:IsA("GuiObject") and child.Name~="Combat" then child.Visible=not id end
			if child:IsA("UIStroke") then child.Enabled=not id end
		end
		if id and not compact then bar.Combat.Position=UDim2.fromOffset(0,66) end
	end
end
