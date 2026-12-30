"""The pictures of San Fernando de Henares and of the Cañada, drawn by code: the front of the Royal Factory, the
weavers' houses, the hospital, the king, the trees and what stands in their streets.

  .venv/bin/python engine/lillomon/tools/generate_sanfernando.py [name ...]   (no names: all; from anywhere)

Everything is drawn at the world's grain, one art pixel a screen pixel, three tones a material lit from the top left
and an ink outline. Nothing here is billed."""
import math
import random
import sys

from PIL import Image, ImageDraw

from generate_meco import recoloured
from kit import (ASSETS, B, BUILDINGS, CLEAR, D, INK, IRON, L, STONE, WOOD, WOOD_INK, block, bricks, grounded,
                 outlined, rgba, sheet, speckle)

PALE_STONE = ((240, 230, 204), (216, 202, 170), (168, 150, 118))
RENDER = ((232, 230, 224), (212, 210, 204), (172, 170, 170))
BLIND = ((186, 206, 194), (150, 178, 168), (108, 138, 134))
DEEP = (40, 34, 48, 255)


def mix(a, b, share):
    """The colour a `share` of the way from `a` to `b`."""
    return tuple(round(p + (q - p) * share) for p, q in zip(a, b))


def tint(art, box, colour):
    """Washes `box` with a see-through `colour`, over what is already solid there."""
    wash = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(wash).rectangle(box, fill=colour)
    wash.putalpha(Image.composite(wash.getchannel("A"), Image.new("L", art.size, 0), art.getchannel("A").point(lambda a: 255 if a else 0)))
    art.alpha_composite(wash)


def dressed(art, box, m, seed, course=9):
    """Fills `box` with big smooth blocks of old limestone, their joints barely showing, streaked by the rain."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    rng = random.Random(seed)
    d.rectangle(box, fill=B(m))
    joint = rgba(mix(m[1], m[2], 0.38))
    for row, y in enumerate(range(y0, y1 + 1, course)):
        foot = min(y + course - 1, y1)
        x = x0 - (row % 2) * 11
        while x <= x1:
            wide = rng.randrange(19, 27)
            left, right = max(x, x0), min(x + wide - 1, x1)
            if right > left:
                face = rng.choice((m[1], m[1], mix(m[1], m[0], 0.35), mix(m[1], m[0], 0.55), mix(m[1], m[2], 0.16)))
                d.rectangle((left, y, right, foot), fill=rgba(face))
                d.line((left, y, right, y), fill=rgba(mix(face, m[0], 0.5)))
                d.line((left, foot, right, foot), fill=joint)
                d.line((right, y, right, foot), fill=joint)
            x += wide
    speckle(art, box, [m[0], mix(m[1], m[2], 0.35)], 0.03, seed)


def stains(art, x0, x1, y, seed, deep=9):
    """Dark rain streaks under a ledge at `y`."""
    rng = random.Random(seed)
    px = art.load()
    for x in range(x0, x1 + 1):
        for k in range(rng.choice((0, 1, 1, 2, 3, deep if rng.random() < 0.25 else 2))):
            r, g, b, a = px[x, y + k]
            if a:
                px[x, y + k] = rgba(mix((r, g, b), (92, 82, 74), 0.34 - 0.03 * k))


def tall_window(d, x0, y0, x1, y1, m, blind=True):
    """A tall window in a moulded stone frame with a little hood over it."""
    d.rectangle((x0 - 3, y0 - 4, x1 + 3, y1 + 3), fill=D(m))
    d.rectangle((x0 - 2, y0 - 3, x1 + 2, y1 + 2), fill=L(m))
    d.rectangle((x0 - 4, y0 - 6, x1 + 4, y0 - 4), fill=INK)
    d.line((x0 - 3, y0 - 5, x1 + 3, y0 - 5), fill=L(m))
    pane(d, x0, y0, x1, y1, blind)
    d.line((x0 - 3, y1 + 3, x1 + 3, y1 + 3), fill=INK)


def pane(d, x0, y0, x1, y1, blind=True):
    d.rectangle((x0, y0, x1, y1), fill=INK)
    if blind:
        d.rectangle((x0 + 1, y0 + 1, x1 - 1, y1 - 1), fill=B(BLIND))
        for x in range(x0 + 2, x1 - 1, 2):
            d.line((x, y0 + 2, x, y1 - 1), fill=L(BLIND) if x < (x0 + x1) // 2 else D(BLIND))
    else:
        d.rectangle((x0 + 1, y0 + 1, x1 - 1, y1 - 1), fill=(74, 104, 136, 255))
        d.line((x0 + 2, y0 + 6, x0 + 5, y0 + 2), fill=(166, 200, 222, 255))
        d.line(((x0 + x1) // 2, y0 + 1, (x0 + x1) // 2, y1 - 1), fill=INK)
    d.line((x0 + 1, y0 + 1, x1 - 1, y0 + 1), fill=(66, 84, 92, 255))


def low_arched(d, x0, y0, x1, y1, m):
    """A window with a low curved head, framed in stone."""
    for grow, fill in ((3, D(m)), (2, L(m)), (0, INK)):
        d.rectangle((x0 - grow, y0 - grow + 2, x1 + grow, y1 + min(grow, 2)), fill=fill)
        d.line((x0 - grow + 2, y0 - grow, x1 + grow - 2, y0 - grow), fill=fill)
        d.line((x0 - grow + 1, y0 - grow + 1, x1 + grow - 1, y0 - grow + 1), fill=fill)
    d.rectangle((x0 + 1, y0 + 2, x1 - 1, y1 - 1), fill=B(BLIND))
    d.line((x0 + 3, y0 + 1, x1 - 3, y0 + 1), fill=B(BLIND))
    for x in range(x0 + 2, x1 - 1, 2):
        d.line((x, y0 + 3, x, y1 - 1), fill=L(BLIND) if x < (x0 + x1) // 2 else D(BLIND))
    d.line((x0 + 1, y0 + 2, x1 - 1, y0 + 2), fill=(66, 84, 92, 255))
    d.line((x0 - 4, y1 + 2, x1 + 4, y1 + 2), fill=INK)
    d.line((x0 - 3, y1 + 1, x1 + 3, y1 + 1), fill=L(m))


def flag(d, x, y, cloth):
    """A plain flag hanging from a slanting pole fixed to the wall at (x, y)."""
    d.line((x, y, x + 5, y - 15), fill=INK)
    light, base, dark = cloth
    d.polygon([(x + 5, y - 15), (x + 12, y - 11), (x + 11, y - 1), (x + 7, y + 3), (x + 4, y - 5)], fill=INK)
    d.polygon([(x + 5, y - 13), (x + 11, y - 10), (x + 10, y - 2), (x + 7, y + 1), (x + 5, y - 6)], fill=rgba(base))
    d.line((x + 6, y - 12, x + 7, y - 1), fill=rgba(light))
    d.line((x + 10, y - 9, x + 9, y - 2), fill=rgba(dark))


def ledge(d, x0, x1, y, high, m):
    d.rectangle((x0 - 1, y - 1, x1 + 1, y + high), fill=INK)
    d.rectangle((x0, y, x1, y + high - 1), fill=B(m))
    d.line((x0, y, x1, y), fill=L(m))
    d.line((x0, y + high - 1, x1, y + high - 1), fill=D(m))


def factory():
    """The front of the Royal Factory, today the town hall: a carved block of pale limestone with rounded corners, flat
    on top, between two long plain wings, 352 x 156. The door is on the middle tile."""
    art, d = sheet(352, 156)
    foot = 147
    m = PALE_STONE
    # the wings: smooth render, a thin coping and two rows of windows, ending in the old stone
    for x0, x1 in ((0, 98), (253, 351)):
        d.rectangle((x0, 40, x1, foot), fill=INK)
        d.rectangle((x0 + 1, 41, x1 - 1, foot), fill=B(RENDER))
        speckle(art, (x0 + 1, 41, x1 - 1, foot), [RENDER[0], mix(RENDER[1], RENDER[2], 0.3)], 0.035, f"wing-{x0}")
    for x0, x1 in ((1, 20), (331, 350)):
        dressed(art, (x0, 41, x1, foot), m, f"end-{x0}")
        inner = x1 if x0 == 1 else x0
        d.line((inner, 41, inner, foot), fill=D(m))
    for x0, x1 in ((0, 98), (253, 351)):
        ledge(d, x0 + 1, x1 - 1, 38, 4, RENDER)
        stains(art, x0 + 1, x1 - 1, 43, f"wing-{x0}", 5)
        d.line((x0 + 1, 95, x1 - 1, 95), fill=D(RENDER))
        d.line((x0 + 1, 96, x1 - 1, 96), fill=L(RENDER))
    for x in (6, 33, 57, 81, 262, 286, 310, 337):
        frame = m if x in (6, 337) else RENDER
        tall_window(d, x, 57, x + 8, 83, frame)
        low_arched(d, x, 107, x + 8, 134, frame)
    # the block in the middle, its corners turning away from the light
    x0, x1 = 97, 254
    d.rectangle((x0, 25, x1, foot), fill=INK)
    dressed(art, (x0 + 1, 26, x1 - 1, foot), m, "front")
    px = art.load()
    for y in range(26, foot + 1):
        for k in range(11):
            r = px[x0 + 1 + k, y]
            px[x0 + 1 + k, y] = rgba(mix(r[:3], m[0], 0.5 - 0.05 * k)) if k > 3 else rgba(mix(r[:3], m[2], 0.42 - 0.1 * k))
            r = px[x1 - 1 - k, y]
            px[x1 - 1 - k, y] = rgba(mix(r[:3], (120, 104, 96), 0.62 - 0.055 * k))
    # drafted strips part the bays
    for x in (112, 137, 208, 233):
        for y0, y1 in ((36, 83), (95, foot)):
            for y in range(y0, y1, 8):
                block(d, (x, y, x + 6, min(y + 6, y1)), m)
            d.rectangle((x - 1, y0 - 3, x + 7, y0 - 1), fill=L(m))
            d.line((x - 1, y0 - 1, x + 7, y0 - 1), fill=D(m))
            d.line((x + 7, y0, x + 7, y1), fill=rgba(mix(m[1], m[2], 0.7)))
    # the ledge between the floors, and the cornice, both bending round the corners
    ledge(d, x0 - 2, x1 + 2, 85, 6, m)
    stains(art, x0 + 1, x1 - 1, 92, "ledge")
    ledge(d, x0 - 3, x1 + 3, 21, 7, m)
    d.line((x0 - 2, 25, x1 + 2, 25), fill=D(m))
    for y, cut in ((20, 5), (21, 3), (22, 2), (23, 1)):
        for k in range(cut + 1):
            px[x0 - 4 + k, y] = CLEAR
            px[x1 + 4 - k, y] = CLEAR
        px[x0 - 4 + cut + 1, y] = INK
        px[x1 + 4 - cut - 1, y] = INK
    stains(art, x0 + 1, x1 - 1, 29, "cornice", 7)
    speckle(art, (x0 - 1, 21, x1 + 1, 23), [(120, 112, 100)], 0.3, "moss")
    for x in (122, 217):
        tall_window(d, x + 1, 45, x + 11, 76, m, False)
        low_arched(d, x + 1, 107, x + 11, 136, m)
    for x in (146, 197):
        tall_window(d, x, 45, x + 7, 76, m, False)
        low_arched(d, x, 107, x + 7, 136, m)
    for x in (101, 243):
        tall_window(d, x + 1, 45, x + 5, 76, m, False)
        low_arched(d, x + 1, 109, x + 6, 136, m)
    # over the door: the balcony window, and an arched crest with a blank oval
    cx = 175
    d.pieslice((cx - 22, 1, cx + 22, 45), 180, 360, fill=INK)
    d.pieslice((cx - 20, 3, cx + 20, 43), 180, 360, fill=L(m))
    d.pieslice((cx - 17, 6, cx + 17, 40), 180, 360, fill=D(m))
    d.pieslice((cx - 16, 7, cx + 16, 39), 180, 360, fill=B(m))
    d.rectangle((cx - 23, 22, cx + 23, 28), fill=INK)
    block(d, (cx - 22, 23, cx + 22, 27), m)
    d.ellipse((cx - 7, 5, cx + 7, 25), fill=INK)
    d.ellipse((cx - 6, 6, cx + 6, 24), fill=L(m))
    d.ellipse((cx - 4, 8, cx + 5, 23), fill=B(m))
    d.arc((cx - 4, 8, cx + 4, 22), 280, 80, fill=D(m))
    for s in (-1, 1):
        d.arc((cx + s * 11 - 4, 13, cx + s * 11 + 4, 21), 0, 360, fill=D(m))
        d.point((cx + s * 11, 17), fill=D(m))
    d.ellipse((cx - 3, 1, cx + 3, 6), fill=INK)
    d.ellipse((cx - 2, 2, cx + 2, 5), fill=L(m))
    tall_window(d, cx - 8, 42, cx + 8, 80, m, False)
    d.rectangle((cx - 14, 72, cx + 14, 73), fill=INK)
    for x in range(cx - 14, cx + 15, 3):
        d.line((x, 73, x, 84), fill=INK)
    d.line((cx - 13, 74, cx + 13, 74), fill=L(IRON))
    # the doorway: a wide dark mouth under a low curve, its keystone, glass doors
    for grow, fill in ((5, INK), (4, L(m)), (1, D(m)), (0, INK)):
        d.rectangle((cx - 13 - grow, 106 - grow, cx + 13 + grow, foot), fill=fill)
        d.line((cx - 11 - grow, 105 - grow, cx + 11 + grow, 105 - grow), fill=fill)
        d.line((cx - 8 - grow, 104 - grow, cx + 8 + grow, 104 - grow), fill=fill)
    d.rectangle((cx - 12, 107, cx + 12, foot), fill=DEEP)
    d.line((cx - 9, 106, cx + 9, 106), fill=DEEP)
    d.rectangle((cx - 11, 119, cx + 11, foot), fill=(58, 82, 96, 255))
    d.line((cx - 12, 118, cx + 12, 118), fill=B(IRON))
    d.line((cx, 119, cx, foot), fill=INK)
    for x in (cx - 9, cx + 3):
        d.line((x, 128, x + 5, 121), fill=(150, 184, 190, 255))
        d.line((x, 132, x + 6, 124), fill=(104, 138, 148, 255))
    for s in (-3, 3):
        d.line((cx + s, 131, cx + s, 137), fill=(214, 196, 120, 255))
    block(d, (cx - 4, 96, cx + 4, 104), m)
    # four plain flags at the balcony
    red, gold, blue = ((230, 96, 84), (192, 57, 43), (138, 36, 36)), ((250, 214, 110), (227, 178, 60), (178, 130, 36)), ((104, 150, 206), (47, 95, 168), (32, 62, 118))
    for x, cloth in ((cx - 28, gold), (cx - 19, red), (cx + 14, blue), (cx + 23, red)):
        flag(d, x, 82, cloth)
    # the plinth and a step before the door
    d.rectangle((0, foot, 351, 155), fill=INK)
    for x in range(1, 351, 14):
        block(d, (x, foot + 1, min(x + 13, 350), 154), STONE)
    d.rectangle((cx - 22, foot, cx + 22, 155), fill=INK)
    block(d, (cx - 20, foot + 1, cx + 20, 150), m)
    block(d, (cx - 21, 151, cx + 21, 154), m)
    return art


ROSY = ((222, 176, 150), (190, 138, 112), (142, 96, 78))
FLINT = ((244, 238, 222), (222, 212, 190), (168, 156, 136))
CLAY = ((214, 140, 100), (178, 92, 64), (118, 58, 48))
CONCRETE = ((224, 224, 220), (198, 198, 194), (150, 150, 150))
CEDAR = ((112, 160, 124), (58, 104, 84), (34, 68, 62))
PLANE = ((164, 210, 98), (100, 164, 68), (56, 112, 56))
BARK = ((232, 226, 202), (196, 188, 158), (138, 130, 106))
MARBLE = ((250, 248, 240), (222, 216, 202), (164, 156, 146))


def clay_roof(art, box, slope=7):
    """An old clay-tiled roof over `box`, its two ends leaning in by `slope`: farm_5's tiles, recoloured."""
    x0, y0, x1, y1 = box
    tiles = recoloured(Image.open(BUILDINGS / "farm_5.png").convert("RGBA").crop((8, 26, 152, 58)),
                       (84, 44, 44), (182, 96, 68), (232, 156, 116))
    laid = Image.new("RGBA", art.size, CLEAR)
    for x in range(x0, x1 + 1, 144):
        laid.alpha_composite(tiles, (x, y1 - 31))
        if y1 - y0 > 31:
            laid.alpha_composite(tiles.crop((0, 0, 144, y1 - y0 - 31)), (x, y0))
    d = ImageDraw.Draw(art)
    d.polygon([(x0 - 1, y1 + 1), (x0 + slope - 1, y0 - 1), (x1 - slope + 1, y0 - 1), (x1 + 1, y1 + 1)], fill=INK)
    hold = Image.new("L", art.size, 0)
    ImageDraw.Draw(hold).polygon([(x0, y1), (x0 + slope, y0), (x1 - slope, y0), (x1, y1)], fill=255)
    art.paste(laid, (0, 0), hold)
    d.line((x0 + slope, y0, x1 - slope, y0), fill=rgba(CLAY[0]))
    d.line((x0 + slope, y0 + 1, x1 - slope, y0 + 1), fill=rgba(CLAY[2]))


def rough_flint(art, box, seed):
    """A panel of broken flint and lime in its brick frame."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    d.rectangle((x0 - 1, y0 - 1, x1 + 1, y1 + 1), fill=D(ROSY))
    d.rectangle(box, fill=B(FLINT))
    rng = random.Random(seed)
    for _ in range((x1 - x0) * (y1 - y0) // 9):
        x, y = rng.randrange(x0, x1), rng.randrange(y0, y1)
        w = rng.randrange(1, 4)
        d.line((x, y + 1, min(x + w, x1), y + 1), fill=rgba(mix(FLINT[1], FLINT[2], rng.choice((0.5, 0.8, 1.0)))))
        d.line((x, y, min(x + w, x1), y), fill=L(FLINT))


def wall_lantern(d, x, y):
    """An iron lantern on a bracket."""
    d.line((x, y - 5, x, y - 3), fill=INK)
    d.rectangle((x - 3, y - 3, x + 3, y - 2), fill=INK)
    d.polygon([(x - 3, y - 1), (x + 3, y - 1), (x + 2, y + 6), (x - 2, y + 6)], fill=INK)
    d.rectangle((x - 1, y, x + 1, y + 4), fill=(255, 220, 130, 255))
    d.point((x - 1, y), fill=(255, 246, 214, 255))
    d.line((x, y + 7, x, y + 9), fill=INK)


def weavers_houses(tiles, door_at):
    """The houses of the factory's weavers: two floors of rosy brick with panels of rough flint between the windows,
    wooden brackets under one long roof with its dormers. `door_at`: the tiles that have a door."""
    w = tiles * 32
    art, d = sheet(w, 138)
    foot = 129
    d.rectangle((3, 46, w - 4, foot), fill=INK)
    bricks(art, (4, 47, w - 5, foot), ROSY, f"weavers-{tiles}", 4, 9)
    # one bay a tile, flint between each two
    for t in range(tiles):
        cx = t * 32 + 16
        if t:
            for i, (y0, y1) in enumerate(((56, 70), (74, 84), (93, 105), (109, 121))):
                rough_flint(art, (t * 32 - 4, y0, t * 32 + 4, y1), f"{tiles}-{t}-{i}")
        # above, a balcony window under a flat arch of bricks on edge
        d.rectangle((cx - 9, 53, cx + 8, 57), fill=B(ROSY))
        for x in range(cx - 9, cx + 10, 3):
            d.line((x, 53, x, 57), fill=D(ROSY))
        pane(d, cx - 6, 58, cx + 5, 83, False)
        d.line((cx - 6, 70, cx + 5, 70), fill=INK)
        d.rectangle((cx - 8, 74, cx + 7, 75), fill=INK)
        for x in range(cx - 8, cx + 8, 3):
            d.line((x, 75, x, 84), fill=INK)
        d.rectangle((cx - 9, 84, cx + 8, 85), fill=INK)
        # below, a door or a tall window
        for x in range(cx - 9, cx + 10, 3):
            d.line((x, 93, x, 97), fill=D(ROSY))
        if t in door_at:
            d.rectangle((cx - 9, 98, cx + 8, foot), fill=INK)
            d.rectangle((cx - 8, 99, cx + 7, foot), fill=B(WOOD))
            d.rectangle((cx - 8, 99, cx + 7, 105), fill=(74, 104, 136, 255))
            d.line((cx - 6, 104, cx - 3, 100), fill=(166, 200, 222, 255))
            d.line((cx - 8, 106, cx + 7, 106), fill=INK)
            for x in (cx - 6, cx + 1):
                block(d, (x, 109, x + 4, 116), WOOD)
                block(d, (x, 119, x + 4, 126), WOOD)
            d.line((cx - 1, 107, cx - 1, foot), fill=WOOD_INK)
            d.point((cx + 1, 118), fill=(250, 214, 110, 255))
        else:
            pane(d, cx - 6, 98, cx + 5, 122, False)
            for y in (104, 110, 116):
                d.line((cx - 5, y, cx + 4, y), fill=INK)
            d.line((cx - 8, 123, cx + 7, 123), fill=INK)
            d.line((cx - 7, 124, cx + 6, 124), fill=L(FLINT))
    d.rectangle((4, 88, w - 5, 90), fill=B(ROSY))
    d.line((4, 88, w - 5, 88), fill=L(ROSY))
    d.line((4, 91, w - 5, 91), fill=D(ROSY))
    for t in door_at:
        wall_lantern(d, t * 32 + 32 + (0 if t < tiles - 1 else -4), 99)
    # the eaves: shade, wooden brackets, then the roof with a dormer over every other bay
    tint(art, (4, 47, w - 5, 54), (60, 34, 48, 88))
    for x in range(6, w - 6, 8):
        d.rectangle((x, 46, x + 3, 51), fill=WOOD_INK)
        d.line((x, 46, x, 50), fill=B(WOOD))
    clay_roof(art, (1, 14, w - 2, 44))
    d.rectangle((0, 44, w - 1, 47), fill=INK)
    d.line((1, 45, w - 2, 45), fill=B(WOOD))
    for t in range(1, tiles, 2):
        x = t * 32
        d.polygon([(x - 11, 20), (x, 9), (x + 11, 20)], fill=INK)
        d.polygon([(x - 8, 19), (x, 11), (x + 8, 19)], fill=B(CLAY))
        d.line((x - 8, 19, x, 11), fill=L(CLAY))
        d.rectangle((x - 7, 20, x + 7, 36), fill=INK)
        d.rectangle((x - 6, 21, x + 6, 35), fill=B(ROSY))
        d.line((x - 6, 21, x - 6, 35), fill=L(ROSY))
        pane(d, x - 4, 23, x + 4, 33, False)
    # a chimney
    d.rectangle((w - 25, 2, w - 14, 19), fill=INK)
    bricks(art, (w - 24, 5, w - 15, 18), ROSY, "chimney", 4, 6)
    d.rectangle((w - 26, 1, w - 13, 4), fill=INK)
    d.line((w - 25, 2, w - 14, 2), fill=L(FLINT))
    d.line((w - 25, 3, w - 14, 3), fill=B(FLINT))
    # plinth
    d.rectangle((1, foot - 4, w - 2, 137), fill=INK)
    for x in range(2, w - 2, 12):
        block(d, (x, foot - 3, min(x + 11, w - 3), foot + 1), STONE)
    for x in range(-4, w - 2, 12):
        block(d, (max(x, 2), foot + 2, min(x + 11, w - 3), 136), STONE)
    for t in door_at:
        cx = t * 32 + 16
        d.rectangle((cx - 9, foot - 4, cx + 8, foot + 2), fill=INK)
        d.rectangle((cx - 8, foot - 4, cx + 7, foot), fill=B(WOOD))
        d.line((cx - 1, foot - 4, cx - 1, foot), fill=WOOD_INK)
        d.rectangle((cx - 11, foot + 1, cx + 10, 137), fill=INK)
        block(d, (cx - 10, foot + 2, cx + 9, 136), PALE_STONE)
    return art


def weavers_6():
    return weavers_houses(6, (1, 4))


def weavers_4():
    return weavers_houses(4, (2,))


GLASS_WALL = ((104, 140, 168), (58, 84, 112), (34, 48, 74))
CANOPY = ((252, 252, 248), (230, 230, 226), (176, 180, 188))
COLUMN = ((254, 250, 234), (232, 226, 204), (180, 170, 150))
LETTERS = {
    "H": ("101", "101", "111", "101", "101"), "O": ("111", "101", "101", "101", "111"),
    "S": ("111", "100", "111", "001", "111"), "P": ("111", "101", "111", "100", "100"),
    "I": ("1", "1", "1", "1", "1"), "T": ("111", "010", "010", "010", "010"),
    "A": ("111", "101", "111", "101", "101"), "L": ("100", "100", "100", "100", "111"),
    "E": ("111", "100", "110", "100", "111"), "R": ("110", "101", "110", "101", "101"),
}


def lettered(d, x, y, word, face, side, scale=2):
    """`word` in raised square capitals; returns where it ends."""
    for letter in word:
        rows = LETTERS[letter]
        for shift, fill in ((1, side), (0, face)):
            for j, row in enumerate(rows):
                for i, on in enumerate(row):
                    if on == "1":
                        px, py = x + i * scale + shift, y + j * scale + shift
                        d.rectangle((px, py, px + scale - 1, py + scale - 1), fill=fill)
        x += (len(rows[0]) + 1) * scale
    return x


def hospital():
    """The hospital of the Cañada: a thick white canopy across the whole front on a row of tall square columns, pale
    walls with ribbons of glass behind them and a dark glass wing to the left, 256 x 164. The doors are on the
    fifth tile."""
    art, d = sheet(256, 164)
    foot = 155
    # the pale block behind the columns
    d.rectangle((44, 34, 252, foot), fill=INK)
    d.rectangle((45, 35, 251, foot), fill=B(RENDER))
    speckle(art, (45, 35, 251, foot), [RENDER[0], mix(RENDER[1], RENDER[2], 0.3)], 0.03, "ward")
    for y in range(60, foot, 12):
        d.line((45, y, 251, y), fill=rgba(mix(RENDER[1], RENDER[2], 0.45)))
    for y in (54, 82):
        d.rectangle((50, y, 247, y + 15), fill=INK)
        for x in range(51, 246, 14):
            d.rectangle((x, y + 1, min(x + 12, 246), y + 14), fill=(82, 122, 152, 255))
            d.rectangle((x, y + 11, min(x + 12, 246), y + 14), fill=(56, 88, 120, 255))
            d.line((x + 2, y + 8, x + 6, y + 2), fill=(170, 206, 226, 255))
            d.line((x + 4, y + 9, x + 8, y + 3), fill=(120, 164, 192, 255))
    # the ground floor: glass from wall to wall, the doors in the middle
    d.rectangle((50, 110, 247, foot), fill=INK)
    for x in range(51, 246, 14):
        d.rectangle((x, 111, min(x + 12, 246), foot - 1), fill=(96, 144, 172, 255))
        d.rectangle((x, 111, min(x + 12, 246), 116), fill=(48, 72, 100, 255))
        d.rectangle((x, foot - 10, min(x + 12, 246), foot - 1), fill=(70, 110, 140, 255))
        d.line((x + 2, 134, x + 8, 122), fill=(190, 222, 236, 255))
    d.rectangle((125, 113, 146, foot), fill=INK)
    d.rectangle((126, 114, 145, 117), fill=L(IRON))
    for x in (126, 136):
        d.rectangle((x, 119, x + 8, foot), fill=(156, 208, 220, 255))
        d.line((x + 1, 136, x + 6, 124), fill=(232, 248, 250, 255))
        d.line((x + 2, 141, x + 7, 129), fill=(206, 234, 240, 255))
        d.rectangle((x, foot - 7, x + 8, foot), fill=(104, 160, 180, 255))
    d.line((133, 134, 133, 141), fill=INK)
    d.line((138, 134, 138, 141), fill=INK)
    # shade under the canopy
    tint(art, (45, 35, 251, 60), (40, 36, 66, 96))
    tint(art, (45, 61, 251, 80), (40, 36, 66, 42))
    # the dark glass wing, lower and set back
    d.rectangle((1, 62, 46, foot), fill=INK)
    d.rectangle((2, 63, 45, foot), fill=B(GLASS_WALL))
    for y in range(66, foot, 11):
        for x in range(3, 45, 7):
            face = GLASS_WALL[1] if (x // 7 * 3 + y // 11) % 4 else mix(GLASS_WALL[1], GLASS_WALL[0], 0.45)
            d.rectangle((x, y, min(x + 5, 44), min(y + 9, foot - 1)), fill=rgba(face))
            d.line((x, y, min(x + 5, 44), y), fill=rgba(mix(face, GLASS_WALL[0], 0.6)))
            d.line((x, min(y + 9, foot - 1), min(x + 5, 44), min(y + 9, foot - 1)), fill=D(GLASS_WALL))
    d.rectangle((0, 58, 46, 64), fill=INK)
    d.rectangle((1, 59, 45, 62), fill=B(CANOPY))
    d.line((1, 59, 45, 59), fill=L(CANOPY))
    # seven columns
    for i in range(7):
        x = 53 + i * 31
        d.rectangle((x, 33, x + 9, foot + 2), fill=INK)
        d.rectangle((x + 1, 34, x + 8, foot + 1), fill=B(COLUMN))
        d.rectangle((x + 1, 34, x + 3, foot + 1), fill=L(COLUMN))
        d.rectangle((x + 7, 34, x + 8, foot + 1), fill=D(COLUMN))
        for y in range(62, foot, 31):
            d.line((x + 1, y, x + 8, y), fill=rgba(mix(COLUMN[1], COLUMN[2], 0.5)))
        d.rectangle((x + 1, 34, x + 8, 38), fill=D(COLUMN))
    # the canopy
    d.rectangle((38, 7, 255, 36), fill=INK)
    d.rectangle((39, 8, 254, 31), fill=B(CANOPY))
    d.rectangle((39, 8, 254, 9), fill=L(CANOPY))
    d.rectangle((39, 10, 40, 31), fill=L(CANOPY))
    d.rectangle((39, 32, 254, 35), fill=D(CANOPY))
    d.line((39, 32, 254, 32), fill=INK)
    for x in range(70, 254, 31):
        d.line((x, 10, x, 31), fill=rgba(mix(CANOPY[1], CANOPY[2], 0.4)))
    stains(art, 41, 253, 10, "canopy", 3)
    end = lettered(d, 88, 15, "HOSPITAL", (36, 140, 156, 255), (18, 78, 98, 255))
    # a plain mint cross beside the name
    d.rectangle((end + 6, 13, end + 20, 27), fill=INK)
    d.rectangle((end + 7, 14, end + 19, 26), fill=(250, 252, 250, 255))
    d.rectangle((end + 11, 16, end + 15, 24), fill=(56, 178, 132, 255))
    d.rectangle((end + 9, 18, end + 17, 22), fill=(56, 178, 132, 255))
    # the kerb
    d.rectangle((0, foot, 255, 163), fill=INK)
    for x in range(1, 255, 16):
        block(d, (x, foot + 1, min(x + 15, 254), 162), CONCRETE)
    for i in range(7):
        x = 53 + i * 31
        d.rectangle((x - 1, foot - 2, x + 10, foot + 2), fill=INK)
        block(d, (x, foot - 1, x + 9, foot + 1), COLUMN)
    return art


def king():
    """The king who founded the town, in white stone: long curls and no crown, his cloak gathered over one arm and a
    leg forward, on a tall plain pedestal, 52 x 116."""
    art, d = sheet(52, 116)
    m, p = MARBLE, PALE_STONE
    line = (120, 110, 112, 255)
    # pedestal
    block(d, (7, 105, 45, 112), p)
    block(d, (10, 100, 42, 104), p)
    dressed(art, (13, 66, 39, 99), p, "pedestal", 40)
    d.rectangle((35, 66, 39, 99), fill=rgba(mix(p[1], p[2], 0.6)))
    d.line((13, 66, 13, 99), fill=L(p))
    d.rectangle((17, 71, 32, 94), outline=D(p))
    d.line((18, 95, 33, 95), fill=L(p))
    d.line((33, 72, 33, 95), fill=L(p))
    block(d, (9, 60, 43, 65), p)
    d.line((13, 66, 39, 66), fill=D(p))
    block(d, (15, 56, 37, 60), m)
    # the cloak behind, down to the ground on the right
    d.polygon([(32, 24), (36, 30), (36, 42), (39, 55), (30, 55), (30, 36)], fill=D(m))
    d.line((35, 31, 35, 43), fill=B(m))
    d.line((35, 43, 37, 54), fill=B(m))
    d.line((33, 40, 34, 54), fill=line)
    # legs: one straight, one set forward, white stockings under the breeches
    d.polygon([(26, 40), (31, 40), (31, 47), (30, 54), (32, 55), (26, 55), (27, 47)], fill=B(m))
    d.line((30, 42, 30, 53), fill=D(m))
    d.line((26, 46, 31, 46), fill=line)
    d.polygon([(19, 40), (25, 40), (24, 47), (21, 53), (22, 55), (15, 55), (15, 54), (18, 52), (19, 47)], fill=B(m))
    d.line((20, 41, 20, 51), fill=L(m))
    d.line((23, 43, 21, 52), fill=D(m))
    d.line((19, 46, 24, 47), fill=line)
    d.line((25, 42, 25, 48), fill=line)
    # the long coat, its skirt opening over the legs
    d.polygon([(21, 20), (31, 20), (32, 27), (31, 31), (34, 41), (27, 43), (25, 36), (23, 43), (17, 41), (20, 31), (20, 26)], fill=B(m))
    d.polygon([(24, 35), (27, 35), (28, 43), (22, 43)], fill=D(m))
    d.line((21, 21, 21, 30), fill=L(m))
    d.line((20, 32, 18, 40), fill=L(m))
    d.line((31, 22, 31, 29), fill=D(m))
    d.line((31, 32, 33, 40), fill=D(m))
    d.line((28, 33, 28, 41), fill=D(m))
    d.line((26, 21, 26, 34), fill=line)
    for y in (23, 26, 29):
        d.point((24, y), fill=line)
    d.polygon([(20, 30), (32, 28), (32, 31), (20, 33)], fill=L(m))
    d.line((20, 33, 32, 31), fill=line)
    d.line((22, 33, 21, 37), fill=line)
    # the cloak swept over the arm held out to the left
    d.polygon([(22, 19), (16, 20), (10, 25), (7, 27), (8, 31), (10, 36), (11, 43), (15, 45), (18, 38), (20, 28)], fill=B(m))
    d.line((16, 20, 9, 26), fill=L(m))
    d.line((17, 21, 10, 27), fill=L(m))
    d.line((12, 28, 13, 43), fill=line)
    d.line((15, 26, 15, 43), fill=D(m))
    d.line((17, 24, 17, 38), fill=line)
    d.line((10, 30, 11, 36), fill=D(m))
    d.rectangle((6, 27, 9, 30), fill=L(m))
    # the other hand on the hip
    d.polygon([(31, 20), (35, 23), (38, 28), (36, 31), (32, 31), (32, 29), (34, 28), (31, 25)], fill=B(m))
    d.line((32, 21, 36, 25), fill=L(m))
    d.line((37, 28, 35, 31), fill=D(m))
    d.line((32, 26, 34, 28), fill=line)
    # head: a cloud of curls down to the shoulders and no crown
    for box, fill in (((20, 3, 32, 12), B(m)), ((18, 6, 24, 14), B(m)), ((18, 12, 23, 21), B(m)), ((29, 6, 34, 14), D(m)), ((29, 12, 34, 20), D(m))):
        d.ellipse(box, fill=fill)
    d.arc((20, 3, 32, 12), 180, 290, fill=L(m))
    d.arc((18, 6, 24, 14), 150, 260, fill=L(m))
    for x, y in ((20, 9), (22, 12), (20, 15), (22, 18), (24, 5), (28, 5), (31, 9), (32, 13), (31, 17)):
        d.line((x, y, x + 1, y), fill=line)
        d.point((x - 1, y - 1), fill=L(m))
    d.rectangle((24, 8, 29, 14), fill=L(m))
    d.line((25, 15, 28, 15), fill=L(m))
    d.line((24, 7, 29, 7), fill=D(m))
    d.line((29, 9, 29, 14), fill=B(m))
    d.point([(25, 10), (28, 10)], fill=line)
    d.line((27, 11, 27, 12), fill=B(m))
    d.line((26, 14, 27, 14), fill=D(m))
    # the lace at the neck
    d.polygon([(25, 16), (28, 16), (29, 22), (26, 24), (24, 22)], fill=L(m))
    d.line((26, 17, 26, 22), fill=D(m))
    d.line((27, 19, 28, 21), fill=D(m))
    # nothing shows through between the skirts of the coat
    d.rectangle((24, 36, 27, 43), fill=D(m))
    d.line((23, 38, 22, 42), fill=B(m))
    return grounded(outlined(art), (4, 107, 50, 115))


def leaves(art, blobs, m, seed, bite=0.5):
    """Foliage: `blobs` [(cx, cy, rx, ry)] one over another, lit from the top left, ragged at the rim."""
    rng = random.Random(seed)
    px = art.load()
    for cx, cy, rx, ry in blobs:
        for y in range(cy - ry - 1, cy + ry + 2):
            for x in range(cx - rx - 1, cx + rx + 2):
                if not (0 <= x < art.width and 0 <= y < art.height):
                    continue
                u, v = (x - cx) / rx, (y - cy) / ry
                r = u * u + v * v + (rng.random() - 0.5) * bite * 0.5
                if r > 1:
                    continue
                light = -0.62 * u - 0.78 * v + (rng.random() - 0.5) * 0.55
                px[x, y] = rgba(m[0] if light > 0.5 else m[1] if light > -0.22 else m[2])


def cedar():
    """An old cedar: a bare leaning trunk and wide flat shelves of dark needles with sky between them, 84 x 108."""
    art, d = sheet(84, 108)
    bark = ((150, 122, 98), (104, 82, 70), (68, 54, 54))
    d.polygon([(38, 104), (40, 60), (41, 14), (44, 14), (46, 60), (49, 104), (53, 106), (34, 106)], fill=B(bark))
    d.line((40, 20, 39, 103), fill=L(bark))
    d.line((46, 50, 48, 104), fill=D(bark))
    d.line((47, 60, 49, 104), fill=D(bark))
    for y, x0, x1 in ((72, 14, 72), (54, 12, 68), (36, 22, 66)):
        d.line((43, y + 8, x0 + 8, y), fill=D(bark), width=2)
        d.line((43, y + 6, x1 - 8, y - 2), fill=B(bark), width=2)
    shelves = [[(20, 74, 17, 6), (8, 78, 7, 4), (35, 71, 12, 5)], [(62, 69, 17, 6), (76, 73, 6, 4), (49, 67, 10, 5)],
               [(19, 54, 16, 6), (33, 51, 12, 5), (7, 58, 6, 4)], [(59, 48, 17, 6), (73, 52, 7, 4), (46, 46, 10, 5)],
               [(27, 35, 14, 6), (15, 38, 7, 4), (40, 33, 10, 5)], [(56, 29, 14, 5), (67, 32, 7, 4)],
               [(37, 18, 14, 5), (50, 14, 12, 5), (43, 9, 9, 4)]]
    for i, shelf in enumerate(shelves):
        leaves(art, shelf, CEDAR, f"cedar-{i}", 0.7)
        # the tips droop
        rng = random.Random(f"droop-{i}")
        for cx, cy, rx, ry in shelf:
            for x in range(cx - rx + 1, cx + rx, 3):
                deep = rng.randrange(1, 5)
                if 0 <= x < 84:
                    d.line((x, cy + ry - 2, x, cy + ry - 2 + deep), fill=D(CEDAR))
    return grounded(outlined(art), (22, 100, 64, 107))


def plane_tree():
    """A tree of the promenade: a tall pale trunk in patches that forks high under a broad crown, 72 x 118. Two rows of
    them close over the walk."""
    art, d = sheet(72, 118)
    d.polygon([(31, 113), (33, 70), (32, 52), (40, 52), (39, 70), (41, 113), (45, 116), (27, 116)], fill=B(BARK))
    for a, b in (((34, 66), (18, 44)), ((38, 66), (54, 42)), ((36, 62), (36, 36))):
        d.line((*a, *b), fill=B(BARK), width=4)
        d.line((a[0] - 1, a[1], b[0] - 1, b[1]), fill=L(BARK))
    d.line((33, 68, 32, 113), fill=L(BARK))
    d.line((34, 68, 33, 113), fill=L(BARK))
    d.line((39, 70, 40, 113), fill=D(BARK))
    for x, y in ((36, 73), (34, 81), (37, 86), (35, 93), (37, 99), (34, 104), (36, 109)):
        d.polygon([(x, y), (x + 2, y + 1), (x + 2, y + 4), (x + 1, y + 5), (x, y + 3)], fill=rgba((164, 160, 126)))
        d.line((x + 2, y + 1, x + 2, y + 4), fill=rgba((126, 122, 96)))
    crown = [(36, 34, 30, 22), (16, 42, 15, 13), (56, 42, 15, 13), (36, 48, 24, 9), (22, 24, 16, 13), (50, 24, 16, 13), (36, 14, 18, 12), (28, 34, 12, 9), (48, 36, 12, 9)]
    leaves(art, crown, PLANE, "plane", 0.55)
    # pockets of shade and light, so that it is leaves and not a ball
    rng = random.Random("plane-pockets")
    px = art.load()
    for _ in range(60):
        x, y = rng.randrange(6, 66), rng.randrange(6, 54)
        if px[x, y][3]:
            for dx, dy in ((0, 0), (1, 0), (2, 1), (1, 1)):
                if x + dx < 72 and px[x + dx, y + dy][3]:
                    px[x + dx, y + dy] = D(PLANE) if y > 26 or x > 40 else L(PLANE)
    return grounded(outlined(art), (18, 110, 54, 117))


def planter():
    """A cube of concrete with a small round tree in it, 36 x 62."""
    art, d = sheet(36, 62)
    d.rectangle((16, 26, 19, 42), fill=B(WOOD))
    d.line((16, 26, 16, 42), fill=L(WOOD))
    leaves(art, [(18, 15, 14, 12), (11, 20, 8, 7), (25, 20, 8, 7), (18, 9, 9, 7)], ((158, 206, 112), (92, 152, 80), (50, 100, 64)), "planter", 0.5)
    d.rectangle((5, 38, 30, 41), fill=(92, 66, 52, 255))
    d.rectangle((4, 41, 31, 58), fill=B(CONCRETE))
    d.rectangle((4, 41, 31, 42), fill=L(CONCRETE))
    d.rectangle((26, 43, 31, 58), fill=D(CONCRETE))
    d.line((4, 41, 4, 58), fill=L(CONCRETE))
    speckle(art, (5, 44, 30, 57), [CONCRETE[0], mix(CONCRETE[1], CONCRETE[2], 0.6)], 0.06, "cube")
    return grounded(outlined(art), (2, 54, 34, 61))


def bent_lamp():
    """A tall black street lamp whose mast bends over at the top, 40 x 104."""
    art, d = sheet(40, 104)
    m = ((104, 104, 120), (64, 62, 76), (44, 40, 56))
    points = [(12, 98), (12, 40), (13, 28), (16, 19), (21, 12), (28, 8), (34, 7)]
    for (xa, ya), (xb, yb) in zip(points, points[1:]):
        d.line((xa, ya, xb, yb), fill=B(m), width=3)
        d.line((xa - 1, ya, xb - 1, yb), fill=L(m))
    d.rectangle((8, 94, 16, 100), fill=B(m))
    d.line((8, 94, 16, 94), fill=L(m))
    d.rectangle((27, 6, 37, 10), fill=B(m))
    d.line((27, 6, 37, 6), fill=L(m))
    d.rectangle((28, 11, 36, 12), fill=(255, 238, 170, 255))
    return grounded(outlined(art), (4, 97, 22, 103))


def stone_post():
    """A squat post of worn stone with a cap, at the mouth of a walk, 32 x 42."""
    art, d = sheet(32, 42)
    m = STONE
    d.rectangle((9, 13, 22, 38), fill=B(m))
    d.rectangle((9, 13, 11, 38), fill=L(m))
    d.rectangle((19, 13, 22, 38), fill=D(m))
    speckle(art, (12, 15, 18, 37), [m[0], m[2]], 0.12, "post")
    d.rectangle((7, 9, 24, 13), fill=B(m))
    d.line((7, 9, 24, 9), fill=L(m))
    d.line((7, 13, 24, 13), fill=D(m))
    d.polygon([(9, 8), (13, 5), (18, 5), (22, 8)], fill=L(m))
    # the iron ring of its lost chain
    d.ellipse((12, 19, 18, 26), outline=B(IRON))
    return grounded(outlined(art), (3, 33, 29, 41))


def drove_stone():
    """A milestone of the drove road, a sheep's head cut in it and painted, 36 x 54."""
    art, d = sheet(36, 54)
    m = PALE_STONE
    d.rectangle((5, 16, 30, 49), fill=B(m))
    d.pieslice((5, 4, 30, 30), 180, 360, fill=B(m))
    d.arc((5, 4, 30, 30), 180, 270, fill=L(m))
    d.rectangle((5, 16, 6, 49), fill=L(m))
    d.rectangle((27, 16, 30, 49), fill=D(m))
    speckle(art, (8, 9, 26, 48), [m[0], m[2]], 0.07, "drove")
    wool, face = (252, 250, 238, 255), (84, 70, 78, 255)
    for box in ((9, 12, 17, 20), (13, 9, 22, 18), (18, 12, 26, 20)):
        d.ellipse(box, fill=INK)
    for box in ((10, 13, 16, 19), (14, 10, 21, 17), (19, 13, 25, 19)):
        d.ellipse(box, fill=wool)
    d.polygon([(12, 17), (23, 17), (22, 26), (20, 30), (15, 30), (13, 26)], fill=face)
    d.polygon([(12, 18), (7, 20), (8, 23), (12, 21)], fill=face)
    d.polygon([(23, 18), (28, 20), (27, 23), (23, 21)], fill=face)
    d.rectangle((14, 15, 21, 18), fill=wool)
    for x in (14, 19):
        d.rectangle((x, 21, x + 1, 23), fill=(255, 255, 255, 255))
        d.point((x + 1, 22), fill=INK)
    d.line((16, 28, 19, 28), fill=(150, 126, 132, 255))
    for y in (36, 40, 44):
        d.line((10, y, 23, y), fill=D(m))
        d.line((10, y + 1, 23, y + 1), fill=L(m))
    return grounded(outlined(art), (3, 44, 34, 53))


SLATS = ((214, 164, 110), (178, 124, 80), (120, 80, 58))
GLAZING = ((196, 226, 228), (148, 192, 200), (96, 140, 156))


def library():
    """The library: an old house of the factory's kind with boxes of pale glass risen over its roof and, behind
    its far end, a volume wrapped in wooden slats over a glazed floor, 224 x 176."""
    art, d = sheet(224, 176)
    foot = 167
    # the glass boxes over the roof, drawn first so the old roof stands before them
    for x0, x1, top in ((40, 86, 8), (92, 150, 18)):
        d.rectangle((x0, top, x1, 70), fill=rgba(GLAZING[1]), outline=INK)
        d.polygon([(x0, top), (x1, top), (x1 + 6, top - 5), (x0 + 6, top - 5)], fill=rgba(CANOPY[0]), outline=INK)
        for x in range(x0 + 9, x1, 9):
            d.line((x, top + 1, x, 69), fill=rgba(CANOPY[1]))
        for y in range(top + 10, 70, 12):
            d.line((x0 + 1, y, x1 - 1, y), fill=rgba(CANOPY[1]))
        d.line((x0 + 3, top + 4, x0 + 12, top + 4), fill=rgba(GLAZING[0]))
        d.rectangle((x0 + 1, top + 1, x0 + 3, 69), fill=rgba(GLAZING[0]))
    # the slatted volume behind the far end
    d.rectangle((158, 40, 220, foot), fill=rgba(SLATS[1]), outline=INK)
    for y in range(43, 124, 4):
        d.line((159, y, 219, y), fill=rgba(SLATS[0]))
        d.line((159, y + 2, 219, y + 2), fill=rgba(SLATS[2]))
    d.rectangle((158, 124, 220, foot), fill=rgba(GLASS_WALL[1]), outline=INK)
    for x in range(168, 220, 10):
        d.line((x, 125, x, foot - 1), fill=rgba(CANOPY[2]))
    d.line((160, 128, 176, 128), fill=rgba(GLASS_WALL[0]))
    d.rectangle((156, 121, 222, 124), fill=rgba(CANOPY[1]), outline=INK)
    old = weavers_houses(5, (2,))
    art.alpha_composite(old, (0, 176 - old.height))
    return art


OCHRE = ((246, 224, 176), (230, 200, 144), (190, 154, 104))
TOWER = ((226, 142, 104), (200, 112, 80), (150, 78, 62))
WINE = ((190, 70, 84), (146, 44, 62), (98, 28, 48))
GOLD = ((255, 240, 170), (246, 206, 96), (190, 140, 56))
LOBBY = ((255, 226, 160), (240, 182, 106), (176, 112, 76))


def poster(d, x, y, kind):
    """A playbill in its glazed frame, 22 x 32: a mask, a moon over roofs or a pair of figures, with no words."""
    d.rectangle((x, y, x + 21, y + 31), fill=INK)
    d.rectangle((x + 1, y + 1, x + 20, y + 30), fill=B(GOLD))
    back = {"mask": (72, 112, 148), "moon": (60, 52, 104), "pair": (74, 134, 110)}[kind]
    d.rectangle((x + 3, y + 3, x + 18, y + 28), fill=rgba(back))
    if kind == "mask":
        d.ellipse((x + 6, y + 6, x + 15, y + 18), fill=(250, 244, 226, 255))
        d.point([(x + 8, y + 10), (x + 9, y + 10), (x + 12, y + 10), (x + 13, y + 10)], fill=INK)
        d.arc((x + 8, y + 10, x + 13, y + 15), 20, 160, fill=INK)
    elif kind == "moon":
        d.ellipse((x + 9, y + 5, x + 16, y + 12), fill=(255, 240, 170, 255))
        d.polygon([(x + 3, y + 21), (x + 7, y + 16), (x + 11, y + 21), (x + 14, y + 18), (x + 18, y + 21)], fill=rgba((36, 30, 66)))
    else:
        for cx, tone in ((x + 7, (240, 150, 90)), (x + 14, (240, 214, 120))):
            d.ellipse((cx - 2, y + 7, cx + 2, y + 11), fill=(250, 226, 196, 255))
            d.polygon([(cx - 4, y + 20), (cx, y + 11), (cx + 4, y + 20)], fill=rgba(tone))
    for row, wide in ((23, 12), (25, 8)):
        d.line((x + 11 - wide // 2, y + row, x + 10 + wide // 2, y + row), fill=(250, 244, 226, 255))


def theatre():
    """A town's theatre: a plain ochre front with playbills on both sides of a foyer of lit glass, a canopy with its
    word in bulbs over the doors, and the blind tower of the stage behind, 256 x 172. The doors are on the fourth and
    the fifth tile."""
    art, d = sheet(256, 172)
    foot = 163
    # the tower of the stage, ribbed and with no windows
    d.rectangle((64, 6, 191, 80), fill=INK)
    d.rectangle((65, 7, 190, 80), fill=B(TOWER))
    for x in range(65, 190, 6):
        d.line((x, 12, x, 80), fill=D(TOWER))
        d.line((x + 1, 12, x + 1, 80), fill=L(TOWER))
    block(d, (62, 5, 193, 11), PALE_STONE)
    d.rectangle((61, 4, 194, 4), fill=INK)
    d.line((61, 12, 194, 12), fill=INK)
    # the hall
    d.rectangle((2, 58, 253, foot), fill=INK)
    d.rectangle((3, 59, 252, foot), fill=B(OCHRE))
    speckle(art, (3, 59, 252, foot), [OCHRE[0], mix(OCHRE[1], OCHRE[2], 0.3)], 0.04, "theatre")
    for y in range(74, 150, 15):
        d.line((3, y, 252, y), fill=rgba(mix(OCHRE[1], OCHRE[2], 0.4)))
    block(d, (1, 56, 254, 61), PALE_STONE)
    d.rectangle((0, 55, 255, 55), fill=INK)
    d.line((1, 62, 254, 62), fill=INK)
    tint(art, (3, 63, 252, 66), (60, 34, 48, 80))
    # tall slits of light high on both wings
    for x0 in (12, 206):
        for i in range(4):
            x = x0 + i * 10
            d.rectangle((x, 72, x + 5, 96), fill=INK)
            d.rectangle((x + 1, 73, x + 4, 95), fill=B(GLASS_WALL))
            d.line((x + 1, 73, x + 1, 84), fill=L(GLASS_WALL))
    # the foyer: glass from pier to pier, lamps and a red curtain inside
    d.rectangle((58, 68, 197, foot), fill=INK)
    d.rectangle((60, 70, 195, foot), fill=B(LOBBY))
    d.rectangle((60, 70, 195, 78), fill=L(LOBBY))
    d.rectangle((60, 128, 195, foot), fill=rgba(mix(LOBBY[1], LOBBY[2], 0.5)))
    for x0, x1 in ((60, 82), (174, 195)):
        for x in range(x0, x1 + 1):
            d.line((x, 71, x, foot - 4), fill=(L if x % 5 == 0 else D if x % 5 == 3 else B)(WINE))
    for x in (100, 127, 155):
        d.line((x, 70, x, 76), fill=INK)
        d.ellipse((x - 4, 76, x + 4, 84), fill=(255, 252, 224, 255))
    for x in range(60, 197, 27):
        d.line((x, 70, x, foot), fill=INK)
    # the doors
    for x0 in (100, 130):
        d.rectangle((x0, 122, x0 + 26, foot), fill=INK)
        for x in (x0 + 1, x0 + 14):
            d.rectangle((x, 124, x + 11, foot - 1), fill=B(WINE))
            d.line((x, 124, x, foot - 1), fill=L(WINE))
            d.rectangle((x + 3, 128, x + 8, 146), fill=L(LOBBY))
        d.line((x0 + 11, 148, x0 + 11, 153), fill=L(GOLD))
        d.line((x0 + 15, 148, x0 + 15, 153), fill=L(GOLD))
    # the canopy and its bulbs
    d.rectangle((50, 92, 205, 117), fill=INK)
    d.rectangle((51, 93, 204, 116), fill=B(WINE))
    d.line((51, 93, 204, 93), fill=L(WINE))
    d.line((51, 116, 204, 116), fill=D(WINE))
    for x in range(54, 204, 6):
        for y in (95, 114):
            d.point([(x, y), (x + 1, y)], fill=L(GOLD))
    lettered(d, 93, 97, "TEATRO", (255, 248, 214, 255), D(WINE), 3)
    tint(art, (58, 118, 197, 124), (40, 24, 44, 110))
    # playbills on both wings, a lamp over each pair
    for x, kind in ((4, "mask"), (27, "moon"), (207, "pair"), (230, "mask")):
        poster(d, x, 112, kind)
    for x in (26, 229):
        d.rectangle((x - 5, 103, x + 5, 106), fill=INK)
        d.line((x - 4, 105, x + 4, 105), fill=L(GOLD))
    # plinth and the step before the doors
    d.rectangle((1, foot - 6, 58, foot + 1), fill=INK); d.rectangle((197, foot - 6, 254, foot + 1), fill=INK)
    for x0, x1 in ((2, 57), (198, 253)):
        block(d, (x0, foot - 5, x1, foot), STONE)
    d.rectangle((54, foot, 201, 170), fill=INK)
    block(d, (55, foot + 1, 200, foot + 3), PALE_STONE)
    block(d, (55, foot + 4, 200, 169), STONE)
    return outlined(art)


POOL = ((178, 226, 248), (94, 172, 226), (52, 118, 184))


def clover_pool():
    """The basin of the clover fountain seen from above: three round leaves of stone full of water, joined in the middle,
    96 x 96. Its jet stands on the middle tile."""
    wide, high = 96, 96
    leaves_at = ((48, 28), (25, 60), (71, 60))

    def leaf(grow):
        hold = Image.new("L", (wide, high), 0)
        on = ImageDraw.Draw(hold)
        for cx, cy in leaves_at:
            on.ellipse((cx - 23 + grow, cy - 20 + grow, cx + 23 - grow, cy + 20 - grow), fill=255)
        on.ellipse((34 + grow, 36 + grow, 62 - grow, 62 - grow), fill=255)
        return hold

    art = Image.new("RGBA", (wide, high), CLEAR)
    edge, rim, water, still = leaf(0), leaf(1), leaf(6), leaf(8)
    for drop in range(9, 0, -1):
        art.paste(INK if drop == 9 else D(PALE_STONE) if drop > 5 else rgba(mix(PALE_STONE[1], PALE_STONE[2], 0.6)), (0, drop), edge if drop == 9 else rim)
    art.paste(INK, (0, 0), edge)
    art.paste(L(PALE_STONE), (0, 0), rim)
    art.paste(B(PALE_STONE), (0, 1), leaf(3))
    art.paste(INK, (0, 0), water)
    art.paste(D(POOL), (0, 0), leaf(7))
    art.paste(B(POOL), (0, 2), still)
    d = ImageDraw.Draw(art)
    for cx, cy in leaves_at:
        for dx, dy, half in ((-6, -4, 5), (4, 3, 6), (-3, 8, 4)):
            d.line((cx + dx - half, cy + dy, cx + dx + half, cy + dy), fill=L(POOL))
    d.ellipse((38, 46, 58, 58), outline=L(POOL))
    return art


PICTURES = {
    "buildings/teatro_real_8.png": theatre,
    "buildings/fuente_trebol.png": clover_pool,
    "buildings/real_fabrica_11.png": factory,
    "buildings/tejedores_6.png": weavers_6,
    "buildings/tejedores_4.png": weavers_4,
    "buildings/biblioteca_real_7.png": library,
    "buildings/hospital_8.png": hospital,
    "objects/rey.png": king,
    "objects/cedro.png": cedar,
    "objects/platano.png": plane_tree,
    "objects/macetero_cubo.png": planter,
    "objects/farola_curva.png": bent_lamp,
    "objects/poste_piedra.png": stone_post,
    "objects/mojon_canada.png": drove_stone,
}


def main(names):
    for name, draw in PICTURES.items():
        if not names or any(n in name for n in names):
            draw().save(ASSETS / name)
            print(name)


if __name__ == "__main__":
    main(sys.argv[1:])
