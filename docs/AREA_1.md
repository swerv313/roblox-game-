# Forest Entrance · Six-clearing test

[Download the standalone Memory build](../releases/phase-03/DungeonRNG-Phase03.rbxlx). This revision is staged for RNG DUNGEON. Team Create 15 was still in use during testing.

## Playtest feedback and changes

The owner finished the four-clearing build in 1:17 without opening a cache. The run paid 65 XP, 40 Gold and 6 Essence and the Development HUD confirmed Saved. Admin covered the Forest button at the exact same coordinates. The new design separates the buttons and replaces the portal with an expedition table.

The trail now spans 933 studs of forward travel with alternating bends and six gates. Turquoise and violet tree crowns, lantern blossoms, drifting winged lights, crystals and fog frame the trail. Zoom is limited to 15 studs inside. Wind and water textures replace the percussion and chime loop. Follow blue lights to an entrance rune, then explore beyond the roots. Two of three caves contain loot, one guarded. A Moonwell requires interaction after clearing the third group. A Briar Sentinel ends the area. It is separate from the future Ancient Forest Guardian. See [balance](BALANCE.md) for mechanics and odds.

## Tests and limits

Rojo, Luau compilation, source parity and all existing local regression suites passed. The forest suite ran 4,500 counted checks across 500 plans plus route continuity, Scout boundary, drop and persistence assertions. A detached Studio server harness built the map and exercised six stages, reinforcements, shrine, three rune doors, guard locks, repeat claims, exit and cleanup using simulated kills, interactions and rewards. It did not change the live playtest or save data. Actual player traversal, timing, visuals, mix, camera and performance still need live verification. Independent-server profile contention remains outstanding. No changes to class systems, base character art, vault or full dungeon progression.

## Studio checklist

1. Open the Memory build and press F5. Verify no errors. On a creator account in the shared place, check that Admin and Forest sit beside each other at desktop and compact sizes.
2. Equip a weapon. Open Forest from the button and again from the map table. Enter once and try zooming all the way out. Inspect the horizon from the start, bends, caves and last arch.
3. Time a blind run and record weapon, level, duration and damage. Check trees, fairy movement, ambient audio, visibility of danger circles and natural route cues. Confirm simply holding forward cannot reach the end.
4. Dodge slimes and Spore Blooms. The latter should warn at the original target location. Check reinforcements in clearings two and five. Goblin Scouts and carriers can both be absent.
5. Find three side paths. Touch the blue entrance rune and verify the curtain opens. Try a guarded chest before and after the guard dies. Check exactly two caches and one payout per chest. A 2% drop is optional.
6. Clear stage three and awaken the blue Moonwell. Verify the gate stays shut beforehand. Defeat the Sentinel, check the attack change under 45%, then use the trailstone.
7. Confirm 40 Gold, 6 Essence and 65 XP plus any optional rewards. There is no guaranteed weapon on exit. Verify camera, lighting and sound restore. Try leaving, dying and retrying.
8. In Development after installation, verify rewards survive restart. Test real devices, multiplayer isolation and independent-server contention separately. Keep Area 2 on hold.

## Historical four-clearing report



- Rojo build, all Luau compilation, generated script parity, startup harness, 15 protocol, 83 Phase 01, 61 simulated persistence and 52 combat checks passed. Tuning and 200,000 seeded draws passed.
- Forest tests passed 3,500 checks across 500 layouts plus the 2% boundary, luck isolation, one-time receipt, Memory reopen, discovery and combat kit checks.
- Studio Development client and server started cleanly. Repeated entry, forged finish and wrong exit token did not create another session or grant a clear. Valid leave removed the folder. Retry and simulated death removed the session with zero new rewards.
- Automated movement and normal attack remotes using a ranged weapon cleared the first layout in 1:15 with 14 defeats and no caves. Exit paid 65 XP, 40 Gold and 6 Essence. After adding reinforcements a second run visited all caves, defeated 19 enemies and opened both chests in 1:46. It earned 81 XP, 76 Gold, 12 Essence and one randomly rolled Thornblade. Both tests affected the Studio Development profile. A fresh Play confirmed the sword, 156 Gold, 23 Essence, bag 9/30 and level 4 with 16/120 XP. No forced drop or profile reset.
- After final foliage and firefly edits, rebuilt and reran suites, checked Studio startup and forest entry visually and verified installed source. A full clear was tested before the final art edits. Audio players loaded. Listening quality, beginner pace and real devices need owner testing. The automated run knew the route and was faster than the intended 3–5 minutes. Carrier variants, all lighting variants and simultaneous independent-server profile contention remain unverified. Do not infer multiplayer acceptance from this solo test.

