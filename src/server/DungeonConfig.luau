-- Area preview only. No dungeon clear or difficulty unlock from this route.
return {
	id="forestEntrance", name="Forgotten Forest", area="Forest Entrance", difficulty="Easy",
	level=1, partySize=1, themes={"Sunlit","Mystical","Twilight"},
	rooms={
		{x=-9,z=-62,min=2,max=3,pool={"slime"},cave=-1},
		{x=11,z=-164,reinforce=2,min=3,max=4,pool={"slime","scout"},cave=1},
		{x=-10,z=-266,min=3,max=4,pool={"scout","slime"},cave=-1},
		{x=8,z=-368,reinforce=3,min=4,max=5,pool={"scout","slime"}},
	},
	enemies={
		slime={name="Forest Slime",kind="slime",health=65,defence=0,respawn=0,speed=5,reach=5,windup=1,recover=2,damage=5,detect=36,leash=73},
		scout={name="Goblin Scout",kind="scout",health=83,defence=4,respawn=0,speed=8,reach=6,windup=0.85,recover=1.8,damage=7,detect=40,leash=74},
		carrier={name="Treasure Carrier",kind="carrier",health=38,defence=0,respawn=0,speed=9},
	},
	carrierChance=0.15,escapeSeconds=20,
	rewards={
		chest={kind="cache",gold=18,essence=3,xp=8,drops={{id="thorn",chance=0.02}}},
		carrier={kind="bonus",gold=32,essence=5,xp=14,drops={{id="mist",chance=0.12}}},
		exit={kind="area",gold=40,essence=6,xp=65},
	},
}
