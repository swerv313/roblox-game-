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
	local tau=math.pi*2
	local function art(name,p,k,angle,color)
		local a=add(name,p,if typeof(k)=="number" then Vector3.one*k else k,color or "FFFFFF",stone,angle,true)
		a.Transparency=1
		return a
	end
	local function proxy(a,offset,size,color,mat,decor)
		local f=add("Fallback",a.Position-r.origin+offset,size,color,mat,nil,decor)
		f.Parent=a
		return f
	end
	local function slab(p,size,tone,angle)
		local a=art("Ashlar",p,size,angle,tone or "E6F2F8")
		a.Transparency,a.CanCollide,a.CanQuery=0,true,true
		return a
	end
	local function line(p,q,w,color)
		return add("Inlay",(p+q)/2,v(w,w,(p-q).Magnitude+.03),color or "43F9F0",neon,cf(p,q).Rotation,true)
	end
	local function rune(p,k)
		for _,s in {-1,1} do
			local a=p+v(1.7*s*k,0,0)
			for _,t in {-1,1} do
				line(a,p+v(0,3*t*k,0),.17*k)
				line(p+v(0,2*t*k,0),p+v(s*k,3*t*k,0),.13*k)
			end
		end
		add("Eye",p,v(.94,.94,.25)*k,"88FFF8",neon,rot(0,0,.785),true)
	end
	local function pillar(p,k)
		local a=art("Stele",p,k)
		proxy(a,v(0,8,0)*k,v(4.6,16,4.6)*k,"526172")
		proxy(a,v(0,15,0)*k,v(6,1.6,6)*k,"798375")
		art("Ivyfall",p+v(1,16,2.8)*k,k*.68)
	end
	local function arch(p,k)
		for _,s in {-1,1} do pillar(p+v(9*k*s,0,0),k) end
		local a=art("Archivolt",p+v(0,15*k,0),k)
		proxy(a,v(0,1,0)*k,v(18,2,4)*k,"64727B")
	end
	local function knight(p,k,s)
		slab(p+v(0,1.5,0),v(12*k,3,9*k))
		local a=art("Warden",p+v(0,3,0),k,rot(0,-s*.23,0))
		proxy(a,v(0,7,0)*k,v(7,14,6)*k,"657181")
		proxy(a,v(0,16,0)*k,v(4,4,4)*k,"829396")
		proxy(a,v(0,16,2)*k,v(3,.35,.3)*k,"70EFF4",neon,true)
		proxy(a,v(0,5,4)*k,v(1,10,1)*k,"ABB4B4")
	end
	local function torch(p)
		slab(p+v(0,1.65,0),v(3,3.3,3))
		add("Bronze",p+v(0,3.6,0),v(.7,3.8,3.8),"623E2D",Enum.Material.Metal,rot(0,0,1.571)).Shape=Enum.PartType.Cylinder
		local a=lamp(p+v(0,4.15,0),"FFB33A")
		a.Shape=Enum.PartType.Ball
		local f=Instance.new("Fire",a)
		f.Size,f.Heat=4,5
		a.PointLight.Range,a.PointLight.Brightness=18,1.8
	end
	local function banner(p,red)
		add("Silk",p,v(6,16,.25),if red then "682548" else "125368",Enum.Material.Fabric,nil,true)
		local c="FFC980"
		local q=p+v(0,0,.19)
		line(q-v(0,4,0),q+v(0,4,0),.23,c)
		for _,s in {-1,1} do
			line(q+v(s*2.9,-8,0),q+v(s*2.9,8,0),.11,c)
			for j=-1,1 do
				local a=q+v(0,2*j-1,0)
				line(a,a+v(s*1.85,1.6,0),.16,c)
				line(a+v(s*1.85,1.6,0),a+v(s*1.85,2.5,0),.12,c)
			end
		end
	end
	local function pool(p,s,h)
		add("Lagoon",p-v(0,.32,0),v(20,.9,48),"159CAE",Enum.Material.Ice)
		local q=p+v(s*7,0,0)
		for _,t in {-1,1} do
			art("Ivyfall",q+v(-s*3,h,10*t),1.6,rot(0,-s*1.57,0))
			for j=1,3 do
				local b=q+v(-s*j*2,0,t*(9+j*3))
				slab(b,v(6,3+j,6),"587584",rot(.21,.5,.1))
				art("FernBank",b+v(0,(3+j)*.43,0),1.15)
			end
		end
		local spray=add("Spray",q+v(-2*s,h,0),v(1,.2,16),"FFFFFF",stone,nil,true)
		spray.Transparency=1
		local drops=Instance.new("ParticleEmitter",spray)
		drops.Texture="rbxasset://textures/particles/smoke_main.dds"
		drops.EmissionDirection=Enum.NormalId.Bottom
		drops.Speed=NumberRange.new(19,23)
		drops.Lifetime=NumberRange.new(h/23,h/20)
		drops.Rate=27
		drops.Size=NumberSequence.new(2,4)
		drops.Transparency=NumberSequence.new(.72,1)
		drops.Color=ColorSequence.new(Color3.fromHex("ADF2FF"))
		add("Lip",q+v(4*s,h*.5,0),v(7,h,23),"394D5C")
		for j=-5,5 do
			local a=add("Cascade",q+v(-s*rng:NextNumber(0,1),h/2,1.55*j),v(1,h,1.54),if j%3==0 then "A8E8FF" else "5CB7DD",Enum.Material.Ice,rot(0,0,-s*.046),true)
			a.Transparency=.22
			add("Surf",q+v(-2*s,.5,1.55*j),v(4,rng:NextNumber(1,3),3),"B2E9F4",Enum.Material.Ice,nil,true).Shape=Enum.PartType.Ball
		end
		local a=lamp(q+v(-3*s,1,0))
		local mist=Instance.new("Smoke",a)
		mist.Size,mist.Opacity,mist.RiseVelocity=13,.24,3
		mist.Color=Color3.fromHex("A4DDFC")
	end
	local function seal(p,radius,sky)
		local function pt(t)
			return p+v(math.cos(t),if sky then math.sin(t) else 0,if sky then 0 else math.sin(t))*radius
		end
		for j=1,48 do
			if sky and j%8==0 then continue end
			local a,b=pt((j-1)*tau/48),pt(j*tau/48)
			if sky then
				add("Crown",(a+b)/2,v(3.9,4,(b-a).Magnitude-.07),"45576A",stone,cf(a,b).Rotation)
				a+=v(0,0,2.05)
				b+=v(0,0,2.05)
			end
			line(a,b,if sky then .42 else .23)
			if j%6==0 then line(a,p+(a-p)*.87,.35) end
		end
	end
	-- Slice on every stair edge. All adjacent footprints share a seam.
	bound(v(0,97,-645),v(260,2,1330))
	bound(v(0,48,18),v(250,96,2))
	bound(v(0,48,-1306),v(250,96,2))
	local z=17
	while z> -1305 do
		local y=rules.floorAt(def,z-.5)
		local n=1
		while n<7 and rules.floorAt(def,z-n-.5)==y do n+=1 end
		local mid=z-n*.5
		local x=rules.center(def,mid)
		local wide=mid< -1110
		local w=if wide then 66 else 52
		add("Foundation",v(x,y-5,mid),v(146,10,n),"445D42",moss)
		local walk=rules.path(def,mid)
		local width=if wide then 60 else 34
		if mid< -1240 then width=22 end
		local stair=n<=2
		local size=if stair then 1 else 3
		for col=1,size do
			local px=walk+(col-(size+1)/2)*width/size
			slab(v(px,y-.31,mid),v(width/size-.035,.94,n-.025),if rng:NextNumber()<.4 then "879BAB" else "A4B5BF")
		end
		for _,s in {-1,1} do
			bound(v(x+s*(w+4),48,mid),v(8,96,n+.1))
		end
		z-=n
	end
	-- A second skyline behind the playable walls gives depth through the arches.
	for j=0,53 do
		local depth=-24*j
		local y=rules.floorAt(def,depth)
		local w=if depth< -1100 then 66 else 52
		for _,s in {-1,1} do
			local q=v(rules.center(def,depth)+s*w,y,depth)
			local h=rng:NextNumber(20,43)
			add("Crag",q+v(s*10,h/2-8,0),v(26,h+16,36),"37485B",stone,rot(.09,.13,.12*s))
			art("Ivyfall",q+v(-s*4,h,0),2.4)
			local k=rng:NextNumber(1.1,1.9)
			if depth< -1200 and depth> -1270 then continue end
			if depth< -1160 then k=2.17 end
			local base=q+v(-s*6,0,0)
			art("Rootstock",base,k,nil,"513738")
			add("Heartwood",base+v(0,12,0),v(4,25,4),"513738",Enum.Material.Wood)
			for t=1,3 do
				local a=art("Bower",base+v((t-2)*18,25*k+6*t,-t*3),v(36,19,35),nil,if t==3 then "BAE4BE" else "F4FFDA")
				proxy(a,Vector3.zero,v(34,19,34),"26624B",moss,true).Shape=Enum.PartType.Ball
			end
			art("FernBank",q-v(s*17,0,0),1.65)
			art("FernBank",q-v(s*26,0,9),1)
		end
	end
	r.glyphs={}
	arch(v(rules.path(def,-15),0,-15),1.45)
	for i,room in def.rooms do
		local p=v(room.x,def.terraces[i],room.z)
		local boss=i==6
		local g=p+v(room.gate,if boss then 14 else 0,-rules.gateDepth(def,i))
		arch(g,1.35)
		local gate=add("Ward",g+v(0,11,0),v(20,22,1),"137E94",neon)
		gate.Transparency=.68
		for j=-3,3 do
			line(g+v(j*2.5,0,.55),g+v(j*2.5,22,.55),.095,"46CADA").Parent=gate
		end
		bound(g+v(0,65,0),v(20,87,1)).Parent=gate
		r.gates[i]=gate
		for _,s in {-1,1} do
			local wing=g+v(45*s,0,0)
			bound(wing,v(70,160,5))
			add("Rampart",wing+v(0,3,0),v(70,17,5),"48596A")
			add("Green cornice",wing+v(0,12,0),v(70,1,6),"718A39",moss)
			for j=1,2 do
				arch(g+v(s*(12+18*j),12,0),1)
				art("Ivyfall",g+v(s*(12+16*j),12,3),1.5)
			end
			rune(g+v(12.15*s,10,3.75),1.2)
			torch(g+v(12*s,0,7))
			if not boss then
				banner(g+v(s*21,13,3.2),i==5)
				torch(p+v(s*16,0,32))
				pillar(p+v(s*23,0,24),1.2)
				rune(p+v(s*23,10,27.4),1)
				if i==1 or i==3 then knight(p+v(23*s,0,-19),1.16,s) end
			end
			if i~=4 then
				pool(p+v((if boss then 52 else 39)*s,0,3),s,if boss then 39 else 26)
			end
			local q=p+v((if boss then 43 else 28)*s,0,14)
			for j=-1,1 do
				add("Prism",q+v(j*1.5,2,0),v(1.4,7-math.abs(j)*2,1.4),"2BDAEB",neon,rot(.12,.78,-.46*j)).Shape=Enum.PartType.Block
			end
			art("FernBank",q+v(0,0,2),1.2)
			if i==3 then table.insert(r.glyphs,lamp(p+v(17*s,2,9),"FFA860")) end
		end
		if i==2 then
			for _,s in {-1,1} do
				for j=1,3 do
					local q=p+v(30*s,0,33-22*j)
					pillar(q,1.2)
					art("Ivyfall",q+v(-3*s,17,0),1.6)
					if j<3 then art("Archivolt",q+v(0,18,-11),1.22,rot(0,1.571,0)) end
				end
			end
		end
		if i==2 or i==3 then
			seal(p+v(0,.28,0),14,false)
			arch(p+v(0,0,38),1.96)
		end
		if i==3 then table.insert(r.glyphs,lamp(p+v(0,2,-22),"FFA860")) end
		if i==4 then
			add("Collapsed nave",p+v(0,7,0),v(14,14,34),"424854")
			slab(p+v(-18,10,0),v(24,3,32))
			add("Vault wall",p+v(-29,5,0),v(3,10,32),"475365")
			for _,s in {-1,1} do
				for j=1,18 do
					slab(p+v(-11,j*.32,s*(42.25-1.5*j)),v(8,j*.64,1.5))
				end
				slab(p+v(-16,13,s*8),v(1,3,16))
				lamp(p+v(-23,3,14*s),"FFBE60")
				art("Ivyfall",p+v(-22,11,s*16),.6)
			end
			r.cache=add("Reliquary",p+v(-22,1.5,0),v(5,3,3),"8E6438",Enum.Material.Wood)
			add("Latch",p+v(-22,2,1.55),v(1,1,.3),"FFD483",neon).Parent=r.cache
		end
		if boss then
			-- Crown silhouette and a taller grove beyond the rear boundary.
			for j=-5,5 do
				local base=p+v(15*j,0,-110-7*math.cos(j*5))
				art("Rootstock",base,2.5,nil,"443337")
				for n=1,2 do
					local a=art("Bower",base+v(8*n,47+16*n+9*math.cos(j*4),0),v(45,31,45),nil,"BFDCC4")
					proxy(a,Vector3.zero,v(41,29,41),"22614B",moss,true).Shape=Enum.PartType.Ball
				end
			end
			r.altar=lamp(p+v(0,1.8,20),"8F71EF")
			seal(p+v(0,.28,0),22,false)
			seal(p+v(0,.29,0),18,false)
			for j=1,8 do
				local t=j*tau/8
				line(p+v(12*math.cos(t),.29,12*math.sin(t)),p+v(6*math.cos(t+.393),.29,6*math.sin(t+.393)),.41)
				line(p+v(12*math.cos(t),.29,12*math.sin(t)),p+v(6*math.cos(t-.393),.29,6*math.sin(t-.393)),.41)
			end
			for j=1,26 do
				local h=14*j/26
				slab(p+v(0,h/2,-24-(j-.5)*24/26),v(25,h,24/26))
			end
			add("Dais",p+v(0,6.9,-69),v(146,14.2,42),"475865")
			slab(p+v(0,15,-53),v(10,2,8))
			slab(p+v(0,30,-58),v(13,32,4))
			rune(p+v(0,36,-55.85),2.68)
			seal(p+v(0,38,-62),24,true)
			for _,s in {-1,1} do
				banner(p+v(26*s,33,-44),true)
				arch(p+v(42*s,14,-65),1.64)
				for j=1,4 do
					local q=p+v(s*(14+7*j),14,-47)
					art("Ivyfall",q,1.25)
					art("FernBank",q-v(0,0,2),1.3)
					slab(q+v(0,-7,-.3),v(6.9,13,2),"647C89")
				end
				for j=0,6 do
					local q=p+v(13.6*s,2*j,-24-3.95*j)
					slab(q+v(0,.65,0),v(2.2,3,4.1),"879DA9")
					art("FernBank",q+v(2*s,.6,0),.75)
				end
				knight(p+v(36*s,0,-30),1.96,s)
				slab(p+v(5*s,17,-52),v(2,6,9))
				pillar(p+v(20*s,14,-54),1.6)
				rune(p+v(20*s,30,-49.4),1.5)
				torch(p+v(15*s,14,-51))
				torch(p+v(15*s,0,-24))
				pillar(p+v(40*s,0,30),2.25)
				banner(p+v(40*s,21,36.5),true)
				torch(p+v(31*s,0,29))
			end
			return lamp(p+v(0,17,-80),"FFCF66")
		end
	end
end
