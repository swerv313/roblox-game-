--!nonstrict
-- Welded, massless visual. Combat never uses physical touches.
return function(character,item)
	local old=character:FindFirstChild("DungeonDisplay")
	if old then old:Destroy() end
	local hand=character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not item or not hand then return end
	local model=Instance.new("Model")
	model.Name="DungeonDisplay"
	local base=hand.CFrame*CFrame.new(0,if hand.Name=="RightHand" then -0.15 else -0.92,0)
	local function piece(name,size,offset,hex,material)
		local v=Instance.new("Part")
		v.Name,v.Size,v.Color=name,size,Color3.fromHex(hex)
		v.CanCollide,v.CanTouch,v.CanQuery,v.Massless=false,false,false,true
		v.Material=material or Enum.Material.Metal
		v.CFrame=base*CFrame.new(0,0,-offset)
		local join=Instance.new("WeldConstraint")
		join.Part0,join.Part1,join.Parent=hand,v,v
		v.Parent=model
		return v
	end
	local vec=Vector3.new
	local glow=if item.style=="Focus" then "55E7FF" else item.color
	piece("Grip",vec(0.19,0.19,1.15),0,"523642")
	if item.id=="longbow" then
		piece("Bow",vec(.23,4.3,.28),.3,"98613E")
		piece("String",vec(.04,4.3,.04),-.36,"EADFC8")
		piece("Arrow",vec(.1,.1,3.6),1,glow,Enum.Material.Neon)
	elseif item.id=="cleaver" then
		piece("Haft",vec(.23,.23,3.5),1.3,"604336")
		piece("Axe",vec(.29,2.1,1.1),2.8,glow)
	elseif item.style=="Focus" then
		piece("Rod",vec(0.21,0.21,2.1),1.3,"BF9759")
		piece("Core",vec(0.82,0.82,0.82),2.45,glow,Enum.Material.Neon).Shape=Enum.PartType.Ball
	else
		local wide=item.style=="Cleave"
		local length=if wide then 4.1 elseif item.style=="Fang" then 1.9 else 3.15
		piece("Guard",vec(0.25,1.2,0.19),0.56,"FBCB7D")
		piece("Blade",vec(0.16,if wide then 0.8 else 0.36,length),0.62+length/2,glow)
		piece("Rune",vec(0.18,0.07,length*0.84),0.6+length/2,glow,Enum.Material.Neon)
	end
	model.Parent=character
end
