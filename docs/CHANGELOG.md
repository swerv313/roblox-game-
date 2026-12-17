# Changes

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
