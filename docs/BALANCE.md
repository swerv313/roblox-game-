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

Profile v2 stores a permanent multiplier and named factors. Multiply these with the server base, capped at 10×. The HUD and server draw use the same effective pool. Fresh profiles have a neutral multiplier and no modifiers. The tuning panel changes only the temporary server base.
