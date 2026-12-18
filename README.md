# Funstar Building Game

A code-generated Roblox building sandbox with persistent plots, progression, starter quests, quick travel, and fixed-price Robux game passes. Environment and building models are assembled from Roblox parts in Luau; no external model or texture packs are required.

## Included

- 12 automatically assigned building plots with persistent builds
- 10 building pieces, including spheres, glass, gold, neon crystals, and exclusive rainbow blocks
- Grid snapping, stacking, rotation, removal, number-key selection, and session undo
- Confirmed plot clearing with server-side ownership checks
- Persistent Cash, placement statistics, quest completion, and builder titles
- Three automatic starter quests and titles from Newcomer to Legend
- Quick travel to your plot, spawn, and the shop kiosk
- Placement particles, built-in sound feedback, animated crystals, and rainbow blocks
- A generated fountain plaza, benches, trees, rocks, lamps, spawn platform, and shop kiosk
- Direct Robux game passes for `2x Money`, `VIP Tag`, and `Exclusive Items`
- Builder title tags for everyone and gold tags plus sparkles for VIP players
- A welcome guide, quest panel, HUD notifications, and controls reference

## Project structure

- `src/shared/Config.lua`: economy, plot limits, remote names, and game-pass IDs
- `src/shared/Catalog.lua`: building-piece appearance and exclusive-item rules
- `src/shared/Progression.lua`: title thresholds and quest definitions
- `src/shared/ModelFactory.lua`: code-generated 3D models and emitters
- `src/shared/BuildMath.lua`: shared snapping, rotation, and bounds checks
- `src/server`: DataStores, plots, building, progression, economy, navigation, purchases, and world generation
- `src/client`: building, shop, quests, navigation, HUD, avatar tags, and effects
- `tests/ProgressionTest.lua`: standalone progression tests
- `docs/DESIGN.md`: architecture and gameplay details

## Open in Roblox Studio

Install [Rojo](https://rojo.space/), then either serve the project with the Rojo Studio plugin:

```bash
rojo serve default.project.json
```

Or build a place file and open it in Studio:

```bash
mkdir -p build
rojo build default.project.json --output build/FunstarBuild.rbxlx
```

The generated `build/` directory is intentionally ignored by git. Press **Play** in Studio to generate and test the runtime world.

## Configure Robux game passes

Every game-pass ID intentionally ships as `0`. Basic building, quests, and income work without configuration, but paid perks stay locked until you complete these steps:

1. Publish the place to a Roblox universe.
2. Create three game passes for that universe: `2x Money`, `VIP Tag`, and `Exclusive Items`.
3. Set their fixed Robux prices in Roblox.
4. Copy their IDs into `Config.GamePasses` in `src/shared/Config.lua`.
5. Rebuild or re-serve the project and publish the update to the same place.

Real Robux purchases cannot be completed or verified by the local build alone. Test them with an appropriate Roblox account after publishing. The server checks ownership through `MarketplaceService`; clients cannot grant themselves perks.

## DataStores in Studio

For local DataStore testing, enable **Game Settings > Security > Enable Studio Access to API Services**. Data loads are retried after failures, and saves run when players leave and during server shutdown.

The DataStore name remains `FunstarBuildingGame_V1` for backward compatibility. New fields are optional when loading older profiles:

- `TotalBlocksPlaced`
- `Quests`
- `TotalEarned`
- `Cash`
- `PlotId`
- `Blocks`

Change `Config.SaveName` only if you intentionally want a fresh save namespace.

## Controls

| Input | Action |
| --- | --- |
| `B` | Open or close the build menu |
| Left mouse button | Place the selected piece |
| Right mouse button | Remove a piece from your plot |
| `R` | Rotate the selected piece by 90 degrees |
| `1` through `0` | Select one of the ten building pieces |
| `Z` | Undo the last placement or removal |
| `P` | Open or close the Robux shop |
| `Q` | Open or close quests and builder progress |
| Quick-travel buttons | Teleport to your plot, spawn, or the shop kiosk |

**Clear plot** requires a second confirmation click within three seconds. Clearing resets the session’s undo history. The current build controls are designed for keyboard and mouse. Basic pieces are free, and Cash is never accepted by the shop.

## Progression

- **First Steps:** place 5 pieces for a 50 Cash reward
- **Getting Creative:** place 25 pieces for a 150 Cash reward
- **Plot Tycoon:** earn 1,000 Cash from plot income for a 250 Cash reward
- **Titles:** Newcomer at 0 total earned, Builder at 250, Architect at 1,000, and Legend at 5,000

Quest rewards are automatic. Reward Cash does not count toward `TotalEarned`, so it cannot recursively complete the income quest or accelerate title thresholds.

## Customize

- Edit `src/shared/Catalog.lua` to add pieces or change colors, sizes, materials, and effects.
- Edit `src/shared/Progression.lua` to change titles and quests.
- Edit `src/shared/ModelFactory.lua` to change the generated 3D environment.
- Edit `src/shared/Config.lua` to change plot count, income, limits, and game-pass IDs.
- Edit the client controllers to restyle the UI.

## Validation

```bash
stylua --check src tests
luau-compile --only-parse $(find src tests -name '*.lua' -type f | sort)
luau tests/ProgressionTest.lua
mkdir -p build
rojo build default.project.json --output build/FunstarBuild.rbxlx
```

These checks validate formatting, syntax, progression logic, and project structure. Runtime building, DataStores, particles, sounds, teleports, and purchases still need testing in Roblox Studio and the published experience.

## Contributing and license

See [CONTRIBUTING.md](CONTRIBUTING.md) for validation and the required commit co-author trailer. This project is released under the [Unlicense](LICENSE).
