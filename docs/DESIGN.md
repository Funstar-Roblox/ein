# Build A Carnival design

**Build the fun. Share the spark.**

Build A Carnival is a colorful carnival tycoon set in the Patchwork. Players construct attractions on persistent plots and earn ticket Cash from them. Pip, a star-topped ringmaster cube, welcomes players, animates beside the spawn plaza, and appears throughout the promotional artwork.

## Gameplay loop

1. The server generates the Patchwork, a fountain plaza, striped big-top, carnival arch, animated Pip mascot, and 12 attraction plots.
2. A joining player loads their profile and receives an available plot, preferring their previous plot.
3. New players receive Pip's welcome guide and four automatic starter quests.
4. The player builds an attraction with free basic pieces or pass-exclusive pieces.
5. The server validates every edit, updates saved build data, and records placement statistics.
6. The attraction generates ticket Cash every five seconds. The optional `2x Money` pass doubles that income, and nearby mutual friends add up to +30%.
7. Income and placement milestones award quest Cash and unlock builder titles.
8. The player leaves; the server saves Cash, progression, plot preference, and the current build.

Ticket Cash is a progression and income mechanic, not a shop currency. All paid perks use Roblox game passes and Robux.

## Progression

`src/shared/Progression.lua` is the single source of truth for title thresholds and quest definitions. The server tracks:

- `TotalBlocksPlaced`: lifetime accepted placements; undoing a placement does not erase history
- `TotalEarned`: lifetime attraction income, excluding quest rewards
- `FriendEarned`: lifetime attraction income earned while at least one mutual friend was nearby
- `Quests`: one-time completion flags for automatic rewards
- `Cash`: spendable ticket balance, including attraction income and quest rewards

Titles are Newcomer, Builder, Architect, and Legend. `ProgressionService` evaluates quests after accepted placements and income, updates leaderstats, sends stats to the client, and replicates the current title through `BuilderTitle` and the Team badge through `TeamPlayer`.

## Friend bonuses

`src/shared/Party.lua` holds the pure bonus rules: a 35-stud radius, +10% income per nearby mutual friend, and a +30% cap. `FriendService` runs on the server, checks `Player:IsFriendsWith` in both directions, caches friendship results for the server session, and reevaluates proximity on a one-second timer and during income ticks. It exposes each player's current multiplier and nearby-friend count through the `FriendBonusUpdated` remote.

`EconomyService` multiplies attraction income by the friend bonus in addition to the `2x Money` pass, and records income earned while the bonus is active toward `FriendEarned`. The Better Together quest awards 200 Cash and a Team badge after 500 Cash earned with friends nearby. `HUDController` shows the active bonus, and `CharacterTagController` renders the Team badge. Friendship and proximity are never trusted from the client.

## Monetization

| Pass | Effect | Implementation |
| --- | --- | --- |
| `2x Money` | Doubles passive attraction income | Server-checked player attribute used by `EconomyService` |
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

Each player uses the DataStore key `Player_<userId>` in the legacy `FunstarBuildingGame_V1` DataStore. Its name is intentionally unchanged so the Build A Carnival identity does not reset existing saves. The profile shape is:

```lua
{
    Cash = 0,
    TotalEarned = 0,
    FriendEarned = 0,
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

`ModelFactory.lua` builds low-poly models at runtime from anchored parts. Trees combine cylinders and balls, rocks use rotated ball parts, crystals use rotated glowing parts, point lights, and sparkles, and Pip's kiosk combines a counter, posts, roof, sign, and crystal. The spawn adds a striped big-top, a Build A Carnival arch with colorful bunting, and Pip, a cube ringmaster with a face, bow tie, and star antenna. The plaza adds a fountain and benches. Plots include a base, neon borders, a sign, and a server-owned builds folder.

`EffectsController` creates distance-culled placement bursts and uses built-in Roblox sounds. `AmbientController` animates Pip, crystals, and rainbow pieces locally. `CharacterTagController` renders builder titles and VIP tags and attaches VIP sparkles. These effects use code and built-in Roblox assets rather than external model or texture packs.

## Main modules

- `GameServer`: creates remotes before requiring services, then coordinates startup and player state
- `PlayerData`: loading, retries, sanitizing, saving, and shutdown persistence
- `PlotService`: plot generation, assignment, release, and ownership
- `BuildService`: restoration, placement, removal, undo, clearing, validation, and serialization
- `ProgressionService`: quest rewards, titles, stats replication, and leaderstats updates
- `EconomyService`: leaderstats, passive income, and the double-money and friend multipliers
- `FriendService`: mutual-friend checks, proximity tracking, and bonus replication
- `NavigationService`: validated quick-travel destinations and cooldowns
- `ShopService`: ownership checks, cache invalidation, and perk attributes
- `WorldService`: generated ground, plaza, carnival arch, big-top, Pip mascot, spawn, kiosk, lamps, scenery, and lighting
- `BuildController`: ghost preview, input, selection, undo, clear confirmation, and build requests
- `ProgressionController`: welcome guide, quest list, and title progress
- `NavigationController`: quick-travel buttons
- `ShopController`: pass catalog, Roblox price lookup, and purchase prompts
- `HUDController`: Cash, plot state, controls, and notifications
- `EffectsController` and `AmbientController`: placement feedback and ambient animation
- `CharacterTagController`: builder titles, VIP tags, Team badge, and VIP sparkles

## Promotional assets and CI

`assets/` contains 11 original code-generated images: a 512x512 experience icon, four 1920x1080 thumbnails, three 1920x1080 game-page banners, and three 512x512 game-pass icons. `tools/generate_assets.py` regenerates them with Pillow and the bundled Montserrat font (SIL Open Font License, see `assets/fonts/OFL.txt`). `tools/validate_assets.py` checks dimensions and PNG integrity. See `assets/README.md` for upload instructions.

`.github/workflows/ci.yml` runs StyLua, Luau parsing, the progression and party tests, asset regeneration and validation, and a Rojo build on pull requests and pushes to `main`. The built place is uploaded as a short-lived artifact. Tool downloads are pinned by version and SHA-256.

## Current limits

- Building controls target keyboard and mouse.
- Each saved build piece is one part; environment models can contain multiple parts.
- There are 12 concurrent plots and 120 saved pieces per plot.
- Undo history lasts for the current server session and holds 30 actions per player.
- Game-pass IDs are placeholders until configured for a published universe.
- Local syntax, unit tests, and Rojo builds do not replace Roblox Studio runtime testing, including Pip's animation and the carnival arch.
