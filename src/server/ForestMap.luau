-- Each instance owns its geometry, barriers and interaction points.
local v,cf,rgb=Vector3.new,CFrame.new,Color3.fromHex
local stone,grass,wood,glow=Enum.Material.Slate,Enum.Material.Grass,Enum.Material.Wood,Enum.Material.Neon
local rules=require(script.Parent.DungeonRules)
local center=rules.center
local top=rules.canopy
local height=top+6
local middle=height/2-4
local function build(run,def,rng)
	local root=run.folder
	local function part(name,p,s,h,m,solid,rot,shape)
		local a=Instance.new("Part")
		a.Name,a.Size,a.Color,a.Material=name,s,rgb(h),m or stone
		a.Anchored,a.CanTouch,a.CanCollide,a.CanQuery=true,false,solid==true,solid==true
		a.CFrame=cf(run.origin+p)*(rot or CFrame.identity)
		if shape==Enum.PartType.Ball and not solid then
			local mesh=Instance.new("SpecialMesh")
			mesh.MeshType=Enum.MeshType.Sphere
			mesh.Parent=a
		else
			a.Shape=shape or Enum.PartType.Block
		end
		a.Parent=root
		return a
	end
	local function angle(y,z) return CFrame.Angles(0,math.rad(y),math.rad(z)) end
	local function wall(p,s)
		local a=part("Boundary",p,s,"303746",stone,true)
		a.Transparency=1
		a.CastShadow=false
		return a
	end
	local function gem(p,h,scale)
		local a=part("Shard",p,v(1,2.7,1)*scale,h,glow,false,angle(45,18),Enum.PartType.Ball)
		local l=Instance.new("PointLight")
		l.Color,l.Range,l.Brightness,l.Parent=a.Color,10*scale,1.15,a
		return a
	end
	local function arch(x,z,shade)
		for _,s in {-1,1} do
			local p=v(x+s*8,0,z)
			part("Pier",p+v(0,5,0),v(3,10,4),shade,stone,true):SetAttribute("Side",s)
			for _,y in {1,9} do part("Cornice",p+v(0,y,0),v(4,2,5),"8F999A") end
			gem(p+v(0,5,2.2),"53FEE0",0.8)
		end
		for j=-5,5 do
			local t=j*math.pi/11
			part("Voussoir",v(x+8*math.sin(t),10+8*math.cos(t),z),v(2.48,3,4),if j%2==0 then shade else "96A6A1",stone,false,CFrame.Angles(0,0,-t))
		end
		gem(v(x,18,2.2+z),"37CFFF",1.65)
	end
	local ball=Enum.PartType.Ball
	local function branch(a,b,w,h,m)
		return part("Bough",(a+b)/2,v(w,w,(b-a).Magnitude+w*0.54),h,m,false,CFrame.lookAt(a,b).Rotation,ball)
	end
	local function tree(x,z,k,dark)
		local p=v(x,0,z)
		local s=if x>center(def,z) then -1 else 1
		local function at(dx,dy,dz) return p+v(dx*s,dy,dz)*k end
		local bark=if dark then "643A58" else "563930"
		local tip=if dark then "BB5782" else "729344"
		local anchor=part("Rootstock",p,v(k,k,k),bark,wood,false,angle(if s==1 then 0 else 180,0))
		anchor.Transparency=1
		branch(at(-2,-6,0),at(2,16,0),7*k,bark,wood).Parent=anchor
		branch(at(2,10,0),at(-3,29,2),5*k,bark,wood).Parent=anchor
		for _,j in {-1,1} do
			branch(at(0,5,0),at(7,0,j*6),2.8*k,bark,wood).Parent=anchor
			branch(at(0,11,0),at(10,17,j*5),3.6*k,bark,wood).Parent=anchor
			branch(at(9,16,j*5),at(14,25,j*6),2.5*k,bark,wood).Parent=anchor
			branch(at(2,4,1*j),at(5,1,j*4),0.28*k,tip,grass)
		end
		for j=1,3 do
			local endX=3+math.sin(j*2)
			branch(at(3,1,j-2),at(endX,8,j-2),0.16*k,tip,grass)
			branch(at(endX,8,j-2),at(6,14,j*1.4-2.8),0.12*k,tip,grass)
		end
		local colors=if dark then {"302447","583063","943C77","D95791"} else {"133B36","205743","32734B","659344"}
		for i=1,4 do
			local dx=if i==4 then -2 else 12+4*math.sin(i*4)
			part("Moonleaf",at(dx,23+i*2,(i-2)*6),v(27,10,24)*k,colors[i],grass,false,angle(z+i*38,6*i-12),ball)
		end
		for i=1,3 do
			local t=rng:NextNumber(8,15)+i*0.8
			local low=rng:NextNumber(9,18)
			branch(at(t,23,i-4),at(t,low,i-4),0.48*k,colors[3],grass)
			for j=-1,1 do
				part("Ivy",at(t+j*0.39,low+math.abs(j)*1.4,i-4),v(0.91,2.15,0.41)*k,colors[if j==1 then 3 else 4],grass,false,angle(i*37,-36*j),ball)
			end
		end
	end
	local function fairy(p,h)
		local wisp=part("Wisp",p,v(0.53,0.78,0.53),h,glow,false,nil,ball)
		local l=Instance.new("PointLight")
		l.Color,l.Range,l.Brightness,l.Parent=wisp.Color,9,1.7,wisp
		for _,s in {-1,1} do
			for _,j in {-1,1} do
				local wing=part("Gossamer",p+v(s*0.51,j*0.29,0),v(0.45,1.2,0.14),"CBFAFF",glow,false,angle(0,-j*s*49),ball)
				wing.Transparency=0.24
				local weld=Instance.new("WeldConstraint")
				wing.Anchored=false
				weld.Part0,weld.Part1,weld.Parent=wisp,wing,wisp
			end
		end
		local dust=Instance.new("ParticleEmitter")
		dust.Texture="rbxasset://textures/particles/sparkles_main.dds"
		dust.LightEmission,dust.Size,dust.Rate=1,NumberSequence.new(0.26),6
		dust.Lifetime,dust.Speed=NumberRange.new(1,2),NumberRange.new(0.4,1)
		dust.SpreadAngle=Vector2.new(80,80)
		dust.Parent=wisp
		game:GetService("TweenService"):Create(wisp,TweenInfo.new(rng:NextNumber(2,4),Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
			{CFrame=wisp.CFrame*cf(1.7,1.9,1.1)*angle(55,10)}):Play()
	end
	local function mushroom(p,h)
		part("Stem",p+v(0,0.48,0),v(0.32,1,0.32),"FFE1BD",wood)
		part("Cap",p+v(0,1,0),v(1.48,0.72,1.48),h,glow,false,nil,Enum.PartType.Ball)
	end
	local function lamp(p)
		part("Plinth",p+v(0,1,0),v(1.9,2,1.9),"58616A")
		part("Lintel",p+v(0,2,0),v(2.25,0.4,2.25),"96947D")
		for _,y in {2.35,3.94} do part("Iron",p+v(0,y,0),v(1.45,0.22,1.45),"392D31",Enum.Material.Metal) end
		local flame=part("Amber",p+v(0,3.14,0),v(1,1.45,1),"EE9335",glow)
		for _,s in {-1,1} do
			part("Iron corner",p+v(0.55*s,3.14,0.55),v(0.13,1.47,0.13),"352731",wood)
			part("Iron corner",p+v(0.55*s,3.14,-0.55),v(0.13,1.47,0.13),"352731",wood)
			part("Lattice",p+v(0,3.14,0.53),v(0.1,1.85,0.1),"472B1B",wood,false,angle(0,35*s))
		end
		part("Finial",p+v(0,4.21,0),v(0.61,0.61,0.61),"A56D36",Enum.Material.Metal,false,angle(45,45))
		local l=Instance.new("PointLight")
		l.Color,l.Range,l.Brightness,l.Parent=rgb("FFAD56"),12,0.92,flame
	end
	local function crossing()
		local frame=CFrame.lookAt(v(-10,0,-21),v(-21,0,-32))
		local function at(x,y,z) return frame*v(x,y,z) end
		local function block(name,x,y,z,size,h,m,solid)
			return part(name,at(x,y,z),size,h,m,solid,frame.Rotation)
		end
		local pool=block("Spring",0,0.08,0,v(46,0.1,17),"138DA6",Enum.Material.Glass)
		pool.Transparency=0.19
		for i=-5,5 do
			local y=2.05-0.071*i*i
			block("Causeway",0,y-1,2*i,v(13,2,2.04),if i%2==0 then "85867F" else "686E72",Enum.Material.Cobblestone,true)
			for _,s in {-1,1} do
				block("Parapet",6*s,y+0.5,2*i,v(1.1,1.45,2),"555E63")
				block("Coping",6*s,y+1.31,2*i,v(1.45,0.33,1.97),if (i+s)%3==0 then "688349" else "939688")
			end
		end
		for _,s in {-1,1} do
			for _,j in {-1,1} do
				lamp(at(6*s,0.3,10*j))
				for i=1,6 do
					local p=at(s*(7+i*2.65),0,j*(9+math.sin(i)))
					part("Bank",p,v(4,2+math.cos(i),3),"43555B",stone,false,angle(i*28,17),ball)
					if i%3==1 then mushroom(p+v(0,0.78,0),"298BEF") end
					for k=-1,1 do
						branch(p+v(0,0,1),p+v(k,2.7-0.5*k*k,1),0.55,"72AD51",grass)
					end
				end
			end
			for i=1,14 do
				local p=at(s*(8+i%10),0.16,6*math.sin(i*7))
				part("Ripple",p,v(1.2,0.04,0.11),"58E3F2",glow,false,frame.Rotation)
				if i%3==0 then part("Lily",p+v(0,0,0.8),v(0.08,1.35,1.35),"61964E",grass,false,angle(0,90),Enum.PartType.Cylinder) end
			end
		end
		for i=-2,2 do
			local top=if math.abs(i)==2 then 18 else 13
			block("Crag",-24,top/2,i*4,v(8,top,4.1),"3B5260")
			block("Moss",-24,top,i*4,v(8.5,1,4.5),"537E42",grass)
		end
		for j=-8,8 do
			local sheet=block("Falls",-19.6+0.26*math.sin(j),6.7,j*0.68,v(0.52,13.5,0.84),if j%3==0 then "B7F6FF" else "4BB8E4",Enum.Material.Ice)
			sheet.Transparency=0.23
			part("Foam",at(-19,0.42,j*0.68),v(3,1.3,2),"B8F7FF",Enum.Material.Ice,false,nil,ball)
		end
		local spray=Instance.new("ParticleEmitter")
		spray.Texture="rbxasset://textures/particles/smoke_main.dds"
		spray.Rate,spray.Speed,spray.Lifetime=18,NumberRange.new(2,5),NumberRange.new(1,2)
		spray.Size,spray.Transparency=NumberSequence.new(2,6),NumberSequence.new(0.62,1)
		spray.Color=ColorSequence.new(rgb("B5EAFF"))
		spray.Parent=block("Mist",-18,0.32,0,v(2,0.35,12),"A0F7FF",glow)
		-- Frame the spawn without planting trunks in the pool or the approach.
		tree(22,5,.94,false)
		tree(-26,9,.88,false)
		for j=-2,2 do
			part("Bank",at(23,.15,j*4),v(5,3+math.cos(j),5),"43555B",stone,false,frame.Rotation,ball)
		end
	end
	-- Non-colliding dressing. These placements never consume encounter randomness.
	local function relic(kind,p,k,yaw)
		local a=part("ForestRelic",p,v(k,k,k),"314461",stone,false,angle(yaw or 0,0))
		a.Transparency=1
		a:SetAttribute("Kind",kind)
	end
	local function cascade(p,side,h)
		for i=-2,2 do
			local q=p+v(0,0,i*4)
			local y=if math.abs(i)==2 then h+4 else h
			part("Crag",q+v(0,y/2,0),v(8,y,4.1),"465568",stone,false,angle(if side==1 then 180 else 0,0))
			part("Moss",q+v(0,y,0),v(8.4,.77,4.25),"617938",grass)
		end
		local foot=p-v(side*5,0,0)
		for i=-7,7 do
			local col=if i%4==0 then "96D7FA" else "449DCB"
			local sheet=part("Falls",foot+v(side*.41*math.sin(i),h/2,i*.75),v(1.41,h+.6,.84),col,Enum.Material.Ice)
			sheet.Transparency=.27
			part("Foam",foot+v(-side,.3,i*.75),v(3.6,1,1.1),"9FEEFF",Enum.Material.Ice,false,nil,ball)
		end
		local pool=part("Basin",foot+v(-side*3,.03,0),v(16,.28,23),"1C9CB1",Enum.Material.Glass,false,nil,ball)
		pool.Transparency=.19
		local spray=Instance.new("ParticleEmitter")
		spray.Texture="rbxasset://textures/particles/smoke_main.dds"
		spray.Size,spray.Transparency=NumberSequence.new(2,8),NumberSequence.new(.65,1)
		spray.Rate,spray.Lifetime,spray.Speed=10,NumberRange.new(1,2),NumberRange.new(2,4)
		spray.Parent=pool
		for _,j in {-1,1} do
			relic("Brush0",foot+v(-side*6,0,10*j),1.6,35*j)
			relic("Mycena",foot+v(-side*7,0,8*j),1.4,16*j)
		end
	end
	local function landmarks(i,r)
		local p=v(r.x,0,r.z)
		local side=if r.cave then -r.cave elseif i==3 then 1 else -1
		if i==2 or i==3 or i==5 then cascade(p+v(side*32,0,-5),side,if i==3 then 21 else 14) end
		for _,j in {-1,1} do
			for k=-1,1 do
				relic("Crown0",p+v(j*38,23+3*math.cos(i+k),k*22),22,31*i+17*k)
				relic("Drape",p+v(j*31,21,k*22),1.56,90*j)
			end
		end
		if r.cave then
			for _,j in {-1,1} do
				local q=p+v(r.cave*31,0,j*10)
				relic("Arcade",q,.86,90*j)
				relic("Bluff0",q+v(5*r.cave,12,j*2),9,30*j)
				relic("Brush1",q-v(7*r.cave,0,0),1.52,90)
				relic("Drape",q+v(2*r.cave,15,-5*j),1.24,90)
				relic("Brush1",q,.88,90)
				lamp(q-v(5*r.cave,0,0))
			end
			lamp(p+v(57*r.cave,0,5))
			for j=-2,2 do
				relic("Drape",p+v(31*r.cave,13,3*j),.71,90)
				relic("Brush0",p+v((19+j*4)*r.cave,0,6+math.sin(j)),.83,j*36)
			end
		end
		if i==6 then
			for _,s in {-1,1} do
				for j=-1,1 do
					local q=p+v(26*s,0,j*17)
					relic("Arcade",q,1.1+.13*j,if s==1 then 180 else 0)
					relic("Brush1",q-v(s*4,0,0),1.4,90)
				end
				lamp(p+v(18*s,0,-17))
			end
		end
		if i==6 then
			relic("Halo",p+v(0,11,-39),1.52)
			relic("Crest",p+v(0,20,-38),1.43)
		end
		for _,s in {-1,1} do
			relic("Drape",p+v(r.gate+s*6,17,-40),.79)
			relic("Brush0",p+v(r.gate+s*11,0,-36),1.4,4)
			relic("Brush1",p+v(r.gate+s*16,0,-35),1.3,-15)
			relic("Mycena",p+v(r.gate+s*9,0,-35),1.13,23)
		end
	end
	local function cave(i,r)
		local s,z=r.cave,r.z
		local function at(x,y,d) return v(r.x+s*x,y,z+d) end
		part("Grotto",at(53,-0.95,0),v(36,2,27),"354450",stone,true)
		wall(at(70,middle,0),v(2,height,32))
		-- Close the space above the tunnel without blocking its mouth.
		wall(at(36,(top+14)/2,0),v(2,top-10,38))
		for _,sign in {-1,1} do
			-- Overlap the perimeter and back wall. No daylight between rock meshes.
			wall(at(36,5,15*sign),v(2,18,12))
			part("Cave lining",at(50,7,12*sign),v(44,21,6),"31344D",stone,true)
			for x=34,69,7 do
				part("Basalt",at(x,5,14*sign),v(10,22,10),"41445C",stone,false,angle(x,sign*9))
			end
		end
		part("Vault",at(53,15,0),v(48,6,33),"293444",stone,true)
		part("Root arch",at(34,15,0),v(6,7,28),"384254",stone,true)
		part("Alcove",at(72,8,0),v(8,22,28),"373D59")
		for x=10,65,5 do
			mushroom(at(x,0,-5+math.sin(x)*2),"69F5F9")
			if x>=35 then part("Ivy",at(x,10,-6),v(0.6,7,0.5),"488456",grass,false,angle(0,x%14)) end
		end
		for _,d in {-6,6} do gem(at(63,2,d),"9C78FF",1.6) end
		fairy(at(22,3,-4),"81EFFF")
		for _,d in {-10,10} do
			for j=1,3 do gem(at(32+j,1.4+j*0.33,d+math.sin(j)*2),"6CCFFF",j*0.49) end
		end
		for j=-4,4 do
			branch(at(34,14,j*2),at(34,7+math.sin(j*3)*3,j*2),0.61,"33777B",grass)
		end
		local rune=gem(at(29,2.4,-8),"59EDFF",1.25)
		part("Runestone",at(30,1,-8),v(3,3,3),"50446C",stone,false,angle(24,10))
		local roots=part("Briar veil",at(42,6,0),v(2,13,26),"32465A",wood,true)
		roots.Transparency=1
		for j=-6,6 do
			local tilt=math.sin(j*2)*9
			local rib=part("Briar",at(42,6,j*1.92),v(1.6,15,2.15),
				if j%2==0 then "382D43" else "59415A",wood,false,CFrame.Angles(math.rad(tilt),0,0),ball)
			rib.Parent=roots
			local vine=branch(at(41,2,j*1.8-2),at(41,11,j*1.8+2),.7,"426758",grass)
			vine.Parent=roots
			part("Rune bud",at(40.8,5+math.cos(j)*1.6,j*1.8),v(.48,1,.48),"6FEADF",glow,false,angle(0,35),ball).Parent=roots
		end
		run.keys[i],run.doors[i]=rune,roots
		if not run.plan[i].cache then
			gem(at(61,3,0),"8CE5FF",2)
			return
		end
		local p=at(61,0,0)
		local chest=part("Cache",p+v(0,1,0),v(3,2,4),"914627",wood)
		part("Lid",p+v(0,2.1,0),v(3.2,0.6,4.2),"FFC04E",Enum.Material.Metal)
		for _,d in {-1.5,1.5} do part("Band",p+v(0,1.2,d),v(3.25,2.4,0.25),"FFBE55",Enum.Material.Metal) end
		gem(p+v(-1.6*s,1.5,0),"FFE680",0.5)
		local light=Instance.new("PointLight")
		light.Color,light.Brightness,light.Range,light.Parent=rgb("FFBF59"),1.6,12,chest
		run.chests[i]=chest
	end
	local sites={}
	local last=def.rooms[#def.rooms].z-64
	part("Forest floor",v(0,-1.02,last/2),v(280,2.08,100-last),"578244",grass,true)
	-- Continuous high perimeter. The roof is far above the tallest trees.
	wall(v(0,top+1,last/2),v(280,2,100-last))
	for _,z in {15,last} do
		local x=center(def,z)
		wall(v(x,middle,z),v(90,height,2))
		part("Backdrop",v(x,23,z+(if z>0 then 12 else -12)),v(210,66,16),"26334F")
		for j=-3,3 do if z<0 or math.abs(j)<=1 then tree(x+j*14,if z>0 then 21 else z,if z>0 then .89 else 1.15,z<0) end end
	end
	for _,s in {-1,1} do
		part("Horizon",v(137*s,25,last/2),v(8,80,120-last),"242C52")
		for z=15,last,-8 do
			local a,b=center(def,z),center(def,z-8)

			local gap,clearMouth=false,false
			for _,r in def.rooms do
				if r.cave==s then
					local distance=math.abs(z-4-r.z)
					if distance<13 then gap=true end
					-- Cliff segments extend 15 studs either way past their centres.
					if distance<29 then clearMouth=true end
				end
			end
			local dir=v(b-a,0,-8)
			local function along(name,offset,height,size,color,solid)
				return part(name,v((a+b)/2+offset*s,height,z-4),size,color,stone,solid,CFrame.lookAt(Vector3.zero,dir))
			end
			if not gap then
				along("Boundary",36,middle,v(2,height,dir.Magnitude+2),"26324A",true).Transparency=1
			end
			if not clearMouth then
				along("Cliff",46,14,v(15,45,dir.Magnitude+14),"253455",false)
			end
			if (15-z)%16==0 and not gap then
				local dark=z< -470
				local pos=v(a+s*36,3,z)
				local rock=part("Geode",pos,v(14,rng:NextInteger(10,21),19),if dark then "3D3057" else "354365",stone,false,angle(z,13*s),ball)
				if clearMouth or z>=-40 then rock:Destroy() end
				if (15-z)%32==0 and z< -17 then
					table.insert(sites,{z=z,side=s,offset=rng:NextInteger(23,27),k=rng:NextNumber(0.98,1.28)})
				end
			end
		end
	end
	crossing()
	for _,s in {-1,1} do
		for j=1,4 do
			relic("Brush0",v(s*(6+j*.8)-j,0,-j*2),.76+j*.12,33*j)
		end
		relic("Mycena",v(6*s,0,-1),1.16,37*s)
	end
	local route={}
	local prevX,prevZ=0,8
	for i,r in def.rooms do
		local dark=i>=3
		local z=r.z
		local gate=z-43
		local nx=r.x+r.gate
		fairy(v(r.x+9,3,z+23),if dark then "FFB5D7" else "A6FFE1")
		if r.shrine then
			local p=v(r.x+r.shrine*20,0,z-19)
			part("Moonwell",p+v(0,0.5,0),v(2,11,11),"686195",stone,false,angle(0,90),Enum.PartType.Cylinder)
			run.shrines[i]=gem(p+v(0,4,0),"497DFF",2.1)
			for j=1,7 do
				local t=math.pi*2*j/7
				gem(p+v(5*math.sin(t),2,5*math.cos(t)),"78EFFF",0.78)
			end
		end
		arch(nx,gate,if dark then "736482" else "BCC4BB")
		local seal=part("Seal",v(nx,8,gate),v(15,16,0.6),if dark then "771948" else "431989",glow,true)
		seal.Transparency=if i==6 then 0 else 0.24
		local aura=Instance.new("PointLight")
		aura.Brightness,aura.Color,aura.Range,aura.Parent=2,rgb(if i==6 then "FF438A" else "AA5AFF"),19,seal
		for j=1,2 do
			local portal=part("VeilLight",v(nx,8,gate-j*1.3),v(12-j,15-j,.12),"7523DF",glow)
			portal.Transparency=.91
			portal.Parent=seal
		end
		for _,side in {-1,1} do
			lamp(v(nx+side*6.8,0,gate+8))
			local p=v(nx+side*12,10,gate+7.4)
			part("Standard",p,v(4.2,10,0.25),"532454",Enum.Material.Fabric)
			for _,j in {-1,1} do
				part("Gilt",p+v(2*j,0,.16),v(.11,10,.09),"D1AA58",Enum.Material.Metal)
			end
			part("Banner standard",p-v(0,2.5,.38),v(.42,15,.42),"785433",wood)
			part("Rod",p+v(0,5,0),v(4.7,0.26,0.4),"B68F50",wood)
			for j=-1,1 do
				branch(p+v(0,-2,0.2),p+v(j*1.36,2-math.abs(j),0.2),0.21,"F0BE67",wood)
				local a=v(nx+side*(5+j),16-j*j,gate+2.4)
				branch(a,a-v(0,4+2*math.sin(j+i),0),0.87,"497944",grass)
			end
			for _,up in {-1,1} do
				part("Sigil",v(nx+side*1.8,8+up*1.8,gate+0.42),v(0.26,5.18,0.18),"FF70BE",glow,false,angle(0,45*side*up)).Parent=seal
			end
		end
		gem(v(nx,8,gate+0.6),"FFC0EF",1).Parent=seal
		-- High traversal must still respect the encounter. Remove with the seal.
		wall(v(r.x,(top+17)/2,gate),v(80,top-13,3)).Parent=seal
		run.gates[i]=seal
		for _,s in {-1,1} do
			local outside=r.x+41*s
			local inner=nx+8*s
			wall(v((inner+outside)/2,middle,gate),v(math.abs(inner-outside)+1,height,3))
			for j=1,3 do
				local x=inner+(outside-inner)*(j-0.5)/3
				part("Rampart",v(x,4,gate),v(math.abs(inner-outside)/3+0.5,13+j%2*5,9),"485267",Enum.Material.Cobblestone,true)
				part("Moss",v(x,10+j%2*2.5,gate),v(math.abs(inner-outside)/3+1,2,10),if dark then "384B5F" else "427054",grass)
			end

			local motes=Instance.new("ParticleEmitter")
			motes.Texture="rbxasset://textures/particles/sparkles_main.dds"
			motes.Color=ColorSequence.new(rgb(if dark then "FF91CC" else "F9FFB0"))
			motes.LightEmission=1
			motes.Size=NumberSequence.new(0.35)
			motes.Lifetime=NumberRange.new(3,6)
			motes.Speed=NumberRange.new(0.2,0.7)
			motes.Rate=7
			motes.Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.5,0.04),NumberSequenceKeypoint.new(1,1)})
			local air=part("Fireflies",v(r.x+s*16,3,z),v(22,6,75),"FFFFFF")
			air.Transparency=1
			motes.Parent=air
			for j=1,3 do
				local p=v(r.x+s*(20+j),0,z+14+j*5)
				part("Ruin",p+v(0,j,0),v(3,2*j,3),"8B938A",stone,false,angle(14,j*4)):SetAttribute("Side",s)
				part("Lichen",p+v(0,j*2,0),v(3.3,0.6,3.4),"739453",grass)
			end
			gem(v(r.x+s*21,2,z+17),if dark then "EF539C" else "59FDF5",1.3)
		end
		landmarks(i,r)
		if r.cave then cave(i,r) end
		for d=prevZ,gate,-4 do
			local function trail(at)
				local t=math.clamp((prevZ-at)/(prevZ-gate),0,1)
				if i==1 then
					-- Follow both ends of the diagonal causeway, ease back to the room centre.
					if at>=-11 then return math.min(0,(at+2)*.34) end
					if at>=-30 then return at+11 end
					if at>=-46 then return -19+(at+30)*.6875 end
				end
				local ox=if i>1 then def.rooms[i-1].gate else 0
				local path=center(def,at)+ox*(1-t)^4+r.gate*t^4+6*math.sin(t*2*math.pi)*(if i==1 then math.clamp((-at-46)/16,0,1) else 1)
				local function ease(x)
					local u=math.clamp((x-10)/22,0,1)
					return u*u*(3-2*u)
				end
				if i>1 and prevZ-at<32 then return prevX+(path-prevX)*ease(prevZ-at) end
				return nx+(path-nx)*ease(at-gate)
			end
			if i==1 and d<=-12 and d>=-28 then continue end
			local x=trail(d)
			table.insert(route,v(x,0,d))
			local slope=(trail(d-1)-trail(d+1))/2
			if d==prevZ-32 and i>1 then
				local side=if i%2==0 then -1 else 1
				lamp(v(x+side*8,0,d))
				relic("Arcade",v(x-side*15,0,d),.91,if side==1 then 0 else 180)
			end
			part("Worn earth",v(x,-0.39,d),v(14,1.09,12*math.sqrt(1+slope*slope)),if dark then "594358" else "786847",Enum.Material.Ground,false,angle(-math.deg(math.atan(slope)),0),ball)
			for _,s in {-1,1} do
				part("Paver",v(x,0,d)+angle(-math.deg(math.atan(slope)),0)*v(s*rng:NextNumber(2.42,2.55),-.065+.013*s,rng:NextNumber(-.16,.16)),v(rng:NextNumber(5.25,5.55),.61,4.86*math.sqrt(1+slope*slope)),if dark then "625971" elseif rng:NextInteger(0,1)==1 then "929184" else "747E7A",stone,false,angle(-math.deg(math.atan(slope))+rng:NextInteger(-4,4),0),ball)
				if rng:NextNumber()<0.42 then continue end
				local edge=v(x+s*rng:NextInteger(8,13),0,d)
				for j=-1,1 do
					part("Fern",edge+v(0.45*j,0.55,0),v(0.62,2.5-math.abs(j)*0.55,0.31),
						if dark then "528087" elseif j==0 then "94C64F" else "478445",grass,false,angle(d,-42*j),Enum.PartType.Ball)
				end
				if rng:NextNumber()<0.3 then mushroom(edge+v(1,0,1),if dark then "FE729A" else "53C9FF") end
			end
		end
		prevX,prevZ=nx,gate-4
	end
	-- Reserve the finished ruins before filling the gaps with perimeter trees.
	-- Preserve the authored crossing. Skip rocks under the actual tree bases.
	local obstacles,rocks={},{}
	for _,a in root:GetChildren() do
		if a.Name=="Geode" then table.insert(rocks,a)
		elseif a.Name=="Pier" or a.Name=="Ruin" or a.Name=="Crag" or a.Name=="Basalt"
			or a.Name=="Rampart" or a.Name=="Rootstock" or a.Name=="Moonwell"
			or a:GetAttribute("Kind")=="Arcade" then
			table.insert(obstacles,a.Position-run.origin)
		end
	end
	local function clear(p,k)
		for _,q in route do
			if (p.X-q.X)^2+(p.Z-q.Z)^2<(7+11*k)^2 then return false end
		end
		for _,q in obstacles do
			if (p.X-q.X)^2+(p.Z-q.Z)^2<14^2 then return false end
		end
		return true
	end
	for _,site in sites do
		for _,shift in {0,12,-12,18,-18} do
			local z=site.z+shift
			local x=center(def,z)+site.side*site.offset
			local p=v(x,0,z)
			local safe=clear(p,site.k)
			for _,r in def.rooms do
				if site.side==r.cave and math.abs(z-r.z)<20 then safe=false end
			end
			if safe and z< -47 and z>last+12 then
				tree(x,z,site.k,z< -470)
				table.insert(obstacles,p)
				break
			end
		end
	end
	for _,a in root:GetChildren() do
		if a.Name=="Rootstock" then
			for _,rock in rocks do
				if rock.Parent and (rock.Position-a.Position).Magnitude<15 then rock:Destroy() end
			end
		end
	end
	-- Authoritative shapes are independent of the client's mesh budget.
	-- Every new physical prop is solid unless deliberately classified below.
	local soft={Shard=true,Bough=true,Moonleaf=true,Ivy=true,Wisp=true,Gossamer=true,
		Stem=true,Cap=true,Ripple=true,Lily=true,Falls=true,Foam=true,Mist=true,
		["Rune bud"]=true,VeilLight=true,Sigil=true,Fireflies=true,Fern=true,Lichen=true}
	local backed={Rootstock=true,ForestRelic=true,Geode=true,Basalt=true,Bank=true,
		Plinth=true,Lintel=true,Iron=true,Amber=true,["Iron corner"]=true,Lattice=true,Finial=true,
		Ruin=true,Spring=true,Basin=true,Paver=true,["Worn earth"]=true}
	local function hull(a,size,offset,shape)
		local frame=a.CFrame*offset
		local body=part(a.Name.." hull",frame.Position-run.origin,size,"303746",stone,true,frame.Rotation,shape)
		body.Transparency=1
		body.CastShadow=false
	end
	for _,a in root:GetChildren() do
		local n,k=a.Name,a.Size.X
		if not soft[n] and not backed[n] then
			a.CanCollide,a.CanQuery=true,true
		elseif n=="Rootstock" then
			hull(a,v(12,8.6,8.6)*k,cf(-.25*k,4*k,-.4*k)*angle(0,90),Enum.PartType.Cylinder)
			hull(a,v(10,6,6)*k,cf(1.4*k,12*k,0)*angle(0,90),Enum.PartType.Cylinder)
			hull(a,v(13,5,5)*k,cf(-.7*k,21*k,-.3*k)*angle(0,90),Enum.PartType.Cylinder)
			-- Match the seven splayed Blender roots, including the low tips.
			for j=0,6 do
				local yaw=j*math.pi*2/7
				local rot=CFrame.Angles(0,yaw,0)
				hull(a,v(4,2.95,2.45)*k,rot*cf(4*k,.92*k,0))
				local tip=({v(9,-.2,.6),v(6.8,-.2,-7.4),v(-1.7,-.2,-10.9),v(-7.8,-.2,-4.5),v(-9.3,-.2,3.7),v(-3.2,-.2,10.5),v(5.1,-.2,7.4)})[j+1]
				local start=rot*v(5,.63,-.76)
				hull(a,v(1.6,1.35,(tip-start).Magnitude+.28)*k,cf((start+tip)*(.5*k))*CFrame.lookAt(Vector3.zero,tip-start))
			end
		elseif n=="Geode" or n=="Basalt" or n=="Bank" then
			hull(a,a.Size,CFrame.identity)
		elseif n=="Ruin" and a.Size.Y==6 then
			a.CanCollide,a.CanQuery=true,true
			hull(a,v(4.2,16,4.4),cf(0,5,0))
		elseif n=="Ruin" then
			a.CanCollide,a.CanQuery=true,true
		elseif n=="Plinth" then
			hull(a,v(2.25,4.4,2.25),cf(0,1.1,0))
		elseif n=="Moonwell" then
			a.CanCollide,a.CanQuery=true,true
		elseif a:GetAttribute("Kind")=="Bluff0" then
			hull(a,v(1.08,1.08,1.15)*k,CFrame.identity)
		elseif a:GetAttribute("Kind")=="Arcade" then
			hull(a,v(4.35,18,4.25)*k,cf(0,9*k,0))
		end
	end
	local finish=gem(v(prevX,3,prevZ-6),"FFDD75",2)
	return finish
end
return build
