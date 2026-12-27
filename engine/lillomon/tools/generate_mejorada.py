"""The pictures of Mejorada and its road, drawn by code: the scrap cathedral with its red steps, the parish
church, the town hall, the terraced houses, the yellow fountain and the viaduct over the vega.

  .venv/bin/python engine/lillomon/tools/generate_mejorada.py [name ...]   (no names: all; from anywhere)

Drawn with the helpers of kit.py. The noise is seeded, so a run
makes the same files.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_meco import quoins, recoloured  # noqa: E402
from kit import (ASSETS, B, BUILDINGS, CLEAR, D, DEEP, INK, IRON, L, SANDSTONE, STONE, WOOD, WOOD_INK, YELLOW,  # noqa: E402
                 arch_opening, ashlar, block, bricks, cornice, mix, outlined, rgba, sheet, speckle, spun, vane)

SCRAP_BRICK = ((220, 126, 84), (182, 90, 58), (124, 56, 44))
CONCRETE = ((218, 210, 194), (186, 178, 162), (138, 130, 122))
STEP = ((226, 108, 94), (190, 66, 58), (128, 42, 46))
RIB = ((132, 186, 232), (62, 122, 188), (38, 74, 134))
CAP = ((238, 152, 142), (206, 104, 100), (148, 64, 72))
PANE = ((130, 178, 206), (66, 112, 156), (42, 70, 108))
GLOBE = (252, 250, 240, 255)


def rounded(art, box, strength=74):
    """Shades `box` as an upright cylinder lit from the left."""
    x0, y0, x1, y1 = box
    over = Image.new("RGBA", art.size, CLEAR)
    d = ImageDraw.Draw(over)
    for x in range(x0, x1 + 1):
        across = (x - x0) / max(1, x1 - x0)
        if across < 0.10:
            d.line((x, y0, x, y1), fill=(50, 24, 44, strength // 3))
        elif across < 0.34:
            d.line((x, y0, x, y1), fill=(255, 226, 170, strength // 2))
        elif across > 0.86:
            d.line((x, y0, x, y1), fill=(44, 22, 48, strength + 40))
        elif across > 0.62:
            d.line((x, y0, x, y1), fill=(50, 24, 44, strength // 2 + 10))
    art.alpha_composite(over)


def cap(d, cx, foot, half, high):
    """A bulging ribbed cap on a tower, its lower edge at `foot`."""
    d.pieslice((cx - half - 1, foot - high - 1, cx + half + 1, foot + high + 1), 180, 360, fill=INK)
    for x in range(cx - half, cx + half + 1):
        rise = round(high * math.sqrt(max(0.0, 1 - ((x - cx) / (half + 0.5)) ** 2)))
        stripe = (x - cx + 40) // 3 % 2
        across = (x - cx) / half
        m = CAP if stripe else CONCRETE
        d.line((x, foot - rise, x, foot - 1), fill=L(m) if across < -0.4 else B(m) if across < 0.45 else D(m))
    d.rectangle((cx - half - 2, foot, cx + half + 2, foot + 3), fill=INK)
    d.rectangle((cx - half - 1, foot + 1, cx + half + 1, foot + 2), fill=B(CONCRETE))
    d.line((cx - half - 1, foot + 1, cx + 1, foot + 1), fill=L(CONCRETE))
    d.ellipse((cx - 2, foot - high - 4, cx + 2, foot - high), fill=INK)
    d.point((cx - 1, foot - high - 2), fill=L(CAP))


def tower(art, cx, half, top, foot, seed, cage=12, odd=()):
    """A round tower of uneven brick, an open cage of thin posts at its head and a cap over it."""
    d = ImageDraw.Draw(art)
    body = top + cage + 4
    d.rectangle((cx - half - 1, body - 1, cx + half + 1, foot), fill=INK)
    bricks(art, (cx - half, body, cx + half, foot), SCRAP_BRICK, seed, course=4, length=7)
    speckle(art, (cx - half, body, cx + half, foot), [CONCRETE[1], SCRAP_BRICK[2], (206, 142, 84)], 0.035, seed)
    for x, y, colour in odd:
        d.rectangle((cx + x, body + y, cx + x + 5, body + y + 2), fill=rgba(colour))
    rounded(art, (cx - half, body, cx + half, foot))
    # the cage
    d.rectangle((cx - half, top + 3, cx + half, body - 1), fill=DEEP)
    for i in range(5):
        x = cx - half + round(i * 2 * half / 4)
        d.line((x, top + 3, x, body - 1), fill=L(CONCRETE) if i < 3 else B(CONCRETE))
    d.rectangle((cx - half - 2, body - 2, cx + half + 2, body + 1), fill=INK)
    d.rectangle((cx - half - 1, body - 1, cx + half + 1, body), fill=B(CONCRETE))
    d.line((cx - half - 1, body - 1, cx, body - 1), fill=L(CONCRETE))
    cap(d, cx, top, half, max(6, half * 2 // 3))


def slit(d, x, y, wide=4, high=12):
    arch_opening(d, x, y, x + wide, y + high, rgba(PANE[2]), CONCRETE)
    d.line((x + 1, y + 3, x + 1, y + high - 1), fill=L(PANE))


def dome(art, cx, foot, half, high):
    """The dome one can see the sky through: blue iron ribs and rings, and a lantern on top."""
    d = ImageDraw.Draw(art)
    veil = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(veil).pieslice((cx - half, foot - high, cx + half, foot + high), 180, 360, fill=(150, 196, 232, 96))
    art.alpha_composite(veil)
    for ink in (True, False):
        for turn in range(0, 181, 20):
            reach = math.cos(math.radians(turn))
            points = []
            for up in range(0, 91, 6):
                a = math.radians(up)
                points.append((round(cx - half * reach * math.cos(a)), round(foot - high * math.sin(a))))
            tone = L(RIB) if turn < 70 else B(RIB) if turn < 130 else D(RIB)
            d.line(points, fill=INK if ink else tone, width=4 if ink else 2)
        for up in (0, 26, 52):
            a = math.radians(up)
            wide = half * math.cos(a)
            y = foot - high * math.sin(a)
            box = (round(cx - wide), round(y - 5), round(cx + wide), round(y + 5))
            d.arc(box, 0, 180, fill=INK if ink else B(RIB), width=4 if ink else 2)
    # the lantern
    top = foot - high
    d.rectangle((cx - 9, top - 13, cx + 9, top + 2), fill=INK)
    d.rectangle((cx - 8, top - 12, cx + 8, top + 1), fill=DEEP)
    for x in (-8, -3, 3, 8):
        d.line((cx + x, top - 12, cx + x, top + 1), fill=L(CONCRETE) if x < 4 else B(CONCRETE))
    d.line((cx - 10, top + 2, cx + 10, top + 2), fill=B(CONCRETE))
    cap(d, cx, top - 15, 10, 8)


def steps(d, box, deep=4):
    """Red treads across `box`, each lit along its edge."""
    x0, y0, x1, y1 = box
    for y in range(y0, y1 + 1, deep):
        d.rectangle((x0, y, x1, min(y + deep - 1, y1)), fill=B(STEP))
        d.line((x0, y, x1, y), fill=L(STEP))
        d.line((x0, min(y + deep - 1, y1), x1, min(y + deep - 1, y1)), fill=D(STEP))


def cathedral():
    """The cathedral of scrap from the foot of its steps, 288 x 256: a brick front with an arcade over a round
    window between two fat round towers, the blue dome of iron behind it, a curved wing of bare concrete to the
    right with thin towers stepping down, and a stepped one to the left. The door is on the fifth tile."""
    art, d = sheet(288, 256)
    foot, cx = 243, 144
    dome(art, cx, 76, 43, 52)
    # thin towers behind the wings
    tower(art, 20, 8, 104, foot, "far-left", 9, ((-5, 40, (120, 160, 170)),))
    tower(art, 274, 8, 134, foot, "right-4", 8)
    tower(art, 252, 9, 116, foot, "right-3", 9, ((-4, 60, (222, 190, 90)),))
    # the left wing: brick over concrete, two heights
    d.rectangle((25, 128, 74, foot), fill=INK)
    bricks(art, (26, 130, 74, foot), SCRAP_BRICK, "left", length=8)
    ashlar(art, (26, 190, 74, foot), CONCRETE, "left", 10)
    d.rectangle((24, 125, 75, 129), fill=INK)
    block(d, (25, 126, 75, 128), CONCRETE)
    for x in range(26, 75, 6):
        d.rectangle((x, 121, x + 3, 125), fill=INK)
        d.rectangle((x + 1, 121, x + 2, 125), fill=B(CONCRETE))
    for x in (32, 46):
        slit(d, x, 142, 6, 20)
        arch_opening(d, x - 1, 200, x + 7, 226, rgba(PANE[2]), CONCRETE)
        d.line((x + 1, 206, x + 1, 224), fill=L(PANE))
    d.rectangle((25, 184, 74, 189), fill=INK)
    block(d, (26, 185, 74, 188), CONCRETE)
    tower(art, 45, 9, 78, 121, "left-top", 9)
    # the right wing: a curved wall of bare concrete with a row of blind arches over a row of windows
    d.rectangle((206, 156, 284, foot), fill=INK)
    ashlar(art, (207, 158, 283, foot), CONCRETE, "curve", 9)
    for i, x in enumerate(range(212, 280, 12)):
        wide = 7 if 0 < i < 5 else 5
        arch_opening(d, x, 168, x + wide, 192, L(CONCRETE), SCRAP_BRICK)
        arch_opening(d, x, 208, x + wide, 230, rgba(PANE[2]), SCRAP_BRICK)
        d.line((x + 1, 214, x + 1, 228), fill=L(PANE))
        d.line((x, 220, x + wide, 220), fill=INK)
    d.rectangle((205, 197, 284, 202), fill=INK)
    bricks(art, (206, 198, 284, 201), SCRAP_BRICK, "belt", length=6)
    rounded(art, (207, 158, 283, foot), 60)
    d.rectangle((204, 152, 286, 157), fill=INK)
    block(d, (205, 153, 285, 156), CONCRETE)
    for x in range(206, 284, 5):
        d.line((x, 145, x, 152), fill=INK)
    d.line((205, 145, 285, 145), fill=INK)
    d.line((205, 144, 285, 144), fill=L(CONCRETE))
    tower(art, 236, 9, 102, 143, "right-2", 9)
    # the front between the towers
    d.rectangle((93, 76, 195, foot), fill=INK)
    bricks(art, (94, 78, 194, foot), SCRAP_BRICK, "front", length=8)
    speckle(art, (94, 78, 194, foot), [CONCRETE[1], SCRAP_BRICK[2], (206, 142, 84)], 0.03, "front")
    # its arcade, open to the sky at the back
    d.rectangle((102, 74, 186, 98), fill=INK)
    d.rectangle((103, 75, 185, 97), fill=B(SCRAP_BRICK))
    for i in range(5):
        x = 107 + i * 15
        arch_opening(d, x, 78, x + 11, 95, (120, 158, 192, 255), CONCRETE)
        d.line((x + 1, 88, x + 10, 88), fill=INK)
        for bar in range(x + 2, x + 11, 3):
            d.line((bar, 88, bar, 95), fill=INK)
    d.rectangle((100, 69, 188, 74), fill=INK)
    block(d, (101, 70, 187, 73), CONCRETE)
    d.rectangle((100, 98, 188, 103), fill=INK)
    block(d, (101, 99, 187, 102), CONCRETE)
    # the round window: a cart wheel with panes of every colour
    wy = 131
    d.ellipse((cx - 20, wy - 20, cx + 20, wy + 20), fill=INK)
    d.ellipse((cx - 19, wy - 19, cx + 19, wy + 19), fill=L(CONCRETE))
    d.arc((cx - 19, wy - 19, cx + 19, wy + 19), 0, 120, fill=D(CONCRETE), width=2)
    d.ellipse((cx - 15, wy - 15, cx + 15, wy + 15), fill=INK)
    panes = (PANE[1], (92, 158, 150), PANE[0], (212, 176, 84))
    for i in range(12):
        d.pieslice((cx - 14, wy - 14, cx + 14, wy + 14), i * 30, i * 30 + 30, fill=rgba(panes[i % 4]))
    for i in range(6):
        a = math.radians(i * 30)
        dx, dy = 14 * math.cos(a), 14 * math.sin(a)
        d.line((round(cx - dx), round(wy - dy), round(cx + dx), round(wy + dy)), fill=B(WOOD), width=2)
    d.ellipse((cx - 14, wy - 14, cx + 14, wy + 14), outline=B(WOOD))
    d.ellipse((cx - 5, wy - 5, cx + 5, wy + 5), fill=INK)
    d.ellipse((cx - 4, wy - 4, cx + 4, wy + 4), fill=B(WOOD))
    d.ellipse((cx - 3, wy - 3, cx, wy), fill=L(WOOD))
    for x in (cx - 30, cx + 26):
        d.ellipse((x - 1, wy - 5, x + 7, wy + 3), fill=INK)
        d.ellipse((x, wy - 4, x + 6, wy + 2), fill=B(CONCRETE))
        d.ellipse((x + 1, wy - 3, x + 5, wy + 1), fill=rgba(PANE[1]))
    # the curved balcony over the doors
    d.rectangle((103, 172, 185, 180), fill=INK)
    block(d, (104, 174, 184, 179), CONCRETE)
    d.line((103, 162, 185, 162), fill=INK)
    d.line((103, 161, 185, 161), fill=L(CONCRETE))
    for x in range(104, 186, 5):
        d.line((x, 162, x, 172), fill=INK)
    for x in (112, 134, 147, 169):
        slit(d, x, 154 - (4 if 120 < x < 160 else 0) + 3, 5, 5)
    # three doors: the middle one, open and dark, is the way in
    for x, wide in ((108, 16), (cx - 13, 26), (164, 16)):
        y = 190 if wide > 20 else 200
        arch_opening(d, x, y, x + wide, foot, DEEP if wide > 20 else B(WOOD), CONCRETE)
        if wide <= 20:
            for i in range(x + 3, x + wide, 4):
                d.line((i, y + 5, i, foot), fill=D(WOOD))
            d.line((x + wide // 2, y, x + wide // 2, foot), fill=WOOD_INK)
        else:
            for leaf in (x + 1, x + wide - 6):
                d.rectangle((leaf, y + 13, leaf + 5, foot), fill=B(WOOD))
                d.line((leaf, y + 13, leaf, foot), fill=L(WOOD))
                d.line((leaf + 5, y + 13, leaf + 5, foot), fill=D(WOOD))
    # the two fat towers in front of the front
    for tx, seed in ((84, "west"), (204, "east")):
        tower(art, tx, 17, 48, foot, seed, 18, ((-8, 70, (120, 160, 170)), (2, 130, (222, 190, 90))) if seed == "west" else ((-4, 104, (150, 150, 170)),))
        for y in (92, 134):
            slit(d, tx - 7, y, 5, 14)
            slit(d, tx + 3, y, 5, 14)
        d.rectangle((tx - 18, 170, tx + 18, 174), fill=INK)
        block(d, (tx - 17, 171, tx + 17, 173), CONCRETE)
        slit(d, tx - 4, 188, 7, 20)
    # the first treads of the red steps, with their posts and white globes
    d.rectangle((0, 243, 287, 255), fill=INK)
    steps(d, (1, 244, 286, 255), 4)
    for x in (6, 54, 98, 190, 234, 281):
        d.rectangle((x - 3, 233, x + 3, 251), fill=INK)
        block(d, (x - 2, 235, x + 2, 250), STEP)
        d.ellipse((x - 4, 225, x + 4, 233), fill=INK)
        d.ellipse((x - 3, 226, x + 3, 232), fill=(206, 208, 214, 255))
        d.ellipse((x - 3, 226, x + 1, 230), fill=GLOBE)
    return art


ORANGE_BRICK = ((236, 172, 118), (208, 136, 84), (156, 94, 64))
RUBBLE = ((222, 200, 160), (188, 162, 122), (138, 114, 90))
OCHRE = ((244, 218, 148), (224, 188, 108), (178, 140, 80))
CORNER_BRICK = ((202, 122, 90), (166, 90, 62), (116, 60, 50))
ROOF = ((222, 124, 92), (184, 84, 62), (132, 56, 50))
YELLOW_STONE = ((252, 238, 172), (234, 208, 122), (188, 152, 78))
DECK = ((226, 222, 210), (200, 194, 180), (150, 144, 138))
MAST = ((120, 160, 220), (58, 100, 168), (36, 62, 112))
FLOWERS = ((232, 84, 150), (214, 52, 60), (250, 246, 250), (176, 92, 200))
SHADE = (50, 34, 48, 84)


def shaded(art, box, colour=SHADE):
    """Darkens `box`, the shade a roof or a balcony leaves on the wall under it."""
    over = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(over).rectangle(box, fill=colour)
    art.alpha_composite(over)


def tiled(art, shape, black, mid, white):
    """Fills the polygon `shape` with farm_5's roof tiles in a new ramp of colour, outlined."""
    tiles = recoloured(Image.open(BUILDINGS / "farm_5.png").convert("RGBA").crop((8, 26, 152, 58)), black, mid, white)
    x0, y0 = min(x for x, _ in shape), min(y for _, y in shape)
    x1, y1 = max(x for x, _ in shape), max(y for _, y in shape)
    roof = Image.new("RGBA", art.size, CLEAR)
    for y in range(y0, y1 + 1, 32):
        for x in range(x0, x1 + 1, 144):
            roof.alpha_composite(tiles, (x, y)) if x < art.width and y < art.height else None
    hold = Image.new("L", art.size, 0)
    ImageDraw.Draw(hold).polygon(shape, fill=255)
    art.paste(roof, (0, 0), hold)
    ImageDraw.Draw(art).line(shape + shape[:1], fill=INK)


def window(d, x, y, wide, high, frame=(250, 248, 240), blind=0):
    """A white window with a cross bar; `blind` is how many rows of its roller blind are down."""
    d.rectangle((x - 2, y - 2, x + wide + 1, y + high + 1), fill=INK)
    d.rectangle((x - 1, y - 1, x + wide, y + high), fill=rgba(frame))
    d.rectangle((x, y, x + wide - 1, y + high - 1), fill=rgba(PANE[1]))
    d.polygon([(x, y), (x + wide // 2, y), (x, y + high // 2)], fill=L(PANE))
    d.line((x + wide // 2, y, x + wide // 2, y + high - 1), fill=rgba(frame))
    if blind:
        d.rectangle((x, y, x + wide - 1, y + blind), fill=(226, 220, 206, 255))
        for i in range(y + 1, y + blind + 1, 2):
            d.line((x, i, x + wide - 1, i), fill=(182, 174, 164, 255))
    d.rectangle((x - 3, y + high + 1, x + wide + 2, y + high + 3), fill=INK)
    d.line((x - 2, y + high + 2, x + wide + 1, y + high + 2), fill=L(CONCRETE))


def terraces():
    """Two terraced houses of orange brick under one long roof with a gable each, 192 x 136, with a chimney
    apiece and a low wall in front. Their doors are on the second and the fifth tile."""
    art, d = sheet(192, 136)
    foot = 127
    # the long roof behind the gables
    tiled(art, [(2, 64), (12, 34), (179, 34), (189, 64)], (92, 40, 42), (190, 92, 66), (238, 152, 112))
    d.rectangle((4, 62, 187, foot), fill=INK)
    bricks(art, (5, 63, 186, foot), ORANGE_BRICK, "terrace", course=3, length=7)
    for middle, side in ((48, -1), (144, 1)):
        # the chimney behind the gable
        x = middle + 20 * side
        d.rectangle((x - 7, 6, x + 7, 40), fill=INK)
        bricks(art, (x - 6, 9, x + 6, 40), ORANGE_BRICK, f"chimney{side}", course=3, length=6)
        d.rectangle((x - 8, 6, x + 8, 10), fill=INK)
        block(d, (x - 7, 7, x + 7, 9), CONCRETE)
        for pot in (x - 4, x + 2):
            d.rectangle((pot - 1, 1, pot + 3, 6), fill=INK)
            d.rectangle((pot, 2, pot + 2, 6), fill=B(ROOF))
        # the gable: its brick, then its verge of tiles
        hold = Image.new("L", art.size, 0)
        ImageDraw.Draw(hold).polygon([(middle, 20), (middle - 38, 64), (middle + 38, 64)], fill=255)
        wall = Image.new("RGBA", art.size, CLEAR)
        bricks(wall, (middle - 38, 18, middle + 38, 64), ORANGE_BRICK, f"gable{side}", course=3, length=7)
        art.paste(wall, (0, 0), hold)
        for lift, tone in ((0, INK), (1, D(ROOF)), (2, B(ROOF)), (3, B(ROOF)), (4, L(ROOF)), (5, INK)):
            d.line([(middle - 42, 66 - lift), (middle, 19 - lift), (middle + 42, 66 - lift)], fill=tone)
        window(d, middle - 6, 38, 12, 12)
        shaded(art, (middle - 36, 67, middle + 36, 69))
    d.rectangle((3, 66, 188, 68), fill=INK)
    d.line((4, 67, 187, 67), fill=L(CONCRETE))
    # the walls between neighbours
    d.line((96, 64, 96, foot), fill=INK)
    d.line((97, 69, 97, foot), fill=L(ORANGE_BRICK))
    for middle in (48, 144):
        window(d, middle - 34, 78, 16, 14, blind=5)
        window(d, middle - 7, 74, 14, 12)
        window(d, middle + 18, 78, 16, 14, blind=8 if middle > 96 else 2)
        # a small tiled porch and the door under it
        d.polygon([(middle - 17, 100), (middle - 13, 93), (middle + 13, 93), (middle + 17, 100)], fill=INK)
        d.polygon([(middle - 14, 98), (middle - 12, 94), (middle + 12, 94), (middle + 14, 98)], fill=B(ROOF))
        for x in range(middle - 11, middle + 13, 4):
            d.line((x, 94, x, 98), fill=D(ROOF))
            d.line((x + 1, 94, x + 1, 97), fill=L(ROOF))
        d.rectangle((middle - 9, 101, middle + 9, foot), fill=INK)
        door = ((150, 104, 74), (116, 74, 54), (80, 50, 42)) if middle < 96 else ((112, 156, 120), (70, 116, 88), (44, 78, 66))
        block(d, (middle - 8, 102, middle + 8, foot), door)
        for x in (middle - 6, middle + 2):
            for y in (105, 115):
                d.rectangle((x, y, x + 4, y + 7), fill=D(door))
                d.line((x, y + 7, x + 4, y + 7), fill=L(door))
        d.point((middle + 6, 114), fill=L(YELLOW))
        window(d, middle - 34, 104, 18, 12)
        window(d, middle + 17, 104, 18, 12)
    # low garden walls with red-leaved hedges over them, open at the doors
    for x0, x1 in ((0, 34), (62, 130), (158, 191)):
        rng = random.Random(x0)
        for x in range(x0 + 3, x1 - 2, 5):
            y = 119 + rng.randrange(0, 3)
            d.ellipse((x - 5, y - 4, x + 5, y + 6), fill=INK)
        for x in range(x0 + 3, x1 - 2, 5):
            y = 119 + rng.randrange(0, 3)
            d.ellipse((x - 4, y - 3, x + 4, y + 5), fill=(142, 47, 53, 255))
            d.point([(x - 2, y - 2), (x, y), (x + 2, y - 1)], fill=(206, 92, 78, 255))
            d.point([(x - 1, y + 2), (x + 2, y + 2)], fill=(98, 34, 48, 255))
        d.rectangle((x0, 124, x1, 135), fill=INK)
        bricks(art, (x0 + 1, 127, x1 - 1, 134), ORANGE_BRICK, f"wall{x0}", course=3, length=7)
        block(d, (x0 + 1, 125, x1 - 1, 127), CONCRETE)
    for x0, x1 in ((35, 61), (131, 157)):
        d.rectangle((x0, 128, x1, 135), fill=INK)
        block(d, (x0, 129, x1, 134), CONCRETE)
    return art


def town_hall():
    """The old town hall of the square, 192 x 152: two low storeys of ochre plaster between brick corners, a
    tile roof, a small curved gable in the middle and an arched porch. The door is on the fourth tile."""
    art, d = sheet(192, 152)
    foot = 143
    tiled(art, [(1, 58), (12, 24), (180, 24), (190, 58)], (84, 56, 54), (166, 112, 92), (222, 176, 148))
    for x in (30, 158):
        d.rectangle((x - 6, 12, x + 6, 32), fill=INK)
        bricks(art, (x - 5, 15, x + 5, 32), CORNER_BRICK, f"hall-chimney{x}", course=3, length=6)
        d.rectangle((x - 7, 11, x + 7, 15), fill=INK)
        block(d, (x - 6, 12, x + 6, 14), CONCRETE)
    d.rectangle((5, 58, 186, foot), fill=INK)
    d.rectangle((6, 59, 185, foot), fill=B(OCHRE))
    speckle(art, (6, 59, 185, foot), [OCHRE[0], mix(OCHRE[1], OCHRE[2], 0.5)], 0.045, "plaster")
    d.rectangle((3, 56, 188, 60), fill=INK)
    d.line((4, 57, 187, 57), fill=L(CORNER_BRICK))
    d.line((4, 58, 187, 58), fill=B(CORNER_BRICK))
    d.line((4, 59, 187, 59), fill=D(CORNER_BRICK))
    shaded(art, (6, 61, 185, 63))
    for x0, x1 in ((6, 15), (56, 63), (128, 135), (176, 185)):
        bricks(art, (x0, 61, x1, foot), CORNER_BRICK, f"pier{x0}", course=3, length=5)
        d.line((x0 - 1, 61, x0 - 1, foot), fill=D(OCHRE))
        d.line((x1 + 1, 61, x1 + 1, foot), fill=D(OCHRE))
    # the gable, with a blank panel and a ball at each shoulder
    d.polygon([(58, 58), (58, 46), (68, 42), (74, 28), (86, 20), (96, 17), (106, 20), (118, 28), (124, 42), (134, 46), (134, 58)], fill=INK)
    d.polygon([(60, 58), (60, 47), (70, 43), (76, 30), (87, 22), (96, 19), (105, 22), (116, 30), (122, 43), (132, 47), (132, 58)], fill=B(OCHRE))
    d.line([(60, 47), (70, 43), (76, 30), (87, 22), (96, 19)], fill=L(OCHRE), width=2)
    d.line([(97, 19), (105, 22), (116, 30), (122, 43), (132, 47)], fill=D(CORNER_BRICK), width=2)
    d.rectangle((86, 30, 106, 49), fill=INK)
    block(d, (87, 31, 105, 48), SANDSTONE)
    d.rectangle((90, 34, 102, 45), fill=rgba(mix(SANDSTONE[1], SANDSTONE[2], 0.4)))
    for x in (61, 131):
        d.ellipse((x - 4, 37, x + 4, 45), fill=INK)
        d.ellipse((x - 3, 38, x + 3, 44), fill=B(STONE))
        d.point((x - 1, 40), fill=L(STONE))
    # the brick band between the storeys
    d.rectangle((6, 96, 185, 102), fill=INK)
    bricks(art, (6, 97, 185, 101), CORNER_BRICK, "band", course=3, length=6)
    # upstairs: windows with iron balconies
    for x, wide in ((26, 16), (88, 16), (150, 16)):
        window(d, x, 70, wide, 22)
        d.rectangle((x - 6, 91, x + wide + 5, 95), fill=INK)
        block(d, (x - 5, 92, x + wide + 4, 94), STONE)
        d.line((x - 5, 81, x + wide + 4, 81), fill=INK)
        for bar in range(x - 5, x + wide + 5, 3):
            d.line((bar, 81, bar, 91), fill=INK)
    # downstairs: barred windows and the arched porch
    for x in (28, 148):
        window(d, x, 110, 16, 18, blind=4)
        for bar in range(x + 2, x + 16, 4):
            d.line((bar, 109, bar, 129), fill=INK)
        d.line((x - 1, 119, x + 16, 119), fill=INK)
    d.rectangle((62, 116, 130, foot), fill=INK)
    d.pieslice((62, 102, 130, 134), 180, 360, fill=INK)
    d.rectangle((66, 118, 126, foot), fill=(92, 68, 62, 255))
    d.pieslice((66, 106, 126, 132), 180, 360, fill=(92, 68, 62, 255))
    d.arc((63, 103, 129, 133), 180, 360, fill=L(CORNER_BRICK), width=2)
    for x in (63, 127):
        d.rectangle((x, 118, x + 2, foot), fill=B(CORNER_BRICK))
    d.rectangle((100, 113, 124, foot), fill=INK)
    block(d, (102, 115, 122, foot), WOOD)
    d.line((112, 115, 112, foot), fill=WOOD_INK)
    for x in (104, 114):
        d.rectangle((x, 118, x + 5, 126), fill=rgba(PANE[1]))
        d.line((x, 118, x, 126), fill=L(PANE))
        d.rectangle((x, 130, x + 5, 139), fill=D(WOOD))
    d.point([(110, 128), (114, 128)], fill=L(YELLOW))
    d.rectangle((70, 118, 94, 134), fill=INK)
    d.rectangle((71, 119, 93, 133), fill=L(CONCRETE))
    for x, y, tone in ((73, 121, FLOWERS[2]), (81, 121, YELLOW[0]), (87, 122, FLOWERS[2]), (74, 127, PANE[0]), (83, 128, FLOWERS[2])):
        d.rectangle((x, y, x + 4, y + 4), fill=rgba(tone))
        d.line((x + 1, y + 2, x + 3, y + 2), fill=D(CONCRETE))
    # a trimmed orange tree in a pot at each side of the porch, a plinth and its step
    d.rectangle((3, 144, 188, 151), fill=INK)
    for x in range(4, 188, 12):
        block(d, (x, 145, min(x + 11, 187), 150), STONE)
    for x in (54, 138):
        d.rectangle((x - 6, 134, x + 6, 146), fill=INK)
        block(d, (x - 5, 135, x + 5, 145), ROOF)
        d.rectangle((x - 1, 124, x + 1, 134), fill=D(WOOD))
        d.ellipse((x - 9, 106, x + 9, 126), fill=INK)
        d.ellipse((x - 8, 107, x + 8, 125), fill=(58, 118, 60, 255))
        d.ellipse((x - 8, 107, x + 5, 121), fill=(96, 170, 74, 255))
        d.ellipse((x - 6, 109, x, 114), fill=(150, 210, 100, 255))
        d.point([(x - 4, 117), (x + 3, 112), (x + 1, 120)], fill=(250, 170, 60, 255))
    d.rectangle((96, 146, 128, 151), fill=INK)
    block(d, (97, 147, 127, 150), SANDSTONE)
    return art


def parish():
    """The parish church, 224 x 184: a tall flat front of rubble between bands of brick under a low gable, one
    round window over one round-arched orange door, and to the right a chapel with a small slate dome. The
    door is on the fourth tile."""
    art, d = sheet(224, 184)
    foot = 171
    # the chapel behind, its dome of slate and its lantern
    d.rectangle((168, 100, 219, foot), fill=INK)
    bricks(art, (169, 102, 218, foot), CORNER_BRICK, "chapel", course=3, length=7)
    ashlar(art, (180, 112, 212, foot), RUBBLE, "chapel", 7)
    cornice(d, 169, 218, 97)
    slit(d, 192, 122, 7, 20)
    d.rectangle((187, 44, 201, 58), fill=INK)
    block(d, (188, 45, 200, 58), STONE)
    d.rectangle((192, 47, 196, 56), fill=DEEP)
    slate = ((140, 150, 172), (98, 108, 132), (66, 72, 96))
    spun(art, 194, [(35, 1), (39, 5), (44, 9)], slate)
    spun(art, 194, [(57, 8), (62, 15), (70, 21), (80, 25), (96, 26)], slate)
    vane(d, 194, 18, 35, 2)
    # a lower nave wall to the left
    d.rectangle((4, 110, 50, foot), fill=INK)
    bricks(art, (5, 112, 50, foot), CORNER_BRICK, "nave", course=3, length=7)
    ashlar(art, (10, 122, 44, foot), RUBBLE, "nave", 7)
    tiled(art, [(1, 111), (10, 88), (52, 88), (52, 111)], (84, 50, 48), (176, 112, 82), (232, 178, 136))
    slit(d, 24, 130, 7, 20)
    # the front
    x0, x1, mid = 50, 174, 112
    shape = [(x0, foot), (x0, 44), (mid, 24), (x1, 44), (x1, foot)]
    d.polygon([(x0 - 1, foot), (x0 - 1, 43), (mid, 22), (x1 + 1, 43), (x1 + 1, foot)], fill=INK)
    front = Image.new("RGBA", art.size, CLEAR)
    bricks(front, (x0, 22, x1, foot), ((222, 160, 122), (194, 128, 94), (144, 88, 72)), "front", course=3, length=7)
    for y in (52, 78, 104, 130, 156):
        for left, right in ((62, 86), (92, 132), (138, 162)):
            ashlar(front, (left, y, right, min(y + 19, foot)), RUBBLE, f"rubble{left}{y}", 6)
            speckle(front, (left, y, right, min(y + 19, foot)), [(166, 116, 82), (150, 140, 128), (232, 214, 178)], 0.10, f"stones{left}{y}")
    hold = Image.new("L", art.size, 0)
    ImageDraw.Draw(hold).polygon(shape, fill=255)
    art.paste(front, (0, 0), hold)
    # its eaves: a row of brick teeth under a thin line of tiles
    for lift, tone in ((-4, D(CORNER_BRICK)), (0, INK), (1, D(ROOF)), (2, B(ROOF)), (3, L(ROOF)), (4, INK)):
        d.line([(x0 - 5, 46 - lift), (mid, 24 - lift), (x1 + 5, 46 - lift)], fill=tone)
    d.line((mid, 6, mid, 20), fill=INK, width=2)
    d.line((mid - 4, 11, mid + 5, 11), fill=INK, width=2)
    # the round window
    d.ellipse((mid - 16, 56, mid + 16, 88), fill=INK)
    d.ellipse((mid - 15, 57, mid + 15, 87), fill=B(CORNER_BRICK))
    for i in range(0, 360, 24):
        a = math.radians(i)
        d.line((round(mid + 11 * math.cos(a)), round(72 + 11 * math.sin(a)), round(mid + 15 * math.cos(a)), round(72 + 15 * math.sin(a))), fill=D(CORNER_BRICK))
    d.ellipse((mid - 11, 61, mid + 11, 83), fill=INK)
    d.ellipse((mid - 10, 62, mid + 10, 82), fill=rgba(PANE[1]))
    d.pieslice((mid - 10, 62, mid + 10, 82), 180, 270, fill=L(PANE))
    d.line((mid, 62, mid, 82), fill=INK)
    d.line((mid - 10, 72, mid + 10, 72), fill=INK)
    # the door: orange planks under a fan of brick
    d.pieslice((mid - 23, 112, mid + 23, 158), 180, 360, fill=INK)
    d.rectangle((mid - 23, 135, mid + 23, foot), fill=INK)
    d.pieslice((mid - 22, 113, mid + 22, 157), 180, 360, fill=B(SANDSTONE))
    d.rectangle((mid - 22, 135, mid + 22, foot), fill=B(SANDSTONE))
    for i in range(180, 361, 15):
        a = math.radians(i)
        d.line((round(mid + 16 * math.cos(a)), round(135 + 16 * math.sin(a)), round(mid + 21 * math.cos(a)), round(135 + 21 * math.sin(a))), fill=D(SANDSTONE))
    planks = ((244, 172, 96), (212, 126, 58), (156, 82, 44))
    d.pieslice((mid - 17, 118, mid + 17, 152), 180, 360, fill=INK)
    d.rectangle((mid - 17, 135, mid + 17, foot), fill=INK)
    d.pieslice((mid - 15, 120, mid + 15, 150), 180, 360, fill=B(planks))
    d.rectangle((mid - 15, 135, mid + 15, foot), fill=B(planks))
    for x in range(mid - 11, mid + 15, 5):
        d.line((x, 126, x, foot), fill=D(planks))
        d.line((x + 1, 128, x + 1, foot), fill=L(planks))
    d.line((mid - 15, 135, mid + 15, 135), fill=D(planks))
    d.line((mid, 120, mid, foot), fill=WOOD_INK)
    d.point([(mid - 3, 152), (mid + 3, 152)], fill=INK)
    # the plinth and the step
    d.rectangle((0, 172, 223, 183), fill=INK)
    for x in range(1, 223, 12):
        block(d, (x, 173, min(x + 11, 222), 182), STONE)
    d.rectangle((mid - 26, 174, mid + 26, 183), fill=INK)
    block(d, (mid - 25, 175, mid + 25, 182), SANDSTONE)
    return art


def pier():
    """One square concrete pier of the viaduct, two tiles tall, its head wider than its shaft, 32 x 72."""
    art, d = sheet(32, 72)
    d.polygon([(0, 0), (31, 0), (31, 9), (26, 16), (5, 16), (0, 9)], fill=INK)
    d.polygon([(1, 0), (30, 0), (30, 8), (25, 15), (6, 15), (1, 8)], fill=B(DECK))
    d.line((1, 0, 1, 8), fill=L(DECK))
    d.rectangle((5, 15, 26, 67), fill=INK)
    d.rectangle((6, 15, 25, 66), fill=B(DECK))
    d.rectangle((6, 15, 9, 66), fill=L(DECK))
    d.rectangle((20, 15, 25, 66), fill=D(DECK))
    for y in (31, 47):
        d.line((6, y, 25, y), fill=D(DECK))
    speckle(art, (6, 15, 25, 66), [DECK[2], DECK[0]], 0.05, "pier")
    for x, high in ((12, 8), (16, 13), (18, 6)):
        d.line((x, 17, x, 17 + high), fill=rgba(mix(DECK[1], DECK[2], 0.7)))
    d.rectangle((2, 65, 29, 71), fill=INK)
    block(d, (3, 66, 28, 70), STONE)
    return art


def viaduct():
    """One span of the high-speed viaduct, seven tiles wide so that it repeats from pier to pier, 224 x 96: thin
    blue masts with their wires, the rail, the long flat face of concrete and the shade it leaves."""
    art, d = sheet(224, 96)
    over = 112
    # the ballast and the far rail, seen from a little above
    d.rectangle((0, 40, 223, 52), fill=INK)
    d.rectangle((0, 41, 223, 51), fill=(140, 130, 128, 255))
    speckle(art, (0, 41, 223, 51), [(172, 162, 156), (104, 96, 100)], 0.4, "ballast")
    for x in range(2, 224, 8):
        d.rectangle((x, 43, x + 3, 50), fill=B(DECK))
    for y in (44, 48):
        d.line((0, y, 223, y), fill=(208, 214, 224, 255))
        d.line((0, y + 1, 223, y + 1), fill=D(IRON))
    # the face of the deck: a railing, a bright lip and a tall plain side
    d.rectangle((0, 52, 223, 80), fill=INK)
    d.rectangle((0, 53, 223, 56), fill=L(DECK))
    d.line((0, 57, 223, 57), fill=D(DECK))
    d.rectangle((0, 58, 223, 74), fill=B(DECK))
    d.rectangle((0, 75, 223, 79), fill=D(DECK))
    speckle(art, (0, 58, 223, 74), [DECK[0], mix(DECK[1], DECK[2], 0.5)], 0.05, "deck")
    rng = random.Random("streaks")
    for _ in range(26):
        x, y = rng.randrange(224), 58
        d.line((x, y, x, y + rng.randrange(3, 13)), fill=rgba(mix(DECK[1], DECK[2], 0.45)))
    for x in (0, 56, 112, 168):
        d.line((x, 58, x, 79), fill=D(DECK))
        d.line((x + 1, 58, x + 1, 74), fill=L(DECK))
    d.line((0, 36, 223, 36), fill=L(IRON))
    d.line((0, 41, 223, 41), fill=D(IRON))
    for x in range(0, 224, 14):
        d.line((x, 36, x, 52), fill=B(IRON))
    # the masts and the wires, which sag between them
    for x in range(224):
        away = abs((x - over + 112) % 224 - 112) / 112
        d.point((x, round(6 + 9 * away ** 0.5)), fill=(70, 74, 96, 255))
        d.point((x, 20), fill=(70, 74, 96, 255))
        if x % 28 == 0:
            d.line((x, round(6 + 9 * away ** 0.5), x, 20), fill=(70, 74, 96, 190))
    d.rectangle((over - 2, 0, over + 3, 52), fill=INK)
    d.rectangle((over - 1, 1, over + 2, 51), fill=B(MAST))
    d.line((over - 1, 1, over - 1, 51), fill=L(MAST))
    d.line((over + 2, 1, over + 2, 51), fill=D(MAST))
    d.rectangle((over - 14, 4, over + 2, 7), fill=INK)
    d.line((over - 13, 5, over + 1, 5), fill=L(MAST))
    d.line((over - 13, 6, over + 1, 6), fill=B(MAST))
    # the shade under it
    for y in range(81, 96):
        d.line((0, y, 223, y), fill=(36, 34, 58, 104 - (y - 81) * 6))
    return art


def fountain():
    """The fountain of the square, 64 x 74: three tiers of yellow stone in a wide low basin, its water falling
    from cup to cup, and a bed of flowers at its foot."""
    art, d = sheet(64, 74)
    cx, m = 32, YELLOW_STONE
    d.ellipse((1, 40, 62, 60), fill=B(m))
    d.rectangle((1, 50, 62, 54), fill=B(m))
    d.ellipse((1, 44, 62, 66), fill=B(m))
    d.pieslice((1, 44, 62, 66), 330, 60, fill=D(m))
    d.ellipse((1, 38, 62, 57), fill=L(m))
    d.ellipse((5, 41, 58, 55), fill=INK)
    d.ellipse((6, 42, 57, 55), fill=rgba(PANE[0]))
    d.arc((9, 44, 50, 54), 100, 250, fill=(226, 244, 252, 255))
    # the stem and its two cups
    for x0, x1, y0, y1 in ((25, 39, 33, 49), (28, 36, 15, 28), (30, 34, 4, 10)):
        d.rectangle((x0, y0, x1, y1), fill=B(m))
        d.rectangle((x0, y0, x0 + 1, y1), fill=L(m))
        d.rectangle((x1 - 2, y0, x1, y1), fill=D(m))
    for y in (18, 22, 40):
        d.line((26 if y > 30 else 28, y, 38 if y > 30 else 36, y), fill=D(m))
    for half, y in ((18, 26), (11, 9)):
        d.pieslice((cx - half, y - 6, cx + half, y + 9), 0, 180, fill=B(m))
        d.pieslice((cx, y - 6, cx + half, y + 9), 0, 90, fill=D(m))
        d.ellipse((cx - half, y - 1, cx + half, y + 4), fill=L(m))
        d.ellipse((cx - half + 3, y, cx + half - 3, y + 3), fill=rgba(PANE[0]))
    d.ellipse((29, 0, 35, 6), fill=L(m))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    water = (232, 246, 252, 255)
    for half, y0, y1 in ((11, 12, 26), (18, 30, 48)):
        for side in (-1, 1):
            for i, x in enumerate((half - 1, half + 1)):
                for y in range(y0 + i, y1 + i):
                    if (y + i) % 4:
                        d.point((cx + side * x, y), fill=water if y % 3 else rgba(PANE[0]))
    d.point([(16, 48), (48, 48), (20, 50), (44, 50), (32, 52)], fill=water)
    # the bed of flowers in front, inside a low kerb
    bed = Image.new("RGBA", art.size, CLEAR)
    b = ImageDraw.Draw(bed)
    b.chord((3, 48, 60, 72), 10, 170, fill=(58, 118, 60, 255))
    rng = random.Random("flowers")
    for _ in range(90):
        x, y = rng.randrange(4, 60), rng.randrange(60, 71)
        if bed.getpixel((x, y))[3]:
            b.point((x, y), fill=rgba(rng.choice(FLOWERS)))
            b.point((x + 1, y), fill=rgba(rng.choice(FLOWERS))) if rng.random() < 0.6 and bed.getpixel((min(x + 1, 63), y))[3] else None
    b.arc((3, 48, 60, 72), 10, 170, fill=D(STONE))
    art.alpha_composite(outlined(bed))
    return art


def red_step():
    """One tile of the cathedral's red flight of steps: four treads, worn at the edges."""
    art, d = sheet(32, 32)
    steps(d, (0, 0, 31, 31), 8)
    for y in (1, 9, 17, 25):
        d.line((0, y, 31, y), fill=rgba(mix(STEP[0], STEP[1], 0.5)))
        d.line((0, y + 5, 31, y + 5), fill=rgba(mix(STEP[1], STEP[2], 0.45)))
    speckle(art, (0, 0, 31, 31), [mix(STEP[0], STEP[1], 0.4), mix(STEP[1], STEP[2], 0.4)], 0.05, "tread")
    return art


def bus_shelter():
    """A bus shelter: a red arched frame with glass between its ribs and a bench inside, 64 x 66."""
    art, d = sheet(64, 66)
    red = ((236, 104, 86), (192, 54, 46), (128, 36, 44))
    d.rounded_rectangle((4, 4, 59, 80), 16, fill=D(red))
    d.rounded_rectangle((7, 8, 56, 80), 12, fill=rgba(mix(PANE[0], (255, 255, 255), 0.35)))
    d.polygon([(12, 14), (24, 10), (10, 44), (10, 30)], fill=(236, 248, 252, 255))
    d.rectangle((0, 62, 63, 65), fill=CLEAR)
    for x in (4, 21, 40, 57):
        d.rectangle((x, 20 if x in (4, 57) else 9, x + 2, 61), fill=B(red))
        d.line((x, 20 if x in (4, 57) else 9, x, 61), fill=L(red))
    d.rounded_rectangle((4, 4, 59, 34), 16, outline=B(red), width=3)
    d.rectangle((7, 22, 56, 40), fill=rgba(mix(PANE[0], (255, 255, 255), 0.35)))
    for x in (21, 40):
        d.rectangle((x, 9, x + 2, 61), fill=B(red))
        d.line((x, 9, x, 61), fill=L(red))
    d.line((14, 5, 46, 5), fill=L(red))
    d.rectangle((4, 24, 6, 61), fill=B(red))
    d.line((4, 24, 4, 61), fill=L(red))
    d.rectangle((57, 24, 59, 61), fill=D(red))
    # a timetable with nothing one can read, and the bench
    d.rectangle((27, 17, 36, 31), fill=INK)
    d.rectangle((28, 18, 35, 30), fill=(250, 248, 236, 255))
    for y in (20, 23, 26, 28):
        d.line((29, y, 34 - y % 3, y), fill=rgba(PANE[1]))
    block(d, (10, 45, 53, 49), WOOD)
    d.rectangle((10, 50, 53, 51), fill=INK)
    for x in (13, 49):
        d.rectangle((x, 50, x + 1, 60), fill=INK)
    d.rectangle((2, 60, 61, 63), fill=B(STONE))
    d.line((2, 60, 61, 60), fill=L(STONE))
    return outlined(art)


def car(m):
    """A small parked car seen from its side, no make and no plate, 64 x 42, painted in the tones of `m`."""
    art, d = sheet(64, 42)
    d.polygon([(4, 34), (3, 24), (6, 20), (16, 17), (23, 7), (43, 7), (52, 17), (59, 20), (61, 25), (60, 34)], fill=B(m))
    d.line([(16, 17), (23, 7), (43, 7)], fill=L(m))
    d.line([(5, 21), (16, 18), (52, 18), (58, 21)], fill=L(m))
    d.rectangle((4, 30, 60, 34), fill=D(m))
    d.polygon([(19, 17), (25, 10), (32, 10), (32, 17)], fill=rgba(PANE[1]))
    d.polygon([(35, 10), (42, 10), (48, 17), (35, 17)], fill=rgba(PANE[1]))
    d.line([(21, 16), (26, 10)], fill=L(PANE))
    d.line([(37, 16), (39, 10)], fill=L(PANE))
    d.line((33, 9, 33, 30), fill=D(m))
    d.line((36, 21, 39, 21), fill=D(m))
    d.line((23, 21, 26, 21), fill=D(m))
    d.rectangle((3, 24, 5, 27), fill=(255, 236, 160, 255))
    d.rectangle((58, 23, 60, 26), fill=(206, 60, 56, 255))
    d.rectangle((2, 31, 61, 33), fill=B(IRON))
    d.line((2, 31, 61, 31), fill=L(IRON))
    for x in (16, 48):
        d.ellipse((x - 7, 26, x + 7, 39), fill=INK)
        d.ellipse((x - 4, 29, x + 4, 37), fill=(196, 200, 210, 255))
        d.ellipse((x - 2, 31, x + 2, 35), fill=B(IRON))
        d.point((x - 2, 30), fill=GLOBE)
    ground = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(ground).ellipse((1, 33, 63, 41), fill=(36, 34, 58, 96))
    ground.alpha_composite(outlined(art))
    return ground


def weir():
    """The low weir of the lagoon, 160 x 44: a wall of old concrete with water sliding over it into foam."""
    art, d = sheet(160, 44)
    rng = random.Random("weir")
    d.rectangle((0, 4, 159, 34), fill=INK)
    ashlar(art, (1, 5, 158, 33), STONE, "weir", 8)
    d.rectangle((16, 0, 143, 32), fill=rgba(PANE[1]))
    for x in range(16, 144):
        tone = rng.choice(((178, 220, 240), (134, 190, 226), (228, 244, 250), (104, 164, 214)))
        top = rng.randrange(3, 9)
        d.line((x, top, x, 32), fill=rgba(tone))
    d.rectangle((16, 0, 143, 3), fill=(112, 176, 226, 255))
    d.line((16, 4, 143, 4), fill=(236, 248, 252, 255))
    for x0 in (0, 144):
        d.rectangle((x0, 0, x0 + 15, 36), fill=INK)
        block(d, (x0 + 1, 1, x0 + 14, 35), CONCRETE)
        d.line((x0 + 2, 8, x0 + 13, 8), fill=D(CONCRETE))
        speckle(art, (x0 + 1, 9, x0 + 14, 34), [(104, 140, 92), CONCRETE[2]], 0.12, f"moss{x0}")
    for i in range(34):
        x, y, r = rng.randrange(18, 142), rng.randrange(31, 38), rng.randrange(3, 6)
        d.ellipse((x - r, y - r // 2, x + r, y + r // 2 + 1), fill=rng.choice(((236, 248, 252, 255), (206, 232, 244, 255), (250, 254, 255, 255))))
    return art


def footbridge_side():
    """The near side of the footbridge over the Jarama, four tiles wide: a thin rail over a girder of rusty
    steel, and its shade on the water, 128 x 44."""
    art, d = sheet(128, 44)
    rust = ((206, 132, 92), (158, 88, 62), (104, 56, 50))
    d.rectangle((0, 14, 127, 30), fill=INK)
    d.rectangle((0, 15, 127, 17), fill=L(rust))
    d.rectangle((0, 18, 127, 26), fill=B(rust))
    d.rectangle((0, 27, 127, 29), fill=D(rust))
    speckle(art, (0, 18, 127, 26), [rust[0], rust[2], (184, 108, 66)], 0.10, "rust")
    for x in range(0, 128, 16):
        d.line((x, 18, x, 26), fill=D(rust))
        d.line((x + 1, 18, x + 1, 26), fill=L(rust))
        d.point([(x + 4, 20), (x + 12, 20), (x + 4, 24), (x + 12, 24)], fill=INK)
        d.rectangle((x, 1, x + 2, 14), fill=INK)
        d.line((x + 1, 2, x + 1, 14), fill=L(rust))
    for y in (1, 6, 10):
        d.line((0, y, 127, y), fill=INK if y > 1 else B(rust))
    d.line((0, 0, 127, 0), fill=INK)
    d.line((0, 2, 127, 2), fill=INK)
    for y in range(31, 44):
        d.line((0, y, 127, y), fill=(26, 40, 88, 110 - (y - 31) * 8))
    return art


def millstone():
    """An old millstone leaning on two oil jars, 40 x 42."""
    art, d = sheet(40, 42)
    clay = ((232, 164, 112), (196, 116, 74), (142, 76, 56))
    for x in (8, 32):
        d.ellipse((x - 6, 18, x + 6, 38), fill=D(clay))
        d.ellipse((x - 6, 18, x + 3, 37), fill=B(clay))
        d.line((x - 4, 23, x - 4, 31), fill=L(clay))
        d.rectangle((x - 3, 14, x + 3, 19), fill=B(clay))
        d.line((x - 4, 13, x + 4, 13), fill=L(clay))
    d.ellipse((6, 6, 35, 37), fill=D(STONE))
    d.ellipse((4, 6, 32, 37), fill=B(STONE))
    d.arc((4, 6, 32, 37), 150, 300, fill=L(STONE), width=2)
    for i in range(0, 360, 30):
        a = math.radians(i)
        d.line((round(18 + 6 * math.cos(a)), round(21 + 7 * math.sin(a)), round(18 + 12 * math.cos(a)), round(21 + 13 * math.sin(a))), fill=D(STONE))
    d.ellipse((14, 17, 22, 26), fill=INK)
    d.ellipse((15, 18, 21, 25), fill=DEEP)
    speckle(art, (5, 7, 32, 36), [STONE[0], STONE[2]], 0.08, "millstone")
    art = outlined(art)
    ground = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(ground).ellipse((1, 33, 39, 41), fill=(36, 34, 58, 90))
    ground.alpha_composite(art)
    return ground


CAR_RED = ((240, 120, 100), (204, 62, 56), (142, 40, 50))
CAR_WHITE = ((255, 255, 250), (226, 228, 230), (168, 172, 186))

PICTURES = {
    "buildings/catedral_9.png": cathedral,
    "buildings/adosados_6.png": terraces,
    "buildings/consistorio_6.png": town_hall,
    "buildings/parroquia_7.png": parish,
    "buildings/pilar_1.png": pier,
    "buildings/viaducto.png": viaduct,
    "objects/fuente_amarilla.png": fountain,
    "objects/escalones_rojos.png": red_step,
    "objects/parada_bus.png": bus_shelter,
    "objects/coche_rojo.png": lambda: car(CAR_RED),
    "objects/coche_blanco.png": lambda: car(CAR_WHITE),
    "objects/azud.png": weir,
    "buildings/pasarela.png": footbridge_side,
    "objects/muela.png": millstone,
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
