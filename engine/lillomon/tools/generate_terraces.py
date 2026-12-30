"""The terraced houses of the Corredor's estates, drawn by code: pairs under one low tiled roof with flat eaves, each
house with its garage door, its rolling blinds and a little wall with a railing before it.

  .venv/bin/python engine/lillomon/tools/generate_terraces.py [name ...]   (no names: all; from anywhere)

Every pair is 192 x 136 and has its doors on the second and the fifth tile, so any of them stands where another does.
The noise is seeded, so a run makes the same files.
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import (B, BUILDINGS, CLEAR, D, GALVANISED, INK, IRON, L, STONE, block, bricks, mix, outlined, rgba, sheet, speckle)  # noqa: E402

FOOT = 127
FACE = ((216, 138, 100), (188, 106, 74), (142, 76, 58))
TOAST = ((206, 150, 112), (176, 118, 84), (132, 84, 64))
CREAM = ((250, 240, 214), (238, 222, 186), (204, 182, 144))
WHITE = ((252, 250, 242), (240, 234, 220), (206, 198, 184))
OCHRE = ((248, 222, 160), (232, 198, 128), (194, 156, 94))
CLAY = ((232, 146, 108), (204, 108, 78), (150, 72, 60))
GLASS = ((166, 206, 226), (84, 124, 160), (54, 78, 112))
BLIND = ((246, 242, 230), (222, 214, 196), (178, 168, 152))
BROWN_BLIND = ((190, 142, 104), (158, 110, 78), (116, 78, 60))
GREEN = ((112, 156, 120), (70, 116, 88), (44, 78, 66))
WOOD_DOOR = ((168, 116, 80), (128, 82, 58), (86, 54, 44))
BLUE_DOOR = ((120, 150, 190), (76, 108, 150), (48, 70, 108))
LEAVES = ((126, 176, 96), (80, 132, 76), (48, 90, 62))


def roof(art, foot):
    """The one low roof of the pair, its courses of tile running down to flat eaves at `foot`, with a gutter."""
    d = ImageDraw.Draw(art)
    top = foot - 27
    for y in range(top, foot):
        lean = round((foot - y) * 0.22)
        for x in range(1 + lean, 191 - lean):
            k = x % 6
            tone = CLAY[0] if k in (1, 2) else CLAY[1] if k in (0, 3) else CLAY[2]
            if (y - top) % 7 == 6:
                tone = mix(tone, CLAY[2], 0.6)
            elif (x // 6 * 5 + (y - top) // 7 * 3) % 11 == 0:
                tone = mix(tone, (120, 74, 66), 0.35)
            d.point((x, y), fill=rgba(tone))
    d.rectangle((7, top - 2, 184, top), fill=L(CLAY))
    d.line((7, top + 1, 184, top + 1), fill=D(CLAY))
    # the wall between the two houses comes up through the tiles
    d.rectangle((94, top - 4, 97, foot - 1), fill=B(WHITE), outline=INK)
    d.rectangle((0, foot, 191, foot + 3), fill=INK)
    d.rectangle((1, foot + 1, 190, foot + 2), fill=B(GALVANISED))
    d.line((1, foot + 1, 190, foot + 1), fill=L(GALVANISED))


def plaster(art, box, m, seed):
    ImageDraw.Draw(art).rectangle(box, fill=B(m))
    speckle(art, box, [m[0], mix(m[1], m[2], 0.35)], 0.05, seed)


def window(d, x, y, wide, high, shut, blind=BLIND, bars=False):
    """A sliding window in a pale frame under its rolling blind, let down over `shut` pixels of it."""
    d.rectangle((x - 2, y - 2, x + wide + 1, y + high + 1), fill=INK)
    d.rectangle((x - 1, y - 1, x + wide, y + high), fill=L(WHITE))
    d.rectangle((x, y, x + wide - 1, y + high - 1), fill=B(GLASS))
    d.polygon([(x, y + high - 1), (x, y + high - 7), (x + 7, y), (x + 12, y)], fill=L(GLASS))
    d.line((x + wide // 2, y, x + wide // 2, y + high - 1), fill=D(WHITE))
    for row in range(y, y + min(shut, high)):
        d.line((x, row, x + wide - 1, row), fill=(D if (row - y) % 3 == 2 else B if (row - y) % 3 else L)(blind))
    if shut < high:
        d.line((x, y + shut, x + wide - 1, y + shut), fill=D(GLASS))
    d.rectangle((x - 3, y + high + 1, x + wide + 2, y + high + 3), fill=INK)
    d.line((x - 2, y + high + 2, x + wide + 1, y + high + 2), fill=L(STONE))
    if bars:
        for gx in range(x + 1, x + wide, 4):
            d.line((gx, y - 1, gx, y + high), fill=D(IRON))
        d.line((x - 1, y + high // 2, x + wide, y + high // 2), fill=D(IRON))


def balcony(d, x0, x1, floor):
    """A shallow balcony: its slab at `floor` and its iron railing."""
    for x in range(x0 + 1, x1, 3):
        d.line((x, floor - 10, x, floor), fill=D(IRON))
    d.line((x0, floor - 11, x1, floor - 11), fill=INK)
    d.rectangle((x0 - 1, floor, x1 + 1, floor + 3), fill=INK)
    d.rectangle((x0, floor + 1, x1, floor + 2), fill=B(STONE))


def garage(d, x0, x1, m):
    """An up-and-over garage door of ribbed sheet, as wide as a car."""
    d.rectangle((x0 - 2, 92, x1 + 2, FOOT), fill=INK)
    d.rectangle((x0, 94, x1, FOOT), fill=B(m))
    for y in range(98, FOOT, 5):
        d.line((x0, y, x1, y), fill=D(m))
        d.line((x0, y + 1, x1, y + 1), fill=L(m))
    mid = (x0 + x1) // 2
    d.rectangle((mid - 3, 116, mid + 3, 117), fill=INK)


def door(d, cx, m):
    """The street door, with its strip of glass, under a slab of tile."""
    d.rectangle((cx - 10, 95, cx + 10, FOOT), fill=INK)
    d.rectangle((cx - 9, 96, cx + 9, FOOT), fill=L(WHITE))
    block(d, (cx - 7, 98, cx + 4, FOOT), m)
    d.rectangle((cx + 6, 98, cx + 8, FOOT), fill=B(GLASS))
    d.rectangle((cx - 4, 102, cx + 1, 107), fill=D(m))
    d.rectangle((cx - 4, 111, cx + 1, 121), fill=D(m))
    d.point((cx + 3, 113), fill=(250, 214, 90, 255))
    d.polygon([(cx - 15, 94), (cx - 12, 87), (cx + 12, 87), (cx + 15, 94)], fill=INK)
    for x in range(cx - 12, cx + 13):
        d.line((x, 88, x, 92), fill=(L if x % 4 == 1 else D if x % 4 == 3 else B)(CLAY))


def front_wall(art, d, gaps, m, seed, hedge):
    """The little wall before the houses with its railing, or a clipped hedge over it, open at `gaps`."""
    x = 0
    for a, b in gaps + [(192, 192)]:
        if a - x > 6:
            x0, x1 = x, a - 1
            if hedge:
                d.rectangle((x0 + 1, 113, x1 - 1, 125), fill=INK)
                d.rectangle((x0 + 2, 114, x1 - 2, 125), fill=B(LEAVES))
                d.line((x0 + 2, 114, x1 - 2, 114), fill=L(LEAVES))
                speckle(art, (x0 + 2, 115, x1 - 2, 125), [LEAVES[0], LEAVES[2]], 0.3, "%s %d" % (seed, x0))
            else:
                d.line((x0 + 1, 116, x1 - 1, 116), fill=INK)
                for gx in range(x0 + 2, x1, 4):
                    d.line((gx, 114, gx, 125), fill=INK)
            d.rectangle((x0, 124, x1, 135), fill=INK)
            if m in (FACE, TOAST):
                bricks(art, (x0 + 1, 127, x1 - 1, 134), m, "%s w%d" % (seed, x0), course=3, length=7)
            else:
                plaster(art, (x0 + 1, 127, x1 - 1, 134), m, "%s w%d" % (seed, x0))
            block(d, (x0 + 1, 125, x1 - 1, 126), STONE)
        x = b
    for a, b in gaps:
        d.rectangle((a, 128, b - 1, 135), fill=INK)
        d.rectangle((a, 129, b - 1, 134), fill=B(STONE))
        d.line((a, 129, b - 1, 129), fill=L(STONE))
        for gx in range(a + 7, b - 1, 8):
            d.line((gx, 130, gx, 134), fill=D(STONE))


def pair(name, up, down, inner=False, doors=(WOOD_DOOR, GREEN), gates=(GALVANISED, GALVANISED), blind=BLIND, shut=(6, 11, 4, 9), balconies=(), hedge=False, cooler=0):
    """Two houses side by side. `up` and `down` are what each floor is faced with; `inner` puts the garages together
    in the middle; `shut` is how far each upper blind is down; `balconies` says which houses have one."""
    art, d = sheet(192, 136)
    walls = Image.new("RGBA", art.size, CLEAR)
    for m, box in ((up, (4, 50, 187, 84)), (down, (4, 85, 187, FOOT))):
        if m in (FACE, TOAST):
            bricks(walls, box, m, name, course=3, length=7)
        else:
            plaster(walls, box, m, name)
    art.alpha_composite(walls)
    roof(art, 46)
    # the shade the eaves throw, and the line between the floors
    shade = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(shade).rectangle((4, 50, 187, 53), fill=(50, 34, 60, 90))
    art.alpha_composite(shade)
    d.rectangle((4, 84, 187, 85), fill=rgba(mix(up[1], up[2], 0.8)))
    d.line((95, 50, 95, FOOT), fill=rgba(mix(up[2], INK[:3], 0.4)))
    d.line((96, 50, 96, FOOT), fill=L(up))
    d.line((3, 50, 3, FOOT), fill=INK); d.line((188, 50, 188, FOOT), fill=INK)
    gaps = []
    for house, cx in enumerate((48, 144)):
        out = 1 if (house == 1) != inner else -1
        for i, wx in enumerate((cx - 32, cx + 12)):
            if house in balconies and i == (0 if out < 0 else 1):
                window(d, wx, 58, 20, 22, shut[house * 2 + i], blind)
                balcony(d, wx - 5, wx + 24, 82)
            else:
                window(d, wx, 60, 20, 15, shut[house * 2 + i], blind)
        side = cx + out * 30
        garage(d, side - 14, side + 13, gates[house])
        window(d, cx - out * 28 - 9, 97, 18, 14, 4 if house else 0, blind, True)
        door(d, cx, doors[house])
        gaps += [(min(cx - 10, side - 15), max(cx + 11, side + 15))]
    if cooler:
        d.rectangle((cooler - 8, 63, cooler + 7, 73), fill=INK)
        d.rectangle((cooler - 7, 64, cooler + 6, 72), fill=B(GALVANISED))
        d.line((cooler - 7, 64, cooler + 6, 64), fill=L(GALVANISED))
        d.ellipse((cooler - 5, 65, cooler + 1, 71), fill=D(GALVANISED))
    front_wall(art, d, sorted(gaps), down, name, hedge)
    art = outlined(art)
    # an aerial on the ridge
    d = ImageDraw.Draw(art)
    x = 30 if inner else 162
    d.line((x, 5, x, 17), fill=INK)
    for y, half in ((6, 5), (9, 3), (12, 2)):
        d.line((x - half, y, x + half, y), fill=INK)
    return art


PICTURES = {
    "adosados_6": lambda: pair("brick a", FACE, FACE, balconies=(0,), cooler=96 + 48),
    "adosados_b_6": lambda: pair("brick b", TOAST, TOAST, True, (BLUE_DOOR, WOOD_DOOR), (WHITE, GREEN), BROWN_BLIND, (15, 5, 8, 3), hedge=True),
    "adosados_c_6": lambda: pair("brick c", OCHRE, FACE, False, (GREEN, WOOD_DOOR), (WOOD_DOOR, WOOD_DOOR), BLIND, (3, 12, 15, 6), balconies=(0, 1)),
    "adosados_crema_6": lambda: pair("cream a", CREAM, CREAM, False, (WOOD_DOOR, BLUE_DOOR), (GREEN, GALVANISED), BROWN_BLIND, (4, 9, 15, 5), balconies=(1,), hedge=True),
    "adosados_crema_b_6": lambda: pair("cream b", WHITE, FACE, True, (GREEN, WOOD_DOOR), (GALVANISED, WHITE), BLIND, (9, 3, 6, 15), balconies=(0, 1), cooler=0),
}


if __name__ == "__main__":
    for wanted in sys.argv[1:] or PICTURES:
        PICTURES[wanted]().save(BUILDINGS / ("%s.png" % wanted))
