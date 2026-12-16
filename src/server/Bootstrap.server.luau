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
assert(not storage:FindFirstChild(channel) and not storage:FindFirstChild("DungeonSession"), "Duplicate startup")
require(server.Lobby)()
local remote = Instance.new("RemoteEvent")
remote.Name = "DungeonSession"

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
	local profile = profiles.get(id)
	if not profile then
		remote:FireClient(player, "Unavailable", "Profile unavailable. Leave and rejoin.")
		return
	end
	if action=="Sync" then
		remote:FireClient(player, action, profile, catalog.active.rows, engine.settings)
		return
	end
	local updated, reason = engine.request(id, action, uid, slot, now)
	if not updated then
		remote:FireClient(player, "Error", reason)
		return
	end
	remote:FireClient(player, action, updated)
	if action~="Roll" then render(player) end
end)
remote.Parent = storage
local ready = Instance.new("IntValue")
ready.Name = channel
ready.Value = protocol.config.version
ready.Parent = storage
print("[Dungeon RNG][Server] Ready | protocol " .. ready.Value .. " | MEMORY ONLY")
