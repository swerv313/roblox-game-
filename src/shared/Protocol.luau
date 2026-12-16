--!strict
-- Public, read-only startup contract. No player state or authority lives here.
export type Config = { version: number, timeoutSeconds: number }

local function validate(config: Config)
	assert(config.version >= 1 and config.version < math.huge and config.version % 1 == 0,
		"protocol version must be a positive integer")
	assert(config.timeoutSeconds > 0 and config.timeoutSeconds <= 60,
		"startup timeout must be in (0, 60]")
end

local config: Config = { version = 1, timeoutSeconds = 15 }
validate(config)

local function matches(value: unknown): boolean
	return value == config.version
end

return table.freeze({
	config = table.freeze(config),
	channel = "DungeonReady",
	validate = validate,
	matches = matches,
})
