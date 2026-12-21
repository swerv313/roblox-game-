# Stage 4 · private solo Forest Entrance

The shared start place retains both local arenas, Retry and Next Arena. The pilot adds a separate **Private pilot** button on the Forest briefing for the owner (124119576) in a published Development server. Studio keeps the normal route. The Forest destination has no courtyard encounter spawns, lobby module or Ruins assets. The spawn platform handles arrival and unsuccessful runs. A successful private clear keeps the scenery and locks the character at the trailstone. Retry replaces the scene after admission. Lobby keeps the scene until departure, including during a failed transfer. Retry stays in the reserved Forest server. Lobby returns via a fresh handoff. Continue to Ruins through the existing lobby route.

## Deployment and rollback

1. Keep RNG DUNGEON (10788700143) private. In Creator Dashboard → Audience → Advanced settings → Access Control for Places, verify **Secure within universe only**, no direct-access override for Forest, third-party teleports off. Verify owner, permissions and version history. The start place is 138463859862025.
2. Forest Entrance is already provisioned at 135870310124963 (Roblox default display name). Build with `rojo build pilot-forest.project.json -o Forest-Entrance.rbxlx`. Update only that destination. Never publish a standalone preview or the Forest build over the start place.
3. Use config/shared/StorageConfig.luau on both places. The private servers share DungeonRNG_Dev_Profiles. The Forest Studio preview forces Memory. The start place still uses Development in Studio. Both disable travel in Studio.
4. Publish the Forest receiver first and verify its published version. Then publish the start place. PilotConfig.enabled gates **new lobby departures only**. The deployed Forest receiver has this flag off, the lobby has it on. Both accept valid inbound transfers. A rebuild with the flag on behaves identically in Forest.
5. To drain, publish enabled=false in the lobby. Keep both readers serving transfers until all active runs return. Older servers retain their existing config. Never reset the namespace or restore profiles for code rollback.

## Private deployment · 21 December 2026

- Forest v3 and lobby TC79 published with private audience. Checked Secure within Universe only at both experience and destination level.
- Forest Studio Memory preview loaded 2,694 MeshPart instances in the sampled run. Four consecutive leave and re-entry cycles produced new run IDs with movement released on the floor. The combined lobby regression ran 24 simulated clears.
- Roblox Player loaded the Development profile. The reserved Forest job claimed the owner ticket, consumed the transfer marker and started a run. The equipped weapon, level and XP matched the lobby. The bag exceeded normal capacity before departure.

## Transfer and failure handling

- The server checks identity, source, current position, equipped weapon, level, readiness and active run. Only the opaque 36-character generation travels in TeleportData. The server chooses a fresh reserved server ID for each departure.
- TransferService freezes writes and checkpoints the existing Development profile. A 90-second ticket in DungeonRNG_Dev_Forest_v1 binds the account, reservation, destination, run and saved revision. Registry entries expire after 150 seconds. One destination job may claim a ticket. A matching durable marker is consumed under the normal session lock. A normal rejoin discards abandoned pilot state.
- PlayerRemoving releases the lease. Arrival retries a busy lease for up to 18 seconds. Invalid or unconfirmed admission requires a fresh lobby join. If a server crashes, the original 180-second lease can delay recovery. Never force unlock it.
- Immediate failure, matching TeleportInitFailed or a 40-second watchdog attempt cancellation. Resume only on confirmed recovery. If cancellation cannot be confirmed, reconnect through the start place. The loading GUI contains no profile information.
- A clear settles the matching run and its equipment in one profile draft. Retry rotates the run ID. Profile changes persist via existing autosave, departure and transfer checkpoints. No new permanent store, party routing or streak reward. Admin test overrides remain server-local.

## Verification

Local Luau tests cover ten simulated clears, duplicate attempts, wrong source, missing reservation, wrong account, stale callbacks, failed send, timeout, lease contention, return and ticket replay. Studio tested 24 local clears with fake transport and real map construction. The default release and offline Lobby and Forest previews still use Memory. Native verification found 17 templates in default, 8 in Forest, 0 in the Lobby preview.

The first live Forest clear took 2:42 with 25 defeats. Development data after reload showed one exit receipt, +65 XP, +40 gold, +6 essence and one overflow copy with previous equipment identities intact. That run exposed a move to the empty platform. After the fix, Studio simulated three private clears in addition to 24 local clears. The original position, disabled prompts, payout count and cleanup passed.

### Required private client checks before sign-off

- [ ] Record both place versions, player level, XP, gold, essence, equipment UIDs, equipped weapon, unlocks, settings and bag capacity. Verify the pilot button is absent for a second account and direct Forest access fails.
- [ ] Use the Roblox app. Enter through Private pilot. Verify the loading screen, floor, all six rooms, collisions, native meshes, audio and a second fresh reservation. Verify the original local routes independently.
- [ ] Confirm the trailstone, lighting and art remain behind results on a fresh private server. Retry twice, check movement after landing, then return to Lobby.
- [ ] Test death and early leave. Verify no clear payout, then test Retry and Lobby on each result.
- [ ] Clear with normal and full bags. Exercise the trailstone repeatedly. Verify exactly one payout per clear, UID preservation, overflow stacks and Ruins unlock after return and after rejoin.
- [ ] Perform ten retries and ten full round trips. Record join-to-control time, memory, frame time and failed arrivals. Repeat on a physical phone.
- [ ] Simulate disconnect on departure and arrival, service failure and a second device join with Development accounts. Verify lease protection and no duplicate equipment. Never test on Production.

The remaining live checks above are pending. See [Roblox teleport guidance](https://create.roblox.com/docs/projects/teleport). Stage 5 and Arena 3 remain on hold.
