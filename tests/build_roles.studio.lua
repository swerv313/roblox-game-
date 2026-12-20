-- Studio Edit only. Require server dependency graph in two private clones.
for _,role in {"Lobby","Forest"} do
	local server=game.ServerScriptService.DungeonServer:Clone()
	for _,m in server:GetChildren() do
		if m.Name:match("^Ruins") or (role=="Lobby" and (m.Name=="DungeonConfig" or m.Name=="ForestMap"))
			or (role=="Forest" and m.Name=="Lobby") then m:Destroy() end
	end
	local ok,err=pcall(function()
		for _,name in {"DungeonService","Equipment","PlayerDataService","CombatService","EnemyService"} do
			assert(require(server[name]))
		end
	end)
	server:Destroy()
	assert(ok,err)
end
return "PASS Lobby and Forest dependencies"
