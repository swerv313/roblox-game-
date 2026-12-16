--!strict
local storage = game:GetService("ReplicatedStorage")
local protocol = require(storage.DungeonShared.Protocol)
local channel = protocol.channel

-- Publish only after all required modules have loaded and validated.
assert(not storage:FindFirstChild(channel), "[Dungeon RNG] Duplicate startup channel " .. channel)
local ready = Instance.new("IntValue")
ready.Name = channel
ready.Value = protocol.config.version
ready.Parent = storage

print("[Dungeon RNG][Server] Ready | protocol " .. ready.Value)
