# Funstar Building Game

A code-generated Roblox building sandbox with persistent plots, passive Cash income, and fixed-price Robux game passes. All environment and building models are assembled from Roblox parts in Luau; no external models, textures, or paid assets are required.

## Included

- 12 automatically assigned building plots
- Grid-snapped placement, stacking, rotation, and removal
- Server-validated plot ownership, build bounds, cooldowns, and block limits
- Persistent Cash, plot assignment, and builds using DataStores
- Passive income based on plot activity
- Direct Robux game passes for `2x Money`, `VIP Tag`, and `Exclusive Items`
- Gold blocks and neon crystals unlocked by the Exclusive Items pass
- Code-generated trees, rocks, lamps, crystals, spawn platform, plots, and shop kiosk
- Keyboard/mouse build controls and a Roblox-hosted purchase prompt

## Project structure

- `src/shared/Config.lua`: economy, plot limits, remote names, and game-pass IDs
- `src/shared/Catalog.lua`: building-piece appearance and exclusive-item rules
- `src/shared/ModelFactory.lua`: all code-generated 3D models
- `src/shared/BuildMath.lua`: shared snapping, rotation, and bounds checks
- `src/server`: DataStores, plots, building, economy, purchases, and world generation
- `src/client`: build controls, shop, HUD, and VIP tags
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

The generated `build/` directory is intentionally ignored by git.

## Configure Robux game passes

The project intentionally ships with every game-pass ID set to `0`. Basic building and income work without configuration, but paid perks stay locked until you complete these steps:

1. Publish the place to a Roblox universe.
2. Create three game passes for that universe: `2x Money`, `VIP Tag`, and `Exclusive Items`.
3. Set their fixed Robux prices in Roblox.
4. Copy their IDs into `Config.GamePasses` in `src/shared/Config.lua`.
5. Rebuild or re-serve the project and test the purchase prompts.

Real Robux purchases cannot be completed or verified by the local build alone. Test them with an appropriate Roblox account after publishing. The server checks ownership through `MarketplaceService`; clients cannot grant themselves perks.

## DataStores in Studio

For local DataStore testing, enable **Game Settings > Security > Enable Studio Access to API Services**. Data loads are retried after failures, and saves run when players leave and during server shutdown. The production DataStore name is `FunstarBuildingGame_V1`; change `Config.SaveName` if you intentionally want a fresh save namespace.

## Controls

| Input | Action |
| --- | --- |
| `B` | Open or close the build menu |
| Left mouse button | Place the selected piece |
| Right mouse button | Remove a piece from your plot |
| `R` | Rotate the selected piece by 90 degrees |
| `P` | Open or close the Robux shop |

The current build controls are designed for keyboard and mouse. Basic pieces are free. Cash is earned passively and is never accepted by the shop.

## Customize

- Edit `src/shared/Catalog.lua` to add building pieces or change colors, sizes, and materials.
- Edit `src/shared/ModelFactory.lua` to change the generated 3D environment.
- Edit `src/shared/Config.lua` to change plot count, income, limits, and game-pass IDs.
- Edit the client controllers to restyle the UI.

## Validation

The project is formatted with StyLua and can be checked with:

```bash
stylua --check src
luau-compile --only-parse $(find src -name '*.lua' -type f | sort)
rojo build default.project.json --output build/FunstarBuild.rbxlx
```

Luau parsing and the Rojo build validate syntax and project structure. Runtime building, DataStores, and purchases still need testing in Roblox Studio and the published experience.

## License

This project is released under the [Unlicense](LICENSE).
