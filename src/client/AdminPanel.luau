--!nonstrict
-- The server decides access and acknowledges accepted changes with a fresh snapshot.
return function(gui, ui, remote, config)
	local panel, label, button, fill, node = ui.panel, ui.label, ui.button, ui.fill, ui.node
	local mint, gold, pale, dim = ui.mint, ui.gold, ui.pale, ui.dim
	local navy, surface = ui.navy, ui.surface
	local launcher = panel("OwnerControls",150,42)
	local toggle = button(launcher,"Admin",0,0,150,42,surface,mint)
	local drawer = panel("ServerTuning",480,444)
	drawer.AnchorPoint, drawer.Position = Vector2.new(0.5,0.5), UDim2.fromScale(0.5,0.5)
	drawer.Visible = false
	local personal=true
	local mine=button(drawer,"My character",18,16,190,44,mint,navy)
	local server=button(drawer,"Server",216,16,178,44,surface,pale)
	local close = button(drawer,"×",418,18,42,42,surface,pale)
	local description=label(drawer,"",18,70,444,24,15,dim)
	local status = label(drawer,"",22,326,440,42,14,gold,true)
	status.TextWrapped, status.TextTruncate = true, Enum.TextTruncate.None
	local fields = {}
	local waiting, serial, sent = false, 0, -1
	local function field(key, title, hint, y, low, high, step)
		local row = fill(node(drawer,"Frame",key,18,y,444,66),surface)
		label(row,title,13,7,210,26,17,pale)
		label(row,hint,13,34,218,22,13,dim)
		local minus = button(row,"−",232,12,43,42,navy,mint)
		local box = fill(node(row,"TextBox","Value",282,12,100,42),navy,ui.line)
		box.TextColor3, box.Font, box.TextSize = pale,Enum.Font.GothamBold,18
		box.ClearTextOnFocus = true
		local plus = button(row,"+",389,12,43,42,navy,mint)
		fields[key] = {row=row,personal=key=="walkSpeed" or key=="damageScale",input=box,low=low,high=high,title=title}
		local function adjust(delta)
			if waiting then return end
			local n = tonumber(box.Text) or config[key]
			box.Text = tostring(math.clamp(n+delta,low,high))
			status.Text = "Select Apply to confirm."
		end
		minus.Activated:Connect(function() adjust(-step) end)
		plus.Activated:Connect(function() adjust(step) end)
	end
	field("cooldown","Roll cooldown","0.25–60 sec · lower is faster",104,0.25,60,0.25)
	field("capacity","Inventory slots","1–200 · keeps existing gear",178,1,200,5)
	field("baseLuck","Base luck","1–10× · updates roll odds",252,1,10,0.5)
	field("walkSpeed","Movement speed","8–80 studs/sec · default 16",104,8,80,4)
	field("damageScale","Damage multiplier","1–100× · basic and skill",178,1,100,1)
	local tip=label(drawer,"Your boosts last until you leave this server.\nLoad defaults and Apply to turn them off.",22,253,436,64,15,dim,true)
	tip.TextWrapped=true
	local reset = button(drawer,"Load defaults",18,375,184,50,surface,pale)
	local apply = button(drawer,"Apply",212,375,250,50,gold,navy)
	local function loadValues(values)
		for key, spec in fields do spec.input.Text=tostring(values[key]) end
	end
	local function selectTab(mineOnly)
		if waiting then return end
		personal=mineOnly
		for _,spec in fields do spec.row.Visible=spec.personal==personal end
		tip.Visible=personal
		mine.BackgroundColor3,mine.TextColor3=if personal then mint else surface,if personal then navy else pale
		server.BackgroundColor3,server.TextColor3=if personal then surface else mint,if personal then pale else navy
		description.Text=if personal then "Only you   /   Works in the lobby and during runs" else "Everyone here   /   Resets on server shutdown"
		loadValues(config)
		status.Text=""
	end
	mine.Activated:Connect(function() selectTab(true) end)
	server.Activated:Connect(function() selectTab(false) end)
	local function layout()
		local size = gui.AbsoluteSize
		local scale = math.min(1,(size.X-24)/462,size.Y/390)
		launcher.UIScale.Scale = scale
		launcher.Position = UDim2.fromOffset(14,20+104*scale)
		drawer.UIScale.Scale = math.min(1,(size.X-16)/480,(size.Y-16)/444)
		launcher.Visible = not drawer.Visible and not ui.bag.Visible and not gui.ForestBrief.Visible
		if drawer.Visible then
			ui.profile.Visible, ui.bar.Visible = false, false
		end
	end
	local function show(enabled)
		drawer.Visible = enabled
		if enabled then
			selectTab(true)
			status.Text = "Type values or use the + and − buttons."
		end
		ui.resize()
		layout()
	end
	toggle.Activated:Connect(function() show(true) end)
	close.Activated:Connect(function() show(false) end)
	ui.bag:GetPropertyChangedSignal("Visible"):Connect(layout)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	reset.Activated:Connect(function()
		if waiting then return end
		loadValues({cooldown=3,capacity=30,baseLuck=1,walkSpeed=16,damageScale=1})
		status.Text = "Defaults loaded. Select Apply to confirm."
	end)
	local function finish(text)
		waiting = false
		apply.Text, status.Text = "Apply",text
	end
	apply.Activated:Connect(function()
		if waiting or os.clock()-sent<0.45 then return end
		local values = {}
		for key, spec in fields do
			if spec.personal~=personal then continue end
			local n = tonumber(spec.input.Text)
			if not n or not (n>=spec.low and n<=spec.high) or (key=="capacity" and n%1~=0) then
				status.Text = "Check "..spec.title.." and its allowed range."
				return
			end
			values[key] = n
		end
		waiting, sent, serial = true, os.clock(), serial+1
		local ticket = serial
		apply.Text, status.Text = "Applying…","Waiting for the server."
		if personal then
			remote:FireServer("Personal",values.walkSpeed,values.damageScale)
		else
			remote:FireServer(values.cooldown,values.capacity,values.baseLuck)
		end
		task.delay(5,function()
			if waiting and ticket==serial then finish("No confirmation. Check values and retry.") end
		end)
	end)
	remote.OnClientEvent:Connect(function() finish("Server rejected the settings.") end)
	layout()
	return function(values)
		config = values
		loadValues(values)
		finish(if personal then "Applied to your character." else "Applied to this server.")
	end
end
