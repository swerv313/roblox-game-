--!strict
-- This is the only module allowed to access Roblox DataStores.
local policy = require(script.Parent.SessionStore)
return function(config, data)
	local name = policy.namespace(config,game:GetService("RunService"):IsStudio(),game.GameId)
	if not name then return data.memory() end
	local service = game:GetService("DataStoreService")
	local http = game:GetService("HttpService")
	local store = service:GetDataStore(name)
	return policy.new(config,{
		now=os.time, report=warn,
		checkSize=function(profile)
			assert(#http:JSONEncode(profile)<3500000,"Profile exceeds internal save size limit")
		end,
		guid=function() return http:GenerateGUID(false) end,
		wait=function(seconds: number) task.wait(seconds+math.random()*0.4) end,
		budget=function()
			return service:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.StandardRead)>0
				and service:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.StandardWrite)>0
		end,
		update=function(id: number, callback)
			return store:UpdateAsync("User_"..id,callback)
		end,
	})
end
