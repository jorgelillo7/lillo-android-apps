"""The pictures of Guadalajara, drawn by code: the station and the old bridge over the Henares with the zoo beside
it, the palace of the diamond points and the old town's landmarks, and the pantheon of the purple dome.

  python3 engine/lillomon/tools/generate_guadalajara.py [name ...]   (no names: all)

Nothing carries a name or a board but the zoo's gate. Nothing is read from outside the repo and the noise is seeded.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_lossantos import DARK, OLD_BRICK, PALE_STONE, PLANK, WARM_BRICK, arch, bell, eaves, rubble  # noqa: E402
from generate_torrejon import ashlar, band, mix, ramp5, tiles, under, window  # noqa: E402
from kit import BUILDINGS, CLEAR, INK, OBJECTS, SHADOW, bricks, outlined, rgba, sheet, speckle  # noqa: E402

SALMON = ramp5((244, 176, 150), (170, 104, 92))
WHITE = ramp5((250, 248, 240), (150, 150, 160))
BRIDGE = ramp5((214, 198, 170), (120, 104, 92))
GOLD = ramp5((236, 212, 160), (150, 118, 76))
IVORY = ramp5((244, 234, 208), (160, 146, 120))
GLASS = ((44, 52, 74), (70, 86, 112), (120, 146, 170))
GREEN = ((122, 168, 84), (78, 128, 64), (46, 88, 56))
WATER = (104, 160, 190)
RIVER = (109, 146, 112)


def station():
    """The station at the end of the line: wide and low, two floors, salmon wings with small balconies each
    side of a flat grey-white centre bay with a glass entrance under a slab, a low roof of dark brown tile, 224 x 108."""
    art, d = sheet(224, 108)
    foot = 102
    grey = ramp5((236, 234, 230), (150, 150, 158))
    d.rectangle((4, 20, 219, foot), fill=rgba(SALMON[3]))
    speckle(art, (4, 20, 219, foot), [SALMON[2], SALMON[4]], 0.04, "station")
    d.polygon([(10, 6), (213, 6), (222, 20), (1, 20)], fill=rgba((126, 82, 62)))
    for x in range(4, 220, 4):
        d.line((x, 8, x - 2, 19), fill=rgba((92, 58, 50)))
    d.line((10, 6, 213, 6), fill=rgba((122, 114, 114)))
    d.rectangle((1, 20, 222, 23), fill=rgba((240, 232, 222)), outline=rgba((120, 100, 100)))
    d.rectangle((76, 16, 147, foot), fill=rgba(grey[4]), outline=rgba(grey[1]))
    for y in range(30, 58, 6):
        d.line((77, y, 146, y), fill=rgba(grey[3]))
    d.line((4, 60, 75, 60), fill=rgba(SALMON[4]))
    d.line((148, 60, 219, 60), fill=rgba(SALMON[4]))
    d.line((4, 61, 75, 61), fill=rgba(SALMON[1]))
    d.line((148, 61, 219, 61), fill=rgba(SALMON[1]))
    for x in (16, 44, 162, 190):
        d.rectangle((x - 2, 30, x + 13, 56), fill=rgba((250, 246, 238)), outline=rgba(SALMON[1]))
        d.rectangle((x, 32, x + 11, 56), fill=rgba(GLASS[0]))
        d.rectangle((x, 32, x + 5, 44), fill=rgba(GLASS[1]))
        d.line((x + 5, 32, x + 5, 56), fill=rgba((250, 246, 238)))
        d.rectangle((x - 2, 70, x + 13, 96), fill=rgba((250, 246, 238)), outline=rgba(SALMON[1]))
        d.rectangle((x, 72, x + 11, 96), fill=rgba(GLASS[0]))
        d.rectangle((x, 72, x + 5, 82), fill=rgba(GLASS[1]))
    for x0, x1 in ((10, 62), (156, 208)):
        d.line((x0, 58, x1, 58), fill=rgba((52, 50, 62)))
        d.line((x0, 50, x1, 50), fill=rgba((52, 50, 62)))
        for x in range(x0, x1 + 1, 3):
            d.line((x, 50, x, 58), fill=rgba((52, 50, 62)))
    # the centre bay: a row of windows over a long balcony, and the glass entrance under its slab
    for x in (86, 106, 126):
        d.rectangle((x, 30, x + 11, 52), fill=rgba(GLASS[0]), outline=rgba(grey[1]))
        d.rectangle((x + 1, 31, x + 5, 41), fill=rgba(GLASS[1]))
    d.line((80, 56, 143, 56), fill=rgba((52, 50, 62)))
    d.line((80, 48, 143, 48), fill=rgba((52, 50, 62)))
    for x in range(80, 144, 3):
        d.line((x, 48, x, 56), fill=rgba((52, 50, 62)))
    d.rectangle((72, 62, 151, 67), fill=rgba(grey[4]), outline=rgba(grey[0]))
    d.rectangle((82, 68, 141, foot), fill=rgba(GLASS[1]), outline=rgba(grey[0]))
    for x in range(82, 142, 10):
        d.line((x, 68, x, foot), fill=rgba((244, 244, 240)))
    d.line((82, 80, 141, 80), fill=rgba((244, 244, 240)))
    d.rectangle((102, 81, 121, foot), fill=rgba(GLASS[0]))
    d.line((112, 81, 112, foot), fill=rgba((244, 244, 240)))
    for x in range(84, 140, 10):
        d.rectangle((x, 70, x + 3, 76), fill=rgba(GLASS[2]))
    d.rectangle((2, foot - 3, 221, foot), fill=rgba((206, 200, 190)))
    return under(outlined(art), lambda sh: sh.rectangle((4, foot - 2, 223, 107), fill=SHADOW))


def red_post():
    """The mast before the station: two tall red posts leaning together, joined at the top by a red panel,
    28 x 124."""
    art, d = sheet(28, 124)
    red, lit, dark = (206, 44, 40), (236, 86, 70), (150, 30, 36)
    d.polygon([(5, 118), (8, 118), (11, 6), (8, 6)], fill=rgba(red))
    d.polygon([(20, 118), (23, 118), (19, 6), (16, 6)], fill=rgba(dark))
    d.line((5, 118, 8, 6), fill=rgba(lit))
    d.rectangle((7, 2, 21, 30), fill=rgba(red))
    d.rectangle((7, 2, 9, 30), fill=rgba(lit))
    d.rectangle((18, 2, 21, 30), fill=rgba(dark))
    return under(outlined(art), lambda sh: sh.ellipse((2, 113, 26, 123), fill=SHADOW))


def old_bridge():
    """The south face of the old bridge over the Henares, laid on the water under its deck: pale brown-grey
    ashlar under a cornice on small brackets. From the town end: the rubble wall, a stone pillar on the
    parapet, one arch of middling width, a little horseshoe opening high in the pier, three large round arches
    of unequal width, a small one, and the solid abutment of the far bank, 352 x 96."""
    art, d = sheet(352, 96)
    ashlar(art, (0, 0, 351, 70), BRIDGE, "bridge", 0.6, 7, 14, 0.14)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 0, 351, 9), fill=rgba(BRIDGE[4]))
    d.line((0, 10, 351, 10), fill=rgba(BRIDGE[1]))
    d.line((0, 1, 351, 1), fill=rgba((58, 60, 74)))
    d.line((0, 5, 351, 5), fill=rgba((84, 86, 100)))
    for x in range(3, 352, 16):
        d.line((x, 0, x, 9), fill=rgba((58, 60, 74)))
    for x in range(1, 352, 6):
        d.rectangle((x, 10, x + 2, 14), fill=rgba(BRIDGE[4]))
        d.line((x + 2, 11, x + 2, 14), fill=rgba(BRIDGE[1]))
        d.point((x + 1, 15), fill=rgba(BRIDGE[1]))
    spans = ((36, 22), (70, 52), (134, 62), (208, 52), (278, 34))
    px = art.load()
    for x0, wide in spans:
        rad = wide / 2
        cx = x0 + rad
        spring = 70 - min(rad, 30) * 0.2
        for x in range(int(x0), int(x0 + wide) + 1):
            rise = math.sqrt(max(0.0, rad * rad - (x - cx) ** 2)) * min(1.0, 46 / rad)
            top = int(spring - rise)
            for y in range(max(top, 12), 96):
                shade = 1 - min(1.0, (y - top) / 46)
                px[x, y] = rgba(mix(RIVER, (40, 46, 40), 0.75 * shade + 0.1))
            if top >= 12:
                px[x, top] = rgba(BRIDGE[0])
                px[x, top - 1] = rgba(BRIDGE[4])
                if top - 2 >= 8:
                    px[x, top - 2] = rgba(BRIDGE[4])
    d = ImageDraw.Draw(art)
    for (x0, wide), (x1, _) in zip(spans, spans[1:]):
        mid = (x0 + wide + x1) // 2
        half = max(5, (x1 - x0 - wide) // 2 - 1)
        d.rectangle((mid - half, 28, mid + half, 95), fill=rgba(BRIDGE[3]))
        d.pieslice((mid - half, 18, mid + half, 38), 180, 360, fill=rgba(BRIDGE[4]), outline=rgba(BRIDGE[1]))
        d.line((mid + half, 28, mid + half, 95), fill=rgba(BRIDGE[1]))
        d.line((mid - half, 28, mid - half, 95), fill=rgba(BRIDGE[4]))
        for y in range(40, 96, 9):
            d.line((mid - half + 1, y, mid + half - 1, y), fill=rgba(BRIDGE[2]))
    d.pieslice((265, 40, 273, 50), 150, 390, fill=rgba((52, 46, 60)))
    d.rectangle((266, 46, 272, 54), fill=rgba((52, 46, 60)))
    # the town end: rubble, and the pillar that stands on the parapet
    rubble(art, (320, 10, 351, 95), "town wall")
    d = ImageDraw.Draw(art)
    d.rectangle((314, 0, 324, 95), fill=rgba(BRIDGE[3]), outline=rgba(BRIDGE[1]))
    d.rectangle((312, 0, 326, 4), fill=rgba(BRIDGE[4]), outline=rgba(BRIDGE[1]))
    for y in range(12, 96, 10):
        d.line((315, y, 323, y), fill=rgba(BRIDGE[2]))
    # the far end: an abutment of dressed stone, wider at its foot
    d.polygon([(0, 10), (26, 10), (34, 95), (0, 95)], fill=rgba(BRIDGE[3]))
    for i, y in enumerate(range(18, 96, 9)):
        d.line((0, y, 26 + (y - 10) * 8 // 85, y), fill=rgba(BRIDGE[1]))
        for x in range(4 + (i % 2) * 7, 26, 14):
            d.line((x, y, x, y + 9), fill=rgba(BRIDGE[2]))
    d.line((26, 10, 34, 95), fill=rgba(BRIDGE[0]))
    d.line((25, 10, 33, 95), fill=rgba(BRIDGE[1]))
    for y in range(72, 96, 6):
        for x in range(40 + (y // 6 % 2) * 8, 312, 26):
            if px[x, y][:3] != BRIDGE[3] and px[x, y][3]:
                d.line((x, y, x + 7, y), fill=rgba((176, 190, 122)))
    return art


def _deer(stag):
    art, d = sheet(48, 48)
    coat, dark, pale, horn = (196, 132, 78), (128, 80, 54), (246, 236, 214), (222, 200, 156)
    for x in (10, 15, 28, 33):
        d.rectangle((x, 30, x + 2, 43), fill=rgba(dark))
        d.rectangle((x, 42, x + 2, 43), fill=rgba((60, 44, 44)))
    d.ellipse((5, 19, 37, 33), fill=rgba(coat))
    d.ellipse((6, 26, 36, 33), fill=rgba(pale))
    d.ellipse((5, 19, 37, 30), fill=rgba(coat))
    d.ellipse((3, 20, 9, 29), fill=rgba(pale))
    d.line((4, 21, 4, 28), fill=rgba((60, 44, 44)))
    d.polygon([(30, 21), (37, 14), (42, 17), (36, 28)], fill=rgba(coat))
    d.polygon([(36, 12), (42, 11), (47, 16), (46, 19), (40, 19), (36, 16)], fill=rgba(coat))
    d.rectangle((44, 16, 46, 18), fill=rgba((60, 44, 44)))
    d.polygon([(36, 12), (34, 8), (38, 11)], fill=rgba(coat))
    d.point((41, 14), fill=rgba(INK[:3]))
    d.line((9, 20, 33, 20), fill=rgba(dark))
    spotted(d, (9, 22, 33, 27), "stag" if stag else "doe")
    if stag:
        # broad flat antlers, as a hand with short fingers
        for bx, lean in ((38, -1), (41, 1)):
            d.line((bx, 11, bx + lean * 2, 6), fill=rgba(horn))
            d.polygon([(bx + lean * 1, 7), (bx + lean * 6, 5), (bx + lean * 7, 1), (bx + lean * 2, 2)], fill=rgba(horn))
            for tip in (2, 4, 6):
                d.point((bx + lean * tip, 0), fill=rgba(horn))
    return under(outlined(art), lambda sh: sh.ellipse((6, 40, 38, 47), fill=SHADOW))


def deer():
    """A fallow buck in its paddock: a spotted back, a pale belly and rump, broad flat antlers, 48 x 48."""
    return _deer(True)


def hind():
    """The fallow doe: the same spotted deer with no antlers, 48 x 48."""
    return _deer(False)


def bridge_rail():
    """The thin iron rail of the bridge's north side, on its stone brackets, 352 x 14."""
    art, d = sheet(352, 14)
    d.rectangle((0, 10, 351, 13), fill=rgba(BRIDGE[4]))
    d.line((0, 13, 351, 13), fill=rgba(BRIDGE[1]))
    d.line((0, 2, 351, 2), fill=rgba((58, 60, 74)))
    d.line((0, 6, 351, 6), fill=rgba((84, 86, 100)))
    for x in range(3, 352, 16):
        d.line((x, 1, x, 10), fill=rgba((58, 60, 74)))
        d.rectangle((x - 2, 9, x + 2, 11), fill=rgba(BRIDGE[2]))
    return art


def mouflon():
    """A mouflon ram with its curled horns and pale saddle, 36 x 34."""
    art, d = sheet(36, 34)
    coat, dark, pale = (132, 92, 66), (84, 58, 48), (232, 220, 196)
    for x in (9, 13, 22, 26):
        d.rectangle((x, 20, x + 2, 30), fill=rgba(dark))
    d.ellipse((5, 10, 29, 23), fill=rgba(coat), outline=rgba(INK[:3]))
    d.ellipse((12, 12, 20, 18), fill=rgba(pale))
    d.ellipse((24, 5, 34, 15), fill=rgba(coat), outline=rgba(INK[:3]))
    d.rectangle((31, 11, 34, 14), fill=rgba(pale))
    d.arc((21, 2, 31, 14), 150, 420, fill=rgba((206, 186, 140)), width=3)
    d.point((31, 8), fill=rgba(INK[:3]))
    return under(outlined(art), lambda sh: sh.ellipse((5, 27, 29, 33), fill=SHADOW))


def zoo_gate():
    """The zoo's gate: two trunks, a plank across them with the word ZOO and a little roof of planks, 64 x 72."""
    art, d = sheet(64, 72)
    for x in (4, 54):
        d.rectangle((x, 18, x + 5, 66), fill=rgba(PLANK[1]), outline=rgba(INK[:3]))
        d.line((x + 2, 20, x + 2, 64), fill=rgba(PLANK[2]))
    d.polygon([(0, 16), (32, 2), (63, 16), (63, 20), (0, 20)], fill=rgba(GREEN[2]), outline=rgba(INK[:3]))
    d.rectangle((8, 22, 55, 38), fill=rgba((236, 212, 160)), outline=rgba(INK[:3]))
    letters = {"Z": ("11111", "....1", "...1.", "..1..", ".1...", "1....", "11111"), "O": (".111.", "1...1", "1...1", "1...1", "1...1", "1...1", ".111.")}
    x = 13
    for ch in "ZOO":
        for row, bits in enumerate(letters[ch]):
            for col, bit in enumerate(bits):
                if bit == "1":
                    d.rectangle((x + col * 2, 24 + row * 2, x + col * 2 + 1, 25 + row * 2), fill=rgba((74, 44, 36)))
        x += 14
    return under(art, lambda sh: sh.rectangle((2, 62, 62, 70), fill=SHADOW))


def buffer_stop():
    """The buffer stop where the line ends: a red and white beam on two posts, 32 x 30."""
    art, d = sheet(32, 30)
    for x in (6, 22):
        d.rectangle((x, 8, x + 3, 26), fill=rgba((84, 82, 96)), outline=rgba(INK[:3]))
    for i, x in enumerate(range(2, 30, 7)):
        d.rectangle((x, 8, x + 6, 15), fill=rgba((214, 52, 48) if i % 2 == 0 else (250, 248, 240)))
    d.rectangle((2, 8, 29, 15), outline=rgba(INK[:3]))
    return art


BRICK = ramp5((214, 142, 104), (120, 66, 56))
RUBBLE = ramp5((226, 212, 184), (128, 112, 96))
SLATE = ((52, 56, 72), (78, 84, 104), (110, 118, 140))
IRON = (58, 60, 74)
PURPLE = ((104, 50, 84), (143, 74, 110), (176, 100, 127), (206, 140, 160))


def pointed(d, x0, x1, top, foot, fill, frame=None):
    """A pointed arch opening from `foot` up to its tip at `top`."""
    mid = (x0 + x1) / 2
    spring = top + (x1 - x0) * 0.7
    shape = [(x0, foot), (x0, spring), (mid, top), (x1, spring), (x1, foot)]
    d.polygon(shape, fill=rgba(fill), outline=rgba(frame) if frame else None)


def diamonds(art, box, ramp, step=(11, 9)):
    """The palace's wall: straight rows of small pyramids of stone, each row set half a step from the one above,
    every one with a lit side and a dark side."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    for row, y in enumerate(range(y0 + 2, y1 - 5, step[1])):
        for x in range(x0 + 3 + (row % 2) * (step[0] // 2), x1 - 5, step[0]):
            d.rectangle((x, y, x + 4, y + 4), fill=rgba(ramp[2]))
            d.polygon([(x, y), (x + 4, y), (x + 2, y + 2)], fill=rgba((255, 248, 222)))
            d.polygon([(x, y), (x + 2, y + 2), (x, y + 4)], fill=rgba(ramp[4]))
            d.polygon([(x + 4, y), (x + 4, y + 4), (x + 2, y + 2)], fill=rgba(ramp[1]))
            d.polygon([(x, y + 4), (x + 4, y + 4), (x + 2, y + 2)], fill=rgba(ramp[0]))


def palace():
    """The palace of the diamond points, its front to the south: a long wall of smooth pale golden ashlar
    studded with straight staggered rows of points, the door well left of its centre between two thick columns
    under a round garland held by two wild men, all of the same stone; in the skyline a gallery of rounded
    balconies that stand out between twin windows, with little roof over it; and at the left a wing of the same
    stone and height with three rows of small balconies, 352 x 212."""
    art, d = sheet(352, 212)
    foot, top = 204, 34
    stone = ramp5((240, 220, 172), (150, 120, 80))
    # the front
    d.rectangle((72, top, 349, foot), fill=rgba(stone[3]))
    for y in range(top + 44, foot, 9):
        d.line((72, y, 349, y), fill=rgba(mix(stone[3], stone[2], 0.5)))
    diamonds(art, (74, top + 44, 349, foot - 2), stone)
    d = ImageDraw.Draw(art)
    d.rectangle((70, top - 4, 351, top), fill=rgba((196, 104, 78)), outline=rgba((140, 70, 60)))
    # the gallery in the skyline
    d.rectangle((72, top, 349, top + 40), fill=rgba(stone[4]))
    d.line((72, top + 40, 349, top + 40), fill=rgba(stone[0]))
    d.line((72, top + 41, 349, top + 41), fill=rgba(stone[1]))
    for i in range(8):
        cx = 92 + i * 34
        if i < 7:
            for wx in (cx + 10, cx + 18):
                pointed(d, wx, wx + 6, top + 8, top + 28, DARK, stone[1])
            d.rectangle((cx + 9, top + 28, cx + 25, top + 31), fill=rgba(stone[2]))
        d.rectangle((cx - 8, top + 2, cx + 8, top + 32), fill=rgba(stone[4]), outline=rgba(stone[0]))
        d.pieslice((cx - 8, top + 22, cx + 8, top + 46), 0, 180, fill=rgba(stone[2]), outline=rgba(stone[0]))
        d.line((cx - 8, top + 32, cx + 8, top + 32), fill=rgba(stone[1]))
        d.rectangle((cx + 5, top + 3, cx + 7, top + 32), fill=rgba(stone[2]))
        pointed(d, cx - 3, cx + 3, top + 8, top + 24, DARK)
        for bx in range(cx - 6, cx + 7, 3):
            d.point((bx, top + 28), fill=rgba(stone[0]))
        d.rectangle((cx - 9, top, cx + 9, top + 3), fill=rgba(stone[3]), outline=rgba(stone[0]))
    # windows of the main floor, in carved frames
    for wx in (176, 228, 280, 322):
        d.rectangle((wx - 4, top + 62, wx + 16, top + 96), fill=rgba(stone[4]), outline=rgba(stone[0]))
        d.rectangle((wx, top + 68, wx + 12, top + 92), fill=rgba(GLASS[0]))
        d.rectangle((wx, top + 68, wx + 5, top + 79), fill=rgba(GLASS[1]))
        d.rectangle((wx - 6, top + 96, wx + 18, top + 99), fill=rgba(stone[2]), outline=rgba(stone[0]))
        d.polygon([(wx - 4, top + 62), (wx + 6, top + 55), (wx + 16, top + 62)], fill=rgba(stone[4]), outline=rgba(stone[0]))
    for wx in (200, 254, 304):
        d.rectangle((wx, top + 132, wx + 9, top + 144), fill=rgba(DARK), outline=rgba(stone[0]))
    # the door, the fourth tile of the eleven
    cx = 112
    d.rectangle((cx - 26, top + 50, cx + 26, foot), fill=rgba(stone[4]), outline=rgba(stone[0]))
    d.ellipse((cx - 12, top + 55, cx + 12, top + 79), fill=rgba(stone[1]), outline=rgba(stone[0]))
    d.ellipse((cx - 9, top + 58, cx + 9, top + 76), fill=rgba(stone[4]), outline=rgba(stone[0]))
    d.polygon([(cx - 4, top + 62), (cx + 4, top + 62), (cx + 4, top + 69), (cx, top + 73), (cx - 4, top + 69)], fill=rgba(stone[1]), outline=rgba(stone[0]))
    for side in (-1, 1):
        # a wild man each side, an arm up to the garland, legs apart
        fx = cx + side * 20
        d.ellipse((fx - 3, top + 53, fx + 3, top + 59), fill=rgba(stone[1]), outline=rgba(stone[0]))
        d.polygon([(fx - 4, top + 60), (fx + 4, top + 60), (fx + 3, top + 71), (fx - 3, top + 71)], fill=rgba(stone[1]), outline=rgba(stone[0]))
        d.line((fx - side * 3, top + 62, fx - side * 9, top + 57), fill=rgba(stone[0]), width=2)
        d.line((fx + side * 4, top + 62, fx + side * 5, top + 69), fill=rgba(stone[0]))
        d.line((fx - 2, top + 71, fx - 4, top + 81), fill=rgba(stone[0]), width=2)
        d.line((fx + 2, top + 71, fx + 4, top + 81), fill=rgba(stone[0]), width=2)
        col = cx + side * 21
        d.rectangle((col - 5, top + 88, col + 5, foot), fill=rgba(stone[3]), outline=rgba(stone[0]))
        for y in range(top + 92, foot, 6):
            d.line((col - 4, y + 3, col + 4, y), fill=rgba(stone[1]))
        d.rectangle((col - 6, top + 84, col + 6, top + 88), fill=rgba(stone[4]), outline=rgba(stone[0]))
    d.rectangle((cx - 27, top + 82, cx + 27, top + 85), fill=rgba(stone[2]), outline=rgba(stone[0]))
    pointed(d, cx - 14, cx + 14, top + 94, foot, (64, 44, 40), stone[0])
    pointed(d, cx - 11, cx + 11, top + 101, foot, PLANK[1])
    d.line((cx, top + 103, cx, foot), fill=rgba(PLANK[0]))
    # the wing: same stone, same height, three rows of small balconies
    d.rectangle((2, top, 72, foot), fill=rgba(stone[4]))
    for y in range(top + 8, foot, 9):
        d.line((2, y, 72, y), fill=rgba(mix(stone[4], stone[2], 0.4)))
    d.rectangle((0, top - 4, 74, top), fill=rgba((196, 104, 78)), outline=rgba((140, 70, 60)))
    d.line((72, top, 72, foot), fill=rgba(stone[0]))
    for wy in (top + 14, top + 66, top + 120):
        for wx in (10, 32, 54):
            d.rectangle((wx - 1, wy - 1, wx + 9, wy + 21), fill=rgba(stone[3]), outline=rgba(stone[0]))
            d.rectangle((wx + 1, wy + 1, wx + 7, wy + 19), fill=rgba(GLASS[0]))
            d.polygon([(wx - 2, wy - 1), (wx + 4, wy - 5), (wx + 10, wy - 1)], fill=rgba(stone[3]), outline=rgba(stone[0]))
            d.rectangle((wx - 3, wy + 21, wx + 11, wy + 23), fill=rgba(stone[1]))
            for bx in range(wx - 3, wx + 12, 3):
                d.line((bx, wy + 14, bx, wy + 21), fill=rgba(IRON))
            d.line((wx - 3, wy + 14, wx + 11, wy + 14), fill=rgba(IRON))
    d.rectangle((2, foot - 3, 349, foot), fill=rgba(stone[1]))
    return under(outlined(art), lambda sh: sh.rectangle((2, foot, 351, 211), fill=SHADOW))


def cardinal():
    """The bronze cardinal before the palace: a very wide flat hat, a cape, a tall staff with a double cross in
    one hand and an open book in the other, on a pale square block, 40 x 84."""
    art, d = sheet(40, 84)
    bronze, lit, deep = (58, 62, 64), (92, 100, 100), (36, 38, 44)
    d.rectangle((9, 54, 30, 76), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.rectangle((9, 54, 30, 56), fill=rgba(IVORY[4]))
    d.rectangle((24, 57, 29, 75), fill=rgba(IVORY[2]))
    d.polygon([(11, 54), (13, 30), (16, 24), (24, 24), (27, 30), (30, 54)], fill=rgba(bronze))
    d.polygon([(11, 54), (13, 30), (16, 24), (19, 24), (17, 54)], fill=rgba(lit))
    d.line((21, 30, 23, 53), fill=rgba(deep))
    d.line((25, 32, 27, 53), fill=rgba(deep))
    d.rectangle((17, 16, 23, 23), fill=rgba(lit))
    d.rectangle((20, 18, 23, 23), fill=rgba(bronze))
    d.ellipse((7, 12, 33, 18), fill=rgba(bronze))
    d.ellipse((8, 12, 30, 16), fill=rgba(lit))
    d.rectangle((16, 9, 24, 13), fill=rgba(bronze))
    d.line((16, 9, 22, 9), fill=rgba(lit))
    # the staff with its double cross, taller than the hat
    d.line((6, 2, 6, 54), fill=rgba(deep))
    d.line((3, 5, 9, 5), fill=rgba(deep))
    d.line((2, 9, 10, 9), fill=rgba(deep))
    d.line((7, 34, 12, 33), fill=rgba(bronze))
    d.rectangle((6, 32, 8, 35), fill=rgba(lit))
    # the open book
    d.polygon([(26, 34), (35, 31), (35, 35), (26, 38)], fill=rgba((110, 116, 112)))
    d.line((26, 34, 35, 31), fill=rgba((150, 156, 150)))
    d.line((30, 33, 30, 37), fill=rgba(deep))
    return under(outlined(art), lambda sh: sh.ellipse((5, 71, 36, 83), fill=SHADOW))


def basin(wide, high, jets=0, rim=IVORY):
    """A round basin of water seen from above and a little to the front, with `jets` thin jets round it."""
    art, d = sheet(wide, high)
    top = high - int(wide * 0.5) - 4
    d.ellipse((1, top, wide - 2, high - 4), fill=rgba(rim[2]), outline=rgba(rim[0]))
    d.ellipse((1, top - 4, wide - 2, high - 8), fill=rgba(rim[4]), outline=rgba(rim[0]))
    d.ellipse((6, top - 1, wide - 7, high - 12), fill=rgba((96, 156, 196)))
    d.arc((10, top + 2, wide - 11, high - 15), 190, 300, fill=rgba((190, 226, 240)))
    cx, cy = wide / 2, (top + high - 12) / 2
    for i in range(jets):
        a = math.tau * i / jets
        x, y = cx + math.cos(a) * (wide / 2 - 12), cy + math.sin(a) * (high - 12 - top) * 0.36
        d.line((x, y, x + (cx - x) * 0.25, y - 14), fill=rgba((226, 244, 250)))
        d.point((x + (cx - x) * 0.25, y - 15), fill=rgba((255, 255, 255)))
    return art, d, cx, cy


def flat_fountain():
    """The low flat fountain of the palace square, 48 x 34."""
    art, d, cx, cy = basin(48, 34)
    d.line((cx, cy, cx, cy - 8), fill=rgba((226, 244, 250)))
    return under(art, lambda sh: sh.ellipse((0, 22, 47, 33), fill=SHADOW))


def ring_fountain():
    """The park's fountain: a wide basin of cream stone with a ring of small jets and a taller one in the
    middle, inside a low iron fence, 96 x 100."""
    art, d = sheet(96, 100)
    low_basin(d, (4, 46, 91, 90), IVORY, (104, 160, 190))
    cx, cy = 48, 63
    for i in range(14):
        a = math.tau * i / 14
        x, y = cx + math.cos(a) * 30, cy + math.sin(a) * 11
        d.line((x, y, x + (cx - x) * 0.18, y - 12), fill=rgba((226, 244, 250)))
        d.point((x + (cx - x) * 0.18, y - 13), fill=rgba((255, 255, 255)))
    d.line((cx, cy, cx, cy - 38), fill=rgba((226, 244, 250)), width=2)
    d.ellipse((cx - 4, cy - 43, cx + 4, cy - 35), fill=rgba((240, 250, 255)))
    d.ellipse((cx - 8, cy - 3, cx + 8, cy + 3), outline=rgba((226, 244, 250)))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    # the fence, in front
    d.arc((0, 62, 95, 96), 0, 180, fill=rgba(IRON))
    d.arc((0, 54, 95, 88), 0, 180, fill=rgba(IRON))
    for i in range(1, 16):
        x = i * 6
        y = 79 + math.sqrt(max(0.0, 1 - ((x - 47.5) / 47.5) ** 2)) * 17
        d.line((x, y - 9, x, y), fill=rgba(IRON))
    return under(art, lambda sh: sh.ellipse((0, 74, 95, 99), fill=SHADOW))


def mushroom_fountain():
    """The fountain like a mushroom: one dark column holding a wide shallow dark dish over a large low round
    basin, 96 x 76."""
    art, d = sheet(96, 76)
    dark = ((112, 108, 116), (78, 76, 88), (52, 50, 62))
    low_basin(d, (2, 36, 93, 72), IVORY, (128, 164, 132))
    d.ellipse((30, 47, 66, 59), fill=rgba((98, 136, 112)))
    d.rectangle((45, 18, 50, 53), fill=rgba(dark[1]))
    d.line((45, 18, 45, 53), fill=rgba(dark[0]))
    d.line((50, 18, 50, 53), fill=rgba(dark[2]))
    d.polygon([(12, 12), (83, 12), (58, 22), (38, 22)], fill=rgba(dark[2]))
    d.ellipse((11, 6, 84, 17), fill=rgba(dark[1]))
    d.ellipse((15, 7, 80, 14), fill=rgba(dark[0]))
    d.arc((11, 6, 84, 17), 0, 180, fill=rgba(dark[2]))
    for x in (16, 26, 38, 58, 70, 80):
        for y in range(18 + x % 3, 46 + (x % 4), 4):
            d.point((x, y), fill=rgba((214, 236, 240)))
    art = outlined(art)
    return under(art, lambda sh: sh.ellipse((0, 54, 95, 75), fill=SHADOW))


def ruins():
    """What is left of the old castle on its bank over the ravine: long broken walls of rubble and one stout
    round tower, 192 x 116."""
    art, d = sheet(192, 116)
    foot = 98
    rubble(art, (4, 40, 70, foot), "ruins west", RUBBLE, 0.56)
    rubble(art, (96, 50, 188, foot), "ruins east", RUBBLE, 0.6)
    broken_top(art, (4, 40, 70, foot), "ruins a", 12, 7)
    broken_top(art, (96, 50, 188, foot), "ruins b", 14, 8)
    px = art.load()
    for x in range(120, 136):
        for y in range(50, 74 - abs(x - 128) // 2):
            px[x, y] = CLEAR
    rubble(art, (152, 38, 176, foot), "ruins far tower", RUBBLE, 0.5)
    broken_top(art, (152, 38, 176, foot), "ruins c", 5, 5)
    rubble(art, (54, 16, 104, foot), "ruins round", RUBBLE, 0.66)
    broken_top(art, (54, 16, 104, foot), "ruins round top", 4, 6)
    round_shade(art, (54, 16, 104, foot), 0.45)
    d = ImageDraw.Draw(art)
    d.rectangle((76, 44, 79, 54), fill=rgba(DARK))
    for x0, y in ((16, 62), (36, 70), (142, 74), (162, 54)):
        d.rectangle((x0, y, x0 + 3, y + 7), fill=rgba(DARK))
    bank = ((196, 164, 116), (168, 136, 96), (132, 104, 78))
    d.polygon([(0, foot + 2), (192, foot - 2), (192, 112), (0, 112)], fill=rgba(bank[1]))
    d.line((0, foot + 2, 192, foot - 2), fill=rgba(bank[0]))
    d.polygon([(0, 108), (192, 106), (192, 115), (0, 115)], fill=rgba(bank[2]))
    speckle(art, (0, foot - 2, 191, 115), [bank[0], bank[2], (150, 122, 86)], 0.12, "ruins bank")
    rng = random.Random("ruins scrub")
    for _ in range(16):
        x, y = rng.randrange(4, 186), rng.randrange(foot - 2, 108)
        d.ellipse((x, y, x + rng.randrange(4, 9), y + 4), fill=rgba(rng.choice(GREEN)))
    return outlined(art)


def _cocathedral_low():
    """The brick church: a low porch with a tiled lean-to on a row of thin stone columns, dark under it, the
    nave's low gable set back above with a small window, and at the right a tower far taller than both, with
    two bell arches a side, a skirt of slate and a thin needle, 256 x 244 before the tower is raised."""
    art, d = sheet(256, 244)
    foot = 236
    brown = ramp5((206, 172, 138), (110, 78, 60))
    shade = (60, 40, 44)
    # the nave behind: a wall and a low gable
    bricks(art, (30, 160, 180, 190), (BRICK[4], BRICK[3], BRICK[1]), "nave")
    d = ImageDraw.Draw(art)
    d.polygon([(22, 162), (104, 136), (186, 162)], fill=rgba(BRICK[3]), outline=rgba(BRICK[0]))
    for y in range(142, 162, 4):
        half = (y - 136) * 82 / 26
        d.line((104 - half + 3, y, 104 + half - 3, y), fill=rgba(BRICK[2]))
    d.line((22, 162, 104, 136), fill=rgba((150, 82, 66)), width=2)
    d.line((104, 136, 186, 162), fill=rgba((150, 82, 66)), width=2)
    d.rectangle((99, 148, 109, 160), fill=rgba(GLASS[0]), outline=rgba(BRICK[0]))
    d.line((104, 136, 104, 126), fill=rgba(IRON))
    d.line((101, 129, 107, 129), fill=rgba(IRON))
    # the porch: shade, doors hardly seen in it, the lean-to and its columns
    d.rectangle((6, 198, 204, foot), fill=rgba(shade))
    for cx in (52, 104, 156):
        pointed(d, cx - 9, cx + 9, 206, foot, (40, 28, 34))
        d.rectangle((cx - 6, 220, cx + 6, foot), fill=rgba(mix(PLANK[1], shade, 0.5)))
    d.rectangle((6, foot - 3, 204, foot), fill=rgba(mix(BRICK[1], shade, 0.4)))
    tiles(art, [(26, 176), (186, 176), (208, 198), (2, 198)], 21)
    d = ImageDraw.Draw(art)
    d.line((26, 176, 186, 176), fill=rgba((232, 164, 124)))
    d.rectangle((2, 198, 208, 201), fill=rgba(brown[1]), outline=rgba(brown[0]))
    for x in range(6, 206, 22):
        d.rectangle((x, 201, x + 3, foot), fill=rgba(brown[4]))
        d.line((x + 3, 201, x + 3, foot), fill=rgba(brown[1]))
        d.rectangle((x - 1, 201, x + 4, 203), fill=rgba(brown[3]))
        d.rectangle((x - 1, foot - 3, x + 4, foot), fill=rgba(brown[2]))
    # the tower
    bricks(art, (198, 60, 246, foot), (BRICK[4], BRICK[3], BRICK[1]), "tower")
    d = ImageDraw.Draw(art)
    d.rectangle((236, 60, 246, foot), fill=rgba(mix(BRICK[1], BRICK[2], 0.5)))
    for y in (60, 106, 114):
        d.rectangle((196, y, 248, y + 2), fill=rgba(BRICK[4]), outline=rgba(BRICK[0]))
    for cx in (212, 232):
        d.rectangle((cx - 6, 76, cx + 6, 102), fill=rgba(DARK))
        d.pieslice((cx - 6, 68, cx + 6, 84), 180, 360, fill=rgba(DARK))
        bell(d, cx, 86)
    d.rectangle((219, 140, 225, 154), fill=rgba(DARK))
    d.polygon([(194, 60), (250, 60), (236, 42), (208, 42)], fill=rgba(SLATE[1]), outline=rgba(SLATE[0]))
    d.polygon([(208, 42), (222, 42), (222, 60), (194, 60)], fill=rgba(SLATE[2]))
    d.polygon([(214, 42), (230, 42), (222, 4)], fill=rgba(SLATE[1]), outline=rgba(SLATE[0]))
    d.polygon([(214, 42), (222, 42), (222, 4)], fill=rgba(SLATE[2]))
    d.line((222, 4, 222, 0), fill=rgba(IRON))
    d.line((220, 1, 224, 1), fill=rgba(IRON))
    return under(outlined(art), lambda sh: sh.rectangle((2, foot - 2, 255, 243), fill=SHADOW))


def cocathedral():
    """The brick church with its tower at its height: the same front, the tower a storey and a half taller,
    256 x 290."""
    low = _cocathedral_low()
    art, _ = sheet(256, 290)
    art.paste(low, (0, 46))
    art.paste((0, 0, 0, 0), (190, 0, 256, 166))
    art.paste(low.crop((190, 0, 256, 120)), (190, 0))
    art.paste(low.crop((190, 120, 256, 166)), (190, 120))
    return art


def city_hall():
    """The town hall: white, two storeys, the ground floor on square pillars under flat lintels, a long white
    balustrade, a low curved gable, and at the left end a square clock tower in three stages that ends in an
    open iron frame with a bell, 224 x 196."""
    art, d = sheet(224, 196)
    foot = 188
    white = ramp5((252, 250, 242), (156, 152, 150))
    d.rectangle((50, 76, 218, foot), fill=rgba(white[4]))
    speckle(art, (50, 76, 218, foot), [white[3]], 0.03, "hall")
    d = ImageDraw.Draw(art)
    d.rectangle((48, 72, 220, 77), fill=rgba(white[3]), outline=rgba(white[1]))
    d.pieslice((112, 58, 160, 90), 180, 360, fill=rgba(white[4]), outline=rgba(white[1]))
    d.rectangle((120, 68, 152, 72), fill=rgba(white[3]), outline=rgba(white[1]))
    for x in (64, 96, 128, 160, 192):
        d.rectangle((x - 2, 86, x + 14, 118), fill=rgba(white[3]), outline=rgba(white[1]))
        d.rectangle((x, 90, x + 12, 118), fill=rgba((120, 84, 60)))
        d.rectangle((x + 2, 92, x + 10, 116), fill=rgba(GLASS[0]))
        d.rectangle((x + 2, 92, x + 5, 104), fill=rgba(GLASS[1]))
        d.polygon([(x - 2, 86), (x + 6, 81), (x + 14, 86)], fill=rgba(white[4]), outline=rgba(white[1]))
    d.rectangle((48, 122, 220, 126), fill=rgba(white[3]), outline=rgba(white[1]))
    d.rectangle((50, 110, 218, 112), fill=rgba(white[4]), outline=rgba(white[1]))
    for x in range(52, 218, 4):
        d.line((x, 112, x, 122), fill=rgba(white[2]))
    for x in range(52, 204, 32):
        d.rectangle((x + 6, 134, x + 26, foot), fill=rgba((52, 46, 56)))
        d.rectangle((x + 10, 150, x + 22, foot), fill=rgba((84, 64, 52)))
    for x in range(52, 220, 32):
        d.rectangle((x - 3, 130, x + 5, foot), fill=rgba(white[4]), outline=rgba(white[1]))
        d.line((x - 2, 150, x + 4, 150), fill=rgba(white[2]))
    d.rectangle((48, 126, 220, 133), fill=rgba(white[4]), outline=rgba(white[1]))
    # the clock tower at the left end
    d.rectangle((8, 44, 50, foot), fill=rgba(white[4]))
    d.rectangle((42, 44, 50, foot), fill=rgba(white[2]))
    for y in (40, 76, 122):
        d.rectangle((5, y, 53, y + 4), fill=rgba(white[3]), outline=rgba(white[1]))
    d.polygon([(8, 40), (29, 30), (50, 40)], fill=rgba(white[4]), outline=rgba(white[1]))
    d.ellipse((19, 48, 39, 68), fill=rgba((250, 248, 240)), outline=rgba(INK[:3]))
    d.line((29, 58, 29, 51), fill=rgba(INK[:3]))
    d.line((29, 58, 34, 60), fill=rgba(INK[:3]))
    d.rectangle((23, 88, 35, 116), fill=rgba(GLASS[0]), outline=rgba(white[1]))
    d.rectangle((20, 140, 38, foot), fill=rgba((52, 46, 56)))
    for x in (17, 41):
        d.line((x, 30, x, 16), fill=rgba(IRON))
    d.arc((17, 6, 41, 28), 180, 360, fill=rgba(IRON))
    d.line((17, 22, 41, 22), fill=rgba(IRON))
    bell(d, 29, 22, 4)
    d.line((29, 6, 29, 1), fill=rgba(IRON))
    d.rectangle((6, foot - 3, 218, foot), fill=rgba(white[2]))
    return under(outlined(art), lambda sh: sh.rectangle((6, foot - 2, 223, 195), fill=SHADOW))


def half_church():
    """The church of the square: a flat-topped front of pale golden ashlar between two buttresses that stand
    forward, each under a belfry with an open arch and its bell, one huge round arch deep in shade with the
    door inside, and a round window above it, 224 x 204."""
    art, d = sheet(224, 204)
    foot = 196
    ashlar(art, (44, 44, 180, foot), GOLD, "front", 0.68, 8, 16, 0.06)
    d = ImageDraw.Draw(art)
    d.rectangle((42, 40, 182, 45), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
    d.ellipse((101, 54, 123, 76), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
    d.ellipse((105, 58, 119, 72), fill=rgba(GLASS[0]))
    d.line((112, 58, 112, 72), fill=rgba(GOLD[3]))
    d.line((105, 65, 119, 65), fill=rgba(GOLD[3]))
    # the great arch: three rings going into the dark
    for i, (grow, tone) in enumerate(((0, GOLD[1]), (6, GOLD[0]), (12, mix(GOLD[0], (40, 28, 34), 0.5)), (17, (52, 36, 40)))):
        r = 42 - grow
        d.pieslice((112 - r, 142 - r, 112 + r, 142 + r), 180, 360, fill=rgba(tone))
        d.rectangle((112 - r, 142, 112 + r, foot), fill=rgba(tone))
    d.arc((70, 100, 154, 184), 180, 360, fill=rgba(GOLD[4]), width=2)
    d.rectangle((103, 166, 121, foot), fill=rgba(PLANK[1]), outline=rgba(PLANK[0]))
    d.pieslice((103, 157, 121, 175), 180, 360, fill=rgba(PLANK[1]), outline=rgba(PLANK[0]))
    d.line((112, 158, 112, foot), fill=rgba(PLANK[0]))
    for x0 in (14, 174):
        inner = x0 + 35 if x0 < 100 else x0
        ashlar(art, (x0, 40, x0 + 35, foot), GOLD, "buttress %d" % x0, 0.8, 8, 14)
        d = ImageDraw.Draw(art)
        d.rectangle((inner - 1 if x0 < 100 else inner - 5, 46, inner + 5 if x0 < 100 else inner + 1, foot), fill=rgba(mix(GOLD[1], (60, 40, 44), 0.35)))
        d.line((x0, 40, x0, foot), fill=rgba(GOLD[4]))
        d.line((x0 + 35, 40, x0 + 35, foot), fill=rgba(GOLD[0]))
        d.rectangle((x0 - 2, 36, x0 + 37, 42), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
        for y in (62, 100, 138):
            d.rectangle((x0 + 12, y, x0 + 23, y + 22), fill=rgba(GOLD[2]), outline=rgba(GOLD[0]))
            d.rectangle((x0 + 15, y + 6, x0 + 20, y + 20), fill=rgba(GOLD[3]))
        # the belfry: a square of stone with an arch right through it
        d.rectangle((x0 + 3, 8, x0 + 32, 36), fill=rgba(GOLD[3]), outline=rgba(GOLD[0]))
        d.rectangle((x0 + 26, 9, x0 + 31, 35), fill=rgba(GOLD[2]))
        d.rectangle((x0 + 10, 20, x0 + 25, 36), fill=CLEAR)
        d.pieslice((x0 + 10, 12, x0 + 25, 28), 180, 360, fill=CLEAR)
        d.arc((x0 + 9, 11, x0 + 26, 29), 180, 360, fill=rgba(GOLD[0]))
        d.line((x0 + 9, 20, x0 + 9, 36), fill=rgba(GOLD[0]))
        d.line((x0 + 26, 20, x0 + 26, 36), fill=rgba(GOLD[0]))
        d.line((x0 + 10, 21, x0 + 25, 21), fill=rgba(IRON))
        bell(d, x0 + 18, 24)
        d.polygon([(x0 + 1, 8), (x0 + 34, 8), (x0 + 29, 3), (x0 + 6, 3)], fill=rgba((196, 104, 78)), outline=rgba((140, 70, 60)))
    return under(outlined(art), lambda sh: sh.rectangle((12, foot - 2, 215, 203), fill=SHADOW))


def alamin_tower():
    """The tower of the old wall: broad and heavy, of pale rubble with corners of dressed stone, a flat top with
    a thin rail and two stone box-balconies high on one side, 96 x 152."""
    art, d = sheet(96, 152)
    foot = 146
    rubble(art, (6, 22, 88, foot), "alamin", RUBBLE)
    d = ImageDraw.Draw(art)
    for y in range(22, foot, 10):
        odd = (y // 10) % 2
        d.rectangle((6, y, 6 + (10 if odd else 6), y + 9), fill=rgba(IVORY[3]), outline=rgba(IVORY[1]))
        d.rectangle((88 - (6 if odd else 10), y, 88, y + 9), fill=rgba(IVORY[2]), outline=rgba(IVORY[1]))
    d.rectangle((76, 22, 88, foot), fill=rgba(RUBBLE[0] + (50,)))
    d.rectangle((4, 18, 90, 22), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    d.line((6, 10, 88, 10), fill=rgba(IRON))
    for x in range(6, 89, 7):
        d.line((x, 10, x, 18), fill=rgba(IRON))
    for bx, by in ((62, 40), (70, 66)):
        d.rectangle((bx, by, bx + 12, by + 12), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
        d.rectangle((bx - 1, by + 12, bx + 13, by + 15), fill=rgba(IVORY[1]))
    d.rectangle((28, 58, 33, 70), fill=rgba(DARK))
    d.rectangle((44, 96, 49, 106), fill=rgba(DARK))
    arch(art, 18, 34, 122, foot, IVORY, DARK, PLANK)
    return under(outlined(art), lambda sh: sh.rectangle((4, foot - 2, 95, 151), fill=SHADOW))


def princess_bridge():
    """The little bridge the street crosses the ravine on, its low face of rubble seen from the garden below:
    a parapet, one small round arch ringed in brick and the stream coming out of it, 128 x 70."""
    art, d = sheet(128, 70)
    rubble(art, (0, 8, 127, 63), "infantas", RUBBLE)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 0, 127, 8), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    for x in range(0, 128, 14):
        d.line((x, 0, x, 8), fill=rgba(IVORY[1]))
    d.pieslice((-4, 20, 36, 60), 180, 360, fill=rgba(BRICK[2]), outline=rgba(BRICK[0]))
    d.rectangle((-4, 40, 36, 63), fill=rgba(BRICK[2]))
    for a in range(180, 361, 18):
        r = math.radians(a)
        d.line((16 + math.cos(r) * 14, 40 + math.sin(r) * 14, 16 + math.cos(r) * 20, 40 + math.sin(r) * 20), fill=rgba(BRICK[0]))
    d.pieslice((2, 26, 30, 54), 180, 360, fill=rgba((30, 34, 48)))
    d.rectangle((2, 40, 30, 63), fill=rgba((30, 34, 48)))
    d.rectangle((6, 52, 25, 63), fill=rgba((52, 84, 96)))
    d.line((9, 57, 15, 57), fill=rgba((120, 168, 178)))
    d.line((0, 63, 127, 63), fill=rgba(RUBBLE[0]))
    d.rectangle((0, 64, 127, 69), fill=(20, 40, 30, 80))
    return art


def apse_drum():
    """The round end of the church that is gone, alone: a broad drum of dull pink-brown brick with three rows of
    blind arches under a flat closed rim, a piece of rubble wall at one side and one of brick at the other."""
    art, d = sheet(96, 112)
    dull = tuple(mix(c, (172, 134, 124), 0.5) for c in BRICK)
    foot = 106
    brick = (dull[4], dull[3], dull[2])
    rubble(art, (1, 44, 20, foot), "apse left", RUBBLE, 0.5)
    broken_top(art, (1, 44, 20, foot), "apse l", 8, 5)
    bricks(art, (78, 56, 94, foot), (dull[3], dull[2], dull[1]), "apse right", 3, 7)
    broken_top(art, (78, 56, 94, foot), "apse r", 6, 5)
    d = ImageDraw.Draw(art)
    d.rectangle((8, 56, 11, 80), fill=CLEAR)
    bricks(art, (12, 22, 84, foot), brick, "apse drum", 3, 7)
    d = ImageDraw.Draw(art)
    cx, half = 48, 36
    for top, high, wide in ((30, 22, 9), (57, 24, 9), (87, 15, 9)):
        d.line((12, top - 5, 84, top - 5), fill=rgba((214, 172, 152)))
        d.line((12, top - 4, 84, top - 4), fill=rgba(dull[1]))
        for turn in (-70, -50, -30, -10, 10, 30, 50, 70):
            a = math.radians(turn)
            x = cx + half * math.sin(a)
            w = max(3, round(wide * math.cos(a)))
            x0, x1 = round(x - w / 2), round(x + w / 2)
            d.rectangle((x0, top + w // 2, x1, top + high), fill=rgba(dull[0]))
            d.pieslice((x0, top, x1, top + w + 1), 180, 360, fill=rgba(dull[0]))
            d.arc((x0 - 1, top - 1, x1 + 1, top + w + 2), 180, 360, fill=rgba((214, 172, 152)))
            if w > 4:
                d.rectangle((x0 + 2, top + w // 2 + 1, x1 - 1, top + high), fill=rgba(mix(dull[1], dull[0], 0.4)))
            if top == 57 and turn in (-30, 10):
                d.rectangle((round(x), top + 9, round(x) + 1, top + 20), fill=rgba((240, 236, 226)))
    round_shade(art, (12, 22, 84, foot), 0.4)
    d = ImageDraw.Draw(art)
    d.ellipse((12, 15, 84, 29), fill=rgba(dull[4]), outline=rgba(dull[0]))
    d.arc((12, 13, 84, 29), 180, 360, fill=rgba((226, 190, 172)))
    for x in range(20, 80, 7):
        d.line((x, 18 + abs(x - 48) // 9, x + 3, 18 + abs(x - 48) // 9), fill=rgba(dull[2]))
    return art


def apse():
    """What is left of a church, before a plain pale building a floor taller than it: the round drum of brick
    with its three rows of blind arches and the pieces of wall at its sides, 96 x 146."""
    art, d = sheet(96, 146)
    foot = 140
    ashlar(art, (3, 8, 92, foot), IVORY, "behind the apse", 0.66, 9, 18, 0.05)
    d = ImageDraw.Draw(art)
    d.rectangle((1, 4, 94, 9), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    for x in (12, 34, 56, 78):
        d.rectangle((x, 16, x + 7, 28), fill=rgba(GLASS[0]), outline=rgba(IVORY[0]))
    drum = apse_drum()
    art.alpha_composite(drum, (0, 34))
    return under(outlined(art), lambda sh: sh.rectangle((0, foot - 4, 95, 145), fill=SHADOW))


def bandstand():
    """The park's bandstand: eight sides of white wrought iron on a base of red brick, thin columns one sees
    between, a railing with rings in it, a wide low roof like an open umbrella and a small white crown, 96 x 124."""
    art, d = sheet(96, 124)
    foot = 116
    bricks(art, (14, 104, 82, foot), (BRICK[4], (190, 84, 70), (128, 50, 52)), "plinth")
    d = ImageDraw.Draw(art)
    d.rectangle((12, 100, 84, 104), fill=rgba(PALE_STONE[4]), outline=rgba(PALE_STONE[0]))
    for x in (30, 60):
        d.ellipse((x, 106, x + 7, 113), fill=rgba(PALE_STONE[3]), outline=rgba((128, 50, 52)))
    white, shade = (252, 252, 252), (176, 182, 196)
    for x in (32, 48, 64):
        d.line((x, 60, x, 86), fill=rgba(shade))
    for x in (16, 80):
        d.rectangle((x - 1, 54, x, 100), fill=rgba(white))
        d.line((x + 1, 54, x + 1, 100), fill=rgba(shade))
    for x in (38, 58):
        d.line((x, 56, x, 100), fill=rgba(white))
    d.line((14, 86, 82, 86), fill=rgba(white))
    d.line((14, 98, 82, 98), fill=rgba(white))
    for x in range(16, 82, 4):
        d.line((x, 86, x, 98), fill=rgba(white))
    for x in (22, 43, 64):
        d.ellipse((x, 88, x + 8, 96), outline=rgba(white))
    for x0, x1 in ((16, 38), (38, 58), (58, 80)):
        d.arc((x0, 52, x1, 64), 180, 360, fill=rgba(white))
    d.polygon([(0, 54), (95, 54), (66, 44), (30, 44)], fill=rgba((226, 228, 234)), outline=rgba(shade))
    for x0, x1 in ((30, 8), (39, 28), (48, 48), (57, 68), (66, 88)):
        d.line((x0, 44, x1, 54), fill=rgba(shade))
    d.line((0, 55, 95, 55), fill=rgba(white))
    for x in range(2, 95, 4):
        d.line((x, 55, x + 1, 58), fill=rgba(white))
    d.rectangle((40, 32, 56, 44), fill=rgba(white), outline=rgba(shade))
    for x in range(42, 56, 3):
        d.line((x, 34, x, 42), fill=rgba(shade))
    d.polygon([(38, 32), (58, 32), (48, 25)], fill=rgba(white), outline=rgba(shade))
    for x in (40, 48, 56):
        d.line((x, 32, x, 27 if x != 48 else 16), fill=rgba(white))
    return under(outlined(art), lambda sh: sh.rectangle((12, foot - 2, 90, 123), fill=SHADOW))


def old_gate():
    """What is left of a gate of the old wall: a deep block of rubble with thin bands of brick, alone, one tall
    arch through it and a broken top, 96 x 128."""
    art, d = sheet(96, 128)
    foot = 122
    brick = (BRICK[4], BRICK[3], BRICK[1])
    rubble(art, (6, 22, 28, foot), "gate flank", RUBBLE, 0.36)
    rubble(art, (28, 14, 90, foot), "gate face", RUBBLE, 0.68)
    for y in (36, 66, 96):
        bricks(art, (28, y, 90, y + 3), brick, "gate band %d" % y, 2, 6)
    px = art.load()
    rng = random.Random("gate top")
    cut = 6
    for x in range(6, 91):
        if x % 5 == 0:
            cut = max(0, min(12, cut + rng.choice((-4, -2, 0, 2, 4))))
        slope = max(0, 28 - x) * 2 // 3 + max(0, x - 44) // 3
        for y in range(14, 14 + cut + slope):
            px[x, y] = CLEAR
    d = ImageDraw.Draw(art)
    d.line((28, 26, 28, foot), fill=rgba(RUBBLE[4]))
    cxa, ra = 62, 19
    inner = mix(RUBBLE[1], (70, 54, 60), 0.3)
    for y in range(44, foot + 1):
        for x in range(36, 90):
            far = math.hypot(x - cxa, y - 70) if y < 70 else abs(x - cxa)
            if far <= ra:
                deep = x < cxa - ra + 11 - (y < 62) * 3
                px[x, y] = rgba(inner if (x * 3 + y) % 7 else RUBBLE[0]) if deep else CLEAR
            elif far <= ra + 3:
                px[x, y] = rgba(BRICK[3] if (y // 3 + x // 4) % 2 else BRICK[2])
    return under(outlined(art), lambda sh: (sh.rectangle((6, foot - 2, 44, 127), fill=SHADOW), sh.rectangle((80, foot - 2, 95, 127), fill=SHADOW)))


def five_sided_tower():
    """The tower of the west garden: broad and blunt, of worn grey-brown cut stone, a corner down its front
    telling its five sides, no battlements, a small stone box near the top, and over its arched door a window
    of lattice, 96 x 136."""
    art, d = sheet(96, 136)
    foot = 130
    stone = ramp5((222, 204, 172), (120, 102, 86))
    ashlar(art, (8, 14, 62, foot), stone, "five lit", 0.66, 6, 11)
    ashlar(art, (62, 18, 88, foot), stone, "five shade", 0.34, 6, 11)
    speckle(art, (8, 14, 88, foot), [stone[1], stone[2], stone[4]], 0.07, "five grain")
    px = art.load()
    for x in range(62, 89):
        for y in range(14, 18 + (x - 62) // 7):
            px[x, y] = CLEAR
    d = ImageDraw.Draw(art)
    d.line((62, 16, 62, foot), fill=rgba(stone[4]))
    d.line((63, 18, 63, foot), fill=rgba(stone[0]))
    d.line((8, 14, 62, 14), fill=rgba((244, 232, 204)))
    d.rectangle((44, 10, 58, 22), fill=rgba(stone[3]), outline=rgba(stone[0]))
    d.rectangle((48, 13, 54, 18), fill=rgba(DARK))
    d.polygon([(44, 22), (58, 22), (55, 28), (47, 28)], fill=rgba(stone[1]), outline=rgba(stone[0]))
    arch(art, 18, 34, 104, foot, stone, DARK, PLANK)
    d = ImageDraw.Draw(art)
    d.rectangle((19, 80, 33, 96), fill=rgba((244, 240, 228)), outline=rgba(stone[0]))
    d.pieslice((19, 72, 33, 88), 180, 360, fill=rgba((244, 240, 228)), outline=rgba(stone[0]))
    for y in range(75, 96):
        for x in range(21, 32):
            if y < 80 and math.hypot(x - 26, y - 80) > 6:
                continue
            if (x + y) % 4 in (0, 1) and (x - y) % 4 in (0, 1):
                px[x, y] = rgba((52, 48, 60))
    d.rectangle((72, 60, 74, 70), fill=rgba(DARK))
    return under(outlined(art), lambda sh: sh.rectangle((8, foot - 2, 95, 135), fill=SHADOW))


def play_stage():
    """A stage of planks set across the street for a play in the open air: a painted cloth of a night with a
    moon behind it, two red curtains and a trunk of costumes, 96 x 100."""
    art, d = sheet(96, 100)
    foot = 94
    d.rectangle((6, 8, 9, foot), fill=rgba(PLANK[0]))
    d.rectangle((86, 8, 89, foot), fill=rgba(PLANK[0]))
    d.rectangle((4, 6, 91, 10), fill=rgba(PLANK[1]), outline=rgba(INK[:3]))
    d.rectangle((10, 10, 85, 70), fill=rgba((40, 44, 84)))
    d.ellipse((58, 18, 74, 34), fill=rgba((250, 240, 190)))
    d.ellipse((62, 16, 78, 32), fill=rgba((40, 44, 84)))
    for x, y in ((20, 20), (34, 30), (46, 16), (26, 44), (70, 48)):
        d.point((x, y), fill=rgba((250, 240, 190)))
    d.polygon([(10, 70), (28, 52), (40, 60), (56, 46), (85, 70)], fill=rgba((28, 30, 56)))
    for x0, x1 in ((10, 24), (71, 85)):
        d.rectangle((x0, 10, x1, 74), fill=rgba((176, 44, 48)))
        for x in range(x0 + 3, x1, 4):
            d.line((x, 10, x, 74), fill=rgba((120, 28, 40)))
    d.rectangle((2, 72, 93, foot), fill=rgba(PLANK[2]), outline=rgba(INK[:3]))
    for x in range(2, 94, 12):
        d.line((x, 72, x, foot), fill=rgba(PLANK[0]))
    d.rectangle((2, 72, 93, 76), fill=rgba(PLANK[3] if len(PLANK) > 3 else PLANK[2]))
    d.rectangle((60, 60, 80, 73), fill=rgba((132, 88, 52)), outline=rgba(INK[:3]))
    d.line((60, 65, 80, 65), fill=rgba(INK[:3]))
    return under(outlined(art), lambda sh: sh.rectangle((2, foot - 2, 95, 99), fill=SHADOW))


def lions_court():
    """The palace courtyard seen from inside, the room's whole picture: along the far side two galleries, the
    lower on plain round columns before a deep red wall with grilled windows, a pair of great lions facing
    each other carved over each of its broken arches, the upper on twisted columns under griffins, a pierced
    parapet between them, a floor of small cobbles crossed by strips of stone, and down each long side the
    paved walk of a gallery whose columns stand in the room, 480 x 832."""
    art, d = sheet(480, 800)
    stone = ramp5((250, 232, 188), (146, 110, 74))
    red, deep = (176, 46, 40), (104, 30, 34)
    d.rectangle((0, 0, 479, 799), fill=rgba((54, 44, 52)))
    x0, x1 = 64, 415
    # the floor: cobbles and strips of slabs
    d.rectangle((x0, 224, x1, 735), fill=rgba((158, 148, 130)))
    rng = random.Random("court cobbles")
    px = art.load()
    for y in range(224, 736):
        for x in range(x0, x1 + 1):
            if (x + (y // 3) * 2) % 4 == 0 or y % 3 == 0:
                px[x, y] = rgba(rng.choice(((132, 122, 108), (144, 134, 118), (120, 112, 102))))
            elif rng.random() < 0.3:
                px[x, y] = rgba(rng.choice(((176, 166, 146), (168, 156, 134), (186, 178, 160))))
    slab, joint = (222, 212, 188), (150, 140, 122)
    for box in ((136, 256, 343, 263), (136, 696, 343, 703), (136, 256, 143, 703), (336, 256, 343, 703), (236, 264, 243, 695), (144, 400, 335, 407), (144, 552, 335, 559)):
        d.rectangle(box, fill=rgba(slab), outline=rgba(joint))
        if box[2] - box[0] > box[3] - box[1]:
            for x in range(box[0] + 12, box[2], 12):
                d.line((x, box[1], x, box[3]), fill=rgba(joint))
                d.line((x + 3, box[1] + 3, x + 7, box[1] + 3), fill=rgba((96, 90, 86)))
        else:
            for y in range(box[1] + 12, box[3], 12):
                d.line((box[0], y, box[2], y), fill=rgba(joint))
                d.line((box[0] + 3, y + 4, box[0] + 3, y + 8), fill=rgba((96, 90, 86)))
    d.rectangle((x0, 224, x1, 233), fill=rgba((196, 186, 164)))
    d.line((x0, 233, x1, 233), fill=rgba(joint))
    # the eaves
    d.rectangle((x0, 0, x1, 223), fill=rgba(stone[3]))
    tiles(art, [(x0, 0), (x1, 0), (x1, 12), (x0, 12)], 31)
    d = ImageDraw.Draw(art)
    d.rectangle((x0, 12, x1, 17), fill=rgba((70, 44, 40)))
    for x in range(x0 + 2, x1, 8):
        d.rectangle((x, 14, x + 3, 17), fill=rgba((112, 72, 54)))
    bays, wide = 5, 70
    left = x0 + 1
    # the two carved bands, their ground worked all over
    for top, foot in ((18, 46), (104, 142)):
        d.rectangle((x0, top, x1, foot), fill=rgba(stone[2]))
        for y in range(top + 1, foot, 3):
            for x in range(x0 + (y % 2) * 2, x1, 4):
                d.point((x, y), fill=rgba(stone[1]))
                d.point((x + 1, y + 1), fill=rgba(stone[3]))
        d.line((x0, top, x1, top), fill=rgba(stone[4]))
        d.line((x0, top + 1, x1, top + 1), fill=rgba(stone[0]))
    # the upper gallery: dark behind, griffins over broken arches, twisted columns
    d.rectangle((x0, 46, x1, 99), fill=rgba(stone[2]))
    for i in range(bays):
        mid = left + i * wide + wide // 2
        scalloped(d, mid, wide // 2 - 5, 42, 99, (74, 34, 38), stone[4], (255, 248, 220))
        relief_beast(d, mid - 34, 20, 1, stone, True)
        relief_beast(d, mid + 4, 20, -1, stone, True)
        d.rectangle((mid - 2, 27, mid + 2, 41), fill=rgba(stone[4]), outline=rgba(stone[0]))
        d.ellipse((mid - 3, 21, mid + 3, 27), fill=rgba(stone[4]), outline=rgba(stone[0]))
    for i in range(bays + 1):
        x = left + i * wide - 4
        d.rectangle((x, 46, x + 7, 99), fill=rgba(stone[4]), outline=rgba(stone[0]))
        for y in range(48, 98, 5):
            d.line((x + 1, y + 4, x + 6, y), fill=rgba(stone[1]))
            d.line((x + 1, y + 5, x + 6, y + 1), fill=rgba((255, 248, 220)))
        d.rectangle((x - 2, 56, x + 9, 59), fill=rgba(stone[4]), outline=rgba(stone[0]))
        d.rectangle((x - 2, 42, x + 9, 46), fill=rgba(stone[4]), outline=rgba(stone[0]))
    # the pierced parapet, lace of stone before the dark of the gallery
    d.rectangle((x0, 78, x1, 99), fill=rgba(stone[4]), outline=rgba(stone[0]))
    for x in range(x0 + 4, x1 - 10, 12):
        d.ellipse((x, 81, x + 9, 96), fill=rgba((74, 34, 38)), outline=rgba(stone[1]))
        d.line((x, 88, x + 9, 88), fill=rgba(stone[4]))
        d.line((x + 4, 81, x + 4, 96), fill=rgba(stone[4]))
        d.line((x + 5, 81, x + 5, 96), fill=rgba(stone[3]))
        d.ellipse((x + 3, 86, x + 6, 91), fill=rgba(stone[4]), outline=rgba(stone[1]))
    d.rectangle((x0, 99, x1, 104), fill=rgba(stone[4]), outline=rgba(stone[0]))
    for x in range(x0 + 2, x1, 4):
        d.point((x, 102), fill=rgba(stone[1]))
    # the lower gallery: the red wall and its grilles, lions over the arches, plain columns
    d.rectangle((x0, 142, x1, 223), fill=rgba(stone[2]))
    for i in range(bays):
        mid = left + i * wide + wide // 2
        scalloped(d, mid, wide // 2 - 3, 140, 223, red, stone[4], (255, 248, 220))
        d.rectangle((mid - 28, 160, mid + 28, 166), fill=rgba(deep))
        d.rectangle((mid - 9, 176, mid + 9, 204), fill=rgba((52, 34, 40)), outline=rgba(deep))
        for gx in range(mid - 7, mid + 9, 3):
            d.line((gx, 177, gx, 203), fill=rgba((104, 84, 70)))
        for gy in range(180, 204, 4):
            d.line((mid - 8, gy, mid + 8, gy), fill=rgba((104, 84, 70)))
        d.rectangle((mid - 28, 218, mid + 28, 223), fill=rgba((198, 186, 164)))
        relief_beast(d, mid - 35, 110, 1, stone)
        relief_beast(d, mid + 5, 110, -1, stone)
        d.polygon([(mid - 4, 116), (mid + 4, 116), (mid + 4, 126), (mid, 131), (mid - 4, 126)], fill=rgba(stone[4]), outline=rgba(stone[0]))
        d.line((mid, 118, mid, 127), fill=rgba(stone[1]))
        d.ellipse((mid - 3, 108, mid + 3, 114), fill=rgba(stone[4]), outline=rgba(stone[0]))
    # the wall stands back in the shade of the gallery: darker under the arches, and every column throws its own
    px = art.load()
    for y in range(140, 224):
        for x in range(x0, x1 + 1):
            if px[x, y][:3] == red:
                depth = min(1.0, max(0.0, (y - 158) / 46))
                px[x, y] = rgba(mix((66, 20, 30), red, depth))
            elif px[x, y][:3] == deep:
                px[x, y] = rgba((52, 18, 28))
    d = ImageDraw.Draw(art)
    for i in range(bays + 1):
        x = left + i * wide - 4
        for y in range(160, 218):
            for sx in range(x + 9, x + 15):
                if x0 <= sx <= x1 and px[sx, y][0] > 60 and px[sx, y][1] < 60:
                    px[sx, y] = rgba(mix(px[sx, y][:3], (40, 14, 24), 0.45))
        d.rectangle((x, 158, x + 7, 217), fill=rgba(stone[4]))
        d.rectangle((x, 158, x + 1, 217), fill=rgba((255, 248, 220)))
        d.rectangle((x + 6, 158, x + 7, 217), fill=rgba(stone[2]))
        d.line((x - 1, 158, x - 1, 217), fill=rgba(stone[0]))
        d.line((x + 8, 158, x + 8, 217), fill=rgba(stone[0]))
        d.rectangle((x - 3, 150, x + 10, 158), fill=rgba(stone[4]), outline=rgba(stone[0]))
        d.rectangle((x - 1, 146, x + 8, 150), fill=rgba(stone[3]), outline=rgba(stone[0]))
        d.rectangle((x - 3, 216, x + 10, 223), fill=rgba(stone[3]), outline=rgba(stone[0]))
    # the walks of the side galleries: slabs in the shade, a kerb where the columns stand
    for gx, kerb in ((64, 96), (384, 383)):
        d.rectangle((gx, 234, gx + 31, 735), fill=rgba((170, 160, 142)))
        for y in range(240, 736, 16):
            d.line((gx, y, gx + 31, y), fill=rgba(joint))
            d.line((gx + 16 * (y // 16 % 2), y, gx + 16 * (y // 16 % 2), y + 15), fill=rgba(joint))
        d.rectangle((min(kerb, kerb + (4 if kerb == 96 else -4)), 234, max(kerb, kerb + (4 if kerb == 96 else -4)), 735), fill=rgba(slab), outline=rgba(joint))
    shade = Image.new("RGBA", art.size, CLEAR)
    for gx in (64, 384):
        ImageDraw.Draw(shade).rectangle((gx, 234, gx + 31, 735), fill=(40, 20, 30, 70))
    art.alpha_composite(shade)
    # the walls at the sides and the near one, with the way out
    for a, b in ((0, 63), (416, 479)):
        ashlar(art, (a, 0, b, 799), GOLD, "side %d" % a, 0.42, 9, 16)
    ashlar(art, (0, 736, 479, 799), GOLD, "near", 0.36, 9, 16)
    d = ImageDraw.Draw(art)
    d.rectangle((224, 736, 255, 767), fill=rgba((196, 186, 164)))
    # one row more of roof above, so that the eaves fall inside the room
    whole, d = sheet(480, 832)
    whole.paste(art, (0, 32))
    whole.paste(art.crop((0, 300, 480, 332)), (0, 0))
    tiles(whole, [(64, 0), (415, 0), (415, 44), (64, 44)], 31)
    return whole


def main_street():
    """The paving of the main street: grey slabs crossed by red bands, 64 x 256."""
    art, d = sheet(64, 256)
    rng = random.Random("calle mayor")
    for y in range(0, 256, 16):
        for x in range(0, 64, 16):
            tone = rng.choice((196, 202, 208))
            d.rectangle((x, y, x + 15, y + 15), fill=rgba((tone, tone, tone + 6)), outline=rgba((172, 174, 184)))
    for y in range(56, 224, 48):
        d.rectangle((0, y, 63, y + 7), fill=rgba((186, 78, 70)))
        d.line((0, y + 7, 63, y + 7), fill=rgba((140, 52, 56)))
    return art


def pantheon():
    """The pantheon seen from its garden: cream stone on a grey platform with wide steps, a broad centre face
    with one tall round arch and a rose window in it, a lower arm at each side, turrets at the corners, a drum
    of long windows as wide as the centre and a dome of purple ribs under a stone crown and a cross, 224 x 244."""
    art, d = sheet(224, 244)
    foot = 236
    grey = ramp5((206, 206, 210), (120, 122, 132))
    cream = ramp5((244, 234, 206), (160, 144, 116))
    mid = 112
    d.rectangle((8, 208, 215, foot), fill=rgba(grey[3]), outline=rgba(grey[0]))
    d.line((8, 212, 215, 212), fill=rgba(grey[4]))
    for i, y in enumerate(range(210, foot + 1, 6)):
        d.rectangle((mid - 30 - i * 4, y, mid + 30 + i * 4, y + 5), fill=rgba(grey[4]), outline=rgba(grey[1]))
    # the arms, lower, and the centre face
    ashlar(art, (26, 134, 197, 208), cream, "arms", 0.7, 8, 15, 0.1)
    ashlar(art, (68, 96, 155, 208), cream, "front", 0.78, 8, 15)
    d = ImageDraw.Draw(art)
    d.polygon([(64, 98), (mid, 78), (159, 98)], fill=rgba(cream[3]), outline=rgba(cream[0]))
    d.ellipse((mid - 5, 84, mid + 5, 94), fill=rgba(cream[1]), outline=rgba(cream[0]))
    for x0, x1 in ((26, 67), (156, 197)):
        d.rectangle((x0, 129, x1, 134), fill=rgba(PURPLE[1]), outline=rgba(PURPLE[0]))
        d.polygon([(x0, 129), (x1, 129), (x1 - 8 if x0 < mid else x1, 122), (x0 if x0 < mid else x0 + 8, 122)], fill=rgba(PURPLE[2]), outline=rgba(PURPLE[0]))
        cx = (x0 + x1) // 2
        d.rectangle((cx - 9, 152, cx + 9, 196), fill=rgba(cream[1]))
        d.pieslice((cx - 9, 143, cx + 9, 161), 180, 360, fill=rgba(cream[1]))
        for wx in (cx - 6, cx + 1):
            d.rectangle((wx, 156, wx + 5, 192), fill=rgba(GLASS[0]))
            d.pieslice((wx, 152, wx + 5, 160), 180, 360, fill=rgba(GLASS[0]))
        d.line((x0, 200, x1, 200), fill=rgba(cream[2]))
    # the one tall arch of the centre, its rose window and the door
    d.pieslice((82, 108, 142, 168), 180, 360, fill=rgba(cream[1]))
    d.rectangle((82, 138, 142, 208), fill=rgba(cream[1]))
    d.arc((82, 108, 142, 168), 180, 360, fill=rgba(cream[4]), width=2)
    d.arc((86, 112, 138, 164), 180, 360, fill=rgba(cream[2]))
    d.ellipse((mid - 12, 118, mid + 12, 142), fill=rgba(GLASS[0]), outline=rgba(cream[4]))
    for a in range(0, 180, 30):
        r = math.radians(a)
        d.line((mid - math.cos(r) * 11, 130 - math.sin(r) * 11, mid + math.cos(r) * 11, 130 + math.sin(r) * 11), fill=rgba(cream[3]))
    for wx in (92, 122):
        d.rectangle((wx, 152, wx + 9, 176), fill=rgba(GLASS[0]))
        d.pieslice((wx, 146, wx + 9, 158), 180, 360, fill=rgba(GLASS[0]))
    arch(art, mid - 11, mid + 11, 176, 208, cream, (58, 40, 44), PLANK)
    d = ImageDraw.Draw(art)
    # the turrets
    for cx, top in ((28, 112), (195, 112), (68, 80), (155, 80)):
        d.rectangle((cx - 6, top + 14, cx + 6, 208), fill=rgba(cream[4]), outline=rgba(cream[1]))
        d.rectangle((cx + 3, top + 15, cx + 5, 207), fill=rgba(cream[2]))
        d.rectangle((cx - 7, top + 10, cx + 7, top + 14), fill=rgba(cream[3]), outline=rgba(cream[0]))
        d.rectangle((cx - 2, top + 18, cx + 2, top + 30), fill=rgba(DARK))
        d.polygon([(cx - 6, top + 10), (cx + 6, top + 10), (cx, top - 8)], fill=rgba(cream[3]), outline=rgba(cream[0]))
        d.line((cx, top - 8, cx, top - 12), fill=rgba(cream[0]))
    # the drum, as wide as the centre
    d.rectangle((72, 48, 151, 96), fill=rgba(cream[4]))
    d.rectangle((134, 48, 151, 96), fill=rgba(cream[2]))
    d.rectangle((72, 48, 80, 96), fill=rgba((255, 250, 232)))
    d.rectangle((70, 44, 153, 48), fill=rgba(cream[3]), outline=rgba(cream[0]))
    d.rectangle((70, 88, 153, 92), fill=rgba(cream[3]), outline=rgba(cream[0]))
    for wx in range(77, 146, 10):
        d.rectangle((wx, 58, wx + 5, 84), fill=rgba(DARK))
        d.pieslice((wx, 54, wx + 5, 62), 180, 360, fill=rgba(DARK))
    d.rectangle((72, 48, 151, 96), outline=rgba(cream[0]))
    # the dome: ribbed, a dull purple-rose
    px = art.load()
    for y in range(10, 45):
        t = (44 - y) / 34
        half = 40 * math.sqrt(max(0.0, 1 - t * t))
        for x in range(int(mid - half), int(mid + half) + 1):
            side = (x - mid) / max(1.0, half)
            rib = abs(((side * 4.5) % 1.0) - 0.5) > 0.42
            tone = PURPLE[0] if rib else (PURPLE[3] if side < -0.5 else PURPLE[2] if side < 0.2 else PURPLE[1])
            px[x, y] = rgba(mix(tone, (150, 120, 130), 0.18))
    d = ImageDraw.Draw(art)
    d.arc((mid - 40, 10, mid + 40, 78), 180, 360, fill=rgba(PURPLE[0]))
    d.rectangle((mid - 6, 5, mid + 6, 10), fill=rgba(cream[4]), outline=rgba(cream[0]))
    for x in (mid - 6, mid - 2, mid + 2, mid + 6):
        d.line((x, 2, x, 5), fill=rgba(cream[1]))
    d.line((mid, 4, mid, 0), fill=rgba(IRON))
    d.line((mid - 3, 1, mid + 3, 1), fill=rgba(IRON))
    return under(outlined(art), lambda sh: sh.rectangle((8, foot - 2, 223, 243), fill=SHADOW))


def play_blocks():
    """The playground's little castles of big blocks: blue and green walls with arches under red pitched
    roofs, and a few loose blocks, 72 x 58."""
    art, d = sheet(72, 58)
    blue, green, red, yellow = ((92, 150, 220), (52, 104, 180)), ((120, 196, 96), (66, 140, 70)), ((226, 70, 62), (160, 40, 46)), ((246, 206, 70), (196, 150, 40))

    def block(x0, y0, x1, y1, tone):
        d.rectangle((x0, y0, x1, y1), fill=rgba(tone[0]))
        d.rectangle((x1 - 3, y0, x1, y1), fill=rgba(tone[1]))
        d.line((x0, y1, x1, y1), fill=rgba(tone[1]))

    def roof(x0, x1, y):
        mid = (x0 + x1) // 2
        d.polygon([(x0 - 1, y), (mid, y - 9), (x1 + 1, y)], fill=rgba(red[0]))
        d.polygon([(mid, y - 9), (x1 + 1, y), (mid + 3, y)], fill=rgba(red[1]))

    block(4, 22, 15, 48, blue)
    block(28, 22, 39, 48, blue)
    block(16, 22, 27, 32, green)
    d.pieslice((15, 30, 28, 44), 180, 360, fill=rgba(green[0]))
    d.pieslice((17, 33, 26, 45), 180, 360, fill=CLEAR)
    d.rectangle((16, 32, 27, 38), fill=rgba(green[0]))
    d.pieslice((17, 34, 26, 46), 180, 360, fill=CLEAR)
    roof(4, 15, 22)
    roof(16, 27, 22)
    roof(28, 39, 22)
    block(46, 32, 57, 50, green)
    block(46, 22, 57, 31, blue)
    roof(46, 57, 22)
    block(60, 42, 68, 50, yellow)
    block(40, 46, 45, 51, red)
    return under(outlined(art), lambda sh: sh.ellipse((2, 44, 70, 57), fill=SHADOW))


def garden_wall():
    """One tile of the wall round the pantheon's garden, seen from before it: even courses of pale stone under
    a flat cap, 32 x 34."""
    art, d = sheet(32, 34)
    d.rectangle((0, 8, 31, 30), fill=rgba(IVORY[3]))
    for i, y in enumerate(range(8, 31, 6)):
        d.line((0, y, 31, y), fill=rgba(IVORY[1]))
        for x in range((i % 2) * 8, 32, 16):
            d.line((x, y, x, y + 6), fill=rgba(IVORY[1]))
    d.rectangle((0, 3, 31, 8), fill=rgba(IVORY[4]))
    d.line((0, 3, 31, 3), fill=rgba(IVORY[0]))
    d.line((0, 8, 31, 8), fill=rgba(IVORY[1]))
    d.line((0, 30, 31, 30), fill=rgba(INK[:3]))
    return under(art, lambda sh: sh.rectangle((0, 30, 31, 33), fill=SHADOW))


def round_shade(art, box, deep=0.4):
    """Darkens `box` towards its right side and a little at its left edge, as a round wall lit from the left."""
    px = art.load()
    x0, y0, x1, y1 = box
    wide = max(1, x1 - x0)
    for x in range(x0, x1 + 1):
        t = (x - x0) / wide
        k = 1 - deep * max(0.0, t - 0.45) / 0.55 - 0.14 * max(0.0, 0.1 - t) / 0.1
        for y in range(y0, y1 + 1):
            r, g, b, a = px[x, y]
            if a:
                px[x, y] = (int(r * k), int(g * k), int(b * min(1.0, k + 0.04)), a)


def broken_top(art, box, seed, deep=10, step=6):
    """Bites an uneven skyline out of the top of `box`, as a wall that lost its upper courses."""
    px = art.load()
    rng = random.Random(seed)
    x0, y0, x1, _ = box
    cut = rng.randrange(deep)
    for x in range(x0, x1 + 1):
        if (x - x0) % step == 0:
            cut = max(0, min(deep, cut + rng.choice((-4, -2, 0, 2, 4))))
        for y in range(y0, y0 + cut):
            px[x, y] = CLEAR


def market():
    """The market hall: a base of rubble stone between brick piers with wide doors, a floor of brick with small
    arched windows, and a stepped gable with pale panels over the entrance, 160 x 150."""
    art, d = sheet(160, 150)
    foot = 144
    brick = (BRICK[4], BRICK[3], BRICK[1])
    bricks(art, (4, 58, 155, 100), brick, "market wall")
    rubble(art, (4, 100, 155, foot), "market base", RUBBLE, 0.62)
    # the stepped gable, widening down to the eaves
    for i, (x0, x1) in enumerate(((62, 97), (52, 107), (42, 117), (32, 127))):
        bricks(art, (x0, 12 + i * 12, x1, 58), brick, "gable %d" % i)
    d = ImageDraw.Draw(art)
    for i, (x0, x1) in enumerate(((62, 97), (52, 107), (42, 117), (32, 127))):
        y = 12 + i * 12
        for x in range(x0, x1, 7):
            d.rectangle((x, y - 3, x + 3, y), fill=rgba(BRICK[3]))
        d.line((x0, y, x1, y), fill=rgba(BRICK[4]))
    d.rectangle((48, 30, 111, 54), fill=rgba((232, 214, 196)), outline=rgba(BRICK[0]))
    for x in range(53, 106, 10):
        d.rectangle((x, 38, x + 5, 52), fill=rgba(DARK))
        d.pieslice((x, 34, x + 5, 42), 180, 360, fill=rgba(DARK))
        d.arc((x - 1, 33, x + 6, 43), 180, 360, fill=rgba(BRICK[1]))
    d.rectangle((70, 18, 89, 26), fill=rgba((232, 214, 196)), outline=rgba(BRICK[0]))
    eaves(art, 2, 157, 56, BRICK)
    d = ImageDraw.Draw(art)
    for x in (12, 28, 132, 146):
        d.rectangle((x, 72, x + 6, 88), fill=rgba(DARK))
        d.pieslice((x, 67, x + 6, 77), 180, 360, fill=rgba(DARK))
        d.arc((x - 1, 66, x + 7, 78), 180, 360, fill=rgba(BRICK[0]))
        d.line((x - 1, 89, x + 7, 89), fill=rgba(BRICK[4]))
    for x in (50, 64, 90, 104):
        d.rectangle((x, 72, x + 6, 88), fill=rgba(DARK))
        d.pieslice((x, 67, x + 6, 77), 180, 360, fill=rgba(DARK))
        d.arc((x - 1, 66, x + 7, 78), 180, 360, fill=rgba(BRICK[0]))
    d.rectangle((4, 98, 155, 100), fill=rgba(BRICK[1]))
    for x in (4, 40, 110, 148):
        bricks(art, (x, 100, x + 7, foot), brick, "pier %d" % x)
    d = ImageDraw.Draw(art)
    for x0, x1 in ((14, 34), (118, 142)):
        d.rectangle((x0, 116, x1, foot), fill=rgba((92, 70, 58)))
        d.pieslice((x0, 108, x1, 126), 180, 360, fill=rgba((92, 70, 58)))
        d.arc((x0 - 1, 107, x1 + 1, 127), 180, 360, fill=rgba(BRICK[3]), width=2)
        for x in range(x0 + 4, x1, 5):
            d.line((x, 114, x, foot), fill=rgba((66, 50, 46)))
    arch(art, 66, 94, 104, foot, BRICK, DARK, PLANK)
    return under(outlined(art), lambda sh: sh.rectangle((4, foot - 2, 159, 149), fill=SHADOW))


def low_basin(d, box, rim, water):
    """A wide low round basin seen from the front and a little above: its wall, its flat rim and the water."""
    x0, y0, x1, y1 = box
    high = y1 - y0
    d.ellipse((x0, y0 + 6, x1, y1), fill=rgba(rim[1]), outline=rgba(rim[0]))
    d.rectangle((x0, y0 + high // 2 - 3, x1, y0 + high // 2 + 3), fill=rgba(rim[1]))
    d.ellipse((x0, y0, x1, y1 - 6), fill=rgba(rim[4]), outline=rgba(rim[0]))
    d.ellipse((x0 + 5, y0 + 3, x1 - 5, y1 - 9), fill=rgba(water), outline=rgba(rim[2]))
    d.arc((x0 + 9, y0 + 5, x1 - 9, y1 - 11), 195, 300, fill=rgba(mix(water, (255, 255, 255), 0.5)))


def neptune():
    """The little square of the main street: a white sea god, bearded, an arm raised and a cloth round him, on
    a block in a square green pool, clipped hedges round it, 96 x 100."""
    art, d = sheet(96, 100)
    hedge = ((104, 156, 76), (72, 124, 62), (46, 90, 54))
    d.rectangle((2, 50, 93, 94), fill=rgba(hedge[1]), outline=rgba(hedge[2]))
    d.rectangle((2, 50, 93, 55), fill=rgba(hedge[0]))
    speckle(art, (2, 50, 93, 94), [hedge[0], hedge[2]], 0.12, "jardinillo")
    d.rectangle((2, 87, 93, 94), fill=rgba(hedge[2]))
    d.rectangle((11, 57, 84, 85), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    d.rectangle((14, 60, 81, 82), fill=rgba((118, 164, 112)))
    d.line((17, 63, 40, 63), fill=rgba((176, 212, 168)))
    d.line((58, 79, 78, 79), fill=rgba((86, 134, 96)))
    d.rectangle((38, 58, 57, 76), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.rectangle((38, 58, 57, 60), fill=rgba(IVORY[4]))
    d.rectangle((52, 61, 56, 75), fill=rgba(IVORY[2]))
    white, shade = (250, 248, 242), (190, 192, 204)
    # legs, the cloth at the hips, the chest, the head with its beard
    d.rectangle((43, 45, 46, 58), fill=rgba(white))
    d.rectangle((49, 46, 52, 58), fill=rgba(white))
    d.line((52, 46, 52, 58), fill=rgba(shade))
    d.line((46, 47, 46, 57), fill=rgba(shade))
    d.polygon([(41, 38), (54, 37), (56, 47), (49, 45), (42, 49)], fill=rgba(white), outline=rgba(shade))
    d.polygon([(42, 25), (54, 25), (53, 38), (43, 38)], fill=rgba(white))
    d.line((53, 26, 52, 38), fill=rgba(shade))
    d.line((48, 28, 48, 36), fill=rgba(shade))
    d.line((44, 31, 51, 31), fill=rgba(shade))
    d.rectangle((45, 15, 51, 21), fill=rgba(white))
    d.rectangle((44, 13, 52, 15), fill=rgba(shade))
    d.polygon([(45, 21), (51, 21), (50, 26), (48, 27), (46, 26)], fill=rgba(shade))
    # one arm raised, the other down on the cloth that falls to the block
    d.line((43, 26, 37, 19), fill=rgba(white), width=2)
    d.line((37, 19, 35, 8), fill=rgba(white), width=2)
    d.rectangle((34, 5, 36, 8), fill=rgba(white))
    d.line((54, 27, 58, 37), fill=rgba(white), width=2)
    d.polygon([(57, 37), (62, 36), (64, 55), (58, 57)], fill=rgba(white), outline=rgba(shade))
    d.line((60, 40, 61, 54), fill=rgba(shade))
    return under(outlined(art), lambda sh: sh.rectangle((2, 92, 95, 99), fill=SHADOW))


def balcony(d, x0, x1, y, high=6):
    """A small balcony of black iron: its floor, its rail and its thin bars."""
    d.line((x0, y, x1, y), fill=rgba((40, 38, 50)))
    d.line((x0, y - high, x1, y - high), fill=rgba((40, 38, 50)))
    for x in range(x0, x1 + 1, 2):
        d.line((x, y - high, x, y), fill=rgba((40, 38, 50)))
    d.line((x0 - 1, y + 1, x1 + 1, y + 1), fill=rgba((92, 88, 96)))


def shuttered(d, x, y, wide, high, wall):
    """A tall window in a white surround, white shutters folded to its sides."""
    white, shade = (250, 248, 240), (206, 206, 212)
    d.rectangle((x - 4, y - 3, x + wide + 3, y + high), fill=rgba(white), outline=rgba(mix(wall, (90, 70, 70), 0.45)))
    d.rectangle((x - 5, y - 5, x + wide + 4, y - 3), fill=rgba(white), outline=rgba(shade))
    d.rectangle((x, y, x + wide - 1, y + high - 1), fill=rgba(GLASS[0]))
    d.rectangle((x, y, x + wide // 2 - 1, y + high // 2), fill=rgba(GLASS[1]))
    d.line((x + wide // 2, y, x + wide // 2, y + high - 1), fill=rgba(white))
    for sx in (x - 3, x + wide):
        d.rectangle((sx, y, sx + 2, y + high - 1), fill=rgba(white))
        for sy in range(y + 1, y + high - 1, 2):
            d.line((sx, sy, sx + 2, sy), fill=rgba(shade))


def square_houses():
    """The houses of the main square: one long front of salmon orange beside a yellow one, three floors of
    windows in white surrounds with white shutters and small black balconies under dark eaves, over an arcade
    of stone columns with plain awnings, 256 x 192."""
    art, d = sheet(256, 192)
    foot = 186
    yellow, orange = (244, 204, 84), (236, 138, 96)
    d.rectangle((4, 18, 84, 148), fill=rgba(yellow))
    d.rectangle((85, 12, 251, 148), fill=rgba(orange))
    speckle(art, (4, 18, 84, 148), [(234, 190, 70), (250, 216, 110)], 0.05, "yellow house")
    speckle(art, (85, 12, 251, 148), [(226, 126, 86), (244, 152, 112)], 0.05, "orange house")
    d.line((84, 18, 84, 148), fill=rgba((150, 96, 70)))
    # the eaves, dark, and a strip of roof over each
    tiles(art, [(2, 10), (86, 10), (86, 18), (2, 18)], 21)
    tiles(art, [(84, 4), (253, 4), (253, 12), (84, 12)], 22)
    d = ImageDraw.Draw(art)
    d.rectangle((2, 18, 86, 21), fill=rgba((74, 52, 48)))
    d.rectangle((83, 12, 253, 15), fill=rgba((74, 52, 48)))
    for x in range(4, 86, 5):
        d.point((x, 22), fill=rgba((74, 52, 48)))
    for x in range(86, 252, 5):
        d.point((x, 16), fill=rgba((74, 52, 48)))
    for floor, y in enumerate((30, 72, 112)):
        for x in (14, 40, 66):
            shuttered(d, x, y + 4, 8, 24, yellow)
            balcony(d, x - 5, x + 12, y + 30)
        for x in (100, 134, 168, 202, 234):
            shuttered(d, x, y - 2, 9, 28, orange)
            balcony(d, x - 6, x + 14, y + 28)
        if floor < 2:
            d.line((85, y + 34, 251, y + 34), fill=rgba((250, 236, 220)))
            d.line((4, y + 38, 84, y + 38), fill=rgba((250, 236, 190)))
    # the beam and the arcade: the shade behind, the shop fronts, the awnings, the columns before all
    d.rectangle((2, 148, 253, 154), fill=rgba((214, 170, 96)), outline=rgba((120, 86, 60)))
    d.rectangle((4, 155, 251, foot), fill=rgba((70, 58, 66)))
    for x in range(10, 246, 34):
        d.rectangle((x + 4, 162, x + 24, foot), fill=rgba((226, 222, 214)))
        d.rectangle((x + 8, 166, x + 20, foot), fill=rgba(GLASS[1]))
        d.rectangle((x + 8, 166, x + 13, 174), fill=rgba(GLASS[2]))
        d.polygon([(x + 3, 156), (x + 25, 156), (x + 27, 163), (x + 1, 163)], fill=rgba((66, 112, 170)), outline=rgba((40, 70, 120)))
        d.line((x + 3, 163, x + 25, 163), fill=rgba((244, 244, 240)))
    for x in range(6, 252, 34):
        d.rectangle((x, 156, x + 5, foot - 6), fill=rgba(IVORY[3]))
        d.line((x, 156, x, foot - 6), fill=rgba(IVORY[4]))
        d.line((x + 5, 156, x + 5, foot - 6), fill=rgba(IVORY[1]))
        d.rectangle((x - 1, 154, x + 6, 157), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
        d.rectangle((x - 1, foot - 6, x + 6, foot), fill=rgba((232, 196, 110)), outline=rgba(IVORY[0]))
    return under(outlined(art), lambda sh: sh.rectangle((4, foot - 2, 255, 191), fill=SHADOW))


def town_house(wide, wall, seed, floors=3, door=2, storey=38):
    """A sober town house of the main street: a ground floor of pale stone with tall plain shop openings,
    `floors` floors of windows with iron balconies, a column of glazed white balconies at each end, a
    cornice; its door in the tile `door`."""
    high = 46 + floors * storey + 12
    art, d = sheet(wide, high)
    foot = high - 6
    top = 10
    lit, dark = mix(wall, (255, 255, 250), 0.25), mix(wall, (90, 80, 84), 0.4)
    d.rectangle((3, top, wide - 4, foot), fill=rgba(wall))
    speckle(art, (3, top, wide - 4, foot), [lit, mix(wall, dark, 0.3)], 0.04, seed)
    d.rectangle((1, top - 4, wide - 2, top), fill=rgba(lit), outline=rgba(dark))
    d.rectangle((3, top + 1, wide - 4, top + 3), fill=rgba(dark))
    ground = foot - 40
    count = (wide - 60) // 26
    gap = (wide - 60) / count
    bays = [round(30 + gap * i + (gap - 10) / 2) for i in range(count)]
    for floor in range(floors):
        y = top + 10 + floor * storey
        d.line((3, y + storey - 8, wide - 4, y + storey - 8), fill=rgba(lit))
        d.line((3, y + storey - 7, wide - 4, y + storey - 7), fill=rgba(dark))
        for x in bays:
            sill = y + storey - 14
            d.rectangle((x - 2, y - 2, x + 11, sill), fill=rgba(lit), outline=rgba(dark))
            d.rectangle((x, y, x + 9, sill), fill=rgba(GLASS[0]))
            d.rectangle((x, y, x + 4, y + 10), fill=rgba(GLASS[1]))
            d.line((x + 5, y, x + 5, sill), fill=rgba(lit))
            balcony(d, x - 4, x + 13, sill + 2)
        for x0 in (6, wide - 25):
            d.rectangle((x0, y - 4, x0 + 18, y + storey - 11), fill=rgba((248, 246, 240)), outline=rgba((120, 118, 130)))
            for gx in (x0 + 2, x0 + 8, x0 + 14):
                d.rectangle((gx, y - 1, gx + 3, y + 8), fill=rgba(GLASS[1]))
                d.rectangle((gx, y + 11, gx + 3, y + storey - 17), fill=rgba(GLASS[0]))
            d.line((x0, y + storey - 15, x0 + 18, y + storey - 15), fill=rgba((176, 176, 186)))
    d.rectangle((3, ground, wide - 4, foot), fill=rgba(IVORY[3]))
    d.rectangle((1, ground - 3, wide - 2, ground), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    for y in range(ground + 8, foot, 8):
        d.line((3, y, wide - 4, y), fill=rgba(IVORY[2]))
    door = door * 32 + 8
    for tile in range(wide // 32):
        x = tile * 32 + 6
        if tile * 32 + 8 == door:
            continue
        d.rectangle((x, ground + 8, x + 19, foot), fill=rgba((58, 54, 68)), outline=rgba(IVORY[0]))
        d.rectangle((x + 2, ground + 10, x + 17, foot - 8), fill=rgba(GLASS[1]))
        d.rectangle((x + 2, ground + 10, x + 8, ground + 20), fill=rgba(GLASS[2]))
        d.rectangle((x + 1, foot - 7, x + 18, foot), fill=rgba((92, 86, 96)))
    d.rectangle((door, ground + 8, door + 15, foot), fill=rgba(PLANK[1]), outline=rgba(IVORY[0]))
    d.line((door + 8, ground + 9, door + 8, foot), fill=rgba(PLANK[2]))
    d.pieslice((door + 1, ground + 4, door + 14, ground + 14), 180, 360, fill=rgba(GLASS[0]), outline=rgba(IVORY[0]))
    return under(outlined(art), lambda sh: sh.rectangle((3, foot - 2, wide - 1, high - 1), fill=SHADOW))


def town_house_grey():
    return town_house(160, (208, 212, 216), "house grey", storey=29)


def town_house_cream():
    return town_house(192, (238, 206, 192), "house cream")


def town_house_ochre():
    return town_house(160, (232, 206, 156), "house ochre", storey=29)


def town_house_low():
    return town_house(192, (240, 236, 224), "house low", 2)


def cotilla_palace():
    """A town palace of two floors: brick laid in boxes round panels of pale plaster, windows in cages of
    iron, a balcony, a stone doorway with a great door at one end, on an ochre plinth with steps, 128 x 118."""
    art, d = sheet(128, 118)
    foot = 104
    d.rectangle((4, 14, 123, foot), fill=rgba((226, 196, 170)))
    brick = (BRICK[4], BRICK[3], BRICK[2])
    for y in range(18, foot - 12, 12):
        bricks(art, (4, y, 123, y + 2), brick, "cotilla row %d" % y, 2, 5)
        for x in range(4, 124, 14):
            bricks(art, (x, y, x + 3, min(foot - 12, y + 12)), brick, "cotilla col %d %d" % (x, y), 2, 3)
    bricks(art, (4, 14, 123, 20), brick, "cotilla top", 2, 5)
    d = ImageDraw.Draw(art)
    d.rectangle((2, 10, 125, 14), fill=rgba(BRICK[3]), outline=rgba(BRICK[0]))
    d.line((2, 10, 125, 10), fill=rgba(BRICK[4]))
    d.rectangle((4, foot - 12, 123, foot), fill=rgba((226, 176, 92)), outline=rgba((150, 104, 60)))
    iron = (40, 38, 50)
    for floor, y in enumerate((26, 62)):
        for i, x in enumerate((14, 46, 78)):
            d.rectangle((x - 1, y - 1, x + 13, y + 22), fill=rgba((92, 46, 50)), outline=rgba(BRICK[0]))
            d.rectangle((x + 1, y + 1, x + 11, y + 21), fill=rgba(GLASS[0]))
            d.line((x + 6, y + 1, x + 6, y + 21), fill=rgba((92, 46, 50)))
            if floor == 0 and i == 2:
                continue
            d.rectangle((x - 3, y - 3, x + 15, y + 24), outline=rgba(iron))
            for gx in range(x - 1, x + 15, 3):
                d.line((gx, y - 3, gx, y + 24), fill=rgba(iron))
            d.line((x - 3, y + 10, x + 15, y + 10), fill=rgba(iron))
    d.rectangle((102, 30, 115, 50), fill=rgba((92, 46, 50)), outline=rgba(BRICK[0]))
    d.rectangle((104, 32, 113, 50), fill=rgba(GLASS[0]))
    balcony(d, 98, 119, 52, 8)
    d.rectangle((94, 60, 123, foot), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.rectangle((92, 57, 125, 61), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    d.rectangle((99, 66, 118, foot), fill=rgba((122, 60, 48)), outline=rgba(IVORY[0]))
    d.line((108, 66, 108, foot), fill=rgba((84, 40, 38)))
    for y in (74, 88):
        d.rectangle((101, y, 106, y + 8), outline=rgba((84, 40, 38)))
        d.rectangle((111, y, 116, y + 8), outline=rgba((84, 40, 38)))
    for i in range(3):
        d.rectangle((0 + i, foot + 1 + i * 3, 127 - i, foot + 3 + i * 3), fill=rgba((232, 228, 220)), outline=rgba((170, 166, 160)))
    return under(outlined(art), lambda sh: sh.rectangle((2, 112, 127, 117), fill=SHADOW))


def relief_beast(d, x, y, side, stone, winged=False):
    """A beast carved in relief, 31 x 24 from its top left (x, y), facing right when `side` is 1: a striding
    lion with its mane and its tail up, or with `winged` a griffin, beak and wing."""
    def at(px, py):
        return (x + px, y + py) if side > 0 else (x + 30 - px, y + py)

    def box(a, b, c, e):
        p, q = at(a, b), at(c, e)
        return (min(p[0], q[0]), p[1], max(p[0], q[0]), q[1])

    body, lit, dark = stone[4], (255, 248, 220), stone[0]
    d.line([at(4, 12), at(1, 8), at(2, 3), at(5, 1)], fill=rgba(dark), width=2)
    d.ellipse(box(4, 0, 7, 3), fill=rgba(body), outline=rgba(dark))
    d.polygon([at(4, 10), at(20, 9), at(22, 16), at(18, 18), at(8, 18), at(4, 16)], fill=rgba(body), outline=rgba(dark))
    d.polygon([at(5, 16), at(9, 16), at(9, 23), at(4, 23)], fill=rgba(body), outline=rgba(dark))
    d.rectangle(box(11, 17, 12, 23), fill=rgba(stone[3]))
    d.rectangle(box(17, 17, 19, 23), fill=rgba(body))
    d.line([at(16, 17), at(16, 23)], fill=rgba(dark))
    d.line([at(20, 17), at(20, 23)], fill=rgba(dark))
    d.line([at(21, 15), at(27, 18)], fill=rgba(body), width=2)
    d.line([at(21, 17), at(27, 20)], fill=rgba(dark))
    d.line([at(7, 11), at(17, 11)], fill=rgba(lit))
    if winged:
        d.polygon([at(8, 10), at(4, 0), at(11, 2), at(15, 5), at(18, 10)], fill=rgba(lit), outline=rgba(dark))
        d.line([at(7, 3), at(11, 9)], fill=rgba(stone[1]))
        d.line([at(10, 4), at(14, 9)], fill=rgba(stone[1]))
        d.ellipse(box(18, 2, 26, 11), fill=rgba(body), outline=rgba(dark))
        d.polygon([at(25, 5), at(30, 7), at(25, 9)], fill=rgba(lit), outline=rgba(dark))
        d.point(at(23, 5), fill=rgba(dark))
        d.line([at(19, 2), at(18, 0)], fill=rgba(dark))
    else:
        d.ellipse(box(15, 1, 29, 15), fill=rgba(stone[2]), outline=rgba(dark))
        for turn in range(0, 360, 40):
            a = math.radians(turn)
            d.point(at(round(22 + 6 * math.cos(a)), round(8 + 6 * math.sin(a))), fill=rgba(dark))
        d.ellipse(box(20, 4, 29, 13), fill=rgba(lit), outline=rgba(dark))
        d.point(at(25, 7), fill=rgba(dark))
        d.point(at(28, 10), fill=rgba(dark))


def scalloped(d, mid, half, top, foot, fill, edge, pearl):
    """An opening under a broken arch of steps and lobes, with a line of pearls along its edge."""
    steps = ((0.3, 0), (0.64, 6), (0.94, 13))
    for share, drop in steps:
        w = round(half * share)
        d.rectangle((mid - w, top + drop + 3, mid + w, foot), fill=rgba(fill))
        d.pieslice((mid - w, top + drop - 3, mid + w, top + drop + 9), 180, 360, fill=rgba(fill))
    for share, drop in steps:
        w = round(half * share)
        d.arc((mid - w, top + drop - 3, mid + w, top + drop + 9), 180, 360, fill=rgba(edge))
        for side in (-1, 1):
            d.point((mid + side * w, top + drop + 4), fill=rgba(pearl))
            d.point((mid + side * (w - 3), top + drop), fill=rgba(pearl))
        d.point((mid, top + drop - 3), fill=rgba(pearl))


def spotted(d, box, seed, pale=(246, 236, 214)):
    """Rows of pale spots on a fallow deer's back."""
    rng = random.Random(seed)
    x0, y0, x1, y1 = box
    for y in range(y0, y1 + 1, 3):
        for x in range(x0 + (y // 3 % 2) * 2, x1 + 1, 4):
            d.point((x + rng.randrange(2), y), fill=rgba(pale))


def lying_deer():
    """Two fallow deer lying in the shade, legs folded under, heads up, spotted, 64 x 30."""
    art, d = sheet(64, 30)
    coat, dark, pale = (196, 132, 78), (128, 80, 54), (246, 236, 214)
    for x0, y0, flip in ((2, 8, False), (34, 3, True)):
        def at(px, py, x0=x0, y0=y0, flip=flip):
            return (x0 + (27 - px if flip else px), y0 + py)

        def box(a, b, c, e):
            p, q = at(a, b), at(c, e)
            return (min(p[0], q[0]), p[1], max(p[0], q[0]), q[1])

        d.ellipse(box(1, 8, 22, 19), fill=rgba(coat))
        d.ellipse(box(3, 14, 20, 19), fill=rgba(pale))
        d.ellipse(box(1, 8, 22, 16), fill=rgba(coat))
        d.ellipse(box(0, 10, 4, 16), fill=rgba(pale))
        d.rectangle(box(6, 18, 12, 19), fill=rgba(dark))
        d.rectangle(box(16, 18, 21, 19), fill=rgba(dark))
        d.polygon([at(18, 10), at(21, 3), at(24, 4), at(23, 12)], fill=rgba(coat))
        d.polygon([at(20, 1), at(25, 1), at(27, 5), at(26, 7), at(21, 6)], fill=rgba(coat))
        d.point(at(26, 6), fill=rgba((60, 44, 44)))
        d.point(at(23, 3), fill=rgba(INK[:3]))
        d.polygon([at(20, 1), at(19, -2), at(22, 0)], fill=rgba(coat))
        d.line([at(4, 9), at(18, 9)], fill=rgba(dark))
        for py in (11, 14):
            for px in range(5 + (py % 2) * 2, 19, 4):
                d.point(at(px, py), fill=rgba(pale))
    return under(outlined(art), lambda sh: (sh.ellipse((2, 22, 28, 29), fill=SHADOW), sh.ellipse((34, 17, 60, 24), fill=SHADOW)))


def fallen_log():
    """A fallen trunk lying on the earth of the paddock, 44 x 18."""
    art, d = sheet(44, 18)
    bark = ((170, 136, 100), (132, 100, 74), (92, 68, 54))
    d.rectangle((6, 5, 39, 12), fill=rgba(bark[1]))
    d.line((6, 5, 39, 5), fill=rgba(bark[0]))
    d.line((6, 12, 39, 12), fill=rgba(bark[2]))
    for x in range(10, 38, 6):
        d.line((x, 7, x + 3, 7), fill=rgba(bark[2]))
        d.line((x + 2, 10, x + 4, 10), fill=rgba(bark[0]))
    d.ellipse((2, 4, 9, 13), fill=rgba((214, 184, 136)), outline=rgba(bark[2]))
    d.ellipse((4, 7, 6, 10), fill=rgba(bark[1]))
    d.line((26, 5, 30, 1), fill=rgba(bark[1]), width=2)
    return under(outlined(art), lambda sh: sh.ellipse((3, 10, 42, 17), fill=SHADOW))


def stone_hut():
    """The keepers' hut of rubble stone with a low tiled roof and a plank door, 56 x 54."""
    art, d = sheet(56, 54)
    rubble(art, (5, 20, 50, 47), "zoo hut", RUBBLE, 0.6)
    tiles(art, [(8, 8), (47, 8), (53, 21), (2, 21)], 9)
    d = ImageDraw.Draw(art)
    d.rectangle((22, 30, 32, 47), fill=rgba(PLANK[1]), outline=rgba(PLANK[2]))
    d.line((27, 30, 27, 47), fill=rgba(PLANK[2]))
    d.rectangle((38, 28, 44, 34), fill=rgba(DARK))
    return under(outlined(art), lambda sh: sh.rectangle((5, 45, 54, 53), fill=SHADOW))


def reed_island():
    """An island of rushes and tall grass in the river, lush, a willow shoot on it, 64 x 52."""
    art, d = sheet(64, 52)
    rng = random.Random("reed island")
    green = ((150, 196, 84), (104, 160, 66), (66, 122, 60), (44, 92, 54))
    d.ellipse((0, 27, 63, 51), fill=rgba((52, 96, 84)))
    d.ellipse((1, 26, 62, 49), fill=rgba((76, 118, 98)))
    d.ellipse((4, 22, 59, 45), fill=rgba(green[2]))
    d.ellipse((6, 20, 57, 41), fill=rgba(green[1]))
    for _ in range(170):
        x = rng.randrange(6, 58)
        y = rng.randrange(18, 44)
        if ((x - 32) / 27) ** 2 + ((y - 32) / 13) ** 2 > 1:
            continue
        high = rng.randrange(5, 13)
        d.line((x, y, x + rng.choice((-1, 0, 0, 1)), y - high), fill=rgba(rng.choice(green[:3])))
    for x in (18, 30, 44):
        d.line((x, 22, x, 6 + rng.randrange(6)), fill=rgba(green[3]))
        d.ellipse((x - 4, 2 + rng.randrange(4), x + 4, 14), fill=rgba(green[0]))
        d.ellipse((x - 2, 8, x + 5, 18), fill=rgba(green[1]))
    return art


def willow():
    """A willow of the river bank, its crown hanging in long pale-green strands, 60 x 78."""
    art, d = sheet(60, 78)
    rng = random.Random("willow")
    leaf = ((176, 208, 110), (128, 176, 84), (84, 138, 70), (56, 102, 60))
    d.rectangle((27, 44, 32, 70), fill=rgba((112, 84, 62)))
    d.line((27, 44, 27, 70), fill=rgba((150, 116, 84)))
    d.ellipse((6, 4, 53, 44), fill=rgba(leaf[2]))
    d.ellipse((10, 2, 46, 30), fill=rgba(leaf[1]))
    for x in range(6, 54, 2):
        reach = 34 + int(18 * math.sin((x - 6) / 48 * math.pi)) + rng.randrange(10)
        d.line((x, 20, x + rng.choice((-1, 0, 1)), reach), fill=rgba(rng.choice(leaf)))
    for _ in range(30):
        x, y = rng.randrange(12, 46), rng.randrange(5, 24)
        d.point((x, y), fill=rgba(leaf[0]))
    return under(outlined(art), lambda sh: sh.ellipse((10, 62, 50, 77), fill=SHADOW))


def green_river():
    """The colour of this river laid over the map's water, tile by tile: a clear green with slow streaks, a dark line and a pale rim along each bank.
    As wide and high as the map `puente_arabe`, clear wherever its rows hold no water."""
    text = (Path(__file__).resolve().parents[1] / "game" / "maps.gd").read_text()
    block = text[text.index('\t"puente_arabe": {'):]
    rows = []
    for line in block[block.index('"rows": ['):].splitlines()[1:]:
        line = line.strip()
        if not line.startswith('"'):
            break
        rows.append(line.strip('",'))
    art, d = sheet(len(rows[0]) * 32, len(rows) * 32)
    rng = random.Random("green river")
    wet = "wjSM"
    wet_tiles = set()
    for ty, row in enumerate(rows):
        for tx, letter in enumerate(row):
            water = letter == "w" or (letter in wet and tx > 0 and row[tx - 1] in wet + "w" and any(c == "w" for c in row[max(0, tx - 3):tx]))
            if not water:
                continue
            wet_tiles.add((tx, ty))
            d.rectangle((tx * 32, ty * 32, tx * 32 + 31, ty * 32 + 31), fill=tuple(RIVER) + (240,))
            for _ in range(3):
                x, y = tx * 32 + rng.randrange(2, 20), ty * 32 + rng.randrange(3, 29)
                long = rng.randrange(6, 12)
                d.line((x, y, x + long, y), fill=(169, 199, 154, 255))
                d.line((x + 2, y + 1, x + long - 1, y + 1), fill=(84, 120, 96, 255))
    # the bank: a dark line where the water ends and a pale rim inside it
    edge, rim = (44, 84, 74, 255), (200, 226, 196, 255)
    for tx, ty in wet_tiles:
        x, y = tx * 32, ty * 32
        if 0 < ty and (tx, ty - 1) not in wet_tiles:
            d.rectangle((x, y, x + 31, y + 1), fill=edge); d.rectangle((x, y + 2, x + 31, y + 3), fill=rim)
        if ty < len(rows) - 1 and (tx, ty + 1) not in wet_tiles:
            d.rectangle((x, y + 30, x + 31, y + 31), fill=edge); d.rectangle((x, y + 28, x + 31, y + 29), fill=rim)
        if 0 < tx and (tx - 1, ty) not in wet_tiles:
            d.rectangle((x, y, x + 1, y + 31), fill=edge); d.rectangle((x + 2, y + 2, x + 3, y + 29), fill=rim)
        if tx < len(row) - 1 and (tx + 1, ty) not in wet_tiles:
            d.rectangle((x + 30, y, x + 31, y + 31), fill=edge); d.rectangle((x + 28, y + 2, x + 29, y + 29), fill=rim)
    return art


def river_beyond(across, down):
    """The same river past the map's edge, `across` by `down` tiles, its banks along its long sides; it repeats
    lengthwise."""
    wide, high = across * 32, down * 32
    art, d = sheet(wide, high)
    rng = random.Random("beyond %d %d" % (across, down))
    d.rectangle((0, 0, wide, high), fill=tuple(RIVER) + (255,))
    for _ in range(across * down * 3):
        x, y, long = rng.randrange(4, wide - 18), rng.randrange(4, high - 5), rng.randrange(6, 12)
        d.line((x, y, x + long, y), fill=(169, 199, 154, 255))
        d.line((x + 2, y + 1, x + long - 1, y + 1), fill=(84, 120, 96, 255))
    edge, rim = (44, 84, 74, 255), (200, 226, 196, 255)
    if down > across:
        d.rectangle((0, 0, 1, high), fill=edge); d.rectangle((2, 0, 3, high), fill=rim)
        d.rectangle((wide - 2, 0, wide, high), fill=edge); d.rectangle((wide - 4, 0, wide - 3, high), fill=rim)
    else:
        d.rectangle((0, 0, wide, 1), fill=edge); d.rectangle((0, 2, wide, 3), fill=rim)
        d.rectangle((0, high - 2, wide, high), fill=edge); d.rectangle((0, high - 4, wide, high - 3), fill=rim)
    return art


def roofs(art, box, seed):
    """Tiled roofs seen from above over the tiles of `box`: a row of houses, each with its ridge, its chimney
    and a darker far slope; deeper boxes take two rows with an alley between."""
    x0, y0, x1, y1 = box
    rng = random.Random(seed)
    d = ImageDraw.Draw(art)
    clay = ((196, 104, 78), (184, 96, 72), (206, 120, 88), (176, 102, 84), (190, 112, 92))
    deep = y1 - y0 + 1
    bands = [(y0, y1)] if deep < 4 else [(y0, y0 + deep // 2 - 1), (y0 + deep // 2, y1)]
    for b, (ty0, ty1) in enumerate(bands):
        top, foot = ty0 * 32 + (4 if b else 0), ty1 * 32 + 31
        x = x0 * 32
        while x < x1 * 32 + 32:
            wide = min(rng.choice((48, 64, 80, 96)), x1 * 32 + 32 - x)
            if x1 * 32 + 32 - x - wide < 32:
                wide = x1 * 32 + 32 - x
            tone = rng.choice(clay)
            lift = rng.choice((0, 0, 4, 8))
            ridge = top + lift + (foot - top - lift) * rng.choice((40, 45, 50)) // 100
            d.rectangle((x, top + lift, x + wide - 1, ridge), fill=rgba(mix(tone, (90, 50, 50), 0.22)))
            d.rectangle((x, ridge, x + wide - 1, foot), fill=rgba(tone))
            for y in range(ridge + 4, foot, 4):
                d.line((x + 1, y, x + wide - 2, y), fill=rgba(mix(tone, (90, 50, 50), 0.14)))
            for gx in range(x + 6, x + wide - 2, 6):
                d.line((gx, ridge + 1, gx, foot - 3), fill=rgba(mix(tone, (255, 230, 200), 0.10)))
            d.line((x, ridge, x + wide - 1, ridge), fill=rgba(mix(tone, (255, 230, 200), 0.45)))
            d.rectangle((x, foot - 2, x + wide - 1, foot), fill=rgba(mix(tone, (60, 30, 40), 0.5)))
            d.rectangle((x, top + lift, x + wide - 1, foot), outline=rgba(mix(tone, (60, 30, 40), 0.6)))
            cx = x + rng.randrange(8, max(9, wide - 14))
            d.rectangle((cx, ridge - 7, cx + 6, ridge + 2), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
            d.rectangle((cx + 1, ridge + 3, cx + 7, ridge + 5), fill=(60, 30, 40, 90))
            x += wide


def stair(art, tx, ty, wide=1, face=False):
    """Grey steps one tile deep across `wide` tiles; with `face` their fronts are seen, coming down to the south."""
    d = ImageDraw.Draw(art)
    x0, y0, x1 = tx * 32, ty * 32, (tx + wide) * 32 - 1
    for i in range(4):
        y = y0 + i * 8
        d.rectangle((x0, y, x1, y + 7), fill=rgba((208, 208, 214) if not face else (214, 214, 220)))
        if face:
            d.rectangle((x0, y + 4, x1, y + 7), fill=rgba((150, 152, 164)))
        else:
            d.line((x0, y + 7, x1, y + 7), fill=rgba((150, 152, 164)))
        d.line((x0, y, x1, y), fill=rgba((236, 236, 240)))
    d.line((x0, y0, x0, y0 + 31), fill=rgba((150, 152, 164)))
    d.line((x1, y0, x1, y0 + 31), fill=rgba((150, 152, 164)))


def kerb(art, tx0, ty0, tx1, ty1, low):
    """A low cap of pale stone along the line between two tiles, from one grid corner to another, with its
    shade falling on the `low` side ("left", "right", "up" or "down")."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = tx0 * 32, ty0 * 32, tx1 * 32, ty1 * 32
    if x0 == x1:
        shade = (x0 - 9, y0, x0 - 3, y1 - 1) if low == "left" else (x0 + 3, y0, x0 + 9, y1 - 1)
        d.rectangle(shade, fill=(20, 40, 30, 70))
        d.rectangle((x0 - 3, y0, x0 + 2, y1 - 1), fill=rgba(IVORY[2]), outline=rgba(IVORY[0]))
        for y in range(y0 + 10, y1, 14):
            d.line((x0 - 2, y, x0 + 1, y), fill=rgba(IVORY[0]))
    else:
        shade = (x0, y0 - 9, x1 - 1, y0 - 3) if low == "up" else (x0, y0 + 3, x1 - 1, y0 + 9)
        d.rectangle(shade, fill=(20, 40, 30, 70))
        d.rectangle((x0, y0 - 3, x1 - 1, y0 + 2), fill=rgba(IVORY[2]), outline=rgba(IVORY[0]))
        for x in range(x0 + 10, x1, 14):
            d.line((x, y0 - 2, x, y0 + 1), fill=rgba(IVORY[0]))


def sunk(art, box, seed, opaque=False):
    """The floor of a garden below the street over the tiles of `box`: a shade laid on the grass, or with
    `opaque` a darker grass of its own with shrubs."""
    x0, y0, x1, y1 = box
    d = ImageDraw.Draw(art)
    px = (x0 * 32, y0 * 32, x1 * 32 + 31, y1 * 32 + 31)
    if not opaque:
        d.rectangle(px, fill=(24, 70, 44, 72))
        return
    rng = random.Random(seed)
    d.rectangle(px, fill=rgba((84, 146, 88)))
    for _ in range((x1 - x0 + 1) * (y1 - y0 + 1) * 5):
        x, y = rng.randrange(px[0], px[2] - 2), rng.randrange(px[1], px[3] - 1)
        d.line((x, y, x + 2, y), fill=rgba(rng.choice(((70, 128, 78), (100, 160, 96)))))
    for _ in range((x1 - x0 + 1) * (y1 - y0 + 1) // 3):
        x, y = rng.randrange(px[0] + 4, px[2] - 22), rng.randrange(px[1] + 26, px[3] - 14)
        d.ellipse((x + 2, y + 9, x + 20, y + 15), fill=(30, 60, 40, 90))
        d.ellipse((x, y, x + 18, y + 13), fill=rgba((58, 112, 66)), outline=rgba((34, 74, 50)))
        d.ellipse((x + 3, y + 2, x + 11, y + 7), fill=rgba((84, 140, 80)))


def wall_face(art, tx0, ty, tx1, seed, tall=32):
    """The rubble face of a retaining wall seen from the low side, on one row of tiles, under a pale cap."""
    y1 = ty * 32 + 31
    rubble(art, (tx0 * 32, y1 - tall + 6, tx1 * 32 + 31, y1), seed, RUBBLE)
    d = ImageDraw.Draw(art)
    d.rectangle((tx0 * 32, y1 - tall + 1, tx1 * 32 + 31, y1 - tall + 6), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.line((tx0 * 32, y1, tx1 * 32 + 31, y1), fill=rgba(RUBBLE[0]))
    d.rectangle((tx0 * 32, y1 + 1, tx1 * 32 + 31, y1 + 6), fill=(20, 40, 30, 80))


def channel(art, tx, ty0, ty1, bed=True):
    """The stream of a ravine, narrow and dark between two edges of stone, down one column of tiles."""
    d = ImageDraw.Draw(art)
    x, y0, y1 = tx * 32, ty0 * 32, ty1 * 32 + 31
    if bed:
        d.rectangle((x, y0, x + 31, y1), fill=rgba((84, 146, 88)))
    d.rectangle((x + 8, y0, x + 23, y1), fill=rgba(IVORY[1]))
    d.rectangle((x + 10, y0, x + 21, y1), fill=rgba((52, 84, 96)))
    for y in range(y0 + 5, y1 - 3, 11):
        d.line((x + 12 + (y // 11) % 3, y, x + 17 + (y // 11) % 3, y), fill=rgba((120, 168, 178)))
    d.line((x + 10, y0, x + 10, y1), fill=rgba((30, 50, 64)))


def wall_top(art, tx, ty0, ty1, low="left"):
    """The top of a retaining wall running away from the eye down one column of tiles: a band of rubble under
    a pale cap, and its shade on the low side."""
    x, y0, y1 = tx * 32, ty0 * 32, ty1 * 32 + 31
    rubble(art, (x + 4, y0, x + 27, y1), "wall top %d %d" % (tx, ty0), RUBBLE)
    d = ImageDraw.Draw(art)
    for edge in (x + 2, x + 26):
        d.rectangle((edge, y0, edge + 3, y1), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.rectangle((x - 8, y0, x - 1, y1) if low == "left" else (x + 32, y0, x + 39, y1), fill=(20, 40, 30, 80))


def town_ground():
    """What lies on the old town's ground, one picture for the whole map: roofs behind the fronts, the lines of
    steps that say the town climbs, the wall along the west ravine and the two ravines below the streets."""
    art, d = sheet(1472, 1152)
    for i, box in enumerate(((9, 2, 19, 5), (9, 12, 15, 14), (18, 12, 27, 14), (30, 9, 41, 11), (29, 1, 36, 3), (31, 23, 35, 24), (41, 22, 44, 24), (9, 23, 13, 24), (19, 23, 29, 24))):
        roofs(art, box, "tejados %d" % i)
    # the west ravine, sunk the whole length of the town, and the wall the town stands on
    sunk(art, (1, 1, 5, 16), "oeste"); sunk(art, (1, 18, 5, 34), "sur")
    for ty0, ty1 in ((1, 1), (3, 12), (14, 25), (27, 34)):
        wall_top(art, 6, ty0, ty1)
    wall_face(art, 1, 17, 1, "torre a"); wall_face(art, 5, 17, 5, "torre b")
    # the north-east ravine above the little bridge and below it
    sunk(art, (41, 2, 44, 5), "alamin", True); wall_face(art, 41, 2, 44, "alamin norte", 26)
    channel(art, 42, 3, 5, False)
    sunk(art, (43, 9, 44, 16), "bajo"); channel(art, 42, 9, 16)
    kerb(art, 42, 9, 42, 18, "right")
    for tx, ty, wide in ((7, 12, 2), (16, 12, 2), (28, 12, 2), (7, 23, 2), (14, 23, 1), (16, 23, 2), (30, 23, 1), (39, 23, 2), (16, 29, 2), (7, 2, 2)):
        stair(art, tx, ty, wide)
    return art


def street_ground():
    """What lies on the ground of the main street's map: roofs behind the fronts and the steps of the climb,
    1216 x 1088."""
    art, d = sheet(1216, 1088)
    for i, box in enumerate(((10, 1, 14, 3), (19, 1, 24, 3), (2, 2, 7, 6), (29, 7, 34, 9), (9, 24, 15, 26))):
        roofs(art, box, "tejados sur %d" % i)
    for tx, ty, wide in ((15, 2, 4), (15, 13, 4), (9, 13, 1), (1, 13, 2), (25, 18, 1), (16, 24, 9), (1, 24, 8)):
        stair(art, tx, ty, wide)
    return art


def clipped_tree():
    """A small tree clipped into a ball, as they stand before the church of the square, 32 x 56."""
    art, d = sheet(32, 56)
    d.rectangle((14, 30, 17, 50), fill=rgba((112, 84, 64)), outline=rgba((70, 50, 48)))
    d.ellipse((3, 4, 28, 34), fill=rgba((62, 122, 70)), outline=rgba((34, 74, 50)))
    d.ellipse((7, 7, 20, 20), fill=rgba((92, 152, 86)))
    d.ellipse((10, 9, 15, 13), fill=rgba((128, 180, 104)))
    return under(art, lambda sh: sh.ellipse((6, 46, 26, 54), fill=SHADOW))


def garden_wall_side():
    """One tile of the same wall running away from the eye: only its cap is seen, 32 x 34."""
    art, d = sheet(32, 34)
    d.rectangle((18, 2, 31, 33), fill=(20, 40, 30, 60))
    d.rectangle((10, 0, 21, 33), fill=rgba(IVORY[4]))
    d.rectangle((18, 0, 21, 33), fill=rgba(IVORY[2]))
    d.line((10, 0, 10, 33), fill=rgba(IVORY[0]))
    d.line((21, 0, 21, 33), fill=rgba(IVORY[0]))
    for y in (9, 26):
        d.line((11, y, 20, y), fill=rgba(IVORY[1]))
    return art


def bridge_deck():
    """The old bridge's deck laid over the road: plain grey slabs between two kerbs of stone, 352 x 64."""
    art, d = sheet(352, 64)
    rng = random.Random("bridge deck")
    d.rectangle((0, 0, 351, 63), fill=rgba((188, 186, 184)))
    for y in range(6, 58, 13):
        for x in range((y // 13 % 2) * 12, 352, 24):
            tone = rng.choice((182, 188, 194))
            d.rectangle((x, y, x + 23, y + 12), fill=rgba((tone, tone - 2, tone - 4)), outline=rgba((160, 158, 158)))
    for y0 in (0, 58):
        d.rectangle((0, y0, 351, y0 + 5), fill=rgba(BRIDGE[4]), outline=rgba(BRIDGE[1]))
        for x in range(10, 352, 20):
            d.line((x, y0, x, y0 + 5), fill=rgba(BRIDGE[1]))
    for x0 in (0, 346):
        d.rectangle((x0, 6, x0 + 5, 57), fill=rgba(BRIDGE[3]), outline=rgba(BRIDGE[1]))
    return art


def street_steps():
    """Grey steps across a street two tiles wide, 64 x 32."""
    art, d = sheet(64, 32)
    stair(art, 0, 0, 2)
    return art


def toledan(art, box, seed, rows=28, gap=7):
    """A wall of brick with boxes of rubble let into it, one over another, as the old churches of the town have."""
    x0, y0, x1, y1 = box
    bricks(art, box, (BRICK[4], BRICK[3], BRICK[1]), seed)
    wide = 46
    count = max(1, (x1 - x0 - 8) // (wide + 8))
    step = (x1 - x0 - 8 - count * wide) / max(1, count - 1) + wide if count > 1 else 0
    for i in range(count):
        left = round(x0 + 4 + i * step)
        y = y0 + gap
        while y + 12 < y1:
            foot = min(y + rows, y1 - gap + 3)
            rubble(art, (left, y, left + wide, foot), "%s %d %d" % (seed, i, y), RUBBLE)
            ImageDraw.Draw(art).rectangle((left, y, left + wide, foot), outline=rgba(BRICK[1]))
            y += rows + gap


def corbels(d, x0, x1, y, ramp=BRICK):
    """A cornice of brick on a row of small brackets, with the shade between them."""
    d.rectangle((x0, y, x1, y + 3), fill=rgba(ramp[4]), outline=rgba(ramp[0]))
    d.rectangle((x0 + 2, y + 4, x1 - 2, y + 9), fill=rgba(ramp[0]))
    for x in range(x0 + 3, x1 - 3, 6):
        d.rectangle((x, y + 4, x + 2, y + 9), fill=rgba(ramp[3]))
    d.line((x0 + 2, y + 10, x1 - 2, y + 10), fill=rgba(ramp[2]))


def stone_doorway(d, mid, top, foot, half=15, niche=True, stone=IVORY):
    """A doorway of pale stone: a round arch between two pairs of thin columns under a cornice, pinnacles at its
    ends and, with `niche`, a small figure in a niche between two scrolls over it."""
    head = top + (34 if niche else 4)
    d.rectangle((mid - half - 12, head, mid + half + 12, foot), fill=rgba(stone[3]), outline=rgba(stone[0]))
    d.rectangle((mid - half - 15, head - 5, mid + half + 15, head), fill=rgba(stone[4]), outline=rgba(stone[0]))
    d.line((mid - half - 13, head + 1, mid + half + 13, head + 1), fill=rgba(stone[1]))
    for side in (-1, 1):
        for off in (half + 3, half + 8):
            x = mid + side * off
            d.rectangle((x - 1, head + 6, x + 1, foot - 5), fill=rgba(stone[4]))
            d.line((x + 1, head + 6, x + 1, foot - 5), fill=rgba(stone[1]))
        d.rectangle((mid + side * (half + 5) - 5, foot - 5, mid + side * (half + 5) + 5, foot), fill=rgba(stone[2]), outline=rgba(stone[0]))
        px = mid + side * (half + 11)
        d.polygon([(px - 3, head - 5), (px + 3, head - 5), (px, head - 15)], fill=rgba(stone[4]), outline=rgba(stone[0]))
        d.ellipse((px - 2, head - 19, px + 2, head - 15), fill=rgba(stone[4]), outline=rgba(stone[0]))
    d.pieslice((mid - half, head + 8, mid + half, head + 8 + 2 * half), 180, 360, fill=rgba(PLANK[1]), outline=rgba(stone[0]))
    d.rectangle((mid - half, head + 8 + half, mid + half, foot), fill=rgba(PLANK[1]), outline=rgba(stone[0]))
    d.line((mid, head + 9, mid, foot), fill=rgba(PLANK[0]))
    for y in range(head + 14 + half, foot - 3, 9):
        d.line((mid - half + 2, y, mid + half - 2, y), fill=rgba(PLANK[0]))
    d.arc((mid - half - 3, head + 5, mid + half + 3, head + 11 + 2 * half), 180, 360, fill=rgba(stone[4]))
    if niche:
        d.rectangle((mid - 9, top + 4, mid + 9, head - 5), fill=rgba(stone[3]), outline=rgba(stone[0]))
        d.pieslice((mid - 6, top + 7, mid + 6, top + 19), 180, 360, fill=rgba((70, 58, 66)))
        d.rectangle((mid - 6, top + 13, mid + 6, head - 6), fill=rgba((70, 58, 66)))
        d.ellipse((mid - 2, top + 11, mid + 2, top + 15), fill=rgba(stone[4]))
        d.polygon([(mid - 3, top + 15), (mid + 3, top + 15), (mid + 4, head - 6), (mid - 4, head - 6)], fill=rgba(stone[4]))
        d.polygon([(mid - 11, top + 4), (mid + 11, top + 4), (mid, top - 4)], fill=rgba(stone[4]), outline=rgba(stone[0]))
        for side in (-1, 1):
            d.arc((mid + side * 14 - 6, top + 14, mid + side * 14 + 6, head - 3), 90 if side < 0 else 270, 270 if side < 0 else 90, fill=rgba(stone[0]), width=2)


def santiago():
    """The church beside the palace that is a school: one long wall of brick with boxes of rubble, a cornice on
    brackets under the tiles, a tall round window and a doorway of pale stone with a figure in a niche over
    it, 192 x 150."""
    art, d = sheet(192, 150)
    foot = 142
    bricks(art, (4, 26, 187, foot), (BRICK[4], BRICK[3], BRICK[1]), "santiago")
    toledan(art, (30, 30, 84, foot - 4), "santiago left", 22, 6)
    toledan(art, (132, 30, 186, foot - 4), "santiago right", 22, 6)
    tiles(art, [(6, 6), (185, 6), (190, 16), (1, 16)], 41)
    d = ImageDraw.Draw(art)
    corbels(d, 2, 189, 16)
    for x in (12,):
        d.rectangle((x - 3, 44, x + 11, 84), fill=rgba(BRICK[3]), outline=rgba(BRICK[0]))
        d.pieslice((x - 3, 36, x + 11, 52), 180, 360, fill=rgba(BRICK[3]), outline=rgba(BRICK[0]))
        d.rectangle((x, 48, x + 8, 82), fill=rgba(GLASS[0]))
        d.pieslice((x, 42, x + 8, 54), 180, 360, fill=rgba(GLASS[0]))
        for gy in range(50, 82, 6):
            d.line((x, gy, x + 8, gy), fill=rgba(IRON))
        d.line((x + 4, 44, x + 4, 82), fill=rgba(IRON))
    stone_doorway(d, 112, 48, foot)
    d.rectangle((4, foot - 3, 187, foot), fill=rgba(mix(BRICK[1], (60, 40, 44), 0.3)))
    return under(outlined(art), lambda sh: sh.rectangle((4, foot - 2, 191, 149), fill=SHADOW))


def mendoza_palace():
    """The palace that is a school: two floors of brick under a gallery of small round arches and a tiled roof,
    windows behind iron, a plain doorway of pale stone under a pediment, 160 x 128."""
    art, d = sheet(160, 128)
    foot = 120
    bricks(art, (4, 22, 155, foot), (BRICK[4], BRICK[3], BRICK[1]), "mendoza")
    tiles(art, [(6, 4), (153, 4), (158, 14), (1, 14)], 43)
    d = ImageDraw.Draw(art)
    corbels(d, 2, 157, 14)
    for x in range(10, 150, 12):
        d.rectangle((x, 30, x + 7, 42), fill=rgba((70, 58, 66)))
        d.pieslice((x, 26, x + 7, 34), 180, 360, fill=rgba((70, 58, 66)))
        d.line((x - 2, 43, x + 9, 43), fill=rgba(IVORY[3]))
    d.rectangle((4, 46, 155, 49), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    for x in (16, 44, 112, 138):
        d.rectangle((x - 2, 56, x + 11, 78), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
        d.rectangle((x, 58, x + 9, 76), fill=rgba(GLASS[0]))
        d.rectangle((x, 58, x + 4, 66), fill=rgba(GLASS[1]))
        balcony(d, x - 4, x + 13, 80)
    for x in (16, 44, 112, 138):
        d.rectangle((x - 1, 92, x + 10, 108), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
        d.rectangle((x + 1, 94, x + 8, 106), fill=rgba(GLASS[0]))
        for gx in range(x + 1, x + 9, 3):
            d.line((gx, 94, gx, 106), fill=rgba(IRON))
        d.line((x + 1, 100, x + 8, 100), fill=rgba(IRON))
    stone_doorway(d, 80, 66, foot, 12, False)
    d.polygon([(60, 66), (100, 66), (80, 54)], fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    d.ellipse((77, 58, 83, 64), fill=rgba(IVORY[2]), outline=rgba(IVORY[0]))
    d.rectangle((4, foot - 5, 155, foot), fill=rgba(IVORY[2]), outline=rgba(IVORY[0]))
    return under(outlined(art), lambda sh: sh.rectangle((4, foot - 2, 159, 127), fill=SHADOW))


def davalos_palace():
    """The palace of the library: two floors of worn ochre plaster with stone at the corners, iron balconies
    above and small windows behind iron below, a wide round doorway of pale stone between columns, set to
    the left, under a tiled roof, 192 x 126."""
    art, d = sheet(192, 126)
    foot = 118
    wall = (232, 186, 138)
    d.rectangle((4, 20, 187, foot), fill=rgba(wall))
    speckle(art, (4, 20, 187, foot), [(220, 170, 124), (240, 200, 156), (206, 160, 124)], 0.09, "davalos")
    tiles(art, [(6, 4), (185, 4), (190, 14), (1, 14)], 47)
    d = ImageDraw.Draw(art)
    d.rectangle((2, 14, 189, 19), fill=rgba((112, 78, 62)), outline=rgba((70, 46, 44)))
    for x0 in (4, 180):
        for y in range(22, foot, 10):
            d.rectangle((x0, y, x0 + 7 + (y // 10 % 2) * 3 - (3 if x0 > 100 and y // 10 % 2 else 0), y + 8), fill=rgba(IVORY[3]), outline=rgba(IVORY[1]))
    d.line((4, 66, 187, 66), fill=rgba((206, 160, 124)))
    for x in (24, 112, 138, 164):
        d.rectangle((x - 2, 30, x + 11, 56), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
        d.rectangle((x, 32, x + 9, 56), fill=rgba(GLASS[0]))
        d.rectangle((x, 32, x + 4, 42), fill=rgba(GLASS[1]))
        balcony(d, x - 5, x + 14, 60, 8)
    for x in (24, 124, 156):
        d.rectangle((x - 1, 80, x + 10, 98), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
        d.rectangle((x + 1, 82, x + 8, 96), fill=rgba(GLASS[0]))
        for gx in range(x + 1, x + 9, 3):
            d.line((gx, 82, gx, 96), fill=rgba(IRON))
    stone_doorway(d, 80, 50, foot, 15, False)
    for side in (-1, 1):
        d.ellipse((80 + side * 22 - 5, 38, 80 + side * 22 + 5, 48), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
        d.ellipse((80 + side * 22 - 2, 41, 80 + side * 22 + 2, 45), fill=rgba(IVORY[1]))
    d.rectangle((70, 28, 90, 48), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.rectangle((73, 31, 87, 48), fill=rgba(GLASS[0]))
    balcony(d, 66, 94, 50, 8)
    d.rectangle((4, foot - 6, 187, foot), fill=rgba((186, 150, 120)), outline=rgba((120, 92, 76)))
    return under(outlined(art), lambda sh: sh.rectangle((4, foot - 2, 191, 125), fill=SHADOW))


def carmen():
    """The church of El Carmen: a tall front of brick under a pediment with a round window, a porch of
    three stone arches at its foot, a niche over the middle one, and the plain wall of the convent beside
    it, 192 x 170."""
    art, d = sheet(192, 170)
    foot = 162
    bricks(art, (158, 84, 187, foot), (BRICK[4], BRICK[3], BRICK[1]), "carmen convent")
    tiles(art, [(158, 74), (187, 74), (190, 84), (156, 84)], 51)
    bricks(art, (10, 44, 150, foot), (BRICK[4], BRICK[3], BRICK[1]), "carmen")
    d = ImageDraw.Draw(art)
    d.polygon([(6, 44), (80, 12), (154, 44)], fill=rgba(BRICK[3]), outline=rgba(BRICK[0]))
    d.polygon([(18, 42), (80, 16), (142, 42)], outline=rgba(IVORY[2]))
    d.ellipse((72, 24, 88, 40), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.ellipse((75, 27, 85, 37), fill=rgba(GLASS[0]))
    d.line((80, 12, 80, 2), fill=rgba(IRON)); d.line((76, 6, 84, 6), fill=rgba(IRON))
    d.rectangle((6, 44, 154, 48), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    for x in (10, 144):
        d.rectangle((x, 49, x + 6, foot), fill=rgba(IVORY[3]), outline=rgba(IVORY[1]))
    d.rectangle((70, 58, 90, 88), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.pieslice((73, 60, 87, 74), 180, 360, fill=rgba((70, 58, 66)))
    d.rectangle((73, 67, 87, 86), fill=rgba((70, 58, 66)))
    d.ellipse((78, 66, 82, 70), fill=rgba(IVORY[4])); d.polygon([(77, 70), (83, 70), (84, 86), (76, 86)], fill=rgba(IVORY[4]))
    d.polygon([(68, 58), (92, 58), (80, 50)], fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    for x in (32, 118):
        d.rectangle((x - 2, 62, x + 11, 86), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
        d.rectangle((x, 64, x + 9, 84), fill=rgba(GLASS[0]))
    d.rectangle((16, 98, 144, 102), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    d.rectangle((18, 103, 142, foot), fill=rgba(IVORY[3]))
    for mid in (40, 80, 120):
        d.pieslice((mid - 13, 110, mid + 13, 136), 180, 360, fill=rgba((58, 46, 56)), outline=rgba(IVORY[0]))
        d.rectangle((mid - 13, 123, mid + 13, foot), fill=rgba((58, 46, 56)))
        d.line((mid - 13, 123, mid - 13, foot), fill=rgba(IVORY[0])); d.line((mid + 13, 123, mid + 13, foot), fill=rgba(IVORY[0]))
    d.rectangle((72, 132, 88, foot), fill=rgba(PLANK[1]), outline=rgba(PLANK[0])); d.line((80, 132, 80, foot), fill=rgba(PLANK[0]))
    for x in (166, 178):
        d.rectangle((x, 100, x + 6, 114), fill=rgba(GLASS[0]), outline=rgba(IVORY[2]))
        d.line((x + 3, 100, x + 3, 114), fill=rgba(IRON))
    d.rectangle((10, foot - 3, 187, foot), fill=rgba(mix(BRICK[1], (60, 40, 44), 0.3)))
    return under(outlined(art), lambda sh: sh.rectangle((10, foot - 2, 191, 169), fill=SHADOW))


def san_nicolas():
    """The church on the little garden: a tall front of brick under a gable of two curved tiers with a
    ball at each shoulder and a cross, lower wings whose tops curve up to it, a pale curved hood high on
    each wing, a white stone doorway with a figure in a niche, 192 x 188."""
    art, d = sheet(192, 188)
    foot = 180
    brick = (BRICK[4], BRICK[3], BRICK[1])

    def shoulder(x0, x1, low, high, steps=12):
        """Points of a concave rise from (x0, low) to (x1, high): flat at first, steep at the end."""
        return [(round(x0 + (x1 - x0) * i / steps), round(low - (low - high) * (i / steps) ** 2)) for i in range(steps + 1)]

    bricks(art, (6, 74, 185, foot), brick, "nicolas wings")
    bricks(art, (44, 12, 148, foot), brick, "nicolas")
    d = ImageDraw.Draw(art)
    clear = (0, 0, 0, 0)
    left_wing = shoulder(6, 44, 96, 74)
    right_wing = [(191 - x, y) for x, y in left_wing]
    left_top = shoulder(48, 74, 58, 34)
    right_top = [(192 - x, y) for x, y in left_top]
    d.polygon([(0, 0), (0, 96)] + left_wing + [(44, 58)] + left_top + [(74, 0)], fill=clear)
    d.polygon([(191, 0), (191, 96)] + right_wing + [(148, 58)] + right_top + [(118, 0)], fill=clear)
    d.rectangle((74, 0, 118, 26), fill=clear)
    d.pieslice((74, 10, 118, 42), 180, 360, fill=rgba(BRICK[3]))
    d.rectangle((0, 0, 5, foot), fill=clear); d.rectangle((186, 0, 191, foot), fill=clear)
    for line in (left_wing, right_wing, left_top, right_top):
        d.line(line, fill=rgba(IVORY[3]), width=2)
    d.arc((74, 10, 118, 42), 180, 360, fill=rgba(IVORY[3]), width=2)
    d.rectangle((72, 32, 120, 35), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.rectangle((40, 56, 152, 60), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.line((96, 10, 96, 0), fill=rgba(IRON)); d.line((92, 4, 100, 4), fill=rgba(IRON))
    d.ellipse((92, 18, 100, 26), fill=rgba((52, 34, 40)), outline=rgba(IVORY[0]))
    for x in (46, 146):
        d.ellipse((x - 4, 47, x + 4, 55), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    for x in (8, 183):
        d.ellipse((x - 4, 87, x + 4, 95), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    # a shallow panel sunk in the tall front, as wide as the doorway's storey
    d.rectangle((62, 70, 130, 72), fill=rgba(BRICK[1]))
    d.line((62, 70, 62, 112), fill=rgba(BRICK[1])); d.line((130, 70, 130, 112), fill=rgba(BRICK[1]))
    for x in (14, 154):
        d.pieslice((x, 100, x + 24, 118), 180, 360, fill=rgba((240, 216, 150)), outline=rgba((170, 130, 70)))
        d.rectangle((x, 109, x + 24, 111), fill=rgba((250, 236, 190)), outline=rgba((170, 130, 70)))
        for y in (120, 148):
            d.rectangle((x + 6, y, x + 18, y + 20), fill=rgba((92, 46, 50)), outline=rgba(BRICK[0]))
            d.rectangle((x + 8, y + 2, x + 16, y + 18), fill=rgba(GLASS[0]))
        balcony(d, x + 3, x + 21, 168, 6)
    stone_doorway(d, 96, 96, foot, 15)
    d.rectangle((6, foot - 3, 185, foot), fill=rgba(mix(BRICK[1], (60, 40, 44), 0.3)))
    return under(outlined(art), lambda sh: sh.rectangle((6, foot - 2, 191, 187), fill=SHADOW))


def square_houses_long():
    """The whole north side of the main square: the yellow and the orange fronts and, at their left, a narrow
    white house with a glazed gallery down its middle, over the same arcade, 320 x 192."""
    old = square_houses()
    art, d = sheet(320, 192)
    foot = 186
    white = (246, 242, 232)
    d.rectangle((4, 24, 66, 148), fill=rgba(white))
    speckle(art, (4, 24, 66, 148), [(236, 230, 218), (252, 250, 244)], 0.05, "white house")
    tiles(art, [(2, 16), (68, 16), (68, 24), (2, 24)], 23)
    d = ImageDraw.Draw(art)
    d.rectangle((2, 24, 68, 27), fill=rgba((74, 52, 48)))
    for y in (36, 76, 114):
        d.rectangle((24, y, 46, y + 30), fill=rgba((250, 250, 246)), outline=rgba((120, 118, 130)))
        for gx in (27, 34, 41):
            d.rectangle((gx, y + 3, gx + 3, y + 12), fill=rgba(GLASS[1]))
            d.rectangle((gx, y + 15, gx + 3, y + 26), fill=rgba(GLASS[0]))
        for x in (10, 54):
            d.rectangle((x - 1, y + 4, x + 6, y + 24), fill=rgba(GLASS[0]), outline=rgba((120, 118, 130)))
            balcony(d, x - 3, x + 8, y + 28)
    d.rectangle((2, 148, 68, 154), fill=rgba((214, 170, 96)), outline=rgba((120, 86, 60)))
    d.rectangle((4, 155, 66, foot), fill=rgba((70, 58, 66)))
    d.rectangle((22, 162, 48, foot), fill=rgba((226, 222, 214)))
    d.rectangle((26, 166, 44, foot), fill=rgba(GLASS[1]))
    d.polygon([(20, 156), (50, 156), (52, 163), (18, 163)], fill=rgba((176, 70, 62)), outline=rgba((120, 40, 44)))
    for x in (6, 58):
        d.rectangle((x, 156, x + 5, foot - 6), fill=rgba(IVORY[3]))
        d.line((x, 156, x, foot - 6), fill=rgba(IVORY[4])); d.line((x + 5, 156, x + 5, foot - 6), fill=rgba(IVORY[1]))
        d.rectangle((x - 1, 154, x + 6, 157), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
        d.rectangle((x - 1, foot - 6, x + 6, foot), fill=rgba((232, 196, 110)), outline=rgba(IVORY[0]))
    whole = under(outlined(art), lambda sh: sh.rectangle((4, foot - 2, 67, 191), fill=SHADOW))
    whole.alpha_composite(old, (64, 0))
    return whole


def town_house_rose():
    return town_house(160, (236, 190, 178), "house rose", 2, storey=29)


def town_house_green():
    return town_house(160, (198, 214, 190), "house green", 2, storey=29)


def town_house_blue():
    return town_house(160, (196, 208, 224), "house blue", 2, storey=29)


def court_column():
    """One column of the courtyard's side galleries, plain and round between a small capital and its base,
    short enough for the floor to be seen between one and the next, 32 x 40."""
    art, d = sheet(32, 40)
    stone = ramp5((250, 232, 188), (146, 110, 74))
    d.rectangle((8, 2, 24, 6), fill=rgba(stone[4]), outline=rgba(stone[0]))
    d.rectangle((10, 7, 22, 9), fill=rgba(stone[3]))
    d.rectangle((12, 10, 20, 28), fill=rgba(stone[4]))
    d.rectangle((12, 10, 13, 28), fill=rgba((255, 248, 220)))
    d.rectangle((19, 10, 20, 28), fill=rgba(stone[2]))
    d.rectangle((9, 28, 23, 34), fill=rgba(stone[3]), outline=rgba(stone[0]))
    return under(outlined(art), lambda sh: sh.ellipse((6, 29, 28, 38), fill=SHADOW))


PICTURES = {
    "estacion_guadalajara_7": (BUILDINGS, station), "puente_arabe_cara": (BUILDINGS, old_bridge),
    "poste_rojo": (OBJECTS, red_post), "gamo": (OBJECTS, deer), "gama": (OBJECTS, hind), "baranda_puente": (BUILDINGS, bridge_rail), "muflon": (OBJECTS, mouflon),
    "puerta_zoo": (OBJECTS, zoo_gate), "tope_via": (OBJECTS, buffer_stop),
    "palacio_puntas_11": (BUILDINGS, palace), "cardenal": (OBJECTS, cardinal), "fuente_plana": (OBJECTS, flat_fountain),
    "fuente_corona_3": (BUILDINGS, ring_fountain), "alcazar_ruinas_6": (BUILDINGS, ruins),
    "concatedral_8": (BUILDINGS, cocathedral), "ayuntamiento_guadalajara_7": (BUILDINGS, city_hall), "iglesia_plaza_7": (BUILDINGS, half_church),
    "torreon_alamin_3": (BUILDINGS, alamin_tower), "puente_infantas": (BUILDINGS, princess_bridge), "abside_3": (BUILDINGS, apse),
    "templete_blanco_3": (BUILDINGS, bandstand), "puerta_bejanque_3": (BUILDINGS, old_gate), "torreon_cinco_3": (BUILDINGS, five_sided_tower),
    "tablado_3": (BUILDINGS, play_stage), "calle_mayor": (BUILDINGS, main_street), "juego_bloques": (OBJECTS, play_blocks), "tapia": (OBJECTS, garden_wall), "patio_leones": (BUILDINGS, lions_court),
    "mercado_abastos_5": (BUILDINGS, market),
    "neptuno_3": (BUILDINGS, neptune),
    "fuente_seta_3": (BUILDINGS, mushroom_fountain),
    "casa_miradores_5": (BUILDINGS, town_house_grey),
    "casa_miradores_6": (BUILDINGS, town_house_cream),
    "casa_miradores_ocre_5": (BUILDINGS, town_house_ochre),
    "casa_miradores_baja_6": (BUILDINGS, town_house_low),
    "palacio_cotilla_4": (BUILDINGS, cotilla_palace),
    "gamos_echados": (OBJECTS, lying_deer),
    "tronco_caido": (OBJECTS, fallen_log),
    "caseta_piedra": (OBJECTS, stone_hut),
    "isla_juncos": (OBJECTS, reed_island),
    "sauce": (OBJECTS, willow),
    "rio_verde": (BUILDINGS, green_river), "rio_verde_lejos": (BUILDINGS, lambda: river_beyond(6, 7)),
    "rio_verde_brazo": (BUILDINGS, lambda: river_beyond(7, 1)),
    "suelo_guadalajara": (BUILDINGS, town_ground),
    "suelo_calle_mayor": (BUILDINGS, street_ground),
    "arbolito": (OBJECTS, clipped_tree),
    "panteon_7": (BUILDINGS, pantheon),
    "tapia_lado": (OBJECTS, garden_wall_side),
    "tablero_puente": (BUILDINGS, bridge_deck),
    "escalones": (BUILDINGS, street_steps),
    "santiago_6": (BUILDINGS, santiago),
    "palacio_mendoza_5": (BUILDINGS, mendoza_palace),
    "palacio_davalos_6": (BUILDINGS, davalos_palace),
    "carmen_6": (BUILDINGS, carmen),
    "san_nicolas_6": (BUILDINGS, san_nicolas),
    "casas_plaza_mayor_10": (BUILDINGS, square_houses_long),
    "casa_miradores_rosa_5": (BUILDINGS, town_house_rose),
    "casa_miradores_verde_5": (BUILDINGS, town_house_green),
    "casa_miradores_azul_5": (BUILDINGS, town_house_blue),
    "columna_patio": (OBJECTS, court_column),
}


def main(names):
    for name, (folder, draw) in PICTURES.items():
        if names and name not in names:
            continue
        picture = draw()
        picture.save(folder / f"{name}.png", optimize=True)
        print("made", name, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
