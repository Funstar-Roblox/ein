import argparse
import math
from functools import lru_cache
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
FONT_PATH = ROOT / "assets/fonts/Montserrat.ttf"
NAVY = (18, 23, 43)
PANEL = (28, 36, 61)
WHITE = (245, 248, 255)
MUTED = (174, 190, 216)
CYAN = (85, 214, 255)
GOLD = (255, 211, 90)
PURPLE = (181, 102, 255)
GREEN = (94, 230, 168)
PINK = (255, 110, 180)
ORANGE = (255, 145, 75)
GAME_NAME = "BUILD A CARNIVAL"
TAGLINE = "BUILD THE FUN. SHARE THE SPARK."
WORLD_NAME = "THE PATCHWORK"


@lru_cache(maxsize=None)
def get_font(size, weight=700):
    font = ImageFont.truetype(str(FONT_PATH), size=size)
    font.set_variation_by_axes([weight])
    return font


def shade(color, factor):
    return tuple(max(0, min(255, int(channel * factor))) for channel in color)


def gradient(size, top, bottom):
    width, height = size
    image = Image.new("RGBA", size)
    draw = ImageDraw.Draw(image)
    for y in range(height):
        amount = y / max(1, height - 1)
        color = tuple(int(top[i] * (1 - amount) + bottom[i] * amount) for i in range(3))
        draw.line((0, y, width, y), fill=(*color, 255))
    return image


def add_glow(image, center, radius, color, strength=120):
    overlay = Image.new("RGBA", image.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay, "RGBA")
    x, y = center
    steps = 36
    for index in range(steps, 0, -1):
        current = int(radius * index / steps)
        alpha = int(strength * (1 - index / steps) ** 2)
        draw.ellipse((x - current, y - current, x + current, y + current), fill=(*color, alpha))
    return Image.alpha_composite(image, overlay)


def draw_text(image, xy, content, size, fill=WHITE, weight=700, anchor="la", stroke=0):
    draw = ImageDraw.Draw(image, "RGBA")
    draw.text(
        xy,
        content,
        font=get_font(size, weight),
        fill=fill,
        anchor=anchor,
        stroke_width=stroke,
        stroke_fill=(*NAVY, 220),
    )


def text_width(image, content, size, weight=700):
    draw = ImageDraw.Draw(image)
    return draw.textlength(content, font=get_font(size, weight))


def draw_star(image, center, outer, inner, color, points=5, rotation=-90):
    draw = ImageDraw.Draw(image, "RGBA")
    x, y = center
    vertices = []
    for index in range(points * 2):
        radius = outer if index % 2 == 0 else inner
        angle = math.radians(rotation + index * 180 / points)
        vertices.append((x + math.cos(angle) * radius, y + math.sin(angle) * radius))
    draw.polygon(vertices, fill=color)


def draw_pill(image, xy, content, color=CYAN, size=28, text_color=NAVY):
    x, y = xy
    width = text_width(image, content, size) + 48
    draw = ImageDraw.Draw(image, "RGBA")
    draw.rounded_rectangle((x, y, x + width, y + 58), radius=29, fill=(*color, 235))
    draw_text(image, (x + width / 2, y + 29), content, size, text_color, 800, "mm")
    return width


def draw_cube(image, center, size, color, outline=True):
    draw = ImageDraw.Draw(image, "RGBA")
    x, y = center
    s = size
    top = [(x, y - s), (x + s, y - s / 2), (x, y), (x - s, y - s / 2)]
    left = [(x - s, y - s / 2), (x, y), (x, y + s), (x - s, y + s / 2)]
    right = [(x, y), (x + s, y - s / 2), (x + s, y + s / 2), (x, y + s)]
    edge = (*shade(color, 1.35), 220) if outline else None
    draw.polygon(left, fill=(*shade(color, 0.72), 255))
    draw.polygon(right, fill=(*shade(color, 0.9), 255))
    draw.polygon(top, fill=(*shade(color, 1.15), 255))
    if outline:
        draw.line(top + [top[0]], fill=edge, width=max(2, int(s * 0.035)), joint="curve")
        draw.line(left + [left[0]], fill=edge, width=max(2, int(s * 0.025)), joint="curve")
        draw.line(right + [right[0]], fill=edge, width=max(2, int(s * 0.025)), joint="curve")


def draw_mascot(image, center, scale=1.0, color=CYAN):
    draw = ImageDraw.Draw(image, "RGBA")
    x, y = center
    s = scale
    draw.line((x, y - 95 * s, x, y - 65 * s), fill=(*GOLD, 255), width=max(2, int(6 * s)))
    draw_star(image, (x, y - 112 * s), 26 * s, 11 * s, GOLD)
    draw.rounded_rectangle(
        (x - 105 * s, y - 15 * s, x - 78 * s, y + 45 * s),
        radius=max(2, int(12 * s)),
        fill=(*shade(color, 0.75), 255),
    )
    draw.rounded_rectangle(
        (x + 78 * s, y - 15 * s, x + 105 * s, y + 45 * s),
        radius=max(2, int(12 * s)),
        fill=(*shade(color, 0.75), 255),
    )
    for foot_x in (x - 45 * s, x + 45 * s):
        draw.rounded_rectangle(
            (foot_x - 28 * s, y + 55 * s, foot_x + 28 * s, y + 92 * s),
            radius=max(2, int(12 * s)),
            fill=(50, 105, 160, 255),
        )
    draw.rounded_rectangle(
        (x - 82 * s, y - 72 * s, x + 82 * s, y + 82 * s),
        radius=max(2, int(24 * s)),
        fill=(*shade(color, 0.55), 255),
    )
    draw.rounded_rectangle(
        (x - 78 * s, y - 82 * s, x + 78 * s, y + 68 * s),
        radius=max(2, int(22 * s)),
        fill=(*color, 255),
        outline=(*shade(color, 1.2), 255),
        width=max(2, int(4 * s)),
    )
    draw.rounded_rectangle(
        (x - 58 * s, y - 66 * s, x + 58 * s, y - 50 * s),
        radius=max(2, int(8 * s)),
        fill=(255, 255, 255, 35),
    )
    for eye_x in (x - 30 * s, x + 30 * s):
        draw.ellipse(
            (eye_x - 9 * s, y - 20 * s, eye_x + 9 * s, y + 8 * s),
            fill=(*NAVY, 255),
        )
        draw.ellipse(
            (eye_x - 4 * s, y - 15 * s, eye_x + 1 * s, y - 9 * s),
            fill=(255, 255, 255, 230),
        )
    for cheek_x in (x - 52 * s, x + 52 * s):
        draw.ellipse(
            (cheek_x - 12 * s, y + 10 * s, cheek_x + 12 * s, y + 24 * s),
            fill=(*PINK, 90),
        )
    draw.arc(
        (x - 25 * s, y + 2 * s, x + 25 * s, y + 34 * s),
        10,
        170,
        fill=(*NAVY, 255),
        width=max(2, int(5 * s)),
    )
    draw.polygon(
        [(x, y + 48 * s), (x - 30 * s, y + 35 * s), (x - 30 * s, y + 61 * s)],
        fill=(*PINK, 255),
    )
    draw.polygon(
        [(x, y + 48 * s), (x + 30 * s, y + 35 * s), (x + 30 * s, y + 61 * s)],
        fill=(*PURPLE, 255),
    )
    draw.ellipse(
        (x - 8 * s, y + 40 * s, x + 8 * s, y + 56 * s),
        fill=(*GOLD, 255),
    )


def draw_tent(image, center, scale=1.0):
    draw = ImageDraw.Draw(image, "RGBA")
    x, y = center
    s = scale
    draw.rounded_rectangle(
        (x - 105 * s, y - 10 * s, x + 105 * s, y + 130 * s),
        radius=max(2, int(12 * s)),
        fill=(*shade(PURPLE, 0.55), 255),
    )
    segments = [(-130, -65, CYAN), (-65, 0, GOLD), (0, 65, PURPLE), (65, 130, CYAN)]
    for left, right, color in segments:
        draw.polygon(
            [
                (x, y - 160 * s),
                (x + left * s, y + 10 * s),
                (x + right * s, y + 10 * s),
            ],
            fill=(*color, 255),
        )
    draw.line(
        [(x - 130 * s, y + 10 * s), (x, y - 160 * s), (x + 130 * s, y + 10 * s)],
        fill=(255, 255, 255, 180),
        width=max(2, int(4 * s)),
        joint="curve",
    )
    draw.rounded_rectangle(
        (x - 42 * s, y + 45 * s, x + 42 * s, y + 130 * s),
        radius=max(2, int(30 * s)),
        fill=(*NAVY, 255),
        outline=(*GOLD, 255),
        width=max(2, int(4 * s)),
    )
    draw_text(image, (x, y + 70 * s), "FUN", max(8, int(24 * s)), GOLD, 900, "mm")
    draw.line((x, y - 160 * s, x, y - 195 * s), fill=(*GOLD, 255), width=max(2, int(4 * s)))
    draw_star(image, (x, y - 205 * s), 20 * s, 9 * s, GOLD)
    draw.line(
        (x - 110 * s, y + 130 * s, x + 110 * s, y + 130 * s),
        fill=(*GOLD, 255),
        width=max(2, int(6 * s)),
    )


def draw_platform(image, center, scale=1.0):
    draw = ImageDraw.Draw(image, "RGBA")
    x, y = center
    width = 300 * scale
    height = 112 * scale
    depth = 42 * scale
    top = [(x, y - height), (x + width, y), (x, y + height), (x - width, y)]
    left = [(x - width, y), (x, y + height), (x, y + height + depth), (x - width, y + depth)]
    right = [(x, y), (x + width, y), (x + width, y + depth), (x, y + height + depth)]
    draw.polygon(left, fill=(54, 65, 91, 255))
    draw.polygon(right, fill=(43, 53, 78, 255))
    draw.polygon(top, fill=(93, 111, 143, 255))
    draw.line(top + [top[0]], fill=(*CYAN, 230), width=max(2, int(5 * scale)), joint="curve")
    for amount in (-0.5, 0, 0.5):
        draw.line(
            (x - width * (1 - abs(amount)), y + height * amount, x + width * (1 - abs(amount)), y - height * amount),
            fill=(255, 255, 255, 24),
            width=2,
        )


def draw_crystal(image, center, scale=1.0, color=PURPLE):
    draw = ImageDraw.Draw(image, "RGBA")
    x, y = center
    s = scale
    points = [(x, y - 150 * s), (x + 82 * s, y - 35 * s), (x + 52 * s, y + 105 * s), (x, y + 150 * s), (x - 52 * s, y + 105 * s), (x - 82 * s, y - 35 * s)]
    draw.polygon(points, fill=(*shade(color, 0.85), 245))
    draw.polygon([(x, y - 150 * s), (x + 82 * s, y - 35 * s), (x, y + 20 * s), (x - 82 * s, y - 35 * s)], fill=(*shade(color, 1.25), 255))
    draw.polygon([(x, y - 150 * s), (x, y + 20 * s), (x, y + 150 * s), (x - 52 * s, y + 105 * s), (x - 82 * s, y - 35 * s)], fill=(*shade(color, 0.65), 255))
    draw.line([(x, y - 150 * s), (x + 82 * s, y - 35 * s), (x + 52 * s, y + 105 * s), (x, y + 150 * s)], fill=(255, 255, 255, 180), width=max(2, int(4 * s)))


def draw_coin(image, center, radius, label="2x"):
    draw = ImageDraw.Draw(image, "RGBA")
    x, y = center
    draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=(*shade(GOLD, 0.72), 255), outline=(*GOLD, 255), width=max(4, radius // 12))
    draw.ellipse((x - radius * 0.82, y - radius * 0.82, x + radius * 0.82, y + radius * 0.82), fill=(*GOLD, 255), outline=(255, 244, 180, 255), width=max(3, radius // 18))
    draw_text(image, (x, y - radius * 0.05), label, int(radius * 0.85), NAVY, 900, "mm", 2)


def draw_avatar(image, center, scale, shirt, skin=(244, 190, 135), vip=False):
    draw = ImageDraw.Draw(image, "RGBA")
    x, y = center
    s = scale
    draw.rounded_rectangle((x - 48 * s, y + 20 * s, x + 48 * s, y + 130 * s), radius=int(18 * s), fill=(*shirt, 255))
    draw.rounded_rectangle((x - 62 * s, y + 35 * s, x - 42 * s, y + 105 * s), radius=int(10 * s), fill=(*skin, 255))
    draw.rounded_rectangle((x + 42 * s, y + 35 * s, x + 62 * s, y + 105 * s), radius=int(10 * s), fill=(*skin, 255))
    draw.rounded_rectangle((x - 40 * s, y + 120 * s, x - 5 * s, y + 190 * s), radius=int(8 * s), fill=(45, 55, 80, 255))
    draw.rounded_rectangle((x + 5 * s, y + 120 * s, x + 40 * s, y + 190 * s), radius=int(8 * s), fill=(45, 55, 80, 255))
    draw.ellipse((x - 55 * s, y - 85 * s, x + 55 * s, y + 25 * s), fill=(*skin, 255))
    draw.pieslice((x - 58 * s, y - 92 * s, x + 58 * s, y + 20 * s), 180, 360, fill=(65, 45, 40, 255))
    draw.ellipse((x - 25 * s, y - 35 * s, x - 15 * s, y - 25 * s), fill=(30, 35, 50, 255))
    draw.ellipse((x + 15 * s, y - 35 * s, x + 25 * s, y - 25 * s), fill=(30, 35, 50, 255))
    draw.arc((x - 20 * s, y - 20 * s, x + 20 * s, y + 2 * s), 10, 170, fill=(120, 70, 60, 255), width=max(2, int(3 * s)))
    if vip:
        crown = [(x - 45 * s, y - 82 * s), (x - 35 * s, y - 125 * s), (x - 10 * s, y - 98 * s), (x, y - 135 * s), (x + 12 * s, y - 98 * s), (x + 38 * s, y - 125 * s), (x + 45 * s, y - 82 * s)]
        draw.polygon(crown, fill=(*GOLD, 255))


def icon_base(top, bottom, glow_color):
    image = gradient((512, 512), top, bottom)
    image = add_glow(image, (256, 230), 260, glow_color, 150)
    draw = ImageDraw.Draw(image, "RGBA")
    for offset in range(0, 513, 64):
        draw.line((offset, 0, offset, 512), fill=(255, 255, 255, 12), width=1)
        draw.line((0, offset, 512, offset), fill=(255, 255, 255, 12), width=1)
    draw.rounded_rectangle((14, 14, 498, 498), radius=70, outline=(255, 255, 255, 45), width=4)
    return image


def thumbnail_base(top=(20, 27, 52), bottom=(10, 14, 29)):
    image = gradient((1920, 1080), top, bottom)
    image = add_glow(image, (1450, 420), 650, CYAN, 90)
    image = add_glow(image, (350, 900), 520, PURPLE, 75)
    draw = ImageDraw.Draw(image, "RGBA")
    for x in range(-500, 2400, 120):
        draw.line((x, 1080, x + 900, 0), fill=(255, 255, 255, 9), width=2)
    return image


def draw_logo(image, x, y, compact=False):
    scale = 0.72 if compact else 1.0
    draw_mascot(image, (x + 65 * scale, y + 85 * scale), 0.55 * scale)
    draw_text(image, (x + 150 * scale, y), "BUILD A", int(38 * scale), GOLD, 800)
    draw_text(image, (x + 150 * scale, y + 42 * scale), "CARNIVAL", int(88 * scale), CYAN, 900)
    draw_text(image, (x + 150 * scale, y + 140 * scale), TAGLINE, int(22 * scale), MUTED, 600)


def generate_double_money(output):
    image = icon_base((29, 46, 78), (14, 20, 38), GOLD)
    draw_mascot(image, (92, 326), 0.34)
    draw_coin(image, (256, 225), 148)
    draw_star(image, (92, 110), 28, 12, CYAN)
    draw_star(image, (420, 130), 22, 9, WHITE)
    draw_text(image, (256, 420), "2x MONEY", 54, WHITE, 900, "mm", 2)
    draw_text(image, (256, 470), "DOUBLE ATTRACTION INCOME", 20, GOLD, 700, "mm")
    image.save(output / "game-passes/double-money.png", optimize=True)


def generate_vip(output):
    image = icon_base((55, 38, 82), (20, 18, 38), GOLD)
    draw = ImageDraw.Draw(image, "RGBA")
    crown = [(116, 190), (140, 82), (205, 145), (256, 60), (307, 145), (372, 82), (396, 190)]
    draw.polygon(crown, fill=(*GOLD, 255))
    draw.rounded_rectangle((91, 182, 421, 350), radius=42, fill=(*GOLD, 255), outline=(255, 244, 180, 255), width=5)
    draw_text(image, (256, 264), "VIP", 112, NAVY, 900, "mm")
    draw_text(image, (256, 415), "VIP TAG", 58, WHITE, 900, "mm", 2)
    draw_text(image, (256, 470), "GOLD TAG + SPARKLES", 21, GOLD, 700, "mm")
    draw_star(image, (82, 360), 25, 10, CYAN)
    draw_star(image, (430, 345), 20, 8, WHITE)
    image.save(output / "game-passes/vip-tag.png", optimize=True)


def generate_exclusive(output):
    image = icon_base((48, 27, 82), (18, 16, 38), PURPLE)
    draw_cube(image, (175, 260), 92, CYAN)
    draw_crystal(image, (340, 235), 0.72, PURPLE)
    draw_star(image, (395, 100), 30, 12, GOLD)
    draw_star(image, (105, 115), 22, 9, PINK)
    draw_text(image, (256, 408), "EXCLUSIVE", 48, WHITE, 900, "mm", 2)
    draw_text(image, (256, 464), "ITEMS", 54, PURPLE, 900, "mm")
    image.save(output / "game-passes/exclusive-items.png", optimize=True)


def generate_experience_icon(output):
    image = icon_base((35, 24, 70), (13, 18, 38), PURPLE)
    draw_tent(image, (256, 275), 0.72)
    draw_mascot(image, (256, 300), 0.62)
    draw_text(image, (256, 410), "BUILD A", 24, GOLD, 800, "mm", 2)
    draw_text(image, (256, 460), "CARNIVAL", 48, CYAN, 900, "mm", 2)
    image.save(output / "promotion/experience-icon.png", optimize=True)


def generate_main_thumbnail(output):
    image = thumbnail_base((35, 24, 70), (13, 18, 38))
    draw_logo(image, 110, 130)
    draw_text(image, (116, 420), "WELCOME TO " + WORLD_NAME, 34, GOLD, 700)
    x = 116
    for label, color in (("BUILD", CYAN), ("EARN", GOLD), ("TOGETHER", GREEN)):
        x += draw_pill(image, (x, 490), label, color, 25) + 18
    draw_text(image, (116, 620), "Persistent attraction plots", 32, WHITE, 700)
    draw_text(image, (116, 675), "Quests, titles, undo and quick travel", 32, WHITE, 600)
    draw_text(image, (116, 730), "Meet Pip and build with friends", 32, WHITE, 600)
    draw_tent(image, (1400, 500), 1.05)
    draw_platform(image, (1390, 800), 1.25)
    draw_mascot(image, (1390, 690), 0.85)
    draw_cube(image, (1190, 650), 72, CYAN)
    draw_cube(image, (1600, 640), 82, PURPLE)
    draw_crystal(image, (1260, 420), 0.62, PINK)
    draw_avatar(image, (1660, 700), 0.72, GREEN, vip=True)
    draw_avatar(image, (1110, 720), 0.65, ORANGE)
    draw_coin(image, (1650, 250), 72)
    draw_star(image, (1110, 260), 38, 16, GOLD)
    draw_star(image, (1760, 420), 28, 12, CYAN)
    draw_text(image, (110, 850), GAME_NAME + "  |  " + TAGLINE, 24, MUTED, 600)
    image.save(output / "promotion/thumbnail-main.png", optimize=True)


def generate_progression_thumbnail(output):
    image = thumbnail_base((27, 25, 55), (12, 16, 32))
    draw_logo(image, 100, 70, compact=True)
    draw = ImageDraw.Draw(image, "RGBA")
    draw.rounded_rectangle((100, 250, 900, 960), radius=36, fill=(*PANEL, 242), outline=(*CYAN, 90), width=3)
    draw_text(image, (150, 300), "PARK PROGRESS", 38, WHITE, 800)
    draw_text(image, (150, 360), "Title: Architect", 30, CYAN, 700)
    quests = [("First Steps", 5, 5, GREEN), ("Getting Creative", 18, 25, GOLD), ("Better Together", 320, 500, PURPLE)]
    for index, (name, progress, goal, color) in enumerate(quests):
        y = 440 + index * 150
        draw.rounded_rectangle((140, y, 860, y + 120), radius=22, fill=(40, 50, 78, 255))
        draw_text(image, (170, y + 22), name, 27, WHITE, 700)
        draw_text(image, (820, y + 22), f"{progress}/{goal}", 24, color, 700, "ra")
        draw.rounded_rectangle((170, y + 72, 830, y + 90), radius=9, fill=(20, 26, 45, 255))
        draw.rounded_rectangle((170, y + 72, 170 + 660 * progress / goal, y + 90), radius=9, fill=(*color, 255))
    draw_text(image, (1020, 290), "EVERY QUEST.", 76, WHITE, 900)
    draw_text(image, (1020, 390), "MORE CASH.", 62, GOLD, 900)
    draw_text(image, (1020, 500), "Automatic quest rewards", 36, WHITE, 600)
    for index, (title, color) in enumerate((("NEWCOMER", MUTED), ("BUILDER", CYAN), ("ARCHITECT", PURPLE), ("LEGEND", GOLD))):
        draw_pill(image, (1020, 580 + index * 86), title, color, 25, NAVY if color != MUTED else NAVY)
    draw_mascot(image, (1640, 820), 0.75)
    image.save(output / "promotion/thumbnail-progression.png", optimize=True)


def generate_friends_thumbnail(output):
    image = thumbnail_base((18, 42, 55), (12, 18, 34))
    draw_logo(image, 110, 45, compact=True)
    draw_text(image, (110, 230), "BETTER", 100, WHITE, 900)
    draw_text(image, (110, 345), "TOGETHER", 100, CYAN, 900)
    draw_text(image, (116, 475), "Build nearby with Roblox friends", 34, MUTED, 500)
    draw_pill(image, (116, 560), "+10% INCOME PER FRIEND", GREEN, 28)
    draw_pill(image, (116, 640), "+30% MAX PARTY BONUS", GOLD, 28)
    draw_text(image, (116, 750), "Complete the Better Together quest", 34, WHITE, 600)
    draw_text(image, (116, 800), "and earn the Team badge", 34, WHITE, 600)
    draw_tent(image, (1360, 450), 0.65)
    draw = ImageDraw.Draw(image, "RGBA")
    draw.line((1210, 430, 1510, 430, 1360, 710, 1210, 430), fill=(*CYAN, 130), width=6)
    draw_platform(image, (1360, 830), 0.95)
    draw_avatar(image, (1210, 430), 0.75, CYAN)
    draw_avatar(image, (1510, 430), 0.75, PURPLE, vip=True)
    draw_mascot(image, (1360, 680), 0.62)
    draw.ellipse((1460, 650, 1740, 930), fill=(*GOLD, 245), outline=(255, 244, 180, 255), width=5)
    draw_text(image, (1600, 770), "+30%", 68, NAVY, 900, "mm")
    draw_text(image, (1600, 850), "PARTY", 30, NAVY, 800, "mm")
    draw_star(image, (1130, 210), 34, 14, GOLD)
    draw_star(image, (1710, 260), 28, 12, CYAN)
    draw_text(image, (110, 880), TAGLINE, 30, WHITE, 600)
    image.save(output / "promotion/thumbnail-friends.png", optimize=True)


def generate_shop_thumbnail(output):
    image = thumbnail_base((35, 24, 58), (13, 15, 30))
    draw_text(image, (100, 90), "POWER UP YOUR MIDWAY", 76, WHITE, 900)
    draw_text(image, (104, 190), "FIXED-PRICE ROBUX GAME PASSES", 30, GOLD, 700)
    draw_text(image, (104, 240), "PIP'S SUPPLY SHOP", 24, MUTED, 600)
    draw_mascot(image, (1740, 150), 0.55)
    cards = [
        ("double-money.png", "2x MONEY", "Double passive income", GOLD),
        ("vip-tag.png", "VIP TAG", "Gold tag and sparkles", CYAN),
        ("exclusive-items.png", "EXCLUSIVE", "Rare building pieces", PURPLE),
    ]
    for index, (filename, title, subtitle, color) in enumerate(cards):
        x = 100 + index * 600
        draw = ImageDraw.Draw(image, "RGBA")
        draw.rounded_rectangle((x, 300, x + 520, 960), radius=38, fill=(*PANEL, 242), outline=(*color, 130), width=4)
        icon = Image.open(output / "game-passes" / filename).convert("RGBA").resize((380, 380), Image.Resampling.LANCZOS)
        image.alpha_composite(icon, (x + 70, 340))
        draw_text(image, (x + 260, 770), title, 40, color, 900, "mm")
        draw_text(image, (x + 260, 835), subtitle, 25, MUTED, 500, "mm")
        draw_pill(image, (x + 145, 880), "VIEW IN SHOP", color, 22)
    image.save(output / "promotion/thumbnail-shop.png", optimize=True)


def generate_main_banner(output):
    image = thumbnail_base((35, 24, 70), (13, 18, 38))
    draw_logo(image, 130, 170)
    draw_text(image, (136, 450), "BUILD ATTRACTIONS. EARN TICKETS.", 38, WHITE, 800)
    x = 136
    for label, color in (("12 PLOTS", CYAN), ("QUESTS", GOLD), ("FRIEND BONUSES", GREEN)):
        x += draw_pill(image, (x, 530), label, color, 25) + 18
    draw_text(image, (136, 650), "Persistent plots. Automatic quests. Room for friends.", 34, WHITE, 600)
    draw_tent(image, (1420, 480), 1.25)
    draw_platform(image, (1400, 850), 1.3)
    draw_mascot(image, (1400, 710), 0.95)
    draw_avatar(image, (1690, 730), 0.75, GREEN, vip=True)
    draw_avatar(image, (1130, 740), 0.7, ORANGE)
    draw_star(image, (1120, 250), 38, 16, GOLD)
    draw_star(image, (1760, 300), 28, 12, CYAN)
    image.save(output / "banners/banner-main.png", optimize=True)


def generate_attractions_banner(output):
    image = thumbnail_base((24, 45, 75), (13, 18, 38))
    draw_text(image, (120, 130), "WELCOME TO THE MIDWAY", 88, WHITE, 900)
    draw_text(image, (124, 250), "Build pieces to grow your attraction income.", 34, MUTED, 500)
    cards = [
        (120, "PIP'S BIG TOP", CYAN),
        (700, "NEON CRYSTALS", PURPLE),
        (1280, "RAINBOW BLOCKS", PINK),
    ]
    for x, label, color in cards:
        draw = ImageDraw.Draw(image, "RGBA")
        draw.rounded_rectangle(
            (x, 370, x + 500, 800),
            radius=34,
            fill=(*PANEL, 242),
            outline=(*color, 130),
            width=4,
        )
        draw_text(image, (x + 250, 735), label, 30, color, 800, "mm")
    draw_tent(image, (370, 545), 0.55)
    draw_crystal(image, (950, 545), 0.72, PURPLE)
    draw_cube(image, (1530, 555), 95, PINK)
    draw_star(image, (1660, 455), 34, 14, GOLD)
    draw_mascot(image, (1740, 880), 0.55)
    image.save(output / "banners/banner-attractions.png", optimize=True)


def generate_friends_banner(output):
    image = thumbnail_base((18, 42, 55), (12, 18, 34))
    draw_text(image, (120, 140), "BRING YOUR CREW", 92, WHITE, 900)
    draw_text(image, (124, 270), "Nearby friends make every attraction earn more.", 34, MUTED, 500)
    draw_pill(image, (124, 360), "+10% INCOME PER FRIEND", GREEN, 28)
    draw_pill(image, (124, 440), "+30% MAX PARTY BONUS", GOLD, 28)
    draw_text(image, (124, 580), "Better Together quest", 34, WHITE, 700)
    draw_text(image, (124, 640), "Complete it and earn a Team badge", 30, MUTED, 500)
    draw_tent(image, (1390, 480), 0.95)
    draw_platform(image, (1390, 850), 1.15)
    draw_avatar(image, (1200, 650), 0.85, CYAN)
    draw_avatar(image, (1580, 650), 0.85, PURPLE, vip=True)
    draw_mascot(image, (1390, 710), 0.75)
    draw = ImageDraw.Draw(image, "RGBA")
    draw.ellipse((1630, 360, 1870, 600), fill=(*GOLD, 245), outline=(255, 244, 180, 255), width=5)
    draw_text(image, (1750, 465), "+30%", 58, NAVY, 900, "mm")
    draw_text(image, (1750, 535), "PARTY", 26, NAVY, 800, "mm")
    image.save(output / "banners/banner-friends.png", optimize=True)


def generate_all(output):
    (output / "game-passes").mkdir(parents=True, exist_ok=True)
    (output / "promotion").mkdir(parents=True, exist_ok=True)
    (output / "banners").mkdir(parents=True, exist_ok=True)
    generate_double_money(output)
    generate_vip(output)
    generate_exclusive(output)
    generate_experience_icon(output)
    generate_main_thumbnail(output)
    generate_progression_thumbnail(output)
    generate_friends_thumbnail(output)
    generate_shop_thumbnail(output)
    generate_main_banner(output)
    generate_attractions_banner(output)
    generate_friends_banner(output)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, default=ROOT / "assets")
    args = parser.parse_args()
    generate_all(args.output)
    print(f"Generated 11 assets in {args.output}")


if __name__ == "__main__":
    main()
