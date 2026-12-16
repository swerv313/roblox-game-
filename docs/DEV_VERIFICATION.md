# Real development save verification · 17 December 2026

**Passed for single-player Studio in RNG DUNGEON.** Shared Team Create version 8 uses [Development](../config/shared/StorageConfig.luau) in ServerScriptService.DungeonServer.StorageConfig. The source tree's standalone default remains Memory. No publishing or production access. Keep Studio API access away from a production universe.

## Evidence

Four fresh Studio Play sessions used the same signed-in account. The test compared the UI with Roblox DataStore reads using GetAsync with UseCache disabled. No direct edits to stored data. Session tokens and profile identifiers are omitted.

| Observation | Result |
| --- | --- |
| Initial claim | Revision 1, profile v2, starter claimed once, one item and zero rolls. |
| Roll and equip, before autosave | HUD showed Pending save with two items. Store still at revision 1 and one item. |
| 60-second autosave | Saving then Saved. Revision 2 contained the second item and equipped UID. |
| First restart | New lease, revision 4. Both UIDs, definition IDs, power, speed, rarity, equipped selection and roll count matched. |
| Second roll and immediate Stop | HUD showed three items and Pending save. Uncached read still showed two at revision 4 just before stopping. |
| Second restart | Revision 6 restored three items and two rolls with prior equipment intact. |
| Third restart, no further edits | Revision 8 preserved all three UIDs, item properties, roll count and equipped selection. No extra starter. |

Studio Stop exercises a combined departure/shutdown path. This run does not isolate a single player leaving a still-running multiplayer server. Simulated fault and lock tests are separate from real backend verification. Real simultaneous cross-server claims, nonzero currencies, permanent modifiers and outages were not tested in these sessions.

## Repeat

Open shared RNG DUNGEON in Studio, press Play and confirm DEV · DATASTORE and Data loaded. Record the current bag, equipped item and rolls. Roll, equip, wait for Saved and restart Play. Compare the results. The profile now contains genuine test progress, so do not assume an empty bag. Never reset a key to repeat this check.

Only the shared Studio edit has been switched. For a fresh shared installation, use the shared configuration after confirming the place ID, leaving the existing scene intact. Do not sync the standalone test map over it. Development outside Studio is blocked with developmentUniverse at zero. Before any future production launch, separate the development universe and remove Studio API access to the live game.

Phase 02 awaits explicit owner approval.
