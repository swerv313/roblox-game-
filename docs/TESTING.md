# Phase 01 manual test sheet

**Status: REQUIRES STUDIO.** Use a disposable local copy of [the test place](https://raw.githubusercontent.com/swerv313/roblox-game-/main/releases/phase-01/DungeonRNG-Admin.rbxlx). Leave API access off. Open Explorer and Output. Do not publish or sync to the cloud experience. Record PASS, FAIL, BLOCKED or NOT RUN for each row.

| # | Action | Expected |
| --- | --- | --- |
| 1 | Open the local file and press Play (F5). Wait for the HUD to load. | Character on the spawn, lit courtyard, marked gate and dummy placeholders. One ready message on each side, no script errors. |
| 2 | Check the initial HUD and open Inventory. | Gold 0, essence 0, luck 1.00×, rolls 0, bag 1/30. One Common Reed Sabre, equipped and visible on the character. Memory-only notice visible. |
| 3 | Reset the character. Wait for respawn. | One HUD and one equipped display. No extra starter, no new rolls or balances. |
| 4 | Press Roll once, then click rapidly during the countdown. | One named, colored result. Bag becomes 2/30, rolls 1. No duplicate or phantom grants. Press again after three seconds for one more item. |
| 5 | Open Odds. Select every row, then close. | Twelve entries in seven active rarities. Item and rarity probabilities agree with [balance](BALANCE.md). Sky Testament displays 0.010000%. No equip action on odds. |
| 6 | Open Inventory. Select a rolled item, compare its name, rarity, power and speed with Odds. Equip it. | Selected entry marked Equipped, HUD names it after closing, one cosmetic on the back. Repeated definitions remain individually selectable by row number. |
| 7 | Select that entry again, unequip, close, then equip another and reset. | None shown when empty. New selection survives reset. No stacked cosmetics or damage. |
| 8 | Roll until the bag contains 30 items (29 successful rolls including earlier rolls). After cooldown try once more. | Bag full notice, 29 rolls, same items, no currency change. Stop the server after this test to reset. |
| 9 | Test → Server & Clients, two clients. Roll and equip only on A. Observe B. | Each starts independently. B sees A's equipment appearance but retains its own bag and counters. No private profiles in ReplicatedStorage. |
| 10 | With the same test server kept alive, reconnect the same UserId if Studio supports it. Separately stop and start a new server. | Same server and identity restore the test record with no extra starter. A new server resets progress. Mark same-server reconnect BLOCKED if identity cannot be reused. |
| 11 | Check small and large viewports. Scroll the full inventory, close panels, reset, stop and repeat Play twice. | Text readable, reachable controls, no persistent extra panels, duplicated markers or errors. No live dungeon or combat actions. |

See [owner tuning checks](ADMIN.md) for the additional panel. Keep defaults for the baseline checks.

## Automated rejection checks

Run the commands in [README](../README.md) from a fresh checkout. The Luau suite injects bad definitions, invalid UIDs and slots, overlapping requests, capacity, malformed saves and failing adapters without public debug commands. The Python harness uses simulated players and a fake transport with the actual server bootstrap from the build. These checks supplement the Studio steps.

For failures, send the step, player count, expected and actual result, Output messages and a screenshot. Keep Phase 02 on hold.
