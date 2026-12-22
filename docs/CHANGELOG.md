# Changes

## Stage 4 · private Forest recovery candidate

A failed private Forest run now covers the spawn pad behind the results until the new floor is ready. Successful clears still show the boss room. Added interrupted-arrival and simultaneous profile ownership coverage. [Player observations, Studio measurements and remaining checks](FOREST_PILOT.md#acceptance-evidence--2122-december-2026).

## Boss room rewards · Lobby TC83 and Forest TC5

Both Sentinels now collapse and fade over 2.65 seconds. A server-confirmed defeat settles the existing reward once, stops hazards and keeps the room visible through the decision. Continue starts Overgrown Ruins after Forest. Restart creates a fresh run. Back to Lobby leaves the scene. The Ruins portal still lights up and has no payout trigger. Continue is disabled at the current end of content. [Pilot checks](FOREST_PILOT.md).

## Private Forest results

Keep the cleared Forest visible until Retry or Lobby. Disable finished interactions and release the retained scene on retry, departure or shutdown. Local arena progression is unchanged. [Verification](FOREST_PILOT.md).

## Private Forest v3 and lobby TC79

Enabled owner-only reserved Forest travel in the private Development experience. The original routes remain available. Added a memory-only Forest Studio preview, disabled-departure and return-during-drain tests, and verified secure access. [Pilot results](FOREST_PILOT.md).

## Team Create 78 · Private Forest pilot preparation

Added the disabled owner-only travel route, reserved server adapter, protected return, retry receipts and Forest-only build. Fixed the carrier reward lookup to use the active dungeon definition. [Deployment and checks](FOREST_PILOT.md).

## Team Create 71 · Overgrown Ruins bridge approach

Closed the exposed sides at the ravine bend with overlapping solid stone. Added moss, ferns and trailing ivy to the wall faces. Moved the first pair of guardians and their foundations 24 studs farther along the bridge to clear the entrance rail. Lighting and progression unchanged.

Observed actual Forest completion → Next Arena and Ruins completion → Retry before the scenery edit. Both landed on solid ground. Forest Retry after a live clear was not selected. Trunk checks found no visible wall intersections across 93 trees. Some upper trunks overlap invisible containment volumes. Studio inspection after the edit covered both approach corners, seven layout seeds with 246 added wall samples each and 24 simulated clears.

## Team Create 68 · Retry and Next Arena landings

A Ruins retry left the character on the baseplate at Y 2.7 with the floor at Y 180.16. Entry previously released physics immediately on map creation. DungeonService now anchors the root with velocity cleared. ForestHud checks the matching run folder and five collidable ground samples on both sides of a heartbeat. The server checks the run ID and floor before release. Leave and timeout restore the original anchor state. A missing acknowledgement returns the player to the lobby after 20 seconds. No persistence or reward changes.

RuinsMap places boundary trees on mossy ridge shelves above the crags, keeps the ravine aligned to its bridge, and moves the rear grove behind the court. Seven geometry seeds passed trunk clearance, wall, rail and floor checks.

Studio verification on a Development account with both arenas unlocked

- 32 repeated live entry/exit cycles plus six after final shelf adjustments. No falls observed. The last 18 also required a settled height after 1.6 seconds. Run tests/arena_landing.studio.lua from the client lobby for six entries. A preliminary fixed 1.15 second scenery deadline failed once, so the test now waits separately for KitReady.
- Two actual Retry clicks per arena after Leave and two Next Arena clicks using a simulated Forest completion result. Matching new IDs on both sides, unanchored characters, settled near Y 2.72 and 182.86. No live reward claims. Full clear-to-button runs and physical device testing remain outstanding.
- Isolated Studio tests passed 24 consecutive clears, eight additional cycles, one Ruins run, stale and duplicate ready messages and missing acknowledgement timeout without extra payment. Rojo main, lobby and forest builds and asset checks passed.

## Team Create 53 · Forest paths and native scenery alignment

The GLB import turned local X and Z around. Applying the Blender origin alone left trunks and stonework displaced from their server collision. ArtLibrary now corrects the rotation for native templates only. Studio Edit test `tests/native_alignment.studio.lua` compares source vertices to imported geometry at unit scale. Maximum nearest-vertex error across 17 meshes fell from 8.312 to 0.014 studs. This checks geometry, not materials or every collision face.

ForestMap reserves the trail before planting trees, keeps the spring clear, aligns both bridge landings and gate approaches, and backs hard scenery with solids by default. Trunks have stepped collision and seven roots matched to Blender tips. ForestArt uses the path direction for pavers and dresses both wall faces without overlapping arch kits. Ground cover, particles and portal effects remain passable.

Studio checks passed for six Forest seeds including path sweeps, gate release and cave walls. Ruins passed six gates, 1,312 wall casts, 1,252 floor/riser samples and 290 rail casts. The isolated service completed 24 runs with unique receipts. Live Studio entry and exit alternated between arenas with no mismatched mesh IDs. Walking into the east spawn tree stopped the character near world X 918 on both visits. Retry and Next UI clicks, complete live clears and physical mobile tests remain unverified in this pass. No data, rewards or travel changes.

## Team Create 51 · native Blender scenery

Integrated 17 owner-imported MeshParts, restored Blender origins, added Rojo template checks and recorded [native retry and transition measurements](NATIVE_RESULTS.md).

## Team Create 47 · asset lifecycle and offline previews

Added [immutable scenery conversion, GLB export, budgets and measurements](ASSET_PIPELINE.md), isolated [build roles and simulated handoffs](MIGRATION_1_3.md). No live travel, public release or storage switch.

## Overgrown Ruins · Twilight · Team Create 43

Rebuilt the shrine stones, paired inward-facing knights with tracking helmets and bronze bridge fire baskets in Blender. Added a violet star field, cleared waterfall planting, realigned approaches and moved the reliquary to the temple. Both bridge waves share one title. Reduced impact volume and camera shake, moved projectile and Sentinel presentation to render frames and replaced the pillar prompt with a server-checked walk-in portal. Existing rewards and saves are unchanged.

## Overgrown Ruins · Night bridge · Team Create 41

Rebuilt encounters four and five on a rising viaduct over water. Added the sealed throne entrance, controlled walk, falling rock and throne destruction, delayed health bar and lit pillar exit. Revised Blender knights and foliage, shared texture atlas, night lighting, streamed fallback visibility, trunks, roots, runes, cache and barriers. Combat progression, saves, loot and admin tuning remain unchanged. [Playtest report](AREA_2.md).

## Personal admin controls · Team Create 38

Open Admin in the lobby or below the objective in either arena. My character adjusts walk speed (8–80 studs per second) and weapon damage (1–100× with the existing 10,000 base damage cap). Select Apply. Load defaults then Apply restores 16 and 1×. Changes last until disconnect. Server retains the existing shared roll cooldown, slots and luck controls.

Local tests passed for isolation, bounds, invalid requests and reset. Studio verified the owner panel in Overgrown Ruins, server speed 16 to 20, displayed damage 53 to 106, tab switching and reset. Actual hits were not measured in this UI test.

## World 1 · Ruins terraces · Team Create 37

RLGSwerve rebuilt the six courts above the baseplate. The road follows the ward centers and rises or falls in steps. Added seven reusable Blender models, local lighting, waterfall spray, knight statues and a high throne with a protected Sentinel entrance. The dispel prompt now waits for the barrier. Arena rewards and save formats are unchanged. [Verification and checklist](AREA_2.md).

## World 1 · Overgrown Ruins · Team Create 34

Added six encounters, arena selection, permanent unlocks, five dungeon-exclusive weapon definitions, a guarded relic and a crystal-and-rune boss shield. No streak bonus or achievement. [Report](AREA_2.md).

## 18 December 2026 · Team Create 32

Climbing above 17 studs no longer ends a Forest run. High perimeter walls, a ceiling at 96 studs and barriers over locked arches contain exploration. A rejected position suspends interaction and progression until the next valid sample without teleporting the player or destroying the run. Death, leaving and completion still work as before.

## 18 December 2026 · Team Create 31

Solid tree roots, larger rock collision, cave backing and Sentinel body contact. The camera moves closer around solid objects. The golden trailstone now grants one weapon every successful clear, including when the bag is full. See [test notes](AREA_1.md).

## 18 December 2026 · Forest collision and animation · Team Create 30

Added server collision for the main forest scenery and bridge rails. Cleared the cave approaches, animated the briars, moved lamps and removed stray masonry. Refined the Blender kit and added creature poses tied to existing combat timers. No progression or balance changes. [Retest](AREA_1.md).

## 18 December 2026 · Area 1 owner retest · Team Create 27

Adjusted tree clearance and camera occlusion, corrected slime proportions, lifted attack warnings above the path, strengthened the Sentinel and added cave-specific rune feedback, warm chest lighting and Studio layout diagnostics. [Results and retest](AREA_1.md).

## 18 December 2026 · Blender scenery · Team Create 26

Dressed six Forest Entrance clearings with mossy cliffs, broken arcades, waterfall pools, layered canopy, lantern-lit caves, blue fungi, a Moonwell crest and a Sentinel shrine. Added the reproducible Blender kit, client rendering template and shared mesh cache. [Tests and limitations](AREA_1.md).

## 18 December 2026 · Forest Entrance · Team Create save 22

Installed the six-clearings build and refined the opening crossing, falling water, tree placement, amber lamps, violet gate seals, light transition, camera and Sentinel silhouette. Included an optional Blender tree with native fallback. Updated the [progression roadmap](DEVELOPMENT_ROADMAP.md). [Checks and open items](AREA_1.md). No reward, storage or schema changes.

## Area 1 revision · standalone test

Replaced the portal with a map table and separated Admin and Forest. Added winding terrain, a 15-stud camera limit, hanging blooms, drifting wisps, ambient audio, interactive caves, a Moonwell and a closing mini-boss. Reduced Scout frequency and recovery healing. Dungeon economy, profiles and later areas remain unchanged.

## Phase 03 · Area 1 playtest · 17 December 2026 · Team Create 15

Added the solo Forest Entrance route, lobby gate, four sealed clearings, optional caves, carrier, Thornblade, run HUD, ambient and combat audio prototype and exit results. Retained Development storage and Phase 02 roll weights. See [verification](AREA_1.md). Later areas on hold.

## Phase 02 fixes · 17 December 2026 · Team Create 12

Moved portrait controls clear of Roblox touch zones, split the short landscape HUD, added input-specific prompts, improved hit text and balanced combat volumes. Idle enemies skip redundant rendering and dead slots release model references. [Retest](PHASE_02.md#version-12-retest)

## Phase 02 · Combat prototype · 2026-12-17

Shared RNG DUNGEON version 9 adds melee and magic, equipped stats, a health and XP display, timed abilities, hit feedback, practice posts, two slimes and a sentry. Profile v3 integrates enemy drops, levels, currency and bounded reward receipts with PlayerDataService. Existing development and production stores retain their original separation. [Report](PHASE_02.md) · [Acceptance checklist](TESTING.md)

## Shared development storage · 2026-12-17

RNG DUNGEON version 8 now uses Development. Verified a real autosave and pending exit save across three restarts. [Evidence](DEV_VERIFICATION.md). No production access or public publishing.

## Phase 01.5 · 2026-12-17 · Awaiting real development save verification

- Saved shared Team Create version 7. Memory remains the safe default. No public publish.
- Added isolated stores, validated profile v2 migration, session leases, revision checks, batched autosaves, departure and shutdown flushes.
- Added private storage status, saved equipment stats, rarity, permanent luck factors and failure tests.
- Owner reported 17/17 Phase 01 manual passes. Studio API access prevented successful real development writes. [Report](PHASE_015.md)

## Owner tuning · 2026-12-17

Team Create version 6 adds [current server controls](ADMIN.md) for cooldown, inventory and odds. Owner Play checks passed for apply, full bag, odds and resetting defaults. Non-owner rejection was verified with simulated players.

## Phase 01 · 2026-12-17 · Awaiting owner tests

- Added a local memory profile, validated transactions, balances, starter gear, free rolls and one equipment slot.
- Added a courtyard, cosmetic gear, private HUD, inventory and effective odds. The gate and dummy are placeholders.
- Added regression, distribution, simulated multiplayer and failure checks. [Phase report](PHASE_01.md)

## Phase 00 · 2026-12-16 · Approved to proceed

- Added a reproducible local Rojo build with a 96 × 96 anchored floor and neutral spawn.
- Added server and client startup diagnostics and a validated, versioned readiness snapshot.
- Added protocol tests, build instructions, reference links and manual acceptance checks.
- Preserved the existing design files, team workflow and shared Studio scene. No publishing, player data or gameplay changes.
