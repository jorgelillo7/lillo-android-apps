"""Pieces of the country maps, drawn by code: vegetables in rows, two more houses for the riverside estate, the brick
church of Los Hueros and the round of the little aeroplane.

  .venv/bin/python engine/lillomon/tools/generate_countryside.py [name ...]   (no names: all; from anywhere)

The noise is seeded, so a run makes the same files.
"""
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import (B, BUILDINGS, D, INK, IRON, L, OBJECTS, STONE, arch_opening, block, bricks, mix, outlined, rgba, sheet, speckle)  # noqa: E402

FACE = ((226, 168, 118), (198, 132, 88), (150, 92, 66))
CLAY = ((228, 140, 104), (196, 100, 74), (142, 66, 56))
PLASTER = ((252, 242, 218), (238, 222, 190), (204, 182, 148))
LEAF = ((150, 202, 104), (92, 154, 80), (50, 100, 62))
PALE = ((196, 226, 142), (136, 190, 104), (78, 134, 78))
BRONZE = ((240, 206, 120), (196, 148, 70), (134, 94, 52))
WOOD = ((176, 124, 86), (136, 90, 62), (88, 56, 46))
TAR = ((132, 134, 156), (112, 114, 138), (92, 94, 118))
LAWN = ((150, 208, 130), (120, 184, 108), (86, 150, 88))


def lettuces():
    """A tile of the vegetable patch, to stand on ploughed ground: two rows of lettuces."""
    art, d = sheet(32, 32)
    for y in (9, 25):
        for x, m in ((8, LEAF), (24, PALE)):
            d.ellipse((x - 6, y - 4, x + 6, y + 5), fill=D(m))
            d.ellipse((x - 5, y - 5, x + 5, y + 3), fill=B(m))
            for px, py in ((-3, -3), (0, -4), (3, -2), (-1, 0), (2, 1)):
                d.point((x + px, y + py), fill=L(m)); d.point((x + px + 1, y + py), fill=L(m))
            d.line((x, y - 2, x, y + 2), fill=D(m))
    return outlined(art, mix(D(LEAF), INK, 0.5))


def tomatoes():
    """A tile of the vegetable patch, to stand on ploughed ground: tomato plants on their canes."""
    art, d = sheet(32, 40)
    for x, seed in ((8, 1), (24, 2)):
        r = random.Random(seed)
        d.line((x - 5, 38, x, 3), fill=B(WOOD)); d.line((x + 5, 38, x, 3), fill=D(WOOD))
        for y in range(9, 36, 5):
            wide = 3 + (y - 9) // 9
            d.ellipse((x - wide, y - 3, x + wide, y + 4), fill=D(LEAF))
            d.ellipse((x - wide, y - 4, x + wide - 1, y + 2), fill=B(LEAF))
            d.point((x - 1, y - 2), fill=L(LEAF)); d.point((x + 1, y - 1), fill=L(LEAF))
        for y in (13, 20, 27, 33):
            px = x + r.choice((-4, -2, 1, 3))
            d.rectangle((px, y, px + 2, y + 2), fill=(214, 66, 52, 255)); d.point((px, y), fill=(250, 150, 120, 255))
    return outlined(art, mix(D(LEAF), INK, 0.5))


def repainted(wall, roof, blinds):
    """The house of the estate in other colours: its cream walls, its clay roof and its green shutters and garage changed."""
    art = Image.open(BUILDINGS / "chalet_4.png").convert("RGBA")
    px = art.load()
    for y in range(art.height):
        for x in range(art.width):
            r, g, b, a = px[x, y]
            if a < 200:
                continue
            light = (r + g + b) / 3
            if r > 190 and r - b > 14 and r - g < 40 and y > 48:
                px[x, y] = tuple(min(255, int(c * light / 236)) for c in wall) + (a,)
            elif r - b > 40 and r - g > 34 and y < 70 and not (84 <= x <= 104 and y < 12):
                px[x, y] = tuple(min(255, int(c * light / 128)) for c in roof) + (a,)
            elif g >= r and abs(g - b) < 40 and g - r < 46 and r < 172 and 60 < y < 120 and (x < 40 and y < 84 or x > 86) and g > b:
                px[x, y] = tuple(min(255, int(c * light / 112)) for c in blinds) + (a,)
    return art


def bell(d, x, y):
    d.line((x, y - 6, x, y - 3), fill=INK)
    d.polygon([(x - 2, y - 3), (x + 2, y - 3), (x + 5, y + 5), (x - 5, y + 5)], fill=B(BRONZE))
    d.line((x - 2, y - 2, x - 4, y + 4), fill=L(BRONZE)); d.line((x - 5, y + 5, x + 5, y + 5), fill=D(BRONZE))
    d.rectangle((x - 1, y + 6, x + 1, y + 7), fill=INK)


def church():
    """The church of Los Hueros: a low nave of brick and render under one roof, and the wall of its two bells at one
    end. 160 x 164, its door on the third tile."""
    art, d = sheet(160, 164)
    foot = 155
    # the nave: render between brick piers
    block(d, (34, 98, 154, foot), PLASTER)
    speckle(art, (35, 99, 153, foot), [L(PLASTER), D(PLASTER)], 0.04, "render hueros")
    for x in (34, 58, 96, 124, 146):
        bricks(art, (x, 98, x + 8, foot), FACE, f"pier{x}")
    bricks(art, (34, 98, 154, 103), FACE, "eaves")
    d = ImageDraw.Draw(art)
    block(d, (32, foot - 8, 156, foot), STONE)
    # its roof
    top, low = 66, 98
    for y in range(top, low + 1):
        lean = (low - y) // 4
        for x in range(30 + lean, 159 - lean):
            k = (x + (0 if (y - top) // 6 % 2 else 3)) % 6
            tone = L(CLAY) if k == 1 else D(CLAY) if k == 5 or (y - top) % 6 == 5 else B(CLAY)
            d.point((x, y), fill=tone)
    d.line((38, top, 151, top), fill=L(CLAY), width=2)
    d.rectangle((29, low, 158, low + 2), fill=D(CLAY))
    # windows, high and narrow
    for x in (110, 135):
        arch_opening(d, x, 108, x + 8, 128, (64, 78, 104, 255), FACE)
    # the door in its brick arch
    arch_opening(d, 68, 112, 92, foot - 1, B(WOOD), FACE)
    for x in (74, 80, 86):
        d.line((x, 118, x, foot - 1), fill=D(WOOD))
    d.line((80, 114, 80, foot - 1), fill=INK)
    d.rectangle((77, 137, 78, 139), fill=L(BRONZE)); d.rectangle((82, 137, 83, 139), fill=L(BRONZE))
    d.rectangle((64, foot - 3, 96, foot), fill=L(STONE)); d.line((64, foot, 96, foot), fill=D(STONE))
    # the wall of the bells
    bricks(art, (4, 34, 40, foot), FACE, "espadana")
    bricks(art, (10, 14, 34, 34), FACE, "espadana top")
    d = ImageDraw.Draw(art)
    d.polygon([(8, 14), (22, 4), (36, 14)], fill=B(CLAY)); d.line((8, 14, 22, 4), fill=L(CLAY)); d.line((8, 14, 36, 14), fill=D(CLAY))
    for x0 in (8, 26):
        arch_opening(d, x0, 40, x0 + 10, 60, (120, 170, 196, 255), FACE)
        bell(d, x0 + 5, 50)
    arch_opening(d, 17, 18, 27, 31, (120, 170, 196, 255), FACE)
    for y in (35, 66, 98):
        d.rectangle((2, y - 1, 42, y + 1), fill=L(STONE)); d.line((2, y + 2, 42, y + 2), fill=D(STONE))
    d.ellipse((15, 74, 29, 88), fill=D(STONE)); d.ellipse((17, 76, 27, 86), fill=(64, 78, 104, 255))
    d.line((22, 76, 22, 86), fill=B(STONE)); d.line((17, 81, 27, 81), fill=B(STONE))
    block(d, (2, foot - 8, 42, foot), STONE)
    d.rectangle((0, foot + 1, 160, 164), fill=(0, 0, 0, 0))
    d.line((22, 0, 22, 4), fill=B(IRON)); d.line((20, 1, 24, 1), fill=B(IRON))
    return outlined(art)


def little_round():
    """The round of the little aeroplane, seen from above: a ring of tarmac with its broken line, a kerb and a lawn with
    flowers in the middle. 192 x 192."""
    big = Image.new("RGBA", (768, 768), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)

    def disc(r, colour):
        d.ellipse((384 - r * 4, 384 - r * 4, 384 + r * 4 - 1, 384 + r * 4 - 1), fill=colour)
    disc(95, rgba((70, 72, 94))); disc(94, rgba((206, 208, 214))); disc(91, B(TAR))
    disc(52, rgba((70, 72, 94))); disc(51, rgba((232, 232, 228))); disc(47, rgba((160, 160, 170))); disc(46, B(LAWN))
    art = big.resize((192, 192), Image.NEAREST)
    d = ImageDraw.Draw(art)
    r = random.Random("round")
    for _ in range(1500):
        x, y = r.randrange(192), r.randrange(192)
        p = art.getpixel((x, y))
        if p == B(TAR):
            d.point((x, y), fill=r.choice((L(TAR), D(TAR))))
        elif p == B(LAWN):
            d.line((x, y, x + 1, y), fill=r.choice((L(LAWN), D(LAWN))))
    for start in range(0, 360, 20):
        d.arc((24, 24, 167, 167), start, start + 9, fill=rgba((240, 240, 236)), width=2)
    for _ in range(26):
        x, y = r.randrange(56, 136), r.randrange(56, 136)
        if (x - 96) ** 2 + (y - 96) ** 2 < 40 ** 2 and not (72 < x < 122 and 74 < y < 122):
            d.rectangle((x, y, x + 1, y + 1), fill=r.choice((rgba((240, 96, 90)), rgba((250, 214, 96)), rgba((252, 250, 244)))))
    return art


PICTURES = {
    "lechugas": (OBJECTS, lettuces), "tomateras": (OBJECTS, tomatoes),
    "chalet_ocre_4": (BUILDINGS, lambda: repainted((244, 206, 142), (134, 126, 140), (168, 104, 74))),
    "chalet_blanco_4": (BUILDINGS, lambda: repainted((250, 250, 246), (168, 112, 86), (96, 124, 168))),
    "iglesia_hueros_5": (BUILDINGS, church), "glorieta_avion": (BUILDINGS, little_round),
}


if __name__ == "__main__":
    for name in sys.argv[1:] or PICTURES:
        folder, draw = PICTURES[name]
        picture = draw()
        picture.save(folder / f"{name}.png")
        print("made", name, picture.size)
