"""Draws the way from Coslada to Vallecas by code, on the pixel of the world and in its colours (assets/buildings/,
assets/objects/): the flooded quarry of Ambroz, the church and the old barracks of Vicálvaro, and the bare hill of
Almodóvar with its paths and what is seen from its top. Needs Pillow.

    python tools/generate_vicalvaro.py [name ...]     (no names: all; the noise is seeded)
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_coslada import pane, shade_right, under_eave  # noqa: E402
from generate_lossantos import DRY, SCRUB, bush, carcava  # noqa: E402
from generate_torrejon import tiles, toned  # noqa: E402
from generate_vallecas_places import (CREAM, GLASS, SLATE, dome_church, four_towers, leaning_pair, needle, plain_roofs, rough,  # noqa: E402
                                      stepped_tower, stone_ball)
from kit import (ASSETS, BAYER, BRASS, BRICK, CHURCH_BRICK, CLEAR, DEEP, GALVANISED, INK, IRON, RED, SANDSTONE, SHADOW, STONE,  # noqa: E402
                 WOOD, YELLOW, B, D, L, arch_opening, ball, block, bricks, clock, cornice, grounded, mix, outlined, rgba, sheet,
                 speckle, spun, vane)

TILE = 32
## The orange earth of the open quarry and the ochre of the hill, dark to light.
QUARRY = [(112, 58, 40), (150, 82, 46), (186, 108, 54), (216, 140, 74), (236, 172, 104), (248, 206, 150)]
OCHRE = [(122, 90, 60), (152, 114, 74), (178, 138, 90), (201, 162, 107), (220, 186, 130), (236, 208, 156)]
CHALK = ((250, 246, 234), (226, 218, 202), (178, 168, 158))
TRACK = ((248, 234, 194), (238, 218, 168), (186, 156, 112))
OLD_STONE = ((178, 164, 146), (142, 128, 114), (102, 92, 88))


# ---------------------------------------------------------------- the quarry


def quarry_face():
    """The cut face of the quarry, a sheet as LillomonTiles.face_piece reads it: orange earth with beds of white clay."""
    return carcava(QUARRY, "cantera", (6, 18, 34, 50))


def clay_heap():
    """A heap of the white clay that was dug there, 64 x 46."""
    art, d = sheet(64, 46)
    r = random.Random("heap")
    ramp = [CHALK[2], mix(CHALK[2], CHALK[1], 0.5), CHALK[1], CHALK[0]]
    for x in range(3, 61):
        rise = 34 * max(0.0, 1 - abs(x - 28) / (26 if x < 28 else 33)) ** 0.8 + 1.6 * math.sin(x / 2.7)
        for y in range(round(40 - rise), 42):
            light = 0.86 - 0.5 * (x - 14) / 44 - 0.012 * (y - 40 + rise) + r.uniform(-0.12, 0.12)
            art.putpixel((x, y), toned([rgba(c) for c in ramp], light, x, y))
    for _ in range(16):
        x, y = r.randrange(10, 54), r.randrange(24, 41)
        if art.getpixel((x, y))[3]:
            d.rectangle((x, y, x + 2, y + 1), fill=rgba(CHALK[0]))
            d.line((x, y + 2, x + 2, y + 2), fill=rgba(CHALK[2]))
    return grounded(outlined(art, rgba((112, 100, 100))), (1, 35, 63, 45))


def pylons():
    """A power line that joins itself from side to side: one lattice pylon and its three cables, 384 x 176."""
    art, d = sheet(384, 176)
    cx, foot = 192, 170
    steel, dark, light = B(GALVANISED), rgba((92, 100, 118)), L(GALVANISED)
    arms = ((34, 30), (56, 40), (78, 32))
    for y, half in arms:
        for side in (-1, 1):
            hang = (cx + side * half, y + 9)
            far = 192 + side * 192
            last = None
            for step in range(33):
                t = step / 32
                at = (round(hang[0] + (far - hang[0]) * t), round(hang[1] + 26 * (1 - (1 - t) ** 2)))
                if last:
                    d.line((*last, *at), fill=rgba((74, 78, 98)))
                last = at
    spread = lambda y: 3 + (y - 12) * 19 / (foot - 12) if y > 90 else 3 + (y - 12) * 0.075
    for y0 in range(16, foot, 13):
        y1 = min(foot, y0 + 13)
        a, b = spread(y0), spread(y1)
        for p, q in (((cx - a, y0), (cx + b, y1)), ((cx + a, y0), (cx - b, y1))):
            d.line((*p, *q), fill=dark)
        d.line((cx - b, y1, cx + b, y1), fill=dark)
    for y in range(12, foot):
        a = round(spread(y))
        d.line((cx - a - 1, y, cx - a, y), fill=light)
        d.line((cx + a, y, cx + a + 1, y), fill=dark)
        d.point((cx - a - 2, y), fill=INK)
        d.point((cx + a + 2, y), fill=INK)
    d.line((cx, 4, cx, 14), fill=INK)
    for y, half in arms:
        d.polygon([(cx - half, y), (cx, y - 9), (cx + half, y), (cx, y + 2)], outline=INK, fill=None)
        d.line((cx - half, y, cx + half, y), fill=steel, width=2)
        for x in range(cx - half + 6, cx + half - 4, 9):
            d.line((x, y, x + 4, y - 4), fill=dark)
        for side in (-1, 1):
            x = cx + side * half
            for k in range(3):
                d.rectangle((x - 1, y + 2 + k * 3, x + 1, y + 3 + k * 3), fill=rgba((150, 206, 214)))
                d.point((x + 1, y + 3 + k * 3), fill=INK)
    for x in (cx - 21, cx + 21):
        d.rectangle((x - 4, foot - 2, x + 4, foot + 4), fill=INK)
        d.rectangle((x - 3, foot - 1, x + 3, foot + 3), fill=B(STONE))
        d.line((x - 3, foot - 1, x + 3, foot - 1), fill=L(STONE))
    return art


def loader():
    """What the mine left behind: a rusty hopper on legs, the belt that climbed to it and the last white heap under its
    mouth, 224 x 166."""
    art, d = sheet(224, 166)
    foot = 156
    rust = ((214, 140, 92), (170, 96, 64), (114, 64, 54))
    # the belt, up from the left
    a, b = (8, 146), (140, 44)
    at = lambda t, off=0: (round(a[0] + (b[0] - a[0]) * t), round(a[1] + (b[1] - a[1]) * t) + off)
    for t in (0.2, 0.46, 0.72):
        x, y = at(t)
        for lean in (-7, 7):
            d.line((x, y, x + lean, foot), fill=INK, width=4)
            d.line((x, y, x + lean, foot), fill=rgba(rust[1]), width=2)
        d.line((x - 4, (y + foot) // 2, x + 4, (y + foot) // 2), fill=rgba(rust[2]), width=2)
    d.polygon([at(0, -8), at(1, -8), at(1, 9), at(0, 9)], fill=INK)
    d.polygon([at(0, -6), at(1, -6), at(1, 7), at(0, 7)], fill=rgba(rust[1]))
    d.line((*at(0, -6), *at(1, -6)), fill=rgba(rust[0]), width=2)
    d.line((*at(0, 6), *at(1, 6)), fill=rgba(rust[2]), width=2)
    for k in range(13):
        p, q = at(k / 13, 5), at((k + 1) / 13, -3)
        d.line((*p, *q), fill=rgba(rust[2]))
    d.line((*at(0, -8), *at(1, -8)), fill=rgba((62, 58, 72)), width=3)
    for t in (0.0, 1.0):
        x, y = at(t)
        d.ellipse((x - 8, y - 9, x + 8, y + 9), fill=INK)
        ball(d, (x - 6, y - 7, x + 6, y + 7), IRON)
        d.point((x, y), fill=L(IRON))
    # the hopper
    for x in (142, 204):
        d.rectangle((x - 3, 92, x + 4, foot), fill=INK)
        d.rectangle((x - 2, 92, x + 3, foot - 1), fill=rgba(rust[1]))
        d.line((x - 2, 92, x - 2, foot - 1), fill=rgba(rust[0]))
    for p, q in (((144, 112), (202, 150)), ((202, 112), (144, 150))):
        d.line((*p, *q), fill=INK, width=3)
        d.line((*p, *q), fill=rgba(rust[2]))
    d.rectangle((132, 32, 215, 86), fill=INK)
    d.polygon([(132, 86), (215, 86), (186, 118), (161, 118)], fill=INK)
    d.rectangle((133, 33, 214, 86), fill=rgba(rust[1]))
    d.polygon([(135, 86), (212, 86), (184, 116), (163, 116)], fill=rgba(mix(rust[1], rust[2], 0.45)))
    for x in range(133, 214, 9):
        d.line((x, 34, x, 86), fill=rgba(rust[0]))
        d.line((x + 1, 34, x + 1, 86), fill=rgba(mix(rust[1], rust[2], 0.6)))
    speckle(art, (133, 33, 213, 112), [rust[2], rust[0], (126, 84, 72)], 0.13, "rust")
    shade_right(art, (133, 33, 214, 86), 0.76, 10)
    d.rectangle((128, 26, 219, 34), fill=INK)
    block(d, (129, 27, 218, 32), GALVANISED)
    d.rectangle((133, 62, 214, 66), fill=rgba(rust[2]))
    d.line((133, 62, 214, 62), fill=rgba(rust[0]))
    d.rectangle((165, 116, 182, 124), fill=INK)
    d.rectangle((166, 117, 181, 123), fill=D(IRON))
    # a ladder
    for x in (206, 212):
        d.line((x, 34, x, foot - 2), fill=INK)
    for y in range(38, foot - 2, 6):
        d.line((206, y, 212, y), fill=L(IRON))
    # what never got loaded
    heap = clay_heap()
    art.alpha_composite(heap, (142, foot - 41))
    return grounded(outlined(art), (4, 145, 222, 165))


def tortoise():
    """A giant tortoise of stone half out of the ground, inside the string of a dig, 64 x 50."""
    art, d = sheet(64, 50)
    bone = [(116, 92, 72), (150, 122, 92), (186, 156, 118), (216, 190, 148), (238, 218, 180)]
    d.ellipse((2, 20, 61, 48), fill=rgba(OCHRE[0]))
    d.ellipse((4, 21, 60, 46), fill=rgba(OCHRE[1]))
    for x in range(9, 53):
        for y in range(8, 40):
            n, m = (x - 30) / 21, (y - 36) / 27
            if n * n + m * m <= 1 and y <= 38:
                seam = any(abs(x - s) < 1 for s in (20, 31, 42)) or y in (22, 23) and abs(n) < 0.86 or (x + y) % 22 == 0 and y > 23
                art.putpixel((x, y), toned([rgba(c) for c in bone], (0.95 - 0.35 * (n + 1) / 2 - 0.4 * (y - 9) / 30) * (0.45 if seam else 1), x, y))
    d.ellipse((50, 28, 61, 38), fill=rgba(bone[2]))
    d.ellipse((50, 28, 58, 34), fill=rgba(bone[3]))
    d.rectangle((56, 31, 57, 32), fill=INK)
    d.line((55, 36, 60, 36), fill=rgba(bone[0]))
    for x in (13, 40):
        d.ellipse((x, 34, x + 11, 42), fill=rgba(bone[1]))
        d.line((x + 2, 35, x + 8, 35), fill=rgba(bone[3]))
    art = outlined(art, rgba((84, 62, 52)))
    d = ImageDraw.Draw(art)
    for x, y in ((2, 40), (62, 40), (4, 18), (60, 18)):
        d.rectangle((x - 1, y - 8, x + 1, y), fill=INK)
        d.line((x, y - 7, x, y - 1), fill=L(WOOD))
    for p, q in (((2, 34), (62, 34)), ((2, 34), (4, 12)), ((62, 34), (60, 12)), ((4, 12), (60, 12))):
        if p[1] != 34 or q[1] != 34:
            d.line((*p, *q), fill=L(CREAM))
    d.line((2, 41, 62, 41), fill=L(CREAM))
    return grounded(art, (0, 38, 63, 49))


def flint():
    """Nodules of flint with a pale skin, one of them broken and shining, 32 x 26."""
    art, d = sheet(32, 26)
    for box in ((3, 10, 15, 21), (14, 6, 28, 20), (10, 15, 21, 23)):
        ball(d, box, ((236, 226, 206), (196, 182, 162), (140, 126, 116)))
    d.polygon([(18, 9), (26, 11), (24, 17), (17, 16)], fill=rgba((82, 78, 96)))
    d.line((18, 10, 24, 11), fill=rgba((168, 172, 196)))
    d.line((19, 13, 21, 15), fill=rgba((126, 124, 150)))
    return grounded(outlined(art), (2, 17, 31, 25))


def glider():
    """A small model glider a little above the ground, seen from the side, with its shadow on the grass under it, 40 x 44."""
    art, d = sheet(40, 44)
    white = ((255, 255, 250), (226, 230, 236), (168, 178, 196))
    d.polygon([(2, 12), (30, 9), (38, 11), (38, 13), (30, 14), (2, 14)], fill=B(RED))
    d.line((3, 12, 30, 9), fill=L(RED))
    d.polygon([(1, 5), (6, 5), (8, 12), (2, 12)], fill=B(YELLOW))
    d.polygon([(14, 14), (22, 14), (31, 21), (24, 21)], fill=B(white))
    d.line((14, 14, 24, 21), fill=D(white))
    d.polygon([(16, 10), (23, 9), (19, 1), (14, 1)], fill=L(white))
    d.line((17, 10, 14, 1), fill=D(white))
    d.rectangle((29, 10, 33, 11), fill=rgba((96, 166, 222)))
    art = outlined(art)
    under = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(under).ellipse((6, 36, 34, 42), fill=SHADOW)
    under.alpha_composite(art)
    return under


def mast():
    """The thin aerial mast on top of the hill: a lattice in red and white bands with small drums and its hut at the foot,
    40 x 168."""
    art, d = sheet(40, 168)
    red, white = ((226, 92, 80), (198, 58, 56), (140, 40, 48)), ((255, 252, 246), (232, 230, 230), (176, 178, 192))
    d.line((20, 2, 20, 18), fill=INK, width=2)
    d.point((20, 1), fill=B(RED))
    for i in range(9):
        y0, y1 = 18 + i * 16, 33 + i * 16
        tone = red if i % 2 == 0 else white
        half = 2 + i // 3
        d.rectangle((19 - half, y0, 21 + half, y1), fill=INK)
        for x in (20 - half, 20 + half):
            d.line((x, y0, x, y1), fill=B(tone))
        for y in range(y0, y1, 4):
            d.line((20 - half, y, 20 + half, y + 3), fill=B(tone) if (y // 4) % 2 else L(tone))
    grey = ((238, 240, 242), (204, 208, 216), (146, 152, 168))
    for x, y in ((11, 42), (28, 50), (11, 62)):
        d.ellipse((x - 5, y - 5, x + 4, y + 5), fill=INK)
        ball(d, (x - 4, y - 4, x + 3, y + 4), grey)
    d.rectangle((24, 146, 38, 163), fill=INK)
    block(d, (25, 147, 37, 162), grey)
    d.rectangle((29, 152, 33, 162), fill=B(IRON))
    whole = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(whole).ellipse((6, 158, 39, 166), fill=SHADOW)
    whole.alpha_composite(art)
    return whole


# ---------------------------------------------------------------- the village


def church():
    """Santa María la Antigua from its square: a tall square tower of brick to the left of the front, with its bells, the
    clock and a small slate cap, over a low chapel; a plain brick front with a three-cornered gable and panels of dark
    rubble and a stone doorway with a round arch, 256 x 372. Its door is on the sixth tile."""
    art, d = sheet(256, 372)
    foot = 360
    mid = 176
    fx0, fx1 = 102, 250
    # the front
    apex, eave = 148, 190
    d.polygon([(fx0 - 1, eave), (mid, apex - 6), (fx1 + 1, eave), (fx1 + 1, foot), (fx0 - 1, foot)], fill=INK)
    wall = Image.new("RGBA", art.size, CLEAR)
    bricks(wall, (fx0, apex - 14, fx1, foot), CHURCH_BRICK, "front", course=3, length=7)
    hold = Image.new("L", art.size, 0)
    ImageDraw.Draw(hold).polygon([(fx0, eave + 4), (mid, apex + 2), (fx1, eave + 4), (fx1, foot), (fx0, foot)], fill=255)
    art.paste(wall, (0, 0), hold)
    for x in range(fx0 - 3, fx1 + 4):
        y = round(apex - 6 + abs(x - mid) * (eave - apex + 6) / (fx1 - mid))
        d.line((x, y - 1, x, y + 5), fill=INK)
        d.line((x, y, x, y + 4), fill=B(SANDSTONE))
        d.point((x, y), fill=L(SANDSTONE))
        d.line((x, y + 6, x, y + 8), fill=D(CHURCH_BRICK))
    for y in (eave + 6, 262):
        d.rectangle((fx0 - 2, y, fx1 + 3, y + 5), fill=INK)
        block(d, (fx0 - 1, y + 1, fx1 + 2, y + 4), CHURCH_BRICK)
    d.ellipse((mid - 8, 166, mid + 8, 182), fill=INK)
    d.ellipse((mid - 7, 167, mid + 7, 181), fill=B(SANDSTONE))
    d.ellipse((mid - 4, 170, mid + 4, 178), fill=DEEP)
    for box, seed in (((108, 270, 134, 292), "a"), ((108, 304, 134, 346), "b"), ((218, 270, 244, 292), "c"), ((218, 304, 244, 346), "d"),
                      ((142, 212, 160, 254), "e"), ((192, 212, 210, 254), "f"), ((112, 212, 134, 254), "g"), ((218, 212, 240, 254), "h")):
        d.rectangle((box[0] - 1, box[1] - 1, box[2] + 1, box[3] + 1), fill=D(CHURCH_BRICK))
        rough(art, box, OLD_STONE, seed)
    pane(d, (mid - 9, 212, mid + 9, 236), GLASS, STONE, (mid,))
    block(d, (mid - 11, 238, mid + 11, 240), SANDSTONE)
    for x, y in ((121, 274), (231, 274), (121, 318), (231, 318)):
        pane(d, (x - 6, y, x + 6, y + 14), GLASS, STONE)
        for bar in range(x - 3, x + 5, 3):
            d.line((bar, y + 1, bar, y + 13), fill=INK)
    # the doorway: a flat stone frame round a wide arch
    d.rectangle((mid - 31, 276, mid + 31, foot), fill=INK)
    d.rectangle((mid - 30, 277, mid + 30, foot), fill=B(STONE))
    for y in range(284, foot, 11):
        d.line((mid - 30, y, mid + 30, y), fill=D(STONE))
    speckle(art, (mid - 30, 277, mid + 30, foot), [STONE[0], STONE[2]], 0.09, "door")
    d.line((mid - 30, 277, mid - 30, foot), fill=L(STONE))
    d.rectangle((mid - 35, 270, mid + 35, 278), fill=INK)
    block(d, (mid - 34, 271, mid + 34, 276), STONE)
    for x in (mid - 28, mid + 28):
        stone_ball(d, x, 270)
    d.pieslice((mid - 19, 288, mid + 19, 326), 180, 360, fill=INK)
    d.rectangle((mid - 19, 307, mid + 19, foot), fill=INK)
    d.pieslice((mid - 17, 290, mid + 17, 324), 180, 360, fill=B(WOOD))
    d.rectangle((mid - 17, 307, mid + 17, foot), fill=B(WOOD))
    for x in range(mid - 14, mid + 17, 4):
        d.line((x, 298, x, foot), fill=D(WOOD))
    d.line((mid - 17, 307, mid - 17, foot), fill=L(WOOD))
    d.line((mid, 290, mid, foot), fill=INK)
    for y in (314, 328, 342):
        for x in range(mid - 15, mid + 16, 5):
            d.point((x, y), fill=L(BRASS))
    # the tower
    tx0, tx1 = 40, 101
    c = 70
    d.rectangle((tx0 - 1, 100, tx1 + 1, foot), fill=INK)
    bricks(art, (tx0, 100, tx1, foot), CHURCH_BRICK, "tower", course=3, length=7)
    for y0, y1, seed in ((206, 246, "t1"), (262, 296, "t2"), (308, foot - 8, "t3")):
        d.rectangle((tx0 + 10, y0 - 1, tx1 - 10, y1 + 1), fill=D(CHURCH_BRICK))
        rough(art, (tx0 + 11, y0, tx1 - 11, y1), OLD_STONE, seed)
    for y in (158, 194, 252, 300):
        cornice(d, tx0, tx1, y)
    for x0, x1 in ((tx0 + 5, tx0 + 9), (tx1 - 9, tx1 - 5)):
        d.rectangle((x0, 164, x1, 192), fill=B(BRICK))
        d.line((x0, 164, x0, 192), fill=L(CHURCH_BRICK))
        d.line((x1, 164, x1, 192), fill=D(CHURCH_BRICK))
    for y in (218, 268, 320):
        pane(d, (c - 4, y, c + 4, y + 13), GLASS, STONE)
    arch_opening(d, c - 12, 108, c + 12, 150, DEEP, SANDSTONE)
    d.line((c - 11, 122, c + 11, 122), fill=B(WOOD), width=2)
    d.pieslice((c - 8, 122, c + 8, 146), 180, 360, fill=B(BRASS))
    d.rectangle((c - 8, 133, c + 8, 140), fill=B(BRASS))
    d.line((c - 5, 128, c - 5, 140), fill=L(BRASS))
    d.line((c - 10, 141, c + 10, 141), fill=D(BRASS), width=2)
    d.rectangle((c - 1, 143, c + 1, 145), fill=B(IRON))
    cornice(d, tx0, tx1, 96)
    # the smaller storey over the bells, with the clock
    ux0, ux1 = tx0 + 8, tx1 - 8
    d.rectangle((ux0 - 1, 52, ux1 + 1, 97), fill=INK)
    bricks(art, (ux0, 52, ux1, 96), CHURCH_BRICK, "top", course=3, length=7)
    clock(d, c, 80, 8)
    arch_opening(d, c - 5, 55, c + 5, 68, DEEP, SANDSTONE)
    cornice(d, ux0, ux1, 47)
    for x in (tx0 + 3, tx1 - 3):
        stone_ball(d, x, 96)
    spun(art, c, [(28, 5), (34, 9), (41, 16), (47, 22)], SLATE)
    d.rectangle((c - 6, 14, c + 6, 28), fill=INK)
    d.rectangle((c - 5, 15, c + 5, 27), fill=B(SLATE))
    d.rectangle((c - 2, 17, c + 2, 27), fill=DEEP)
    spun(art, c, [(7, 1), (11, 4), (14, 7)], SLATE)
    vane(d, c, 0, 8, 2)
    # the low chapel at the tower's foot
    d.rectangle((1, 282, 46, foot), fill=INK)
    bricks(art, (2, 284, 45, foot), CHURCH_BRICK, "chapel", course=3, length=7)
    rough(art, (24, 306, 40, foot - 12), OLD_STONE, "chapel")
    d.polygon([(0, 284), (6, 262), (48, 262), (48, 284)], fill=INK)
    tiles(art, [(8, 264), (47, 264), (47, 282), (2, 282)])
    arch_opening(d, 7, 316, 19, foot, DEEP, CHURCH_BRICK)
    d.rectangle((8, 326, 18, foot), fill=rgba((54, 92, 74)))
    d.line((13, 324, 13, foot), fill=INK)
    # shade
    under_eave(art, (tx0, 101, tx1, 105))
    under_eave(art, (tx1 + 2, eave + 13, tx1 + 8, foot), 0.8)
    shade_right(art, (tx0, 101, tx1, foot), 0.8, 6)
    shade_right(art, (fx1 - 6, eave + 13, fx1, 352), 0.84, 5)
    under_eave(art, (2, 284, 45, 288))
    # a low wall of rubble with its coping, left open before the door
    for x0, x1 in ((0, mid - 38), (mid + 38, 255)):
        d.rectangle((x0, foot - 14, x1, 371), fill=INK)
        rough(art, (x0 + 1, foot - 9, x1 - 1, 370), OLD_STONE, f"wall {x0}")
        block(d, (x0, foot - 13, x1, foot - 9), STONE)
    d.rectangle((mid - 37, foot, mid + 37, 371), fill=INK)
    for y in (foot, foot + 6):
        block(d, (mid - 36, y, mid + 36, y + 5), STONE)
    for x in (mid - 42, mid + 42):
        stone_ball(d, x, foot - 13)
    return art


def barracks():
    """The old barracks, today a place to study: a long brick range of two floors with bands of stone, under tiles, with
    a gable over the door and one at each end, 352 x 172. Its door is on the sixth tile."""
    art, d = sheet(352, 172)
    foot, top = 164, 64
    mid = 176
    d.polygon([(1, top), (14, 32), (338, 32), (351, top)], fill=INK)
    tiles(art, [(15, 34), (337, 34), (349, top - 2), (3, top - 2)])
    d.line((15, 33, 337, 33), fill=L(CHURCH_BRICK))
    d.rectangle((3, top, 348, foot), fill=INK)
    bricks(art, (4, top, 347, foot), CHURCH_BRICK, "range", course=3, length=7)
    under_eave(art, (4, top, 347, top + 5))
    blocks_at = ((8, 62), (mid - 32, mid + 32), (290, 344))
    for x0, x1 in blocks_at:
        c = (x0 + x1) // 2
        peak = top - 40 if x0 == mid - 32 else top - 30
        d.polygon([(x0 - 4, top + 1), (c, peak - 4), (x1 + 4, top + 1)], fill=INK)
        front = Image.new("RGBA", art.size, CLEAR)
        bricks(front, (x0 - 1, 0, x1 + 1, foot), CHURCH_BRICK, f"gable {x0}", course=3, length=7)
        hold = Image.new("L", art.size, 0)
        ImageDraw.Draw(hold).polygon([(x0 - 1, top + 1), (c, peak + 1), (x1 + 1, top + 1), (x1 + 1, foot), (x0 - 1, foot)], fill=255)
        d.rectangle((x0 - 2, top, x1 + 2, foot), fill=INK)
        art.paste(front, (0, 0), hold)
        for side in (-1, 1):
            end = (c + side * ((x1 - x0) // 2 + 3), top)
            d.line((c, peak - 1, *end), fill=B(SANDSTONE), width=3)
            d.line((c, peak - 2, end[0], end[1] - 1), fill=L(SANDSTONE))
        for y in range(top + 10, foot - 10, 11):
            for x in (x0, x1 - 8):
                block(d, (x, y, x + 8, y + 5), SANDSTONE)
        d.rectangle((x0 - 1, top - 4, x1 + 1, top + 1), fill=INK)
        block(d, (x0, top - 3, x1, top), SANDSTONE)
    d.ellipse((mid - 8, top - 26, mid + 8, top - 10), fill=INK)
    d.ellipse((mid - 7, top - 25, mid + 7, top - 11), fill=B(SANDSTONE))
    d.ellipse((mid - 4, top - 22, mid + 4, top - 14), fill=B(GLASS))
    for c in (35, 317):
        d.ellipse((c - 5, top - 16, c + 5, top - 6), fill=INK)
        d.ellipse((c - 3, top - 14, c + 3, top - 8), fill=B(GLASS))
    # the bands of stone
    d.rectangle((3, 110, 348, 115), fill=INK)
    block(d, (4, 111, 347, 114), SANDSTONE)
    d.rectangle((2, foot - 11, 349, foot + 1), fill=INK)
    block(d, (3, foot - 10, 348, foot), STONE)
    for x in range(20, 348, 24):
        d.line((x, foot - 9, x, foot - 1), fill=D(STONE))
    for x in (24, 46, 78, 98, 118, 138, 160, 192, 214, 234, 254, 274, 306, 328):
        for y in (74, 120):
            if y == 120 and x in (160, 192):
                continue
            d.rectangle((x - 8, y - 4, x + 8, y + 1), fill=INK)
            block(d, (x - 7, y - 3, x + 7, y), SANDSTONE)
            pane(d, (x - 5, y + 2, x + 5, y + 24), GLASS, CREAM, (x,))
            block(d, (x - 7, y + 26, x + 7, y + 28), SANDSTONE)
    # the way in
    d.pieslice((mid - 19, 112, mid + 19, 150), 180, 360, fill=INK)
    d.rectangle((mid - 19, 131, mid + 19, foot), fill=INK)
    d.pieslice((mid - 18, 113, mid + 18, 149), 180, 360, fill=L(SANDSTONE))
    d.rectangle((mid - 18, 131, mid + 18, foot), fill=B(SANDSTONE))
    d.pieslice((mid - 13, 118, mid + 13, 144), 180, 360, fill=INK)
    d.rectangle((mid - 13, 131, mid + 13, foot), fill=INK)
    d.pieslice((mid - 12, 119, mid + 12, 143), 180, 360, fill=B(GLASS))
    d.rectangle((mid - 12, 131, mid + 12, foot), fill=B(GLASS))
    d.line((mid - 12, 131, mid + 12, 131), fill=INK)
    for x in (mid - 6, mid, mid + 6):
        d.line((x, 120, x, foot), fill=INK)
    d.line((mid - 11, 146, mid - 8, 143), fill=L(GLASS))
    d.line((mid + 2, 146, mid + 5, 143), fill=L(GLASS))
    for x in (mid - 25, mid + 25):
        d.rectangle((x - 3, 124, x + 3, 134), fill=INK)
        d.rectangle((x - 2, 126, x + 2, 132), fill=rgba((255, 236, 170)))
    shade_right(art, (300, top + 2, 347, foot - 12), 0.86, 5)
    d.rectangle((mid - 24, foot - 3, mid + 24, 171), fill=INK)
    block(d, (mid - 23, foot - 2, mid + 23, foot + 2), STONE)
    block(d, (mid - 23, foot + 3, mid + 23, 170), STONE)
    return grounded(art, (0, 156, 351, 171))


# ---------------------------------------------------------------- the hill

## The hill lies on the tiles of its map from the column and the row HILL_AT; what follows is in tiles of the map.
HILL_AT = (1, 0)
HILL_SIZE = (26, 22)
## Its flat top: left, top, right and bottom.
SUMMIT = (2.8, -1.0, 25.2, 7.75)
## Where its foot is, the same way.
FOOT = (1.2, -4.0, 26.9, 21.6)
## The level terraces cut across its face, from side to side: top and bottom rows, the last ones out.
LEDGES = [(10, 12), (14, 16), (18, 20)]
## The path that climbs it, as rectangles of whole tiles: left, top, right and bottom, the last ones out.
PATHS = [(22, 19, 24, 22), (6, 18, 24, 20), (6, 14, 8, 20), (6, 14, 22, 16), (20, 10, 22, 16), (8, 10, 22, 12), (8, 7, 10, 12)]


def hill():
    """The flanks of the hill of Almodóvar round its flat top, which is left clear for the ground of the map: a wide table
    of ochre earth cut in level terraces, and the worn path that goes up it from side to side."""
    wide, high = HILL_SIZE[0] * TILE, HILL_SIZE[1] * TILE
    art, d = sheet(wide, high)
    px = art.load()
    r = random.Random("almodovar")
    grain = [[r.uniform(-0.05, 0.05) for _ in range(32)] for _ in range(32)]
    ox, oy = HILL_AT[0] * TILE, HILL_AT[1] * TILE
    top = [v * TILE for v in SUMMIT]
    toe = [v * TILE for v in FOOT]
    ramp = [rgba(c) for c in OCHRE]
    lanes = [[v * TILE for v in lane] for lane in PATHS]

    def down(x, y):
        """How far from the top (0) to the foot (1) a point is, and which way its slope looks."""
        parts = ((top[0] - x) / (top[0] - toe[0]), (x - top[2]) / (toe[2] - top[2]), (y - top[3]) / (toe[3] - top[3]))
        side = [max(0.0, p) for p in parts]
        # the rounded corners of a table
        flank = max(side[0], side[1])
        t = (flank ** 2.6 + side[2] ** 2.6) ** (1 / 2.6)
        west, east, south = side[0] ** 2, side[1] ** 2, side[2] ** 2
        whole = max(1e-6, west + east + south)
        return t, (0.24 * west - 0.22 * east) / whole

    def shelf(x, y):
        """How far down a terrace a point is, from 0 at its back to 1 at its lip; None on a face."""
        for y0, y1 in LEDGES:
            t = (y / TILE - y0 - 0.02 - 0.05 * math.sin(x / 37) - 0.03 * math.sin(x / 11)) / (y1 - y0 - 0.06)
            if 0 <= t <= 1:
                return t
        return None

    def off_path(x, y):
        """How far a point is from the path, in pixels; under zero on it."""
        near = 99.0
        for x0, y0, x1, y1 in lanes:
            dx, dy = max(x0 + 22 - x, x - x1 + 22, 0), max(y0 + 22 - y, y - y1 + 22, 0)
            near = min(near, math.hypot(dx, dy) - 22)
        return near + 1.6 * math.sin(x / 9 + y / 23) + 1.1 * math.sin(x / 3.7 + y / 5)
    for sy in range(high):
        y = sy + oy
        for sx in range(wide):
            x = sx + ox
            t, facing = down(x, y)
            edge = 0.012 * math.sin(x / 13 + y / 31) + 0.008 * math.sin(x / 5 + y / 7)
            off = off_path(x, y)
            if t <= 0.0 or t + edge <= 0.0 or t + edge >= 1.0:
                continue
            level = shelf(x, y)
            speck = grain[sy // 2 % 32][sx // 2 % 32]
            if off < -13 and (level is not None or off > -99):
                tone = TRACK[1] if speck > -0.036 else mix(TRACK[1], TRACK[2], 0.4)
                px[sx, sy] = rgba(mix(tone, OCHRE[4], 0.45 if off > -17 else 0.2))
                continue
            if level is not None:
                # flat ground: paler than the faces, a shade under the face behind it and a bright lip
                light = 0.8 + 1.3 * speck - (0.26 if level < 0.07 else 0.1 if level < 0.14 else 0) + (0.17 if level > 0.94 else 0)
                px[sx, sy] = toned(ramp, light + 0.3 * facing, sx, sy)
                continue
            step = (y / TILE + 0.05 * math.sin(x / 47) + 0.03 * math.sin(x / 13)) * 2.0
            part = step - math.floor(step)
            light = 0.44 + facing + speck
            light += 0.16 if part < 0.16 else -0.2 if part > 0.84 else 0.04 - 0.14 * part
            # gullies the rain cut, straight down the slope
            rill = math.sin(x / 17 + 1.4 * math.sin(x / 61))
            light -= 0.12 * max(0.0, rill - 0.72) / 0.28
            if t + edge < 0.03:
                light += 0.2
            px[sx, sy] = toned(ramp, light, sx, sy)
    # dry grass on the lip of the top and in the steps
    for sx in range(wide):
        x = sx + ox
        for sy in range(1, high):
            if px[sx, sy][3] and not px[sx, sy - 1][3] and off_path(x, sy + oy) > 4 and r.random() < 0.7:
                for i in range(r.choice((1, 2, 3))):
                    if sy - i >= 0:
                        px[sx, sy - i] = rgba(DRY[min(3, i + 1)])
                break
    for _ in range(520):
        sx, sy = r.randrange(4, wide - 4), r.randrange(4, high - 8)
        t, _facing = down(sx + ox, sy + oy)
        if 0.05 < t < 0.95 and off_path(sx + ox, sy + oy) > 7 and px[sx, sy][3]:
            for i in range(r.choice((2, 3, 4))):
                for side in (-1, 0, 1):
                    if i < 3 - abs(side):
                        px[sx + side * (1 + i // 2), sy - i] = rgba(DRY[min(3, i + r.choice((0, 1)))])
    spots = sorted((r.randrange(260, high - 10), r.randrange(20, wide - 20)) for _ in range(70))
    for sy, sx in spots:
        t, _facing = down(sx + ox, sy + oy)
        if 0.3 < t < 0.95 and off_path(sx + ox, sy + oy) > 12 and r.random() < 0.5:
            bush(art, sx, sy, r.choice((4, 5, 6)), r, SCRUB)
    for _ in range(60):
        sx, sy = r.randrange(8, wide - 8), r.randrange(8, high - 8)
        t, _facing = down(sx + ox, sy + oy)
        if 0.05 < t < 0.95 and off_path(sx + ox, sy + oy) > 7:
            d.rectangle((sx, sy, sx + 2, sy + 1), fill=rgba((232, 226, 214)))
            d.line((sx, sy + 2, sx + 2, sy + 2), fill=rgba((120, 100, 86)))
    # its shade on the plain
    shade = Image.new("RGBA", art.size, CLEAR)
    s = shade.load()
    for sy in range(high):
        for sx in range(wide):
            if not px[sx, sy][3]:
                t, _facing = down(sx + ox - 7, sy + oy - 6)
                if 0.4 < t < 0.985 and (sx + ox > top[2] or sy + oy > top[3]):
                    s[sx, sy] = (*SHADOW[:3], 62)
    shade.alpha_composite(art)
    return shade


def view():
    """What lies north of the hill by day: the sky, the sierra, Madrid to the left with its landmarks, Vicálvaro nearer with
    the tower of its church among its flats, the railway, and the dry plain with the path that comes from the
    village, 1888 x 544. Its last 32 rows are clear, for the hill's own ground."""
    wide, high = 1888, 544
    art, d = sheet(wide, high)
    px = art.load()
    r = random.Random("vicalvaro view")
    horizon, edge = 402, high - TILE
    for y in range(horizon + 8):
        for x in range(wide):
            k = max(0, min(1, y / horizon + (BAYER[y % 4][x % 4] - 8) / 260))
            px[x, y] = rgba(mix((104, 170, 228), (222, 238, 242), round(k * 11) / 11))
    for _ in range(34):
        x, y, long = r.randrange(wide), r.randrange(16, 330), r.randrange(50, 120)
        puffs = [(x + r.randrange(long), r.randrange(8, 20)) for _ in range(r.randrange(5, 9))]
        for a, half in puffs:
            d.ellipse((a - half, y - half // 3, a + half, y + half // 3 + 1), fill=rgba((204, 220, 234)))
        for a, half in puffs:
            d.ellipse((a - half, y - half // 3 - 3, a + half - 3, y + half // 3 - 3), fill=rgba((250, 252, 252)))
    for base, tall, tone, seed in ((horizon - 4, 36, (156, 178, 210), 0.6), (horizon, 20, (136, 158, 190), 2.9)):
        for x in range(wide):
            rise = tall * (0.55 + 0.28 * math.sin(x / 163 + seed) + 0.13 * math.sin(x / 57 + 2 * seed) + 0.05 * math.sin(x / 19))
            d.line((x, round(base - rise), x, horizon + 6), fill=rgba(tone))
            d.point((x, round(base - rise)), fill=rgba(mix(tone, (255, 255, 255), 0.4)))
    # the plain, field by field, larger as it comes near
    d.rectangle((0, horizon, wide, high), fill=rgba((196, 178, 120)))
    y = horizon
    while y < edge + 8:
        deep = max(4, round((y - horizon) * 0.13) + 3)
        x = -r.randrange(80)
        while x < wide:
            long = r.randrange(60, 130) * (1 + (y - horizon) // 40)
            tone = r.choice(((204, 184, 118), (214, 192, 124), (190, 170, 108), (186, 166, 118), (178, 172, 104)))
            tone = mix(tone, (206, 214, 206), max(0.0, 0.4 - (y - horizon) / 170))
            d.rectangle((x, y, x + long, y + deep), fill=rgba(tone))
            for k in range(2, deep, 4):
                d.line((x, y + k, x + long, y + k), fill=rgba(mix(tone, (128, 108, 70), 0.14)))
            x += long + 1
        d.line((0, y, wide, y), fill=rgba((168, 152, 100)))
        y += deep
    # Madrid, on the left
    marks = [(leaning_pair, 430, 36, 36), (four_towers, 520, 4, 74), (dome_church, 650, 30, 30), (needle, 742, 14, 14), (stepped_tower, 836, 23, 23)]
    plain_roofs(d, 960, horizon + 10, [(at - left, at + right) for _, at, left, right in marks], r)
    for draw, at, _, _ in marks:
        draw(d, at, horizon + 10)
    for _ in range(260):
        a, rad = r.randrange(0, 1010), r.randrange(3, 7)
        d.ellipse((a - rad, horizon + 9 - rad, a + rad, horizon + 10 + rad // 2), fill=rgba((92, 120, 86)))
        d.ellipse((a - rad, horizon + 9 - rad, a + rad - 2, horizon + 8), fill=rgba((124, 150, 98)))
    # Vicálvaro, nearer: flats of brick, and the tower over them
    ground = horizon + 62
    for row in range(3):
        foot = ground - 26 + row * 14
        x = 970 + r.randrange(20)
        while x < 1590 - row * 40:
            w, h = r.randrange(26, 50), r.randrange(20, 34) + row * 4
            m = r.choice((((214, 128, 94), (184, 98, 72), (138, 72, 60)), ((190, 112, 90), (156, 84, 70), (114, 62, 58)), ((240, 214, 172), (214, 184, 140), (168, 138, 108))))
            if not (abs(x + w / 2 - 1140) < 46 and row > 0):
                d.rectangle((x - 1, foot - h - 1, x + w + 1, foot), fill=INK)
                d.rectangle((x, foot - h, x + w, foot), fill=B(m))
                d.rectangle((x + w - 5, foot - h, x + w, foot), fill=D(m))
                d.rectangle((x - 1, foot - h, x + w + 1, foot - h + 1), fill=L(CREAM))
                for yy in range(foot - h + 5, foot - 4, 7):
                    for xx in range(x + 3, x + w - 8, 6):
                        d.rectangle((xx, yy, xx + 2, yy + 3), fill=B(GLASS))
                        d.point((xx, yy), fill=L(GLASS))
            x += w + r.choice((2, 3, 9))
    foot = ground + 4
    d.rectangle((1130, foot - 26, 1176, foot), fill=INK)
    d.rectangle((1131, foot - 25, 1175, foot), fill=B(CHURCH_BRICK))
    d.polygon([(1128, foot - 25), (1152, foot - 40), (1178, foot - 25)], fill=D(CHURCH_BRICK), outline=INK)
    d.rectangle((1148, foot - 12, 1157, foot), fill=INK)
    for x0, x1, y0, y1 in ((1110, 1131, foot - 62, foot), (1113, 1128, foot - 76, foot - 62)):
        d.rectangle((x0 - 1, y0 - 1, x1 + 1, y1), fill=INK)
        d.rectangle((x0, y0, x1, y1), fill=B(CHURCH_BRICK))
        d.line((x0, y0, x0, y1), fill=L(CHURCH_BRICK))
        d.rectangle((x1 - 4, y0, x1, y1), fill=D(CHURCH_BRICK))
        d.line((x0 - 1, y0, x1 + 1, y0), fill=B(SANDSTONE))
    d.rectangle((1117, foot - 56, 1124, foot - 42), fill=DEEP)
    d.rectangle((1119, foot - 72, 1122, foot - 67), fill=L(CREAM))
    spun(art, 1120, [(foot - 92, 1), (foot - 84, 4), (foot - 77, 8)], SLATE)
    d.line((1120, foot - 100, 1120, foot - 92), fill=INK)
    for _ in range(150):
        a, rad = r.randrange(960, 1570), r.randrange(4, 8)
        if not 1124 < a < 1180:
            d.ellipse((a - rad - 1, ground + 4 - rad, a + rad + 1, ground + 6 + rad // 2), fill=rgba((62, 90, 66)))
            d.ellipse((a - rad, ground + 4 - rad, a + rad - 2, ground + 4), fill=rgba((104, 136, 82)))
    # the railway, with its train
    rail = ground + 22
    d.rectangle((0, rail, wide, rail + 6), fill=rgba((150, 134, 118)))
    d.line((0, rail + 1, wide, rail + 1), fill=rgba((96, 90, 98)))
    d.line((0, rail + 5, wide, rail + 5), fill=rgba((96, 90, 98)))
    for x in range(0, wide, 6):
        d.line((x, rail + 2, x, rail + 4), fill=rgba((116, 92, 80)))
    for x in range(30, wide, 90):
        d.line((x, rail - 15, x, rail), fill=rgba((92, 96, 112)))
        d.line((x, rail - 14, x + 7, rail - 14), fill=rgba((92, 96, 112)))
    for k in range(4):
        x = 1480 + k * 45
        d.rounded_rectangle((x, rail - 9, x + 43, rail + 3), 2, fill=INK)
        d.rectangle((x + 1, rail - 8, x + 42, rail + 1), fill=rgba((240, 240, 238)))
        d.rectangle((x + 1, rail - 2, x + 42, rail + 1), fill=B(RED))
        for xx in range(x + 4, x + 38, 7):
            d.rectangle((xx, rail - 7, xx + 4, rail - 4), fill=B(GLASS))
    # the path down to the village; it leaves the picture over the way out of the map
    line = [(1376, edge + 12), (1376, edge - 8)]
    for k in range(1, 25):
        line.append((round(1376 - 86 * k / 24 - 16 * math.sin(k / 24 * math.tau) * (1 - k / 30)), round(edge - 8 + (ground + 14 - edge) * k / 24)))
    broad = lambda at: max(5, round(64 * ((at - ground) / (edge - ground)) ** 1.7)) if at < edge else 64
    for grow, tone in ((2, TRACK[2]), (0, TRACK[1])):
        for (xa, ya), (xb, yb) in zip(line, line[1:]):
            for y in range(yb, ya + 1):
                x = xa + (xb - xa) * (ya - y) / max(1, ya - yb)
                half = broad(y) / 2 if y > ground + 7 else 2
                d.line((round(x - half) - grow, y, round(x + half) + grow, y), fill=rgba(tone))
    spots = sorted((r.randrange(rail + 12, edge + 4), r.randrange(6, wide - 6)) for _ in range(300))
    for y, x in spots:
        if abs(x - 1376 + 86 * (edge - y) / (edge - rail)) > 58:
            bush(art, x, y, 2 + (y - rail) // 16, r, SCRUB if r.random() < 0.5 else [(110, 100, 58), (150, 138, 76), (190, 174, 98), (220, 204, 132)])
    for x in range(wide):
        d.line((x, edge + 6 + round(2 * math.sin(x / 9) + math.sin(x / 3.3)), x, high), fill=CLEAR)
    return art


PICTURES = {
    "objects/cantera.png": quarry_face, "objects/monton_blanco.png": clay_heap, "buildings/tortuga_piedra.png": tortoise, "objects/silex.png": flint,
    "buildings/tendido.png": pylons, "buildings/tolva.png": loader, "buildings/planeador.png": glider, "buildings/antena_almodovar.png": mast,
    "buildings/iglesia_vicalvaro_8.png": church, "buildings/cuartel_11.png": barracks,
    "buildings/cerro_almodovar.png": hill, "buildings/vista_vicalvaro.png": view,
}


def main(names):
    for path, draw in PICTURES.items():
        if names and Path(path).stem not in names:
            continue
        picture = draw()
        picture.save(ASSETS / path, optimize=True)
        print("made", path, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
