-- Solo area trial. Defeating its sentinel never unlocks the next dungeon.
return {
	id="forestEntrance", name="Forgotten Forest", area="Forest Entrance", difficulty="Easy",
	level=1, partySize=1, themes={"Sunlit","Mystical","Twilight"},
	rooms={
		{x=-30,z=-80,gate=12,min=3,max=4,pool={"slime"}},
		{x=42,z=-240,gate=-12,reinforce=2,min=3,max=4,pool={"slime","spore"},cave=1},
		{x=-40,z=-400,gate=12,min=3,max=4,pool={"spore","slime"},shrine=-1},
		{x=39,z=-560,gate=-12,min=4,max=5,pool={"slime","spore"},cave=-1},
		{x=-42,z=-720,gate=12,reinforce=2,min=4,max=5,pool={"spore","slime"},cave=1},
		{x=30,z=-880,gate=0,min=1,max=1,pool={"sentinel"}},
	},
	enemies={
		slime={name="Forest Slime",kind="slime",health=92,defence=2,respawn=0,speed=8,reach=6,windup=0.8,recover=1.65,damage=11,detect=41,leash=70},
		spore={name="Spore Bloom",kind="spore",health=88,defence=3,respawn=0,speed=6,reach=31,windup=1.15,recover=2.1,damage=14,detect=44,leash=71,radius=6},
		scout={name="Goblin Scout",kind="scout",health=125,defence=6,respawn=0,speed=11,reach=7,windup=0.7,recover=1.25,damage=14,detect=42,leash=74},
		sentinel={name="Briar Sentinel",kind="sentinel",health=860,defence=9,respawn=0,speed=12,reach=14,windup=1.22,recover=1.05,damage=26,detect=52,leash=78,radius=8,
			enrage=.5,castRange=43,haste=.86,restScale=.74,followWindup=.94,flank=11},
		carrier={name="Treasure Carrier",kind="carrier",health=60,defence=0,respawn=0,speed=10},
	},
	scoutChance=0.18,carrierChance=0.15,escapeSeconds=20,
	rewards={
		chest={kind="cache",gold=18,essence=3,xp=8,drops={{id="thorn",chance=0.02}}},
		carrier={kind="bonus",gold=32,essence=5,xp=14,drops={{id="mist",chance=0.12}}},
		exit={kind="area",arena=1,gold=40,essence=6,xp=65,guaranteed=true,
			drops={{id="ash",chance=.50},{id="vale",chance=.25},{id="rain",chance=.20},{id="tide",chance=.05}}},
	},
}
