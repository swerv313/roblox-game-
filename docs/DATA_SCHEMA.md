# Profile v3 and storage envelope v1

A record uses `User_<UserId>` in the selected universe. Development uses `DungeonRNG_Dev_Profiles`. Production uses `DungeonRNG_Prod_Profiles`. Memory uses no Roblox store. The envelope has format 1, a revision, operation GUID, session token, expiry and profile. A released record omits the token and has expiry zero. Positive Roblox user IDs are associated with their keys. Studio test IDs are isolated by environment.

| Profile field | Meaning |
| --- | --- |
| version, owner | Schema 3 and server-supplied numeric UserId |
| gold, essence | Integers 0 through 1,000,000,000 |
| rolls | Count of successful rolls. Loot never increments rolls. |
| level, xp | Integer level 1–100 and XP toward the next level, below 40 + 20 × level. XP grants stop at 100. |
| dropCount | Rows added from kills and dungeon payouts. Extra copies in a Clear stack do not create rows. Inventory length equals 1 + rolls + dropCount. |
| receipts | Up to 64 recent enemy spawn GUIDs per profile. Private, oldest first. |
| starterClaimed | Must be true. A stored profile missing its starter is rejected, never re-granted. |
| items | Ordered array of up to 200 ordinary entries plus at most one overflow stack per clear weapon ID. Optional clearCopies is a positive integer for those stacks only. Existing entries need no migration. uid is unique within the profile. id is a permanent definition ID. power, speed and rarity are stored individually. |
| equipped | Owned UID or absent. Unequipped stays unequipped. |
| discovered | String ID to true. All current items must be represented. Prior discoveries are retained. |
| settings | Includes compact as a boolean. Additional serializable settings survive updates. |
| luck | multiplier and modifiers keyed by stable source ID, each 1–10. Multiply with the current server base and cap the final result at 10×. No permanent reward source is introduced here. |
| nextRoll, lastRoll | Server timestamps. The current cooldown is reapplied to the last accepted roll. |

The admin panel's cooldown, bag limit and base luck are server settings. They never become permanent player boosts. Character models, calculated odds, private lock values and Roblox Instances are excluded from player profiles.

## Migration and extension

A v2 profile must have exactly one starter plus one item per roll. Migration fills missing level with 1, XP and dropCount with zero and receipts with an empty list, then validates the full record. The existing claim saves v3. A v1 record passes through v2 first. Do not run old v2-only servers against upgraded profiles. Use a forward fix if a regression occurs.

The original memory-only sessions have no durable history to import. A valid v1 record, raw or wrapped, is upgraded inside the atomic claim. Keep its starter, UIDs, equipment, counters and unrelated fields. Derive only missing item stats and rarity from the catalog and supply neutral luck and the existing starter claim. Unknown future versions, malformed arrays, invalid owners, invalid gear references, duplicate UIDs, nonfinite numbers and missing required fields fail closed. Never edit a live key to work around a failed load.

Copies recursively preserve plain nested strings, finite numbers, booleans, arrays and string dictionaries. No metatables, mixed-key tables or cycles. Keep nesting under 24 tables and individual strings under 65,536 bytes. The persistent adapter checks an internal profile JSON ceiling of 3,500,000 bytes before accepting changes. This conservative check is separate from the platform's final serialization.

For armour, accessories, dungeons, crafting, mastery, quests, achievements, mutations or upgrades, add a versioned migration with neutral defaults, validators, bounded storage, ownership rules and old-profile fixtures. Keep legacy definitions resolvable. Revise the starter-first and roll-count assumptions before adding salvage, trades or new grant sources. Test compatibility before deployment. Never discard legitimate gear on migration failure.

[Persistence reference](../02_Player_Data_Persistence_and_Security.txt)

## Area 1 compatibility

No schema or namespace change. Forest cache, carrier and trailstone transactions use v3 receipts (server GUID plus source), dropCount, discovered, items, Gold, Essence, level and XP. Thornblade is resolvable by ID at every luck setting but excluded from free rolls. Existing autosave and release commit the draft. A crash before a confirmed save can lose pending changes. No active run, seed, full dungeon completion, materials or unlock record is persisted in this area test.

## Migration gate for future inventory

This revision leaves v3 intact. Before fusion, replace the one-item-per-award count invariant with explicit earned and consumed accounting. Preserve identity for equipped and invested items, starter ownership and receipts. Verify round trips from existing profiles, partial failures, overflow recovery and conservation before rollout.
