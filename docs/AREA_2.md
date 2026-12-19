# World 1 · Into the Forest
## Arena 2 · Overgrown Ruins

Shared RNG DUNGEON, Team Create 37, Development. The standalone release starts in Memory. Arena 3 is unavailable pending owner design and playtest feedback.

Use **Next Arena** on a successful Forest Entrance result, or **Forest → Ruins → Enter ruins** after unlocking it. Retry starts the same arena. Lobby closes the result. A completed arena always pays its own reward. There is no extra payout for clearing several consecutively. No achievement has been introduced.

### Progression and loot

The existing PlayerDataService v3 profile stores clearedArena as the highest cleared arena. The server updates this field in the same transaction as the exit receipt. Old profiles with a retained GUID followed by an exit receipt suffix receive Forest Entrance credit. Without that evidence, complete Arena 1 once. The server checks eligibility on every entry. The two arenas use the same profile, inventory and save separation.

Provisional Arena 2 clear rewards are 65 Gold, 10 Essence, 100 XP subject to level caps and one weapon. Optional chamber rewards are independent. A full bag keeps guaranteed gear in a Clear stack. These five weapons do not enter normal rolls.

| Weapon | Type | Chance |
|---|---|---:|
| Ruined Cleaver | Axe | 15% |
| Forgotten Longbow | Bow | 8% |
| Runebound Staff | Staff | 5% |
| Sentinel's Blade | Sword | 2% |
| Ancient Colossus | Greatsword | 0.5% |
| Standard weapons | Existing pool subset | 69.5% |

### Terraces and throne · version 37

The server builds the route from the six room centers and heights in RuinsConfig. The instance starts 180 studs above the lobby plane. Two-stud treads join 10, 4, 20, 12, 24 and 32 stud terraces. A separate staircase rises 14 studs to the throne. Follow either side of the seat to the rear gate.

Run `blender --background --factory-startup --python-exit-code 1 --python ruins_kit.py -- ../../outputs` from the project root with the output directory available. Keep ruins_render.lua and the generated src/client/RuinsArt.luau together. Blender supplies seven reusable mesh designs. Roblox assembles the environment and adds the existing Twistwood, lighting, gates, particles and collisions. Clients without mesh support use simpler geometry.

### Verification

- Version 37 passed compilation, Rojo build parity and local regression suites. The isolated Studio run passed awakening, rejected premature dispel during descent, slam, shield, summon and one exit payment. Geometry checked six gates closed and open, the ceiling, 1,312 side casts and 1,252 floor and riser samples. These tests use scripted inputs.
- Live Development checks covered entry, mesh rendering and camera inspection of the gateway and throne. The camera inspection did not spawn the boss. A complete human run, visual check of the moving boss, mobile performance, multiplayer and clear time remain open for this revision.

### Prior verification · version 34

- Rojo, Luau compilation, build parity and local regression suites passed. tests/ruins.luau covers 10,000 evenly spaced rolls, receipt replay, unlock persistence in Memory and the absence of streak payouts.
- The Development client loaded the existing unlock after a restart. The first live wave fell to ordinary combat inputs. Crossing its open gate spawned two archers, two guardians and a crawler. The live test ended in the second encounter.
- tests/ruins_run.studio.lua uses a cloned service with simulated entry, inputs, kills and rewards. All six waves advanced. Projectiles, temple locks, shockwave, shield, rejected early dispel, summons and one payout passed. This does not test player skill or actual saved Arena 2 gear.
- tests/ruins_geometry.studio.lua checked the ceiling, 1,282 side rays, six seals before and after opening and interaction anchors. Run both Studio scripts separately in Edit mode.
- Still pending a full player run, touch/controller checks, a real Arena 2 reward and restart, and difficulty and timing feedback. Creature visuals and attack effects are prototypes.

### Owner checklist

1. Complete Forest Entrance. Check Next Arena, Retry and Lobby. Use Next Arena. Re-enter from the lobby independently on another attempt.
2. At Forgotten Gateway check that three armoured Guardians block the seal. Walk the stair edges and inspect the road at each open ward for offsets, flicker and missing tiles. Test high jumps along the edge and check for clipping.
3. In Sunken Courtyard sidestep arrows, make the crawler chase you and check sight lines beneath the collapsed aqueduct.
4. In Temple of Runes activate all three amber runes during combat. Confirm neither runes alone nor kills alone open the seal.
5. At Collapsed Sanctuary compare the upper stairs and lower routes. Search under the gallery for the reliquary. A Stone Mimic may appear (12%). If so, defeat it and interact again. Confirm a second claim fails.
6. In Corrupted Chamber compare damage near the Keeper before and after killing it. Other enemies within 28 studs take 40% less damage while protected.
7. At Sentinel's Throne pause outside 57 studs. Approach and watch for a single rise, then six strides down the stairs. Confirm the boss resists damage until landing and cannot be dispelled during descent. Jump the expanding wave, dodge the barrage and defeat summoned guardians. At 70% health try the central rune early. Destroy all three crystals, verify the shield persists, then activate the rune. Check quicker attacks below 35%.
8. Climb the stairs, go around the throne and use the golden trailstone. Confirm one weapon and no extra completion bonus. Retry, leave early and rejoin. Verify the prior item and unlock persisted and leaving gave no clear gear.
9. Report total time, equipped weapon, level, deaths, unclear objectives, blocked paths, frame drops and whether the combat felt distinct. Initial timing target is 4–6 minutes.
