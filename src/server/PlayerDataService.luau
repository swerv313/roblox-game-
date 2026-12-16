--!strict
-- Synchronous, private to one server. Transactions may not yield.
export type Entry = {uid: string, id: string}
export type Profile = {
	version: number, owner: number, gold: number, essence: number, rolls: number,
	items: {Entry}, equipped: string?, discovered: {[string]: boolean},
	settings: {compact: boolean}, nextRoll: number, lastRoll: number?,
}
local function copy(p: Profile): Profile
	local c = table.clone(p)
	c.items = {}
	for _, item in p.items do table.insert(c.items, table.clone(item)) end
	c.discovered = table.clone(p.discovered)
	c.settings = table.clone(p.settings)
	return c
end

local function memory()
	local records: {[number]: Profile} = {}
	return {
		read = function(id: number): Profile? return records[id] end,
		write = function(id: number, data: Profile) records[id] = data end,
	}
end

type Adapter = {read: (number) -> Profile?, write: (number, Profile) -> ()}
local function new(adapter: Adapter, validate: (Profile, number) -> (), fresh: (number) -> Profile)
	local sessions: {[number]: Profile} = {}
	local busy: {[number]: boolean} = {}
	local function transact(id: number, opening: boolean, transform: ((Profile) -> string?)?): (Profile?, string?)
		if busy[id] then return nil, "Request already in progress" end
		if opening and sessions[id] then return nil, "Session already open" end
		if not opening and not sessions[id] then return nil, "Profile unavailable" end
		busy[id] = true
		local ok, result, reason = pcall(function(): (Profile?, string?)
			local current: Profile? = sessions[id]
			if opening then
				current = adapter.read(id)
				if current == nil then current = fresh(id) end
			end
			assert(current)
			validate(current, id)
			local draft = copy(current)
			if transform then
				local rejection = transform(draft)
				if rejection then return nil, rejection end
			end
			validate(draft, id)
			adapter.write(id, copy(draft))
			sessions[id] = draft
			return copy(draft), nil
		end)
		busy[id] = nil
		if not ok then return nil, "Profile operation failed" end
		return result, reason
	end
	return {
		open = function(id: number) return transact(id, true, nil) end,
		update = function(id: number, fn: (Profile) -> string?) return transact(id, false, fn) end,
		get = function(id: number): Profile?
			local p = sessions[id]
			if p then return copy(p) end
			return nil
		end,
		close = function(id: number)
			assert(not busy[id], "Cannot close a busy profile")
			sessions[id] = nil -- every accepted transaction has already been saved
		end,
	}
end
return table.freeze({memory=memory, new=new})
