# Startup architecture

The project follows the [technical reference](../01_Technical_Architecture_and_Code_Standards.txt). Rojo owns the named source folders and two test parts. Existing service children outside the mapped folders are ignored during sync. The local test platform is independent of the collaborative scene.

| Source | Runtime role |
| --- | --- |
| src/shared/Protocol.luau | Public ModuleScript in ReplicatedStorage.DungeonShared. Defines Config, validates startup limits, freezes constants and checks the exact version. |
| src/server/Bootstrap.server.luau | Script in ServerScriptService.DungeonServer. Only this script creates the readiness value. |
| src/client/Bootstrap.client.luau | LocalScript in StarterPlayer.StarterPlayerScripts.DungeonClient. Copied into PlayerScripts once per player. |
| tests/protocol.luau | CLI suite outside the place. No dependency on Studio, network or data. |

## Network contract

Both entry points require Protocol first. Invalid configuration stops that side before success is logged. The server rejects a name collision and parents a fully initialized IntValue named DungeonReady to ReplicatedStorage. Its value is the integer protocol version (1). This one-way snapshot also reaches late joiners. The client waits up to 15 seconds, checks class and exact version, then reports ready. A missing marker, wrong class or incompatible value stops startup with a diagnostic.

No remote requests, client grants, secrets, player identifiers or private data cross this boundary. A client editing its local copy cannot change server state. Future request handlers require server validation, rate limits and ownership checks. Gameplay modules must load before readiness is published.

The marker belongs to the running DataModel. There are no listeners, background loops or character hooks to clean up. Stop Play discards runtime objects. A duplicate bootstrap fails visibly rather than replacing an existing instance.
