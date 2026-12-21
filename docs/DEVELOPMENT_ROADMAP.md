# Delivery gates

- [Migration 1–3](MIGRATION_1_3.md) offline prototype ready for review. [Stage 4](FOREST_PILOT.md) approved, private destination and real-client checks pending. Keep Stage 5 and Arena 3 on hold.
- [Asset review](ASSET_PIPELINE.md) pending real device memory and real post-clear UI verification. [Native imports and Studio soak](NATIVE_RESULTS.md) completed. Hold Arena 3.

- Phase 00 — Setup and startup integrated into RNG DUNGEON.
- Phase 01 — Owner reports all 17 manual tests passed. The admin controls are also integrated.
- Phase 01.5 — Development mode saved in shared Team Create version 8. [Real autosave and reconnect verified](DEV_VERIFICATION.md). Owner accepted three consecutive restarts.
- Phase 02 — [Combat prototype](PHASE_02.md) delivered to shared version 12 for acceptance. Development combat rewards passed autosave, pending exit and third restart checks. Two-client combat, same-key Development session contention and multiplayer restart passed on 17 December 2026. See [verification details](PHASE_02.md). [Stability and device review](PHASE_02.md) completed. Respawn checks passed. [Version 12 retest](PHASE_02.md#version-12-retest) verified the HUD, prompts and effects and compared idle and respawn memory. Monitor long-session memory and confirm physical device feel and audio mix at [owner acceptance](TESTING.md).
- Phase 02 accepted by the owner after 34 tests.

## Phase 03 · Active

1. [Forest Entrance](AREA_1.md) passed the climbing and boundary retest. The owner's 2:35 clear awarded Vale Thorn.
2. [Overgrown Ruins](AREA_2.md) is ready for owner playtesting. Target 4–6 minutes. Check target priority, split paths, rune activation, balance and the crystal barrier. Stop for owner feedback before the next arena. No extra reward for consecutive clears. A one-time achievement remains an idea only.
3. Review Guardian’s Path separately. Test forest spirits and elite guardians on the approach.
4. In Heart of the Forest, test the Ancient Forest Guardian, including phase transitions, summons, special attacks, exclusive rewards and replay protection. Confirm the complete dungeon before Phase 04.

Each area needs turns, distinct encounter spaces, readable exits and seals released by objectives. Keep a clear main route without a minimap. Later difficulty expansion can add paths, elites and boss mechanics. Previous clears and level gate access. Power is guidance only.

## Phase 04 · Proposed delivery order after dungeon acceptance

The sequence below records the progression decisions. Each milestone needs its own implementation approval, test report and save compatibility review. No progression changes ship in the forest art pass.

| Step | Player outcome | Acceptance gate |
| --- | --- | --- |
| 04A Inventory | Effectively uncapped, free storage. Search, filters, sorting, paging, locks, favourites and bulk selection. | Replace the current 30-slot default, 200 tuning ceiling and full-bag conversion together. Migrate v3 safely before enabling consumption. Benchmark profile size and provide recoverable overflow before reaching storage limits. Preserve the starter, equipped identity, rolls, discovery and receipts. Group only truly interchangeable copies. Test interrupted saves, replay, rollback and large bags. |
| 04B Blacksmith | Feed unwanted copies for deterministic weapon XP and levels in place of five-star upgrades. Preview cost, XP, cap and overflow. | Separate instance XP, character XP and any future weapon-definition mastery. Retain individual IDs for invested gear. Protect locked, favourite, equipped and target items. Confirm valuable inputs. Validate costs and commit consumption and gain together, once. |
| 04C Acquisition | Keep ordinary rolls useful. Unlock themed pools through world milestones. Show eligible sources and effective odds before entry. Enemies supply XP, currency, materials and occasional gear. Bosses provide guaranteed resources plus direct exclusive chances. | Every mandatory ingredient has a bounded path such as tokens or a recipe. No rare roll gates a world. Compare invested dungeon gear and rolled gear by role, speed, damage and utility. Test pool isolation, repeat claims and missing ingredients. |
| 04D Evolution | Guaranteed recipe at the required weapon level with previewed materials, carryover, model, stats and ability changes. | Evolution precedes optional awakening, superseding the earlier order. Define carryover for each recipe. Validate ownership, level and ingredients on the server. Test cancellation, reconnect, insufficient funds and concurrent submissions. |
| 04E Convenience | Permanently unlock free Auto Roll after the World 1 final boss. Start with simple roll and dungeon accessories. | Same server cooldowns, luck, pools and eligibility as manual rolls. Test pause, stop, reconnect and storage pressure. Prevent duplicate loops. |

## Later gates

Keep Phase 05 multiplayer, Phase 06 equipment depth, Phase 07 polish and Phase 08 long-term content. Reconcile each with shipped systems before work begins. Revisit class characters, tier requirements, restricted vault and set synergies separately. No returning-player XP boost. Trading awaits economic and duplication testing.

Optional endgame awakening starts with a small selection of three or four roll and boss weapons. Give each a distinct silhouette, passive, ultimate animation and sound. Charge through combat with a cooldown and show readiness beneath health. Keep progression possible without awakening. Defer Super Awakening and monetisation.

## Release checks for every step

- Simulate realistic rolls and clears per hour across luck settings and RNG-heavy, dungeon-heavy and mixed play. Report assumptions, expected, median and 90th percentile times, guarantees and possible soft locks before choosing rates or costs. Replace assumptions with measured data.
- Validate server-owned transactions, duplicate requests, concurrent sessions, failed saves and migrations. Preserve Development and Production separation. Independent-server contention is outstanding.
- Keep screens purpose-specific and show only available actions. Test keyboard, controller, touch, reduced effects and readable rarity and source labels.
- Update design, architecture, balance, schema, changelog, testing and shared workload. Verify GitHub and Team Create separately. Public release requires approval.
