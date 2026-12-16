--!strict
-- Original cosmetic silhouette only. No Tools, collision or damage.
return function(character: Model, item: {color: string, power: number, speed: number}?)
	local old = character:FindFirstChild("DungeonDisplay")
	if old then old:Destroy() end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not item or not root or not root:IsA("BasePart") then return end
	local model = Instance.new("Model")
	model.Name = "DungeonDisplay"
	local base = root.CFrame * CFrame.new(0,0,0.84) * CFrame.Angles(0,0,math.rad(-38))
	local function piece(name: string, size: Vector3, offset: number, color: Color3)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color = name, size, color
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
		p.Material = Enum.Material.Metal
		p.CFrame = base * CFrame.new(0,offset,0)
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = root, p, p
		p.Parent = model
	end
	local length = 2.5 + item.power/40
	piece("Blade",Vector3.new(0.48/item.speed,length,0.14),1-length/2,Color3.fromHex(item.color))
	piece("Guard",Vector3.new(1.05,0.17,0.26),1,Color3.fromHex("E8B765"))
	piece("Grip",Vector3.new(0.19,0.76,0.19),1.45,Color3.fromHex("492F38"))
	model.Parent = character
end
