# Final gameplay implementation — December 9, 2026

## Scope and provenance

This release adds catching, the eight-entry field guide, versioned persistence and gameplay tests to the original-size map and creature foundation. Map geometry, creature models and animation poses are reused prior work; the class gameplay and integration are new. See [asset register](assets.md), [map review](map-review.md) and [creature review](creature-review.md).

Danny requested completion of the remaining issues on December 9. Codex implemented the remaining code and documentation at his direction. The November plan assigned UI/persistence/testing to mFrank0707, but that plan is not proof that mFrank0707 authored these files. Teammate approvals recorded on GitHub are separate review contributions. Do not describe automated tests as a human pair-testing session.

## Implemented behavior

- One nearby-creature Catch prompt: E, gamepad X, or click/tap. Catching is deterministic for the MVP; no balls, currency, random odds or monetization.
- Server checks loaded collection, living player, owned/live registered creature, 18-stud range, one-second cooldown and clear line of sight through the map. Validation, despawn claim and award do not yield. A second request for the same instance cannot award a second player.
- Eight fixed field-guide entries with discovered/undiscovered states, a unique discovery count, immediate private updates and duplicate-species feedback. The scrolling panel supports small landscape viewports.
- Version 1 records: `{version = 1, discoveries = {Chicken = true, ...}}`, keyed by `User_<numeric user ID>`. `UpdateAsync` unions discoveries so stale sessions cannot erase newer discoveries. User IDs and existing metadata accompany updates.
- Three bounded attempts for storage errors; failed loads block awards/writes. Unsupported or corrupt records fail closed. Discoveries arriving during an in-flight save stay dirty. Saves occur every 30 seconds, through the Save button, on leaving and at shutdown.
- Local Studio defaults to explicitly labeled in-memory demo storage. It is never a fallback for a failed cloud load. A published Roblox server uses `GrasslandsCollection_v1`; opted-in Studio cloud tests use `GrasslandsCollection_DEV_v1`.

## Verification actually performed

| Check | Result | Evidence |
| --- | --- | --- |
| Pure Luau tests | 28 passed in Lune 0.10.5 and in Studio | `tests/cases/`, [two-player report](evidence/gameplay-test-result.json) |
| Original map | 14,658 anchored parts; safe spawn, sealed exit, no bikes or old gameplay | `tests/map_structure.py` |
| Creature data | Eight connected rigs, 16 clips, 41,971 finite poses | `tests/creature_assets.py` |
| Two simulated clients | One catch winner, private index updates (1 vs 0), eight rows each; all eight animations ready | [Structured report](evidence/gameplay-test-result.json) |
| Catch rejections | Invalid target, excessive distance, wall, cooldown, dead player | Same report |
| Duplicate/respawn | Replacement can be caught; repeated species remains one discovery | Same report |
| Persistence logic | Save then load a fresh profile from isolated session store; failure, schema and concurrent-write cases | Same report and unit cases |
| Actual desktop input | E caught Angry Chicken; index immediately changed to 1/8 | [Desktop capture](evidence/final-desktop.jpg) |
| Small screen | iPhone 17 Pro landscape, viewport 750×381; opened index and scrolled to final entries | [Mobile capture](evidence/final-mobile.jpg) |

**Not yet demonstrated:** a real Roblox cloud save followed by leaving and rejoining a published class experience. Local demo/session-store reload tests do not establish cross-server persistence. Follow the cloud checklist below before marking issue #8 accepted. No percent coverage or live-player load test is claimed. Existing local Studio plugins logged `MapGeneratorPlugin` and Animation Spoofer warnings; these plugins are not packaged in this repository.

The attempt to probe Roblox cloud permissions in this session returned `MCP tool call requires approval, but approval policy is never`. No cloud publication or data access was attempted through a different route after that block. Restoring the required tool approval/access and completing the cloud checklist needs the owner.

Final integration: [PR #14](https://github.com/dmikkelsen04/grasslands-class-project/pull/14). The initial final-release CI passed, including the clean binary comparison: [Build and format](https://github.com/dmikkelsen04/grasslands-class-project/actions/runs/48446398281/job/148811049719). Consult the PR for the latest head's check and approval status.

## Cloud persistence acceptance checklist

1. Open the final `.rbxl` and publish it to a **separate class-project test experience**, not the original game. Keep it private while testing.
2. For Studio cloud testing only, enable **Experience Settings → Security → Enable Studio Access to API Services** in that test experience and set Workspace boolean attribute `UseStudioDataStore` to `true` before Play. This selects the DEV store. A normal local file continues to run the honest session-only demo.
3. Catch a creature, click Save, and wait for **Saved** in the field guide. Record species, test user, date, experience and displayed mode; never record credentials.
4. Stop and start a new Studio session in the same test experience, or leave and rejoin the published game. Confirm the same user's discovery restores. A published game uses the separate live store, so a DEV discovery is not expected to appear there.
5. Join as a different user and confirm the first user's discovery is absent. Record results here or in an issue comment. Do not delete existing progress to manufacture a fresh test.

No storage system can guarantee the latest unsaved discoveries survive a server crash or prolonged Roblox outage. The UI exposes unsaved/failed status; retries and shutdown handling reduce that risk. The current set-union strategy is intentionally suitable only for permanent discoveries, not spending or trades.

## Repeat the tests

Run `tools/setup.ps1`, then `tools/check.ps1`. With Python 3 installed, run both structural scripts against `build/grasslands.rbxlx`. The required **Build and format** CI job includes the same gameplay unit suite, so failing gameplay tests block merging.

For the multiplayer harness, run `.tools/lune/lune.exe run tools/build-gameplay-test`, open `build/grasslands-gameplay-test.rbxl`, and execute this from Studio's command bar while in Edit:

```lua
task.spawn(function()
    local report = game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, "GameplayIntegration")
    print(game:GetService("HttpService"):JSONEncode(report))
end)
```

The dedicated build runs the documented Studio unit harness and both simulated clients; it ends itself. Test scripts/remotes are excluded from the release. `tests/RunUnitTest.luau` is adapted from Roblox's unit-test skill; case files are shared with the dependency-free Lune runner.

## Peer regression checklist

- [ ] Open the committed release; walk from spawn into the meadow and around the pond/barn.
- [ ] Catch with keyboard and touch; see feedback and the corresponding discovered row.
- [ ] Both players target one creature; only one receives it. Catch a replacement; unique count stays unchanged.
- [ ] Check the other player's index and the phone panel's final two entries and Close/Save buttons.
- [ ] Complete the real cloud rejoin check above.
- [ ] Review the changes, CI and asset reuse; approve the PR if satisfied. Protected main still requires that peer approval.
