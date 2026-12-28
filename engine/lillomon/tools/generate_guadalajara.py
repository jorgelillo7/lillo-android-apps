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


def station():
    """The station at the end of the line: two floors of salmon wall with a white centre bay under a low gable,
    tall windows, a canopy on thin posts along the front and tall red posts before it, 224 x 150."""
    art, d = sheet(224, 150)
    d.rectangle((6, 44, 218, 140), fill=rgba(SALMON[3]))
    speckle(art, (6, 44, 218, 140), [SALMON[2], SALMON[4]], 0.04, "station")
    tiles(art, [(12, 28), (212, 28), (222, 46), (2, 46)], 11)
    d = ImageDraw.Draw(art)
    d.rectangle((84, 30, 140, 140), fill=rgba(WHITE[4]))
    d.polygon([(80, 30), (112, 10), (144, 30)], fill=rgba(WHITE[4]), outline=rgba(WHITE[1]))
    d.ellipse((104, 16, 120, 30), fill=rgba((248, 246, 236)), outline=rgba(INK[:3]))
    d.line((112, 23, 112, 18), fill=rgba(INK[:3]))
    d.line((112, 23, 116, 24), fill=rgba(INK[:3]))
    d.line((84, 30, 84, 140), fill=rgba(WHITE[1]))
    d.line((140, 30, 140, 140), fill=rgba(WHITE[1]))
    for x in (16, 38, 60, 92, 122, 152, 174, 196):
        d.rectangle((x - 1, 52, x + 11, 78), fill=rgba(WHITE[4]))
        d.rectangle((x, 53, x + 10, 77), fill=rgba(GLASS[0]))
        d.rectangle((x, 53, x + 4, 64), fill=rgba(GLASS[1]))
        d.rectangle((x - 2, 78, x + 12, 80), fill=rgba(WHITE[2]))
    d.rectangle((2, 90, 222, 96), fill=rgba((84, 82, 100)), outline=rgba(INK[:3]))
    d.rectangle((10, 86, 80, 90), fill=rgba((176, 44, 48)))
    for x in (8, 44, 80, 144, 180, 214):
        d.line((x, 96, x, 138), fill=rgba((70, 68, 84)))
    for x in (16, 38, 60, 152, 174, 196):
        arch(art, x - 2, x + 12, 104, 139, WHITE, (52, 42, 52))
        d = ImageDraw.Draw(art)
        d.rectangle((x + 1, 114, x + 9, 138), fill=rgba(GLASS[0]))
    arch(art, 98, 126, 100, 139, WHITE, (52, 42, 52), PLANK)
    d = ImageDraw.Draw(art)
    d.rectangle((4, 138, 220, 142), fill=rgba(PALE_STONE[2]))
    return under(outlined(art), lambda sh: sh.rectangle((4, 140, 223, 148), fill=SHADOW))


def red_post():
    """One of the tall red posts that stand before the station, with its two lamps, 20 x 92."""
    art, d = sheet(20, 92)
    d.rectangle((8, 10, 11, 86), fill=rgba((206, 52, 48)))
    d.line((11, 10, 11, 86), fill=rgba((140, 30, 40)))
    d.rectangle((2, 8, 17, 11), fill=rgba((206, 52, 48)))
    for x in (2, 14):
        d.rectangle((x, 11, x + 3, 16), fill=rgba((250, 240, 190)), outline=rgba(INK[:3]))
    d.rectangle((6, 84, 13, 88), fill=rgba((84, 82, 96)))
    return under(outlined(art), lambda sh: sh.ellipse((2, 84, 18, 91), fill=SHADOW))


def old_bridge():
    """The south face of the old bridge over the Henares, laid on the water under its deck: pale brown-grey
    ashlar, a small arch at the west end, then four large round arches of unequal width between heavy rounded
    piers, a little horseshoe opening high in one pier, and at the town end the rubble wall with its stone pillar,
    352 x 96."""
    art, d = sheet(352, 96)
    ashlar(art, (0, 0, 351, 70), BRIDGE, "bridge", 0.6, 7, 14, 0.14)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 0, 351, 9), fill=rgba(BRIDGE[4]))
    d.line((0, 10, 351, 10), fill=rgba(BRIDGE[1]))
    d.line((0, 1, 351, 1), fill=rgba((58, 60, 74)))
    d.line((0, 5, 351, 5), fill=rgba((84, 86, 100)))
    for x in range(3, 352, 16):
        d.line((x, 0, x, 9), fill=rgba((58, 60, 74)))
        d.rectangle((x - 2, 9, x + 2, 12), fill=rgba(BRIDGE[2]))
    spans = ((22, 26), (66, 52), (136, 64), (218, 56), (290, 40))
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
                px[x, y] = rgba(mix(WATER, (36, 48, 70), 0.75 * shade + 0.1))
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
    d.pieslice((206, 34, 214, 44), 150, 390, fill=rgba((52, 46, 60)))
    d.rectangle((207, 40, 213, 48), fill=rgba((52, 46, 60)))
    rubble(art, (334, 10, 351, 95), "town wall")
    d = ImageDraw.Draw(art)
    d.rectangle((0, 10, 20, 95), fill=rgba(BRIDGE[2]))
    for y in range(72, 96, 6):
        for x in range(24 + (y // 6 % 2) * 8, 334, 26):
            if px[x, y][:3] != BRIDGE[3] and px[x, y][3]:
                d.line((x, y, x + 7, y), fill=rgba((176, 214, 226)))
    return art


def pillar():
    """The stone pillar that stands at the town end of the bridge, 24 x 60."""
    art, d = sheet(24, 60)
    d.rectangle((7, 14, 16, 50), fill=rgba(BRIDGE[3]))
    d.line((16, 14, 16, 50), fill=rgba(BRIDGE[1]))
    d.rectangle((5, 10, 18, 14), fill=rgba(BRIDGE[4]))
    d.polygon([(7, 10), (12, 2), (16, 10)], fill=rgba(BRIDGE[4]))
    d.rectangle((9, 24, 14, 34), fill=rgba(BRIDGE[2]))
    d.rectangle((4, 50, 19, 55), fill=rgba(BRIDGE[2]))
    return under(outlined(art), lambda sh: sh.ellipse((2, 50, 22, 59), fill=SHADOW))


def _deer(stag):
    art, d = sheet(48, 46)
    coat, dark, pale, horn = (170, 108, 66), (116, 72, 50), (240, 230, 208), (226, 206, 160)
    for x in (10, 15, 28, 33):
        d.rectangle((x, 28, x + 2, 41), fill=rgba(dark))
        d.rectangle((x, 40, x + 2, 41), fill=rgba((60, 44, 44)))
    d.ellipse((5, 17, 37, 31), fill=rgba(coat))
    d.ellipse((4, 18, 11, 27), fill=rgba(pale))
    d.polygon([(4, 20), (2, 24), (5, 24)], fill=rgba(dark))
    d.polygon([(30, 19), (37, 12), (42, 15), (36, 26)], fill=rgba(coat))
    d.polygon([(36, 10), (42, 9), (47, 14), (46, 17), (40, 17), (36, 14)], fill=rgba(coat))
    d.rectangle((44, 14, 46, 16), fill=rgba((60, 44, 44)))
    d.polygon([(36, 10), (34, 6), (38, 9)], fill=rgba(coat))
    d.point((41, 12), fill=rgba(INK[:3]))
    d.line((8, 30, 34, 30), fill=rgba(dark))
    if stag:
        for bx, lean in ((38, -1), (40, 1)):
            d.line((bx, 9, bx + lean * 3, 1), fill=rgba(horn), width=1)
            d.line((bx + lean, 6, bx + lean * 5, 5), fill=rgba(horn))
            d.line((bx + lean * 2, 3, bx + lean * 6, 1), fill=rgba(horn))
            d.line((bx + lean * 3, 1, bx + lean * 2, 0), fill=rgba(horn))
            d.line((bx, 8, bx + lean * 3, 9 - 1), fill=rgba(horn))
    return under(outlined(art), lambda sh: sh.ellipse((6, 38, 38, 45), fill=SHADOW))


def deer():
    """A red deer stag in its paddock: low neck held forward, a muzzle, the pale rump and a branched pair of
    antlers, 48 x 46."""
    return _deer(True)


def hind():
    """The hind: the same deer with no antlers, 48 x 46."""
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
    d.ellipse((cx - 13, top + 54, cx + 13, top + 80), fill=rgba(stone[2]), outline=rgba(stone[0]))
    d.ellipse((cx - 9, top + 58, cx + 9, top + 76), fill=rgba(stone[4]), outline=rgba(stone[1]))
    d.polygon([(cx - 4, top + 62), (cx + 4, top + 62), (cx + 4, top + 69), (cx, top + 73), (cx - 4, top + 69)], fill=rgba(stone[2]), outline=rgba(stone[0]))
    for side in (-1, 1):
        fx = cx + side * 19
        d.rectangle((fx - 2, top + 62, fx + 2, top + 78), fill=rgba(stone[2]), outline=rgba(stone[0]))
        d.ellipse((fx - 3, top + 55, fx + 3, top + 62), fill=rgba(stone[3]), outline=rgba(stone[0]))
        d.line((fx - side * 2, top + 66, fx - side * 7, top + 63), fill=rgba(stone[0]))
        d.line((fx - 1, top + 78, fx - 1, top + 82), fill=rgba(stone[0]))
        d.line((fx + 1, top + 78, fx + 1, top + 82), fill=rgba(stone[0]))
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
    """The bronze cardinal before the palace door: wide flat hat, a staff with a cross, an open book, on a pale
    block, 32 x 76."""
    art, d = sheet(32, 76)
    bronze, lit, deep = (70, 82, 78), (104, 124, 114), (44, 52, 54)
    d.rectangle((6, 48, 25, 68), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.rectangle((4, 46, 27, 49), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    d.line((8, 58, 23, 58), fill=rgba(IVORY[1]))
    d.polygon([(10, 47), (11, 22), (20, 22), (22, 47)], fill=rgba(bronze))
    d.polygon([(11, 22), (15, 22), (14, 47), (10, 47)], fill=rgba(lit))
    d.line((16, 26, 17, 46), fill=rgba(deep))
    d.ellipse((12, 13, 19, 21), fill=rgba(lit))
    d.ellipse((7, 11, 24, 15), fill=rgba(bronze))
    d.rectangle((12, 9, 19, 13), fill=rgba(bronze))
    d.line((25, 4, 25, 47), fill=rgba(deep))
    d.line((22, 8, 28, 8), fill=rgba(deep))
    d.line((20, 28, 25, 28), fill=rgba(bronze))
    d.polygon([(5, 28), (12, 26), (12, 32), (5, 34)], fill=rgba((214, 206, 180)))
    d.line((8, 27, 8, 33), fill=rgba(deep))
    return under(outlined(art), lambda sh: sh.ellipse((2, 64, 30, 75), fill=SHADOW))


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
    """The park's round basin with its ring of jets and a taller one in the middle, 96 x 80."""
    art, d, cx, cy = basin(96, 80, 12)
    d.line((cx, cy, cx, cy - 30), fill=rgba((226, 244, 250)), width=2)
    d.ellipse((cx - 3, cy - 34, cx + 3, cy - 28), fill=rgba((240, 250, 255)))
    return under(art, lambda sh: sh.ellipse((0, 58, 95, 79), fill=SHADOW))


def mushroom_fountain():
    """The fountain shaped like a mushroom: a stem, a wide cap and water falling from its rim, 40 x 52."""
    art, d, cx, cy = basin(40, 52)
    d.rectangle((cx - 3, 16, cx + 3, cy), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    d.ellipse((4, 6, 35, 20), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    d.arc((8, 8, 31, 16), 200, 320, fill=rgba((255, 255, 255)))
    for x in range(6, 35, 4):
        d.line((x, 18, x, 30), fill=rgba((200, 230, 244)))
    return under(art, lambda sh: sh.ellipse((0, 38, 39, 51), fill=SHADOW))


def ruins():
    """What is left of the old castle: broken walls of rubble and one round tower, 192 x 100."""
    art, d = sheet(192, 100)
    px = art.load()
    rubble(art, (6, 40, 186, 92), "ruins")
    rng = random.Random("ruins top")
    top = 46
    for x in range(6, 187):
        if x % 9 == 0:
            top = max(34, min(74, top + rng.choice((-12, -6, 0, 6, 10))))
        if 118 < x < 140:
            cut = 78
        else:
            cut = top
        for y in range(38, cut):
            px[x, y] = CLEAR
    rubble(art, (20, 14, 58, 92), "round tower")
    d = ImageDraw.Draw(art)
    for y in range(14, 93):
        d.point((20, y), fill=rgba(RUBBLE[4]))
        for x in range(50, 59):
            r, g, b, a = px[x, y]
            px[x, y] = (int(r * 0.82), int(g * 0.82), int(b * 0.84), a)
    for x in range(20, 59, 8):
        d.rectangle((x, 10, x + 3, 14), fill=rgba(RUBBLE[2]))
    d.rectangle((34, 40, 39, 52), fill=rgba(DARK))
    arch(art, 84, 104, 62, 92, RUBBLE, DARK)
    return under(outlined(art), lambda sh: sh.rectangle((6, 90, 190, 99), fill=SHADOW))


def cocathedral():
    """The brick church: a low wide nave under a gable with a small square window and a tiny round one, a porch
    with a tiled lean-to on thin columns of brown stone, pointed horseshoe arches behind it, and at the right a
    tower more than twice as tall, with two bell arches a side, a short skirt of slate and a thin needle, 256 x 244."""
    art, d = sheet(256, 244)
    foot = 236
    brown = ramp5((196, 160, 126), (110, 78, 60))
    bricks(art, (14, 172, 192, foot), (BRICK[4], BRICK[3], BRICK[1]), "nave")
    d = ImageDraw.Draw(art)
    tiles(art, [(100, 138), (108, 138), (192, 172), (16, 172)], 31)
    d = ImageDraw.Draw(art)
    d.polygon([(44, 172), (104, 146), (164, 172)], fill=rgba(BRICK[3]), outline=rgba(BRICK[0]))
    for y in range(152, 172, 4):
        half = (y - 146) * 60 / 26
        d.line((104 - half + 2, y, 104 + half - 2, y), fill=rgba(BRICK[2]))
    d.rectangle((100, 160, 108, 169), fill=rgba(GLASS[0]), outline=rgba(BRICK[0]))
    d.ellipse((102, 151, 106, 155), fill=rgba(GLASS[0]), outline=rgba(BRICK[0]))
    d.line((104, 138, 104, 128), fill=rgba(IRON))
    d.line((101, 131, 107, 131), fill=rgba(IRON))
    for cx in (52, 104, 156):
        d.ellipse((cx - 13, 200, cx + 13, 224), fill=rgba(BRICK[4]), outline=rgba(BRICK[0]))
        pointed(d, cx - 10, cx + 10, 200, foot, (58, 40, 44))
        d.ellipse((cx - 11, 204, cx + 11, 222), fill=rgba((58, 40, 44)))
        d.rectangle((cx - 8, 218, cx + 8, foot), fill=rgba(PLANK[1]))
        d.line((cx, 218, cx, foot), fill=rgba(PLANK[0]))
    tiles(art, [(10, 176), (198, 176), (208, 196), (0, 196)], 21)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 196, 208, 199), fill=rgba(brown[1]), outline=rgba(brown[0]))
    for x in range(4, 208, 25):
        d.rectangle((x, 199, x + 2, foot), fill=rgba(brown[3]))
        d.line((x + 2, 199, x + 2, foot), fill=rgba(brown[1]))
        d.rectangle((x - 1, foot - 3, x + 3, foot), fill=rgba(brown[2]))
    # the tower
    bricks(art, (198, 62, 246, foot), (BRICK[4], BRICK[3], BRICK[1]), "tower")
    d = ImageDraw.Draw(art)
    d.rectangle((236, 62, 246, foot), fill=rgba(BRICK[1] + (70,)))
    for y in (62, 110, 118):
        d.rectangle((196, y, 248, y + 2), fill=rgba(BRICK[4]), outline=rgba(BRICK[0]))
    for cx in (212, 232):
        d.rectangle((cx - 6, 78, cx + 6, 104), fill=rgba(DARK))
        d.pieslice((cx - 6, 70, cx + 6, 86), 180, 360, fill=rgba(DARK))
        bell(d, cx, 88)
    d.rectangle((219, 150, 225, 164), fill=rgba(DARK))
    d.polygon([(194, 62), (250, 62), (236, 44), (208, 44)], fill=rgba(SLATE[1]), outline=rgba(SLATE[0]))
    d.polygon([(208, 44), (222, 44), (222, 62), (194, 62)], fill=rgba(SLATE[2]))
    d.polygon([(214, 44), (230, 44), (222, 4)], fill=rgba(SLATE[1]), outline=rgba(SLATE[0]))
    d.polygon([(214, 44), (222, 44), (222, 4)], fill=rgba(SLATE[2]))
    d.line((222, 4, 222, 0), fill=rgba(IRON))
    d.line((220, 1, 224, 1), fill=rgba(IRON))
    return under(outlined(art), lambda sh: sh.rectangle((2, foot - 2, 255, 243), fill=SHADOW))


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
    """The church of the square: a flat-topped front of pale golden ashlar between two massive buttresses, each
    with a small belfry under an almost flat cap, one huge round arch sunk into it with the door inside, and a
    round window above the arch, 224 x 204."""
    art, d = sheet(224, 204)
    foot = 196
    ashlar(art, (40, 46, 184, foot), GOLD, "front", 0.68, 8, 16, 0.06)
    d = ImageDraw.Draw(art)
    d.rectangle((38, 42, 186, 47), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
    d.rectangle((40, 84, 184, 86), fill=rgba(GOLD[2]))
    d.ellipse((101, 58, 123, 80), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
    d.ellipse((105, 62, 119, 76), fill=rgba(GLASS[0]))
    d.pieslice((66, 96, 158, 188), 180, 360, fill=rgba(GOLD[0]))
    d.rectangle((66, 142, 158, foot), fill=rgba(GOLD[0]))
    d.pieslice((73, 103, 151, 181), 180, 360, fill=rgba(GOLD[1]))
    d.rectangle((73, 142, 151, foot), fill=rgba(GOLD[1]))
    d.arc((66, 96, 158, 188), 180, 360, fill=rgba(GOLD[4]), width=2)
    d.arc((73, 103, 151, 181), 180, 360, fill=rgba(GOLD[2]))
    arch(art, 96, 128, 152, foot, GOLD, (58, 40, 44), PLANK)
    d = ImageDraw.Draw(art)
    for x0 in (16, 174):
        ashlar(art, (x0, 46, x0 + 34, foot), GOLD, "buttress %d" % x0, 0.76, 8, 14)
        d = ImageDraw.Draw(art)
        d.line((x0 + 34, 46, x0 + 34, foot), fill=rgba(GOLD[0]))
        d.line((x0, 46, x0, foot), fill=rgba(GOLD[4]))
        d.rectangle((x0 - 1, 42, x0 + 35, 47), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
        d.rectangle((x0 + 5, 16, x0 + 29, 42), fill=rgba(GOLD[3]), outline=rgba(GOLD[0]))
        d.rectangle((x0 + 11, 24, x0 + 23, 42), fill=rgba(DARK))
        d.pieslice((x0 + 11, 18, x0 + 23, 30), 180, 360, fill=rgba(DARK))
        bell(d, x0 + 17, 30)
        d.polygon([(x0 + 3, 16), (x0 + 31, 16), (x0 + 27, 11), (x0 + 7, 11)], fill=rgba((196, 104, 78)), outline=rgba((140, 70, 60)))
        for y in (90, 130):
            d.rectangle((x0 + 12, y, x0 + 22, y + 22), fill=rgba(GOLD[2]), outline=rgba(GOLD[0]))
    return under(outlined(art), lambda sh: sh.rectangle((14, foot - 2, 215, 203), fill=SHADOW))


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
    """The little bridge that springs from the tower's side: thick, low, of rubble, with one small round arch
    ringed in brick and a stream under it, 96 x 72."""
    art, d = sheet(96, 72)
    rubble(art, (0, 18, 95, 62), "infantas", RUBBLE)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 12, 95, 18), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    for x in range(0, 96, 14):
        d.line((x, 12, x, 18), fill=rgba(IVORY[1]))
    d.pieslice((30, 32, 66, 68), 180, 360, fill=rgba(BRICK[2]), outline=rgba(BRICK[0]))
    d.rectangle((30, 50, 66, 62), fill=rgba(BRICK[2]))
    for a in range(180, 361, 18):
        r = math.radians(a)
        d.line((48 + math.cos(r) * 13, 50 + math.sin(r) * 13, 48 + math.cos(r) * 18, 50 + math.sin(r) * 18), fill=rgba(BRICK[0]))
    d.pieslice((35, 37, 61, 63), 180, 360, fill=rgba((44, 52, 70)))
    d.rectangle((35, 50, 61, 71), fill=rgba((104, 160, 190)))
    for y in (56, 62, 68):
        d.line((39 + y % 5, y, 49 + y % 5, y), fill=rgba((190, 226, 240)))
    return under(art, lambda sh: sh.rectangle((0, 60, 95, 66), fill=SHADOW))


def apse():
    """What is left of a church beside the square: a round apse of brick and rubble with blind arches, 96 x 96."""
    art, d = sheet(96, 96)
    foot = 90
    rubble(art, (12, 40, 84, foot), "apse")
    bricks(art, (12, 40, 84, 60), (BRICK[4], BRICK[3], BRICK[1]), "apse brick")
    d = ImageDraw.Draw(art)
    d.pieslice((12, 12, 84, 68), 180, 360, fill=rgba(BRICK[3]), outline=rgba(BRICK[0]))
    tiles(art, [(44, 10), (52, 10), (88, 40), (8, 40)], 4)
    d = ImageDraw.Draw(art)
    for x in (22, 42, 62):
        d.rectangle((x, 50, x + 10, 76), fill=rgba(BRICK[1]))
        d.pieslice((x, 44, x + 10, 56), 180, 360, fill=rgba(BRICK[1]))
    px = art.load()
    for x in range(12, 85):
        shade = max(0.0, abs(x - 48) / 36 - 0.5) * 0.7
        for y in range(40, foot + 1):
            r, g, b, a = px[x, y]
            px[x, y] = (int(r * (1 - shade)), int(g * (1 - shade)), int(b * (1 - shade * 0.8)), a)
    return under(outlined(art), lambda sh: sh.ellipse((8, foot - 8, 90, 95), fill=SHADOW))


def bandstand():
    """The park's bandstand: eight sides of white wrought iron on a base of red brick, thin columns, a railing
    with rings in it, a wide shallow roof like an open umbrella and a small white crown on top, 96 x 124."""
    art, d = sheet(96, 124)
    foot = 116
    bricks(art, (12, 104, 84, foot), (BRICK[4], (190, 84, 70), (128, 50, 52)), "plinth")
    d = ImageDraw.Draw(art)
    d.rectangle((10, 100, 86, 104), fill=rgba(PALE_STONE[4]), outline=rgba(PALE_STONE[0]))
    for x in (30, 60):
        d.ellipse((x, 106, x + 7, 113), fill=rgba(PALE_STONE[3]), outline=rgba((128, 50, 52)))
    white, shade = (252, 252, 252), (176, 182, 196)
    d.rectangle((14, 46, 82, 100), fill=rgba((70, 80, 100) + (50,)))
    for x in (14, 31, 48, 65, 82):
        d.line((x, 44, x, 100), fill=rgba(white))
        d.line((x + 1, 44, x + 1, 100), fill=rgba(shade))
    d.line((12, 84, 84, 84), fill=rgba(white))
    d.line((12, 98, 84, 98), fill=rgba(white))
    for x in range(14, 84, 3):
        d.line((x, 84, x, 98), fill=rgba(white))
    for x in (20, 37, 54, 71):
        d.ellipse((x, 87, x + 8, 95), outline=rgba(white))
    for x in (14, 31, 48, 65):
        d.arc((x, 42, x + 17, 54), 180, 360, fill=rgba(white))
    d.polygon([(0, 44), (95, 44), (62, 32), (34, 32)], fill=rgba((222, 226, 232)), outline=rgba(shade))
    for x0, x1 in ((34, 14), (41, 30), (48, 48), (55, 66), (62, 82)):
        d.line((x0, 32, x1, 44), fill=rgba(shade))
    for x in range(2, 95, 4):
        d.line((x, 44, x + 1, 47), fill=rgba(white))
    d.rectangle((40, 20, 56, 32), fill=rgba(white), outline=rgba(shade))
    for x in range(42, 56, 3):
        d.line((x, 22, x, 30), fill=rgba(shade))
    d.polygon([(38, 20), (58, 20), (48, 13)], fill=rgba(white), outline=rgba(shade))
    for x in (40, 48, 56):
        d.line((x, 20, x, 15 if x != 48 else 6), fill=rgba(white))
    return under(outlined(art), lambda sh: sh.rectangle((10, foot - 2, 92, 123), fill=SHADOW))


def old_gate():
    """What is left of a gate of the old wall: one tall arch of rubble and brick standing alone, 96 x 112."""
    art, d = sheet(96, 112)
    foot = 106
    rubble(art, (10, 22, 86, foot), "gate")
    px = art.load()
    rng = random.Random("gate top")
    for x in range(10, 87):
        for y in range(22, 22 + rng.randrange(0, 9) + (10 if x > 70 else 0)):
            px[x, y] = CLEAR
    d = ImageDraw.Draw(art)
    d.pieslice((26, 36, 70, 80), 180, 360, fill=rgba(BRICK[2]), outline=rgba(BRICK[0]))
    d.rectangle((26, 58, 70, foot), fill=rgba(BRICK[2]))
    for x in range(26, 71):
        for y in range(40, foot + 1):
            if (x - 48) ** 2 + (min(y, 60) - 60) ** 2 <= 17 ** 2 and y >= 43:
                px[x, y] = CLEAR
    return under(outlined(art), lambda sh: (sh.rectangle((10, foot - 2, 26, 111), fill=SHADOW), sh.rectangle((70, foot - 2, 90, 111), fill=SHADOW)))


def five_sided_tower():
    """The tower of the west garden: five sides of rubble coming to a point at the front, 96 x 132."""
    art, d = sheet(96, 132)
    foot = 126
    rubble(art, (24, 26, 72, foot), "five")
    px = art.load()
    for y in range(26, foot + 1):
        for x in range(48, 73):
            r, g, b, a = px[x, y]
            px[x, y] = (int(r * 0.84), int(g * 0.84), int(b * 0.86), a)
    d = ImageDraw.Draw(art)
    d.line((48, 26, 48, foot), fill=rgba(IVORY[4]))
    d.polygon([(22, 26), (48, 32), (74, 26), (74, 20), (48, 26), (22, 20)], fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    for x in range(24, 73, 8):
        d.rectangle((x, 14 + abs(x - 48) // -6 + 6, x + 4, 22 + abs(x - 48) // -6 + 6), fill=rgba(RUBBLE[3]), outline=rgba(RUBBLE[0]))
    d.rectangle((33, 60, 37, 72), fill=rgba(DARK))
    d.rectangle((60, 84, 63, 94), fill=rgba(DARK))
    arch(art, 28, 42, 104, foot, IVORY, DARK)
    return under(outlined(art), lambda sh: sh.rectangle((22, foot - 2, 82, 131), fill=SHADOW))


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
    """The palace courtyard seen from inside, the room's whole picture: along the far side two storeys of
    galleries, the lower on twisted columns with a pair of lions facing each other carved over every arch, the
    upper with a carved band under its rail, and a paved floor of pale stone, 480 x 512."""
    art, d = sheet(480, 512)
    stone = ramp5((240, 220, 172), (150, 120, 80))
    d.rectangle((0, 0, 479, 511), fill=rgba((54, 44, 52)))
    floor = (64, 160, 415, 447)
    rng = random.Random("court")
    for y in range(floor[1], floor[3] + 1, 16):
        for x in range(floor[0], floor[2] + 1, 16):
            tone = rng.choice((0.0, 0.04, 0.08))
            d.rectangle((x, y, x + 15, y + 15), fill=rgba(mix(stone[4], stone[2], 0.25 + tone)), outline=rgba(mix(stone[3], stone[1], 0.3)))
    d.rectangle((64, 26, 415, 159), fill=rgba(stone[3]))
    bays, wide = 6, 58
    # the upper gallery
    for i in range(bays):
        x0 = 68 + i * wide
        d.rectangle((x0 + 6, 40, x0 + wide - 6, 78), fill=rgba((66, 50, 58)))
        d.pieslice((x0 + 6, 30, x0 + wide - 6, 56), 180, 360, fill=rgba((66, 50, 58)))
        d.arc((x0 + 6, 30, x0 + wide - 6, 56), 180, 360, fill=rgba(stone[4]), width=2)
        for bx in range(x0 + 8, x0 + wide - 6, 4):
            d.line((bx, 66, bx, 78), fill=rgba(stone[2]))
        d.line((x0 + 6, 66, x0 + wide - 6, 66), fill=rgba(stone[4]))
    for i in range(bays + 1):
        x = 66 + i * wide
        d.rectangle((x, 38, x + 7, 78), fill=rgba(stone[4]), outline=rgba(stone[0]))
        for y in range(42, 76, 5):
            d.line((x + 1, y + 3, x + 6, y), fill=rgba(stone[1]))
    d.rectangle((64, 78, 415, 90), fill=rgba(stone[4]), outline=rgba(stone[0]))
    for x in range(68, 412, 8):
        d.polygon([(x, 84), (x + 3, 81), (x + 6, 84), (x + 3, 87)], fill=rgba(stone[2]), outline=rgba(stone[1]))
    # the lower gallery: twisted columns, and two lions over every arch
    for i in range(bays):
        x0 = 68 + i * wide
        d.rectangle((x0 + 6, 122, x0 + wide - 6, 159), fill=rgba((66, 50, 58)))
        d.pieslice((x0 + 6, 108, x0 + wide - 6, 140), 180, 360, fill=rgba((66, 50, 58)))
        d.arc((x0 + 6, 108, x0 + wide - 6, 140), 180, 360, fill=rgba(stone[4]), width=2)
        mid = x0 + wide // 2
        for side in (-1, 1):
            lx = mid + side * 11
            d.ellipse((lx - 7, 97, lx + 7, 105), fill=rgba(stone[1]))
            d.ellipse((lx - side * 9 - 4, 92, lx - side * 9 + 4, 100), fill=rgba(stone[0]))
            d.ellipse((lx - side * 9 - 2, 94, lx - side * 9 + 2, 98), fill=rgba(stone[2]))
            d.line((lx - side * 5, 104, lx - side * 5, 108), fill=rgba(stone[1]))
            d.line((lx + side * 5, 104, lx + side * 5, 108), fill=rgba(stone[1]))
            d.arc((lx + side * 3 - 4, 90, lx + side * 3 + 6, 100), 200 if side > 0 else 250, 340 if side > 0 else 30, fill=rgba(stone[0]))
        d.polygon([(mid - 3, 96), (mid + 3, 96), (mid + 3, 102), (mid, 105), (mid - 3, 102)], fill=rgba(stone[2]), outline=rgba(stone[0]))
    for i in range(bays + 1):
        x = 65 + i * wide
        d.rectangle((x, 118, x + 9, 159), fill=rgba(stone[4]), outline=rgba(stone[0]))
        for y in range(120, 158, 5):
            d.line((x + 1, y + 4, x + 8, y), fill=rgba(stone[1]))
            d.line((x + 1, y + 5, x + 8, y + 1), fill=rgba(stone[2]))
        d.rectangle((x - 2, 113, x + 11, 118), fill=rgba(stone[4]), outline=rgba(stone[0]))
    d.rectangle((64, 156, 415, 159), fill=rgba(stone[1]))
    for x0, x1 in ((0, 63), (416, 479)):
        ashlar(art, (x0, 0, x1, 511), GOLD, "side %d" % x0, 0.42, 9, 16)
    ashlar(art, (0, 448, 479, 511), GOLD, "near", 0.36, 9, 16)
    d = ImageDraw.Draw(art)
    d.rectangle((224, 448, 255, 479), fill=rgba(mix(stone[4], stone[2], 0.3)))
    return art


def main_street():
    """The paving of the main street: grey slabs crossed by red bands, 64 x 288."""
    art, d = sheet(64, 288)
    rng = random.Random("calle mayor")
    for y in range(0, 288, 16):
        for x in range(0, 64, 16):
            tone = rng.choice((196, 202, 208))
            d.rectangle((x, y, x + 15, y + 15), fill=rgba((tone, tone, tone + 6)), outline=rgba((172, 174, 184)))
    for y in range(24, 288, 48):
        d.rectangle((0, y, 63, y + 7), fill=rgba((186, 78, 70)))
        d.line((0, y + 7, 63, y + 7), fill=rgba((140, 52, 56)))
    return art


def pantheon():
    """The pantheon seen from its garden: cream stone on a grey platform with wide steps, a tall round arch in
    each arm with a rose window, turrets at the corners, a tall drum of long windows and a dome of purple
    scales under a stone crown and a cross, 160 x 240."""
    art, d = sheet(160, 240)
    foot = 232
    grey = ramp5((206, 206, 210), (120, 122, 132))
    cream = ramp5((244, 234, 206), (160, 144, 116))
    # the platform and its steps
    d.rectangle((6, 206, 153, foot), fill=rgba(grey[3]), outline=rgba(grey[0]))
    d.line((6, 210, 153, 210), fill=rgba(grey[4]))
    for i, y in enumerate(range(208, foot + 1, 6)):
        d.rectangle((56 - i * 3, y, 103 + i * 3, y + 5), fill=rgba(grey[4]), outline=rgba(grey[1]))
    # the arms
    ashlar(art, (22, 124, 137, 206), cream, "arms", 0.7, 8, 15, 0.1)
    ashlar(art, (46, 96, 113, 206), cream, "front", 0.76, 8, 15)
    d = ImageDraw.Draw(art)
    d.polygon([(44, 98), (80, 80), (115, 98)], fill=rgba(cream[3]), outline=rgba(cream[0]))
    d.line((22, 124, 46, 124), fill=rgba(cream[0]))
    d.line((113, 124, 137, 124), fill=rgba(cream[0]))
    for x0 in (22, 114):
        d.rectangle((x0, 120, x0 + 23, 124), fill=rgba(PURPLE[1]), outline=rgba(PURPLE[0]))
        d.rectangle((x0 + 7, 146, x0 + 16, 176), fill=rgba(cream[1]))
        d.pieslice((x0 + 7, 140, x0 + 16, 152), 180, 360, fill=rgba(cream[1]))
        d.rectangle((x0 + 9, 150, x0 + 14, 174), fill=rgba(GLASS[0]))
    # the great arch of the front arm, its rose window and the door
    d.pieslice((56, 108, 104, 156), 180, 360, fill=rgba(cream[1]))
    d.rectangle((56, 132, 104, 206), fill=rgba(cream[1]))
    d.arc((56, 108, 104, 156), 180, 360, fill=rgba(cream[4]), width=2)
    d.ellipse((70, 116, 90, 136), fill=rgba(GLASS[0]), outline=rgba(cream[4]))
    for a in range(0, 180, 45):
        r = math.radians(a)
        d.line((80 - math.cos(r) * 9, 126 - math.sin(r) * 9, 80 + math.cos(r) * 9, 126 + math.sin(r) * 9), fill=rgba(cream[3]))
    for wx in (66, 83):
        d.rectangle((wx, 146, wx + 10, 170), fill=rgba(GLASS[0]))
        d.pieslice((wx, 140, wx + 10, 152), 180, 360, fill=rgba(GLASS[0]))
    arch(art, 70, 90, 178, 206, cream, (58, 40, 44), PLANK)
    d = ImageDraw.Draw(art)
    d.rectangle((46, 172, 113, 174), fill=rgba(cream[2]))
    # the turrets
    for cx, top in ((24, 108), (135, 108), (48, 82), (111, 82)):
        d.rectangle((cx - 5, top + 12, cx + 5, 206), fill=rgba(cream[4]), outline=rgba(cream[1]))
        d.rectangle((cx - 6, top + 8, cx + 6, top + 12), fill=rgba(cream[3]), outline=rgba(cream[0]))
        d.rectangle((cx - 2, top + 16, cx + 2, top + 26), fill=rgba(DARK))
        d.polygon([(cx - 5, top + 8), (cx + 5, top + 8), (cx, top - 6)], fill=rgba(cream[3]), outline=rgba(cream[0]))
        d.line((cx, top - 6, cx, top - 10), fill=rgba(cream[0]))
    # the drum
    d.rectangle((56, 50, 103, 96), fill=rgba(cream[4]))
    d.rectangle((92, 50, 103, 96), fill=rgba(cream[2]))
    d.rectangle((54, 46, 105, 50), fill=rgba(cream[3]), outline=rgba(cream[0]))
    d.rectangle((54, 88, 105, 92), fill=rgba(cream[3]), outline=rgba(cream[0]))
    for wx in (61, 72, 83, 94):
        d.rectangle((wx, 58, wx + 5, 84), fill=rgba(DARK))
        d.pieslice((wx, 54, wx + 5, 62), 180, 360, fill=rgba(DARK))
    d.rectangle((56, 50, 103, 96), outline=rgba(cream[0]))
    # the dome: ribbed, a dull purple-rose
    px = art.load()
    for y in range(14, 47):
        t = (46 - y) / 32
        half = 25 * math.sqrt(max(0.0, 1 - t * t))
        for x in range(int(80 - half), int(80 + half) + 1):
            side = (x - 80) / max(1.0, half)
            rib = abs(((side * 3.5) % 1.0) - 0.5) > 0.42
            tone = PURPLE[0] if rib else (PURPLE[3] if side < -0.5 else PURPLE[2] if side < 0.2 else PURPLE[1])
            px[x, y] = rgba(mix(tone, (150, 120, 130), 0.18))
    d = ImageDraw.Draw(art)
    d.arc((55, 14, 105, 78), 180, 360, fill=rgba(PURPLE[0]))
    d.rectangle((75, 9, 85, 14), fill=rgba(cream[4]), outline=rgba(cream[0]))
    for x in (75, 78, 81, 84):
        d.line((x, 6, x, 9), fill=rgba(cream[1]))
    d.line((80, 6, 80, 0), fill=rgba(IRON))
    d.line((77, 2, 83, 2), fill=rgba(IRON))
    return under(outlined(art), lambda sh: sh.rectangle((6, foot - 2, 159, 239), fill=SHADOW))


def play_blocks():
    """The park's play sculpture: big blocks of blue, green, red and yellow piled to climb on, 48 x 50."""
    art, d = sheet(48, 50)
    for box, tone in (((2, 26, 20, 44), (62, 120, 200)), ((20, 30, 34, 44), (220, 80, 70)), ((32, 20, 46, 44), (90, 170, 90)), ((10, 10, 26, 26), (240, 200, 70)), ((24, 4, 36, 20), (220, 80, 70))):
        d.rectangle(box, fill=rgba(tone), outline=rgba(INK[:3]))
        d.line((box[0] + 2, box[1] + 2, box[2] - 2, box[1] + 2), fill=rgba(tuple(min(255, c + 40) for c in tone)))
        d.line((box[2] - 2, box[1] + 3, box[2] - 2, box[3] - 2), fill=rgba(tuple(int(c * 0.75) for c in tone)))
    return under(art, lambda sh: sh.ellipse((0, 38, 47, 49), fill=SHADOW))


def garden_wall():
    """One tile of the wall round the pantheon's garden: pale rubble under a cap of brick, 32 x 40."""
    art, d = sheet(32, 40)
    rubble(art, (0, 12, 31, 36), "tapia")
    bricks(art, (0, 8, 31, 13), (BRICK[4], BRICK[3], BRICK[1]), "tapia cap")
    d = ImageDraw.Draw(art)
    d.line((0, 8, 31, 8), fill=rgba(BRICK[0]))
    d.line((0, 36, 31, 36), fill=rgba(INK[:3]))
    return under(art, lambda sh: sh.rectangle((0, 35, 31, 39), fill=SHADOW))


PICTURES = {
    "estacion_guadalajara_7": (BUILDINGS, station), "puente_arabe_cara": (BUILDINGS, old_bridge),
    "poste_rojo": (OBJECTS, red_post), "pilar_puente": (OBJECTS, pillar), "ciervo": (OBJECTS, deer), "cierva": (OBJECTS, hind), "baranda_puente": (BUILDINGS, bridge_rail), "muflon": (OBJECTS, mouflon),
    "puerta_zoo": (OBJECTS, zoo_gate), "tope_via": (OBJECTS, buffer_stop),
    "palacio_puntas_11": (BUILDINGS, palace), "cardenal": (OBJECTS, cardinal), "fuente_plana": (OBJECTS, flat_fountain),
    "fuente_corona_3": (BUILDINGS, ring_fountain), "fuente_seta": (OBJECTS, mushroom_fountain), "alcazar_ruinas_6": (BUILDINGS, ruins),
    "concatedral_8": (BUILDINGS, cocathedral), "ayuntamiento_guadalajara_7": (BUILDINGS, city_hall), "iglesia_plaza_7": (BUILDINGS, half_church),
    "torreon_alamin_3": (BUILDINGS, alamin_tower), "puente_infantas": (BUILDINGS, princess_bridge), "abside_3": (BUILDINGS, apse),
    "templete_blanco_3": (BUILDINGS, bandstand), "puerta_bejanque_3": (BUILDINGS, old_gate), "torreon_cinco_3": (BUILDINGS, five_sided_tower),
    "tablado_3": (BUILDINGS, play_stage), "calle_mayor": (BUILDINGS, main_street),
    "panteon_5": (BUILDINGS, pantheon), "juego_bloques": (OBJECTS, play_blocks), "tapia": (OBJECTS, garden_wall), "patio_leones": (BUILDINGS, lions_court),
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
