-- World 1, second arena. All positions relative to the player's run.
local function unit(name,kind,hp,armor,speed,reach,power,windup,recover)
	return {name=name,kind=kind,health=hp,defence=armor,speed=speed,reach=reach,
		damage=power,windup=windup,recover=recover,detect=53,leash=84,respawn=0}
end
local function room(name,x,z,gate,wave)
	return {name=name,x=x,z=z,gate=gate,wave=wave}
end
return {
	terraces={10,4,20,12,24,32},throneGate=72,id="overgrownRuins",area="Overgrown Ruins",level=1,themes={"Twilight"},
	rooms={
		room("Forgotten Gateway",-28,-116,10,{"guard","guard","guard"}),
		room("Sunken Courtyard",42,-336,-10,{"archer","guard","guard","archer","crawler"}),
		room("Temple of Runes",-41,-556,10,{"spirit","guard","crawler","spirit"}),
		room("Collapsed Sanctuary",38,-776,-10,{"crawler","archer","guard","crawler","crawler"}),
		room("Corrupted Chamber",-43,-996,10,{"keeper","guard","spirit","guard","archer","crawler"}),
		room("Sentinel's Throne",28,-1216,0,{"boss"}),
	},
	enemies={
		guard=unit("Ruined Guardian","guard",186,36,6,8,20,1.08,1.6),
		archer=unit("Ancient Archer","archer",116,5,7,37,16,.85,1.6),
		spirit=unit("Corrupted Spirit","spirit",135,6,8,33,17,1.1,1.95),
		crawler=unit("Vine Crawler","crawler",92,2,16,6,11,.54,1.5),
		keeper=unit("Rune Keeper","keeper",156,9,5,23,12,1.2,2.2),
		mimic=unit("Stone Mimic","mimic",196,10,12,7,17,.75,1.5),
		boss=unit("Ruined Sentinel","ruined",1550,21,7,14,26,1.45,2),
		shard=unit("Barrier Crystal","crystal",95,0,0,0,0,0,0),
		add=unit("Guardian Shard","add",84,12,9,6,12,.85,1.6),
	},
	mimicChance=.12,shieldAt=.7,overload=.35,keeperRange=28,
	rewards={
		chest={kind="cache",gold=28,essence=5,xp=14,drops={{id="mist",chance=.12}}},
		exit={kind="area",arena=2,guaranteed=true,gold=65,essence=10,xp=100,drops={
			{id="cleaver",chance=.15},{id="longbow",chance=.08},{id="runestaff",chance=.05},
			{id="sentinelBlade",chance=.02},{id="colossus",chance=.005},
			{id="ash",chance=.25},{id="vale",chance=.20},{id="rain",chance=.17},{id="tide",chance=.075},
		}},
	},
}
