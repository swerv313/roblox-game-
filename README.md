# Dungeon RNG · Phase 03 · Into the Forest playtest

[Asset pipeline and benchmarks](docs/ASSET_PIPELINE.md) · [Offline migration stages 1–3](docs/MIGRATION_1_3.md). Default build remains single-place.

**Shared development** uses RNG DUNGEON in Team Create, place ID 138463859862025. Keep existing scene objects and teammates' work. Team Create save 43 uses **Development** with real saves in Studio. [Shared configuration](config/shared/StorageConfig.luau) replaces the standalone StorageConfig in this place only. [Verification results](docs/DEV_VERIFICATION.md). The standalone Rojo project and test file use Memory by default.

[Overgrown Ruins playtest and test report](docs/AREA_2.md) · Use Forest → Ruins after a Forest Entrance clear, or select Next Arena after finishing Arena 1.

**Owner testing** — [Download the isolated test build](https://raw.githubusercontent.com/swerv313/roblox-game-/main/releases/phase-03/DungeonRNG-Phase03.rbxlx), then follow [Forest Entrance checklist](docs/AREA_1.md). For independent testing use a separate private universe. Never connect this Rojo test map to the shared scene.

The six-clearing revision is in shared RNG DUNGEON and the standalone build. Press Play in Studio. Choose **Forest → Enter forest** or inspect the expedition table with a weapon equipped. The golden trailstone finishes Area 1. Areas 2–4 await owner review. [Area 1 report](docs/AREA_1.md).

[Phase 02 report](docs/PHASE_02.md) · [Data schema](docs/DATA_SCHEMA.md) · [Architecture](docs/ARCHITECTURE.md) · [Admin controls](docs/ADMIN.md) · [Design](docs/GAME_DESIGN.md) · [Balance](docs/BALANCE.md) · [Roadmap](docs/DEVELOPMENT_ROADMAP.md) · [Changes](docs/CHANGELOG.md)

Read [AGENTS.md](AGENTS.md) and the [shared workload](WORKLOAD.md) before edits. Aim at a practice post and click for a basic attack or press Q for a skill. Phase 03 awaits owner approval. Simultaneous session conflict testing remains open.

## Reproduce on Windows

Install Git and Roblox Studio. Download the Windows x86_64 ZIPs for [Rojo 7.8.0](https://github.com/rojo-rbx/rojo/releases/tag/v7.8.0) and [Luau 0.750](https://github.com/luau-lang/luau/releases/tag/0.750). Extract both into a tools directory and add that directory to PATH. Use a fresh PowerShell window. Use Python 3.11 for build verification. The Luau tools and Python are optional for playing.

```powershell
git clone https://github.com/swerv313/roblox-game-.git
Set-Location roblox-game-
rojo --version
rojo build default.project.json -o DungeonRNG-Phase03.rbxlx
rojo sourcemap default.project.json -o sourcemap.json
luau-analyze src/shared/Protocol.luau tests/protocol.luau
luau-analyze src/server/Catalog.luau src/server/CurrencyService.luau src/server/Equipment.luau src/server/PlayerDataService.luau tests/phase01.luau
luau-analyze src/server/SessionStore.luau src/server/StorageConfig.luau tests/persistence.luau
luau tests/persistence.luau
luau tests/tuning.luau
luau tests/combat.luau
luau tests/phase01.luau
python tests/check_build.py DungeonRNG-Phase03.rbxlx
luau tests/protocol.luau
Get-ChildItem src,tests -Recurse -Filter *.luau | ForEach-Object { luau-compile --null $_.FullName }
```

Open DungeonRNG-Phase03.rbxlx with Studio's Open from File command. The build works without a plugin. Open Output and Explorer, then use Play (F5), not Run, to test the client. Follow [the manual checks](docs/TESTING.md).

## Optional live sync for local development

1. Close Studio and run `rojo plugin install` once, then reopen the local build.
2. From the repository root, run `rojo serve default.project.json --port 34872`. Keep that terminal open.
3. Open the Rojo plugin in Studio and connect to localhost on port 34872. Inspect the proposed changes before accepting. Cancel if another place is open or unrelated objects would change.
4. Edit files under src in your editor. Stop Play before editing and restart it to reload modules. Disconnect the plugin and press Ctrl+C in PowerShell when finished. Rebuild the file for a fresh standalone copy.
