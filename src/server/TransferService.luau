-- Server transfer protocol. No listeners, external services or client-supplied destinations.
-- atomic(key, transform) must serialize writes and return the committed value or nil.
return function(profiles, atomic, now, environment)
	assert(environment=="Development")
	local function write(key,fn)
		local ok,value=pcall(atomic,key,fn)
		if ok then return value end
		return nil
	end
	local function prepare(user,run,generation,destination,reservation,onward)
		assert(user>0 and run~="" and generation~="" and reservation~="")
		assert(destination=="Forest" or destination=="Lobby")
		local expires=now()+90
		local proof,issue=profiles.checkpoint(user,generation,destination,expires,run)
		if not proof then return nil,issue end
		local ok,t=pcall(atomic,generation,function(old)
			if old or now()>=expires then return nil end
			return {onward=destination=="Lobby" and onward==true,proof=proof,environment=environment,user=user,run=run,reservation=reservation,expires=expires}
		end)
		if ok and t then return t end
		-- Caller retries cancellation on unknown ticket writes before restoring input.
		return nil,"registry"
	end
	local function cancel(user,generation)
		-- May invalidate a pending arrival only while holding its frozen source lease.
		if not profiles.departing(user,generation) then return false end
		local t=write(generation,function(old)
			if old and old.user~=user then return nil end
			return {cancelled=true,user=user}
		end)
		return t and t.cancelled and profiles.cancel(user,generation)
	end
	local function arrive(user,run,generation,destination,reservation,job)
		if type(job)~="string" or job=="" then return nil,"invalid" end
		local t=write(generation,function(old)
			if not old or old.cancelled or old.user~=user or old.environment~=environment or old.run~=run
				or old.reservation~=reservation or old.proof.destination~=destination or old.expires<=now()
				or (old.job and old.job~=job) then return nil end
			local value=table.clone(old)
			value.job=job
			return value
		end)
		if not t then return nil,"denied" end
		-- Same job can retry while the source is releasing its lease.
		return profiles.open(user,t.proof)
	end
	return {prepare=prepare,cancel=cancel,arrive=arrive}
end
