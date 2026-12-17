# Phase 02 · Combat prototype report

**Ready for owner testing · 17 December 2026.** Shared RNG DUNGEON, Team Create version 9, Development mode. No public publish. The [standalone build](../releases/phase-02/DungeonRNG-Phase02.rbxlx) uses Memory. [Manual tests](TESTING.md) · [Balance](BALANCE.md) · [Schema](DATA_SCHEMA.md) · [Architecture](ARCHITECTURE.md)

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

## Limits and sign-off

Extended soak, device input, sound and animation quality still need manual review. Direct pursuit assumes a flat open arena. Movement checks limit abrupt position changes but do not provide comprehensive movement anti-cheat. The prototype has no advanced navigation, dungeon, class tree or raid. **Phase 03 stays on hold until the owner approves.**
