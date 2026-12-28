"""The landmarks of Alcalá, its road, its cloister, its ruins and its island, drawn by code on the pixel of the world
and in its colours (assets/buildings/, assets/objects/, assets/tiles/). Needs Pillow:

    python engine/lillomon/tools/generate_alcala.py [name ...]        (no names: all)

What is open in a gate or an arcade is clear, so whoever walks behind shows through it.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_sanfernando import leaves  # noqa: E402
from generate_torrejon import (GLASS, SLATE, ashlar, band, cone, merlons, mix, ramp5, shaft, slate,  # noqa: E402
                               three, tiles, toned, under, window)
from kit import (ASSETS, BUILDINGS, CLEAR, INK, IRON, SHADOW, WOOD, YELLOW, B, D, L, ball, block, bricks, clock,  # noqa: E402
                 grounded, outlined, rgba, sheet, speckle)

GOLDEN = ramp5((250, 234, 198), (142, 108, 78))
CHALK = ramp5((244, 234, 212), (126, 108, 96))
GATE = ramp5((246, 240, 226), (136, 122, 112))
ROSE = ((222, 178, 158), (204, 156, 136), (160, 114, 104))
BRICK = ((214, 140, 104), (184, 104, 76), (136, 72, 62))
RED_BRICK = ((214, 122, 96), (178, 84, 68), (128, 56, 56))
IRONWORK = (38, 36, 48, 255)
DARK = (58, 46, 54, 255)
BEAM = ((150, 106, 74), (112, 76, 56), (72, 48, 44))
OCHRE = ((240, 208, 150), (220, 182, 122), (170, 130, 88))
CREAM = ((240, 232, 214), (216, 204, 184), (166, 150, 134))
STRAW_BIRD = ((166, 126, 84), (122, 88, 58), (84, 58, 46))
NIGHT_GLASS = (74, 90, 118, 255)


def stork(d, x, foot, left=True):
    """A white stork on its legs, 16 high: black at the tail, red beak and legs."""
    s = -1 if left else 1
    d.line((x, foot - 5, x, foot), fill=(214, 70, 50, 255))
    d.line((x - 2 * s, foot - 5, x - 2 * s, foot), fill=(170, 48, 44, 255))
    d.ellipse((x - 5, foot - 11, x + 5, foot - 4), fill=(250, 250, 244, 255))
    d.polygon([(x - s, foot - 9), (x - 7 * s, foot - 5), (x - 2 * s, foot - 4)], fill=(44, 40, 56, 255))
    d.line((x + 3 * s, foot - 9, x + 4 * s, foot - 14), fill=(250, 250, 244, 255), width=2)
    d.rectangle((min(x + 3 * s, x + 6 * s), foot - 16, max(x + 3 * s, x + 6 * s), foot - 14), fill=(250, 250, 244, 255))
    d.point((x + 5 * s, foot - 15), fill=INK)
    d.line((x + 7 * s, foot - 15, x + 11 * s, foot - 14), fill=(224, 78, 48, 255))


def nest(d, cx, foot, birds=1, seed="nest"):
    """A stork's nest of twigs 24 wide standing on `foot`, with its birds."""
    rng = random.Random(seed)
    if birds:
        stork(d, cx - 3, foot - 5, True)
    if birds > 1:
        stork(d, cx + 5, foot - 5, False)
    d.polygon([(cx - 12, foot - 7), (cx + 12, foot - 7), (cx + 8, foot), (cx - 8, foot)], fill=D(STRAW_BIRD))
    for _ in range(34):
        x, y = cx + rng.randrange(-12, 9), foot - rng.randrange(1, 9)
        d.line((x, y, x + rng.randrange(2, 6), y + rng.randrange(-1, 2)), fill=rgba(rng.choice(STRAW_BIRD)))


def pinnacle(d, cx, foot, high, ramp, wide=3):
    """A stone needle on its block, with a ball on the tip."""
    d.rectangle((cx - wide, foot - 5, cx + wide, foot), fill=rgba(ramp[3]))
    d.line((cx + wide, foot - 5, cx + wide, foot), fill=rgba(ramp[1]))
    d.line((cx - wide - 1, foot - 6, cx + wide + 1, foot - 6), fill=rgba(ramp[4]))
    d.polygon([(cx - wide + 1, foot - 7), (cx + wide - 1, foot - 7), (cx, foot - high + 3)], fill=rgba(ramp[3]))
    d.line((cx - wide + 1, foot - 7, cx, foot - high + 3), fill=rgba(ramp[4]))
    d.line((cx + wide - 1, foot - 7, cx, foot - high + 3), fill=rgba(ramp[1]))
    d.rectangle((cx - 1, foot - high, cx + 1, foot - high + 2), fill=rgba(ramp[4]))
    d.point((cx + 1, foot - high + 2), fill=rgba(ramp[1]))


def opening(d, x0, y0, x1, y1, ramp, fill=DARK, rim=2):
    """A round-headed opening in stone: its ring of voussoirs lit from the left, its reveal in shade."""
    r = (x1 - x0) // 2
    d.rectangle((x0 - rim, y0 + r, x1 + rim, y1), fill=rgba(ramp[3]))
    d.pieslice((x0 - rim, y0 - rim, x1 + rim, y0 + 2 * r + rim), 180, 360, fill=rgba(ramp[3]))
    d.arc((x0 - rim, y0 - rim, x1 + rim, y0 + 2 * r + rim), 180, 285, fill=rgba(ramp[4]))
    d.line((x0 - rim, y0 + r, x0 - rim, y1), fill=rgba(ramp[4]))
    d.line((x1 + rim, y0 + r, x1 + rim, y1), fill=rgba(ramp[1]))
    d.rectangle((x0, y0 + r, x1, y1), fill=fill)
    d.pieslice((x0, y0, x1, y0 + 2 * r), 180, 360, fill=fill)
    if fill != CLEAR:
        d.line((x0, y0 + r, x0, y1), fill=rgba(mix(fill[:3], INK[:3], 0.6)))


def pointed(cx, r, spring, foot):
    """The outline of a pointed arch `r` wide each side of `cx`, its curves struck from the opposite springings."""
    points = [(cx - r, foot), (cx - r, spring)]
    for step in range(1, 7):
        a = math.radians(step * 10)
        points.append((round(cx + r - 2 * r * math.cos(a)), round(spring - 2 * r * math.sin(a) * 0.8)))
    return points + [(2 * cx - x, y) for x, y in reversed(points)]


def grille(d, x, y, w, h, ramp):
    """A window behind an iron grille that stands out from the wall, on its sill."""
    window(d, x, y, w, h, ramp)
    d.rectangle((x - 2, y - 2, x + w + 1, y + h + 1), outline=IRONWORK)
    for i in range(x + 1, x + w, 3):
        d.line((i, y - 2, i, y + h + 1), fill=IRONWORK)
    d.line((x - 2, y + h // 2, x + w + 1, y + h // 2), fill=IRONWORK)


def balcony(d, x, y, w, h, frame, shutters=None):
    """A tall window with an iron balcony before its lower half."""
    d.rectangle((x - 2, y - 2, x + w + 1, y + h), fill=rgba(frame[0]))
    d.line((x + w + 1, y - 2, x + w + 1, y + h), fill=rgba(frame[2]))
    d.rectangle((x, y, x + w - 1, y + h), fill=NIGHT_GLASS)
    d.polygon([(x, y), (x + w // 2, y), (x, y + h // 2)], fill=(122, 150, 180, 255))
    d.line((x + w // 2, y, x + w // 2, y + h), fill=(236, 232, 222, 255))
    d.line((x, y + h // 3, x + w - 1, y + h // 3), fill=(236, 232, 222, 255))
    if shutters:
        for sx in (x - 6, x + w + 2):
            d.rectangle((sx, y - 1, sx + 3, y + h), fill=B(shutters))
            d.line((sx, y - 1, sx, y + h), fill=L(shutters))
            for sy in range(y + 1, y + h, 2):
                d.line((sx + 1, sy, sx + 3, sy), fill=D(shutters))
    top = y + h - 10
    for i in range(x - 5, x + w + 5, 2):
        d.line((i, top, i, y + h), fill=IRONWORK)
    d.line((x - 6, top, x + w + 5, top), fill=IRONWORK)
    d.rectangle((x - 6, y + h, x + w + 5, y + h + 1), fill=IRONWORK)
    d.line((x - 5, y + h + 2, x + w + 5, y + h + 2), fill=(60, 44, 52, 120))


def gallery_window(d, x, y, w, h):
    """A glazed balcony hung on the wall: white frames, small panes and a dark skirt."""
    d.rectangle((x - 1, y - 3, x + w, y + h + 3), fill=INK)
    d.rectangle((x, y - 2, x + w - 1, y), fill=(206, 200, 192, 255))
    d.rectangle((x, y + 1, x + w - 1, y + h), fill=(246, 244, 236, 255))
    step = (w - 2) / 3
    for i in range(3):
        for j in range(3):
            x0, y0 = round(x + 2 + i * step), y + 3 + j * ((h - 11) // 3)
            d.rectangle((x0, y0, x0 + round(step) - 3, y0 + (h - 11) // 3 - 2), fill=(96, 122, 154, 255))
            d.point((x0, y0), fill=(190, 214, 232, 255))
    d.rectangle((x, y + h - 7, x + w - 1, y + h), fill=(74, 70, 84, 255))
    d.line((x, y + h - 7, x + w - 1, y + h - 7), fill=(122, 118, 130, 255))
    d.line((x + w - 1, y + 1, x + w - 1, y + h), fill=(170, 168, 172, 255))
    d.rectangle((x + 2, y + h + 1, x + w - 3, y + h + 2), fill=IRONWORK)


# ---------------------------------------------------------------- the old college


def pair_of_columns(art, x, y0, y1, ramp):
    """Two slim half columns on one base, 12 wide."""
    d = ImageDraw.Draw(art)
    d.rectangle((x - 1, y0, x + 12, y1), fill=rgba(ramp[1]))
    for at in (x, x + 6):
        shaft(art, at, at + 4, y0 + 3, y1 - 4, ramp)
    d = ImageDraw.Draw(art)
    d.rectangle((x - 2, y0, x + 13, y0 + 3), fill=rgba(ramp[4]))
    d.line((x - 2, y0 + 3, x + 13, y0 + 3), fill=rgba(ramp[1]))
    d.rectangle((x - 2, y1 - 4, x + 13, y1), fill=rgba(ramp[3]))
    d.line((x - 2, y1 - 4, x + 13, y1 - 4), fill=rgba(ramp[4]))
    d.line((x + 13, y0, x + 13, y1), fill=rgba(ramp[1]))


def college():
    """The front of the old college: golden stone in three storeys parted by paired columns, a gallery of small arches
    along the top, a pediment and a row of needles against the sky, and a brick wing at each end, 288 x 226. The
    door is on the fifth tile."""
    art, d = sheet(288, 226)
    foot = 218
    # the brick wings, lower, with their stone corners and a balustrade
    for x0, x1, seed in ((3, 58, "west"), (229, 284, "east")):
        bricks(art, (x0, 104, x1, foot), BRICK, seed, 4, 9)
        d = ImageDraw.Draw(art)
        ashlar(art, (x0, foot - 24, x1, foot), GOLDEN, seed, 0.55, 8, 15)
        for y in range(104, foot - 24, 9):
            for cx in ((x0, x0 + 6), (x1 - 6, x1)):
                d.rectangle((cx[0], y, cx[1], y + 5), fill=rgba(GOLDEN[3]))
                d.line((cx[0], y + 5, cx[1], y + 5), fill=rgba(GOLDEN[1]))
        band(d, x0 - 2, x1 + 2, 100, GOLDEN, 5)
        band(d, x0, x1, 150, GOLDEN, 3)
        for x in range(x0 + 1, x1 - 1, 6):
            d.rectangle((x, 91, x + 2, 99), fill=rgba(GOLDEN[3]))
            d.line((x + 2, 91, x + 2, 99), fill=rgba(GOLDEN[1]))
        d.rectangle((x0 - 1, 89, x1 + 1, 91), fill=rgba(GOLDEN[4]))
        d.line((x0 - 1, 91, x1 + 1, 91), fill=rgba(GOLDEN[1]))
        for x in (x0 + 14, x1 - 21):
            balcony(d, x, 114, 8, 26, three(GOLDEN))
            grille(d, x, 162, 9, 22, GOLDEN)
    pinnacle(d, 8, 89, 22, GOLDEN)
    pinnacle(d, 280, 89, 22, GOLDEN)
    # the stone front
    ashlar(art, (57, 62, 231, foot), GOLDEN, "front", 0.72, 9, 17, 0.14)
    ashlar(art, (57, foot - 18, 231, foot), GOLDEN, "socle", 0.5, 9, 20, 0.1)
    d = ImageDraw.Draw(art)
    # the gallery under the eaves, a round arch every ten pixels
    d.rectangle((60, 66, 228, 92), fill=rgba(GOLDEN[2]))
    for i in range(16):
        x = 64 + i * 10
        if 134 <= x <= 146:
            continue
        opening(d, x, 71, x + 5, 89, GOLDEN, (72, 56, 60, 255), 1)
        d.line((x + 6, 77, x + 6, 90), fill=rgba(GOLDEN[4]))
    d.rectangle((131, 62, 157, 94), fill=rgba(GOLDEN[3]))
    d.line((131, 62, 131, 94), fill=rgba(GOLDEN[4]))
    d.line((157, 62, 157, 94), fill=rgba(GOLDEN[1]))
    # a plain round shield, with nothing on it, among leaves
    ball(d, (136, 69, 152, 87), three(GOLDEN))
    for sx in (133, 153):
        for y in (70, 76, 82):
            d.line((sx, y, sx + 2, y + 2), fill=rgba(GOLDEN[1]))
    band(d, 55, 233, 92, GOLDEN, 5)
    band(d, 55, 233, 147, GOLDEN, 5)
    for x in (60, 101, 175, 216):
        pair_of_columns(art, x, 98, 146, GOLDEN)
        pair_of_columns(art, x, 153, foot, GOLDEN)
    d = ImageDraw.Draw(art)
    # the side bays: a pedimented window over a grille
    for cx in (87, 201):
        d.polygon([(cx - 12, 110), (cx, 102), (cx + 12, 110)], fill=rgba(GOLDEN[4]))
        d.line((cx, 102, cx + 12, 110), fill=rgba(GOLDEN[1]))
        d.rectangle((cx - 11, 110, cx + 11, 112), fill=rgba(GOLDEN[3]))
        d.rectangle((cx - 9, 113, cx + 9, 142), fill=rgba(GOLDEN[3]))
        grille(d, cx - 5, 115, 11, 23, GOLDEN)
        d.rectangle((cx - 9, 158, cx + 9, 192), fill=rgba(GOLDEN[3]))
        d.line((cx + 9, 158, cx + 9, 192), fill=rgba(GOLDEN[1]))
        d.rectangle((cx - 11, 156, cx + 11, 158), fill=rgba(GOLDEN[4]))
        grille(d, cx - 5, 163, 11, 24, GOLDEN)
    # the middle: the great window between two figures, and the door under its arch
    d.rectangle((118, 98, 170, 146), fill=rgba(GOLDEN[3]))
    speckle(art, (118, 98, 170, 146), [GOLDEN[4], GOLDEN[2]], 0.08, "middle")
    d.polygon([(127, 108), (144, 98), (161, 108)], fill=rgba(GOLDEN[4]))
    d.line((144, 98, 161, 108), fill=rgba(GOLDEN[1]))
    d.line((127, 108, 161, 108), fill=rgba(GOLDEN[1]))
    balcony(d, 137, 112, 14, 32, three(GOLDEN))
    for x in (124, 164):
        opening(d, x - 4, 114, x + 4, 141, GOLDEN, rgba(GOLDEN[0]), 1)
        d.rectangle((x - 5, 141, x + 5, 145), fill=rgba(GOLDEN[4]))
        d.polygon([(x - 3, 140), (x + 3, 140), (x + 2, 123), (x - 2, 123)], fill=rgba(GOLDEN[3]))
        d.line((x + 2, 124, x + 3, 140), fill=rgba(GOLDEN[1]))
        d.line((x - 1, 126, x - 1, 139), fill=rgba(GOLDEN[4]))
        d.rectangle((x - 1, 119, x + 1, 122), fill=rgba(GOLDEN[4]))
    opening(d, 130, 160, 158, foot, GOLDEN, rgba(WOOD[2]), 5)
    d.arc((127, 157, 161, 191), 180, 360, fill=rgba(GOLDEN[1]))
    for x in range(131, 158, 5):
        d.line((x, 170, x, foot), fill=(84, 54, 44, 255))
        d.line((x + 1, 170, x + 1, foot), fill=B(WOOD))
    d.line((144, 161, 144, foot), fill=INK)
    for y in (184, 196, 208):
        for x in range(132, 157, 4):
            d.point((x, y), fill=B(YELLOW))
    d.rectangle((140, 156, 148, 164), fill=rgba(GOLDEN[4]))
    d.line((148, 156, 148, 164), fill=rgba(GOLDEN[1]))
    # the cornice, the pediment and the needles
    band(d, 53, 235, 58, GOLDEN, 6)
    for x in range(58, 232, 6):
        d.rectangle((x, 49, x + 2, 57), fill=rgba(GOLDEN[3]))
        d.line((x + 2, 49, x + 2, 57), fill=rgba(GOLDEN[1]))
    d.rectangle((55, 46, 233, 49), fill=rgba(GOLDEN[4]))
    d.line((55, 49, 233, 49), fill=rgba(GOLDEN[1]))
    d.polygon([(118, 58), (144, 30), (170, 58)], fill=rgba(GOLDEN[3]))
    d.line((118, 58, 144, 30), fill=rgba(GOLDEN[4]), width=3)
    d.line((144, 30, 170, 58), fill=rgba(GOLDEN[1]), width=3)
    d.ellipse((138, 43, 150, 55), fill=rgba(GOLDEN[1]))
    d.ellipse((140, 45, 148, 53), fill=rgba(GOLDEN[4]))
    for x in (59, 84, 109, 179, 204, 229):
        pinnacle(d, x, 46, 33, GOLDEN)
    pinnacle(d, 144, 32, 28, GOLDEN)
    d.rectangle((0, foot + 1, 287, foot + 6), fill=rgba(GOLDEN[2]))
    d.line((0, foot + 1, 287, foot + 1), fill=rgba(GOLDEN[4]))
    d.rectangle((124, foot - 3, 164, foot + 6), fill=rgba(GOLDEN[3]))
    for y in (foot - 3, foot + 1, foot + 5):
        d.line((124, y, 164, y), fill=rgba(GOLDEN[4]))
        d.line((124, y + 1, 164, y + 1), fill=rgba(GOLDEN[1]))
    nest(d, 30, 90, 2, "college")
    return under(outlined(art), lambda s: s.rectangle((2, 214, 287, 225), fill=SHADOW))


# ---------------------------------------------------------------- the church of the storks


def cathedral():
    """The Magistral from its square: a long plain hall of pale stone between stepped buttresses and, towards the
    street, its tower: two bell arches, a balustrade, one arch more, and a cap of slate drawn out to a needle. Storks
    on its ledges, 288 x 312. The door is on the fifth tile."""
    art, d = sheet(288, 312)
    foot = 304
    # a higher nave behind the aisle's roof
    ashlar(art, (22, 150, 196, 190), CHALK, "high", 0.6, 8, 15)
    tiles(art, [(32, 128), (196, 128), (196, 152), (16, 152)])
    d = ImageDraw.Draw(art)
    band(d, 18, 196, 151, CHALK, 4)
    for x in (44, 82, 120, 158):
        opening(d, x, 160, x + 8, 178, CHALK, rgba(GLASS[1]), 2)
    for x in (30, 68, 106, 144, 182):
        d.rectangle((x - 3, 154, x + 3, 190), fill=rgba(CHALK[3]))
        d.line((x + 3, 154, x + 3, 190), fill=rgba(CHALK[1]))
        pinnacle(d, x, 152, 17, CHALK, 2)
    tiles(art, [(12, 182), (198, 182), (198, 206), (4, 206)], 2)
    ashlar(art, (6, 207, 198, foot), CHALK, "aisle", 0.7, 9, 17)
    d = ImageDraw.Draw(art)
    band(d, 3, 198, 205, CHALK, 5)
    for x in (30, 74, 178):
        opening(d, x, 222, x + 10, 256, CHALK, rgba(GLASS[0]), 3)
        d.line((x + 5, 224, x + 5, 256), fill=rgba(CHALK[3]))
        d.rectangle((x + 1, 238, x + 4, 255), fill=rgba(GLASS[1]))
        d.point([(x + 2, 240), (x + 8, 230)], fill=rgba(GLASS[4]))
    for x in (6, 50, 96):
        for wide, y0, y1 in ((10, 211, 244), (13, 244, 276), (16, 276, foot)):
            ashlar(art, (x, y0, x + wide, y1), CHALK, f"{x}-{y0}", 0.84, 8, 9)
            d = ImageDraw.Draw(art)
            d.rectangle((x - 1, y0, x + wide + 1, y0 + 2), fill=rgba(CHALK[4]))
            d.line((x, y0 + 3, x + wide, y0 + 3), fill=rgba(CHALK[0]))
            d.line((x + wide, y0 + 3, x + wide, y1), fill=rgba(CHALK[1]))
            d.line((x + wide + 1, y0 + 3, x + wide + 1, y1), fill=rgba(CHALK[0]))
    # the pointed doorway in its ribbed frame
    ashlar(art, (118, 214, 172, foot), CHALK, "porch", 0.9, 8, 14)
    d = ImageDraw.Draw(art)
    band(d, 115, 175, 211, CHALK, 5)
    for x in (120, 170):
        pinnacle(d, x, 212, 20, CHALK, 2)
    cx = 145
    for r, tone in ((22, CHALK[1]), (19, CHALK[4]), (16, CHALK[2]), (13, (88, 58, 48))):
        d.polygon(pointed(cx, r, 252, foot), fill=rgba(tone))
    for x in range(cx - 11, cx + 13, 4):
        d.line((x, 247, x, foot), fill=(62, 40, 40, 255))
        d.line((x + 1, 248, x + 1, foot), fill=(122, 82, 60, 255))
    d.line((cx, 236, cx, foot), fill=INK)
    for y in (262, 278, 292):
        for x in range(cx - 10, cx + 12, 4):
            d.point((x, y), fill=B(YELLOW))
    # the tower, and the shade of the corner between it and the hall
    x0, x1, mid = 206, 280, 243
    d.rectangle((198, 186, x0, foot), fill=rgba(CHALK[0]))
    ashlar(art, (x0, 134, x1 - 14, foot), CHALK, "tower", 0.8, 9, 17)
    ashlar(art, (x1 - 13, 134, x1, foot), CHALK, "side", 0.42, 9, 11)
    d = ImageDraw.Draw(art)
    for y in (196, 246):
        band(d, x0 - 2, x1 + 2, y, CHALK, 5)
    ashlar(art, (x0 - 3, foot - 14, x1 + 3, foot), CHALK, "foot", 0.6, 7, 16, 0.2)
    d = ImageDraw.Draw(art)
    for x in (x0 + 18, x0 + 44):
        for y in (212, 262):
            d.rectangle((x - 1, y - 1, x + 7, y + 12), fill=rgba(CHALK[4]))
            d.rectangle((x, y, x + 6, y + 11), fill=(50, 42, 56, 255))
    for x in (x0 + 8, x0 + 40):
        opening(d, x, 146, x + 18, 190, CHALK, (50, 42, 58, 255), 4)
        d.line((x + 1, 158, x + 17, 158), fill=B(WOOD))
        d.pieslice((x + 3, 160, x + 15, 178), 180, 360, fill=(150, 122, 78, 255))
        d.rectangle((x + 3, 169, x + 15, 175), fill=(150, 122, 78, 255))
        d.line((x + 5, 164, x + 5, 174), fill=(218, 190, 122, 255))
        d.line((x + 2, 176, x + 16, 176), fill=(96, 74, 56, 255))
        d.rectangle((x + 8, 177, x + 10, 180), fill=(70, 54, 50, 255))
        for i in range(x + 1, x + 18, 3):
            d.line((i, 183, i, 190), fill=IRONWORK)
        d.line((x, 183, x + 18, 183), fill=IRONWORK)
    band(d, x0 - 5, x1 + 5, 128, CHALK, 7)
    # the balustrade and the last stage behind it
    ashlar(art, (x0 + 12, 82, x1 - 20, 128), CHALK, "last", 0.82, 8, 14)
    ashlar(art, (x1 - 19, 82, x1 - 12, 128), CHALK, "last side", 0.42, 8, 9)
    d = ImageDraw.Draw(art)
    opening(d, mid - 8, 91, mid + 8, 120, CHALK, (50, 42, 58, 255), 4)
    d.pieslice((mid - 5, 98, mid + 5, 114), 180, 360, fill=(150, 122, 78, 255))
    d.rectangle((mid - 5, 106, mid + 5, 111), fill=(150, 122, 78, 255))
    for x in range(x0 - 3, x1 + 3, 5):
        d.rectangle((x, 119, x + 2, 127), fill=rgba(CHALK[3]))
        d.line((x + 2, 119, x + 2, 127), fill=rgba(CHALK[1]))
    d.rectangle((x0 - 5, 116, x1 + 5, 118), fill=rgba(CHALK[4]))
    d.line((x0 - 5, 119, x1 + 5, 119), fill=rgba(CHALK[1]))
    for x in (x0 - 2, x1 + 2):
        d.rectangle((x - 3, 112, x + 3, 127), fill=rgba(CHALK[3]))
        ball(d, (x - 3, 105, x + 3, 111), three(CHALK))
    band(d, x0 + 8, x1 - 8, 77, CHALK, 5)
    # slate: a low skirt with a dormer, then the needle
    slate(art, mid, [(52, 7), (60, 13), (68, 21), (77, 32)])
    slate(art, mid, [(14, 1), (34, 4), (52, 8)])
    d = ImageDraw.Draw(art)
    d.line((mid - 8, 52, mid + 8, 52), fill=rgba(SLATE[4]))
    d.rectangle((mid - 4, 62, mid + 4, 73), fill=rgba(SLATE[3]))
    d.polygon([(mid - 6, 63), (mid, 56), (mid + 6, 63)], fill=rgba(SLATE[4]))
    d.rectangle((mid - 2, 65, mid + 2, 73), fill=(40, 40, 60, 255))
    d.line((mid, 1, mid, 16), fill=INK)
    d.line((mid - 3, 4, mid + 3, 4), fill=INK)
    ball(d, (mid - 3, 9, mid + 3, 15), ((255, 236, 140), (224, 178, 72), (150, 100, 44)))
    nest(d, x0 + 2, 117, 1, "ledge")
    nest(d, x1 - 6, 117, 1, "corner")
    nest(d, 66, 130, 1, "roof")
    return under(outlined(art), lambda s: s.rectangle((3, 298, 287, 311), fill=SHADOW))


# ---------------------------------------------------------------- Calle Mayor

PILLARS = (16, 80, 176, 240)
HOUSE_TONES = {"ochre": OCHRE, "cream": CREAM, "rose": ((238, 196, 174), (218, 164, 142), (168, 116, 104)), "sage": ((222, 224, 200), (194, 198, 172), (142, 146, 128))}


def plaster(art, box, m, seed):
    """An old plastered wall: patches worn paler, with a little grain."""
    d = ImageDraw.Draw(art)
    d.rectangle(box, fill=B(m))
    rng = random.Random(seed)
    x0, y0, x1, y1 = box
    for _ in range((x1 - x0) * (y1 - y0) // 260):
        x, y, w = rng.randrange(x0, x1 - 4), rng.randrange(y0, y1), rng.randrange(5, 16)
        d.line((x, y, min(x1, x + w), y), fill=rgba(mix(m[1], m[0], 0.55)))
        d.line((x + 2, y + 1, min(x1, x + w - 2), y + 1), fill=rgba(mix(m[1], m[0], 0.35)))
    speckle(art, box, [m[0], mix(m[1], m[2], 0.35)], 0.03, seed)


def upper_floors(art, x0, x1, y0, y1, wall, bays, seed):
    """Two storeys of one house between x0 and x1; `bays` are the windows of each storey from the left: "b" a balcony,
    "g" a glazed one, "s" a balcony with green shutters."""
    if wall == "brick":
        bricks(art, (x0, y0, x1, y1), BRICK, seed, 3, 8)
    else:
        plaster(art, (x0, y0, x1, y1), HOUSE_TONES[wall], seed)
    d = ImageDraw.Draw(art)
    frame = (CREAM[0], CREAM[1], CREAM[2])
    half = (y1 - y0) // 2
    d.rectangle((x0, y0 + half - 1, x1, y0 + half + 1), fill=rgba(frame[1]))
    d.line((x0, y0 + half + 2, x1, y0 + half + 2), fill=rgba(frame[2]))
    d.line((x0, y0, x0, y1), fill=rgba(frame[0]))
    d.line((x1, y0, x1, y1), fill=INK)
    for floor, row in enumerate(bays):
        top = y0 + floor * half + (7 if floor == 0 else 8)
        for i, kind in enumerate(row):
            cx = round(x0 + (x1 - x0) * (i + 0.5) / len(row))
            if kind == "g":
                gallery_window(d, cx - 11, top - 2, 23, half - 9)
            else:
                balcony(d, cx - 5, top, 11, half - 13, frame, ((112, 158, 112), (68, 114, 84), (44, 78, 64)) if kind == "s" else None)


def eaves(art, x0, x1, y0, y1, seed=0):
    """The edge of a clay roof over its row of wooden brackets."""
    tiles(art, [(x0, y0), (x1, y0), (x1, y1 - 5), (x0, y1 - 5)], seed)
    d = ImageDraw.Draw(art)
    d.rectangle((x0, y1 - 4, x1, y1), fill=D(BEAM))
    for x in range(x0 + 2, x1 - 1, 7):
        d.rectangle((x, y1 - 4, x + 2, y1), fill=B(BEAM))
        d.point((x, y1 - 4), fill=L(BEAM))


def stone_pillar(art, cx, top, foot, half=6):
    """A stout stone pillar of the arcade: a wide capital, a worn shaft and a square plinth."""
    d = ImageDraw.Draw(art)
    shaft(art, cx - half, cx + half - 1, top + 7, foot - 8, CHALK)
    d = ImageDraw.Draw(art)
    for y in range(top + 18, foot - 10, 19):
        d.line((cx - half, y, cx + half - 1, y), fill=rgba(CHALK[1]))
    d.polygon([(cx - half - 4, top), (cx + half + 3, top), (cx + half, top + 7), (cx - half - 1, top + 7)], fill=rgba(CHALK[3]))
    d.line((cx - half - 4, top, cx + half + 3, top), fill=rgba(CHALK[4]))
    d.line((cx - half - 1, top + 7, cx + half, top + 7), fill=rgba(CHALK[0]))
    d.rectangle((cx - half - 3, foot - 8, cx + half + 2, foot), fill=rgba(CHALK[3]))
    d.line((cx - half - 3, foot - 8, cx + half + 2, foot - 8), fill=rgba(CHALK[4]))
    d.rectangle((cx + half, foot - 7, cx + half + 2, foot), fill=rgba(CHALK[1]))


def arcade(houses, seed):
    """Three houses on their arcade, eight tiles of Calle Mayor: what stands over the gallery and the pillars that carry
    it, the gallery itself clear, 256 x 202."""
    art, d = sheet(256, 202)
    x = 0
    for i, (wide, wall, bays, drop) in enumerate(houses):
        eaves(art, x, x + wide - 1, 4 + drop, 24 + drop, i * 2)
        upper_floors(art, x, x + wide - 1, 25 + drop, 108, wall, bays, f"{seed}{i}")
        x += wide
    d = ImageDraw.Draw(art)
    # the long beam and the ends of its joists
    d.rectangle((0, 109, 255, 118), fill=B(BEAM))
    d.line((0, 109, 255, 109), fill=L(BEAM))
    d.rectangle((0, 116, 255, 118), fill=D(BEAM))
    for bx in range(4, 256, 12):
        d.rectangle((bx, 111, bx + 3, 114), fill=D(BEAM))
        d.point((bx, 111), fill=L(BEAM))
    for cx in PILLARS:
        stone_pillar(art, cx, 117, 200)
    d = ImageDraw.Draw(art)
    for bx in (48, 208):
        d.line((bx, 119, bx, 123), fill=INK)
        d.polygon([(bx - 4, 124), (bx + 4, 124), (bx + 3, 133), (bx - 3, 133)], fill=INK)
        d.rectangle((bx - 2, 126, bx + 2, 131), fill=(255, 220, 130, 255))
        d.line((bx - 2, 126, bx - 2, 131), fill=(255, 246, 214, 255))
    return outlined(art)


def arcade_a():
    return arcade([(80, "ochre", ("bb", "bb"), 0), (96, "brick", ("sbs", "bgb"), 4), (80, "cream", ("bg", "gb"), 1)], "a")


def arcade_b():
    return arcade([(96, "rose", ("bbb", "gbg"), 3), (64, "sage", ("ss", "bb"), 0), (96, "ochre", ("gbg", "bbb"), 5)], "b")


def shops(count):
    """The wall at the back of the gallery: the lit windows and doors of its shops, with nothing written on them. Only
    its foot shows under the houses."""
    w = count * 32
    art, d = sheet(w, 128)
    plaster(art, (0, 0, w - 1, 127), ((206, 184, 160), (172, 148, 128), (122, 98, 92)), f"shops{count}")
    d = ImageDraw.Draw(art)
    fronts = [((88, 134, 116), (58, 98, 90), (38, 66, 66)), ((176, 92, 76), (134, 62, 58), (90, 42, 48)), ((104, 128, 170), (70, 90, 132), (46, 60, 96)), ((190, 142, 84), (146, 102, 62), (98, 66, 48))]
    for i in range(count // 2):
        x, m = i * 64 + 3, fronts[i % 4]
        d.rectangle((x, 74, x + 57, 127), fill=INK)
        d.rectangle((x + 1, 75, x + 56, 127), fill=B(m))
        d.line((x + 1, 75, x + 56, 75), fill=L(m))
        d.rectangle((x + 1, 84, x + 56, 86), fill=D(m))
        d.rectangle((x + 4, 88, x + 33, 117), fill=(255, 226, 158, 255))
        d.rectangle((x + 4, 88, x + 33, 92), fill=(255, 244, 206, 255))
        rng = random.Random(f"goods{i}")
        for gx in range(x + 6, x + 31, 6):
            tone = rng.choice([(214, 96, 84), (96, 150, 190), (120, 170, 104), (232, 178, 76), (176, 120, 180), (246, 240, 226)])
            high = rng.randrange(6, 13)
            d.rectangle((gx, 117 - high, gx + 4, 117), fill=rgba(tone))
            d.line((gx, 117 - high, gx, 117), fill=rgba(mix(tone, (255, 255, 255), 0.4)))
        d.rectangle((x + 18, 88, x + 19, 117), fill=D(m))
        d.rectangle((x + 38, 88, x + 53, 127), fill=D(m))
        d.rectangle((x + 40, 90, x + 51, 114), fill=(196, 178, 140, 255))
        d.line((x + 40, 90, x + 40, 114), fill=(255, 236, 190, 255))
        d.point((x + 50, 117), fill=B(YELLOW))
    return art


def colonnade():
    """The arcade across the street, seen from behind and cut open: the clay edge of its roof, the beam and the pillars;
    its gallery is this side of them, 256 x 84."""
    art, d = sheet(256, 84)
    tiles(art, [(0, 2), (255, 2), (255, 20), (0, 20)], 1)
    d = ImageDraw.Draw(art)
    d.line((0, 1, 255, 1), fill=rgba(CHALK[4]))
    d.rectangle((0, 21, 255, 31), fill=B(BEAM))
    d.line((0, 21, 255, 21), fill=INK)
    d.line((0, 22, 255, 22), fill=L(BEAM))
    d.rectangle((0, 29, 255, 31), fill=D(BEAM))
    for x in range(6, 256, 12):
        d.rectangle((x, 24, x + 3, 27), fill=L(BEAM))
        d.point((x + 3, 27), fill=D(BEAM))
    for cx in PILLARS:
        stone_pillar(art, cx, 30, 82, 5)
    return outlined(art)


def gallery_shade():
    """The shade under an arcade: it fades from the wall out to the pillars, 32 x 64."""
    art, _ = sheet(32, 64)
    px = art.load()
    for y in range(64):
        for x in range(32):
            px[x, y] = (40, 30, 62, max(0, 118 - y * 2 + (6 if (x + y) % 2 else 0)))
    return art


def writers_houses():
    """Two old houses of the lower street, doors, grilles and balconies under their clay roofs, 256 x 168."""
    art, d = sheet(256, 168)
    foot = 161
    for x0, x1, wall, top, bays, door in ((2, 127, "ochre", 0, ("bbb",), 1), (128, 253, "brick", 6, ("sbs",), 1)):
        tiles(art, [(x0 + 6, top), (x1 - (0 if x0 < 100 else 6), top), (x1, top + 36), (x0 - (2 if x0 < 100 else 0), top + 36)], x0)
        if wall == "brick":
            bricks(art, (x0, top + 37, x1, foot), BRICK, "writers", 4, 9)
        else:
            plaster(art, (x0, top + 37, x1, foot), HOUSE_TONES[wall], "writers")
        d = ImageDraw.Draw(art)
        d.rectangle((x0 - 1, top + 37, x1 + 1, top + 40), fill=D(BEAM))
        for x in range(x0 + 1, x1, 7):
            d.rectangle((x, top + 37, x + 2, top + 41), fill=B(BEAM))
        for i, kind in enumerate(bays[0]):
            balcony(d, x0 + 17 + i * 38, 56, 12, 30, three(CHALK), ((112, 158, 112), (68, 114, 84), (44, 78, 64)) if kind == "s" else None)
        band(d, x0, x1, 94, CHALK, 3)
        ashlar(art, (x0, 144, x1, foot), CHALK, wall, 0.5, 8, 15)
        d = ImageDraw.Draw(art)
        for x in (x0 + 16, x0 + 92):
            grille(d, x, 108, 15, 26, CHALK)
        dx = x0 + 63
        opening(d, dx - 11, 106, dx + 11, foot, CHALK, B(WOOD), 4)
        for x in range(dx - 8, dx + 11, 4):
            d.line((x, 112, x, foot), fill=D(WOOD))
        d.line((dx, 107, dx, foot), fill=INK)
        d.point([(dx - 3, 138), (dx + 3, 138)], fill=B(YELLOW))
        for lx in (dx - 20, dx + 20):
            d.line((lx, 112, lx, 114), fill=INK)
            d.polygon([(lx - 3, 115), (lx + 3, 115), (lx + 2, 122), (lx - 2, 122)], fill=INK)
            d.rectangle((lx - 1, 117, lx + 1, 120), fill=(255, 220, 130, 255))
    return under(outlined(art), lambda s: s.rectangle((2, 156, 255, 167), fill=SHADOW))


# ---------------------------------------------------------------- the gate, the lone tower and the bandstand


def gate():
    """The Puerta de Madrid: one tall round arch between flat pilasters under a wide pediment, and a low pink wall with
    a blind doorway at each side, balls on its ends, 320 x 176. Its middle two tiles are open."""
    art, d = sheet(320, 176)
    foot = 174
    for side in (0, 1):
        x0, x1 = (4, 92) if side == 0 else (228, 316)
        plaster(art, (x0, 112, x1, foot), ROSE, f"wall{side}")
        ashlar(art, (x0, foot - 11, x1, foot), GATE, f"wall foot{side}", 0.5, 6, 14)
        d = ImageDraw.Draw(art)
        band(d, x0 - 2, x1 + 2, 106, GATE, 6)
        for x in (x0 + 2, x1 - 14):
            ashlar(art, (x, 113, x + 11, foot - 6), GATE, f"post{x}", 0.75, 9, 12, 0.2)
        d = ImageDraw.Draw(art)
        mid = (x0 + x1) // 2
        d.rectangle((mid - 13, 126, mid + 13, foot - 1), fill=rgba(GATE[3]))
        d.line((mid + 13, 126, mid + 13, foot - 1), fill=rgba(GATE[1]))
        d.rectangle((mid - 9, 130, mid + 9, foot - 1), fill=D(ROSE))
        for x in range(mid - 7, mid + 9, 4):
            d.line((x, 131, x, foot - 1), fill=rgba(mix(ROSE[2], INK[:3], 0.35)))
        d.rectangle((mid - 15, 123, mid + 15, 126), fill=rgba(GATE[4]))
        d.line((mid - 15, 127, mid + 15, 127), fill=rgba(GATE[1]))
        end = x0 + 8 if side == 0 else x1 - 8
        d.rectangle((end - 5, 98, end + 5, 106), fill=rgba(GATE[3]))
        d.line((end + 5, 98, end + 5, 106), fill=rgba(GATE[1]))
        ball(d, (end - 6, 86, end + 6, 98), three(GATE))
    # the body of the gate
    ashlar(art, (92, 52, 228, foot), GATE, "body", 0.7, 11, 22, 0.16)
    d = ImageDraw.Draw(art)
    r = 32
    for wide, tone in ((8, 4), (5, 2), (3, 3)):
        d.pieslice((160 - r - wide, 84 - wide, 160 + r + wide, 84 + 2 * r + wide), 180, 360, fill=rgba(GATE[tone]))
    d.rectangle((156, 72, 164, 86), fill=rgba(GATE[4]))
    d.line((164, 72, 164, 86), fill=rgba(GATE[1]))
    # the two pilasters each side, on their bases, and the ledge the arch springs from
    for x in (96, 206):
        ashlar(art, (x, 74, x + 18, foot), GATE, f"pilaster{x}", 0.86, 14, 30, 0.2)
        d = ImageDraw.Draw(art)
        d.line((x + 18, 74, x + 18, foot), fill=rgba(GATE[0]))
        d.line((x, 74, x, foot), fill=rgba(GATE[4]))
        band(d, x - 3, x + 21, 68, GATE, 6)
        ashlar(art, (x - 3, foot - 17, x + 21, foot), GATE, f"base{x}", 0.72, 9, 24, 0.2)
        d = ImageDraw.Draw(art)
        d.line((x - 3, foot - 18, x + 21, foot - 18), fill=rgba(GATE[4]))
    for x0, x1 in ((117, 128), (192, 203)):
        band(d, x0, x1, 112, GATE, 5)
    # the opening, with the inside of its left leg in the light and of its right one in the shade
    d.pieslice((160 - r, 84, 160 + r, 84 + 2 * r), 180, 360, fill=CLEAR)
    d.rectangle((160 - r, 84 + r, 160 + r - 1, foot), fill=CLEAR)
    d.arc((160 - r, 84, 160 + r, 84 + 2 * r), 180, 360, fill=INK)
    for x, tone in ((128, 0), (129, 1), (190, 4), (191, 3)):
        d.line((x, 84 + r, x, foot), fill=rgba(GATE[tone]))
    # the frieze, a blank stone, and the pediment
    band(d, 90, 230, 60, GATE, 4)
    d.rectangle((132, 46, 188, 58), fill=rgba(GATE[4]))
    d.rectangle((134, 48, 186, 57), fill=rgba(GATE[3]))
    band(d, 86, 234, 40, GATE, 6)
    for x in range(90, 232, 6):
        d.rectangle((x, 46, x + 2, 48), fill=rgba(GATE[1]))
    d.polygon([(82, 40), (160, 5), (238, 40)], fill=rgba(GATE[4]))
    d.polygon([(104, 37), (160, 12), (216, 37)], fill=rgba(GATE[2]))
    d.polygon([(112, 37), (160, 16), (208, 37)], fill=rgba(GATE[3]))
    d.line((160, 5, 238, 40), fill=rgba(GATE[1]), width=2)
    d.line((82, 40, 238, 40), fill=rgba(GATE[1]))
    d = ImageDraw.Draw(art)
    nest(d, 160, 8, 0, "gate")
    out = outlined(art)
    ImageDraw.Draw(out).rectangle((131, 120, 189, 175), fill=CLEAR)
    return out


def lone_tower():
    """The tower that was left when its church fell: brick and rubble in strips, a clean brick belfry with a balcony, a
    low clay roof and a tiny lantern with its nest, 64 x 262."""
    art, d = sheet(70, 262)
    foot = 256
    ashlar(art, (5, 122, 58, foot), ramp5((222, 200, 166), (128, 98, 82)), "rubble", 0.62, 5, 8, 0.2)
    speckle(art, (5, 122, 58, foot), [(236, 218, 184), (150, 116, 96), (190, 160, 130)], 0.14, "rubble")
    for x0, x1 in ((5, 17), (46, 58), (28, 35)):
        bricks(art, (x0, 122, x1, foot), BRICK, f"strip{x0}", 3, 7)
    for y in (160, 200):
        bricks(art, (5, y, 58, y + 7), BRICK, f"course{y}", 3, 7)
    d = ImageDraw.Draw(art)
    band(d, 3, 60, 118, CHALK, 5)
    bricks(art, (7, 58, 56, 117), ((230, 152, 114), (202, 120, 88), (152, 82, 68)), "belfry", 3, 7)
    d = ImageDraw.Draw(art)
    d.rectangle((14, 66, 49, 114), outline=(152, 82, 68, 255))
    opening(d, 24, 72, 39, 112, CHALK, (56, 44, 58, 255), 3)
    d.pieslice((27, 80, 36, 94), 180, 360, fill=(150, 122, 78, 255))
    d.rectangle((27, 87, 36, 91), fill=(150, 122, 78, 255))
    for x in range(20, 45, 3):
        d.line((x, 101, x, 113), fill=IRONWORK)
    d.line((19, 101, 44, 101), fill=IRONWORK)
    d.rectangle((19, 113, 44, 115), fill=IRONWORK)
    for y in (140, 182, 220):
        d.rectangle((38, y, 43, y + 9), fill=(56, 44, 58, 255))
        d.line((37, y - 1, 44, y - 1), fill=rgba(CHALK[4]))
    opening(d, 20, 226, 43, foot, CHALK, B(WOOD), 3)
    for x in range(23, 43, 4):
        d.line((x, 232, x, foot), fill=D(WOOD))
    # shade down its right side
    shade = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(shade).rectangle((48, 60, 60, foot), fill=(50, 30, 60, 60))
    art.alpha_composite(shade)
    band(d, 3, 60, 53, CHALK, 5)
    tiles(art, [(27, 38), (36, 38), (63, 53), (0, 53)])
    d = ImageDraw.Draw(art)
    for x in (27, 35):
        d.line((x, 22, x, 38), fill=D(IRON), width=2)
    d.rectangle((26, 21, 37, 23), fill=B(IRON))
    d.pieslice((29, 26, 34, 34), 180, 360, fill=(224, 178, 72, 255))
    d.rectangle((29, 30, 34, 32), fill=(224, 178, 72, 255))
    d.polygon([(24, 21), (38, 21), (31, 12)], fill=rgba(SLATE[2]))
    d.line((24, 21, 31, 12), fill=rgba(SLATE[4]))
    d.line((31, 2, 31, 12), fill=INK)
    d.line((28, 5, 34, 5), fill=INK)
    nest(d, 50, 52, 1, "lone")
    return under(outlined(art), lambda s: s.rectangle((8, 250, 69, 261), fill=SHADOW)).crop((0, 0, 64, 262))


def narrower(art, columns):
    """The picture without those columns of pixels, taken out one here and one there where nothing stands."""
    keep = [x for x in range(art.width) if x not in columns]
    out = Image.new("RGBA", (len(keep), art.height), CLEAR)
    for i, x in enumerate(keep):
        out.paste(art.crop((x, 0, x + 1, art.height)), (i, 0))
    return out


BRONZE = ((168, 142, 116), (116, 92, 78), (70, 54, 54))


def bandstand():
    """The bandstand: eight thin iron posts, a wide eight-sided roof with its lace edge and a pale ceiling, on a white
    stone base, 96 x 132."""
    art, d = sheet(112, 132)
    # the base, eight-sided
    d.polygon([(8, 104), (30, 96), (82, 96), (104, 104), (104, 120), (82, 129), (30, 129), (8, 120)], fill=rgba(CHALK[2]))
    d.polygon([(8, 104), (30, 96), (82, 96), (104, 104), (82, 112), (30, 112)], fill=rgba(CHALK[4]))
    ashlar(art, (30, 113, 82, 128), CHALK, "base", 0.86, 8, 18)
    d = ImageDraw.Draw(art)
    d.polygon([(82, 112), (104, 104), (104, 120), (82, 128)], fill=rgba(CHALK[1]))
    d.polygon([(8, 104), (30, 112), (30, 128), (8, 120)], fill=rgba(CHALK[3]))
    d.polygon([(8, 104), (30, 112), (82, 112), (104, 104), (104, 107), (82, 115), (30, 115), (8, 107)], fill=rgba(CHALK[3]))
    d.line((30, 115, 82, 115), fill=rgba(CHALK[1]))
    for x in (47, 47 + 9):
        d.rectangle((x, 119, x + 7, 125), fill=(74, 64, 74, 255))
    d.ellipse((24, 99, 88, 109), fill=rgba(CHALK[3]))
    # the ceiling seen from below, and a lamp in the middle
    d.polygon([(12, 42), (34, 36), (78, 36), (100, 42), (78, 52), (34, 52)], fill=(236, 226, 204, 255))
    for x in (34, 45, 56, 67, 78):
        d.line((56, 34, x, 52), fill=(200, 184, 160, 255))
    # the posts behind, then those in front, with the rail between them
    for x in (34, 78):
        d.line((x, 44, x, 100), fill=D(BRONZE), width=2)
    for x in range(12, 102, 3):
        y = 92 + (abs(56 - x) * -4 // 44)
        d.line((x, y, x, y + 9), fill=D(BRONZE))
    d.line((10, 88, 34, 92), fill=B(BRONZE), width=2)
    d.line((34, 92, 78, 92), fill=B(BRONZE), width=2)
    d.line((78, 92, 102, 88), fill=B(BRONZE), width=2)
    d.line((56, 40, 56, 54), fill=INK)
    d.ellipse((53, 53, 59, 61), fill=(255, 226, 150, 255), outline=INK)
    for x, foot in ((10, 106), (31, 113), (81, 113), (102, 106)):
        d.rectangle((x - 1, 44, x + 1, foot), fill=B(BRONZE))
        d.line((x - 1, 44, x - 1, foot), fill=L(BRONZE))
        d.rectangle((x - 3, foot - 4, x + 3, foot), fill=D(BRONZE))
        for sx in (-1, 1):
            d.arc((x + (0 if sx > 0 else -12), 48, x + (12 if sx > 0 else 0), 60), 180 if sx > 0 else 270, 270 if sx > 0 else 360, fill=B(BRONZE))
    # the roof: eight slopes, a lace edge and a finial
    top, rim = 14, 36
    edge = [(2, 38), (28, 46), (84, 46), (110, 38), (92, 31), (20, 31)]
    d.polygon([(2, 38), (56, top), (110, 38), (84, 46), (28, 46)], fill=B(BRONZE))
    d.polygon([(2, 38), (56, top), (28, 46)], fill=L(BRONZE))
    d.polygon([(110, 38), (56, top), (84, 46)], fill=D(BRONZE))
    for x in (40, 56, 72):
        d.line((56, top, x, 46), fill=rgba(mix(BRONZE[1], BRONZE[2], 0.5)))
    for a, b in zip(edge[:3], edge[1:4]):
        for x in range(a[0], b[0] + 1):
            y = round(a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0]))
            d.line((x, y, x, y + (8 if x % 6 in (2, 3) else 6 if x % 2 else 3)), fill=B(BRONZE) if x % 3 else D(BRONZE))
            d.point((x, y), fill=L(BRONZE))
    for x, y in ((3, 38), (28, 46), (84, 46), (109, 38)):
        d.line((x, y - 7, x, y), fill=D(BRONZE), width=2)
        d.point((x, y - 8), fill=L(BRONZE))
    d.line((56, 3, 56, top), fill=INK)
    ball(d, (53, 8, 59, 14), BRONZE)
    return narrower(under(outlined(art), lambda s: s.ellipse((4, 112, 111, 131), fill=SHADOW)), [*range(13, 29, 2), *range(84, 100, 2)])


def laredo():
    """The Laredo mansion: rosy brick under stepped battlements, a row of horseshoe windows, corner turrets with white
    caps, and the round clock tower with its dome of green and white scales, 160 x 194."""
    art, d = sheet(176, 194)
    foot = 187
    bricks(art, (34, 84, 156, foot), RED_BRICK, "laredo", 3, 7)
    d = ImageDraw.Draw(art)
    light = (236, 176, 146)
    for y in (118, 142):
        for x in range(34, 157, 8):
            d.polygon([(x, y + 5), (x + 4, y), (x + 8, y + 5)], fill=rgba(light))
            d.polygon([(x + 2, y + 5), (x + 4, y + 2), (x + 6, y + 5)], fill=D(RED_BRICK))
        d.line((34, y + 6, 156, y + 6), fill=rgba(light))
    # stepped battlements
    for x in range(36, 154, 13):
        for wide, y0 in ((9, 76), (5, 71), (1, 67)):
            d.rectangle((x + 5 - wide // 2, y0, x + 5 + wide // 2, 84), fill=B(RED_BRICK))
            d.line((x + 5 - wide // 2, y0, x + 5 + wide // 2, y0), fill=rgba(light))
    d.rectangle((33, 83, 157, 86), fill=rgba(light))
    d.line((33, 86, 157, 86), fill=D(RED_BRICK))
    # horseshoe windows, white in their arches
    def horseshoe(cx, y, r, bottom, fill):
        d.ellipse((cx - r - 3, y - 3, cx + r + 3, y + 2 * r + 3), fill=(246, 234, 214, 255))
        for a in range(200, 345, 24):
            t = math.radians(a)
            d.line((cx + r * math.cos(t), y + r + r * math.sin(t), cx + (r + 3) * math.cos(t), y + r + (r + 3) * math.sin(t)), fill=B(RED_BRICK))
        d.rectangle((cx - r - 1, y + r + 2, cx + r + 1, bottom), fill=(246, 234, 214, 255))
        d.ellipse((cx - r, y, cx + r, y + 2 * r), fill=fill)
        d.rectangle((cx - r + 1, y + r + 3, cx + r - 1, bottom), fill=fill)
    for cx in (52, 72, 124, 144):
        horseshoe(cx, 92, 4, 114, NIGHT_GLASS)
        horseshoe(cx, 150, 5, 174, NIGHT_GLASS)
        d.line((cx, 153, cx, 174), fill=(236, 226, 206, 255))
    horseshoe(82 + 16, 92, 6, 115, NIGHT_GLASS)
    horseshoe(82 + 16, 144, 10, foot, B(WOOD))
    for x in range(90, 108, 4):
        d.line((x, 158, x, foot), fill=D(WOOD))
    d.line((98, 147, 98, foot), fill=INK)
    d.rectangle((34, foot - 7, 86, foot), fill=rgba(CHALK[2]))
    d.rectangle((110, foot - 7, 156, foot), fill=rgba(CHALK[2]))
    d.line((34, foot - 7, 86, foot - 7), fill=rgba(CHALK[4]))
    d.line((110, foot - 7, 156, foot - 7), fill=rgba(CHALK[4]))
    # a turret on the far corner
    def turret(cx, y0, y1, half):
        shaft(art, cx - half, cx + half, y0, y1, ramp5(RED_BRICK[0], RED_BRICK[2]))
        t = ImageDraw.Draw(art)
        for y in range(y0 + 2, y1, 4):
            t.line((cx - half, y, cx + half, y), fill=rgba(mix(RED_BRICK[1], RED_BRICK[2], 0.6)))
        t.rectangle((cx - half - 2, y0 - 3, cx + half + 2, y0), fill=rgba(light))
        t.line((cx - half - 2, y0, cx + half + 2, y0), fill=D(RED_BRICK))
        cone(art, cx, y0 - 20, y0 - 4, half + 1, ramp5((250, 248, 242), (150, 150, 168)))
        t.line((cx, y0 - 26, cx, y0 - 20), fill=INK)
    turret(156, 74, foot - 40, 7)
    d = ImageDraw.Draw(art)
    d.polygon([(149, 147), (163, 147), (156, 157)], fill=D(RED_BRICK))
    # the clock tower
    cx = 28
    shaft(art, cx - 19, cx + 19, 70, foot, ramp5(RED_BRICK[0], RED_BRICK[2]))
    d = ImageDraw.Draw(art)
    for y in range(72, foot, 3):
        d.line((cx - 19, y, cx + 19, y), fill=rgba(mix(RED_BRICK[1], RED_BRICK[2], 0.5)))
        for x in range(cx - 18 + (y // 3 % 2) * 3, cx + 19, 7):
            d.point((x, y + 1), fill=D(RED_BRICK))
    for y in (86, 138):
        d.rectangle((cx - 22, y, cx + 22, y + 5), fill=rgba(light))
        d.line((cx - 22, y, cx + 22, y), fill=(248, 214, 186, 255))
        d.line((cx - 22, y + 6, cx + 22, y + 6), fill=D(RED_BRICK))
        for x in range(cx - 20, cx + 22, 6):
            d.rectangle((x, y + 3, x + 2, y + 5), fill=B(RED_BRICK))
    for x in (cx - 12, cx, cx + 12):
        horseshoe(x, 102, 3, 122, (56, 44, 62, 255))
    horseshoe(cx, 152, 5, 174, NIGHT_GLASS)
    d.rectangle((cx - 20, foot - 7, cx + 20, foot), fill=rgba(CHALK[2]))
    d.line((cx - 20, foot - 7, cx + 20, foot - 7), fill=rgba(CHALK[4]))
    # its dome of scales
    white, green = ramp5((250, 250, 240), (150, 164, 156)), ramp5((132, 190, 138), (46, 88, 74))
    px = art.load()
    for y in range(30, 71):
        half = 22 * math.sqrt(max(0.0, 1 - ((52 - y) / 22.5) ** 2)) if y < 52 else 22
        for x in range(round(cx - half), round(cx + half) + 1):
            n = (x - cx) / max(1.0, half)
            row = (y - 30) // 5
            col = (x - cx + (row % 2) * 4 + 80) // 8
            within = (y - 30) % 5
            edge_of = (x - cx + (row % 2) * 4 + 80) % 8
            light_at = 0.85 - 0.6 * max(0.0, n + 0.3) - (0.25 if within == 4 or edge_of == 0 else 0)
            px[x, y] = toned(white if (row + col) % 2 else green, light_at, x, y)
    d = ImageDraw.Draw(art)
    clock(d, cx, 55, 8)
    d.line((cx, 14, cx, 30), fill=INK)
    ball(d, (cx - 3, 24, cx + 3, 30), three(white))
    return under(outlined(art), lambda s: s.rectangle((8, 181, 175, 193), fill=SHADOW)).crop((6, 0, 166, 194))


# ---------------------------------------------------------------- things of the squares

CYPRESS = ((84, 130, 82), (50, 90, 66), (32, 58, 54))
ORANGE_LEAF = ((116, 168, 84), (70, 122, 66), (44, 80, 56))


def cypress():
    """A cypress: a dark flame of leaves on a short trunk, 30 x 100."""
    art, d = sheet(30, 100)
    d.rectangle((13, 84, 17, 95), fill=(92, 66, 58, 255))
    leaves(art, [(15, 74, 10, 15), (15, 56, 10, 17), (14, 38, 8, 16), (15, 22, 5, 14), (15, 10, 2, 8)], CYPRESS, "cypress", 0.6)
    rng = random.Random("strands")
    px = art.load()
    for _ in range(40):
        x, y = rng.randrange(6, 24), rng.randrange(14, 82)
        for step in range(rng.randrange(3, 7)):
            if y + step < 88 and px[x, y + step][3]:
                px[x, y + step] = D(CYPRESS) if x > 13 else L(CYPRESS)
    return grounded(outlined(art), (4, 90, 28, 98))


def terrace():
    """A café table on the street under its dark blue sunshade, two steel chairs beside it, 60 x 62."""
    art, d = sheet(60, 62)
    blue = ((84, 116, 168), (48, 76, 124), (32, 50, 88))
    for x, s in ((8, 1), (50, -1)):
        d.line((x, 34, x, 57), fill=(150, 160, 176, 255))
        d.line((x + 9 * s, 46, x + 9 * s, 57), fill=(150, 160, 176, 255))
        d.rectangle((min(x, x + 9 * s), 45, max(x, x + 9 * s), 47), fill=(226, 230, 236, 255))
        d.rectangle((min(x, x + s), 34, max(x, x + s), 45), fill=(200, 208, 220, 255))
    d.line((29, 8, 29, 58), fill=(196, 200, 208, 255), width=2)
    d.ellipse((17, 38, 42, 46), fill=(136, 142, 158, 255))
    d.ellipse((17, 36, 42, 44), fill=(236, 238, 240, 255))
    d.ellipse((33, 36, 38, 40), fill=(224, 120, 70, 255))
    d.rectangle((22, 34, 25, 39), fill=(250, 246, 230, 255))
    d.rectangle((23, 57, 36, 59), fill=(92, 96, 112, 255))
    d.polygon([(2, 22), (29, 3), (56, 22), (43, 27), (15, 27)], fill=B(blue))
    d.polygon([(2, 22), (29, 3), (15, 27)], fill=L(blue))
    d.polygon([(56, 22), (29, 3), (43, 27)], fill=D(blue))
    for x0, x1, y0, y1, m in ((2, 15, 22, 27, 0), (15, 43, 27, 27, 1), (43, 56, 27, 22, 2)):
        for x in range(x0, x1 + 1):
            y = round(y0 + (y1 - y0) * (x - x0) / (x1 - x0))
            d.line((x, y, x, y + (4 if x % 6 < 4 else 2)), fill=rgba(blue[m]))
            d.point((x, y), fill=(230, 226, 214, 255))
    d.rectangle((28, 0, 31, 3), fill=L(blue))
    return grounded(outlined(art), (4, 52, 57, 61))


def roses():
    """A bed of roses in its low clipped border, 32 x 32."""
    art, d = sheet(32, 32)
    leaves(art, [(8, 14, 9, 9), (24, 13, 8, 9), (16, 11, 10, 9), (16, 20, 15, 8)], ((110, 170, 88), (68, 126, 72), (42, 84, 60)), "roses", 0.5)
    rng = random.Random("blooms")
    for i, (x, y) in enumerate(((5, 9), (13, 6), (22, 7), (28, 12), (9, 15), (18, 13), (25, 19), (4, 20), (13, 21), (20, 20), (28, 5))):
        x += rng.randrange(-1, 2)
        m = [((250, 150, 150), (222, 74, 86), (158, 40, 66)), ((255, 226, 232), (246, 176, 190), (206, 116, 144)), ((255, 250, 236), (246, 230, 206), (206, 180, 160))][i % 3]
        d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=B(m))
        d.point([(x - 1, y - 1), (x, y - 2)], fill=L(m))
        d.point([(x + 1, y + 1), (x + 2, y)], fill=D(m))
    d.rectangle((0, 25, 31, 30), fill=(68, 114, 66, 255))
    for x in range(0, 32, 3):
        d.line((x, 25, x + 1, 25), fill=(126, 178, 88, 255))
        d.point((x + 1, 28), fill=(44, 82, 58, 255))
    d.line((0, 31, 31, 31), fill=(34, 60, 50, 255))
    return art


def square_lamp():
    """The great lamp of the square: an iron column on a stone foot, with five lanterns, 52 x 106."""
    art, d = sheet(52, 106)
    d.polygon([(14, 100), (38, 100), (35, 86), (17, 86)], fill=rgba(CHALK[3]))
    d.polygon([(30, 100), (38, 100), (35, 86), (30, 86)], fill=rgba(CHALK[1]))
    d.line((17, 86, 35, 86), fill=rgba(CHALK[4]))
    iron = ((112, 116, 128), (66, 68, 84), (42, 42, 58))
    d.rectangle((24, 34, 28, 86), fill=B(iron))
    d.line((24, 34, 24, 86), fill=L(iron))
    d.line((28, 34, 28, 86), fill=D(iron))
    for y, w in ((82, 6), (70, 4), (48, 4)):
        d.rectangle((26 - w, y, 26 + w, y + 3), fill=B(iron))
        d.line((26 - w, y, 26 + w, y), fill=L(iron))
    d.arc((8, 26, 26, 46), 0, 180, fill=B(iron), width=2)
    d.arc((26, 26, 44, 46), 0, 180, fill=B(iron), width=2)
    d.arc((15, 24, 26, 40), 0, 180, fill=D(iron), width=2)
    d.arc((26, 24, 37, 40), 0, 180, fill=D(iron), width=2)
    for x, y in ((9, 36), (43, 36), (17, 30), (35, 30), (26, 20)):
        d.polygon([(x - 5, y - 11), (x + 5, y - 11), (x + 3, y), (x - 3, y)], fill=D(iron))
        d.polygon([(x - 3, y - 10), (x + 3, y - 10), (x + 2, y - 2), (x - 2, y - 2)], fill=(255, 224, 140, 255))
        d.line((x - 2, y - 9, x - 1, y - 3), fill=(255, 250, 220, 255))
        d.polygon([(x - 6, y - 11), (x + 6, y - 11), (x, y - 16)], fill=B(iron))
        d.line((x, y - 18, x, y - 16), fill=B(iron))
    d.line((26, 20, 26, 36), fill=B(iron), width=2)
    return grounded(outlined(art), (9, 95, 45, 105))


def orange_tree():
    """A small orange tree with its fruit in a clay pot, 34 x 52."""
    art, d = sheet(34, 52)
    clay = ((226, 146, 102), (190, 104, 72), (138, 68, 56))
    d.rectangle((15, 24, 18, 38), fill=(112, 80, 62, 255))
    leaves(art, [(17, 14, 13, 11), (9, 19, 8, 7), (25, 19, 8, 7)], ORANGE_LEAF, "orange", 0.5)
    for x, y in ((9, 12), (18, 7), (25, 14), (14, 18), (21, 21), (7, 20), (28, 21)):
        ball(d, (x - 2, y - 2, x + 2, y + 2), ((255, 206, 110), (244, 152, 48), (194, 96, 34)))
    d.polygon([(9, 38), (25, 38), (23, 49), (11, 49)], fill=B(clay))
    d.polygon([(20, 38), (25, 38), (23, 49), (20, 49)], fill=D(clay))
    d.rectangle((8, 35, 26, 38), fill=L(clay))
    d.line((8, 39, 26, 39), fill=D(clay))
    return grounded(outlined(art), (5, 45, 31, 51))


# ---------------------------------------------------------------- floors laid in squares of four tiles


def slabs(seed, ramp, wide, high, band_every=0):
    """A pattern of cut slabs 128 x 128 that joins itself on every side."""
    rng = random.Random(seed)
    art, d = sheet(128, 128)
    for j in range(128 // high):
        shift = (wide // 2) * (j % 2)
        for i in range(-1, 128 // wide + 1):
            key = (i % (128 // wide), j)
            tone = 0.62 + random.Random(f"{seed}{key}").uniform(-0.12, 0.12)
            x, y = i * wide + shift, j * high
            box = (max(0, x), y, min(127, x + wide - 1), y + high - 1)
            if box[2] < box[0]:
                continue
            face = mix(ramp[1], ramp[4], tone)
            d.rectangle(box, fill=rgba(face))
            d.line((box[0], y, box[2], y), fill=rgba(mix(face, ramp[4], 0.45)))
            d.line((box[0], y + high - 1, box[2], y + high - 1), fill=rgba(mix(face, ramp[0], 0.28)))
            if x + wide - 1 <= 127:
                d.line((x + wide - 1, y, x + wide - 1, y + high - 1), fill=rgba(mix(face, ramp[0], 0.28)))
    speckle(art, (0, 0, 127, 127), [mix(ramp[1], ramp[4], 0.8), mix(ramp[1], ramp[4], 0.4)], 0.03, seed)
    if band_every:
        for at in range(0, 128, band_every):
            for box in ((at, 0, at + 7, 127), (0, at, 127, at + 7)):
                d.rectangle(box, fill=rgba(mix(ramp[4], (255, 255, 250), 0.1)))
            for box in ((at, 0, at, 127), (at + 7, 0, at + 7, 127), (0, at, 127, at), (0, at + 7, 127, at + 7)):
                d.line(box, fill=rgba(mix(ramp[1], ramp[4], 0.35)))
    return art


def town_slabs():
    return slabs("alcala", ramp5((226, 216, 200), (138, 124, 122)), 32, 16, 128)


def forum_slabs():
    return slabs("forum", ramp5((236, 222, 190), (152, 126, 100)), 32, 32)


def cycle_lane():
    """The cycle lane: red ground between two white lines, a dashed one down its middle and a bicycle each four
    tiles. The lane is the pattern's third and fourth rows, 128 x 128."""
    art, d = sheet(128, 128)
    red = ((206, 116, 98), (182, 90, 78), (156, 72, 68))
    d.rectangle((0, 0, 127, 127), fill=B(red))
    speckle(art, (0, 0, 127, 127), [red[0], red[2]], 0.05, "lane")
    white = (240, 234, 222, 255)
    for y in (66, 124):
        d.rectangle((0, y, 127, y + 1), fill=white)
    for x in range(48, 128, 24):
        d.rectangle((x, 95, x + 13, 96), fill=white)
    for cx in (12, 32):
        d.ellipse((cx - 7, 88, cx + 7, 102), outline=white, width=2)
    d.line((12, 95, 18, 85), fill=white, width=2)
    d.line((18, 86, 28, 86), fill=white, width=2)
    d.line((18, 86, 22, 95), fill=white, width=2)
    d.line((22, 95, 28, 86), fill=white, width=2)
    d.line((12, 95, 22, 95), fill=white, width=2)
    d.line((32, 95, 27, 81), fill=white, width=2)
    d.line((27, 81, 32, 81), fill=white, width=2)
    d.line((15, 83, 21, 83), fill=white, width=2)
    return art


# ---------------------------------------------------------------- the road of La Garena


def painted_shed(source, body, roof):
    """The warehouse of the roadside in other paint: its blue sheets and its roof recoloured by how light they are."""
    im = Image.open(BUILDINGS / source).convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a == 255 and b > r + 14 and b > 78 and r > 60:
                light = min(1.0, max(0.0, (r + g + b) / 3 / 190 - 0.1))
                ramp = roof if y < 26 else body
                px[x, y] = rgba(mix(ramp[2], ramp[1], light * 2) if light < 0.5 else mix(ramp[1], ramp[0], light * 2 - 1))
    return im


def white_shed():
    return painted_shed("nave_6.png", ((248, 248, 240), (222, 220, 214), (154, 152, 160)), ((190, 204, 200), (140, 162, 160), (90, 110, 118)))


def brick_shed():
    return painted_shed("nave_6.png", ((228, 158, 118), (196, 116, 84), (134, 72, 64)), ((190, 160, 150), (146, 116, 112), (96, 74, 82)))


def stopped_train():
    """A commuter train standing on the track: two pale carriages with a mustard band, one window lit and a traveller
    asleep against it. No maker, no mark, 352 x 62."""
    art, d = sheet(352, 62)
    body = ((250, 250, 246), (222, 226, 230), (164, 172, 188))
    band_m = ((250, 206, 110), (226, 164, 62), (170, 112, 46))
    for car in (0, 1):
        x0 = car * 174 + 3
        x1 = x0 + 170
        d.rectangle((x0, 12, x1, 50), fill=B(body))
        d.rectangle((x0 + 2, 5, x1 - 2, 12), fill=D(body))
        d.line((x0 + 2, 5, x1 - 2, 5), fill=B(body))
        for x in (x0 + 34, x0 + 112):
            d.rectangle((x, 1, x + 26, 6), fill=(120, 128, 148, 255))
            d.line((x, 1, x + 26, 1), fill=(178, 186, 202, 255))
        d.line((x0, 13, x1, 13), fill=L(body))
        d.rectangle((x0, 36, x1, 42), fill=B(band_m))
        d.line((x0, 36, x1, 36), fill=L(band_m))
        d.line((x0, 42, x1, 42), fill=D(band_m))
        d.rectangle((x0, 46, x1, 50), fill=D(body))
        doors = (x0 + 38, x0 + 112)
        for x in doors:
            d.rectangle((x, 15, x + 21, 49), fill=INK)
            for half in (x + 1, x + 11):
                d.rectangle((half, 16, half + 9, 48), fill=(176, 184, 198, 255))
                d.rectangle((half + 2, 19, half + 7, 33), fill=(46, 58, 78, 255))
                d.line((half + 2, 19, half + 2, 26), fill=(120, 150, 178, 255))
        for x in (x0 + 8, x0 + 64, x0 + 87, x0 + 138):
            lit = car == 0 and x == x0 + 87
            d.rectangle((x - 1, 17, x + 20, 32), fill=INK)
            d.rectangle((x, 18, x + 19, 31), fill=(255, 226, 150, 255) if lit else (46, 58, 78, 255))
            if lit:
                d.ellipse((x + 5, 21, x + 12, 28), fill=(238, 190, 150, 255))
                d.pieslice((x + 4, 19, x + 13, 27), 150, 350, fill=(104, 66, 52, 255))
                d.rectangle((x + 4, 28, x + 14, 31), fill=(92, 138, 108, 255))
                d.line((x + 6, 25, x + 7, 25), fill=INK)
                for zx, zy, z in ((x + 14, 24, 2), (x + 16, 19, 3)):
                    d.line((zx, zy, zx + z, zy), fill=INK)
                    d.line((zx + z, zy, zx, zy + z), fill=INK)
                    d.line((zx, zy + z, zx + z, zy + z), fill=INK)
            else:
                d.polygon([(x + 1, 18), (x + 8, 18), (x + 2, 30), (x + 1, 30)], fill=(92, 116, 146, 255))
        for x in (x0 + 16, x0 + 32, x0 + 124, x0 + 140):
            d.ellipse((x, 47, x + 13, 60), fill=(52, 50, 64, 255))
            d.ellipse((x + 3, 50, x + 10, 57), fill=(140, 146, 162, 255))
        d.rectangle((x0 + 58, 51, x0 + 110, 56), fill=(74, 74, 92, 255))
    # the cab at its left end
    d.polygon([(3, 12), (3, 50), (11, 50), (11, 12)], fill=B(band_m))
    d.polygon([(2, 16), (9, 16), (9, 32), (2, 32)], fill=(46, 58, 78, 255))
    d.line((3, 16, 3, 24), fill=(120, 150, 178, 255))
    d.rectangle((2, 44, 5, 47), fill=(255, 240, 170, 255))
    d.rectangle((173, 20, 177, 48), fill=(66, 64, 80, 255))
    return outlined(art)


# ---------------------------------------------------------------- the Roman town

TESSERA = {".": (222, 212, 190), "k": (66, 74, 92), "r": (172, 92, 68), "o": (206, 160, 92), "p": (208, 164, 146), "b": (116, 150, 168)}


def small_stones(art, seed):
    """Breaks a picture into two-pixel tesserae, each a touch lighter or darker than its neighbour, some of them gone."""
    px = art.load()
    rng = random.Random(seed)
    for y in range(0, art.height, 2):
        for x in range(0, art.width, 2):
            r, g, b, a = px[x, y]
            if not a:
                continue
            by = rng.randrange(-13, 14)
            tone = (173, 154, 128, 255) if rng.random() < 0.018 else tuple(max(0, min(255, c + by)) for c in (r, g, b)) + (255,)
            for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
                px[x + dx, y + dy] = tone if (dx, dy) != (1, 1) else rgba(mix(tone, (130, 110, 100), 0.3))


def mosaic_frame(w, h):
    """The border of a mosaic floor: a dark line, a braid of three colours, a red line."""
    art, d = sheet(w, h)
    c = TESSERA
    d.rectangle((0, 0, w - 1, h - 1), fill=rgba(c["k"]))
    d.rectangle((2, 2, w - 3, h - 3), fill=rgba(c["."]))
    for x in range(4, w - 4, 2):
        for off, tone in ((0, "r"), (2.1, "o"), (4.2, "k")):
            y = 8 + round(3 * math.sin(x / 4 + off))
            for base in (y, h - 2 - y):
                d.rectangle((x, base, x + 1, base + 1), fill=rgba(c[tone]))
    for y in range(4, h - 4, 2):
        for off, tone in ((0, "r"), (2.1, "o"), (4.2, "k")):
            x = 8 + round(3 * math.sin(y / 4 + off))
            for base in (x, w - 2 - x):
                d.rectangle((base, y, base + 1, y + 1), fill=rgba(c[tone]))
    d.rectangle((14, 14, w - 15, h - 15), fill=rgba(c["r"]))
    d.rectangle((16, 16, w - 17, h - 17), fill=rgba(c["."]))
    return art, d


def mosaic_fish(d, x, y, s, tones, long=22):
    """A fish in small stones looking left (s -1) or right (1)."""
    c = TESSERA
    d.polygon([(x - long // 2 * s, y - 5), (x - long // 2 * s, y + 5), (x - (long // 2 - 6) * s, y)], fill=rgba(c[tones[0]]))
    d.ellipse((x - long // 2 + 3, y - 5, x + long // 2 - 3, y + 5), fill=rgba(c["k"]))
    d.ellipse((x - long // 2 + 5, y - 3, x + long // 2 - 5, y + 3), fill=rgba(c[tones[1]]))
    d.line((x - long // 2 + 7, y + 2, x + long // 2 - 7, y + 2), fill=rgba(c[tones[0]]), width=2)
    d.rectangle((x + (long // 2 - 8) * s, y - 2, x + (long // 2 - 8) * s + 1, y - 1), fill=rgba(c["k"]))
    d.line((x, y - 6, x + 3 * s, y - 5), fill=rgba(c["k"]), width=2)


def mosaic_boat():
    """The mosaic of the fishermen: three men in a small boat with their net and, all round, fish, a dolphin and an
    octopus, 128 x 96."""
    art, d = mosaic_frame(128, 96)
    c = {k: rgba(v) for k, v in TESSERA.items()}
    for x, y, s, tones in ((32, 26, 1, "rp"), (96, 26, -1, "bo"), (30, 70, 1, "ob"), (62, 74, -1, "rp")):
        mosaic_fish(d, x, y, s, tones)
    d.polygon([(42, 50), (86, 50), (80, 60), (48, 60)], fill=c["k"])
    d.polygon([(46, 52), (82, 52), (78, 58), (50, 58)], fill=c["r"])
    d.line((38, 48, 46, 54), fill=c["k"], width=2)
    d.line((90, 46, 82, 54), fill=c["k"], width=2)
    for x, m in ((52, "o"), (63, "b"), (74, "p")):
        d.rectangle((x - 3, 42, x + 3, 50), fill=c[m])
        d.rectangle((x - 2, 36, x + 2, 40), fill=c["p"])
        d.rectangle((x - 2, 34, x + 2, 36), fill=c["k"])
        d.line((x + 3, 44, x + 7, 42), fill=c["k"], width=2)
    for x in range(20, 42, 4):
        d.line((x, 44 + (x % 8) // 2, x + 12, 52), fill=c["k"])
    # the dolphin leaps, the octopus spreads
    d.arc((90, 56, 112, 80), 180, 350, fill=c["k"], width=6)
    d.arc((92, 58, 110, 78), 185, 345, fill=c["b"], width=3)
    d.ellipse((94, 38, 104, 46), fill=c["k"])
    d.ellipse((96, 40, 102, 44), fill=c["r"])
    for x in (92, 96, 100, 104, 107):
        d.line((99, 45, x, 54), fill=c["k"], width=2)
    small_stones(art, "boat")
    return art


def mosaic_of_the_fish():
    """The mosaic of the galleries: six fish round the shape of a much larger one, whose stones are gone and whose rim
    still glows, 160 x 128."""
    art, d = mosaic_frame(160, 128)
    for x, y, s, tones in ((44, 30, 1, "rp"), (80, 28, 1, "bo"), (118, 30, 1, "ob"), (116, 98, -1, "rp"), (80, 102, -1, "bo"), (42, 98, -1, "ob")):
        mosaic_fish(d, x, y, s, tones, 26)
    small_stones(art, "fish")
    shape = Image.new("L", art.size, 0)
    s = ImageDraw.Draw(shape)
    s.ellipse((46, 46, 118, 82), fill=255)
    s.polygon([(52, 64), (28, 46), (34, 64), (28, 82)], fill=255)
    s.polygon([(76, 50), (92, 40), (98, 52)], fill=255)
    hole, solid = art.load(), shape.load()
    rng = random.Random("bed")
    for y in range(128):
        for x in range(160):
            if not solid[x, y]:
                continue
            rim = any(not solid[min(159, max(0, x + dx)), min(127, max(0, y + dy))] for dx, dy in ((3, 0), (-3, 0), (0, 3), (0, -3)))
            hole[x, y] = (250, 198, 104, 255) if rim else rgba(mix((112, 86, 76), (92, 68, 66), rng.random()))
    return art


def painted_house():
    """What is left of the painted house: the foot of its walls, plaster still red and ochre, and a patterned floor,
    160 x 96, laid on the ground."""
    art, d = sheet(160, 96)
    d.rectangle((0, 0, 159, 95), fill=(200, 176, 140, 255))
    for y in range(12, 84, 12):
        for x in range(12, 148, 12):
            tone = (178, 120, 92) if (x + y) // 12 % 2 else (228, 214, 184)
            d.rectangle((x, y, x + 11, y + 11), fill=rgba(tone))
            d.polygon([(x + 5, y + 1), (x + 10, y + 6), (x + 5, y + 10), (x + 1, y + 6)], fill=rgba(mix(tone, (96, 80, 90), 0.35)))
    speckle(art, (0, 0, 159, 95), [(200, 176, 140), (170, 146, 118)], 0.1, "house")
    wall = ((236, 218, 184), (202, 178, 142), (146, 118, 98))
    for box in ((2, 2, 157, 11), (2, 2, 11, 60), (148, 2, 157, 60), (84, 12, 93, 40)):
        block(d, box, wall)
        speckle(art, box, [wall[0], wall[2]], 0.12, str(box))
    for x0, x1 in ((12, 83), (94, 147)):
        d.rectangle((x0, 12, x1, 20), fill=(180, 72, 58, 255))
        d.rectangle((x0, 18, x1, 20), fill=(226, 176, 84, 255))
        for x in range(x0 + 6, x1 - 4, 16):
            d.rectangle((x, 13, x + 7, 17), fill=(214, 110, 86, 255))
    return art


def dig_roof():
    """The roof over the painted house: a wide white sheet on slim steel posts, 160 x 118; what is under it is seen
    from the front."""
    art, d = sheet(160, 118)
    steel = ((222, 228, 236), (168, 176, 190), (112, 118, 138))
    for x, foot in ((14, 116), (142, 116)):
        d.rectangle((x - 2, 40, x + 2, foot), fill=B(steel))
        d.line((x - 2, 40, x - 2, foot), fill=L(steel))
        d.line((x + 2, 40, x + 2, foot), fill=D(steel))
        d.rectangle((x - 5, foot - 3, x + 5, foot), fill=D(steel))
    white = ((255, 255, 250), (236, 236, 228), (190, 194, 204))
    d.polygon([(8, 2), (151, 2), (158, 36), (1, 36)], fill=B(white))
    d.line((8, 2, 151, 2), fill=L(white))
    for i in range(1, 7):
        d.line((8 + i * 143 // 7, 3, 1 + i * 157 // 7, 35), fill=D(white))
        d.line((9 + i * 143 // 7, 3, 2 + i * 157 // 7, 35), fill=L(white))
    d.rectangle((1, 37, 158, 42), fill=D(white))
    d.line((1, 37, 158, 37), fill=L(steel))
    for x in range(8, 156, 10):
        d.line((x, 38, x + 5, 42), fill=B(steel))
        d.line((x + 5, 42, x + 10, 38), fill=B(steel))
    return outlined(art)


def old_wall():
    """The Paredón del Milagro: one jagged wall of pebbles in mortar left alone in the open, low at its left end, broken
    off square at the right, 128 x 92."""
    art, d = sheet(128, 92)
    tones = ((236, 220, 188), (204, 184, 148), (144, 122, 98))
    top = [(2, 72), (10, 64), (20, 66), (30, 56), (42, 50), (50, 40), (58, 36), (64, 20), (76, 10), (92, 6), (108, 9), (118, 7), (124, 14), (120, 30), (123, 46), (117, 62), (119, 84), (2, 84)]
    d.polygon(top, fill=B(tones))
    px = art.load()
    rng = random.Random("wall")
    for _ in range(900):
        x, y = rng.randrange(2, 124), rng.randrange(6, 84)
        if px[x, y][3]:
            w = rng.randrange(2, 5)
            m = rng.choice([((226, 214, 188), (150, 130, 108)), ((190, 166, 136), (122, 102, 90)), ((206, 178, 142), (134, 110, 92)), ((178, 162, 146), (118, 102, 98))])
            for dx in range(w):
                for dy in range(2):
                    if x + dx < 126 and y + dy < 85 and px[x + dx, y + dy][3]:
                        px[x + dx, y + dy] = rgba(m[0] if dy == 0 else m[1])
    # the side that looks away from the light, and the courses the builders left
    for y in range(6, 85):
        for x in range(104, 126):
            if px[x, y][3] and x > 108 + (y % 9) // 3:
                px[x, y] = rgba(mix(px[x, y], (84, 64, 76), 0.32))
    for y in (34, 52, 68):
        for x in range(0, 127):
            if px[x, y][3] and (x * 7 + y) % 11 < 7:
                px[x, y] = D(tones)
    d.rectangle((0, 82, 127, 88), fill=D(tones))
    for x in range(0, 128, 9):
        block(d, (x, 80 + (x // 9) % 3, min(127, x + 8), 88), tones)
    return under(outlined(art), lambda s: s.rectangle((3, 84, 127, 91), fill=SHADOW))


def white_column():
    """A slim pale column of the forum, whole, 22 x 72."""
    art, _ = sheet(24, 74)
    shaft(art, 7, 16, 10, 62, CHALK, 3)
    d = ImageDraw.Draw(art)
    d.rectangle((4, 4, 19, 7), fill=rgba(CHALK[4]))
    d.rectangle((6, 8, 17, 10), fill=rgba(CHALK[2]))
    d.rectangle((4, 63, 19, 70), fill=rgba(CHALK[3]))
    d.line((4, 63, 19, 63), fill=rgba(CHALK[4]))
    d.line((19, 63, 19, 70), fill=rgba(CHALK[1]))
    return grounded(outlined(art), (2, 65, 23, 73))


def broken_column():
    """Its neighbour, broken off short, with the drum that fell beside it, 34 x 46."""
    art, _ = sheet(34, 46)
    shaft(art, 7, 16, 12, 36, CHALK, 3)
    d = ImageDraw.Draw(art)
    d.polygon([(7, 12), (9, 7), (12, 10), (14, 5), (16, 9), (16, 13), (7, 13)], fill=rgba(CHALK[4]))
    d.rectangle((4, 37, 19, 43), fill=rgba(CHALK[3]))
    d.line((4, 37, 19, 37), fill=rgba(CHALK[4]))
    d.line((19, 37, 19, 43), fill=rgba(CHALK[1]))
    ball(d, (21, 32, 31, 43), three(CHALK))
    d.ellipse((24, 35, 29, 41), fill=rgba(CHALK[2]))
    return grounded(outlined(art), (2, 37, 33, 45))


def barrow():
    """The diggers' wheelbarrow with its load of earth and a brush, 40 x 32."""
    art, d = sheet(40, 32)
    steel = ((130, 176, 132), (82, 130, 96), (50, 86, 74))
    d.line((3, 14, 16, 20), fill=(176, 122, 78, 255), width=2)
    d.line((10, 22, 10, 28), fill=D(IRON), width=2)
    d.polygon([(9, 12), (34, 10), (28, 22), (14, 22)], fill=B(steel))
    d.line((9, 12, 34, 10), fill=L(steel))
    d.polygon([(28, 22), (34, 10), (31, 11), (25, 22)], fill=D(steel))
    d.polygon([(11, 12), (17, 5), (24, 4), (32, 10)], fill=(186, 144, 100, 255))
    d.line((17, 5, 24, 4), fill=(224, 188, 140, 255))
    d.line((24, 1, 21, 9), fill=(236, 206, 150, 255), width=2)
    ball(d, (26, 19, 36, 29), ((112, 110, 126), (72, 70, 88), (46, 44, 62)))
    d.ellipse((30, 23, 32, 25), fill=(224, 200, 120, 255))
    return grounded(outlined(art), (7, 25, 38, 31))


# ---------------------------------------------------------------- the cloister


def arches_of(art, x0, y0, count, high, dark, rail=True):
    """A storey of an arcaded court: `count` round arches a tile wide on slim columns, a lit gallery behind."""
    d = ImageDraw.Draw(art)
    w = count * 32
    ashlar(art, (x0, y0, x0 + w - 1, y0 + high - 1), GOLDEN, f"storey{y0}", 0.7, 7, 15)
    d = ImageDraw.Draw(art)
    for i in range(count):
        cx = x0 + i * 32 + 16
        opening(d, cx - 11, y0 + 7, cx + 11, y0 + high - 1, GOLDEN, rgba(dark), 2)
        d.rectangle((cx - 11, y0 + high - 13, cx + 11, y0 + high - 1), fill=rgba(mix(dark, GOLDEN[1], 0.3)))
        d.line((cx - 11, y0 + high - 13, cx + 11, y0 + high - 13), fill=rgba(mix(dark, INK[:3], 0.4)))
        if rail:
            for x in range(cx - 10, cx + 11, 4):
                d.rectangle((x, y0 + high - 12, x + 1, y0 + high - 2), fill=rgba(GOLDEN[3]))
            d.rectangle((cx - 12, y0 + high - 14, cx + 12, y0 + high - 12), fill=rgba(GOLDEN[4]))
    for i in range(count + 1):
        cx = x0 + i * 32
        a, b = max(x0, cx - 3), min(x0 + w - 1, cx + 3)
        shaft(art, a, b, y0 + 20, y0 + high - 6, GOLDEN)
        d = ImageDraw.Draw(art)
        d.rectangle((max(x0, cx - 5), y0 + 15, min(x0 + w - 1, cx + 5), y0 + 19), fill=rgba(GOLDEN[4]))
        d.line((max(x0, cx - 5), y0 + 20, min(x0 + w - 1, cx + 5), y0 + 20), fill=rgba(GOLDEN[0]))
        d.rectangle((max(x0, cx - 5), y0 + high - 5, min(x0 + w - 1, cx + 5), y0 + high - 1), fill=rgba(GOLDEN[3]))
    band(d, x0, x0 + w - 1, y0, GOLDEN, 5)


def cloister():
    """The court of the old college from above: three storeys of stone arches at its far side under a balustrade with
    its needles, clay roofs over the galleries of the other three, and a floor of pale slabs ringed round the well,
    480 x 512. Its top left tile is one tile left of the room and four above it."""
    art, d = sheet(480, 512)
    # the floor
    floor = slabs("court", ramp5((240, 230, 206), (158, 136, 114)), 32, 32)
    for y in range(192, 512, 128):
        for x in range(0, 480, 128):
            art.paste(floor, (x, y))
    px = art.load()
    cx, cy = 7 * 32 + 16, 9 * 32 + 16
    for y in range(192, 460):
        for x in range(64, 416):
            far = math.hypot(x - cx, (y - cy) * 1.15)
            ringed = 56 < far < 64 or 92 < far < 98
            if ringed:
                px[x, y] = rgba(mix(px[x, y][:3], (184, 132, 104), 0.55))
            elif far <= 56 and (int(math.degrees(math.atan2(y - cy, x - cx)) + 180) // 15) % 2:
                px[x, y] = rgba(mix(px[x, y][:3], (255, 250, 232), 0.35))
    # the shade the far side casts, and that of the west gallery
    shade = Image.new("RGBA", art.size, CLEAR)
    s = ImageDraw.Draw(shade)
    s.rectangle((64, 192, 415, 203), fill=(60, 40, 70, 74))
    s.rectangle((64, 204, 75, 447), fill=(60, 40, 70, 60))
    s.polygon([(75, 204), (92, 204), (75, 226)], fill=(60, 40, 70, 60))
    art.alpha_composite(shade)
    # the far side
    arches_of(art, 32, 136, 13, 56, (74, 56, 62), False)
    arches_of(art, 32, 84, 13, 52, (84, 62, 66))
    arches_of(art, 32, 38, 13, 46, (92, 68, 70))
    d = ImageDraw.Draw(art)
    for x in range(34, 446, 6):
        d.rectangle((x, 28, x + 2, 37), fill=rgba(GOLDEN[3]))
        d.line((x + 2, 28, x + 2, 37), fill=rgba(GOLDEN[1]))
    d.rectangle((32, 25, 447, 28), fill=rgba(GOLDEN[4]))
    d.line((32, 28, 447, 28), fill=rgba(GOLDEN[1]))
    for x in range(48, 440, 64):
        pinnacle(d, x, 26, 22, GOLDEN)
    nest(d, 400, 26, 2, "court")
    # the clay roofs of the side galleries: laid flat, then turned
    for x0, turn in ((0, 90), (416, 270)):
        roof = Image.new("RGBA", (330, 64), CLEAR)
        tiles(roof, [(0, 0), (329, 0), (329, 56), (0, 56)])
        r = ImageDraw.Draw(roof)
        r.rectangle((0, 57, 329, 63), fill=rgba(GOLDEN[2]))
        r.line((0, 57, 329, 57), fill=rgba(GOLDEN[4]))
        r.line((0, 63, 329, 63), fill=INK)
        art.paste(roof.rotate(turn, expand=True), (x0, 182))
    south = Image.new("RGBA", (480, 64), CLEAR)
    tiles(south, [(64, 6), (415, 6), (479, 63), (0, 63)])
    r = ImageDraw.Draw(south)
    r.rectangle((64, 0, 415, 5), fill=rgba(GOLDEN[3]))
    r.line((64, 0, 415, 0), fill=INK)
    r.line((64, 1, 415, 1), fill=rgba(GOLDEN[4]))
    art.paste(south, (0, 448), south)
    # the way out through the south side
    d = ImageDraw.Draw(art)
    art.paste(floor.crop((0, 0, 32, 64)), (224, 448))
    for x, tone in ((220, 4), (256, 2)):
        d.rectangle((x, 444, x + 3, 511), fill=rgba(GOLDEN[tone]))
        d.line((x if x == 220 else x + 3, 444, x if x == 220 else x + 3, 511), fill=INK)
    return art


def well():
    """The well of the court: a round carved kerb with its iron arch, pulley and bucket, 40 x 62."""
    art, d = sheet(40, 62)
    d.arc((7, 3, 33, 40), 180, 360, fill=IRONWORK, width=3)
    d.rectangle((7, 20, 9, 42), fill=IRONWORK)
    d.rectangle((31, 20, 33, 42), fill=IRONWORK)
    d.line((8, 20, 8, 40), fill=(96, 98, 114, 255))
    ball(d, (17, 4, 23, 10), ((170, 174, 186), (112, 116, 134), (70, 72, 92)))
    d.line((20, 10, 20, 27), fill=(214, 184, 132, 255))
    d.rectangle((16, 27, 24, 34), fill=B(WOOD))
    d.line((16, 27, 16, 34), fill=L(WOOD))
    d.line((16, 30, 24, 30), fill=D(IRON))
    d.ellipse((3, 32, 36, 46), fill=rgba(GOLDEN[4]))
    d.ellipse((8, 35, 31, 43), fill=(48, 44, 66, 255))
    d.arc((8, 35, 31, 43), 180, 360, fill=rgba(GOLDEN[0]))
    for x in range(3, 37):
        n = (x - 19.5) / 17
        y = 39 + round(7 * math.sqrt(max(0, 1 - n * n)))
        d.line((x, y, x, y + 13), fill=toned(GOLDEN, 0.86 - 0.6 * max(0, n + 0.3), x, y))
        if (x // 4) % 2:
            d.line((x, y + 4, x, y + 9), fill=toned(GOLDEN, 0.55 - 0.5 * max(0, n + 0.3), x, y))
    return grounded(outlined(art), (1, 48, 39, 60))


def hall_door():
    """The door of the great hall under its arch of stone, a plaque beside it and the beadle's ring of keys on its nail,
    44 x 58."""
    art, d = sheet(44, 58)
    opening(d, 8, 8, 34, 56, GOLDEN, B(WOOD), 5)
    for x in range(11, 34, 4):
        d.line((x, 13, x, 56), fill=D(WOOD))
    d.line((21, 9, 21, 56), fill=INK)
    for y in (26, 38, 50):
        for x in range(10, 34, 4):
            d.point((x, y), fill=B(YELLOW))
    d.ellipse((23, 38, 26, 41), fill=(250, 214, 110, 255))
    d.arc((26, 24, 33, 31), 0, 360, fill=(250, 214, 110, 255))
    for x in (27, 30, 32):
        d.line((x, 31, x, 36), fill=(224, 178, 72, 255))
        d.point((x + 1, 36), fill=(224, 178, 72, 255))
    return outlined(art)


def court_lamp():
    """An iron lantern lit on the pier between two arches, 14 x 30."""
    art, d = sheet(14, 36)
    d.line((7, 0, 7, 5), fill=IRONWORK, width=2)
    d.polygon([(1, 9), (13, 9), (7, 4)], fill=IRONWORK)
    d.polygon([(2, 10), (12, 10), (10, 22), (4, 22)], fill=IRONWORK)
    d.polygon([(4, 11), (10, 11), (9, 20), (5, 20)], fill=(255, 222, 134, 255))
    d.line((5, 12, 6, 19), fill=(255, 250, 220, 255))
    d.line((7, 23, 7, 25), fill=IRONWORK)
    return art


def stone_bench():
    """A bench of golden stone on two scrolled feet, 36 x 28."""
    art, d = sheet(36, 28)
    for x in (4, 25):
        d.polygon([(x, 14), (x + 7, 14), (x + 5, 24), (x + 1, 24)], fill=rgba(GOLDEN[2]))
        d.line((x + 1, 15, x + 2, 23), fill=rgba(GOLDEN[4]))
    d.rectangle((1, 7, 34, 11), fill=rgba(GOLDEN[4]))
    d.rectangle((1, 12, 34, 14), fill=rgba(GOLDEN[1]))
    d.line((1, 11, 34, 11), fill=rgba(GOLDEN[3]))
    speckle(art, (1, 7, 34, 11), [GOLDEN[3], GOLDEN[2]], 0.12, "bench")
    return grounded(outlined(art), (1, 20, 35, 27))


# ---------------------------------------------------------------- the island


def play_castle():
    """A plain wooden play castle for children: two square towers joined by a wall, battlements of planks, small doors,
    a net to climb and two slides, on sand, 96 x 104."""
    art, d = sheet(104, 104)
    foot = 96
    straw = ((250, 218, 150), (226, 184, 108), (172, 128, 78))
    amber = ((250, 178, 110), (222, 130, 66), (164, 86, 52))
    d.polygon([(4, foot - 9), (98, foot - 9), (103, foot + 3), (96, foot + 6), (8, foot + 6), (0, foot + 2)], fill=(228, 206, 158, 255))
    speckle(art, (0, foot - 9, 103, foot + 6), [(242, 226, 186), (204, 178, 130)], 0.16, "sand")
    hollow = (92, 60, 52, 255)

    def planks(x0, y0, x1, y1, m, seed):
        r = random.Random(seed)
        d.rectangle((x0, y0, x1, y1), fill=B(m))
        for x in range(x0, x1 + 1, 6):
            d.line((x, y0, x, y1), fill=D(m))
            d.line((x + 1, y0, x + 1, y1), fill=L(m))
            for _ in range(2):
                y = r.randrange(y0 + 2, max(y0 + 3, y1 - 4))
                d.line((min(x1, x + 3), y, min(x1, x + 3), y + 3), fill=rgba(mix(m[1], m[2], 0.5)))
        d.line((x1, y0, x1, y1), fill=D(m))

    def crown(x0, x1, y, m):
        for x in range(x0, x1 - 4, 9):
            d.rectangle((x, y - 6, x + 5, y), fill=B(m))
            d.line((x, y - 6, x + 5, y - 6), fill=L(m))
            d.line((x + 5, y - 6, x + 5, y), fill=D(m))
        d.rectangle((x0 - 1, y, x1 + 1, y + 3), fill=B(m))
        d.line((x0 - 1, y, x1 + 1, y), fill=L(m))
        d.line((x0 - 1, y + 3, x1 + 1, y + 3), fill=D(m))

    # the wall between the towers, with a low gate
    planks(36, 52, 68, foot, straw, "wall")
    crown(37, 67, 46, amber)
    d.pieslice((44, 68, 60, 84), 180, 360, fill=hollow)
    d.rectangle((44, 76, 60, foot), fill=hollow)
    d.arc((42, 66, 62, 86), 180, 360, fill=L(straw), width=2)
    # the towers
    for x0, x1, seed in ((14, 38, "left"), (66, 90, "right")):
        planks(x0, 34, x1, foot, straw, seed)
        d.rectangle((x0, 60, x1, 62), fill=B(amber))
        d.line((x0, 60, x1, 60), fill=L(amber))
        crown(x0 - 1, x1 + 1, 30, amber)
        mid = (x0 + x1) // 2
        d.rectangle((mid - 3, 42, mid + 3, 52), fill=hollow)
        d.line((mid + 4, 42, mid + 4, 52), fill=L(straw))
        d.line((mid, 4, mid, 24), fill=D(WOOD))
    for x, cloth in ((26, ((250, 214, 110), (240, 182, 56), (190, 126, 40))), (78, ((132, 190, 224), (78, 142, 194), (50, 96, 146)))):
        d.polygon([(x + 1, 4), (x + 13, 7), (x + 1, 11)], fill=B(cloth))
        d.line((x + 1, 4, x + 13, 7), fill=L(cloth))
        d.line((x + 1, 11, x + 13, 7), fill=D(cloth))
    # a rope net on the left tower, a slide off the right one
    for i in range(18, 36, 5):
        d.line((i, 66, i, foot), fill=(246, 236, 210, 255))
    for y in range(68, foot, 5):
        d.line((16, y, 36, y), fill=(222, 206, 176, 255))
    steel = ((226, 232, 238), (168, 178, 192), (112, 120, 140))
    d.polygon([(74, 70), (84, 70), (98, foot + 3), (85, foot + 3)], fill=B(steel))
    d.line((74, 70, 85, foot + 3), fill=L(steel), width=2)
    d.line((84, 70, 98, foot + 3), fill=D(steel), width=2)
    whole = under(outlined(art), lambda s: s.rectangle((12, foot - 1, 101, foot + 5), fill=SHADOW))
    return narrower(whole, [*range(39, 43), *range(62, 66)])


def sluices():
    """The old sluice house on the mill channel: patched brick with two low arches the water comes out of, an iron
    rail and the screws that lift the gates, 128 x 118."""
    art, d = sheet(128, 118)
    foot = 116
    bricks(art, (3, 48, 124, foot), RED_BRICK, "sluice", 4, 9)
    for box in ((8, 54, 40, 70), (70, 60, 110, 74), (14, 88, 26, 100)):
        d.ellipse(box, fill=(212, 198, 176, 255))
        speckle(art, box, [(232, 220, 200), (188, 170, 152), RED_BRICK[1]], 0.2, str(box))
    for x0, x1 in ((3, 10), (58, 69), (117, 124)):
        ashlar(art, (x0, 48, x1, foot), CHALK, f"pier{x0}", 0.62, 8, 12)
    d = ImageDraw.Draw(art)
    for x0 in (16, 75):
        opening(d, x0, 72, x0 + 36, foot, CHALK, (42, 44, 66, 255), 4)
        d.rectangle((x0, 98, x0 + 36, foot), fill=(74, 132, 178, 255))
        for i in range(x0 + 2, x0 + 36, 7):
            d.line((i, 100, i, foot), fill=(150, 200, 226, 255))
            d.line((i + 3, 98, i + 3, foot - 3), fill=(108, 166, 206, 255))
        d.rectangle((x0 + 1, 97, x0 + 35, 99), fill=(230, 244, 248, 255))
        d.rectangle((x0 + 4, 80, x0 + 32, 96), fill=B(WOOD))
        d.line((x0 + 4, 80, x0 + 32, 80), fill=L(WOOD))
        for y in (85, 91):
            d.line((x0 + 4, y, x0 + 32, y), fill=D(WOOD))
    band(d, 0, 127, 42, CHALK, 7)
    # the walk on top, its rail and the two wheels
    for x in range(4, 126, 8):
        d.line((x, 26, x, 42), fill=IRONWORK)
    for y in (26, 34):
        d.line((3, y, 124, y), fill=IRONWORK)
        d.line((3, y - 1, 124, y - 1), fill=(110, 112, 128, 255))
    for cx in (34, 93):
        d.rectangle((cx - 2, 12, cx + 2, 42), fill=B(IRON))
        d.line((cx - 2, 12, cx - 2, 42), fill=L(IRON))
        for y in range(14, 42, 3):
            d.line((cx - 2, y, cx + 2, y), fill=D(IRON))
        d.ellipse((cx - 11, 6, cx + 11, 14), fill=(204, 92, 66, 255))
        d.ellipse((cx - 7, 8, cx + 7, 12), fill=CLEAR)
        d.line((cx - 9, 10, cx + 9, 10), fill=(156, 60, 54, 255), width=2)
        d.rectangle((cx - 5, 36, cx + 5, 42), fill=D(IRON))
    return outlined(art)


def clay_cliff():
    """The bare clay cliffs across the river: their dry top with scrub, a face cut by gullies and the rubble at its
    foot by the water, 352 x 224."""
    w, h = 352, 224
    art, d = sheet(w, h)
    clay = ramp5((240, 210, 150), (132, 92, 66))
    top = ((206, 190, 120), (178, 162, 96), (136, 126, 76))
    rng = random.Random("cliff")
    px = art.load()
    ridge, face = [], []
    at = 30.0
    for y in range(h):
        at += rng.uniform(-1.6, 1.6)
        at = min(38, max(20, at))
        ridge.append(round(at))
    for y in range(h):
        spur = math.sin(y / 6.5 + 2.1 * math.sin(y / 17))
        edge = 12 - round(7 * spur + 2 * math.sin(y / 3.1))
        brow = 50 + ridge[y] + round(9 * spur)
        for x in range(w):
            if x < edge:
                continue
            if x > brow:
                px[x, y] = rgba(top[1])
                continue
            share = (x - edge) / max(1, brow - edge)
            gully = math.sin(y / 6.5 + 2.1 * math.sin(y / 17) + share * 0.8)
            strata = 0.10 if int(share * 9 + 0.35 * math.sin(y / 9)) % 3 == 0 else 0
            light = 0.44 + 0.34 * gully + 0.2 * share - strata + rng.uniform(-0.05, 0.05)
            px[x, y] = toned(clay, light, x, y)
        for x in (brow, brow + 1):
            px[x, y] = rgba(clay[4])
        px[brow + 2, y] = rgba(top[2])
        for x in range(max(0, edge - 2), edge):
            px[x, y] = rgba(clay[0]) if x == edge - 1 else SHADOW
    speckle(art, (130, 0, w - 1, h - 1), [top[0], top[2]], 0.07, "top")
    d = ImageDraw.Draw(art)
    for _ in range(46):
        x, y = rng.randrange(106, w - 8), rng.randrange(6, h - 2)
        m = rng.choice([((150, 168, 96), (108, 130, 74), (72, 92, 62)), ((190, 180, 104), (152, 146, 80), (112, 106, 64))])
        s = rng.randrange(4, 8)
        d.ellipse((x - s, y - s // 2, x + s + 1, y + s // 2 + 2), fill=SHADOW)
        ball(d, (x - s, y - s, x + s, y + s // 2), m)
        d.point((x - s // 2, y - s + 1), fill=L(m))
    for _ in range(26):
        x, y = 8 + rng.randrange(0, 16), rng.randrange(3, h - 6)
        ball(d, (x, y, x + rng.randrange(4, 9), y + rng.randrange(3, 7)), three(clay))
    return art


PICTURES = {
    "buildings/colegio_viejo_9.png": college,
    "buildings/magistral_9.png": cathedral,
    "buildings/soportal_a_8.png": arcade_a,
    "buildings/soportal_b_8.png": arcade_b,
    "buildings/soportal_tiendas_16.png": lambda: shops(16),
    "buildings/soportal_tiendas_8.png": lambda: shops(8),
    "buildings/columnata_8.png": colonnade,
    "buildings/sombra_soportal.png": gallery_shade,
    "buildings/casas_escritorios_8.png": writers_houses,
    "buildings/puerta_madrid.png": gate,
    "buildings/torre_santamaria_2.png": lone_tower,
    "buildings/quiosco_musica_3.png": bandstand,
    "buildings/laredo_5.png": laredo,
    "buildings/nave_blanca_6.png": white_shed,
    "buildings/nave_ladrillo_6.png": brick_shed,
    "buildings/tren_parado.png": stopped_train,
    "buildings/mosaico_barca.png": mosaic_boat,
    "buildings/mosaico_peces.png": mosaic_of_the_fish,
    "buildings/casa_pintada.png": painted_house,
    "buildings/cubierta_5.png": dig_roof,
    "buildings/paredon_4.png": old_wall,
    "buildings/patio_claustro.png": cloister,
    "buildings/castillo_juegos_3.png": play_castle,
    "buildings/compuertas_4.png": sluices,
    "buildings/cortado_isla.png": clay_cliff,
    "objects/cipres.png": cypress,
    "objects/terraza.png": terrace,
    "objects/rosal.png": roses,
    "objects/farola_fernandina.png": square_lamp,
    "objects/naranjo.png": orange_tree,
    "objects/columna_blanca.png": white_column,
    "objects/columna_rota.png": broken_column,
    "objects/carretilla.png": barrow,
    "objects/pozo_claustro.png": well,
    "objects/puerta_aula.png": hall_door,
    "objects/farol_claustro.png": court_lamp,
    "objects/banco_piedra.png": stone_bench,
    "tiles/losas_alcala.png": town_slabs,
    "tiles/losas_foro.png": forum_slabs,
    "tiles/carril_bici.png": cycle_lane,
}


# ---------------------------------------------------------------- the colleges' street

ORANGE_BRICK = ((236, 156, 104), (208, 122, 78), (152, 82, 64))


def panelled(art, box, seed, every=34, high=22):
    """A brick wall with panels of pale rubble let into it in rows, as the colleges of the town are built."""
    x0, y0, x1, y1 = box
    bricks(art, box, BRICK, seed, 3, 8)
    y = y0 + 5
    while y + high <= y1 - 2:
        x = x0 + 6
        while x + every - 8 <= x1 - 4:
            ashlar(art, (x, y, x + every - 9, y + high - 5), CHALK, f"{seed}{x}{y}", 0.66, 6, 11)
            x += every
        y += high


def tall_grille(d, x, y, w=11, h=20):
    grille(d, x, y, w, h, CHALK)


def college_with_tower():
    """A college of brick and pale panels with its square tower and slate needle at one end, 288 x 236."""
    art, d = sheet(288, 236)
    foot = 229
    top = 104
    tiles(art, [(66, top - 22), (283, top - 22), (287, top), (62, top)], 3)
    panelled(art, (64, top + 1, 285, foot), "malaga")
    d = ImageDraw.Draw(art)
    band(d, 62, 287, top, CHALK, 4)
    band(d, 64, 285, 166, CHALK, 3)
    ashlar(art, (64, foot - 16, 285, foot), CHALK, "plinth", 0.5, 8, 15)
    d = ImageDraw.Draw(art)
    for x in (100, 168, 236):
        tall_grille(d, x, 124)
    for x in (100, 236):
        tall_grille(d, x, 182, 11, 22)
    opening(d, 157, 176, 183, foot, CHALK, B(WOOD), 5)
    for x in range(160, 184, 4):
        d.line((x, 184, x, foot), fill=D(WOOD))
    d.line((170, 177, 170, foot), fill=INK)
    # the tower
    bricks(art, (4, 62, 61, foot), BRICK, "tower", 3, 8)
    for y in range(74, foot - 20, 26):
        ashlar(art, (10, y, 26, y + 16), CHALK, f"t{y}", 0.66, 6, 11)
        ashlar(art, (39, y, 55, y + 16), CHALK, f"u{y}", 0.66, 6, 11)
    ashlar(art, (4, foot - 16, 61, foot), CHALK, "tplinth", 0.5, 8, 15)
    d = ImageDraw.Draw(art)
    band(d, 2, 63, 60, CHALK, 4)
    band(d, 2, 63, 100, CHALK, 3)
    opening(d, 26, 70, 39, 96, CHALK, DARK, 3)
    d.line((24, 92, 41, 92), fill=IRONWORK)
    for x in range(25, 41, 3):
        d.line((x, 86, x, 96), fill=IRONWORK)
    d.ellipse((28, 108, 37, 117), fill=DARK, outline=rgba(CHALK[4]))
    tall_grille(d, 27, 150, 11, 20)
    shade = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(shade).rectangle((50, 62, 61, foot), fill=(50, 30, 60, 56))
    art.alpha_composite(shade)
    slate(art, 32.5, [(8, 1), (30, 5), (38, 16), (46, 22), (58, 33)])
    d = ImageDraw.Draw(art)
    d.line((32, 0, 32, 8), fill=INK)
    d.line((30, 3, 34, 3), fill=INK)
    d.rectangle((27, 40, 31, 47), fill=DARK)
    d.rectangle((35, 40, 39, 47), fill=DARK)
    return under(outlined(art), lambda s: s.rectangle((6, foot - 5, 287, 235), fill=SHADOW))


def brick_library():
    """The long brick barracks that is now a library: three rows of windows under white lintels, 320 x 176."""
    art, d = sheet(320, 176)
    foot = 169
    tiles(art, [(8, 4), (311, 4), (317, 30), (2, 30)], 1)
    bricks(art, (4, 31, 315, foot), ORANGE_BRICK, "library", 3, 8)
    d = ImageDraw.Draw(art)
    band(d, 2, 317, 30, CHALK, 4)
    for y in (74, 118):
        band(d, 4, 315, y, CHALK, 2)
    ashlar(art, (4, foot - 12, 315, foot), CHALK, "libplinth", 0.5, 7, 15)
    d = ImageDraw.Draw(art)
    for row, y in enumerate((44, 88, 130)):
        for i in range(10):
            x = 15 + i * 31
            if row == 2 and i in (4, 5):
                continue
            d.rectangle((x - 2, y - 3, x + 12, y + 22), fill=rgba(CHALK[4]))
            d.line((x + 12, y - 2, x + 12, y + 22), fill=rgba(CHALK[1]))
            d.pieslice((x - 2, y - 7, x + 12, y + 3), 180, 360, fill=rgba(CHALK[4]))
            d.rectangle((x, y, x + 10, y + 20), fill=(62, 70, 92, 255))
            d.polygon([(x, y), (x + 6, y), (x, y + 8)], fill=(112, 136, 168, 255))
            d.line((x + 5, y, x + 5, y + 20), fill=rgba(CHALK[3]))
            d.line((x, y + 9, x + 10, y + 9), fill=rgba(CHALK[3]))
    opening(d, 146, 128, 173, foot, CHALK, B(WOOD), 4)
    for x in range(149, 174, 4):
        d.line((x, 136, x, foot), fill=D(WOOD))
    d.line((160, 129, 160, foot), fill=INK)
    whole = under(outlined(art), lambda s: s.rectangle((6, foot - 5, 319, 175), fill=SHADOW))
    return whole.crop((0, 3, 320, 176))


def hermitage():
    """A low hermitage: pale panels between courses of brick, a small house roof over a hipped clay one, 160 x 132."""
    art, d = sheet(160, 132)
    foot = 125
    tiles(art, [(58, 4), (118, 4), (128, 30), (48, 30)], 2)
    d.rectangle((60, 31, 116, 52), fill=rgba(CREAM[0]))
    d = ImageDraw.Draw(art)
    d.rectangle((82, 12, 92, 24), fill=rgba(CREAM[1]))
    d.rectangle((84, 15, 90, 22), fill=DARK)
    tiles(art, [(14, 40), (150, 40), (158, 66), (2, 66)], 5)
    bricks(art, (6, 67, 153, foot), BRICK, "hermitage", 3, 8)
    for y in (71, 91):
        for x0, x1 in ((10, 44), (50, 96), (102, 149)):
            d = ImageDraw.Draw(art)
            d.rectangle((x0, y, x1, y + 15), fill=rgba(CREAM[0]))
            d.line((x0, y + 15, x1, y + 15), fill=rgba(CREAM[2]))
            d.line((x1, y, x1, y + 15), fill=rgba(CREAM[1]))
    ashlar(art, (6, foot - 14, 153, foot), ramp5((214, 200, 178), (120, 104, 96)), "hplinth", 0.55, 7, 13)
    d = ImageDraw.Draw(art)
    grille(d, 68, 80, 10, 16, CHALK)
    grille(d, 120, 86, 10, 16, CHALK)
    d.rectangle((20, 92, 39, foot), fill=rgba(CHALK[3]))
    d.rectangle((22, 95, 37, foot), fill=B(WOOD))
    for x in range(25, 38, 4):
        d.line((x, 95, x, foot), fill=D(WOOD))
    d.rectangle((18, 89, 41, 91), fill=D(BEAM))
    # a sundial with nothing written on it
    d.rectangle((72, 34, 84, 48), fill=rgba(CHALK[4]), outline=rgba(CHALK[1]))
    d.line((78, 36, 78, 46), fill=INK)
    d.line((78, 36, 82, 45), fill=INK)
    return under(outlined(art), lambda s: s.rectangle((8, foot - 5, 159, 131), fill=SHADOW))


def college_with_portal():
    """A long college of brick with a great stone doorway and iron balconies, its bell gable at the far end, 256 x 196."""
    art, d = sheet(256, 196)
    foot = 189
    top = 60
    tiles(art, [(34, top - 24), (249, top - 24), (253, top), (30, top)], 4)
    bricks(art, (32, top + 1, 251, foot), BRICK, "basilio", 3, 8)
    for y0, y1 in ((top + 8, 112), (124, foot - 20)):
        d = ImageDraw.Draw(art)
        d.rectangle((214, y0, 246, y1), fill=rgba(CREAM[0]))
        d.line((246, y0, 246, y1), fill=rgba(CREAM[1]))
        d.line((214, y1, 246, y1), fill=rgba(CREAM[2]))
    d = ImageDraw.Draw(art)
    band(d, 30, 253, top, CHALK, 4)
    band(d, 32, 251, 116, CHALK, 3)
    ashlar(art, (32, foot - 16, 251, foot), CHALK, "bplinth", 0.5, 8, 15)
    d = ImageDraw.Draw(art)
    for x in (52, 96, 186):
        balcony(d, x, 74, 12, 30, three(CHALK))
    for x in (52, 96):
        grille(d, x, 136, 12, 22, CHALK)
    grille(d, 224, 140, 12, 18, CHALK)
    # the doorway: rusticated stone to the cornice, a broken pediment over it
    ashlar(art, (128, 104, 172, foot), GOLDEN, "portal", 0.7, 9, 12)
    d = ImageDraw.Draw(art)
    d.polygon([(124, 104), (176, 104), (166, 92), (134, 92)], fill=rgba(GOLDEN[3]))
    d.line((124, 104, 176, 104), fill=rgba(GOLDEN[1]))
    d.line((134, 92, 166, 92), fill=rgba(GOLDEN[4]))
    d.rectangle((137, 124, 163, foot), fill=B(WOOD))
    d.rectangle((137, 124, 163, 126), fill=D(WOOD))
    for x in range(141, 164, 5):
        d.line((x, 126, x, foot), fill=D(WOOD))
    d.line((150, 125, 150, foot), fill=INK)
    d.point([(147, 160), (153, 160)], fill=B(YELLOW))
    # the bell gable
    bricks(art, (4, 14, 29, 60), RED_BRICK, "gable", 3, 7)
    d = ImageDraw.Draw(art)
    d.polygon([(2, 14), (31, 14), (16, 2)], fill=B(RED_BRICK))
    d.line((2, 14, 16, 2), fill=L(RED_BRICK))
    opening(d, 7, 24, 14, 44, CHALK, CLEAR, 1)
    opening(d, 19, 24, 26, 44, CHALK, CLEAR, 1)
    d.rectangle((9, 34, 12, 39), fill=(150, 122, 78, 255))
    d.rectangle((21, 34, 24, 39), fill=(150, 122, 78, 255))
    bricks(art, (4, 61, 31, foot), BRICK, "under", 3, 8)
    ashlar(art, (4, foot - 16, 31, foot), CHALK, "gplinth", 0.5, 8, 15)
    d = ImageDraw.Draw(art)
    d.line((16, 0, 16, 2), fill=INK)
    return under(outlined(art), lambda s: s.rectangle((6, foot - 5, 255, 195), fill=SHADOW))


def church_of_three_arches():
    """A brick church front: three stone arches at its foot, a round window in its pediment, a low wing with balls, 160 x 202."""
    art, d = sheet(160, 216)
    foot = 209
    bricks(art, (128, 96, 155, foot), RED_BRICK, "wing", 3, 8)
    d = ImageDraw.Draw(art)
    d.polygon([(128, 96), (156, 96), (156, 86), (146, 80), (138, 86), (128, 78)], fill=B(RED_BRICK))
    band(d, 128, 157, 96, CHALK, 3)
    for x in (138, 154):
        ball(d, (x - 3, 76, x + 3, 82), three(CHALK))
    ashlar(art, (128, foot - 30, 155, foot), CHALK, "wingfoot", 0.55, 8, 14)
    bricks(art, (34, 52, 127, foot), BRICK, "front", 3, 8)
    d = ImageDraw.Draw(art)
    d.polygon([(30, 52), (131, 52), (80, 16)], fill=B(BRICK))
    d.line((30, 52, 80, 16), fill=rgba(CHALK[4]), width=3)
    d.line((80, 16, 131, 52), fill=rgba(CHALK[2]), width=3)
    band(d, 30, 131, 52, CHALK, 4)
    d.ellipse((72, 30, 88, 46), fill=rgba(CHALK[4]))
    d.ellipse((75, 33, 85, 43), fill=DARK)
    d.line((80, 4, 80, 16), fill=INK, width=2)
    d.line((75, 8, 85, 8), fill=INK, width=2)
    d.rectangle((30, 56, 36, foot), fill=rgba(CHALK[3]))
    d.rectangle((125, 56, 131, foot), fill=rgba(CHALK[2]))
    grille(d, 74, 82, 12, 20, CHALK)
    for x in (50, 104):
        d.rectangle((x, 96, x + 8, 108), fill=rgba(CHALK[3]), outline=rgba(CHALK[1]))
    band(d, 34, 127, 124, CHALK, 3)
    ashlar(art, (36, 128, 125, foot), CHALK, "loggia", 0.62, 8, 14)
    d = ImageDraw.Draw(art)
    for x in (44, 70, 96):
        opening(d, x, 142, x + 20, foot, CHALK, DARK, 2)
    d.rectangle((73, 170, 87, foot), fill=B(WOOD))
    d.line((80, 170, 80, foot), fill=INK)
    whole = under(outlined(art), lambda s: s.rectangle((34, foot - 5, 159, 215), fill=SHADOW))
    short = Image.new("RGBA", (160, 202), CLEAR)
    short.paste(whole.crop((0, 0, 160, 60)), (0, 0))
    short.paste(whole.crop((0, 74, 160, 216)), (0, 60))
    return short


def bronze_pair():
    """Two figures of bronze on a bench of stone, talking: a broad one, and a thin one in a wide hat with a lance
    stood beside him, 48 x 52."""
    art, d = sheet(48, 52)
    bronze, dark, lit = (150, 116, 70), (98, 74, 52), (196, 160, 98)
    stone = ((226, 220, 204), (190, 182, 166), (132, 124, 118))
    d.rectangle((2, 36, 41, 41), fill=rgba(stone[0]), outline=rgba(stone[2]))
    for x in (5, 34):
        d.rectangle((x, 41, x + 4, 48), fill=rgba(stone[1]), outline=rgba(stone[2]))
    # the broad one, an arm out
    d.ellipse((7, 14, 16, 23), fill=rgba(bronze))
    d.ellipse((4, 22, 20, 38), fill=rgba(bronze))
    d.line((18, 27, 23, 26), fill=rgba(dark), width=2)
    d.rectangle((6, 37, 18, 40), fill=rgba(dark))
    d.rectangle((7, 40, 10, 48), fill=rgba(dark)); d.rectangle((14, 40, 17, 48), fill=rgba(dark))
    d.line((9, 15, 13, 15), fill=rgba(lit)); d.line((6, 26, 6, 33), fill=rgba(lit))
    # the thin one, a hand raised, the wide hat, the lance
    d.ellipse((28, 12, 34, 19), fill=rgba(bronze))
    d.rectangle((25, 11, 37, 12), fill=rgba(dark)); d.rectangle((28, 8, 34, 11), fill=rgba(bronze))
    d.polygon([(31, 19), (30, 23), (32, 23)], fill=rgba(dark))
    d.polygon([(28, 20), (35, 20), (36, 37), (27, 37)], fill=rgba(bronze))
    d.line((28, 23, 23, 18), fill=rgba(bronze), width=2)
    d.rectangle((27, 37, 36, 40), fill=rgba(dark))
    d.rectangle((28, 40, 30, 48), fill=rgba(dark)); d.rectangle((33, 40, 35, 48), fill=rgba(dark))
    d.line((29, 22, 29, 34), fill=rgba(lit))
    d.line((40, 3, 40, 48), fill=rgba(dark), width=2)
    d.polygon([(40, 0), (38, 5), (43, 5)], fill=rgba(lit))
    return under(outlined(art), lambda s: s.ellipse((2, 44, 46, 51), fill=SHADOW))


PICTURES.update({
    "buildings/colegio_torre_9.png": college_with_tower,
    "buildings/biblioteca_cuartel_10.png": brick_library,
    "buildings/ermita_paneles_5.png": hermitage,
    "buildings/colegio_portada_8.png": college_with_portal,
    "buildings/iglesia_arcos_5.png": church_of_three_arches,
    "objects/banco_bronces.png": bronze_pair,
})


def main(names):
    for path, draw in PICTURES.items():
        if names and Path(path).stem not in names:
            continue
        picture = draw()
        picture.save(ASSETS / path, optimize=True)
        print("made", path, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
