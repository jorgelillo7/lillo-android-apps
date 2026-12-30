"""The buildings and things of Coslada, drawn by code on the pixel of the world and in its colours
(assets/buildings/, assets/objects/, assets/tiles/losas.png). Needs Pillow.

    python tools/generate_coslada.py [name ...]     (no names: all; the noise is seeded)
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import (ASSETS, BAYER, BUILDINGS, CHARCOAL, CLEAR, GALVANISED, INK, IRON, LEAF, OBJECTS, PALE_WOOD, RED, SANDSTONE,  # noqa: E402
                 SKY, STONE, WOOD, YELLOW, B, D, L, awning, ball, block, bricks, clock, grounded, mix, outlined, rgba, sheet, speckle)

DRUM = ((226, 146, 98), (198, 114, 72), (162, 84, 56), (118, 60, 50))
ORANGE_BRICK = ((226, 144, 92), (202, 112, 68), (156, 78, 52))
TOWER_BRICK = ((240, 150, 88), (218, 116, 62), (170, 82, 48))
OLD_BRICK = ((160, 82, 68), (128, 60, 54), (92, 44, 46))
CHURCH = ((204, 138, 108), (176, 108, 82), (130, 76, 64))
FRAME = ((214, 84, 76), (172, 48, 54), (118, 32, 46))
RAIL = ((196, 74, 66), (152, 48, 50), (104, 34, 42))
DARK_GLASS = ((108, 142, 156), (58, 82, 98), (40, 56, 74))
GLASS = ((186, 222, 236), (116, 168, 200), (70, 108, 150))
GREEN_GLASS = ((150, 186, 170), (104, 144, 134), (70, 104, 104))
STEEL = ((92, 104, 120), (60, 70, 86), (42, 50, 66))
CREAM = ((252, 244, 222), (234, 220, 188), (196, 178, 146))
GREY_WALL = ((206, 202, 196), (176, 172, 168), (134, 130, 132))
CANOPY = ((250, 248, 240), (222, 220, 212), (170, 170, 172))
ROOF_TILE = ((226, 128, 84), (190, 92, 62), (138, 62, 52))
BROWN_TILE = ((190, 130, 96), (154, 98, 74), (110, 68, 58))
OLIVE_LEAF = ((166, 178, 122), (118, 136, 90), (76, 96, 70))
TRUNK = ((150, 124, 100), (112, 90, 74), (76, 60, 56))
WHITE = ((255, 255, 252), (232, 234, 236), (184, 190, 202))
PITCH = ((132, 188, 98), (102, 162, 82), (76, 134, 70))
TRACK = ((214, 208, 200), (186, 180, 174), (146, 142, 142))
WATER = ((176, 220, 246), (112, 180, 236), (64, 116, 188))
TAMARISK = ((240, 180, 192), (212, 138, 156), (160, 94, 118))
COPPER = ((214, 138, 88), (178, 100, 62), (128, 68, 50))


def pane(d, box, m=GLASS, frame=None, bars=(), glint=True):
    """A window: ink round `box`, its frame, the glass with a diagonal light and `bars` across."""
    x0, y0, x1, y1 = box
    d.rectangle((x0 - 1, y0 - 1, x1 + 1, y1 + 1), fill=INK)
    if frame:
        d.rectangle(box, fill=B(frame))
        d.line((x0, y0, x1, y0), fill=L(frame))
        x0, y0, x1, y1 = x0 + 1, y0 + 1, x1 - 1, y1 - 1
    d.rectangle((x0, y0, x1, y1), fill=B(m))
    d.line((x0, y0, x1, y0), fill=D(m))
    if glint:
        for y in range(y0 + 1, y1 + 1):
            for x in range(x0, x1 + 1):
                k = (x - x0) + (y - y0)
                if k % 19 in (5, 6, 7, 10):
                    d.point((x, y), fill=L(m))
    for x in bars:
        d.line((x, y0, x, y1), fill=B(frame) if frame else INK)


def shade_right(art, box, tone, wide=4):
    """Darkens the right end of a wall, dithered in."""
    px = art.load()
    x0, y0, x1, y1 = box
    for y in range(y0, y1 + 1):
        for x in range(x1 - wide * 2, x1 + 1):
            if x > x1 - wide or BAYER[y % 4][x % 4] < 8 * (x - (x1 - wide * 2)) / wide:
                p = px[x, y]
                if p[3] == 255 and p != INK:
                    px[x, y] = tuple(int(c * tone) for c in p[:3]) + (255,)


def under_eave(art, box, tone=0.78):
    """A shadow cast down a wall by what overhangs it."""
    px = art.load()
    x0, y0, x1, y1 = box
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            p = px[x, y]
            if p[3] == 255 and p != INK:
                px[x, y] = tuple(int(c * tone) for c in p[:3]) + (255,)


def balcony(d, x0, x1, y, m=RAIL, high=8):
    """A balcony front: a slab, thin rails and a lit handrail, `y` its foot."""
    d.rectangle((x0 - 1, y - high - 1, x1 + 1, y + 2), fill=INK)
    d.rectangle((x0, y - high, x1, y), fill=D(m))
    for x in range(x0 + 1, x1, 3):
        d.line((x, y - high + 2, x, y - 1), fill=B(m))
    d.line((x0, y - high, x1, y - high), fill=L(m))
    d.line((x0, y + 1, x1, y + 1), fill=L(STONE))


def pot(d, x, y, colour):
    d.rectangle((x, y - 3, x + 6, y - 1), fill=B(LEAF))
    d.point((x + 1, y - 4), fill=L(LEAF))
    d.point((x + 4, y - 4), fill=L(LEAF))
    for k in (0, 3, 6):
        d.point((x + k, y - 3), fill=colour)


# ---------------------------------------------------------------- the main square


def town_hall():
    """The town hall: a round brick drum with a flat top, a ring of small windows under the rim, deep
    pillars with dark glass between, red window frames and a red footbridge at each side."""
    art, d = sheet(224, 204)
    cx, rx, foot = 112, 86, 192
    top_of = 158
    # the red footbridges leaving at first floor, on thin red posts
    for x0, x1 in ((0, 34), (190, 223)):
        for x in range(x0 + 5, x1, 13):
            d.rectangle((x - 1, 132, x + 2, 190), fill=INK)
            d.line((x, 132, x, 189), fill=L(FRAME))
            d.line((x + 1, 132, x + 1, 189), fill=B(FRAME))
        d.rectangle((x0, 92, x1, 133), fill=INK)
        d.rectangle((x0, 94, x1, 98), fill=B(FRAME))
        d.line((x0, 94, x1, 94), fill=L(FRAME))
        d.rectangle((x0, 100, x1, 113), fill=B(DARK_GLASS))
        for x in range(x0, x1 + 1):
            for y in range(100, 114):
                if (x + y) % 17 in (3, 4, 5):
                    d.point((x, y), fill=L(DARK_GLASS))
        for x in range(x0 + 5, x1, 6):
            d.line((x, 100, x, 113), fill=INK)
        d.rectangle((x0, 115, x1, 124), fill=B(FRAME))
        d.line((x0, 115, x1, 115), fill=L(FRAME))
        d.rectangle((x0, 126, x1, 131), fill=B(CANOPY))
        d.line((x0, 131, x1, 131), fill=D(CANOPY))
        for x in range(x0 + 2, x1, 4):
            d.line((x, 86, x, 92), fill=D(FRAME))
        d.line((x0, 86, x1, 86), fill=B(FRAME))
    px = art.load()
    rng = random.Random(41)
    grain = [[rng.random() for _ in range(260)] for _ in range(80)]
    # flat top seen from above, then the wall painted by the angle round the drum
    for y in range(8, 52):
        for x in range(cx - rx, cx + rx + 1):
            u, v = (x - cx) / rx, (y - 30) / 15
            if u * u + v * v <= 1:
                rim = u * u * 1.1 + v * v * 1.45 > 1
                px[x, y] = (L(DRUM) if v < 0 or u < -0.2 else B(DRUM)) if rim else (rgba((176, 166, 160)) if (x * 3 + y * 5) % 23 else rgba((150, 142, 140)))
    for x in range(cx - rx, cx + rx + 1):
        u = (x - cx) / (rx + 0.5)
        bend = math.sqrt(1 - u * u)
        ang = math.degrees(math.asin(u))
        up, low = 30 + 15 * bend, foot - 9 * (1 - bend)
        light = 0.95 - 0.62 * max(0.0, u + 0.35) - 0.55 * max(0.0, -u - 0.72)
        for y in range(round(up), round(low) + 1):
            h = (low - y) * top_of / (low - up)
            course = int(h // 4)
            tone = light + (grain[course][int((ang + 95) // 5) + (course % 2)] - 0.5) * 0.1
            if h % 4 < 1 or (ang + (2.5 if course % 2 else 0)) % 5 < 0.7 / max(0.25, bend):
                tone -= 0.22
            if h > top_of - 5:
                tone += 0.18
            elif h > top_of - 9:
                tone -= 0.2
            t = tone * 3.4 + (BAYER[y % 4][x % 4] / 16 - 0.5) * 0.35
            colour = rgba(DRUM[0 if t > 2.75 else 1 if t > 2.0 else 2 if t > 1.2 else 3])
            glass = None
            bay = (ang + 9) % 18 - 9      # nine degrees either side of each bay's middle
            thin = 1.6 / max(0.3, bend) * 0.66
            if h < 4:
                colour = (L(STONE) if h > 2.8 else B(STONE)) if u < 0.3 else D(STONE)
            elif h < 84 and abs(ang) < 63:
                edge = 6.1 - abs(bay)
                if edge > 0:
                    if h > 81 or edge < thin:
                        colour = INK
                    elif 42 < h < 47:
                        colour = B(FRAME) if h > 43.5 else D(FRAME)
                    elif h > 47:
                        glass = FRAME
                        if abs(bay) < thin * 0.5 or abs(h - 64) < 0.9:
                            colour = B(FRAME)
                            glass = None
                    elif h > 30:
                        colour = B(GREEN_GLASS) if (x + y) % 9 else L(GREEN_GLASS)
                    else:
                        glass = STEEL
                        if abs(bay) < thin * 0.5 or 29 < h <= 30:
                            colour = INK
                            glass = None
            elif 20 < h < 78 and abs(ang) < 84:
                if abs(bay) < 5.4 and (24 < h < 42 or 54 < h < 70):
                    glass = FRAME
                    if abs(bay) > 5.4 - thin or h % 30 in (24, 12):
                        colour, glass = INK, None
            if 94 < h < 118 and abs(ang) < 74:
                small = (ang + 3) % 6 - 3
                if abs(bay) < 8 and abs(small) < 2.3:
                    if abs(small) > 2.3 - thin * 0.7 or h > 116 or h < 96:
                        colour = INK
                    elif h > 114.6 or h < 97.2:
                        colour = B(FRAME)
                    else:
                        glass = FRAME
                elif 91.5 < h <= 94:
                    colour = L(DRUM)
            if 130 < h < 141 and abs(bay) < 2.6 and abs(ang) < 84:
                if abs(bay) > 2.6 - thin * 0.8 or h > 139 or h < 132:
                    colour = INK
                else:
                    glass = FRAME
            if glass:
                k = (x + y) % 23
                colour = L(DARK_GLASS) if k in (4, 5, 6, 9) else D(DARK_GLASS) if (h % 20) > 17 else B(DARK_GLASS)
            px[x, y] = colour
        for y in (round(up),):
            px[x, y] = INK
        px[x, round(low) + 1] = INK
    for y in range(8, 200):       # ink down the sides of the drum
        for side in (cx - rx - 1, cx + rx + 1):
            if 30 <= y <= foot - 8:
                px[side, y] = INK
    d.arc((cx - rx - 1, 14, cx + rx + 1, 46), 180, 360, fill=INK)
    # the door, two leaves under a flat red porch, in the middle bay
    d.rectangle((94, 146, 130, 151), fill=INK)
    d.rectangle((95, 147, 129, 150), fill=B(FRAME))
    d.line((95, 147, 129, 147), fill=L(FRAME))
    d.rectangle((99, 152, 125, foot - 3), fill=INK)
    for x in (101, 113):
        pane(d, (x + 0, 154, x + 10, foot - 5), GLASS)
        d.line((x + (8 if x == 101 else 2), 168, x + (8 if x == 101 else 2), 176), fill=L(GALVANISED))
    d.rectangle((92, foot - 2, 132, foot + 5), fill=INK)
    d.rectangle((93, foot - 1, 131, foot + 1), fill=L(STONE))
    d.rectangle((93, foot + 2, 131, foot + 4), fill=B(STONE))
    # three flags of nowhere over the door
    for x, m in ((84, SKY), (140, FRAME), (148, ((255, 236, 96), (250, 204, 40), (214, 150, 30)))):
        d.line((x, 112, x, 146), fill=INK)
        d.line((x + 1, 113, x + 1, 145), fill=L(GALVANISED))
        d.polygon([(x + 2, 113), (x + 9, 115), (x + 8, 131), (x + 5, 127), (x + 2, 130)], fill=INK)
        d.polygon([(x + 2, 114), (x + 7, 116), (x + 7, 127), (x + 5, 125), (x + 2, 128)], fill=B(m))
        d.line((x + 3, 115, x + 3, 126), fill=L(m))
    # aerial on the roof
    d.line((150, 2, 150, 26), fill=INK)
    d.line((146, 6, 154, 6), fill=INK)
    d.rectangle((70, 20, 90, 32), fill=INK)
    block(d, (71, 21, 89, 31), GREY_WALL)
    return art


def arcade(wide, shop=None, door=2):
    """A block of the square: brick floors with red-railed balconies and cream awnings over an arcade of
    square pillars. `shop` fits a shop or the vet's in the arcade; `door` is the door's tile."""
    w, h = wide * 32, 186
    art, d = sheet(w, h)
    d.rectangle((2, 14, w - 3, h - 1), fill=INK)
    bricks(art, (3, 15, w - 4, h - 2), ORANGE_BRICK, 7 + wide)
    # flat roof with its parapet
    d.rectangle((0, 4, w - 1, 17), fill=INK)
    d.rectangle((1, 5, w - 2, 9), fill=rgba((158, 146, 140)))
    speckle(art, (1, 5, w - 2, 9), [(140, 130, 128)], 0.15, 3)
    block(d, (1, 10, w - 2, 15), ORANGE_BRICK)
    d.line((1, 10, w - 2, 10), fill=L(CREAM))
    block(d, (w - 44, 1, w - 26, 9), ORANGE_BRICK)
    d.rectangle((w - 45, 0, w - 25, 0), fill=INK)
    under_eave(art, (3, 18, w - 4, 21))
    ground_y = h - 44
    bays = wide // 2 if wide % 2 == 0 else wide // 2
    span = (w - 14) / (bays * 2 + (1 if wide % 2 else 0))
    for floor in range(4):
        y = 24 + floor * 30
        d.line((3, y + 27, w - 4, y + 27), fill=D(ORANGE_BRICK))
        x = 7
        for i in range(bays * 2 + (1 if wide % 2 else 0)):
            x0, x1 = round(7 + i * span), round(7 + (i + 1) * span) - 1
            if i % 2 == 0:
                a, b = x0 + 3, x1 - 1
                d.rectangle((a - 1, y - 1, b + 1, y + 24), fill=INK)
                d.rectangle((a, y, b, y + 23), fill=rgba((108, 60, 56)))
                pane(d, (a + 3, y + 4, b - 3, y + 22), DARK_GLASS, CREAM, (((a + b) // 2),))
                if (floor + i) % 3 != 1:
                    drop = 8 if (floor * 3 + i) % 4 else 13
                    awning(d, a, b, y - 1, y + drop, CREAM[0], (232, 178, 120) if (floor + i) % 2 else CREAM[1])
                balcony(d, a - 1, b + 1, y + 24)
                if (floor * 5 + i) % 3 == 0:
                    pot(d, a + 3, y + 16, rgba((240, 120, 130)))
            else:
                m = (x0 + x1) // 2
                pane(d, (m - 6, y + 5, m + 5, y + 18), GLASS, CREAM, (m,))
                d.rectangle((m - 8, y + 20, m + 7, y + 22), fill=INK)
                d.line((m - 7, y + 21, m + 6, y + 21), fill=L(STONE))
    # the arcade: a dark walk behind square pillars
    y0 = ground_y + 2
    d.rectangle((2, y0 - 4, w - 3, h - 1), fill=INK)
    d.rectangle((3, y0, w - 4, h - 4), fill=rgba((92, 66, 70)))
    d.rectangle((3, y0, w - 4, y0 + 6), fill=rgba((62, 48, 60)))
    block(d, (3, y0 - 3, w - 4, y0 - 1), CREAM)
    cx = door * 32 + 16
    if shop == "tienda":
        pane(d, (10, y0 + 14, cx - 16, h - 9), GLASS, WOOD, (28,))
        pane(d, (cx + 16, y0 + 14, w - 11, h - 9), GLASS, WOOD)
        for x, c in ((14, (232, 90, 70)), (22, (250, 200, 60)), (32, (120, 190, 90)), (cx + 20, (240, 150, 60)), (cx + 27, (120, 190, 90))):
            d.ellipse((x, h - 17, x + 6, h - 11), fill=rgba(c))
        d.rectangle((cx - 40, y0 - 14, cx + 40, y0 - 3), fill=INK)
        block(d, (cx - 39, y0 - 13, cx + 39, y0 - 4), WOOD)
        for x, c in ((cx - 30, (232, 90, 70)), (cx - 6, (250, 200, 60)), (cx + 18, (240, 150, 60))):
            d.ellipse((x, y0 - 12, x + 7, y0 - 5), fill=rgba(c))
            d.line((x + 9, y0 - 9, x + 13, y0 - 9), fill=L(CREAM))
        awning(d, 6, w - 7, y0 - 2, y0 + 12, (222, 92, 76), CREAM[0])
    elif shop == "vet":
        pane(d, (10, y0 + 12, cx - 16, h - 9), GLASS, WHITE, (30,))
        pane(d, (cx + 16, y0 + 12, w - 11, h - 9), GLASS, WHITE)
        d.rectangle((6, y0, w - 7, y0 + 7), fill=INK)
        block(d, (7, y0 + 1, w - 8, y0 + 6), ((108, 216, 176), (58, 176, 136), (36, 124, 104)))
        d.rectangle((cx - 13, y0 - 22, cx + 12, y0 - 1), fill=INK)
        d.rectangle((cx - 12, y0 - 21, cx + 11, y0 - 2), fill=L(WHITE))
        for box in ((cx - 3, y0 - 19, cx + 2, y0 - 4), (cx - 8, y0 - 14, cx + 7, y0 - 9)):
            d.rectangle(box, fill=rgba((40, 180, 130)))
    else:
        for x in range(10, w - 20, 34):
            if abs(x + 10 - cx) > 24:
                pane(d, (x, y0 + 13, x + 18, h - 14), DARK_GLASS, WOOD, (x + 9,))
    # the door on its tile
    d.rectangle((cx - 13, y0 + 11, cx + 12, h - 3), fill=INK)
    if shop:
        pane(d, (cx - 11, y0 + 13, cx + 10, h - 5), GLASS, WHITE if shop == "vet" else WOOD, (cx - 1, cx))
    else:
        block(d, (cx - 12, y0 + 12, cx + 11, h - 4), WOOD)
        for x in (cx - 9, cx + 2):
            block(d, (x, y0 + 15, x + 7, y0 + 23), ((184, 132, 84), (146, 98, 62), (100, 66, 46)))
            block(d, (x, y0 + 26, x + 7, h - 7), ((184, 132, 84), (146, 98, 62), (100, 66, 46)))
        d.line((cx, y0 + 12, cx, h - 4), fill=D(WOOD))
        d.point((cx + 2, y0 + 25), fill=rgba((250, 214, 90)))
    # pillars, clear of the door
    step = (w - 12) / wide
    for i in range(wide + 1):
        x = round(1 + i * step)
        if abs(x + 5 - cx) < 17:
            continue
        d.rectangle((x, y0 - 1, x + 11, h - 1), fill=INK)
        bricks(art, (x + 1, y0, x + 10, h - 6), ORANGE_BRICK, i, 4, 7)
        d.line((x + 1, y0, x + 1, h - 6), fill=L(ORANGE_BRICK))
        d.line((x + 10, y0, x + 10, h - 6), fill=D(ORANGE_BRICK))
        block(d, (x, h - 6, x + 11, h - 2), STONE)
    d.line((2, h - 1, w - 3, h - 1), fill=INK)
    shade_right(art, (3, 19, w - 4, y0 - 5), 0.86)
    return art


def train_mark(d, x, y):
    """A little train on a sign: a front with its window and lamps."""
    d.rounded_rectangle((x, y, x + 9, y + 9), 2, fill=L(WHITE))
    d.rectangle((x + 2, y + 2, x + 7, y + 4), fill=rgba((44, 92, 160)))
    d.point((x + 2, y + 7), fill=rgba((44, 92, 160)))
    d.point((x + 7, y + 7), fill=rgba((44, 92, 160)))
    d.line((x + 1, y + 11, x + 8, y + 11), fill=L(WHITE))


BLUE = ((96, 150, 214), (44, 92, 160), (28, 60, 116))


def glass_station():
    """The town's station: a low glass box in a dark steel frame under a thin flat roof that overhangs."""
    w, h = 224, 140
    art, d = sheet(w, h)
    d.rectangle((8, 26, w - 9, h - 1), fill=INK)
    pane(d, (10, 30, w - 11, h - 8), ((178, 214, 218), (128, 174, 184), (84, 126, 144)), None, (), False)
    px = art.load()
    for y in range(30, h - 7):      # what is seen inside, and long lights over it
        for x in range(10, w - 10):
            k = (x * 2 + y * 2) % 97
            if y > 104 and (x // 7) % 3 == 1:
                px[x, y] = rgba((104, 146, 158))
            if k in range(20, 32) or k in range(38, 42):
                px[x, y] = rgba((196, 228, 230))
    # inside: ticket gates and a board
    for x in range(26, 88, 12):
        d.rectangle((x, 112, x + 6, 130), fill=B(STEEL))
        d.rectangle((x + 1, 114, x + 5, 116), fill=rgba((120, 220, 130) if x % 24 else (240, 120, 100)))
    d.rectangle((140, 98, 196, 130), fill=rgba((104, 134, 150)))
    for x in (148, 164, 180):
        d.ellipse((x, 108, x + 7, 115), fill=rgba((84, 100, 122)))
        d.rectangle((x - 1, 116, x + 8, 130), fill=rgba((84, 100, 122)))
    for x in range(10, w - 9, 22):
        d.rectangle((x - 1, 28, x + 2, h - 6), fill=INK)
        d.line((x, 28, x, h - 6), fill=L(STEEL))
        d.line((x + 1, 28, x + 1, h - 6), fill=B(STEEL))
    for y in (54, 88):
        d.rectangle((9, y, w - 10, y + 2), fill=INK)
        d.line((10, y + 1, w - 11, y + 1), fill=L(STEEL))
    block(d, (9, h - 7, w - 10, h - 2), STONE)
    # steel doors at the middle
    d.rectangle((92, 88, 131, h - 2), fill=INK)
    for x in (94, 113):
        block(d, (x, 90, x + 16, h - 3), GALVANISED)
        pane(d, (x + 4, 95, x + 12, 118), GLASS)
        d.line((x + (14 if x == 94 else 2), 116, x + (14 if x == 94 else 2), 126), fill=INK)
    # the roof slab: a lit top seen from above, a deep dark edge
    d.rectangle((0, 8, w - 1, 28), fill=INK)
    d.rectangle((1, 9, w - 2, 19), fill=B(GALVANISED))
    d.line((1, 9, w - 2, 9), fill=L(GALVANISED))
    for x in range(8, w - 4, 12):
        d.line((x, 11, x, 18), fill=D(GALVANISED))
        d.line((x + 1, 11, x + 1, 18), fill=L(GALVANISED))
    block(d, (1, 20, w - 2, 26), STEEL)
    for x in (30, 176):
        d.rectangle((x, 2, x + 18, 13), fill=INK)
        block(d, (x + 1, 3, x + 17, 12), GREY_WALL)
        for k in range(x + 4, x + 16, 3):
            d.line((k, 6, k, 10), fill=D(GREY_WALL))
    under_eave(art, (10, 29, w - 11, 34))
    # its board: blue, with the train
    d.rectangle((84, 34, 139, 51), fill=INK)
    block(d, (85, 35, 138, 50), BLUE)
    train_mark(d, 89, 37)
    for k, x1 in ((40, 133), (44, 124)):
        d.line((104, k, x1, k), fill=L(WHITE))
        d.line((104, k + 1, x1, k + 1), fill=L(WHITE))
    return art


def parish():
    """The church by the station: a wide low brick gable with one small window and a tiled porch the whole
    of its front, and at its left a tall plain brick tower with its bells in an open cage of iron."""
    w, h = 192, 180
    art, d = sheet(w, h)
    foot = h - 2
    LOW = 52        # its parts are placed on a taller wall and brought down by this
    # nave
    nx0, nx1, apex, eave = 40, 188, 104 - LOW, 142 - LOW
    mid = (nx0 + nx1) // 2 - 2
    d.polygon([(nx0, eave), (mid, apex), (nx1, eave), (nx1, foot), (nx0, foot)], fill=INK)
    wall, wd = sheet(w, h)
    bricks(wall, (nx0, apex, nx1, foot), CHURCH, 5)
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).polygon([(nx0 + 2, eave + 1), (mid, apex + 3), (nx1 - 2, eave + 1), (nx1 - 2, foot - 1), (nx0 + 2, foot - 1)], fill=255)
    art.paste(wall, (0, 0), mask)
    # raking eaves of brown tiles
    for side in (-1, 1):
        x_end = nx0 - 4 if side < 0 else nx1 + 3
        slope = (eave - apex) / abs(x_end - mid)
        for x in range(min(mid, x_end), max(mid, x_end) + 1):
            y = round(apex - 7 + abs(x - mid) * slope)
            d.line((x, y - 1, x, y + 9), fill=INK)
            m = BROWN_TILE
            d.line((x, y, x, y + 7), fill=B(m) if (x // 2) % 4 else D(m))
            d.line((x, y, x, y + 1), fill=L(m) if side < 0 else B(m))
            if (x // 2) % 4 == 2:
                d.line((x, y + 2, x, y + 5), fill=L(m))
    # one small square window under the ridge
    pane(d, (mid - 3, 133 - LOW, mid + 3, 139 - LOW), DARK_GLASS, WHITE)
    # a wide door of boards in the shade of a tiled porch that runs the whole front, on thin dark posts
    under_eave(art, (52, 184 - LOW, nx1 - 2, foot - 1), 0.72)
    d.rectangle((90, 188 - LOW, 133, foot), fill=INK)
    block(d, (91, 189 - LOW, 132, foot - 1), WOOD)
    for x in range(95, 132, 5):
        d.line((x, 190 - LOW, x, foot - 2), fill=D(WOOD))
    d.line((112, 189 - LOW, 112, foot - 1), fill=INK)
    for x in (110, 114):
        d.line((x, 208 - LOW, x, 211 - LOW), fill=rgba((250, 214, 90)))
    d.rectangle((50, 168 - LOW, w - 1, 185 - LOW), fill=INK)
    d.rectangle((51, 169 - LOW, w - 2, 180 - LOW), fill=B(BROWN_TILE))
    for x in range(53, w - 2, 5):
        d.line((x, 169 - LOW, x, 180 - LOW), fill=D(BROWN_TILE))
        d.line((x + 1, 169 - LOW, x + 1, 179 - LOW), fill=L(BROWN_TILE))
    d.rectangle((51, 182 - LOW, w - 2, 184 - LOW), fill=B(WHITE))
    for x in (70, 86, 137, 162, 186):
        d.rectangle((x, 186 - LOW, x + 2, foot), fill=INK)
        d.line((x + 1, 186 - LOW, x + 1, foot - 1), fill=B(IRON))
    # tower
    tx0, tx1, top = 4, 50, 46
    d.rectangle((tx0, top, tx1, foot), fill=INK)
    bricks(art, (tx0 + 1, top + 1, tx1 - 1, foot - 1), CHURCH, 9)
    shade_right(art, (tx0 + 1, top, tx1 - 1, foot - 1), 0.78, 6)
    for y in (66, 112):
        d.rectangle((26, y, 28, y + 8), fill=INK)
    # an open cage of iron bars of several heights, two bells in it, and a plain cross over all
    bell = ((250, 218, 120), (214, 164, 64), (150, 104, 44))
    for x, y in ((24, 26), (33, 34)):
        d.polygon([(x - 2, y), (x + 2, y), (x + 5, y + 9), (x - 5, y + 9)], fill=INK)
        d.polygon([(x - 1, y + 1), (x + 1, y + 1), (x + 3, y + 8), (x - 3, y + 8)], fill=B(bell))
        d.line((x - 1, y + 1, x - 3, y + 8), fill=L(bell))
    for x, y in ((13, 18), (18, 24), (28, 20), (37, 22), (41, 16)):
        d.rectangle((x, y, x + 2, top), fill=INK)
        d.line((x + 1, y + 1, x + 1, top - 1), fill=L(IRON))
    for y in (24, 36):
        d.rectangle((13, y, 43, y + 2), fill=INK)
        d.line((14, y + 1, 42, y + 1), fill=B(IRON))
    d.rectangle((26, 1, 28, 24), fill=INK)
    d.rectangle((21, 6, 33, 8), fill=INK)
    # a low step along the front
    d.rectangle((0, foot - 4, w - 1, foot + 1), fill=INK)
    block(d, (1, foot - 3, w - 2, foot), STONE)
    return art


# ---------------------------------------------------------------- the port quarter


def port_block(m, accent, seed):
    """A block of the port quarter: five floors, balconies at the corners, awnings, a flat roof."""
    w, h = 192, 176
    art, d = sheet(w, h)
    d.rectangle((2, 12, w - 3, h - 1), fill=INK)
    bricks(art, (3, 13, w - 4, h - 2), m, seed)
    d.rectangle((0, 4, w - 1, 20), fill=INK)
    d.rectangle((1, 5, w - 2, 13), fill=rgba((170, 158, 150)))
    speckle(art, (1, 5, w - 2, 13), [(150, 140, 136), (186, 174, 164)], 0.14, seed)
    block(d, (1, 14, w - 2, 18), CREAM)
    for x in (24, 142):
        d.rectangle((x, 0, x + 22, 12), fill=INK)
        block(d, (x + 1, 1, x + 21, 11), m)
        d.line((x + 1, 1, x + 21, 1), fill=L(CREAM))
    d.line((100, 0, 100, 12), fill=INK)
    d.line((95, 3, 105, 3), fill=INK)
    d.line((97, 6, 103, 6), fill=INK)
    under_eave(art, (3, 21, w - 4, 24))
    rng = random.Random(seed)
    for floor in range(4):
        y = 26 + floor * 28
        d.line((3, y + 25, w - 4, y + 25), fill=D(m))
        d.line((3, y + 26, w - 4, y + 26), fill=L(CREAM))
        for x in (44, 76, 106, 136):       # windows
            pane(d, (x, y + 5, x + 13, y + 18), GLASS, WHITE, (x + 6,))
            if rng.random() < 0.55:
                d.rectangle((x + 1, y + 6, x + 12, y + 6 + rng.choice((3, 5, 8))), fill=B(CREAM))
                d.line((x + 1, y + 8, x + 12, y + 8), fill=D(CREAM))
            d.line((x - 1, y + 20, x + 14, y + 20), fill=INK)
            if rng.random() < 0.35:
                d.rectangle((x + 17, y + 10, x + 24, y + 15), fill=INK)
                block(d, (x + 18, y + 11, x + 23, y + 14), WHITE)
        for x0, x1 in ((4, 36), (w - 37, w - 5)):      # corner balconies
            d.rectangle((x0, y, x1, y + 23), fill=INK)
            d.rectangle((x0 + 1, y + 1, x1 - 1, y + 22), fill=rgba(tuple(int(c * 0.66) for c in m[2])))
            pane(d, (x0 + 7, y + 4, x1 - 7, y + 21), DARK_GLASS, WHITE, ((x0 + x1) // 2,))
            if rng.random() < 0.7:
                awning(d, x0, x1, y - 1, y + 9, accent, CREAM[0])
            balcony(d, x0, x1, y + 23, ((214, 218, 222), (160, 168, 178), (110, 118, 134)))
            if rng.random() < 0.5:
                pot(d, x0 + rng.choice((4, 18)), y + 15, rgba((240, 110, 120)))
    # ground floor: door on its tile, shop shutters aside
    y0 = 140
    d.rectangle((2, y0, w - 3, h - 1), fill=INK)
    block(d, (3, y0 + 1, w - 4, h - 2), CREAM)
    speckle(art, (4, y0 + 2, w - 5, h - 3), [CREAM[2], CREAM[0]], 0.05, seed)
    for x in (10, 44, 78, 161):
        pane(d, (x, y0 + 6, x + 24, h - 12), DARK_GLASS, STEEL, (x + 12,))
    cx = 144
    d.rectangle((cx - 16, y0 + 2, cx + 16, y0 + 7), fill=INK)
    block(d, (cx - 15, y0 + 3, cx + 15, y0 + 6), (tuple(min(255, c + 30) for c in accent), accent, tuple(int(c * 0.7) for c in accent)))
    pane(d, (cx - 12, y0 + 10, cx + 11, h - 4), GLASS, STEEL, (cx,))
    block(d, (3, h - 8, cx - 15, h - 2), STONE)
    block(d, (cx + 15, h - 8, w - 4, h - 2), STONE)
    shade_right(art, (3, 21, w - 4, y0 - 1), 0.88)
    return art


def velodrome():
    """The velodrome from above: a banked grey oval round a green, with a white curved stand to the south."""
    w, h = 256, 160
    art, d = sheet(w, h)
    d.rounded_rectangle((2, 6, w - 3, h - 3), 60, fill=INK)
    d.rounded_rectangle((3, 7, w - 4, h - 4), 59, fill=D(TRACK))
    d.rounded_rectangle((5, 8, w - 6, h - 10), 57, fill=B(TRACK))
    speckle(art, (3, 7, w - 4, h - 4), [TRACK[0], TRACK[2]], 0.05, 2)
    # lanes: the high edge lit at the far side, dark at the near; painted lines
    for k, c in ((3, L(TRACK)), (12, L(WHITE)), (13, D(TRACK)), (20, rgba((206, 92, 84))), (25, rgba((86, 134, 196)))):
        d.rounded_rectangle((5 + k, 8 + k * 0.7, w - 6 - k, h - 10 - k * 0.8), 57 - k, outline=c)
    # the green with its mown bands and a plain ball pitch
    gx0, gy0, gx1, gy1 = 34, 30, w - 35, h - 33
    d.rounded_rectangle((gx0 - 1, gy0 - 1, gx1 + 1, gy1 + 1), 34, fill=INK)
    grass, _ = sheet(w, h)
    gd = ImageDraw.Draw(grass)
    for i, x in enumerate(range(gx0, gx1 + 1, 14)):
        gd.rectangle((x, gy0, x + 13, gy1), fill=(L if i % 2 else B)(PITCH))
    speckle(grass, (gx0, gy0, gx1, gy1), [PITCH[2], PITCH[0]], 0.05, 5)
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((gx0, gy0, gx1, gy1), 33, fill=255)
    art.paste(grass, (0, 0), mask)
    line = L(WHITE)
    d.rectangle((62, 40, w - 63, h - 45), outline=line)
    d.line((128, 40, 128, h - 45), fill=line)
    d.ellipse((114, 63, 142, 91), outline=line)
    for x0, x1 in ((62, 80), (w - 81, w - 63)):
        d.rectangle((x0, 60, x1, 94), outline=line)
    # riders, small and quick
    for x, y, c in ((70, 21, (232, 90, 70)), (84, 20, (250, 204, 60)), (98, 21, (80, 150, 220)), (226, 60, (110, 190, 100))):
        d.ellipse((x - 2, y - 2, x + 8, y + 1), fill=rgba((70, 70, 90)))
        d.rectangle((x + 1, y - 5, x + 5, y - 2), fill=rgba(c))
        d.ellipse((x + 3, y - 9, x + 7, y - 5), fill=INK)
        d.ellipse((x + 4, y - 8, x + 6, y - 6), fill=L(WHITE))
    # the stand: rows of seats and a white curved roof on posts, along the near side
    d.rectangle((48, 122, 208, h - 1), fill=INK)
    for i, y in enumerate(range(123, 133, 3)):
        d.rectangle((49, y, 207, y + 2), fill=D(CANOPY))
        for x in range(50, 207, 4):
            d.rectangle((x, y, x + 2, y + 1), fill=rgba([(86, 134, 196), (232, 120, 90), (240, 238, 228)][(x // 4 + i * 2) % 3]))
    for x in range(44, 213):
        v = (x - 128) / 85
        lift = round(8 * v * v)
        y0, y1 = 126 + lift, 144 + lift // 2
        d.line((x, y0, x, y1), fill=B(CANOPY))
        d.line((x, y0, x, y0 + 2), fill=L(CANOPY))
        d.point((x, y0 - 1), fill=INK)
        d.line((x, y1 - 2, x, y1), fill=D(CANOPY))
        d.point((x, y1 + 1), fill=INK)
        if (x - 44) % 14 == 0:
            d.line((x, y0, x, y1), fill=D(CANOPY))
            d.line((x + 1, y0, x + 1, y1), fill=L(CANOPY))
    d.line((43, 134, 43, 149), fill=INK)
    d.line((213, 134, 213, 149), fill=INK)
    bricks(art, (49, 150, 207, h - 2), CREAM, 3, 4, 13)
    under_eave(art, (49, 150, 207, 152), 0.8)
    for x in range(58, 206, 24):
        d.rectangle((x, 152, x + 9, h - 1), fill=INK)
    return art


def ringed_olive():
    """One huge old olive inside a ring of upright wooden posts."""
    w, h = 96, 104
    under, ud = sheet(w, h)
    ud.ellipse((3, 58, 92, 101), fill=(40, 44, 40, 90))
    ud.ellipse((6, 60, 89, 97), fill=rgba((176, 142, 100)))
    speckle(under, (6, 60, 89, 97), [(196, 162, 116), (150, 118, 84)], 0.12, 6)
    posts, pd = sheet(w, h)

    def post(a):
        x, y = round(48 + 41 * math.cos(a)), round(79 + 18 * math.sin(a))
        pd.rectangle((x - 3, y - 13, x + 3, y + 1), fill=INK)
        pd.rectangle((x - 2, y - 11, x + 2, y), fill=B(WOOD))
        pd.line((x - 2, y - 11, x - 2, y), fill=L(WOOD))
        pd.line((x + 2, y - 10, x + 2, y), fill=D(WOOD))
        pd.rectangle((x - 2, y - 12, x + 2, y - 11), fill=L(WOOD))

    turns = [2 * math.pi * i / 22 for i in range(22)]
    for a in turns:
        if math.sin(a) < 0:
            post(a)
    art = under
    art.alpha_composite(posts)
    tree, d = sheet(w, h)
    d.polygon([(38, 88), (41, 70), (34, 52), (46, 60), (52, 48), (55, 60), (66, 50), (58, 70), (62, 88), (50, 85)], fill=B(TRUNK))
    for x0, y0, x1, y1 in ((42, 84, 44, 66), (48, 84, 50, 62), (44, 62, 39, 55)):
        d.line((x0, y0, x1, y1), fill=L(TRUNK))
    for x0, y0, x1, y1 in ((56, 84, 54, 66), (59, 86, 57, 74), (53, 82, 52, 70), (60, 58, 56, 66)):
        d.line((x0, y0, x1, y1), fill=D(TRUNK))
    d.ellipse((46, 70, 50, 75), fill=INK)
    rng = random.Random(12)
    clumps = [(48, 32, 24), (27, 36, 17), (69, 36, 17), (34, 21, 16), (62, 20, 16), (48, 14, 13), (18, 45, 11), (78, 45, 11), (48, 46, 14)]
    crown = Image.new("L", (w, h), 0)
    cd = ImageDraw.Draw(crown)
    for x, y, r in clumps:
        cd.ellipse((x - r, y - r * 0.82, x + r, y + r * 0.82), fill=255)
    cp, tp = crown.load(), tree.load()
    for y in range(h):
        for x in range(w):
            if not cp[x, y]:
                continue
            best = max((1 - math.hypot(x - cx, (y - cy) / 0.82) / r, cx, cy, r) for cx, cy, r in clumps)
            _, cx, cy, r = best
            light = -(x - cx) / r * 0.5 - (y - cy) / r * 0.75 - (y - 28) / 60
            t = light + (rng.random() - 0.5) * 0.55
            tp[x, y] = rgba(OLIVE_LEAF[0 if t > 0.45 else 1 if t > -0.25 else 2])
    for _ in range(26):
        x, y = rng.randrange(12, 84), rng.randrange(8, 52)
        if cp[x, y]:
            d.point((x, y), fill=rgba((86, 72, 92)))
    art.alpha_composite(outlined(tree))
    posts.paste((0, 0, 0, 0), (0, 0, w, h))
    for a in turns:
        if math.sin(a) >= 0:
            post(a)
    art.alpha_composite(posts)
    return art


# ---------------------------------------------------------------- the lake quarter


def lake_steps():
    """The stands by the lake: half a ring of pale steps going down to the water at the right."""
    w, h = 96, 104
    art, d = sheet(w, h)
    cx, cy, flat = 98, 53, 1.88
    px = art.load()
    for y in range(h):
        for x in range(w):
            r = math.hypot(x - cx, (y - cy) * flat)
            if r > 95:
                continue
            k = (95 - r) / 14
            step, part = int(k), k % 1
            across = abs(y - cy) * flat / max(r, 1)
            if r > 93 - across:
                px[x, y] = INK
            elif step > 4:
                px[x, y] = L(WATER) if k < 5.2 or (y % 11 == 4 and x % 13 < 6) else B(WATER)
            elif part > 0.74 - 0.12 * across:
                px[x, y] = rgba((104, 102, 116) if y > cy else (126, 122, 130))
            elif part > 0.62 - 0.12 * across:
                px[x, y] = rgba((250, 246, 234))
            else:
                slab = int(math.degrees(math.atan2((y - cy) * flat, cx - x)) // 9) + step
                px[x, y] = rgba((224, 216, 202) if slab % 2 else (212, 204, 190))
    speckle(art, (0, 0, w - 1, h - 1), [(196, 188, 176)], 0.02, 8)
    for a in (-48, 0, 48):        # gangways down the steps
        t = math.radians(a)
        for r in range(26, 92):
            x, y = cx - r * math.cos(t), cy + r * math.sin(t) / flat
            for k in range(-3, 4):
                xx, yy = round(x + k * math.sin(t) * 0.6), round(y + k * max(0.5, math.cos(t)))
                if 0 <= xx < w and 0 <= yy < h and px[xx, yy][3] and px[xx, yy] not in (INK, B(WATER)):
                    px[xx, yy] = rgba((190, 154, 122)) if r % 5 else rgba((142, 108, 90))
    return art


def deck_rail():
    """A length of the low steel rail along the deck, seen from above: a handrail on posts."""
    art, d = sheet(8, 32)
    d.rectangle((2, 0, 5, 31), fill=INK)
    d.line((3, 0, 3, 31), fill=L(GALVANISED))
    d.line((4, 0, 4, 31), fill=B(GALVANISED))
    for y in (2, 18):
        d.rectangle((1, y, 6, y + 5), fill=INK)
        d.rectangle((2, y + 1, 5, y + 3), fill=B(GALVANISED))
        d.line((2, y + 1, 5, y + 1), fill=L(GALVANISED))
    return art


def brick_tower():
    """One of the lake's towers: eight floors of orange brick, white windows, balconies up the middle."""
    w, h = 128, 252
    art, d = sheet(w, h)
    d.rectangle((3, 16, w - 4, h - 1), fill=INK)
    bricks(art, (4, 17, w - 5, h - 2), TOWER_BRICK, 21)
    # a middle bay that stands out
    d.rectangle((40, 14, 87, h - 1), fill=INK)
    bricks(art, (41, 15, 86, h - 2), TOWER_BRICK, 22)
    d.line((41, 15, 41, h - 2), fill=L(TOWER_BRICK))
    d.rectangle((0, 8, w - 1, 20), fill=INK)
    d.rectangle((1, 9, w - 2, 13), fill=rgba((176, 162, 152)))
    block(d, (1, 14, w - 2, 18), CREAM)
    d.rectangle((44, 0, 84, 12), fill=INK)
    bricks(art, (45, 1, 83, 11), TOWER_BRICK, 23)
    d.line((45, 1, 83, 1), fill=L(CREAM))
    for x in (52, 60, 68, 76):
        d.line((x, 4, x, 9), fill=D(TOWER_BRICK))
    under_eave(art, (4, 21, w - 5, 24))
    rng = random.Random(8)
    for floor in range(7):
        y = 28 + floor * 27
        d.line((4, y + 23, 39, y + 23), fill=D(TOWER_BRICK))
        d.line((88, y + 23, w - 5, y + 23), fill=D(TOWER_BRICK))
        for x in (9, 23, 93, 107):
            pane(d, (x, y + 3, x + 9, y + 17), GLASS, WHITE)
            if rng.random() < 0.6:
                d.rectangle((x + 1, y + 4, x + 8, y + 4 + rng.choice((3, 6, 9))), fill=B(CREAM))
            d.line((x - 1, y + 19, x + 10, y + 19), fill=INK)
        if rng.random() < 0.5:
            x = rng.choice((19, 103))
            d.rectangle((x - 2, y + 20, x + 7, y + 26), fill=INK)
            block(d, (x - 1, y + 21, x + 6, y + 25), WHITE)
            d.ellipse((x + 1, y + 22, x + 4, y + 25), fill=D(WHITE))
        d.rectangle((44, y - 1, 83, y + 21), fill=INK)
        d.rectangle((45, y, 82, y + 20), fill=rgba((112, 60, 52)))
        pane(d, (49, y + 3, 78, y + 19), DARK_GLASS, WHITE, (58, 68))
        if rng.random() < 0.65:
            a = rng.choice(((110, 170, 130), (232, 178, 90), (96, 150, 200)))
            awning(d, 44, 83, y - 1, y + rng.choice((8, 12)), a, CREAM[0])
        balcony(d, 43, 84, y + 22, WHITE)
        if rng.random() < 0.5:
            pot(d, rng.choice((47, 72)), y + 14, rgba((240, 110, 120)))
    y0 = 218
    d.rectangle((3, y0 - 1, w - 4, h - 1), fill=INK)
    block(d, (4, y0, w - 5, h - 2), CREAM)
    speckle(art, (5, y0 + 1, w - 6, h - 3), [CREAM[2]], 0.05, 9)
    for x in (12, 98):
        pane(d, (x, y0 + 6, x + 20, y0 + 20), DARK_GLASS, STEEL, (x + 10,))
    cx = 80
    d.rectangle((cx - 22, y0 - 4, cx + 21, y0 + 1), fill=INK)
    block(d, (cx - 21, y0 - 3, cx + 20, y0), STONE)
    pane(d, (cx - 12, y0 + 6, cx + 11, h - 4), GLASS, STEEL, (cx,))
    block(d, (4, h - 7, cx - 15, h - 2), STONE)
    block(d, (cx + 15, h - 7, w - 5, h - 2), STONE)
    shade_right(art, (88, 21, w - 5, y0 - 3), 0.84)
    shade_right(art, (41, 21, 86, y0 - 6), 0.94, 1)
    return art


def twin_towers():
    """The two grey towers with slanted tops, a red storey joining them low down."""
    w, h = 128, 258
    art, d = sheet(w, h)
    metal = ((182, 192, 206), (142, 152, 170), (98, 108, 130))
    for x0, x1, rise in ((3, 54, 1), (73, 124, -1)):
        hi, lo = 6, 40
        a, b = (lo, hi) if rise > 0 else (hi, lo)
        d.polygon([(x0, a), (x1, b), (x1, h - 1), (x0, h - 1)], fill=INK)
        wall, wd = sheet(w, h)
        for x in range(x0, x1 + 1):
            wd.line((x, 0, x, h), fill=B(metal))
        for y in range(0, h, 9):
            wd.line((0, y, w, y), fill=D(metal))
            wd.line((0, y + 1, w, y + 1), fill=L(metal))
        for x in range(x0, x1, 13):
            wd.line((x, 0, x, h), fill=D(metal))
        mask = Image.new("L", (w, h), 0)
        ImageDraw.Draw(mask).polygon([(x0 + 1, a + 2), (x1 - 1, b + 2), (x1 - 1, h - 2), (x0 + 1, h - 2)], fill=255)
        art.paste(wall, (0, 0), mask)
        for k in range(1, 5):         # the slanted edge catches the light
            d.line((x0 + 1, a + k, x1 - 1, b + k), fill=L(WHITE) if k < 3 else B(WHITE))
        for floor in range(9):
            y = 48 + floor * 18
            for i, x in enumerate((x0 + 5, x0 + 21, x0 + 37)):
                pane(d, (x, y, x + 10, y + 9), GLASS if (floor + i) % 4 else WARM, STEEL)
        shade_right(art, (x0 + 1, 12, x1 - 1, h - 40), 0.82, 6)
    d.rectangle((40, 150, 88, 186), fill=INK)          # the red storey
    block(d, (41, 151, 87, 185), FRAME)
    for y in (156, 171):
        pane(d, (45, y, 83, y + 9), DARK_GLASS, FRAME, (54, 64, 74))
    y0 = 218
    d.rectangle((2, y0, w - 3, h - 1), fill=INK)
    block(d, (3, y0 + 1, w - 4, h - 2), GREY_WALL)
    speckle(art, (4, y0 + 2, w - 5, h - 3), [GREY_WALL[0], GREY_WALL[2]], 0.05, 4)
    for x in (10, 34, 98):
        pane(d, (x, y0 + 8, x + 18, h - 12), DARK_GLASS, STEEL, (x + 9,))
    cx = 80
    d.rectangle((cx - 18, y0 + 2, cx + 17, y0 + 7), fill=INK)
    block(d, (cx - 17, y0 + 3, cx + 16, y0 + 6), FRAME)
    pane(d, (cx - 12, y0 + 11, cx + 11, h - 4), GLASS, STEEL, (cx,))
    return art


WARM = ((255, 244, 200), (255, 222, 140), (222, 170, 90))


def lake_library():
    """The library by the lake: a thick white top over two floors of glass among copper-wood shutters."""
    w, h = 192, 146
    art, d = sheet(w, h)
    d.rectangle((22, 0, 170, 26), fill=INK)
    block(d, (23, 1, 169, 25), WHITE)
    for y in range(5, 24, 4):
        d.line((25, y, 167, y), fill=B(WHITE) if y % 8 else rgba((216, 220, 226)))
    # an open book on its white top
    d.polygon([(84, 7), (95, 10), (106, 7), (106, 19), (95, 22), (84, 19)], fill=INK)
    d.polygon([(85, 9), (94, 11), (94, 20), (85, 18)], fill=L(SKY))
    d.polygon([(105, 9), (96, 11), (96, 20), (105, 18)], fill=B(SKY))
    rng = random.Random(11)
    for floor, y in enumerate((24, 62)):
        d.rectangle((0, y, w - 1, y + 7), fill=INK)
        block(d, (1, y + 1, w - 2, y + 6), WHITE)
        d.rectangle((5, y + 8, w - 6, y + 38), fill=INK)
        x, wooden = 6, 0
        while x < w - 7:
            wide = rng.choice((7, 9, 11))
            x1 = min(x + wide, w - 7)
            wooden = wooden + 1 if rng.random() < 0.5 and wooden < 2 else 0
            if wooden:
                block(d, (x, y + 9, x1, y + 36), COPPER)
                for yy in range(y + 11, y + 35, 3):
                    d.line((x + 1, yy, x1 - 1, yy), fill=D(COPPER))
            else:
                pane(d, (x + 1, y + 9, x1 - 1, y + 36), ((176, 224, 226), (98, 168, 184), (58, 112, 138)))
                if rng.random() < 0.6:        # shelves behind the glass
                    for xx in range(x + 2, x1 - 1, 2):
                        d.line((xx, y + 28, xx, y + 34), fill=rgba(rng.choice(((206, 92, 80), (240, 200, 90), (86, 134, 196), (240, 236, 224)))))
            x = x1 + 1
        under_eave(art, (6, y + 9, w - 7, y + 11))
    d.rectangle((0, 100, w - 1, 107), fill=INK)
    block(d, (1, 101, w - 2, 106), WHITE)
    d.rectangle((3, 108, w - 4, h - 1), fill=INK)
    for x in range(4, w - 4, 16):
        block(d, (x, 109, min(x + 15, w - 5), h - 2), GREY_WALL)
    speckle(art, (4, 109, w - 5, h - 2), [GREY_WALL[0], GREY_WALL[2]], 0.05, 4)
    for x in (12, 100, 136):
        pane(d, (x, 113, x + 28, 134), DARK_GLASS, STEEL, (x + 14,))
    cx = 80
    d.rectangle((cx - 15, 111, cx + 14, h - 1), fill=INK)
    pane(d, (cx - 13, 113, cx + 12, h - 3), GLASS, COPPER, (cx,))
    under_eave(art, (4, 109, w - 5, 111))
    return art


# ---------------------------------------------------------------- the station quarter


def long_station():
    """The station shared with San Fernando: one low hall under a long thin canopy on blue-black posts."""
    w, h = 288, 128
    art, d = sheet(w, h)
    post = ((92, 116, 142), (56, 76, 100), (38, 52, 74))
    d.rectangle((12, 52, w - 13, h - 1), fill=INK)
    # the hall: panels of sand and glass by turns
    for i, x in enumerate(range(13, w - 14, 29)):
        x1 = min(x + 28, w - 14)
        if i in (0, 8, 9):
            block(d, (x, 60, x1, h - 3), CREAM)
            speckle(art, (x + 1, 61, x1 - 1, h - 4), [CREAM[2], CREAM[0]], 0.05, i)
            d.line((x, 90, x1, 90), fill=D(CREAM))
        else:
            pane(d, (x + 1, 62, x1 - 1, h - 14), GLASS, post, ((x + x1) // 2,))
            block(d, (x, h - 12, x1, h - 3), post)
    # a bar of little tables, timetables and a ticket window behind the glass
    pane(d, (210, 66, 228, 88), WHITE, post, (), False)
    for y in (70, 74, 78, 82):
        d.line((213, y, 225, y), fill=B(STEEL))
    d.rectangle((158 + 4, 62, 158 + 26, 72), fill=B(BLUE))
    # doors
    cx = 144
    d.rectangle((cx - 18, 66, cx + 17, h - 2), fill=INK)
    for x in (cx - 16, cx + 1):
        block(d, (x, 68, x + 15, h - 3), GALVANISED)
        pane(d, (x + 3, 72, x + 12, 102), GLASS)
    # the canopy: seen a little from above, longer than the hall
    d.polygon([(6, 34), (w - 7, 34), (w - 1, 50), (0, 50)], fill=INK)
    d.polygon([(7, 35), (w - 8, 35), (w - 3, 47), (2, 47)], fill=B(CANOPY))
    d.line((7, 35, w - 8, 35), fill=L(CANOPY))
    for x in range(14, w - 8, 9):
        lean = (x - w / 2) / 34
        d.line((x, 36, x + lean, 47), fill=D(CANOPY))
        d.line((x + 1, 36, x + 1 + lean, 47), fill=L(CANOPY))
    d.rectangle((0, 48, w - 1, 57), fill=INK)
    block(d, (1, 49, w - 2, 56), CANOPY)
    d.line((1, 54, w - 2, 54), fill=B(FRAME))
    d.line((1, 55, w - 2, 55), fill=D(FRAME))
    under_eave(art, (13, 58, w - 14, 63))
    for x in (4, 60, 112, 170, 226, 278):
        d.rectangle((x, 57, x + 5, h - 1), fill=INK)
        d.line((x + 1, 57, x + 1, h - 2), fill=L(post))
        d.rectangle((x + 2, 57, x + 4, h - 2), fill=B(post))
        d.line((x + 4, 57, x + 4, h - 2), fill=D(post))
    # red bins by the posts
    for x in (68, 178, 234):
        d.rectangle((x, 106, x + 13, h - 1), fill=INK)
        block(d, (x + 1, 107, x + 12, h - 2), FRAME)
        d.rectangle((x + 2, 109, x + 11, 111), fill=INK)
    # the red board on the roof, on struts
    for x in (96, 126, 160, 190):
        d.line((x, 26, x + 4, 36), fill=INK)
        d.line((x + 1, 26, x + 5, 36), fill=B(STEEL))
    d.rectangle((86, 4, 201, 27), fill=INK)
    block(d, (87, 5, 200, 26), FRAME)
    train_mark(d, 93, 9)
    text(d, 108, 11, "SAN FERNANDO", L(WHITE))
    # clock under the canopy
    d.line((92, 57, 92, 60), fill=INK)
    clock(d, 92, 67, 6)
    return art


GLYPHS = {"S": ("0111", "1000", "0110", "0001", "1110"), "A": ("0110", "1001", "1111", "1001", "1001"), "N": ("10001", "11001", "10101", "10011", "10001"),
          "F": ("1111", "1000", "1110", "1000", "1000"), "E": ("1111", "1000", "1110", "1000", "1111"), "R": ("1110", "1001", "1110", "1010", "1001"),
          "D": ("1110", "1001", "1001", "1001", "1110"), "O": ("0110", "1001", "1001", "1001", "0110"), " ": ("00",) * 5}


def text(d, x, y, words, colour):
    """Small capitals, each pixel row drawn twice so they stand ten high."""
    for ch in words:
        rows = GLYPHS[ch]
        for r, bits in enumerate(rows):
            for c, bit in enumerate(bits):
                if bit == "1":
                    d.rectangle((x + c + 0, y + r * 2, x + c + 1, y + r * 2 + 1), fill=colour)
        x += len(rows[0]) + 3


def old_station_house():
    """The old station house: two floors of dark red brick with light corners, brown shutters, tiles."""
    w, h = 160, 152
    art, d = sheet(w, h)
    d.rectangle((6, 38, w - 7, h - 1), fill=INK)
    bricks(art, (7, 39, w - 8, h - 2), OLD_BRICK, 31, 4, 8)
    light = ((222, 150, 112), (190, 116, 86), (142, 80, 66))
    for y in range(44, h - 14, 12):       # corners of light brick
        for x0, x1 in ((7, 17 if (y // 12) % 2 else 13), (w - (18 if (y // 12) % 2 else 14), w - 8)):
            block(d, (x0, y, x1, y + 9), light)
    d.rectangle((6, 90, w - 7, 95), fill=INK)
    block(d, (7, 91, w - 8, 94), light)
    # roof
    d.polygon([(12, 6), (w - 13, 6), (w - 1, 40), (0, 40)], fill=INK)
    for y in range(7, 40):
        spread = (y - 6) * 12 / 34
        x0, x1 = round(13 - spread), round(w - 14 + spread)
        for x in range(x0, x1 + 1):
            wave = (x + 1) % 8
            c = L(ROOF_TILE) if wave in (2, 3) else D(ROOF_TILE) if wave in (7, 0) else B(ROOF_TILE)
            if (y - 7) % 7 == 6:
                c = D(ROOF_TILE)
            d.point((x, y), fill=c)
    speckle(art, (4, 8, w - 5, 38), [ROOF_TILE[0], ROOF_TILE[2]], 0.03, 7)
    d.line((12, 6, w - 13, 6), fill=L(ROOF_TILE))
    for x in (34, 116):
        d.rectangle((x, 0, x + 13, 18), fill=INK)
        bricks(art, (x + 1, 2, x + 12, 17), OLD_BRICK, x, 4, 6)
        d.rectangle((x - 1, 0, x + 14, 3), fill=INK)
        block(d, (x, 1, x + 13, 2), light)
    d.rectangle((0, 38, w - 1, 43), fill=INK)
    block(d, (1, 39, w - 2, 42), WOOD)
    for x in range(8, w - 6, 10):
        d.rectangle((x, 43, x + 3, 46), fill=INK)
        d.rectangle((x + 1, 43, x + 2, 45), fill=B(WOOD))
    under_eave(art, (7, 47, w - 8, 49))
    # windows with brown shutters, three over two and the door
    for y, xs in ((54, (24, 72, 120)), (100, (24, 120))):
        for x in xs:
            d.rectangle((x - 2, y - 4, x + 17, y - 1), fill=INK)
            d.rectangle((x - 1, y - 3, x + 16, y - 2), fill=L(light))
            pane(d, (x, y, x + 15, y + 25), DARK_GLASS, CREAM, (x + 7, x + 8))
            d.line((x + 1, y + 12, x + 14, y + 12), fill=B(CREAM))
            for sx in (x - 9, x + 17):
                d.rectangle((sx - 1, y - 1, sx + 7, y + 26), fill=INK)
                block(d, (sx, y, sx + 6, y + 25), ((172, 112, 78), (134, 82, 60), (94, 56, 48)))
                for yy in range(y + 3, y + 24, 3):
                    d.line((sx + 1, yy, sx + 5, yy), fill=rgba((94, 56, 48)))
            d.rectangle((x - 3, y + 27, x + 18, y + 30), fill=INK)
            d.rectangle((x - 2, y + 28, x + 17, y + 29), fill=B(light))
    cx = 80
    d.rectangle((cx - 15, 100, cx + 14, h - 1), fill=INK)
    d.rectangle((cx - 14, 101, cx + 13, 104), fill=L(light))
    pane(d, (cx - 11, 107, cx + 10, 113), WARM, WOOD, (cx,))
    for x in (cx - 12, cx):
        block(d, (x, 116, x + 11, h - 3), ((172, 112, 78), (134, 82, 60), (94, 56, 48)))
        d.rectangle((x + 3, 120, x + 8, 130), outline=rgba((94, 56, 48)))
        d.rectangle((x + 3, 134, x + 8, 144), outline=rgba((94, 56, 48)))
    # a lamp on a bracket
    d.line((101, 104, 106, 104), fill=INK)
    d.rectangle((103, 105, 109, 113), fill=INK)
    d.rectangle((104, 106, 108, 111), fill=rgba((255, 226, 140)))
    for x0, x1 in ((6, cx - 17), (cx + 16, w - 7)):
        d.rectangle((x0, h - 12, x1, h - 1), fill=INK)
        for x in range(x0 + 1, x1, 12):
            block(d, (x, h - 11, min(x + 10, x1 - 1), h - 2), STONE)
    shade_right(art, (7, 47, w - 8, h - 13), 0.86, 3)
    return art


# ---------------------------------------------------------------- things


def water_jet():
    """A tall jet of a lake, falling in drops round a ring of foam."""
    art, d = sheet(48, 72)
    for k, a in ((22, 90), (16, 150)):
        d.ellipse((24 - k, 64 - k // 3 - 2, 24 + k, 64 + k // 3 - 2), outline=(236, 248, 255, a + 60))
    d.ellipse((13, 58, 35, 67), fill=B(WATER))
    d.ellipse((15, 58, 33, 65), fill=L(WATER))
    d.ellipse((18, 59, 30, 64), fill=L(WHITE))
    rng = random.Random(5)
    for y in range(6, 62):
        half = 1 + (0 if y < 20 else 1 if y < 44 else 2)
        d.line((24 - half, y, 24 + half - 1, y), fill=L(WHITE))
        d.point((24 + half - 1, y), fill=L(WATER))
    for side in (-1, 1):           # the plumes falling back
        for reach, top in ((6, 10), (10, 18), (15, 30)):
            for i in range(26):
                t = i / 25
                x = 24 + side * reach * math.sin(t * math.pi / 2)
                y = top - 6 * math.sin(t * math.pi) + t * t * (60 - top)
                if rng.random() < 0.8:
                    d.point((round(x), round(y)), fill=L(WHITE) if rng.random() < 0.6 else L(WATER))
                    if rng.random() < 0.4:
                        d.point((round(x), round(y) + 1), fill=B(WATER))
    d.ellipse((21, 2, 26, 8), fill=L(WHITE))
    return art


def tamarisk():
    """A tamarisk in flower: a feathery round pink bush on thin stems."""
    art, d = sheet(48, 60)
    for x0, x1 in ((20, 14), (24, 24), (27, 34)):
        d.line((24, 56, (x0 + x1) // 2, 40), fill=B(TRUNK), width=2)
    rng = random.Random(9)
    px = art.load()
    clumps = [(24, 22, 17), (13, 30, 11), (35, 30, 11), (18, 15, 10), (31, 14, 10), (24, 36, 11)]
    for y in range(48):
        for x in range(48):
            depth, cx, cy, r = max((1 - math.hypot(x - cx, y - cy) / r, cx, cy, r) for cx, cy, r in clumps)
            if depth < 0 or (depth < 0.14 and rng.random() < 0.45):
                continue
            t = -(x - cx) / r * 0.5 - (y - cy) / r * 0.7 - (y - 24) / 44 + (rng.random() - 0.5) * 0.7
            px[x, y] = rgba(TAMARISK[0 if t > 0.4 else 1 if t > -0.3 else 2]) if rng.random() > 0.08 else B(OLIVE_LEAF)
    return grounded(outlined(art), (10, 50, 40, 59))


def goal_posts():
    """A lone goal with no net, its paint worn."""
    art, d = sheet(64, 44)
    for x in (4, 56):
        d.rectangle((x, 4, x + 3, 40), fill=B(WHITE))
        d.line((x, 4, x, 40), fill=L(WHITE))
        d.line((x + 3, 10, x + 3, 40), fill=D(WHITE))
    d.rectangle((4, 4, 59, 7), fill=B(WHITE))
    d.line((4, 4, 59, 4), fill=L(WHITE))
    d.point((22, 6), fill=B(IRON))
    d.point((23, 6), fill=B(IRON))
    d.point((41, 5), fill=B(IRON))
    d.point((57, 30), fill=B(IRON))
    return grounded(outlined(art), (1, 36, 63, 43))


def wooden_castle():
    """The square's playground: a yellow wooden castle with two towers, a slide and a swing of ropes."""
    art, d = sheet(88, 88)
    gold = ((255, 222, 112), (232, 178, 62), (176, 120, 46))
    # bridge between the towers
    d.rectangle((26, 44, 62, 50), fill=B(WOOD))
    for x in range(26, 62, 5):
        d.line((x, 44, x, 50), fill=D(WOOD))
    for x in range(28, 62, 6):
        d.line((x, 34, x, 44), fill=B(gold))
    d.line((26, 34, 62, 34), fill=L(gold))
    for x0 in (8, 56):
        for x in (x0, x0 + 18):
            block(d, (x, 26, x + 3, 80), WOOD)
        block(d, (x0, 32, x0 + 21, 50), gold)
        for x in range(x0 + 4, x0 + 20, 5):
            d.line((x, 33, x, 49), fill=D(gold))
        d.rectangle((x0 + 7, 37, x0 + 14, 49), fill=INK)
        d.pieslice((x0 + 7, 33, x0 + 14, 41), 180, 360, fill=INK)
        for x in range(x0 - 1, x0 + 22, 6):       # battlements
            block(d, (x, 25, x + 3, 31), gold)
        d.polygon([(x0 - 2, 25), (x0 + 11, 6), (x0 + 23, 25)], fill=B(FRAME))
        d.polygon([(x0, 24), (x0 + 11, 8), (x0 + 11, 24)], fill=L(FRAME))
    d.line((67, 1, 67, 7), fill=INK)
    d.polygon([(68, 1), (76, 3), (68, 6)], fill=B(SKY))
    # the slide, and a ladder
    d.polygon([(30, 50), (40, 50), (48, 80), (36, 80)], fill=B(SKY))
    d.line((31, 50, 37, 79), fill=L(SKY))
    d.line((40, 50, 48, 79), fill=D(SKY))
    for y in range(54, 80, 6):
        d.line((11, y, 26, y), fill=B(WOOD))
    return grounded(outlined(art), (4, 70, 84, 87))


def ducks():
    """Two white ducks and a green-headed one, afloat."""
    art, d = sheet(48, 32)
    green = ((120, 196, 130), (54, 140, 90), (34, 96, 70))
    brown = ((214, 190, 160), (172, 142, 116), (124, 98, 88))
    for x, y, body, head, flip in ((4, 8, WHITE, WHITE, 1), (26, 4, brown, green, -1), (18, 17, WHITE, WHITE, 1)):
        ball(d, (x, y + 4, x + 14, y + 11), body)
        hx = x + 11 if flip > 0 else x - 1
        ball(d, (hx, y - 1, hx + 5, y + 5), head)
        d.point((hx + (4 if flip > 0 else 1), y + 1), fill=INK)
        bx = hx + 6 if flip > 0 else hx - 2
        d.rectangle((bx, y + 2, bx + 1, y + 3), fill=rgba((244, 160, 50)))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    for x, y in ((3, 21), (27, 17), (17, 30)):
        d.line((x, y, x + 16, y), fill=(230, 246, 255, 200))
    return art


def slabs():
    """The square's paving, a pattern of four tiles by four: pale slabs between grey bands."""
    art, d = sheet(128, 128)
    rng = random.Random(17)
    for y in range(0, 128, 16):
        for x in range(0, 128, 16):
            band = x == 0 or y == 0
            base = (188, 182, 180) if band else rng.choice(((230, 216, 188), (224, 208, 178), (234, 222, 198), (228, 212, 184)))
            d.rectangle((x, y, x + 15, y + 15), fill=rgba(base))
            d.line((x, y, x + 15, y), fill=rgba(tuple(min(255, c + 12) for c in base)))
            d.line((x, y, x, y + 15), fill=rgba(tuple(min(255, c + 12) for c in base)))
            d.line((x, y + 15, x + 15, y + 15), fill=rgba(tuple(c - 26 for c in base)))
            d.line((x + 15, y, x + 15, y + 15), fill=rgba(tuple(c - 26 for c in base)))
    speckle(art, (0, 0, 127, 127), [(206, 192, 166), (240, 230, 208)], 0.012, 2)
    return art


# ---------------------------------------------------------------- the hospital's rock, the Woman, the wetland

SLATY = [(34, 36, 46), (52, 56, 68), (74, 78, 92), (100, 106, 120), (134, 140, 152), (176, 180, 188)]
DARK_BRONZE = [(30, 34, 38), (44, 50, 54), (62, 70, 72), (86, 94, 92), (116, 124, 118), (156, 162, 150)]
MUD = [(120, 96, 74), (150, 122, 92), (176, 148, 112), (198, 172, 134), (216, 194, 156)]


def stepped(ramp, light, x, y):
    """The colour of `ramp`, dark to light, for a `light` of 0 to 1 at pixel (x, y), its steps joined by dots."""
    at = max(0.0, min(0.999, light)) * (len(ramp) - 1)
    over = ((at - int(at)) - 0.5) * 3 + 0.5
    return rgba(ramp[min(int(at) + (1 if over * 16 > BAYER[y % 4][x % 4] else 0), len(ramp) - 1)])


def hospital_rock():
    """A rough block of dark grey rock with pale veins on a bed of white gravel, and two thin white masts behind it,
    72 x 116."""
    art, d = sheet(72, 116)
    r = random.Random("rock")
    for x, top in ((20, 4), (52, 14)):
        d.rectangle((x - 2, top, x + 2, 98), fill=INK)
        d.rectangle((x - 1, top + 1, x + 1, 98), fill=B(WHITE))
        d.line((x - 1, top + 1, x - 1, 98), fill=L(WHITE))
        d.line((x + 1, top + 1, x + 1, 98), fill=D(WHITE))
    bed = Image.new("RGBA", art.size, CLEAR)
    b = ImageDraw.Draw(bed)
    b.ellipse((0, 88, 71, 115), fill=rgba((206, 204, 198)))
    for _ in range(420):
        x, y = r.randrange(72), r.randrange(88, 116)
        if ((x - 35.5) / 35) ** 2 + ((y - 101.5) / 13) ** 2 < 0.96:
            b.point((x, y), fill=rgba(r.choice(((246, 244, 238), (232, 230, 224), (168, 166, 166)))))
    outline = [(9, 104), (12, 84), (19, 66), (24, 50), (31, 44), (37, 47), (44, 41), (50, 52), (56, 64), (59, 82), (64, 104), (48, 109), (24, 109)]
    facets = [([(9, 104), (12, 84), (19, 66), (24, 50), (31, 44), (29, 70), (24, 109)], 0.62), ([(31, 44), (37, 47), (40, 74), (36, 109), (24, 109), (29, 70)], 0.44),
              ([(37, 47), (44, 41), (50, 52), (48, 78), (50, 109), (36, 109), (40, 74)], 0.3), ([(50, 52), (56, 64), (59, 82), (64, 104), (50, 109), (48, 78)], 0.14)]
    rock, k = sheet(72, 116)
    k.polygon(outline, fill=rgba(SLATY[1]))
    px = rock.load()
    for points, light in facets:
        hold = Image.new("L", art.size, 0)
        ImageDraw.Draw(hold).polygon(points, fill=255)
        h = hold.load()
        for y in range(40, 110):
            for x in range(72):
                if h[x, y]:
                    px[x, y] = stepped(SLATY, light + 0.1 * math.sin(x / 2.6 + y / 5) + 0.07 * math.sin(y / 2.1) + r.uniform(-0.06, 0.06) - 0.12 * (y - 60) / 50, x, y)
    for line in ([(16, 78), (24, 74), (33, 79), (45, 70), (55, 74)], [(27, 56), (33, 64), (31, 76)], [(42, 88), (47, 96), (58, 94)]):
        k.line(line, fill=rgba((206, 208, 210)))
    rock = outlined(rock)
    for piece in (art, rock):
        bed.alpha_composite(piece)
    return bed


def bronze_woman():
    """La Mujer de Coslada: a huge woman of dark bronze who comes out of the ground from the waist up, in a plain bodice,
    her arms at her sides and her face to the sky, on a very low slab, 72 x 118."""
    wide, high = 72, 118
    art, d = sheet(wide, high)
    px = art.load()
    base = 104

    def ball_at(cx, cy, cz, rx, ry, rz):
        def hit(x, y):
            k = 1 - ((x - cx) / rx) ** 2 - ((y - cy) / ry) ** 2
            if k <= 0:
                return None
            z = math.sqrt(k)
            return cz + rz * z, ((x - cx) / rx ** 2, (y - cy) / ry ** 2, z / rz)
        return hit

    def limb(a, b, ra, rb, cz=0.0, flat=1.0):
        """A tapering limb from `a` to `b`, as deep as `flat` times its half width."""
        def hit(x, y):
            dx, dy = b[0] - a[0], b[1] - a[1]
            t = max(0.0, min(1.0, ((x - a[0]) * dx + (y - a[1]) * dy) / (dx * dx + dy * dy)))
            ox, oy, rad = x - a[0] - t * dx, y - a[1] - t * dy, ra + (rb - ra) * t
            k = 1 - (ox * ox + oy * oy) / rad ** 2
            if k <= 0:
                return None
            return cz + rad * flat * math.sqrt(k), (ox / rad, oy / rad, math.sqrt(k) / flat)
        return hit
    parts = [
        limb((36, 60), (36, 100), 17.5, 14.5, 0, 0.75),
        limb((24, 57), (48, 57), 8.5, 8.5, 1, 0.8),
        limb((17, 60), (10, 104), 7.5, 5.5, 1), limb((55, 60), (62, 104), 7.5, 5.5, 1),
        limb((36, 34), (36, 56), 7, 8, 3),
        ball_at(36, 20, 6, 11, 15.5, 12),
        ball_at(36, 27, 14, 7, 7, 6),
    ]
    sun = (-0.5, -0.62, 0.6)
    for y in range(base):
        for x in range(wide):
            best = None
            for part in parts:
                got = part(x + 0.5, y + 0.5)
                if got and (best is None or got[0] > best[0]):
                    best = got
            if best is None:
                continue
            n = best[1]
            size = math.sqrt(sum(v * v for v in n))
            light = sum(p * q for p, q in zip(n, sun)) / size
            streak = 0.05 * math.sin(x * 1.7) * math.sin(x / 3.1 + 2) if y > 30 else 0
            px[x, y] = stepped(DARK_BRONZE, 0.36 + 0.6 * light + streak, x, y)
    ink, low, lit = rgba(DARK_BRONZE[0]), rgba(DARK_BRONZE[1]), rgba(DARK_BRONZE[4])
    # the face, foreshortened as it looks up: chin, mouth, nose and closed brow high on it
    d.arc((29, 22, 43, 34), 25, 155, fill=low)
    d.line((33, 24, 39, 24), fill=ink)
    d.line((34, 25, 38, 25), fill=lit)
    d.line((34, 19, 38, 19), fill=ink)
    d.line((35, 12, 35, 18), fill=lit)
    d.line((37, 13, 37, 18), fill=low)
    for x in (29, 40):
        d.line((x, 14, x + 3, 14), fill=ink)
        d.line((x, 12, x + 3, 11 if x > 36 else 12), fill=low)
        d.line((x, 15, x + 3, 15), fill=lit)
    d.arc((25, 4, 47, 26), 185, 355, fill=low)
    # the bodice: a wide neckline and its straps
    d.arc((22, 44, 50, 62), 20, 160, fill=ink)
    d.arc((22, 45, 50, 63), 20, 160, fill=lit)
    for x0, x1 in ((24, 21), (48, 51)):
        d.line((x0, 51, x1, 59), fill=low)
    art = outlined(art)
    whole, w = sheet(wide, high)
    w.polygon([(2, base - 3), (69, base - 3), (71, base + 5), (0, base + 5)], fill=INK)
    w.polygon([(3, base - 2), (68, base - 2), (70, base + 2), (1, base + 2)], fill=L(SANDSTONE))
    w.rectangle((1, base + 3, 70, base + 4), fill=D(SANDSTONE))
    w.ellipse((14, base - 3, 69, base + 2), fill=D(SANDSTONE))
    whole.alpha_composite(art)
    return whole


def small_roundabout():
    """The roundabout of the Woman, laid on the street: the road that goes round, its kerbs and an island of low grass
    with a paved ring, 256 x 128. Clear outside, where the street's own ground shows."""
    art, d = sheet(256, 128)
    px = art.load()
    r = random.Random("roundabout")
    grain = [[r.uniform(0, 1) for _ in range(256)] for _ in range(128)]
    lawn = ((150, 208, 112), (116, 184, 96), (84, 150, 84))
    for y in range(128):
        for x in range(256):
            dx, dy = x + 0.5 - 128, y + 0.5 - 64
            outer = math.hypot(dx / 94, dy / 61)
            inner = math.hypot(dx / 55, dy / 31)
            # the corner that holds a sign stays the street's own
            if outer >= 1 or (x >= 192 and y >= 96):
                continue
            g = grain[y // 2][x // 2]
            tone = (112, 118, 142) if g < 0.05 else (134, 140, 162) if g > 0.95 else (122, 128, 152)
            if 24 <= y < 104 and outer > 0.94 and (x < 96 or x >= 160) and 32 <= y < 96:
                pass
            elif outer > 0.965:
                tone = (232, 224, 210) if dy < 0 else (170, 160, 150)
            elif outer > 0.94:
                tone = (96, 100, 124)
            if inner < 1:
                if inner > 0.92:
                    tone = INK[:3] if inner > 0.975 else (240, 234, 222) if dy > 0 else (206, 198, 186)
                elif inner > 0.5:
                    tone = lawn[1] if g < 0.7 else lawn[0] if g < 0.88 else lawn[2]
                else:
                    tone = (232, 220, 196) if g < 0.8 else (214, 200, 176)
                    if x % 12 == 0 or y % 8 == 0:
                        tone = (204, 190, 166)
            elif inner < 1.09 and dy > -8:
                tone = (96, 100, 124)
            elif 1.36 < inner < 1.41 and (math.degrees(math.atan2(dy / 31, dx / 55)) % 24) < 13:
                tone = (228, 230, 236)
            px[x, y] = rgba(tone)
    return art


# The lagoon of the Humedal as the map lays it, from tile SHORE_AT: "w" water, "k" boards, "." bank.
SHORE_AT = (2, 5)
LAGOON = (
    "..................",
    "........kkk.......",
    "...wwwwwkkwwwww...",
    "..wwwwwwkkkwwwww..",
    "..wwwwwwkkkkkkkkk.",
    "..wwwwwwkkwwwwww..",
    "...wwwwkkkwwwww...",
    "....www.kk.www....",
    "........kk........",
    "..................",
)
PLATE = 24


def dry_shore():
    """The rim the lagoon of the Humedal leaves as it dries: mud cracked in plates round the water, laid from SHORE_AT."""
    across, down = len(LAGOON[0]), len(LAGOON)
    wide, high = across * 32, down * 32
    art, _d = sheet(wide, high)
    px = art.load()
    r = random.Random("shore")
    cells = {kind: [(x, y) for y in range(down) for x in range(across) if LAGOON[y][x] in kind] for kind in ("w", "k", ".")}

    def gap(gx, gy, tile):
        """How far a point is from a tile, in tiles."""
        return math.hypot(max(tile[0] - gx, gx - tile[0] - 1, 0), max(tile[1] - gy, gy - tile[1] - 1, 0))
    seeds = {}
    for _ in range(wide * high // 88):
        x, y = r.uniform(-8, wide + 8), r.uniform(-8, high + 8)
        seeds.setdefault((int(x // PLATE), int(y // PLATE)), []).append((x, y, r.uniform(-0.12, 0.12)))
    for y in range(high):
        for x in range(wide):
            gx, gy = x / 32, y / 32
            here = LAGOON[int(gy)][int(gx)]
            if here == "k" or any(gap(gx, gy, tile) < 0.05 for tile in cells["k"]):
                continue
            wave = 0.13 * math.sin(gx * 4.1 + gy) + 0.09 * math.sin(gy * 5.3 + 1) + 0.05 * math.sin(gx * 11)
            near = -min(gap(gx, gy, tile) for tile in cells["."]) if here == "w" else min(gap(gx, gy, tile) for tile in cells["w"])
            if not -0.2 + 0.5 * wave < near < 0.8 + 1.3 * wave:
                continue
            about = [s for i in (-1, 0, 1) for j in (-1, 0, 1) for s in seeds.get((x // PLATE + i, y // PLATE + j), [])]
            close = sorted((math.hypot(x - a, (y - b) * 1.3), lift) for a, b, lift in about)[:2]
            crack = close[1][0] - close[0][0] if len(close) > 1 else 9
            light = 0.62 + close[0][1] if close else 0.6
            tone = stepped(MUD, light - 1.5 * max(0.0, 0.1 - near), x, y)
            if crack < 1.1:
                tone = rgba(MUD[0] if near > 0.1 else (96, 78, 66))
            px[x, y] = tone
    return art


THATCH = ((226, 200, 140), (190, 158, 100), (138, 108, 72))
OLD_WOOD = ((190, 158, 124), (150, 118, 92), (104, 78, 68))


def bird_hide():
    """The bird hide of the lagoon: a cabin of old boards on posts over the water, under a deep roof of cut reed, with a long
    slit to look through and two eyes that look back, 96 x 128."""
    art, d = sheet(96, 128)
    r = random.Random("hide")
    for x in (10, 30, 60, 80):
        d.rectangle((x, 96, x + 5, 121), fill=INK)
        d.rectangle((x + 1, 96, x + 4, 120), fill=B(OLD_WOOD))
        d.line((x + 1, 96, x + 1, 120), fill=L(OLD_WOOD))
    for a, b in (((14, 118), (32, 100)), ((64, 100), (82, 118))):
        d.line((*a, *b), fill=INK, width=4)
        d.line((*a, *b), fill=D(OLD_WOOD), width=2)
    d.rectangle((6, 48, 89, 100), fill=INK)
    for i, y in enumerate(range(49, 99, 7)):
        d.rectangle((7, y, 88, y + 6), fill=B(OLD_WOOD))
        d.line((7, y, 88, y), fill=L(OLD_WOOD))
        d.line((7, y + 6, 88, y + 6), fill=D(OLD_WOOD))
        for _ in range(5):
            x = r.randrange(9, 80)
            d.line((x, y + 3, x + r.randrange(3, 9), y + 3), fill=D(OLD_WOOD))
        d.line((20 + 23 * (i % 3), y, 20 + 23 * (i % 3), y + 6), fill=D(OLD_WOOD))
    under_eave(art, (7, 49, 88, 60), 0.62)
    d.rectangle((14, 64, 81, 75), fill=INK)
    d.rectangle((16, 66, 79, 73), fill=(26, 24, 38, 255))
    for x in (43, 50):
        d.rectangle((x, 68, x + 3, 71), fill=(250, 248, 236, 255))
        d.rectangle((x + 1, 69, x + 2, 71), fill=INK)
    d.rectangle((12, 76, 83, 79), fill=INK)
    d.line((13, 77, 82, 77), fill=L(PALE_WOOD))
    d.line((13, 78, 82, 78), fill=B(PALE_WOOD))
    d.rectangle((2, 100, 93, 106), fill=INK)
    d.rectangle((3, 101, 92, 103), fill=L(OLD_WOOD))
    d.rectangle((3, 104, 92, 105), fill=D(OLD_WOOD))
    for y in range(6, 56):
        t = (y - 6) / 49
        half = 24 + 23 * t
        edge = r.choice((0, 0, 1, 2)) if y > 6 else 0
        for x in range(round(47 - half) + edge, round(48 + half) - edge + 1):
            stem = (x * 7 + (y // 9) * 5) % 9
            tone = L(THATCH) if stem in (0, 1, 4) else D(THATCH) if stem in (6,) or y % 14 == 13 else B(THATCH)
            if x > 47 + half * 0.55 and tone != D(THATCH):
                tone = rgba(mix(tone[:3], THATCH[2], 0.4))
            art.putpixel((max(0, min(95, x)), y), tone)
    for x in range(2, 94):
        for i in range(r.choice((0, 1, 2, 3, 4))):
            if art.getpixel((x, 55))[3]:
                art.putpixel((x, 56 + i), D(THATCH) if i % 2 else B(THATCH))
    d.rectangle((22, 3, 73, 9), fill=INK)
    for x in range(23, 73):
        d.line((x, 4, x, 8), fill=L(THATCH) if x % 6 < 3 else B(THATCH))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    for x in (10, 30, 60, 80):
        d.line((x - 4, 122, x + 9, 122), fill=(230, 246, 255, 200))
    return art


def stork_nest():
    """The storks of the lagoon at home: a great nest of sticks on a platform at the top of a wooden pole, one standing and one
    sitting, 72 x 152."""
    art, d = sheet(72, 152)
    r = random.Random("nest")
    d.rectangle((33, 66, 39, 145), fill=B(OLD_WOOD))
    d.line((33, 66, 33, 145), fill=L(OLD_WOOD), width=2)
    d.line((39, 66, 39, 145), fill=D(OLD_WOOD))
    for y in range(78, 140, 13):
        d.line((35, y, 35, y + 5), fill=D(OLD_WOOD))
    for x0, x1 in ((16, 34), (56, 38)):
        d.line((x0, 66, x1, 84), fill=B(OLD_WOOD), width=3)
    d.rectangle((12, 62, 60, 66), fill=B(OLD_WOOD))
    d.line((12, 62, 60, 62), fill=L(OLD_WOOD))
    white = ((255, 255, 250), (236, 236, 232), (190, 194, 204))
    beak = (226, 86, 54, 255)
    # the sitting one, only its back, neck and head over the rim
    ball(d, (36, 34, 58, 50), white)
    d.polygon([(48, 38), (62, 44), (50, 49)], fill=(48, 46, 58, 255))
    d.line((40, 38, 38, 26), fill=B(white), width=4)
    ball(d, (35, 20, 42, 27), white)
    d.line((35, 24, 26, 27), fill=beak, width=2)
    d.point((37, 23), fill=INK)
    # the standing one
    for x in (21, 26):
        d.line((x, 36, x, 50), fill=beak, width=2)
    ball(d, (12, 22, 33, 38), white)
    d.polygon([(14, 26), (4, 38), (24, 37)], fill=(48, 46, 58, 255))
    d.line((29, 26, 31, 12), fill=B(white), width=4)
    ball(d, (28, 5, 36, 13), white)
    d.line((36, 9, 47, 12), fill=beak, width=2)
    d.point((33, 8), fill=INK)
    for _ in range(150):
        x, y = r.uniform(10, 60), r.uniform(48, 62)
        if abs(x - 36) > 26 - (y - 48) * 0.5:
            continue
        lean = r.uniform(-3, 3)
        d.line((x - 6, y - lean, x + 6, y + lean), fill=rgba(r.choice(((112, 84, 66), (150, 118, 86), (184, 152, 108), (86, 62, 54)))))
    return grounded(outlined(art), (24, 142, 50, 151))


def kite_pine():
    """A pine of the rows with a red kite caught in its crown, 80 x 116."""
    art, _ = sheet(80, 116)
    art.alpha_composite(park_pine(100), (0, 16))
    kite, d = sheet(80, 116)
    d.polygon([(52, 2), (64, 14), (54, 32), (43, 15)], fill=B(RED))
    d.polygon([(52, 2), (43, 15), (53, 15)], fill=L(RED))
    d.polygon([(53, 15), (64, 14), (54, 32)], fill=D(RED))
    d.line((52, 2, 54, 32), fill=B(YELLOW))
    d.line((43, 15, 64, 14), fill=B(YELLOW))
    for i, (x, y) in enumerate(((55, 36), (58, 42), (56, 48), (59, 54))):
        d.polygon([(x - 3, y - 2), (x + 3, y + 2), (x + 3, y - 2), (x - 3, y + 2)], fill=B(YELLOW) if i % 2 else L(RED))
    art.alpha_composite(outlined(kite))
    return art


def park_pine(high):
    """An Aleppo pine of a park wood: a bare dark trunk and, on top, a flat wide crown in tufts, 80 x `high`."""
    art, d = sheet(80, high)
    r = random.Random("park pine")
    foot = high - 4
    bark = ((132, 108, 96), (92, 74, 72), (58, 48, 54))

    def lean(y):
        return round(3 * math.sin((foot - y) / 34))
    for y in range(26, foot + 1):
        half = 3 if y < foot - 8 else 3 + (y - foot + 9) // 3
        x = 39 + lean(y)
        d.line((x - half, y, x + half, y), fill=INK)
        d.line((x - half + 1, y, x + half - 1, y), fill=B(bark))
        d.point((x - half + 1, y), fill=L(bark))
        d.point((x + half - 1, y), fill=D(bark))
        if y % 5 == 0:
            d.point((x, y), fill=D(bark))
    for x0, y0, x1, y1 in ((41, 44, 20, 26), (41, 39, 62, 25)):
        d.line((x0, y0, x1, y1), fill=INK, width=4)
        d.line((x0, y0, x1, y1), fill=B(bark), width=2)
    leaf = [(42, 74, 56), (62, 102, 62), (92, 134, 68), (128, 164, 78), (168, 194, 100)]
    tufts = []
    while len(tufts) < 130:
        x, y = r.uniform(5, 75), r.uniform(5, 28)
        if ((x - 40) / 34) ** 2 + ((y - 17) / 11.5) ** 2 < 1:
            tufts.append((round(x), round(y + 2.4 * math.sin(x / 7))))
    for x, y in tufts:
        d.ellipse((x - 5, y - 3, x + 5, y + 4), fill=INK)
    for x, y in tufts:
        d.ellipse((x - 4, y - 2, x + 4, y + 3), fill=rgba(leaf[0]))
    for x, y in sorted(tufts, key=lambda at: -at[1]):
        light = max(1, min(4, round(3.7 - (y - 8) / 7 - (x - 40) / 32)))
        d.ellipse((x - 3, y - 3, x + 3, y), fill=rgba(leaf[light - 1]))
        d.line((x - 2, y - 3, x + 1, y - 3), fill=rgba(leaf[light]))
        d.point((x - 1, y - 2), fill=rgba(leaf[light]))
    return grounded(art, (22, high - 9, 60, high - 1))


LETTERS = {"N": "110101101101101", "A": "010101111101101", "T": "111010010010010", "U": "101101101101111",
           "R": "110101110101101", "L": "100100100100111", "I": "111010010010111", "O": "111101101101111"}


def nature_centre():
    """The nature centre of the park: one low storey of glass between white posts that lean in pairs, under
    a thin flat roof that tilts a little and flies past its walls, and at its right end a plain cream wall
    with its name over a glass door, 160 x 64."""
    w, h = 160, 64
    art, d = sheet(w, h)
    foot = h - 3
    wall = 108      # where the glass ends and the plain wall starts
    top = lambda x: 15 + round(x * 5 / w)
    # the glass, one pane between each two bars, the green floor seen through it
    d.rectangle((6, 18, wall, foot), fill=INK)
    for x in range(7, wall - 3, 9):
        d.rectangle((x, 19, x + 7, foot - 4), fill=B(GREEN_GLASS))
        d.rectangle((x, foot - 12, x + 7, foot - 4), fill=rgba((150, 178, 104)))
        d.line((x, foot - 13, x + 7, foot - 13), fill=D(GREEN_GLASS))
        for y in range(20, foot - 5):
            for k in range(8):
                if (x + k + y) % 31 in (4, 5, 6, 9):
                    d.point((x + k, y), fill=L(GREEN_GLASS))
    d.rectangle((7, foot - 3, wall - 1, foot - 1), fill=B(STONE))
    d.line((7, foot - 3, wall - 1, foot - 3), fill=L(STONE))
    # the plain end wall, its door and its name
    d.rectangle((wall, 18, w - 5, foot), fill=INK)
    block(d, (wall + 1, 19, w - 6, foot - 1), CREAM)
    for y in range(31, foot - 1):
        d.line((w - 9, y, w - 6, y), fill=D(CREAM))
    pane(d, (124, foot - 23, 142, foot - 1), GREEN_GLASS, STEEL, (133,))
    for i, letter in enumerate("NATURALARIO"):
        for k, on in enumerate(LETTERS[letter]):
            if on == "1":
                d.point((wall + 2 + i * 4 + k % 3, 28 + k // 3), fill=D(STEEL))
    # the white posts, in leaning pairs
    for x in range(10, wall - 8, 24):
        for x0, x1 in ((x + 9, x), (x + 11, x + 20)):
            d.line((x0 - 1, foot, x1 - 1, 18), fill=INK, width=5)
            d.line((x0 - 1, foot - 1, x1 - 1, 18), fill=B(WHITE), width=3)
            d.line((x0 - 2, foot - 1, x1 - 2, 18), fill=L(WHITE))
    under_eave(art, (6, 18, w - 5, 24), 0.74)
    # the roof
    for x in range(w):
        y = top(x)
        d.line((x, y - 7, x, y + 3), fill=INK)
        if 0 < x < w - 1:
            d.line((x, y - 6, x, y - 3), fill=L(CANOPY) if x % 20 else B(CANOPY))
            d.line((x, y - 2, x, y + 1), fill=B(CANOPY))
            d.point((x, y + 2), fill=D(CANOPY))
    # dry grass at its foot
    rng = random.Random(4)
    for x in list(range(2, 118, 3)) + [147, 150, 153, 156]:
        high = rng.randint(3, 8)
        colour = rng.choice(((206, 184, 112), (176, 160, 88), (142, 142, 76)))
        d.line((x, foot + 1, x + rng.choice((-1, 0, 1)), foot + 1 - high), fill=rgba(colour))
        d.point((x + 1, foot), fill=rgba((112, 118, 66)))
    return art


PICTURES = {
    "naturalario": (BUILDINGS, nature_centre),
    "roca_hospital": (BUILDINGS, hospital_rock),
    "mujer_coslada": (BUILDINGS, bronze_woman),
    "rotonda_mujer": (BUILDINGS, small_roundabout),
    "orilla_humedal": (BUILDINGS, dry_shore),
    "observatorio_aves_3": (BUILDINGS, bird_hide),
    "nido_ciguena": (OBJECTS, stork_nest),
    "pino_cometa": (OBJECTS, kite_pine),
    "pino_carrasco": (OBJECTS, lambda: park_pine(100)),
    "pino_carrasco_bajo": (OBJECTS, lambda: park_pine(74)),
    "ayuntamiento_coslada_7": (BUILDINGS, town_hall),
    "soportal_5": (BUILDINGS, lambda: arcade(5)),
    "soportal_tienda_4": (BUILDINGS, lambda: arcade(4, "tienda")),
    "soportal_vet_4": (BUILDINGS, lambda: arcade(4, "vet")),
    "estacion_central_7": (BUILDINGS, glass_station),
    "iglesia_sanpedro_6": (BUILDINGS, parish),
    "bloque_puerto_6": (BUILDINGS, lambda: port_block(((222, 150, 116), (194, 120, 92), (146, 86, 70)), (86, 140, 190), 1)),
    "bloque_puerto2_6": (BUILDINGS, lambda: port_block(((244, 228, 192), (224, 202, 162), (182, 158, 122)), (206, 104, 84), 2)),
    "bloque_puerto3_6": (BUILDINGS, lambda: port_block(((202, 200, 200), (174, 170, 172), (134, 130, 138)), (92, 158, 124), 3)),
    "velodromo_8": (BUILDINGS, velodrome),
    "olivo_anillo_3": (BUILDINGS, ringed_olive),
    "grada_lago_3": (BUILDINGS, lake_steps),
    "baranda_lago": (BUILDINGS, deck_rail),
    "torre_ladrillo_4": (BUILDINGS, brick_tower),
    "torres_gemelas_4": (BUILDINGS, twin_towers),
    "biblioteca_lago_6": (BUILDINGS, lake_library),
    "estacion_sanfernando_9": (BUILDINGS, long_station),
    "estacion_vieja_5": (BUILDINGS, old_station_house),
    "chorro": (OBJECTS, water_jet),
    "tamarisco": (OBJECTS, tamarisk),
    "porteria_vieja": (OBJECTS, goal_posts),
    "castillo_madera": (OBJECTS, wooden_castle),
    "patos_lago": (OBJECTS, ducks),
    "losas": (ASSETS / "tiles", slabs),
}


def main(names):
    for name in names or PICTURES:
        folder, draw = PICTURES[name]
        draw().save(folder / (name + ".png"))


if __name__ == "__main__":
    main(sys.argv[1:])
