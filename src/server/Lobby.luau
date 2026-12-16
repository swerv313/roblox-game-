--!strict
-- Reproducible test courtyard. The two marked bays are scenery.
return function()
	local light = game:GetService("Lighting")
	light.ClockTime = 16
	light.Brightness = 2
	light.OutdoorAmbient = Color3.fromRGB(143,152,181)
	local scene = Instance.new("Folder")
	scene.Name = "Phase01Courtyard"
	local function part(name: string, pos: Vector3, size: Vector3, hex: string, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Position, p.Size = name, true, pos, size
		p.Color, p.Material = Color3.fromHex(hex), material
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = scene
		return p
	end
	local v = Vector3.new
	local stone, metal, glow = Enum.Material.Slate, Enum.Material.Metal, Enum.Material.Neon
	local function sign(p: BasePart, title: string)
		local gui = Instance.new("BillboardGui")
		gui.Size, gui.StudsOffset, gui.MaxDistance = UDim2.fromOffset(210,46), v(0,3,0), 80
		gui.Parent = p
		local label = Instance.new("TextLabel")
		label.Size, label.BackgroundColor3, label.BackgroundTransparency = UDim2.fromScale(1,1), Color3.fromHex("112035"), 0.1
		label.Font, label.TextSize, label.TextColor3 = Enum.Font.GothamBold, 14, Color3.fromHex("FFE0A3")
		label.Text = title.."\nPLACEHOLDER"
		label.Parent = gui
	end
	for i=-4,4 do
		part("Causeway",v(0,0.03,i*10),v(9,0.08,9.8),"586176",stone)
	end
	for _, side in {-1,1} do
		for _, x in {true,false} do
			part("Parapet",if x then v(side*47,1,0) else v(0,1,side*47),
				if x then v(2,2,96) else v(96,2,2),"293D50",stone)
		end
		for _, z in {-42,-14,14,42} do
			local pos = v(42*side,0,z)
			part("Beacon",pos+v(0,3,0),v(3,6,3),"344961",stone)
			part("Trim",pos+v(0,6,0),v(3.6,0.5,3.6),"C69757",metal)
			local gem = part("Crystal",pos+v(0,8,0),v(2,2,2),"74E9EF",glow)
			gem.Orientation = v(45,45,45)
		end
		local base = v(19*side,0,-30)
		part("Dais",base,v(17,1,14),"526079",stone)
		if side==-1 then
			for _, offset in {-5,5} do
				part("Pillar",base+v(offset,6,0),v(2,12,3),"39465C",stone)
				part("Inlay",base+v(offset,6,1.55),v(0.3,10,0.1),"8DE5FF",glow)
			end
			sign(part("Lintel",base+v(0,12,0),v(13,2,3),"B78A52",metal),"DUNGEON GATE")
		else
			part("Stand",base+v(0,3,0),v(1,6,1),"855337",Enum.Material.Wood)
			part("Crossbar",base+v(0,4,0),v(6,1,1),"AC7445",Enum.Material.Wood)
			sign(part("Target",base+v(0,6,0),v(2,2,2),"DFB465",Enum.Material.Wood),"TRAINING DUMMY")
		end
	end
	scene.Parent = workspace
end
