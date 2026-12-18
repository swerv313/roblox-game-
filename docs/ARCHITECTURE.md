# Phase 02 · Profile ownership and combat

Rojo maps shared Protocol into ReplicatedStorage.DungeonShared, server modules into ServerScriptService.DungeonServer and HUD modules into StarterPlayerScripts.DungeonClient. Only public data and each player's own UI projection replicate. DungeonReady means the server bootstrap is running. It does not authorize progression.

## One writer

1. Bootstrap reads server-only StorageConfig and constructs either a private memory adapter or RobloxStore. Only RobloxStore accesses DataStoreService. Misconfiguration refuses loads. There is no fallback after persistent selection.
2. PlayerDataService.open reserves the local user, announces loading, and calls SessionStore.acquire with a validator and migration callback. UpdateAsync examines the latest key. Only nil can create a new profile. The callback validates the record and claims a GUID lease in one write. A lock held by another live session, an unsupported record or an invalid profile cancels the operation.
3. The server exposes a session only after confirmation. If the player leaves mid-load, a successful claim is immediately closed. A failed load gives no equipment or mutation rights. Rejoin to retry.
4. Equipment handles the starter, roll, inventory and equip rules. CurrencyService validates integer changes inside the same mutation. The admin panel tunes server settings only. Personal luck combines the server setting and permanent factors. Public odds use the same effective pool as the server draw.
5. Each accepted mutation replaces the validated in-process snapshot and increments the local change counter. Memory mode writes only to a local table. Persistent mode queues changes without yielding on the gameplay path. A slow save cannot clear a newer dirty generation.
6. One periodic dispatcher checks sessions each second. Dirty profiles become eligible after the configured interval from load or last confirmation. Idle sessions skip ordinary saves and renew the lease before expiry. Network requests are serialized per user. Separate players can flush in parallel.
7. On departure, mark closing before the final flush. Shutdown requests all outstanding releases and waits up to 26 seconds, including already departing users. If a write is underway, release follows that write. Confirmed release stores the final profile and clears its lease atomically.

## Reliability contract

Default interval 60 seconds, lease 180 seconds. The interval must be 15–300 seconds and the lease at least twice the interval plus 30 seconds, at most 1200. Use positive whole seconds. The lease uses server epoch time. Progression pauses during the final 15 seconds if renewal is overdue. Lost ownership blocks further writes. A second server must wait for release or expiry. A lost server cannot replace newer data because each commit checks user, token, expiry and expected revision.

Each operation has up to four attempts. Both standard read and write budgets must be available. Waits use 1, 2 and 4 seconds plus jitter. Temporary failures retain dirty state and schedule another attempt after eight seconds while the lease allows. Confirmed operation IDs identify a retry after a lost response. Roblox can invoke an UpdateAsync callback multiple times. It never waits or awards a live reward inside that callback.

**Crash exposure** spans the period since the last confirmed save, usually up to roughly one interval plus service latency. Throttling and outages extend it. Dirty data in RAM cannot survive a crash. After a crash the previous lease may block reconnects for up to its remaining lifetime. No promise of lossless crash recovery or immediate lock takeover is made.

## API for all future gameplay work

Use the existing instance supplied by Bootstrap. Never instantiate a second profile manager for a feature. Use `profiles.get(userId)` for a defensive copy, or nil if unavailable. Mutate only through a synchronous, non-yielding server callback.

```luau
local profile, reason = profiles.update(player.UserId, function(draft)
    -- After the server has checked eligibility and exactly-once conditions.
    if not currency.grant(draft, "gold", amount) then
        return "Invalid reward"
    end
    return nil
end)
```

A returned reason, thrown error, invalid schema or unserializable draft rejects the entire change. A successful return means accepted in memory. Only an acknowledged durable write means Saved. Keep callbacks free of irreversible side effects. Use stable transaction IDs before introducing external rewards. Never expose a client-selected grant. Keep save, close and shutdown lifecycles inside this service.

## Networking

DungeonSession handles Sync, Roll, Equip and Unequip. Roblox supplies identity. The server validates ownership, slot, limits and timing. Sync and Tuned deliver only the requesting player's projected items, equipped UID, wallet, counters, effective luck, cooldown, odds rows and settings. Status carries a storage mode and status string. Error never grants anything. DungeonTuning checks creator identity and settings bounds. No remote can select a persistence mode, supply profile data, release locks or trigger a datastore write directly.

[Roblox DataStore guidance](https://create.roblox.com/docs/cloud-services/data-stores) · [Internal technical reference](../01_Technical_Architecture_and_Code_Standards.txt)

## Combat boundary

CombatClient binds mouse, keyboard, gamepad and touch controls. It predicts a shoulder movement and timers. DungeonCombat accepts exactly Basic or Skill and a near-unit horizontal Vector3. CombatService checks request spacing, subscription, profile lease, character, movement, equipped UID and independent cooldowns with a shared 0.2 s lock. It selects living enemies by shape, distance, vertical separation, collidable line of sight and target cap. Other players cannot be targets. The client supplies no damage, enemy ID, reward, timestamp or receipt. Swing, Warn and Hit are public visuals. Reward and the Progress projection are private.

EnemyService ticks five slots at 10 Hz, using direct steering and visibility in the open courtyard. Death seals the slot before payout. Only living, connected contributors within 60 studs who dealt at least 10% of max HP and hit in the last 15 seconds qualify. Death, leaving or completed leash return clears credit. Respawn assigns a new GUID. Equipment.reward checks the receipt and stages all grants together through PlayerDataService.update. The last 64 receipts provide a second replay check. Persistence uses normal autosave and release. An interrupted server before acknowledgment can lose pending progress.

Extend CombatConfig with a catalog ID, kit and action or enemy definition plus spawn. Extend AbilityService for new targeting rules, EncounterModels for new silhouettes and CombatEffects for new shapes. Keep eligibility and damage on the server. Obstacle navigation and larger encounter scaling require further work.

## Forest Entrance preview

CombatService passes its existing enemy factory, one-enemy AI step, stat service, profile engine and HUD sync into DungeonService. DungeonConfig supplies the Easy route. DungeonRules generates waves and chooses two distinct chests. ForestMap creates only run-owned instances at a dedicated X offset. A private slot list, player-bound prompts and an opaque run ID isolate combat and exit. The server selects rewards, validates proximity, current stage and guard state, and removes the run on leave, failure, disconnect or shutdown. Geometry is in the same Workspace and can replicate to other clients. This is logical solo isolation, not a reserved server.

ForestHud layers a timer, objective, personal lighting and a local zoom cap and ambient AudioPlayer loops over the existing combat controls. Its lobby card and results never grant rewards. See [test scope](AREA_1.md).

DungeonRules.center defines the winding corridor shared by geometry and server bounds. ForestMap creates physical perimeter walls, sealed cave doors, the Moonwell and moving wisps. DungeonService handles player-bound interactions and objective changes. Spore Bloom and Sentinel windups store server-selected circles, sent to the player before a horizontal distance check on impact. Overlapping circles from one attack apply damage once. ForestHud restores previous zoom, atmosphere, fog and time on a result.

## Forest rendering

ForestMap owns the server floor, stones, boundaries and objective seals. ForestHud applies player-local lighting and restores it on exit. Twistwood creates a reusable client mesh from Blender ring data. The server supplies native branches that remain visible if creation fails. Geometry has no authority over collision, rewards or profiles.

Run `blender --background --factory-startup --python twistwood.py -- ../../outputs` from the repository root. Inspect Twistwood.blend and compare the two lines of rings.txt to strips and points in src/client/Twistwood.luau. The format uses 12 vertices per ring and hundredths of a stud in Y-up coordinates. Test client access and memory fallback before distribution.

### Area 1 Blender environment

Run `blender --background --factory-startup --python forest_kit.py -- ../../outputs` at repository root. The generator writes ForestKit.blend and combines quantized geometry with forest_render.lua into src/client/ForestArt.luau. Edit the template and regenerate. Each coordinate is packed at 1/80 stud. The Blender scene includes 15 studies. The client builds seven reusable templates alongside Twistwood. Reusing the flagstone for trim and walls and using simple gold branches for crests avoids the client allocation failure seen with separate templates. Memory availability varies by device. If creation fails, existing native parts remain available for missing replacements. Each run owns its visual copies, attached to their anchors, including seal trim that disappears with the seal. The template cache lives for the client session. Server gameplay and persistence are unchanged.
