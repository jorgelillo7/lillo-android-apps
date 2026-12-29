"""The pictures of Azuqueca de Henares and its bird ponds, drawn by code: the church with its porch of five arches
and its palm, the town hall, the church that was moved stone by stone and the stone ball before it, the hermitage,
the station, the glassworks with its chimneys, the pencils of the park, the float of the fiestas, the round tanks of the plant, the islets and birds of the ponds, the footbridge over the railway, the play ship of the park of the north, the wake in the wheat and the back seen once over the reeds.

  python3 engine/lillomon/tools/generate_azuqueca.py [name ...]   (no names: all)

Nothing carries a name or a board. Nothing is read from outside the repo and the noise is seeded.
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

HONEY = ramp5((238, 196, 140), (150, 100, 62))
CREAM = ramp5((252, 242, 214), (170, 146, 112))
OCHRE = ramp5((240, 196, 96), (156, 108, 44))
WHITE = ramp5((250, 248, 240), (150, 150, 160))
GLASS = ((44, 52, 74), (70, 86, 112), (120, 146, 170))
RED_BAND = ((214, 70, 60), (170, 44, 48), (118, 30, 44))
GREEN = ((122, 168, 84), (78, 128, 64), (46, 88, 56))
CONCRETE = ramp5((226, 224, 214), (118, 116, 118))


def stork(d, x, y):
    """A nest of sticks with a stork standing on it, its foot at (x, y)."""
    d.ellipse((x - 9, y - 5, x + 9, y + 1), fill=rgba((112, 84, 60)), outline=rgba(INK[:3]))
    d.line((x - 7, y - 3, x + 6, y - 2), fill=rgba((160, 126, 88)))
    d.line((x, y - 5, x, y - 11), fill=rgba((214, 70, 60)))
    d.ellipse((x - 3, y - 17, x + 4, y - 9), fill=rgba((248, 246, 240)), outline=rgba(INK[:3]))
    d.rectangle((x + 1, y - 13, x + 4, y - 10), fill=rgba((40, 40, 52)))
    d.line((x - 2, y - 17, x - 3, y - 21), fill=rgba((248, 246, 240)))
    d.line((x - 3, y - 21, x - 7, y - 20), fill=rgba((214, 70, 60)))


def church():
    """San Miguel: a square tower of brick with panels of rubble, two bell arches a face and a stork on its low cap;
    a body of rubble in brick frames under tiles; and along its side a porch of five round arches on slim pale columns
    standing on a plinth, the wall over them cream, 224 x 250."""
    art, d = sheet(224, 250)
    # the body
    bricks(art, (62, 96, 216, 242), OLD_BRICK, "body", 3, 7)
    for i, x in enumerate(range(70, 206, 36)):
        rubble(art, (x, 106, x + 26, 150), "panel %d" % i)
    tiles(art, [(74, 66), (204, 66), (220, 98), (58, 98)], 4)
    d = ImageDraw.Draw(art)
    d.line((74, 65, 204, 65), fill=rgba((248, 190, 148)))
    eaves(art, 58, 220, 98, PALE_STONE)
    # the tower
    bricks(art, (10, 40, 58, 242), OLD_BRICK, "tower", 3, 7)
    for i, y in enumerate((104, 150, 196)):
        rubble(art, (16, y, 52, y + 34), "tower panel %d" % i)
    d = ImageDraw.Draw(art)
    band(d, 8, 60, 94, PALE_STONE, 3)
    for x in (16, 36):
        arch(art, x, x + 14, 52, 88, [OLD_BRICK[2], OLD_BRICK[2], OLD_BRICK[1], OLD_BRICK[1], OLD_BRICK[0]])
        bell(ImageDraw.Draw(art), x + 7, 64)
    d = ImageDraw.Draw(art)
    band(d, 6, 62, 38, PALE_STONE, 3)
    tiles(art, [(30, 20), (38, 20), (64, 38), (4, 38)], 2)
    d = ImageDraw.Draw(art)
    stork(d, 34, 20)
    # the porch
    d.rectangle((70, 158, 218, 186), fill=rgba(CREAM[3]))
    speckle(art, (70, 158, 218, 186), [CREAM[2], CREAM[4]], 0.05, "porch wall")
    tiles(art, [(72, 142), (216, 142), (222, 160), (66, 160)], 6)
    d = ImageDraw.Draw(art)
    d.line((72, 141, 216, 141), fill=rgba((248, 190, 148)))
    d.rectangle((70, 186, 218, 236), fill=rgba((58, 46, 58)))
    for i in range(5):
        x = 72 + i * 29
        d.pieslice((x, 176, x + 28, 204), 180, 360, fill=rgba((58, 46, 58)))
        d.arc((x, 176, x + 28, 204), 180, 360, fill=rgba(PALE_STONE[1]), width=1)
        d.rectangle((x, 176, x + 28, 177), fill=rgba(CREAM[3]))
    d.rectangle((70, 176, 218, 189), fill=rgba(CREAM[3]))
    for i in range(5):
        x = 72 + i * 29
        d.pieslice((x + 2, 178, x + 26, 202), 180, 360, fill=rgba((58, 46, 58)), outline=rgba(PALE_STONE[1]))
    for i in range(6):
        x = 71 + i * 29
        d.rectangle((x - 1, 190, x + 2, 228), fill=rgba(PALE_STONE[4]))
        d.line((x + 2, 190, x + 2, 228), fill=rgba(PALE_STONE[1]))
        d.rectangle((x - 3, 188, x + 4, 190), fill=rgba(PALE_STONE[3]))
    d.rectangle((66, 228, 220, 238), fill=rgba(PALE_STONE[3]))
    d.line((66, 228, 220, 228), fill=rgba(PALE_STONE[4]))
    d.line((66, 238, 220, 238), fill=rgba(PALE_STONE[1]))
    d.rectangle((134, 204, 152, 236), fill=rgba(PLANK[1]))
    d.line((143, 204, 143, 236), fill=rgba(PLANK[2]))
    d.rectangle((130, 228, 156, 240), fill=rgba(PALE_STONE[4]))
    d.line((130, 234, 156, 234), fill=rgba(PALE_STONE[1]))
    ashlar(art, (6, 238, 220, 244), PALE_STONE, "footing", 0.6, 5, 16, 0.15)
    return under(outlined(art), lambda sh: sh.rectangle((4, 241, 223, 249), fill=SHADOW))


def town_hall():
    """The town hall: two floors of red brick, round brick arches below with a wide one at the left, a long white
    balcony with a dark rail and pots, and over the door a curved white gable with ball finials that carries a dark
    square clock lantern under a pointed roof, 224 x 196."""
    art, d = sheet(224, 196)
    bricks(art, (6, 70, 218, 186), WARM_BRICK, "hall", 3, 7)
    tiles(art, [(12, 52), (212, 52), (222, 72), (2, 72)], 9)
    d = ImageDraw.Draw(art)
    d.line((12, 51, 212, 51), fill=rgba((248, 190, 148)))
    eaves(art, 2, 222, 72, PALE_STONE)
    # the upper floor
    for x in (20, 54, 88, 126, 160, 194):
        d.rectangle((x - 1, 82, x + 13, 112), fill=rgba(WHITE[4]))
        d.rectangle((x, 83, x + 12, 111), fill=rgba(GLASS[0]))
        d.rectangle((x, 83, x + 5, 96), fill=rgba(GLASS[1]))
        d.line((x + 6, 83, x + 6, 111), fill=rgba(WHITE[3]))
    d.rectangle((10, 114, 214, 119), fill=rgba(WHITE[4]))
    d.line((10, 119, 214, 119), fill=rgba(WHITE[1]))
    d.line((10, 104, 214, 104), fill=rgba(INK[:3]))
    for x in range(12, 214, 5):
        d.line((x, 104, x, 114), fill=rgba((60, 58, 70)))
    for x in (34, 70, 146, 182):
        d.rectangle((x, 108, x + 6, 113), fill=rgba((176, 96, 70)))
        d.ellipse((x - 1, 101, x + 7, 109), fill=rgba(GREEN[1]))
        d.point((x + 2, 103), fill=rgba((236, 96, 120)))
    # the ground floor
    brick_ring = [WARM_BRICK[2], WARM_BRICK[2], WARM_BRICK[1], WARM_BRICK[1], WARM_BRICK[0]]
    arch(art, 14, 52, 132, 185, brick_ring, (52, 42, 52))
    for i, x in enumerate((66, 98, 130, 162, 192)):
        arch(art, x, x + 22, 140, 185, brick_ring, (52, 42, 52), PLANK if i == 1 else None)
        if i != 1:
            d = ImageDraw.Draw(art)
            d.rectangle((x + 5, 156, x + 17, 178), fill=rgba(GLASS[0]))
            d.rectangle((x + 5, 156, x + 10, 166), fill=rgba(GLASS[1]))
    # the gable and the lantern
    d = ImageDraw.Draw(art)
    d.pieslice((84, 34, 140, 96), 180, 360, fill=rgba(WHITE[4]), outline=rgba(WHITE[1]))
    d.rectangle((84, 64, 140, 76), fill=rgba(WHITE[4]))
    d.line((84, 76, 140, 76), fill=rgba(WHITE[1]))
    d.rectangle((94, 62, 130, 68), fill=rgba(WHITE[2]))
    for x in (84, 140):
        d.ellipse((x - 4, 56, x + 4, 64), fill=rgba(WHITE[4]), outline=rgba(WHITE[0]))
    d.rectangle((100, 12, 124, 36), fill=rgba((64, 62, 78)), outline=rgba(INK[:3]))
    d.ellipse((105, 16, 119, 30), fill=rgba((248, 246, 236)), outline=rgba(INK[:3]))
    d.line((112, 23, 112, 18), fill=rgba(INK[:3]))
    d.line((112, 23, 116, 24), fill=rgba(INK[:3]))
    d.polygon([(112, 0), (128, 12), (96, 12)], fill=rgba((84, 82, 100)), outline=rgba(INK[:3]))
    ashlar(art, (4, 184, 220, 190), PALE_STONE, "hall footing", 0.6, 5, 16, 0.15)
    return under(outlined(art), lambda sh: sh.rectangle((4, 187, 223, 195), fill=SHADOW))


def moved_church():
    """The church that was brought from a drowned village: honey rubble stone with pale corners, a belfry wall
    with two bell arches under a little gable and no tower, and low tiled volumes stepping down behind it,
    160 x 150."""
    art, d = sheet(160, 150)
    ashlar(art, (58, 74, 152, 140), HONEY, "nave", 0.62, 6, 10, 0.12)
    tiles(art, [(66, 54), (146, 54), (158, 76), (54, 76)], 3)
    ashlar(art, (112, 96, 156, 140), HONEY, "apse", 0.5, 6, 10)
    tiles(art, [(116, 82), (152, 82), (160, 98), (108, 98)], 5)
    d = ImageDraw.Draw(art)
    window(d, 84, 96, 6, 12, PALE_STONE, "round")
    # the belfry wall
    ashlar(art, (8, 30, 60, 140), HONEY, "belfry", 0.78, 6, 10, 0.08)
    px = art.load()
    for x in range(8, 61):
        edge = 30 + round(abs(x - 34) * 0.55)
        for y in range(26, edge):
            px[x, y] = CLEAR
        px[x, edge] = rgba(PALE_STONE[4])
    d = ImageDraw.Draw(art)
    for x in (8, 56):
        for y in range(46, 140, 12):
            d.rectangle((x, y, x + 4, y + 6), fill=rgba(PALE_STONE[4]))
    for x in (16, 36):
        arch(art, x, x + 12, 50, 78, PALE_STONE)
        bell(ImageDraw.Draw(art), x + 6, 60)
    d = ImageDraw.Draw(art)
    band(d, 6, 62, 84, PALE_STONE, 3)
    d.line((34, 30, 34, 20), fill=rgba(INK[:3]))
    d.line((30, 24, 38, 24), fill=rgba(INK[:3]))
    arch(art, 24, 44, 104, 139, PALE_STONE, (52, 42, 52), PLANK)
    ashlar(art, (4, 138, 156, 144), PALE_STONE, "teresa footing", 0.6, 5, 14, 0.15)
    return under(outlined(art), lambda sh: sh.rectangle((4, 141, 159, 149), fill=SHADOW))


def hermitage():
    """The hermitage of the park: a cube of brick with panels of cream plaster, a four-sided tiled roof, a small
    white lantern with a bell on top, and a dark wooden porch on stone feet, 96 x 124."""
    art, d = sheet(96, 124)
    bricks(art, (10, 54, 86, 100), OLD_BRICK, "cube", 3, 7)
    for x in (16, 58):
        d.rectangle((x, 62, x + 22, 92), fill=rgba(CREAM[3]))
        d.line((x, 92, x + 22, 92), fill=rgba(CREAM[1]))
    tiles(art, [(40, 28), (56, 28), (92, 56), (4, 56)], 7)
    d = ImageDraw.Draw(art)
    d.rectangle((42, 12, 54, 28), fill=rgba(WHITE[4]), outline=rgba(WHITE[0]))
    d.rectangle((46, 16, 50, 24), fill=rgba(DARK))
    bell(d, 48, 19, 2)
    d.polygon([(48, 4), (58, 12), (38, 12)], fill=rgba((176, 78, 62)), outline=rgba(INK[:3]))
    # the porch
    d.polygon([(6, 84), (90, 84), (94, 96), (2, 96)], fill=rgba(PLANK[2]))
    d.line((6, 84, 90, 84), fill=rgba(PLANK[0]))
    for x in (8, 34, 60, 86):
        d.rectangle((x - 1, 96, x + 1, 112), fill=rgba(PLANK[1]))
        d.rectangle((x - 2, 110, x + 2, 114), fill=rgba(PALE_STONE[3]))
    d.rectangle((38, 96, 58, 112), fill=rgba(PLANK[1]))
    d.line((48, 96, 48, 112), fill=rgba(PLANK[2]))
    for x in range(10, 86, 4):
        if not 36 < x < 60:
            d.line((x, 102, x, 112), fill=rgba((60, 58, 70)))
    d.line((8, 102, 34, 102), fill=rgba((60, 58, 70)))
    d.line((60, 102, 86, 102), fill=rgba((60, 58, 70)))
    d.rectangle((4, 112, 92, 116), fill=rgba(PALE_STONE[2]))
    return under(outlined(art), lambda sh: sh.rectangle((2, 114, 95, 122), fill=SHADOW))


def station():
    """The station: a box clad in ochre stone slabs beside a glass front under a flat canopy, and a red band along
    the canopy that says where the train goes, 192 x 120."""
    art, d = sheet(192, 120)
    ashlar(art, (6, 34, 78, 110), OCHRE, "box", 0.7, 9, 16, 0.1)
    d = ImageDraw.Draw(art)
    d.rectangle((4, 30, 80, 34), fill=rgba(OCHRE[4]))
    d.rectangle((30, 60, 54, 109), fill=rgba(GLASS[0]))
    d.rectangle((30, 60, 41, 84), fill=rgba(GLASS[1]))
    d.line((42, 60, 42, 109), fill=rgba(WHITE[3]))
    d.rectangle((80, 52, 184, 109), fill=rgba(GLASS[0]))
    for x in range(80, 185, 26):
        d.rectangle((x, 52, x + 10, 80), fill=rgba(GLASS[1]))
        d.line((x, 52, x, 109), fill=rgba(WHITE[3]))
    d.line((80, 84, 184, 84), fill=rgba(WHITE[3]))
    d.rectangle((74, 38, 190, 50), fill=rgba(RED_BAND[1]))
    d.line((74, 38, 190, 38), fill=rgba(RED_BAND[0]))
    d.line((74, 50, 190, 50), fill=rgba(RED_BAND[2]))
    # the word, in dots of white: L E J A N I A S
    letters = {"L": ("1..", "1..", "1..", "1..", "111"), "E": ("111", "1..", "11.", "1..", "111"), "J": ("..1", "..1", "..1", "1.1", "111"),
               "A": ("111", "1.1", "111", "1.1", "1.1"), "N": ("1..1", "11.1", "1.11", "1..1", "1..1"), "I": ("1", "1", "1", "1", "1"),
               "S": ("111", "1..", "111", "..1", "111")}
    x = 98
    for ch in "LEJANIAS":
        for row, bits in enumerate(letters[ch]):
            for col, bit in enumerate(bits):
                if bit == "1":
                    d.rectangle((x + col * 2, 40 + row * 2, x + col * 2 + 1, 41 + row * 2), fill=rgba((250, 248, 240)))
        x += len(letters[ch][0]) * 2 + 3
    d.rectangle((72, 34, 192, 38), fill=rgba(WHITE[3]))
    d.line((72, 38, 191, 38), fill=rgba(WHITE[1]))
    d.rectangle((4, 108, 188, 112), fill=rgba(CONCRETE[2]))
    return under(outlined(art), lambda sh: sh.rectangle((2, 110, 191, 118), fill=SHADOW))


def glassworks():
    """The glassworks from the town: a long low works in ochre yellow with a dark red band and a row of windows, and
    behind it four chimneys, two tall ones banded red and white, one of them smoking, a plain dark one and a thin
    one of brick; pallets wrapped in pink in the yard, 384 x 192."""
    art, d = sheet(384, 192)
    r = random.Random("vidriera")
    # the chimneys, behind
    for x, top, wide, kind in ((92, 22, 14, "banded"), (150, 44, 12, "dark"), (238, 12, 16, "banded"), (300, 52, 8, "brick")):
        for y in range(top, 106):
            if kind == "banded":
                tone = (216, 52, 44) if (y - top) // 14 % 2 == 0 else (242, 242, 234)
            elif kind == "dark":
                tone = (84, 82, 96)
            else:
                tone = OLD_BRICK[1]
            taper = (y - top) // 44
            d.line((x - taper, y, x + wide + taper, y), fill=rgba(tone))
            d.point((x + wide + taper, y), fill=rgba(mix(tone, INK[:3], 0.35)))
            d.point((x - taper, y), fill=rgba(mix(tone, (255, 255, 255), 0.3)))
        d.rectangle((x - 1, top - 3, x + wide + 1, top), fill=rgba((70, 68, 84)))
    for i in range(7):
        cx, cy, rad = 250 + i * 8 + r.randint(-2, 2), 7 - i // 3 + r.randint(-1, 1), 4 + i
        d.ellipse((cx - rad, cy - rad // 2, cx + rad, cy + rad // 2), fill=(250, 250, 250, 200 - i * 22))
    # the works
    d.rectangle((8, 106, 376, 180), fill=rgba(OCHRE[3]))
    speckle(art, (8, 106, 376, 180), [OCHRE[2], OCHRE[4]], 0.04, "works")
    d.rectangle((8, 106, 376, 112), fill=rgba(CONCRETE[3]))
    d.rectangle((8, 88, 150, 106), fill=rgba(OCHRE[2]))
    d.polygon([(8, 88), (30, 78), (150, 78), (150, 88)], fill=rgba(CONCRETE[2]))
    d.rectangle((8, 122, 376, 132), fill=rgba(RED_BAND[2]))
    d.line((8, 122, 376, 122), fill=rgba(RED_BAND[1]))
    for x in range(20, 366, 22):
        d.rectangle((x, 138, x + 13, 150), fill=rgba(GLASS[0]))
        d.rectangle((x, 138, x + 6, 143), fill=rgba(GLASS[1]))
    d.rectangle((176, 152, 206, 180), fill=rgba((92, 90, 104)))
    for y in range(154, 180, 4):
        d.line((176, y, 206, y), fill=rgba((70, 68, 84)))
    # pallets wrapped in pink film
    for x in (24, 46, 68, 250, 272, 320):
        d.rectangle((x, 162, x + 18, 178), fill=rgba((236, 150, 178)), outline=rgba((150, 84, 110)))
        d.line((x + 2, 164, x + 8, 164), fill=rgba((250, 210, 224)))
        d.rectangle((x, 178, x + 18, 180), fill=rgba(PLANK[1]))
    d.rectangle((6, 180, 378, 184), fill=rgba(CONCRETE[2]))
    return under(outlined(art), lambda sh: sh.rectangle((4, 182, 383, 190), fill=SHADOW))


def palm():
    """A thick old palm: a stout trunk of cut leaf bases and a heavy crown that hangs, 88 x 124."""
    art, d = sheet(88, 124)
    for y in range(40, 116):
        half = 8 + (y > 100) + (y > 108) - (y < 56)
        tone = (164, 128, 92) if (y // 5 + 0) % 2 else (132, 98, 72)
        d.line((44 - half, y, 44 + half, y), fill=rgba(tone))
        d.line((44 + half - 2, y, 44 + half, y), fill=rgba((96, 70, 58)))
        if y % 5 == 0:
            for x in range(44 - half, 44 + half, 5):
                d.point((x + (y // 5 % 2) * 2, y), fill=rgba((96, 70, 58)))
    fronds = [(a, 40) for a in range(-170, 0, 20)] + [(a, 34) for a in range(10, 180, 28)]
    for a, long in sorted(fronds, key=lambda f: -abs(f[0] + 90)):
        dx, dy = math.cos(math.radians(a)), math.sin(math.radians(a))
        for t in range(2, 25):
            k = t / 24
            x = 44 + dx * long * k
            y = 40 + dy * long * 0.55 * k + 26 * k * k
            wide = 5 * (1 - k) + 1.5
            tone = GREEN[0] if dy < -0.5 else GREEN[1] if dy < 0.2 else GREEN[2]
            d.ellipse((x - wide, y - wide * 0.7, x + wide, y + wide * 0.7), fill=rgba(tone))
        d.line((44, 40, 44 + dx * long * 0.7, 40 + dy * long * 0.38 + 12), fill=rgba(GREEN[2]))
    d.ellipse((35, 34, 53, 48), fill=rgba((122, 92, 64)))
    return under(outlined(art), lambda sh: sh.ellipse((24, 108, 64, 122), fill=SHADOW))


def parade_float():
    """A float of the fiestas parked across the road: a trailer skirted in coloured fringes carrying a giant paper
    duck with a crown, half painted, 64 x 84."""
    art, d = sheet(64, 84)
    d.ellipse((12, 18, 54, 58), fill=rgba((250, 214, 84)), outline=rgba(INK[:3]))
    d.ellipse((30, 2, 56, 28), fill=rgba((250, 214, 84)), outline=rgba(INK[:3]))
    d.ellipse((14, 22, 34, 44), fill=rgba((252, 232, 140)))
    d.polygon([(54, 14), (63, 17), (54, 21)], fill=rgba((236, 130, 60)), outline=rgba(INK[:3]))
    d.ellipse((45, 10, 49, 14), fill=rgba(INK[:3]))
    d.polygon([(34, 4), (36, -1), (40, 3), (43, -2), (46, 3), (50, -1), (51, 5)], fill=rgba((226, 70, 60)), outline=rgba(INK[:3]))
    d.rectangle((14, 40, 30, 56), fill=rgba((236, 228, 210)))
    for y in range(42, 56, 4):
        d.line((15, y, 29, y), fill=rgba((196, 186, 170)))
    d.rectangle((2, 56, 62, 62), fill=rgba(PLANK[1]), outline=rgba(INK[:3]))
    for i, x in enumerate(range(2, 62, 6)):
        d.rectangle((x, 62, x + 5, 74), fill=rgba(((226, 70, 60), (250, 206, 84), (92, 150, 210), (122, 168, 84))[i % 4]))
        d.line((x + 5, 62, x + 5, 74), fill=rgba(INK[:3]))
    for x in (12, 50):
        d.ellipse((x - 5, 70, x + 5, 80), fill=rgba((52, 50, 62)), outline=rgba(INK[:3]))
    return under(outlined(art), lambda sh: sh.rectangle((2, 74, 63, 82), fill=SHADOW))


def islet():
    """A round islet of reeds in a pond, with a bird asleep on it, 56 x 44."""
    art, d = sheet(56, 44)
    d.ellipse((1, 18, 55, 43), fill=rgba((120, 172, 196)))
    d.ellipse((4, 15, 52, 40), fill=rgba((150, 128, 88)), outline=rgba((96, 80, 64)))
    d.ellipse((7, 12, 49, 35), fill=rgba(GREEN[1]))
    d.ellipse((11, 13, 40, 28), fill=rgba(GREEN[0]))
    r = random.Random("islote")
    for _ in range(60):
        x = r.randint(9, 47)
        y = r.randint(15, 33)
        d.line((x, y, x + r.randint(-2, 2), y - r.randint(5, 11)), fill=rgba(r.choice((GREEN[0], GREEN[2], GREEN[2], (196, 176, 96)))))
    d.ellipse((24, 22, 34, 29), fill=rgba((52, 50, 62)), outline=rgba(INK[:3]))
    d.ellipse((32, 19, 37, 24), fill=rgba((52, 50, 62)), outline=rgba(INK[:3]))
    d.rectangle((37, 21, 39, 22), fill=rgba((226, 70, 60)))
    d.point((35, 20), fill=rgba((250, 248, 240)))
    return art


def pencils():
    """Three dead trunks carved and painted as giant pencils, the tallest red, 56 x 100."""
    art, d = sheet(56, 100)
    for x, top, tones in ((8, 40, ((250, 206, 84), (214, 160, 50))), (24, 10, ((226, 70, 60), (170, 44, 48))), (40, 30, ((92, 150, 210), (52, 96, 160)))):
        d.rectangle((x, top + 14, x + 9, 92), fill=rgba(tones[0]))
        d.rectangle((x + 6, top + 14, x + 9, 92), fill=rgba(tones[1]))
        d.polygon([(x, top + 14), (x + 9, top + 14), (x + 5, top)], fill=rgba((236, 204, 160)))
        d.polygon([(x + 3, top + 5), (x + 7, top + 5), (x + 5, top)], fill=rgba((60, 56, 70)))
        d.rectangle((x, 86, x + 9, 92), fill=rgba((196, 196, 204)))
    return under(outlined(art), lambda sh: sh.ellipse((4, 88, 52, 98), fill=SHADOW))


def stone_ball():
    """The roundabout's middle: a low cone of red-brown steps with a big grey stone ball on top, 96 x 84."""
    art, d = sheet(96, 84)
    for i, (half, y) in enumerate(((46, 70), (38, 62), (30, 54), (22, 46))):
        d.ellipse((48 - half, y - 8, 48 + half, y + 10), fill=rgba((150, 78, 60)), outline=rgba((104, 50, 46)))
        d.ellipse((48 - half, y - 10, 48 + half, y + 6), fill=rgba((188, 104, 76) if i % 2 else (176, 94, 70)))
    d.ellipse((30, 8, 66, 44), fill=rgba((176, 168, 160)), outline=rgba(INK[:3]))
    d.ellipse((34, 11, 54, 30), fill=rgba((206, 200, 190)))
    d.arc((30, 8, 66, 44), 20, 120, fill=rgba((128, 120, 120)), width=3)
    d.arc((32, 18, 64, 34), 200, 340, fill=rgba((128, 120, 120)))
    return outlined(art)


def round_tank():
    """A round settling tank of concrete seen from above, with its bridge and its still green water, 64 x 64."""
    art, d = sheet(64, 64)
    d.ellipse((2, 4, 62, 60), fill=rgba(CONCRETE[3]), outline=rgba(INK[:3]))
    d.ellipse((7, 9, 57, 55), fill=rgba((84, 122, 112)))
    d.ellipse((12, 12, 44, 40), fill=rgba((104, 142, 126)))
    d.rectangle((30, 6, 34, 58), fill=rgba(CONCRETE[4]))
    d.line((34, 6, 34, 58), fill=rgba(CONCRETE[1]))
    d.ellipse((27, 27, 37, 37), fill=rgba(CONCRETE[2]), outline=rgba(INK[:3]))
    return art


def wake():
    """Wheat pressed flat in one wide curved wake, as something big and low leaves it: laid over a field, 448 x 192."""
    art, d = sheet(448, 192)
    r = random.Random("estela")
    px = art.load()

    def middle(x):
        return 62 + 54 * math.sin((448 - x) / 448 * math.pi * 0.9) + (448 - x) * 0.1

    for x in range(448):
        half = 20 + (448 - x) * 0.022 + 3 * math.sin(x / 23)
        mid = middle(x)
        for y in range(int(mid - half), int(mid + half) + 1):
            if not 0 <= y < 192:
                continue
            edge = abs(y - mid) / half
            if edge > 0.86:
                tone = (176, 128, 52)
            else:
                lay = (x * 3 + int((y - mid) * (2 if y < mid else -2))) % 9
                tone = (242, 212, 138) if lay < 5 else (228, 190, 108)
                if r.random() < 0.06:
                    tone = (250, 228, 168)
            px[x, y] = rgba(tone)
    for x in range(6, 448, 14):
        mid = middle(x)
        d.line((x, mid - 9, x - 7, mid), fill=rgba((196, 150, 70)))
        d.line((x - 7, mid, x, mid + 9), fill=rgba((196, 150, 70)))
    return art


def footbridge():
    """A plain steel footbridge over the railway, seen from above and laid on the ground under whoever crosses it:
    a flight of steps at each end, a plated deck between its railings, and its shade on the rails, 88 x 140."""
    art, d = sheet(88, 140)
    steel, steel_dark, steel_pale = (150, 158, 172), (96, 104, 124), (196, 204, 214)
    d.rectangle((14, 34, 87, 112), fill=(20, 24, 44, 70))
    for top, rising in ((2, True), (106, False)):
        for i in range(8):
            y = top + i * 4
            lift = i if rising else 7 - i
            tone = mix(steel_dark, steel_pale, lift / 7)
            d.rectangle((12, y, 75, y + 3), fill=rgba(tone))
            d.line((12, y + 3, 75, y + 3), fill=rgba(steel_dark))
    d.rectangle((12, 34, 75, 105), fill=rgba(steel))
    for y in range(34, 106, 8):
        d.line((12, y, 75, y), fill=rgba(steel_dark))
        for x in range(18, 74, 8):
            d.point((x + (y // 8 % 2) * 4, y + 4), fill=rgba(steel_pale))
    for x in (12, 13, 74, 75):
        d.line((x, 34, x, 105), fill=rgba((236, 196, 70)))
    for x in (6, 76):
        d.rectangle((x, 0, x + 5, 139), fill=rgba((70, 78, 100)), outline=rgba(INK[:3]))
        d.line((x + 2, 1, x + 2, 138), fill=rgba(steel_pale))
        for y in range(4, 138, 12):
            d.rectangle((x, y, x + 5, y + 2), fill=rgba(INK[:3]))
    for y in (30, 104):
        d.rectangle((4, y, 83, y + 4), fill=rgba((70, 78, 100)), outline=rgba(INK[:3]))
    return art


def coots():
    """Two coots on the water, black with a white bill and brow, 36 x 22."""
    art, d = sheet(36, 22)
    for x, y in ((4, 8), (20, 4)):
        d.ellipse((x - 2, y + 9, x + 14, y + 13), fill=rgba((150, 196, 214)))
        d.ellipse((x, y + 3, x + 12, y + 11), fill=rgba((46, 46, 58)), outline=rgba(INK[:3]))
        d.ellipse((x + 8, y, x + 14, y + 6), fill=rgba((46, 46, 58)), outline=rgba(INK[:3]))
        d.rectangle((x + 13, y + 1, x + 15, y + 3), fill=rgba((250, 248, 240)))
        d.point((x + 11, y + 2), fill=rgba((214, 70, 60)))
    return art


def heron():
    """A grey heron standing in the shallows, 28 x 50."""
    art, d = sheet(28, 50)
    d.ellipse((2, 40, 24, 48), fill=rgba((150, 196, 214)))
    d.line((11, 30, 11, 44), fill=rgba((196, 170, 96)))
    d.line((15, 30, 15, 44), fill=rgba((196, 170, 96)))
    d.ellipse((4, 18, 20, 32), fill=rgba((158, 166, 180)), outline=rgba(INK[:3]))
    d.polygon([(4, 24), (1, 33), (9, 30)], fill=rgba((96, 104, 124)))
    d.line((17, 20, 19, 8), fill=rgba((236, 236, 236)), width=3)
    d.ellipse((15, 3, 23, 10), fill=rgba((240, 240, 240)), outline=rgba(INK[:3]))
    d.line((16, 4, 12, 6), fill=rgba((40, 40, 52)))
    d.polygon([(23, 6), (28, 8), (23, 9)], fill=rgba((236, 170, 60)))
    d.point((20, 6), fill=rgba(INK[:3]))
    return outlined(art)


def swamphen():
    """A purple swamphen among the reeds: blue-violet, red bill and shield, long red legs, 26 x 32."""
    art, d = sheet(26, 32)
    d.line((10, 20, 9, 29), fill=rgba((214, 70, 60)))
    d.line((14, 20, 16, 29), fill=rgba((214, 70, 60)))
    d.line((7, 29, 12, 29), fill=rgba((214, 70, 60)))
    d.line((14, 29, 19, 29), fill=rgba((214, 70, 60)))
    d.ellipse((3, 9, 19, 22), fill=rgba((72, 84, 176)), outline=rgba(INK[:3]))
    d.ellipse((5, 11, 13, 17), fill=rgba((96, 132, 210)))
    d.polygon([(3, 14), (0, 18), (5, 19)], fill=rgba((250, 248, 240)))
    d.ellipse((14, 2, 22, 11), fill=rgba((72, 84, 176)), outline=rgba(INK[:3]))
    d.polygon([(20, 3), (25, 7), (20, 9)], fill=rgba((214, 70, 60)))
    d.point((18, 5), fill=rgba((250, 248, 240)))
    return under(outlined(art), lambda sh: sh.ellipse((4, 26, 22, 31), fill=SHADOW))


def play_ship():
    """The wooden play ship of the park of the north, seen from its side on the sand: bow to the left with a
    slatted rail and a figurehead, a low waist with a climbing net, a wheelhouse with a funnel and a flag towards
    the stern, portholes in a hull blue below and cream above, and three slides down to the sand, 256 x 136."""
    art, d = sheet(256, 136)
    blue, blue_dark, cream, cream_dark = (44, 84, 190), (30, 58, 140), (250, 240, 214), (206, 190, 156)
    red, red_dark = (236, 96, 52), (176, 60, 40)
    # the wheelhouse, its funnel and flag, behind the hull
    d.rectangle((168, 26, 222, 70), fill=rgba(red), outline=rgba(INK[:3]))
    d.rectangle((164, 22, 226, 28), fill=rgba(red_dark), outline=rgba(INK[:3]))
    for x in (174, 190, 206):
        d.rectangle((x, 36, x + 10, 50), fill=rgba((70, 86, 112)), outline=rgba(cream))
        d.line((x + 1, 37, x + 4, 37), fill=rgba((160, 190, 214)))
    d.rectangle((186, 4, 198, 22), fill=rgba((46, 46, 58)), outline=rgba(INK[:3]))
    d.rectangle((186, 8, 198, 11), fill=rgba(red))
    d.line((214, 22, 214, 4), fill=rgba(INK[:3]))
    d.polygon([(215, 4), (228, 8), (215, 12)], fill=rgba((250, 206, 84)), outline=rgba(INK[:3]))
    # the hull: raised bow and stern, a low waist between
    top = [(8, 58), (20, 54), (72, 54), (72, 70), (150, 70), (150, 60), (240, 60), (248, 64)]
    hull = top + [(244, 118), (30, 118), (14, 96)]
    d.polygon(hull, fill=rgba(cream), outline=rgba(INK[:3]))
    d.polygon([(11, 90), (246, 90), (244, 118), (30, 118), (14, 96)], fill=rgba(blue))
    d.line((11, 90, 246, 90), fill=rgba(blue_dark))
    for y in range(96, 118, 7):
        d.line((30 if y > 108 else 22, y, 242, y), fill=rgba(blue_dark))
    for y in (76, 83):
        d.line((12, y, 246, y), fill=rgba(cream_dark))
    d.polygon(hull, outline=rgba(INK[:3]))
    for x in (88, 118, 146, 208):
        d.ellipse((x - 9, 94, x + 9, 112), fill=rgba(cream), outline=rgba(INK[:3]))
        d.ellipse((x - 5, 98, x + 5, 108), fill=rgba((40, 46, 70)))
        d.point((x - 2, 100), fill=rgba((160, 190, 214)))
    for x in (40, 116, 196, 232):
        d.ellipse((x - 4, 74, x + 4, 82), outline=rgba(blue), width=2)
    # the rail of the bow, its figurehead and the painted anchor
    for x in range(12, 72, 6):
        d.rectangle((x, 40, x + 2, 56), fill=rgba(cream), outline=rgba(cream_dark))
    d.rectangle((8, 38, 74, 41), fill=rgba(cream), outline=rgba(INK[:3]))
    d.polygon([(2, 44), (14, 30), (20, 40), (12, 54)], fill=rgba(red), outline=rgba(INK[:3]))
    d.line((28, 62, 28, 74), fill=rgba(red), width=2)
    d.arc((22, 66, 34, 78), 0, 180, fill=rgba(red), width=2)
    d.line((24, 65, 32, 65), fill=rgba(red), width=2)
    # the climbing net of the waist
    for x in range(78, 148, 8):
        d.line((x, 70, x, 90), fill=rgba((150, 112, 78)))
    for y in range(74, 90, 6):
        d.line((76, y, 148, y), fill=rgba((150, 112, 78)))
    # the three slides, down to the sand on the near side
    for x0, y0, x1, wide in ((60, 72, 34, 12), (182, 72, 160, 12), (236, 92, 222, 10)):
        d.polygon([(x0, y0), (x0 + wide, y0), (x1 + wide, 128), (x1, 128)], fill=rgba(red), outline=rgba(INK[:3]))
        d.line((x0 + 3, y0 + 3, x1 + 3, 125), fill=rgba((255, 160, 110)))
        d.line((x0 + wide - 2, y0 + 2, x1 + wide - 2, 126), fill=rgba(red_dark))
    return under(outlined(art), lambda sh: sh.ellipse((16, 112, 250, 134), fill=SHADOW))


def pickets():
    """A low fence of coloured pickets, 32 x 30."""
    art, d = sheet(32, 30)
    for i, x in enumerate(range(1, 31, 6)):
        tone = ((226, 70, 60), (250, 206, 84), (92, 150, 210), (122, 168, 84), (236, 130, 60))[i % 5]
        d.polygon([(x, 12), (x + 2, 8), (x + 4, 12), (x + 4, 27), (x, 27)], fill=rgba(tone), outline=rgba(INK[:3]))
    d.line((0, 17, 31, 17), fill=rgba((236, 228, 210)))
    d.line((0, 23, 31, 23), fill=rgba((236, 228, 210)))
    return art


def picnic_table():
    """A wooden picnic table with its two benches, 40 x 32."""
    art, d = sheet(40, 32)
    d.rectangle((4, 10, 36, 16), fill=rgba(PLANK[2]), outline=rgba(INK[:3]))
    d.line((5, 13, 35, 13), fill=rgba(PLANK[1]))
    for x in (9, 30):
        d.line((x, 16, x - 3, 28), fill=rgba(PLANK[0]), width=2)
        d.line((x, 16, x + 3, 28), fill=rgba(PLANK[0]), width=2)
    d.rectangle((1, 20, 39, 23), fill=rgba(PLANK[1]), outline=rgba(INK[:3]))
    return under(art, lambda sh: sh.ellipse((2, 24, 38, 31), fill=SHADOW))


def reed_back():
    """What shows once over the reeds of the ponds: a long low back the colour of straw, furrowed along its length,
    with the reeds it rises through standing before it, 96 x 48 at the right of a sheet 160 wide: hung centred over the
    water tile beside a bank, it starts at that tile's edge and all of it lies in the water."""
    art, d = sheet(96, 48)
    r = random.Random("lomo")
    px = art.load()
    straw = [(176, 128, 52), (206, 162, 84), (228, 190, 108), (242, 212, 138), (250, 228, 168)]
    for x in range(5, 91):
        t = (x - 5) / 85
        rise = 22 * math.sin(math.pi * t ** 0.8) ** 0.55
        top = 44 - round(rise)
        for y in range(top, 46):
            depth = (y - top) / max(1.0, 46 - top)
            tone = straw[max(0, min(4, int(4.6 - 4 * depth + (0.7 if (x + 2 * y) % 5 == 0 else 0))))]
            px[x, y] = rgba(tone)
        if top < 44:
            px[x, top] = px[x, top + 1] = rgba((132, 96, 48))
    for lift in (6, 11):
        for x in range(19, 82):
            t = (x - 5) / 85
            y = 44 - round(22 * math.sin(math.pi * t ** 0.8) ** 0.55) + lift
            if y < 40 and x % 9 != 0:
                px[x, y] = rgba((168, 96, 64))
    reed, head = ((122, 168, 84), (78, 128, 64), (46, 88, 56)), ((201, 178, 90), (150, 128, 62))
    for x in range(1, 95, 3):
        tall = r.randrange(12, 24)
        lean = r.choice((-1, 0, 0, 1))
        d.line((x, 47, x + lean, 47 - tall), fill=rgba(r.choice(reed)))
        if r.random() < 0.5:
            d.line((x + lean, 47 - tall, x + lean, 44 - tall), fill=rgba(r.choice(head)))
    hung, _ = sheet(160, 48)
    hung.paste(art, (64, 0))
    return hung


PICTURES = {
    "iglesia_azuqueca_7": (BUILDINGS, church), "ayto_azuqueca_7": (BUILDINGS, town_hall), "santa_teresa_5": (BUILDINGS, moved_church),
    "ermita_soledad_3": (BUILDINGS, hermitage), "estacion_azuqueca_6": (BUILDINGS, station), "vidriera_12": (BUILDINGS, glassworks),
    "bola_piedra": (BUILDINGS, stone_ball), "tanque_redondo": (BUILDINGS, round_tank),
    "carroza_2": (BUILDINGS, parade_float), "pasarela_via": (BUILDINGS, footbridge), "barco_juegos_8": (BUILDINGS, play_ship),
    "valla_colores": (OBJECTS, pickets), "mesa_picnic": (OBJECTS, picnic_table), "estela_trigo": (BUILDINGS, wake),
    "fochas": (OBJECTS, coots), "garza_real": (OBJECTS, heron), "calamon": (OBJECTS, swamphen),
    "palmera": (OBJECTS, palm), "lapices": (OBJECTS, pencils), "islote": (OBJECTS, islet),
    "lomo_carrizo": (OBJECTS, reed_back),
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
