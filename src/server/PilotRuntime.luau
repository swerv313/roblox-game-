return function(profiles,cfg)
	local teleport=game:GetService("TeleportService")
	local players=game:GetService("Players")
	local host={
		place=game.PlaceId,job=game.JobId,private=game.PrivateServerId,owner=game.PrivateServerOwnerId,
		registry=game:GetService("MemoryStoreService"):GetHashMap("DungeonRNG_Dev_Forest_v1"),
		now=os.time,wait=task.wait,delay=task.delay,
		active=function(p) return p.Parent==players end,
		guid=function() return game:GetService("HttpService"):GenerateGUID(false) end,
		notify=function(p,msg) game.ReplicatedStorage.DungeonRun:FireClient(p,"Note",msg) end,
		send=function(p,target,key,reservation)
			local options=Instance.new("TeleportOptions")
			if reservation then options.ReservedServerId=reservation end
			options:SetTeleportData(key)
			teleport:TeleportAsync(target,{p},options)
		end,
	}
	local pilot=require(script.Parent.ForestPilot)(profiles,require(script.Parent.TransferService),cfg,host)
	teleport.TeleportInitFailed:Connect(function(p,_,_,target,options)
		if options then pilot.failed(p,target,options:GetTeleportData()) end
	end)
	return pilot
end
