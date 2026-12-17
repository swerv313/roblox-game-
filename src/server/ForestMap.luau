-- Each instance owns its geometry, barriers and interaction points.
local v,cf,rgb=Vector3.new,CFrame.new,Color3.fromHex
local stone,grass,wood,glow=Enum.Material.Slate,Enum.Material.Grass,Enum.Material.Wood,Enum.Material.Neon
local center=require(script.Parent.DungeonRules).center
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
	end
	local function gem(p,h,scale)
		local a=part("Shard",p,v(1,2.7,1)*scale,h,glow,false,angle(45,18))
		local l=Instance.new("PointLight")
		l.Color,l.Range,l.Brightness,l.Parent=a.Color,10*scale,1.15,a
		return a
	end
	local function arch(x,z,shade)
		for _,s in {-1,1} do
			local p=v(x+s*8,0,z)
			part("Pier",p+v(0,5,0),v(3,10,4),shade,stone,true)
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
		return part("Bough",(a+b)/2,v(w,w,(b-a).Magnitude+w*0.54),h,m,false,CFrame.lookAt(a,b),ball)
	end
	local function tree(x,z,k,dark)
		local p=v(x,0,z)
		local s=if x>center(def,z) then -1 else 1
		local function at(dx,dy,dz) return p+v(dx*s,dy,dz)*k end
		local bark=if dark then "392139" else "38294A"
		local tip=if dark then "FF7DAF" else "75FADC"
		branch(at(-2,-6,0),at(2,16,0),7*k,bark,wood)
		branch(at(2,10,0),at(-3,29,2),5*k,bark,wood)
		for _,j in {-1,1} do
			branch(at(0,5,0),at(7,0,j*6),2.8*k,bark,wood)
			branch(at(0,11,0),at(10,17,j*5),3.6*k,bark,wood)
			branch(at(9,16,j*5),at(14,25,j*6),2.5*k,bark,wood)
			branch(at(2,4,1*j),at(5,1,j*4),0.28*k,tip,glow)
		end
		local colors=if dark then {"302447","583063","943C77","D95791"} else {"142D4C","275174","287D88","75CEC1"}
		for i=1,4 do
			local dx=if i==4 then -2 else 12+4*math.sin(i*4)
			part("Moonleaf",at(dx,20+i*2,(i-2)*6),v(27,10,24)*k,colors[i],grass,false,angle(z+i*38,6*i-12),ball)
		end
		for i=1,5 do
			local t=11+i*1.5
			local low=rng:NextNumber(9,18)
			branch(at(t,23,i-4),at(t,low,i-4),0.28*k,colors[3],grass)
			part("Lantern blossom",at(t,low,i-4),v(0.6,1.5,0.6)*k,tip,glow,false,nil,ball)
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
	local function cave(i,r)
		local s,z=r.cave,r.z
		local function at(x,y,d) return v(r.x+s*x,y,z+d) end
		part("Grotto",at(53,-0.95,0),v(36,2,27),"354450",stone,true)
		wall(at(70,14,0),v(1,32,29))
		for _,sign in {-1,1} do
			wall(at(53,14,13*sign),v(34,32,1))
			for x=34,69,7 do
				part("Basalt",at(x,5,14*sign),v(10,22,10),"41445C",stone,false,angle(x,sign*9))
			end
		end
		part("Vault",at(53,15,0),v(39,6,33),"293444",stone,true)
		part("Veil",at(38,5,5),v(7,14,11),"515872",stone,true,angle(0,7))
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
		roots.Transparency=0.16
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
		run.chests[i]=chest
	end
	local last=def.rooms[#def.rooms].z-64
	part("Forest floor",v(0,-1.02,last/2),v(280,2.08,100-last),"204451",grass,true)
	for _,z in {15,last} do
		local x=center(def,z)
		wall(v(x,15,z),v(88,36,1))
		part("Backdrop",v(x,23,z+(if z>0 then 12 else -12)),v(210,66,16),"26334F")
		for j=-3,3 do tree(x+j*14,z,1.15,z<0) end
	end
	for _,s in {-1,1} do
		part("Horizon",v(137*s,25,last/2),v(8,80,120-last),"242C52")
		for z=15,last,-8 do
			local a,b=center(def,z),center(def,z-8)

			local gap=false
			for _,r in def.rooms do
				if r.cave==s and math.abs(z-4-r.z)<13 then gap=true end
			end
			local dir=v(b-a,0,-8)
			local function along(name,offset,height,size,color,solid)
				return part(name,v((a+b)/2+offset*s,height,z-4),size,color,stone,solid,CFrame.lookAt(Vector3.zero,dir))
			end
			if not gap then
				along("Boundary",36,14,v(1,32,dir.Magnitude+1),"26324A",true).Transparency=1
				along("Cliff",49,14,v(15,45,dir.Magnitude+22),"253455",false)
			end
			if (15-z)%16==0 and not gap then
				local dark=z< -470
				local pos=v(a+s*36,3,z)
				part("Geode",pos,v(19,rng:NextInteger(16,37),25),if dark then "3D3057" else "354365",stone,false,angle(z,13*s),ball)
				if (15-z)%32==0 then tree(a+s*30,z,rng:NextNumber(0.92,1.3),dark) end
			end
		end
	end
	arch(0,9,"B3BDCC")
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
		local seal=part("Seal",v(nx,8,gate),v(15,16,0.6),if dark then "D857EE" else "36DAD7",glow,true)
		seal.Transparency=0.74
		run.gates[i]=seal
		for _,s in {-1,1} do
			local outside=r.x+36*s
			local inner=nx+8*s
			wall(v((inner+outside)/2,13,gate),v(math.abs(inner-outside),30,3))
			for j=1,3 do
				local x=inner+(outside-inner)*(j-0.5)/3
				part("Rampart",v(x,4,gate),v(math.abs(inner-outside)/3+0.5,13+j%2*5,9),"485267",stone,false,angle(0,s*j*4))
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
				part("Ruin",p+v(0,j,0),v(3,2*j,3),"8B938A",stone,false,angle(14,j*4))
				part("Lichen",p+v(0,j*2,0),v(3.3,0.6,3.4),"739453",grass)
			end
			gem(v(r.x+s*21,2,z+17),if dark then "EF539C" else "59FDF5",1.3)
		end
		if r.cave then cave(i,r) end
		for d=prevZ,gate,-4 do
			local function trail(at)
				local t=math.clamp((prevZ-at)/(prevZ-gate),0,1)
				local ox=if i>1 then def.rooms[i-1].gate else 0
				return center(def,at)+ox*(1-t)^4+r.gate*t^4+6*math.sin(t*2*math.pi)
			end
			local x=trail(d)
			local slope=(trail(d-1)-trail(d+1))/2
			for _,s in {-1,1} do
				part("Paver",v(x+s*2.4,-0.2,d),v(4.6,0.55,3.9*math.sqrt(1+slope*slope)),if dark then "625971" else "858C7E",stone,false,angle(-math.deg(math.atan(slope))+rng:NextInteger(-5,5),0))
				if rng:NextNumber()<0.42 then continue end
				local edge=v(x+s*rng:NextInteger(7,15),0,d)
				for j=-1,1 do
					part("Fern",edge+v(0.45*j,0.55,0),v(0.62,2.5-math.abs(j)*0.55,0.31),
						if dark then "528087" elseif j==0 then "94C64F" else "478445",grass,false,angle(d,-42*j),Enum.PartType.Ball)
				end
				if rng:NextNumber()<0.3 then mushroom(edge+v(1,0,1),if dark then "FE729A" else "FFAF68") end
			end
		end
		prevX,prevZ=nx,gate-4
	end
	local finish=gem(v(prevX,3,prevZ-6),"FFDD75",2)
	return finish
end
return build
