-- The client carries only an opaque ticket key. All routing decisions stay here.
return function(profiles,transferFactory,cfg,host)
	local function atomic(key,transform)
		return host.registry:UpdateAsync(key,transform,150)
	end
	local transfers=transferFactory(profiles,atomic,host.now,"Development")
	local pending,admitted={},{}
	local forest=host.place==cfg.forest
	local destination=if forest then cfg.lobby else cfg.forest
	local function eligible(p)
		return p.UserId==cfg.tester and host.active(p)
	end
	local function open(p)
		local user=p.UserId
		if not forest and not eligible(p) then return profiles.open(user) end
		if not eligible(p) then return nil,"unauthorized" end
		local join=p:GetJoinData()
		local key=join.TeleportData
		if not forest and join.SourcePlaceId~=cfg.forest then return profiles.open(user) end
		if join.SourceGameId~=cfg.universe or join.SourcePlaceId~=destination
			or type(key)~="string" or #key~=36 then return nil,"invalid source" end
		local ok,t=pcall(function() return host.registry:GetAsync(key) end)
		if not ok or not t or t.cancelled or t.user~=user or t.proof.generation~=key then return nil,"invalid ticket" end
		local reservation=if forest then host.private else "lobby"
		if forest and (reservation=="" or host.owner~=0) then return nil,"not reserved" end
		for attempt=1,8 do
			if not eligible(p) then break end
			local profile,issue=transfers.arrive(user,t.run,key,if forest then "Forest" else "Lobby",reservation,host.job)
			if profile then
				if not forest and t.onward and (profile.clearedArena or 0)>=1 then p:SetAttribute("ContinueRuins",true) end
				if forest and eligible(p) then admitted[p]={run=t.run,generation=key} end
				return profile
			end
			if issue~="locked" then return nil,issue end
			host.wait(math.min(attempt,3))
		end
		return nil,"release timed out"
	end
	local function recover(p,key)
		local state=pending[p]
		if not state or state.key~=key or state.recovering then return end
		state.recovering=true
		for attempt=1,4 do
			if pending[p]~=state or not host.active(p) then return end
			if transfers.cancel(p.UserId,key) or profiles.ready(p.UserId) then
				if pending[p]==state then
					pending[p]=nil
					host.notify(p,"Travel failed · try again")
				end
				return
			end
			host.wait(attempt)
		end
		if pending[p]==state then p:Kick("Transfer unconfirmed. Rejoin RNG DUNGEON from the lobby.") end
	end
	local function travel(p,onward)
		if not forest and not cfg.enabled then return end
		if not eligible(p) or pending[p] or not profiles.ready(p.UserId) or (forest and not admitted[p]) then return end
		local key=host.guid()
		local state={key=key}
		pending[p]=state
		local reservation=if forest then "lobby" else host.guid()
		local run=if forest then admitted[p].run else host.guid()
		host.notify(p,if forest then "Returning to lobby…" else "Preparing Forest Entrance…")
		local ok=pcall(function()
			local ticket=transfers.prepare(p.UserId,run,key,if forest then "Lobby" else "Forest",reservation,forest and onward==true)
			assert(ticket and ticket.expires>host.now()+30 and pending[p]==state and eligible(p))
			host.delay(40,function() recover(p,key) end)
			host.send(p,destination,key,if forest then nil else reservation)
		end)
		if not ok then recover(p,key) end
	end
	local function begin(p)
		local a=admitted[p]
		if not forest or not eligible(p) or not a or pending[p] then return nil end
		if a.started then
			local fresh=host.guid()
			if not profiles.update(p.UserId,function(draft)
				local old=draft.pilotRun
				if not old or old.id~=a.run or old.generation~=a.generation then return "Stale run" end
				draft.pilotRun={id=fresh,generation=a.generation,settled=false}
			end) then return nil end
			a.run=fresh
		end
		a.started=true
		return {run=a.run,generation=a.generation}
	end
	return {open=open,forest=forest,eligible=function(p) return (forest or cfg.enabled) and eligible(p) end,travel=travel,begin=begin,
		busy=function(p) return pending[p]~=nil end,
		forget=function(p) pending[p],admitted[p]=nil,nil end,
		failed=function(p,target,key) if target==destination then recover(p,key) end end}
end
