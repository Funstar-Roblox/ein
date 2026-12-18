# Design

## Gameplay loop

1. The server generates a shared world and 12 plots.
2. A joining player loads their profile and receives an available plot, preferring their previous plot.
3. The player builds with free basic pieces or pass-exclusive pieces.
4. The server validates every edit and updates the player's saved build data.
5. The plot generates Cash every five seconds. The optional `2x Money` pass doubles that income.
6. The player leaves; the server saves Cash, plot preference, and the current build.

Cash is a progression score and income mechanic, not a shop currency. All paid items use Roblox game passes and Robux.

## Monetization

| Pass | Effect | Implementation |
| --- | --- | --- |
| `2x Money` | Doubles passive plot income | Server-checked player attribute used by `EconomyService` |
| `VIP Tag` | Displays a gold tag above the avatar | Server-checked attribute replicated to `CharacterTagController` |
| `Exclusive Items` | Unlocks gold blocks and neon crystals | Client menu lock plus server ownership check on every placement |

The client opens Roblox's `PromptGamePassPurchase` interface. The server listens for the purchase result, clears the relevant ownership cache entry, and calls `UserOwnsGamePassAsync`. Prices and product IDs are configured in Roblox and `src/shared/Config.lua`; the game does not implement custom payments, randomized paid rewards, or client-trusted purchase grants.

## Server authority

The build client sends only an item ID, world position, and Y rotation. The server:

- Resolves the player's assigned plot and verifies ownership
- Resolves item appearance from the shared catalog rather than trusting client appearance data
- Checks exclusive-pass ownership for restricted pieces
- Normalizes rotation and snaps X/Z coordinates to the grid
- Checks finite coordinates, plot bounds, height, block count, and cooldowns
- Creates the part in the server-owned plot and updates the profile used for saving

Removal requests contain a block ID. The server only removes a matching block inside the requesting player's own plot.

## Persistence

Each player uses the DataStore key `Player_<userId>` in the `FunstarBuildingGame_V1` DataStore. The profile shape is:

```lua
{
    Cash = 0,
    TotalEarned = 0,
    PlotId = 1,
    Blocks = {
        {
            Id = "server-generated-id",
            Item = "Cube",
            Position = { X = 0, Y = 2, Z = 0 },
            Rotation = 90,
        },
    },
}
```

Build positions are stored relative to the plot origin. Profiles are session-specific during loading and saving so delayed callbacks from an old session do not clear a newer session. Failed loads are retried rather than immediately replacing existing data with a default profile.

## Generated 3D models

`ModelFactory.lua` builds low-poly models at runtime from anchored parts. Trees combine cylinders and balls, rocks use rotated ball parts, crystals use rotated glowing parts and point lights, and the kiosk combines a counter, posts, roof, sign, and crystal. Plots include a base, neon borders, a sign, and a server-owned builds folder. This keeps the repository self-contained and makes every model editable in code.

## Main modules

- `GameServer`: creates remotes before requiring services, then coordinates startup and player state
- `PlayerData`: loading, retries, sanitizing, saving, and shutdown persistence
- `PlotService`: plot generation, assignment, release, and ownership
- `BuildService`: restoration, placement, removal, validation, and build serialization
- `EconomyService`: leaderstats, passive income, and the double-money multiplier
- `ShopService`: ownership checks, cache invalidation, and perk attributes
- `WorldService`: generated ground, spawn, kiosk, lamps, trees, and rocks
- `BuildController`: ghost preview, input, selection, and build requests
- `ShopController`: pass catalog, Roblox price lookup, and purchase prompts
- `HUDController`: Cash, plot state, and notifications
- `CharacterTagController`: replicated VIP avatar tags

## Current limits

- Building controls target keyboard and mouse.
- Each saved build piece is one part; environment models can contain multiple parts.
- There are 12 concurrent plots and 120 saved pieces per plot.
- Game-pass IDs are placeholders until configured for a published universe.
- Local syntax and Rojo builds do not replace Roblox Studio runtime testing.
