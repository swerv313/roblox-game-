--!nonstrict
-- Only this service owns writable profiles. No gameplay callback may yield.
local function copy(value, depth)
	if type(value)~="table" then
		if type(value)=="number" then assert(math.abs(value)<math.huge)
		elseif type(value)=="string" then assert(utf8.len(value) and #value<65536)
		else assert(type(value)=="boolean") end
		return value
	end
	local level = depth or 0
	assert(level<24 and not getmetatable(value))
	local out = {}
	local length, count, dictionary = #value, 0, false
	for key, child in value do
		if type(key)=="number" then
			assert(key%1==0 and key>=1 and key<=length)
			count+=1
		else
			assert(type(key)=="string" and utf8.len(key))
			dictionary=true
		end
		out[key]=copy(child,level+1)
	end
	assert(count==length and (count==0 or not dictionary),"Invalid array")
	return out
end

local function memory()
	local records = {}
	return {
		mode="Memory",
		read=function(id) return records[id] end,
		write=function(id, profile) records[id]=profile end,
	}
end

local function new(adapter,validate,fresh,migrate)
	local persistent = adapter.acquire~=nil
	local sessions = {}
	local listener = function() end
	local report = adapter.report or print
	local function notify(s, status)
		if s.status==status then return end
		s.status=status
		local ok, err = pcall(listener,s.id,status)
		if not ok then report("Profile indicator error",err) end
	end
	local function invalidate(s)
		s.lost=true
		notify(s,"Data unavailable")
	end
	local function accessible(s)
		if not s or not s.profile or s.lost or s.frozen or s.closing then return false end
		if persistent and adapter.now()>=s.lock.expires-15 then
			if adapter.now()>=s.lock.expires then invalidate(s) else notify(s,"Save delayed") end
			return false
		end
		return true
	end
	local function prepare(id, raw)
		local p
		if raw==nil then
			p=fresh(id)
		else
			p=copy(raw)
			if migrate then migrate(p) end
		end
		validate(p,id)
		if adapter.checkSize then adapter.checkSize(p) end
		return copy(p)
	end

	local flush
	local function open(id,expected)
		if expected and not persistent then return nil,"No persistent store" end
		if sessions[id] then return nil,"Session already open" end
		local s = {id=id,turn=0,opening=true}
		sessions[id]=s
		notify(s,"Loading profile")
		local ok, profile, lock = pcall(function()
			if persistent then
				return adapter.acquire(id,function(raw)
					local p=prepare(id,raw)
					if expected or (type(p.transfer)=="table" and p.transfer.kind=="pilot1") then p.transfer=nil end
					if expected then
						p.pilotRun=if expected.destination=="Forest" then {id=expected.run,generation=expected.generation,settled=false} else nil
					else
						p.pilotRun=nil -- normal lobby rejoin abandons a disconnected pilot
					end
					return p
				end,expected)
			end
			local p=prepare(id,adapter.read(id))
			adapter.write(id,copy(p))
			return p
		end)
		s.opening=false
		if not ok or not profile then
			invalidate(s)
			sessions[id]=nil
			return nil,if ok then lock else "invalid"
		end
		s.profile,s.lock=profile,lock
		if persistent then s.next=adapter.now()+adapter.interval end
		if s.closing then
			flush(id,true)
			return nil,"Player left"
		end
		notify(s,if persistent then "Data loaded" else "Memory only")
		return copy(profile)
	end

	local function update(id,transform)
		local s=sessions[id]
		if not accessible(s) then return nil,"Profile unavailable" end
		if s.busy then return nil,"Request already in progress" end
		s.busy=true
		local ok, result, reason = pcall(function()
			local draft=copy(s.profile)
			local thread=coroutine.create(transform)
			local ran,rejection=coroutine.resume(thread,draft)
			if coroutine.status(thread)~="dead" then
				coroutine.close(thread)
				error("Yielding profile update")
			end
			assert(ran)
			if rejection then return nil,rejection end
			validate(draft,id)
			local committed=copy(draft)
			if adapter.checkSize then adapter.checkSize(committed) end
			if not persistent then adapter.write(id,copy(committed)) end
			s.profile=committed
			s.turn+=1
			if persistent then
				s.dirty=true
				if not s.saving and s.status~="Save delayed" then notify(s,"Pending save") end
			end
			return copy(committed)
		end)
		s.busy=false
		if not ok then return nil,"Profile operation failed" end
		return result,reason
	end

	-- A yielding write never holds the mutation guard. Newer edits remain dirty.
	flush=function(id,release)
		local s=sessions[id]
		if not s then return true end
		if release then s.closing=true end
		if s.opening or s.saving or s.busy then return false end
		if not persistent then
			if release then sessions[id]=nil end
			return true
		end
		if s.lost or adapter.now()>=s.lock.expires then
			invalidate(s)
			if s.closing then sessions[id]=nil end
			return false
		end
		local final=s.closing==true
		local turn=s.turn
		s.saving=true
		if s.dirty or final or s.status=="Save delayed" then notify(s,"Saving") end
		local ok, success, issue=pcall(adapter.commit,id,s.lock,copy(s.profile),final)
		s.saving=false
		if ok and success then
			if final then sessions[id]=nil; return true end
			s.dirty=turn~=s.turn
			s.next=adapter.now()+adapter.interval
			if not s.lost then notify(s,if s.dirty then "Pending save" else "Saved") end
		elseif issue=="lost" or issue=="invalid" or adapter.now()>=s.lock.expires then
			invalidate(s)
			if s.closing then sessions[id]=nil end
			return false
		else
			s.next=adapter.now()+8
			if not s.lost then notify(s,"Save delayed") end
			report("[Dungeon RNG] Profile write delayed",id)
			return false
		end
		if s.closing then return flush(id,true) end
		return true
	end

	local function tick(dispatch)
		if not persistent then return end
		local now=adapter.now()
		for id,s in sessions do
			if s.opening or s.saving then continue end
			if s.closing and (s.lost or now>=s.lock.expires) then
				sessions[id]=nil
				report("Unconfirmed profile release",id)
			elseif not s.lost and now>=s.next and (s.dirty or s.closing or s.status=="Save delayed" or now>=s.lock.expires-adapter.interval-30) then
				s.next=now+adapter.interval
				dispatch(flush,id,s.closing==true)
			elseif not s.closing then
				accessible(s)
			end
		end
	end
	-- Stage 3 only. Hold the lease until departure. Never thaw on an ambiguous save.
	local function checkpoint(id,generation,destination,expires,run)
		local s=sessions[id]
		if not persistent or not accessible(s) or s.busy or s.saving then return nil,"busy" end
		if type(run)~="string" or #run==0 or #run>55 or type(generation)~="string" or generation=="" or type(destination)~="string" or destination==""
			or not (expires>adapter.now() and expires<=adapter.now()+120) then return nil,"invalid" end
		s.frozen=generation
		s.profile.transfer={kind="pilot1",run=run,generation=generation,destination=destination,expires=expires}
		s.turn+=1
		s.dirty=true
		if not flush(id,false) or sessions[id]~=s or s.closing or s.lost or s.dirty or adapter.now()>=expires then
			return nil,"unconfirmed"
		end
		return {run=run,generation=generation,destination=destination,revision=s.lock.revision}
	end
	local function cancel(id,generation)
		local s=sessions[id]
		if not s or not generation or s.frozen~=generation or s.closing or s.saving or s.lost then return false end
		s.profile.transfer=nil
		s.turn+=1
		s.dirty=true
		if not flush(id,false) or sessions[id]~=s or s.closing or s.lost or s.dirty then return false end
		s.frozen=nil
		return accessible(s)
	end
	local function close(id) return flush(id,true) end
	return {
		checkpoint=checkpoint,cancel=cancel,
		departing=function(id,generation)
			local s=sessions[id]
			return s and generation and s.frozen==generation and not s.closing and not s.lost and adapter.now()<s.lock.expires
		end,
		open=open, update=update, close=close, tick=tick,
		ready=function(id) return accessible(sessions[id]) end,
		onStatus=function(fn) listener=fn end,
		status=function(id) return if sessions[id] then sessions[id].status else "Data unavailable" end,
		get=function(id)
			local s=sessions[id]
			if accessible(s) then return copy(s.profile) end
			return nil
		end,
		shutdown=function(dispatch)
			for id in sessions do dispatch(close,id) end
		end,
		pending=function() return next(sessions)~=nil end,
	}
end
return table.freeze({memory=memory,new=new})
