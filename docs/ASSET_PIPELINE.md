# Forest and Ruins asset review

## Current deployment

[Team Create 51](NATIVE_RESULTS.md) uses all 17 imported Blender MeshParts. The following sections describe the prior conversion baseline and fallback.

## Decision

Use ordinary imported MeshParts for finished assets as they pass visual and permission review. Preserve the current Blender geometry through an immutable conversion path until then. Fixed topology still charges a device-dependent editable budget. It cannot guarantee enough headroom for a growing catalog. Packed Luau modules also stay loaded after require. Splitting build roles addresses that separate cost.

Before this change Forest kept seven mesh templates and shared Twistwood. Ruins used nine templates, Twistwood, a procedural dome and two editable images. Rebuilding kits during transitions competes with still-referenced content and transient allocations. A budget failure could stop later templates. Studio does not give an exact editable byte limit or establish the failure threshold of a phone. See [EditableMesh memory limits](https://create.roblox.com/docs/reference/engine/classes/EditableMesh) and [AssetService conversion](https://create.roblox.com/docs/reference/engine/classes/AssetService#CreateDataModelContentAsync).

## Runtime

- ForestHud starts one ArtLibrary scope for the current folder. A generation counter and serialized construction prevent overlapping builders. Result or folder removal ends the scope. Run connections, templates, retained editables and sky overrides are released. Decorative clones and child listeners follow their server anchors. RuinsMap and ForestMap keep gameplay geometry, collision and anchor transforms.
- Prefer matching URI MeshParts. Otherwise build each packed template once, make opaque non-editable content, create the part and destroy the temporary editable. Both sky and shared foliage/stone atlas use the same conversion. No permanent asset upload or reusable Roblox ID results from that conversion.
- Unavailable conversion can retain a fixed mesh or original editable for that run. Failed construction warns and skips the affected item. The original scenery remains where available. Check logs and visual completeness, since missing detail remains possible on memory-starved devices.
- Immutable content is keyed by kit/name, with a shared Twistwood key. A maximum of 24 entries is retained across quick visits and cleared 15 seconds after idle. This is an entry bound, not a byte budget. No cross-session cache. Large future kits need native IDs and separate build targets. Cached content can increase total graphics memory.
- Studio-only attributes on PlayerScripts.DungeonClient.ArtLibrary include created, live, peak, baked, retained, failed, native, cached, active and connections. The latter counts scope connections only. Peak includes images. KitReady indicates the renderer returned, not a guarantee every asset loaded.
- Current shared StreamingEnabled remains on (64 minimum, 1024 target studs). Existing anchors handle stream-in. Decorative geometry uses server proxy collisions. Use Automatic render fidelity and box collision on imported visual templates. Keep opaque geometry's existing resolution. Roblox quality settings remain player-controlled. No forced mobile decimation, quality floor, global lighting or streaming range change.

## Studio measurements

[Raw records](art-samples.json) contain old and new renderer comparisons and rows from live entries. mb and after contain total Studio client, GraphicsMeshParts and GraphicsTexture MB, in that order. Timings are medians of four runs per arena on one Studio machine.

| Identical fixture | Live editable mesh references | Instanced triangles | Load ms | FPS | Total MB | Mesh MB | Texture MB |
|---|---:|---:|---:|---:|---:|---:|---:|
| Forest before | 8 | 693,004 | 1113.5 | 60.73 | 3345.82 | 2.96 | 67.25 |
| Forest after | 0 | 693,004 | 1072.5 | 60.71 | 3442.14 | 3.21 | 67.96 |
| Ruins before | 11 | 1,328,138 | 1401.5 | 60.69 | 3362.30 | 2.96 | 67.25 |
| Ruins after | 0 | 1,328,138 | 938.5 | 60.69 | 3456.80 | 3.17 | 68.67 |

The count is the sum of Blender triangles per instantiated visual plus the sky, before culling. It excludes non-mesh game objects. It is not GPU frame throughput. The comparison uses identical cloned anchor sets, a fixed camera, four stable 100 ms mesh-count polls and a 1.5 second frame sample. Baseline first, then new renderer, in one process. Runs include cold and warm costs. First Ruins sample was slower after conversion (1501 vs 1407 ms). Median load fell about 4% and 33%, respectively. FPS was essentially unchanged. Total memory was higher in both later samples, so this demonstrates editable pressure relief, not a total memory saving or proof of no leaks.

Separate live test after warming Forest then Ruins used Forest, Forest, Ruins, Ruins, Forest, Ruins, Forest, Ruins with actual Enter and Leave. All eight returned to lobby with zero live editables and zero active scope connections. Twenty cumulative conversions (18 mesh, 2 image), peak one editable, no additional allocations or failures on those eight visits. Median entry to KitReady was 865 and 632 ms. One-second post-exit totals rose from about 3179 to 3288 MB while the graphics tags stayed near 3 and 64 MB. Idle checks confirmed cached count returned to zero. Investigate retained engine, scene and Lua memory in longer standalone sessions before sign-off.

The separate Studio Edit harness tests eight full server progressions using fresh isolated clones, fake players, simulated kills and one payout per clear. These were not eight real client combat completions. Actual Retry/Next button sequences, long-session leak testing and real device verification remain open.

## Reproduction

1. Run python tests/check_assets.py with Rojo on PATH. Limits in tests/asset_limits.json guard per-model and kit triangles, generated template parity, palette/index bounds, texture dimensions and allocation ownership. Current unique triangle totals are Forest 2966, Ruins 12166, shared Twistwood 1936 and sky 2240.
2. Studio Edit command bar tests include tests/arena_cycles.studio.lua, both geometry scripts, build_roles and art_faults. The fault test deliberately logs one warning. It exercises an isolated failed asset, later success, compatibility retention and repeated cleanup.
3. For live entries, use tests/art_bench.studio.lua in Client with a ready unlocked Development tester in lobby. Change area between forestEntrance and overgrownRuins. The script leaves the run. Record the returned JSON. Do not run on a valuable unfinished session.
4. For matched rendering tests create a local Folder named Tests30 under LocalPlayer. Copy ForestArt, RuinsArt and Twistwood from commit e446e0b there. Insert tests/art_fixture.studio.lua at the FIXTURE comment in art_bench before running once per arena. Use tests/art_compare.studio.lua with the above order first with baseline true, then false. Unload old modules between series by calling both arena render functions with false. Remove Tests30 and stop Play afterwards.

## Native asset handoff

Generate the original .blend libraries with Blender background mode from the project root. For each of forest_kit.py, ruins_kit.py and twistwood.py run `blender -b --factory-startup -P SCRIPT -- OUTPUT_DIRECTORY`. Run `blender -b --factory-startup --python-exit-code 1 -P export_native.py -- OUTPUT_DIRECTORY` against those files. The exporter converts palette materials to corner colors, preserves atlas UV bands, removes layout translations and checks each GLB for a single primitive, colors, UVs and triangle count. Seventeen local exports matched [the manifest](native-manifest.json). Source generators and manifest are versioned. Binary exports are local.

In a private test copy, import the GLBs under the experience owner with vertex colors preserved. Verify orientation, raw size in studs and pivots against the manifest before enabling any template. Compare trunk bases, helmet centers, leaf wind, weapon silhouettes and cave clearance at player height. Use one URI-backed MeshPart per name in StarterPlayerScripts/DungeonClient/NativeArt/{Forest,Ruins,Shared}. Keep names case-sensitive. The template should have unit placement transforms and the manifest dimensions. Use the shared Ruins texture atlas or let the runtime assign it. Ivyfall reuses Bower. A six-face Sky named RuinsSky directly under NativeArt replaces the procedural sky. Check all six asset permissions, horizon seams, hue and lighting restoration. Add explicit native folder mappings to role projects only after validation. The owner subsequently imported the 17 GLBs. Refer to the linked deployment report and checked-in manifest.

## Review on real devices

Test privately on a low-memory Android phone, a recent Android phone and an older supported iPhone or iPad, on automatic and manual low/high graphics. Studio emulation cannot establish device memory limits. Use the same client version, resolution, camera and account unlocks on both builds. Record cold launch, each door, boss intro and idle lobby after 15 and 60 seconds. Record graphics tags, total memory, client warnings, frame-time spikes, missing textures and loading time. Compare at least 20 cycles including early exit, death, immediate Retry, Forest clear to Ruins via Next, Ruins clear and lobby return. During streaming walk back and forth across the bridge and caves. Verify trees and stone stay solid, sky and lighting reset, only one gear grant occurs, and saved inventory survives rejoin. Reject repeatable memory growth after warmup, missing detail, duplicate effects/rewards or device crashes. Account for cold import delays separately. Review before Arena 3.
