#!/usr/bin/env python3
"""Builds the world's art in assets/ from the CC0 pack in tools/art/pack and our own town pieces.

  .venv/bin/python engine/lillomon/tools/generate_tiles.py

tiles/ground.png: one row of 16x16 tiles per terrain, in view/tiles.gd's TERRAINS order. Columns
0-3 are whole tiles (variants); 4 has its four corners rounded off, 5 its top and bottom edges,
6 its left and right edges, 7 its four inside corners. The view picks each 8x8 quarter of a tile
from the column its neighbours call for.
objects/*.png: things standing on the ground. buildings/<style>_<bottom row>.png: one per building
in game/maps.gd, named after the map characters of its bottom row.
"""
import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
PACK = Image.open(ROOT / "tools" / "art" / "pack" / "Overworld.png").convert("RGBA")
S = 16
TERRAINS = ["grass", "tall", "soil", "dirt", "water", "pavement", "road", "plaza", "platform", "track"]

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
    return solid((84, 88, 108, 255), [(70, 74, 94, 255), (100, 104, 124, 255), (70, 74, 94, 255)], seed, 9)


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


def fills(name):
    """The four whole-tile variants of a terrain."""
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
        return [slabs((214, 214, 222, 255), (192, 194, 204, 255), (150, 152, 170, 255), s) for s in range(4)]
    if name == "road":
        return [asphalt(s) for s in range(4)]
    if name == "plaza":
        return [pack(13, 15), pack(14, 15), pack(13, 16), pack(14, 16)]
    if name == "platform":
        return [platform(s) for s in range(4)]
    return [track(s) for s in range(4)]


## name -> (inset, corner radius, rim colours from the outside in)
EDGES = {
    "tall": (0, 3, [(30, 120, 48, 255)]),
    "soil": (1, 2, [GRASS_RIM, (92, 66, 50, 255)]),
    "dirt": (1, 3, [GRASS_RIM, (110, 80, 60, 255)]),
    "water": (1, 4, [(248, 248, 248, 255), (120, 190, 232, 255)]),
    "pavement": (0, 0, [(120, 122, 142, 255)]),
    "road": (0, 0, [(58, 60, 78, 255)]),
    "plaza": (0, 0, [(120, 74, 44, 255)]),
    "platform": (0, 0, []),
    "track": (0, 0, []),
}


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
    inset, radius, rim = EDGES[name]
    fill = fills(name)[0]
    out = Image.new("RGBA", (S, S), CLEAR)
    for y in range(S):
        for x in range(S):
            qx, qy = (x if x < 8 else 15 - x), (y if y < 8 else 15 - y)
            d = math.floor(depth(kind, qx, qy, inset, radius))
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


# The town's blocks of flats: brick, green awnings, a flat roof.
BRICK = [(204, 118, 78, 255), (176, 94, 64, 255), (140, 70, 54, 255)]
GLASS = [(150, 206, 236, 255), (92, 150, 204, 255)]
CREAM = (240, 232, 208, 255)


def window(d, x, y, w=10, h=9, awning=None):
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=CREAM)
    d.rectangle((x + 1, y + 1, x + w - 2, y + h - 2), fill=GLASS[1])
    d.line((x + 2, y + h - 3, x + w - 4, y + 2), fill=GLASS[0])
    d.line((x + w // 2, y + 1, x + w // 2, y + h - 2), fill=CREAM)
    d.line((x, y + h, x + w - 1, y + h), fill=(110, 56, 46, 255))
    if awning:
        d.rectangle((x - 1, y - 1, x + w, y + 2), fill=awning[0])
        for sx in range(x, x + w, 3):
            d.line((sx, y - 1, sx, y + 2), fill=awning[1])
        d.line((x - 1, y + 3, x + w, y + 3), fill=(40, 60, 50, 255))


def door(d, x, y, colour):
    d.rectangle((x, y, x + 9, y + 13), fill=(60, 44, 44, 255))
    d.rectangle((x + 1, y + 1, x + 8, y + 13), fill=colour)
    d.rectangle((x + 2, y + 2, x + 7, y + 7), fill=GLASS[1])
    d.line((x + 3, y + 6, x + 6, y + 3), fill=GLASS[0])
    d.point((x + 7, y + 9), fill=(240, 220, 120, 255))


def plaque(d, x, y):
    d.rectangle((x, y, x + 11, y + 7), fill=(44, 60, 110, 255))
    d.rectangle((x + 1, y + 1, x + 10, y + 6), fill=(60, 92, 160, 255))
    for ly in (y + 2, y + 4):
        d.line((x + 2, ly, x + 9, ly), fill=(236, 240, 250, 255))


def building(style, row):
    """A building `len(row)` tiles wide over a footprint three tiles deep; `row` is its bottom row
    of map characters (D a door, W a window, s a plaque, B plain wall)."""
    w, roof, wall = len(row) * S, 22, 58
    h = roof + wall
    im = Image.new("RGBA", (w, h + 2), CLEAR)
    d = ImageDraw.Draw(im)
    if style == "block":
        tops, face, awning = [(150, 144, 150, 255), (120, 114, 124, 255), (186, 180, 184, 255)], BRICK, ((58, 150, 96, 255), (226, 240, 226, 255))
    else:
        tops, face, awning = [(92, 108, 132, 255), (70, 84, 108, 255), (130, 146, 168, 255)], [(232, 228, 220, 255), (206, 202, 198, 255), (150, 148, 156, 255)], None
    d.rectangle((0, 0, w - 1, roof - 1), fill=tops[0])
    d.rectangle((0, 0, w - 1, 2), fill=tops[2])
    d.rectangle((0, roof - 4, w - 1, roof - 1), fill=tops[1])
    d.line((0, roof - 5, w - 1, roof - 5), fill=tops[2])
    if style == "block":
        for x in range(10, w - 12, 34):
            d.rectangle((x, 7, x + 8, 13), fill=(214, 214, 222, 255))
            d.line((x, 14, x + 8, 14), fill=tops[1])
            d.line((x + 12, 4, x + 12, 13), fill=(60, 60, 70, 255))
            d.line((x + 10, 5, x + 14, 5), fill=(60, 60, 70, 255))
    d.rectangle((0, roof, w - 1, h - 1), fill=face[0])
    if style == "block":
        for y in range(roof + 3, h, 4):
            d.line((0, y, w - 1, y), fill=face[1])
            for x in range((y // 4 % 2) * 4, w, 8):
                d.point((x, y - 2), fill=face[1])
    else:
        d.rectangle((0, roof, w - 1, roof + 5), fill=(46, 150, 150, 255))
        d.line((0, roof + 6, w - 1, roof + 6), fill=(30, 104, 110, 255))
        d.rectangle((0, h - 6, w - 1, h - 1), fill=face[1])
    d.rectangle((w - 3, roof, w - 1, h - 1), fill=face[2])
    d.line((0, roof, 0, h - 1), fill=face[1])
    for i, c in enumerate(row):
        x = i * S + 3
        if style == "block":
            for floor in (0, 1):
                window(d, x, roof + 6 + floor * 17, awning=awning if (i + floor) % 2 == 0 else None)
        if c == "D":
            door(d, x, h - 14, (58, 110, 84, 255) if style == "block" else (46, 120, 130, 255))
        elif c == "W" and style == "station":
            window(d, x - 2, roof + 14, 14, 24)
        elif c == "W":
            window(d, x, h - 15, 10, 9)
        elif c == "s":
            plaque(d, x - 1, roof + 22)
    if style == "station":
        d.ellipse((w // 2 - 5, 5, w // 2 + 5, 15), fill=CREAM)
        d.line((w // 2, 10, w // 2, 7), fill=INK)
        d.line((w // 2, 10, w // 2 + 2, 11), fill=INK)
    d.rectangle((0, 0, w - 1, h - 1), outline=INK)
    d.line((0, roof, w - 1, roof), fill=INK)
    d.rectangle((1, h, w - 1, h + 1), fill=SHADOW)
    return im


## style -> the bottom rows of the buildings drawn in that style.
BUILDINGS = {
    "block": ["BDWB", "BWDB", "BWDWWB"],
    "station": ["BWWDWWB", "BWWsWWB"],
}


def backdrop():
    """The line of woods behind a fight, tileable sideways."""
    tree = pack(5, 16, 2, 2)
    im = Image.new("RGBA", (64, 32), CLEAR)
    for x in (-16, 0, 16, 32, 48):
        im.alpha_composite(tree, (x, 2)) if x >= 0 else im.alpha_composite(tree.crop((16, 0, 32, 32)), (0, 2))
    return im


def stand():
    """The patch of ground a creature stands on in a fight."""
    im = Image.new("RGBA", (64, 20), CLEAR)
    d = ImageDraw.Draw(im)
    d.ellipse((0, 2, 63, 19), fill=(36, 140, 52, 255))
    d.ellipse((2, 2, 61, 16), fill=(104, 208, 88, 255))
    d.ellipse((8, 4, 55, 13), fill=(140, 226, 110, 255))
    return im


def main():
    out = ROOT / "assets"
    ground().save(out / "tiles" / "ground.png")
    objects = {
        "tree": pack(5, 16, 2, 2), "bush": pack(2, 14), "flowers": pack(0, 8, 2, 1), "fence": fence(),
        "hay": hay(), "sign": sign(), "bench": bench(), "lamp": lamp(), "fountain": fountain(),
        "barn": pack(6, 0, 5, 5),
    }
    for name, im in objects.items():
        im.save(out / "objects" / f"{name}.png")
    for style, rows in BUILDINGS.items():
        for row in rows:
            building(style, row).save(out / "buildings" / f"{style}_{row}.png")
    backdrop().save(out / "battle" / "woods.png")
    stand().save(out / "battle" / "stand.png")
    pack(1, 10).save(out / "battle" / "grass.png")
    print(out)


if __name__ == "__main__":
    main()
