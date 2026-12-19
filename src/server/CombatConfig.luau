--!strict
-- Numeric design targets for the courtyard only. Range is measured in studs.
local function kit(style: string, reach: number, crit: number, ability: string)
	return {style=style,reach=reach,crit=crit,ability=ability}
end
return {
	weapons={
		cleaver=kit("Cleave",12,.15,"Burst"), longbow=kit("Focus",55,.21,"Spark"),
		runestaff=kit("Focus",44,.16,"Burst"), sentinelBlade=kit("Sabre",13,.24,"Spark"),
		colossus=kit("Cleave",16,.18,"Burst"),
		thorn=kit("Sabre",11,0.21,"Burst"), reed=kit("Sabre",9,0.12,"Spark"), flint=kit("Sabre",10,0.16,"Spark"),
		ash=kit("Cleave",12,0.09,"Burst"), vale=kit("Fang",7,0.25,"Spark"),
		rain=kit("Focus",40,0.14,"Burst"), mist=kit("Fang",8,0.27,"Spark"),
		tide=kit("Cleave",13,0.1,"Burst"), veil=kit("Fang",8,0.30,"Spark"),
		gale=kit("Focus",45,0.16,"Burst"), sun=kit("Cleave",14,0.14,"Burst"),
		rose=kit("Sabre",11,0.22,"Spark"), sky=kit("Focus",50,0.2,"Burst"),
	},
	actions={
		Sabre={shape="arc",dot=0.37,limit=2,mult=1},
		Fang={shape="arc",dot=0.56,limit=1,mult=1},
		Cleave={shape="arc",dot=0.08,limit=3,mult=1},
		Focus={shape="bolt",dot=0.974,limit=1,mult=1},
		Spark={shape="bolt",dot=0.965,limit=1,mult=1.65,range=36,cooldown=4},
		Burst={shape="ring",dot=-1,limit=4,mult=1.4,range=15,cooldown=5},
	},
	enemies={
		dummy={name="Practice post",kind="dummy",health=200,defence=0,respawn=2},
		slime={name="Dewdrop slime",kind="slime",health=42,defence=0,detect=18,leash=25,
			speed=6,reach=5,windup=0.65,recover=1.2,damage=12,respawn=7,
			xp=22,gold=8,essence=1,drops={{id="rain",chance=0.25},{id="vale",chance=0.15}}},
		warden={name="Cinder sentry",kind="warden",health=95,defence=10,detect=21,leash=27,
			speed=8,reach=6,windup=0.85,recover=1.1,damage=21,respawn=10,
			xp=42,gold=18,essence=3,drops={{id="ash",chance=0.25},{id="mist",chance=0.2},{id="gale",chance=0.05}}},
	},
	-- Positions on the level, open courtyard floor.
	spawns={{"dummy",0,-13},{"dummy",19,-30},{"slime",-24,10},{"slime",24,10},{"warden",0,35}},
	tickSeconds=0.1, sanctuary=9, maxHeight=8, contribution=0.1, creditSeconds=15,
}
