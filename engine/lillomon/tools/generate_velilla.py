"""The church with the red porch and the white rock of the lagoon of Velilla, drawn by code on the pixel of the world
(assets/buildings/, assets/objects/). Needs Pillow:

    python engine/lillomon/tools/generate_velilla.py [name ...]        (no names: all)
"""
import math
import random
import sys
from pathlib import Path

from PIL import ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_alcala import opening, plaster  # noqa: E402
from generate_torrejon import band, mix, ramp5, tiles, toned, under  # noqa: E402
from kit import (BUILDINGS, INK, IRON, OBJECTS, SHADOW, STONE, WOOD, YELLOW, B, D, L, block, bricks, grounded,  # noqa: E402
                 outlined, rgba, sheet)

CREAM = ((246, 232, 206), (228, 208, 176), (184, 158, 128))
RIM = ramp5((250, 240, 220), (150, 124, 104))
POST = ((224, 118, 90), (190, 82, 62), (134, 52, 50))
CHALK_ROCK = ramp5((255, 252, 240), (120, 112, 122))


def church():
    """The church: a low wide front of cream plaster under a line of clay tiles, a short block above it with its cross,
    a round window, and across the door a tiled porch on four red posts, 224 x 200. The door is on the fourth tile."""
    art, d = sheet(224, 200)
    foot, cx = 192, 112
    # the block over the roof
    plaster(art, (62, 34, 162, 72), CREAM, "block")
    d = ImageDraw.Draw(art)
    tiles(art, [(60, 22), (164, 22), (168, 34), (56, 34)])
    for x in (92, 124):
        opening(d, x, 42, x + 8, 60, RIM, (70, 84, 112, 255), 2)
        for k in (47, 52, 57):
            d.line((x + 1, k, x + 7, k), fill=rgba(RIM[2]))
    d.line((cx, 2, cx, 22), fill=INK, width=2)
    d.line((cx - 5, 8, cx + 6, 8), fill=INK, width=2)
    # the front
    plaster(art, (6, 80, 217, foot), CREAM, "front")
    tiles(art, [(10, 64), (213, 64), (220, 78), (3, 78)])
    d = ImageDraw.Draw(art)
    d.rectangle((3, 78, 220, 80), fill=B(POST))
    d.line((3, 80, 220, 80), fill=D(POST))
    d.line((6, 81, 217, 81), fill=D(CREAM))
    d.line((6, 82, 217, 82), fill=rgba(mix(CREAM[1], CREAM[2], 0.5)))
    d.rectangle((6, foot - 9, 217, foot), fill=B(STONE))
    d.line((6, foot - 9, 217, foot - 9), fill=L(STONE))
    for x in range(20, 217, 22):
        d.line((x, foot - 8, x, foot), fill=D(STONE))
    px = art.load()
    for y in range(83, foot - 9):
        for x in range(206, 218):
            px[x, y] = rgba(mix(px[x, y], (110, 84, 104), 0.22))
    # the round window, its coloured glass between spokes
    d.ellipse((cx - 17, 86, cx + 17, 120), fill=rgba(RIM[4]))
    d.arc((cx - 17, 86, cx + 17, 120), 300, 120, fill=rgba(RIM[1]), width=2)
    for k in range(12):
        tone = ((92, 132, 176), (196, 92, 76), (232, 186, 88), (96, 156, 132))[k % 4]
        d.pieslice((cx - 13, 90, cx + 13, 116), k * 30, k * 30 + 30, fill=rgba(tone))
    for k in range(6):
        a = math.radians(k * 30)
        d.line((round(cx - 13 * math.cos(a)), round(103 - 13 * math.sin(a)), round(cx + 13 * math.cos(a)), round(103 + 13 * math.sin(a))), fill=rgba(RIM[3]))
    d.ellipse((cx - 5, 98, cx + 5, 108), fill=rgba(RIM[4]))
    d.ellipse((cx - 3, 100, cx + 3, 106), fill=B(YELLOW))
    # under the porch: shade on the wall, a wide door, a lantern and a notice each side
    for y in range(134, 152):
        for x in range(48, 178):
            px[x, y] = rgba(mix(px[x, y], (96, 74, 96), 0.42 * (1 - (y - 134) / 18)))
    d.rectangle((90, 144, 134, foot), fill=rgba(RIM[3]))
    d.rectangle((93, 147, 131, foot), fill=D(WOOD))
    for x in range(94, 128, 6):
        for y in range(149, foot - 3, 11):
            d.rectangle((x, y, x + 4, y + 8), fill=B(WOOD))
            d.line((x, y, x + 4, y), fill=L(WOOD))
    d.line((cx, 147, cx, foot), fill=INK)
    d.point([(cx - 3, 172), (cx + 3, 172)], fill=L(YELLOW))
    for x in (74, 146):
        d.rectangle((x, 154, x + 11, 170), fill=INK)
        d.rectangle((x + 1, 155, x + 10, 169), fill=(76, 108, 156, 255) if x == 74 else (214, 176, 92, 255))
        d.rectangle((x + 3, 158, x + 8, 163), fill=(246, 240, 224, 255))
    for x in (64, 160):
        d.line((x, 146, x, 150), fill=INK)
        d.rectangle((x - 3, 150, x + 3, 159), fill=INK)
        d.rectangle((x - 2, 151, x + 2, 157), fill=(255, 232, 160, 255))
    # the porch roof and its posts
    tiles(art, [(48, 120), (176, 120), (184, 133), (40, 133)])
    d = ImageDraw.Draw(art)
    d.rectangle((40, 133, 184, 136), fill=B(POST))
    d.line((40, 133, 184, 133), fill=L(POST))
    d.line((40, 136, 184, 136), fill=D(POST))
    for x in (46, 82, 136, 172):
        d.rectangle((x, 137, x + 7, foot + 2), fill=B(POST))
        d.line((x, 137, x, foot + 2), fill=L(POST))
        d.rectangle((x + 6, 137, x + 7, foot + 2), fill=D(POST))
        block(d, (x - 1, foot - 3, x + 8, foot + 3), STONE)
    d.rectangle((86, foot + 1, 138, foot + 4), fill=L(STONE))
    d.line((86, foot + 4, 138, foot + 4), fill=D(STONE))
    return under(outlined(art), lambda s: s.rectangle((10, foot, 223, 199), fill=SHADOW))


def white_rock():
    """The white boulder on the shore of the lagoon, with two small ones by it, 60 x 48."""
    art, _ = sheet(60, 48)
    px = art.load()
    rng = random.Random("rock")
    for cx, foot, wide, high, lean in ((14, 43, 11, 11, 0), (33, 42, 22, 35, -5), (50, 44, 8, 9, 0)):
        for y in range(foot - high, foot + 1):
            up = (foot - y) / high
            half = wide * (1 - up ** 2.4) ** 0.5 * (1 if up < 0.7 else 0.94)
            mid = cx + lean * up
            for x in range(round(mid - half), round(mid + half) + 1):
                n = (x - mid) / max(1.0, half)
                facet = 0.94 if n < -0.15 - up * 0.3 else 0.72 if n < 0.45 else 0.42
                crack = 0.24 if abs(n - 0.45 + 0.1 * math.sin(y / 2)) < 0.06 or abs(n + 0.15 + up * 0.3) < 0.03 else 0
                light = facet - crack - 0.22 * (up < 0.14) + 0.06 * (up > 0.85) + rng.uniform(-0.05, 0.05)
                if 0 <= x < 60 and 0 <= y < 48:
                    px[x, y] = toned(CHALK_ROCK, light, x, y)
    return grounded(outlined(art), (3, 36, 57, 47))


PICTURES = {"iglesia_velilla_7": (BUILDINGS, church), "penasco_blanco": (OBJECTS, white_rock)}


def main(names):
    for name, (folder, draw) in PICTURES.items():
        if names and name not in names:
            continue
        picture = draw()
        picture.save(folder / f"{name}.png", optimize=True)
        print("made", name, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
