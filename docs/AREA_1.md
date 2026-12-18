# Forest Entrance · Six-clearing test

[Download the standalone Memory build](../releases/phase-03/DungeonRNG-Phase03.rbxlx). RNG DUNGEON · Team Create save 32 · Development. Owner retest pending.

## Version 32 exploration

The prior playtest confirmed Rainsteel saved in Development despite a full inventory. Earlier attempts ended near tall rocks. The old height check incorrectly treated an invalid movement sample as a lost character.

The new walls extend above the trees to a 96-stud ceiling. Cave mouths remain open below their lintels once unlocked. Locked seals have overhead barriers that disappear with the seal. An out-of-range position cannot trigger combat, prompts or progression and does not end the session or move the player.

Studio verified six layouts with high side rays every two studs, ceiling checks and all six locked and opened gate spans. In a live test, held positions at 22 and 35 studs near the reported rocks, a deliberately invalid 112-stud sample and return to ground retained the same avatar, forest and seal. Physics probes stayed inside the side wall, closed gate and ceiling. Local regression suites passed.

Player retest still needed. Climb the rocks at the first bend, jump toward the perimeter, then drop back to the path. Check the same enemies and health remain. Try a locked gate from above, clear that wave and cross normally. Check rune access, the cave roof and the golden trailstone reward.

## Version 31 playtest

Finish at the golden trailstone for one weapon in addition to the previous resources. Initial odds are Ash Longblade 50%, Vale Thorn 25%, Rainsteel 20%, Tidebreaker 5%. The optional chest keeps its separate 2% Thornblade chance.

- Push against trunks and roots, rocks, piers and bridge rails. Rotate the camera behind the obstacle and check it stays visible. Small foliage remains passable.
- Test both sides of the three caves before and after touching each rune. Look for daylight through seams and walk along the inside edge. Only the centre passage should open.
- Move into the Sentinel from different angles and check that its body blocks movement while melee hits and casts still connect.
- Finish with an open slot and a full bag. Check the item name on the results panel, equip it, rejoin and check the count. A repeated full-bag reward of the same type increments the Clear stack. Leaving early or dying pays no clear item.

Six isolated layouts passed tree and rock checks, 1,368 cave side casts, gate and lamp clearance checks, and pose checks. Live Studio entry showed six cave walls and no hidden meshes among 216 sampled Twistwood and Bluff0 instances. Local tests covered 10,000 clear samples, duplicate receipts and full-bag Memory reopen. A player-controlled clear, full-bag Development restart and camera sweep still need testing.

## Version 30 retest

Studio probes on seeds 1, 2, 7, 47, 92 and 115 checked six gate approaches, three cave corridors, 32 lanterns and five creature poses per layout. Live Development entry succeeded. A clone of a closed gate rose 7.27 studs by 0.55 seconds and disappeared with its 39 children. The live rune prompt and a complete run still need player testing. The Rojo build, compilation, local suites and build checks passed.

1. Walk into the bridge rails, trunks, large rocks, lamps, ruins and gate wings. Check both sides of bends. Small plants and decorative roots should yield. Try to bypass a closed gate.
2. Inspect both gate lamps, the bridge lamps and each cave mouth. Look for embedded lights or detached walls. Check again with meshes unavailable.
3. In clearings 2, 4 and 5 touch the rune. Watch the whole barrier lift over 1.15 seconds. Walk through the centre and back. Expect one quiet chest, one guarded chest and one crystal chamber in random order.
4. Dodge a slime lunge and bloom cast. If present, watch the scout strike and carrier run. Check that the Sentinel raises its arms, recovers and warns before each follow-up below half health. Verify 860 starting HP.
5. Finish, return to the lobby and enter again. Confirm closed barriers reset and rewards do not repeat for the same chest.

## Playtest feedback and changes

The owner finished the four-clearing build in 1:17 without opening a cache. The run paid 65 XP, 40 Gold and 6 Essence and the Development HUD confirmed Saved. Admin covered the Forest button at the exact same coordinates. The new design separates the buttons and replaces the portal with an expedition table.

The trail now spans 933 studs of forward travel with alternating bends and six gates. The trail opens between roots with a lantern bridge, spring, cascade and spray. Ivy, drifting wisps, blue mushrooms, violet seals and banners mark bends as the light shifts toward corruption. Zoom is limited to 15 studs inside. Wind and water textures replace the percussion and chime loop. Follow blue lights to an entrance rune, then explore beyond the roots. Two of three caves contain loot, one guarded. A Moonwell requires interaction after clearing the third group. A Briar Sentinel ends the area. It is separate from the future Ancient Forest Guardian. See [balance](BALANCE.md) for mechanics and odds.

## Owner playtest follow-up · Team Create save 27

The level 6 owner finished the Twilight trial in 4:14, with 23 defeated, zero caches, 79 XP, 72 Gold and 11 Essence. The player reached the back of the clearing two cave. Completed runs discard their random plans, so we cannot recover its exact contents. Any cave has a one-in-three chance to contain crystals only. Studio reproduced that layout with real chests and prompts in clearings four and five, and reproduced both guarded and quiet chests in clearing two. Touching a rune now reports the cave type. Studio logs the plan for diagnosis. Two chests per run and the independent 2% roll remain unchanged.

Tree positions now respect ruin and cave clearances. Nearby foliage between camera and character hides locally. Slime eyes and body use ellipsoids. The Sentinel has [new tuning and a telegraphed follow-up](BALANCE.md). No save changes.

Rojo, compilation, placement, source parity and local regression suites passed, including all six ordered cache selections. Studio measured at least 14 studs between tree and arcade bases on tested layouts. A temporary obstruction hid and restored on entry and retry. A detached server simulation with the real enemy service verified the slime body dimensions, pulse dodge, single hit in overlapping zones and a separately warned, dodgeable follow-up. This did not grant rewards. The save operation returned 27 and all 29 loaded editor sources matched with the Development override. The open editor still reported PlaceVersion 18.

### Retest in Studio

- Circle the first arch after the bridge, then tilt the camera down during combat. Check tree clearance, occlusion recovery and the slime eyes during movement.
- Compare the clearing two, four and five rune messages to Output and actual contents. Check the guardian lock and one payout per cache.
- Time the Sentinel with the level 6 Sabre. Record health lost and whether the second warning gives enough time to dodge. Repeat with ranged gear and on touch. Check the exit, retry and save state. A full post-change run remains outstanding.

## Blender scenery · Team Create 26

Follow the flagstones past the lantern bridge and waterfall. The second clearing has a cascade opposite its cave. The Moonwell has a stone ring and tree crest. Broken arcades line the fourth clearing. Look for the cave under a fringe of leaves in the fifth, then the tall arch and paired banners in the Sentinel court. The late forest shifts toward violet and rose. The six gates still open through combat and objectives.

Studio camera inspections covered the six clearings during iteration. These views did not advance a character through the encounters. On the final build a fresh Play loaded all seven scenery meshes and Twistwood. One run contained 3,096 non-colliding, non-queryable, non-touchable mesh instances. Six solid seals had removable trim. Entry, walking across the bridge, leaving, folder cleanup, restoration of ambient light and zoom, and repeat entry passed. All local suites and Rojo parity passed. Save returned version 26 and 29 script sources matched in the open editor with the Development override. The isolated release uses Memory.

Test the route at normal zoom and low graphics, inspect cave and gate clearance after unlocking, check boss telegraphs against the foliage, and measure frame pacing and memory across repeated runs on mobile. A full owner combat run, physical devices and independent-server profile contention remain open. No public publish.

## Shared Studio check · 18 December 2026

The earlier save operation returned version 22. The editor's loaded PlaceVersion still read 18. Verified all 28 script sources in the open editor with the shared Development override. No public publish. The isolated build retains Memory.

The Studio test entered from the lobby via the normal remote with a weapon equipped. Admin and Forest had separate desktop bounds. Zoom changed from 128 to 15. The character walked to the far bank. Leaving restored ambient light and zoom and removed the run folder. Fixed a double translation that detached branches from trunks and reduced lantern glare. The version 22 Play check used native trees because the Mesh & Image API was disabled. The custom Blender file reopened with 996 vertices and 1,936 triangles. A temporary Studio Edit test created the mesh. The owner enabled Mesh & Image APIs. Version 23 corrects the root offset and hides late-arriving fallback branches. In a fresh Twilight Studio Play test, all 71 custom trees loaded within 0.01 stud of their anchors. Entrance visuals, walking across the bridge and leaving passed. The full run still awaits owner review.

## Tests and limits

Rojo, Luau compilation, source parity and all existing local regression suites passed. The forest suite ran 4,500 counted checks across 500 plans plus route continuity, Scout boundary, drop and persistence assertions. A detached Studio server harness built the map and exercised six stages, reinforcements, shrine, three rune doors, guard locks, repeat claims, exit and cleanup using simulated kills, interactions and rewards. It did not change the live playtest or save data. Full traversal, timing, all lighting variants, audio mix, camera clearance and device performance need owner verification. Independent-server profile contention remains outstanding. No changes to class systems, base character art, vault or full dungeon progression.

## Studio checklist

1. Press F5 in shared RNG DUNGEON for Development, or use the Memory build for isolated testing. Verify no errors. On a creator account in the shared place, check that Admin and Forest sit beside each other at desktop and compact sizes.
2. Equip a weapon. Open Forest from the button and again from the map table. Enter once and try zooming all the way out. Inspect the horizon from the start, bends, caves and last arch.
3. Check the opening camera, waterfall, bridge stairs, roots and path at normal zoom. Time a blind run and record weapon, level, duration and damage. Check trees, fairy movement, ambient audio, visibility of danger circles and natural route cues. Confirm simply holding forward cannot reach the end.
4. Dodge slimes and Spore Blooms. The latter should warn at the original target location. Check reinforcements in clearings two and five. Goblin Scouts and carriers can both be absent.
5. Find three side paths. Touch the blue entrance rune and verify the curtain opens. Try a guarded chest before and after the guard dies. Check exactly two caches and one payout per chest. A 2% drop is optional.
6. Clear stage three and awaken the blue Moonwell. Verify the gate stays shut beforehand. Defeat the Sentinel, check the attack change at 50%, then use the trailstone.
7. Confirm 40 Gold, 6 Essence and 65 XP plus any optional rewards. Verify one guaranteed clear weapon. Verify camera, lighting and sound restore. Try leaving, dying and retrying.
8. In Development after installation, verify rewards survive restart. Test real devices, multiplayer isolation and independent-server contention separately. Keep Area 2 on hold.

## Historical four-clearing report



- Rojo build, all Luau compilation, generated script parity, startup harness, 15 protocol, 83 Phase 01, 61 simulated persistence and 52 combat checks passed. Tuning and 200,000 seeded draws passed.
- Forest tests passed 3,500 checks across 500 layouts plus the 2% boundary, luck isolation, one-time receipt, Memory reopen, discovery and combat kit checks.
- Studio Development client and server started cleanly. Repeated entry, forged finish and wrong exit token did not create another session or grant a clear. Valid leave removed the folder. Retry and simulated death removed the session with zero new rewards.
- Automated movement and normal attack remotes using a ranged weapon cleared the first layout in 1:15 with 14 defeats and no caves. Exit paid 65 XP, 40 Gold and 6 Essence. After adding reinforcements a second run visited all caves, defeated 19 enemies and opened both chests in 1:46. It earned 81 XP, 76 Gold, 12 Essence and one randomly rolled Thornblade. Both tests affected the Studio Development profile. A fresh Play confirmed the sword, 156 Gold, 23 Essence, bag 9/30 and level 4 with 16/120 XP. No forced drop or profile reset.
- After final foliage and firefly edits, rebuilt and reran suites, checked Studio startup and forest entry visually and verified installed source. A full clear was tested before the final art edits. Audio players loaded. Listening quality, beginner pace and real devices need owner testing. The automated run knew the route and was faster than the intended 3–5 minutes. Carrier variants, all lighting variants and simultaneous independent-server profile contention remain unverified. Do not infer multiplayer acceptance from this solo test.

