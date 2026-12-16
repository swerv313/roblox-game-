# Phase 00 acceptance checklist

Follow the [README](../README.md) from a clean checkout. Use a disposable local place, never the shared cloud place. Keep API access off. No third-party models are needed. Record each result as PASS, FAIL, BLOCKED or NOT RUN. All Studio steps below **require Studio** and await the owner's results.

## Automated checks

The README commands should build a place, generate a source map, produce no analyzer diagnostics, print 15 passing checks and compile all four Luau files. Python 3.11 with Luau on PATH also runs the build verification from the repository root.

```powershell
python tests/check_build.py DungeonRNG-Phase00.rbxlx
```

Expect placement, source parity and anchored geometry to pass. The simulated run should report one server and two successful clients and reject a missing channel, duplicate server and incompatible protocol. The harness does not simulate Roblox replication or scheduling.

## Manual Studio checks

| # | Action | Expected result |
| --- | --- | --- |
| 1 | Open the built file using Open from File. Check the title and Explorer before pressing Play. | Local DungeonRNG-Phase00 file. Workspace contains Phase00Floor and Phase00Spawn. No imported kits or game-specific assets. |
| 2 | Inspect the floor and spawn properties. | Anchored floor 96 × 2 × 96 at (0, −1, 0). Neutral anchored spawn 10 × 1 × 10 at (0, 0.5, 0). Their surfaces meet without a gap. |
| 3 | Expand ReplicatedStorage, ServerScriptService and StarterPlayer → StarterPlayerScripts. | DungeonShared contains Protocol (ModuleScript), DungeonServer contains Bootstrap (Script), DungeonClient contains Bootstrap (LocalScript). No DungeonReady before Play. |
| 4 | Follow README live sync on a disposable checkout. Add a temporary comment to the client file, save and open the corresponding script in Studio. Remove the comment and save again. | Both changes appear without duplicate scripts, changes to unrelated objects or errors. Disconnect after restoring the original. Mark BLOCKED if the plugin is unavailable. |
| 5 | Clear Output, enable both server and client messages, then press F5. | One server ready line and one client ready line for protocol 1. No project errors, infinite yield warnings or timeouts. Character can walk on the floor. |
| 6 | In server view inspect ReplicatedStorage.DungeonReady and the server script. Switch to the client view. | Exactly one IntValue with value 1 in both views. The server script is visible on the server only. Client PlayerScripts has one DungeonClient bootstrap. |
| 7 | Reset the character once and wait for respawn. | The avatar returns to the pad. No extra bootstrap messages or readiness values. |
| 8 | Stop, inspect the edit hierarchy, clear Output and repeat Play and Stop twice. | DungeonReady disappears each time Play ends. Each run has one startup per side. No accumulating objects, listeners or repeated errors. |
| 9 | Start a local server with two clients. Check each Output separately and stop the session. | One server initialization and one ready message per client. Both see the same version, neither receives server source. |
| 10 | In a fresh unsynced copy only, disable the server Bootstrap before Play. Wait at least 15 seconds. Stop and discard this copy. | Client reports missing or invalid startup channel, without a false ready message or indefinite wait. |
| 11 | Reopen the original build, run one final Play and Stop, then close without publishing. | Normal readiness restored. No cloud or data access needed. |

Expected positive messages are `[Dungeon RNG][Server] Ready | protocol 1` and `[Dungeon RNG][Client] Ready | protocol 1`.

Report the commit, Studio version, step numbers, observed output and screenshots for failures. Fix regressions and repeat affected checks before approving Phase 01.
