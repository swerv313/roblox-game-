# Dungeon RNG · Phase 00

This build starts one server and one client per player on an isolated test platform. There is no gameplay or persistence yet. Use a **local place**. Do not connect this project to the shared experience or publish it.

## Reproduce on Windows

Install Git and Roblox Studio. Download the Windows x86_64 ZIPs for [Rojo 7.8.0](https://github.com/rojo-rbx/rojo/releases/tag/v7.8.0) and [Luau 0.750](https://github.com/luau-lang/luau/releases/tag/0.750). Extract both into a tools directory and add that directory to PATH. Use a fresh PowerShell window. The Luau tools are for checks only.

```powershell
git clone https://github.com/swerv313/roblox-game-.git
Set-Location roblox-game-
rojo --version
rojo build default.project.json -o DungeonRNG-Phase00.rbxlx
rojo sourcemap default.project.json -o sourcemap.json
luau-analyze src/shared/Protocol.luau tests/protocol.luau
luau tests/protocol.luau
Get-ChildItem src,tests -Recurse -Filter *.luau | ForEach-Object { luau-compile --null $_.FullName }
```

Open DungeonRNG-Phase00.rbxlx with Studio's Open from File command. The build works without a plugin. Open Output and Explorer, then use Play (F5), not Run, to test the client. Follow [the manual checks](docs/TESTING.md).

## Optional live sync for local development

1. Close Studio and run `rojo plugin install` once, then reopen the local build.
2. From the repository root, run `rojo serve default.project.json --port 34872`. Keep that terminal open.
3. Open the Rojo plugin in Studio and connect to localhost on port 34872. Inspect the proposed changes before accepting. Cancel if another place is open or unrelated objects would change.
4. Edit files under src in your editor. Stop Play before editing and restart it to reload modules. Disconnect the plugin and press Ctrl+C in PowerShell when finished. Rebuild the file for a fresh standalone copy.

## Project map

[Design](docs/GAME_DESIGN.md) · [Architecture](docs/ARCHITECTURE.md) · [Data](docs/DATA_SCHEMA.md) · [Balance](docs/BALANCE.md) · [Roadmap](docs/DEVELOPMENT_ROADMAP.md) · [Tests](docs/TESTING.md) · [Changes](docs/CHANGELOG.md) · [Phase report](docs/PHASE_00.md)

Read [team instructions](AGENTS.md) and [shared workload](WORKLOAD.md) before changes. The owner must confirm Phase 00 passes before Phase 01 starts.
