--!strict
local storage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local http = game:GetService("HttpService")
local protocol = require(storage.DungeonShared.Protocol)
local server = script.Parent
local catalog = require(server.Catalog)
local data = require(server.PlayerDataService)
local currency = require(server.CurrencyService)
local config = require(server.StorageConfig)
local role = if typeof(server)=="Instance" then server:FindFirstChild("BuildRole") else nil
local route=nil
if config.mode=="Development" and not game:GetService("RunService"):IsStudio() then
	local cfg=require(server.PilotConfig)
	assert(game.GameId==cfg.universe and config.developmentUniverse==cfg.universe)
	assert((not role and game.PlaceId==cfg.lobby) or
		(role and role.Value=="Forest" and game.PlaceId==cfg.forest and cfg.forest~=cfg.lobby))
	if cfg.forest>0 and cfg.forest~=cfg.lobby then route=cfg end
	assert(not role or route,"Forest pilot disabled")
elseif role then
	assert(role:IsA("StringValue") and (role.Value=="Lobby" or role.Value=="Forest"))
	assert(game:GetService("RunService"):IsStudio(),"Studio preview only")
	if config.mode=="Development" and role.Value=="Forest" then
		local cfg=require(server.PilotConfig)
		assert(game.PlaceId==0 or (game.GameId==cfg.universe and game.PlaceId==cfg.forest))
		config=table.clone(config)
		config.mode="Memory"
		storage:SetAttribute("ForestPreview",true)
	else
		assert(game.PlaceId==0 and config.mode=="Memory","Offline preview only")
	end
end
local okStore, adapter = pcall(require(server.RobloxStore),config,data)
if not okStore then
	warn("[Dungeon RNG] Storage disabled by configuration", adapter)
	adapter={read=function() error("Storage unavailable") end}
end
local random = Random.new()
local engine = require(server.Equipment)(catalog, data, currency, adapter,
	function() return http:GenerateGUID(false) end, function() return random:NextNumber() end)
local profiles = engine.profiles
local pilot=if route and adapter.acquire then require(server.PilotRuntime)(profiles,route) else nil
if route and role then assert(pilot,"Forest requires durable storage") end
engine.pilot=pilot
-- Session only. Never attach playtest overrides to profile data.
local boosts = {}
engine.testBoosts = boosts
local channel = protocol.channel
assert(not storage:FindFirstChild(channel) and not storage:FindFirstChild("DungeonSession") and not storage:FindFirstChild("DungeonTuning"), "Duplicate startup")
if not role or (role:IsA("StringValue") and role.Value=="Lobby") then require(server.Lobby)() end
local remote = Instance.new("RemoteEvent")
remote.Name = "DungeonSession"

-- Roblox supplies both creator identity and sender. A group-owned place fails closed.
local function isOwner(player: Player): boolean
	if game.PlaceId==0 and game:GetService("RunService"):IsStudio() then
		return player.UserId==124119576 -- verified RNG DUNGEON owner in a local test file
	end
	return game.CreatorType==Enum.CreatorType.User and game.CreatorId>0 and player.UserId==game.CreatorId
end
local tuning = Instance.new("RemoteEvent")
tuning.Name = "DungeonTuning"
local lastTune = -math.huge
local owners: {[number]: Player} = {}
local last: {[Player]: number} = {}
local appearances: {[Player]: RBXScriptConnection} = {}
local subscribed: {[Player]: boolean} = {}
local stopping = false
local function status(player: Player, value: string)
	remote:FireClient(player,"Status",value,config.mode)
end
profiles.onStatus(function(id: number, value: string)
	local player=owners[id]
	if player and subscribed[player] then status(player,value) end
end)
local stats=require(server.StatService)
local combatConfig=require(server.CombatConfig)
local function sync(player: Player, action: string)
	local p=engine.snapshot(player.UserId)
	if not p then
		status(player, profiles.status(player.UserId))
		return
	end
	-- Explicit projection. Future private fields never hitch a ride on a HUD snapshot.
	local public={ruinsGear=catalog.exclusive,clearedArena=p.clearedArena,exclusive=catalog.active.byId.thorn,gold=p.gold,essence=p.essence,rolls=p.rolls,items={},equipped=p.equipped,nextRoll=p.nextRoll,
		luck=engine.luck(p),level=p.level,xp=p.xp,xpNeeded=40+20*p.level,
		stats=stats.calculate(combatConfig,p.level,stats.equipped(p),boosts[player])}
	for _,item in p.items do
		table.insert(public.items,{id=item.id,uid=item.uid,power=item.power,speed=item.speed,rarity=item.rarity,clearCopies=item.clearCopies})
	end
	if action=="Sync" or action=="Tuned" then
		local settings=table.clone(engine.settings)
		if isOwner(player) then
			local boost=boosts[player]
			settings.walkSpeed=if boost then boost.walkSpeed else 16
			settings.damageScale=if boost then boost.damageScale else 1
		end
		remote:FireClient(player,action,public,engine.rows(p),settings,isOwner(player))
	else
		remote:FireClient(player,action,public)
	end
end
local combat=require(server.CombatService)(engine,catalog,function(player: Player)
	return not stopping and (not pilot or not pilot.busy(player)) and owners[player.UserId]==player and subscribed[player]==true
end,sync)
local show = require(server.Appearance)
local function render(player: Player)
	local p = profiles.get(player.UserId)
	if not p or not player.Character then return end
	local item = nil
	for _, entry in p.items do
		if entry.uid==p.equipped then
			item=table.clone(catalog.active.byId[entry.id])
			item.style=combatConfig.weapons[entry.id].style
			item.power, item.speed = math.min(entry.power,60), math.clamp(entry.speed,0.5,4)
			for _, row in catalog.active.rows do if row.rarity==entry.rarity then item.color=row.color; break end end
		end
	end
	combat.refresh(player,p)
	show(player.Character, item)
end

local function join(player: Player)
	local id = player.UserId
	if stopping or owners[id] or player.Parent~=players then return end
	owners[id] = player
	local p,err
	if pilot then
		p,err=pilot.open(player)
	else
		p,err=profiles.open(id)
	end
	if owners[id]~=player or stopping then return end
	if not p then
		warn("[Dungeon RNG] Load refused", err)
		if pilot then player:Kick("Unable to verify entry. Rejoin RNG DUNGEON from the lobby.") end
		if subscribed[player] then status(player,"Data unavailable") end
		return
	end
	if pilot and pilot.eligible(player) then
		player:SetAttribute("ForestPilot",if pilot.forest then "Forest" else "Lobby")
	end
	appearances[player] = player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart", 10)
		local humanoid=character:WaitForChild("Humanoid",10)
		if humanoid and humanoid:IsA("Humanoid") then
			character:WaitForChild(if humanoid.RigType==Enum.HumanoidRigType.R15 then "RightHand" else "Right Arm",5)
		end
		if player.Character==character and owners[id]==player then render(player) end
	end)
	render(player)
	if subscribed[player] then sync(player,"Sync") end
end
local function leave(player: Player)
	if owners[player.UserId]~=player then return end
	if appearances[player] then appearances[player]:Disconnect() end
	appearances[player], last[player], owners[player.UserId] = nil, nil, nil
	boosts[player]=nil
	if pilot then pilot.forget(player) end
	combat.forget(player)
	subscribed[player]=nil
	profiles.close(player.UserId)
end
players.PlayerAdded:Connect(join)
players.PlayerRemoving:Connect(leave)
for _, player in players:GetPlayers() do task.spawn(join,player) end
if adapter.acquire then
	task.spawn(function()
		while not stopping do
			task.wait(1)
			if not stopping then profiles.tick(task.spawn) end
		end
	end)
end
game:BindToClose(function()
	stopping=true
	combat.stop()
	local deadline=os.clock()+26
	profiles.shutdown(task.spawn)
	while profiles.pending() and os.clock()<deadline do
		task.wait(0.25)
		profiles.tick(task.spawn)
	end
	if profiles.pending() then warn("[Dungeon RNG] Shutdown with unconfirmed saves") end
end)

remote.OnServerEvent:Connect(function(player: Player, action: any, uid: any, slot: any, ...: any)
	local id = player.UserId
	if stopping or owners[id]~=player then return end
	local now = workspace:GetServerTimeNow()
	if last[player] and now-last[player]<0.12 then return end
	last[player] = now
	if type(action)~="string" or #action>12 or select("#",...)>0 then return end
	if action=="Sync" then
		subscribed[player]=true
		status(player,profiles.status(id))
		if profiles.get(id) then sync(player,action)
		elseif profiles.status(id)=="Save delayed" then remote:FireClient(player,"Error","Save delayed · retry shortly") end
		return
	end
	if not subscribed[player] then return end
	local updated, reason = engine.request(id, action, uid, slot, now)
	if not updated then
		remote:FireClient(player, "Error", reason)
		return
	end
	sync(player,action)
	if action~="Roll" then render(player) end
end)
tuning.OnServerEvent:Connect(function(player: Player, seconds: any, capacity: any, luck: any, ...: any)
	if stopping or not isOwner(player) or owners[player.UserId]~=player or not profiles.get(player.UserId) then return end
	local now = workspace:GetServerTimeNow()
	if now-lastTune<0.35 then return end
	lastTune = now
	if seconds=="Personal" then
		if select("#",...)~=0 or not stats.finite(capacity) or capacity<8 or capacity>80
			or not stats.finite(luck) or luck<1 or luck>100 then
			tuning:FireClient(player,"Rejected")
			return
		end
		boosts[player]={walkSpeed=capacity,damageScale=luck}
		if player.Character then combat.refresh(player,profiles.get(player.UserId)) end
		sync(player,"Tuned")
		return
	end
	if select("#",...)~=0 or not engine.tune(seconds,capacity,luck) then
		tuning:FireClient(player,"Rejected")
		return
	end
	for _, recipient in owners do
		if subscribed[recipient] and profiles.get(recipient.UserId) then sync(recipient,"Tuned") end
	end
end)
tuning.Parent = storage
remote.Parent = storage
local ready = Instance.new("IntValue")
ready.Name = channel
ready.Value = protocol.config.version
ready.Parent = storage
print("[Dungeon RNG][Server] Ready | protocol " .. ready.Value .. " | " .. config.mode)
