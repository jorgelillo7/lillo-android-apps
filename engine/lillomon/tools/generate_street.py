"""Draws what several places share: motorway bridges, station canopies, umbrella pines and a tractor, on the pixel
of the world and in its colours (assets/buildings/, assets/objects/). Needs Pillow.

    python tools/generate_street.py [name ...]
"""

import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_meco import METAL  # noqa: E402
from kit import (ASSETS, CLEAR, INK, IRON, RED, YELLOW, B, D, L, block, grounded, outlined,  # noqa: E402
                 sheet, speckle)

CONCRETE = ((222, 216, 202), (192, 186, 174), (148, 142, 136))
ASPHALT = ((108, 112, 132), (90, 94, 116), (72, 76, 98))
PAINT = (232, 232, 222, 255)
GLASS = ((178, 220, 240), (104, 156, 196), (62, 98, 144))
LORRY = ((250, 250, 246), (222, 224, 226), (176, 180, 192))
GREEN = ((112, 168, 92), (72, 128, 72), (44, 88, 60))
SHADE = (28, 24, 52, 70)
ROAD_SHADE = (62, 64, 88, 255)


def asphalt(art, box, seed):
    ImageDraw.Draw(art).rectangle(box, fill=B(ASPHALT))
    speckle(art, box, [ASPHALT[0], ASPHALT[2]], 0.05, seed)


def rail(d, x0, y0, x1, y1):
    """A steel crash rail along a carriageway: a lit band on posts."""
    d.rectangle((x0, y0, x1, y1), fill=INK)
    if x1 - x0 > y1 - y0:
        d.line((x0, y0 + 1, x1, y0 + 1), fill=L(METAL))
        d.line((x0, y0 + 2, x1, y0 + 2), fill=B(METAL))
        for x in range(x0 + 6, x1, 16):
            d.rectangle((x, y0 + 1, x + 1, y1), fill=D(METAL))
    else:
        d.line((x0 + 1, y0, x0 + 1, y1), fill=L(METAL))
        d.line((x0 + 2, y0, x0 + 2, y1), fill=B(METAL))
        for y in range(y0 + 6, y1, 16):
            d.rectangle((x0 + 1, y, x1, y + 1), fill=D(METAL))


def car_along(art, x, y, m, south):
    """A car seen from above and a little behind, going down the picture or up it, 22 x 38."""
    d = ImageDraw.Draw(art)
    d.rectangle((x + 3, y + 5, x + 24, y + 40), fill=ROAD_SHADE)
    d.rounded_rectangle((x, y, x + 21, y + 37), 4, fill=INK)
    d.rounded_rectangle((x + 1, y + 1, x + 20, y + 36), 3, fill=B(m))
    d.line((x + 1, y + 5, x + 1, y + 33), fill=L(m))
    d.line((x + 2, y + 3, x + 2, y + 34), fill=L(m))
    d.line((x + 20, y + 5, x + 20, y + 33), fill=D(m))
    front, back = ((23, 30), (4, 8)) if south else ((7, 12), (25, 31))
    for y0, y1 in (front, back):
        d.rectangle((x + 3, y + y0, x + 18, y + y1), fill=B(GLASS))
        d.line((x + 3, y + y0, x + 18, y + y0), fill=L(GLASS))
        d.line((x + 3, y + y1, x + 18, y + y1), fill=D(GLASS))
    d.rectangle((x + 4, y + 13, x + 17, y + 21), fill=L(m))
    lamp = (255, 240, 170, 255) if south else B(RED)
    for lx in (x + 2, x + 16):
        d.rectangle((lx, y + 34, lx + 3, y + 35), fill=lamp)


def lorry_along(art, x, y, m, south):
    """A box lorry seen from above and a little behind, 28 x 78, nothing written on it."""
    d = ImageDraw.Draw(art)
    d.rectangle((x + 4, y + 6, x + 32, y + 80), fill=ROAD_SHADE)
    box, cab = ((0, 56), (58, 77)) if south else ((20, 77), (0, 18))
    d.rectangle((x + 1, y + cab[0], x + 26, y + cab[1]), fill=INK)
    d.rectangle((x + 2, y + cab[0] + 1, x + 25, y + cab[1] - 1), fill=B(m))
    d.line((x + 2, y + cab[0] + 1, x + 2, y + cab[1] - 1), fill=L(m))
    pane = (cab[1] - 9, cab[1] - 4) if south else (cab[0] + 3, cab[0] + 7)
    d.rectangle((x + 4, y + pane[0], x + 23, y + pane[1]), fill=B(GLASS))
    d.line((x + 4, y + pane[0], x + 23, y + pane[0]), fill=L(GLASS))
    d.rectangle((x, y + box[0], x + 27, y + box[1]), fill=INK)
    d.rectangle((x + 1, y + box[0] + 1, x + 26, y + box[1] - 1), fill=B(LORRY))
    d.rectangle((x + 1, y + box[0] + 1, x + 3, y + box[1] - 1), fill=L(LORRY))
    d.rectangle((x + 24, y + box[0] + 1, x + 26, y + box[1] - 1), fill=D(LORRY))
    for row in range(y + box[0] + 9, y + box[1] - 4, 9):
        d.line((x + 4, row, x + 23, row), fill=D(LORRY))
    if not south:
        d.rectangle((x + 1, y + 66, x + 26, y + 76), fill=D(LORRY))
        d.line((x + 13, y + 66, x + 13, y + 76), fill=INK)
        for lx in (x + 2, x + 22):
            d.rectangle((lx, y + 74, lx + 3, y + 75), fill=B(RED))


def bridge_along():
    """A motorway going up the picture, two lanes each way: it joins itself from top to bottom, and is hung over
    the road it crosses; its shade falls on the ground to its right, 140 x 320."""
    art, d = sheet(140, 320)
    d.rectangle((128, 0, 139, 319), fill=SHADE)
    d.rectangle((0, 0, 127, 319), fill=INK)
    for x0, x1 in ((1, 8), (119, 126)):
        d.rectangle((x0, 0, x1, 319), fill=B(CONCRETE))
        d.line((x0, 0, x0, 319), fill=L(CONCRETE))
        d.line((x0 + 1, 0, x0 + 1, 319), fill=L(CONCRETE))
        d.line((x1, 0, x1, 319), fill=D(CONCRETE))
        for y in range(0, 320, 40):
            d.line((x0, y, x1, y), fill=D(CONCRETE))
    asphalt(art, (9, 0, 60, 319), "south lanes")
    asphalt(art, (67, 0, 118, 319), "north lanes")
    rail(d, 8, 0, 11, 319)
    rail(d, 116, 0, 119, 319)
    d.rectangle((61, 0, 66, 319), fill=B(CONCRETE))
    d.line((61, 0, 61, 319), fill=L(CONCRETE))
    d.line((66, 0, 66, 319), fill=D(CONCRETE))
    rail(d, 62, 0, 65, 319)
    for x in (14, 57, 70, 113):
        d.line((x, 0, x, 319), fill=PAINT)
    for x in (35, 91):
        for y in range(6, 320, 32):
            d.rectangle((x, y, x + 1, y + 15), fill=PAINT)
    car_along(art, 37, 36, ((240, 120, 96), (206, 72, 62), (150, 44, 52)), True)
    lorry_along(art, 87 - 14, 96, ((120, 168, 214), (72, 118, 176), (46, 78, 128)), False)
    car_along(art, 15, 214, ((248, 240, 220), (222, 210, 186), (170, 156, 140)), True)
    car_along(art, 94, 250, ((250, 214, 110), (232, 178, 62), (178, 124, 44)), False)
    return art


def car_across(art, x, y, m, right):
    """A car seen from the side and a little above, 44 x 24."""
    d = ImageDraw.Draw(art)
    d.rectangle((x + 2, y + 21, x + 45, y + 25), fill=ROAD_SHADE)
    d.polygon([(x + 9, y + 9), (x + 14, y), (x + 32, y), (x + 38, y + 9)], fill=INK)
    d.polygon([(x + 11, y + 9), (x + 15, y + 1), (x + 31, y + 1), (x + 36, y + 9)], fill=B(GLASS))
    d.line((x + 15, y + 1, x + 31, y + 1), fill=L(m))
    d.line((x + 23, y + 1, x + 23, y + 9), fill=INK)
    d.rounded_rectangle((x, y + 8, x + 43, y + 20), 3, fill=INK)
    d.rounded_rectangle((x + 1, y + 9, x + 42, y + 19), 2, fill=B(m))
    d.line((x + 3, y + 9, x + 40, y + 9), fill=L(m))
    d.line((x + 2, y + 18, x + 41, y + 18), fill=D(m))
    for wx in (x + 6, x + 29):
        d.ellipse((wx, y + 14, wx + 9, y + 23), fill=INK)
        d.ellipse((wx + 3, y + 17, wx + 6, y + 20), fill=B(METAL))
    d.rectangle((x + (40 if right else 1), y + 11, x + (42 if right else 3), y + 13), fill=(255, 240, 170, 255))


def lorry_across(art, x, y, m, right):
    """A box lorry seen from the side, 88 x 40, nothing written on it."""
    im = Image.new("RGBA", (92, 44), CLEAR)
    d = ImageDraw.Draw(im)
    d.rectangle((3, 36, 90, 42), fill=SHADE)
    d.rectangle((0, 0, 62, 34), fill=INK)
    d.rectangle((1, 1, 61, 5), fill=L(LORRY))
    d.rectangle((1, 6, 61, 31), fill=B(LORRY))
    d.line((1, 32, 61, 32), fill=D(LORRY))
    for fx in range(10, 60, 10):
        d.line((fx, 7, fx, 31), fill=D(LORRY))
    d.rounded_rectangle((63, 8, 87, 34), 3, fill=INK)
    d.rounded_rectangle((64, 9, 86, 33), 2, fill=B(m))
    d.line((66, 9, 84, 9), fill=L(m))
    d.rectangle((75, 13, 85, 21), fill=B(GLASS))
    d.line((75, 13, 85, 13), fill=L(GLASS))
    d.rectangle((84, 26, 86, 28), fill=(255, 240, 170, 255))
    for wx in (6, 18, 48, 72):
        d.ellipse((wx, 29, wx + 11, 40), fill=INK)
        d.ellipse((wx + 4, 33, wx + 7, 36), fill=B(METAL))
    art.alpha_composite(im if right else im.transpose(Image.FLIP_LEFT_RIGHT), (x, y))


def motorway_across():
    """A motorway going across the picture on its bank, two lanes each way, with a concrete wall to the near side: it
    joins itself from side to side, 448 x 160."""
    art, d = sheet(448, 160)
    d.rectangle((0, 0, 447, 119), fill=INK)
    d.rectangle((0, 1, 447, 6), fill=B(CONCRETE))
    d.line((0, 1, 447, 1), fill=L(CONCRETE))
    asphalt(art, (0, 7, 447, 54), "far lanes")
    d.rectangle((0, 55, 447, 60), fill=B(CONCRETE))
    d.line((0, 55, 447, 55), fill=L(CONCRETE))
    asphalt(art, (0, 61, 447, 108), "near lanes")
    for y in (10, 51, 64, 105):
        d.line((0, y, 447, y), fill=PAINT)
    for y in (30, 84):
        for x in range(8, 448, 32):
            d.rectangle((x, y, x + 15, y + 1), fill=PAINT)
    rail(d, 0, 56, 447, 60)
    lorry_across(art, 30, 8, ((120, 168, 214), (72, 118, 176), (46, 78, 128)), False)
    car_across(art, 206, 25, ((248, 240, 220), (222, 210, 186), (170, 156, 140)), False)
    car_across(art, 372, 8, ((150, 200, 150), (92, 152, 108), (56, 104, 80)), False)
    car_across(art, 128, 64, ((240, 120, 96), (206, 72, 62), (150, 44, 52)), True)
    lorry_across(art, 262, 62, ((250, 190, 100), (228, 146, 58), (170, 96, 44)), True)
    car_across(art, 8, 80, ((250, 214, 110), (232, 178, 62), (178, 124, 44)), True)
    rail(d, 0, 108, 447, 112)
    # the near side: a capping beam, then the wall that holds the bank up
    d.rectangle((0, 113, 447, 120), fill=B(CONCRETE))
    d.rectangle((0, 113, 447, 114), fill=L(CONCRETE))
    d.line((0, 121, 447, 121), fill=INK)
    d.rectangle((0, 122, 447, 158), fill=B(CONCRETE))
    d.rectangle((0, 122, 447, 126), fill=D(CONCRETE))
    speckle(art, (0, 127, 447, 158), [CONCRETE[0], CONCRETE[2]], 0.03, "bank wall")
    for x in range(0, 448, 32):
        d.line((x, 127, x, 158), fill=D(CONCRETE))
        d.line((x + 1, 127, x + 1, 158), fill=L(CONCRETE))
    for y in (138, 149):
        d.line((0, y, 447, y), fill=D(CONCRETE))
    d.line((0, 159, 447, 159), fill=INK)
    return art


def underpass():
    """The mouth of the road that goes under such a motorway: two stout piers and the dark between them, laid over
    its wall, 128 x 40."""
    art, d = sheet(128, 40)
    d.rectangle((0, 0, 127, 39), fill=INK)
    for x in (1, 105):
        for y in range(0, 40, 10):
            block(d, (x, y, x + 21, min(y + 9, 38)), CONCRETE)
    for y in range(0, 40):
        # The way through is lost in the dark at its top and lights up toward the near mouth.
        near = y / 39
        ground = [round(a + (b - a) * near * near) for a, b in zip((44, 38, 56), (186, 150, 112))]
        d.line((24, y, 103, y), fill=(*ground, 255))
    d.rectangle((24, 0, 103, 3), fill=INK)
    for x in (24, 25, 102, 103):
        d.line((x, 0, x, 39), fill=INK if x in (24, 103) else D(CONCRETE))
    d.rectangle((52, 0, 75, 3), fill=B(YELLOW))
    for x in range(52, 76, 8):
        d.rectangle((x, 0, x + 3, 3), fill=INK)
    return art


def canopy():
    """A platform canopy: a white roof tilted to the track on slim round posts, a lamp strip and a hanging clock,
    128 x 72."""
    art, d = sheet(128, 72)
    white = ((255, 255, 250), (230, 234, 236), (176, 186, 196))
    for x in (14, 60, 108):
        d.rectangle((x, 28, x + 5, 70), fill=INK)
        d.rectangle((x + 1, 28, x + 4, 69), fill=B(white))
        d.line((x + 1, 28, x + 1, 69), fill=L(white))
        d.line((x + 4, 28, x + 4, 69), fill=D(white))
        d.rectangle((x - 2, 67, x + 7, 71), fill=INK)
        d.rectangle((x - 1, 68, x + 6, 70), fill=B(METAL))
        d.polygon([(x - 8, 28), (x + 13, 28), (x + 3, 38), (x + 2, 38)], fill=INK)
        d.polygon([(x - 5, 28), (x + 10, 28), (x + 3, 35)], fill=D(white))
    d.polygon([(4, 0), (123, 0), (127, 20), (0, 20)], fill=INK)
    d.polygon([(5, 1), (122, 1), (126, 19), (1, 19)], fill=B(white))
    d.line((5, 1, 122, 1), fill=L(white))
    d.line((5, 2, 122, 2), fill=L(white))
    for x in range(20, 124, 18):
        d.line((x, 2, x + (x - 64) // 24, 19), fill=D(white))
    d.rectangle((0, 20, 127, 27), fill=INK)
    d.rectangle((1, 21, 126, 23), fill=B(((92, 150, 112), (56, 112, 84), (36, 76, 60))))
    d.rectangle((1, 24, 126, 26), fill=(255, 246, 200, 255))
    d.line((86, 28, 86, 32), fill=INK)
    d.ellipse((80, 32, 92, 44), fill=INK)
    d.ellipse((81, 33, 91, 43), fill=(250, 248, 236, 255))
    d.line((86, 38, 86, 34), fill=INK)
    d.line((86, 38, 89, 40), fill=INK)
    return art


def umbrella_pine():
    """A stone pine: a bare leaning trunk and a flat, wide crown in tufts, 72 x 104."""
    art, d = sheet(72, 104)
    r = random.Random("pine")
    bark = ((178, 124, 88), (134, 88, 66), (92, 58, 52))
    for y in range(40, 101):
        lean = round((100 - y) * 0.06)
        half = 4 if y < 90 else 4 + (y - 90) // 4
        d.line((34 + lean - half, y, 34 + lean + half, y), fill=INK)
        d.line((35 + lean - half, y, 33 + lean + half, y), fill=B(bark))
        d.line((35 + lean - half, y, 36 + lean - half, y), fill=L(bark))
        d.line((32 + lean + half, y, 33 + lean + half, y), fill=D(bark))
        if y % 6 == 0:
            d.line((34 + lean - half + 2, y, 34 + lean + 1, y), fill=D(bark))
    for x0, y0, x1, y1 in ((38, 54, 18, 34), (38, 50, 56, 32)):
        d.line((x0, y0, x1, y1), fill=INK, width=5)
        d.line((x0, y0, x1, y1), fill=B(bark), width=3)
    leaf = [(34, 66, 56), (48, 92, 66), (72, 124, 74), (108, 160, 86), (150, 194, 106)]
    tufts = []
    for _ in range(150):
        x, y = r.gauss(36, 15), r.gauss(23, 7)
        if ((x - 36) / 32) ** 2 + ((y - 23) / 16) ** 2 < 1:
            tufts.append((round(x), round(y)))
    for x, y in tufts:
        d.ellipse((x - 5, y - 3, x + 5, y + 5), fill=INK)
    for x, y in tufts:
        d.ellipse((x - 4, y - 2, x + 4, y + 4), fill=(*leaf[0], 255))
    for x, y in sorted(tufts, key=lambda at: -at[1]):
        light = max(1, min(4, round(3.6 - (y - 9) / 9 - (x - 36) / 30)))
        d.ellipse((x - 3, y - 3, x + 3, y + 1), fill=(*leaf[light - 1], 255))
        d.line((x - 2, y - 3, x + 1, y - 3), fill=(*leaf[light], 255))
        d.point((x - 1, y - 2), fill=(*leaf[light], 255))
    return grounded(art, (20, 95, 54, 103))


def tractor():
    """A green tractor with a cab, seen from its side: small wheel ahead, big one behind, yellow hubs, 68 x 58."""
    art, d = sheet(68, 58)
    # the cab
    d.rectangle((30, 4, 54, 34), fill=B(GREEN))
    d.rectangle((28, 1, 56, 5), fill=L(GREEN))
    d.rectangle((28, 5, 56, 6), fill=D(GREEN))
    d.rectangle((33, 8, 42, 26), fill=B(GLASS))
    d.rectangle((45, 8, 52, 22), fill=B(GLASS))
    d.line((33, 8, 42, 8), fill=L(GLASS))
    d.line((34, 9, 38, 20), fill=L(GLASS))
    d.line((45, 8, 52, 8), fill=L(GLASS))
    # the bonnet, its grille and exhaust
    d.rectangle((5, 20, 33, 38), fill=B(GREEN))
    d.rectangle((5, 20, 33, 22), fill=L(GREEN))
    d.rectangle((5, 36, 33, 39), fill=D(GREEN))
    d.rectangle((3, 22, 6, 36), fill=D(IRON))
    for y in range(24, 36, 3):
        d.line((3, y, 6, y), fill=L(IRON))
    for x in range(12, 26, 4):
        d.line((x, 26, x, 33), fill=D(GREEN))
    d.rectangle((20, 5, 22, 20), fill=B(IRON))
    d.line((20, 5, 20, 20), fill=L(IRON))
    d.rectangle((19, 3, 23, 5), fill=D(IRON))
    d.rectangle((8, 24, 10, 26), fill=(255, 240, 170, 255))
    d.rectangle((24, 38, 36, 43), fill=D(IRON))
    # mudguard and wheels
    d.pieslice((32, 20, 66, 54), 180, 330, fill=D(GREEN))
    d.pieslice((33, 21, 64, 52), 185, 260, fill=L(GREEN))
    for cx, cy, r in ((49, 41, 15), (12, 46, 10)):
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=INK)
        d.ellipse((cx - r + 1, cy - r + 1, cx + r - 1, cy + r - 1), fill=(62, 58, 74, 255))
        d.arc((cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2), 170, 290, fill=(104, 100, 118, 255))
        d.ellipse((cx - r // 2, cy - r // 2, cx + r // 2, cy + r // 2), fill=INK)
        d.ellipse((cx - r // 2 + 1, cy - r // 2 + 1, cx + r // 2 - 1, cy + r // 2 - 1), fill=B(YELLOW))
        d.arc((cx - r // 2 + 1, cy - r // 2 + 1, cx + r // 2 - 1, cy + r // 2 - 1), 160, 290, fill=L(YELLOW))
        d.rectangle((cx - 1, cy - 1, cx + 1, cy + 1), fill=INK)
    return grounded(outlined(art), (2, 50, 67, 57))


PICTURES = {
    "buildings/puente_r2.png": bridge_along,
    "buildings/autovia.png": motorway_across,
    "buildings/autovia_paso.png": underpass,
    "buildings/marquesina_4.png": canopy,
    "objects/pino.png": umbrella_pine,
    "objects/tractor.png": tractor,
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
