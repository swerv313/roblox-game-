# Dungeon RNG · Phase 01

**Shared development** uses RNG DUNGEON in Team Create (place ID `138463859862025`). Save game changes there and track them on GitHub. See [the team workflow](AGENTS.md#default-game-destination).

## Optional standalone test

[Download the Phase 01 place](https://raw.githubusercontent.com/swerv313/roblox-game-/main/releases/phase-01/DungeonRNG-Phase01.rbxlx) and open it locally in Studio. Press F5 to start. The courtyard appears during Play. Try **Roll**, **Inventory** and **Odds**. Your first Reed Sabre is free and equipped. The memory store resets on server shutdown. Keep this standalone test map local. The live-sync steps below apply only to that local copy.

## Reproduce on Windows

Install Git and Roblox Studio. Download the Windows x86_64 ZIPs for [Rojo 7.8.0](https://github.com/rojo-rbx/rojo/releases/tag/v7.8.0) and [Luau 0.750](https://github.com/luau-lang/luau/releases/tag/0.750). Extract both into a tools directory and add that directory to PATH. Use a fresh PowerShell window. Use Python 3.11 for build verification. The Luau tools and Python are optional for playing.

```powershell
git clone https://github.com/swerv313/roblox-game-.git
Set-Location roblox-game-
rojo --version
rojo build default.project.json -o DungeonRNG-Phase01.rbxlx
rojo sourcemap default.project.json -o sourcemap.json
luau-analyze src/shared/Protocol.luau tests/protocol.luau
luau-analyze src/server/Catalog.luau src/server/CurrencyService.luau src/server/Equipment.luau src/server/PlayerDataService.luau tests/phase01.luau
luau tests/phase01.luau
python tests/check_build.py DungeonRNG-Phase01.rbxlx
luau tests/protocol.luau
Get-ChildItem src,tests -Recurse -Filter *.luau | ForEach-Object { luau-compile --null $_.FullName }
```

Open DungeonRNG-Phase01.rbxlx with Studio's Open from File command. The build works without a plugin. Open Output and Explorer, then use Play (F5), not Run, to test the client. Follow [the manual checks](docs/TESTING.md).

## Optional live sync for local development

1. Close Studio and run `rojo plugin install` once, then reopen the local build.
2. From the repository root, run `rojo serve default.project.json --port 34872`. Keep that terminal open.
3. Open the Rojo plugin in Studio and connect to localhost on port 34872. Inspect the proposed changes before accepting. Cancel if another place is open or unrelated objects would change.
4. Edit files under src in your editor. Stop Play before editing and restart it to reload modules. Disconnect the plugin and press Ctrl+C in PowerShell when finished. Rebuild the file for a fresh standalone copy.

## Project map

[Design](docs/GAME_DESIGN.md) · [Architecture](docs/ARCHITECTURE.md) · [Data](docs/DATA_SCHEMA.md) · [Balance](docs/BALANCE.md) · [Roadmap](docs/DEVELOPMENT_ROADMAP.md) · [Tests](docs/TESTING.md) · [Changes](docs/CHANGELOG.md) · [Phase report](docs/PHASE_01.md)

Read [team instructions](AGENTS.md) and [shared workload](WORKLOAD.md) before changes. The owner must confirm Phase 01 passes before Phase 02 starts.
