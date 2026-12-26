"""The block-ins of the map's buildings, drawn by code: tools/art/buildings.py draws the pictures over them.

  .venv/bin/python engine/lillomon/tools/generate_buildings.py --sheet out.png

A block-in fixes what the map needs of a building: its footprint in tiles (16 pixels a tile
here, half the world's grain), its least height and where its doors are. BUILDINGS lists them
all. `--sheet` writes them side by side.
"""
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import CLEAR, INK  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
S = 16


def tone(colour, by):
    """`colour` lighter (by > 0) or darker (by < 0), as a share of the way to white or black."""
    to = 255 if by > 0 else 0
    return tuple(round(v + (to - v) * abs(by)) for v in colour[:3]) + (255,)


## material -> its middle tone
WALLS = {
    "brick": (190, 96, 70), "flint": (184, 104, 76), "plaster": (244, 236, 214), "cream": (236, 220, 180),
    "white": (240, 242, 244), "panels": (88, 92, 110), "concrete": (206, 204, 200), "stone": (188, 186, 190),
    "glass": (150, 206, 232), "scrap": (150, 110, 84),
}
ROOFS = {"tiles": (214, 110, 72), "slate": (98, 136, 196), "moss": (88, 164, 128), "plum": (150, 104, 170), "flat": (170, 172, 184), "metal": (166, 204, 228), "zinc": (196, 204, 214), "dark": (84, 88, 108)}
PITCHED = ("tiles", "slate", "moss", "plum")
GLASS = [(126, 190, 226, 255), (190, 228, 246, 255), (84, 140, 190, 255)]
WOOD = [(150, 104, 70, 255), (184, 136, 92, 255), (110, 74, 54, 255)]
GREEN = (70, 150, 100, 255)


def roof(d, kind, x0, x1, y0, y1, seed):
    mid = ROOFS[kind] + (255,)
    lit, dark = tone(mid, 0.25), tone(mid, -0.22)
    d.rectangle((x0, y0, x1, y1), fill=mid)
    if kind in PITCHED:
        for row, y in enumerate(range(y0 + 2, y1, 4)):
            d.line((x0, y + 3, x1, y + 3), fill=dark)
            for x in range(x0 + (row % 2) * 3, x1, 6):
                d.line((x, y, x, y + 2), fill=dark)
                if x + 1 <= x1:
                    d.point((x + 1, y), fill=lit)
        d.rectangle((x0, y0, x1, y0 + 1), fill=lit)
    elif kind in ("flat", "dark"):
        d.rectangle((x0, y0, x1, y0 + 1), fill=lit)
        if y1 - y0 >= 9:
            d.rectangle((x0 + 3, y0 + 3, x1 - 3, y1 - 3), outline=dark)
            d.rectangle((x0 + 4, y0 + 4, x1 - 4, y1 - 3), fill=tone(mid, -0.08))
    else:
        for x in range(x0 + 7, x1, 8):
            d.line((x, y0, x, y1), fill=dark)
        d.rectangle((x0, y0 + 2, x1, y0 + 4), fill=lit)
    d.line((x0, y1, x1, y1), fill=tone(mid, -0.4))


def wall(d, kind, x0, x1, y0, y1, seed):
    mid = WALLS[kind] + (255,)
    lit, dark = tone(mid, 0.2), tone(mid, -0.2)
    d.rectangle((x0, y0, x1, y1), fill=mid)
    r = random.Random(seed)
    if kind in ("brick", "flint"):
        for row, y in enumerate(range(y0 + 3, y1 - 2, 4)):
            for x in range(x0 + 2 + (row % 2) * 4, x1 - 3, 8):
                if r.random() < 0.45:
                    d.line((x, y, x + 2, y), fill=dark)
                elif kind == "flint" and r.random() < 0.35:
                    d.line((x, y, x + 1, y), fill=(232, 214, 190, 255))
    elif kind == "panels":
        for x in range(x0 + 7, x1, 8):
            d.line((x, y0, x, y1), fill=dark)
    elif kind == "white":
        for y in range(y0 + 5, y1, 6):
            d.line((x0, y, x1, y), fill=tone(mid, -0.07))
    elif kind in ("plaster", "cream", "concrete", "stone"):
        for _ in range((x1 - x0) // 10):
            x, y = r.randrange(x0 + 2, x1 - 2), r.randrange(y0 + 3, y1 - 3)
            d.line((x, y, x + 1, y), fill=tone(mid, -0.08))
    d.line((x0, y0, x0, y1), fill=lit)
    d.line((x1, y0, x1, y1), fill=dark)
    d.rectangle((x0, y0, x1, y0 + 1), fill=tone(mid, -0.3))
    d.rectangle((x0, y1 - 2, x1, y1), fill=tone(mid, -0.28))
    d.line((x0, y1 - 2, x1, y1 - 2), fill=dark)


def window(d, cx, y, w=10, h=10, extra=""):
    x0, x1 = cx - w // 2, cx - w // 2 + w - 1
    d.rectangle((x0, y, x1, y + h - 1), fill=INK)
    d.rectangle((x0 + 1, y + 1, x1 - 1, y + h - 2), fill=GLASS[0])
    d.line((x0 + 1, y + h - 2, x1 - 1, y + h - 2), fill=GLASS[2])
    d.line((x0 + 2, y + 4, x0 + 4, y + 2), fill=GLASS[1])
    if w >= 10:
        d.line((cx, y + 1, cx, y + h - 2), fill=INK)
    d.line((x0, y + h, x1, y + h), fill=(236, 232, 222, 255))
    if "awning" in extra:
        for i, x in enumerate(range(x0 - 1, x1 + 2, 2)):
            d.rectangle((x, y - 1, x + 1, y + 2), fill=GREEN if i % 2 == 0 else (240, 244, 236, 255))
        d.line((x0 - 1, y + 3, x1 + 1, y + 3), fill=tone(GREEN, -0.3))
    if "shutters" in extra:
        d.rectangle((x0 - 2, y, x0 - 1, y + h - 1), fill=GREEN)
        d.rectangle((x1 + 1, y, x1 + 2, y + h - 1), fill=tone(GREEN, -0.2))
    if "balcony" in extra:
        d.line((x0 - 2, y + h - 3, x1 + 2, y + h - 3), fill=INK)
        d.line((x0 - 2, y + h, x1 + 2, y + h), fill=INK)
        for x in range(x0 - 2, x1 + 3, 2):
            d.line((x, y + h - 3, x, y + h), fill=INK)


def door(d, cx, y1, kind="wood", w=12, h=16):
    x0, x1, y0 = cx - w // 2, cx - w // 2 + w - 1, y1 - h + 1
    d.rectangle((x0, y0, x1, y1), fill=INK)
    if kind == "arch":
        d.point((x0, y0), fill=CLEAR)
        d.point((x1, y0), fill=CLEAR)
    if kind in ("wood", "arch", "green", "blue", "steel"):
        fill = {"wood": WOOD, "arch": WOOD, "green": [GREEN, tone(GREEN, 0.25), tone(GREEN, -0.25)],
            "blue": [(60, 120, 200, 255), (120, 170, 232, 255), (40, 84, 150, 255)],
            "steel": [(120, 124, 140, 255), (170, 174, 188, 255), (84, 88, 104, 255)]}[kind]
        d.rectangle((x0 + 1, y0 + 1, x1 - 1, y1), fill=fill[0])
        d.line((x0 + 1, y0 + 1, x0 + 1, y1), fill=fill[1])
        d.line((cx, y0 + 1, cx, y1), fill=fill[2])
        d.rectangle((x0 + 3, y0 + 3, cx - 2, y0 + 7), outline=fill[2])
        d.rectangle((cx + 2, y0 + 3, x1 - 3, y0 + 7), outline=fill[2])
        d.point((cx + 2, y0 + h // 2 + 2), fill=(250, 220, 110, 255))
    else:
        d.rectangle((x0 + 1, y0 + 1, x1 - 1, y1), fill=GLASS[0])
        d.line((cx, y0 + 1, cx, y1), fill=INK)
        d.line((x0 + 2, y0 + 6, x0 + 4, y0 + 3), fill=GLASS[1])
        d.line((x0 + 1, y1 - 4, x1 - 1, y1 - 4), fill=GLASS[2])
    d.line((x0 - 1, y1 + 1, x1 + 1, y1 + 1), fill=(226, 224, 216, 255))


def awning(d, x0, x1, y, colour, deep=5):
    for i, x in enumerate(range(x0, x1 + 1, 3)):
        fill = colour if i % 2 == 0 else (248, 244, 234, 255)
        d.rectangle((x, y, min(x + 2, x1), y + deep - 1), fill=fill)
        d.point((min(x + 1, x1), y + deep), fill=fill)
    d.line((x0, y, x1, y), fill=tone(colour, -0.35))


def shopfront(d, x0, x1, y0, y1, seed):
    """A wide window full of goods, between `x0` and `x1`."""
    d.rectangle((x0, y0, x1, y1), fill=INK)
    d.rectangle((x0 + 1, y0 + 1, x1 - 1, y1 - 1), fill=GLASS[0])
    d.line((x0 + 2, y0 + 5, x0 + 5, y0 + 2), fill=GLASS[1])
    r = random.Random(seed)
    goods = [(232, 124, 44, 255), (214, 64, 58, 255), (250, 210, 80, 255), (110, 180, 90, 255), (240, 240, 244, 255)]
    for x in range(x0 + 2, x1 - 2, 3):
        d.rectangle((x, y1 - 4, x + 1, y1 - 2), fill=goods[r.randrange(len(goods))])
    d.line((x0 + 1, y1 - 1, x1 - 1, y1 - 1), fill=WOOD[0])


def signboard(d, cx, y, w, colour=(250, 246, 232, 255)):
    d.rectangle((cx - w // 2, y, cx + w // 2, y + 5), fill=INK)
    d.rectangle((cx - w // 2 + 1, y + 1, cx + w // 2 - 1, y + 4), fill=colour)


def outlined(im):
    out = im.copy()
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            if px[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < im.width and 0 <= ny < im.height and px[nx, ny][3] == 255:
                    out.putpixel((x, y), INK)
                    break
    return out


## No building is lower than the three rows of tiles the lowest of them stands on.
LEAST = 50
GROUND_FLOOR = 24
FLOOR = 17


def build(name, spec):
    """Draws one building from its spec: see BUILDINGS."""
    tiles = int(name.rsplit("_", 1)[1])
    wide = tiles * S
    floors = spec.get("floors", 1)
    roof_kind = spec.get("roof", "flat")
    deep = spec.get("deep", 18 if roof_kind in PITCHED else 12)
    walls = GROUND_FLOOR + FLOOR * (floors - 1)
    if roof_kind in PITCHED:
        deep = max(deep, LEAST - 2 - walls)
    # A low building with a flat roof gets a taller front instead: a fascia over its windows.
    walls = max(walls, spec.get("least", LEAST) - 2 - deep)
    tall = 1 + deep + walls + 1
    extra_top = spec.get("top", 0)
    im = Image.new("RGBA", (wide, tall + extra_top), CLEAR)
    d = ImageDraw.Draw(im)
    seed = sum(map(ord, name))
    top = 1 + extra_top
    wall_top = top + deep
    bottom = tall + extra_top - 2
    wall(d, spec.get("wall", "plaster"), 2, wide - 3, wall_top, bottom, seed)
    roof(d, roof_kind, 1, wide - 2, top, wall_top - 1, seed)
    if spec.get("band"):
        d.rectangle((2, wall_top + 2, wide - 3, wall_top + 5), fill=spec["band"] + (255,))
        d.line((2, wall_top + 5, wide - 3, wall_top + 5), fill=tone(spec["band"], -0.3))
    if spec.get("base"):
        base = WALLS[spec["base"]] + (255,)
        d.rectangle((2, bottom - GROUND_FLOOR + 3, wide - 3, bottom), fill=base)
        d.line((2, bottom - GROUND_FLOOR + 3, wide - 3, bottom - GROUND_FLOOR + 3), fill=tone(base, 0.25))
        d.rectangle((2, bottom - 2, wide - 3, bottom), fill=tone(base, -0.25))
    columns = spec.get("columns", max(2, tiles // 2))
    centres = [round(wide * (i + 0.5) / columns) for i in range(columns)]
    door_at = spec.get("door_at", wide // 2)
    look = spec.get("windows", "")
    size = spec.get("window", (10, 10))
    for floor in range(1, floors):
        y = bottom - GROUND_FLOOR - FLOOR * floor + 4
        if spec.get("ribbon"):
            d.rectangle((4, y, wide - 5, y + 9), fill=INK)
            d.rectangle((5, y + 1, wide - 6, y + 8), fill=GLASS[0])
            d.line((5, y + 8, wide - 6, y + 8), fill=GLASS[2])
            for x in range(4 + 8, wide - 5, 8):
                d.line((x, y + 1, x, y + 8), fill=INK)
                if spec["ribbon"] != "glass" and (x // 8) % 3 == 0:
                    d.rectangle((x + 1, y + 1, x + 4, y + 8), fill=spec["ribbon"] + (255,))
            d.line((6, y + 4, 8, y + 2), fill=GLASS[1])
        else:
            for cx in centres:
                if size[0]:
                    window(d, cx, y, size[0], size[1], look)
    ground = spec.get("ground", "windows")
    gy = bottom - 14
    if ground == "shop":
        shopfront(d, 5, door_at - 9, gy - 2, bottom - 3, seed)
        if wide - 6 - (door_at + 9) > 8:
            shopfront(d, door_at + 9, wide - 6, gy - 2, bottom - 3, seed + 1)
    elif ground == "glass":
        d.rectangle((5, gy - 4, wide - 6, bottom - 1), fill=INK)
        d.rectangle((6, gy - 3, wide - 7, bottom - 1), fill=GLASS[0])
        for x in range(5 + 9, wide - 6, 9):
            d.line((x, gy - 3, x, bottom - 1), fill=INK)
        d.line((7, gy + 2, 10, gy - 1), fill=GLASS[1])
        d.line((6, bottom - 4, wide - 7, bottom - 4), fill=GLASS[2])
    elif ground == "high":
        d.rectangle((5, gy - 6, wide - 6, gy - 2), fill=INK)
        d.rectangle((6, gy - 5, wide - 7, gy - 3), fill=GLASS[0])
        for x in range(5 + 8, wide - 6, 8):
            d.line((x, gy - 5, x, gy - 3), fill=INK)
    else:
        for cx in centres:
            if abs(cx - door_at) > 12 and size[0]:
                window(d, cx, gy - 1, size[0], size[1], look.replace("balcony", ""))
    kind = spec.get("door", "wood")
    doors = spec.get("doors", 1)
    width = spec.get("door_wide", 12)
    for i in range(doors):
        door(d, door_at + round((i - (doors - 1) / 2) * (width + 1)), bottom, kind, width, spec.get("door_tall", 16))
    if spec.get("awning"):
        awning(d, 4, wide - 5, gy - 7, spec["awning"] + (255,))
    if spec.get("canopy"):
        d.rectangle((door_at - spec["canopy"], bottom - 20, door_at + spec["canopy"], bottom - 18), fill=INK)
        d.line((door_at - spec["canopy"] + 1, bottom - 20, door_at + spec["canopy"] - 1, bottom - 20), fill=(226, 228, 236, 255))
    if spec.get("sign"):
        signboard(d, door_at, wall_top + 3 if floors == 1 else bottom - GROUND_FLOOR + 1, spec["sign"])
    for more in spec.get("more", []):
        more(d, wide, top, wall_top, bottom)
    im = outlined(im)
    ImageDraw.Draw(im).line((1, im.height - 1, wide - 2, im.height - 1), fill=INK)
    return im


def chimney(d, wide, top, wall_top, bottom):
    d.rectangle((wide - 16, top - 4, wide - 11, top + 6), fill=(190, 96, 70, 255))
    d.rectangle((wide - 17, top - 5, wide - 10, top - 4), fill=(226, 150, 110, 255))
    d.line((wide - 11, top - 3, wide - 11, top + 6), fill=(140, 66, 52, 255))


def mailbox(d, wide, top, wall_top, bottom):
    x = wide // 2 + 10
    d.rectangle((x, bottom - 9, x + 4, bottom - 6), fill=INK)
    d.rectangle((x + 1, bottom - 8, x + 3, bottom - 7), fill=(232, 96, 84, 255))
    d.line((x + 2, bottom - 5, x + 2, bottom - 1), fill=INK)


def nest(d, wide, top, wall_top, bottom):
    d.ellipse((6, top - 4, 17, top + 2), fill=(150, 116, 88, 255))
    d.line((7, top - 3, 16, top - 3), fill=(196, 160, 120, 255))
    d.line((8, top - 5, 10, top - 3), fill=(110, 80, 60, 255))


def aerial(d, wide, top, wall_top, bottom):
    d.line((wide - 12, top - 5, wide - 12, top + 4), fill=INK)
    d.line((wide - 15, top - 4, wide - 9, top - 4), fill=INK)
    d.line((wide - 14, top - 2, wide - 10, top - 2), fill=INK)
    d.rectangle((6, top + 4, 11, top + 8), fill=(120, 124, 140, 255))


def cross(d, wide, top, wall_top, bottom):
    cx = wide // 2
    d.rectangle((cx - 5, wall_top + 1, cx + 5, wall_top + 11), fill=INK)
    d.rectangle((cx - 4, wall_top + 2, cx + 4, wall_top + 10), fill=(244, 250, 246, 255))
    d.rectangle((cx - 1, wall_top + 3, cx + 1, wall_top + 9), fill=(60, 180, 140, 255))
    d.rectangle((cx - 3, wall_top + 5, cx + 3, wall_top + 7), fill=(60, 180, 140, 255))


def clock(d, wide, top, wall_top, bottom):
    cx = wide // 2
    d.ellipse((cx - 5, wall_top + 2, cx + 5, wall_top + 12), fill=INK)
    d.ellipse((cx - 4, wall_top + 3, cx + 4, wall_top + 11), fill=(250, 248, 240, 255))
    d.line((cx, wall_top + 7, cx, wall_top + 4), fill=INK)
    d.line((cx, wall_top + 7, cx + 2, wall_top + 8), fill=INK)


def flags(d, wide, top, wall_top, bottom):
    for x in (wide // 2 - 16, wide // 2 + 16):
        d.line((x, bottom - 22, x, bottom), fill=(150, 154, 168, 255))
        d.point((x, bottom - 23), fill=(250, 220, 110, 255))


def crates(d, wide, top, wall_top, bottom):
    for x, fruit in ((4, (232, 124, 44, 255)), (wide - 14, (110, 180, 90, 255))):
        d.rectangle((x, bottom - 5, x + 8, bottom), fill=WOOD[0])
        d.line((x, bottom - 5, x + 8, bottom - 5), fill=WOOD[2])
        for i in range(3):
            d.rectangle((x + 1 + i * 3, bottom - 7, x + 2 + i * 3, bottom - 6), fill=fruit)


def wheel(d, wide, top, wall_top, bottom):
    """The scrap cathedral's round window, its pointed gable and its two towers of drums."""
    cx = wide // 2
    d.polygon([(cx - 26, wall_top), (cx, top - 16), (cx + 26, wall_top)], fill=(150, 110, 84, 255))
    d.line((cx - 26, wall_top, cx, top - 16), fill=(206, 160, 120, 255))
    d.line((cx, top - 16, cx + 26, wall_top), fill=(104, 72, 60, 255))
    d.ellipse((cx - 8, wall_top - 6, cx + 8, wall_top + 10), fill=INK)
    d.ellipse((cx - 6, wall_top - 4, cx + 6, wall_top + 8), fill=(60, 64, 90, 255))
    glass = [(110, 196, 120, 255), (232, 176, 72, 255), (96, 168, 226, 255), (214, 96, 80, 255)]
    for i, (x, y) in enumerate(((-3, -2), (2, -2), (-4, 2), (3, 2), (-1, 5), (-1, 1))):
        d.rectangle((cx + x, wall_top + y, cx + x + 1, wall_top + y + 1), fill=glass[i % 4])
    for x in (3, wide - 15):
        drums = ((88, 148, 150), (176, 104, 62), (150, 154, 168), (232, 176, 72), (176, 104, 62))
        count = (bottom - wall_top) // 10 + 1
        for i in range(count):
            colour = drums[i % len(drums)]
            y = bottom - 9 - i * 10
            d.rectangle((x, y, x + 11, y + 9), fill=colour + (255,))
            d.rectangle((x, y, x + 2, y + 9), fill=tone(colour, 0.25))
            d.rectangle((x + 9, y, x + 11, y + 9), fill=tone(colour, -0.25))
            d.line((x, y + 9, x + 11, y + 9), fill=tone(colour, -0.4))
        foot = bottom - count * 10
        d.polygon([(x - 1, foot), (x + 5, foot - 12), (x + 6, foot - 12), (x + 12, foot)], fill=(150, 154, 168, 255))
        d.line((x - 1, foot, x + 5, foot - 12), fill=(206, 210, 220, 255))
    patches = [(88, 148, 150), (176, 104, 62), (132, 134, 146), (206, 140, 84)]
    r = random.Random(7)
    for y in range(wall_top + 12, bottom - 4, 9):
        for x in range(18, wide - 26, 11):
            if abs(x + 5 - cx) < 12 and y > bottom - 26:
                continue
            colour = patches[r.randrange(4)]
            d.rectangle((x, y, x + 9, y + 7), fill=colour + (255,))
            d.line((x, y, x + 9, y), fill=tone(colour, 0.25))
            d.line((x + 9, y, x + 9, y + 7), fill=tone(colour, -0.25))
            d.point((x + 1, y + 6), fill=tone(colour, -0.4))


## name -> what build() reads: floors, roof (tiles, flat, metal, zinc, dark), wall, columns of
## windows, windows (awning, shutters, balcony), ground (windows, shop, glass, high), door and more.
BUILDINGS = {
    "casa_4": {"roof": "slate", "wall": "plaster", "columns": 2, "door": "wood", "door_at": 40, "more": [chimney, mailbox]},
    "casa_5": {"roof": "moss", "wall": "cream", "columns": 3, "windows": "shutters", "door": "blue", "more": [chimney, mailbox]},
    "casa_6": {"floors": 2, "roof": "plum", "wall": "plaster", "columns": 3, "windows": "shutters", "door": "wood", "door_at": 40, "more": [mailbox]},
    "farm_5": {"roof": "tiles", "wall": "plaster", "columns": 3, "windows": "shutters", "door": "green", "more": [chimney, nest]},
    "block_4": {"floors": 3, "wall": "brick", "columns": 2, "windows": "awning", "door": "glass", "door_wide": 16, "more": [aerial]},
    "block_6": {"floors": 3, "wall": "brick", "columns": 4, "windows": "awning", "door": "glass", "door_at": 40, "more": [aerial]},
    "brick_4": {"floors": 2, "roof": "tiles", "wall": "flint", "columns": 2, "windows": "balcony", "door": "wood", "door_wide": 16},
    "factory_8": {"floors": 2, "roof": "tiles", "wall": "flint", "columns": 5, "windows": "balcony", "door": "arch", "door_wide": 16, "door_tall": 18, "door_at": 72},
    "shop_4": {"wall": "cream", "ground": "shop", "door": "glass", "door_at": 40, "awning": (232, 124, 44), "sign": 30, "more": [crates]},
    "vet_4": {"wall": "white", "ground": "shop", "door": "glass", "door_at": 32, "door_wide": 16, "band": (110, 206, 170), "more": [cross]},
    "rambla_7": {"floors": 2, "roof": "dark", "wall": "panels", "base": "stone", "ground": "shop", "ribbon": "glass", "door": "glass", "doors": 2, "canopy": 18},
    "poli_7": {"floors": 2, "roof": "metal", "deep": 16, "wall": "cream", "ground": "high", "ribbon": "glass", "door": "blue", "doors": 2, "band": (60, 120, 200)},
    "central_7": {"floors": 2, "ribbon": "glass", "roof": "dark", "deep": 8, "wall": "white", "ground": "glass", "door": "glass", "doors": 4, "door_wide": 10, "band": (48, 60, 110), "least": 66},
    "hospital_7": {"floors": 3, "wall": "white", "ribbon": "glass", "ground": "glass", "door": "glass", "doors": 2, "canopy": 20, "more": [cross]},
    "ayuntamiento_6": {"floors": 3, "wall": "brick", "columns": 5, "window": (8, 8), "door": "glass", "door_wide": 14, "door_at": 56, "more": [flags]},
    "library_6": {"floors": 3, "roof": "zinc", "wall": "concrete", "ribbon": (232, 150, 70), "ground": "glass", "door": "glass", "door_wide": 14, "door_at": 40},
    "station_7": {"roof": "flat", "wall": "concrete", "ground": "glass", "door": "glass", "doors": 2, "band": (36, 150, 150), "deep": 14, "more": [clock]},
    "iglesia_6": {"floors": 2, "roof": "tiles", "wall": "flint", "columns": 2, "window": (0, 0), "door": "arch", "door_wide": 16, "door_tall": 18, "door_at": 40, "top": 18, "least": 80, "more": [nest]},
    "ermita_5": {"roof": "tiles", "wall": "plaster", "columns": 2, "door": "wood", "door_wide": 14, "door_at": 33, "top": 10},
    "catedral_7": {"floors": 3, "roof": "flat", "deep": 4, "wall": "scrap", "columns": 1, "window": (0, 0), "door": "steel", "door_wide": 16, "door_tall": 20, "top": 18, "least": 96, "more": [wheel]},
}


def main(args):
    made = {name: build(name, spec) for name, spec in BUILDINGS.items()}
    if "--sheet" in args:
        across = sum(im.width + 8 for im in made.values())
        sheet = Image.new("RGBA", (across, max(im.height for im in made.values()) + 8), (112, 188, 108, 255))
        x = 4
        for im in made.values():
            sheet.alpha_composite(im, (x, sheet.height - 4 - im.height))
            x += im.width + 8
        sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST).convert("RGB").save(args[args.index("--sheet") + 1])
    print(BUILDINGS, len(made))


if __name__ == "__main__":
    main(sys.argv[1:])
