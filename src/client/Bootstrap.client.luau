--!strict
local storage = game:GetService("ReplicatedStorage")
local protocol = require(storage.DungeonShared.Protocol)
local ready = storage:WaitForChild(protocol.channel, protocol.config.timeoutSeconds)
assert(ready and ready:IsA("IntValue"), "[Dungeon RNG][Client] Missing or invalid startup channel")
assert(protocol.matches(ready.Value), "[Dungeon RNG][Client] Protocol mismatch, check source sync")

print("[Dungeon RNG][Client] Ready | protocol " .. ready.Value)
