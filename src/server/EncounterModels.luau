--!nonstrict
local vec=Vector3.new
local function create(folder,spec,position)
	local model=Instance.new("Model")
	model.Name=spec.name
	local function piece(name,offset,size,hex,shape,material)
		local p=Instance.new("Part")
		p.Name,p.Anchored,p.CanCollide,p.CanTouch=name,true,false,false
		p.Color,p.Size,p.Position=Color3.fromHex(hex),size,position+offset
		p.Material=material or Enum.Material.SmoothPlastic
		if spec.kind=="slime" and shape==Enum.PartType.Ball then
			-- Ball Parts force uniform dimensions. Keep the jelly and face ellipsoidal.
			local mesh=Instance.new("SpecialMesh")
			mesh.MeshType=Enum.MeshType.Sphere
			mesh.Parent=p
		else
			p.Shape=shape or Enum.PartType.Block
		end
		p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
		p.Parent=model
		return p
	end
	local ball,neon=Enum.PartType.Ball,Enum.Material.Neon
	local root=piece("Center",vec(0,0,0),vec(0.2,0.2,0.2),"FFFFFF")
	root.Transparency=1
	root.CanQuery=false
	model.PrimaryPart=root
	if spec.kind=="dummy" then
		piece("Post",vec(0,-0.3,0),vec(0.7,4.9,0.7),"75442C")
		piece("Arms",vec(0,0.3,0),vec(5.4,0.55,0.55),"AD7442")
		piece("Mask",vec(0,1.9,0),vec(1.65,1.4,1.5),"DFB06C")
		piece("Band",vec(0,2.3,0),vec(1.8,0.35,1.6),"C94F3E")
		for i,hue in {"F4CA81","C44E39","FFE0A3","BD3927"} do
			local width=3.1-i*0.63
			local disc=piece("Target",vec(0,-0.1,-0.6-i*0.1),vec(0.16,width,width),hue,Enum.PartType.Cylinder)
			disc.Orientation=vec(0,90,0)
		end
	elseif spec.kind=="slime" then
		piece("Jelly",vec(0,0,0),vec(4.5,3,4),"41B7A8",ball)
		piece("Crown",vec(0,1.48,0),vec(1,1.4,1),"93FADC",nil,neon).Orientation=vec(25,45,30)
		for _,s in {-1,1} do
			piece("Eye",vec(s*0.62,0.16,-1.88),vec(0.38,0.69,0.24),"142D46",ball)
			piece("Glint",vec(s*0.62,0.3,-1.98),vec(0.12,0.15,0.1),"FFFFFF",ball,neon)
		end
	elseif spec.kind=="spore" then
		piece("Stem",vec(0,-1,0),vec(1.4,3.9,1.4),"385863",ball)
		for j=1,7 do
			local a=math.pi*2*j/7
			piece("Petal",vec(math.sin(a)*1.4,0.5,math.cos(a)*1.4),vec(1.35,2.4,1.35),"964F98",ball).Orientation=vec(0,math.deg(a),34)
		end
		piece("Spore",vec(0,1.4,0),vec(2,2,2),"FF9477",ball,neon)
	elseif spec.kind=="sentinel" then
		piece("Heartwood",vec(0,1,0),vec(5.6,5,3.8),"413049",ball,Enum.Material.Wood)
		piece("Heart",vec(0,1,-1.8),vec(1.6,1.6,0.6),"FF6591",nil,neon).Orientation=vec(0,0,45)
		piece("Mask",vec(0,4,-0.7),vec(3.5,2.8,2.3),"684862",ball)
		for _,s in {-1,1} do
			piece("Gaze",vec(s*0.72,4,-1.76),vec(1.1,0.3,0.4),"FFCE6A",ball,neon).Orientation=vec(0,0,18*s)
			piece("Arm",vec(s*3.45,0.9,0),vec(2,6,2.4),"47334C",nil,Enum.Material.Wood).Orientation=vec(0,0,19*s)
			piece("Root",vec(s*1.45,-1.5,0),vec(1.9,3.1,2.4),"37273C")
			for j=1,4 do
				local thorn=piece("Thorn",vec(s*(1+j*0.6),5.7-j*0.44,0),vec(0.74,4,0.8),"B35288")
				thorn.Orientation=vec(0,0,-j*14*s)
				Instance.new("SpecialMesh",thorn).MeshType=Enum.MeshType.Sphere
			end
		end
	elseif spec.kind=="carrier" or spec.kind=="scout" then
		local carrier=spec.kind=="carrier"
		piece("Tunic",vec(0,-0.5,0),vec(2.3,2.2,1.6),"783E33")
		piece("Head",vec(0,1.2,0),vec(2.7,2,2),"86BB54",ball)
		piece("Hood",vec(0,1.95,0.2),vec(3,1.5,2.6),if carrier then "FFBB32" else "41512D",ball)
		for _,s in {-1,1} do
			piece("Ear",vec(s*1.4,1.5,0),vec(1.2,0.48,0.55),"A2D563").Orientation=vec(0,0,s*30)
			piece("Eye",vec(s*0.48,1.3,-0.94),vec(0.42,0.2,0.22),"FFE078",ball,neon)
			piece("Foot",vec(s*0.66,-2,0),vec(0.8,1.65,1),"3B2941")
			piece("Arm",vec(s*1.44,-0.55,0),vec(0.6,1.6,0.7),"8DB855")
		end
		if carrier then
			piece("Sack",vec(0,0.4,1.5),vec(3.8,4,3.5),"C38036",ball)
			piece("Coins",vec(0,2.4,1.5),vec(2.5,1.4,2),"FFDC57",ball,neon)
		else
			piece("Knife",vec(1.44,-1,-1.3),vec(0.25,0.5,2.3),"CBEBEE")
		end
	else
		piece("Body",vec(0,0,0),vec(3.5,3.3,2.5),"443852",nil,Enum.Material.Slate)
		piece("Helm",vec(0,2.1,0),vec(2.7,1.8,2.4),"675572")
		piece("Visor",vec(0,2.1,-1.24),vec(2.1,0.26,0.2),"FF8C40",nil,neon)
		piece("Ember",vec(0,0,-1.3),vec(0.88,0.88,0.28),"FFAA4B",nil,neon).Orientation=vec(0,0,45)
		for _,s in {-1,1} do
			piece("Boot",vec(s,-2,0),vec(1.4,1.75,1.8),"342B41")
			piece("Fist",vec(s*2.55,-0.1,0),vec(1.45,2.8,2.3),"80647A")
			piece("Bracer",vec(s*2.55,-0.7,0),vec(1.55,0.32,2.42),"FF8948",nil,neon)
			piece("Horn",vec(s*1.18,3,0),vec(0.46,1.6,0.54),"E6A862").Orientation=vec(0,0,-s*25)
		end
	end
	local tag=Instance.new("BillboardGui")
	tag.Name,tag.Size,tag.MaxDistance="Vitals",UDim2.fromOffset(162,46),65
	tag.StudsOffsetWorldSpace=vec(0,if spec.kind=="slime" then 3.4 elseif spec.kind=="sentinel" then 8.4 else 5,0)
	tag.Parent=root
	local function box(class,parent,pos,size,color)
		local obj=Instance.new(class)
		obj.Position,obj.Size,obj.BackgroundColor3=pos,size,Color3.fromHex(color)
		obj.BorderSizePixel=0
		obj.Parent=parent
		return obj
	end
	local name=box("TextLabel",tag,UDim2.new(),UDim2.fromOffset(162,26),"131A2B")
	name.Font,name.TextSize,name.TextColor3=Enum.Font.GothamBold,13,Color3.fromHex("FFF1CA")
	local back=box("Frame",tag,UDim2.fromOffset(0,26),UDim2.fromOffset(162,6),"222034")
	local fill=box("Frame",back,UDim2.new(),UDim2.fromScale(1,1),if spec.kind=="dummy" then "F4BE67" else "EB5770")
	fill.Name="Health"
	model.Parent=folder
	return model,function(hp,state)
		name.Text=if state=="Windup" then "DODGE!" else spec.name.."  "..hp
		name.BackgroundColor3=Color3.fromHex(if state=="Windup" then "C33437" else "131A2B")
		fill.Size=UDim2.fromScale(hp/spec.health,1)
	end
end
return create
