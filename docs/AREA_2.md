# World 1 · Into the Forest
## Arena 2 · Overgrown Ruins

Shared RNG DUNGEON, Team Create 41, Development. The standalone release starts in Memory. Arena 3 is unavailable pending owner design and playtest feedback.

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

### Night bridge and throne · version 41

The six terraces now sit 10, 4, 20, 24, 34 and 48 studs above the run origin. A 436-stud bridge connects the last two enemy waves to the throne. It replaces the gallery detour. Each wave still gates progress. The approach triggers a 13.4-second sequence. The server moves the character and controls combat, throne destruction and the exit. The client handles framing, sound, falling rocks and dust. VR keeps its own camera.

Run `blender --background --factory-startup --python-exit-code 1 --python ruins_kit.py -- ../../outputs` from the project root. The editable kit contains seven model designs. Hanging ivy shares the canopy mesh in the runtime pack. The renderer generates and reuses one stone and leaf texture atlas. Roblox assembles the map with Twistwood, built-in materials, lighting and collision proxies. Mesh-restricted clients use simpler shapes.

### Verification · version 41

- Rojo, compilation, local regression and source parity passed. Studio geometry checked six gates, 1,312 side casts, ceiling, 1,252 floor samples, 290 rail casts and root collision flags.
- The cloned Studio service passed simulated waves, early dispel rejection, hidden health, seat removal, barrier, summons, pillar activation and one payout.
- The live Studio client loaded the revised mesh set without budget warnings. The initial load sample showed 454 hidden backup pieces and zero visible backups. A staged boss replay using the actual encounter and client camera code showed hidden HUD and health during the sequence, then normal camera, free movement and visible health. The test did not grant rewards.
- The earlier owner run took 3:08 at 44 speed and 6× damage. A full human run after this update, normal-stat timing, audio quality, mobile performance, VR, multiplayer and persistence after the new exit remain unverified.

### Prior verification · version 34

- Rojo, Luau compilation, build parity and local regression suites passed. tests/ruins.luau covers 10,000 evenly spaced rolls, receipt replay, unlock persistence in Memory and the absence of streak payouts.
- The Development client loaded the existing unlock after a restart. The first live wave fell to ordinary combat inputs. Crossing its open gate spawned two archers, two guardians and a crawler. The live test ended in the second encounter.
- tests/ruins_run.studio.lua uses a cloned service with simulated entry, inputs, kills and rewards. All six waves advanced. Projectiles, temple locks, shockwave, shield, rejected early dispel, summons and one payout passed. This does not test player skill or actual saved Arena 2 gear.
- tests/ruins_geometry.studio.lua checked the ceiling, 1,282 side rays, six seals before and after opening and interaction anchors. Run both Studio scripts separately in Edit mode.
- Still pending a full player run, touch/controller checks, a real Arena 2 reward and restart, and difficulty and timing feedback. Creature visuals and attack effects are prototypes.

### Owner checklist

1. Complete Forest Entrance. Check Next Arena, Retry and Lobby. Use Next Arena. Re-enter from the lobby independently on another attempt.
2. At Forgotten Gateway check that three armoured Guardians block the seal. Walk the stair edges and inspect the road at each open ward for offsets, flicker and missing tiles. Test high jumps along the edge and check for clipping. Walk against roots and trunks. Look back at spawn, inspect shrubs on stairs and check knight helmets after backtracking.
3. In Sunken Courtyard sidestep arrows, make the crawler chase you and check sight lines beneath the collapsed aqueduct.
4. In Temple of Runes activate all three amber runes during combat. Confirm neither runes alone nor kills alone open the seal.
5. At Collapsed Sanctuary follow the bridge. Test both parapets and look for the gold-banded reliquary along the left rail. A Stone Mimic may appear (12%). If so, defeat it and interact again. Confirm a second claim fails.
6. In Corrupted Chamber compare damage near the Keeper before and after killing it. Other enemies within 28 studs take 40% less damage while protected.
7. Approach the final doors. Check the automatic walk, rumble, falling stones, slow rise and chair impact. Confirm the camera returns and health appears only after the descent. Confirm the boss resists damage until landing and cannot be dispelled during descent. Jump the expanding wave, dodge the barrage and defeat summoned guardians. At 70% health try the violet rune near the entry early. Destroy all three crystals, verify the shield persists, then activate the rune. Check quicker attacks below 35%.
8. After the last enemy falls, climb the stairs and interact with the illuminated pillar where the throne stood. Confirm one weapon and no extra completion bonus. Retry, leave early and rejoin. Verify the prior item and unlock persisted and leaving gave no clear gear.
9. Report total time, equipped weapon, level, deaths, unclear objectives, blocked paths, frame drops and whether the combat felt distinct. Initial timing target is 4–6 minutes.
