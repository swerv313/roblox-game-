-- A sunken processional road, with a split sanctuary and buried side vault.
local rules=require(script.Parent.DungeonRules)
local v,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local stone,moss,neon=Enum.Material.Slate,Enum.Material.Grass,Enum.Material.Neon
return function(r,def,rng)
	local function add(name,p,size,color,material,angle,decor)
		local a=Instance.new("Part")
		a.Name,a.Size,a.Anchored=name,size,true
		a.Color,a.Material=Color3.fromHex(color),material or stone
		a.CanCollide,a.CanTouch,a.CanQuery=not decor,false,not decor
		a.CFrame=cf(r.origin+p)*(angle or CFrame.identity)
		a.Parent=r.folder
		return a
	end
	local function bound(p,size,angle)
		local a=add("Boundary",p,size,"303C46",stone,angle)
		a.Transparency,a.CastShadow=1,false
		return a
	end
	local function lamp(p,hex)
		local a=add("Rune",p,v(1.1,2,1.1),hex or "76FBE4",neon,rot(0,.78,.32))
		local l=Instance.new("PointLight")
		l.Color,l.Range,l.Brightness,l.Parent=a.Color,14,1.2,a
		return a
	end
	local function tower(p,h)
		for j=1,h do
			add("Old limestone",p+v(0,2*j-1,0),v(4,2,4),if j%2==0 then "52626A" else "667376",stone,rot(0,.045*math.sin(j),0))
		end
		add("Capital",p+v(0,2*h,0),v(5,1,5),"8B987D")
		add("Moss",p+v(0,2*h+.64,0),v(5.2,.5,5.2),"497340",moss)
		for j=-1,1 do
			local a=add("ForestRelic",p+v(j,2*h,2.42),v(1,1,1),"42683E",moss,nil,true)
			a.Transparency=1
			a:SetAttribute("Kind","Drape")
		end
	end
	local function arch(p)
		for _,s in {-1,1} do
			tower(p+v(12*s,0,0),8)
			lamp(p+v(12*s,6,2.5))
		end
		for j=-7,7 do
			local t=j*math.pi/15
			add("Arch stone",p+v(12*math.sin(t),16+12*math.cos(t),0),v(2.7,3.6,5),"64727A",stone,rot(0,0,-t))
		end
	end
	local last=def.rooms[#def.rooms].z-64
	add("Sunken road",v(0,-2,last/2),v(274,4,100-last),"425C50",Enum.Material.Ground)
	bound(v(0,97,last/2),v(274,2,100-last))
	for _,z in {15,last} do
		add("Temple end",v(rules.center(def,z),45,z),v(118,104,4),"364057")
	end
	arch(v(0,0,-16))
	for z=15,last,-10 do
		local x,nx=rules.center(def,z),rules.center(def,z-10)
		local mid=v((x+nx)/2,0,z-5)
		local dir=v(nx-x,0,-10)
		local facing=CFrame.lookAt(Vector3.zero,dir)
		for _,s in {-1,1} do
			local side=mid+v(s*41,0,0)
			bound(side+v(0,47,0),v(3,104,dir.Magnitude+3),facing)
			local h=rng:NextInteger(23,45)
			add("Buried city",side+v(0,h/2-1,0),v(9,h,dir.Magnitude+6),"354C58",stone,facing)
			add("Canopy",side+v(0,h,0),v(16,5,19),"254F48",moss,facing)
			if z%40==15 then
				local tree=add("Rootstock",side+v(-s*3,0,0),v(1.4,1.4,1.4),"493843",Enum.Material.Wood,nil,true)
				tree.Transparency=1
				add("Trunk",side+v(-s*3,15,0),v(9,32,9),"433437",Enum.Material.Wood)
				for _,j in {-1,1} do
					add("Breaking root",side+v(-s*8,2,j*3),v(11,4,4),"4C3935",Enum.Material.Wood,rot(0,j*.48,.35*s))
				end
				add("Moonleaf",side+v(-s*5,h,0),v(32,14,32),"234737",moss)
			elseif z%40==35 then
				tower(side+v(-s*10,0,0),rng:NextInteger(3,8))
			end
		end
		for j=-1,1 do
			add("Processional stone",mid+v(j*5.7,-.36,0),v(5.6,1,dir.Magnitude-.15),if j==0 then "6C7775" else "586462",stone,facing)
		end
	end
	r.glyphs={}
	for i,room in def.rooms do
		local p=v(room.x,0,room.z)
		local gate=p+v(room.gate,0,-43)
		arch(gate)
		local seal=add("Seal",gate+v(0,9,0),v(21,18,1),"268783",neon)
		seal.Transparency=.38
		bound(p+v(0,50,-43),v(96,102,2)).Parent=seal
		r.gates[i]=seal
		for _,s in {-1,1} do
			local edge=room.x+44*s
			local inside=gate.X+11*s
			local wide=math.abs(edge-inside)
			add("Battlement",v((inside+edge)/2,9,gate.Z),v(wide,20,5),"465766")
			bound(v((inside+edge)/2,49,gate.Z),v(wide,102,4))
			lamp(gate+v(9*s,2,4),"FFB95F")
			for j=-1,1 do
				local q=p+v(24*s,0,j*22)
				if i~=4 then tower(q,5+((i+j)%4)) end
			end
			if i==2 or i==4 then
				local a=add("Waterfall",p+v(31*s,12,9),v(1,24,12),"51BDC4",Enum.Material.Glass)
				a.Transparency=.26
				add("Pool",p+v(27*s,.1,9),v(10,.28,18),"337F91",Enum.Material.Glass)
				for j=-2,2 do
					add("Foam",p+v(30*s,.56,9+j*2),v(2,1,2),"C4FFFE",Enum.Material.Ice,nil,true).Shape=Enum.PartType.Ball
				end
			end
			if i==1 or i==6 then
				local q=p+v(17*s,0,-23)
				add("Forgotten statue",q+v(0,5,0),v(6,10,5),"657474")
				add("Helmet",q+v(0,12,0),v(5,5,5),"86908A")
				add("Visor",q+v(0,12,2.5),v(4,.4,.2),"6BFFE0",neon)
				add("Stone spear",q+v(4*s,8,0),v(.8,16,.8),"AE946C")
			end
			if i==3 then
				table.insert(r.glyphs,lamp(p+v(17*s,2,9),"FFA860"))
			end
		end
		if i==2 then
			-- Broken aqueduct above the flooded court. Keep a clear combat lane below.
			add("Floodwater",p+v(0,.02,9),v(56,.12,16),"328FA3",Enum.Material.Glass)
			for _,s in {-1,1} do
				for j=0,4 do
					local q=p+v((26-j*4)*s,13-j*.38,9)
					add("Aqueduct",q,v(4,2,8),"758486",stone,rot(0,0,s*.09))
					add("Chipped rim",q+v(0,1.4,-3.5),v(4,1,1),"74945D",moss)
				end
				add("Broken span",p+v(s*6,9,9),v(5,2,8),"535D66",stone,rot(0,0,s*.69))
				add("Bridge support",p+v(22*s,6,9),v(4,12,7),"526571")
			end
		end
		if i==3 then table.insert(r.glyphs,lamp(p+v(0,2,-22),"FFA860")) end
		if i==4 then
			-- The raised west gallery runs over a lower treasure chamber.
			add("Collapsed nave",p+v(0,7,0),v(14,14,34),"424854")
			add("Vault ceiling",p+v(-18,10,0),v(24,3,32),"596359")
			add("Vault wall",p+v(-28,5,0),v(3,10,32),"475365")
			for _,s in {-1,1} do
				for j=1,18 do
					add("Gallery stair",p+v(-11,j*.32,s*(42-1.5*j)),v(8,j*.64,1.55),"77817B")
				end
				add("Gallery rail",p+v(-16,13,s*8),v(1,3,16),"69787C")
				lamp(p+v(-23,3,14*s),"FFBE60")
			end
			r.cache=add("Reliquary",p+v(-22,1.5,0),v(5,3,3),"8E6438",Enum.Material.Wood)
			add("Latch",p+v(-22,2,1.55),v(1,1,.3),"FFD483",neon).Parent=r.cache
		end
		if i==6 then
			r.altar=lamp(p+v(0,1.8,20),"8F71EF")
			for j=1,12 do
				local t=j*math.pi/6
				add("Throne inlay",p+v(19*math.sin(t),.2,19*math.cos(t)),v(6,.2,.6),"3AB7B6",neon,rot(0,t,0),true)
			end
		end
	end
	local room=def.rooms[6]
	return lamp(v(room.x,3,room.z-51),"FFCF66")
end
