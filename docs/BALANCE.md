# Phase 01 odds

[Catalog](../src/server/Catalog.luau) holds the active definitions. The starter is a separate grant. A free roll has a three-second server cooldown and no paid modifier. Luck defaults to 1.00×. Starting capacity is 30 including the starter. There is no salvage yet. Stop the isolated test server to reset a full bag.

| Rarity | Active weight | Number of items |
| --- | ---: | ---: |
| Common | 7,374,749 | 3 |
| Uncommon | 2,000,000 | 2 |
| Rare | 500,000 | 2 |
| Epic | 100,000 | 2 |
| Legendary | 20,000 | 1 |
| Mythical | 4,000 | 1 |
| Divine | 1,000 | 1 |

The denominator is 9,999,749. After removing disabled and empty tiers, each item's chance is its tier's share multiplied by its share of that tier. Common splits 2:2:1. Other items within a tier are equally likely. Sky Testament has probability 1000 / 9999749, about 0.01000025%. The server samples the cumulative item intervals directly, equivalent to conditional tier and item draws. Odds uses these same probabilities rounded to six decimal percentage places. Displayed rounded rows may differ slightly from 100% in sum.

Power and speed are preview values. They have no combat effect. Gold and essence have no active sources or sinks in the test lobby. Higher rarities, pity, mutations and automatic rolls remain future [design targets](../02_RNG_Rarities_Luck_and_Pity.txt).

## Server overrides

[Admin controls](ADMIN.md) can temporarily change cooldown, capacity and luck. At luck L multiply the tier's base weight by L raised to the power (tier index − 1) / 6, with Common indexed at 1 and Divine at 7. Normalize the new weights and keep the original within-tier splits. For example, 2× luck doubles the Divine weight before normalization. The displayed probability is the resulting share.

## Personal progression

Profile v3 stores a permanent multiplier and named factors. Multiply these with the server base, capped at 10×. The HUD and server draw use the same effective pool. Fresh profiles have a neutral multiplier and no modifiers. The tuning panel changes only the temporary server base.

## Phase 02 combat

[CombatConfig](../src/server/CombatConfig.luau) maps permanent IDs to actions. [StatService](../src/server/StatService.luau) reads saved equipment power and speed. Set B = level − 1. HP is 100 + 5B. Defence is min(40, 2B). Round power + 2B to 1–10,000. Clamp attacks per second to 0.4–3, then invert for seconds between attacks. Clamp reach to 2–60 studs and crit chance to 0–50% after adding B × 0.1 percentage points. Unarmed damage is zero.

For a validated hit, multiply power by the action multiplier (maximum 10), then by 1.75 on a server crit, then by 100 / (100 + defence capped at 1,000). Round and clamp to 1–100,000. Reject nonfinite inputs and nonpositive damage. Only actual remaining enemy HP counts toward contribution.

| Style | Basic | Skill |
| --- | --- | --- |
| Sabre | 9–11 studs, two targets | Spark, 36 studs, 1.65×, 4 s |
| Fang | 7–8 studs, one target, high crit | Spark |
| Cleave | 12–14 studs, up to three targets | Burst, 15 studs around player, up to four targets, 1.4×, 5 s |
| Focus | Bolt, 40–50 studs, one target | Burst |

| Enemy | HP / defence | Damage / windup | XP / gold / essence | One optional item per eligible player |
| --- | --- | --- | --- | --- |
| Practice post | 200 / 0 | None | None | None |
| Dewdrop slime | 42 / 0 | 12 / 0.65 s | 22 / 8 / 1 | rain 25%, vale 15% |
| Cinder sentry | 95 / 10 | 21 / 0.85 s | 42 / 18 / 3 | ash 25%, mist 20%, gale 5% |

These are initial tuning values. Loot ignores roll luck. Full bags convert a successful optional drop to 2 extra Essence. Currency saturates at 1 billion per type.

## Forest Entrance · Easy preview

The original owner clear took 1:17 without caches. Target 3–5 minutes exploring. Six clearings have 3–4, 3–4, 3–4, 4–5, 4–5 and one Sentinel respectively. Two more enemies join the second and fifth. Seals restore 12 HP. A single Scout can replace a normal enemy in clearings 2–5 with 18% probability per run. The carrier is a separate roll. Slimes have 92 HP and deal 11 base damage. Spore Blooms have 88 HP and warn for 1.15 seconds before hitting a six-stud circle for 14. The 860 HP Sentinel deals 26 base damage, moves at 12 studs/s, and alternates a 14-stud slam with targeted strikes when in range. Base windup is 1.22s and recovery 1.05s. At or below 50% HP it winds up 14% faster and recovers 26% faster. Targeted strikes cover three zones with a single damage check, followed by a fresh 0.94s warning locked to the player's position. Move again to avoid the second strike. No ordinary courtyard payouts here.

Two of three caves contain loot, one guarded. Each grants 18 Gold, 3 Essence, 8 XP and independently rolls 2% Epic Thornblade (22 power, 1.5 speed, Burst). No pity or luck scaling. Optional carrier has a 15% appearance roll per run, 20 seconds to escape on approach or hit, then on defeat grants 32 Gold, 5 Essence, 14 XP and a 12% Mist Carver roll. The exit grants 40 Gold, 6 Essence and 65 XP. Existing caps apply. Full bags convert optional drops to 2 Essence. Values are initial playtest targets.

## Progression calibration

The Area 1 trailstone also grants one weapon per clear. Initial odds are Ash Longblade 50%, Vale Thorn 25%, Rainsteel 20%, Tidebreaker 5%. A full inventory keeps the weapon in an equippable Clear stack. Record run time, side routes discovered, damage taken and optional loot separately. Future boss rewards, weapon XP, evolution and awakening require the simulations in the [roadmap](DEVELOPMENT_ROADMAP.md). Chest pity remains disabled.
