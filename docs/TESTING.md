# Phase 01.5 · Private development test

**Shared Studio verification passed.** [Results and repeat steps](DEV_VERIFICATION.md). The following guide is for a separate isolated test or independent reproduction. Do not repeat the disabled-access test in the shared experience.

## 1. Create an isolated experience

1. Download [DungeonRNG-Phase015.rbxlx](https://raw.githubusercontent.com/swerv313/roblox-game-/main/releases/phase-015/DungeonRNG-Phase015.rbxlx) or build using [README](../README.md). Use **File → Open from File** in Roblox Studio. Check the title before continuing.
2. With the local file open and Play stopped, choose **File → Publish to Roblox**. If prompted for a destination, choose **Create new experience**, never an existing place. Name it **Dungeon RNG – Persistence DEV**, choose your creator account and create it. If Studio offers **Publish to Roblox As…**, use the new experience option there. Do not overwrite the shared experience.
3. Verify in Creator Dashboard that access is **Private**. Keep it private. Reopen the newly created experience from Roblox in Studio. In the Edit command bar, run `print(game.GameId, game.PlaceId)`. The first number is the universe ID. It must be positive and different from the shared universe `10788700143`. A second place within the same universe shares its data stores.
4. In this private test experience only, open **File → Experience Settings → Security**. Turn on **Enable Studio Access to API Services**, click **Save**, then reopen the test place if needed. You do not need HTTP requests or an API key. Never enable Studio access on a live production universe for this test.
5. In Explorer open **ServerScriptService → DungeonServer → StorageConfig**. Change `mode = "Memory"` to `mode = "Development"`. For Studio testing leave both universe fields at zero. For a quicker first test you can change `autosaveSeconds` to 15 and keep `leaseSeconds` at 180. Save the private test edit. Stop and start Play after changing configuration.
6. Open **Output** and press **F5**. Expect **DEV · DATASTORE** and **Data loaded**. Loading may be brief. If you see **Data unavailable**, stop and check Output. Do not proceed as though a blank bag is a successful load.
7. If you also want to join the private test through the Roblox app, set `developmentUniverse` to the private test's numeric GameId and publish the updated code only to that same private test experience. Keep its audience private. This extra step is unnecessary for ordinary Studio Play.

[Roblox publishing guide](https://create.roblox.com/docs/production/publishing/publish-games-and-places) · [Roblox Studio data access](https://create.roblox.com/docs/cloud-services/data-stores)

## 2. Verify real saves

Use the same signed-in account and universe for every restart. Use single-player **Play**, since simulated multiplayer identities can differ. Do not use a real player's production data.

| # | Action | Expected evidence |
| --- | --- | --- |
| 1 | Start with an unused account in the private test universe. | Exactly one equipped Reed Sabre, 0 rolls and 1/30 items. Gold and essence start at zero. |
| 2 | Roll three times with cooldowns. Inspect and equip an item. Record its stats, rarity, bag size and roll count. | 3 rolls, 4 items and the selected item marked equipped. Pending save appears after a successful mutation. |
| 3 | Stay connected through one autosave interval plus network time. | Saving may flash briefly. **Saved** appears only after a confirmed operation. Never treat delayed or unavailable as success. |
| 4 | In Creator Hub for the private test, open Data Stores Manager if permitted. Inspect `DungeonRNG_Dev_Profiles`, key `User_<your numeric UserId>`. Read only. | Envelope contains profile version 2, matching item UIDs, equipped UID, stats, rarity, rolls, balances, settings, discoveries, starterClaimed and luck. Keep personal identifiers private. |
| 5 | Stop Play, close the session, then reopen and press Play. | Same items and equipped UID, stats and roll count. No second starter. Compare with the recorded evidence. |
| 6 | Unequip, roll once, then leave before the next periodic save. Rejoin. | New item and count persist. No weapon equipped. A fresh server is required to prove permanent storage. |
| 7 | Repeat Stop and Play three times without rolling. | Item count and UIDs remain unchanged. A clean release clears the session token. A new claim changes only session metadata. |
| 8 | Use two distinct accounts on the private experience if available. Leave one player while the other stays connected, then shut down normally. | The leaving player's state restores independently. The last player's state restores after shutdown. Neither client sees the other's private inventory. |
| 9 | Stop all tests, disable Studio API access on the private copy and start again in Development. Try Roll. | Data unavailable, no starter, no grant. Restore access, restart and verify the prior good record is intact. |
| 10 | Switch the private copy to Memory and restart. Roll, stop and restart. Then switch back to Development. | Memory clearly says Not saved and resets. The prior development record is unchanged. |
| 11 | Recheck the [admin panel](ADMIN.md) and original inventory flow. | Per-server overrides reset on restart. An owned item above a lowered cap is retained. Odds and item inspection still work. |

There is no public currency, luck or settings grant command. The automated fixtures exercise nonzero values and modified stats. Mark those live cases unverified if there is no legitimate way to change them. Do not modify keys to force tests.

## 3. Interpret failures and clean up

- **Save delayed** means a write is unconfirmed. Stay connected if possible. A service outage can outlast retries.
- **Data unavailable** means no safe profile. Stop the old session, wait for release or up to 180 seconds from its last renewal, and rejoin. Check the universe, mode and security settings. Never remove a lock manually, reset the key or replace data with defaults.
- A crash can lose changes since the last confirmed save. Do not deliberately crash a production server. Use the simulated fault suite for takeover tests.
- Keep the shared place on its agreed configuration, keep the test experience private and disable Studio API access when finished if no longer needed. Record mode, step, observed status, before/after values and failures. Redact player identifiers and tokens.
- Phase 02 requires the owner's confirmation of durable saves. A green simulator result is insufficient.

## 4. Environment controls

| StorageConfig.mode | Allowed execution | Storage |
| --- | --- | --- |
| Memory | Studio or server | Process-local only |
| Development | Published private test in Studio, or explicitly matched developmentUniverse outside Studio | DungeonRNG_Dev_Profiles |
| Production | Non-Studio only, explicitly matched positive productionUniverse, distinct from developmentUniverse | DungeonRNG_Prod_Profiles |

When production is separately authorized, set its universe ID in server configuration and select Production for that deployment. Never publish that configuration for Studio testing. Studio blocks Production before obtaining any store. Development rejects the configured production ID. Access privacy must be verified in Creator Dashboard. The script cannot enforce the experience's audience.

The [README](../README.md) gives exact automated commands. The distribution and schema checks run offline. The Python harness simulates remotes, and tests/persistence.luau injects fake time, budget, errors and lock conflicts.
