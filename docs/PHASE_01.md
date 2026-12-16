# Phase 01 development report

**Ready for manual acceptance.** [Open the checklist](TESTING.md).

## 1. Implemented

A playable test courtyard with free server-selected rolls, 12 equipment definitions, guaranteed equipped starter, bounded inventory and balances, collection tracking, private HUD, active odds, item inspection and equip/unequip. Original primitive gear displays are cosmetic. A single-server memory store supports reconnects within the same process.

## 2. Changes

- Rojo project and both bootstrap scripts retain isolated service mappings and the original readiness protocol.
- Server modules under src/server include Catalog, PlayerDataService, CurrencyService, Equipment, Lobby and Appearance. Client Hud lives in src/client.
- Tests include tests/phase01.luau and the updated tests/check_build.py. The existing protocol suite remains.
- README, project docs, workload and the standalone release cover setup and delivery. The Phase 00 release remains separate.

## 3. Verification

Windows, Rojo 7.8.0, Luau 0.750 and Python 3.11. See [reproduction commands](../README.md).

| Result | Evidence |
| --- | --- |
| PASS | Rojo build and source map, script compilation, placement, anchored spawn and exact source parity. |
| PASS | Portable Luau analysis, 15 protocol checks and 83 Phase 01 checks including duplicate IDs, starter, rejoin, rollback, session contention, capacity and ownership. |
| PASS | 200,000 seeded draws within six standard deviations plus one count per item. Rarest item appeared 17 times. Analytic checks verify normalization, boundaries and exact rarest probability independently. |
| PASS | Simulated server startup, two private snapshots, 100 rapid requests, cooldown, foreign item rejection, equip and reconnect. |
| PASS | Detached Studio construction with a mock profile, viewport and services. Inventory and odds switched, 47 courtyard objects created, three-piece cosmetic attached and removed. Temporary objects destroyed. |
| REQUIRES STUDIO | Actual local Play, input, visual layout, timing, real clients and same-server reconnect. |

## 4. Manual verification

Use the [11-step checklist](TESTING.md) in the isolated build. No shared scene changes or publishing.

## 5. Limitations

No durable progression, cross-server session protection or production data access. The in-memory profile is lost at shutdown. No salvage or clearing feature. At capacity, only a fresh test server resets the bag. Weapon previews have no combat behavior. No pity, auto-roll, trading or paid features. Tests do not replace a real Studio playtest.

## 6. Next gate

Resolve any regressions and wait for owner approval before beginning Phase 02.
