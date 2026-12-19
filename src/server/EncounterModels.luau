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
		if shape==Enum.PartType.Ball then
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
		for j=-1,1 do
			piece("Sprout",vec(j*.43,1.68,.1),vec(.46,1.25,.34),if j==0 then "C2FF98" else "69EBBC",ball).Orientation=vec(0,0,-46*j)
			piece("Bubble",vec(j*.46,.74,-1.62),vec(.23,.16,.13),"CFFFEF",ball)
		end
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
		for j=1,6 do
			local a=j*math.pi/3
			piece("Sepal",vec(math.sin(a),-.66,math.cos(a)),vec(.76,2.8,.42),"4B9F85",ball).Orientation=vec(55,math.deg(a),0)
			piece("Pollen",vec(math.sin(a)*1.22,1.48,math.cos(a)*1.22),vec(.32,.5,.32),"FFD784",ball,neon)
		end
		piece("Spore",vec(0,1.4,0),vec(2,2,2),"FF9477",ball,neon)
	elseif spec.kind=="sentinel" then
		local body=piece("Sentinel body",vec(0,.6,0),vec(7,5.4,5.4),"FFFFFF",Enum.PartType.Cylinder)
		body.Orientation=vec(0,0,90)
		body.CanCollide,body.Transparency,body.CastShadow=true,1,false
		piece("Heartwood",vec(0,1,0),vec(5.6,5,3.8),"413049",ball,Enum.Material.Wood)
		piece("Heart",vec(0,1,-1.8),vec(1.6,1.6,0.6),"FF6591",nil,neon).Orientation=vec(0,0,45)
		piece("Mask",vec(0,4,-0.7),vec(3.5,2.8,2.3),"684862",ball)
		for _,s in {-1,1} do
			piece("Gaze",vec(s*0.72,4,-1.76),vec(1.1,0.3,0.4),"FFCE6A",ball,neon).Orientation=vec(0,0,18*s)
			piece("Arm",vec(s*3.45,0.9,0),vec(2.3,6,2.6),"47334C",ball,Enum.Material.Wood).Orientation=vec(0,0,19*s)
			piece("Root",vec(s*1.45,-1.5,0),vec(2.2,3.2,2.6),"37273C",ball)
			piece("Pauldron",vec(s*4.18,3,.05),vec(3,2.4,3),"285955",ball)
			for j=-1,1 do
				piece("Claw",vec(s*(2.65+j*.52),-1.73,-1),vec(.51,1.86,.64),"E2BB88",ball).Orientation=vec(28,0,16*s)
				piece("Frond",vec(s*(3.95+j*.78),3.9,-.77),vec(.91,2.8,.55),if j==0 then "89B755" else "40947B",ball).Orientation=vec(15,0,-s*(35+j*26))
				piece("Beard",vec(s*(.35+j*.32),2.82,-1.72),vec(.53,1.64-j*.32,.46),"974861",ball).Orientation=vec(10,0,12*s)
			end
			for j=1,4 do
				local thorn=piece("Thorn",vec(s*(1+j*0.6),5.7-j*0.44,0),vec(0.74,4,0.8),"B35288")
				thorn.Orientation=vec(0,0,-j*14*s)
				Instance.new("SpecialMesh",thorn).MeshType=Enum.MeshType.Sphere
			end
		end
	elseif spec.kind=="carrier" or spec.kind=="scout" then
		local carrier=spec.kind=="carrier"
		piece("Tunic",vec(0,-0.5,0),vec(2.5,2.6,1.9),"783E33",ball)
		piece("Scarf",vec(0,.42,0),vec(2.65,.7,2.13),if carrier then "DA722A" else "27635B",ball)
		piece("Belt",vec(0,-.84,0),vec(2.52,.52,2.02),"35283A",ball)
		piece("Buckle",vec(0,-.84,-1),vec(.41,.41,.16),"FFC16A").Orientation=vec(0,0,45)
		piece("Head",vec(0,1.2,0),vec(2.7,2,2),"86BB54",ball)
		piece("Hood",vec(0,1.95,0.2),vec(3,1.5,2.6),if carrier then "FFBB32" else "41512D",ball)
		for _,s in {-1,1} do
			piece("Ear",vec(s*1.4,1.5,0),vec(1.2,0.48,0.55),"A2D563",ball).Orientation=vec(0,0,s*30)
			piece("Eye",vec(s*0.48,1.3,-0.94),vec(0.42,0.2,0.22),"FFE078",ball,neon)
			piece("Foot",vec(s*0.66,-2,0),vec(0.8,1.65,1),"3B2941",ball)
			piece("Arm",vec(s*1.44,-0.55,0),vec(0.6,1.6,0.7),"8DB855",ball)
			piece("Fang",vec(.31*s,.72,-.87),vec(.17,.43,.17),"FFF2CB",ball).Orientation=vec(0,0,-16*s)
		end
		if carrier then
			piece("Sack",vec(0,0.4,1.5),vec(3.8,4,3.5),"C38036",ball)
			piece("Coins",vec(0,2.4,1.5),vec(2.5,1.4,2),"FFDC57",ball,neon)
		else
			piece("Guard",vec(1.44,-1,-.58),vec(.4,1,.3),"EBB761",ball)
			piece("Knife",vec(1.44,-1,-1.3),vec(0.25,0.5,2.3),"CBEBEE")
		end
	elseif spec.kind=="crystal" then
		piece("Core",vec(0,0,0),vec(3.2,4.1,3.2),"52EBFA",nil,neon).Orientation=vec(20,45,30)
	elseif spec.kind=="ruined" then
		local body=piece("Shell",vec(0,2,0),vec(6,6,5),"354455",nil,Enum.Material.Slate)
		body.CanCollide=true
		piece("Rune",vec(0,3,-2.6),vec(2,2,.36),"65FFE9",nil,neon).Orientation=vec(0,0,45)
		piece("Mask",vec(0,9,0),vec(5,4,4),"75877B")
		piece("Eye",vec(0,9,-2),vec(4,.6,.5),"5DFFF6",nil,neon)
		for _,s in {-1,1} do
			local foot=piece("Greave",vec(s*1.78,-1.35,-.32),vec(2.69,3.1,3.74),"536676",nil,Enum.Material.Slate)
			foot:SetAttribute("Stride",root.CFrame:ToObjectSpace(foot.CFrame))
			piece("Cheek",vec(s*1.88,8.34,-2),vec(.72,3.55,.62),"82918C").Orientation=vec(0,0,s*12)
			for j=1,3 do
				piece("Plates",vec(s*(2.9-j*.22),j+1,-1.6),vec(2.2,1.25,2.22),"536B70",nil,Enum.Material.Slate).Orientation=vec(0,0,-s*21)
			end
			local mantle=piece("Mantle",vec(s*5,6,0),vec(4,4,5),"536563",nil,Enum.Material.Slate)
			mantle.Orientation=vec(0,0,-s*20)
			mantle:SetAttribute("Rest",root.CFrame:ToObjectSpace(mantle.CFrame))
			piece("Fist",vec(s*6,1,0),vec(4,5,4),"475265")
			for j=1,3 do
				piece("Ivy",vec(s*(3+j),6-j*.4,-2.6),vec(.5,3+j,.55),"4F843C",ball)
				piece("Runes",vec(s*6,j-1,-2),vec(2,.24,.28),"63EADB",nil,neon)
			end
		end
	elseif spec.kind=="spirit" or spec.kind=="crawler" then
		local ghost=spec.kind=="spirit"
		piece("Core",vec(0,0,0),vec(3,3,3),if ghost then "B782FF" else "557747",ball)
		for _,s in {-1,1} do
			piece("Gaze",vec(s*.5,0,-1.4),vec(.55,.34,.3),"EAFFAB",ball,neon)
			for j=-1,1 do
				piece("Tendril",vec(s*1.5,-1,j),vec(.5,4,.5),if ghost then "6E4BA3" else "365238",ball).Orientation=vec(0,0,-s*42)
			end
		end
	else
		if spec.kind=="archer" then piece("Bow",vec(2,1,-1.9),vec(.28,5,.28),"BE9459") end
		if spec.kind=="keeper" then piece("Aura",vec(0,4,0),vec(1.5,1.5,1.5),"76FFAB",nil,neon).Orientation=vec(0,0,45) end
		if spec.kind=="mimic" then piece("Jaw",vec(0,1,-1.5),vec(4,1.4,1.5),"DE993B") end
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
	-- Always pose from rest. The server combat centre and warning radius never move.
	local pose
	local kind=spec.kind
	if kind=="slime" or kind=="sentinel" or kind=="spore" or kind=="scout" or kind=="carrier" then
		local rest={}
		for _,p in model:GetChildren() do
			if p~=root and p.Name~="Sentinel body" then rest[p]=root.CFrame:ToObjectSpace(p.CFrame) end
		end
		local arm={Arm=true,Claw=true,Knife=true,Guard=true}
		pose=function(state,progress,now)
			local wind=if state=="Windup" then math.sin(progress*math.pi*.5) else 0
			local hit=if state=="Recover" then (1-progress)^3 else 0
			local walk=if state=="Pursue" or state=="Return" then math.sin(now*10) else 0
			local frame=root.CFrame*CFrame.new(0,.23*wind,.38*wind-.74*hit)*CFrame.Angles(.13*wind-.24*hit,0,0)
			for p,base in rest do
				local side=math.sign(base.X)
				local offset=CFrame.identity
				if arm[p.Name] then
					local y=if kind=="sentinel" then 2.7 else .14
					local swing=if kind=="scout" then -wind+1.8*hit else 2.36*wind+.63*hit
					offset=CFrame.new(0,y,0)*CFrame.Angles(swing-.48*walk*side,0,0)*CFrame.new(0,-y,0)
				elseif p.Name=="Foot" or p.Name=="Root" then
					offset=CFrame.new(0,.28*math.max(0,walk*side),.56*walk*side)
				elseif kind=="spore" and p.Name~="Stem" then
					offset=CFrame.new(0,.72*wind-.28*hit,0)*CFrame.Angles(0,wind*1.6,0)
				elseif kind=="slime" then
					offset=CFrame.new(0,-.52*wind+.73*hit,0)
				end
				p.CFrame=frame*offset*base
			end
		end
	end
	local tag=Instance.new("BillboardGui")
	tag.Name,tag.Size,tag.MaxDistance="Vitals",UDim2.fromOffset(162,46),65
	tag.StudsOffsetWorldSpace=vec(0,if spec.kind=="ruined" then 13 elseif spec.kind=="slime" then 3.4 elseif spec.kind=="sentinel" then 8.4 else 5,0)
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
	end,pose
end
return create
