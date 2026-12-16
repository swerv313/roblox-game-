--!strict
local storage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local http = game:GetService("HttpService")
local protocol = require(storage.DungeonShared.Protocol)
local server = script.Parent
local catalog = require(server.Catalog)
local data = require(server.PlayerDataService)
local currency = require(server.CurrencyService)
local random = Random.new()
local engine = require(server.Equipment)(catalog, data, currency, data.memory(),
	function() return http:GenerateGUID(false) end, function() return random:NextNumber() end)
local profiles = engine.profiles
local channel = protocol.channel
assert(not storage:FindFirstChild(channel) and not storage:FindFirstChild("DungeonSession") and not storage:FindFirstChild("DungeonTuning"), "Duplicate startup")
require(server.Lobby)()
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
local show = require(server.Appearance)
local function render(player: Player)
	local p = profiles.get(player.UserId)
	if not p or not player.Character then return end
	local item = nil
	for _, entry in p.items do
		if entry.uid==p.equipped then item=catalog.active.byId[entry.id] end
	end
	show(player.Character, item)
end

local function join(player: Player)
	local id = player.UserId
	if owners[id] or player.Parent~=players then return end
	owners[id] = player
	local p, err = profiles.open(id)
	if not p then
		warn("[Dungeon RNG] Load refused", err)
		return
	end
	appearances[player] = player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart", 10)
		if player.Character==character and owners[id]==player then render(player) end
	end)
	render(player)
end
local function leave(player: Player)
	if owners[player.UserId]~=player then return end
	if appearances[player] then appearances[player]:Disconnect() end
	appearances[player], last[player], owners[player.UserId] = nil, nil, nil
	profiles.close(player.UserId)
end
players.PlayerAdded:Connect(join)
players.PlayerRemoving:Connect(leave)
for _, player in players:GetPlayers() do join(player) end
game:BindToClose(function()
	for _, player in players:GetPlayers() do leave(player) end
end)

remote.OnServerEvent:Connect(function(player: Player, action: any, uid: any, slot: any, ...: any)
	local id = player.UserId
	if owners[id]~=player then return end
	local now = workspace:GetServerTimeNow()
	if last[player] and now-last[player]<0.12 then return end
	last[player] = now
	if type(action)~="string" or #action>12 or select("#",...)>0 then return end
	local profile = engine.snapshot(id)
	if not profile then
		remote:FireClient(player, "Unavailable", "Profile unavailable. Leave and rejoin.")
		return
	end
	if action=="Sync" then
		remote:FireClient(player, action, profile, engine.rows(), engine.settings, isOwner(player))
		return
	end
	local updated, reason = engine.request(id, action, uid, slot, now)
	if not updated then
		remote:FireClient(player, "Error", reason)
		return
	end
	remote:FireClient(player, action, engine.snapshot(id))
	if action~="Roll" then render(player) end
end)
tuning.OnServerEvent:Connect(function(player: Player, seconds: any, capacity: any, luck: any, ...: any)
	if not isOwner(player) or owners[player.UserId]~=player then return end
	local now = workspace:GetServerTimeNow()
	if now-lastTune<0.35 then return end
	lastTune = now
	if select("#",...)~=0 or not engine.tune(seconds,capacity,luck) then
		tuning:FireClient(player,"Rejected")
		return
	end
	for _, recipient in owners do
		local snapshot = engine.snapshot(recipient.UserId)
		if snapshot then
			remote:FireClient(recipient,"Tuned",snapshot,engine.rows(),engine.settings)
		end
	end
end)
tuning.Parent = storage
remote.Parent = storage
local ready = Instance.new("IntValue")
ready.Name = channel
ready.Value = protocol.config.version
ready.Parent = storage
print("[Dungeon RNG][Server] Ready | protocol " .. ready.Value .. " | MEMORY ONLY")
