# Test profiles v1

Storage is **per running server, in memory**. The adapter indexes by the server's numeric UserId and retains records between disconnect and rejoin in that same server. Stopping Play, restarting or moving to another server starts fresh. No DataStores, external calls or API access are required.

| Field | Invariant |
| --- | --- |
| version, owner | 1 and the owning UserId |
| gold, essence | Integer 0 through 1,000,000,000. Both start at zero. |
| rolls, items | One starter plus one item per successful roll. Default cap 30. Absolute limit 200. Each has a unique uid and a valid catalog id. |
| equipped | Owned UID or absent |
| discovered | Enabled definition IDs owned at least once mapped to true |
| settings.compact | Reserved boolean default false |
| lastRoll | Optional timestamp of the last successful roll, used to recompute the deadline after tuning. |
| nextRoll | Nonnegative server time in seconds. Initial value zero. |

Only a successful read returning nil creates the starter. Read exceptions, wrong versions, foreign ownership and invalid records fail closed. There is no legacy schema to migrate. Validate before copying and after mutation. Write the new record before exposing the session copy. The synchronous adapter replaces whole records. Any thrown write or duplicate UID aborts the change. Reject duplicate sessions and nested requests per user. The in-process lock does not protect multiple servers.

Before durable storage, follow the [persistence and security reference](../02_Player_Data_Persistence_and_Security.txt) for isolated test keys, migrations, cross-server ownership, retry budgets, bounded retention and shutdown handling. A yielding network adapter cannot simply replace the memory table.
