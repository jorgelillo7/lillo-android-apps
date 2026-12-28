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


def diamonds(art, box, ramp, step=(12, 10)):
    """The palace's wall: rows of small pyramids of stone, each row set half a step from the one above."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    for row, y in enumerate(range(y0 + 3, y1 - 4, step[1])):
        for x in range(x0 + 4 + (row % 2) * step[0] // 2, x1 - 5, step[0]):
            d.polygon([(x, y + 3), (x + 3, y), (x + 6, y + 3), (x + 3, y + 6)], fill=rgba(ramp[2]))
            d.polygon([(x, y + 3), (x + 3, y), (x + 3, y + 3)], fill=rgba((255, 246, 214)))
            d.polygon([(x + 3, y + 3), (x + 6, y + 3), (x + 3, y + 6)], fill=rgba(ramp[0]))


def palace():
    """The palace of the diamond points, its front to the south: a long two-storey wall of pale golden stone
    studded with staggered points, the door well left of centre between two thick columns under a round garland
    held by two wild men, a top gallery of twin pointed windows with seven rounded balconies, and a plain cream
    wing of three storeys set forward at the left, 288 x 180."""
    art, d = sheet(288, 180)
    foot = 172
    ashlar(art, (58, 52, 283, foot), GOLD, "palace", 0.66, 8, 15, 0.08)
    diamonds(art, (60, 88, 283, foot - 6), GOLD)
    d = ImageDraw.Draw(art)
    tiles(art, [(54, 40), (286, 40), (287, 53), (56, 53)], 5)
    d = ImageDraw.Draw(art)
    # the gallery
    d.rectangle((58, 53, 283, 86), fill=rgba(GOLD[3]))
    d.line((58, 86, 283, 86), fill=rgba(GOLD[1]))
    d.line((58, 87, 283, 87), fill=rgba(GOLD[4]))
    for i in range(7):
        cx = 76 + i * 32
        d.pieslice((cx - 11, 66, cx + 11, 96), 0, 180, fill=rgba(GOLD[2]), outline=rgba(GOLD[0]))
        d.rectangle((cx - 11, 60, cx + 11, 81), fill=rgba(GOLD[4]), outline=rgba(GOLD[1]))
        for wx in (cx - 8, cx + 1):
            pointed(d, wx, wx + 7, 62, 79, DARK)
        d.line((cx - 12, 59, cx + 12, 59), fill=rgba(GOLD[0]))
        for bx in range(cx - 10, cx + 11, 4):
            d.line((bx, 81, bx, 85), fill=rgba(GOLD[1]))
        if i < 6:
            for wx in (cx + 13, cx + 19):
                pointed(d, wx, wx + 5, 64, 79, DARK)
    # windows of the main floor
    for wx in (150, 196, 246):
        d.rectangle((wx - 2, 98, wx + 14, 124), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
        d.rectangle((wx + 1, 101, wx + 11, 121), fill=rgba(GLASS[0]))
        d.rectangle((wx + 1, 101, wx + 5, 110), fill=rgba(GLASS[1]))
        d.rectangle((wx - 3, 124, wx + 15, 126), fill=rgba(GOLD[1]))
    for wx in (170, 222, 264):
        d.rectangle((wx, 142, wx + 9, 154), fill=rgba(DARK), outline=rgba(GOLD[0]))
    # the door: tile 3 of 9
    cx = 112
    d.rectangle((cx - 22, 92, cx + 22, foot), fill=rgba(GOLD[4]), outline=rgba(GOLD[1]))
    d.ellipse((cx - 11, 95, cx + 11, 117), fill=rgba(GOLD[3]), outline=rgba(GOLD[0]))
    d.ellipse((cx - 8, 98, cx + 8, 114), outline=rgba((120, 150, 90)))
    d.polygon([(cx - 4, 101), (cx + 4, 101), (cx + 4, 108), (cx, 112), (cx - 4, 108)], fill=rgba((178, 60, 56)), outline=rgba(INK[:3]))
    for side in (-1, 1):
        fx = cx + side * 16
        d.rectangle((fx - 2, 102, fx + 2, 114), fill=rgba((132, 96, 64)))
        d.ellipse((fx - 2, 98, fx + 2, 102), fill=rgba((222, 180, 140)))
        d.line((fx, 106, fx - side * 5, 104), fill=rgba((132, 96, 64)))
        d.rectangle((cx + side * 19 - 4, 120, cx + side * 19 + 4, foot), fill=rgba(GOLD[3]), outline=rgba(GOLD[0]))
        for y in range(124, foot, 6):
            d.line((cx + side * 19 - 3, y, cx + side * 19 + 3, y - 2), fill=rgba(GOLD[1]))
        d.rectangle((cx + side * 19 - 5, 117, cx + side * 19 + 5, 120), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
    pointed(d, cx - 13, cx + 13, 122, foot, (64, 44, 40), GOLD[0])
    pointed(d, cx - 10, cx + 10, 128, foot, PLANK[1])
    d.line((cx, 130, cx, foot), fill=rgba(PLANK[0]))
    # the wing set forward
    d.rectangle((2, 30, 58, foot + 4), fill=rgba(IVORY[3]))
    speckle(art, (2, 30, 58, foot + 4), [IVORY[2], IVORY[4]], 0.04, "wing")
    tiles(art, [(0, 20), (60, 20), (62, 32), (0, 32)], 9)
    d = ImageDraw.Draw(art)
    d.line((58, 32, 58, foot + 4), fill=rgba(IVORY[1]))
    for wy in (44, 86, 128):
        for wx in (10, 34):
            d.rectangle((wx - 1, wy - 1, wx + 13, wy + 25), fill=rgba(IVORY[4]), outline=rgba(IVORY[1]))
            d.rectangle((wx + 1, wy + 1, wx + 11, wy + 23), fill=rgba(GLASS[0]))
            d.rectangle((wx + 1, wy + 1, wx + 5, wy + 10), fill=rgba(GLASS[1]))
    d.rectangle((2, foot, 58, foot + 4), fill=rgba(IVORY[1]))
    d.rectangle((58, foot - 2, 283, foot), fill=rgba(GOLD[1]))
    return under(outlined(art), lambda sh: sh.rectangle((2, foot, 287, 179), fill=SHADOW))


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
    """The brick church: a low wide porch with a tiled lean-to on thin stone columns, pointed horseshoe arches
    behind it, a brick gable with a round window, and at the right the tower with two bell arches a side and a
    dark slate spire of two stages, 256 x 224."""
    art, d = sheet(256, 224)
    foot = 216
    bricks(art, (14, 96, 196, foot), (BRICK[4], BRICK[3], BRICK[1]), "nave")
    d = ImageDraw.Draw(art)
    d.polygon([(14, 96), (104, 44), (196, 96)], fill=rgba(BRICK[3]), outline=rgba(BRICK[0]))
    for y in range(52, 96, 5):
        half = (y - 44) * 91 / 52
        d.line((104 - half + 2, y, 104 + half - 2, y), fill=rgba(BRICK[2]))
    d.ellipse((92, 64, 116, 88), fill=rgba(PALE_STONE[3]), outline=rgba(BRICK[0]))
    d.ellipse((96, 68, 112, 84), fill=rgba(GLASS[0]))
    d.line((104, 68, 104, 84), fill=rgba(PALE_STONE[3]))
    d.line((96, 76, 112, 76), fill=rgba(PALE_STONE[3]))
    d.line((104, 44, 104, 34), fill=rgba(IRON))
    d.line((100, 38, 108, 38), fill=rgba(IRON))
    for wx in (40, 156):
        pointed(d, wx, wx + 12, 104, 134, GLASS[0], BRICK[0])
    # the doors behind the porch: pointed horseshoe arches
    for cx in (52, 104, 156):
        d.ellipse((cx - 15, 160, cx + 15, 194), fill=rgba(PALE_STONE[4]), outline=rgba(BRICK[0]))
        pointed(d, cx - 11, cx + 11, 162, foot, (58, 40, 44))
        d.ellipse((cx - 12, 168, cx + 12, 192), fill=rgba((58, 40, 44)))
        d.rectangle((cx - 9, 186, cx + 9, foot), fill=rgba(PLANK[1]))
        d.line((cx, 186, cx, foot), fill=rgba(PLANK[0]))
    # the porch
    tiles(art, [(8, 140), (202, 140), (210, 160), (0, 160)], 21)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 160, 210, 164), fill=rgba(PALE_STONE[2]), outline=rgba(PALE_STONE[0]))
    for x in range(4, 210, 26):
        d.rectangle((x, 164, x + 3, foot), fill=rgba(PALE_STONE[4]))
        d.line((x + 3, 164, x + 3, foot), fill=rgba(PALE_STONE[1]))
        d.rectangle((x - 1, foot - 3, x + 4, foot), fill=rgba(PALE_STONE[2]))
    # the tower
    bricks(art, (200, 70, 250, foot), (BRICK[4], BRICK[3], BRICK[1]), "tower")
    d = ImageDraw.Draw(art)
    d.rectangle((240, 70, 250, foot), fill=rgba(BRICK[1] + (70,)))
    for y in (110, 150):
        d.rectangle((198, y, 252, y + 2), fill=rgba(PALE_STONE[3]))
    for cx in (214, 236):
        d.rectangle((cx - 7, 82, cx + 7, 104), fill=rgba(DARK))
        d.pieslice((cx - 7, 74, cx + 7, 90), 180, 360, fill=rgba(DARK))
        bell(d, cx, 90)
    d.rectangle((222, 170, 228, 186), fill=rgba(DARK))
    d.polygon([(196, 70), (254, 70), (240, 50), (210, 50)], fill=rgba(SLATE[1]), outline=rgba(SLATE[0]))
    d.polygon([(210, 50), (225, 46), (225, 70), (196, 70)], fill=rgba(SLATE[2]))
    d.rectangle((212, 42, 238, 50), fill=rgba(SLATE[0]))
    d.polygon([(210, 42), (240, 42), (225, 6)], fill=rgba(SLATE[1]), outline=rgba(SLATE[0]))
    d.polygon([(210, 42), (225, 42), (225, 6)], fill=rgba(SLATE[2]))
    d.line((225, 6, 225, 0), fill=rgba(IRON))
    d.line((222, 2, 228, 2), fill=rgba(IRON))
    return under(outlined(art), lambda sh: sh.rectangle((2, foot - 2, 255, 223), fill=SHADOW))


def city_hall():
    """The town hall: two ivory storeys with grey trim over an arcade of round arches, a long balcony, a curved
    gable, and at one corner a square clock tower that ends in an open iron frame with a bell, 224 x 192."""
    art, d = sheet(224, 192)
    foot = 184
    grey = ramp5((200, 200, 206), (110, 112, 124))
    d.rectangle((6, 78, 178, foot), fill=rgba(IVORY[4]))
    speckle(art, (6, 78, 178, foot), [IVORY[3], (255, 250, 236)], 0.04, "hall")
    tiles(art, [(2, 68), (182, 68), (184, 80), (0, 80)], 3)
    d = ImageDraw.Draw(art)
    d.pieslice((66, 40, 118, 100), 180, 360, fill=rgba(IVORY[4]), outline=rgba(grey[1]))
    d.rectangle((66, 68, 118, 80), fill=rgba(IVORY[4]))
    d.polygon([(82, 62), (102, 62), (102, 70), (92, 76), (82, 70)], fill=rgba((178, 60, 56)), outline=rgba(grey[0]))
    d.rectangle((6, 80, 178, 83), fill=rgba(grey[3]))
    for x in (16, 44, 84, 124, 152):
        d.rectangle((x - 1, 90, x + 13, 118), fill=rgba(grey[4]), outline=rgba(grey[1]))
        d.rectangle((x + 1, 92, x + 11, 118), fill=rgba(GLASS[0]))
        d.rectangle((x + 1, 92, x + 5, 104), fill=rgba(GLASS[1]))
    d.rectangle((4, 120, 180, 123), fill=rgba(grey[3]), outline=rgba(grey[0]))
    for x in range(6, 180, 4):
        d.line((x, 110, x, 120), fill=rgba(IRON))
    d.line((4, 110, 180, 110), fill=rgba(IRON))
    for x in range(10, 170, 34):
        arch(art, x, x + 28, 134, foot, grey, (60, 50, 62))
    d = ImageDraw.Draw(art)
    d.rectangle((84, 152, 102, foot), fill=rgba(PLANK[1]))
    d.line((93, 152, 93, foot), fill=rgba(PLANK[0]))
    for x in (8, 42, 76, 110, 144, 176):
        d.rectangle((x - 2, 130, x + 2, foot), fill=rgba(grey[4]))
        d.line((x + 2, 130, x + 2, foot), fill=rgba(grey[1]))
    # the clock tower
    d.rectangle((180, 40, 218, foot), fill=rgba(IVORY[4]))
    d.rectangle((210, 40, 218, foot), fill=rgba(IVORY[2]))
    for y in (40, 78, 122):
        d.rectangle((178, y, 220, y + 3), fill=rgba(grey[3]), outline=rgba(grey[1]))
    d.ellipse((188, 48, 210, 70), fill=rgba((250, 248, 240)), outline=rgba(INK[:3]))
    d.line((199, 59, 199, 51), fill=rgba(INK[:3]))
    d.line((199, 59, 205, 61), fill=rgba(INK[:3]))
    d.rectangle((194, 92, 204, 114), fill=rgba(GLASS[0]), outline=rgba(grey[1]))
    arch(art, 186, 212, 140, foot, grey, (60, 50, 62))
    d = ImageDraw.Draw(art)
    for x in (184, 214):
        d.line((x, 40, 199, 8), fill=rgba(IRON))
        d.line((x, 40, x, 26), fill=rgba(IRON))
    d.line((184, 26, 214, 26), fill=rgba(IRON))
    d.arc((186, 12, 212, 40), 180, 360, fill=rgba(IRON))
    bell(d, 199, 30, 5)
    d.line((199, 8, 199, 2), fill=rgba(IRON))
    return under(outlined(art), lambda sh: sh.rectangle((4, foot - 2, 223, 191), fill=SHADOW))


def half_church():
    """The church of the square: a flat front of pale golden ashlar between two massive buttresses, each with a
    small belfry under a tiled cap, one huge round arch sunk into it with the door inside, a round window, 224 x 204."""
    art, d = sheet(224, 204)
    foot = 196
    ashlar(art, (34, 56, 190, foot), GOLD, "front", 0.68, 8, 16, 0.06)
    d = ImageDraw.Draw(art)
    d.polygon([(30, 56), (112, 34), (194, 56)], fill=rgba(GOLD[3]), outline=rgba(GOLD[0]))
    d.line((112, 34, 112, 24), fill=rgba(IRON))
    d.line((108, 28, 116, 28), fill=rgba(IRON))
    # the great arch
    d.pieslice((70, 72, 154, 156), 180, 360, fill=rgba(GOLD[0]))
    d.rectangle((70, 114, 154, foot), fill=rgba(GOLD[0]))
    d.pieslice((76, 78, 148, 150), 180, 360, fill=rgba(GOLD[1]))
    d.rectangle((76, 114, 148, foot), fill=rgba(GOLD[1]))
    d.arc((70, 72, 154, 156), 180, 360, fill=rgba(GOLD[4]), width=2)
    d.ellipse((102, 92, 122, 112), fill=rgba(GLASS[0]), outline=rgba(GOLD[4]))
    arch(art, 96, 128, 146, foot, GOLD, (58, 40, 44), PLANK)
    d = ImageDraw.Draw(art)
    for x0 in (18, 172):
        ashlar(art, (x0, 44, x0 + 34, foot), GOLD, "buttress %d" % x0, 0.74, 8, 14)
        d = ImageDraw.Draw(art)
        d.line((x0 + 34, 44, x0 + 34, foot), fill=rgba(GOLD[0]))
        d.line((x0, 44, x0, foot), fill=rgba(GOLD[4]))
        d.rectangle((x0 + 6, 20, x0 + 28, 44), fill=rgba(GOLD[3]), outline=rgba(GOLD[0]))
        d.rectangle((x0 + 12, 26, x0 + 22, 44), fill=rgba(DARK))
        d.pieslice((x0 + 12, 21, x0 + 22, 31), 180, 360, fill=rgba(DARK))
        bell(d, x0 + 17, 32)
        tiles(art, [(x0 + 17, 6), (x0 + 18, 6), (x0 + 32, 21), (x0 + 2, 21)], x0)
        d = ImageDraw.Draw(art)
    return under(outlined(art), lambda sh: sh.rectangle((16, foot - 2, 211, 203), fill=SHADOW))


def alamin_tower():
    """The tower of the old wall: plain, square, of pale rubble with corners of dressed stone, a flat top with a
    thin rail and two stone box-balconies, 96 x 152."""
    art, d = sheet(96, 152)
    foot = 146
    rubble(art, (22, 22, 74, foot), "alamin")
    d = ImageDraw.Draw(art)
    for y in range(22, foot, 10):
        for x0, wide in ((22, 9 if (y // 10) % 2 else 6), (74 - (9 if (y // 10) % 2 == 0 else 6), 9)):
            d.rectangle((x0, y, min(74, x0 + wide), y + 9), fill=rgba(IVORY[3]), outline=rgba(IVORY[1]))
    d.rectangle((64, 22, 74, foot), fill=rgba(RUBBLE[0] + (60,)))
    d.rectangle((20, 18, 76, 22), fill=rgba(IVORY[4]), outline=rgba(IVORY[0]))
    d.line((22, 10, 74, 10), fill=rgba(IRON))
    for x in range(22, 75, 6):
        d.line((x, 10, x, 18), fill=rgba(IRON))
    for bx, by in ((30, 52), (54, 92)):
        d.rectangle((bx, by, bx + 14, by + 12), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
        d.rectangle((bx + 3, by - 14, bx + 11, by), fill=rgba(DARK))
        d.rectangle((bx - 1, by + 12, bx + 15, by + 15), fill=rgba(IVORY[1]))
    arch(art, 40, 56, 122, foot, IVORY, DARK, PLANK)
    return under(outlined(art), lambda sh: sh.rectangle((20, foot - 2, 84, 151), fill=SHADOW))


def princess_bridge():
    """The little bridge by the tower: thick, low, of rubble, with one small round arch ringed in brick, a
    stream under it, 192 x 72."""
    art, d = sheet(192, 72)
    rubble(art, (0, 14, 191, 60), "infantas")
    d = ImageDraw.Draw(art)
    d.rectangle((0, 8, 191, 14), fill=rgba(IVORY[3]), outline=rgba(IVORY[0]))
    for x in range(0, 192, 14):
        d.line((x, 8, x, 14), fill=rgba(IVORY[1]))
    d.pieslice((70, 24, 122, 76), 180, 360, fill=rgba(BRICK[2]), outline=rgba(BRICK[0]))
    d.rectangle((70, 50, 122, 60), fill=rgba(BRICK[2]))
    for a in range(180, 361, 15):
        r = math.radians(a)
        d.line((96 + math.cos(r) * 20, 50 + math.sin(r) * 20, 96 + math.cos(r) * 26, 50 + math.sin(r) * 26), fill=rgba(BRICK[0]))
    d.pieslice((76, 30, 116, 70), 180, 360, fill=rgba((44, 52, 70)))
    d.rectangle((76, 50, 116, 71), fill=rgba((80, 130, 168)))
    for y in (56, 62, 68):
        d.line((82 + y % 5, y, 92 + y % 5, y), fill=rgba((190, 226, 240)))
    return under(art, lambda sh: sh.rectangle((0, 58, 191, 64), fill=SHADOW))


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
    """The park's bandstand: eight sides of white wrought iron on a plinth of red brick, thin columns, a railing
    and a low pointed roof, 96 x 124."""
    art, d = sheet(96, 124)
    foot = 116
    bricks(art, (10, 92, 86, foot), (BRICK[4], (190, 84, 70), (128, 50, 52)), "plinth")
    d = ImageDraw.Draw(art)
    d.rectangle((8, 88, 88, 92), fill=rgba(PALE_STONE[4]), outline=rgba(PALE_STONE[0]))
    d.rectangle((40, 96, 56, foot), fill=rgba(PALE_STONE[3]))
    for y in range(100, foot, 5):
        d.line((40, y, 56, y), fill=rgba(PALE_STONE[1]))
    white, shade = (250, 250, 250), (170, 176, 190)
    d.rectangle((12, 42, 84, 88), fill=rgba((70, 80, 100) + (60,)))
    for x in (12, 30, 48, 66, 84):
        d.rectangle((x - 1, 40, x + 1, 88), fill=rgba(white))
        d.line((x + 1, 40, x + 1, 88), fill=rgba(shade))
    d.rectangle((10, 74, 86, 76), fill=rgba(white))
    for x in range(12, 86, 4):
        d.line((x, 76, x, 88), fill=rgba(white))
    for x in (12, 30, 48, 66):
        d.arc((x, 36, x + 18, 52), 180, 360, fill=rgba(white))
    d.polygon([(4, 40), (92, 40), (70, 22), (26, 22)], fill=rgba((206, 212, 222)), outline=rgba(shade))
    d.polygon([(26, 22), (70, 22), (48, 8)], fill=rgba((230, 234, 240)), outline=rgba(shade))
    d.line((48, 40, 48, 8), fill=rgba(shade))
    d.line((26, 22, 14, 40), fill=rgba(shade))
    d.line((70, 22, 82, 40), fill=rgba(shade))
    for x in range(6, 92, 5):
        d.line((x, 40, x + 2, 44), fill=rgba(white))
    d.line((48, 8, 48, 1), fill=rgba(shade))
    d.ellipse((46, 0, 50, 4), fill=rgba(white))
    return under(outlined(art), lambda sh: sh.rectangle((8, foot - 2, 92, 123), fill=SHADOW))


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
    """The palace courtyard seen from inside, the room's whole picture: two storeys of galleries on twisted
    columns along the far side, a lion carved over each column, a paved floor of pale stone, 480 x 512."""
    art, d = sheet(480, 512)
    d.rectangle((0, 0, 479, 511), fill=rgba((54, 44, 52)))
    floor = (64, 160, 415, 447)
    rng = random.Random("court")
    for y in range(floor[1], floor[3] + 1, 16):
        for x in range(floor[0], floor[2] + 1, 16):
            tone = rng.choice((0.0, 0.04, 0.08))
            d.rectangle((x, y, x + 15, y + 15), fill=rgba(mix(GOLD[4], GOLD[2], 0.25 + tone)), outline=rgba(mix(GOLD[3], GOLD[1], 0.3)))
    d.rectangle((64, 30, 415, 159), fill=rgba(GOLD[3]))
    for storey, (top, high) in enumerate(((34, 58), (94, 66))):
        d.rectangle((64, top + high - 6, 415, top + high), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
        for i in range(7):
            x0 = 70 + i * 49
            d.rectangle((x0 + 4, top + 22, x0 + 45, top + high - 7), fill=rgba((66, 50, 58)))
            d.pieslice((x0 + 4, top + 6, x0 + 45, top + 40), 180, 360, fill=rgba((66, 50, 58)))
            d.arc((x0 + 4, top + 6, x0 + 45, top + 40), 180, 360, fill=rgba(GOLD[4]), width=2)
            if storey == 0:
                for bx in range(x0 + 6, x0 + 45, 5):
                    d.line((bx, top + high - 22, bx, top + high - 7), fill=rgba(GOLD[2]))
                d.line((x0 + 4, top + high - 22, x0 + 45, top + high - 22), fill=rgba(GOLD[4]))
        for i in range(8):
            x = 68 + i * 49
            d.rectangle((x, top + 20, x + 7, top + high - 7), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
            for y in range(top + 24, top + high - 8, 5):
                d.line((x + 1, y + 3, x + 6, y), fill=rgba(GOLD[1]))
            d.rectangle((x - 2, top + 16, x + 9, top + 20), fill=rgba(GOLD[4]), outline=rgba(GOLD[0]))
            lx, ly = x + 3, top + 8
            d.ellipse((lx - 9, ly, lx + 3, ly + 7), fill=rgba(GOLD[2]))
            d.ellipse((lx + 1, ly - 3, lx + 9, ly + 5), fill=rgba(GOLD[1]))
            d.ellipse((lx + 3, ly - 1, lx + 8, ly + 4), fill=rgba(GOLD[4]))
            d.arc((lx - 14, ly - 5, lx - 6, ly + 4), 90, 300, fill=rgba(GOLD[1]))
    d.rectangle((64, 156, 415, 159), fill=rgba(GOLD[1]))
    for x0, x1 in ((0, 63), (416, 479)):
        ashlar(art, (x0, 0, x1, 511), GOLD, "side %d" % x0, 0.42, 9, 16)
    ashlar(art, (0, 448, 479, 511), GOLD, "near", 0.36, 9, 16)
    d = ImageDraw.Draw(art)
    d.rectangle((224, 448, 255, 479), fill=rgba(mix(GOLD[4], GOLD[2], 0.3)))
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


PICTURES = {
    "estacion_guadalajara_7": (BUILDINGS, station), "puente_arabe_cara": (BUILDINGS, old_bridge),
    "poste_rojo": (OBJECTS, red_post), "pilar_puente": (OBJECTS, pillar), "ciervo": (OBJECTS, deer), "cierva": (OBJECTS, hind), "baranda_puente": (BUILDINGS, bridge_rail), "muflon": (OBJECTS, mouflon),
    "puerta_zoo": (OBJECTS, zoo_gate), "tope_via": (OBJECTS, buffer_stop),
    "palacio_puntas_9": (BUILDINGS, palace), "cardenal": (OBJECTS, cardinal), "fuente_plana": (OBJECTS, flat_fountain),
    "fuente_corona_3": (BUILDINGS, ring_fountain), "fuente_seta": (OBJECTS, mushroom_fountain), "alcazar_ruinas_6": (BUILDINGS, ruins),
    "concatedral_8": (BUILDINGS, cocathedral), "ayuntamiento_guadalajara_7": (BUILDINGS, city_hall), "iglesia_plaza_7": (BUILDINGS, half_church),
    "torreon_alamin_3": (BUILDINGS, alamin_tower), "puente_infantas": (BUILDINGS, princess_bridge), "abside_3": (BUILDINGS, apse),
    "templete_blanco_3": (BUILDINGS, bandstand), "puerta_bejanque_3": (BUILDINGS, old_gate), "torreon_cinco_3": (BUILDINGS, five_sided_tower),
    "tablado_3": (BUILDINGS, play_stage), "calle_mayor": (BUILDINGS, main_street), "patio_leones": (BUILDINGS, lions_court),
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
