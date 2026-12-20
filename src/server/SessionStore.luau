--!nonstrict
-- Store-neutral policy. The injected update operation must atomically compare and write.
local namespaces = {Development="DungeonRNG_Dev_Profiles", Production="DungeonRNG_Prod_Profiles"}
local function namespace(config, studio, universe)
	if config.mode=="Memory" then return nil end
	assert(universe>0, "Publish a separate private test experience before persistence testing")
	if config.mode=="Development" then
		assert(studio or universe==config.developmentUniverse, "Unapproved development universe")
		assert(universe~=config.productionUniverse, "Development cannot target the production universe")
	elseif config.mode=="Production" then
		assert(not studio and universe==config.productionUniverse, "Production blocked in Studio or wrong universe")
		assert(universe~=config.developmentUniverse, "Production and test universes must differ")
	else
		error("Unknown storage mode")
	end
	return namespaces[config.mode]
end

local function validRecord(r)
	return type(r)=="table" and r.format==1 and type(r.profile)=="table"
		and type(r.revision)=="number" and r.revision>=1 and r.revision%1==0 and r.revision<2^52
		and type(r.operation)=="string" and #r.operation>0
		and type(r.expires)=="number" and r.expires>=0 and r.expires<math.huge
		and ((r.token==nil and r.expires==0) or (type(r.token)=="string" and #r.token>0 and r.expires>0))
end

local function new(config, io)
	assert(config.autosaveSeconds>=15 and config.autosaveSeconds<=300)
	assert(config.leaseSeconds>=config.autosaveSeconds*2+30 and config.leaseSeconds<=1200)
	local function attempt(id, operation, transform)
		for i=1,4 do
			local reason
			local ok, result = pcall(function()
				if not io.budget() then return nil end
				return io.update(id,function(old)
					-- Roblox may invoke this callback multiple times. Never yield here.
					local success, record, issue = pcall(transform,old,io.now())
					reason = if success then issue else "invalid"
					if not success or not record then return nil end
					if id>0 then return record,{id} end
					return record,{}
				end)
			end)
			if ok and validRecord(result) and result.operation==operation then return result end
			if ok and reason then return nil,reason end
			if i<4 then io.wait(2^(i-1)) end
		end
		return nil,"delayed"
	end

	local function acquire(id, prepare, expected)
		local token, op = io.guid(), io.guid()
		local record, issue = attempt(id,op,function(old,now)
			local rev, profile = 0,nil
			if old~=nil then
				if validRecord(old) then
					if old.operation==op and old.token==token then return old end
					if old.token and old.token~=token and old.expires>now then return nil,"locked" end
					rev,profile = old.revision,old.profile
				elseif type(old)=="table" and old.version==1 and old.format==nil
					and old.token==nil and old.profile==nil and old.revision==nil and old.expires==nil then
					profile = old -- legacy unwrapped v1
				else
					return nil,"invalid"
				end
			end
			if expected then
				local t=profile and profile.transfer
				if not t or t.kind~="pilot1" or t.run~=expected.run or profile.owner~=id or t.generation~=expected.generation or t.destination~=expected.destination
					or t.expires<=now or rev<expected.revision then return nil,"stale" end
			end
			return {format=1,revision=rev+1,token=token,operation=op,
				expires=now+config.leaseSeconds,profile=prepare(profile)}
		end)
		if not record then return nil,issue end
		if record.token~=token or io.now()>=record.expires-15 then return nil,"lost" end
		return record.profile,{token=token,revision=record.revision,expires=record.expires}
	end

	local function commit(id, lock, profile, release)
		local op = io.guid()
		local record, issue = attempt(id,op,function(old,now)
			if not validRecord(old) then return nil,"lost" end
			-- A request can be committed even when its acknowledgement was lost.
			if old.operation==op then return old end
			if old.token~=lock.token or old.expires<=now or old.profile.owner~=id then return nil,"lost" end
			if old.revision~=lock.revision and not (old.operation==lock.pending and old.revision==lock.revision+1) then
				return nil,"lost"
			end
			return {format=1,revision=old.revision+1,operation=op,
				token=if release then nil else lock.token, expires=if release then 0 else now+config.leaseSeconds,
				profile=profile}
		end)
		if not record then
			if issue=="delayed" then lock.pending=op end
			return false,issue
		end
		lock.pending=nil
		lock.expires,lock.revision = record.expires,record.revision
		return true
	end
	return {acquire=acquire,commit=commit,now=io.now,interval=config.autosaveSeconds,mode=config.mode,report=io.report,checkSize=io.checkSize}
end
return table.freeze({namespace=namespace,new=new})
