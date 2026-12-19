--!nonstrict
-- One persistent HUD per player. No client-side rewards or optimistic changes.
return function(remote)
	local player = game:GetService("Players").LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn = "DungeonHUD", false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	local function color(hex) return Color3.fromHex(hex) end
	local navy, surface, line = color("101928"), color("1E2E44"), color("40546A")
	local pale, dim, gold, mint = color("F4F5F0"), color("B1C5DB"), color("FFD586"), color("84EDDC")
	local function node(parent, class, name, x,y,w,h)
		local n = Instance.new(class)
		n.Name, n.Position, n.Size = name, UDim2.fromOffset(x,y), UDim2.fromOffset(w,h)
		n.BackgroundTransparency, n.BorderSizePixel = 1, 0
		n.Parent = parent
		return n
	end
	local function fill(n, bg, stroke)
		n.BackgroundColor3, n.BackgroundTransparency = bg, 0
		Instance.new("UICorner",n).CornerRadius = UDim.new(0,10)
		if stroke then
			local border = Instance.new("UIStroke",n)
			border.Color, border.ApplyStrokeMode = stroke, Enum.ApplyStrokeMode.Border
		end
		return n
	end
	local function panel(name,w,h)
		local n = fill(node(gui,"Frame",name,0,0,w,h),navy,line)
		Instance.new("UIScale",n)
		return n
	end
	local function label(p,s,x,y,w,h,size,ink,center)
		local l = node(p,"TextLabel","Label",x,y,w,h)
		l.Text, l.TextSize, l.TextColor3, l.Font = s,size,ink,Enum.Font.GothamMedium
		l.TextXAlignment = if center then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
		l.TextTruncate = Enum.TextTruncate.AtEnd
		return l
	end
	local function button(p,s,x,y,w,h,bg,ink)
		local b = fill(node(p,"TextButton",s,x,y,w,h),bg)
		b.Text, b.Font, b.TextSize, b.TextColor3 = s,Enum.Font.GothamBold,16,ink
		return b
	end
	local top = panel("Profile",350,104)
	top.Position = UDim2.fromOffset(14,12)
	label(top,"DUNGEON  /  RNG",16,9,164,22,15,gold)
	local modeLabel = label(top,"CONNECTING",178,6,164,19,12,dim)
	modeLabel.Name = "StorageMode"
	local indicator = label(top,"Loading profile",178,25,164,18,13,mint)
	indicator.Name = "SaveStatus"
	local blocked, loading = false,true
	local wallet = label(top,"Connecting…",16,42,322,24,18,pale)
	local stats = label(top,"",16,67,320,25,15,mint)

	local bar = panel("RollBar",462,144)
	bar.AnchorPoint, bar.Position = Vector2.new(0.5,1), UDim2.new(0.5,0,1,-15)
	local result = label(bar,"Loading profile…",12,8,438,28,19,gold,true)
	local equipped = label(bar,"",12,36,438,24,15,dim,true)
	local bag = button(bar,"Inventory",12,70,126,60,surface,pale)
	local roll = button(bar,"Loading",148,70,202,60,gold,navy)
	local odds = button(bar,"Odds",360,70,90,60,surface,mint)

	local window = panel("Collection",560,406)
	window.AnchorPoint, window.Position = Vector2.new(0.5,0.5), UDim2.fromScale(0.5,0.5)
	window.Visible = false
	local heading = label(window,"",18,8,465,44,21,gold)
	local close = button(window,"×",504,9,42,40,surface,pale)
	local list = node(window,"ScrollingFrame","Items",14,60,274,330)
	list.ScrollBarThickness, list.ScrollBarImageColor3 = 4, dim
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	local details = fill(node(window,"Frame","Details",301,60,244,330),surface)
	local tier = label(details,"",16,14,213,22,15,mint)
	local title = label(details,"",16,39,219,36,22,pale)
	local numbers = label(details,"",16,84,211,72,17,pale)
	numbers.TextWrapped, numbers.TextTruncate = true, Enum.TextTruncate.None
	local rate = label(details,"",16,159,218,71,15,dim)
	rate.TextWrapped, rate.TextTruncate = true, Enum.TextTruncate.None
	local note = label(details,"",12,228,220,40,13,gold,true)
	note.TextWrapped, note.TextTruncate = true, Enum.TextTruncate.None
	local equip = button(details,"Equip",14,269,216,47,mint,navy)

	local input = game:GetService("UserInputService")
	local fight, layoutCombat = require(script.Parent.CombatClient)(gui,top,bar)
	local forestLayout
	local function resize()
		local size = gui.AbsoluteSize
		if size.X<1 or size.Y<1 then return end
		local touch = input.TouchEnabled
		local portrait = touch and size.Y>size.X
		local compact = size.X>size.Y and size.Y<510
		local scale = math.min(1,(size.X-24)/462,size.Y/390)
		top.UIScale.Scale = scale
		-- Keep the lower corners free for the dynamic thumbstick and jump.
		local bottom = if portrait then math.clamp(size.Y*0.24,154,220) else 12
		if compact then scale=math.min(scale,(size.X-240)/462) end
		scale=math.max(0.45,scale)
		bar.UIScale.Scale = scale
		bar.Position = UDim2.new(0.5,0,1,-bottom)
		bar.Size = UDim2.fromOffset(462,if compact then 102 else 144)
		result.Size = UDim2.fromOffset(if compact then 221 else 438,26)
		result.TextSize = if compact then 15 else 19
		equipped.Position = if compact then UDim2.fromOffset(234,8) else UDim2.fromOffset(12,36)
		equipped.Size = UDim2.fromOffset(if compact then 216 else 438,24)
		for _,btn in {bag,roll,odds} do
			btn.Position=UDim2.fromOffset(btn.Position.X.Offset,if compact then 36 else 70)
		end
		layoutCombat(compact,size,scale,bottom)
		window.UIScale.Scale = math.min(1,(size.X-16)/560,(size.Y-16)/406)
		top.Visible = not window.Visible or size.Y>650
		local admin=gui:FindFirstChild("ServerTuning")
		bar.Visible = not window.Visible and not (admin and admin.Visible)
		if admin and admin.Visible then top.Visible=false end
		if forestLayout then forestLayout(size,compact,scale,bottom) end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	input:GetPropertyChangedSignal("TouchEnabled"):Connect(resize)
	forestLayout=require(script.Parent.ForestHud)(gui,top,bar,window,resize,panel,label,button)
	resize()

	local state, rows, config, selected, adminUpdate
	local lookup, mode = {}, "bag"
	local busy, lastSent, revision = false, -1, 0
	local function ownedRow(item)
		local row = table.clone(lookup[item.id])
		row.power, row.speed, row.rarity = item.power, item.speed, item.rarity
		for _, other in rows do
			if other.rarity==row.rarity then
				row.color, row.rarityChance = other.color,other.rarityChance
				break
			end
		end
		return row
	end
	local function inspect()
		local row = if mode=="bag" then ownedRow(selected) else selected
		tier.Text, tier.TextColor3, title.Text = string.upper(row.rarity),color(row.color),row.name
		numbers.Text = string.format("Power     %d\nSpeed     %.1f\nSlot         Weapon",row.power,row.speed)
		rate.Text = if row.chance==0 then "Forest Entrance\n2% per secret chest" else string.format("Item     %.6f%%\nRarity   %.6f%%\nPer free roll",row.chance*100,row.rarityChance*100)
		equip.Visible = mode=="bag"
		equip.Text = if selected.uid==state.equipped then "Unequip" else "Equip"
		note.Text = if mode=="bag" then "Equip to use in the courtyard" else "Active pool · rounded to 6 decimals"
	end
	local function rebuild()
		for _, child in list:GetChildren() do child:Destroy() end
		local inventory = mode=="bag"
		local entries = if inventory then state.items else rows
		heading.Text = if inventory then string.format("Inventory   %d / %d",#entries,config.capacity) else "Roll odds   /   100% total"
		list.CanvasSize = UDim2.fromOffset(0,#entries*64)
		for i, entry in entries do
			local row = if inventory then ownedRow(entry) else entry
			local b = button(list,"",0,(i-1)*64,264,58,surface,pale)
			b.Name = row.id
			label(b,row.name..(if entry.clearCopies then "  ×"..entry.clearCopies.." · Clear" else ""),12,4,240,26,16,pale)
			local suffix = if inventory then (if entry.uid==state.equipped then "   ·   Equipped" else "   ·   #"..i)
				else string.format("   ·   %.6f%%",row.chance*100)
			label(b,row.rarity..suffix,12,29,247,23,14,color(row.color))
			b.Activated:Connect(function()
				selected = entry
				inspect()
			end)
		end
		inspect()
	end
	local function open(which)
		if not state or busy then return end
		mode = which
		selected = if mode=="bag" then state.items[1] else rows[1]
		list.CanvasPosition = Vector2.zero
		window.Visible = true
		rebuild()
		resize()
	end
	bag.Activated:Connect(function() open("bag") end)
	odds.Activated:Connect(function() open("odds") end)
	close.Activated:Connect(function() window.Visible = false; resize() end)

	local function message(s, ink)
		result.Text, result.TextColor3 = s,ink
		if window.Visible then note.Text = s end
	end
	local function refreshRoll(ticket)
		if revision~=ticket or not gui.Parent then return end
		local waitTime = if state then state.nextRoll-workspace:GetServerTimeNow() else 0
		if blocked then roll.Text = "Unavailable"
		elseif loading then roll.Text = "Loading…"
		elseif busy then roll.Text = "Waiting…"
		elseif not state then roll.Text = "Retry"
		elseif #state.items>=config.capacity then roll.Text = "Bag full"
		elseif waitTime>0 then roll.Text = string.format("Ready in %.1fs",waitTime)
		else roll.Text = "ROLL   ·   FREE" end
		roll.BackgroundColor3 = if busy or waitTime>0 then dim else gold
		if waitTime>0 and not busy then
			task.delay(0.1,refreshRoll,ticket)
		end
	end
	local function send(action, uid, slot)
		if busy then return end
		if os.clock()-lastSent<0.18 then message("Please wait a moment", gold); return end
		lastSent, busy = os.clock(), true
		revision += 1
		local ticket = revision
		refreshRoll(ticket)
		remote:FireServer(action,uid,slot)
		task.delay(6,function()
			if busy and revision==ticket then
				busy = false
				loading=false
				message("No response · press Retry",gold)
				state = nil
				refreshRoll(ticket)
				window.Visible = false
				resize()
			end
		end)
	end
	equip.Activated:Connect(function()
		if not state or mode~="bag" then return end
		if selected.uid==state.equipped then send("Unequip",nil,"Weapon")
		else send("Equip",selected.uid,"Weapon") end
	end)
	roll.Activated:Connect(function()
		if blocked or loading then return end
		if not state then send("Sync"); return end
		if workspace:GetServerTimeNow()>=state.nextRoll then send("Roll") end
	end)
	remote.OnClientEvent:Connect(function(action, data, definitions, settings, owner)
		if action=="Status" then
			modeLabel.Text = ({Memory="TEST · MEMORY ONLY",Development="DEV · DATASTORE",Production="PRODUCTION"})[definitions] or "STORAGE BLOCKED"
			indicator.Text = if data=="Memory only" then "Not saved" else data
			indicator.TextColor3 = if data=="Saved" or data=="Data loaded" then mint else gold
			if data=="Loading profile" then
				loading, busy = true,false
			elseif data=="Data unavailable" then
				state,blocked,loading,busy = nil,true,false,false
				wallet.Text, stats.Text = "Profile locked","Leave and rejoin to retry"
				equipped.Text = ""
				fight(nil)
				message("Data unavailable · leave and rejoin",gold)
				window.Visible=false
				resize()
			end
			refreshRoll(revision)
			return
		end
		if action~="Tuned" and action~="Progress" then busy = false end
		if action=="Unavailable" or action=="Error" then
			loading=false
			message(data,gold)
			refreshRoll(revision)
			return
		end
		if action=="Sync" or action=="Tuned" then
			rows, config = definitions, settings
			lookup[data.exclusive.id]=data.exclusive
			for key,row in data.ruinsGear or {} do lookup[key]=row end
			for _, row in rows do lookup[row.id] = row end
			if owner and not adminUpdate then
				local tuning = game:GetService("ReplicatedStorage"):WaitForChild("DungeonTuning",5)
				if tuning then
					adminUpdate = require(script.Parent.AdminPanel)(gui,{
						panel=panel,label=label,button=button,fill=fill,node=node,
						mint=mint,gold=gold,pale=pale,dim=dim,navy=navy,surface=surface,line=line,
						profile=top,bar=bar,bag=window,resize=resize,
					},tuning,config)
				end
			end
			if action=="Tuned" then
				if adminUpdate then adminUpdate(config) end
				if mode=="odds" and selected then selected=lookup[selected.id] end
				message("Server settings updated",mint)
			else
				message(if data.rolls==0 then "Starter  ·  "..lookup[data.items[1].id].name else "Welcome back",mint)
			end
		end
		state = data
		fight(data)
		loading, blocked = false,false
		gui:SetAttribute("ClearedArena",state.clearedArena or 0)
		wallet.Text = string.format("%d Gold     /     %d Essence",state.gold,state.essence)
		stats.Text = string.format("Luck  %.2fx      Rolls  %d      Bag  %d/%d",state.luck or config.baseLuck,state.rolls,#state.items,config.capacity)
		equipped.Text = "Weapon   /   None"
		for _, entry in state.items do
			if entry.uid==state.equipped then equipped.Text = "Equipped   /   "..lookup[entry.id].name end
			if mode=="bag" and selected and selected.uid==entry.uid then selected=entry end
		end
		if action=="Roll" then
			local row = lookup[state.items[#state.items].id]
			message(row.rarity.."   /   "..row.name,color(row.color))
		end
		if window.Visible then rebuild() end
		refreshRoll(revision)
	end)
	send("Sync")
end
