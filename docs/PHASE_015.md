# Phase 01.5 · Development report

**Update: real development autosave and restart passed in Team Create version 8.** [Follow-up report](DEV_VERIFICATION.md). The remaining sections describe the initial version 7 run. The owner reported all 17 Phase 01 manual tests passed. Phase 02 is on hold.

## Delivered in RNG DUNGEON

Team Create version 7 contains the existing gameplay plus profile v2, atomic session acquisition, batched saves and a player-visible status line. Memory remains selected so other collaborators can test while Studio access is disabled. Both original HUD kits, floor and spawn were retained. No public publish or production access was performed.

## Files and responsibilities

- Server StorageConfig, RobloxStore and SessionStore separate deployment, Roblox transport and conditional ownership.
- PlayerDataService owns private copies, dirty generations, locking, load refusal, retries through the adapter, scheduling and closing. Equipment validates and migrates inventory, captures rarity and stats, and applies personal luck.
- Server Bootstrap coordinates join, removal, shutdown and privacy. Client Hud renders the mode, saving status and owned stats. No data controls are exposed through Admin.
- tests/persistence.luau covers failures and recovery. tests/phase01.luau and tests/check_build.py now check v2 and the private projection. [Architecture](ARCHITECTURE.md), [schema](DATA_SCHEMA.md), [roadmap](DEVELOPMENT_ROADMAP.md), [changelog](CHANGELOG.md), README and [manual guide](TESTING.md) are current.

## Verification

Windows, Rojo 7.8.0, Luau 0.750 and Python 3.11. Reproduce with [these commands](../README.md).

| Status | Test and observation |
| --- | --- |
| PASS | Built the place and source map. Compiled Luau and analyzed portable modules and tests. Verified placement and exact build source parity. |
| PASS | 15 protocol checks, 83 Phase 01 checks, 200,000 seeded draws, owner tuning and simulated two-player isolation. |
| PASS · simulated | 55 persistence checks including environment guards, new/existing profiles, stable inventory IDs, starter, currency, rarity, equipment stats, settings, permanent luck, migration, dirty autosave, departure, shutdown, mid-save changes and overlapping requests. |
| PASS · simulated | Denied loads, corrupt data, budget starvation, retry recovery, lost acknowledgements, duplicate sessions, stale lease takeover, wrong ownership and save rejection. |
| PASS · Studio | Memory HUD showed Not saved. Starter, free roll, inventory and countdown worked in shared Play. |
| PASS · Studio with simulated transport | A Roblox JSON round trip using the actual server modules restored two items, original UIDs, equipped item, nonzero currencies, settings, luck and a changed speed. Concurrent claim rejected. No DataStore backend was used for this test. |
| PASS · actual refusal | Studio denied the development store probe and all four UpdateAsync attempts. Development HUD showed Data unavailable. No starter or gear appeared. Roll and equip attempts could not progress. |
| BLOCKED | Real successful Roblox writes, autosave confirmation, durable leave/shutdown restores, cross-server contention and service recovery need the private test experience and API access. Production intentionally not run. |

## Remaining risk and next step

Crashes may lose changes since the last confirmed write. The default batch interval is 60 seconds. Outages add time and can prevent final writes. Leases favor rejecting a conflicting session over risking data loss. Memory-only history from a stopped server cannot be recovered.

Run [the private test checklist](TESTING.md), record evidence across fresh servers and confirm durable restoration before combat. Reproduce and fix any failures first.
