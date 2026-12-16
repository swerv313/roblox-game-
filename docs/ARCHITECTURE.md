# Phase 01.5 · Profile ownership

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
