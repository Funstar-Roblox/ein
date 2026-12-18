# Promotional assets

Original, code-generated artwork for Funstar Build. The PNG files are ready to upload; the editable generator is `tools/generate_assets.py`.

## Experience assets

| File | Dimensions | Use |
| --- | --- | --- |
| `promotion/experience-icon.png` | 512×512 | Experience icon |
| `promotion/thumbnail-main.png` | 1920×1080 | Main experience thumbnail |
| `promotion/thumbnail-progression.png` | 1920×1080 | Quests and builder-title thumbnail |
| `promotion/thumbnail-friends.png` | 1920×1080 | Nearby-friend bonus thumbnail |
| `promotion/thumbnail-shop.png` | 1920×1080 | Robux game-pass thumbnail |

Upload the icon and thumbnails from the experience’s page in the [Roblox Creator Dashboard](https://create.roblox.com/dashboard/creations). Review the current Roblox image requirements and moderation rules before publishing.

## Game-pass icons

| File | Dimensions | Pass |
| --- | --- | --- |
| `game-passes/double-money.png` | 512×512 | `2x Money` |
| `game-passes/vip-tag.png` | 512×512 | `VIP Tag` |
| `game-passes/exclusive-items.png` | 512×512 | `Exclusive Items` |

Upload each image when creating or editing its corresponding game pass under **Monetization → Passes**. Match the icon to the pass name and description in `src/shared/Config.lua`.

## Regenerate

```bash
python3 -m pip install -r tools/requirements-assets.txt
python3 tools/generate_assets.py
python3 tools/validate_assets.py
```

To generate into a separate directory without replacing the checked-in files:

```bash
python3 tools/generate_assets.py --output /tmp/funstar-assets
python3 tools/validate_assets.py --root /tmp/funstar-assets
```

## Artwork and font license

The illustrations, layouts, icons, and generator were created for this project and are included under the repository’s Unlicense. Montserrat is included under the SIL Open Font License; see `fonts/OFL.txt`. The font is used only to render the promotional artwork and is not required by the Roblox game.
