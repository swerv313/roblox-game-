# Arena retry and transition investigation · Team Create 47

**Baseline only.** All 17 GLBs were present with position, normal, UV and color attributes, 38–2744 triangles each. The Studio upload directory list was empty at measurement time. Native model hits were zero. No claim of improvement from imports.

[Visit samples](arena-soak.csv) · [Idle and control samples](arena-controls.json) · [Original asset report](ASSET_PIPELINE.md)

## What grew

Two 24-visit Studio Play series ran in the same session. Both mixed repeated re-entry and switches between Forest and Ruins via the actual Enter and Leave requests, with one second after each exit. They used a fixed entry camera and sampled frames for 0.85 seconds. They did not press Retry or Next after a live combat win. Every visit produced a result and removed its folder. No additional editables were created after both kits warmed in each series. All 48 samples had zero live editable references on measured MeshParts, zero retained live editables, zero active scope connections and zero library failures after exit. SceneAnalysisService found 40 unparented objects at every four-visit checkpoint of series A and throughout the series B cooldown. The lobby client instance count held at 66,322.

| Sample | Studio total MB | BaseParts MB | GraphicsMeshParts MB |
|---|---:|---:|---:|
| Fresh lobby | 3118 | 5.6 | 2.9 |
| A after 24 | 3578 | 314.9 | 3.1 |
| A later in lobby | 3320 | 31.5 | 2.9 |
| B start after controls | 3317 | 74.8 | 2.9 |
| B after 24 | 3362 | 114.3 | 3.1 |
| B after 90 seconds idle | 3372 | 103.9 | 3.0 |

A gained 460 MB overall. BaseParts accounted for 309.3 MB of the change. Signals rose from 14.9 to 33.2 MB. During B, BaseParts fell from 305.8 MB after visit 17 to 79.6 MB after visit 20 while visits continued. The drop rules out simple linear growth throughout the test. Some allocations remained above baseline and a separate leak is still possible. Studio process totals include editor and simulation overhead. Do not extrapolate these figures to mobile clients.

## Controls and diagnosis

Eight alternating server builds discarded before Workspace attachment moved BaseParts from 31.5 to 20.7 MB. Eight builds placed temporarily in Workspace without any dungeon entry, enemies from the run controller, client art renderer or rewards moved it from 19.3 to 79.3 MB. Each generated Forest hierarchy had 10,984 descendants and Ruins had 7,250, including non-parts. The second test also held each map for one extra second. These are sequential diagnostics, not independently restarted trials.

Creating and tearing down thousands of world instances reproduces substantial memory pressure without editable art. Deferred engine cleanup is consistent with the data. The samples cannot distinguish physics registration, replication, streaming and allocator retention. No specific script leak was identified. Native MeshParts reduce temporary geometry work but leave the world instance count largely intact. Prioritize profiling the highest-count scenery families before replacing validated colliders or pooling maps. Pooling whole maps could pin the excess memory.

## Replay

- Run tests/arena_soak.studio.lua in a solo Studio client with both arenas unlocked and no active run. It prints the B sequence and six idle samples. A used ffffrrrrffrrfrfrfrfrfrfr. Compare in fresh identical Play sessions. Confirm native counters and actual visible geometry once imports are installed.
- Run tests/map_churn.studio.lua on a solo Studio server in the lobby. Test replicate false and true separately. The variable controls temporary Workspace attachment, not guaranteed replication to a specific client.
- Run tests/arena_retries.studio.lua in Edit. A private clone ran 24 clears on one service, including retries and transitions, using simulated kills and fake rewards. All six waves completed per run, folders were removed and exactly 24 distinct clear receipts were observed. No real rewards were issued.
- Remaining checks include native import parity, real Retry and Next buttons after a clear, longer cooldowns, separate server and client processes and physical mobile device runs.
