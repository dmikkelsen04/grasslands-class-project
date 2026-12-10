# Grasslands Class Project

A new Roblox software engineering class project: one small, playable grasslands zone where players find creatures, catch them, and track their collection.

## Current state

The original-size spawn and grasslands contain eight roaming, animated creatures. Approach one and press **E**, gamepad **X**, or tap **Catch**; open the **Field guide** to see your discoveries. Server validation, private collection updates, duplicate protection, versioned save/load handling and automated gameplay tests are implemented. Bikes and the old Munch Ball display are removed; a matching wall closes the exit to omitted biomes.

**Ready-to-open game:** [release/GrasslandsClassProject.rbxl](release/GrasslandsClassProject.rbxl). Download the file from GitHub, open it in Studio and press Play. Local Studio defaults to an explicitly labeled session-only demo. Published servers use Roblox DataStores. **Real cloud save/rejoin acceptance is still pending**, as is the final PR's peer review/merge. See [release evidence and limitations](docs/release-review.md), [demo guide](docs/demo.md), and [current board](docs/board.md).

Development starts with this repository. Map geometry, creature models and animation poses are explicitly reused prior work from the owner's Catch a Shiny place, recorded in [the asset register](docs/assets.md). New class work covers extraction, packaging, closing the biome exit, validation, and the gameplay implementation. Reusing art does not count as creating it during this project. The remaining gameplay was implemented with Codex at Danny's request on December 9; see [the delivery log](docs/sprints/delivery-2026-12-09.md).

## Scope

The proposed MVP is one grasslands map, the eight existing grasslands creature species, basic creature movement/animations, one catching interaction, an index, and saved collection progress. Sprint 1 runs November 23–29 and Sprint 2 runs November 30–December 6, with December 7–8 reserved for delivery preparation before the December 9, 2026 deadline. See the [sprint plan and responsibilities](docs/sprints/sprint-01.md). Other zones, trading, monetization, elaborate economies, and stealing mechanics are outside the initial scope. See [scope and acceptance criteria](docs/scope.md).

## Get started on Windows

Install Git and Roblox Studio. Clone this repository and open PowerShell in its folder. Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/setup.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/check.ps1
```

The setup script downloads pinned official releases of Rojo 7.7.1, StyLua 2.6.0 and Lune 0.10.5 into this repository's ignored `.tools` directory. The check script validates Luau formatting/syntax, runs 28 gameplay tests and builds `build/grasslands.rbxlx` plus `build/GrasslandsClassProject.rbxl`. Python 3 structural checks also run in CI.

Open **that generated file** in Studio and press Play. Walk through the entrance to the meadow, visit the pond and barn, and test the cliff boundaries. Confirm both startup messages appear in Output. See [map validation and review](docs/map-review.md). The original game is not needed to build this version. The reused ground texture is a hosted Roblox asset and needs normal Roblox asset access.

## Development workflow

1. Select an issue with a user story and acceptance criteria.
2. Update local `main`, then create a feature branch such as `feature/12-grasslands-map`.
3. Implement a small change and test it. Commit source files with meaningful messages.
4. Push the branch and open a PR into `main`, linking the issue and recording test results.
5. Get a descriptive review from the other teammate and pass CI before merging.
6. Build from updated `main`, playtest the result, and publish to a separate class-project Roblox experience when ready.

GitHub protection applies to GitHub, not Studio publishing. A merge does not automatically publish the game. See [contributing](CONTRIBUTING.md), [Studio workflow](docs/studio-workflow.md), and [GitHub setup](docs/github-setup.md).

## Repository layout

- `src/server`: server-owned gameplay and validation.
- `src/client`: input, feedback, and client behavior.
- `src/shared`: shared types, configuration, and pure logic.
- `src/ui`: UI instances exported for Rojo.
- `world/grasslands`: the zone's exported models.
- `assets/creatures`: approved reusable visual assets.
- `tests`: pure gameplay cases, map/asset validators, and isolated Studio integration harnesses.
- `release`: final binary place and its provenance/hash manifest.
- `docs`: scope, backlog, asset provenance, sprint records, and development evidence.

## Validation and limitations

CI runs the required **Build and format** check on pushes to `main` and PRs. It checks formatting/Luau parsing, builds the place, runs 28 pure gameplay tests with Lune, and validates map structure, rigs and animation data. It also checks that the committed binary release matches a clean build. Studio two-client and device checks are recorded separately; Actions does not run Roblox or a Luau type checker. No coverage percentage is claimed.

CI retains the built place as a review artifact. Reviewers must also check the PR's Studio test evidence, especially for visual and multiplayer changes. No Roblox credentials or deployment keys are required for this workflow.

## Class evidence

Use issues, PRs, reviews, CI runs, real sprint records, and dated playtest evidence to document development. The initial infrastructure commit is the one-time repository bootstrap; later changes go through PRs. Do not backdate commits or mark planned gameplay complete before it works.

This repository has no open-source license grant. Asset permissions must be recorded before imports; public visibility alone does not grant reuse rights.
