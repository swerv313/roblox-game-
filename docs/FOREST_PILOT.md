# Stage 4 · private solo Forest Entrance

The shared start place retains both local arenas, Retry and Next Arena. The pilot adds a separate **Private pilot** button on the Forest briefing for the owner (124119576) in a published Development server. Studio keeps the normal route. The Forest destination has no courtyard encounter spawns, lobby module or Ruins assets. Its spawn platform is for arrival and results. Retry stays in the reserved Forest server. Lobby returns via a fresh handoff. Continue to Ruins through the existing lobby route.

## Deployment and rollback

1. Keep RNG DUNGEON (10788700143) private. In Creator Dashboard → Audience → Access Settings → Access Control for Places, verify **Secure within universe only**, no direct-access override for Forest, third-party teleports off. Verify owner, permissions and version history. The start place is 138463859862025.
2. Build with `rojo build pilot-forest.project.json -o Forest-Entrance.rbxlx`. Use Studio **Publish to Roblox As…** on this file and **Add as a new place** under this experience once. Verify its ID and non-start status. Never publish a standalone preview or the pilot build over the start place.
3. The committed config initially has forest=0 and enabled=false. After verifying access, set the same verified distinct forest place ID and enabled=true in server PilotConfig on both targets. Ensure config/shared/StorageConfig.luau is in use on both. Publish the private Forest reader first, then the private Team Create start place. Review pending team edits before publishing. Keep version numbers in WORKLOAD.md. Do not change audience or production settings.
4. Stop new pilot trips by hiding the button and disabling the server Pilot action on the lobby first. Leave return handling and the destination live until players drain. Then disable PilotConfig and restore the last verified builds if necessary. Never restore a profile snapshot or reset the namespace as a code rollback.

## Transfer and failure handling

- The server checks identity, source, current position, equipped weapon, level, readiness and active run. Only the opaque 36-character generation travels in TeleportData. The server chooses a fresh reserved server ID for each departure.
- TransferService freezes writes and checkpoints the existing Development profile. A 90-second ticket in DungeonRNG_Dev_Forest_v1 binds the account, reservation, destination, run and saved revision. Registry entries expire after 150 seconds. One destination job may claim a ticket. A matching durable marker is consumed under the normal session lock. A normal rejoin discards abandoned pilot state.
- PlayerRemoving releases the lease. Arrival retries a busy lease for up to 18 seconds. Invalid or unconfirmed admission requires a fresh lobby join. If a server crashes, the original 180-second lease can delay recovery. Never force unlock it.
- Immediate failure, matching TeleportInitFailed or a 40-second watchdog attempt cancellation. Resume only on confirmed recovery. If cancellation cannot be confirmed, reconnect through the start place. The loading GUI contains no profile information.
- A clear settles the matching run and its equipment in one profile draft. Retry rotates the run ID. Profile changes persist via existing autosave, departure and transfer checkpoints. No new permanent store, party routing or streak reward. Admin test overrides remain server-local.

## Verification

Local Luau tests cover ten simulated clears, duplicate attempts, wrong source, missing reservation, wrong account, stale callbacks, failed send, timeout, lease contention, return and ticket replay. Studio tested 24 local clears with fake transport and real map construction. The default release and offline Lobby and Forest previews still use Memory. Native verification found 17 templates in default, 8 in Forest, 0 in the Lobby preview.

### Required private client checks before sign-off

- [ ] Record both place versions, player level, XP, gold, essence, equipment UIDs, equipped weapon, unlocks, settings and bag capacity. Verify the pilot button is absent for a second account and direct Forest access fails.
- [ ] Use the Roblox app. Enter through Private pilot. Verify the loading screen, floor, all six rooms, collisions, native meshes, audio and a second fresh reservation. Verify the original local routes independently.
- [ ] Test death and early leave. Verify no clear payout, then test Retry and Lobby on each result.
- [ ] Clear with normal and full bags. Exercise the trailstone repeatedly. Verify exactly one payout per clear, UID preservation, overflow stacks and Ruins unlock after return and after rejoin.
- [ ] Perform ten retries and ten full round trips. Record join-to-control time, memory, frame time and failed arrivals. Repeat on a physical phone.
- [ ] Simulate disconnect on departure and arrival, service failure and a second device join with Development accounts. Verify lease protection and no duplicate equipment. Never test on Production.

Real client results are pending. See [Roblox teleport guidance](https://create.roblox.com/docs/projects/teleport). Stage 5 and Arena 3 remain on hold.
