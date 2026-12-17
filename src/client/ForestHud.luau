-- Area playtest. Environment changes are local to the participant.
local light=game:GetService("Lighting")
local remote=game.ReplicatedStorage:WaitForChild("DungeonRun")
local rgb=Color3.fromHex
local mint,gold,pale,ink=rgb("8AF5C7"),rgb("FFD584"),rgb("F1F7EA"),rgb("112C30")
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
	local chime=voice("volume_slider.ogg",0.06,1,false)
	local drum=voice("action_jump_land.mp3",0.12,0.6,false)
	local notes={0,7,12,10,3,7,14,12,0,7,15,14,10,7,3,7}
	local beat,level,active=0,0,false
	task.spawn(function()
		while output.Parent do
			level=math.clamp(level+(if active then 0.18 else -0.13),0,1)
			if level>0 or beat%8==0 then
				chime.PlaybackSpeed=0.55*2^(notes[beat%16+1]/12)
				chime.Volume=0.022+0.07*level
				chime.TimePosition=0
				chime:Play()
			end
			if beat%2==0 and level>0 then
				drum.Volume=level*0.18
				drum.TimePosition=0
				drum:Play()
			end
			beat+=1
			task.wait(0.29)
		end
	end)
	return function(value) active=value end,function() output:Destroy() end
end
return function(gui,top,bar,bag,resize,panel,label,button)
	local launch=button(top,"Forest",0,112,115,39,ink,mint)
	local card=panel("ForestBrief",428,322)
	card.AnchorPoint,card.Position=Vector2.new(0.5,0.5),UDim2.fromScale(0.5,0.5)
	card.Visible=false
	label(card,"FORGOTTEN FOREST    /    EASY    •    SOLO",20,14,390,25,13,mint)
	local title=label(card,"",20,42,390,40,26,gold)
	local body=label(card,"",20,85,390,158,16,pale)
	body.TextWrapped,body.TextTruncate=true,Enum.TextTruncate.None
	local enter=button(card,"Enter",20,250,188,50,mint,ink)
	local close=button(card,"Lobby",220,250,188,50,ink,pale)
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
	local id,start,theme,count,tint,music,stop,oldTime
	local serial=0
	local function preview()
		if id or bag.Visible or not bar.Visible then return end
		card.Visible=true
		title.Text="Forest Entrance"
		body.Text="Area 1 playtest   /   Level 1+   /   3–5 min\n\nClear four seals. Watch for slimes and scouts.\nFollow the stones to the golden trailstone.\n\n40 Gold  ·  6 Essence  ·  65 XP on finish\nSecret caches  ·  2% Epic Thornblade each"
		enter.Text="Enter forest"
		resize()
	end
	launch.Activated:Connect(preview)
	close.Activated:Connect(function() card.Visible=false resize() end)
	enter.Activated:Connect(function() remote:FireServer("Enter","forestEntrance") end)
	leave.Activated:Connect(function() if id then remote:FireServer("Leave",id) end end)
	remote.OnClientEvent:Connect(function(action,a,b,c,d)
		if action=="Preview" then preview()
		elseif action=="Note" then
			serial+=1
			local n=serial
			note.Text,toast.Visible=a,true
			task.delay(3,function() if n==serial then toast.Visible=false end end)
		elseif action=="Start" then
			id,start,theme,count=a,b,c,d
			card.Visible,hud.Visible,bag.Visible=false,true,false
			oldTime=light.ClockTime
			tint=Instance.new("ColorCorrectionEffect",light)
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
			objective.Text=if b>0 then "Break the seal  ·  "..b..(if b==1 then " enemy" else " enemies") elseif a<count then "Gate open  ·  follow the path" else "Use the golden trailstone"
			local t=(a-1)/math.max(1,count-1)
			light.ClockTime=({Sunlit=14,Mystical=16,Twilight=17.4})[theme]+t*0.9
			tint.TintColor=rgb(({Sunlit="FFF4D8",Mystical="C7EEFF",Twilight="F4DEFF"})[theme]):Lerp(rgb("EFBDFF"),t*0.68)
			tint.Contrast=0.06+t*0.07
			music(c)
		elseif action=="Result" then
			if tint then tint:Destroy() stop() light.ClockTime=oldTime tint=nil end
			id=nil
			hud.Visible,card.Visible=false,true
			title.Text=a
			body.Text=("Forest Entrance   /   %s\n\n%d defeated    ·    %d caches opened\n%d XP    ·    %d Gold    ·    %d Essence\n\n%s\nArea preview only  ·  No dungeon unlock"):format(timeText(c),b.kills,b.chests,b.xp,b.gold,b.essence,if #b.items>0 then table.concat(b.items,", ") else "No equipment found")
			enter.Text="Retry"
			resize()
		end
	end)
	local bg=bar.BackgroundTransparency
	return function(size,compact,scale,bottom)
		card.UIScale.Scale=math.min(1,(size.X-16)/428,(size.Y-16)/322)
		hud.UIScale.Scale=if compact then math.min(scale,(size.X-24)/660) else math.min(1,(size.X-24)/344)
		hud.Position=UDim2.fromOffset(10,10)
		toast.UIScale.Scale=hud.UIScale.Scale
		if card.Visible then bar.Visible=false end
		if card.Visible or id then top.Visible=false end
		local owner=gui:FindFirstChild("OwnerControls")
		if owner then owner.Visible=top.Visible and not bag.Visible end
		bar.BackgroundTransparency=if id then 1 else bg
		for _,child in bar:GetChildren() do
			if child:IsA("GuiObject") and child.Name~="Combat" then child.Visible=not id end
			if child:IsA("UIStroke") then child.Enabled=not id end
		end
		if id and not compact then bar.Combat.Position=UDim2.fromOffset(0,66) end
	end
end
