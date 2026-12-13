#!/usr/bin/env python3
"""Builds the world's art in assets/ from the CC0 pack in tools/art/pack and our own town pieces.

  .venv/bin/python engine/lillomon/tools/generate_tiles.py

tiles/ground.png: one row of 16x16 tiles per terrain, in view/tiles.gd's TERRAINS order. Columns
0-3 are whole tiles (variants); 4 has its four corners rounded off, 5 its top and bottom edges,
6 its left and right edges, 7 its four inside corners. The view picks each 8x8 quarter of a tile
from the column its neighbours call for.
objects/*.png: things standing on the ground. (Buildings come from tools/art/buildings.py.)
"""
import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
PACK = Image.open(ROOT / "tools" / "art" / "pack" / "Overworld.png").convert("RGBA")
S = 16
TERRAINS = ["grass", "tall", "soil", "dirt", "water", "pavement", "road", "plaza", "platform", "track", "colour", "boards", "sand", "chapa", "muro", "tarima", "pared"]

INK = (23, 23, 23, 255)
WOOD_INK = (67, 46, 39, 255)
SHADOW = (42, 43, 53, 102)
GRASS_RIM = (36, 140, 52, 255)
CLEAR = (0, 0, 0, 0)


def pack(c, r, w=1, h=1):
    return PACK.crop((c * S, r * S, (c + w) * S, (r + h) * S))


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


def asphalt(seed):
    return solid((84, 88, 108, 255), [(76, 80, 100, 255), (94, 98, 118, 255), (76, 80, 100, 255)], seed, 7)


PAVING = [(206, 204, 200, 255), (196, 194, 192, 255), (214, 212, 206, 255)]


def paving(seed):
    """Town pavement: big pale slabs laid in courses, their joints fine and their tones a little apart."""
    im = Image.new("RGBA", (S, S), PAVING[0])
    d = ImageDraw.Draw(im)
    joint, lit = (166, 164, 168, 255), (226, 224, 218, 255)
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
    im = solid((222, 200, 150, 255), [(206, 182, 132, 255), (234, 216, 172, 255), (206, 182, 132, 255)], 40 + seed, 9)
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
    if name == "grass":
        return [pack(1, 10), pack(8, 10), pack(0, 10), pack(0, 0)]
    if name == "tall":
        return [pack(12, 5), pack(12, 6), pack(12, 5), pack(12, 6)]
    if name == "soil":
        return [pack(0, 34), pack(1, 34), pack(0, 35), pack(1, 35)]
    if name == "dirt":
        return [pack(2, 32), pack(1, 30), pack(2, 32), pack(1, 35)]
    if name == "water":
        return [pack(3, 3), pack(4, 3), pack(5, 4), pack(4, 4)]
    if name == "pavement":
        return [paving(s) for s in range(4)]
    if name == "road":
        return [asphalt(s) for s in range(4)]
    if name == "plaza":
        return [pack(13, 15), pack(14, 15), pack(13, 16), pack(14, 16)]
    if name == "platform":
        return [platform(s) for s in range(4)]
    if name == "colour":
        return [rubber(s) for s in range(4)]
    if name == "boards":
        return [boards(s) for s in range(4)]
    return [track(s) for s in range(4)]


## name -> (inset, corner radius, rim colours from the outside in)
EDGES = {
    "tall": (0, 3, [(30, 120, 48, 255)]),
    "soil": (1, 2, [GRASS_RIM, (92, 66, 50, 255)]),
    "dirt": (1, 3, [GRASS_RIM, (110, 80, 60, 255)]),
    "water": (0, 5, [(168, 140, 92, 255), (214, 190, 132, 255), (232, 244, 250, 255), (120, 190, 232, 255)]),
    "pavement": (0, 0, [(132, 132, 148, 255), (236, 234, 228, 255)]),
    "road": (0, 0, [(62, 64, 82, 255), (72, 76, 96, 255)]),
    "plaza": (0, 0, [(120, 74, 44, 255)]),
    "platform": (0, 0, []),
    "track": (0, 0, []),
    "colour": (0, 0, []),
    "boards": (0, 0, [(67, 46, 39, 255)]),
    "sand": (0, 4, [(176, 150, 104, 255), (236, 218, 170, 255)]),
}
## Terrains whose edge pieces are drawn whole, by their own function.
OWN_EDGES = {"chapa": chapa_edge, "muro": muro_edge, "tarima": shaded(tarima), "pared": walled(pared, pared_face)}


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


def edged(name, kind):
    if name in OWN_EDGES:
        return OWN_EDGES[name](kind)
    inset, radius, rim = EDGES[name]
    fill = fills(name)[0]
    out = Image.new("RGBA", (S, S), CLEAR)
    for y in range(S):
        for x in range(S):
            qx, qy = (x if x < 8 else 15 - x), (y if y < 8 else 15 - y)
            d = math.floor(depth(kind, qx, qy, inset, radius))
            if name == "water":
                if kind == "rows":
                    d -= WOBBLE[x]
                elif kind == "columns":
                    d -= WOBBLE[y]
            if d < 0:
                continue
            out.putpixel((x, y), rim[d] if d < len(rim) else fill.getpixel((x, y)))
    return out


def ground():
    sheet = Image.new("RGBA", (8 * S, len(TERRAINS) * S), CLEAR)
    for row, name in enumerate(TERRAINS):
        for i, im in enumerate(fills(name)):
            sheet.paste(im, (i * S, row * S))
        if name != "grass":
            for i, kind in enumerate(["outer", "rows", "columns", "inner"]):
                sheet.paste(edged(name, kind), ((4 + i) * S, row * S))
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
    deep, mid, lit = (22, 82, 70, 255), (34, 112, 88, 255), (62, 148, 108, 255)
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
    deep, mid, lit = (40, 122, 60, 255), (74, 162, 76, 255), (132, 204, 96, 255)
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
    im = Image.new("RGBA", (w, h), (176, 84, 70, 255))
    px = im.load()
    green, line, rail, post = (64, 142, 104, 255), (240, 236, 224, 255), (150, 158, 170, 255), (92, 98, 112, 255)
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


def reeds():
    """A clump of reeds and bulrushes, to stand in the water or on its bank."""
    im = Image.new("RGBA", (S, S), CLEAR)
    d = ImageDraw.Draw(im)
    green, light, dark, head = (86, 164, 78, 255), (150, 210, 104, 255), (44, 108, 62, 255), (134, 88, 54, 255)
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
    d.line((0, 5, 15, 5), fill=(126, 204, 96, 255))
    d.line((0, 6, 15, 6), fill=(60, 160, 70, 255))
    d.line((0, 7, 15, 7), fill=(30, 120, 48, 255))
    d.rectangle((0, 8, 15, 12), fill=(150, 110, 72, 255))
    d.line((0, 8, 15, 8), fill=(172, 132, 90, 255))
    for x in (2, 7, 11, 14):
        d.line((x, 9, x, 11 + x % 2), fill=(124, 88, 60, 255))
    for x in (1, 5, 9, 13):
        im.putpixel((x, 7), (60, 160, 70, 255))
        im.putpixel((x, 8), (30, 120, 48, 255))
    d.line((0, 13, 15, 13), fill=(84, 60, 46, 255))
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


def main():
    out = ROOT / "assets"
    ground().save(out / "tiles" / "ground.png")
    objects = {
        "tree": pack(5, 16, 2, 2), "bush": pack(2, 14), "flowers": pack(0, 8, 2, 1), "fence": fence(),
        "hay": hay(), "sign": sign(), "bench": bench(), "lamp": lamp(), "fountain": fountain(),
        "statue": statue(), "cedar": cedar(), "olive": olive(), "poplar": poplar(),
        "alert": alert(), "reeds": reeds(), "ledge": ledge(), "scrap": scrap(), "junk": junk(), "drum": drum(),
        "pillar": pillar(), "window": window(), "fight": swords(), "mujer": bust(),
        "counter": counter(), "bed": bed(), "loom": loom(), "rug": rug(), "pipas": seeds(), "palomitas": popcorn(), "bocata": sandwich(), "tortilla": tortilla(), "cantimplora": canteen(),
        **temper_icons(),
    }
    for name, im in objects.items():
        im.save(out / "objects" / f"{name}.png")
    court().save(out / "buildings" / "court_6.png")
    steps().save(out / "buildings" / "gradas_3.png")
    stand().save(out / "battle" / "stand.png")
    print(out)


if __name__ == "__main__":
    main()
