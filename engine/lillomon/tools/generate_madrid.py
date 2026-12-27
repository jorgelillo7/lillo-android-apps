"""Draws what stands by the lake of the Casa de Campo, at the fair and in the Puerta del Sol: the jet, the
boats, the boathouse and the information hut; the strings of bulbs; the Casa de los Sellos with its clock
tower, the terraces round the square, the rider in his pool, the white statue on her column, the glass
dome, the barriers of the works, the paving and the person who stands still for a living.

    .venv/bin/python engine/lillomon/tools/generate_madrid.py [name ...]
"""
import math
import random
import sys

from PIL import Image, ImageDraw

from generate_casa import rubber_stamp
from kit import (ASSETS, BUILDINGS, CHURCH_BRICK, CLEAR, INK, IRON, LEAF, OBJECTS, PALE_WOOD, STONE,
                 WOOD, YELLOW, B, D, L, ashlar, ball, block, bricks, grounded, mix, outlined, rgba, sheet, speckle)

CREAM = ((250, 240, 216), (236, 222, 192), (204, 186, 152))
TRIM = ((255, 252, 242), (244, 238, 222), (206, 198, 178))
GREY_STONE = ((218, 214, 206), (188, 183, 174), (142, 136, 130))
SHUTTER = ((250, 250, 244), (226, 228, 222), (176, 182, 182))
PANE = ((150, 190, 204), (86, 118, 138), (52, 70, 92))
RAILING = ((92, 90, 104), (58, 56, 70), (36, 34, 48))
TILES = ((222, 128, 92), (188, 94, 66), (138, 64, 52))
BRONZE = ((132, 182, 156), (78, 126, 108), (42, 78, 74))
WHITE_STONE = ((255, 253, 246), (232, 226, 214), (184, 176, 168))
POOL = ((190, 226, 240), (124, 182, 214), (78, 132, 178))
GLAZE = ((226, 246, 248), (164, 208, 218), (100, 152, 170))
STEEL = ((248, 250, 252), (206, 214, 222), (138, 150, 166))
JET = ((255, 255, 255), (204, 232, 250), (150, 200, 238))
HULL = ((255, 255, 252), (232, 234, 232), (176, 184, 194))
GUNWALE = ((246, 110, 92), (212, 58, 50), (146, 36, 46))
BOARDS = ((222, 178, 124), (186, 138, 90), (134, 94, 66))
GRANITE = ((226, 224, 222), (208, 205, 204), (180, 177, 178))
TOWN_STONE = ((250, 246, 234), (226, 220, 204), (182, 174, 160))
OLD_GLASS = ((150, 206, 200), (94, 146, 146), (56, 92, 104))
LEAD = ((150, 160, 172), (104, 112, 126), (66, 72, 88))
SETTS = ((194, 191, 193), (178, 175, 179), (158, 155, 161))


def tall_window(d, cx, y0, y1, seed, arch=False):
    """A French window with its white shutters folded back and an iron balcony."""
    rng = random.Random(seed)
    if arch:
        d.pieslice((cx - 7, y0 - 7, cx + 7, y0 + 7), 180, 360, fill=INK)
        d.pieslice((cx - 6, y0 - 6, cx + 6, y0 + 6), 180, 360, fill=L(TRIM))
        d.pieslice((cx - 4, y0 - 4, cx + 4, y0 + 4), 180, 360, fill=D(PANE))
    else:
        d.rectangle((cx - 8, y0 - 4, cx + 8, y0 - 1), fill=B(TRIM))
        d.line((cx - 8, y0 - 4, cx + 8, y0 - 4), fill=L(TRIM))
        d.line((cx - 7, y0, cx + 7, y0), fill=D(CREAM))
    d.rectangle((cx - 6, y0, cx + 6, y1), fill=rgba(mix(TRIM[2], INK[:3], 0.25)))
    d.rectangle((cx - 5, y0 + 1, cx + 5, y1), fill=B(TRIM))
    d.rectangle((cx - 4, y0 + 1, cx + 4, y1), fill=D(PANE))
    shut = rng.random()
    if shut < 0.3:
        for x0 in (cx - 4, cx + 1):
            d.rectangle((x0, y0 + 1, x0 + 3, y1), fill=B(SHUTTER))
            for y in range(y0 + 3, y1, 2):
                d.line((x0, y, x0 + 3, y), fill=D(SHUTTER))
    else:
        d.polygon([(cx - 3, y0 + 2), (cx, y0 + 2), (cx - 3, y0 + 8)], fill=B(PANE))
        d.line((cx - 2, y0 + 3, cx - 3, y0 + 5), fill=L(PANE))
        d.line((cx, y0 + 1, cx, y1), fill=B(TRIM))
        for x0 in (cx - 6, cx + 5):
            d.rectangle((x0, y0 + 1, x0 + 1, y1), fill=B(SHUTTER))
            for y in range(y0 + 3, y1, 3):
                d.point((x0, y), fill=D(SHUTTER))
    balcony(d, cx - 9, cx + 9, y1)


def balcony(d, x0, x1, foot):
    """An iron balcony, its rail 8 over `foot`, with its slab and the shade it throws."""
    d.rectangle((x0, foot, x1, foot + 1), fill=INK)
    d.line((x0 + 2, foot + 2, x1, foot + 2), fill=D(CREAM))
    d.line((x0 + 3, foot + 3, x1 - 1, foot + 3), fill=rgba(mix(CREAM[1], CREAM[2], 0.5)))
    d.line((x0, foot - 8, x1, foot - 8), fill=B(RAILING))
    for x in range(x0, x1 + 1, 2):
        d.line((x, foot - 7, x, foot - 1), fill=D(RAILING))
    d.line((x0, foot - 8, x0 + 4, foot - 8), fill=L(RAILING))


def terrace(tiles):
    """One of the houses that close the Puerta del Sol: grey stone below with its shutters down, a floor of arches,
    two of tall windows, every one with its iron balcony, and a white balustrade in front of the roof."""
    wide, high = tiles * 32, 206
    art, d = sheet(wide, high)
    rng = random.Random(f"terrace{tiles}")
    x1 = wide - 2
    d.rectangle((8, 2, x1 - 8, 12), fill=B(TILES))
    for x in range(8, x1 - 8, 5):
        d.line((x, 3, x, 12), fill=D(TILES))
        d.line((x + 1, 3, x + 1, 12), fill=L(TILES))
    d.line((8, 2, x1 - 8, 2), fill=L(TILES))
    for x in range(24, wide - 20, 64):
        block(d, (x, 0, x + 9, 10), CHURCH_BRICK)
        d.rectangle((x - 1, 0, x + 10, 1), fill=B(GREY_STONE))
    # the balustrade and the cornice
    d.rectangle((1, 9, x1, 20), fill=D(TRIM))
    for x in range(3, x1 - 1, 4):
        d.line((x, 12, x, 18), fill=L(TRIM))
        d.line((x + 1, 12, x + 1, 18), fill=B(TRIM))
    for x in list(range(1, x1 - 4, 32)) + [x1 - 5]:
        block(d, (x, 8, x + 5, 20), TRIM)
    d.rectangle((1, 9, x1, 11), fill=B(TRIM))
    d.line((1, 9, x1, 9), fill=L(TRIM))
    d.rectangle((0, 21, wide - 1, 25), fill=B(TRIM))
    d.line((0, 21, wide - 1, 21), fill=L(TRIM))
    d.line((0, 25, wide - 1, 25), fill=D(TRIM))
    for x in range(3, wide - 2, 5):
        d.rectangle((x, 26, x + 1, 28), fill=B(TRIM))
    # the walls of the upper floors
    d.rectangle((1, 29, x1, 134), fill=B(CREAM))
    d.rectangle((1, 26, x1, 28), fill=D(CREAM))
    for x in range(3, wide - 2, 5):
        d.rectangle((x, 26, x + 1, 28), fill=B(TRIM))
    speckle(art, (1, 30, x1, 134), [mix(CREAM[0], CREAM[1], 0.5), mix(CREAM[1], CREAM[2], 0.25)], 0.05, f"cream{tiles}")
    d = ImageDraw.Draw(art)
    for i in range(tiles + 1):
        x = min(max(i * 32 - 2, 1), x1 - 4)
        d.rectangle((x, 29, x + 4, 134), fill=B(TRIM))
        d.line((x, 29, x, 134), fill=L(TRIM))
        d.line((x + 4, 29, x + 4, 134), fill=D(TRIM))
    for y in (62, 96):
        d.rectangle((1, y, x1, y + 1), fill=B(TRIM))
        d.line((1, y + 2, x1, y + 2), fill=rgba(mix(CREAM[1], CREAM[2], 0.6)))
    for i in range(tiles):
        cx = i * 32 + 16
        tall_window(d, cx, 37, 58, rng.random())
        tall_window(d, cx, 71, 92, rng.random())
        d.polygon([(cx - 9, 66), (cx + 9, 66), (cx, 62)], fill=B(TRIM))
        d.line((cx - 9, 66, cx, 62), fill=L(TRIM))
        tall_window(d, cx, 108, 129, rng.random(), arch=True)
    # one long balcony ties the floor of the arches
    balcony(d, 4, x1 - 4, 129)
    # stone below: a low floor of windows, and doors shut with a blind between stout piers
    ashlar(art, (1, 134, x1, 202), GREY_STONE, f"stone{tiles}", 7)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 134, wide - 1, 137), fill=B(TRIM))
    d.line((0, 134, wide - 1, 134), fill=L(TRIM))
    d.line((0, 138, wide - 1, 138), fill=D(GREY_STONE))
    door = tiles // 2
    for i in range(tiles):
        x0, x2 = i * 32 + 6, i * 32 + 26
        d.rectangle((x0, 143, x2, 154), fill=INK)
        d.rectangle((x0 + 1, 144, x2 - 1, 153), fill=D(PANE))
        d.line((x0 + 2, 145, x0 + 8, 145), fill=B(PANE))
        d.line((x0 + 2, 146, x0 + 5, 146), fill=L(PANE))
        d.line((x0 + 10, 144, x0 + 10, 153), fill=B(TRIM))
        d.line((x0, 150, x2, 150), fill=D(RAILING))
        for x in range(x0, x2 + 1, 2):
            d.line((x, 150, x, 154), fill=D(RAILING))
        d.rectangle((x0 - 1, 160, x2 + 1, 202), fill=INK)
        if i == door:
            d.rectangle((x0, 161, x2, 168), fill=B(PANE))
            d.line((x0 + 1, 162, x0 + 6, 162), fill=L(PANE))
            for x in (x0, x0 + 11):
                block(d, (x, 169, x + 9, 201), ((160, 108, 72), (120, 76, 54), (80, 48, 42)))
                d.rectangle((x + 2, 172, x + 7, 183), outline=(80, 48, 42, 255))
                d.rectangle((x + 2, 187, x + 7, 198), outline=(80, 48, 42, 255))
            d.point([(x0 + 9, 186), (x0 + 11, 186)], fill=B(YELLOW))
        else:
            d.rectangle((x0, 161, x2, 201), fill=B(STEEL))
            for y in range(161, 202, 4):
                d.line((x0, y, x2, y), fill=L(STEEL))
                d.line((x0, y + 3, x2, y + 3), fill=D(STEEL))
            d.rectangle((x0, 161, x2, 163), fill=D(STEEL))
            d.rectangle((x0 + 8, 197, x0 + 12, 199), fill=INK)
    d.rectangle((0, 202, wide - 1, 205), fill=D(GREY_STONE))
    d.line((0, 202, wide - 1, 202), fill=L(GREY_STONE))
    # the side away from the light
    shade = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(shade).rectangle((x1 - 3, 26, x1, 205), fill=(60, 48, 80, 46))
    art.alpha_composite(shade)
    return outlined(art)


def stamp_house(struck=False):
    """The Casa de los Sellos: long and low, white stone round panels of red brick, a flat parapet, a rubber stamp in
    relief in the gable over the door, and on top the square clock tower with its open belfry, 288 x 316. The clock
    stands at five to twelve, or at twelve once it has `struck`."""
    art, d = sheet(288, 276)
    red = CHURCH_BRICK
    stone = TOWN_STONE
    foot, top, mid = 268, 118, 143

    def panel(x0, y0, x1, y1):
        d.rectangle((x0, y0, x1, y1), fill=B(red))
        for y in range(y0 + 2, y1, 3):
            for x in range(x0 + 1 + (y // 3 % 2) * 2, x1, 5):
                d.line((x, y, min(x + 1, x1), y), fill=rgba(mix(red[1], red[2], 0.45)))
        d.line((x0, y0, x1, y0), fill=D(red))
        d.line((x0, y0, x0, y1), fill=D(red))
        d.line((x1, y0 + 1, x1, y1), fill=L(red))

    def opening(cx, y0, y1, half, rail=False, bars=False):
        d.rectangle((cx - half - 3, y0 - 3, cx + half + 3, y1), fill=L(stone))
        d.line((cx + half + 3, y0 - 2, cx + half + 3, y1), fill=D(stone))
        d.rectangle((cx - half, y0, cx + half, y1), fill=INK)
        d.rectangle((cx - half + 1, y0 + 1, cx + half, y1), fill=D(PANE) if bars else B(OLD_GLASS))
        if bars:
            for x in range(cx - half + 1, cx + half + 1, 2):
                d.line((x, y0 + 1, x, y1), fill=D(RAILING))
        else:
            d.polygon([(cx - half + 1, y0 + 1), (cx, y0 + 1), (cx - half + 1, y0 + 9)], fill=L(OLD_GLASS))
            d.line((cx, y0 + 1, cx, y1), fill=B(TRIM))
            d.line((cx - half, y0 + 6, cx + half, y0 + 6), fill=B(TRIM))
        if rail:
            balcony(d, cx - half - 4, cx + half + 4, y1)
        else:
            d.rectangle((cx - half - 4, y1 + 1, cx + half + 4, y1 + 2), fill=B(stone))
            d.line((cx - half - 4, y1 + 3, cx + half + 4, y1 + 3), fill=D(stone))

    # the parapet, the cornice and the walls
    d.rectangle((3, top - 13, 284, top - 1), fill=B(stone))
    d.line((3, top - 13, 284, top - 13), fill=L(stone))
    for x in (10, 35, 60, 213, 238, 263):
        panel(x, top - 9, x + 14, top - 4)
    ashlar(art, (4, top, 283, foot), stone, "stamp house", 8)
    d = ImageDraw.Draw(art)
    d.rectangle((1, top - 1, 286, top + 4), fill=B(stone))
    d.line((1, top - 1, 286, top - 1), fill=L(stone))
    d.line((1, top + 4, 286, top + 4), fill=D(stone))
    d.rectangle((4, top + 5, 283, top + 6), fill=rgba(mix(stone[2], INK[:3], 0.2)))
    bays = (18, 48, 75, 212, 239, 269)
    for x0, x1 in ((34, 88), (199, 253)):
        for y0, y1 in ((top + 12, top + 52), (top + 62, top + 85), (top + 96, top + 136)):
            panel(x0, y0, x1, y1)
    for cx in bays:
        opening(cx, top + 17, top + 48, 5, rail=True)
        opening(cx, top + 66, top + 82, 5, rail=True)
        opening(cx, top + 101, top + 134, 5, bars=True)
    for y in (top + 55, top + 88):
        for x0, x1 in ((4, 91), (196, 283)):
            d.rectangle((x0, y, x1, y + 3), fill=B(stone))
            d.line((x0, y, x1, y), fill=L(stone))
            d.line((x0, y + 4, x1, y + 4), fill=D(stone))
    # the middle stands forward, all stone: tall windows on one long balcony, and the door
    ashlar(art, (92, top + 5, 195, foot), WHITE_STONE, "stamp front", 9)
    d = ImageDraw.Draw(art)
    d.line((92, top + 5, 92, foot), fill=L(stone))
    d.rectangle((192, top + 5, 195, foot), fill=D(stone))
    d.line((196, top + 7, 196, foot), fill=rgba(mix(stone[2], INK[:3], 0.45)))
    for x in (94, 122, 160, 186):
        d.rectangle((x, top + 8, x + 5, top + 62), fill=L(stone))
        d.line((x + 5, top + 8, x + 5, top + 62), fill=D(stone))
    for cx in (111, mid + 1, 176):
        opening(cx, top + 18, top + 60, 6)
    d.rectangle((88, top + 63, 199, top + 66), fill=INK)
    d.line((90, top + 63, 197, top + 63), fill=B(stone))
    d.rectangle((92, top + 67, 195, top + 69), fill=D(stone))
    d.rectangle((88, top + 50, 199, top + 51), fill=B(RAILING))
    for x in range(88, 200, 2):
        d.line((x, top + 52, x, top + 62), fill=D(RAILING))
    for x in range(88, 200, 11):
        d.line((x, top + 48, x, top + 62), fill=B(RAILING))
    for x in (100, 121, 162, 183):
        block(d, (x, top + 67, x + 5, top + 78), stone)
    for cx in (109, 178):
        opening(cx, top + 101, top + 134, 6, bars=True)
    d.pieslice((125, top + 78, 162, top + 115), 180, 360, fill=INK)
    d.rectangle((125, top + 96, 162, foot), fill=INK)
    d.pieslice((126, top + 79, 161, top + 114), 180, 360, fill=L(stone))
    d.rectangle((126, top + 96, 161, foot), fill=B(stone))
    d.pieslice((130, top + 83, 157, top + 110), 180, 360, fill=INK)
    d.rectangle((130, top + 97, 157, foot), fill=INK)
    d.pieslice((131, top + 84, 156, top + 109), 180, 360, fill=D(OLD_GLASS))
    for a in (210, 240, 270, 300, 330):
        t = math.radians(a)
        d.line((143.5, top + 97, 143.5 + 12 * math.cos(t), top + 97 + 12 * math.sin(t)), fill=B(TRIM))
    d.rectangle((131, top + 97, 156, top + 98), fill=B(TRIM))
    for x0 in (131, 144):
        block(d, (x0, top + 99, x0 + 12, foot), ((66, 128, 112), (42, 92, 86), (26, 56, 62)))
        for y0, y1 in ((top + 103, top + 119), (top + 124, foot - 6)):
            d.rectangle((x0 + 3, y0, x0 + 9, y1), outline=(26, 56, 62, 255))
            d.line((x0 + 4, y1, x0 + 9, y1), fill=(66, 128, 112, 255))
    d.point([(142, top + 121), (145, top + 121)], fill=L(YELLOW))
    # behind the gable, the two steps the tower grows from
    ashlar(art, (98, 76, 189, top - 2), stone, "tower foot", 8)
    d = ImageDraw.Draw(art)
    d.rectangle((95, 73, 192, 77), fill=B(stone))
    d.line((95, 73, 192, 73), fill=L(stone))
    d.line((95, 78, 192, 78), fill=D(stone))
    for x0, x1 in ((102, 114), (173, 185)):
        panel(x0, 84, x1, 94)
    # the gable, with the big stamp in relief
    d.polygon([(84, top + 3), (203, top + 3), (143.5, 78)], fill=INK)
    d.polygon([(88, top + 1), (199, top + 1), (143.5, 81)], fill=B(stone))
    d.line((88, top + 1, 143.5, 81), fill=L(stone), width=2)
    d.polygon([(101, top - 3), (186, top - 3), (143.5, 87)], fill=D(stone))
    d.rectangle((84, top, 203, top + 3), fill=B(stone))
    d.line((84, top, 203, top), fill=L(stone))
    d.line((84, top + 4, 203, top + 4), fill=D(stone))
    rubber_stamp(d, mid + 1, 93, 1)
    for side in (-1, 1):
        for y, long in ((104, 7), (110, 10)):
            d.line((mid + 1 + side * 11, y, mid + 1 + side * (11 + long), y), fill=L(stone))
    # the tower: a clock on a red square between corners of stone
    ashlar(art, (115, 28, 172, 72), stone, "clock tower", 8)
    d = ImageDraw.Draw(art)
    for x in (115, 167):
        d.rectangle((x, 30, x + 5, 72), fill=L(stone))
        d.line((x + 5, 30, x + 5, 72), fill=D(stone))
    d.rectangle((169, 30, 172, 72), fill=D(stone))
    panel(126, 36, 161, 70)
    d.rectangle((125, 35, 162, 71), outline=L(stone))
    d.ellipse((127, 37, 160, 70), fill=INK)
    d.ellipse((128, 38, 159, 69), fill=B(YELLOW))
    d.ellipse((130, 40, 157, 67), fill=INK)
    d.ellipse((131, 41, 156, 66), fill=(250, 246, 232, 255))
    d.arc((131, 41, 156, 66), 0, 100, fill=(204, 200, 196, 255))
    for a in range(0, 360, 30):
        t = math.radians(a)
        for r in (10, 11) if a % 90 else (9, 10, 11):
            d.point((round(143.5 + r * math.cos(t)), round(53.5 + r * math.sin(t))), fill=INK)
    d.line((143, 54, 143, 47), fill=INK, width=2)
    if struck:
        d.line((143, 54, 143, 43), fill=INK)
        d.line((144, 54, 144, 43), fill=INK)
    else:
        d.line((143, 54, 138, 45), fill=INK)
        d.line((144, 54, 139, 45), fill=INK)
    d.rectangle((142, 53, 145, 55), fill=B(GUNWALE))
    d.rectangle((111, 25, 176, 29), fill=B(stone))
    d.line((111, 25, 176, 25), fill=L(stone))
    d.line((111, 30, 176, 30), fill=D(stone))
    d.polygon([(114, 25), (173, 25), (143.5, 15)], fill=B(stone))
    d.line((114, 25, 143.5, 15), fill=L(stone))
    d.polygon([(130, 24), (157, 24), (143.5, 18)], fill=B(red))
    house = outlined(art)
    # the belfry: six thin posts, the bell, the lead dome, the golden ball and the vane
    art = Image.new("RGBA", (288, 316), CLEAR)
    art.alpha_composite(house, (0, 40))
    d = ImageDraw.Draw(art)
    d.rectangle((122, 55, 165, 58), fill=INK)
    d.rectangle((123, 55, 164, 57), fill=B(stone))
    d.line((123, 55, 164, 55), fill=L(stone))
    d.ellipse((136, 39, 151, 55), fill=INK)
    ball(d, (137, 38, 150, 52), YELLOW)
    d.rectangle((135, 50, 152, 53), fill=B(YELLOW))
    d.line((135, 53, 152, 53), fill=D(YELLOW))
    d.rectangle((142, 34, 145, 40), fill=INK)
    for x in (124, 131, 155, 162):
        d.rectangle((x - 1, 32, x + 1, 56), fill=INK)
        d.line((x, 32, x, 55), fill=B(IRON))
    d.rectangle((122, 45, 165, 45), fill=INK)
    d.rectangle((119, 28, 168, 33), fill=INK)
    d.rectangle((120, 29, 167, 32), fill=B(IRON))
    d.line((120, 29, 167, 29), fill=L(IRON))
    d.pieslice((121, 9, 166, 49), 180, 360, fill=INK)
    d.rectangle((120, 30, 167, 32), fill=B(IRON))
    d.pieslice((122, 10, 165, 48), 180, 360, fill=B(LEAD))
    d.pieslice((122, 10, 146, 48), 180, 270, fill=L(LEAD))
    d.pieslice((144, 10, 165, 48), 290, 360, fill=D(LEAD))
    for x in (132, 143, 154):
        d.arc((143 - abs(x - 143), 10, 143 + abs(x - 143), 48), 180 if x < 143 else 270, 270 if x < 143 else 360, fill=D(LEAD))
    d.line((120, 29, 167, 29), fill=L(IRON))
    d.line((143, 0, 143, 10), fill=INK, width=2)
    ball(d, (138, 3, 148, 12), YELLOW)
    d.arc((137, 2, 149, 13), 0, 360, fill=INK)
    d.line((139, 0, 148, 0), fill=INK)
    # three steps and the pavement
    d.rectangle((0, 308, 287, 315), fill=INK)
    d.rectangle((1, 309, 286, 314), fill=B(GREY_STONE))
    d.line((1, 309, 286, 309), fill=L(GREY_STONE))
    for x in range(9, 286, 16):
        d.line((x, 310, x, 314), fill=D(GREY_STONE))
    for i, (x0, x1) in enumerate(((122, 165), (125, 162), (128, 159))):
        y = 314 - i * 3
        d.rectangle((x0, y - 2, x1, y), fill=INK)
        d.rectangle((x0 + 1, y - 1, x1 - 1, y), fill=B(TRIM))
        d.line((x0 + 1, y - 1, x1 - 1, y - 1), fill=L(TRIM))
    # papers escaping a window of the right wing
    for i, (x, y) in enumerate(((246, 298), (254, 303), (263, 296), (240, 305), (270, 304))):
        d.polygon([(x, y), (x + 8, y + i % 3), (x + 7, y + 7), (x - 1, y + 6)], fill=INK)
        d.polygon([(x + 1, y + 1), (x + 7, y + 1 + i % 3), (x + 6, y + 6), (x, y + 5)], fill=L(HULL))
        d.line((x + 2, y + 3, x + 5, y + 3), fill=D(HULL))
    return art


def toned(m, light):
    return rgba(m[0] if light > 0.66 else m[1] if light > 0.33 else m[2])


def modelled(size, parts, m, lit=(-0.5, -0.7)):
    """Rounded limbs and trunks: each part a chain of (x, y, radius), later ones in front, shaded as solid from the
    top left with a dark seam where one passes over another."""
    art = Image.new("RGBA", size, CLEAR)
    px = art.load()
    for chain, dim in parts:
        balls = []
        for (xa, ya, ra), (xb, yb, rb) in zip(chain, chain[1:]):
            n = max(2, int(math.hypot(xb - xa, yb - ya)))
            balls += [(xa + (xb - xa) * k / n, ya + (yb - ya) * k / n, ra + (rb - ra) * k / n) for k in range(n + 1)]
        depth = {}
        for cx, cy, r in balls:
            for y in range(int(cy - r - 1), int(cy + r + 2)):
                for x in range(int(cx - r - 1), int(cx + r + 2)):
                    dx, dy = (x - cx) / r, (y - cy) / r
                    out = dx * dx + dy * dy
                    if out <= 1 and 0 <= x < size[0] and 0 <= y < size[1]:
                        z = r * math.sqrt(1 - out)
                        if z > depth.get((x, y), (-1, 0))[0]:
                            depth[x, y] = (z, 0.52 + 0.5 * (dx * lit[0] + dy * lit[1]) - dim)
        for (x, y) in depth:
            for sx, sy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if (x + sx, y + sy) not in depth and 0 <= x + sx < size[0] and 0 <= y + sy < size[1] and px[x + sx, y + sy][3]:
                    px[x + sx, y + sy] = rgba(mix(m[2], INK[:3], 0.45))
        for (x, y), (_, light) in depth.items():
            px[x, y] = toned(m, light + (0.05 if (x + y) % 2 else -0.05))
    return art


def rider():
    """The bronze king on his horse, at a walk, on a high stone block in the middle of an oval pool, 160 x 176."""
    art, d = sheet(160, 176)
    d.ellipse((1, 116, 158, 174), fill=D(GREY_STONE))
    d.ellipse((1, 112, 158, 170), fill=B(GREY_STONE))
    d.arc((1, 112, 158, 170), 150, 300, fill=L(GREY_STONE), width=2)
    d.ellipse((8, 117, 151, 165), fill=D(GREY_STONE))
    d.ellipse((9, 119, 150, 165), fill=B(POOL))
    d.chord((9, 119, 150, 165), 180, 360, fill=rgba(mix(POOL[1], POOL[2], 0.45)))
    d.ellipse((14, 124, 145, 163), fill=B(POOL))
    for x, y, w in ((20, 140, 14), (28, 148, 9), (122, 138, 16), (116, 150, 12), (40, 156, 16), (96, 158, 18), (132, 146, 8)):
        d.line((x, y, x + w, y), fill=L(POOL))
    # the block shows upside down in the still water
    for y in range(148, 162):
        for x in range(56, 105):
            if (x + y) % 2 and (x * 3 + y) % 7:
                art.putpixel((x, y), rgba(mix(POOL[1], WHITE_STONE[2], 0.5)))
    # the pedestal
    ashlar(art, (52, 92, 107, 146), WHITE_STONE, "pedestal", 9)
    d = ImageDraw.Draw(art)
    d.rectangle((100, 92, 107, 146), fill=rgba(mix(WHITE_STONE[1], WHITE_STONE[2], 0.8)))
    for box in ((47, 84, 112, 88), (50, 89, 109, 92), (48, 143, 111, 149)):
        block(d, box, WHITE_STONE)
    d.rectangle((62, 102, 94, 128), fill=D(WHITE_STONE))
    d.rectangle((63, 103, 95, 129), fill=L(WHITE_STONE))
    d.rectangle((63, 103, 94, 128), fill=B(WHITE_STONE))
    horse = modelled((160, 90), [
        ([(58, 40, 4), (51, 48, 5), (49, 60, 4), (51, 74, 2)], 0.12),
        ([(98, 48, 7), (104, 60, 4), (102, 72, 3), (102, 82, 3)], 0.28),
        ([(66, 50, 8), (70, 62, 5), (66, 71, 3), (69, 82, 3)], 0.28),
        ([(65, 43, 12), (80, 45, 11.5), (97, 42, 12)], 0.0),
        ([(61, 48, 9), (59, 60, 5.5), (54, 70, 3.2), (57, 82, 3.2)], 0.0),
        ([(99, 47, 8), (111, 52, 4.5), (117, 58, 3.2), (112, 66, 2.8)], 0.0),
        ([(99, 36, 9), (106, 23, 7), (111, 13, 5.5)], 0.0),
        ([(111, 12, 5.5), (118, 19, 4.2), (123, 24, 3.2)], 0.0),
        ([(108, 8, 1.6), (107, 3, 1)], 0.0),
        ([(104, 12, 3), (99, 24, 3.4), (95, 34, 3)], 0.2),
        ([(82, 36, 5), (87, 48, 4), (86, 58, 3), (91, 60, 2)], -0.08),
        ([(80, 34, 7), (80, 22, 7.5), (81, 15, 5.5)], 0.0),
        ([(75, 17, 3.6), (76, 28, 3), (87, 31, 2.4)], -0.06),
        ([(82, 6, 5), (83, 9, 4)], -0.05),
        ([(77, 6, 2.4), (76, 12, 2.2)], 0.12),
    ], BRONZE)
    art.alpha_composite(horse, (0, 2))
    d = ImageDraw.Draw(art)
    d.line([(121, 24), (108, 30), (90, 32)], fill=D(BRONZE))
    d.point([(114, 15)], fill=INK)
    d.rectangle((50, 83, 109, 84), fill=D(BRONZE))
    return grounded(outlined(art), (0, 124, 159, 175))


def mariblanca():
    """A white marble woman, one knee forward, a cloth at her hips, on a tall round column, 44 x 128."""
    art, d = sheet(44, 128)
    px = art.load()
    for y in range(58, 122):
        half = 13 if y < 78 else 14
        for x in range(22 - half, 22 + half + 1):
            across = (x - 22) / half
            tone = WHITE_STONE[0] if across < -0.5 else WHITE_STONE[1] if across < 0.35 else mix(WHITE_STONE[1], WHITE_STONE[2], 0.75)
            if (y - 58) % 15 == 14:
                tone = mix(tone, WHITE_STONE[2], 0.7)
            px[x, y] = rgba(tone)
    speckle(art, (8, 58, 36, 121), [WHITE_STONE[2], WHITE_STONE[0]], 0.05, "column")
    d = ImageDraw.Draw(art)
    for y, half in ((56, 14), (78, 15), (120, 17)):
        d.rectangle((22 - half, y, 22 + half, y + 3), fill=B(IRON) if y != 120 else B(GREY_STONE))
        d.line((22 - half, y, 22, y), fill=L(IRON) if y != 120 else L(GREY_STONE))
    for y, w in ((92, 14), (97, 10), (102, 14), (107, 8)):
        d.line((20 - w // 2, y, 20 + w // 2, y), fill=D(WHITE_STONE))
    woman = modelled((44, 60), [
        ([(27, 30, 5), (30, 42, 4), (31, 52, 3)], 0.26),
        ([(19, 32, 5), (18, 44, 3.4), (19, 54, 2.6)], 0.05),
        ([(24, 32, 5), (26, 42, 3.6), (24, 54, 2.6)], -0.04),
        ([(21, 26, 7), (22, 20, 5.4), (22, 15, 6.2)], 0.0),
        ([(16, 30, 4), (22, 34, 4), (28, 33, 4), (31, 40, 3)], 0.0),
        ([(16, 15, 2.8), (12, 22, 2.4), (19, 25, 2)], -0.05),
        ([(28, 14, 2.8), (32, 19, 2.4), (27, 21, 2)], 0.05),
        ([(22, 9, 2.4), (22, 5, 4.2)], -0.05),
        ([(20, 2, 2.6), (25, 3, 2.6)], 0.15),
    ], WHITE_STONE)
    art.alpha_composite(woman, (0, 0))
    return grounded(outlined(art), (3, 114, 41, 127))


def glass_dome():
    """A long low hump of glass in triangles, higher at one end, and in it a wide mouth shut with a barrier,
    160 x 100."""
    art, d = sheet(160, 100)
    foot = 92

    def edge(x):
        t = (x - 4) / 151
        return 0 if t <= 0 or t >= 1 else 76 * math.sin(math.pi * t ** 0.78) ** 0.62

    mask = Image.new("L", art.size, 0)
    m = mask.load()
    for x in range(4, 156):
        for y in range(int(foot - edge(x)), foot + 1):
            m[x, y] = 255
    px = art.load()
    for x in range(160):
        for y in range(100):
            if m[x, y]:
                high = (foot - y) / max(1, edge(x))
                light = 0.35 + 0.55 * high - 0.35 * (x - 60) / 100
                px[x, y] = toned(GLAZE, light)
    # the mesh: rings that follow the hump and slants between them
    mesh = Image.new("RGBA", art.size, CLEAR)
    md = ImageDraw.Draw(mesh)
    rings = [[(x, foot - edge(x) * k / 5) for x in range(4, 157, 1)] for k in range(1, 6)]
    for ring in rings:
        md.line(ring, fill=B(STEEL))
    knots = lambda k: [(4 + 152 * (i + (0.5 if k % 2 else 0)) / 12, k) for i in range(13)]
    for k in range(5):
        for x, _ in knots(k):
            for x2, _ in knots(k + 1):
                if abs(x2 - x) < 7:
                    a = min(max(x, 4), 156)
                    b = min(max(x2, 4), 156)
                    md.line((a, foot - edge(a) * k / 5, b, foot - edge(b) * (k + 1) / 5), fill=B(STEEL))
                    md.point((a, foot - edge(a) * k / 5), fill=L(STEEL))
    for x in range(160):
        for y in range(100):
            if m[x, y] and mesh.getpixel((x, y))[3]:
                px[x, y] = mesh.getpixel((x, y))
    # panes that catch the sun
    d = ImageDraw.Draw(art)
    for x, y in ((38, 40), (50, 30), (28, 56), (66, 38)):
        d.line((x, y + 6, x + 5, y), fill=L(STEEL))
        d.line((x + 2, y + 7, x + 7, y + 1), fill=L(STEEL))
    # the mouth
    d.rounded_rectangle((60, 54, 118, 110), 12, fill=B(STEEL))
    d.arc((60, 54, 84, 78), 180, 270, fill=L(STEEL), width=2)
    d.rounded_rectangle((64, 58, 114, 110), 9, fill=(38, 38, 56, 255))
    for i, y in enumerate(range(74, 92, 5)):
        d.rectangle((66 + 2 * (3 - i), y, 112 - 2 * (3 - i), y + 1), fill=rgba(mix((60, 60, 82), STEEL[2], i / 4)))
    d.rectangle((0, foot + 1, 159, 99), fill=CLEAR)
    d.rectangle((3, foot - 1, 156, foot + 4), fill=B(GREY_STONE))
    d.line((3, foot - 1, 156, foot - 1), fill=L(GREY_STONE))
    d.line((3, foot + 4, 156, foot + 4), fill=D(GREY_STONE))
    for x in (66, 90):
        art.alpha_composite(barrier_panel(24), (x, 74))
    return grounded(outlined(art), (0, 88, 159, 99))


def barrier_panel(wide):
    """A steel crowd barrier painted yellow, `wide` x 24, without its feet's shade."""
    art, d = sheet(wide, 24)
    d.rectangle((0, 2, wide - 1, 21), outline=B(YELLOW), width=2)
    d.line((0, 2, wide - 1, 2), fill=L(YELLOW))
    d.line((wide - 1, 3, wide - 1, 21), fill=D(YELLOW))
    d.line((1, 21, wide - 1, 21), fill=D(YELLOW))
    for x in range(5, wide - 3, 4):
        d.line((x, 4, x, 19), fill=B(YELLOW))
        d.line((x + 1, 4, x + 1, 19), fill=D(YELLOW))
    d.rectangle((wide // 2 - 5, 7, wide // 2 + 5, 13), fill=L(HULL))
    d.polygon([(wide // 2 - 5, 13), (wide // 2 - 2, 7), (wide // 2 + 1, 7), (wide // 2 - 2, 13)], fill=B(GUNWALE))
    d.polygon([(wide // 2 + 1, 13), (wide // 2 + 4, 7), (wide // 2 + 5, 7), (wide // 2 + 5, 11), (wide // 2 + 4, 13)], fill=B(GUNWALE))
    return art


def barrier():
    """One of the yellow barriers that fence the works, on its two feet: it joins the next one, 32 x 34."""
    art = Image.new("RGBA", (32, 34), CLEAR)
    art.alpha_composite(barrier_panel(30), (1, 4))
    d = ImageDraw.Draw(art)
    for x in (4, 25):
        d.rectangle((x, 26, x + 3, 29), fill=D(YELLOW))
        d.rectangle((x - 2, 29, x + 5, 30), fill=D(YELLOW))
    return grounded(outlined(art), (1, 27, 31, 33))


def granite():
    """The floor of the Puerta del Sol: big pale slabs of granite with a strip of setts across, 4 x 4 tiles."""
    art, d = sheet(128, 128)
    rng = random.Random("granite")
    for row, y in enumerate(range(0, 112, 16)):
        shift = 16 * (row % 2)
        for x in range(-shift, 128, 32):
            tone = rng.choice((GRANITE[1], mix(GRANITE[1], GRANITE[0], 0.45), mix(GRANITE[1], GRANITE[2], 0.22), mix(GRANITE[1], (214, 200, 190), 0.5)))
            for at in (x, x + 128):
                d.rectangle((at, y, at + 31, y + 15), fill=rgba(tone))
                d.line((at, y, at + 30, y), fill=rgba(mix(tone, GRANITE[0], 0.6)))
                d.line((at, y + 15, at + 31, y + 15), fill=rgba(mix(tone, GRANITE[2], 0.7)))
                d.line((at + 31, y, at + 31, y + 15), fill=rgba(mix(tone, GRANITE[2], 0.7)))
    for y in range(112, 128, 4):
        for x in range(-(y // 4 % 2) * 2, 128, 5):
            tone = rng.choice((SETTS[1], SETTS[1], SETTS[0], mix(SETTS[1], SETTS[2], 0.4)))
            d.rectangle((x, y, x + 3, y + 2), fill=rgba(tone))
            d.line((x, y, x + 2, y), fill=rgba(mix(tone, SETTS[0], 0.6)))
            d.line((x + 4, y, x + 4, y + 3), fill=D(SETTS))
        d.line((0, y + 3, 127, y + 3), fill=D(SETTS))
    speckle(art, (0, 0, 127, 111), [GRANITE[2], GRANITE[0], (196, 190, 188)], 0.05, "grain")
    return art


def lake_jet():
    """The jet in the middle of the lake: a thin column of water far taller than the trees that breaks at the top and
    comes down in a veil to one side, 72 x 220."""
    art, d = sheet(72, 220)
    px = art.load()
    rng = random.Random("jet")

    def put(x, y, c, a):
        x, y = int(round(x)), int(round(y))
        if 0 <= x < 72 and 0 <= y < 212 and px[x, y][3] < a:
            px[x, y] = tuple(c) + (a,)

    # the veil: it opens out and thins as it falls
    for y in range(8, 206):
        t = (y - 8) / 198
        reach = 6 + 30 * t ** 0.55
        for x in range(int(reach) + 1):
            share = x / reach
            wet = (1 - share) ** 0.8 * (1 - 0.72 * t) + 0.10
            if rng.random() < wet:
                put(27 + x, y + 5 * share, JET[1] if rng.random() < 0.6 else JET[2], 120 if rng.random() < 0.5 else 170)
    # threads of drops in it
    for k in range(11):
        x, y, vx = 27.0, 10.0 + rng.random() * 14, 0.12 + 0.1 * k * 0.5
        while y < 204:
            put(x, y, JET[0], 210)
            put(x, y + 1, JET[1], 200)
            y += rng.choice((3, 4, 6))
            x += vx * (1.3 - y / 300) * 1.6
    # the column, leaning a little
    for y in range(4, 210):
        half = 1.5 + 2.4 * (y - 4) / 206 + (1.6 if y < 26 else 0) * (26 - y) / 22
        cx = 25 + 2.4 * (1 - (y - 4) / 206)
        for x in range(int(cx - half - 1), int(cx + half + 2)):
            across = (x - cx) / half
            if abs(across) <= 1:
                tone = JET[0] if across < 0.25 and (y * 3 + x) % 11 else JET[1] if across < 0.8 else JET[2]
                px[x, y] = tuple(tone) + (255,)
    for x, y, r in ((25, 8, 4), (30, 9, 4), (35, 14, 3), (22, 13, 3), (29, 4, 3)):
        d.ellipse((x - r, y - r, x + r, y + r), fill=L(JET))
        d.arc((x - r, y - r, x + r, y + r), 10, 100, fill=D(JET))
    # where it leaves the water and where it falls back
    for box, c in (((2, 202, 68, 218), (150, 200, 238, 150)), ((8, 204, 58, 216), (204, 232, 250, 190)), ((14, 205, 40, 214), (255, 255, 255, 235))):
        over = Image.new("RGBA", art.size, CLEAR)
        ImageDraw.Draw(over).ellipse(box, fill=c)
        art.alpha_composite(over)
    d = ImageDraw.Draw(art)
    for x in range(15, 40, 4):
        ball(d, (x, 202 + (x * 7) % 5, x + 6, 208 + (x * 7) % 5), JET)
    for _ in range(26):
        x, y = rng.randrange(6, 66), rng.randrange(204, 218)
        d.point((x, y), fill=L(JET))
    return art


def moored_boats():
    """Five rowing boats side by side with their bows to the bank, white with a red gunwale, 96 x 42."""
    art, d = sheet(96, 42)
    under = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(under).rounded_rectangle((1, 12, 95, 41), 6, fill=(30, 60, 120, 80))
    for i in range(5):
        x = 1 + i * 19
        y = 1 if i % 2 else 2
        hull = [(x + 8, y), (x + 13, y + 5), (x + 16, y + 14), (x + 15, y + 34), (x + 2, y + 34), (x + 1, y + 14), (x + 4, y + 5)]
        d.polygon(hull, fill=INK)
        d.polygon([(px + (1 if px < x + 8 else -1 if px > x + 9 else 0), py + (1 if py < y + 20 else 2)) for px, py in hull], fill=B(HULL))
        d.polygon([(x + 8, y + 2), (x + 12, y + 6), (x + 15, y + 15), (x + 14, y + 31), (x + 3, y + 31), (x + 2, y + 15), (x + 5, y + 6)], fill=B(GUNWALE))
        d.line([(x + 8, y + 2), (x + 5, y + 6), (x + 2, y + 15), (x + 3, y + 30)], fill=L(GUNWALE))
        d.line([(x + 15, y + 15), (x + 14, y + 31)], fill=D(GUNWALE))
        d.polygon([(x + 8, y + 5), (x + 11, y + 8), (x + 13, y + 16), (x + 12, y + 29), (x + 5, y + 29), (x + 4, y + 16), (x + 6, y + 8)], fill=(74, 104, 142, 255))
        d.polygon([(x + 8, y + 5), (x + 6, y + 8), (x + 4, y + 16), (x + 5, y + 29), (x + 6, y + 29), (x + 6, y + 16)], fill=(48, 70, 106, 255))
        d.line((x + 9, y + 8, x + 9, y + 28), fill=(104, 138, 176, 255))
        for yy in (12, 21):
            d.rectangle((x + 4, y + yy, x + 13, y + yy + 2), fill=B(BOARDS))
            d.line((x + 4, y + yy, x + 13, y + yy), fill=L(BOARDS))
        d.line((x + 3, y + 34, x + 14, y + 34), fill=D(HULL))
        d.line((x + 11, y + 14, x + 7, y + 27), fill=L(BOARDS))
    under.alpha_composite(art)
    return under


def boathouse():
    """The boathouse: a white shed under a low curved gable of brick, a dark door between two narrow windows, and a
    flat wing where the boats are hired, 160 x 122."""
    art, d = sheet(160, 122)
    foot, left, right = 113, 4, 104
    mid = (left + right) // 2

    def gable(x, crown=8, eave=36):
        return eave - (eave - crown) * (1 - ((x - mid) / (mid - left + 2)) ** 2)

    # the wing
    d.rectangle((100, 44, 154, foot), fill=B(CREAM))
    speckle(art, (100, 44, 154, foot), [CREAM[0], CREAM[2]], 0.05, "wing")
    d = ImageDraw.Draw(art)
    d.rectangle((98, 38, 157, 44), fill=B(TILES))
    d.line((98, 38, 157, 38), fill=L(TILES))
    d.line((98, 44, 157, 44), fill=D(TILES))
    d.rectangle((104, 45, 154, 47), fill=D(CREAM))
    d.rectangle((110, 58, 148, 86), fill=INK)
    d.rectangle((112, 60, 146, 84), fill=(62, 58, 78, 255))
    for x, m in ((115, GUNWALE), (123, YELLOW), (131, GUNWALE), (139, YELLOW)):
        d.rounded_rectangle((x, 64, x + 5, 76), 2, fill=B(m))
        d.line((x + 1, 65, x + 1, 74), fill=L(m))
        d.line((x, 70, x + 5, 70), fill=D(m))
    d.rectangle((108, 85, 150, 89), fill=B(BOARDS))
    d.line((108, 85, 150, 85), fill=L(BOARDS))
    d.line((108, 89, 150, 89), fill=D(BOARDS))
    d.rectangle((110, 90, 148, 91), fill=D(CREAM))
    for x in range(110, 150, 8):
        d.rectangle((x, 53, x + 3, 60), fill=B(GUNWALE))
        d.rectangle((x + 4, 53, x + 7, 60), fill=B(HULL))
    d.line((110, 53, 149, 53), fill=L(HULL))
    # the shed
    for x in range(left, right + 1):
        d.line((x, gable(x) + 5, x, 58), fill=B(CHURCH_BRICK))
    mask = Image.new("RGBA", art.size, CLEAR)
    bricks(mask, (left, 6, right, 59), CHURCH_BRICK, "gable")
    for x in range(left, right + 1):
        for y in range(int(gable(x)) + 5, 60):
            art.putpixel((x, y), mask.getpixel((x, y)))
    d = ImageDraw.Draw(art)
    d.rectangle((left, 60, right, foot), fill=B(WHITE_STONE))
    speckle(art, (left, 60, right, foot), [WHITE_STONE[0], mix(WHITE_STONE[1], WHITE_STONE[2], 0.4)], 0.06, "limewash")
    d = ImageDraw.Draw(art)
    d.rectangle((left, 58, right, 61), fill=B(TRIM))
    d.line((left, 58, right, 58), fill=L(TRIM))
    d.line((left, 62, right, 62), fill=D(WHITE_STONE))
    d.rectangle((right - 4, 62, right, foot), fill=D(WHITE_STONE))
    roof = [(x, gable(x)) for x in range(left - 3, right + 4)]
    for dy, c in ((0, L(TILES)), (1, L(TILES)), (2, B(TILES)), (3, B(TILES)), (4, D(TILES)), (5, D(TILES))):
        d.line([(x, y + dy) for x, y in roof], fill=c)
    for i, (x, y) in enumerate(roof):
        if i % 6 == 0:
            d.line((x, y, x, y + 5), fill=D(TILES))
    block(d, (mid - 4, 1, mid + 4, 9), TILES)
    # a round eye in the brick
    d.ellipse((mid - 9, 29, mid + 9, 47), fill=INK)
    d.ellipse((mid - 8, 30, mid + 8, 46), fill=B(TRIM))
    d.ellipse((mid - 5, 33, mid + 5, 43), fill=D(PANE))
    d.line((mid - 5, 38, mid + 5, 38), fill=B(TRIM))
    d.line((mid, 33, mid, 43), fill=B(TRIM))
    d.point([(mid - 3, 35), (mid - 2, 35)], fill=L(PANE))
    # the door and its windows
    d.rectangle((mid - 16, 71, mid + 16, foot), fill=INK)
    d.rectangle((mid - 15, 72, mid + 15, 75), fill=B(BOARDS))
    for x in (mid - 14, mid + 1):
        block(d, (x, 76, x + 13, foot), ((88, 112, 142), (58, 78, 108), (38, 50, 78)))
        d.rectangle((x + 3, 80, x + 10, 92), fill=D(PANE))
        d.line((x + 4, 81, x + 7, 81), fill=L(PANE))
        d.rectangle((x + 3, 97, x + 10, foot - 3), outline=(38, 50, 78, 255))
    d.point([(mid - 3, 96), (mid + 3, 96)], fill=L(YELLOW))
    for cx in (left + 15, right - 17):
        d.rounded_rectangle((cx - 5, 72, cx + 5, 98), 5, fill=INK)
        d.rounded_rectangle((cx - 4, 73, cx + 4, 97), 4, fill=D(PANE))
        d.line((cx - 2, 76, cx - 2, 84), fill=B(PANE))
        d.line((cx, 74, cx, 96), fill=B(TRIM))
        d.rectangle((cx - 6, 98, cx + 6, 100), fill=B(TRIM))
    # a pair of oars crossed on the wall of the wing, and the ground it stands on
    d.line((114, 109, 126, 94), fill=B(BOARDS), width=2)
    d.line((126, 109, 114, 94), fill=L(BOARDS), width=2)
    for x in (113, 126):
        d.rectangle((x, 107, x + 2, 111), fill=B(GUNWALE))
    d.rectangle((1, foot + 1, 158, foot + 7), fill=B(GREY_STONE))
    d.line((1, foot + 1, 158, foot + 1), fill=L(GREY_STONE))
    d.line((1, foot + 7, 158, foot + 7), fill=D(GREY_STONE))
    for x in range(12, 158, 16):
        d.line((x, foot + 2, x, foot + 6), fill=D(GREY_STONE))
    return outlined(art)


def information_hut():
    """The information hut by the lake: wood cladding and big glass panes under a flat green roof with grass on it,
    a glass door on the third tile and a blank information panel beside it, 160 x 96."""
    art, d = sheet(160, 96)
    # the green roof: a slab with a lip and tufts of grass growing on it
    d.rectangle((2, 18, 157, 30), fill=INK)
    d.rectangle((3, 19, 156, 26), fill=B(LEAF))
    d.rectangle((3, 27, 156, 29), fill=(110, 104, 96, 255))
    d.line((3, 27, 156, 27), fill=(150, 146, 136, 255))
    rng = random.Random("hut-roof")
    for x in range(4, 156, 3):
        h = rng.randint(1, 4)
        d.line((x, 19, x, 19 - h), fill=rgba(rng.choice(LEAF)))
    speckle(art, (3, 19, 156, 26), [LEAF[0], LEAF[2], (220, 210, 120)], 0.15, "hut-grass")
    # the walls: warm vertical cladding
    d.rectangle((6, 30, 153, 86), fill=INK)
    for x in range(7, 153):
        d.line((x, 30, x, 85), fill=(L(PALE_WOOD), B(PALE_WOOD), B(PALE_WOOD), D(PALE_WOOD))[(x - 7) % 4])
    # big glass panes either side of the door
    for x0, x1 in ((14, 58), (104, 146)):
        d.rectangle((x0 - 1, 37, x1 + 1, 80), fill=INK)
        d.rectangle((x0, 38, x1, 79), fill=(120, 168, 192, 255))
        d.polygon([(x0, 38), (x0 + 14, 38), (x0, 56)], fill=(176, 212, 228, 255))
        d.line((x0 + 20, 38, x0, 66), fill=(160, 200, 220, 255))
        for x in range(x0 + (x1 - x0) // 3, x1, (x1 - x0) // 3):
            d.line((x, 38, x, 79), fill=(60, 66, 80, 255))
        d.line((x0, 58, x1, 58), fill=(60, 66, 80, 255))
    # the glass door on the third tile, under a small canopy
    d.rectangle((68, 46, 91, 86), fill=INK)
    d.rectangle((69, 47, 90, 86), fill=(120, 168, 192, 255))
    d.line((79, 47, 79, 86), fill=(60, 66, 80, 255))
    d.line((80, 47, 80, 86), fill=INK)
    d.polygon([(69, 47), (76, 47), (69, 60)], fill=(176, 212, 228, 255))
    d.point([(77, 66), (82, 66)], fill=B(IRON))
    d.rectangle((64, 40, 95, 43), fill=INK)
    d.rectangle((65, 41, 94, 42), fill=B(WOOD))
    # a blank information panel on two posts beside the door
    d.rectangle((99, 64, 101, 92), fill=INK)
    d.rectangle((114, 64, 116, 92), fill=INK)
    d.rectangle((96, 60, 119, 78), fill=INK)
    d.rectangle((97, 61, 118, 77), fill=B(WOOD))
    d.rectangle((99, 63, 116, 75), fill=(236, 230, 210, 255))
    d.rectangle((99, 63, 116, 66), fill=(100, 150, 110, 255))
    # the base and a path of boards to the door
    d.rectangle((0, 86, 159, 95), fill=INK)
    d.rectangle((1, 87, 158, 94), fill=B(STONE))
    d.line((1, 87, 158, 87), fill=L(STONE))
    d.rectangle((66, 87, 93, 95), fill=B(WOOD))
    for x in range(68, 93, 5):
        d.line((x, 87, x, 94), fill=D(WOOD))
    return art


def garland(tiles):
    """Coloured bulbs on a string that sags between two lamps `tiles` apart."""
    wide = tiles * 32
    art, d = sheet(wide, 44)

    def sag(x):
        half = wide / 2
        return 6 + 24 * (1 - ((x % half - half / 2) / (half / 2)) ** 2)

    d.line([(x, sag(x)) for x in range(wide)], fill=INK, width=2)
    colours = (YELLOW, GUNWALE, ((150, 214, 250), (84, 160, 220), (52, 104, 168)), ((168, 226, 140), (104, 178, 92), (62, 120, 74)))
    for i, x in enumerate(range(8, wide - 4, 14)):
        y = int(sag(x)) + 2
        glow = Image.new("RGBA", art.size, CLEAR)
        ImageDraw.Draw(glow).ellipse((x - 7, y - 4, x + 7, y + 10), fill=rgba(colours[i % 4][0])[:3] + (60,))
        art.alpha_composite(glow)
        d = ImageDraw.Draw(art)
        d.ellipse((x - 4, y - 1, x + 4, y + 8), fill=INK)
        ball(d, (x - 3, y, x + 3, y + 7), colours[i % 4])
    return art


def painted_grey(path):
    """A person already drawn, painted from hat to shoes the grey of a statue."""
    art = Image.open(path).convert("RGBA")
    ramp = [(44, 40, 62), (96, 98, 112), (140, 144, 154), (184, 188, 194), (220, 222, 224), (242, 242, 240)]
    out = art.copy()
    px = out.load()
    for y in range(art.height):
        for x in range(art.width):
            r, g, b, a = px[x, y]
            if a:
                light = (0.3 * r + 0.59 * g + 0.11 * b) / 255
                at = min(max(light * 1.08 - 0.1, 0), 0.999) * (len(ramp) - 1)
                px[x, y] = tuple(mix(ramp[int(at)], ramp[int(at) + 1], at % 1)) + (a,)
    return out


PICTURES = {
    "casa_sellos_9": (BUILDINGS, stamp_house),
    "casa_sellos_doce_9": (BUILDINGS, lambda: stamp_house(struck=True)),
    "fachada_sol_4": (BUILDINGS, lambda: terrace(4)),
    "fachada_sol_6": (BUILDINGS, lambda: terrace(6)),
    "jinete_5": (BUILDINGS, rider),
    "cupula_cristal_5": (BUILDINGS, glass_dome),
    "caseta_lago_5": (BUILDINGS, information_hut),
    "embarcadero_5": (BUILDINGS, boathouse),
    "guirnalda_7": (BUILDINGS, lambda: garland(7)),
    "guirnalda_9": (BUILDINGS, lambda: garland(9)),
    "mariblanca": (OBJECTS, mariblanca),
    "valla_amarilla": (OBJECTS, barrier),
    "surtidor": (OBJECTS, lake_jet),
    "barcas_fila": (OBJECTS, moored_boats),
    "granito": (ASSETS / "tiles", granite),
    "estatua_humana": (ASSETS / "actors", lambda: painted_grey(ASSETS / "actors" / "hortelana.png")),
    "estatua_humana_figura": (ASSETS / "trainers", lambda: painted_grey(ASSETS / "trainers" / "hortelana.png")),
    "estatua_humana_retrato": (ASSETS / "portraits", lambda: painted_grey(ASSETS / "portraits" / "hortelana.png")),
}


def main(names):
    for name in names or PICTURES:
        folder, draw = PICTURES[name]
        draw().save(folder / (name.replace("_figura", "").replace("_retrato", "") + ".png"))


if __name__ == "__main__":
    main(sys.argv[1:])
