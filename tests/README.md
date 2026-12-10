# Test plan

CI parses/formats Luau, builds the place, runs 28 pure gameplay cases with **Lune 0.10.5**, and runs `tests/map_structure.py` and `tests/creature_assets.py`. The map checks cover spawn placement, original floor connections, the closed biome exit, anchoring, and absence of legacy interactions. Creature checks cover all eight rigs, internal joint connectivity, one anchored root, and valid matching idle/walk pose data.

`creatures.studio.server.luau` and `creatures.studio.client.luau` retain the original two-client creature regression harness. The new `gameplay.studio.*` harness checks catch contention, player eligibility, distance/wall/cooldown rejection, duplicate species, private index replication and session-store reload. The same `cases/*_Test.luau` modules run through Lune (`.tools/lune/lune.exe run tests/run`) and the adapted Roblox Studio `RunUnitTest` harness. No third-party test package is required. See [release review and repeatable test commands](../docs/release-review.md).

Pure tests cover invalid catch inputs, unique and isolated collections, corrupt/future schemas, failed loads/writes, retry recovery, stale concurrent saves and discoveries arriving during a save. Studio multiplayer checks cover engine-dependent contention and replication. These Studio checks are not executed by Actions. The fake/session-store tests do not prove actual cloud persistence; real published-experience rejoin testing remains pending. No coverage percentage or human playtest is claimed.

Manual acceptance evidence should record commit, date, tester, scenario, expected result, actual result, and relevant screenshot/video. Include:

- Safe spawn, traversal, collisions, and boundaries.
- Each species' spawn and animation behavior.
- Successful, failed, invalid, and repeated catch attempts.
- Two players targeting the same creature.
- Collection isolation between players.
- Rejoining after saves and simulated persistence failures.
- UI at desktop and smaller/mobile viewport sizes.
