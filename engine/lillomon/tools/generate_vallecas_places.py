"""Draws the places of Vallecas by code, on the pixel of the world and in its colours (assets/buildings/,
assets/objects/): the church of the Villa and its twin fountains, the air tree, the blocks of flats with their
washing, Madrid as seen from the Tío Pío and its hills, and the building land of Valdecarros. Needs Pillow.

    python tools/generate_vallecas_places.py [name ...]     (no names: all; the noise is seeded)

Nothing is written on them. The mural is our own.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_coslada import balcony, pane, pot, shade_right, under_eave  # noqa: E402
from kit import (ASSETS, BAYER, BRICK, CHURCH_BRICK, CLEAR, DEEP, GALVANISED, INK, IRON, LEAF, ORANGE, SANDSTONE, SKY,  # noqa: E402
                 STONE, STRAW, TEAL, WOOD, WOOD_INK, YELLOW, B, D, L, arch_opening, awning, ball, block, bricks, clock, cornice, grounded,
                 mix, outlined, rgba, sheet, speckle, spun, vane)

SLATE = ((146, 160, 186), (100, 114, 142), (68, 80, 108))
BELL = ((214, 176, 112), (170, 128, 76), (118, 84, 58))
RUBBLE = ((226, 208, 174), (202, 180, 144), (160, 138, 110))
ROSE = ((216, 156, 120), (188, 122, 92), (146, 88, 72))
CREAM = ((252, 244, 222), (234, 220, 188), (196, 178, 146))
OCHRE = ((244, 206, 116), (220, 176, 84), (176, 132, 62))
RED_BRICK = ((214, 118, 82), (182, 86, 60), (136, 60, 48))
DARK_BRICK = ((190, 104, 80), (154, 76, 62), (112, 54, 50))
SAND_BRICK = ((236, 196, 142), (210, 166, 112), (164, 122, 84))
WHITE = ((255, 255, 252), (232, 234, 236), (184, 190, 202))
GLASS = ((186, 222, 236), (116, 168, 200), (70, 108, 150))
DARK_GLASS = ((108, 142, 156), (58, 82, 98), (40, 56, 74))
STEEL = ((150, 164, 176), (100, 114, 130), (64, 76, 94))
CONCRETE = ((226, 222, 210), (194, 190, 180), (148, 144, 142))
CLAY = ((226, 128, 84), (190, 92, 62), (138, 62, 52))
PANEL = ((140, 184, 220), (72, 108, 164), (44, 68, 116))
TURF = ((178, 226, 132), (132, 194, 112), (96, 158, 98), (70, 124, 84))
PATH = ((240, 222, 180), (218, 196, 148), (180, 156, 112))
WASHING = [((250, 250, 250), (206, 212, 226)), ((232, 110, 92), (180, 70, 70)), ((150, 206, 240), (98, 160, 206)),
           ((250, 214, 110), (208, 164, 66)), ((168, 212, 140), (112, 164, 100)), ((236, 170, 196), (190, 118, 152))]


# ---------------------------------------------------------------- the Villa


def rough(art, box, m, seed):
    """Fills `box` with field stones of uneven size set in pale mortar."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    r = random.Random(seed)
    d.rectangle(box, fill=rgba(mix(m[1], m[2], 0.35)))
    y = y0
    while y <= y1:
        high = r.randint(4, 6)
        x = x0 - r.randint(0, 6)
        while x <= x1:
            wide = r.randint(5, 11)
            a, b, c = max(x, x0), min(x + wide - 2, x1), min(y + high - 2, y1)
            if b >= a and c >= y:
                tone = r.choice((m[1], m[1], mix(m[1], m[0], 0.6), mix(m[1], m[2], 0.3), (190, 160, 136)))
                d.rectangle((a, y, b, c), fill=rgba(tone))
                d.line((a, y, b, y), fill=rgba(mix(tone, m[0], 0.7)))
                if b - a > 3:
                    d.point([(a, c), (b, c), (b, y)], fill=rgba(mix(m[1], m[2], 0.35)))
            x += wide
        y += high


def stone_ball(d, x, foot):
    """A stone ball on its little stand."""
    d.rectangle((x - 3, foot - 4, x + 3, foot), fill=INK)
    d.rectangle((x - 2, foot - 3, x + 2, foot - 1), fill=B(SANDSTONE))
    d.ellipse((x - 4, foot - 12, x + 4, foot - 4), fill=INK)
    ball(d, (x - 3, foot - 11, x + 3, foot - 5), SANDSTONE)


def villa_church():
    """San Pedro ad Víncula from its square: a tall tower on the left of rubble, then brick with its bells, then an
    eight-sided storey with the clock under a slate needle; a brick front with a gable that curves up between stone
    balls, a grey doorway and the wide flight of steps, 224 x 366. The door is on the fourth tile."""
    art, d = sheet(224, 336)
    foot = 300
    # the front: brick frame, rubble panels
    fx0, fx1 = 62, 219
    mid = 141
    top = 190
    # the curved gable, drawn as a silhouette of brick
    def crest(x):
        k = abs(x - mid)
        if k <= 15:
            return 126 - round(math.sqrt(max(0, 225 - k * k)) * 0.8)
        if k <= 26:
            return 128 + round((k - 15) * 0.9)
        if k <= 46:
            t = (k - 26) / 20
            return 138 + round(18 * (1 - math.cos(t * math.pi / 2)) * 0.7 + 12 * t)
        return 164 + round((k - 46) * 0.42)
    gable = Image.new("RGBA", art.size, CLEAR)
    bricks(gable, (fx0, 100, fx1, 200), CHURCH_BRICK, "gable", course=3, length=7)
    hold = Image.new("L", art.size, 0)
    h = ImageDraw.Draw(hold)
    for x in range(fx0, fx1 + 1):
        h.line((x, crest(x) + 4, x, 200), fill=255)
        d.line((x, crest(x) - 3, x, 200), fill=INK)
    art.paste(gable, (0, 0), hold)
    for x in range(fx0, fx1 + 1):
        y = crest(x)
        d.line((x, y - 2, x, y + 2), fill=B(SANDSTONE))
        d.point((x, y - 2), fill=L(SANDSTONE))
        d.point((x, y + 3), fill=D(CHURCH_BRICK))
    d.rectangle((fx0 - 1, top, fx1 + 1, foot), fill=INK)
    bricks(art, (fx0, top + 1, fx1, foot), CHURCH_BRICK, "front", course=3, length=7)
    for box, seed in (((70, 204, 100, 238), "a"), ((70, 248, 100, 292), "b"), ((180, 204, 211, 238), "c"), ((180, 248, 211, 292), "d")):
        d.rectangle((box[0] - 1, box[1] - 1, box[2] + 1, box[3] + 1), fill=D(CHURCH_BRICK))
        rough(art, box, RUBBLE, seed)
    for y in (top, 241):
        d.rectangle((fx0 - 2, y, fx1 + 2, y + 4), fill=INK)
        block(d, (fx0 - 1, y + 1, fx1 + 1, y + 3), SANDSTONE)
    d.line((fx1 + 1, crest(fx1) - 2, fx1 + 1, top), fill=INK)
    # a coat of plain stone and a round eye in the gable, and one over the door
    d.rectangle((mid - 7, 120, mid + 7, 137), fill=INK)
    block(d, (mid - 6, 121, mid + 6, 136), SANDSTONE)
    d.rectangle((mid - 3, 124, mid + 3, 132), fill=D(SANDSTONE))
    for y, r in ((160, 11), (214, 8)):
        d.ellipse((mid - r - 1, y - r - 1, mid + r + 1, y + r + 1), fill=INK)
        d.ellipse((mid - r, y - r, mid + r, y + r), fill=B(SANDSTONE))
        d.arc((mid - r, y - r, mid + r, y + r), 150, 300, fill=L(SANDSTONE), width=2)
        d.ellipse((mid - r + 4, y - r + 4, mid + r - 4, y + r - 4), fill=INK)
        d.ellipse((mid - r + 5, y - r + 5, mid + r - 5, y + r - 5), fill=rgba((66, 88, 122)))
        d.line((mid - r + 6, y - 2, mid - 1, y - r + 6), fill=B(GLASS))
    for x in (mid - 74, mid - 38, mid + 38, mid + 72):
        stone_ball(d, x, crest(x) - 1)
    d.line((mid, 88, mid, 108), fill=INK, width=2)
    d.line((mid - 5, 94, mid + 6, 94), fill=INK, width=2)
    # the doorway: grey stone, two columns a side, a niche over the lintel
    d.rectangle((mid - 31, 236, mid + 31, foot), fill=INK)
    block(d, (mid - 30, 237, mid + 30, 243), STONE)
    d.rectangle((mid - 29, 244, mid + 29, foot), fill=B(STONE))
    speckle(art, (mid - 29, 244, mid + 29, foot), [STONE[0], STONE[2]], 0.08, "door")
    for x in (mid - 28, mid - 19, mid + 15, mid + 24):
        d.rectangle((x - 1, 245, x + 5, foot), fill=D(STONE))
        block(d, (x, 248, x + 4, foot - 4), STONE)
        d.line((x + 1, 248, x + 1, foot - 4), fill=rgba((236, 232, 222)))
        block(d, (x - 1, 244, x + 5, 247), STONE)
        block(d, (x - 1, foot - 4, x + 5, foot), STONE)
    d.rectangle((mid - 13, 218, mid + 13, 236), fill=INK)
    block(d, (mid - 12, 219, mid + 12, 236), STONE)
    d.pieslice((mid - 6, 222, mid + 6, 234), 180, 360, fill=DEEP)
    d.rectangle((mid - 6, 228, mid + 6, 236), fill=DEEP)
    d.rectangle((mid - 2, 226, mid + 2, 235), fill=B(SANDSTONE))
    d.pieslice((mid - 12, 252, mid + 12, 276), 180, 360, fill=INK)
    d.rectangle((mid - 12, 264, mid + 12, foot), fill=INK)
    d.pieslice((mid - 10, 254, mid + 10, 274), 180, 360, fill=B(WOOD))
    d.rectangle((mid - 10, 264, mid + 10, foot), fill=B(WOOD))
    for x in range(mid - 8, mid + 10, 4):
        d.line((x, 258, x, foot), fill=D(WOOD))
    d.line((mid - 10, 264, mid - 10, foot), fill=L(WOOD))
    d.line((mid, 254, mid, foot), fill=WOOD_INK)
    for y in (270, 282, 294):
        for x in range(mid - 9, mid + 10, 4):
            d.point((x, y), fill=L(IRON))
    # the tower
    tx0, tx1 = 5, 63
    c = (tx0 + tx1) // 2
    d.rectangle((tx0 - 1, 124, tx1 + 1, foot), fill=INK)
    rough(art, (tx0, 125, tx1, foot), RUBBLE, "tower")
    for y in range(125, foot, 8):
        for x0, x1 in ((tx0, tx0 + (7 if y // 8 % 2 else 4)), (tx1 - (7 if y // 8 % 2 else 4), tx1)):
            block(d, (x0, y, x1, min(y + 6, foot)), CHURCH_BRICK)
    for y in (182, 238):
        cornice(d, tx0, tx1, y)
    arch_opening(d, c - 4, 200, c + 4, 222, DEEP)
    arch_opening(d, c - 3, 258, c + 3, 278, DEEP)
    # the brick storey of the bells
    d.rectangle((tx0 - 1, 76, tx1 + 1, 126), fill=INK)
    bricks(art, (tx0, 77, tx1, 125), ROSE, "belfry", course=3, length=7)
    cornice(d, tx0, tx1, 124)
    for x in (c - 21, c + 7):
        arch_opening(d, x, 86, x + 14, 119, DEEP, CREAM)
        d.line((x + 1, 95, x + 13, 95), fill=B(WOOD))
        d.pieslice((x + 2, 97, x + 12, 113), 180, 360, fill=B(BELL))
        d.rectangle((x + 2, 105, x + 12, 110), fill=B(BELL))
        d.line((x + 1, 111, x + 13, 111), fill=D(BELL))
        d.line((x + 4, 101, x + 4, 110), fill=L(BELL))
        d.rectangle((x + 6, 112, x + 8, 114), fill=B(IRON))
    cornice(d, tx0, tx1, 72)
    for x in (tx0 + 3, tx1 - 3):
        stone_ball(d, x, 72)
    # the eight-sided storey with the clock: three faces of it show
    for x0, x1, tone in ((c - 20, c - 11, ROSE[0]), (c - 11, c + 11, ROSE[1]), (c + 11, c + 20, ROSE[2])):
        d.rectangle((x0 - 1, 43, x1 + 1, 72), fill=INK)
        face = (tone, tone, mix(tone, ROSE[2], 0.5))
        bricks(art, (x0, 44, x1, 71), face, f"eight-{x0}", course=3, length=6)
    d.rectangle((c - 11, 44, c - 11, 71), fill=D(ROSE))
    d.rectangle((c + 11, 44, c + 11, 71), fill=D(ROSE))
    clock(d, c, 57, 8)
    d.rectangle((c - 23, 39, c + 23, 44), fill=INK)
    block(d, (c - 22, 40, c + 22, 43), SANDSTONE)
    shade = Image.new("RGBA", art.size, CLEAR)
    s = ImageDraw.Draw(shade)
    s.rectangle((tx1 - 9, 77, tx1, foot), fill=(60, 30, 50, 44))
    s.rectangle((tx1 + 2, top + 5, tx1 + 7, foot), fill=(60, 30, 50, 56))
    s.rectangle((fx0, top + 5, fx1, top + 8), fill=(60, 30, 50, 60))
    s.rectangle((fx1 - 6, top + 5, fx1, foot), fill=(60, 30, 50, 40))
    art.alpha_composite(shade)
    # the terrace wall and the wide steps down to the street
    d.rectangle((0, foot, 223, 335), fill=INK)
    rough(art, (1, foot + 5, 222, 334), RUBBLE, "terrace")
    block(d, (0, foot + 1, 223, foot + 5), SANDSTONE)
    sx0, sx1 = mid - 47, mid + 47
    d.rectangle((sx0 - 7, foot + 1, sx1 + 7, 335), fill=INK)
    for i, y in enumerate(range(foot + 1, 334, 5)):
        block(d, (sx0 + 1, y, sx1 - 1, y + 4), CONCRETE)
        d.line((sx0 + 1, y + 1, sx1 - 1, y + 1), fill=L(CONCRETE))
        d.line((sx0 + 1, y + 3, sx1 - 1, y + 3), fill=rgba(mix(CONCRETE[1], CONCRETE[2], 0.6)))
    for x in (sx0 - 6, sx1 + 1):
        block(d, (x, foot + 1, x + 5, 334), ROSE)
        block(d, (x - 1, foot - 1, x + 6, foot + 3), SANDSTONE)
    for x in (sx0 - 3, sx1 + 3):
        stone_ball(d, x, 335)
    # the needle, over it all
    whole, d = sheet(224, 366)
    whole.alpha_composite(art, (0, 30))
    spun(whole, c, [(15, 1), (34, 3), (48, 6), (58, 10), (65, 16), (69, 21)], SLATE)
    vane(d, c, 0, 16, 2)
    return whole


def twin_fountain():
    """One of the two old fountains of the promenade: a round basin, a shell of curled lips on a stout foot, a small
    bowl over it and a flame on top, water falling from both, 72 x 84."""
    art, d = sheet(72, 84)
    m = ((238, 220, 176), (210, 186, 138), (162, 134, 98))
    # the basin
    d.ellipse((2, 52, 69, 80), fill=D(m))
    d.ellipse((2, 49, 69, 75), fill=B(m))
    d.ellipse((2, 48, 69, 72), fill=L(m))
    d.ellipse((7, 51, 64, 69), fill=rgba((74, 126, 160)))
    d.ellipse((8, 53, 63, 69), fill=rgba((112, 178, 204)))
    for x, y, w in ((14, 60, 8), (44, 62, 9), (30, 66, 12), (18, 64, 5)):
        d.line((x, y, x + w, y), fill=rgba((196, 232, 240)))
    for x in range(8, 66, 9):
        d.line((x, 72 + (3 if 18 < x < 54 else 1), x, 76 + (2 if 18 < x < 54 else -1)), fill=D(m))
    # the foot and the shell
    d.polygon([(30, 62), (41, 62), (39, 50), (45, 44), (26, 44), (32, 50)], fill=B(m))
    d.line((31, 61, 33, 50), fill=L(m))
    d.line((40, 61, 38, 50), fill=D(m))
    d.pieslice((10, 18, 61, 48), 0, 180, fill=B(m))
    for x in range(14, 60, 6):
        d.line((x, 34, 35 + (x - 35) // 3, 46), fill=D(m))
        d.line((x + 1, 34, 36 + (x - 35) // 3, 45), fill=L(m))
    d.rectangle((8, 30, 63, 34), fill=L(m))
    for x in (8, 58):
        d.ellipse((x - 2, 27, x + 6, 35), fill=B(m))
        d.ellipse((x, 29, x + 4, 33), fill=D(m))
    d.line((12, 32, 58, 32), fill=rgba((150, 206, 222)))
    # the upper bowl and the flame
    d.rectangle((32, 20, 39, 30), fill=B(m))
    d.line((32, 20, 32, 30), fill=L(m))
    d.pieslice((22, 10, 49, 26), 0, 180, fill=B(m))
    d.rectangle((21, 16, 50, 18), fill=L(m))
    d.line((24, 17, 47, 17), fill=rgba((150, 206, 222)))
    d.polygon([(35, 0), (41, 9), (39, 15), (32, 15), (30, 9)], fill=B(m))
    d.line((35, 1, 32, 10), fill=L(m))
    out = outlined(art, INK)
    d = ImageDraw.Draw(out)
    water, glint = rgba((176, 220, 240)), rgba((240, 252, 255))
    for x, y0, y1 in ((20, 19, 31), (51, 19, 31), (28, 20, 31), (43, 20, 31), (9, 36, 58), (62, 36, 58), (17, 38, 62), (54, 38, 62), (26, 44, 64), (46, 44, 64)):
        d.line((x, y0, x, y1), fill=water)
        d.line((x, y0 + 2, x, y0 + 5), fill=glint)
        d.line((x - 2, y1, x + 2, y1), fill=glint)
    return grounded(out, (3, 66, 71, 83))


def air_tree():
    """The air tree of the boulevard: a drum of climbing plants four storeys high, held in the air by slanting legs
    and crowned with a ring of solar panels, 192 x 232. Whoever walks passes under it."""
    art, d = sheet(192, 232)
    cx, rx, ry = 96, 78, 15
    top, low = 58, 176
    # the legs, in V: the far ones first
    def leg(x0, y0, x1, y1, m):
        d.line((x0, y0, x1, y1), fill=INK, width=6)
        d.line((x0, y0, x1, y1), fill=B(m), width=4)
        d.line((x0 - 1, y0, x1 - 1, y1), fill=L(m), width=1)
    far = (STEEL[1], STEEL[2], (48, 58, 76))
    for x0, x1 in ((64, 47), (32, 47), (128, 145), (160, 145)):
        leg(x0, low - 10, x1, 164 + 2, far)
        leg(x0, low - 6, x1, 166 + 0, far)
    for x0, x1 in ((66, 47), (28, 47), (126, 145), (164, 145)):
        leg(x0, low + 6, x1, 226, STEEL)
    for x in (47, 145):
        d.rectangle((x - 7, 224, x + 7, 230), fill=INK)
        block(d, (x - 6, 225, x + 6, 229), CONCRETE)
    # the drum
    d.ellipse((cx - rx - 2, low - ry - 1, cx + rx + 2, low + ry + 3), fill=INK)
    d.ellipse((cx - rx, low - ry, cx + rx, low + ry + 1), fill=rgba((44, 58, 60)))
    px = art.load()
    r = random.Random("air")
    dome = lambda x: round(ry * math.sqrt(max(0, 1 - ((x - cx) / rx) ** 2)))
    leaves = [(40, 78, 62), (60, 108, 72), (88, 142, 84), (126, 178, 96)]
    for x in range(cx - rx, cx + rx + 1):
        u = (x - cx) / rx
        lit = 0.62 - 0.5 * u - 0.75 * max(0, abs(u) - 0.72)
        for y in range(top + dome(x), low + dome(x) + 1):
            v = lit + 0.16 * math.sin(x / 5.1 + y / 7.3) + 0.14 * math.sin(x / 2.3 - y / 4.1) + r.uniform(-0.12, 0.12)
            k = v * 3 + BAYER[y % 4][x % 4] / 16 - 0.4
            px[x, y] = rgba(leaves[max(0, min(3, int(k)))])
    for x in (cx - rx - 1, cx + rx + 1):
        d.line((x, top, x, low), fill=INK)
    # the steel: uprights that close in toward the edges, a hoop at each storey and its braces
    angles = [math.pi * k / 10 for k in range(1, 10)]
    posts = [cx - round(rx * math.cos(a)) for a in angles]
    floors = [top, top + 40, top + 80, low]
    for (y0, y1) in zip(floors, floors[1:]):
        for i, (a, b) in enumerate(zip(posts, posts[1:])):
            p, q = (a, b) if (i + y0 // 40) % 2 else (b, a)
            d.line((p, y0 + dome(p), q, y1 + dome(q)), fill=rgba((74, 92, 100)))
    for x in posts:
        d.line((x, top + dome(x), x, low + dome(x)), fill=B(STEEL), width=2)
        d.line((x, top + dome(x), x, low + dome(x)), fill=L(STEEL))
    for y in floors:
        for x in range(cx - rx, cx + rx + 1):
            for k, tone in ((-1, INK), (0, L(STEEL)), (1, B(STEEL)), (2, D(STEEL)), (3, INK)):
                px[x, y + dome(x) + k] = tone if tone == INK else tone
    # flowers in the green
    for _ in range(70):
        x = r.randrange(cx - rx + 8, cx + rx - 10)
        y = r.randrange(top + 22, low + 4)
        if px[x, y][:3] in leaves:
            d.rectangle((x, y, x + 1, y + 1), fill=rgba(r.choice(((250, 214, 110), (240, 150, 170), (255, 255, 250)))))
    # the open top: its far rim seen through, then the panels
    d.ellipse((cx - rx, top - ry, cx + rx, top + ry), outline=INK, width=1)
    d.ellipse((cx - rx + 1, top - ry + 1, cx + rx - 1, top + ry - 1), fill=rgba((58, 84, 72)))
    d.ellipse((cx - rx + 1, top - ry + 1, cx + rx - 1, top + ry - 1), outline=L(STEEL), width=2)
    d.ellipse((cx - rx + 5, top - ry + 4, cx + rx - 5, top + ry - 3), outline=D(STEEL), width=1)

    def panel(x, y, wide=31, lean=8, high=13, post=17):
        d.line((x + wide // 2, y + high, x + wide // 2, y + high + post), fill=INK, width=3)
        d.line((x + wide // 2, y + high, x + wide // 2, y + high + post), fill=L(STEEL), width=1)
        shape = [(x + lean, y), (x + wide + lean, y), (x + wide, y + high), (x, y + high)]
        d.polygon([(a, b + 2) for a, b in shape], fill=INK)
        d.polygon(shape, fill=B(PANEL), outline=INK)
        for k in range(1, 4):
            xx = x + wide * k // 4
            d.line((xx + lean, y + 1, xx, y + high - 1), fill=D(PANEL))
        d.line((x + lean // 2 + 1, y + high // 2, x + wide + lean // 2 - 1, y + high // 2), fill=D(PANEL))
        d.line((x + lean + 1, y + 1, x + wide + lean - 2, y + 1), fill=L(PANEL))
        d.line((x + lean, y + 3, x + lean + 9, y + 3), fill=L(PANEL))
        d.line((x + lean - 1, y + 5, x + lean + 3, y + 5), fill=L(PANEL))
    for x, y in ((44, 12), (82, 7), (120, 12)):
        panel(x, y, 27, 7, 10, 26)
    for x, y in ((6, 24), (146, 24)):
        panel(x, y, 30, 8, 12)
    for x, y in ((30, 36), (76, 42), (122, 36)):
        panel(x, y, 32, 8, 13)
    return art


def ochre_house():
    """A town house by the church: ochre plaster on a dark plinth, three arched balcony doors with green blinds, a low
    attic under the tiles and a lookout box on the roof, 160 x 176. The door is on the third tile."""
    art, d = sheet(160, 176)
    # the lookout
    d.rectangle((62, 8, 98, 34), fill=INK)
    block(d, (63, 14, 97, 33), OCHRE)
    pane(d, (69, 18, 77, 29), GLASS, WHITE)
    pane(d, (83, 18, 91, 29), GLASS, WHITE)
    d.polygon([(58, 14), (66, 3), (94, 3), (102, 14)], fill=INK)
    d.polygon([(61, 13), (67, 5), (93, 5), (99, 13)], fill=B(CLAY))
    for x in range(64, 98, 4):
        d.line((x, 6, x, 12), fill=L(CLAY))
        d.line((x + 1, 6, x + 1, 12), fill=D(CLAY))
    # the roof
    d.polygon([(0, 47), (10, 26), (149, 26), (159, 47)], fill=INK)
    for y in range(28, 46):
        a = 10 - (y - 28) * 9 // 18
        for x in range(a + 1, 159 - a):
            u = (x + (y // 6 % 2) * 3) % 6
            art.putpixel((x, y), L(CLAY) if u == 1 else D(CLAY) if u == 4 or y % 6 == 5 else B(CLAY))
    d.rectangle((62, 26, 98, 33), fill=INK)
    block(d, (63, 26, 97, 32), OCHRE)
    d.rectangle((1, 46, 158, 51), fill=INK)
    block(d, (2, 47, 157, 50), CREAM)
    d.rectangle((3, 51, 156, 175), fill=INK)
    d.rectangle((4, 52, 155, 174), fill=B(OCHRE))
    speckle(art, (4, 52, 155, 174), [mix(OCHRE[1], OCHRE[0], 0.6), mix(OCHRE[1], OCHRE[2], 0.4)], 0.06, "ochre")
    # the attic row
    for x in (16, 48, 74, 100, 132):
        d.rectangle((x - 2, 55, x + 13, 66), fill=B(CREAM))
        pane(d, (x, 57, x + 11, 64), DARK_GLASS, None, (x + 6,))
    d.line((4, 70, 155, 70), fill=L(CREAM))
    d.line((4, 71, 155, 71), fill=D(OCHRE))
    # the balcony doors
    blind = ((160, 206, 140), (112, 164, 104), (74, 120, 78))
    for i, x in enumerate((14, 66, 118)):
        d.rectangle((x - 3, 84, x + 30, 119), fill=B(CREAM))
        d.pieslice((x - 3, 72, x + 30, 100), 180, 360, fill=B(CREAM))
        d.arc((x - 3, 72, x + 30, 100), 180, 300, fill=L(CREAM))
        d.pieslice((x + 1, 76, x + 26, 100), 180, 360, fill=INK)
        d.rectangle((x + 1, 88, x + 26, 119), fill=INK)
        d.pieslice((x + 2, 77, x + 25, 99), 180, 360, fill=B(DARK_GLASS))
        d.rectangle((x + 2, 88, x + 25, 119), fill=B(DARK_GLASS))
        d.line((x + 13, 77, x + 13, 119), fill=L(CREAM))
        down = (108, 96, 113)[i]
        for y in range(80, down):
            half = 11 if y >= 88 else round(math.sqrt(max(0, 121 - (88 - y) ** 2)))
            d.line((x + 13 - half, y, x + 14 + half, y), fill=(L, B, D)[y % 3](blind))
        balcony(d, x - 3, x + 30, 122, IRON, 9)
        if i != 1:
            pot(d, x + 2, 113, rgba((240, 110, 120)))
    # the ground floor and its plinth
    d.line((4, 130, 155, 130), fill=L(CREAM))
    d.line((4, 131, 155, 131), fill=D(OCHRE))
    for x in (12, 116):
        d.rectangle((x - 3, 137, x + 31, 163), fill=B(CREAM))
        pane(d, (x, 140, x + 28, 160), GLASS, WHITE, (x + 9, x + 19))
        for k in range(x + 2, x + 28, 5):
            d.line((k, 141, k, 160), fill=B(IRON))
    d.rectangle((4, 165, 155, 174), fill=B(IRON))
    d.line((4, 165, 155, 165), fill=L(IRON))
    d.rectangle((62, 135, 98, 174), fill=B(CREAM))
    d.pieslice((66, 137, 94, 160), 180, 360, fill=INK)
    d.rectangle((66, 148, 94, 174), fill=INK)
    d.pieslice((68, 139, 92, 159), 180, 360, fill=B(WOOD))
    d.rectangle((68, 149, 92, 174), fill=B(WOOD))
    for x in (72, 83):
        for y0, y1 in ((150, 159), (162, 172)):
            d.rectangle((x - 1, y0, x + 6, y1), fill=D(WOOD))
            d.rectangle((x, y0 + 1, x + 6, y1), fill=L(WOOD))
            d.rectangle((x + 1, y0 + 2, x + 5, y1 - 1), fill=B(WOOD))
    d.line((80, 139, 80, 174), fill=WOOD_INK)
    under_eave(art, (4, 52, 155, 55))
    shade_right(art, (100, 52, 155, 174), 0.86)
    return art


def mural_wall():
    """The windowless side of a house with our own picture painted on it whole: a big bird of flat colours carrying a
    town on its back over the hills, 96 x 160."""
    art, d = sheet(96, 176)
    d.rectangle((1, 12, 94, 175), fill=INK)
    pink, plum, sun, teal, sea = (240, 172, 182), (112, 66, 116), (250, 202, 92), (70, 164, 158), (46, 96, 128)
    d.rectangle((2, 13, 93, 174), fill=rgba(pink))
    wall, d = sheet(110, 176)
    # the sun, its rings, and the hills
    for rad, tone in ((34, (246, 188, 170)), (27, (250, 196, 130)), (20, sun)):
        d.ellipse((62 - rad, 48 - rad, 62 + rad, 48 + rad), fill=rgba(tone))
    for x in range(0, 110):
        a = 124 - round(14 * math.sin((x - 4) / 15.0) ** 2)
        b = 142 - round(12 * math.sin((x + 12) / 17.0) ** 2)
        d.line((x, a, x, 174), fill=rgba(teal))
        d.line((x, b, x, 174), fill=rgba(sea))
        d.line((x, a, x, a + 2), fill=rgba((126, 206, 186)))
    # the bird
    d.polygon([(8, 108), (24, 92), (34, 98), (26, 112)], fill=rgba(plum))
    d.ellipse((18, 72, 78, 116), fill=rgba((224, 88, 78)))
    d.pieslice((18, 72, 78, 116), 0, 180, fill=rgba((196, 64, 72)))
    d.ellipse((60, 58, 88, 86), fill=rgba((224, 88, 78)))
    d.polygon([(86, 68), (94, 73), (85, 78)], fill=rgba(sun))
    d.ellipse((72, 66, 79, 73), fill=rgba((255, 250, 236)))
    d.ellipse((75, 68, 78, 71), fill=INK)
    d.pieslice((26, 78, 66, 118), 10, 170, fill=rgba(plum))
    for k in range(5):
        d.arc((28 + k * 4, 80 + k * 2, 64 - k * 2, 114 - k * 3), 20, 160, fill=rgba(sun))
    for x in (42, 54):
        d.line((x, 114, x, 126), fill=rgba(sun), width=3)
        d.line((x - 3, 126, x + 4, 126), fill=rgba(sun), width=2)
    # the town on its back
    for x, w, h, tone in ((26, 9, 14, sun), (36, 8, 22, (255, 244, 222)), (45, 10, 17, teal), (56, 8, 12, (250, 150, 110))):
        d.rectangle((x, 80 - h, x + w - 1, 80), fill=rgba(tone))
        d.polygon([(x - 1, 80 - h), (x + w // 2, 74 - h), (x + w, 80 - h)], fill=rgba(plum))
        for y in range(84 - h, 77, 6):
            d.rectangle((x + 2, y, x + 3, y + 2), fill=rgba(plum))
            d.rectangle((x + w - 4, y, x + w - 3, y + 2), fill=rgba(plum))
    for x, y in ((18, 28), (30, 40), (18, 58), (90, 96), (84, 114)):
        d.ellipse((x - 3, y - 3, x + 3, y + 3), fill=rgba((255, 250, 236)))
        d.ellipse((x - 1, y - 1, x + 1, y + 1), fill=rgba(sun))
    art.alpha_composite(wall.crop((10, 13, 95, 175)), (2, 13))
    d = ImageDraw.Draw(art)
    speckle(art, (2, 13, 93, 174), [(226, 160, 160), (90, 150, 150)], 0.012, "mural")
    # the street has worn its foot; a cornice, a chimney and a drainpipe say it is a house
    d.rectangle((0, 8, 95, 15), fill=INK)
    block(d, (1, 9, 94, 13), CREAM)
    d.rectangle((14, 0, 30, 9), fill=INK)
    bricks(art, (15, 1, 29, 8), RED_BRICK, "stack")
    d.rectangle((2, 164, 93, 174), fill=B(CONCRETE))
    d.line((2, 164, 93, 164), fill=L(CONCRETE))
    speckle(art, (2, 165, 93, 174), [CONCRETE[2]], 0.1, "foot")
    d.rectangle((88, 14, 91, 172), fill=B(GALVANISED))
    d.line((88, 14, 88, 172), fill=L(GALVANISED))
    for y in (50, 100, 150):
        d.rectangle((87, y, 92, y + 2), fill=D(GALVANISED))
    under_eave(art, (2, 16, 86, 19))
    # a strip of the plain sea is left out, for the wall to stand on four tiles
    cut, _ = sheet(96, 160)
    cut.paste(art.crop((0, 0, 96, 146)), (0, 0))
    cut.paste(art.crop((0, 162, 96, 176)), (0, 146))
    return cut


# ---------------------------------------------------------------- blocks of flats


def washing(d, x0, x1, y, r):
    """A line of clothes hung out from x0 to x1."""
    d.line((x0, y, x1, y), fill=rgba((240, 240, 236)))
    x = x0 + r.randrange(1, 3)
    while x < x1 - 4:
        a, b = r.choice(WASHING)
        wide, high = r.choice(((5, 7), (4, 8), (7, 6), (3, 5)))
        wide = min(wide, x1 - x)
        d.rectangle((x, y + 1, x + wide - 1, y + high), fill=rgba(a))
        d.line((x + wide - 1, y + 1, x + wide - 1, y + high), fill=rgba(b))
        d.line((x, y + high, x + wide - 1, y + high), fill=rgba(b))
        if wide == 5:
            d.rectangle((x + 2, y + 4, x + 2, y + high), fill=INK)
        d.point((x, y), fill=INK)
        x += wide + r.randrange(1, 4)


def dish(d, x, y):
    d.ellipse((x, y, x + 8, y + 8), fill=INK)
    d.ellipse((x + 1, y + 1, x + 7, y + 7), fill=B(WHITE))
    d.arc((x + 1, y + 1, x + 7, y + 7), 150, 300, fill=L(WHITE))
    d.point((x + 5, y + 4), fill=INK)


def aerial(d, x, foot):
    d.line((x, foot - 13, x, foot), fill=INK)
    for k, w in ((0, 5), (3, 4), (6, 3)):
        d.line((x - w, foot - 12 + k, x + w, foot - 12 + k), fill=INK)


def flats(wide, floors, m, seed, accent, shop=None, door=None):
    """A neighbourhood block `wide` tiles across: a bay a tile, balconies with awnings, washing and pots between plain
    windows; `shop` colours the shopfronts of its ground floor, `door` is the tile of its doorway."""
    r = random.Random(seed)
    w = wide * 32
    high = 24 + floors * 26 + 36
    art, d = sheet(w, high)
    y0 = 14
    along = lambda bay: 2 + round(bay * (w - 36) / (wide - 1))
    # the roof: parapet, stair box, aerials
    d.rectangle((w // 2 - 14, 0, w // 2 + 14, y0), fill=INK)
    bricks(art, (w // 2 - 13, 1, w // 2 + 13, y0), m, seed + "box")
    d.line((w // 2 - 13, 1, w // 2 + 13, 1), fill=L(CREAM))
    for x in (r.randrange(12, w // 2 - 24), r.randrange(w // 2 + 24, w - 12)):
        aerial(d, x, y0)
    d.rectangle((2, y0, w - 3, high - 1), fill=INK)
    bricks(art, (3, y0 + 1, w - 4, high - 2), m, seed)
    d.rectangle((0, y0 - 3, w - 1, y0 + 6), fill=INK)
    d.rectangle((1, y0 - 2, w - 2, y0), fill=rgba((176, 166, 158)))
    block(d, (1, y0 + 1, w - 2, y0 + 5), CREAM)
    door = wide // 2 if door is None else door
    out = [i for i in range(wide) if i % 3 != 1] if wide > 4 else [0, wide - 1]
    for floor in range(floors):
        y = y0 + 10 + floor * 26
        d.line((3, y + 23, w - 4, y + 23), fill=D(m))
        d.line((3, y + 24, w - 4, y + 24), fill=L(m))
        for bay in range(wide):
            x = along(bay)
            if bay in out:
                d.rectangle((x + 4, y - 1, x + 28, y + 20), fill=INK)
                d.rectangle((x + 5, y, x + 27, y + 20), fill=rgba(mix(m[2], INK, 0.35)))
                pane(d, (x + 8, y + 3, x + 24, y + 19), DARK_GLASS, WHITE, (x + 16,))
                has = r.random()
                if has < 0.55:
                    awning(d, x + 3, x + 29, y - 1, y + r.choice((7, 10)), accent, CREAM[0])
                balcony(d, x + 3, x + 29, y + 20, STEEL if accent[0] < 150 else IRON, 8)
                if has > 0.4:
                    washing(d, x + 4, x + 28, y + 14, r)
                elif r.random() < 0.6:
                    pot(d, x + r.choice((6, 20)), y + 12, rgba(r.choice(((240, 110, 120), (250, 214, 110)))))
            else:
                for k in ((x + 3, x + 18) if r.random() < 0.7 else (x + 10,)):
                    pane(d, (k + 1, y + 3, k + 11, y + 16), GLASS, WHITE)
                    if r.random() < 0.55:
                        d.rectangle((k + 2, y + 4, k + 10, y + 3 + r.choice((3, 6, 10))), fill=B(CREAM))
                    d.line((k, y + 18, k + 12, y + 18), fill=INK)
                    d.line((k, y + 17, k + 12, y + 17), fill=L(CREAM))
                if r.random() < 0.4:
                    d.rectangle((x + 11, y + 18, x + 20, y + 24), fill=INK)
                    block(d, (x + 12, y + 19, x + 19, y + 23), WHITE)
                    d.ellipse((x + 14, y + 20, x + 17, y + 23), fill=D(WHITE))
                elif r.random() < 0.3:
                    dish(d, x + 12, y + 14)
    # the ground floor
    g = high - 36
    d.rectangle((2, g, w - 3, high - 1), fill=INK)
    block(d, (3, g + 1, w - 4, high - 2), CREAM if shop is None else CONCRETE)
    speckle(art, (4, g + 2, w - 5, high - 3), [CREAM[2]], 0.05, seed + "ground")
    for bay in range(wide):
        x = along(bay)
        if bay == door:
            d.rectangle((x + 2, g - 2, x + 30, g + 4), fill=INK)
            block(d, (x + 3, g - 1, x + 29, g + 3), STONE)
            pane(d, (x + 6, g + 9, x + 26, high - 3), GLASS, STEEL, (x + 16,))
            d.rectangle((x + 17, g + 21, x + 18, g + 25), fill=B(YELLOW))
        elif shop is not None:
            a = shop[bay % len(shop)]
            if r.random() < 0.3:
                d.rectangle((x + 4, g + 9, x + 28, high - 3), fill=INK)
                for k in range(g + 10, high - 3, 3):
                    d.line((x + 5, k, x + 27, k), fill=L(GALVANISED))
                    d.line((x + 5, k + 1, x + 27, k + 1), fill=B(GALVANISED))
            else:
                pane(d, (x + 4, g + 11, x + 28, high - 7), GLASS, STEEL, (x + 16,))
                for k in range(3):
                    ball(d, (x + 6 + k * 7, high - 14, x + 11 + k * 7, high - 9), r.choice((ORANGE, LEAF, BRICK, YELLOW)))
            awning(d, x + 2, x + 30, g + 2, g + 13, a, CREAM[0])
        else:
            pane(d, (x + 6, g + 10, x + 25, g + 23), DARK_GLASS, STEEL, (x + 16,))
            for k in range(x + 8, x + 25, 4):
                d.line((k, g + 11, k, g + 23), fill=B(IRON))
    under_eave(art, (3, y0 + 7, w - 4, y0 + 10))
    shade_right(art, (w // 2, y0 + 7, w - 4, g - 1), 0.86)
    return art


def arched_estate():
    """The brick estate the neighbours got for their shanties: stepped blocks of one brick with a pointed gable on each,
    a tall round arch cut in it, green awnings and square windows, 192 x 224. The door is on the third tile."""
    art, d = sheet(192, 224)
    m = RED_BRICK
    r = random.Random("estate")
    green = (92, 154, 106)

    def body(x0, x1, eave, peak, seed):
        mid = (x0 + x1) // 2
        wall = Image.new("RGBA", art.size, CLEAR)
        bricks(wall, (x0, peak, x1, 222), m, seed)
        hold = Image.new("L", art.size, 0)
        shape = [(x0, 222), (x0, eave), (mid, peak), (x1, eave), (x1, 222)]
        ImageDraw.Draw(hold).polygon(shape, fill=255)
        d.polygon([(x0 - 1, 223), (x0 - 1, eave - 1), (mid, peak - 2), (x1 + 1, eave - 1), (x1 + 1, 223)], fill=INK)
        art.paste(wall, (0, 0), hold)
        d.line([(x0 - 2, eave), (mid, peak - 1), (x1 + 2, eave)], fill=INK, width=5)
        d.line([(x0 - 1, eave - 1), (mid, peak - 2)], fill=L(CREAM), width=2)
        d.line([(mid, peak - 2), (x1 + 1, eave - 1)], fill=B(CREAM), width=2)
        # the arch, tall and dark, with a landing's rail in it at every floor
        half = 11
        d.rectangle((mid - half - 2, peak + 30, mid + half + 2, 176), fill=INK)
        d.pieslice((mid - half - 2, peak + 17, mid + half + 2, peak + 17 + 2 * half + 4), 180, 360, fill=INK)
        d.arc((mid - half - 4, peak + 15, mid + half + 4, peak + 17 + 2 * half + 6), 180, 360, fill=L(m), width=2)
        d.rectangle((mid - half, peak + 30, mid + half, 175), fill=rgba((92, 48, 48)))
        d.pieslice((mid - half, peak + 19, mid + half, peak + 19 + 2 * half), 180, 360, fill=rgba((66, 36, 44)))
        d.rectangle((mid - half, peak + 30, mid - half + 4, 175), fill=rgba((66, 36, 44)))
        for y in range(174, peak + 40, -26):
            d.rectangle((mid - half, y - 1, mid + half, y + 1), fill=B(CREAM))
            d.line((mid - half, y + 1, mid + half, y + 1), fill=D(CREAM))
            for x in range(mid - half + 1, mid + half, 3):
                d.line((x, y - 9, x, y - 2), fill=B(IRON))
            d.line((mid - half, y - 10, mid + half, y - 10), fill=L(IRON))
        return mid

    for x0, x1, eave, peak, seed in ((2, 62, 66, 34, "left"), (128, 189, 66, 34, "right"), (60, 131, 48, 8, "middle")):
        mid = body(x0, x1, eave, peak, seed)
        for y in range(eave + 8, 164, 26):
            for x in (x0 + 5, x1 - 16):
                if abs(x + 5 - mid) < 18:
                    continue
                pane(d, (x, y, x + 11, y + 12), GLASS, WHITE, (x + 6,))
                k = r.random()
                if k < 0.45:
                    awning(d, x - 2, x + 13, y - 2, y + 7, green, CREAM[0])
                elif k < 0.65:
                    d.rectangle((x + 1, y + 1, x + 10, y + 6), fill=B(CREAM))
                if k > 0.6:
                    washing(d, x - 1, x + 12, y + 14, r)
                else:
                    d.line((x - 1, y + 14, x + 12, y + 14), fill=INK)
    d.rectangle((1, 178, 190, 223), fill=INK)
    bricks(art, (2, 184, 189, 222), DARK_BRICK, "ground")
    block(d, (2, 179, 189, 182), CREAM)
    for x in (10, 38, 104, 136, 164):
        pane(d, (x, 193, x + 17, 208), DARK_GLASS, STEEL, (x + 9,))
        for k in range(x + 2, x + 17, 4):
            d.line((k, 194, k, 208), fill=B(IRON))
    x = 64
    d.pieslice((x, 184, x + 32, 214), 180, 360, fill=INK)
    d.rectangle((x, 199, x + 32, 223), fill=INK)
    d.pieslice((x + 2, 186, x + 30, 212), 180, 360, fill=B(CREAM))
    d.rectangle((x + 2, 199, x + 30, 222), fill=B(CREAM))
    pane(d, (x + 6, 196, x + 26, 221), GLASS, STEEL, (x + 16,))
    d.rectangle((2, 218, x - 2, 222), fill=B(CONCRETE))
    d.rectangle((x + 34, 218, 189, 222), fill=B(CONCRETE))
    shade_right(art, (132, 70, 189, 177), 0.86)
    shade_right(art, (96, 52, 130, 177), 0.92, 2)
    return art


# ---------------------------------------------------------------- the Tío Pío


def far_house(d, x, foot, w, h, tone, haze, r):
    """A block of the city at a distance: a lit face, a shaded side, its roof and a few windows."""
    air = (224, 206, 200)
    face, side = mix(tone, air, haze), mix(mix(tone, (70, 54, 80), 0.32), air, haze)
    d.rectangle((x, foot - h, x + w, foot), fill=rgba(face))
    d.rectangle((x + w - max(1, w // 4), foot - h, x + w, foot), fill=rgba(side))
    d.line((x, foot - h, x + w, foot - h), fill=rgba(mix(mix(tone, (255, 250, 236), 0.6), air, haze)))
    if w > 8:
        for yy in range(foot - h + 4, foot - 2, 5):
            for xx in range(x + 2, x + w - w // 4 - 1, 4):
                if r.random() < 0.8:
                    d.rectangle((xx, yy, xx + 1, yy + 1), fill=rgba(mix(side, (74, 84, 116), 0.5)))


def needle(d, x, foot):
    """The communications tower: a white needle with two round decks and a striped mast."""
    white = ((250, 246, 240), (216, 210, 212), (166, 160, 176))
    d.polygon([(x - 5, foot), (x - 2, foot - 74), (x + 2, foot - 74), (x + 5, foot)], fill=INK)
    d.polygon([(x - 4, foot), (x - 1, foot - 73), (x + 1, foot - 73), (x + 4, foot)], fill=B(white))
    d.line((x - 3, foot, x - 1, foot - 70), fill=L(white))
    d.line((x + 3, foot, x + 1, foot - 70), fill=D(white))
    for y, half in ((foot - 78, 10), (foot - 71, 13), (foot - 64, 11), (foot - 54, 7)):
        d.rounded_rectangle((x - half - 1, y - 1, x + half + 1, y + 5), 2, fill=INK)
        d.rectangle((x - half, y, x + half, y + 1), fill=L(white))
        d.rectangle((x - half, y + 2, x + half, y + 3), fill=rgba((108, 132, 166)))
        d.line((x - half, y + 4, x + half, y + 4), fill=D(white))
    d.rectangle((x - 3, foot - 89, x + 3, foot - 79), fill=INK)
    d.rectangle((x - 2, foot - 88, x + 2, foot - 79), fill=B(white))
    for i, y in enumerate(range(foot - 125, foot - 89, 6)):
        d.rectangle((x - 1, y, x + 1, y + 5), fill=rgba((214, 84, 76) if i % 2 else (250, 246, 240)))
    d.line((x, foot - 133, x, foot - 125), fill=INK)


def four_towers(d, x, foot):
    """Four slim glass skyscrapers side by side, each with a head of its own."""
    glass = ((206, 226, 240), (140, 172, 204), (92, 118, 158))
    for i, (dx, w, h) in enumerate(((0, 13, 72), (19, 12, 80), (37, 13, 76), (56, 13, 68))):
        a, b, top = x + dx, x + dx + w, foot - h
        d.rectangle((a - 1, top - 1, b + 1, foot), fill=INK)
        d.rectangle((a, top, b, foot), fill=B(glass))
        d.rectangle((a, top, a + 3, foot), fill=L(glass))
        d.rectangle((b - 3, top, b, foot), fill=D(glass))
        for y in range(top + 5, foot, 5):
            d.line((a, y, b, y), fill=rgba(mix(glass[1], glass[2], 0.6)))
        if i == 0:
            d.rectangle((a + 3, top + 4, b - 3, top + 12), fill=rgba((236, 196, 176)))
        elif i == 1:
            d.polygon([(a - 1, top), (a + w // 2, top - 8), (b + 1, top)], fill=INK)
            d.polygon([(a + 1, top), (a + w // 2, top - 6), (b - 1, top)], fill=L(glass))
        elif i == 2:
            d.polygon([(a - 1, top), (b + 1, top - 9), (b + 1, top)], fill=INK)
            d.polygon([(a + 2, top), (b, top - 7), (b, top)], fill=B(glass))
        else:
            d.pieslice((a - 1, top - 6, b + 1, top + 8), 180, 360, fill=INK)
            d.pieslice((a, top - 5, b, top + 7), 180, 360, fill=L(glass))


def dome_church(d, x, foot, size=1.0):
    """A church of the old city: a grey dome on its drum between two spired towers."""
    s = lambda v: round(v * size)
    stone, slate = ((238, 220, 200), (212, 188, 170), (168, 142, 138)), ((150, 164, 190), (110, 124, 156), (78, 90, 122))
    d.rectangle((x - s(24), foot - s(16), x + s(24), foot), fill=INK)
    d.rectangle((x - s(24) + 1, foot - s(16) + 1, x + s(24) - 1, foot), fill=B(stone))
    for tx in (x - s(22), x + s(22)):
        d.rectangle((tx - s(5), foot - s(34), tx + s(5), foot), fill=INK)
        d.rectangle((tx - s(5) + 1, foot - s(34) + 1, tx + s(5) - 1, foot), fill=B(stone))
        d.line((tx - s(5) + 1, foot - s(34) + 1, tx - s(5) + 1, foot), fill=L(stone))
        d.rectangle((tx - 1, foot - s(29), tx + 1, foot - s(24)), fill=D(slate))
        d.polygon([(tx - s(6), foot - s(34)), (tx, foot - s(52)), (tx + s(6), foot - s(34))], fill=INK)
        d.polygon([(tx - s(4), foot - s(35)), (tx, foot - s(48)), (tx + s(4), foot - s(35))], fill=B(slate))
    d.rectangle((x - s(12), foot - s(30), x + s(12), foot - s(14)), fill=INK)
    d.rectangle((x - s(12) + 1, foot - s(30) + 1, x + s(12) - 1, foot - s(14)), fill=B(stone))
    for k in range(x - s(9), x + s(10), s(6)):
        d.rectangle((k, foot - s(27), k + 1, foot - s(18)), fill=D(slate))
    d.pieslice((x - s(14), foot - s(52), x + s(14), foot - s(10)), 180, 360, fill=INK)
    d.pieslice((x - s(14) + 1, foot - s(52) + 1, x + s(14) - 1, foot - s(10)), 180, 360, fill=B(slate))
    d.pieslice((x - s(14) + 1, foot - s(52) + 1, x - s(2), foot - s(10)), 180, 360, fill=L(slate))
    d.rectangle((x - s(3), foot - s(59), x + s(3), foot - s(51)), fill=INK)
    d.rectangle((x - s(3) + 1, foot - s(58), x + s(3) - 1, foot - s(51)), fill=B(stone))
    d.line((x, foot - s(68), x, foot - s(58)), fill=INK)
    d.line((x - 2, foot - s(65), x + 2, foot - s(65)), fill=INK)


def leaning_pair(d, x, foot):
    """Two dark towers that lean towards each other over an avenue."""
    glass = ((150, 160, 190), (92, 102, 138), (62, 70, 104))
    for side in (-1, 1):
        a = x + side * 26
        shape = [(a - 8, foot), (a + 8, foot), (a + 8 - side * 13, foot - 48), (a - 8 - side * 13, foot - 48)]
        d.polygon(shape, fill=B(glass), outline=INK)
        for k in range(1, 9):
            y, slip = foot - k * 5, round(side * 13 * k * 5 / 48)
            d.line((a - 7 - slip, y, a + 7 - slip, y), fill=L(glass) if side < 0 else D(glass))
        d.line((a - 7, foot, a - 7 - side * 13, foot - 47), fill=rgba((206, 84, 76)))


def stepped_tower(d, x, foot):
    """A tower of pale stone and brick that narrows in steps, of the old city's first tall ones."""
    stone = ((248, 232, 208), (222, 196, 168), (174, 140, 126))
    for half, y0, y1 in ((20, 0, 26), (13, 26, 44), (7, 44, 58)):
        d.rectangle((x - half - 1, foot - y1 - 1, x + half + 1, foot - y0), fill=INK)
        d.rectangle((x - half, foot - y1, x + half, foot - y0), fill=B(stone))
        d.line((x - half, foot - y1, x + half, foot - y1), fill=L(stone))
        d.rectangle((x + half - half // 3, foot - y1, x + half, foot - y0), fill=D(stone))
        for yy in range(foot - y1 + 4, foot - y0 - 2, 5):
            for xx in range(x - half + 3, x + half - half // 3 - 1, 4):
                d.rectangle((xx, yy, xx + 1, yy + 1), fill=rgba((112, 106, 138)))
    d.polygon([(x - 6, foot - 59), (x, foot - 70), (x + 6, foot - 59)], fill=B(CLAY), outline=INK)
    d.line((x, foot - 76, x, foot - 70), fill=INK)


def slab_tower(d, x, foot):
    """A wide old block of pale stone and brick: a broad front with rows of windows, stepping up to its middle."""
    stone = ((246, 226, 200), (208, 164, 140), (158, 112, 104))
    for half, y0, y1 in ((38, 0, 30), (25, 30, 43), (12, 43, 54)):
        d.rectangle((x - half - 1, foot - y1 - 1, x + half + 1, foot - y0), fill=INK)
        d.rectangle((x - half, foot - y1, x + half, foot - y0), fill=B(stone))
        d.rectangle((x - half, foot - y1, x + half, foot - y1 + 1), fill=L(stone))
        d.rectangle((x + half - 5, foot - y1, x + half, foot - y0), fill=D(stone))
        for yy in range(foot - y1 + 5, foot - y0 - 2, 5):
            for xx in range(x - half + 3, x + half - 7, 5):
                d.rectangle((xx, yy, xx + 1, yy + 2), fill=rgba((104, 92, 124)))
    d.rectangle((x - 5, foot - 58, x + 5, foot - 55), fill=INK)
    d.rectangle((x - 4, foot - 57, x + 4, foot - 55), fill=B(stone))


def plain_roofs(d, wide, foot, taken, r):
    """The nameless outlines between the landmarks: blocks of any height with a flat, hipped or stepped-back roof.
    `taken` holds the stretches [from, to] that belong to a landmark."""
    tones = [(216, 180, 162), (204, 164, 150), (226, 200, 184), (192, 152, 146), (212, 186, 180)]
    x = 0
    while x < wide:
        w, h = r.randrange(13, 34), r.choice((10, 12, 14, 16, 18, 21, 24, 28))
        clash = [b for a, b in taken if x < b and x + w > a]
        if clash:
            x = max(clash) + 1
            continue
        tone, top = r.choice(tones), foot - h
        dark, edge = mix(tone, (112, 92, 124), 0.32), rgba(mix(tone, (80, 64, 98), 0.62))
        kind = r.randrange(4)
        if kind == 1:
            d.polygon([(x - 1, top), (x + 5, top - 6), (x + w - 5, top - 6), (x + w + 1, top)], fill=rgba((186, 116, 98)), outline=edge)
        elif kind == 2:
            d.rectangle((x + 4, top - 6, x + w - 5, top), fill=rgba(tone), outline=edge)
        elif kind == 3:
            d.rectangle((x + w // 2, top - 4, x + w // 2 + 4, top), fill=rgba(dark), outline=edge)
        d.rectangle((x, top, x + w, foot), fill=rgba(tone), outline=edge)
        d.rectangle((x + w - 4, top + 1, x + w - 1, foot), fill=rgba(dark))
        for yy in range(top + 4, foot - 3, 5):
            for xx in range(x + 3, x + w - 6, 4):
                d.rectangle((xx, yy, xx + 1, yy + 1), fill=rgba(mix(dark, (92, 84, 124), 0.4)))
        x += w + r.choice((1, 1, 2, 5, 11))


def madrid():
    """Madrid from the top of the hill at the end of the afternoon: sky, sierra, each landmark once, all of them
    over the width of the map, with plain roofs between them, and a sea of brick and roofs down to the first blocks and the park's trees,
    1856 x 480. Its last 24 rows are clear, for the railing's own ground."""
    wide, high = 1856, 480
    art, d = sheet(wide, high)
    r = random.Random("madrid")
    skyline = 346
    stops = [(0, (92, 146, 212)), (0.42, (150, 190, 226)), (0.72, (246, 214, 176)), (1, (252, 186, 142))]
    px = art.load()
    for y in range(skyline):
        for x in range(wide):
            t = y / skyline + (BAYER[y % 4][x % 4] - 8) / 320
            for (a, ca), (b, cb) in zip(stops, stops[1:]):
                if t <= b or b == 1:
                    k = round(max(0, min(1, (t - a) / (b - a))) * 9) / 9
                    px[x, y] = rgba(mix(ca, cb, k))
                    break
    for _ in range(30):
        x, y, long = r.randrange(wide), r.randrange(16, 212), r.randrange(50, 130)
        low = y / 212
        shadow, light = mix((206, 220, 236), (232, 160, 142), low), mix((252, 252, 250), (255, 226, 190), low)
        puffs = [(x + r.randrange(long), r.randrange(8, 20)) for _ in range(r.randrange(5, 10))]
        for a, half in puffs:
            d.ellipse((a - half, y - half // 3, a + half, y + half // 3 + 1), fill=rgba(shadow))
        for a, half in puffs:
            d.ellipse((a - half, y - half // 3 - 3, a + half - 3, y + half // 3 - 3), fill=rgba(light))
    # the sierra, in two ranges, with old snow
    for base, tall, tone, seed in ((skyline - 6, 44, (164, 176, 208), 1.7), (skyline, 24, (140, 150, 188), 4.1)):
        for x in range(wide):
            top = base - tall * (0.55 + 0.28 * math.sin(x / 163 + seed) + 0.13 * math.sin(x / 57 + 2 * seed) + 0.05 * math.sin(x / 19))
            top = round(top)
            d.line((x, top, x, skyline + 4), fill=rgba(tone))
            d.point((x, top), fill=rgba(mix(tone, (255, 236, 214), 0.45)))
            if tall > 30 and top < base - 31:
                d.line((x, top, x, top + 3 + (x * 7 // 3) % 4), fill=rgba((236, 236, 244)))
    # the city, row behind row, warmer and larger as it comes near
    tones = [(228, 184, 150), (206, 140, 108), (240, 220, 190), (196, 118, 90), (222, 200, 178), (184, 104, 82)]
    # each picture, where it stands and how far it reaches to the left and to the right
    marks = [(leaning_pair, 545, 36, 36), (dome_church, 690, 30, 30), (four_towers, 806, 4, 74), (needle, 944, 14, 14),
             (stepped_tower, 1072, 23, 23), (slab_tower, 1222, 41, 41)]
    for y in range(skyline, 470):
        d.line((0, y, wide, y), fill=rgba(mix((214, 178, 168), (150, 96, 84), min(1, (y - skyline) / 90))))
    y = skyline + 6
    row = 0
    while y < 436:
        near = (y - skyline) / 104
        x = -r.randrange(20)
        while x < wide:
            w = r.randrange(6, 12) + round(near * r.randrange(12, 26))
            h = r.randrange(4, 9) + round(near * r.randrange(14, 40))
            far_house(d, x, y + round(near * 8), w, h, r.choice(tones), max(0.0, 0.62 - near * 0.8), r)
            if near > 0.3 and r.random() < 0.5:
                d.rectangle((x - 1, y + round(near * 8) - h - 2, x + w + 1, y + round(near * 8) - h), fill=rgba(mix((190, 92, 62), (224, 206, 200), max(0, 0.4 - near * 0.4))))
            x += w + (1 if r.random() < 0.8 else 4)
        if row == 0:
            plain_roofs(d, wide, y + 4, [(at - left, at + right) for _, at, left, right in marks], r)
            for draw, at, _, _ in marks:
                draw(d, at, y + 4)
        if row in (2, 4):
            for _ in range(60):
                a, rad = r.randrange(wide), r.randrange(3, 6) + round(near * 5)
                d.ellipse((a - rad, y - rad + 4, a + rad, y + rad + 4), fill=rgba((74, 98, 76)))
                d.ellipse((a - rad, y - rad + 4, a + rad - 2, y + 4), fill=rgba((106, 132, 84)))
        y += 8 + round(near * 12)
        row += 1
    # the first blocks at the foot of the hill, tall enough to be neighbours
    x = -20
    while x < wide:
        w, h = r.randrange(74, 120), r.randrange(30, 54)
        m = r.choice((RED_BRICK, DARK_BRICK, SAND_BRICK, RED_BRICK))
        d.rectangle((x - 1, 446 - h, x + w + 1, 470), fill=INK)
        bricks(art, (max(0, x), 447 - h, min(wide - 1, x + w), 470), m, f"near-{x}")
        d.rectangle((x - 3, 443 - h, x + w + 3, 448 - h), fill=INK)
        block(d, (x - 2, 444 - h, x + w + 2, 447 - h), CREAM)
        if r.random() < 0.7:
            aerial(d, x + r.randrange(10, w - 10), 444 - h)
        for yy in range(454 - h, 448, 19):
            for xx in range(x + 6, x + w - 12, 17):
                pane(d, (xx, yy, xx + 9, yy + 11), GLASS if r.random() < 0.8 else ((255, 244, 200), (255, 226, 150), (222, 170, 90)), WHITE)
                if r.random() < 0.35:
                    awning(d, xx - 2, xx + 11, yy - 2, yy + 6, r.choice(((110, 170, 130), (232, 150, 90), (96, 150, 200))), CREAM[0])
        d.rectangle((x + w - 7, 449 - h, x + w, 470), fill=rgba(mix(m[1], (60, 40, 60), 0.3)))
        x += w + r.randrange(8, 34)
    # the trees of the park's edge
    for _ in range(330):
        a, rad = r.randrange(wide), r.randrange(8, 15)
        b = r.randrange(440, 452)
        d.ellipse((a - rad - 1, b - rad - 1, a + rad + 1, b + rad + 1), fill=rgba((36, 62, 54)))
        d.ellipse((a - rad, b - rad, a + rad, b + rad), fill=rgba((66, 108, 66)))
        d.ellipse((a - rad, b - rad, a + rad - 4, b + rad - 6), fill=rgba((96, 144, 74)))
        d.ellipse((a - rad + 2, b - rad + 1, a, b - 3), fill=rgba((134, 178, 88)))
    for x in range(wide):
        d.line((x, 456 + round(1.5 * math.sin(x / 5) + math.sin(x / 2.1)), x, high), fill=CLEAR)
    return art


def seated(d, x, y, m, hair):
    """Somebody sitting on the grass, seen from behind, 8 x 12."""
    d.rectangle((x - 4, y - 6, x + 4, y), fill=INK)
    d.rectangle((x - 3, y - 6, x + 3, y - 1), fill=B(m))
    d.line((x - 3, y - 6, x - 3, y - 1), fill=L(m))
    d.ellipse((x - 3, y - 13, x + 3, y - 6), fill=INK)
    d.ellipse((x - 2, y - 12, x + 2, y - 7), fill=rgba(hair))


def hill(wide, high, seed, track, people):
    """One of the seven hills: a round dome of mown grass, lit from the left, with a worn track over it and people
    sitting on top to see the sun go."""
    art, d = sheet(wide, high)
    r = random.Random(seed)
    cx, top, base = wide / 2, 16, high - 1
    rx = wide / 2 - 1

    def crown(x):
        u = abs(x - cx) / rx
        return base - (base - top) * max(0.0, math.cos(min(1.0, u) * math.pi / 2)) ** 0.72 if u < 1 else base
    px = art.load()
    for x in range(wide):
        t = crown(x)
        for y in range(max(0, round(t)), high):
            depth = (y - t) / max(1.0, base - top)
            u = (x - cx) / rx
            v = 2.55 - 1.15 * (u + 0.25) - 1.35 * depth + 0.16 * math.sin(x / 7 + y / 5)
            v = v - 1 + BAYER[y % 4][x % 4] / 16
            tone = TURF[3 - max(0, min(3, int(v + 0.6)))]
            px[x, y] = rgba(tone)
    # the mower's bands, following the round of the hill
    for band in range(1, 9):
        for x in range(4, wide - 4):
            y = round(crown(x) + (base - crown(x)) * band / 9)
            if (x // 3 + band) % 4 and 0 < y < base and px[x, y][3]:
                p = px[x, y]
                px[x, y] = tuple(int(c * 0.93) for c in p[:3]) + (255,)
    # the worn track
    for i in range(0, 200):
        t = i / 199
        x = cx + track * (0.10 + 0.62 * t + 0.16 * math.sin(t * 5.2)) * rx * (1 if t > 0 else 0)
        y0 = crown(cx + track * 0.1 * rx) + 1
        y = y0 + (base - y0 + 2) * t
        half = 1.5 + 3.5 * t
        if y < crown(x):
            y = crown(x)
        for xx in range(round(x - half - 1), round(x + half + 2)):
            yy = round(y)
            if 0 <= xx < wide and 0 <= yy < high and px[xx, yy][3]:
                px[xx, yy] = B(PATH) if abs(xx - x) <= half - 1 else D(PATH) if xx > x else L(PATH)
    # tufts and daisies
    for _ in range(wide // 4):
        x = r.randrange(10, wide - 10)
        t = round(crown(x))
        y = r.randrange(t + 5, high - 2) if t + 5 < high - 2 else 0
        if y and px[x, y][3] and px[x, y][:3] not in PATH:
            if r.random() < 0.35:
                d.point((x, y), fill=rgba((255, 255, 250)))
                d.point((x + 1, y), fill=rgba((250, 214, 110)))
            else:
                d.line((x, y, x, y - 2), fill=rgba(TURF[3]))
                d.line((x + 2, y, x + 3, y - 1), fill=rgba(TURF[0]))
    # the outline, soft like the ground's own
    edge = rgba((54, 96, 72))
    for x in range(wide):
        t = round(crown(x))
        d.line((x, t, x, min(t + 1, base)), fill=edge)
        if px[x, min(t + 2, base)][3]:
            d.point((x, min(t + 2, base)), fill=rgba(TURF[0] if x < cx + rx * 0.35 else TURF[1]))
    for dx, m, hair in people:
        x = round(cx + dx)
        seated(d, x, round(crown(x)) + 3, m, hair)
    return art


def hill_a():
    return hill(192, 128, "a", 0.8, [(-16, RED_COAT, (70, 48, 44)), (-6, SKY, (214, 170, 96))])


def hill_b():
    return hill(192, 128, "b", -0.8, [(14, YELLOW, (60, 44, 48))])


def hill_c():
    return hill(192, 128, "c", 0.55, [(-20, TEAL, (120, 76, 52)), (10, (WHITE[0], WHITE[1], WHITE[2]), (70, 48, 44)), (20, ORANGE, (70, 48, 44))])


def hill_d():
    return hill(160, 124, "e", 0.7, [(-14, TEAL, (214, 170, 96))])


def hill_small():
    return hill(128, 112, "d", -0.7, [(-8, RED_COAT, (60, 44, 48)), (2, YELLOW, (190, 190, 196))])


RED_COAT = ((232, 110, 92), (204, 70, 58), (150, 46, 48))


# ---------------------------------------------------------------- Palomeras


def bucket():
    """A blue bucket of water in the middle of its own puddle, 32 x 40."""
    art, d = sheet(32, 40)
    blue = ((126, 184, 236), (72, 132, 206), (44, 88, 158))
    d.polygon([(7, 18), (24, 18), (22, 36), (9, 36)], fill=B(blue))
    d.line((8, 19, 10, 35), fill=L(blue), width=2)
    d.line((22, 19, 21, 35), fill=D(blue), width=2)
    d.ellipse((6, 13, 25, 22), fill=L(blue))
    d.ellipse((8, 15, 23, 21), fill=rgba((112, 178, 216)))
    d.line((11, 17, 16, 17), fill=rgba((226, 246, 252)))
    d.line((9, 25, 22, 25), fill=D(blue))
    d.arc((5, 2, 26, 26), 185, 355, fill=B(IRON))
    art = outlined(art, INK)
    d = ImageDraw.Draw(art)
    for x, y in ((3, 10), (28, 8), (15, 4), (22, 11), (8, 8)):
        d.line((x, y, x, y + 2), fill=rgba((150, 210, 240)))
        d.point((x, y + 2), fill=rgba((226, 246, 252)))
    out = Image.new("RGBA", art.size, CLEAR)
    s = ImageDraw.Draw(out)
    s.ellipse((0, 29, 31, 39), fill=(70, 120, 176, 150))
    s.ellipse((3, 30, 26, 37), fill=(150, 206, 234, 150))
    out.alpha_composite(art)
    return out


# ---------------------------------------------------------------- Valdecarros


def site_hut():
    """The builders' cabin: a white metal box with a blue band, a barred window and its door on the second tile, 96 x 78."""
    art, d = sheet(96, 78)
    d.rectangle((2, 12, 93, 72), fill=INK)
    d.rectangle((3, 13, 92, 71), fill=B(WHITE))
    for x in range(5, 92, 4):
        d.line((x, 14, x, 70), fill=D(WHITE))
        d.line((x + 1, 14, x + 1, 70), fill=L(WHITE))
    d.rectangle((0, 7, 95, 14), fill=INK)
    block(d, (1, 8, 94, 13), GALVANISED)
    blue = ((120, 176, 230), (72, 124, 196), (46, 84, 146))
    d.rectangle((3, 18, 92, 24), fill=B(blue))
    d.line((3, 18, 92, 18), fill=L(blue))
    d.line((3, 24, 92, 24), fill=D(blue))
    pane(d, (8, 32, 27, 48), GLASS, STEEL, (18,))
    for k in range(10, 27, 4):
        d.line((k, 33, k, 48), fill=INK)
    d.rectangle((37, 29, 58, 72), fill=INK)
    block(d, (38, 30, 57, 71), blue)
    pane(d, (42, 34, 53, 44), GLASS, None)
    d.rectangle((53, 52, 55, 55), fill=B(YELLOW))
    pane(d, (68, 32, 87, 48), GLASS, STEEL, (78,))
    d.rectangle((70, 33, 86, 40), fill=B(CREAM))
    d.rectangle((66, 1, 82, 8), fill=INK)
    block(d, (67, 2, 81, 7), GALVANISED)
    d.ellipse((71, 2, 77, 7), fill=D(GALVANISED))
    for x in (4, 78):
        d.rectangle((x, 72, x + 13, 77), fill=INK)
        block(d, (x + 1, 73, x + 12, 76), CONCRETE)
    d.rectangle((35, 71, 60, 77), fill=INK)
    block(d, (36, 72, 59, 76), GALVANISED)
    under_eave(art, (3, 15, 92, 17))
    shade_right(art, (60, 15, 92, 71), 0.88)
    return art


def frame_block():
    """A block of flats that is only its bones: three slabs of concrete on thin columns with the sky between them, orange
    netting down one end, props, bricks waiting and the steel of the next floor standing out of the top, 192 x 172."""
    art, d = sheet(192, 172)
    net = ((255, 176, 92), (236, 126, 48), (186, 84, 38))
    slabs = (38, 82, 126)
    back = (150, 144, 150)
    # inside: the far columns and the shade of each floor
    for y in slabs:
        d.rectangle((8, y + 8, 183, y + 43), fill=rgba((92, 88, 104)))
        d.rectangle((8, y + 24, 183, y + 43), fill=rgba((112, 106, 116)))
        for x in (30, 74, 118, 162):
            d.rectangle((x, y + 8, x + 6, y + 40), fill=rgba(back))
            d.line((x + 6, y + 8, x + 6, y + 40), fill=rgba((112, 106, 116)))
    # the stair, in the middle bay
    for y in slabs[:2]:
        for k in range(8):
            d.rectangle((84 + k * 4, y + 40 - k * 4, 88 + k * 4, y + 43), fill=B(CONCRETE))
            d.line((84 + k * 4, y + 40 - k * 4, 88 + k * 4, y + 40 - k * 4), fill=L(CONCRETE))
    # props, pallets of brick, a barrow
    for y in slabs:
        for x in (20, 26, 132, 138):
            d.line((x, y + 8, x, y + 42), fill=B(ORANGE))
    for x, y in ((40, 72), (60, 72), (126, 116), (44, 160)):
        d.rectangle((x, y - 11, x + 17, y + 8), fill=INK)
        bricks(art, (x + 1, y - 10, x + 16, y + 5), BRICK, f"pallet-{x}", length=6)
        d.rectangle((x + 1, y + 6, x + 16, y + 7), fill=B(WOOD))
    # the front columns
    for x in (4, 52, 96, 140, 180):
        d.rectangle((x - 1, 38, x + 8, 171), fill=INK)
        d.rectangle((x, 38, x + 7, 170), fill=B(CONCRETE))
        d.line((x, 38, x, 170), fill=L(CONCRETE))
        d.rectangle((x + 6, 38, x + 7, 170), fill=D(CONCRETE))
        for k in range(50, 170, 11):
            d.point((x + 3, k), fill=D(CONCRETE))
    for y in slabs:
        d.rectangle((0, y - 1, 191, y + 8), fill=INK)
        block(d, (1, y, 190, y + 7), CONCRETE)
        d.line((1, y + 1, 190, y + 1), fill=L(CONCRETE))
        speckle(art, (2, y + 2, 189, y + 6), [CONCRETE[2], CONCRETE[0]], 0.1, f"slab-{y}")
        for x in range(12, 190, 24):
            d.line((x, y + 1, x, y + 7), fill=D(CONCRETE))
    # railings on the upper floors
    for y in slabs:
        for x0, x1 in ((8, 51), (61, 95), (105, 139)):
            d.line((x0, y - 11, x1, y - 11), fill=B(YELLOW))
            d.line((x0, y - 6, x1, y - 6), fill=D(YELLOW))
            d.line(((x0 + x1) // 2, y - 12, (x0 + x1) // 2, y - 1), fill=INK)
    # the steel of the floor to come
    for x in (4, 52, 96, 140, 180):
        for k in (0, 3, 6):
            d.line((x + k, 14 + (x * 7 + k * 5) % 9, x + k, 37), fill=rgba((150, 92, 72)))
            d.point((x + k + 1, 20), fill=rgba((206, 140, 104)))
        d.line((x - 1, 28, x + 8, 28), fill=INK)
    # the netting
    for y in range(36, 168):
        sway = round(1.5 * math.sin(y / 9))
        for x in range(148, 188):
            if (x + y) % 6 == 0 or (x - y) % 6 == 0:
                art.putpixel((x + sway, y), B(net) if x < 176 else D(net))
            elif (x + y * 2) % 7 == 0:
                art.putpixel((x + sway, y), L(net))
    for y in (36, 80, 124, 168):
        d.line((148, y, 188, y), fill=D(net))
        for x in range(150, 188, 9):
            d.point((x, y + 1), fill=INK)
    d.rectangle((0, 168, 191, 171), fill=INK)
    d.rectangle((1, 169, 190, 170), fill=D(CONCRETE))
    return art


def tower_crane():
    """A tower crane over its block: a yellow lattice mast, the cab, a long jib to the left with its hook, and the
    counterweight, 288 x 300. The mast's foot is in the middle."""
    art, d = sheet(288, 300)
    m = ((255, 226, 96), (240, 184, 44), (186, 128, 36))
    cx, top = 144, 52

    def lattice(x0, y0, x1, y1, step, upright):
        """An open beam between two chords with its zigzag."""
        if upright:
            for x in (x0, x1):
                d.line((x, y0, x, y1), fill=INK, width=4)
            flip = False
            for y in range(y0, y1 - step + 1, step):
                a, b = (x0, x1) if flip else (x1, x0)
                d.line((a, y, b, y + step), fill=INK, width=3)
                flip = not flip
            flip = False
            for y in range(y0, y1 - step + 1, step):
                a, b = (x0, x1) if flip else (x1, x0)
                d.line((a, y, b, y + step), fill=D(m), width=1)
                d.line((x0, y, x1, y), fill=B(m))
                flip = not flip
            d.line((x0, y0, x0, y1), fill=L(m), width=2)
            d.line((x1, y0, x1, y1), fill=B(m), width=2)
            return
        for y in (y0, y1):
            d.line((x0, y, x1, y), fill=INK, width=4)
        flip = False
        for x in range(x0, x1 - step + 1, step):
            a, b = (y0, y1) if flip else (y1, y0)
            d.line((x, a, x + step, b), fill=INK, width=3)
            flip = not flip
        flip = False
        for x in range(x0, x1 - step + 1, step):
            a, b = (y0, y1) if flip else (y1, y0)
            d.line((x, a, x + step, b), fill=B(m), width=1)
            flip = not flip
        d.line((x0, y0, x1, y0), fill=L(m), width=2)
        d.line((x0, y1, x1, y1), fill=B(m), width=2)
    # the stays, the head
    d.line((cx, 8, 24, top), fill=INK, width=2)
    d.line((cx, 8, 76, top), fill=INK, width=1)
    d.line((cx, 8, 214, top), fill=INK, width=2)
    lattice(cx - 9, top + 8, cx + 9, 290, 14, True)
    d.polygon([(cx - 9, top), (cx, 5), (cx + 9, top)], outline=INK, width=4)
    d.line((cx - 8, top, cx, 8), fill=L(m), width=2)
    d.line((cx + 8, top, cx, 8), fill=B(m), width=2)
    d.line((cx - 5, 34, cx + 5, 34), fill=B(m), width=2)
    lattice(6, top - 7, cx - 10, top + 5, 11, False)
    lattice(cx + 10, top - 3, 224, top + 5, 10, False)
    # the counterweight
    for x in (196, 210):
        d.rectangle((x, top + 5, x + 12, top + 32), fill=INK)
        block(d, (x + 1, top + 6, x + 11, top + 31), CONCRETE)
    # the cab
    d.rectangle((cx - 13, top + 6, cx + 13, top + 14), fill=INK)
    block(d, (cx - 12, top + 7, cx + 12, top + 13), IRON)
    d.rectangle((cx - 30, top + 9, cx - 10, top + 31), fill=INK)
    block(d, (cx - 29, top + 10, cx - 11, top + 30), m)
    pane(d, (cx - 28, top + 12, cx - 16, top + 23), GLASS, None)
    # the trolley, the cable and the hook with a load of beams
    d.rectangle((58, top + 6, 74, top + 11), fill=INK)
    d.rectangle((59, top + 7, 73, top + 10), fill=B(IRON))
    d.line((62, top + 11, 64, 112), fill=INK)
    d.line((70, top + 11, 68, 112), fill=INK)
    d.rectangle((62, 112, 70, 120), fill=INK)
    block(d, (63, 113, 69, 119), RED_COAT)
    d.arc((62, 119, 70, 128), 330, 200, fill=INK, width=2)
    # its foot of concrete
    d.rectangle((cx - 17, 286, cx + 17, 299), fill=INK)
    block(d, (cx - 16, 287, cx + 16, 298), CONCRETE)
    speckle(art, (cx - 15, 288, cx + 15, 297), [CONCRETE[2], CONCRETE[0]], 0.12, "ballast")
    for x in (cx - 14, cx + 10):
        d.rectangle((x, 283, x + 4, 288), fill=INK)
    return art


def digger():
    """A yellow excavator on its tracks, the arm folded with its bucket on the ground, 84 x 68."""
    art, d = sheet(84, 68)
    m = ((255, 226, 96), (240, 184, 44), (186, 128, 36))
    # the arm
    d.line((44, 30, 26, 10), fill=B(m), width=8)
    d.line((43, 27, 25, 8), fill=L(m), width=2)
    d.line((26, 10, 12, 36), fill=B(m), width=6)
    d.line((24, 10, 10, 35), fill=L(m), width=2)
    d.line((38, 30, 21, 22), fill=B(GALVANISED), width=2)
    d.ellipse((22, 6, 30, 14), fill=D(m))
    d.polygon([(6, 36), (18, 36), (20, 48), (14, 56), (3, 54), (3, 44)], fill=B(IRON))
    d.line((4, 44, 7, 37), fill=L(IRON))
    for x in (3, 7, 11):
        d.rectangle((x, 54, x + 1, 58), fill=L(GALVANISED))
    # the body
    d.rectangle((38, 28, 78, 48), fill=B(m))
    d.line((38, 28, 78, 28), fill=L(m))
    d.rectangle((62, 24, 80, 46), fill=B(m))
    d.line((62, 24, 80, 24), fill=L(m))
    d.rectangle((76, 26, 80, 46), fill=D(m))
    for y in range(30, 42, 3):
        d.line((66, y, 74, y), fill=INK)
    d.rectangle((38, 44, 80, 48), fill=D(m))
    d.rectangle((40, 12, 60, 44), fill=B(m))
    d.rectangle((43, 15, 57, 31), fill=B(GLASS))
    d.line((43, 15, 57, 15), fill=D(GLASS))
    for k in range(6):
        d.point((46 + k, 27 - k), fill=L(GLASS))
        d.point((49 + k, 28 - k), fill=L(GLASS))
    d.line((40, 12, 60, 12), fill=L(m), width=2)
    d.rectangle((66, 16, 69, 24), fill=B(IRON))
    # the tracks
    d.rounded_rectangle((32, 49, 82, 65), 8, fill=D(IRON))
    d.rounded_rectangle((34, 51, 80, 63), 6, fill=B(IRON))
    for x in (39, 49, 59, 69):
        d.ellipse((x, 53, x + 8, 61), fill=D(IRON))
        d.ellipse((x + 2, 55, x + 5, 58), fill=L(IRON))
    for x in range(36, 80, 5):
        d.line((x, 49, x + 1, 50), fill=INK)
        d.line((x, 64, x + 1, 65), fill=INK)
    return grounded(outlined(art, INK), (4, 56, 83, 67))


def billboard():
    """The board of the flats to come: a smiling block under a sun, bleached, a corner of the paper come loose, on two
    posts, 88 x 88. No words, the sign says them."""
    art, d = sheet(88, 88)
    for x in (18, 66):
        d.rectangle((x, 50, x + 5, 85), fill=INK)
        block(d, (x + 1, 50, x + 4, 84), WOOD)
    d.line((20, 84, 34, 58), fill=INK, width=3)
    d.line((20, 84, 34, 58), fill=B(WOOD), width=1)
    d.rectangle((2, 2, 85, 60), fill=INK)
    block(d, (3, 3, 84, 59), GALVANISED)
    d.rectangle((6, 6, 81, 56), fill=rgba((186, 214, 228)))
    for y in range(6, 34):
        d.line((6, y, 81, y), fill=rgba(mix((168, 206, 228), (236, 236, 218), (y - 6) / 28)))
    d.ellipse((10, 9, 21, 20), fill=rgba((250, 226, 150)))
    d.ellipse((56, 10, 68, 15), fill=rgba((250, 250, 246)))
    d.ellipse((62, 8, 76, 14), fill=rgba((250, 250, 246)))
    d.rectangle((6, 48, 81, 56), fill=rgba((166, 196, 132)))
    # the block that smiles
    d.rectangle((29, 16, 59, 50), fill=INK)
    d.rectangle((30, 17, 58, 49), fill=rgba((240, 176, 150)))
    d.rectangle((52, 17, 58, 49), fill=rgba((214, 146, 126)))
    d.polygon([(27, 17), (44, 9), (61, 17)], fill=INK)
    d.polygon([(30, 16), (44, 10), (58, 16)], fill=rgba((206, 116, 96)))
    for x in (35, 48):
        d.rectangle((x - 1, 22, x + 6, 31), fill=INK)
        d.rectangle((x, 23, x + 5, 30), fill=rgba((252, 252, 246)))
        d.rectangle((x + 2, 26, x + 4, 30), fill=INK)
    d.arc((36, 28, 52, 42), 20, 160, fill=INK, width=2)
    d.rectangle((32, 34, 34, 35), fill=rgba((232, 124, 116)))
    d.rectangle((54, 34, 56, 35), fill=rgba((232, 124, 116)))
    for x in (14, 70):
        d.rectangle((x, 42, x + 2, 50), fill=B(WOOD))
        d.ellipse((x - 5, 30, x + 7, 44), fill=rgba((122, 164, 108)))
        d.ellipse((x - 4, 31, x + 3, 39), fill=rgba((152, 192, 128)))
    # the paper come away
    d.polygon([(81, 6), (81, 24), (66, 6)], fill=B(GALVANISED))
    d.polygon([(66, 6), (81, 24), (68, 20)], fill=rgba((250, 248, 238)))
    d.line((66, 6, 81, 24), fill=INK)
    d.line((66, 6, 68, 20), fill=INK)
    d.line((68, 20, 81, 24), fill=INK)
    speckle(art, (6, 6, 64, 56), [(236, 232, 216)], 0.05, "bleached")
    return grounded(art, (12, 79, 78, 87))


def spoil_heap():
    """A heap of dug earth with a shovel standing in it, 44 x 40."""
    art, d = sheet(44, 40)
    earth = ((214, 176, 128), (180, 138, 94), (134, 98, 70))
    d.line((30, 3, 25, 26), fill=B(WOOD), width=2)
    d.rectangle((28, 1, 34, 3), fill=D(WOOD))
    r = random.Random("heap")
    for x in range(2, 42):
        t = 38 - round(23 * max(0, math.cos((x - 19) / 22 * math.pi / 2)) ** 0.9 + 1.5 * math.sin(x / 2.7))
        for y in range(max(t, 8), 38):
            v = (x - 19) / 20 + (y - 22) / 26 + r.uniform(-0.25, 0.25)
            art.putpixel((x, y), rgba(earth[0] if v < -0.35 else earth[1] if v < 0.45 else earth[2]))
    for x, y in ((12, 30), (24, 33), (33, 32), (17, 24)):
        ball(d, (x, y, x + 5, y + 4), STONE)
    return grounded(outlined(art, INK), (1, 31, 43, 39))


def blue_car():
    from generate_mejorada import car
    return car(((140, 180, 232), (82, 124, 196), (52, 82, 142)))


PICTURES = {
    "buildings/iglesia_villa_7.png": villa_church,
    "buildings/arbol_aire.png": air_tree,
    "buildings/casa_ocre_5.png": ochre_house,
    "buildings/medianera_mural_3.png": mural_wall,
    "buildings/bloque_ropa_5.png": lambda: flats(5, 5, RED_BRICK, "ropa-5", (92, 154, 106)),
    "buildings/bloque_ropa_6.png": lambda: flats(6, 4, SAND_BRICK, "ropa-6", (214, 104, 84), [(214, 104, 84), (92, 154, 106), (96, 150, 200)], 3),
    "buildings/piso_ropa_4.png": lambda: flats(4, 4, DARK_BRICK, "ropa-4", (232, 178, 90), [(96, 150, 200), (232, 178, 90)], 2),
    "buildings/bloque_arcos_6.png": arched_estate,
    "buildings/vista_madrid.png": madrid,
    "buildings/loma_6.png": hill_a,
    "buildings/loma_b_6.png": hill_b,
    "buildings/loma_c_6.png": hill_c,
    "buildings/loma_5.png": hill_d,
    "buildings/loma_4.png": hill_small,
    "buildings/caseta_obra_3.png": site_hut,
    "buildings/esqueleto_6.png": frame_block,
    "buildings/grua.png": tower_crane,
    "objects/fuente_gemela.png": twin_fountain,
    "objects/cubo_agua.png": bucket,
    "objects/coche_azul.png": blue_car,
    "objects/excavadora.png": digger,
    "objects/cartel_pisos.png": billboard,
    "objects/monton_tierra.png": spoil_heap,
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
