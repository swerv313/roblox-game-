# Phase 02 · Combat prototype report

**Ready for owner testing · 17 December 2026.** Shared RNG DUNGEON, Team Create version 12, Development mode. [Latest results](#version-12-retest) supersede the initial version 9 findings. No public publish. The [standalone build](../releases/phase-02/DungeonRNG-Phase02.rbxlx) uses Memory. [Manual tests](TESTING.md) · [Balance](BALANCE.md) · [Schema](DATA_SCHEMA.md) · [Architecture](ARCHITECTURE.md)

## What changed

- Equip any of the twelve items to use its saved power and speed, weapon reach, crit and skill. StatService recalculates on equip, respawn and level changes. Hand-mounted prototypes replace the back display. CombatClient adds HP, level, XP, damage, cooldown, range and crit beside the existing roll controls. Click to attack and press Q for Spark or Burst.
- CombatEffects layers a procedural shoulder swing on avatar motion. Arcs, magic bolts, expanding danger zones, spatial hit sounds and floating damage show the result. Gold CRIT text marks critical hits. These are prototype assets.
- CombatService and AbilityService enforce server authority. EnemyService runs two practice posts, two slimes and one sentry. Foes detect, pursue, telegraph, strike, recover and return home. Death removes the model and suppresses attacks until a new spawn. Player death clears credit and Roblox respawns the character with saved equipment.
- XP carries over at level-up. Gold, Essence, discoveries and new equipment share one validated profile update per eligible contributor. No client grant action exists. The original lease, autosave, retry, shutdown, admin tuning and environment selection remain in place. Storage envelope v1 now holds profile v3.
- Shared changes are confined to project scripts. Existing scene objects and the two teammate kits were preserved. The standalone floor and spawn were kept out of Team Create.

## Verification evidence

| Test | Result |
| --- | --- |
| Rojo and Luau | Built the place, compiled sources and tests, checked placement, source parity and anchored test parts. Passed. |
| Existing suites | 15 protocol checks, 83 Phase 01 checks, 200,000 seeded draws, tuning and simulated bootstrap/ownership passed. |
| Combat | 52 checks passed including stat changes, finite bounds, cooldowns, hit limits, contribution, drops, full inventory, XP carry and replay rejection. |
| Simulated persistence | 61 checks passed including v2 upgrade, contention, lost acknowledgment, saved drop, rejoin and replay. |
| Studio, temporary profile | Mouse and Q reduced a practice post from 200 to 179. Invalid requests and rapid repeats produced only one valid hit. An unarmed request left both posts at 200. Slime dealt damage, died and returned. Sentry killed the player. Respawn restored HP and retained progress. |
| Studio, roll and rewards | Rolled and equipped Tidebreaker. Basic changed from 8 damage every 0.71 s at 9 studs to 25 every 1.11 s at 13 studs. Burst and Cleave killed a slime. Observed a Vale Thorn drop. Three kills totaled 24 Gold, 3 Essence and level 2 with 6/80 XP, 105 max HP and 27 damage. |
| Shared Development | Compared v3 with the prior saved profile. All three item records, equipped Flint Edge, two rolls and both balances matched. Another restart confirmed v3 and the same counts, equipment and balances. Spark hit a post beyond melee range. No combat rewards were farmed on the owner's saved profile. |
| Delivery | Studio reported no unsaved edits. All mapped sources matched, using the shared Development override. |

## Solo save verification

**Development combat persistence passed on 17 December 2026 in shared version 9.** The first restart restored the autosaved 44 XP, 16 Gold, 2 Essence and two drops. After one more slime kill, Play stopped during Pending save. The next session loaded level 2, 6/80 XP, 24 Gold, 3 Essence, three rolls, three drops and seven unique items with Flint Edge still equipped. A third restart matched the entire profile under a new lease. Uncached Development reads and client snapshots agreed. Three distinct reward receipts remained. No direct writes or resets were used.

## Multiplayer restart and profile locking · Passed 17 December 2026

RNG DUNGEON version 9 ran in Studio Server & Clients with two test players and the real Development DataStore. Both clients received one reward and one progress update for their shared slime kill. An idle player received neither. A player who died after contributing received no payout. A cross-player equip attempt returned “Item not owned”. Friendly attacks caused no damage. The other player's GUI and server scripts were absent on each client.

| Test player | Level and XP | Gold | Essence | Inventory | Reward receipts |
| --- | --- | --- | --- | --- | --- |
| Player 1 | 2 · 28/80 | 32 | 4 | Reed Sabre equipped, Rainsteel in bag | 4 |
| Player 2 | 1 · 22/60 | 8 | 1 | Reed Sabre equipped | 1 |

1. Both clients matched uncached reads before shutdown. Exactly one receipt was common to the two profiles, matching the shared kill.
2. Ending the server and both clients released both leases. The complete saved profiles stayed identical.
3. A fresh server and two new clients acquired different leases. Each complete profile matched its own pre-shutdown record, including item IDs, stats, equipped UID, discoveries and receipts. Each client's private snapshot and visible HUD matched its own progression. Both characters could fight. No rollback or duplicate grant appeared.
4. A separate Studio process used the normal PlayerDataService and RobloxStore path to attempt a second claim on the same active Development key. It returned **locked** before and after restart. The contender had no ready profile and could neither roll nor collect rewards. The original lease, operation and revision remained unchanged. This checks competing profile services against live storage. It does not simulate two published servers logging in the same Roblox account.

## Stability, device and feedback tests · 17 December 2026

**Mixed result.** Shared RNG DUNGEON version 9, Studio Play, one client, Development. No game source changes. Uncached profile comparisons before and after matched. Temporary test objects were confined to Play. After stopping, all mapped sources and teammate kits matched the baseline. Default device, automatic quality, original landscape preference, closed simulation toolbar and controller emulator were restored.

### Stability

- A separate runtime EnemyService instance placed the five configured slots away from players. The harness applied lethal damage through AbilityService.strike, checked duplicate rejection, removed defeated models and stepped EnemyService at the configured cadence. Reward issuance was excluded. Twenty real-time rounds took about 3.5 minutes. All 100 replacements used fresh spawn IDs and returned at full HP with empty credit. Each completed round had five models and 70 descendants. No slot exceeded its model count.
- A fixed desktop repeat advanced the simulation clock for 100 more rounds, 500 replacements. Same structural checks passed. A separate live practice post took ten hits including one critical, respawned at 200 HP and gave no reward. Five live models remained, no transient combat parts persisted after cooldown, and Output showed no game script errors.
- **Watch memory.** Total Studio memory rose from 1,773.5 to 2,148.6 MB during the mixed device run. The fixed-view repeat started at 2,157.9 MB and ended at 2,179.0 MB after cleanup. Server Luau heap samples went from 298 to 258 KB over that repeat. Two later instance counts were both 63,083. These readings cannot establish a leak or rule one out. Direct connection counts were unavailable. Repeat in a fresh fixed-device session with an idle control before treating long-session memory as cleared.

### Device checks

Studio used Sensor orientation, CoreUISafeInsets, clipping enabled and FullscreenExtension. Tests used simulated input and viewports. Physical hardware, sustained mobile frame rate and real speaker output remain unverified.

| Environment | Observation |
| --- | --- |
| Desktop 1452 × 812 | Combat panel and cooldowns fit. Q while Inventory, Admin or chat had focus produced no attack. Profile can cover part of the gate sign. |
| iPhone 7 and Galaxy A16 landscape | Controls fit but the combat and roll panels obscure much of the central view. iPhone 7 simulated touch fired Burst for 25 damage. |
| iPhone 17 Pro | Landscape fits tightly. **Portrait fails layout review.** Rotate to portrait with the HUD open. The thumbstick region overlaps Inventory and the jump button covers Odds. A center tap did not open Inventory. Reserve the touch corners and retest. |
| iPad Pro M5 13-inch | Touch Basic registered, dealt 18 damage and started cooldown. Controls had more space than on phones. |
| PS5 and Xbox presets | Controller Emulator trigger and face-button actions produced attacks and cooldowns. Gamepad1 ButtonX confirmed. **Prompt issue** — combat still displays LMB and Q on controller and touch. Show device-appropriate prompts. |

### Visual and audio checks

The live post showed HP loss, recovery, cooldowns and defeat. Client previews exercised the procedural arm swing, gold arc, cyan bolt, red warning and area effect. Critical text was created, but was difficult to resolve in the short captures. Retest contrast and timing against the avatar. The small-screen camera obstruction above affects combat readability.

All four bundled sounds loaded, played and registered nonzero client PlaybackLoudness. Sampled peaks were 20 for the swing, 41 for magic, 52 for impact and 503 for the explosion. These are relative engine readings, not decibels. The explosion merits a mix review. Other system audio prevented an isolated listening assessment. Repeat with isolated game audio before signing off on subjective quality.

## Version 12 retest

17 December 2026 · Studio Play in RNG DUNGEON · Development · one client. Team Create returned save version 12. All five edited modules matched the tested source after save. No profile schema, reward, storage configuration or map changes. The downloadable place retains Memory mode.

- **Touch.** On simulated iPhone 17 Pro portrait, the roll panel ended 172 pixels above the bottom of the usable HUD. Inventory and Odds each opened and closed from a center touch. Attack and Skill reduced the post from 200 to 157 HP. Short landscape layouts on iPhone 7, iPhone 17 Pro and Galaxy A16 now put stats and attacks at the right and leave the camera center clear. iPad Pro M5 registered a basic touch attack.
- **Input.** Prompts switched between Attack / Skill, RT / X, R2 / Square and LMB / Q. Both Xbox and PS5 controller emulator pairs produced independent cooldowns and a combined 43 damage on a fresh post. Desktop prompts returned after emulation. Studio simulation and automatic quality settings were restored.
- **Effects.** A captured gold critical label remained readable beside the target. Damage labels follow projected world positions, stay opaque for 0.68 seconds and fade by 1.12 seconds. Each client module reuses at most 16 labels and disconnects its render listener when clear. A 50-hit preview left zero visible labels and zero transient parts. The live practice post returned with 200 HP and no reward.
- **Sound.** The explosion now uses positional audio. Burst volume fell from 0.18 to 0.035, defeat from 0.33 to 0.045 and swing rose from 0.22 to 0.40. Identical cues within 90 ms coalesce. A simultaneous burst and defeat produced one explosion. All four sound assets played. Raw PlaybackLoudness is not a measurement of final output level. Confirm subjective balance on speakers or headphones.
- **Stability.** Idle actors skip repeated transforms and HUD writes. Defeated slots release model, label closure and target references. A fixed desktop harness used the game modules and five isolated slots with no rewards. After ten warm-up rounds, three consecutive periods each ran 100 rounds with 104 simulated 0.1-second steps and 0.2 seconds of real wait per round. The middle period replaced all five actors each round. All 500 respawns passed health, identity, credit and count checks. Instance count remained 63,154 and the test folder held 70 descendants at each sample.

| Period | Studio total MB | Server Luau heap KB |
| --- | --- | --- |
| Idle | 2806.6 → 2810.6 | 294 → 201 |
| Respawns | 2810.6 → 2825.3 | 208 → 422 |
| Idle after respawns | 2825.3 → 2830.5 | 424 → 271 |

The final heap was below the warm-up value of 291 KB. Total Studio memory rose more during respawns than idle. This short test found no accumulating encounter instances, but cannot rule out longer-term growth. No game script errors appeared. Rojo build, source parity, Luau compilation, protocol, inventory, combat, persistence and tuning tests passed.

## Limits and sign-off

Physical hardware and subjective audio checks remain with the owner. Direct pursuit assumes a flat open arena. Movement checks limit abrupt position changes but do not provide comprehensive movement anti-cheat. The prototype has no advanced navigation, dungeon, class tree or raid. **Phase 03 stays on hold until the owner approves.**
