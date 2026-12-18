# Phase 03 · Area 1 only

[Forest Entrance implementation report and manual checklist](AREA_1.md). Cross-server simultaneous multiplayer profile conflicts remain outstanding.

# Phase 02 · Manual acceptance checklist

Use Play in RNG DUNGEON for permanent Development testing. Use the [Memory build](../releases/phase-02/DungeonRNG-Phase02.rbxlx) for destructive, repeated or malformed-input tests. Keep Production disabled. Record the build, device, number of clients, expected and actual results, and Output errors. Keep private keys and identifiers out of screenshots.

## Startup and equipment

- [ ] 1. Start Play with Output open. Confirm one client and server readiness message, correct storage mode, loaded profile, previous wallet, gear, roll count and equipped item. Check both teammate kits remain intact.
- [ ] 2. Open Odds, roll, inspect Inventory, equip and unequip. Confirm cooldown, bag count and displayed odds. Clicking UI must not attack. Check owner admin settings and non-owner denial.
- [ ] 3. Equip Reed Sabre at level 1. Look for 100 HP, 8 damage, 0.71 s, 9 range and 12% crit. Walk toward the practice post in the center lane. Aim at it and left-click. A normal strike leaves 192 HP. A critical leaves 186. Check arm motion, blade arc, impact sound and floating numbers.
- [ ] 4. Click rapidly. Check the countdown and server damage rate. Turn away or move past 9 studs. Misses should deal zero. After five quiet seconds the post heals. Destroy it and expect a replacement in two seconds with no loot.
- [ ] 5. Aim from roughly 20 studs and press Q. Spark should flash blue, hit once and cool down for four seconds. Beyond 36 studs it should miss. Try both posts, including the one on the right dais.
- [ ] 6. Compare a Fang, Cleave and Focus as available. Check the [tuning table](BALANCE.md), including narrower strikes, multi-target arcs, a ranged basic and the circular Burst. Swap weapons during cooldown. The previous timer must still apply.
- [x] 7. **Version 12 simulator retest passed.** [Simulator results and reproduction](PHASE_02.md). Recheck iPhone 17 Pro portrait for jump/Odds and movement/Inventory overlap. Verify device-specific prompts. Test RT and X on Xbox or R2 and Square on PS5 and both on-screen buttons on touch while facing a target. Verify chat, inventory and admin controls block unintended attacks. Check phone and desktop readability.

## Enemy lifecycle and rewards

- [ ] 8. Leave the nine-stud spawn sanctuary toward either slime at X ±24, Z 10. Check detection within 18 studs, pursuit, red windup, dodge by stepping out, damage when standing still and recovery between hits. Retreat to spawn and confirm return and full health.
- [ ] 9. Fight the sentry behind spawn at Z 35. Confirm its longer warning and stronger hit. Let it kill you. Verify respawn at safe HP with the same equipped weapon, inventory and progression. Attack again.
- [ ] 10. Kill an enemy during windup. Verify no post-death damage, one reward toast and one wallet change. Continue hitting the empty spot. Slime returns after 7 seconds and sentry after 10.
- [ ] 11. From level 1 and zero XP, defeat three slimes. Expect level 2, 6 XP, +24 Gold, +3 Essence before overflow, +5 max HP and +2 power. A random drop adds a distinct item without consuming a roll. Equip it and verify recalculation.
- [ ] 12. In Memory, set capacity to current bag size. Repeat kills until a drop converts to two extra Essence. Confirm no lost item, extra roll or overfill. Restore settings.
- [x] 13. **Respawn and cleanup checks passed.** [20 real-time rounds and 100 accelerated rounds](PHASE_02.md). [Fixed-device comparison completed](PHASE_02.md#version-12-retest). Monitor process memory over longer sessions. Repeat at least 20 spawn cycles. Check at most five active models, one per slot, no stale warnings, abandoned UI, growing connections or persistent effects. Watch Output and memory after cooldown.

## Authority and permanent saves

- [ ] 14. In Memory use Studio client tests to send malformed actions, extra arguments, invalid directions and rapid repeats. Try unequipped, dead, beyond reach and behind a collidable wall. Check server HP and wallet. No invalid hit or reward should apply.
- [x] 15. **Two-client combat and restart passed in Development on 17 December 2026.** [Results](PHASE_02.md). For a disposable combat repeat, start Server & Clients with two players in Memory. Both hit one enemy. Award once each to living contributors with at least 10% damage, a hit within 15 seconds and distance within 60 studs. Repeat with one idle, under threshold or dead. Only eligible players should gain. Check no friendly damage or private inventory, receipt or wallet leakage.
- [x] 16. **Real Development reward restart passed on 17 December 2026.** [Results](PHASE_02.md). Repeat after persistence changes. With a willing tester, record starting values, earn XP, currency and a drop, equip it, wait for Saved, stop and rejoin. Compare level, XP, wallet, bag, item stats, equipped item and rolls. Repeat with an immediate exit after a kill. Check no duplicate starter, replay or rollback.
- [x] 17. **Same-key Development session conflict, release and two-client restart passed on 17 December 2026.** [Method and scope](PHASE_02.md). In authorized Development test sessions contend for the same test profile while its first lease is active. Verify the second load is refused, with no attacks, grants or writes. Release the first, rejoin and confirm exactly one history. Two different user IDs do not test same-key contention. Never edit tokens or live keys. Compare both profiles before shutdown, after release and on a new server. Require new leases, unchanged item identities and receipts, and matching client balances.
- [x] 18. Recorded results in [the workload](../WORKLOAD.md) and [Phase 02 report](PHASE_02.md). Record pass/fail and any repro steps in the workload. Leave Phase 03 on hold for explicit owner approval.

---

# Phase 01.5 · Private development test

**Shared Studio verification passed.** [Results and repeat steps](DEV_VERIFICATION.md). The following guide is for a separate isolated test or independent reproduction. Do not repeat the disabled-access test in the shared experience.

## 1. Create an isolated experience

1. Download [DungeonRNG-Phase015.rbxlx](https://raw.githubusercontent.com/swerv313/roblox-game-/main/releases/phase-015/DungeonRNG-Phase015.rbxlx) or build using [README](../README.md). Use **File → Open from File** in Roblox Studio. Check the title before continuing.
2. With the local file open and Play stopped, choose **File → Publish to Roblox**. If prompted for a destination, choose **Create new experience**, never an existing place. Name it **Dungeon RNG – Persistence DEV**, choose your creator account and create it. If Studio offers **Publish to Roblox As…**, use the new experience option there. Do not overwrite the shared experience.
3. Verify in Creator Dashboard that access is **Private**. Keep it private. Reopen the newly created experience from Roblox in Studio. In the Edit command bar, run `print(game.GameId, game.PlaceId)`. The first number is the universe ID. It must be positive and different from the shared universe `10788700143`. A second place within the same universe shares its data stores.
4. In this private test experience only, open **File → Experience Settings → Security**. Turn on **Enable Studio Access to API Services**, click **Save**, then reopen the test place if needed. You do not need HTTP requests or an API key. Never enable Studio access on a live production universe for this test.
5. In Explorer open **ServerScriptService → DungeonServer → StorageConfig**. Change `mode = "Memory"` to `mode = "Development"`. For Studio testing leave both universe fields at zero. For a quicker first test you can change `autosaveSeconds` to 15 and keep `leaseSeconds` at 180. Save the private test edit. Stop and start Play after changing configuration.
6. Open **Output** and press **F5**. Expect **DEV · DATASTORE** and **Data loaded**. Loading may be brief. If you see **Data unavailable**, stop and check Output. Do not proceed as though a blank bag is a successful load.
7. If you also want to join the private test through the Roblox app, set `developmentUniverse` to the private test's numeric GameId and publish the updated code only to that same private test experience. Keep its audience private. This extra step is unnecessary for ordinary Studio Play.

[Roblox publishing guide](https://create.roblox.com/docs/production/publishing/publish-games-and-places) · [Roblox Studio data access](https://create.roblox.com/docs/cloud-services/data-stores)

## 2. Verify real saves

Use the same signed-in account and universe for every restart. Use single-player **Play**, since simulated multiplayer identities can differ. Do not use a real player's production data.

| # | Action | Expected evidence |
| --- | --- | --- |
| 1 | Start with an unused account in the private test universe. | Exactly one equipped Reed Sabre, 0 rolls and 1/30 items. Gold and essence start at zero. |
| 2 | Roll three times with cooldowns. Inspect and equip an item. Record its stats, rarity, bag size and roll count. | 3 rolls, 4 items and the selected item marked equipped. Pending save appears after a successful mutation. |
| 3 | Stay connected through one autosave interval plus network time. | Saving may flash briefly. **Saved** appears only after a confirmed operation. Never treat delayed or unavailable as success. |
| 4 | In Creator Hub for the private test, open Data Stores Manager if permitted. Inspect `DungeonRNG_Dev_Profiles`, key `User_<your numeric UserId>`. Read only. | Envelope contains profile version 3, matching item UIDs, equipped UID, stats, rarity, rolls, balances, settings, discoveries, starterClaimed and luck. Keep personal identifiers private. |
| 5 | Stop Play, close the session, then reopen and press Play. | Same items and equipped UID, stats and roll count. No second starter. Compare with the recorded evidence. |
| 6 | Unequip, roll once, then leave before the next periodic save. Rejoin. | New item and count persist. No weapon equipped. A fresh server is required to prove permanent storage. |
| 7 | Repeat Stop and Play three times without rolling. | Item count and UIDs remain unchanged. A clean release clears the session token. A new claim changes only session metadata. |
| 8 | Use two distinct accounts on the private experience if available. Leave one player while the other stays connected, then shut down normally. | The leaving player's state restores independently. The last player's state restores after shutdown. Neither client sees the other's private inventory. |
| 9 | Stop all tests, disable Studio API access on the private copy and start again in Development. Try Roll. | Data unavailable, no starter, no grant. Restore access, restart and verify the prior good record is intact. |
| 10 | Switch the private copy to Memory and restart. Roll, stop and restart. Then switch back to Development. | Memory clearly says Not saved and resets. The prior development record is unchanged. |
| 11 | Recheck the [admin panel](ADMIN.md) and original inventory flow. | Per-server overrides reset on restart. An owned item above a lowered cap is retained. Odds and item inspection still work. |

There is no public currency, luck or settings grant command. The automated fixtures exercise nonzero values and modified stats. Mark those live cases unverified if there is no legitimate way to change them. Do not modify keys to force tests.

## 3. Interpret failures and clean up

- **Save delayed** means a write is unconfirmed. Stay connected if possible. A service outage can outlast retries.
- **Data unavailable** means no safe profile. Stop the old session, wait for release or up to 180 seconds from its last renewal, and rejoin. Check the universe, mode and security settings. Never remove a lock manually, reset the key or replace data with defaults.
- A crash can lose changes since the last confirmed save. Do not deliberately crash a production server. Use the simulated fault suite for takeover tests.
- Keep the shared place on its agreed configuration, keep the test experience private and disable Studio API access when finished if no longer needed. Record mode, step, observed status, before/after values and failures. Redact player identifiers and tokens.
- Phase 02 requires the owner's confirmation of durable saves. A green simulator result is insufficient.

## 4. Environment controls

| StorageConfig.mode | Allowed execution | Storage |
| --- | --- | --- |
| Memory | Studio or server | Process-local only |
| Development | Published private test in Studio, or explicitly matched developmentUniverse outside Studio | DungeonRNG_Dev_Profiles |
| Production | Non-Studio only, explicitly matched positive productionUniverse, distinct from developmentUniverse | DungeonRNG_Prod_Profiles |

When production is separately authorized, set its universe ID in server configuration and select Production for that deployment. Never publish that configuration for Studio testing. Studio blocks Production before obtaining any store. Development rejects the configured production ID. Access privacy must be verified in Creator Dashboard. The script cannot enforce the experience's audience.

The [README](../README.md) gives exact automated commands. The distribution and schema checks run offline. The Python harness simulates remotes, and tests/persistence.luau injects fake time, budget, errors and lock conflicts.

## Forest art regression

Check the [Area 1 checklist](AREA_1.md) in shared Studio. Compare native and mesh trees where available. Verify the root silhouettes, entry sightline, fall mist, lamp exposure, walked crossing, seal removal, cave cues and return to normal zoom and lighting. Repeat entry and inspect client memory. Keep device performance, full traversal and owner acceptance open until measured.
