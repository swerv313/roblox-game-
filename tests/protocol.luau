--!strict
local protocol = require("../src/shared/Protocol")
local count = 0
local function check(ok: boolean, label: string)
	assert(ok, label)
	count += 1
end

protocol.validate({ version = 1, timeoutSeconds = 60 })
check(protocol.matches(1), "accept v1")
check(not protocol.matches(2), "reject mismatched version")
check(not protocol.matches("1"), "reject numeric string")
check(not protocol.matches(nil), "reject missing version")
check(table.isfrozen(protocol) and table.isfrozen(protocol.config), "immutable public config")
for _, version in { -1, 0, 1.5, math.huge, 0/0 } do
	local ok = pcall(protocol.validate, { version = version, timeoutSeconds = 15 })
	check(not ok, "reject version " .. tostring(version))
end
for _, seconds in { -1, 0, 61, math.huge, 0/0 } do
	local ok = pcall(protocol.validate, { version = 1, timeoutSeconds = seconds })
	check(not ok, "reject timeout " .. tostring(seconds))
end
print("PASS protocol checks", count)
