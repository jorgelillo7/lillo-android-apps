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
                 outlined, rgba, sheet, speckle)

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


OCHRE = ramp5((238, 206, 142), (150, 108, 66))
GLASS = ((44, 52, 74), (70, 86, 112), (120, 146, 170))
CLAY_ROOF = ((214, 112, 84), (176, 78, 62), (128, 54, 52))


def town_hall():
    """The town hall: a block of sand-ochre plaster three floors high under wide eaves, dark glass in rows of three,
    three glazed bays on the ground floor with the door in one, flags on the first floor, and at its right end a
    square clock tower that rises over the roof under a small red cap, 128 x 156."""
    art, d = sheet(128, 156)

    def wall(box, light):
        d.rectangle(box, fill=rgba(toned([rgba(c) for c in OCHRE], light, 0, 0)[:3]))
        speckle(art, box, [OCHRE[2], OCHRE[3]], 0.05, "ochre %d" % box[0])
    # the block
    wall((4, 52, 98, 148), 0.66)
    d.rectangle((2, 46, 100, 51), fill=rgba(OCHRE[4]))
    d.line((2, 51, 100, 51), fill=rgba(OCHRE[1]))
    d.rectangle((0, 42, 102, 45), fill=rgba(CLAY_ROOF[0]))
    d.line((0, 45, 102, 45), fill=rgba(CLAY_ROOF[2]))
    for x in (34, 66):
        d.line((x, 54, x, 110), fill=rgba(OCHRE[1]))
        d.line((x + 1, 54, x + 1, 110), fill=rgba(OCHRE[4]))
    for row, y in enumerate((58, 86)):
        for x in (10, 42, 74):
            d.rectangle((x - 1, y - 1, x + 19, y + 19), fill=rgba(OCHRE[1]))
            d.rectangle((x, y, x + 18, y + 18), fill=rgba(GLASS[0]))
            d.rectangle((x, y, x + 8, y + 8), fill=rgba(GLASS[1]))
            d.line((x + 9, y, x + 9, y + 18), fill=rgba(OCHRE[0]))
            d.line((x, y + 9, x + 18, y + 9), fill=rgba(OCHRE[0]))
            d.line((x + 2, y + 2, x + 5, y + 2), fill=rgba(GLASS[2]))
    for i, (x, tones) in enumerate(((16, ((200, 52, 52), (200, 52, 52))), (36, ((200, 52, 52), (240, 196, 60))), (56, ((52, 84, 168), (52, 84, 168))), (76, ((236, 236, 240), (92, 150, 210))))):
        d.line((x, 68, x, 84), fill=rgba(INK[:3]))
        d.polygon([(x + 1, 69), (x + 8, 71), (x + 7, 80), (x + 1, 78)], fill=rgba(tones[0]))
        d.rectangle((x + 1, 72, x + 7, 75), fill=rgba(tones[1]))
    band(d, 2, 100, 112, OCHRE, 3)
    # the ground floor: three glazed bays, the door in the third
    for i, x in enumerate((8, 38, 68)):
        d.rectangle((x - 1, 121, x + 23, 148), fill=rgba(OCHRE[1]))
        d.polygon([(x, 126), (x + 4, 122), (x + 18, 122), (x + 22, 126), (x + 22, 148), (x, 148)], fill=rgba(GLASS[0]))
        d.polygon([(x, 126), (x + 4, 122), (x + 10, 122), (x + 10, 136), (x, 136)], fill=rgba(GLASS[1]))
        if i == 2:
            d.line((x + 11, 124, x + 11, 148), fill=rgba(OCHRE[0]))
            d.rectangle((x + 8, 136, x + 9, 138), fill=rgba(OCHRE[4]))
            d.rectangle((x + 13, 136, x + 14, 138), fill=rgba(OCHRE[4]))
        else:
            d.line((x, 140, x + 22, 140), fill=rgba(OCHRE[0]))
    # the clock tower
    wall((100, 22, 124, 148), 0.78)
    d.rectangle((120, 22, 124, 148), fill=rgba(OCHRE[1]))
    d.line((100, 22, 100, 148), fill=rgba(OCHRE[4]))
    band(d, 98, 126, 60, OCHRE, 3)
    d.ellipse((105, 34, 119, 48), fill=rgba((248, 246, 236)), outline=rgba(OCHRE[0]))
    d.line((112, 41, 112, 37), fill=rgba(INK[:3]))
    d.line((112, 41, 115, 42), fill=rgba(INK[:3]))
    d.rectangle((108, 24, 116, 30), fill=rgba(GLASS[0]))
    d.rectangle((96, 18, 128, 21), fill=rgba(OCHRE[4]))
    d.line((96, 21, 127, 21), fill=rgba(OCHRE[1]))
    d.polygon([(112, 6), (127, 18), (97, 18)], fill=rgba(CLAY_ROOF[1]))
    d.polygon([(112, 6), (112, 18), (97, 18)], fill=rgba(CLAY_ROOF[0]))
    d.line((112, 0, 112, 6), fill=rgba(INK[:3]))
    for y in (76, 100, 124):
        d.rectangle((108, y, 116, y + 10), fill=rgba(GLASS[0]))
        d.rectangle((108, y, 111, y + 4), fill=rgba(GLASS[1]))
    d.rectangle((2, 146, 126, 149), fill=rgba(OCHRE[1]))
    return under(outlined(art), lambda sh: sh.rectangle((2, 147, 127, 155), fill=SHADOW))


RUST = ramp5((214, 120, 76), (88, 40, 36))
PALE = ramp5((244, 238, 222), (150, 140, 128))


def leaning_beams():
    """The square's fountain: slabs of rusted steel leaning against each other over a low pale basin, 64 x 78."""
    art, d = sheet(64, 78)
    d.polygon([(2, 62), (61, 62), (57, 72), (6, 72)], fill=rgba(PALE[2]))
    d.rectangle((2, 58, 61, 63), fill=rgba(PALE[4]), outline=rgba(PALE[1]))
    d.rectangle((6, 59, 57, 61), fill=(104, 160, 190, 255))
    d.line((8, 60, 20, 60), fill=(190, 226, 240, 255)); d.line((36, 60, 50, 60), fill=(190, 226, 240, 255))
    px = art.load()
    for slab, (top, foot, wide) in enumerate((((12, 6), (34, 60), 11), ((50, 2), (26, 60), 12), ((30, 14), (46, 60), 9))):
        for y in range(top[1], foot[1] + 1):
            t = (y - top[1]) / (foot[1] - top[1])
            x0 = round(top[0] + (foot[0] - top[0]) * t)
            for x in range(x0, x0 + wide):
                n = (x - x0) / wide
                px[x, y] = toned([rgba(c) for c in RUST], 0.82 - 0.5 * n - 0.14 * slab - 0.1 * ((x * 7 + y * 3) % 11 == 0), x, y)
    return under(outlined(art), lambda s: s.ellipse((2, 66, 62, 77), fill=SHADOW))


def column_lamp():
    """A lamp of the square: a pale column with a round globe under a flat cap, 20 x 70."""
    art, d = sheet(20, 70)
    px = art.load()
    for y in range(20, 64):
        for x in range(6, 14):
            n = (x - 9.5) / 4
            px[x, y] = toned([rgba(c) for c in PALE], 0.84 - 0.5 * max(0.0, n + 0.3), x, y)
    d.rectangle((4, 62, 15, 65), fill=rgba(PALE[2]), outline=rgba(PALE[0]))
    d.rectangle((5, 18, 14, 20), fill=rgba(PALE[1]))
    d.ellipse((4, 6, 15, 18), fill=(250, 236, 180, 255), outline=rgba(PALE[1]))
    d.ellipse((6, 8, 10, 12), fill=(255, 250, 226, 255))
    d.rectangle((3, 4, 16, 6), fill=rgba(PALE[1])); d.line((3, 4, 16, 4), fill=rgba(PALE[3]))
    return under(outlined(art), lambda s: s.ellipse((2, 62, 18, 69), fill=SHADOW))


PICTURES = {"iglesia_velilla_7": (BUILDINGS, church), "ayto_velilla_4": (BUILDINGS, town_hall), "penasco_blanco": (OBJECTS, white_rock),
            "fuente_vigas": (OBJECTS, leaning_beams), "farola_columna": (OBJECTS, column_lamp)}


def main(names):
    for name, (folder, draw) in PICTURES.items():
        if names and name not in names:
            continue
        picture = draw()
        picture.save(folder / f"{name}.png", optimize=True)
        print("made", name, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
