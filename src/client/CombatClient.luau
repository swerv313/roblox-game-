--!nonstrict
local player=game:GetService("Players").LocalPlayer
local input=game:GetService("UserInputService")
local effects=require(script.Parent.CombatEffects)
local remote=game:GetService("ReplicatedStorage"):WaitForChild("DungeonCombat")
return function(gui,top,bar)
	local white=Color3.fromHex("F0F6FF")
	local mint=Color3.fromHex("78F2CA")
	local gold=Color3.fromHex("FFD486")
	local function widget(parent,kind,name,x,y,w,h,color,size)
		local node=Instance.new(kind)
		node.Name=name
		node.Position=UDim2.fromOffset(x,y)
		node.Size=UDim2.fromOffset(w,h)
		node.BackgroundColor3=Color3.fromHex("112033")
		node.BorderSizePixel=0
		Instance.new("UICorner",node).CornerRadius=UDim.new(0,8)
		if kind~="Frame" then
			node.Font,node.TextSize,node.TextColor3=Enum.Font.GothamBold,size,color
			node.Text=""
		end
		node.Parent=parent
		return node
	end
	local group=widget(bar,"Frame","Combat",0,-84,462,78)
	local health=widget(group,"TextLabel","Health",6,4,119,23,mint,14)
	local progress=widget(group,"TextLabel","Progress",127,4,180,23,gold,13)
	local strip=widget(group,"Frame","Track",12,30,289,5)
	strip.BackgroundColor3=Color3.fromHex("34465D")
	local fill=widget(strip,"Frame","Current",0,0,289,5)
	fill.BackgroundColor3=mint
	local line=widget(group,"TextLabel","Stats",3,40,304,31,white,13)
	local basic=widget(group,"TextButton","Basic",310,6,70,66,gold,14)
	local skill=widget(group,"TextButton","Skill",386,6,70,66,mint,14)
	basic.BackgroundColor3=Color3.fromHex("40354A")
	skill.BackgroundColor3=Color3.fromHex("18424A")
	local toast=widget(group,"TextLabel","Reward",0,-38,462,32,gold,14)
	toast.Visible=false
	local serial=0
	local function message(s)
		serial+=1
		local n=serial
		toast.Text,toast.Visible=s,true
		task.delay(3,function() if n==serial then toast.Visible=false end end)
	end
	local profile,hum,listener
	local untilTime={Basic=0,Skill=0}
	local lock=0
	local function bind(char)
		local h=char:WaitForChild("Humanoid",8)
		if not h or char~=player.Character then return end
		if listener then listener:Disconnect() end
		hum=h
		untilTime.Basic,untilTime.Skill,lock=0,0,0
		local function update()
			local amount=math.clamp(h.Health/h.MaxHealth,0,1)
			fill.Size=UDim2.fromScale(amount,1)
			fill.BackgroundColor3=if amount<0.3 then Color3.fromHex("FF7079") else mint
			health.Text=if h.Health>0 then ("HP %d / %d"):format(math.ceil(h.Health),h.MaxHealth) else "Respawning…"
		end
		listener=h.HealthChanged:Connect(update)
		update()
	end
	player.CharacterAdded:Connect(bind)
	if player.Character then task.spawn(bind,player.Character) end
	local function act(action,pointer)
		local now=os.clock()
		if not profile or not bar.Visible or input:GetFocusedTextBox() or now<lock or now<untilTime[action] then return end
		local char=player.Character
		local root=char and char:FindFirstChild("HumanoidRootPart")
		if not root or not hum or hum.Health<=0 then return end
		local v=profile.stats
		if not v.ability then message("Equip a weapon in Inventory"); return end
		local aim=if pointer then player:GetMouse().Hit.Position-root.Position else root.CFrame.LookVector
		aim=Vector3.new(aim.X,0,aim.Z)
		if aim.Magnitude<0.01 then return end
		lock=now+0.21
		untilTime[action]=now+(if action=="Skill" then v.skillCooldown else v.cooldown)
		remote:FireServer(action,aim.Unit)
		effects.animate(player,v.cooldown)
	end
	local context=Instance.new("InputContext")
	context.Name="Combat"
	context.Parent=gui
	local function bindAction(action,button,keys)
		local a=Instance.new("InputAction")
		a.Name,a.Type=action,Enum.InputActionType.Bool
		a.Parent=context
		for _,key in keys do
			local b=Instance.new("InputBinding")
			b.KeyCode,b.Parent=key,a
		end
		a.Pressed:Connect(function()
			local pointer=input.PreferredInput==Enum.PreferredInput.KeyboardAndMouse
			if pointer and action=="Basic" then
				local pos=input:GetMouseLocation()
				for _,obj in player.PlayerGui:GetGuiObjectsAtPosition(pos.X,pos.Y) do
					if obj:IsA("GuiButton") or obj:IsA("TextBox") or obj:IsDescendantOf(bar) or obj:IsDescendantOf(top) then return end
				end
			end
			act(action,pointer)
		end)
		button.Activated:Connect(function() act(action,false) end)
	end
	bindAction("Basic",basic,{Enum.KeyCode.MouseLeftButton,Enum.KeyCode.ButtonR2})
	bindAction("Skill",skill,{Enum.KeyCode.Q,Enum.KeyCode.ButtonX})
	remote.OnClientEvent:Connect(function(kind,...)
		if kind=="Reward" then
			local r=...
			message(("+%d XP    +%d Gold    +%d Essence"):format(r.xp,r.gold,r.essence)
				..(if r.item then "   •   "..r.item elseif r.full then "   •   Bag full" else "")
				..(if r.level then "   LV "..r.level else ""))
		elseif effects[kind] then effects[kind](...) end
	end)
	local function layout(compact,size,scale,bottom)
		-- Positions are local to the bottom-centred, scaled roll panel.
		group.Size=UDim2.fromOffset(if compact then 310 else 462,78)
		if compact then
			local right=231+(size.X/2-12)/scale
			group.Position=UDim2.fromOffset(right-310,102+(bottom+10-size.Y)/scale)
			basic.Position=UDim2.fromOffset(160,86)
			skill.Position=UDim2.fromOffset(238,86)
			toast.Position=UDim2.fromOffset(310-right,(size.Y-bottom-10)/scale-140)
		else
			group.Position=UDim2.fromOffset(0,-84)
			basic.Position=UDim2.fromOffset(310,6)
			skill.Position=UDim2.fromOffset(386,6)
			toast.Position=UDim2.fromOffset(0,-38)
		end
	end
	local primary,secondary
	local function prompts()
		if input.PreferredInput==Enum.PreferredInput.Touch then
			primary,secondary="Attack","Skill"
		elseif input.PreferredInput==Enum.PreferredInput.Gamepad then
			local square=input:GetStringForKeyCode(Enum.KeyCode.ButtonX):find("Square")
			primary,secondary=if square then "R2" else "RT",if square then "Square" else "X"
		else
			primary,secondary="LMB","Q"
		end
	end
	input:GetPropertyChangedSignal("PreferredInput"):Connect(prompts)
	input.GamepadConnected:Connect(prompts)
	prompts()
	local elapsed=0
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		elapsed+=dt
		if elapsed<0.05 or not profile then return end
		elapsed=0
		local v=profile.stats
		local function timer(key,caption)
			local left=untilTime[key]-os.clock()
			return if left>0 then ("%.1fs"):format(left) else caption
		end
		local a=primary.."\n"..timer("Basic",v.style)
		local b=secondary.."\n"..timer("Skill",v.ability or "—")
		if basic.Text~=a then basic.Text=a end
		if skill.Text~=b then skill.Text=b end
	end)
	group.Visible=false
	return function(data)
		profile=data
		group.Visible=data~=nil
		if not data then return end
		local v=data.stats
		progress.Text=("LV %d    %d / %d XP"):format(data.level,data.xp,data.xpNeeded)
		line.Text=if v.ability then ("%d DMG   %.2fs   %d range   %d%% crit"):format(v.damage,v.cooldown,v.range,math.round(v.crit*100)) else "Equip a weapon to attack"
	end,layout
end
