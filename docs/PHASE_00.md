# Dungeon RNG · Phase 00 development report

**Ready for owner testing. Studio acceptance pending.**

## 1. Implemented

A local, reproducible test platform with a neutral spawn, one bootstrap on each side and a versioned server readiness snapshot. The shared contract validates configuration at load time and rejects incompatible startup. No gameplay, remotes accepting client input, production services or publishing.

## 2. Technical changes

The starting repository held the starter, nine design texts, three references and team workflow files. There was no existing Rojo project, Luau source tree or test framework in the repository. The extracted Phase 00 brief supplied the acceptance criteria. All 13 starter, design and reference files matched the initial download by hash.

Studio inspection showed a baseplate, spawn and two HUD kits. The tree mentioned in a teammate's earlier handoff was absent from the inspected hierarchy. No existing scene was edited, imported or published. The generated platform is original test geometry only.

- `default.project.json` and `.gitignore` define the local build and keep generated artifacts out of source control.
- `src/shared/Protocol.luau`, `src/server/Bootstrap.server.luau` and `src/client/Bootstrap.client.luau` implement the [startup contract](ARCHITECTURE.md).
- `tests/protocol.luau` and `tests/check_build.py` verify pure logic and built sources.
- README and the linked design, architecture, schema, balance, roadmap, testing and changelog documents describe current and future behavior. WORKLOAD records ownership and status.

## 3. Automated verification

Windows, Git, Python 3.11. Rojo and Luau were absent from PATH. Used workspace copies of Rojo 7.8.0 and Luau 0.750 verified against release SHA-256 digests. See [exact reproduction commands](../README.md) and [build verification](TESTING.md).

| Result | Evidence |
| --- | --- |
| PASS | Rojo build and sourcemap generated. Built XML contains only the three mapped scripts, matching source, plus anchored floor and spawn. |
| PASS | Luau compilation of all four files. Static analysis of the portable contract and tests had no diagnostics. |
| PASS | 15 protocol checks and a simulated bootstrap run including two clients and invalid startup states. |
| PASS | Local Rojo serve on port 35842 returned DungeonRNG and the expected instance tree via its MessagePack API. |
| REQUIRES STUDIO | Plugin sync, actual replication, spawn, restart and multi-client behavior remain unverified. |

## 4. Manual verification

Run the [numbered Studio checklist](TESTING.md). Record failures before accepting this phase.

## 5. Limitations

Only the shared cloud place appeared in the Studio connection after opening the local file was attempted. No Studio Play session was verified. The CLI analyzer does not provide Roblox engine types here. The readiness marker is deliberately one-way. No runtime listeners or remote requests are needed in this phase.

## 6. Recommendation

Hold Phase 01 until the owner reports passing results and approves the next phase. Resolve any Phase 00 regressions first.
