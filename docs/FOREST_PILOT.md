# Stage 4 · private solo Forest Entrance

The shared start place retains both local arenas, Restart and Continue. The pilot adds a separate **Private pilot** button on the Forest briefing for the owner (124119576) in a published Development server. Studio keeps the normal route. The Forest destination has no courtyard encounter spawns, lobby module or Ruins assets. The arrival platform may appear during profile loading. Upon boss defeat the server stops combat and settles rewards, then shows the result after the animation. The character stays in the room. The Forest trailstone and Ruins portal are scenery. Neither pays out.

- **Continue** starts Ruins locally from Forest. In private Forest, a verified return ticket carries the onward request to the start place. After admission the client requests Ruins through the normal level, equipment and clear checks. An older lobby server may land in the courtyard instead. Continue is disabled in Ruins.
- **Restart** releases the scene on successful admission and starts a new run. Private Forest retries remain in the reserved server.
- **Back to Lobby** releases the local scene or uses the existing return handoff. Failed transfers retain the result for retry.

Studio verification used 36 simulated clears across three fixtures. A separate offline Memory playtest simulated killing blows with real boss models and checked the Forest and Ruins results, Ruins fade, local continuation, restart and courtyard cleanup. Handoff tests verified onward intent and replay rejection. The earlier live early-leave, retry and lobby checks predate this change.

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

### Acceptance evidence · 21–22 December 2026

**Decision — keep Stage 4 open.** The target was private Lobby TC83 and Forest TC5. These are the reported deployment versions. Player did not expose a version stamp for each running server. The recovery change below postdates these sessions.

#### Windows Roblox Player · Development

- Started at level 14, 103/320 XP, 1,572 gold, 256 essence, 58/30 bag, Sun Reliquary equipped, clearedArena 2, compact off. Compared the saved item records including UIDs, equipped UID, settings, unlocks, currencies, XP and 59 receipts before and after the first round trip. All matched, with 58 distinct item identities. No private keys or UIDs are published here.
- Two Private pilot entries reached a rendered Forest path with enemies, waterfall, lanterns and bridge. On the first, the preparation message appeared, the loading platform was visible around 5.1 s and room one was visible by 8.6 s. The second showed room one by about 8 s. These are observations after clicking, not exact control timings or proof of distinct reservation IDs.
- Three early leaves on the first visit showed zero rewards. Two Restarts returned to the path and Back to Lobby restored the courtyard. On visit two, Roblox Respawn ended the run with zero rewards and Restart loaded Forest again. Count one observed cross-place round trip and three restarts, no observed failed arrivals. A later fresh app join showed the same balances and weapon. The local Ruins route reached Forgotten Gateway, then Leave and Back to Lobby returned to the courtyard with zero rewards.
- **Reproduced defect.** A private reset exposed the empty spawn pad behind Run ended because the dead character cannot hold the arena scene. ForestHud now shows a noninteractive backdrop behind that result through respawn until the new floor is ready. It does not change initial profile loading or hide a successful clear. In an offline Studio reset with the private role attribute, the card and backdrop survived respawn, then the backdrop disappeared on retry. Still requires private republish and Player verification.

#### Isolated Studio and Luau · no live clear credit

- The six-wave fixture passed 24 local and three simulated private clears. It checked gates, summons, shield, portal without a payout prompt, room retention, one payout and scene disposal. The rendered Memory fixture moved a test character to the boss and invoked the defeat handler twice with other enemies present. It checked the fade at two seconds, held position, one paid exit with one equipment entry, fresh run ID, a single arena folder and release on return.
- First rendered sequence completed 13 synthetic clears, including six restarts, three local Continue transitions and three courtyard returns. Both bosses faded before results. Observed defeat-to-card intervals were 2.67–2.79 s, local request-to-unanchored samples 480–627 ms and per-run p95 frame times 18–20 ms. Result scenes contained 2,645–2,690 MeshParts. Studio client total memory at results ranged from 2,836 to 2,873 MB. One second after each return there were zero arena folders and 2,848, 2,845 and 2,852 MB. This small sample cannot rule out retained resources.
- Attempt 14 ended in character death before settlement. A repeat showed health dropping from 122 to 84 across four results. The disposable fixture then restored health to isolate scene churn. Studio became unresponsive before further measurements could be verified. Cause undetermined. No healing or test hooks belong in a published build. Retest in short batches with the Player closed and record memory after 30 seconds idle as well as immediately after return.
- Local Luau suites and build parity passed. In-memory tests covered full-bag stacking, receipt replay, failed saves, service outages, lost acknowledgements, stale tickets, source disconnect, onward intent, wrong-user denial and ten simulated private settlements. The added interrupted-arrival case checks a second writer is denied, the abandoned lease expires and equipment identities and balances survive. It uses fake storage and a simulated clock.

#### Follow-up verification · 22 December

Forest Team Create initially reported “Server did not start [0]”. Retry connected to the expected place and the pre-change HUD matched source. Saved Forest TC6 without publishing. Confirmed the server logged Memory in Studio before testing. The preview simulated the private role by setting the player attribute only in Play. After a forced character death, the recovery layer filled the 1,736 × 772 viewport behind the card, remained through respawn and disappeared on re-entry.

Ten additional Leave → Restart cycles ran in pairs through the preview's remote. Each replaced the run ID, released the root on the path, removed the cover and produced exactly one arena folder with 2,650–2,707 MeshParts. Request to observed unanchor took 383–500 ms with polling every 80 ms. This measures local entry, not network teleport latency. This preview tears down on Leave because it lacks a live arrival ticket. It does not reproduce the reserved server's held scene.

| Studio client sample | Total memory (MB) |
| --- | ---: |
| Before entry | 2,888 |
| First Forest entry | 2,996 |
| After death | 2,969 |
| Ten restarts, sampled one second after release | 3,010 / 3,008 / 3,009 / 3,024 / 3,026 / 3,018 / 3,017 / 3,029 / 3,031 / 3,032 |
| After final Leave, then idle | 3,001 / 2,997 |

No arena folder remained. Idle memory was still 109 MB above cold startup. Repeat with a warmed baseline and longer idle samples before drawing a leak conclusion. The earlier freeze remains unexplained.

All nine Luau scripts and the standalone build check passed. The additional handoff test ran ten simulated round trips with different jobs and reservations. Each rejected a superseded run's payout and a duplicate exit, paid the current run once, checked alternating onward intent and compared item identities at both ends. A final simulated device rejoin preserved the inventory. These passes do not count toward ten published round trips.


Lobby also reconnected on Retry after the same Team Create error. Its HUD matched TC83 before the change. Verified the updated source in both edit sessions. Lobby TC84 and Forest TC6 are saved only. Private publication and fresh server validation are pending. Published client observations refer to TC83 and TC5.

#### Remaining manual evidence

The desktop input driver could operate buttons but could not sustain movement through combat. Complete the checklist below in fresh private servers. Record server versions and distinct reservation evidence, the custom loading screen, actual movement, audio and collisions. Use a second authorized tester for visibility and direct access checks. Use a separate Development test profile for normal bag capacity. For each clear compare the exit receipt and reward delta separately from kills and chests, then compare UIDs and overflow copy counts after rejoin. Check a combat death separately from Respawn. Repeat the ten-retry and ten-round-trip series on desktop and a physical phone, recording device, graphics level, control latency, frame times, memory after idle and every failure. Test interrupted transfers and competing sessions with isolated Development accounts before sign-off.

### Required private client checks before sign-off

- [ ] Record both place versions, player level, XP, gold, essence, equipment UIDs, equipped weapon, unlocks, settings and bag capacity. Verify the pilot button is absent for a second account and direct Forest access fails.
- [ ] Use the Roblox app. Enter through Private pilot. Verify the loading screen, floor, all six rooms, collisions, native meshes, audio and a second fresh reservation. Verify the original local routes independently.
- [ ] Confirm the death animation precedes results and the player stays in each boss room. Test Continue from a fresh private Forest into a new lobby server. Restart twice, check movement after landing, then return to Lobby.
- [ ] Test death and early leave. Verify no clear payout, then test Restart and Back to Lobby on each result.
- [ ] Clear with normal and full bags. Check a boss kill with summoned enemies still alive and verify that the glowing portal cannot pay again. Verify exactly one payout per clear, UID preservation, overflow stacks and Ruins unlock after return and after rejoin.
- [ ] Perform ten retries and ten full round trips. Record join-to-control time, memory, frame time and failed arrivals. Repeat on a physical phone.
- [ ] Simulate disconnect on departure and arrival, service failure and a second device join with Development accounts. Verify lease protection and no duplicate equipment. Never test on Production.

The remaining live checks above are pending. See [Roblox teleport guidance](https://create.roblox.com/docs/projects/teleport). Stage 5 and Arena 3 remain on hold.
