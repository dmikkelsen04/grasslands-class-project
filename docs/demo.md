# Class demonstration

## Setup

Download `release/GrasslandsClassProject.rbxl`, open it in Roblox Studio and press Play. No original place or source scripts are needed. Alternatively, run `tools/setup.ps1` and `tools/check.ps1`, then open `build/GrasslandsClassProject.rbxl`.

The local file shows **Local demo — progress lasts only this server session**. For a saved-progress demonstration, use the separate published class experience and complete [the persistence checklist](release-review.md#cloud-persistence-acceptance-checklist) first. Do not present session memory as a cloud save.

## Five-minute walkthrough

1. **Scope (30 seconds):** One grasslands zone; eight species. Explain which map/art/animation assets were reused and which class systems are new. Show the asset register.
2. **Explore (45 seconds):** Walk from spawn through the yellow safe-zone strip. Point out the pond, barn and sealed exit. Show idle and walking creatures.
3. **Catch (60 seconds):** Approach a creature and press E or tap Catch. Show feedback and the field guide changing from 0/8 to 1/8. Catch another of the same species after respawn; explain why the unique count does not increase.
4. **Isolation and persistence (60 seconds):** Show the second player's separate index. In the verified cloud test experience, save, leave/rejoin and show the restored discovery. If cloud verification is pending, explicitly say so and demonstrate only the local collection.
5. **Engineering evidence (90 seconds):** Show linked issues, PR reviews, the required CI result, the 28 test cases and two-client report. Explain server validation, the no-yield claim/award, and merge-only permanent discoveries. Compare the planned schedule with the actual dated delivery log.
6. **Limits (15 seconds):** No other biomes, trading, stealing, economy or monetization. No invented historical sprint meetings or contribution claims.

## Evidence links

- [Final gameplay and downloadable place PR #14](https://github.com/dmikkelsen04/grasslands-class-project/pull/14) — final integrated review, CI and release artifact.
- [Planning PR #12](https://github.com/dmikkelsen04/grasslands-class-project/pull/12) — merged; recorded schedule and ownership.
- [Map PR #11](https://github.com/dmikkelsen04/grasslands-class-project/pull/11) — original map iterations and teammate review.
- [Creature PR #13](https://github.com/dmikkelsen04/grasslands-class-project/pull/13) — model import, movement, animation and teammate review.
- [Actions](https://github.com/dmikkelsen04/grasslands-class-project/actions) — use the final PR's actual passing run, not a screenshot of an unrelated older run.
- [November sprint plan](sprints/sprint-01.md), [December delivery log](sprints/delivery-2026-12-09.md), [current board](board.md).
- [Release implementation and checks](release-review.md), [assets/provenance](assets.md), [two-player evidence](evidence/gameplay-test-result.json).

Danny should understand the code and disclose AI assistance according to class policy. Teammate review is a human contribution; generated code or automated feedback does not substitute for it.
