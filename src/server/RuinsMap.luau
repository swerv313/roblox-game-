-- Night terraces and a twin-encounter processional bridge.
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
	local function sigil(p)
		local a=art("Oathstone",p,1)
		proxy(a,v(0,2.91,0),v(3.8,5.82,1.38),"3B4252")
		proxy(a,v(0,.4,0),v(4.7,.8,2.7),"455063")
		local core=add("Attunement",p+v(0,3.5,0),v(.3,.3,.3),"FFB136",neon,nil,true)
		local light=Instance.new("PointLight",core)
		light.Range,light.Color,light.Brightness=13,Color3.fromHex("FFAC32"),2
		for _,side in {-1,1} do
			local q=p+v(0,3.55,side*.78)
			local function stroke(a,b)
				line(q+a,q+b,.22,"FFAD2A").Parent=core
			end
			stroke(v(0,-2,0),v(0,2,0))
			for _,s in {-1,1} do
				stroke(v(0,1.9,0),v(1.25*s,.41,0))
				stroke(v(0,-.92,0),v(1.25*s,.41,0))
				stroke(v(1.25*s,-.4,0),v(1.25*s,-1.65,0))
			end
		end
		table.insert(r.glyphs,core)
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
		local yaw=rot(0,-s*(if k>3 then math.pi/2 else .23),0)
		local a=art("Warden",p+v(0,3,0),k,yaw)
		proxy(a,v(0,7,0)*k,v(7,14,6)*k,"657181").CFrame=a.CFrame*cf(0,7*k,0)
		local head=art("WatchHelm",p+v(0,3,0),k,yaw)
		proxy(head,v(0,16,0)*k,v(3.2,3.5,3.3)*k,"526777").Shape=Enum.PartType.Ball
		for _,eye in {-1,1} do
			local slit=add("Judgement",p,v(1.25,.13,.16)*k,"68FDF2",neon,nil,true)
			slit.CFrame=head.CFrame*cf(v(.83*eye,15.6,2.1)*k)*rot(0,0,.17*eye)
			slit.Parent=head
		end
		proxy(a,yaw:VectorToWorldSpace(v(0,5,3.6)*k),v(1,10,1)*k,"ABB4B4")
	end
	local function torch(p)
		local cage=art("Vigil",p,1)
		proxy(cage,v(0,1.52,0),v(2.38,3.04,2.38),"414254")
		proxy(cage,v(0,3.38,0),v(3.3,.72,3.3),"875338",Enum.Material.Metal)
		local a=lamp(p+v(0,4.09,0),"FFAC55")
		a.Shape,a.Size=Enum.PartType.Ball,v(1.36,1.62,1.36)
		local f=Instance.new("Fire",a)
		f.Size,f.Heat=3.1,3
		f.Color,f.SecondaryColor=Color3.fromHex("FFBA61"),Color3.fromHex("EB5322")
		a.PointLight.Range,a.PointLight.Brightness=15,2.6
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
		a.PointLight.Range=33
		a.PointLight.Brightness=3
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
	for j=-4,4 do
		local q=v(15*j,0,24+math.cos(j)*2)
		add("Entrance bluff",q+v(0,12,0),v(19,35+8*math.cos(j),15),"344656",stone,rot(.1,.18,.06))
		art("Ivyfall",q+v(0,26,-10),2.8,rot(0,math.pi,0))
		art("Bower",q+v(0,35,0),v(34,24,30))
	end
	for _,side in {-1,1} do
		add("Ravine backdrop",v(28+side*121,23,-935),v(9,118,520),"243551")
		add("Court backdrop",v(28+side*86,46,-1225),v(10,115,169),"283654")
	end
	add("Court wall",v(28,55,-1316),v(190,108,12),"273552")
	add("Southern bank",v(28,2,-705),v(222,45,13),"303F57")
	local z=17
	while z> -1305 do
		local y=rules.floorAt(def,z-.5)
		local n=1
		while n<7 and z-n~=-712 and z-n~=-1148 and rules.floorAt(def,z-n-.5)==y do n+=1 end
		local mid=z-n*.5
		local x=rules.center(def,mid)
		local wide=mid< -1110
		local w=if wide then 66 else 52
		local bridge=mid< -712 and mid> -1148
		if bridge then
			x=28
			w=19
			add("Viaduct",v(x,y-2,mid),v(40,4,n),"3C495D")
			for _,s in {-1,1} do
				local rail=v(x+19*s,y,mid)
				add("Parapet",rail+v(0,1.36,0),v(2,2.72,n),"4C586B")
				slab(rail+v(0,2.91,0),v(2.54,.5,n-.05),"7E9BA4")
			end
		else
			add("Foundation",v(x,y-5,mid),v(146,10,n),"304D42",Enum.Material.LeafyGrass)
		end
		local walk=rules.path(def,mid)
		local width=if bridge then 37 elseif wide then 60 else 34
		if bridge then walk=28 end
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
	-- Stone backing follows the bend behind the playable boundary. Overlap each
	-- segment so the shift to the much wider ravine never reveals the void.
	for _,s in {-1,1} do
		for z=-668,-708,-8 do
			local mid=z-4
			local p=v(rules.center(def,mid)+s*60,0,mid)
			local y=rules.floorAt(def,mid)
			local rise=26+4*math.cos(mid*.18+s)
			local dir=v(rules.center(def,z-8)-rules.center(def,z),0,-8)
			local frame=cf(Vector3.zero,dir)
			add("Bridge return",p+v(0,(y+rise-9)/2,0),v(15,y+rise+9,dir.Magnitude+7),"35485A",stone,frame)
			add("Moss coping",p+v(0,y+rise,0),v(16,1.3,dir.Magnitude+7.5),"486845",moss,frame)
			local facing=frame*rot(0,-s*math.pi/2,0)
			local lip=p+frame*v(-s*8,y+rise,0)
			local length=1.65+.64*math.cos(z*.4+s)
			art("Ivyfall",lip+facing*v(0,-2.95*length,.1),v(1.48,length,.77),facing,"C8E59C")
			for _,j in {-1,1} do
				local trail=length*(if j==s then 1.52 else .74)
				art("Ivyfall",lip+facing*v(j*2.75,-3.12*trail,.33),v(.38,trail,.51),facing*rot(0,0,.066*j),"9CBC72")
			end
			art("FernBank",lip+facing*v(0,.1,-1),1.12,facing)
		end
	end
	-- A second skyline behind the playable walls gives depth through the arches.
	for j=0,53 do
		local depth=-24*j
		local y=rules.floorAt(def,depth)
		local w=if depth< -1100 then 66 else 52
		for _,s in {-1,1} do
			local crossing=depth<=-696 and depth>=-1152
			local q=v((if crossing then 28 else rules.center(def,depth))+s*(if crossing then 108 else w),y,depth)
			local h=rng:NextNumber(20,43)
			if crossing then add("Ravine",q+v(s*8,-35,0),v(30,78,34),"273958") end
			add("Crag",q+v(s*10,h/2-8,0),v(26,h+16,36),"37485B",stone,rot(.09,.13,.12*s))
			-- Attach weathering to the exposed face in its own tilted frame.
			local cliff=cf(q+v(s*10,h/2-8,0))*rot(.09,.13,.12*s)
			local face=cliff.Rotation*rot(0,-s*math.pi/2,0)
			local ledge=cliff*v(-s*13,h*.12,4*math.sin(j))
			add("Moss ledge",ledge,v(12,1.15,2.8),"405D39",moss,face)
			art("FernBank",ledge+face*v(0,.42,.1),.87,face)
			for strand=-1,1 do
				local k=.72+.34*math.sin(j*2+strand*4+s)
				art("Ivyfall",ledge+face*v(strand*3.7,-2.65*k,1.24),k,face,"83AB68")
			end
			art("Ivyfall",cliff*v(-s*13,h/2+3,-5),1.76,face)
			local k=rng:NextNumber(1.1,1.9)
			local wet=false
			for i,room in def.rooms do
				if (i<4 or i==6) and math.abs(depth-room.z-3)<32 then wet=true end
			end
			if wet or (crossing and math.abs(depth+1148)<26) then continue end
			if depth< -1160 then k=2.17 end
			-- Root the skyline on the crest. The former ground-level anchors were
			-- inside the crags, including the tall ravine walls beside the bridge.
			local crest=50+3*math.sin(j*1.7)
			local base=q+v(s*(if crossing then -5 else 3),crest,0)
			local shoulder=rot(0,.035*math.sin(j),0)
			local width=if crossing then 27 else 32
			add("Grove shelf",base-v(-s*2,(crest-h+9)/2,0),v(width,crest-h+9,28),"364957",stone,shoulder)
			add("Grove moss",base-v(-s*2,.45,0),v(width+.4,.92,28.4),"446449",moss,shoulder)
			local lip=base+shoulder*v(s*(2-width/2),0,3*math.cos(j))
			art("Ivyfall",lip,2.6,rot(0,-s*math.pi/2,0))
			add("Ridge outcrop",lip+v(s*2,-11,0),v(10,19,18),"37485B",stone,rot(.12,.24,-s*.17))
			local tree=art("Rootstock",base,k,nil,"513738")
			local trunk=add("Heartwood",base+v(0,9*k,0),v(7.6*k,19*k,7.6*k),"513738",Enum.Material.Wood)
			trunk.Name="Bough"
			trunk.Parent=tree
			if not crossing then
				-- Twistwood's seven radial roots use Blender +Y as Roblox -Z.
				for j=0,6 do
					local angle=rot(0,j*tau/7+1.57+.08,0)
					local root=bound(base+angle:VectorToWorldSpace(v(0,1.1,4.6)*k),v(2.55,2.65,4.6)*k,angle*rot(.48,0,0))
					root.Name="Buttress"
					local endLength=9+j%3
					bound(base+angle:VectorToWorldSpace(v(0,.14,(endLength+6)/2)*k),v(1.15,1,endLength-6)*k,angle)
				end
			end
			for t=1,3 do
				local a=art("Bower",base+v((t-2)*18,25*k+6*t,-t*3),v(36,19,35),nil,if t==3 then "BAE4BE" else "F4FFDA")
				proxy(a,Vector3.zero,v(34,19,34),"26624B",moss,true).Shape=Enum.PartType.Ball
			end
			-- Soft foliage is clustered on waterfall rocks and crystal beds only.
		end
	end
	-- The causeway begins after the bend and ends at the double doors.
	for _,side in {-1,1} do
		for _,edge in {-712,-1148} do
			bound(v(28+side*53,48,edge),v(70,96,2))
			slab(v(28+side*53,rules.floorAt(def,edge)+2,edge),v(70,4,4))
		end
	end
	add("Midnight lake",v(28,-13,-930),v(241,2,456),"165779",Enum.Material.Ice)
	add("Deep glow",v(28,-12.05,-930),v(240,.18,455),"114464",neon,nil,true).Transparency=.48
	for j=0,16 do
		local z0=-718-j*26
		local h=rules.floorAt(def,z0)
		local q=v(28,h,z0)
		if j%3==1 and rules.floorAt(def,z0-10)==rules.floorAt(def,z0+10) then seal(q+v(0,.28,0),9,false) end
		for _,s in {-1,1} do
			local foot=q+v(18*s,0,0)
			add("Pier",foot-v(0,h/2+7,0),v(6,h+14,6),"34445E")
			torch(foot)
			art("Ivyfall",foot+v(2.8*s,2,0),1.1,rot(0,s*1.57,0))
			if j<16 then
				art("Archivolt",foot+v(0,-21,-13),1.44,rot(0,1.57,0))
			end
			if j%2==0 and j<16 then
				local pole=foot+v(3*s,0,-6)
				add("Standard",pole+v(0,8,0),v(.5,20,.5),"A58548",Enum.Material.Metal)
				add("Crosspiece",pole+v(3*s,17,0),v(8,.5,.5),"B89D6C")
				banner(pole+v(3.4*s,9,0),true)
			end
			if j%3==0 then
				-- Leave room for the full 31-stud bastion and sword base past the rail.
				local b=q+v(55*s,-4,if j==0 then -24 else 0)
				add("Bastion",b-v(0,h/2+5,0),v(32,h+10,31),"39445E")
				knight(b,3.25,s)
				rune(b+v(0,-10,15.7),2)
				for k=-1,1 do art("Ivyfall",b+v(10*k,1,16),1.65) end
				local pivot=b+v(0,3,0)
				local glint=lamp(pivot+v(-s*8,11,15),"36DBE6")
				glint.PointLight.Range,glint.PointLight.Brightness=39,1.6
				glint.CanCollide=false
				glint.Transparency=1

			elseif j%3==1 then
				pool(v(28+78*s,-12,z0),s,51+h*.5)
			end
		end
	end
	for _,s in {-1,1} do
		add("Abutment",v(28+s*51,13,-1154),v(69,70,12),"253C4F")
		for j=1,3 do
			local q=v(28+s*(22+j*17),48,-1149)
			arch(q,.94)
			art("Ivyfall",q+v(0,0,3),2)
			if j==2 then pool(q+v(0,-60,4),s,60) end
		end
	end
	local door=v(28,48,-1148)
	arch(door,2.25)
	r.leaves={}
	for _,s in {-1,1} do
		local leaf=add("Seal door",door+v(8*s,17,0),v(16,34,2),"30274B",Enum.Material.Basalt)
		table.insert(r.leaves,leaf)
		for j=1,3 do
			local trim=add("Orichalcum",door+v(s*(j*5-3),17,1.1),v(.4,34,.4),"9163F8",neon,nil,true)
			trim.Parent=leaf
		end
		pillar(door+v(s*16,0,1),2.2)
		banner(door+v(23*s,23,9),true)
		torch(door+v(13*s,0,8))
		for j=1,4 do
			add("Amethyst",door+v(s*(12+j),4,5+j),v(2,6+j,2),"9D4EFF",neon,rot(0,.7,-.18*j*s))
		end
	end
	rune(door+v(0,42,1),2.8)
	bound(door+v(0,57,0),v(36,46,3))
	add("Tympanum",door+v(0,40,-2),v(39,14,3),"343755")
	r.glyphs={}
	arch(v(rules.path(def,-15),0,-15),1.45)
	for i,room in def.rooms do
		local p=v(room.x,def.terraces[i],room.z)
		local boss=i==6
		local g=p+v(room.gate,if boss then 14 else 0,-rules.gateDepth(def,i))
		local crossing=i==4 or i==5
		if not crossing then arch(g,1.35) end
		local gate=add("Ward",g+v(0,11,0),v(20,22,1),"137E94",neon)
		gate.Transparency=.68
		for j=0,11 do
			local t=j*tau/12
			local a=g+v(0,10,.6)
			line(a+v(math.sin(t)*8,math.cos(t)*8,0),a+v(math.sin(t+tau/12)*8,math.cos(t+tau/12)*8,0),.24,"67D9ED").Parent=gate
			line(a+v(math.sin(t)*6,math.cos(t)*6,0),a+v(math.sin(t+tau/3)*6,math.cos(t+tau/3)*6,0),.12,"A088FF").Parent=gate
		end
		bound(g+v(0,65,0),v(20,87,1)).Parent=gate
		r.gates[i]=gate
		if boss then add("Apse",g-v(0,-10,10),v(28,23,3),"2D3D57") end
		for _,s in {-1,1} do
			local wing=g+v(45*s,0,0)
			bound(wing,v(70,160,5))
			if crossing then
				pillar(g+v(13*s,0,0),1.3)
				rune(g+v(13*s,10,3.8),1.3)
				continue
			end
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
			art("FernBank",q+v(0,-.45,2),1.2)
			if i==3 then sigil(p+v(17*s,0,9)) end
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
			local approach=room.z+55
			arch(v(rules.path(def,approach),rules.floorAt(def,approach),approach),1.82)
		end
		if i==3 then sigil(p+v(0,0,-22)) end
		if i==3 then
			local q=p+v(-21,0,-34)
			pillar(q+v(-5,0,-2),.55)
			slab(q+v(0,.55,0),v(6,1,5))
			r.cache=add("Reliquary",q+v(0,2.1,0),v(4.6,2.25,3),"582D32",Enum.Material.Wood)
			local function detail(pos,size,color,mat,angle)
				add("Filigree",q+pos,size,color,mat,angle,true).Parent=r.cache
			end
			for j=-2,2 do
				local t=j*.56
				detail(v(0,3+math.cos(t),1.32*math.sin(t)),v(4.7,.46,.86),"773F33",Enum.Material.Wood,rot(t,0,0))
			end
			for _,s in {-1,1} do
				detail(v(1.7*s,2.6,0),v(.33,3.05,3.18),"C59142",Enum.Material.Metal)
			end
			detail(v(0,3,1.57),v(4.72,.28,.25),"E4B250",Enum.Material.Metal)
			detail(v(0,2.83,1.78),v(.73,.73,.29),"6FFFF4",neon,rot(0,0,.785))
		end
		if boss then
			-- Crown silhouette and a taller grove beyond the rear boundary.
			for j=-5,5 do
				local base=p+v(15*j,0,-132-7*math.cos(j*5))
				art("Rootstock",base,2.5,nil,"443337")
				for n=1,2 do
					local a=art("Bower",base+v(8*n,47+16*n+9*math.cos(j*4),0),v(45,31,45),nil,"BFDCC4")
					proxy(a,Vector3.zero,v(41,29,41),"22614B",moss,true).Shape=Enum.PartType.Ball
				end
			end
			r.altar=lamp(p+v(0,1.8,20),"8F71EF")
			slab(p+v(0,.48,20),v(4,.85,4),"5E508C")
			for _,s in {-1,1} do
				local q=p+v(0,2.35,20)
				line(q+v(0,-1.25,0),q+v(s*1.7,0,0),.16,"BD66FF")
				line(q+v(s*1.7,0,0),q+v(0,2,0),.16,"BD66FF")
			end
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
			r.seat={slab(p+v(0,15,-53),v(10,2,8))}
			table.insert(r.seat,slab(p+v(0,30,-58),v(13,32,4)))
			local centre=p+v(0,22,-62)
			r.beacon={}
			arch(p+v(0,14,-63),1.08)
			for j=0,31 do
				local function point(n)
					local t=n*tau/32
					return centre+v(7.5*math.sin(t),8*math.cos(t),0)
				end
				table.insert(r.beacon,line(point(j),point(j+1),.44,"463862"))
			end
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
					art("Ivyfall",q+v(1.2*s,2,0),.43,rot(0,s*1.57,0))
				end
				knight(p+v(36*s,0,-30),1.96,s)
				table.insert(r.seat,slab(p+v(5*s,17,-52),v(2,6,9)))
				pillar(p+v(20*s,14,-54),1.6)
				rune(p+v(20*s,30,-49.4),1.5)
				torch(p+v(15*s,14,-51))
				torch(p+v(15*s,0,-24))
				pillar(p+v(40*s,0,30),2.25)
				banner(p+v(40*s,21,36.5),true)
				torch(p+v(31*s,0,29))
			end
			local exit=add("Starfall",p+v(0,17,-61),v(12,8,8),"C6A5FF",neon,nil,true)
			exit.Transparency=1
			for j=1,4 do
				local disc=add("Veil",centre-v(0,0,j*.13),v(.22,16-j*1.4,15-j*1.32),if j%2==0 then "9863FF" else "624AD4",neon,rot(0,1.571,0),true)
				disc.Shape,disc.Transparency=Enum.PartType.Cylinder,1
				table.insert(r.beacon,disc)
			end
			return exit
		end
	end
end
