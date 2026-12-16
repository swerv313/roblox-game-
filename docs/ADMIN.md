# Tuning the current server

Open RNG DUNGEON and press Play. The experience owner's HUD shows **Admin** below the profile. Use the buttons or type the desired values. **Apply** validates all three together and refreshes everyone's HUD and odds. **Load defaults** previews the starting values. Press **Apply** to commit them. Closing without applying discards the draft.

| Setting | Range | Default | Effect |
| --- | --- | --- | --- |
| Roll cooldown | 0.25–60 seconds | 3 | Lower is faster. Recalculates the deadline from the last successful roll. |
| Inventory slots | 1–200 whole slots | 30 | A lower cap blocks new rolls at or above the limit. Existing gear stays available. |
| Base luck | 1–10× | 1 | Reweights the active tiers and updates Odds. |

Changes last for this running server only. Admin overrides are never persisted. The separate player profile system can save personal progression. No paid boosts or grant commands. Nothing carries to a new Play session. The shared edit contains the panel and starts at defaults.

The server checks Roblox creator identity on each request. Group-owned places fail closed. An unpublished local file with no place ID permits only the verified RNG DUNGEON owner in Studio. The client cannot designate an admin. The server rejects invalid inputs and limits update frequency. Each player gets only their own profile.

## Checks

1. Open Admin as owner. Change cooldown to 0.25, capacity to 2 and luck to 1.5. Apply, close and roll once from a fresh bag. Expect two items and a full bag.
2. Open Odds. Reed Sabre shows 28.799957% instead of 29.499736% at default luck.
3. Lower capacity to 1. Confirm all gear remains and equip still works. Load defaults and apply. Verify 2/30, luck 1.00× and renewed roll availability.
4. Try 0 seconds, a fractional slot count or luck above 10. No partial update should occur.
5. Join as another account. Verify Admin is absent. Only the owner should be able to update the server. Test a fresh Play session for restored defaults.

Run `luau tests/tuning.luau` and the Python build harness in README for server validation and simulated permission tests. Real multiplayer testing remains separate.
