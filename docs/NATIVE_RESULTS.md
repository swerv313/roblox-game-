# Roblox native mesh verification · Team Create 51

The owner imported 17 Blender GLBs. All have distinct Roblox IDs and their sizes and triangle counts match the [manifest](native-manifest.json). Every mesh returned face colors and UVs on inspection. No extra uploads. The full project includes seven Forest, nine Ruins and one Shared template in src/client/NativeArt. The offline Forest build includes Shared and Forest only. Lobby has none. Server gameplay, collision, rewards and DataStore settings were unchanged.

## What changed

Roblox centered the imported vertices. That displaced trunks, mushrooms and other props from the anchors used for the original Blender kits. ArtLibrary now restores the original local center multiplied by the final scale, including helmet rotation. The check_assets test derives those centers independently from the packed Blender vertices and checks the built template sizes, IDs and collision flags. Update origins, models and manifest together on any re-export. Each kit still supports its existing packed fallback when a template is absent. Keep asset permissions for RNG DUNGEON when moving or sharing these builds.

## Results

[Visit data](native-visits.csv) · [Earlier controls](ARENA_SOAK.md)

Two fresh Play sessions ran 24 visits each, first on initial import and then after alignment. Each used ffrrfrfrfrfrffrrfrfrfrfr, alternating and repeating the same server Enter and Leave actions. The aligned session checked 49,433 loaded model instances across the visits, with zero unexpected IDs. Both sessions counted 216 native template selections per 24 visits. Editable warmup allocations dropped from 20 to 3 (the Ruins atlas, sky texture and sky dome). No subsequent growth in allocation count during either sequence. All exits had zero live editables, zero scope connections and no active art scope.

| Entrance | Previous ready ms | Native ready ms | Previous early FPS | Native early FPS | Native settled FPS |
|---|---:|---:|---:|---:|---:|
| forestEntrance | 778.0 | 293.0 | 61.2 | 47.8 | 60.2 |
| overgrownRuins | 719.0 | 263.5 | 61.3 | 50.9 | 60.2 |

Medians use 12 entries per area and a fixed camera, with the first 0.85 seconds after KitReady sampled. KitReady measures script completion and does not wait for all streaming or GPU work. Earlier ready times shift that FPS window earlier in the loading process. Settled FPS is a separate four-second sample per arena after two seconds, at the entrance only. The prior series B ran after the control tests. Studio memory and frame timings vary across sessions.

| Aligned session | Total MB | BaseParts MB | Mesh MB | Instance count | Unparented |
|---|---:|---:|---:|---:|---:|
| Initial | 2893 | 4 | 3.6 | 66363 | 37 |
| Exit +0s | 3310 | 303.7 | 3.6 | 66364 | 40 |
| Exit +5s | 3309 | 303.6 | 3.6 | 66364 | 40 |
| Exit +15s | 3312 | 303.4 | 3.6 | 66364 | 40 |
| Exit +30s | 3091 | 37.5 | 3.6 | 66364 | 40 |
| Exit +60s | 3042 | 21 | 3.6 | 66364 | 40 |
| Exit +90s | 3028 | 16.1 | 3.6 | 66364 | 40 |

Native models relieved the editable budget. They did not eliminate the transient BaseParts spike. Prior attachment-only controls reproduced growth without the renderer. Delayed reclamation is consistent with the results. The engine subsystem responsible and long-run memory stability on actual devices remain unproven.

Use tests/arena_soak.studio.lua for repeat entry and ID validation and tests/arena_retries.studio.lua for one-service clears with simulated kills and fake rewards. This separates actual client loads from completion testing. Manual Retry and Next clicks after real wins, full combat FPS, mobile memory and all-angle art review are still outstanding. Do not start Arena 3 or migration Stage 4 without approval.
