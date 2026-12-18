# Design

## Gameplay loop

1. The server generates a shared world, fountain plaza, and 12 plots.
2. A joining player loads their profile and receives an available plot, preferring their previous plot.
3. New players receive a welcome guide and three automatic starter quests.
4. The player builds with free basic pieces or pass-exclusive pieces.
5. The server validates every edit, updates saved build data, and records placement statistics.
6. The plot generates Cash every five seconds. The optional `2x Money` pass doubles that income.
7. Income and placement milestones award quest Cash and unlock builder titles.
8. The player leaves; the server saves Cash, progression, plot preference, and the current build.

Cash is a progression and income mechanic, not a shop currency. All paid perks use Roblox game passes and Robux.

## Progression

`src/shared/Progression.lua` is the single source of truth for title thresholds and quest definitions. The server tracks:

- `TotalBlocksPlaced`: lifetime accepted placements; undoing a placement does not erase history
- `TotalEarned`: lifetime plot income, excluding quest rewards
- `Quests`: one-time completion flags for automatic rewards
- `Cash`: spendable score balance, including plot income and quest rewards

Titles are Newcomer, Builder, Architect, and Legend. `ProgressionService` evaluates quests after accepted placements and income, updates leaderstats, sends stats to the client, and replicates the current title through `BuilderTitle`.

## Monetization

| Pass | Effect | Implementation |
| --- | --- | --- |
| `2x Money` | Doubles passive plot income | Server-checked player attribute used by `EconomyService` |
| `VIP Tag` | Gold avatar tag and sparkles | Server-checked attribute replicated to `CharacterTagController` |
| `Exclusive Items` | Gold, neon crystal, and rainbow pieces | Client menu lock plus server ownership check on every placement |

The client opens Roblox's `PromptGamePassPurchase` interface. The server listens for the purchase result, clears the relevant ownership cache entry, and calls `UserOwnsGamePassAsync`. Prices and product IDs are configured in Roblox and `src/shared/Config.lua`; the game does not implement custom payments, randomized paid rewards, or client-trusted purchase grants.

## Server authority

The build client sends only an item ID, world position, and Y rotation. The server:

- Resolves the player's assigned plot and verifies ownership
- Resolves item appearance from the shared catalog rather than trusting client appearance data
- Checks exclusive-pass ownership for restricted pieces
- Normalizes rotation and snaps X/Z coordinates to the grid
- Checks finite coordinates, plot bounds, height, block count, and cooldowns
- Creates the part in the server-owned plot and updates the profile used for saving
- Awards placement progress only after an accepted placement

Removal requests contain a block ID. The server only removes a matching block inside the requesting player's own plot. Session history is capped at 30 actions and supports undoing placements and removals. Clearing a plot requires a client confirmation but is also restricted by the server to the owner; it intentionally resets undo history.

Quick travel accepts only `Plot`, `Spawn`, or `Shop`. The server validates the character, destination, and cooldown before pivoting it.

## Persistence

Each player uses the DataStore key `Player_<userId>` in the `FunstarBuildingGame_V1` DataStore. The profile shape is:

```lua
{
    Cash = 0,
    TotalEarned = 0,
    TotalBlocksPlaced = 0,
    Quests = {
        FirstSteps = true,
    },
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

Build positions are stored relative to the plot origin. New fields are optional when loading older profiles. Profiles are session-specific during loading and saving so delayed callbacks from an old session do not clear a newer session. Failed loads are retried rather than immediately replacing existing data with a default profile.

## Generated models and effects

`ModelFactory.lua` builds low-poly models at runtime from anchored parts. Trees combine cylinders and balls, rocks use rotated ball parts, crystals use rotated glowing parts, point lights, and sparkles, and the kiosk combines a counter, posts, roof, sign, and crystal. The plaza adds a fountain and benches. Plots include a base, neon borders, a sign, and a server-owned builds folder.

`EffectsController` creates distance-culled placement bursts and uses built-in Roblox sounds. `AmbientController` animates crystals and rainbow pieces locally. `CharacterTagController` renders builder titles and VIP tags and attaches VIP sparkles. These effects use code and built-in Roblox assets rather than external model or texture packs.

## Main modules

- `GameServer`: creates remotes before requiring services, then coordinates startup and player state
- `PlayerData`: loading, retries, sanitizing, saving, and shutdown persistence
- `PlotService`: plot generation, assignment, release, and ownership
- `BuildService`: restoration, placement, removal, undo, clearing, validation, and serialization
- `ProgressionService`: quest rewards, titles, stats replication, and leaderstats updates
- `EconomyService`: leaderstats, passive income, and the double-money multiplier
- `NavigationService`: validated quick-travel destinations and cooldowns
- `ShopService`: ownership checks, cache invalidation, and perk attributes
- `WorldService`: generated ground, plaza, spawn, kiosk, lamps, scenery, and lighting
- `BuildController`: ghost preview, input, selection, undo, clear confirmation, and build requests
- `ProgressionController`: welcome guide, quest list, and title progress
- `NavigationController`: quick-travel buttons
- `ShopController`: pass catalog, Roblox price lookup, and purchase prompts
- `HUDController`: Cash, plot state, controls, and notifications
- `EffectsController` and `AmbientController`: placement feedback and ambient animation
- `CharacterTagController`: builder titles, VIP tags, and VIP sparkles

## Current limits

- Building controls target keyboard and mouse.
- Each saved build piece is one part; environment models can contain multiple parts.
- There are 12 concurrent plots and 120 saved pieces per plot.
- Undo history lasts for the current server session and holds 30 actions per player.
- Game-pass IDs are placeholders until configured for a published universe.
- Local syntax, unit tests, and Rojo builds do not replace Roblox Studio runtime testing.
