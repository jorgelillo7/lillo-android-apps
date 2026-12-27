#!/usr/bin/env python3
"""Draws the world's ground and the things on it into assets/, all by code in one palette and one grain.

  .venv/bin/python engine/lillomon/tools/generate_tiles.py

tiles/ground.png: one row of SIZE x SIZE tiles per terrain, in view/tiles.gd's TERRAINS order.
Columns 0-3 are whole tiles (variants); 4 has its four corners rounded off, 5 its top and bottom
edges, 6 its left and right edges, 7 its four inside corners. The view picks each quarter of a
tile from the column its neighbours call for.
objects/*.png: things standing on the ground, SIZE pixels a tile.

SIZE is the tile's side in pixels, a whole multiple of the 16-pixel unit the first drawings were
made on. The ground the player sees most and the things on every screen are drawn at SIZE itself
(the `fine_` functions); what is left is the unit drawing grown to SIZE (`grown`), its outline
kept one pixel wide. Pictures the menus show (food, temper icons, the fight's stand) keep the unit.
"""
import math
import random
import sys
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import CLEAR, INK, WOOD_INK  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
## The unit the first drawings were made on, and the size the world is drawn at.
S = 16
SIZE = 32
K = SIZE // S
TERRAINS = ["grass", "tall", "soil", "dirt", "water", "pavement", "road", "plaza", "platform", "track", "colour", "boards", "sand", "chapa", "muro", "tarima", "pared", "risco", "frente", "talud", "seto", "wheat"]

SHADOW = (42, 43, 53, 102)
GRASS_RIM = (104, 178, 122, 255)
# The blades along the edge of raised grass, from its shade to its light.
TUFT = [(112, 184, 124, 255), (126, 198, 134, 255), (168, 228, 160, 255)]


def solid(colour, specks=(), seed=0, n=10):
    im = Image.new("RGBA", (S, S), colour)
    r = random.Random(seed)
    for i in range(n if specks else 0):
        im.putpixel((r.randrange(S), r.randrange(S)), specks[i % len(specks)])
    return im


def slabs(light, mid, dark, seed):
    """Paving slabs, 8 px, lit from the top left."""
    im = Image.new("RGBA", (S, S), mid)
    d = ImageDraw.Draw(im)
    for y in (0, 8):
        for x in (0, 8):
            d.line((x, y, x + 6, y), fill=light)
            d.line((x, y, x, y + 6), fill=light)
            d.line((x + 7, y, x + 7, y + 7), fill=dark)
            d.line((x, y + 7, x + 7, y + 7), fill=dark)
    r = random.Random(seed)
    for _ in range(seed % 3):
        im.putpixel((r.randrange(1, 7) + 8 * r.randrange(2), r.randrange(1, 7) + 8 * r.randrange(2)), dark)
    return im


LEAF = [(84, 176, 112, 255), (146, 218, 140, 255), (54, 136, 100, 255), (36, 84, 84, 255)]
TRUNK = [(150, 104, 78, 255), (110, 74, 62, 255)]
GRASS = [(144, 210, 150, 255), (178, 230, 172, 255), (118, 192, 134, 255)]
TALL_GRASS = [(92, 174, 118, 255), (150, 216, 150, 255), (58, 134, 98, 255)]
WATER = [(112, 182, 236, 255), (176, 222, 248, 255), (84, 150, 216, 255)]
EARTH = [(180, 134, 100, 255), (222, 182, 134, 255), (140, 100, 78, 255), (98, 68, 62, 255)]


def grass(seed):
    """Short grass: one pale green with a sparse dither of lighter dots and a blade or two."""
    im = Image.new("RGBA", (S, S), GRASS[0])
    r = random.Random(700 + seed)
    for _ in range(5):
        im.putpixel((r.randrange(S), r.randrange(S)), GRASS[1])
    for _ in range(2):
        im.putpixel((r.randrange(S), r.randrange(S)), GRASS[2])
    if seed % 2:
        x, y = r.randrange(2, 12), r.randrange(3, 12)
        for dx, dy in ((0, 1), (1, 0), (2, 1)):
            im.putpixel((x + dx, y + dy), GRASS[2])
    return im


def tall(seed):
    """Tall grass: a darker green in tufts, each a pair of blades with pale tips."""
    im = Image.new("RGBA", (S, S), TALL_GRASS[0])
    d = ImageDraw.Draw(im)
    for x, y in ((1, 1), (9, 0), (5, 5), (13, 6), (1, 10), (9, 11)):
        x = (x + 3 * (seed % 2)) % 14
        d.line((x, y + 1, x, y + 3), fill=TALL_GRASS[2])
        d.line((x + 2, y + 1, x + 2, y + 3), fill=TALL_GRASS[2])
        d.point((x + 1, y + 3), fill=TALL_GRASS[2])
        d.point((x, y), fill=TALL_GRASS[1])
        d.point((x + 2, y), fill=TALL_GRASS[1])
        d.point((x + 1, y + 2), fill=TALL_GRASS[1])
    return im


def water(seed):
    """Water: short pale waves in staggered rows, a darker one under some."""
    im = Image.new("RGBA", (S, S), WATER[0])
    d = ImageDraw.Draw(im)
    for i, (x, y) in enumerate(((1, 2), (9, 5), (3, 9), (11, 13))):
        x = (x + 4 * seed) % 16
        for k in range(4):
            im.putpixel(((x + k) % 16, y - (1 if k in (1, 2) else 0)), WATER[1])
        if (i + seed) % 2:
            for k in range(3):
                im.putpixel(((x + 6 + k) % 16, (y + 2) % 16), WATER[2])
    return im


def cobbles(seed):
    """A square's paving: warm bricks laid in courses."""
    mid, lit, joint = (228, 184, 146, 255), (240, 204, 168, 255), (198, 150, 116, 255)
    im = Image.new("RGBA", (S, S), mid)
    d = ImageDraw.Draw(im)
    for row, y in enumerate((0, 4, 8, 12)):
        d.line((0, y + 3, 15, y + 3), fill=joint)
        for x in range((row % 2) * 4 - 8, 16, 8):
            d.line((x + 7, y, x + 7, y + 2), fill=joint)
            if (x // 8 + row + seed) % 3 == 0:
                d.line((x, y, x + 6, y), fill=lit)
    return im


def furrows(seed):
    """Tilled soil: furrows across, lit on their near side."""
    im = Image.new("RGBA", (S, S), EARTH[0])
    d = ImageDraw.Draw(im)
    for y in (0, 4, 8, 12):
        d.line((0, y, 15, y), fill=EARTH[1])
        d.line((0, y + 3, 15, y + 3), fill=EARTH[2])
    r = random.Random(60 + seed)
    for _ in range(3):
        im.putpixel((r.randrange(S), 1 + 4 * r.randrange(4)), EARTH[2])
    return im


def earth(seed):
    """A trodden earth path, warmer and darker than the sand."""
    return solid((226, 192, 142, 255), [(208, 172, 122, 255), (238, 210, 164, 255), (208, 172, 122, 255)], 20 + seed, 8)


def risco_face(x, y):
    """The colour of a bank's face at (x, y) of a tile, y from 8 to 15: earth in strata, cracked, lit along its top."""
    if y == 8:
        return EARTH[1]
    if y == 15:
        return EARTH[2]
    if (x % 5 == 2 and y in (10, 11, 12)) or (x % 7 == 5 and y in (12, 13)):
        return EARTH[2]
    return EARTH[2] if y == 14 else EARTH[0]


def talud(seed):
    """A bank's face a whole tile tall, to lay under a `risco` for a higher cliff."""
    im = Image.new("RGBA", (S, S), EARTH[0])
    px = im.load()
    for y in range(S):
        for x in range(S):
            if ((x + 3 * seed) % 5 == 2 and y % 8 in (2, 3, 4)) or ((x + seed) % 7 == 5 and y % 8 in (5, 6)):
                px[x, y] = EARTH[2]
            elif y % 8 == 7:
                px[x, y] = EARTH[2]
            elif y % 8 == 0 and (x + seed) % 3:
                px[x, y] = EARTH[1]
    return im


def talud_edge(kind):
    im = talud(0)
    d = ImageDraw.Draw(im)
    if kind in ("rows", "outer"):
        d.line((0, 15, 15, 15), fill=EARTH[3])
    if kind in ("columns", "outer"):
        d.line((0, 0, 0, 15), fill=EARTH[3])
        d.line((15, 0, 15, 15), fill=EARTH[3])
    return im


def seto(seed):
    """The top of a clipped hedge, seen from above."""
    im = Image.new("RGBA", (S, S), LEAF[0])
    r = random.Random(300 + seed)
    for _ in range(5):
        x, y = r.randrange(1, 15), r.randrange(1, 15)
        im.putpixel((x, y), LEAF[2])
        im.putpixel((x - 1, y - 1), LEAF[1])
    return im


def seto_edge(kind):
    """A hedge's edge pieces: lit along its top, a darker face along its foot, an outline all round."""
    im = seto(0)
    px = im.load()
    for y in range(S):
        for x in range(S):
            if kind in ("rows", "outer"):
                if y == 0 or y == 15:
                    px[x, y] = LEAF[3]
                elif y in (1, 2):
                    px[x, y] = LEAF[1]
                elif y >= 11:
                    px[x, y] = LEAF[2]
            if kind in ("columns", "outer") and x in (0, 15):
                px[x, y] = LEAF[3]
    if kind == "outer":
        for x, y in ((0, 0), (15, 0), (0, 15), (15, 15)):
            px[x, y] = CLEAR
        for x, y in ((1, 1), (14, 1), (1, 14), (14, 14)):
            px[x, y] = LEAF[3]
    return im


def risco_edge(kind):
    """A raised bank's edge pieces: grass on top with a darker lip, the earth face only downwards."""
    im = grass(0)
    px = im.load()
    for y in range(S):
        for x in range(S):
            bottom = y >= 8
            if kind in ("rows", "outer") and bottom:
                px[x, y] = risco_face(x, y)
            elif kind in ("rows", "outer") and y == 0:
                px[x, y] = GRASS_RIM
            if kind in ("columns", "outer") and x in (0, 15):
                px[x, y] = EARTH[3] if (bottom and kind == "outer") else EARTH[2]
            elif kind in ("columns", "outer") and x in (1, 14) and not (bottom and kind == "outer"):
                px[x, y] = GRASS_RIM
    return im


def asphalt(seed):
    return solid((122, 128, 152, 255), [(112, 118, 142, 255), (134, 140, 162, 255), (112, 118, 142, 255)], seed, 6)

PAVING = [(234, 224, 204, 255), (226, 214, 192, 255), (240, 232, 214, 255)]


def paving(seed):
    """Town pavement: big pale slabs laid in courses, their joints fine and their tones a little apart."""
    im = Image.new("RGBA", (S, S), PAVING[0])
    d = ImageDraw.Draw(im)
    joint, lit = (208, 194, 172, 255), (246, 240, 226, 255)
    for row, y in enumerate((0, 8)):
        shift = 0 if row == 0 else 8
        for x in (shift - 16, shift, shift + 16):
            tone = PAVING[(seed + row + (x // 8)) % 3] if (seed + row) % 2 else PAVING[0]
            d.rectangle((x, y, x + 15, y + 7), fill=tone)
            d.line((x, y, x, y + 7), fill=joint)
            d.line((x + 1, y, x + 15, y), fill=lit)
        d.line((0, y + 7, 15, y + 7), fill=joint)
    r = random.Random(seed)
    if seed == 2:
        # A crack across one slab.
        x, y = 4, 1
        for step in range(5):
            im.putpixel((x, y), joint)
            x, y = x + r.choice((0, 1)), y + 1
    return im


def platform(seed):
    im = slabs((226, 226, 230, 255), (204, 206, 214, 255), (160, 162, 178, 255), seed)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 11, 15, 13), fill=(236, 196, 64, 255))
    d.line((0, 14, 15, 14), fill=(176, 136, 40, 255))
    d.line((0, 15, 15, 15), fill=(96, 98, 118, 255))
    return im


def track(seed):
    im = solid((128, 112, 100, 255), [(104, 90, 82, 255), (150, 134, 120, 255), (104, 90, 82, 255)], seed, 26)
    d = ImageDraw.Draw(im)
    for x in (2, 10):
        d.rectangle((x, 1, x + 3, 14), fill=(92, 64, 48, 255))
        d.line((x, 1, x, 14), fill=(120, 86, 62, 255))
    for y in (3, 11):
        d.line((0, y, 15, y), fill=(206, 210, 222, 255))
        d.line((0, y + 1, 15, y + 1), fill=(120, 124, 144, 255))
        d.line((0, y + 2, 15, y + 2), fill=(52, 44, 44, 255))
    return im


RUBBER = [(242, 214, 110, 255), (236, 150, 160, 255), (124, 184, 226, 255), (140, 204, 150, 255)]


def rubber(seed):
    """Soft playground flooring: four pastel patches a tile, turned by `seed`."""
    im = Image.new("RGBA", (S, S))
    d = ImageDraw.Draw(im)
    for i, (x, y) in enumerate(((0, 0), (8, 0), (8, 8), (0, 8))):
        colour = RUBBER[(i + seed) % 4]
        d.rectangle((x, y, x + 7, y + 7), fill=colour)
        d.point((x + 2 + seed, y + 5), fill=tuple(max(0, c - 22) for c in colour[:3]) + (255,))
    return im


def boards(seed):
    """A wooden walkway: planks across, their ends staggered."""
    im = Image.new("RGBA", (S, S), (168, 128, 92, 255))
    d = ImageDraw.Draw(im)
    for y in (3, 7, 11, 15):
        d.line((0, y, 15, y), fill=(112, 80, 60, 255))
    for row, y in enumerate((0, 4, 8, 12)):
        d.line((0, y, 15, y), fill=(190, 150, 110, 255))
        d.line(((5 + 6 * row + 3 * seed) % 16, y, (5 + 6 * row + 3 * seed) % 16, y + 2), fill=(112, 80, 60, 255))
    return im


def sand(seed):
    """A river beach: pale sand with a few pebbles and darker damp grains."""
    im = solid((238, 218, 168, 255), [(222, 198, 146, 255), (248, 234, 194, 255), (222, 198, 146, 255)], 40 + seed, 9)
    r = random.Random(90 + seed)
    for _ in range(seed % 3):
        x, y = r.randrange(1, 13), r.randrange(1, 13)
        ImageDraw.Draw(im).rectangle((x, y, x + 1, y + 1), fill=(168, 164, 160, 255))
        im.putpixel((x, y), (204, 202, 198, 255))
        im.putpixel((x + 1, y + 2), (176, 150, 104, 255))
    return im


CHAPA = [(142, 134, 128, 255), (156, 148, 140, 255), (118, 110, 108, 255)]
CHAPA_ODD = [(92, 148, 150, 255), (196, 150, 74, 255), (158, 84, 62, 255)]


def chapa(seed):
    """The floor of the scrap cathedral: salvaged floor tiles, no two batches alike, one odd colour here and there."""
    im = Image.new("RGBA", (S, S), CHAPA[0])
    d = ImageDraw.Draw(im)
    r = random.Random(300 + seed)
    for ty in (0, 8):
        for tx in (0, 8):
            tone = CHAPA[0] if r.random() < 0.7 else CHAPA[1]
            if seed == 3 and (tx, ty) == (8, 0):
                tone = CHAPA_ODD[0]
            d.rectangle((tx, ty, tx + 7, ty + 7), fill=tone)
            d.line((tx, ty, tx + 6, ty), fill=tuple(min(255, v + 14) for v in tone[:3]) + (255,))
            d.line((tx + 7, ty, tx + 7, ty + 7), fill=CHAPA[2])
            d.line((tx, ty + 7, tx + 7, ty + 7), fill=CHAPA[2])
    if seed == 2:
        d.line((3, 2, 5, 4), fill=CHAPA[2])
        d.line((5, 4, 5, 6), fill=CHAPA[2])
    return im


MURO_TOP = [(34, 36, 54, 255), (46, 48, 70, 255), (26, 27, 42, 255)]
MURO_SHEETS = [(150, 92, 60, 255), (96, 140, 142, 255), (132, 134, 146, 255), (176, 128, 70, 255)]


def muro(seed):
    """The top of the cathedral's wall, seen from above: dark, with a seam or a rivet now and then."""
    im = Image.new("RGBA", (S, S), MURO_TOP[0])
    r = random.Random(500 + seed)
    for _ in range(3):
        im.putpixel((r.randrange(S), r.randrange(S)), MURO_TOP[1])
    if seed % 2:
        ImageDraw.Draw(im).line((r.randrange(3, 12), 0, r.randrange(3, 12), 15), fill=MURO_TOP[2])
    return im


def muro_face(x, y):
    """The colour of the wall's face at (x, y) of a tile, y from 8 to 15: sheets of scrap metal side by side."""
    sheet = MURO_SHEETS[(x // 4 + (x // 8)) % len(MURO_SHEETS)]
    if y == 8:
        return MURO_TOP[1]
    if y == 15:
        return INK
    if x % 4 == 3:
        return tuple(round(v * 0.72) for v in sheet[:3]) + (255,)
    if y == 9:
        return tuple(min(255, v + 26) for v in sheet[:3]) + (255,)
    if (x % 4, y) in ((1, 11), (1, 13)):
        return tuple(round(v * 0.8) for v in sheet[:3]) + (255,)
    return sheet


def muro_edge(kind):
    """The wall's edge pieces. They are not mirrored like a shore's: the wall shows its face only downwards."""
    im = muro(0)
    px = im.load()
    for y in range(S):
        for x in range(S):
            top, left, right, bottom = y < 2, x < 2, x > 13, y >= 8
            if kind in ("rows", "outer") and bottom:
                px[x, y] = muro_face(x, y)
            elif kind in ("rows", "outer") and top:
                px[x, y] = MURO_TOP[1] if y == 0 else MURO_TOP[2]
            if kind in ("columns", "outer") and (left or right):
                edge = x == 0 or x == 15
                if not (kind == "outer" and bottom and not edge):
                    px[x, y] = INK if (edge and bottom and kind == "outer") else (MURO_TOP[1] if edge else MURO_TOP[2])
    return im


def chapa_edge(kind):
    """The floor's edge pieces: whole tiles, darker under the wall above them."""
    im = chapa(0)
    if kind in ("rows", "outer"):
        shade = Image.new("RGBA", (S, S), CLEAR)
        d = ImageDraw.Draw(shade)
        d.rectangle((0, 0, 15, 1), fill=(20, 22, 40, 120))
        d.line((0, 2, 15, 2), fill=(20, 22, 40, 60))
        im.alpha_composite(shade)
    return im


def tarima(seed):
    """The floor of a room: polished boards along the tile, warmer and tidier than a walkway's."""
    im = Image.new("RGBA", (S, S), (196, 146, 96, 255))
    d = ImageDraw.Draw(im)
    for row, y in enumerate((0, 4, 8, 12)):
        d.line((0, y, 15, y), fill=(214, 168, 116, 255))
        d.line((0, y + 3, 15, y + 3), fill=(150, 104, 70, 255))
        x = (3 + 7 * row + 5 * seed) % 16
        d.line((x, y, x, y + 3), fill=(150, 104, 70, 255))
        if (row + seed) % 3 == 0:
            im.putpixel(((x + 6) % 16, y + 1), (170, 122, 82, 255))
    return im


PARED_TOP = [(74, 60, 62, 255), (96, 80, 80, 255), (56, 44, 48, 255)]


def pared(seed):
    """The top of a room's wall, seen from above."""
    im = Image.new("RGBA", (S, S), PARED_TOP[0])
    if seed % 2:
        im.putpixel((4 + seed * 3, 6 + seed), PARED_TOP[1])
    return im


def pared_face(x, y):
    """The colour of a room's wall at (x, y) of a tile, y from 8 to 15: plaster over a wooden skirting."""
    if y == 8:
        return PARED_TOP[1]
    if y == 15:
        return INK
    if y >= 13:
        return (150, 104, 70, 255) if y == 13 else (124, 84, 58, 255)
    if y == 9:
        return (250, 244, 226, 255)
    return (226, 214, 188, 255) if (x * 5 + y * 3) % 23 == 0 else (238, 228, 204, 255)


def frente(seed):
    """A room's back wall, face on: pale plaster, a rail along its top and a skirting board at its foot."""
    im = Image.new("RGBA", (S, S), (240, 230, 206, 255))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 15, 1), fill=(206, 190, 160, 255))
    d.line((0, 2, 15, 2), fill=(250, 244, 226, 255))
    d.rectangle((0, 12, 15, 14), fill=(176, 130, 92, 255))
    d.line((0, 12, 15, 12), fill=(206, 160, 116, 255))
    d.line((0, 15, 15, 15), fill=WOOD_INK)
    if seed % 2:
        d.line((5 + seed, 6, 6 + seed, 6), fill=(226, 214, 188, 255))
    return im


def walled(top, face):
    """Edge pieces for a wall that shows its face only downwards: `top` draws a tile of its top, `face` colours its front."""
    def edge(kind):
        im = top(0)
        px = im.load()
        lit, dark = tuple(min(255, v + 22) for v in px[0, 0][:3]) + (255,), tuple(round(v * 0.75) for v in px[0, 0][:3]) + (255,)
        for y in range(S):
            for x in range(S):
                bottom = y >= 8
                if kind in ("rows", "outer") and bottom:
                    px[x, y] = face(x, y)
                elif kind in ("rows", "outer") and y < 2:
                    px[x, y] = lit if y == 0 else dark
                if kind in ("columns", "outer") and (x < 2 or x > 13):
                    rim = x == 0 or x == 15
                    if not (kind == "outer" and bottom and not rim):
                        px[x, y] = INK if (rim and bottom and kind == "outer") else (lit if rim else dark)
        return im
    return edge


def shaded(fill):
    """Edge pieces for a floor: whole tiles, darker under the wall above them."""
    def edge(kind):
        im = fill(0)
        if kind in ("rows", "outer"):
            shade = Image.new("RGBA", (S, S), CLEAR)
            d = ImageDraw.Draw(shade)
            d.rectangle((0, 0, 15, 1), fill=(20, 22, 40, 120))
            d.line((0, 2, 15, 2), fill=(20, 22, 40, 60))
            im.alpha_composite(shade)
        return im
    return edge


def fills(name):
    """The four whole-tile variants of a terrain."""
    if name == "talud":
        return [talud(s) for s in range(4)]
    if name == "seto":
        return [seto(s) for s in range(4)]
    if name == "frente":
        return [frente(s) for s in range(4)]
    if name == "tarima":
        return [tarima(s) for s in range(4)]
    if name == "pared":
        return [pared(s) for s in range(4)]
    if name == "sand":
        return [sand(s) for s in range(4)]
    if name == "chapa":
        return [chapa(s) for s in range(4)]
    if name == "muro":
        return [muro(s) for s in range(4)]
    if name in ("grass", "risco"):
        return [grass(s) for s in range(4)]
    if name == "tall":
        return [tall(s) for s in range(4)]
    if name == "soil":
        return [furrows(s) for s in range(4)]
    if name == "dirt":
        return [earth(s) for s in range(4)]
    if name == "water":
        return [water(s) for s in range(4)]
    if name == "pavement":
        return [paving(s) for s in range(4)]
    if name == "road":
        return [asphalt(s) for s in range(4)]
    if name == "plaza":
        return [cobbles(s) for s in range(4)]
    if name == "platform":
        return [platform(s) for s in range(4)]
    if name == "colour":
        return [rubber(s) for s in range(4)]
    if name == "boards":
        return [boards(s) for s in range(4)]
    return [track(s) for s in range(4)]


## name -> (inset, corner radius, rim colours from the outside in)
EDGES = {
    "tall": (0, 4, [TALL_GRASS[2]]),
    "soil": (1, 2, [GRASS_RIM, EARTH[2]]),
    "dirt": (0, 5, [(188, 150, 104, 255), (240, 214, 170, 255)]),
    "water": (0, 5, [(196, 164, 112, 255), (58, 112, 184, 255), (84, 150, 216, 255), (176, 222, 248, 255)]),
    "pavement": (0, 2, [(188, 172, 150, 255), (246, 240, 226, 255)]),
    "road": (0, 0, [(92, 96, 122, 255), (112, 118, 142, 255)]),
    "plaza": (0, 2, [(176, 126, 98, 255)]),
    "platform": (0, 0, []),
    "track": (0, 0, []),
    "colour": (0, 0, []),
    "boards": (0, 0, [(67, 46, 39, 255)]),
    "sand": (0, 5, [(196, 164, 112, 255), (248, 234, 194, 255)]),
}
## Terrains whose edge pieces are drawn whole, by their own function.
OWN_EDGES = {"chapa": chapa_edge, "muro": muro_edge, "tarima": shaded(tarima), "pared": walled(pared, pared_face), "risco": risco_edge, "frente": lambda kind: frente(0), "talud": talud_edge, "seto": seto_edge}


## How far a shore steps in at each pixel along it: the same on every tile, so the pieces meet.
WOBBLE = [0, 0, 1, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 1, 0]


def depth(kind, x, y, inset, radius):
    """How many pixels inside the terrain (x, y) is, in a top-left quarter; below 0 is outside."""
    if kind == "outer":
        cx = cy = inset + radius
        if radius and x < cx and y < cy:
            return radius - math.hypot(cx - x - 0.5, cy - y - 0.5) + 0.5
        return min(x, y) - inset
    if kind == "rows":
        return y - inset
    if kind == "columns":
        return x - inset
    return x + y - inset


LEAF5 = [(84, 176, 112, 255), (146, 218, 140, 255), (54, 136, 100, 255), (36, 84, 84, 255), (112, 198, 124, 255)]
TRUNK3 = [(150, 104, 78, 255), (110, 74, 62, 255), (186, 138, 100, 255)]
SAND = [(238, 218, 168, 255), (248, 234, 194, 255), (222, 198, 146, 255), (196, 164, 112, 255)]
BRICK = [(228, 184, 146, 255), (240, 204, 168, 255), (212, 164, 128, 255), (188, 138, 106, 255), (160, 112, 90, 255)]
STONE = [(214, 212, 222, 255), (244, 244, 250, 255), (150, 152, 178, 255), (110, 112, 142, 255)]
BENCH_WOOD = [(176, 128, 92, 255), (208, 162, 118, 255), (132, 92, 70, 255), (96, 66, 56, 255)]


def scale2x(im):
    """`im` twice the size by the Scale2x rule: edges stay hard and diagonals lose their steps."""
    w, h = im.size
    src = im.load()
    out = Image.new("RGBA", (w * 2, h * 2))
    dst = out.load()

    def at(x, y):
        return src[min(max(x, 0), w - 1), min(max(y, 0), h - 1)]
    for y in range(h):
        for x in range(w):
            p, a, b, c, d = src[x, y], at(x, y - 1), at(x + 1, y), at(x - 1, y), at(x, y + 1)
            dst[2 * x, 2 * y] = a if c == a and c != d and a != b else p
            dst[2 * x + 1, 2 * y] = b if a == b and a != c and b != d else p
            dst[2 * x, 2 * y + 1] = c if d == c and d != b and c != a else p
            dst[2 * x + 1, 2 * y + 1] = d if b == d and b != a and d != c else p
    return out


OUTLINES = (INK[:3], WOOD_INK[:3], (36, 84, 84), (23, 23, 23))


def thinned(im):
    """`im` with its outline back to one pixel where growing made it two: the outer one goes."""
    src = im.load()
    out = im.copy()
    dst = out.load()
    w, h = im.size

    def solid_at(x, y):
        return 0 <= x < w and 0 <= y < h and src[x, y][3] == 255
    for y in range(h):
        for x in range(w):
            if src[x, y][3] != 255 or src[x, y][:3] not in OUTLINES:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if not solid_at(x + dx, y + dy) and solid_at(x - dx, y - dy) and solid_at(x - 2 * dx, y - 2 * dy) \
                        and src[x - dx, y - dy][:3] in OUTLINES:
                    dst[x, y] = src[x + dx, y + dy] if 0 <= x + dx < w and 0 <= y + dy < h else CLEAR
                    break
    return out


def grown(im, smooth=True):
    """A unit drawing at the world's size: a thing is smoothed and its outline thinned, a tile is only enlarged."""
    size = S
    while size < SIZE:
        im = scale2x(im) if smooth else im.resize((im.width * 2, im.height * 2), Image.NEAREST)
        if smooth:
            im = thinned(im)
        size *= 2
    return im


def speckled(colour, tones, seed, share):
    """A SIZE tile of `colour` with single pixels of `tones`, `share` of them a 16-pixel square."""
    im = Image.new("RGBA", (SIZE, SIZE), colour)
    r = random.Random(seed)
    for i in range(round(share * K * K)):
        im.putpixel((r.randrange(SIZE), r.randrange(SIZE)), tones[i % len(tones)])
    return im


FLOWERS = [(250, 250, 244, 255), (250, 214, 90, 255), (240, 150, 176, 255)]


def fine_grass(seed):
    """Short grass: a pale lawn with a sparse dither, darker tufts of three blades, and in one tile of eight tiny flowers."""
    im = speckled(GRASS[0], [GRASS[1], GRASS[1], GRASS[2]], 700 + seed, 5)
    r = random.Random(710 + seed)
    px = im.load()
    for _ in range((1, 2, 3, 1)[seed]):
        x, y = r.randrange(3, SIZE - 6), r.randrange(6, SIZE - 3)
        for blade in range(r.randrange(2, 4)):
            bx, lean, tall = x + blade * 2 + r.randrange(0, 2), r.choice((-1, 0, 0, 1)), r.randrange(2, 5)
            for step in range(tall):
                px[bx + (lean if step >= 2 else 0), y - step] = (112, 186, 128, 255) if step < tall - 1 else GRASS[1]
    if seed == 3:
        for _ in range(3):
            x, y = r.randrange(3, SIZE - 4), r.randrange(3, SIZE - 4)
            petal = FLOWERS[r.randrange(3)]
            for dx, dy in ((1, 0), (0, 1), (2, 1), (1, 2)):
                px[x + dx, y + dy] = petal
            px[x + 1, y + 1] = (240, 190, 70, 255)
            px[x + 1, y + 3] = (104, 180, 124, 255)
    if seed == 2:
        x, y = r.randrange(4, SIZE - 8), r.randrange(4, SIZE - 8)
        for dx, dy in ((0, 0), (1, 0), (2, 1), (0, 1), (3, 0), (1, 2)):
            px[x + dx, y + dy] = GRASS[1]
    return im


BLADES = [(52, 128, 96, 255), (72, 156, 108, 255), (100, 186, 122, 255), (140, 214, 140, 255), (190, 238, 164, 255)]


BED = (76, 162, 110, 255)


def blade(px, x, y, tall, lean, wide, wrap):
    """One blade as a filled wedge rooted at (x, y): `wide` at the root, a point at the tip, lit on its left, pale at the tip."""
    for step in range(tall):
        part = step / tall
        across = max(1, round(wide * (1 - part)))
        left = round(x + lean * step - across / 2)
        row = y - step
        for k in range(across):
            tone = 4 if step >= tall - 2 else 3 if k == 0 else 1 if k == across - 1 and across > 2 else 2
            at = (left + k, row)
            if wrap[0]:
                at = (at[0] % SIZE, at[1])
            if wrap[1]:
                at = (at[0], at[1] % SIZE)
            if 0 <= at[0] < SIZE and 0 <= at[1] < SIZE:
                px[at] = BLADES[tone]


def clump(px, x, y, r, wrap=(True, True)):
    """A clump of grass rooted at (x, y): a dark root, two or three blades leaning out and one standing over them."""
    tall = r.randrange(9, 14)
    for dx in range(-4, 5):
        for dy in (0, 1):
            if abs(dx) + dy * 2 < 5:
                at = ((x + dx) % SIZE if wrap[0] else x + dx, (y + dy) % SIZE if wrap[1] else y + dy)
                if 0 <= at[0] < SIZE and 0 <= at[1] < SIZE and px[at][3]:
                    px[at] = BLADES[0] if dy == 0 else BLADES[1]
    sides = [(-3, tall - r.randrange(3, 6), -0.4, 4), (3, tall - r.randrange(3, 6), 0.4, 4)]
    if r.random() < 0.5:
        sides.append((r.choice((-5, 5)), tall - 7, r.choice((-0.7, 0.7)), 3))
    r.shuffle(sides)
    for dx, height, lean, wide in sides:
        blade(px, x + dx, y, height, lean if dx < 0 else abs(lean), wide, wrap)
    blade(px, x, y, tall, r.choice((-0.12, 0.0, 0.12)), 5, wrap)


def roots(r, wrap=(True, True)):
    """Where a tile's clumps stand: one to a cell of a loose grid, each well off its cell's centre, the far ones first."""
    cell = SIZE / 3
    spots = []
    for row in range(3):
        for column in range(3):
            x = round(column * cell + cell / 2 + (row % 2) * cell / 2 + r.randrange(-4, 5))
            y = round(row * cell + cell - 1 + r.randrange(-4, 5))
            spots.append((x % SIZE if wrap[0] else min(max(x, 5), SIZE - 6), y % SIZE if wrap[1] else min(max(y, 12), SIZE - 3)))
    return sorted(spots, key=lambda at: at[1])


def fine_tall(seed):
    """Tall grass: clumps of wedge blades scattered on a bed close to their own green, no two tiles alike."""
    im = Image.new("RGBA", (SIZE, SIZE), BED)
    px = im.load()
    r = random.Random(730 + seed)
    for _ in range(36):
        px[r.randrange(SIZE), r.randrange(SIZE)] = BLADES[r.choice((1, 2, 2))]
    for x, y in roots(r):
        clump(px, x, y, r)
    return im


def teeth(widths, peaks, slope):
    """A saw across a tile: how far in the edge sits at each pixel."""
    profile = []
    for wide, peak in zip(widths, peaks):
        profile += [peak + round(abs(i - (wide - 1) / 2) * slope) for i in range(wide)]
    return profile


def fine_tall_edge(kind):
    """Tall grass where it ends: the bed stops in a ragged line the lawn shows through, and clumps stand over it."""
    if kind == "inner":
        return fine_tall(1)
    rows, columns = kind in ("rows", "outer"), kind in ("columns", "outer")
    wrap = (not columns, not rows)
    im = Image.new("RGBA", (SIZE, SIZE), CLEAR)
    px = im.load()
    r = random.Random(760 + ("rows", "columns", "outer").index(kind))
    last = SIZE - 1
    top = teeth((5, 6, 5, 6, 5, 5), (7, 9, 6, 8, 7, 9), 1.0)
    foot = teeth((8, 8, 8, 8), (0, 0, 0, 0), 0.6)
    side = teeth((7, 6, 7, 6, 6), (1, 3, 0, 2, 1), 1.0)
    for y in range(SIZE):
        for x in range(SIZE):
            inside = True
            if rows and (y < top[x] or last - y < foot[x]):
                inside = False
            if columns and min(x, last - x) < side[y]:
                inside = False
            if inside:
                px[x, y] = BED if r.random() > 0.05 else BLADES[2]
    spots = roots(r, wrap)
    if rows:
        spots = [(x, y) for x, y in spots if 14 <= y <= last - 6] + [(4 + i * 8 + r.randrange(-1, 2), last - 2 - r.randrange(0, 2)) for i in range(4)]
        spots += [(2 + i * 8 + r.randrange(-1, 2), 13 + r.randrange(0, 3)) for i in range(4)]
    if columns:
        spots = [(x, y) for x, y in spots if 6 <= x <= last - 6] + [(c, 6 + i * 9 + r.randrange(-2, 3)) for i in range(3) for c in (6, last - 6)]
        spots = [(x, y) for x, y in spots if not rows or 13 <= y <= last - 2]
    for x, y in sorted(spots, key=lambda at: at[1]):
        clump(px, x, y, r, wrap)
    return im


## How far tall grass rises over the tile behind it, and how far into its own tile those blades are rooted.
TIPS = 12
TIPS_ROOTED = 10


def fine_tall_tips():
    """The blades of tall grass that rise over the tile behind it: four strips, each joining itself across.
    The last TIPS_ROOTED rows lie on the grass's own tile, over the ragged line its bed ends in."""
    strip = Image.new("RGBA", (4 * SIZE, TIPS + TIPS_ROOTED), CLEAR)
    top = SIZE - TIPS_ROOTED
    for seed in range(4):
        im = Image.new("RGBA", (SIZE, SIZE), CLEAR)
        r = random.Random(790 + seed)
        spots = [(3 + i * 8 + r.randrange(-1, 2), top + 2 + r.randrange(0, 3)) for i in range(4)]
        spots += [(7 + i * 8 + r.randrange(-1, 2), top + 7 + r.randrange(0, 3)) for i in range(4)]
        for x, y in sorted(spots, key=lambda at: at[1]):
            clump(im.load(), x, y, r, (True, False))
        strip.alpha_composite(im.crop((0, top - TIPS, SIZE, SIZE)), (seed * SIZE, 0))
    return strip


## Ripe wheat, from the dark between its stalks to the light on an ear, and the bed it stands on.
WHEAT = [(150, 100, 48, 255), (188, 136, 58, 255), (218, 172, 78, 255), (240, 204, 112, 255), (252, 232, 164, 255)]
WHEAT_BED = (198, 148, 64, 255)


def ear(px, x, y, lean, wrap):
    """One stalk rooted at (x, y) with its ear bent to one side: a beaded head, lit on its left, with two whiskers."""
    def dot(ax, ay, tone):
        at = (ax % SIZE if wrap[0] else ax, ay % SIZE if wrap[1] else ay)
        if 0 <= at[0] < SIZE and 0 <= at[1] < SIZE:
            px[at] = tone
    for step in range(6):
        dot(x, y - step, WHEAT[0] if step < 2 else WHEAT[1])
        dot(x + 1, y - step, WHEAT[2] if step > 1 else WHEAT[1])
    for step in range(7):
        bend = lean if step > 3 else 0
        top = step == 6
        dot(x + bend, y - 6 - step, WHEAT[4] if step % 2 == 0 or top else WHEAT[3])
        if not top:
            dot(x + 1 + bend, y - 6 - step, WHEAT[3] if step % 2 == 0 else WHEAT[2])
            dot(x + 2 + bend, y - 6 - step, WHEAT[1])
            if step % 2 == 1:
                dot(x - 1 + bend, y - 6 - step, WHEAT[3])
    dot(x + lean * 2, y - 14, WHEAT[3])


def wheat_rows(r):
    """Where a tile's stalks stand: four close-drilled rows, each stalk a little out of line."""
    return [((i * 5 + row * 3 + r.randrange(0, 2)), row * 8 + 6 + r.randrange(0, 2)) for row in range(4) for i in range(6)]


def fine_wheat(seed):
    """A field of ripe wheat: sown in rows and all in ear. Nobody walks into it."""
    im = Image.new("RGBA", (SIZE, SIZE), WHEAT_BED)
    px = im.load()
    r = random.Random(900 + seed)
    for _ in range(90):
        px[r.randrange(SIZE), r.randrange(SIZE)] = WHEAT[r.choice((0, 1, 1))]
    lean = 1 if seed % 2 else -1
    for x, y in sorted(wheat_rows(r), key=lambda at: at[1]):
        ear(px, x, y, lean, (True, True))
    return im


def fine_wheat_edge(kind):
    """The wheat where it ends: a clean sown border, its stalks standing on a strip of dark earth."""
    if kind == "inner":
        return fine_wheat(1)
    rows, columns = kind in ("rows", "outer"), kind in ("columns", "outer")
    wrap = (not columns, not rows)
    im = Image.new("RGBA", (SIZE, SIZE), CLEAR)
    px = im.load()
    r = random.Random(940 + ("rows", "columns", "outer").index(kind))
    last = SIZE - 1
    for y in range(SIZE):
        for x in range(SIZE):
            if (rows and (y < 6 or y > last - 2)) or (columns and (x < 2 + y % 3 // 2 or x > last - 2 - y % 3 // 2)):
                continue
            rim = (rows and y > last - 5) or (columns and (x < 4 or x > last - 4))
            px[x, y] = WHEAT[0] if rim else (WHEAT_BED if r.random() > 0.1 else WHEAT[1])
    spots = [(x, y) for x, y in wheat_rows(r) if (not columns or 3 <= x <= last - 5) and (not rows or y >= 14)]
    if rows:
        spots += [(i * 5 + 1, last - 4) for i in range(6) if not columns or 0 < i]
    for x, y in sorted(spots, key=lambda at: at[1]):
        ear(px, x, y, 1, wrap)
    return im


def fine_wheat_tips():
    """The ears that rise over the tile behind a field: four strips, on the measure of the tall grass's."""
    strip = Image.new("RGBA", (4 * SIZE, TIPS + TIPS_ROOTED), CLEAR)
    top = SIZE - TIPS_ROOTED
    for seed in range(4):
        im = Image.new("RGBA", (SIZE, SIZE), CLEAR)
        r = random.Random(980 + seed)
        spots = [(i * 5 + r.randrange(0, 2), top + 2) for i in range(6)] + [(i * 5 + 2 + r.randrange(0, 2), top + 8) for i in range(6)]
        for x, y in spots:
            ear(im.load(), x, y, 1 if seed % 2 else -1, (True, False))
        strip.alpha_composite(im.crop((0, top - TIPS, SIZE, SIZE)), (seed * SIZE, 0))
    return strip


def fine_sand(seed, tones=None):
    """Sand with a grain: scattered grains, soft ripples the wind left, a damp patch, a pebble or a shell."""
    base, lit, dark, deep = tones or SAND
    im = speckled(base, [dark, lit, dark, lit, dark], 40 + seed, 7)
    d = ImageDraw.Draw(im)
    r = random.Random(90 + seed)
    for _ in range(K + 1):
        x, y = r.randrange(2, SIZE - 12), r.randrange(3, SIZE - 4)
        d.line((x, y, x + 3, y), fill=lit)
        d.line((x + 4, y - 1, x + 7, y - 1), fill=lit)
        d.line((x + 1, y + 1, x + 4, y + 1), fill=dark)
        d.line((x + 5, y, x + 8, y), fill=dark)
    if seed in (1, 3):
        x, y = r.randrange(4, SIZE - 10), r.randrange(4, SIZE - 8)
        d.ellipse((x, y, x + 6, y + 3), fill=tuple(round((a + b) / 2) for a, b in zip(base[:3], dark[:3])) + (255,))
    if seed == 2:
        x, y = r.randrange(4, SIZE - 8), r.randrange(4, SIZE - 8)
        d.rectangle((x, y, x + 2, y + 1), fill=lit)
        d.point((x, y), fill=(255, 250, 236, 255))
        d.line((x, y + 2, x + 3, y + 2), fill=deep)
    return im


DIRT = [(226, 192, 142, 255), (238, 210, 164, 255), (208, 172, 122, 255), (176, 138, 96, 255)]


def fine_soil(seed):
    """Tilled soil: ridges lit on their near side, dark furrows between, clods here and there."""
    im = Image.new("RGBA", (SIZE, SIZE), EARTH[0])
    d = ImageDraw.Draw(im)
    r = random.Random(60 + seed)
    for y in range(0, SIZE, 8):
        d.line((0, y, SIZE, y), fill=EARTH[1])
        d.line((0, y + 1, SIZE, y + 1), fill=tuple(round((a + b) / 2) for a, b in zip(EARTH[0][:3], EARTH[1][:3])) + (255,))
        d.rectangle((0, y + 5, SIZE, y + 6), fill=EARTH[2])
        d.line((0, y + 7, SIZE, y + 7), fill=EARTH[3])
        for _ in range(K):
            x = r.randrange(SIZE - 2)
            d.line((x, y + 3, x + 1, y + 3), fill=EARTH[2])
            d.point((x, y + 2), fill=EARTH[1])
    return im


def fine_water(seed):
    """Water: small waves in staggered rows, each a pale crest over a darker trough."""
    im = Image.new("RGBA", (SIZE, SIZE), WATER[0])
    for i, y in enumerate(range(3, SIZE, 7)):
        for x0 in range((i % 2) * 9 + seed * 5, SIZE + 16, 18):
            for k, dy in enumerate((0, -1, -1, -1, 0, 1, 1, 0)):
                im.putpixel(((x0 + k) % SIZE, (y + dy) % SIZE), WATER[1])
            if (i + seed) % 2:
                for k in range(5):
                    im.putpixel(((x0 + 2 + k) % SIZE, (y + 2) % SIZE), WATER[2])
    return im


def fine_paving(seed):
    """Town pavement: pale slabs laid in courses, each lit on its top and left, one cracked now and then."""
    joint, lit = (208, 194, 172, 255), (246, 240, 226, 255)
    im = Image.new("RGBA", (SIZE, SIZE), PAVING[0])
    d = ImageDraw.Draw(im)
    r = random.Random(seed * 7 + 3)
    for row, y in enumerate(range(0, SIZE, 16)):
        for x in range(-16 if row % 2 else 0, SIZE, 32 if SIZE >= 32 else 16):
            for half in (0, 16):
                x0 = x + half
                tone = PAVING[r.choice((0, 0, 1, 2))]
                d.rectangle((x0, y, x0 + 15, y + 15), fill=tone)
                d.line((x0, y, x0 + 15, y), fill=lit)
                d.line((x0, y, x0, y + 15), fill=lit)
                d.line((x0 + 15, y, x0 + 15, y + 15), fill=joint)
                d.line((x0, y + 15, x0 + 15, y + 15), fill=joint)
                if r.random() < 0.3:
                    d.point((x0 + r.randrange(3, 12), y + r.randrange(3, 12)), fill=joint)
    if seed == 2:
        x, y = 6, 3
        for _ in range(8):
            im.putpixel((x, y), joint)
            x, y = x + r.choice((0, 1)), y + 1
    return im


def fine_road(seed):
    return speckled((122, 128, 152, 255), [(112, 118, 142, 255), (134, 140, 162, 255), (112, 118, 142, 255), (104, 110, 136, 255)], seed, 7)


def fine_plaza(seed):
    S = 32
    im = Image.new("RGBA", (S, S), BRICK[3])
    d = ImageDraw.Draw(im)
    r = random.Random(seed * 13 + 5)
    for row, y in enumerate(range(0, S, 8)):
        for x in range((row % 2) * 8 - 16, S, 16):
            tone = BRICK[r.choice((0, 0, 0, 1, 2))]
            d.rectangle((x, y, x + 14, y + 6), fill=tone)
            d.line((x, y, x + 14, y), fill=BRICK[1])
            d.line((x, y, x, y + 6), fill=BRICK[1])
            d.line((x + 14, y + 1, x + 14, y + 6), fill=BRICK[2])
            d.line((x + 1, y + 6, x + 14, y + 6), fill=BRICK[2])
            if r.random() < 0.25:
                d.point((x + r.randrange(3, 12), y + r.randrange(2, 5)), fill=BRICK[2])
    return im


def leaves(im, mask, r, count):
    """Leaf clumps over the shape `mask` allows: each a small round of leaves, lit at its top left, shaded under it,
    paler toward the top left of the whole shape and darker toward its bottom right."""
    px = im.load()
    spots = [(x, y) for y in range(im.height) for x in range(im.width) if mask(x, y)]
    if not spots:
        return
    x0, y0 = min(x for x, _ in spots), min(y for _, y in spots)
    wide, tall = max(x for x, _ in spots) - x0 + 1, max(y for _, y in spots) - y0 + 1
    for _ in range(count):
        cx, cy = r.choice(spots)
        depth = ((cx - x0) / wide + (cy - y0) / tall) / 2
        base = 4 if depth < 0.3 else 0 if depth < 0.62 else 2
        size = r.choice((2, 3, 3))
        for dy in range(-size, size + 1):
            for dx in range(-size, size + 1):
                x, y = cx + dx, cy + dy
                if dx * dx + dy * dy > size * size + 1 or not (0 <= x < im.width and 0 <= y < im.height) or not mask(x, y):
                    continue
                if dx + dy <= -size:
                    px[x, y] = LEAF5[1] if base != 2 else LEAF5[4]
                elif dx + dy >= size:
                    px[x, y] = LEAF5[2] if base != 2 else LEAF5[3]
                else:
                    px[x, y] = LEAF5[base]


def fine_seto(seed):
    """The top of a clipped hedge, seen from above: leaf clumps, no two tiles alike."""
    im = Image.new("RGBA", (SIZE, SIZE), LEAF5[0])
    r = random.Random(300 + seed)
    px = im.load()
    for _ in range(26):
        cx, cy = r.randrange(SIZE), r.randrange(SIZE)
        tone = r.choice((4, 4, 1))
        for dx, dy, c in ((0, 0, tone), (1, 0, tone), (0, 1, tone), (1, 1, tone), (2, 1, tone), (1, 2, tone), (0, -1, 1), (-1, 0, 1), (2, 2, 2), (3, 1, 2), (1, 3, 2)):
            px[(cx + dx) % SIZE, (cy + dy) % SIZE] = LEAF5[c]
    return im


def fine_blob(im, cx, cy, r, tones=None):
    """A ball of leaves: lit at the top left, shaded at the bottom right."""
    tones = tones or LEAF5
    px = im.load()
    for y in range(int(cy - r), int(cy + r) + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            if not (0 <= x < im.width and 0 <= y < im.height):
                continue
            d = math.hypot(x - cx, y - cy)
            if d > r:
                continue
            u, v = (x - cx) / r, (y - cy) / r
            if math.hypot(u + 0.35, v + 0.4) < 0.45:
                c = tones[1]
            elif math.hypot(u + 0.25, v + 0.3) < 0.75:
                c = tones[4]
            elif u + v > 0.75 or d > r - 1.2 and u + v > 0:
                c = tones[2]
            else:
                c = tones[0]
            px[x, y] = c


def fine_tree():
    im = Image.new("RGBA", (64, 64), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((27, 40, 37, 59), fill=TRUNK3[0])
    d.rectangle((27, 40, 29, 59), fill=TRUNK3[2])
    d.rectangle((34, 40, 37, 59), fill=TRUNK3[1])
    d.polygon([(23, 60), (27, 54), (37, 54), (41, 60)], fill=TRUNK3[1])
    for y in (44, 49, 53):
        d.line((30, y, 32, y + 2), fill=TRUNK3[1])
    for cx, cy, r in ((44, 34, 13), (20, 35, 13), (32, 38, 12), (48, 22, 12), (16, 22, 12), (32, 14, 13), (24, 26, 13), (40, 26, 13), (32, 24, 12)):
        fine_blob(im, cx, cy, r)
    im = outlined(im, LEAF5[3])
    under = Image.new("RGBA", (64, 64), CLEAR)
    ImageDraw.Draw(under).ellipse((12, 53, 52, 63), fill=SHADOW)
    under.alpha_composite(im)
    return under


def fine_bush(seed=0):
    """A bush: a dark mass under many small rounds of leaves, each lit at its top left, on a soft shadow."""
    r = random.Random(40 + seed)
    im = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(im)
    masses = [((9, 20, 7), (22, 20, 7), (16, 14, 8)), ((11, 21, 8), (22, 18, 8), (15, 13, 6)), ((8, 20, 6), (17, 19, 9), (25, 17, 5))][seed % 3]
    for cx, cy, size in masses:
        d.ellipse((cx - size, cy - size, cx + size, cy + size), fill=LEAF5[2])
    inside = im.copy().load()
    clumps = []
    for cx, cy, size in masses:
        for _ in range(5):
            x, y = cx + r.randrange(-size + 3, size - 2), cy + r.randrange(-size + 3, size - 3)
            if inside[x, y][3]:
                clumps.append((y, x, r.choice((3, 4, 4))))
    for y, x, size in sorted(clumps):
        d.ellipse((x - size, y - size + 1, x + size, y + size + 1), fill=LEAF5[3])
        fine_blob(im, x, y, size)
    px = im.load()
    for y in range(32):
        for x in range(32):
            if px[x, y][3] and not inside[x, y][3]:
                px[x, y] = CLEAR
    if seed % 3 == 1:
        for _ in range(4):
            x, y = r.randrange(8, 24), r.randrange(10, 22)
            if inside[x, y][3]:
                px[x, y] = (240, 120, 130, 255)
                px[x, y - 1] = (250, 190, 190, 255)
    im = outlined(im, LEAF5[3])
    under = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(under)
    d.ellipse((4, 24, 28, 31), fill=(SHADOW[0], SHADOW[1], SHADOW[2], 60))
    d.ellipse((7, 25, 25, 30), fill=SHADOW)
    under.alpha_composite(im)
    return under


def fine_bushes():
    """Three bushes side by side, for a row of them not to look stamped."""
    strip = Image.new("RGBA", (3 * 32, 32), CLEAR)
    for seed in range(3):
        strip.alpha_composite(fine_bush(seed), (seed * 32, 0))
    return strip


def fine_flower_patch(seed):
    im = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(im)
    pairs = (((236, 88, 84, 255), (252, 250, 244, 255)), ((250, 206, 76, 255), (244, 150, 190, 255)))[seed % 2]
    for k, (x, y) in enumerate(((3, 3), (17, 2), (10, 12), (24, 13), (2, 21), (15, 23))):
        petal = pairs[k % 2]
        dark = tuple(round(v * 0.78) for v in petal[:3]) + (255,)
        d.line((x + 2, y + 5, x + 2, y + 8), fill=LEAF5[2])
        d.line((x + 3, y + 7, x + 5, y + 6), fill=LEAF5[0])
        d.line((x, y + 7, x + 1, y + 6), fill=LEAF5[0])
        d.rectangle((x, y + 1, x + 4, y + 3), fill=petal)
        d.rectangle((x + 1, y, x + 3, y + 4), fill=petal)
        d.line((x + 3, y + 4, x + 4, y + 3), fill=dark)
        d.rectangle((x + 2, y + 2, x + 2, y + 2), fill=(250, 226, 120, 255) if petal[1] != 206 else (236, 124, 60, 255))
    return im


def fine_lamp():
    im = Image.new("RGBA", (20, 62), CLEAR)
    d = ImageDraw.Draw(im)
    iron = [(84, 88, 108, 255), (128, 132, 152, 255), (52, 54, 74, 255)]
    d.rectangle((8, 18, 11, 56), fill=iron[0])
    d.line((8, 18, 8, 56), fill=iron[1])
    d.line((11, 18, 11, 56), fill=iron[2])
    d.rectangle((5, 54, 14, 58), fill=iron[0])
    d.line((5, 54, 14, 54), fill=iron[1])
    d.rectangle((6, 28, 13, 29), fill=iron[2])
    d.polygon([(3, 5), (16, 5), (14, 17), (5, 17)], fill=(255, 236, 150, 255))
    d.polygon([(5, 7), (9, 7), (8, 15), (6, 15)], fill=(255, 250, 214, 255))
    d.line((14, 7, 13, 16), fill=(236, 196, 96, 255))
    d.polygon([(2, 5), (17, 5), (13, 1), (6, 1)], fill=iron[0])
    d.line((6, 1, 13, 1), fill=iron[1])
    d.rectangle((9, 0, 10, 0), fill=iron[1])
    d.rectangle((4, 17, 15, 18), fill=iron[2])
    im = outlined(im)
    ImageDraw.Draw(im).line((4, 60, 15, 60), fill=SHADOW)
    return im


def fine_bench():
    im = Image.new("RGBA", (32, 28), CLEAR)
    d = ImageDraw.Draw(im)
    for y in (3, 8):
        d.rectangle((2, y, 29, y + 3), fill=BENCH_WOOD[0])
        d.line((2, y, 29, y), fill=BENCH_WOOD[1])
        d.line((2, y + 3, 29, y + 3), fill=BENCH_WOOD[2])
    d.rectangle((1, 14, 30, 18), fill=BENCH_WOOD[1])
    d.line((1, 18, 30, 18), fill=BENCH_WOOD[0])
    d.rectangle((1, 19, 30, 20), fill=BENCH_WOOD[2])
    for x in (4, 25):
        d.rectangle((x, 2, x + 2, 24), fill=(84, 88, 108, 255))
        d.line((x, 2, x, 24), fill=(128, 132, 152, 255))
    im = outlined(im)
    ImageDraw.Draw(im).line((3, 26, 28, 26), fill=SHADOW)
    return im


def fine_mailbox():
    im = Image.new("RGBA", (20, 30), CLEAR)
    d = ImageDraw.Draw(im)
    red = [(232, 96, 84, 255), (248, 150, 130, 255), (176, 62, 66, 255)]
    d.rectangle((8, 14, 11, 26), fill=TRUNK3[0])
    d.line((8, 14, 8, 26), fill=TRUNK3[2])
    d.rounded_rectangle((2, 3, 17, 14), 3, fill=red[0])
    d.line((4, 3, 15, 3), fill=red[1])
    d.line((3, 5, 3, 11), fill=red[1])
    d.rectangle((14, 5, 17, 14), fill=red[2])
    d.rectangle((5, 8, 12, 9), fill=INK)
    d.rectangle((17, 2, 18, 8), fill=(250, 220, 110, 255))
    im = outlined(im)
    ImageDraw.Draw(im).line((5, 28, 14, 28), fill=SHADOW)
    return im


def fine_fountain():
    im = Image.new("RGBA", (46, 56), CLEAR)
    d = ImageDraw.Draw(im)
    d.ellipse((1, 27, 44, 53), fill=STONE[0])
    d.chord((1, 27, 44, 53), 15, 165, fill=STONE[2])
    d.ellipse((1, 25, 44, 46), fill=STONE[1])
    d.arc((1, 25, 44, 46), 0, 100, fill=STONE[0], width=2)
    d.ellipse((5, 27, 40, 43), fill=WATER[0])
    d.arc((5, 27, 40, 43), 180, 310, fill=WATER[2], width=2)
    for x, y in ((11, 35), (27, 38), (18, 40), (31, 31), (9, 31)):
        d.line((x, y, x + 4, y), fill=WATER[1])
        d.point((x + 5, y + 1), fill=WATER[1])
    d.rectangle((20, 14, 25, 36), fill=STONE[0])
    d.rectangle((20, 14, 21, 36), fill=STONE[1])
    d.rectangle((24, 14, 25, 36), fill=STONE[2])
    d.ellipse((12, 9, 33, 19), fill=STONE[0])
    d.chord((12, 9, 33, 19), 15, 165, fill=STONE[2])
    d.ellipse((13, 8, 32, 15), fill=STONE[1])
    d.ellipse((15, 9, 30, 14), fill=WATER[0])
    d.rectangle((21, 3, 24, 10), fill=STONE[1])
    d.line((24, 3, 24, 10), fill=STONE[2])
    for x, y in ((22, 0), (23, 1), (19, 3), (26, 3), (17, 5), (28, 5), (11, 17), (11, 20), (10, 23), (34, 17), (34, 20), (35, 23), (15, 20), (30, 21)):
        d.rectangle((x, y, x, y + 1), fill=WATER[1])
    return outlined(im)

FINE = {"grass": fine_grass, "risco": fine_grass, "tall": fine_tall, "sand": fine_sand, "dirt": lambda seed: fine_sand(seed + 4, DIRT),
    "soil": fine_soil, "water": fine_water, "pavement": fine_paving, "road": fine_road, "plaza": fine_plaza, "seto": fine_seto, "wheat": fine_wheat}


def tiles(name):
    """The four whole-tile variants of a terrain at the world's size."""
    if K > 1 and name in FINE:
        return [FINE[name](seed).resize((SIZE, SIZE), Image.NEAREST) for seed in range(4)]
    return [grown(im, smooth=False) for im in fills(name)]


def rims(name):
    """A terrain's rim colours at the world's size, from the outside in."""
    rim = EDGES[name][2]
    if len(rim) < 2:
        return rim
    if name in ("sand", "dirt", "pavement"):
        return rim[:1] + [c for c in rim[1:] for _ in range(K)]
    return [c for c in rim for _ in range(K)]


def fine_seto_edge(kind):
    """A hedge's edge pieces: a leafy, scalloped top lit from above, a darker face along its foot, an outline all round."""
    im = tiles("seto")[0]
    px = im.load()
    last = SIZE - 1
    scallop = [2, 1, 0, 0, 0, 1, 2, 3][::-1] + [3, 2, 1, 0, 0, 1, 2, 3]
    side = [0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 1]
    for y in range(SIZE):
        for x in range(SIZE):
            if kind in ("rows", "outer"):
                top = scallop[x % 16]
                if y < top:
                    px[x, y] = CLEAR
                    continue
                if y == top:
                    px[x, y] = LEAF5[3]
                elif y <= top + 3:
                    px[x, y] = LEAF5[1] if y < top + 3 or x % 3 else LEAF5[4]
                elif y == last:
                    px[x, y] = LEAF5[3]
                elif y >= last - 9:
                    px[x, y] = LEAF5[2] if (x + y) % 7 else LEAF5[3]
                    if y == last - 9 and x % 4 == 1:
                        px[x, y] = LEAF5[0]
            if kind in ("columns", "outer"):
                edge = min(x, last - x)
                if edge < side[y % 16]:
                    px[x, y] = CLEAR
                elif edge == side[y % 16] and px[x, y][3]:
                    px[x, y] = LEAF5[3]
    if kind == "outer":
        for x, y in ((0, 3), (1, 3), (0, 4), (last, 3), (last - 1, 3), (last, 4), (0, last), (last, last)):
            px[x, y] = CLEAR
        for x, y in ((1, 4), (last - 1, 4), (1, last - 1), (last - 1, last - 1)):
            px[x, y] = LEAF5[3]
    return im


def fine_risco_edge(kind):
    """A raised bank's edge pieces: grass on top with a darker lip, the earth face only downwards."""
    im = tiles("grass")[0]
    px = im.load()
    half, last = SIZE // 2, SIZE - 1
    r = random.Random(9)
    ragged = [r.choice((0, 1, 1, 2, 3)) for _ in range(SIZE)]
    for y in range(SIZE):
        for x in range(SIZE):
            bottom = y >= half
            if kind in ("rows", "outer") and bottom:
                px[x, y] = earth_face(x, y - half)
                if y == half:
                    px[x, y] = EARTH[1]
                elif y == half + 1 and r.random() < 0.5:
                    px[x, y] = EARTH[1]
                elif y == last:
                    px[x, y] = EARTH[3]
            elif kind in ("rows", "outer") and y <= ragged[x] + 2:
                px[x, y] = CLEAR if y <= ragged[x] else TUFT[(x // 2 + y) % 3]
            if kind in ("columns", "outer"):
                inward = min(x, last - x)
                if bottom and kind == "outer":
                    if inward == 0:
                        px[x, y] = EARTH[3]
                elif inward <= ragged[y]:
                    px[x, y] = CLEAR
                elif inward <= ragged[y] + 2:
                    px[x, y] = TUFT[(y // 2 + inward) % 3]
    return im


def shore(at):
    """How far a shore steps in at pixel `at` along it: a slow wave that closes on itself at the tile's end."""
    turn = 2 * math.pi * at / SIZE
    return round((K - 0.5) * (0.5 + 0.3 * math.sin(2 * turn) + 0.2 * math.sin(3 * turn + 1)))


def fine_track(seed):
    """Railway track: ballast, wooden sleepers across and two steel rails lit along their top."""
    im = speckled((128, 112, 100, 255), [(104, 90, 82, 255), (150, 134, 120, 255), (104, 90, 82, 255), (166, 150, 134, 255)], 500 + seed, 16)
    d = ImageDraw.Draw(im)
    for x in range(3, SIZE, 8):
        d.rectangle((x, 2, x + 4, SIZE - 3), fill=(110, 78, 58, 255))
        d.line((x, 2, x, SIZE - 3), fill=(140, 102, 74, 255))
        d.line((x + 4, 2, x + 4, SIZE - 3), fill=(84, 58, 46, 255))
        d.point((x + 2, 4 + (x + seed * 3) % 5), fill=(84, 58, 46, 255))
    for y in (SIZE // 4 - 2, SIZE * 3 // 4 - 2):
        d.line((0, y, SIZE, y), fill=(232, 236, 244, 255))
        d.line((0, y + 1, SIZE, y + 1), fill=(170, 176, 196, 255))
        d.line((0, y + 2, SIZE, y + 2), fill=(112, 116, 140, 255))
        d.line((0, y + 3, SIZE, y + 3), fill=(52, 44, 48, 255))
    return im


FINE["track"] = fine_track


def tint(colour, by):
    return tuple(max(0, min(255, round(v * by))) for v in colour[:3]) + (255,)


def fine_platform(seed):
    """A station platform: grey slabs, and along the side of the track a band of studs, a yellow line and the kerb."""
    im = Image.new("RGBA", (SIZE, SIZE), (226, 226, 230, 255))
    d = ImageDraw.Draw(im)
    r = random.Random(40 + seed)
    for y in (0, 11):
        for x in range(0, SIZE, 16):
            tone = r.choice(((226, 226, 230, 255), (226, 226, 230, 255), (216, 217, 224, 255), (234, 234, 238, 255)))
            d.rectangle((x, y, x + 15, y + 10), fill=tone)
            d.line((x, y, x + 15, y), fill=(244, 244, 248, 255))
            d.line((x + 15, y, x + 15, y + 10), fill=(186, 188, 200, 255))
            d.line((x, y + 10, x + 15, y + 10), fill=(186, 188, 200, 255))
            if r.random() < 0.3:
                d.point((x + r.randrange(3, 12), y + r.randrange(3, 8)), fill=(186, 188, 200, 255))
    d.rectangle((0, 20, SIZE, 23), fill=(206, 208, 216, 255))
    for x in range(1, SIZE, 4):
        d.rectangle((x, 21, x + 1, 22), fill=(168, 170, 186, 255))
        d.point((x, 21), fill=(240, 240, 246, 255))
    d.rectangle((0, 24, SIZE, 28), fill=(240, 200, 66, 255))
    d.line((0, 24, SIZE, 24), fill=(250, 224, 120, 255))
    d.line((0, 28, SIZE, 28), fill=(190, 148, 44, 255))
    d.rectangle((0, 29, SIZE, 30), fill=(150, 152, 170, 255))
    d.line((0, 31, SIZE, 31), fill=(90, 92, 114, 255))
    return im


def fine_colour(seed):
    """Soft playground flooring: four pastel squares a tile, each a rubber mat with a lit edge and a grain."""
    im = Image.new("RGBA", (SIZE, SIZE))
    d = ImageDraw.Draw(im)
    r = random.Random(70 + seed)
    for i, (x, y) in enumerate(((0, 0), (16, 0), (16, 16), (0, 16))):
        colour = RUBBER[(i + seed) % 4]
        d.rectangle((x, y, x + 15, y + 15), fill=colour)
        d.line((x, y, x + 15, y), fill=tint(colour, 1.08))
        d.line((x, y, x, y + 15), fill=tint(colour, 1.08))
        d.line((x + 15, y, x + 15, y + 15), fill=tint(colour, 0.88))
        d.line((x, y + 15, x + 15, y + 15), fill=tint(colour, 0.88))
        for _ in range(5):
            d.point((x + r.randrange(2, 14), y + r.randrange(2, 14)), fill=tint(colour, r.choice((0.92, 1.06))))
    return im


def planks(seed, base, lit, dark, grain, offset):
    """Boards laid along the tile, four a tile: each lit on top, dark below, its ends staggered, a grain and a knot."""
    im = Image.new("RGBA", (SIZE, SIZE), base)
    d = ImageDraw.Draw(im)
    r = random.Random(offset + seed)
    for row, y in enumerate(range(0, SIZE, 8)):
        d.line((0, y, SIZE, y), fill=lit)
        d.line((0, y + 7, SIZE, y + 7), fill=dark)
        for _ in range(2):
            x = r.randrange(SIZE - 8)
            d.line((x, y + r.choice((2, 3, 5)), x + r.randrange(4, 8), y + r.choice((2, 3, 5))), fill=grain)
        x = (6 + 13 * row + 10 * seed) % SIZE
        d.line((x, y, x, y + 7), fill=dark)
        d.point(((x + 2) % SIZE, y + 2), fill=dark)
        d.point(((x - 2) % SIZE, y + 5), fill=dark)
        if (row + seed) % 3 == 0:
            kx = (x + 14) % (SIZE - 3)
            d.rectangle((kx, y + 3, kx + 1, y + 4), fill=grain)
            d.point((kx, y + 3), fill=dark)
    return im


def fine_boards(seed):
    return planks(seed, (168, 128, 92, 255), (190, 150, 110, 255), (112, 80, 60, 255), (150, 112, 80, 255), 800)


def fine_tarima(seed):
    return planks(seed, (196, 146, 96, 255), (216, 170, 118, 255), (150, 104, 70, 255), (180, 132, 88, 255), 820)


def fine_chapa(seed):
    """The floor of the scrap cathedral: salvaged tiles with a bevel, scratched, one of an odd colour here and there."""
    im = Image.new("RGBA", (SIZE, SIZE), CHAPA[0])
    d = ImageDraw.Draw(im)
    r = random.Random(300 + seed)
    for ty in (0, 16):
        for tx in (0, 16):
            tone = CHAPA[0] if r.random() < 0.7 else CHAPA[1]
            if seed == 3 and (tx, ty) == (16, 0):
                tone = CHAPA_ODD[0]
            d.rectangle((tx, ty, tx + 15, ty + 15), fill=tone)
            d.line((tx, ty, tx + 14, ty), fill=tint(tone, 1.12))
            d.line((tx, ty, tx, ty + 14), fill=tint(tone, 1.06))
            d.line((tx + 15, ty, tx + 15, ty + 15), fill=CHAPA[2])
            d.line((tx, ty + 15, tx + 15, ty + 15), fill=CHAPA[2])
            for _ in range(3):
                d.point((tx + r.randrange(2, 14), ty + r.randrange(2, 14)), fill=tint(tone, r.choice((0.9, 1.08))))
            if r.random() < 0.12:
                x, y = tx + r.randrange(3, 9), ty + r.randrange(3, 9)
                d.line((x, y, x + 3, y + 3), fill=tint(tone, 0.84))
    return im


def fine_frente(seed):
    """A room's back wall, face on: pale plaster, a rail along its top and a skirting board at its foot."""
    im = speckled((240, 230, 206, 255), [(232, 220, 194, 255), (246, 238, 218, 255)], 900 + seed, 3)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, SIZE, 2), fill=(206, 190, 160, 255))
    d.line((0, 3, SIZE, 3), fill=(180, 160, 132, 255))
    d.line((0, 4, SIZE, 4), fill=(250, 244, 226, 255))
    d.rectangle((0, 24, SIZE, 30), fill=(176, 130, 92, 255))
    d.line((0, 24, SIZE, 24), fill=(210, 166, 122, 255))
    d.line((0, 25, SIZE, 25), fill=(192, 146, 104, 255))
    d.line((0, 30, SIZE, 30), fill=(140, 98, 70, 255))
    d.line((0, 31, SIZE, 31), fill=WOOD_INK)
    d.line((0, 23, SIZE, 23), fill=(216, 204, 178, 255))
    return im


def earth_face(x, y, seed=0):
    """The colour of a bank's earth at (x, y): uneven strata, a broken dark seam under each, a few stones."""
    wave = (0, 0, 1, 1, 1, 0, 0, -1, -1, 0, 0, 1, 0, 0, -1, 0)[(x // 2 + seed * 5) % 16]
    band, row = (y + wave) % 11, (y + wave) // 11
    shift = x + row * 7 + seed * 3
    if band == 10:
        return EARTH[2] if shift % 9 > 1 else EARTH[0]
    if band == 0:
        return EARTH[1] if shift % 7 > 2 else EARTH[0]
    stone = (shift % 19, band)
    if stone in ((4, 4), (5, 4), (4, 5), (5, 5), (12, 7), (13, 7)):
        return EARTH[2]
    if stone in ((4, 3), (5, 3), (12, 6), (13, 6)):
        return EARTH[1]
    return EARTH[0]


def fine_talud(seed):
    im = Image.new("RGBA", (SIZE, SIZE))
    px = im.load()
    for y in range(SIZE):
        for x in range(SIZE):
            px[x, y] = earth_face(x, y, seed)
    return im


def fine_talud_edge(kind):
    im = fine_talud(0)
    d = ImageDraw.Draw(im)
    last = SIZE - 1
    if kind in ("rows", "outer"):
        d.line((0, last, last, last), fill=EARTH[3])
    if kind in ("columns", "outer"):
        d.line((0, 0, 0, last), fill=EARTH[3])
        d.line((last, 0, last, last), fill=EARTH[3])
    return im


def fine_shaded(name):
    """Edge pieces for a floor: whole tiles, darker under the wall above them."""
    def edge(kind):
        im = tiles(name)[0]
        if kind in ("rows", "outer"):
            shade = Image.new("RGBA", (SIZE, SIZE), CLEAR)
            d = ImageDraw.Draw(shade)
            d.rectangle((0, 0, SIZE, 2), fill=(20, 22, 40, 120))
            d.rectangle((0, 3, SIZE, 4), fill=(20, 22, 40, 70))
            d.line((0, 5, SIZE, 5), fill=(20, 22, 40, 30))
            im.alpha_composite(shade)
        return im
    return edge


FINE.update({"platform": fine_platform, "colour": fine_colour, "boards": fine_boards, "tarima": fine_tarima, "chapa": fine_chapa,
    "frente": fine_frente, "talud": fine_talud,
    "pared": lambda seed: speckled(PARED_TOP[0], [PARED_TOP[1], PARED_TOP[2]], 950 + seed, 2),
    "muro": lambda seed: speckled(MURO_TOP[0], [MURO_TOP[1], MURO_TOP[2], MURO_TOP[1]], 960 + seed, 3)})
## A wall's top face where it meets the floor: lit line, cap, shade, from the floor inwards.
CAPS = {"pared": [(250, 244, 226, 255), (236, 224, 198, 255), (206, 190, 160, 255)],
    "muro": [(150, 156, 184, 255), (112, 116, 146, 255), (74, 76, 104, 255)]}
CAP_WIDE = 6


def fine_wall_edge(name, face):
    """Edge pieces for a wall seen from above: where floor lies beside or above it, a pale cap along that side, so
    a room reads as a box; where floor lies below it, the wall's own face."""
    lit, cap, shade = CAPS[name]

    def tone(depth):
        return INK if depth == 0 else lit if depth == 1 else shade if depth == CAP_WIDE - 1 else cap

    def edge(kind):
        im = tiles(name)[0]
        px = im.load()
        half, last = SIZE // 2, SIZE - 1
        for y in range(SIZE):
            for x in range(SIZE):
                side = min(x, last - x)
                if kind == "inner":
                    far = max(side, min(y, last - y))
                    if far < CAP_WIDE:
                        px[x, y] = tone(far)
                    continue
                if kind in ("rows", "outer") and y >= half:
                    px[x, y] = face(x // K, S // 2 + (y - half) // K)
                    if kind == "outer" and side == 0:
                        px[x, y] = INK
                    continue
                depths = []
                if kind in ("rows", "outer") and y < CAP_WIDE:
                    depths.append(y)
                if kind in ("columns", "outer") and side < CAP_WIDE:
                    depths.append(side)
                if depths:
                    px[x, y] = tone(min(depths))
        return im
    return edge


FINE_EDGES = {"tall": fine_tall_edge, "wheat": fine_wheat_edge, "seto": fine_seto_edge, "risco": fine_risco_edge, "pared": fine_wall_edge("pared", pared_face), "muro": fine_wall_edge("muro", muro_face),
    "talud": fine_talud_edge, "tarima": fine_shaded("tarima"), "chapa": fine_shaded("chapa"), "frente": lambda kind: fine_frente(0)}


def edged(name, kind):
    """One edge piece of a terrain at the world's size."""
    if K > 1 and name in FINE_EDGES:
        return FINE_EDGES[name](kind)
    if name in OWN_EDGES:
        return grown(OWN_EDGES[name](kind), smooth=False)
    inset, radius, _ = EDGES[name]
    rim = rims(name)
    fill = tiles(name)[0]
    out = Image.new("RGBA", (SIZE, SIZE), CLEAR)
    half, last = SIZE // 2, SIZE - 1
    for y in range(SIZE):
        for x in range(SIZE):
            qx, qy = (x if x < half else last - x), (y if y < half else last - y)
            d = math.floor(depth(kind, qx, qy, inset * K, radius * K))
            if name == "water":
                if kind == "rows":
                    d -= shore(x)
                elif kind == "columns":
                    d -= shore(y)
            if d < 0:
                continue
            out.putpixel((x, y), rim[d] if d < len(rim) else fill.getpixel((x, y)))
    return out


def ground():
    sheet = Image.new("RGBA", (8 * SIZE, len(TERRAINS) * SIZE), CLEAR)
    for row, name in enumerate(TERRAINS):
        for i, im in enumerate(tiles(name)):
            sheet.paste(im, (i * SIZE, row * SIZE))
        if name != "grass":
            for i, kind in enumerate(["outer", "rows", "columns", "inner"]):
                sheet.paste(edged(name, kind), ((4 + i) * SIZE, row * SIZE))
    return sheet


def outlined(im, colour=INK):
    """`im` with a 1 px outline round its opaque pixels."""
    out = im.copy()
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            if px[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < im.width and 0 <= ny < im.height and px[nx, ny][3] == 255:
                    out.putpixel((x, y), colour)
                    break
    return out


WOOD = [(150, 116, 88, 255), (124, 92, 70, 255), (96, 68, 54, 255)]


def fence():
    """Sixteen fence tiles: bit 1 joins left, 2 right, 4 up, 8 down."""
    sheet = Image.new("RGBA", (16 * S, S), CLEAR)
    for mask in range(16):
        im = Image.new("RGBA", (S, S), CLEAR)
        d = ImageDraw.Draw(im)
        for bit, box in ((1, (0, 0, 7, 0)), (2, (8, 0, 15, 0))):
            if mask & bit:
                for y in (5, 10):
                    d.line((box[0], y, box[2], y), fill=WOOD[0])
                    d.line((box[0], y + 1, box[2], y + 1), fill=WOOD[2])
        if mask & 4:
            d.rectangle((7, 0, 8, 6), fill=WOOD[1])
        if mask & 8:
            d.rectangle((7, 9, 8, 15), fill=WOOD[1])
        d.rectangle((6, 2, 9, 13), fill=WOOD[1])
        d.line((6, 2, 6, 13), fill=WOOD[0])
        d.line((6, 2, 9, 2), fill=WOOD[0])
        d.line((9, 3, 9, 13), fill=WOOD[2])
        im = outlined(im, WOOD_INK)
        ImageDraw.Draw(im).line((6, 15, 11, 15), fill=SHADOW)
        sheet.paste(im, (mask * S, 0))
    return sheet


def hay():
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((1, 3, 14, 13), 3, fill=(228, 190, 86, 255))
    d.line((3, 4, 12, 4), fill=(246, 220, 130, 255))
    for y in (7, 10):
        d.line((2, y, 13, y), fill=(184, 142, 56, 255))
    for x in (5, 10):
        d.line((x, 4, x, 12), fill=(150, 104, 60, 255))
    im = outlined(im, WOOD_INK)
    ImageDraw.Draw(im).line((2, 15, 14, 15), fill=SHADOW)
    return im


def sign():
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((7, 9, 8, 14), fill=WOOD[2])
    d.rectangle((2, 2, 13, 9), fill=WOOD[0])
    d.line((2, 9, 13, 9), fill=WOOD[1])
    for y in (4, 6):
        d.line((4, y, 11, y), fill=WOOD_INK)
    im = outlined(im, WOOD_INK)
    ImageDraw.Draw(im).line((5, 15, 11, 15), fill=SHADOW)
    return im


def bench():
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((1, 4, 14, 6), fill=WOOD[0])
    d.rectangle((1, 8, 14, 10), fill=WOOD[1])
    d.line((1, 4, 14, 4), fill=(176, 142, 110, 255))
    for x in (2, 12):
        d.rectangle((x, 7, x + 1, 13), fill=(70, 74, 94, 255))
    im = outlined(im, WOOD_INK)
    ImageDraw.Draw(im).line((2, 15, 14, 15), fill=SHADOW)
    return im


def lamp():
    im = Image.new("RGBA", (S, 2 * S), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((7, 9, 8, 28), fill=(84, 88, 108, 255))
    d.line((7, 9, 7, 28), fill=(126, 130, 150, 255))
    d.rectangle((5, 27, 10, 29), fill=(70, 74, 94, 255))
    d.rectangle((4, 2, 11, 8), fill=(250, 236, 160, 255))
    d.rectangle((6, 4, 9, 6), fill=(255, 252, 224, 255))
    d.line((3, 1, 12, 1), fill=(70, 74, 94, 255))
    d.line((5, 0, 10, 0), fill=(70, 74, 94, 255))
    im = outlined(im)
    ImageDraw.Draw(im).line((4, 31, 12, 31), fill=SHADOW)
    return im


def fountain():
    im = Image.new("RGBA", (S, 24), CLEAR)
    d = ImageDraw.Draw(im)
    d.ellipse((0, 10, 15, 22), fill=(200, 202, 212, 255))
    d.ellipse((2, 11, 13, 19), fill=(60, 140, 208, 255))
    d.arc((2, 11, 13, 19), 200, 340, fill=(120, 190, 232, 255))
    d.rectangle((7, 5, 8, 15), fill=(170, 172, 188, 255))
    d.ellipse((5, 3, 10, 7), fill=(220, 222, 232, 255))
    for x, y in ((4, 2), (11, 2), (3, 6), (12, 6), (7, 0), (8, 1)):
        im.putpixel((x, y), (200, 232, 250, 255))
    d.arc((0, 10, 15, 22), 20, 160, fill=(140, 142, 162, 255))
    return outlined(im)

KING = (
    "......LLL.....",
    ".....LLLLS....",
    ".....LLDLS....",
    "....SLLLLSS...",
    "......LSS...G.",
    "....LLLLSS..L.",
    "...LLLLLSSSLL.",
    "...LLLDLSSSL..",
    "...LLLDLSSS...",
    "...LLLDLSSD...",
    "...LLLDLSSD...",
    "...LLLDLSSD...",
    "..LLLLDLSSDD..",
    "..LLLLLSSSDD..",
)


def statue():
    """A stone king in a cloak on a tall pedestal, as in a town's main square."""
    im = Image.new("RGBA", (22, 46), CLEAR)
    d = ImageDraw.Draw(im)
    stone, lit, dark = (206, 208, 220, 255), (240, 240, 246, 255), (146, 150, 176, 255)
    d.rectangle((2, 41, 19, 44), fill=dark)
    d.rectangle((3, 38, 18, 41), fill=stone)
    d.rectangle((5, 24, 16, 38), fill=stone)
    d.rectangle((5, 24, 8, 38), fill=lit)
    d.rectangle((15, 24, 16, 38), fill=dark)
    d.rectangle((9, 28, 12, 34), fill=dark)
    d.rectangle((4, 21, 17, 24), fill=lit)
    d.line((4, 24, 17, 24), fill=dark)
    tones = {"L": lit, "S": stone, "D": dark, "G": (236, 200, 96, 255)}
    for y, row in enumerate(KING):
        for x, c in enumerate(row):
            if c in tones:
                im.putpixel((x + 4, y + 7), tones[c])
    im = outlined(im)
    ImageDraw.Draw(im).line((3, 45, 18, 45), fill=SHADOW)
    return im


BUST = (
    "........DDDDD.........",
    "......DDMMMMMDD.......",
    ".....DMMLLLMMMMD......",
    "....DMMLLLLMMMMMD.....",
    "....DMLLLLMMMMMMD.....",
    "...DMMLLSSSSMMMMD.....",
    "...DMMLSSSSSSMMDD.....",
    "...DMMSSDSSDSSMD......",
    "...DMMSSSSSSSSMD......",
    "....DMSSSSMSSSD.......",
    "....DMMSSSSSSMD.......",
    ".....DMMSMMSMD........",
    "......DMSSSSD.........",
    "......DMSSSMD.........",
    ".....DDMSSSMDD........",
    "...DDMMMSSSMMMDD......",
    "..DMMLLMMSSMMMMMD.....",
    ".DMLLLLMMMMMMMMMMD....",
    ".DMLLLMMMMMMMMMMDD....",
    "DMMLLMMMMMMMMMMMMDD...",
    "DMMLMMMMMMMMMMMMMDD...",
    "DMMMMMMMMMMMMMMMDDD...",
)


def bust():
    """The roundabout's sculpture: a woman's head and shoulders in green bronze on a low block of stone."""
    im = Image.new("RGBA", (30, 40), CLEAR)
    d = ImageDraw.Draw(im)
    stone, lit, dark = (206, 208, 220, 255), (240, 240, 246, 255), (146, 150, 176, 255)
    d.rectangle((3, 26, 26, 36), fill=stone)
    d.rectangle((3, 26, 26, 27), fill=lit)
    d.rectangle((3, 28, 5, 36), fill=lit)
    d.rectangle((23, 28, 26, 36), fill=dark)
    d.rectangle((10, 30, 19, 32), fill=dark)
    d.rectangle((1, 36, 28, 38), fill=dark)
    d.line((1, 36, 28, 36), fill=stone)
    tones = {"L": (150, 214, 180, 255), "M": (84, 156, 136, 255), "S": (116, 186, 158, 255), "D": (44, 96, 96, 255)}
    for y, row in enumerate(BUST):
        for x, c in enumerate(row):
            if c in tones:
                im.putpixel((x + 5, y + 4), tones[c])
    im = outlined(im)
    ImageDraw.Draw(im).line((2, 39, 27, 39), fill=SHADOW)
    return im


def cedar():
    """A tall dark conifer in tiers, the kind that shades a Castilian square."""
    im = Image.new("RGBA", (28, 46), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((12, 36, 15, 44), fill=WOOD[2])
    d.line((12, 36, 12, 44), fill=WOOD[1])
    deep, mid, lit = (30, 98, 88, 255), (48, 136, 106, 255), (96, 180, 130, 255)
    for top, half in ((2, 5), (10, 8), (19, 11), (28, 13)):
        d.polygon(((14 - half, top + 11), (13, top), (14, top), (13 + half, top + 11)), fill=mid)
        d.polygon(((14 - half, top + 11), (13, top), (13, top + 11)), fill=lit)
        d.line((14 - half, top + 11, 13 + half, top + 11), fill=deep)
        d.line((14 - half + 2, top + 10, 13 + half - 2, top + 10), fill=deep)
    im = outlined(im)
    ImageDraw.Draw(im).line((8, 45, 19, 45), fill=SHADOW)
    return im


def poplar():
    """A slim tall poplar, the kind that lines a riverside walk."""
    im = Image.new("RGBA", (16, 46), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((7, 36, 8, 44), fill=WOOD[2])
    deep, mid, lit = LEAF[2], LEAF[0], LEAF[1]
    d.ellipse((3, 1, 12, 38), fill=mid)
    d.ellipse((4, 2, 8, 30), fill=lit)
    for y in range(8, 36, 6):
        d.line((9, y, 11, y + 2), fill=deep)
        d.point((5, y + 3), fill=mid)
    im = outlined(im)
    ImageDraw.Draw(im).line((4, 45, 11, 45), fill=SHADOW)
    return im


def olive():
    """A small olive tree: a twisted trunk under a round grey-green crown."""
    im = Image.new("RGBA", (22, 28), CLEAR)
    d = ImageDraw.Draw(im)
    d.polygon(((9, 26), (12, 26), (12, 16), (10, 13), (9, 17)), fill=WOOD[1])
    d.line((9, 17, 9, 26), fill=WOOD[0])
    d.ellipse((1, 1, 20, 16), fill=(120, 150, 116, 255))
    d.ellipse((3, 2, 14, 10), fill=(160, 186, 150, 255))
    d.arc((1, 1, 20, 16), 20, 160, fill=(84, 114, 92, 255))
    rng = random.Random(7)
    for _ in range(16):
        x, y = rng.randrange(3, 19), rng.randrange(3, 14)
        if im.getpixel((x, y))[3]:
            im.putpixel((x, y), (92, 124, 98, 255) if rng.random() < 0.6 else (190, 208, 176, 255))
    im = outlined(im)
    ImageDraw.Draw(im).line((6, 27, 15, 27), fill=SHADOW)
    return im


def court():
    """A fenced sports court seen from above, six tiles by three."""
    w, h = 6 * S, 3 * S
    im = Image.new("RGBA", (w, h), (216, 124, 100, 255))
    px = im.load()
    green, line, rail, post = (104, 186, 136, 255), (240, 236, 224, 255), (150, 158, 170, 255), (92, 98, 112, 255)
    for y in range(8, h - 8):
        for x in range(10, w - 10):
            px[x, y] = green
    def box(x0, y0, x1, y1):
        for x in range(x0, x1 + 1):
            px[x, y0] = px[x, y1] = line
        for y in range(y0, y1 + 1):
            px[x0, y] = px[x1, y] = line
    box(10, 8, w - 11, h - 9)
    for y in range(8, h - 8):
        px[w // 2, y] = line
    cy = h // 2
    for x in range(w):
        for y in range(h):
            d = ((x - w // 2) ** 2 + (y - cy) ** 2) ** 0.5
            if 5.5 <= d < 6.5:
                px[x, y] = line
    for x0, x1 in ((10, 24), (w - 25, w - 11)):
        box(x0, cy - 7, x1, cy + 7)
    for gx in (5, w - 8):
        for y in range(cy - 4, cy + 5):
            px[gx, y] = px[gx + 2, y] = line
        for x in range(gx, gx + 3):
            px[x, cy - 4] = px[x, cy + 4] = line
    for x in range(w):
        for y in (1, h - 2):
            px[x, y] = post if x % 8 == 0 else rail
    for y in range(h):
        for x in (1, w - 2):
            px[x, y] = post if y % 8 == 0 else rail
    for x in range(w):
        px[x, 0] = px[x, h - 1] = INK
    for y in range(h):
        px[0, y] = px[w - 1, y] = INK
    return im


def steps():
    """A round stepped seat in granite seen from above, three tiles across."""
    w = 3 * S
    im = Image.new("RGBA", (w, w), CLEAR)
    for i in range(9):
        im.paste(fills("pavement")[i % 4], (i % 3 * S, i // 3 * S))
    px = im.load()
    tones = [(150, 152, 170, 255), (226, 226, 232, 255), (198, 200, 210, 255), (232, 232, 238, 255), (204, 206, 216, 255), (238, 238, 242, 255)]
    for y in range(w):
        for x in range(w):
            d = math.hypot(x - w / 2 + 0.5, (y - w / 2 + 0.5) * 1.15)
            if d < 23:
                ring = min(5, int((23 - d) / 4))
                px[x, y] = tones[ring] if (23 - d) % 4 >= 1 or ring == 0 else (160, 162, 178, 255)
    return im


def stand():
    """The shadow under a creature in a fight."""
    im = Image.new("RGBA", (64, 20), CLEAR)
    ImageDraw.Draw(im).ellipse((2, 4, 61, 17), fill=(20, 24, 50, 90))
    return im


def crown(im, box, bumps=True):
    """A round crown of leaves in `box`: lit at the top left, shaded at the bottom right, its rim scalloped."""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    mask = Image.new("L", im.size, 0)
    m = ImageDraw.Draw(mask)
    m.ellipse((x0 + 1, y0 + 1, x1 - 1, y1 - 1), fill=255)
    if bumps:
        n = max(6, (w + h) // 5)
        for i in range(n):
            a = 2 * math.pi * i / n
            cx, cy = x0 + w / 2 + math.cos(a) * (w / 2 - 3), y0 + h / 2 + math.sin(a) * (h / 2 - 3)
            m.ellipse((cx - 3, cy - 3, cx + 3, cy + 3), fill=255)
    px, mp = im.load(), mask.load()
    for y in range(im.height):
        for x in range(im.width):
            if not mp[x, y]:
                continue
            u, v = (x - x0) / max(1, w), (y - y0) / max(1, h)
            lit = math.hypot(u - 0.34, v - 0.3) < 0.2
            dark = u + v > 1.22 or math.hypot(u - 0.5, v - 0.5) > 0.47 and u + v > 0.9
            px[x, y] = LEAF[1] if lit else LEAF[2] if dark else LEAF[0]
    r = random.Random(w * 31 + h)
    for _ in range(w * h // 40):
        x, y = r.randrange(x0 + 3, x1 - 3), r.randrange(y0 + 3, y1 - 3)
        if mp[x, y] and mp[x + 1, y + 1] and px[x, y] == LEAF[0]:
            px[x, y] = LEAF[2]
            px[x + 1, y + 1 if r.random() < 0.5 else y] = LEAF[2]


def tree():
    """A tree with one round crown, two tiles square, its foot at the bottom."""
    im = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((13, 20, 18, 29), fill=TRUNK[0])
    d.rectangle((16, 20, 18, 29), fill=TRUNK[1])
    d.line((11, 29, 20, 29), fill=TRUNK[1])
    crown(im, (2, 1, 29, 25))
    im = outlined(im, LEAF[3])
    under = Image.new("RGBA", (32, 32), CLEAR)
    ImageDraw.Draw(under).ellipse((6, 26, 25, 31), fill=SHADOW)
    under.alpha_composite(im)
    return under


def bush():
    im = Image.new("RGBA", (S, S), CLEAR)
    crown(im, (1, 2, 14, 14), bumps=False)
    return outlined(im, LEAF[3])


def flowers():
    """Two patches of flowers, side by side: red and white, yellow and pink."""
    im = Image.new("RGBA", (2 * S, S), CLEAR)
    d = ImageDraw.Draw(im)
    for i, (a, b) in enumerate((((236, 88, 84, 255), (252, 250, 244, 255)), ((250, 206, 76, 255), (244, 150, 190, 255)))):
        for k, (x, y) in enumerate(((2, 2), (9, 1), (5, 7), (12, 8), (1, 11), (8, 12))):
            x += i * S
            petal = a if k % 2 == 0 else b
            d.line((x + 1, y + 3, x + 1, y + 4), fill=LEAF[2])
            d.rectangle((x, y + 1, x + 2, y + 1), fill=petal)
            d.rectangle((x + 1, y, x + 1, y + 2), fill=petal)
            d.point((x + 1, y + 1), fill=(250, 226, 120, 255) if petal != (250, 206, 76, 255) else (236, 124, 60, 255))
    return im


def rock():
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    d.polygon([(2, 13), (1, 9), (4, 4), (9, 3), (13, 6), (14, 13)], fill=(170, 166, 178, 255))
    d.polygon([(4, 5), (9, 4), (8, 8), (3, 9)], fill=(212, 210, 220, 255))
    d.polygon([(10, 8), (13, 7), (14, 13), (9, 13)], fill=(128, 124, 144, 255))
    im = outlined(im)
    ImageDraw.Draw(im).line((2, 15, 14, 15), fill=SHADOW)
    return im


def mailbox():
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((7, 9, 8, 14), fill=TRUNK[0])
    d.rectangle((4, 3, 11, 8), fill=(232, 96, 84, 255))
    d.line((4, 3, 11, 3), fill=(248, 150, 130, 255))
    d.line((11, 4, 11, 8), fill=(176, 62, 66, 255))
    d.line((6, 6, 9, 6), fill=INK)
    d.rectangle((12, 2, 12, 5), fill=(250, 220, 110, 255))
    im = outlined(im)
    ImageDraw.Draw(im).line((5, 15, 11, 15), fill=SHADOW)
    return im


def stairs():
    """Steps cut into a bank, a whole tile of them: on a `risco` or on the `talud` under it."""
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    stone = [(214, 208, 198, 255), (240, 236, 226, 255), (166, 158, 156, 255)]
    for y in (0, 4, 8, 12):
        d.rectangle((2, y, 13, y + 3), fill=stone[0])
        d.line((2, y, 13, y), fill=stone[1])
        d.line((2, y + 3, 13, y + 3), fill=stone[2])
    d.line((1, 0, 1, 15), fill=EARTH[3])
    d.line((14, 0, 14, 15), fill=EARTH[3])
    return im


def playground():
    """A play tower with a slide and a ladder on a pad of soft flooring."""
    im = Image.new("RGBA", (44, 42), CLEAR)
    d = ImageDraw.Draw(im)
    for i, x in enumerate(range(2, 42, 8)):
        for k, y in enumerate((30, 35)):
            d.rectangle((x, y, x + 7, y + 4), fill=RUBBER[(i + k) % 4])
    block(d, (14, 14, 27, 33), (214, 172, 122))
    d.rectangle((16, 22, 25, 33), fill=(120, 84, 62, 255))
    block(d, (14, 14, 27, 20), (96, 180, 130))
    d.polygon([(11, 14), (20, 3), (21, 3), (30, 14)], fill=(232, 96, 84, 255))
    d.line((11, 14, 20, 3), fill=(248, 150, 130, 255))
    d.line((12, 14, 29, 14), fill=(176, 62, 66, 255))
    d.polygon([(28, 20), (31, 20), (41, 34), (36, 34)], fill=(250, 206, 76, 255))
    d.line((31, 20, 41, 34), fill=(206, 150, 50, 255))
    d.line((28, 20, 36, 34), fill=(255, 236, 150, 255))
    for x in (6, 12):
        d.line((x, 20, x, 34), fill=(96, 160, 226, 255))
    for y in range(22, 34, 3):
        d.line((6, y, 12, y), fill=(96, 160, 226, 255))
    d.line((6, 20, 14, 20), fill=(96, 160, 226, 255))
    return outlined(im)


def reeds():
    """A clump of reeds and bulrushes, to stand in the water or on its bank."""
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    green, light, dark, head = LEAF[0], LEAF[1], LEAF[2], (134, 88, 54, 255)
    for x, top, lean, tone in ((1, 7, 0, dark), (2, 5, 1, green), (4, 2, 0, light), (5, 6, -1, dark), (6, 4, 0, green), (8, 1, 0, light),
            (9, 5, 1, dark), (10, 3, 0, green), (12, 2, 0, light), (13, 6, 1, green), (14, 8, 0, dark)):
        d.line((x, 14, x + lean, top), fill=tone)
    for x, y in ((4, 1), (8, 0), (12, 1)):
        d.rectangle((x, y, x + 1, y + 3), fill=head)
        im.putpixel((x, y), (176, 128, 84, 255))
    d.line((0, 15, 15, 15), fill=(232, 244, 250, 150))
    return im


def ledge():
    """A low bank across a tile: the ground above ends in a grass lip and drops an earth face to the south."""
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    d.line((0, 5, 15, 5), fill=GRASS[1])
    d.line((0, 6, 15, 6), fill=GRASS[2])
    d.line((0, 7, 15, 7), fill=GRASS_RIM)
    d.rectangle((0, 8, 15, 12), fill=EARTH[0])
    d.line((0, 8, 15, 8), fill=EARTH[1])
    for x in (2, 7, 11, 14):
        d.line((x, 9, x, 11 + x % 2), fill=EARTH[2])
    for x in (1, 5, 9, 13):
        im.putpixel((x, 7), GRASS[2])
        im.putpixel((x, 8), GRASS_RIM)
    d.line((0, 13, 15, 13), fill=EARTH[3])
    d.line((0, 14, 15, 14), fill=SHADOW)
    return im


RUST = [(176, 104, 62, 255), (140, 76, 50, 255), (206, 140, 84, 255)]
STEEL = [(150, 154, 168, 255), (112, 116, 134, 255), (196, 200, 210, 255)]
TEAL = [(88, 148, 150, 255), (60, 110, 118, 255), (132, 188, 184, 255)]
RUBBER_BLACK = [(52, 52, 66, 255), (34, 34, 46, 255), (84, 84, 100, 255)]


def tyre(d, x, y, w=9, h=6):
    d.ellipse((x, y, x + w, y + h), fill=RUBBER_BLACK[0])
    d.arc((x, y, x + w, y + h), 180, 320, fill=RUBBER_BLACK[2])
    d.ellipse((x + 3, y + 2, x + w - 3, y + h - 2), fill=RUBBER_BLACK[1])


def scrap():
    """A heap of scrap taller than a person: a washing machine, a door, sheets, pipes and tyres."""
    im = Image.new("RGBA", (30, 28), CLEAR)
    d = ImageDraw.Draw(im)
    d.polygon([(2, 25), (6, 14), (12, 7), (19, 5), (24, 12), (28, 25)], fill=RUST[1])
    d.polygon([(4, 24), (9, 12), (15, 10), (13, 24)], fill=RUST[0])
    d.line((9, 12, 15, 10), fill=RUST[2])
    for x in (7, 9, 11):
        d.line((x, 15, x - 1, 23), fill=RUST[1])
    d.polygon([(15, 3), (22, 5), (20, 14), (13, 12)], fill=TEAL[0])
    d.line((15, 3, 22, 5), fill=TEAL[2])
    d.rectangle((16, 7, 18, 10), fill=TEAL[1])
    d.rectangle((16, 13, 25, 22), fill=STEEL[2])
    d.line((16, 13, 25, 13), fill=(236, 238, 244, 255))
    d.line((25, 14, 25, 22), fill=STEEL[0])
    d.ellipse((18, 15, 23, 20), fill=STEEL[1])
    d.ellipse((19, 16, 22, 19), fill=(70, 110, 150, 255))
    d.line((5, 9, 13, 17), fill=STEEL[0], width=2)
    d.line((5, 8, 12, 15), fill=STEEL[2])
    tyre(d, 2, 19)
    tyre(d, 20, 20, 8, 5)
    d.rectangle((12, 22, 17, 25), fill=RUST[2])
    d.line((12, 25, 17, 25), fill=RUST[1])
    im = outlined(im)
    ImageDraw.Draw(im).line((3, 27, 27, 27), fill=SHADOW)
    return im


def junk():
    """A small pile: a tyre against a dented box and a bent pipe."""
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    d.polygon([(6, 4), (13, 5), (13, 13), (5, 13)], fill=RUST[0])
    d.line((6, 4, 13, 5), fill=RUST[2])
    d.line((9, 6, 9, 12), fill=RUST[1])
    d.line((3, 5, 7, 9), fill=STEEL[0])
    d.line((3, 4, 4, 5), fill=STEEL[2])
    tyre(d, 1, 8, 8, 5)
    im = outlined(im)
    ImageDraw.Draw(im).line((2, 15, 13, 15), fill=SHADOW)
    return im


def drum():
    """An oil drum on end, its paint going to rust."""
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((3, 4, 12, 13), fill=TEAL[0])
    d.rectangle((3, 4, 4, 13), fill=TEAL[2])
    d.rectangle((11, 4, 12, 13), fill=TEAL[1])
    d.ellipse((3, 2, 12, 6), fill=TEAL[2])
    d.ellipse((5, 3, 10, 5), fill=TEAL[1])
    for y in (8, 11):
        d.line((3, y, 12, y), fill=TEAL[1])
    d.rectangle((6, 9, 8, 10), fill=RUST[0])
    d.point((9, 12), fill=RUST[1])
    im = outlined(im)
    ImageDraw.Draw(im).line((3, 15, 12, 15), fill=SHADOW)
    return im


def pillar():
    """A pillar of the scrap cathedral: drums and tins stacked and welded, wider at the foot and the head."""
    im = Image.new("RGBA", (S, 36), CLEAR)
    d = ImageDraw.Draw(im)
    tones = [TEAL, RUST, STEEL, RUST, TEAL]
    d.rectangle((2, 1, 13, 4), fill=STEEL[0])
    d.line((2, 1, 13, 1), fill=STEEL[2])
    for i, tone in enumerate(tones):
        y = 5 + i * 5
        d.rectangle((4, y, 11, y + 4), fill=tone[0])
        d.rectangle((4, y, 5, y + 4), fill=tone[2])
        d.rectangle((10, y, 11, y + 4), fill=tone[1])
        d.line((4, y + 4, 11, y + 4), fill=tone[1])
    d.rectangle((2, 30, 13, 33), fill=STEEL[0])
    d.line((2, 30, 13, 30), fill=STEEL[2])
    d.line((2, 33, 13, 33), fill=STEEL[1])
    im = outlined(im)
    ImageDraw.Draw(im).line((2, 35, 13, 35), fill=SHADOW)
    return im


def window():
    """A window of the scrap cathedral, to hang on its wall: bottle ends set in a pointed frame."""
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    d.polygon([(4, 14), (4, 6), (7, 2), (8, 2), (11, 6), (11, 14)], fill=(30, 32, 50, 255))
    glass = [(110, 196, 120, 255), (232, 176, 72, 255), (96, 168, 226, 255), (214, 96, 80, 255)]
    for i, (x, y) in enumerate(((7, 4), (5, 7), (8, 7), (5, 10), (8, 10), (7, 13))):
        d.rectangle((x, y, x + 1, y + 1), fill=glass[i % 4])
        im.putpixel((x, y), tuple(min(255, v + 50) for v in glass[i % 4][:3]) + (255,))
    return outlined(im, STEEL[1])


def counter():
    """A length of shop counter: a pale top and a panelled front. Tiles side by side make one long counter."""
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 2, 15, 7), fill=(226, 196, 150, 255))
    d.line((0, 2, 15, 2), fill=(244, 222, 180, 255))
    d.line((0, 7, 15, 7), fill=(176, 136, 96, 255))
    d.rectangle((0, 8, 15, 13), fill=(150, 104, 70, 255))
    d.rectangle((2, 9, 13, 12), fill=(170, 122, 82, 255))
    d.line((0, 14, 15, 14), fill=WOOD_INK)
    d.line((0, 1, 15, 1), fill=WOOD_INK)
    d.line((0, 15, 15, 15), fill=SHADOW)
    return im


def chair():
    """A block-in of a tall swivel chair, for tools/art/buildings.py to draw over."""
    im = Image.new("RGBA", (16, 26), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((3, 1, 12, 15), fill=(52, 52, 66, 255))
    d.rectangle((3, 1, 4, 15), fill=(214, 60, 70, 255))
    d.rectangle((11, 1, 12, 15), fill=(214, 60, 70, 255))
    d.rectangle((2, 15, 13, 19), fill=(70, 70, 88, 255))
    d.rectangle((7, 20, 8, 22), fill=(120, 126, 146, 255))
    d.rectangle((3, 23, 12, 24), fill=(60, 60, 78, 255))
    return im


def bed():
    """A single bed seen from its foot: a wooden headboard, a pillow and a quilt."""
    im = Image.new("RGBA", (S, 30), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((1, 1, 14, 7), fill=WOOD[1])
    d.line((1, 1, 14, 1), fill=WOOD[0])
    d.rectangle((1, 8, 14, 27), fill=(240, 240, 244, 255))
    d.rounded_rectangle((3, 8, 12, 12), 1, fill=(255, 255, 255, 255))
    d.line((3, 12, 12, 12), fill=(204, 208, 222, 255))
    d.rectangle((1, 14, 14, 26), fill=(60, 150, 150, 255))
    d.line((1, 14, 14, 14), fill=(120, 200, 196, 255))
    for y in (18, 22):
        d.line((1, y, 14, y), fill=(44, 118, 124, 255))
    for x in (5, 10):
        d.line((x, 15, x, 26), fill=(44, 118, 124, 255))
    d.rectangle((1, 27, 14, 28), fill=WOOD[2])
    im = outlined(im, WOOD_INK)
    ImageDraw.Draw(im).line((2, 29, 13, 29), fill=SHADOW)
    return im


def loom():
    """An upright loom: a wooden frame, the warp's threads, and the cloth woven so far wound at its foot."""
    im = Image.new("RGBA", (30, 34), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((2, 2, 4, 31), fill=WOOD[1])
    d.rectangle((25, 2, 27, 31), fill=WOOD[1])
    d.line((2, 2, 2, 31), fill=WOOD[0])
    d.line((25, 2, 25, 31), fill=WOOD[0])
    d.rectangle((1, 2, 28, 4), fill=WOOD[0])
    d.line((1, 4, 28, 4), fill=WOOD[2])
    for x in range(6, 24, 2):
        d.line((x, 5, x, 21), fill=(244, 236, 214, 255))
        d.line((x + 1, 5, x + 1, 21), fill=(206, 196, 170, 255))
    d.rectangle((5, 12, 24, 13), fill=WOOD[2])
    for y, tone in ((18, (236, 196, 80, 255)), (19, (150, 96, 170, 255)), (20, (236, 196, 80, 255)), (21, (104, 62, 160, 255)),
            (22, (236, 196, 80, 255)), (23, (150, 96, 170, 255))):
        d.line((5, y, 24, y), fill=tone)
    d.rectangle((1, 24, 28, 27), fill=WOOD[0])
    d.line((1, 27, 28, 27), fill=WOOD[2])
    d.rectangle((6, 25, 23, 26), fill=(214, 172, 70, 255))
    d.rectangle((1, 30, 6, 32), fill=WOOD[2])
    d.rectangle((23, 30, 28, 32), fill=WOOD[2])
    im = outlined(im, WOOD_INK)
    ImageDraw.Draw(im).line((2, 33, 27, 33), fill=SHADOW)
    return im


def block(d, box, colour, top=0):
    """A box front in three tones of `colour`; `top` rows of it are its lit upper face."""
    x0, y0, x1, y1 = box
    mid = tuple(colour[:3]) + (255,)
    lit = tuple(min(255, v + 34) for v in colour[:3]) + (255,)
    dark = tuple(round(v * 0.76) for v in colour[:3]) + (255,)
    d.rectangle(box, fill=mid)
    if top:
        d.rectangle((x0, y0, x1, y0 + top - 1), fill=lit)
        d.line((x0, y0 + top, x1, y0 + top), fill=dark)
    else:
        d.line((x0, y0, x1, y0), fill=lit)
    d.line((x1, y0 + 1, x1, y1), fill=dark)
    d.line((x0, y1, x1, y1), fill=dark)

GOODS = [(236, 96, 84, 255), (250, 206, 76, 255), (104, 180, 110, 255), (96, 160, 226, 255), (244, 240, 230, 255), (232, 140, 60, 255)]
PALE_WOOD, DARK_WOOD = (214, 172, 122), (150, 104, 74)


def shelves(wide, tall, wood, rows, seed, kind="goods"):
    """A unit of shelves seen from the front, full of goods, books or spools."""
    im = Image.new("RGBA", (wide, tall), CLEAR)
    d = ImageDraw.Draw(im)
    block(d, (1, 1, wide - 2, tall - 3), wood, 2)
    r = random.Random(seed)
    step = (tall - 7) // rows
    for row in range(rows):
        y0 = 4 + row * step
        d.rectangle((3, y0, wide - 4, y0 + step - 2), fill=tuple(round(v * 0.5) for v in wood) + (255,))
        x = 3
        while x < wide - 5:
            w = 1 if kind == "books" else 2
            h = r.randrange(step - 4, step - 1) if kind != "spools" else step - 3
            colour = GOODS[r.randrange(len(GOODS))] if kind != "spools" else [(120, 72, 170, 255), (236, 196, 80, 255), (206, 70, 84, 255), (60, 150, 150, 255), (244, 236, 214, 255)][r.randrange(5)]
            d.rectangle((x, y0 + step - 2 - h, x + w, y0 + step - 2), fill=colour)
            if kind != "books":
                d.point((x, y0 + step - 2 - h), fill=(255, 255, 255, 255))
            x += w + (1 if kind == "books" and r.random() < 0.8 else 2) + (0 if kind == "books" else 0)
    im = outlined(im, WOOD_INK)
    ImageDraw.Draw(im).line((2, tall - 1, wide - 3, tall - 1), fill=SHADOW)
    return im


def furniture():
    """The rooms' furniture, each seen from the front like the counter and the loom."""
    made = {"estante": shelves(32, 34, PALE_WOOD, 3, 1), "libreria": shelves(28, 36, DARK_WOOD, 4, 2, "books"),
        "bobinas": shelves(30, 30, DARK_WOOD, 2, 3, "spools")}

    def canvas(w, h):
        im = Image.new("RGBA", (w, h), CLEAR)
        return im, ImageDraw.Draw(im)

    def done(im, ink=WOOD_INK):
        im = outlined(im, ink)
        ImageDraw.Draw(im).line((2, im.height - 1, im.width - 3, im.height - 1), fill=SHADOW)
        return im

    im, d = canvas(30, 22)
    teal = (72, 160, 160)
    block(d, (1, 2, 28, 12), teal, 2)
    block(d, (3, 11, 26, 17), (96, 184, 180), 2)
    d.line((14, 11, 14, 17), fill=(52, 120, 126, 255))
    block(d, (1, 8, 4, 18), teal, 2)
    block(d, (25, 8, 28, 18), teal, 2)
    for x in (6, 19):
        d.rectangle((x, 7, x + 4, 11), fill=(236, 196, 80, 255))
        d.line((x, 11, x + 4, 11), fill=(190, 146, 52, 255))
    d.rectangle((3, 19, 4, 20), fill=WOOD[2])
    d.rectangle((25, 19, 26, 20), fill=WOOD[2])
    made["sofa"] = done(im, INK)

    im, d = canvas(30, 24)
    block(d, (1, 5, 6, 16), DARK_WOOD, 2)
    block(d, (23, 5, 28, 16), DARK_WOOD, 2)
    d.rectangle((7, 14, 8, 21), fill=WOOD[2])
    d.rectangle((21, 14, 22, 21), fill=WOOD[2])
    d.rectangle((5, 6, 24, 13), fill=(250, 248, 240, 255))
    for y in range(6, 14, 2):
        for x in range(5 + (y % 4), 25, 4):
            d.rectangle((x, y, min(x + 1, 24), y + 1), fill=(232, 96, 84, 255))
    d.line((5, 14, 24, 14), fill=(196, 190, 180, 255))
    d.rectangle((12, 4, 17, 7), fill=(150, 104, 74, 255))
    for x, colour in ((12, GOODS[0]), (14, GOODS[1]), (16, GOODS[5])):
        d.rectangle((x, 2, x + 1, 4), fill=colour)
    made["mesa"] = done(im)

    im, d = canvas(32, 24)
    block(d, (1, 1, 30, 7), (244, 244, 248))
    for x in range(1, 30, 5):
        d.line((x, 1, x, 7), fill=(206, 210, 224, 255))
    d.line((1, 4, 30, 4), fill=(206, 210, 224, 255))
    block(d, (1, 8, 30, 21), (240, 228, 200), 3)
    for x in (2, 12, 22):
        d.rectangle((x, 13, x + 7, 20), outline=(196, 176, 140, 255))
        d.point((x + 6, 16), fill=WOOD[2])
    d.rectangle((3, 8, 10, 10), fill=(170, 176, 194, 255))
    d.line((6, 6, 6, 8), fill=(120, 126, 146, 255))
    d.rectangle((19, 8, 28, 10), fill=(60, 60, 78, 255))
    d.rectangle((22, 5, 26, 8), fill=(214, 70, 70, 255))
    d.line((21, 5, 27, 5), fill=(150, 44, 54, 255))
    made["cocina"] = done(im, INK)

    im, d = canvas(26, 28)
    block(d, (1, 14, 24, 25), DARK_WOOD, 2)
    d.line((12, 17, 12, 25), fill=WOOD[2])
    d.point((10, 20), fill=(250, 220, 110, 255))
    d.point((14, 20), fill=(250, 220, 110, 255))
    block(d, (4, 1, 19, 13), (92, 96, 116), 0)
    d.rectangle((6, 3, 15, 11), fill=(96, 160, 226, 255))
    d.line((7, 6, 9, 4), fill=(190, 226, 250, 255))
    d.rectangle((17, 4, 17, 5), fill=(236, 96, 84, 255))
    d.rectangle((20, 11, 23, 13), fill=(60, 60, 78, 255))
    made["tele"] = done(im, INK)

    im, d = canvas(14, 18)
    block(d, (4, 11, 9, 16), (206, 120, 84), 2)
    crown(im, (0, 0, 13, 12), bumps=False)
    made["planta"] = done(im, LEAF[3])

    im, d = canvas(16, 28)
    block(d, (1, 1, 14, 25), (236, 238, 244), 3)
    d.rectangle((3, 5, 12, 23), fill=(150, 210, 240, 255))
    for i, y in enumerate((10, 16, 22)):
        d.line((3, y, 12, y), fill=(196, 200, 214, 255))
        for k, x in enumerate(range(4, 12, 3)):
            d.rectangle((x, y - 4, x + 1, y - 1), fill=GOODS[(i * 3 + k) % len(GOODS)])
    d.line((4, 8, 6, 6), fill=(230, 246, 252, 255))
    d.line((13, 12, 13, 16), fill=(150, 154, 170, 255))
    made["nevera"] = done(im, INK)

    im, d = canvas(20, 20)
    for x, y, fruit in ((1, 9, GOODS[5]), (10, 9, GOODS[0]), (5, 1, GOODS[2])):
        block(d, (x, y + 2, x + 8, y + 8), PALE_WOOD)
        d.line((x, y + 5, x + 8, y + 5), fill=WOOD[2])
        for k in range(3):
            d.rectangle((x + 1 + k * 3, y, x + 2 + k * 3, y + 1), fill=fruit)
    made["cajas"] = done(im)

    im, d = canvas(30, 22)
    d.rectangle((3, 8, 4, 19), fill=(196, 200, 214, 255))
    d.rectangle((25, 8, 26, 19), fill=(196, 200, 214, 255))
    d.line((4, 15, 25, 15), fill=(150, 154, 170, 255))
    block(d, (1, 3, 28, 9), (214, 218, 230), 2)
    block(d, (4, 2, 25, 6), (140, 214, 186), 2)
    d.rectangle((19, 1, 22, 2), fill=(244, 244, 248, 255))
    made["camilla"] = done(im, INK)

    im, d = canvas(16, 26)
    block(d, (1, 5, 14, 23), (240, 242, 246), 2)
    d.rectangle((3, 9, 7, 21), fill=(170, 220, 240, 255))
    d.rectangle((9, 9, 12, 21), fill=(170, 220, 240, 255))
    for y in (13, 18):
        d.line((3, y, 12, y), fill=(206, 210, 224, 255))
        for k, x in enumerate((3, 6, 9, 11)):
            d.rectangle((x, y - 3, x + 1, y - 1), fill=GOODS[(k + y) % len(GOODS)])
    d.rectangle((6, 1, 9, 4), fill=(244, 250, 246, 255))
    d.rectangle((7, 1, 8, 4), fill=(60, 180, 140, 255))
    d.rectangle((6, 2, 9, 3), fill=(60, 180, 140, 255))
    made["botiquin"] = done(im, INK)

    im, d = canvas(32, 30)
    purple, gold = (104, 62, 160), (236, 196, 80, 255)
    d.rectangle((0, 1, 31, 2), fill=WOOD[1])
    block(d, (3, 3, 28, 25), purple)
    d.rectangle((4, 4, 27, 24), outline=gold)
    for cx, cy in ((10, 10), (21, 10), (10, 19), (21, 19)):
        d.polygon([(cx, cy - 3), (cx + 3, cy), (cx, cy + 3), (cx - 3, cy)], outline=gold)
    d.polygon([(15, 11), (19, 14), (15, 18), (12, 14)], fill=gold)
    d.point((15, 14), fill=tuple(purple) + (255,))
    for x in range(4, 28, 3):
        d.line((x, 26, x, 28), fill=gold)
    made["tapiz"] = done(im, INK)

    im, d = canvas(20, 18)
    for k, x in enumerate(range(3, 17, 3)):
        colour = [(120, 72, 170), (236, 196, 80), (206, 70, 84), (60, 150, 150), (244, 236, 214)][k % 5]
        block(d, (x, 1 + k % 2, x + 2, 9), colour)
    block(d, (1, 8, 18, 15), (206, 164, 110), 2)
    for x in range(3, 18, 3):
        d.line((x, 11, x, 14), fill=(160, 120, 80, 255))
    made["rollos"] = done(im)
    return made


def rug():
    """A woven rug, a tile of it: tiles side by side make a bigger one."""
    im = Image.new("RGBA", (S, S), (176, 70, 70, 255))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 15, 15), outline=(214, 172, 70, 255))
    d.rectangle((2, 2, 13, 13), outline=(120, 44, 56, 255))
    d.polygon([(7, 4), (11, 7), (8, 11), (4, 8)], fill=(214, 172, 70, 255))
    d.rectangle((7, 7, 8, 8), fill=(120, 44, 56, 255))
    return im


def swords():
    """The mark over somebody who would fight if asked: two crossed swords, points up, in the game's orange."""
    im = Image.new("RGBA", (17, 19), CLEAR)
    d = ImageDraw.Draw(im)
    paper = (248, 246, 234, 255)
    d.rounded_rectangle((1, 1, 15, 14), 2, fill=paper)
    d.polygon([(6, 14), (10, 14), (8, 17)], fill=paper)
    orange, light, deep = (236, 128, 40, 255), (250, 176, 84, 255), (120, 54, 30, 255)
    for flip in (False, True):
        def at(x, y):
            return (16 - x if flip else x, y)
        d.line((at(6, 10), at(13, 3)), fill=orange)
        d.line((at(6, 9), at(12, 3)), fill=light if not flip else orange)
        d.line((at(4, 8), at(7, 11)), fill=deep)
        d.line((at(3, 12), at(5, 10)), fill=deep)
    return outlined(im)


def alert():
    """The "!" over someone's head."""
    im = Image.new("RGBA", (12, 15), CLEAR)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((1, 1, 10, 10), 2, fill=(248, 246, 234, 255))
    d.polygon([(4, 10), (7, 10), (5, 13)], fill=(248, 246, 234, 255))
    d.rectangle((5, 3, 6, 6), fill=(226, 85, 58, 255))
    d.rectangle((5, 8, 6, 8), fill=(226, 85, 58, 255))
    return outlined(im)


def seeds():
    """A paper cone of sunflower seeds."""
    im = Image.new("RGBA", (14, 16), CLEAR)
    d = ImageDraw.Draw(im)
    d.polygon([(1, 5), (12, 5), (7, 15)], fill=(236, 226, 196, 255))
    d.polygon([(8, 5), (12, 5), (7, 15)], fill=(208, 194, 158, 255))
    for x, y in [(3, 3), (6, 2), (9, 3), (5, 4), (8, 4), (10, 1)]:
        d.rectangle((x, y, x + 1, y + 1), fill=(70, 62, 60, 255))
        d.point((x, y), fill=(222, 222, 214, 255))
    return outlined(im, WOOD_INK)


def popcorn():
    """A striped tub of popcorn."""
    im = Image.new("RGBA", (14, 16), CLEAR)
    d = ImageDraw.Draw(im)
    d.polygon([(2, 6), (11, 6), (10, 15), (3, 15)], fill=(244, 240, 228, 255))
    for x in (3, 6, 9):
        d.line((x, 6, x + (1 if x < 6 else 0), 15), fill=(92, 170, 200, 255), width=2)
    for box in [(1, 2, 5, 6), (4, 0, 8, 5), (8, 2, 12, 6), (5, 3, 9, 7)]:
        d.ellipse(box, fill=(250, 232, 150, 255))
    d.point((6, 2), fill=(255, 250, 220, 255))
    d.point((10, 4), fill=(255, 250, 220, 255))
    return outlined(im, WOOD_INK)


def dummy():
    """The chupete: a baby's dummy, its teat up, a pink shield and a ring to hold it by."""
    im = Image.new("RGBA", (14, 16), CLEAR)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((5, 0, 8, 6), 2, fill=(246, 214, 150, 255))
    d.point((6, 1), fill=(255, 240, 200, 255))
    d.rounded_rectangle((0, 5, 13, 9), 2, fill=(236, 120, 160, 255))
    d.line((1, 6, 12, 6), fill=(250, 170, 200, 255))
    d.rectangle((6, 9, 7, 10), fill=(200, 90, 130, 255))
    d.ellipse((3, 9, 10, 15), outline=(120, 170, 220, 255), width=2)
    return outlined(im, WOOD_INK)


def sandwich():
    """The bocata: a bread roll with its filling showing."""
    im = Image.new("RGBA", (16, 14), CLEAR)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((1, 3, 14, 11), 3, fill=(222, 170, 96, 255))
    d.rectangle((2, 4, 13, 5), fill=(240, 204, 140, 255))
    d.rectangle((1, 7, 14, 8), fill=(196, 72, 60, 255))
    d.rectangle((1, 8, 14, 8), fill=(110, 170, 80, 255))
    for x in (4, 8, 11):
        d.point((x, 4), fill=(190, 136, 70, 255))
    return outlined(im, WOOD_INK)


def tortilla():
    """A wedge of potato omelette: golden on top, its cut side showing the layers of potato."""
    im = Image.new("RGBA", (16, 14), CLEAR)
    d = ImageDraw.Draw(im)
    d.polygon([(1, 6), (9, 2), (14, 5), (14, 10), (6, 12), (1, 9)], fill=(240, 200, 96, 255))
    d.polygon([(1, 6), (9, 2), (14, 5), (6, 8)], fill=(214, 150, 60, 255))
    d.line((3, 6, 9, 3), fill=(236, 178, 84, 255))
    d.line((1, 6, 6, 8), fill=(170, 108, 44, 255))
    d.line((6, 8, 14, 5), fill=(170, 108, 44, 255))
    for x, y in ((8, 9), (11, 8), (4, 9), (9, 11), (12, 10)):
        d.point((x, y), fill=(252, 232, 160, 255))
    for x, y in ((6, 10), (10, 9), (3, 8)):
        d.point((x, y), fill=(222, 170, 70, 255))
    return outlined(im, WOOD_INK)


def canteen():
    """The cantimplora: a round flask with a cap and a strap."""
    im = Image.new("RGBA", (14, 16), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((5, 1, 8, 3), fill=(90, 96, 110, 255))
    d.ellipse((1, 3, 12, 14), fill=(86, 150, 196, 255))
    d.ellipse((3, 5, 7, 9), fill=(150, 200, 232, 255))
    d.line((2, 9, 11, 9), fill=(120, 84, 56, 255))
    return outlined(im, WOOD_INK)


def cup():
    """The cup of hot chocolate: a white cup with a handle, dark to the brim, steaming."""
    im = Image.new("RGBA", (15, 16), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((2, 7, 10, 14), fill=(246, 240, 228, 255))
    d.rectangle((3, 14, 9, 14), fill=(214, 206, 190, 255))
    d.rectangle((2, 7, 10, 8), fill=(92, 52, 30, 255))
    d.point((4, 7), fill=(150, 96, 62, 255))
    d.rectangle((11, 9, 12, 12), outline=(246, 240, 228, 255))
    for x, y in ((4, 4), (5, 3), (4, 2), (8, 5), (9, 4), (8, 3)):
        d.point((x, y), fill=(236, 236, 240, 200))
    return outlined(im, WOOD_INK)


def temper_icons():
    """The three temperaments: a sun, a parasol and a moon."""
    out = {}
    sun = Image.new("RGBA", (14, 14), CLEAR)
    d = ImageDraw.Draw(sun)
    for a, b in (((6, 0), (7, 13)), ((0, 6), (13, 7)), ((2, 2), (11, 11)), ((2, 11), (11, 2))):
        d.line((a, b), fill=(244, 176, 40, 255))
    d.ellipse((3, 3, 10, 10), fill=(252, 214, 72, 255))
    out["madrugador"] = sun
    parasol = Image.new("RGBA", (14, 14), CLEAR)
    d = ImageDraw.Draw(parasol)
    d.pieslice((0, 1, 13, 14), 180, 360, fill=(226, 85, 58, 255))
    d.pieslice((4, 1, 9, 14), 180, 360, fill=(250, 244, 230, 255))
    d.line((6, 7, 6, 13), fill=(120, 84, 56, 255))
    d.line((7, 7, 7, 13), fill=(120, 84, 56, 255))
    out["siestero"] = parasol
    moon = Image.new("RGBA", (14, 14), CLEAR)
    d = ImageDraw.Draw(moon)
    d.ellipse((1, 1, 12, 12), fill=(196, 204, 240, 255))
    d.ellipse((5, 0, 14, 9), fill=CLEAR)
    out["trasnochador"] = moon
    return out


def fine_flowers():
    """Two patches of flowers, side by side."""
    im = Image.new("RGBA", (2 * 32, 32), CLEAR)
    for i in range(2):
        im.alpha_composite(fine_flower_patch(i), (i * 32, 0))
    return im


def fine_fence():
    """Sixteen fence tiles: bit 1 joins left, 2 right, 4 up, 8 down. A round post with a cap and two rails."""
    sheet = Image.new("RGBA", (16 * 32, 32), CLEAR)
    lit, base, dark = BENCH_WOOD[1], BENCH_WOOD[0], BENCH_WOOD[2]
    for mask in range(16):
        im = Image.new("RGBA", (32, 32), CLEAR)
        d = ImageDraw.Draw(im)
        for bit, (x0, x1) in ((1, (0, 15)), (2, (16, 31))):
            if mask & bit:
                for y in (9, 19):
                    d.rectangle((x0, y, x1, y + 3), fill=base)
                    d.line((x0, y, x1, y), fill=lit)
                    d.line((x0, y + 3, x1, y + 3), fill=dark)
                    d.point((x0 + 5 if bit == 1 else x1 - 5, y + 1), fill=dark)
        if mask & 4:
            d.rectangle((14, 0, 17, 12), fill=dark)
            d.line((14, 0, 14, 12), fill=base)
        if mask & 8:
            d.rectangle((14, 18, 17, 31), fill=dark)
            d.line((14, 18, 14, 31), fill=base)
        d.rounded_rectangle((12, 4, 19, 28), radius=2, fill=base)
        d.line((13, 6, 13, 27), fill=lit)
        d.line((18, 6, 18, 27), fill=dark)
        d.rectangle((12, 4, 19, 5), fill=lit)
        d.line((13, 6, 18, 6), fill=dark)
        d.line((15, 12, 15, 16), fill=dark)
        im = outlined(im, WOOD_INK)
        ImageDraw.Draw(im).ellipse((10, 28, 23, 31), fill=SHADOW)
        post = im.crop((11, 3, 21, 30))
        im.alpha_composite(post, (11, 3))
        sheet.paste(im, (mask * 32, 0))
    return sheet


def fine_stairs():
    """Steps cut into a bank, a whole tile of them: four stone treads, each lit on its edge, worn in the middle."""
    im = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(im)
    stone = [(214, 208, 198, 255), (240, 236, 226, 255), (166, 158, 156, 255), (190, 184, 176, 255)]
    for y in range(0, 32, 8):
        d.rectangle((4, y, 27, y + 7), fill=stone[0])
        d.line((4, y, 27, y), fill=stone[1])
        d.line((4, y + 1, 27, y + 1), fill=stone[1])
        d.rectangle((4, y + 5, 27, y + 6), fill=stone[3])
        d.line((4, y + 7, 27, y + 7), fill=stone[2])
        d.line((10 + y % 5, y + 3, 14 + y % 5, y + 3), fill=stone[3])
        d.point((22 - y % 7, y + 2), fill=stone[2])
    for x in (2, 3):
        d.line((x, 0, x, 31), fill=EARTH[3] if x == 2 else EARTH[2])
        d.line((31 - x, 0, 31 - x, 31), fill=EARTH[3] if x == 2 else EARTH[2])
    return im


def fine_ledge():
    """A low bank across a tile: the ground above ends in a grass lip and drops an earth face to the south."""
    im = Image.new("RGBA", (32, 32), CLEAR)
    px = im.load()
    r = random.Random(5)
    for x in range(32):
        lip = 11 + (0, 0, 1, 1, 0, 0, 0, 1)[x % 8]
        px[x, lip - 1] = GRASS[1]
        px[x, lip] = GRASS[2]
        px[x, lip + 1] = GRASS_RIM
        if r.random() < 0.3:
            px[x, lip + 2] = GRASS_RIM
        for y in range(lip + 2, 27):
            if px[x, y][3] == 0:
                px[x, y] = EARTH[1] if y == lip + 2 else earth_face(x, y - lip)
        px[x, 27] = EARTH[3]
        px[x, 28] = SHADOW
        px[x, 29] = (SHADOW[0], SHADOW[1], SHADOW[2], 50)
    return im


def fine_counter():
    """A length of shop counter: a pale top and a panelled front. Tiles side by side make one long counter."""
    im = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 3, 31, 14), fill=(226, 196, 150, 255))
    d.rectangle((0, 3, 31, 4), fill=(246, 226, 186, 255))
    d.line((0, 13, 31, 13), fill=(200, 164, 120, 255))
    d.line((0, 14, 31, 14), fill=(176, 136, 96, 255))
    d.line((6, 8, 12, 8), fill=(238, 212, 168, 255))
    d.line((20, 10, 27, 10), fill=(212, 180, 136, 255))
    d.rectangle((0, 15, 31, 28), fill=(150, 104, 70, 255))
    d.line((0, 15, 31, 15), fill=(124, 84, 58, 255))
    for x in (2, 18):
        d.rectangle((x, 18, x + 11, 26), fill=(170, 122, 82, 255))
        d.line((x, 18, x + 11, 18), fill=(190, 144, 100, 255))
        d.line((x, 18, x, 26), fill=(190, 144, 100, 255))
        d.line((x + 11, 18, x + 11, 26), fill=(132, 90, 62, 255))
        d.line((x, 26, x + 11, 26), fill=(132, 90, 62, 255))
    d.line((0, 2, 31, 2), fill=WOOD_INK)
    d.line((0, 29, 31, 29), fill=WOOD_INK)
    d.line((0, 30, 31, 30), fill=SHADOW)
    return im


## Things drawn at 32 pixels a tile themselves; the rest are grown from their unit drawing.
FINE_THINGS = {"tree": fine_tree, "bush": fine_bush, "flowers": fine_flowers, "lamp": fine_lamp, "bench": fine_bench,
    "mailbox": fine_mailbox, "fountain": fine_fountain, "fence": fine_fence, "stairs": fine_stairs, "ledge": fine_ledge, "counter": fine_counter}
## Things tools/art/buildings.py and generate_paracuellos.py draw over the unit drawing: this script leaves their pictures alone.
DRAWN_OVER = ("statue", "mujer", "playground", "cedar", "olive", "poplar", "hay", "sign", "rock", "reeds", "estante", "libreria", "sofa", "mesa",
    "cocina", "tele", "planta", "nevera", "cajas", "camilla", "botiquin", "bed", "loom", "bobinas", "rollos", "tapiz", "scrap", "junk", "drum", "pillar",
    "window", "rug", "alert", "fight", "mailbox")
## Pictures the menus and the fight show at their own scale: they keep the unit.
UNIT_THINGS = ("pipas", "palomitas", "chupete", "bocata", "tortilla", "cantimplora", "chocolate")


def main():
    out = ROOT / "assets"
    ground().save(out / "tiles" / "ground.png")
    icons = temper_icons()
    objects = {
        "tree": tree(), "bush": bush(), "flowers": flowers(), "rock": rock(), "mailbox": mailbox(),
        "stairs": stairs(), "playground": playground(), "fence": fence(),
        "hay": hay(), "sign": sign(), "bench": bench(), "lamp": lamp(), "fountain": fountain(),
        "statue": statue(), "cedar": cedar(), "olive": olive(), "poplar": poplar(),
        "alert": alert(), "reeds": reeds(), "ledge": ledge(), "scrap": scrap(), "junk": junk(), "drum": drum(),
        "pillar": pillar(), "window": window(), "fight": swords(), "mujer": bust(),
        **furniture(), "counter": counter(), "bed": bed(), "loom": loom(), "rug": rug(), "chocolate": cup(), "pipas": seeds(), "palomitas": popcorn(), "chupete": dummy(), "bocata": sandwich(), "tortilla": tortilla(), "cantimplora": canteen(),
        **icons,
    }
    fine_bushes().save(out / "objects" / "bushes.png")
    fine_tall_tips().save(out / "objects" / "tall_tips.png")
    fine_wheat_tips().save(out / "objects" / "wheat_tips.png")
    for name, im in objects.items():
        if name in DRAWN_OVER:
            continue
        if name in FINE_THINGS and SIZE == 32:
            im = FINE_THINGS[name]()
        elif name not in UNIT_THINGS and name not in icons:
            im = grown(im)
        im.save(out / "objects" / f"{name}.png")
    stand().save(out / "battle" / "stand.png")
    print(out, SIZE)


if __name__ == "__main__":
    main()
