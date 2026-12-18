# Build A Carnival promotional assets

Original, code-generated artwork for **Build A Carnival**. The identity uses **“Build the fun. Share the spark.”**, the Patchwork setting, and **Pip**, a star-topped ringmaster cube. The PNG files are ready to upload; the editable generator is `tools/generate_assets.py`.

## Experience icon and thumbnails

| File | Dimensions | Use |
| --- | --- | --- |
| `promotion/experience-icon.png` | 512×512 | Experience icon |
| `promotion/thumbnail-main.png` | 1920×1080 | Main experience thumbnail |
| `promotion/thumbnail-progression.png` | 1920×1080 | Quests and builder-title thumbnail |
| `promotion/thumbnail-friends.png` | 1920×1080 | Nearby-friend bonus thumbnail |
| `promotion/thumbnail-shop.png` | 1920×1080 | Robux game-pass thumbnail |

## Game-page banners

| File | Dimensions | Use |
| --- | --- | --- |
| `banners/banner-main.png` | 1920×1080 | Main Home Page or game-detail banner |
| `banners/banner-attractions.png` | 1920×1080 | Building pieces and attraction-income banner |
| `banners/banner-friends.png` | 1920×1080 | Friend bonus and Team badge banner |

Roblox calls these images **thumbnails** and uses them at the top of the game detail page and on the Home Page. Upload them in the Creator Dashboard under **Configurations → Places → Thumbnails**, using both the **Home Page** and **Experience Detail Page** tabs. The banners use Roblox's recommended 1920×1080, 16:9 size and keep essential text away from the bottom overlay. Activate two to five Home Page images to use thumbnail personalization.

See the official [Roblox thumbnail documentation](https://create.roblox.com/docs/production/publishing/thumbnails) for current upload, moderation, and content rules. All artwork must accurately represent the experience.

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

To generate all 11 images into a separate directory without replacing the checked-in files:

```bash
python3 tools/generate_assets.py --output /tmp/build-a-carnival-assets
python3 tools/validate_assets.py --root /tmp/build-a-carnival-assets
```

## Artwork and font license

The illustrations, Pip character, layouts, icons, banners, and generator were created for this project and are included under the repository’s Unlicense. Montserrat is included under the SIL Open Font License; see `fonts/OFL.txt`. The font is used only to render the promotional artwork and is not required by the Roblox game.
