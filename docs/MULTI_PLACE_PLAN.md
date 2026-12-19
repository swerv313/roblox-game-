# Dungeon RNG | Multi-place migration proposal

**Decision requested** · Approve preparation for a private, reversible solo pilot through stage 3 only. No migration has started. This document authorizes no place creation, configuration change, production access or release.

**Reviewed baseline** · 19 December 2026 UTC · [game source eb87ea4](https://github.com/swerv313/roblox-game-/tree/eb87ea449081e4eccfea6dcd27d6e596f85cada6) · RNG DUNGEON, last recorded Team Create save 43. The active Studio edit matched the inspected gameplay sources. The Studio edit version and a Team Create save number are different evidence. Dashboard overrides, other places and publication history were not independently verified.

## 1. Recommendation

Keep RNG DUNGEON as the entry and recovery lobby in its current Development experience. Pilot **Forest Entrance** in a separate place first. Run one reserved server per solo player or confirmed party, with a single active dungeon in that server. After save safety and visual parity are proven, move **Overgrown Ruins** through the same process. Keep the current single-place build available throughout. Future worlds add entries to a server-owned destination list and their own content builds. Leave Arena 3 disabled.

| Choice | Benefit | Cost and decision |
|---|---|---|
| Keep the current single place | Immediate transitions, simpler saves, lowest release risk | Every client still receives both art libraries. Concurrent solo runs increase server work. Keep as the control and rollback path. |
| Lobby plus one shared dungeon place | Fewer place releases and separation from lobby activity | Still ships multiple arena libraries and requires most of the same handoff machinery. Use only if maintaining per-arena releases proves disproportionate. |
| Lobby plus one place per arena | Independent art, sky, audio and streaming budgets. No unrelated party encounters in the dungeon. One encounter timeline per party. | More loading, cold starts, failure paths, separate deployments, version skew and idle capacity in solo sessions. Recommended if measured gains justify these costs. |

One place can run many reserved servers. No new place is created for each run, difficulty, party or wave. Isolation removes other arenas' assets and simulation from the selected build. It cannot make a single oversized arena fit a device or guarantee better frame rates.

## 2. What exists and what must change

| Existing evidence | Migration implication |
|---|---|
| [Rojo project](../default.project.json) maps all of src/server and src/client, plus shared Protocol. It includes Phase01Floor and Phase01Spawn. | Preserve this standalone test target. Never sync its fixtures into Team Create. Explicitly select modules in each new target. |
| [Server startup](../src/server/Bootstrap.server.luau) always builds Lobby, opens profiles on join, clears temporary boosts on departure and calls close during removal and shutdown. [CombatService](../src/server/CombatService.luau) starts DungeonService. | Keep one bootstrap per place and one profile owner per player. Inject a lobby or arena role. In arenas validate admission before enabling normal join, combat, roll, equip or reward handlers. |
| [DungeonService](../src/server/DungeonService.luau) requires both maps, allocates one offset slot and folder per player, uses player-specific run state and returns the character to lobby coordinates. [DungeonRules](../src/server/DungeonRules.luau) gates movement relative to the run origin. | Reuse the map builders with their original transforms first. Later decouple origin, return point and bounds. Replace per-player world ownership with one run and per-member state before enabling parties. Never iterate the same encounter once per participant. |
| [ForestHud](../src/client/ForestHud.luau) owns both selections, Retry, Next, lighting, presentation and the Ruins intro. The client finds a folder by user ID. | Separate lobby picker, shared result controls and arena presenters. Pass a server-selected run folder to the presenter. Keep camera cleanup, mobile controls, admin access and VR behavior. |
| [Forest](AREA_1.md) and [Ruins](AREA_2.md) already have working gates, secret loot, bosses and distinct exits. The Studio mesh budget was reached during Arena 2 iteration. | Preserve original generated geometry and collisions. ForestArt, RuinsArt and Twistwood are about 40, 147 and 15 KB of local source respectively. These sizes are not memory measurements. Loading the selected kit already avoids some work. |
| [Equipment](../src/server/Equipment.luau) mutates v3 data, updates clearedArena and retains 64 reward receipts, each at most 64 characters. [PlayerDataService](../src/server/PlayerDataService.luau) marks changes dirty before a later save. | A success result from reward logic alone does not establish durability. The handoff needs confirmation of the exact saved mutation, including overflow gear and unlocks. |

The [roadmap](DEVELOPMENT_ROADMAP.md) still calls for Ruins owner testing. Earlier multiplayer combat and lock tests do not establish safe transfers between live servers. No existing teleport coordinator or party-run orchestrator was found in the inspected gameplay modules.

## 3. Place and build ownership

| Proposed Rojo project | Content loaded | Excluded |
|---|---|---|
| lobby.project.json | Existing lobby scene, social space, rolling, inventory, training, owner panel, party and destination selection, lightweight previews | Arena generators, bosses and detailed environment libraries |
| forest.project.json | ForestMap, DungeonConfig, ForestArt, forest soundscape and atmosphere, caves, carrier, Briar Sentinel and trailstone | Ruins, lobby scenery and lobby training spawns |
| ruins.project.json | RuinsMap, RuinsConfig, RuinsCombat, RuinsArt, bridge, runes, night sky, Sentinel reveal and walk-in portal | Forest-only content, lobby scenery and training spawns |

Keep one repository. Map the same source paths into the existing DungeonShared, DungeonServer and DungeonClient roots. Share Protocol, catalog and item IDs, stats, inventory, currency, equipment, abilities, authoritative combat, save stack, result UI and owner authorization. Include Twistwood only where used. Keep private loot tables, access decisions, storage settings and run authority on the server. Share small public descriptors for previews. Preserve server-local admin overrides as temporary settings. Recheck owner identity on every server, with no client-carried privileges.

Each project gets a thin entry point, its own Workspace/Lighting/SoundService ownership list, explicit environment and allowed place IDs. Use [Rojo project configuration](https://rojo.space/docs/v7/project-format/) with servePlaceIds, distinct serve ports and only the intended sync roots. Preserve teammate-built objects outside managed roots. Test a clean build and the live-sync diff separately because ignored unknown objects can leave obsolete scripts running. Build all targets from one pinned commit. Check module dependencies, single startup, no foreign arena assets, no test fixtures, matching protocol/schema and the expected storage mode. Record each artifact, commit and Roblox version independently.

Maintain editable Blender sources and reproducible generation scripts per arena. Keep forest_kit.py, ruins_kit.py, twistwood.py, renderer templates and packed outputs through the transition. Track each model's pivot, scale, material atlas, texture inputs, triangle count, fallback, collision proxy and ownership permissions. Verify client meshes against server solids. Version shared trees separately so improving one arena cannot silently change the other.

## 4. Studio and Creator Dashboard checklist after approval

1. Confirm the start place in Creator Dashboard. Studio currently reports place **138463859862025**, experience **10788700143**. Keep the experience private, inventory existing places, record current versions and preserve a restore point. Confirm all three teammates have the intended edit and private test access.
2. Create only the pilot destination under that same Development experience. In Studio use **File → Publish to Roblox As… → existing experience → Add as a new place**. Check the target name and ID before saving. Never overwrite the lobby. Repeat for Ruins only after the pilot passes. [Place creation guide](https://create.roblox.com/docs/production/publishing/publish-games-and-places).
3. Set **Audience → Access Settings → Access Control for Places → Secure within universe only**. Audit each non-start place's Direct Access Control overrides. Keep third-party teleports off. Confirm the experience is still private. Review access for audio, meshes, images and editable assets in each destination. [Access controls](https://create.roblox.com/docs/projects/teleport).
4. Keep the current lobby player limit separate from arena capacity. Start with solo admission, later test the design brief's configurable one-to-four players. Match avatar, collision groups, character settings, input and protocol across places. Configure sky, environment audio and effects separately.
5. Preserve [Memory](../src/server/StorageConfig.luau) as the standalone default. [Shared Development](../config/shared/StorageConfig.luau) has both universe allowlists set to zero. For a private **non-Studio** test, explicitly approve and allowlist the verified Development universe only. Keep Production disabled. Never set both environments to the same universe. Studio API access belongs only on the isolated Development experience. Keep Production in a different approved universe with its own lobby and arena IDs, with Studio writes blocked. No copying, renaming or resetting player keys.
6. Use Studio Test and Team Test for same-experience TeleportAsync tests where supported. Test can have empty JobId and PrivateServerId. Team Test can report private IDs that differ from the routing ID. Use isolated test identifiers and never weaken live admission to accommodate this. Confirm actual reservation, matchmaking, reconnect, budgets and data behavior in a private Roblox client before rollout. [Studio test differences](https://create.roblox.com/docs/projects/teleport#test-teleports-in-studio). No public launch is required.

## 5. Routing and admission

```mermaid
flowchart TD
    L[Lobby or completed arena] --> V[Validate all members and freeze changes]
    V --> S[Confirm each saved revision]
    S --> T[Issue short-lived server tickets]
    T --> X[TeleportAsync to one reserved destination]
    X -->|Departure| C[Source closes each departing profile]
    X -->|Failure with player present| F[Retry same destination or cancel safely]
    C --> A[Destination checks ticket and acquires profile]
    A --> R[All expected players ready in one job]
    R --> G[Run once and commit individual results]
    G --> D{Player choice}
    D -->|Retry| R2[Reset same server with new run ID]
    R2 --> G
    D -->|Next| V
    D -->|Lobby| B[Save and return to start place]
    B --> L
```

**Departure.** A client requests an arena by known key. The server checks party leadership, accepted roster, readiness, rate limits, current run state, difficulty, equipped gear, level, unlocks and environment for every member. Never take destination IDs, server codes, roster claims or progression from a client. For the pilot require all travelers to be present on the same server. A group teleport is limited to 50 and must stay within the experience. The proposed cap is much lower.

**Reservation.** Generate distinct server-side identifiers for the run, the transfer and the reserved destination. Use [TeleportService:TeleportAsync](https://create.roblox.com/docs/reference/engine/classes/TeleportService#TeleportAsync) with a server-created [TeleportOptions.ReservedServerId](https://create.roblox.com/docs/reference/engine/classes/TeleportOptions#ReservedServerId) GUID. Reuse the reservation on retries. The first call creates the destination. Avoid the deprecated ReserveServerAsync and access-code flow for new work. Use the ordinary start-place route for lobby returns. Verify expected VIP behavior separately. Never use a reserved identifier as proof of admission.

**Temporary roster.** Store a short-lived run manifest and per-user, single-use ticket in a server-only [MemoryStore hash map](https://create.roblox.com/docs/reference/engine/classes/MemoryStoreHashMap#UpdateAsync). Include the environment, source and target, reservation, expected members, saved revision per player, run ID, transfer generation, compatible protocol/build, expiry and status. Prepare all entries before marking the manifest ready. Use conditional updates and explicit cleanup. A proposed two-minute ticket window and 45-second assembly wait are starting values to measure. Keep the reservation server-side. Send only an opaque lookup ID and harmless display information in teleport data. [MemoryStore](https://create.roblox.com/docs/cloud-services/memory-stores) is temporary and has no authority over owned items.

**Arrival.** Hold arrivals in a safe loading state with no normal spawning, remotes or rewards. Read [Player:GetJoinData](https://create.roblox.com/docs/reference/engine/classes/Player#GetJoinData) on the server. Verify SourceGameId, allowed SourcePlaceId, the actual player, destination, reservation, unexpired ticket, build, roster and active generation. Reject direct, VIP, unrelated, stale and replayed arena joins. Bind the manifest to one destination job by conditional update. Bind each ticket to that job and arrival attempt before opening a profile. Idempotent repeats of the same attempt can resume. Other jobs cannot claim it. Recheck manifest status and eligibility after acquiring the profile, mark the ticket consumed, then enable gameplay only once the roster is ready.

**Party integrity.** A reservation can have different jobs over time, and cross-play restrictions can split players. Track actual job and matchmaking compatibility, not just reservation identity. Reject a split run, cancel before combat, release claims and offer regrouping. Never make a second independent reward-bearing run for missing members. Keep a single server timer, enemy roster, boss, barrier, gate and clear state. Track each participant's character, camera, health, contribution, chests, reward and departure separately. Preserve solo pacing. Decide scaling, revives and minimum contribution in playtests before opening parties.

## 6. Profile safety and reward recovery

[Roblox DataStores](https://create.roblox.com/docs/cloud-services/data-stores) are shared across places in an experience. Keep [RobloxStore](../src/server/RobloxStore.luau) as the only DataStore adapter. Preserve DungeonRNG_Dev_Profiles and DungeonRNG_Prod_Profiles, the existing scope, `User_<userId>` keys, v3 profiles, validation and migrations. Keep the [SessionStore](../src/server/SessionStore.luau) format-1 envelope, owner check, revision, operation ID and GUID lease. Current autosave is 60 seconds, lease 180 seconds, and shutdown waits up to 26 seconds. The shutdown window cannot guarantee a successful release.

| Stage | Required invariant and recovery |
|---|---|
| Freeze | Serialize transfers per player. Stop new rolls, grants, equipment changes, damage and duplicate travel. Finish pending mutations and saves. Capture the latest mutation number. |
| Confirm | Add a supported save-and-wait operation to PlayerDataService. Flush without releasing the lease. Wait for an acknowledged revision that includes the captured mutation, with nothing dirty. A busy write, stale Saved label or in-memory update is insufficient. If any party member cannot save, do not dispatch anyone. |
| Dispatch | Keep the source lease renewed while the player is present and frozen. A successful teleport call is not proof of departure. Release only on actual removal, through the normal serialized close path. Coordinate PlayerRemoving and BindToClose so a stale close cannot release a newer owner. |
| Claim | Replace the current one-attempt locked join with bounded retries and jitter for a valid incoming ticket. Wait for the source release. Acquire using the existing atomic UpdateAsync policy, checking expected user, environment and a revision at least as new as the saved checkpoint. Reject missing or malformed incoming records instead of creating starters. Reject a superseded handoff. Never force-release another token. |
| Resolve | If a transfer times out, cancel or expire it and direct the player to lobby recovery. A source crash may leave a lease until expiry. Keep a read-only waiting screen with retry and safe exit. Normal lobby login can recover from the latest saved record after the lock clears. Never use stale local copies, a new profile or Memory mode as a recovery shortcut. |

For reliable cancellation, persist a compact pending transfer generation and destination alongside the saved checkpoint in the **same record** before enabling cross-place travel. Require the matching generation on the arena's atomic claim, clear it on claim or confirmed cancellation, and supersede it atomically on a legitimate lobby recovery. Reject stale tickets even if a later session has released the key. Treat this as a compatibility change. Deploy readers before writers, preserve metadata on every save, test legacy records and retire incompatible writers before use. No separate inventory store. No cross-service transaction is assumed.

**Rewards.** Keep the existing reward tables, full-bag Clear stack, prior receipts and unlock rules. One server decides when an encounter is cleared and which players qualify. Keep the selected item and stable event identity through retries. Use a short per-profile receipt such as run GUID plus event code and ordinal within the existing 64-character limit. Commit the receipt, item or stack, currencies, XP and clearedArena together in one player update. Wait for durable confirmation before presenting earned results or authorizing Next. On uncertain acknowledgement reconcile the existing operation and receipt before retrying. Never roll a replacement, grant from a client message, grant on arrival, or award again for returning to the lobby.

The receipt list also has a **64-entry retention limit**. A replay cannot become valid simply because a receipt aged out. Check a durable run generation and settled state alongside receipts, reject older runs and refuse old tickets. Close the prior run before Retry. For parties, store each player's pending settlement and fixed outcome in their existing record before reporting success. Recover a recorded pending result on next verified load. There is no atomic multi-player write. A crash before an outcome is recorded cannot be repaired from a client claim. Log that case for review. If a future requirement promises recovery of an entire party's unrecorded clear, design and approve a durable run journal first. [Roblox session-locking guidance](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).

## 7. Failure behavior and player experience

| Situation | Proposed behavior |
|---|---|
| Save, ticket creation or reservation preparation fails | Stay at source, revoke partial tickets, reconcile any pending transfer marker and resume only while the original lease remains valid. Tell the player which step is waiting. |
| Teleport throws or starts then fails | Wrap calls in pcall and subscribe once to [TeleportInitFailed](https://create.roblox.com/docs/reference/engine/classes/TeleportService#TeleportInitFailed). Match player, place and active attempt. Retry transient failures only, for example twice with jitter and a longer throttle delay. Reuse verified destination options. Ignore late callbacks and players who already left. Invalid configuration stops immediately. |
| Some members arrive | Retry only missing members into the same reservation. Hold arrivals safely. On deadline cancel the manifest, return arrivals and regroup the rest. No silent downsizing, combat or payout. |
| Replay, wrong place, expired ticket, unavailable MemoryStore or incompatible version | Deny arena access. Offer a bounded return to the lobby. A normal lobby join must remain possible without a ticket. Never auto-bounce back into a broken destination. |
| Disconnect during combat | Pilot ends an abandoned solo run without a clear. Preserve saved rewards. Later allow a short party reconnect only for the same member, still-live job and fresh authorization. Elect a remaining leader for travel decisions. Disable mid-run backfill initially. |
| Return fails after clearing | Keep the results screen and committed rewards. Retry travel without replaying the grant. If disconnected, normal lobby recovery reads the saved result. |

**Loading.** Show the destination, party readiness and honest stages such as Saving, Connecting and Preparing arena. The source client sets a small ScreenGui with SetTeleportGui before dispatch. Use a bounded readiness signal and a default fallback. Embedded scripts do not run during transit. The destination's ReplicatedFirst retrieves [GetArrivingTeleportGui](https://create.roblox.com/docs/reference/engine/classes/TeleportService#GetArrivingTeleportGui) or supplies its own screen. Wait for admitted profile, spawn floor, nearby barriers and HUD readiness before fading in. Restore camera, audio and input on failure. Never wait for the entire map to stream.

**Results.** Lobby returns to the original start place. Retry resets the same reserved server with a fresh run ID after all participants agree and the old run is fully cleaned up. Destroy old geometry, connections, cameras, audio, cooldowns and transient receipts, retaining durable history. If reset fails, use a fresh reservation. Next travels directly from Forest to Ruins after checking every member's persisted unlock. Leave Next hidden in Ruins. Leaving early grants no clear, and consecutive clears receive no extra reward.

## 8. Performance and asset acceptance

The inspected Workspace already has [instance streaming](https://create.roblox.com/docs/workspace/streaming) enabled with a 64-stud minimum, 1,024-stud target and PauseOutsideLoadedArea. Current run slots are 300 studs apart. The target can include neighboring runs. Streaming does not selectively remove client script libraries or eliminate server-created maps. Begin with the same settings for comparison, then tune each place separately.

- Keep the current server collision meshes and proxies, grouped with their visual anchors. Use atomic streaming for small critical assemblies. Maintain only essential spawn and interaction objects persistently. Bound waits and handle streamed-out and returning anchors without duplicate decorations.
- Request the spawn, bridge approach and boss camera area ahead of time. Check actual nearby floor, walls and seals before moving the player. If the reveal is missing assets, use a safe camera fallback. Keep roots, rocks, gates, caves and rails solid even on low-detail clients.
- Prefer shared static meshes for unchanging models where asset permissions allow. Retain working [fixed-size EditableMesh](https://create.roblox.com/docs/reference/engine/classes/EditableMesh) reuse, atlas sharing, fallback models and the low-memory sky. Limit simultaneous editable buffers, nearby lights and particles. Release unused meshes, textures, audio and render callbacks on exit and Retry.
- Benchmark the current and pilot builds with identical routes, graphics, party size and devices. Record client and server peak memory, editable allocation failures, replicated instances, join-to-control time, save and teleport latency, frame-time percentiles at bridge and throne impact, server tick time and network traffic. Repeat ten retries and ten lobby round trips and inspect retained objects. Test a lower-memory physical phone as well as desktop. Neither source bytes nor Studio editor memory establishes a performance gain.

## 9. Implementation order and decision gates

All stages below are proposed. **Stop before stage 1 until owner approval.**

| Stage | Work after approval | Evidence required to continue |
|---|---|---|
| 1. Baseline and protect | Preserve current place, release, Blender sources, schemas, environment settings and tests. Measure both arenas. Confirm dashboard ownership and rollback permissions. | Reproducible baseline and approved private pilot scope. |
| 2. Separate build roles | Extract lobby startup and map selection behind small interfaces in the existing game. Build lobby and Forest targets alongside the single-place target. | Automated build, dependency and environment checks plus unchanged solo gameplay and saves. |
| 3. Prove the handoff | Implement save confirmation, generation checks, cancellation, retry, ticket and settlement tests with fake stores and simulated servers. | Lost acknowledgements, busy saves, stale writers, simultaneous joins, expired tickets and disconnects cannot duplicate grants or reset a profile. |
| 4. Private solo Forest pilot | Create the same-experience Forest destination, restrict entry and enable only an allowlisted test route. Test both exits from a run, early leave, death, Retry and lobby return. | Real private-client round trip with unchanged item identities, currencies, level, XP, unlock, equipment, settings and full-bag behavior after rejoin. |
| 5. Ruins parity | Bring across Ruins assets and mechanics. Enable direct Next and unlocked lobby selection for testers. | Verify both bridge waves, tracking heads, sky, shrine prompts, chest, camera and health timing, barrier, portal, once-only clear and preserved saves. Compare performance. |
| 6. Party pilot | Introduce one shared encounter and per-player participation, death, settlement, ready and return logic. | Test 2, 3 and 4 players, leader departure, missing member, split jobs, simultaneous kills, reconnect, mixed unlocks, full bags and denied direct joins. |
| 7. Review | Compare benefits with loading cost and failure rates. Review all targets with teammates and obtain separate release approval. | No unresolved data loss, duplicate grants, access bypasses or stuck transfers. Measured memory benefit or an explicitly accepted operational reason. Public release remains a separate decision. |

**Release discipline.** Record the environment, place role, protocol range, artifact revision, Roblox version, tests and owner for every target. Deploy compatible destination readers before enabling lobby routes. Check mixed versions in both directions. Keep the current single-place destination reachable through a server-side route switch during the pilot. A slim final lobby needs a separate saved fallback build once it no longer bundles arena content.

**Rollback.** Disable new departures first. Let active jobs settle or return safely, invalidate unclaimed tickets and keep the lobby recovery path available. Restore the last compatible routing and place builds, preserving profile revisions and pending settlements. Never restore old player data to undo a code release or run an old writer that strips new fields. Alert on lock conflicts, rejected arrivals, failed saves, repeated receipts, orphaned parties, cross-environment mismatches and rising memory. Record correlation IDs and timings without tickets, credentials or profile payloads.

**Recommended first approval** · Stages 1–3 only. Review the prototype and fault-test results before adding a destination or changing any Dashboard setting. Keep Ruins, multiplayer activation, Production and public release behind later decisions.
