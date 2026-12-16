# Phase 01 architecture

Rojo maps src/server to ServerScriptService.DungeonServer, src/shared to ReplicatedStorage.DungeonShared and src/client to StarterPlayerScripts.DungeonClient. Tests stay outside the place. The shared [protocol](../src/shared/Protocol.luau) keeps the v1 readiness marker. Any duplicate startup channel fails before construction.

1. The server compiles [Catalog](../src/server/Catalog.luau), checks the starter and creates one in-memory adapter. [Equipment](../src/server/Equipment.luau) groups the single-slot inventory, equip, base luck and roll rules. The public pool is recomputed on owner tuning.
2. Lobby builds a courtyard from local primitives. The server registers join, leave and request handlers, parents the RemoteEvent, then publishes DungeonReady. The local player loads the HUD and requests a snapshot.
3. PlayerDataService owns sessions and commits validated copies. CurrencyService exposes server-only grant and spend operations for gold and essence, usable inside a profile update. No client entry point awards currency.
4. Appearance creates one noncolliding, massless display on the character's back and replaces it on equipment change or respawn. Player removal disconnects its listener, clears the throttle and releases the session. The persistent HUD survives respawn and schedules countdown ticks only during cooldown.

## DungeonSession contract

| Client request | Server response to sender only |
| --- | --- |
| Sync | Sync, current profile, public rows, settings |
| Roll with no payload | Roll, updated profile. Last inventory entry is the result. |
| Equip, owned UID, Weapon | Equip, updated profile |
| Unequip, nil, Weapon | Unequip, updated profile |
| Rejected action | Error with a reason or Unavailable for a missing profile |

Roblox supplies player identity. Requests closer than 120 ms and malformed envelopes are dropped. The client permits one pending request, then offers a fresh sync after six seconds without a reply. It never retries a mutation automatically. The server's three-second roll limit is independent of the transport throttle.

A bounded (up to 200 items) snapshot simplifies reconciliation at this scale. Only the owner receives inventory and settings. Other players may see the equipped cosmetic. No transfer, grant, luck override, payout, Tool or damage endpoint exists.

See the [technical reference](../01_Technical_Architecture_and_Code_Standards.txt). Config and generated geometry are local to this milestone. Live balancing and production storage require separate review.

## Tuning

The [admin panel](ADMIN.md) receives its visibility flag from Sync. DungeonTuning accepts cooldown, slots and luck from the verified owner only. The server publishes Tuned through DungeonSession with the recipient's own snapshot, updated catalog and settings. The standalone snapshot with this feature is DungeonRNG-Admin.rbxlx.
