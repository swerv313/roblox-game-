# Forest Entrance · Area 1 playtest

Team Create 15 in RNG DUNGEON uses the existing Development store. The [standalone copy](../releases/phase-03/DungeonRNG-Phase03.rbxlx) uses Memory. This is a solo Easy area preview. No boss, full dungeon completion, difficulty unlock, new profile fields or changes to teammates' world models. Areas 2–4 require separate approval.

## What changed

Use the Forest button below the profile or inspect the portal on the left dais. Follow the stone trail through four sealed clearings. The second and fourth have reinforcements. The server randomises group size, composition and placement within fixed zones. The first group introduces slimes. Scouts close faster. A fleeing carrier can appear after the first clearing. Every run chooses Sunlit, Mystical or Twilight lighting, then gradually adds corruption. Local wind and water loops and a simple adaptive percussion and chime pattern use bundled sounds as a placeholder score.

Three cave sites, two chests and no minimap. The layout stays learnable. A fresh draw can repeat previous locations. One cache requires defeating a guard. Both have the same independent 2% Thornblade chance with no pity. Complete the route at the gold trailstone. Chest and carrier rewards already granted survive a later death or early exit under normal profile saving. Only a successful finish earns the exit payout. [Numbers](BALANCE.md) · [Architecture](ARCHITECTURE.md) · [Recovery limits](DATA_SCHEMA.md)

## Verification

- Rojo build, all Luau compilation, generated script parity, startup harness, 15 protocol, 83 Phase 01, 61 simulated persistence and 52 combat checks passed. Tuning and 200,000 seeded draws passed.
- Forest tests passed 3,500 checks across 500 layouts plus the 2% boundary, luck isolation, one-time receipt, Memory reopen, discovery and combat kit checks.
- Studio Development client and server started cleanly. Repeated entry, forged finish and wrong exit token did not create another session or grant a clear. Valid leave removed the folder. Retry and simulated death removed the session with zero new rewards.
- Automated movement and normal attack remotes using a ranged weapon cleared the first layout in 1:15 with 14 defeats and no caves. Exit paid 65 XP, 40 Gold and 6 Essence. After adding reinforcements a second run visited all caves, defeated 19 enemies and opened both chests in 1:46. It earned 81 XP, 76 Gold, 12 Essence and one randomly rolled Thornblade. Both tests affected the Studio Development profile. A fresh Play confirmed the sword, 156 Gold, 23 Essence, bag 9/30 and level 4 with 16/120 XP. No forced drop or profile reset.
- After final foliage and firefly edits, rebuilt and reran suites, checked Studio startup and forest entry visually and verified installed source. A full clear was tested before the final art edits. Audio players loaded. Listening quality, beginner pace and real devices need owner testing. The automated run knew the route and was faster than the intended 3–5 minutes. Carrier variants, all lighting variants and simultaneous independent-server profile contention remain unverified. Do not infer multiplayer acceptance from this solo test.

## Manual Studio checklist

1. Open RNG DUNGEON, press F5 and check Output for one Ready message on each side. Confirm DEV · DATASTORE. Record level, XP, wallet, bag and equipped weapon. Use the Memory copy for destructive tests.
2. Check free rolls, odds, equipping and training attacks. Confirm Thornblade is absent from free roll odds. Unequip and confirm forest entry is denied. Equip a starter weapon.
3. Try both the Forest button and portal prompt. Confirm Easy solo preview, expected rewards and a single run after rapid clicks.
4. Time a blind playthrough. Record your weapon and level. Follow the stones without a map. Check whether enemies are readable and gates teach the objective without extra instructions.
5. Test basic and skill attacks, dodging, HP loss, healing and reinforcement timing in clearings two and four. Verify each barrier stays closed until all required enemies die.
6. Listen for wind and water, combat rhythm on engagement and fade after combat. Check lighting grows darker without concealing the path. Inspect UI on mouse, touch and controller.
7. Explore without hints first. Then verify three caves, two caches, one guard. Try the guarded chest before defeating its scout. Open each twice and verify one payment. A rare drop is optional.
8. On a carrier spawn, try chasing and later letting one escape. Neither outcome should block progression. Check the payout against Balance.
9. Try leaving or dying after a chest. Expect only earned rewards, restored lobby lighting and clean retry after respawn. Confirm new routes can change chest positions, lighting and enemy groups.
10. Use the gold trailstone. Compare time, kills, chests, currency, XP and items with actual changes. Verify no full dungeon unlock. Retry and return to lobby.
11. Wait for Saved, stop and replay. Confirm all earned inventory, levels and currencies persist. If Thornblade dropped, equip it and test Burst.
12. On a disposable Memory session test a full bag, disconnect, missing enemy, duplicate entry, shutdown and two simultaneous solo runs. Check no cross-credit, leaked models or extra grants. Separately track independent-server Development session conflict testing.
13. Report duration, discovery difficulty, combat feel, device, audio and Output errors. Wait for owner approval before Area 2.
