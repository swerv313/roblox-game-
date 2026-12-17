-- Each instance owns its geometry, barriers and interaction points.
local v,cf,rgb=Vector3.new,CFrame.new,Color3.fromHex
local stone,grass,wood,glow=Enum.Material.Slate,Enum.Material.Grass,Enum.Material.Wood,Enum.Material.Neon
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
	local function tree(x,z,k,dark)
		local p=v(x,0,z)
		part("Oak",p+v(0,10,0)*k,v(5,23,5)*k,"533841",wood,false,angle(z,6))
		for _,s in {-1,1} do
			part("Limb",p+v(4*s,15,0)*k,v(3,13,3)*k,"604044",wood,false,angle(15,-42*s))
			part("Root",p+v(3*s,1,0)*k,v(7,2,3)*k,"614441",wood,false,angle(z,26*s))
		end
		local colors=if dark then {"224353","245657","483F66","673D64"} else {"156052","248264","529A54","83B654"}
		for i=1,4 do
			part("Crown",p+v(7*math.sin(i*4),18+i*2,5*math.cos(i*4))*k,v(17,10,16)*k,colors[i],grass,false,angle(z+i*38,9*i-21),Enum.PartType.Ball)
		end
	end
	local function mushroom(p,h)
		part("Stem",p+v(0,0.48,0),v(0.32,1,0.32),"FFE1BD",wood)
		part("Cap",p+v(0,1,0),v(1.48,0.72,1.48),h,glow,false,nil,Enum.PartType.Ball)
	end
	local function cave(i,r)
		local s,z=r.cave,r.z
		local function at(x,y,d) return v(s*x,y,z+d) end
		part("Grotto",at(53,-1,0),v(36,2,27),"354450",stone,true)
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
		for x=25,65,5 do
			mushroom(at(x,0,-5+math.sin(x)*2),"69F5F9")
			if x>=35 then part("Ivy",at(x,10,-6),v(0.6,7,0.5),"488456",grass,false,angle(0,x%14)) end
		end
		for _,d in {-6,6} do gem(at(63,2,d),"9C78FF",1.6) end
		if not run.plan[i].cache then return end
		local p=at(61,0,0)
		local chest=part("Cache",p+v(0,1,0),v(3,2,4),"914627",wood)
		part("Lid",p+v(0,2.1,0),v(3.2,0.6,4.2),"FFC04E",Enum.Material.Metal)
		for _,d in {-1.5,1.5} do part("Band",p+v(0,1.2,d),v(3.25,2.4,0.25),"FFBE55",Enum.Material.Metal) end
		gem(p+v(-1.6*s,1.5,0),"FFE680",0.5)
		run.chests[i]=chest
	end
	local last=def.rooms[#def.rooms].z-64
	part("Forest floor",v(0,-1,last/2+8),v(74,2.08,16-last),"30644E",grass,true)
	for _,z in {15,last} do
		wall(v(0,15,z),v(78,36,1))
		for x=-36,36,9 do tree(x,z,1,z<0) end
	end
	for _,side in {-1,1} do
		wall(v(side*36,15,6),v(1,34,36))
		wall(v(side*36,15,last+8),v(1,34,20))
	end
	arch(0,9,"B3BDCC")
	local prevX,prevZ=0,8
	for i,r in def.rooms do
		local dark=i>=3
		local z=r.z
		local gate=z-43
		local nx=if def.rooms[i+1] then (r.x+def.rooms[i+1].x)/2 else r.x
		arch(nx,gate,if dark then "736482" else "BCC4BB")
		local seal=part("Seal",v(nx,8,gate),v(15,16,0.6),if dark then "D857EE" else "36DAD7",glow,true)
		seal.Transparency=0.74
		run.gates[i]=seal
		for _,s in {-1,1} do
			local outside=36*s
			local inner=nx+8*s
			wall(v((inner+outside)/2,13,gate),v(math.abs(inner-outside),30,3))
			for j=1,3 do
				local x=inner+(outside-inner)*(j-0.5)/3
				part("Rampart",v(x,4,gate),v(11,13+j%2*5,9),"485267",stone,false,angle(0,s*j*4))
				part("Moss",v(x,10+j%2*2.5,gate),v(12,2,10),if dark then "384B5F" else "427054",grass)
			end
			local gap=if r.cave==s then 13 else 0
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
			local air=part("Fireflies",v(s*16,3,z),v(22,6,75),"FFFFFF")
			air.Transparency=1
			motes.Parent=air
			for _,d in {-1,1} do
				wall(v(s*36,15,z+d*(51+gap)/2),v(1,34,51-gap+0.1))
			end
			for d=-48,48,12 do
				if gap>0 and math.abs(d)<15 then continue end
				local pos=v(s*rng:NextInteger(34,39),3,z+d)
				part("Crag",pos,v(17,rng:NextInteger(15,33),19),if dark then "3A3A54" else "556379",stone,false,angle(d,11*s),Enum.PartType.Ball)
				tree(s*rng:NextInteger(26,33),z+d,rng:NextNumber(0.8,1.5),dark)
			end
			for j=1,3 do
				local p=v(s*(20+j),0,z+14+j*5)
				part("Ruin",p+v(0,j,0),v(3,2*j,3),"8B938A",stone,false,angle(14,j*4))
				part("Lichen",p+v(0,j*2,0),v(3.3,0.6,3.4),"739453",grass)
			end
			gem(v(s*21,2,z+17),if dark then "EF539C" else "59FDF5",1.3)
		end
		if r.cave then cave(i,r) end
		for d=prevZ,gate,-4 do
			local a=(prevZ-d)/(prevZ-gate)
			local x=prevX+(nx-prevX)*a+math.sin(a*math.pi)*r.x
			for _,s in {-1,1} do
				part("Paver",v(x+s*2.4,-0.2,d),v(4.55,0.55,3.79),if dark then "625971" else "858C7E",stone,false,angle(rng:NextInteger(-8,8),0))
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
