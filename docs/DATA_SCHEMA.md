# Data boundaries

Phase 00 has no profile, schema version, DataStore calls, migration, save path or persistent fixture. The replicated startup version is transient and unrelated to save formats. Leave Studio API access off.

The [persistence reference](../02_Player_Data_Persistence_and_Security.txt) requires server-owned profiles, explicit schema migrations, stable IDs, bounded serializable values, ownership locks and separate test storage before persistence ships. A failed load must block progression and writes. Never replace an unreadable profile with new defaults. No production data is required for this milestone.
