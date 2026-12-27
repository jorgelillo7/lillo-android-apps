"""The pictures of Meco, stamp 7, drawn by code: the things of its fields, its bakery, its café and the
chalet, the pram, Parlotín's portrait and five buildings.

  .venv/bin/python engine/lillomon/tools/generate_meco.py [name ...]   (no names: all; from anywhere)

Objects are drawn at the world's grain, one art pixel a screen pixel, three tones a material lit from
the top left and an outline added round each silhouette. The bakery, the café and the padel court are
cut from assets/buildings/ (farm_5, casa_5, court_6), recoloured and drawn over; the halt takes its roof
from farm_5; the church is drawn whole. The cartel and the portrait read Parlotín's own pictures. Nothing
is read from outside the repo, and the noise is seeded, so a run makes the same files.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
OBJECTS = ASSETS / "objects"
BUILDINGS = ASSETS / "buildings"
INK = (44, 40, 62, 255)
WOOD_INK = (67, 46, 39, 255)
CLEAR = (0, 0, 0, 0)


def rgba(c):
    return tuple(c[:3]) + (255,)


## material -> (light, base, dark): three tones, light from the top left.
WOOD = ((204, 152, 98), (164, 112, 70), (118, 78, 50))
PALE_WOOD = ((226, 192, 136), (196, 158, 104), (150, 112, 72))
STRAW = ((248, 222, 132), (226, 184, 86), (178, 134, 58))
BURLAP = ((236, 212, 164), (212, 182, 130), (168, 136, 94))
STONE = ((214, 208, 196), (176, 168, 156), (128, 120, 114))
WOOL = ((252, 250, 238), (232, 224, 204), (190, 180, 164))
SOIL = ((158, 112, 78), (124, 86, 60), (92, 62, 46))
LEAF = ((150, 210, 100), (96, 170, 74), (58, 118, 60))
ADOBE = ((232, 196, 148), (206, 164, 116), (160, 120, 84))
BRICK = ((214, 112, 78), (178, 82, 58), (128, 56, 46))
FLOUR = ((252, 252, 246), (232, 230, 220), (196, 192, 182))
CRUST = ((236, 178, 94), (204, 136, 62), (150, 92, 44))
DOUGH = ((252, 240, 214), (240, 222, 186), (210, 186, 146))
IRON = ((120, 120, 132), (84, 84, 98), (56, 54, 68))
YELLOW = ((255, 236, 96), (250, 204, 40), (214, 150, 30))
ORANGE = ((255, 170, 80), (236, 120, 40), (184, 80, 34))
SKY = ((150, 206, 240), (96, 166, 222), (62, 116, 184))
RED = ((232, 110, 92), (204, 70, 58), (150, 46, 48))
SHEEP_FACE = ((110, 96, 98), (72, 62, 68), (50, 42, 50))


def L(m):
    return rgba(m[0])


def B(m):
    return rgba(m[1])


def D(m):
    return rgba(m[2])


def sheet(wide, high):
    art = Image.new("RGBA", (wide, high), CLEAR)
    return art, ImageDraw.Draw(art)


def outlined(art, ink=INK):
    """`art` with a one-pixel outline round every silhouette, on the four sides of each solid pixel."""
    out = art.copy()
    src, px = art.load(), out.load()
    for y in range(art.height):
        for x in range(art.width):
            if src[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < art.width and 0 <= ny < art.height and src[nx, ny][3] == 255:
                    px[x, y] = ink
                    break
    return out


def ball(d, box, m, light=True):
    """An ellipse in three tones: dark rim to the bottom right, base, a light spot to the top left."""
    x0, y0, x1, y1 = box
    d.ellipse(box, fill=D(m))
    d.ellipse((x0, y0, x1 - max(1, (x1 - x0) // 6), y1 - max(1, (y1 - y0) // 5)), fill=B(m))
    if light and x1 - x0 >= 4:
        w, h = max(1, (x1 - x0) // 3), max(1, (y1 - y0) // 3)
        d.ellipse((x0 + 1, y0 + 1, x0 + 1 + w, y0 + 1 + h), fill=L(m))


def block(d, box, m):
    """A box lit from the top left: a light top and left edge, a dark bottom and right edge."""
    x0, y0, x1, y1 = box
    d.rectangle(box, fill=B(m))
    d.line((x0, y0, x1, y0), fill=L(m))
    d.line((x0, y0, x0, y1), fill=L(m))
    d.line((x0, y1, x1, y1), fill=D(m))
    d.line((x1, y0, x1, y1), fill=D(m))


def speckle(art, box, colours, share, seed):
    """Scatters `colours` over the solid pixels of `box`, a `share` of them, for grain."""
    rng = random.Random(seed)
    px = art.load()
    x0, y0, x1, y1 = box
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if 0 <= x < art.width and 0 <= y < art.height and px[x, y][3] == 255 and rng.random() < share:
                px[x, y] = rgba(rng.choice(colours))


def sprouts(d, points):
    for x, y in points:
        d.point((x, y), fill=B(LEAF))
        d.point((x - 1, y - 1), fill=L(LEAF))
        d.point((x + 1, y - 1), fill=B(LEAF))


# ---------------------------------------------------------------- fields


def plot(d, box, rows=3):
    """A patch of sown earth: an oval of soil with furrows and seedlings."""
    x0, y0, x1, y1 = box
    d.ellipse(box, fill=D(SOIL))
    d.ellipse((x0, y0, x1, y1 - 1), fill=B(SOIL))
    d.ellipse((x0 + 2, y0 + 1, x1 - 5, y0 + (y1 - y0) // 2), fill=L(SOIL))
    step = max(2, (y1 - y0) // (rows + 1))
    for i in range(1, rows + 1):
        y = y0 + i * step
        inset = 3 if i in (1, rows) else 1
        d.line((x0 + inset + 1, y, x1 - inset - 1, y), fill=D(SOIL))
        d.line((x0 + inset + 2, y - 1, x1 - inset - 2, y - 1), fill=L(SOIL))


def scarecrow():
    """A scarecrow in a straw hat and a patched check shirt over a sown plot, 32 x 64."""
    art, d = sheet(32, 64)
    plot(d, (1, 52, 30, 63))
    sprouts(d, [(6, 57), (12, 60), (21, 59), (26, 56), (9, 55)])
    d.rectangle((15, 20, 16, 58), fill=B(WOOD))
    d.line((15, 20, 15, 58), fill=L(WOOD))
    d.rectangle((15, 54, 16, 58), fill=D(WOOD))
    # arms: straw spilling from the cuffs
    for x in (1, 2, 3, 28, 29, 30):
        d.line((x, 26 + (x * 7) % 3, x, 31 - (x * 5) % 2), fill=B(STRAW))
    d.point([(1, 25), (30, 25), (2, 32), (29, 32)], fill=L(STRAW))
    # the shirt: sleeves along the crossbar and a body hanging from it
    shirt = ((232, 124, 100), (198, 78, 62), (146, 52, 50))
    d.rectangle((4, 25, 27, 31), fill=B(shirt))
    d.polygon([(10, 25), (21, 25), (22, 44), (9, 44)], fill=B(shirt))
    for x in range(6, 27, 4):
        d.line((x, 25, x, 31), fill=D(shirt))
    for x in range(11, 22, 4):
        d.line((x, 32, x, 44), fill=D(shirt))
    for y in (28, 35, 40):
        d.line((4 if y < 32 else 10, y, 27 if y < 32 else 21, y), fill=D(shirt))
    d.line((4, 25, 27, 25), fill=L(shirt))
    d.line((9, 32, 9, 44), fill=L(shirt))
    d.line((22, 32, 22, 44), fill=D(shirt))
    d.line((4, 31, 9, 31), fill=D(shirt))
    d.line((22, 31, 27, 31), fill=D(shirt))
    # a blue patch with stitches, a rope belt and straw at the hem
    d.rectangle((17, 35, 20, 38), fill=B(SKY))
    d.point([(17, 35), (18, 35)], fill=L(SKY))
    d.point([(16, 35), (16, 37), (21, 36), (21, 38)], fill=INK)
    d.line((9, 41, 22, 41), fill=D(BURLAP))
    d.line((9, 42, 22, 42), fill=B(BURLAP))
    for x in range(10, 22, 2):
        d.line((x, 45, x + (x % 3) - 1, 48 + x % 3), fill=B(STRAW))
    d.point([(11, 49), (17, 49), (20, 48)], fill=D(STRAW))
    # the head: a stitched sack
    ball(d, (9, 10, 22, 24), BURLAP)
    d.point([(11, 21), (13, 22), (19, 21), (16, 22)], fill=D(BURLAP))
    for x, y in ((12, 15), (18, 15)):
        d.point([(x - 1, y - 1), (x + 1, y - 1), (x, y), (x - 1, y + 1), (x + 1, y + 1)], fill=INK)
    d.line((12, 19, 19, 19), fill=INK)
    d.point([(13, 18), (13, 20), (16, 18), (16, 20), (18, 18), (18, 20)], fill=INK)
    d.rectangle((13, 23, 18, 24), fill=D(BURLAP))
    d.point([(12, 24), (19, 24)], fill=B(STRAW))
    # a straw hat with a red band
    d.ellipse((4, 8, 27, 14), fill=D(STRAW))
    d.ellipse((4, 7, 27, 12), fill=B(STRAW))
    d.line((7, 8, 15, 8), fill=L(STRAW))
    d.rounded_rectangle((10, 1, 21, 10), 3, fill=B(STRAW))
    d.line((11, 2, 11, 8), fill=L(STRAW))
    d.line((12, 1, 17, 1), fill=L(STRAW))
    d.line((20, 2, 20, 9), fill=D(STRAW))
    d.rectangle((10, 7, 21, 8), fill=B(RED))
    d.line((10, 8, 21, 8), fill=D(RED))
    d.point([(7, 13), (24, 13), (5, 14)], fill=L(STRAW))
    art = outlined(art)
    # the stick's shadow on the earth, inside the outline
    ImageDraw.Draw(art).line((17, 58, 21, 59), fill=D(SOIL))
    return art


def trough():
    """A stone drinking trough for sheep, full of water, one tile."""
    art, d = sheet(32, 32)
    # the front face: two courses of stone
    d.rectangle((2, 18, 29, 29), fill=B(STONE))
    for y, xs in ((18, (2, 11, 21)), (24, (6, 16, 25))):
        for x in xs:
            d.line((x, y, x, y + 5), fill=D(STONE))
        d.line((2, y + 5, 29, y + 5), fill=D(STONE))
        d.line((2, y, 29, y), fill=L(STONE))
    d.line((29, 18, 29, 29), fill=D(STONE))
    # the rim and the water inside it, seen from above
    d.rectangle((1, 9, 30, 18), fill=L(STONE))
    d.rectangle((4, 11, 27, 16), fill=D(SKY))
    d.rectangle((4, 12, 27, 16), fill=B(SKY))
    d.line((6, 13, 12, 13), fill=L(SKY))
    d.line((17, 14, 21, 14), fill=L(SKY))
    d.line((4, 11, 27, 11), fill=D(STONE))
    d.line((3, 11, 3, 16), fill=D(STONE))
    d.line((1, 18, 30, 18), fill=B(STONE))
    d.line((30, 9, 30, 18), fill=B(STONE))
    speckle(art, (2, 19, 29, 29), [STONE[2], STONE[0]], 0.08, "trough")
    # moss at the foot and a splash on the ground
    d.point([(3, 29), (4, 29), (4, 28), (27, 29), (28, 29)], fill=B(LEAF))
    return grounded(outlined(art), (0, 27, 31, 31))


SHADOW = (40, 44, 40, 90)


def shadow(d, box):
    """A soft shadow on the ground under a thing."""
    d.ellipse(box, fill=SHADOW)


def grounded(art, box):
    """`art` standing on a soft shadow drawn under it."""
    under = Image.new("RGBA", art.size, CLEAR)
    shadow(ImageDraw.Draw(under), box)
    under.alpha_composite(art)
    return under


def sheep(facing):
    """One sheep, 18 x 17, outlined: a cloud of fleece, thin dark legs and a dark face with heavy bored lids;
    `facing` -1 left, 1 right, 0 to the front."""
    art, d = sheet(18, 17)
    for x in (4, 7, 10, 13):
        d.rectangle((x, 12, x, 15), fill=D(SHEEP_FACE))
    for cx, cy, r in ((5, 6, 4), (9, 4, 4), (13, 6, 4), (9, 8, 4), (4, 9, 3), (14, 9, 3)):
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=D(WOOL))
    for cx, cy, r in ((5, 5, 3), (9, 3, 3), (13, 5, 3), (9, 7, 3)):
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=B(WOOL))
    d.point([(3, 4), (4, 3), (8, 1), (9, 1), (7, 2), (12, 3)], fill=L(WOOL))
    hx = {-1: 0, 0: 6, 1: 11}[facing]
    hy = 6
    d.ellipse((hx, hy, hx + 6, hy + 8), fill=B(SHEEP_FACE))
    d.line((hx + 1, hy + 2, hx + 1, hy + 5), fill=L(SHEEP_FACE))
    d.rectangle((hx + 2, hy - 1, hx + 4, hy + 1), fill=L(WOOL))
    d.point((hx + 3, hy - 1), fill=B(WOOL))
    ears = {-1: [(hx + 6, hy + 2), (hx + 7, hy + 3)], 0: [(hx - 1, hy + 3), (hx - 2, hy + 4), (hx + 7, hy + 3), (hx + 8, hy + 4)],
            1: [(hx, hy + 2), (hx - 1, hy + 3)]}[facing]
    d.point(ears, fill=D(SHEEP_FACE))
    eyes = [(hx + 1, hy + 3), (hx + 4, hy + 3)] if facing == 0 else [(hx + (1 if facing < 0 else 3), hy + 3)]
    white = (250, 248, 236, 255)
    for ex, ey in eyes:
        d.point([(ex, ey + 1), (ex + 1, ey + 1)], fill=white)
        d.point([(ex, ey), (ex + 1, ey)], fill=D(SHEEP_FACE))
        d.point((ex + (1 if facing >= 0 else 0), ey + 1), fill=INK)
    nose = hx + 3 + (1 if facing > 0 else -1 if facing < 0 else 0)
    d.point([(nose - 1, hy + 7), (nose, hy + 7)], fill=(222, 160, 160, 255))
    return outlined(art)


def flock():
    """Five woolly sheep packed into a gap, looking bored, 36 x 34."""
    art, d = sheet(36, 34)
    shadow(d, (1, 26, 34, 33))
    for x, y, f in ((0, 0, -1), (18, 0, 1), (9, 5, 0), (0, 15, -1), (18, 15, 1), (9, 17, 0)):
        art.alpha_composite(sheep(f), (max(x, 0), y))
    return art


def sparrow(facing, pecking):
    """A house sparrow, 11 x 9, outlined: chestnut back, grey cap, black bib, a white wing bar; its beak to
    `facing` (-1 left, 1 right); pecking puts its head down to the ground."""
    art, d = sheet(11, 9)
    brown = ((206, 150, 96), (164, 108, 66), (110, 72, 50))
    belly = (232, 224, 206, 255)
    d.ellipse((2, 2, 9, 7), fill=B(brown))
    d.ellipse((3, 5, 8, 7), fill=belly)
    d.line((3, 3, 6, 3), fill=L(brown))
    d.point([(5, 4), (7, 4)], fill=D(brown))
    d.point([(4, 5), (6, 5)], fill=(250, 250, 244, 255))
    d.line((9, 3, 10, 1), fill=D(brown))
    d.point((10, 2), fill=D(brown))
    d.rectangle((5, 8, 5, 8), fill=(200, 140, 90, 255))
    hx, hy = (0, 3) if pecking else (0, 0)
    d.ellipse((hx, hy, hx + 4, hy + 4), fill=belly)
    d.line((hx + 1, hy, hx + 3, hy), fill=(140, 140, 152, 255))
    d.line((hx, hy + 1, hx + 4, hy + 1), fill=(140, 140, 152, 255))
    d.line((hx + 2, hy + 2, hx + 4, hy + 2), fill=B(brown))
    d.point((hx + 1, hy + 2), fill=INK)
    d.point([(hx + 1, hy + 4), (hx + 2, hy + 4)], fill=INK)
    art = outlined(art)
    ImageDraw.Draw(art).point((hx, hy + 3), fill=(244, 176, 60, 255))
    return art if facing < 0 else ImageOps.mirror(art)


def sparrows():
    """A flock of sparrows pecking at sown ground, one tile."""
    art, d = sheet(32, 32)
    plot(d, (0, 15, 31, 31), rows=3)
    d.point([(5, 22), (9, 26), (14, 24), (20, 27), (25, 22), (17, 29), (8, 29), (27, 27), (12, 20)], fill=L(STRAW))
    art = outlined(art)
    for x, y, f, p in ((0, 9, 1, True), (13, 6, -1, False), (20, 13, -1, True), (6, 18, 1, True), (19, 21, 1, False)):
        art.alpha_composite(sparrow(f, p), (x, y))
    return art


def oven():
    """An old adobe bread oven, cold, its mouth shut by a barred wooden door, 36 x 40."""
    art, d = sheet(36, 40)
    # a stone plinth
    d.rectangle((1, 30, 34, 38), fill=B(STONE))
    for x in (1, 9, 18, 27):
        d.line((x, 30, x, 33), fill=D(STONE))
    for x in (5, 14, 23, 31):
        d.line((x, 34, x, 38), fill=D(STONE))
    d.line((1, 33, 34, 33), fill=D(STONE))
    d.line((1, 30, 34, 30), fill=L(STONE))
    d.line((1, 38, 34, 38), fill=D(STONE))
    # the dome of adobe, with a little flue on top
    d.rectangle((15, 2, 20, 8), fill=B(ADOBE))
    d.line((15, 2, 15, 8), fill=L(ADOBE))
    d.line((20, 2, 20, 8), fill=D(ADOBE))
    d.rectangle((15, 1, 20, 2), fill=D(ADOBE))
    d.pieslice((2, 5, 33, 56), 180, 360, fill=D(ADOBE))
    d.pieslice((2, 5, 31, 54), 180, 360, fill=B(ADOBE))
    d.pieslice((6, 9, 20, 30), 190, 280, fill=L(ADOBE))
    d.rectangle((2, 29, 33, 30), fill=D(ADOBE))
    speckle(art, (3, 7, 32, 29), [ADOBE[2], ADOBE[0]], 0.07, "oven")
    # cracks and a patch of straw in the mud
    for a, b in (((8, 14), (10, 18)), ((10, 18), (9, 21)), ((26, 12), (24, 16)), ((28, 20), (30, 23))):
        d.line((a, b), fill=D(ADOBE))
    d.point([(22, 9), (23, 9), (12, 24)], fill=B(STRAW))
    # the arched mouth and its door: planks with two iron bars and a bolt
    d.pieslice((10, 13, 25, 31), 180, 360, fill=D(WOOD))
    d.rectangle((10, 21, 25, 30), fill=D(WOOD))
    d.pieslice((11, 14, 24, 30), 180, 360, fill=B(WOOD))
    d.rectangle((11, 22, 24, 30), fill=B(WOOD))
    for x in (14, 17, 20):
        d.line((x, 16 if x == 17 else 17, x, 30), fill=D(WOOD))
    d.line((12, 18, 12, 30), fill=L(WOOD))
    for y in (21, 27):
        d.rectangle((10, y, 25, y + 1), fill=B(IRON))
        d.line((10, y, 25, y), fill=L(IRON))
        d.point([(12, y), (23, y)], fill=D(IRON))
    d.rectangle((24, 23, 27, 25), fill=B(IRON))
    d.point((27, 24), fill=D(IRON))
    # soot above the mouth, long cold
    d.point([(16, 13), (18, 12), (19, 13), (17, 12)], fill=(150, 122, 104, 255))
    return grounded(outlined(art), (0, 35, 35, 39))


# ---------------------------------------------------------------- the bakery

SHELF = ((215, 144, 78), (165, 105, 66), (87, 53, 51))
SHELF_BACK = (114, 55, 51, 255)
EMBER = ((255, 240, 150), (255, 190, 70), (232, 108, 40))


def loaf(d, x, y, kind):
    """A loaf with its top left at (x, y): 'round' 9 x 6, 'bar' 12 x 4, 'roll' 5 x 4, 'ring' 9 x 6."""
    if kind == "round":
        d.ellipse((x, y, x + 8, y + 6), fill=D(CRUST))
        d.ellipse((x, y, x + 8, y + 5), fill=B(CRUST))
        d.ellipse((x + 1, y + 1, x + 4, y + 2), fill=L(CRUST))
        d.line((x + 3, y + 2, x + 6, y + 2), fill=D(CRUST))
        d.point((x + 2, y + 3), fill=D(CRUST))
    elif kind == "bar":
        d.rounded_rectangle((x, y, x + 12, y + 4), 2, fill=D(CRUST))
        d.rounded_rectangle((x, y, x + 12, y + 3), 2, fill=B(CRUST))
        d.line((x + 2, y + 1, x + 10, y + 1), fill=L(CRUST))
        for sx in (x + 3, x + 6, x + 9):
            d.point((sx, y + 1), fill=D(CRUST))
            d.point((sx + 1, y + 2), fill=D(CRUST))
    elif kind == "roll":
        d.ellipse((x, y, x + 5, y + 4), fill=D(CRUST))
        d.ellipse((x, y, x + 5, y + 3), fill=B(CRUST))
        d.point((x + 1, y + 1), fill=L(CRUST))
    elif kind == "ring":
        d.ellipse((x, y, x + 9, y + 6), fill=B(CRUST))
        d.ellipse((x, y, x + 9, y + 6), outline=D(CRUST))
        d.ellipse((x + 3, y + 2, x + 6, y + 4), fill=SHELF_BACK)
        d.point([(x + 2, y + 1), (x + 3, y + 1), (x + 1, y + 2)], fill=L(CRUST))
        d.point([(x + 4, y), (x + 7, y + 1), (x + 8, y + 3)], fill=(250, 244, 230, 255))


def oven_mouth():
    """The mouth of a lit brick oven in the back wall: an arch of bricks round the fire, the hearth and the
    wood store under it, a hood narrowing up to the flue, 56 x 72."""
    art, d = sheet(56, 72)
    d.polygon([(6, 30), (49, 30), (40, 10), (15, 10)], fill=B(BRICK))
    d.rectangle((19, 0, 36, 11), fill=B(BRICK))
    d.rectangle((1, 28, 54, 71), fill=B(BRICK))
    px = art.load()
    for y in range(0, 72):
        row = y // 3
        for x in range(56):
            if px[x, y][3] and (y % 3 == 2 or (x + (row % 2) * 4) % 8 == 0):
                px[x, y] = D(BRICK)
    for y in range(0, 72, 3):
        for x in range(56):
            if px[x, y][3] and px[x, y] == B(BRICK) and (x + y) % 5 == 0:
                px[x, y] = L(BRICK)
    d.line((19, 0, 19, 11), fill=L(BRICK))
    d.line((36, 0, 36, 11), fill=D(BRICK))
    d.rectangle((3, 27, 52, 29), fill=B(STONE))
    d.line((3, 27, 52, 27), fill=L(STONE))
    d.line((3, 29, 52, 29), fill=D(STONE))
    # the arch of bricks on edge, and the fire inside it
    d.pieslice((9, 32, 46, 70), 180, 360, fill=L(BRICK))
    d.rectangle((9, 51, 46, 54), fill=L(BRICK))
    for a in range(190, 360, 20):
        r = math.radians(a)
        d.line((27.5 + 14 * math.cos(r), 51 + 14 * math.sin(r), 27.5 + 18.5 * math.cos(r), 51 + 18.5 * math.sin(r)), fill=D(BRICK))
    d.pieslice((14, 37, 41, 64), 180, 360, fill=(40, 26, 30, 255))
    d.rectangle((14, 50, 41, 54), fill=(40, 26, 30, 255))
    d.pieslice((16, 41, 39, 64), 180, 360, fill=D(EMBER))
    d.rectangle((16, 51, 39, 54), fill=D(EMBER))
    d.pieslice((19, 45, 36, 64), 180, 360, fill=B(EMBER))
    d.rectangle((19, 52, 36, 54), fill=B(EMBER))
    d.ellipse((23, 48, 32, 58), fill=L(EMBER))
    for x, h in ((18, 4), (21, 7), (25, 9), (29, 8), (33, 6), (36, 3)):
        d.line((x, 53 - h, x, 53), fill=B(EMBER) if h < 6 else L(EMBER))
    loaf(d, 17, 49, "round")
    loaf(d, 29, 50, "roll")
    # the hearth and the logs under it
    d.rectangle((5, 55, 50, 58), fill=B(STONE))
    d.line((5, 55, 50, 55), fill=L(STONE))
    d.line((5, 58, 50, 58), fill=D(STONE))
    d.rectangle((10, 60, 45, 71), fill=(56, 36, 36, 255))
    for x, y in ((12, 66), (18, 66), (24, 66), (30, 66), (36, 66), (15, 62), (21, 62), (27, 62), (33, 62), (39, 62), (42, 66)):
        d.ellipse((x, y, x + 5, y + 4), fill=B(WOOD))
        d.point((x + 2, y + 2), fill=L(WOOD))
        d.point((x + 3, y + 2), fill=D(WOOD))
    # an iron door hung open at the side and soot above the arch
    d.rectangle((47, 40, 52, 53), fill=B(IRON))
    d.line((47, 40, 47, 53), fill=L(IRON))
    d.point([(49, 43), (49, 50)], fill=D(IRON))
    for x, y in ((24, 31), (27, 30), (30, 31), (26, 32), (29, 32)):
        d.point((x, y), fill=(96, 50, 46, 255))
    return outlined(art)


def bread_shelf():
    """A wooden shelf of loaves: round country loaves, long bars, rings and rolls, 64 x 68."""
    art, d = sheet(64, 68)
    d.rectangle((1, 2, 62, 66), fill=D(SHELF))
    d.rectangle((2, 1, 61, 7), fill=B(SHELF))
    d.line((2, 2, 61, 2), fill=L(SHELF))
    d.line((2, 7, 61, 7), fill=D(SHELF))
    d.rectangle((6, 9, 57, 61), fill=SHELF_BACK)
    for x in (3, 58):
        d.rectangle((x, 8, x + 2, 64), fill=B(SHELF))
        d.line((x, 8, x, 64), fill=L(SHELF))
    for y in (25, 43, 61):
        d.rectangle((6, y, 57, y + 2), fill=B(SHELF))
        d.line((6, y, 57, y), fill=L(SHELF))
        d.line((6, y + 3, 57, y + 3), fill=D(SHELF))
    d.rectangle((3, 62, 60, 64), fill=B(SHELF))
    for x in (8, 18, 28, 38, 47):
        loaf(d, x, 18, "round")
        d.point((x + 5, 19), fill=(250, 244, 230, 255))
    for x in (12, 32):
        loaf(d, x + 1, 13, "round")
    basket = ((222, 184, 120), (188, 146, 88), (140, 100, 60))
    for x, lean in ((10, -2), (14, -1), (18, 1), (22, 2)):
        d.rounded_rectangle((x + lean, 27, x + lean + 3, 41), 1, fill=D(CRUST))
        d.rounded_rectangle((x + lean, 27, x + lean + 2, 40), 1, fill=B(CRUST))
        d.point([(x + lean + 1, 30), (x + lean + 1, 34), (x + lean + 1, 38)], fill=L(CRUST))
    d.rectangle((8, 35, 27, 42), fill=B(basket))
    for x in range(9, 27, 2):
        d.line((x, 36, x, 41), fill=D(basket))
    d.line((8, 35, 27, 35), fill=L(basket))
    for x in (30, 43):
        loaf(d, x, 37, "bar")
    loaf(d, 33, 33, "bar")
    for x in (8, 19):
        loaf(d, x, 54, "ring")
        loaf(d, x + 1, 49, "ring")
    for x, y in ((32, 56), (38, 56), (44, 56), (50, 56), (35, 52), (41, 52), (47, 52)):
        loaf(d, x, y, "roll")
    return outlined(art, WOOD_INK)


def flour_sacks():
    """Three flour sacks, the top one open with a scoop in it, flour spilt at their feet, 40 x 40."""
    art, d = sheet(40, 40)

    def sack(x, y, w, h):
        d.rounded_rectangle((x, y + 3, x + w, y + h), 4, fill=D(FLOUR))
        d.rounded_rectangle((x, y + 3, x + w - 2, y + h - 2), 4, fill=B(FLOUR))
        d.line((x + 2, y + 5, x + 2, y + h - 4), fill=L(FLOUR))
        d.polygon([(x + w // 2 - 4, y + 4), (x + w // 2 + 4, y + 4), (x + w // 2 + 2, y), (x + w // 2 - 2, y)], fill=B(FLOUR))
        d.line((x + w // 2 - 3, y + 3, x + w // 2 + 3, y + 3), fill=D(BURLAP))
        d.rectangle((x + 1, y + h // 2 + 1, x + w - 1, y + h // 2 + 3), fill=B(SKY))
        d.line((x + 1, y + h // 2 + 1, x + w - 1, y + h // 2 + 1), fill=L(SKY))
        d.point([(x + w - 4, y + 8), (x + 4, y + h - 3)], fill=D(FLOUR))

    sack(1, 18, 18, 20)
    sack(19, 17, 19, 21)
    d.rounded_rectangle((8, 6, 30, 24), 5, fill=D(BURLAP))
    d.rounded_rectangle((8, 6, 28, 22), 5, fill=B(BURLAP))
    d.line((10, 10, 10, 20), fill=L(BURLAP))
    d.ellipse((9, 3, 29, 11), fill=D(BURLAP))
    d.ellipse((10, 2, 28, 9), fill=(252, 252, 246, 255))
    d.ellipse((13, 3, 20, 6), fill=(255, 255, 255, 255))
    d.line((10, 9, 28, 9), fill=B(BURLAP))
    d.line((21, 0, 24, 5), fill=B(WOOD))
    d.line((22, 0, 25, 5), fill=D(WOOD))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    for x, y in ((3, 39), (8, 39), (30, 39), (36, 39), (12, 38), (25, 39)):
        d.point((x, y), fill=(250, 250, 244, 200))
    return art


def kneading_trough():
    """A wooden kneading trough on splayed legs, a mound of dough in it and a scraper on the rim, 60 x 44."""
    art, d = sheet(60, 44)
    for x0, x1 in ((7, 4), (52, 55)):
        d.line((x0, 26, x1, 42), fill=D(WOOD), width=3)
        d.line((x0 - 1, 26, x1 - 1, 42), fill=B(WOOD))
    for x0, x1 in ((16, 15), (43, 44)):
        d.line((x0, 26, x1, 40), fill=D(WOOD), width=2)
    d.polygon([(2, 12), (57, 12), (51, 29), (8, 29)], fill=B(WOOD))
    d.polygon([(2, 12), (57, 12), (55, 17), (4, 17)], fill=L(WOOD))
    for y in (20, 25):
        d.line((6, y, 53, y), fill=D(WOOD))
    d.line((51, 17, 51, 29), fill=D(WOOD))
    d.line((8, 17, 8, 29), fill=L(WOOD))
    d.line((8, 29, 51, 29), fill=D(WOOD))
    d.polygon([(5, 12), (54, 12), (52, 15), (7, 15)], fill=D(WOOD))
    d.ellipse((10, 4, 46, 16), fill=D(DOUGH))
    d.ellipse((10, 4, 44, 14), fill=B(DOUGH))
    d.ellipse((14, 5, 30, 9), fill=L(DOUGH))
    d.ellipse((34, 7, 50, 15), fill=D(DOUGH))
    d.ellipse((34, 7, 49, 13), fill=B(DOUGH))
    d.point([(38, 9), (39, 8), (40, 8)], fill=L(DOUGH))
    d.line((20, 11, 26, 12), fill=D(DOUGH))
    for x in (4, 9, 49, 53, 30):
        d.point((x, 13), fill=(252, 250, 244, 255))
    d.rectangle((48, 7, 55, 12), fill=B(STONE))
    d.line((48, 7, 55, 7), fill=L(STONE))
    d.rectangle((49, 4, 54, 6), fill=B(WOOD))
    return outlined(art, WOOD_INK)


def peels():
    """Two baker's peels and a long oven brush leaning in a corner, 32 x 64."""
    art, d = sheet(32, 64)
    d.line((4, 63, 9, 14), fill=D(WOOD), width=2)
    d.line((4, 63, 8, 14), fill=B(WOOD))
    d.polygon([(4, 2), (13, 3), (11, 15), (6, 15)], fill=B(STRAW))
    for x in (6, 8, 10):
        d.line((x, 4, x + (1 if x > 8 else 0), 14), fill=D(STRAW))
    d.line((5, 4, 6, 13), fill=L(STRAW))
    d.rectangle((6, 14, 11, 15), fill=B(RED))
    for x_top, x_bot, top, wide, m in ((22, 15, 1, 12, PALE_WOOD), (26, 25, 10, 10, WOOD)):
        d.line((x_bot, 63, x_top, top + 16), fill=D(m), width=2)
        d.line((x_bot, 63, x_top - 1, top + 16), fill=B(m))
        d.rounded_rectangle((x_top - wide // 2, top, x_top + wide // 2, top + 17), 3, fill=D(m))
        d.rounded_rectangle((x_top - wide // 2, top, x_top + wide // 2 - 1, top + 16), 3, fill=B(m))
        d.line((x_top - wide // 2 + 1, top + 2, x_top - wide // 2 + 1, top + 13), fill=L(m))
        d.polygon([(x_top - 2, top + 16), (x_top + 1, top + 16), (x_top, top + 20), (x_top - 1, top + 20)], fill=B(m))
        d.point([(x_top - 1, top + 6), (x_top + 2, top + 9)], fill=(250, 248, 240, 255))
    return grounded(outlined(art, WOOD_INK), (2, 60, 30, 63))


def folded_boat():
    """A folded yellow inflatable boat, two oars across it, a duck float on top and its blank price tag
    still on, 48 x 40."""
    art = Image.new("RGBA", (48, 40), CLEAR)
    boat, d = sheet(48, 40)
    for i, y in enumerate((30, 23, 16)):
        x0, x1 = 2 + i, 45 - i * 2
        d.rounded_rectangle((x0, y, x1, y + 8), 4, fill=D(YELLOW))
        d.rounded_rectangle((x0, y, x1 - 1, y + 6), 4, fill=B(YELLOW))
        d.line((x0 + 3, y + 1, x1 - 4, y + 1), fill=L(YELLOW))
        d.line((x1 - 3, y + 2, x1 - 3, y + 5), fill=D(YELLOW))
        d.rectangle((x0 + 5, y + 3, x0 + 7, y + 4), fill=B(ORANGE))
    d.ellipse((38, 19, 41, 22), fill=(236, 236, 240, 255))
    d.point((39, 20), fill=D(IRON))
    art.alpha_composite(outlined(boat))
    oars, d = sheet(48, 40)
    silver = ((226, 228, 236), (180, 184, 196), (130, 134, 150))
    for a, b in (((6, 15), (40, 18)), ((9, 27), (42, 24))):
        d.line(a + b, fill=B(silver))
        d.line((a[0], a[1] + 1, b[0], b[1] + 1), fill=D(silver))
        d.line((a[0], a[1] - 1, b[0], b[1] - 1), fill=L(silver))
    for cx, cy in ((43, 18), (45, 24)):
        d.ellipse((cx - 4, cy - 3, cx + 4, cy + 3), fill=B(SKY))
        d.ellipse((cx - 3, cy - 2, cx, cy), fill=L(SKY))
    art.alpha_composite(outlined(oars))
    duck, d = sheet(48, 40)
    ring = ((255, 250, 214), (248, 232, 150), (214, 186, 96))
    d.ellipse((14, 4, 34, 16), fill=D(ring))
    d.ellipse((14, 4, 33, 14), fill=B(ring))
    d.ellipse((19, 7, 29, 12), fill=CLEAR)
    d.line((16, 6, 22, 5), fill=L(ring))
    d.ellipse((27, 0, 35, 8), fill=B(ring))
    d.point((29, 2), fill=L(ring))
    d.point((32, 3), fill=INK)
    d.rectangle((35, 4, 37, 6), fill=B(ORANGE))
    d.point((37, 6), fill=D(ORANGE))
    art.alpha_composite(outlined(duck))
    tag, d = sheet(48, 40)
    d.line((10, 25, 9, 30), fill=D(STONE))
    d.polygon([(5, 30), (12, 30), (12, 36), (5, 36), (4, 33)], fill=(250, 250, 244, 255))
    d.point((6, 33), fill=D(STONE))
    d.line((7, 35, 11, 35), fill=(220, 220, 212, 255))
    art.alpha_composite(outlined(tag))
    return grounded(art, (1, 34, 46, 39))


# ---------------------------------------------------------------- the chalet


def perch():
    """A wooden perch for a small bird on a round foot, a seed cup and a bell hanging from the bar, 32 x 56."""
    art, d = sheet(32, 56)
    d.ellipse((5, 47, 26, 55), fill=D(WOOD))
    d.ellipse((5, 46, 26, 53), fill=B(WOOD))
    d.ellipse((8, 47, 17, 50), fill=L(WOOD))
    d.rectangle((15, 10, 16, 50), fill=B(WOOD))
    d.line((15, 10, 15, 50), fill=L(WOOD))
    d.line((16, 10, 16, 50), fill=D(WOOD))
    d.rectangle((3, 9, 28, 11), fill=B(WOOD))
    d.line((3, 9, 28, 9), fill=L(WOOD))
    d.line((3, 11, 28, 11), fill=D(WOOD))
    d.ellipse((1, 8, 4, 12), fill=D(WOOD))
    d.ellipse((27, 8, 30, 12), fill=D(WOOD))
    d.rectangle((3, 12, 9, 16), fill=B(SKY))
    d.line((3, 12, 9, 12), fill=L(SKY))
    d.point([(4, 11), (6, 11), (8, 11), (5, 10)], fill=B(STRAW))
    for y in range(12, 18, 2):
        d.point((24, y), fill=B(IRON))
    d.pieslice((21, 17, 27, 25), 180, 360, fill=B(YELLOW))
    d.rectangle((21, 21, 27, 22), fill=D(YELLOW))
    d.point((22, 19), fill=L(YELLOW))
    d.point((24, 23), fill=D(YELLOW))
    art = outlined(art, WOOD_INK)
    ImageDraw.Draw(art).point([(10, 50), (20, 51), (13, 52)], fill=L(STRAW))
    return art


def cushion(d, box, m, ears=None):
    """A round cushion shaped like a cute creature: a soft ball with a face and little ears."""
    x0, y0, x1, y1 = box
    if ears == "pointed":
        d.polygon([(x0 + 2, y0 + 3), (x0 + 3, y0 - 3), (x0 + 7, y0 + 1)], fill=B(m))
        d.polygon([(x1 - 2, y0 + 3), (x1 - 3, y0 - 3), (x1 - 7, y0 + 1)], fill=D(m))
    elif ears == "round":
        d.ellipse((x0 + 1, y0 - 3, x0 + 6, y0 + 2), fill=B(m))
        d.ellipse((x1 - 6, y0 - 3, x1 - 1, y0 + 2), fill=D(m))
    elif ears == "leaf":
        mid = (x0 + x1) // 2
        d.polygon([(mid, y0 + 1), (mid + 4, y0 - 5), (mid + 3, y0 + 2)], fill=D(m))
    ball(d, box, m)
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2 + 1
    d.point([(cx - 3, cy), (cx + 3, cy), (cx - 3, cy - 1), (cx + 3, cy - 1)], fill=INK)
    d.point([(cx - 1, cy + 2), (cx, cy + 3), (cx + 1, cy + 2)], fill=INK)
    d.point([(cx - 5, cy + 2), (cx + 5, cy + 2)], fill=(240, 150, 160, 255))


def cushions():
    """A pile of round cushions shaped like little creatures, 48 x 36."""
    art = Image.new("RGBA", (48, 36), CLEAR)
    mint = ((176, 232, 170), (120, 200, 120), (74, 148, 92))
    rose = ((255, 196, 206), (240, 146, 168), (192, 96, 124))
    butter = ((255, 240, 168), (246, 210, 96), (204, 160, 60))
    sky = ((190, 226, 250), (128, 186, 236), (82, 132, 196))
    lilac = ((220, 200, 250), (176, 146, 226), (122, 96, 178))
    for box, m, ears in (((1, 18, 19, 35), sky, "round"), ((28, 17, 46, 35), butter, "leaf"), ((13, 20, 33, 35), rose, "pointed"),
                         ((6, 5, 22, 20), mint, "leaf"), ((24, 4, 40, 19), lilac, "round")):
        layer, d = sheet(48, 36)
        cushion(d, box, m, ears)
        art.alpha_composite(outlined(layer))
    return art


def parlotin_sign():
    """A wooden signpost with Parlotín carved into its board and painted, no lettering, 32 x 56."""
    art, d = sheet(32, 56)
    d.rectangle((14, 26, 17, 55), fill=B(WOOD))
    d.line((14, 26, 14, 55), fill=L(WOOD))
    d.line((17, 26, 17, 55), fill=D(WOOD))
    d.rectangle((1, 2, 30, 30), fill=B(PALE_WOOD))
    d.line((1, 2, 30, 2), fill=L(PALE_WOOD))
    d.line((1, 2, 1, 30), fill=L(PALE_WOOD))
    d.line((1, 30, 30, 30), fill=D(PALE_WOOD))
    d.line((30, 2, 30, 30), fill=D(PALE_WOOD))
    d.rounded_rectangle((4, 4, 27, 28), 3, fill=D(PALE_WOOD))
    d.rounded_rectangle((5, 5, 27, 28), 3, fill=(178, 138, 90, 255))
    art = outlined(art, WOOD_INK)
    # Parlotín painted in the sunk panel: the front standing frame of his walking sheet
    walker = Image.open(ASSETS / "actors" / "parlotin.png").convert("RGBA").crop((0, 0, 32, 64))
    walker.putalpha(walker.getchannel("A").point(lambda a: 255 if a == 255 else 0))
    walker = walker.crop(walker.getbbox())
    art.alpha_composite(walker, (16 - walker.width // 2, 27 - walker.height))
    ImageDraw.Draw(art).point([(3, 3), (28, 3), (3, 29), (28, 29)], fill=B(IRON))
    return grounded(art, (8, 53, 23, 55))


# ---------------------------------------------------------------- the pram

FRAME = (32, 64)
FEET = 62
FEET_SHADOW = (42, 43, 53, 102)
PRAM = ((150, 214, 214), (92, 176, 182), (56, 122, 136))
HOOD = ((132, 150, 210), (92, 108, 176), (64, 74, 130))
SKIN = ((252, 224, 196), (240, 200, 166), (206, 156, 124))


def wheel(d, x, y, r=4):
    d.ellipse((x - r, y - r, x + r, y + r), fill=(60, 58, 74, 255))
    d.ellipse((x - r + 2, y - r + 2, x + r - 2, y + r - 2), fill=B(STONE))
    d.point((x, y), fill=D(IRON))
    d.point((x - 1, y - 1), fill=L(STONE))


def rattle(d, x, y):
    d.line((x, y, x, y + 3), fill=D(WOOD))
    d.ellipse((x - 2, y - 3, x + 2, y + 1), fill=B(YELLOW))
    d.point((x - 1, y - 2), fill=L(YELLOW))
    d.point((x + 1, y), fill=B(RED))


def baby_face(d, x, y, side):
    """A baby's head 9 x 8 with its top left at (x, y); `side` 0 front, 1 right, -1 left."""
    d.ellipse((x, y, x + 8, y + 8), fill=B(SKIN))
    d.ellipse((x + 1, y + 1, x + 4, y + 3), fill=L(SKIN))
    hair = (150, 96, 60, 255)
    d.line((x + 3, y, x + 5, y), fill=hair)
    d.point((x + 4, y - 1), fill=hair)
    if side == 0:
        d.point([(x + 2, y + 4), (x + 6, y + 4)], fill=INK)
        d.point([(x + 3, y + 6), (x + 4, y + 7), (x + 5, y + 6)], fill=(200, 90, 90, 255))
        d.point([(x + 1, y + 6), (x + 7, y + 6)], fill=(250, 170, 160, 255))
    else:
        ex = x + (6 if side > 0 else 2)
        d.point((ex, y + 4), fill=INK)
        d.point([(ex + side, y + 6), (ex, y + 7)], fill=(200, 90, 90, 255))
        d.point((ex - side * 2, y + 6), fill=(250, 170, 160, 255))
        d.point((x + (1 if side > 0 else 7), y + 4), fill=D(SKIN))


def pram_frame(view, beat):
    """One frame of the pram: `view` down, right, up or left; `beat` 0 at rest, 1 and 2 the rattle shaken."""
    if view == "left":
        return ImageOps.mirror(pram_frame("right", beat))
    art = Image.new("RGBA", FRAME, CLEAR)
    ImageDraw.Draw(art).ellipse((FRAME[0] // 2 - 10, FEET - 3, FRAME[0] // 2 + 9, FEET + 1), fill=FEET_SHADOW)
    body, d = sheet(*FRAME)
    bob = 1 if beat else 0
    if view == "down":
        d.rectangle((8, 27, 23, 28), fill=B(IRON))
        d.pieslice((4, 30, 27, 56), 180, 360, fill=B(HOOD))
        d.pieslice((4, 30, 27, 56), 180, 270, fill=L(HOOD))
        d.pieslice((7, 33, 24, 56), 180, 360, fill=D(HOOD))
        baby_face(d, 11, 34 - bob, 0)
        d.rounded_rectangle((4, 42, 27, 55), 5, fill=D(PRAM))
        d.rounded_rectangle((4, 42, 26, 53), 5, fill=B(PRAM))
        d.line((7, 43, 24, 43), fill=L(PRAM))
        d.line((6, 47, 25, 47), fill=D(PRAM))
        d.point([(9, 50), (15, 50), (21, 50)], fill=L(PRAM))
        d.point([(10, 42), (11, 42), (20, 42), (21, 42)], fill=B(SKIN))
        rattle(d, 22 if beat != 2 else 9, 37 - bob * 2)
        wheel(d, 8, 57)
        wheel(d, 23, 57)
    elif view == "right":
        d.line((9, 44, 4, 28), fill=B(IRON), width=2)
        d.rectangle((2, 27, 6, 28), fill=(60, 58, 74, 255))
        d.rounded_rectangle((5, 41, 27, 54), 6, fill=D(PRAM))
        d.rounded_rectangle((5, 41, 26, 52), 6, fill=B(PRAM))
        d.line((9, 42, 24, 42), fill=L(PRAM))
        d.line((7, 46, 26, 46), fill=D(PRAM))
        baby_face(d, 15, 33 - bob, 1)
        d.pieslice((5, 29, 25, 53), 180, 270, fill=B(HOOD))
        d.pieslice((5, 29, 25, 53), 180, 225, fill=L(HOOD))
        for a in (200, 230, 255):
            r = math.radians(a)
            d.line((15, 41, 15 + 10 * math.cos(r), 41 + 12 * math.sin(r)), fill=D(HOOD))
        d.point([(22, 41), (23, 41)], fill=B(SKIN))
        rattle(d, 24 + (beat == 2), 36 - bob * 2)
        d.line((9, 55, 23, 55), fill=B(IRON))
        wheel(d, 9, 57)
        wheel(d, 23, 57)
    else:
        d.pieslice((4, 30, 27, 58), 180, 360, fill=B(HOOD))
        d.pieslice((4, 30, 27, 58), 180, 250, fill=L(HOOD))
        for x in (10, 15, 21):
            d.line((x, 32, x, 43), fill=D(HOOD))
        d.rounded_rectangle((4, 43, 27, 55), 5, fill=D(PRAM))
        d.rounded_rectangle((4, 43, 26, 53), 5, fill=B(PRAM))
        d.line((7, 44, 24, 44), fill=L(PRAM))
        rattle(d, 24 + (beat == 1) - (beat == 2), 33 - bob)
        d.line((8, 40, 8, 30), fill=B(IRON))
        d.line((23, 40, 23, 30), fill=B(IRON))
        d.rectangle((6, 28, 25, 30), fill=(60, 58, 74, 255))
        d.line((7, 28, 24, 28), fill=(96, 94, 110, 255))
        wheel(d, 8, 57)
        wheel(d, 23, 57)
    art.alpha_composite(outlined(body))
    return art


def pram():
    """The pram's sheet in the layout of the walking sheets: 4 frames by 4 rows (down, right, up, left)."""
    sheet_ = Image.new("RGBA", (4 * FRAME[0], 4 * FRAME[1]), CLEAR)
    for row, view in enumerate(("down", "right", "up", "left")):
        for at, beat in enumerate((0, 1, 0, 2)):
            sheet_.alpha_composite(pram_frame(view, beat), (at * FRAME[0], row * FRAME[1]))
    return sheet_


def parlotin_portrait():
    """Parlotín's dialogue portrait: his fight picture six times its size, on a clear ground like the people's,
    standing on the bottom edge, 440 x 440."""
    creature = Image.open(ASSETS / "creatures" / "parlotin.png").convert("RGBA")
    creature = creature.crop(creature.getbbox())
    big = creature.resize((creature.width * 6, creature.height * 6), Image.NEAREST)
    out = Image.new("RGBA", (440, 440), CLEAR)
    out.alpha_composite(big, ((440 - big.width) // 2, 440 - big.height - 8))
    return out


# ---------------------------------------------------------------- the café


def doughnut(d, x, y, glaze):
    """A glazed doughnut 7 x 4 seen from the side with chocolate sprinkles."""
    d.ellipse((x, y, x + 6, y + 4), fill=D(CRUST))
    d.ellipse((x, y, x + 6, y + 3), fill=B(glaze))
    d.point((x + 1, y + 1), fill=L(glaze))
    d.line((x + 2, y + 1, x + 4, y + 1), fill=D(glaze))
    d.point([(x + 1, y + 2), (x + 5, y + 1), (x + 3, y)], fill=(92, 52, 40, 255))


def doughnut_counter():
    """A café counter painted mint with a white marble top and a two-tier cake stand of pink and green glazed doughnuts on
    it, 32 x 36."""
    art, d = sheet(32, 36)
    mint = ((190, 232, 210), (128, 196, 170), (76, 140, 122))
    d.rectangle((0, 18, 31, 35), fill=INK)
    d.rectangle((0, 19, 31, 22), fill=(244, 242, 236, 255))
    d.line((0, 19, 31, 19), fill=(255, 255, 255, 255))
    d.point([(5, 20), (6, 21), (19, 20), (24, 21)], fill=(206, 204, 212, 255))
    d.line((0, 22, 31, 22), fill=(190, 188, 196, 255))
    d.rectangle((0, 23, 31, 34), fill=B(mint))
    for x in range(2, 32, 4):
        d.line((x, 24, x, 33), fill=D(mint))
        d.line((x + 1, 24, x + 1, 33), fill=L(mint))
    d.line((0, 34, 31, 34), fill=D(mint))
    # the cake stand: two round plates on a stem, doughnuts on each
    pink = ((255, 196, 214), (240, 136, 172), (196, 90, 130))
    green = ((196, 240, 170), (130, 206, 120), (80, 150, 90))
    d.rectangle((15, 4, 16, 18), fill=(196, 196, 206, 255))
    d.ellipse((5, 15, 26, 19), fill=INK)
    d.ellipse((6, 15, 25, 18), fill=(250, 250, 252, 255))
    for x, g in ((7, pink), (13, green), (19, pink)):
        doughnut(d, x, 11, g)
    d.ellipse((9, 8, 22, 11), fill=INK)
    d.ellipse((10, 8, 21, 10), fill=(250, 250, 252, 255))
    for x, g in ((10, green), (15, pink)):
        doughnut(d, x, 4, g)
    d.ellipse((14, 1, 17, 3), fill=(196, 196, 206, 255))
    return art


def flour_pair():
    """Two flour sacks lying one on the other, tied at both ends, a scoop and a little spilt flour on top,
    32 x 36."""
    art, d = sheet(32, 36)

    def sack(x0, y0, x1, y1):
        d.rounded_rectangle((x0, y0, x1, y1), 5, fill=D(FLOUR))
        d.rounded_rectangle((x0, y0, x1, y1 - 2), 5, fill=B(FLOUR))
        d.line((x0 + 4, y0 + 1, x1 - 4, y0 + 1), fill=L(FLOUR))
        for x in (x0 + 5, x1 - 6):
            d.rectangle((x, y0 + 1, x + 1, y1 - 1), fill=B(SKY))
            d.line((x, y0 + 1, x, y1 - 1), fill=L(SKY))
        for x, side in ((x0, -1), (x1, 1)):
            d.polygon([(x, y0 + 3), (x + side * 3, y0 + 1), (x + side * 3, y0 + 6), (x, y0 + 5)], fill=B(BURLAP))
        d.point([(x0 + 10, y1 - 3), (x1 - 10, y0 + 4)], fill=D(FLOUR))

    sack(2, 22, 29, 35)
    sack(5, 12, 26, 24)
    # a heap of spilt flour on the top sack and the scoop lying in it
    d.ellipse((10, 9, 21, 14), fill=(250, 250, 246, 255))
    d.ellipse((12, 9, 17, 11), fill=(255, 255, 255, 255))
    d.polygon([(14, 10), (20, 7), (23, 10), (17, 13)], fill=(196, 200, 210, 255))
    d.line((15, 11, 20, 8), fill=(150, 156, 170, 255))
    d.line((22, 8, 28, 5), fill=B(WOOD))
    d.line((23, 9, 29, 6), fill=D(WOOD))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    for x in (1, 6, 24, 30):
        d.point((x, 35), fill=(250, 250, 244, 200))
    return art


def cuckoo_clock():
    """A wall piece: a small cuckoo clock, a carved wooden house with a pitched roof, a round face, the little
    door open with the bird out, a pendulum and two pine-cone weights on chains, 32 x 32."""
    art, d = sheet(32, 32)
    dark_wood = ((176, 112, 72), (124, 76, 50), (82, 48, 38))
    d.polygon([(16, 0), (27, 8), (5, 8)], fill=B(dark_wood))
    d.line((16, 0, 27, 8), fill=D(dark_wood))
    d.line((16, 0, 5, 8), fill=L(dark_wood))
    for x in range(7, 26, 3):
        d.point((x, 8), fill=L(dark_wood))
    d.rectangle((8, 8, 24, 21), fill=B(dark_wood))
    d.line((8, 8, 8, 21), fill=L(dark_wood))
    d.line((24, 8, 24, 21), fill=D(dark_wood))
    # the little door with the bird
    d.rectangle((14, 3, 18, 7), fill=(40, 26, 24, 255))
    d.rectangle((18, 3, 19, 7), fill=L(dark_wood))
    d.ellipse((14, 4, 17, 7), fill=(250, 214, 90, 255))
    d.point((13, 5), fill=(236, 130, 50, 255))
    d.point((15, 5), fill=INK)
    # the face
    d.ellipse((11, 10, 21, 20), fill=(250, 246, 230, 255))
    d.arc((11, 10, 21, 20), 0, 360, fill=D(dark_wood))
    for a in range(0, 360, 90):
        r = math.radians(a)
        d.point((16 + 3.6 * math.cos(r), 15 + 3.6 * math.sin(r)), fill=(120, 90, 70, 255))
    d.line((16, 15, 16, 12), fill=INK)
    d.line((16, 15, 18, 15), fill=INK)
    # a carved leaf on each side and the base
    for x in (9, 22):
        d.point([(x, 11), (x, 13), (x + (1 if x < 16 else -1), 12)], fill=(96, 150, 80, 255))
    d.rectangle((7, 21, 25, 22), fill=D(dark_wood))
    # the pendulum and the weights on their chains
    d.line((16, 23, 16, 28), fill=(214, 176, 80, 255))
    d.ellipse((14, 27, 18, 31), fill=(240, 200, 90, 255))
    d.point((15, 28), fill=(255, 240, 170, 255))
    for x, low in ((11, 29), (21, 27)):
        for y in range(23, low - 4, 2):
            d.point((x, y), fill=(150, 150, 160, 255))
        d.ellipse((x - 1, low - 4, x + 1, low), fill=B(dark_wood))
        d.point((x, low - 3), fill=L(dark_wood))
    return outlined(art, WOOD_INK)


def ages_of_bread():
    """A wall piece: a small poster of the ages of bread, three pictures in a row and no letters: a grey loaf
    gone hard as stone, a brown toasted slice and a pink glazed doughnut, 32 x 32."""
    art, d = sheet(32, 32)
    d.rectangle((1, 5, 30, 26), fill=(250, 244, 226, 255))
    d.rectangle((1, 5, 30, 7), fill=(214, 160, 96, 255))
    d.line((1, 25, 30, 25), fill=(226, 214, 190, 255))
    for x in (2, 29):
        d.point((x, 6), fill=B(RED))
    # the loaf gone to stone: grey, cracked
    stone = ((196, 196, 200), (150, 150, 158), (104, 104, 114))
    d.ellipse((3, 13, 11, 20), fill=D(stone))
    d.ellipse((3, 13, 10, 19), fill=B(stone))
    d.point([(5, 14), (6, 14)], fill=L(stone))
    d.line((6, 16, 8, 18), fill=D(stone))
    d.line((8, 15, 9, 16), fill=D(stone))
    # the toasted slice
    d.rounded_rectangle((12, 12, 19, 20), 2, fill=(120, 70, 40, 255))
    d.rectangle((13, 14, 18, 19), fill=(196, 130, 70, 255))
    d.point([(14, 15), (16, 17)], fill=(170, 100, 54, 255))
    # the pink glazed doughnut
    d.ellipse((21, 13, 28, 20), fill=D(CRUST))
    d.ellipse((21, 13, 28, 19), fill=(240, 136, 172, 255))
    d.ellipse((23, 15, 26, 17), fill=(250, 244, 226, 255))
    d.point([(22, 15), (27, 16), (24, 14)], fill=(255, 220, 232, 255))
    # little dots between them, left to right
    for x in (11, 20):
        d.point((x, 22), fill=(170, 150, 120, 255))
    d.point((15, 23), fill=(170, 150, 120, 255))
    return outlined(art, WOOD_INK)


def blackboard():
    """A blackboard on the wall in a wooden frame, a chalk sun and squiggles and no words, 32 x 32."""
    art, d = sheet(32, 32)
    d.rectangle((2, 4, 29, 27), fill=B(SHELF))
    d.line((2, 4, 29, 4), fill=L(SHELF))
    d.line((2, 4, 2, 27), fill=L(SHELF))
    d.rectangle((4, 6, 27, 25), fill=(52, 70, 62, 255))
    d.line((5, 7, 26, 7), fill=(64, 86, 76, 255))
    chalk = (236, 238, 228, 255)
    dim = (170, 186, 176, 255)
    d.ellipse((6, 9, 11, 14), outline=chalk)
    for a in range(0, 360, 45):
        r = math.radians(a)
        d.point((8.5 + 4.2 * math.cos(r), 11.5 + 4.2 * math.sin(r)), fill=chalk)
    for y, x0, x1 in ((10, 14, 25), (14, 14, 22), (18, 7, 24), (22, 7, 18)):
        for x in range(x0, x1):
            d.point((x, y + (1 if (x // 2) % 2 else 0)), fill=dim if y > 16 else chalk)
    d.rectangle((5, 25, 26, 27), fill=D(SHELF))
    d.point([(20, 24), (21, 24)], fill=chalk)
    return outlined(art, WOOD_INK)


def wall_plants():
    """Plants on a little wall shelf, ivy trailing down from two pots, 32 x 32."""
    art, d = sheet(32, 32)
    d.rectangle((1, 11, 30, 12), fill=B(SHELF))
    d.line((1, 11, 30, 11), fill=L(SHELF))
    d.point([(4, 13), (27, 13)], fill=D(SHELF))
    pot = ((236, 150, 110), (204, 110, 76), (150, 74, 56))
    for x in (4, 18):
        d.polygon([(x, 4), (x + 9, 4), (x + 8, 10), (x + 1, 10)], fill=B(pot))
        d.line((x, 4, x + 9, 4), fill=L(pot))
        d.line((x + 8, 5, x + 7, 10), fill=D(pot))
    leaves = Image.new("RGBA", art.size, CLEAR)
    ld = ImageDraw.Draw(leaves)
    for start, end in (((5, 10), (3, 28)), ((13, 10), (14, 22)), ((19, 10), (18, 30)), ((27, 10), (29, 21))):
        steps = end[1] - start[1]
        for i in range(steps + 1):
            x = round(start[0] + (end[0] - start[0]) * i / steps + math.sin(i / 2.5) * 1.5)
            y = start[1] + i
            ld.point((x, y), fill=D(LEAF))
            if i % 4 == 2:
                side = 1 if (i // 4) % 2 else -1
                ld.ellipse((x + side * 2 - 2, y - 1, x + side * 2 + 1, y + 2), fill=B(LEAF))
                ld.point((x + side * 2 - 1, y), fill=L(LEAF))
    for x, y in ((5, 1), (9, 0), (12, 2), (19, 1), (23, 0), (26, 2)):
        ld.ellipse((x - 3, y, x + 2, y + 4), fill=B(LEAF))
        ld.point([(x - 2, y + 1), (x - 1, y + 1)], fill=L(LEAF))
    art = outlined(art)
    art.alpha_composite(outlined(leaves, (36, 70, 48, 255)))
    return art


# ---------------------------------------------------------------- buildings


def recoloured(im, black, mid, white):
    """`im` in a new ramp of colour by its lightness, its alpha kept."""
    out = ImageOps.colorize(ImageOps.grayscale(im.convert("RGB")), black=black, mid=mid, white=white).convert("RGBA")
    out.putalpha(im.getchannel("A"))
    return out


def padel():
    """A padel court from above in the manner of court_6: blue turf, white lines, the net across the middle,
    glass walls at both ends and mesh along the sides, on grey paving inside the same stone kerb, 192 x 96."""
    court = Image.open(BUILDINGS / "court_6.png").convert("RGBA")
    art = court.copy()
    d = ImageDraw.Draw(art)
    # grey paving slabs where the brick surround was
    slab = ((206, 208, 212), (176, 180, 186), (138, 142, 152))
    d.rectangle((5, 5, 186, 90), fill=B(slab))
    for y in range(5, 91, 8):
        d.line((5, y, 186, y), fill=D(slab))
        d.line((5, y + 1, 186, y + 1), fill=L(slab))
        for x in range(5 + (y // 8 % 2) * 6, 187, 12):
            d.line((x, y, x, y + 7), fill=D(slab))
            d.line((x + 1, y + 1, x + 1, y + 7), fill=L(slab))
    speckle(art, (5, 5, 186, 90), [slab[2]], 0.03, "paving")
    x0, y0, x1, y1 = 22, 11, 169, 84
    turf = ((86, 150, 222), (58, 118, 200), (44, 92, 168))
    for x in range(x0, x1 + 1):
        d.line((x, y0, x, y1), fill=B(turf) if ((x - x0) // 12) % 2 == 0 else D(turf))
    speckle(art, (x0, y0, x1, y1), [turf[0], turf[2]], 0.06, "padel")
    white = (244, 246, 240, 255)
    mid = (x0 + x1) // 2
    serve = round((x1 - x0) * 0.3475)
    d.line((mid - serve, y0, mid - serve, y1), fill=white)
    d.line((mid + serve, y0, mid + serve, y1), fill=white)
    d.line((mid - serve, (y0 + y1) // 2, mid + serve, (y0 + y1) // 2), fill=white)
    # the net and its posts
    d.line((mid, y0 - 2, mid, y1 + 2), fill=(40, 44, 56, 255))
    d.line((mid + 1, y0 - 2, mid + 1, y1 + 2), fill=(90, 96, 110, 255))
    for y in range(y0, y1, 2):
        d.point((mid + 1, y), fill=(200, 204, 210, 255))
    d.line((mid - 1, y0 - 2, mid - 1, y1 + 2), fill=white)
    for y in (y0 - 3, y1 + 2):
        d.rectangle((mid - 1, y, mid + 1, y + 1), fill=INK)
    # walls: glass at the ends and wrapping the corners, mesh along the sides
    glass = (186, 232, 244, 255)
    glass_dark = (120, 180, 204, 255)
    frame = (60, 66, 80, 255)
    for x in (x0 - 4, x1 + 1):
        d.rectangle((x, y0 - 4, x + 3, y1 + 4), fill=frame)
        d.rectangle((x + 1, y0 - 3, x + 2, y1 + 3), fill=glass)
        for y in range(y0 + 6, y1, 14):
            d.line((x + 1, y, x + 2, y - 2), fill=(255, 255, 255, 255))
        for y in range(y0 + 12, y1, 18):
            d.line((x, y, x + 3, y), fill=frame)
    for y in (y0 - 4, y1 + 1):
        d.rectangle((x0 - 4, y, x1 + 4, y + 3), fill=frame)
        for x in range(x0, x1 + 1):
            corner = x < x0 + 20 or x > x1 - 20
            for dy in (1, 2):
                if corner:
                    d.point((x, y + dy), fill=glass if dy == 1 else glass_dark)
                elif (x + dy) % 2 == 0:
                    d.point((x, y + dy), fill=(176, 182, 194, 255))
        for x in range(x0 - 4, x1 + 5, 16):
            d.rectangle((x, y, x + 1, y + 3), fill=(36, 38, 50, 255))
    # the shadow the near wall throws on the paving
    shade = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(shade).rectangle((x0 - 3, y1 + 5, x1 + 5, y1 + 6), fill=(30, 34, 44, 70))
    art.alpha_composite(shade)
    return art


def greenish(c):
    return c[1] > c[0] + 12 and c[1] >= c[2] - 10


def bluish(c):
    return c[2] > c[0] + 20 and c[2] > c[1] + 5


def reddish(c):
    return c[0] > c[1] + 40 and c[0] > c[2] + 30


def whitewash(c):
    return min(c[:3]) > 196 and max(c[:3]) - min(c[:3]) < 40


def lightness(c):
    return (0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]) / 255


def ramped(t, black, mid, white):
    """The colour at lightness `t` (0..1) on a ramp from `black` through `mid` to `white`."""
    a, b, f = (black, mid, t * 2) if t < 0.5 else (mid, white, t * 2 - 1)
    return tuple(round(x + (y - x) * f) for x, y in zip(a, b)) + (255,)


def retint(art, box, test, black, mid, white, lift=0.0):
    """Every solid pixel of `box` that passes `test` taken to a new ramp by its lightness (plus `lift`)."""
    px = art.load()
    x0, y0, x1, y1 = box
    for y in range(max(y0, 0), min(y1 + 1, art.height)):
        for x in range(max(x0, 0), min(x1 + 1, art.width)):
            c = px[x, y]
            if c[3] and test(c):
                px[x, y] = ramped(min(1.0, max(0.0, lightness(c) + lift)), black, mid, white)[:3] + (c[3],)


def smoke(d, x, y):
    """A thread of smoke rising from (x, y): soft puffs drifting right as they rise."""
    for i, (dx, dy, r) in enumerate(((0, 0, 3), (2, -5, 3), (5, -9, 4), (9, -13, 3), (13, -16, 2))):
        tone = 236 - i * 6
        d.ellipse((x + dx - r, y + dy - r, x + dx + r, y + dy + r), fill=(tone, tone, tone + 4, 240 - i * 30))


def bakery():
    """The village bakery, from farm_5: a browner roof, blue shutters, a tall whitewashed chimney with a
    thread of smoke, a shop window of loaves, a hanging sign with a loaf painted on it, 160 x 132."""
    farm = Image.open(BUILDINGS / "farm_5.png").convert("RGBA")
    up = 24
    art = Image.new("RGBA", (160, farm.height + up), CLEAR)
    art.alpha_composite(farm, (0, up))
    retint(art, (0, up, 159, up + 62), reddish, (70, 40, 34), (166, 96, 60), (236, 176, 120))
    retint(art, (60, up + 70, 100, up + 108), greenish, (54, 30, 24), (132, 84, 52), (206, 150, 96))
    retint(art, (0, up + 66, 159, up + 98), greenish, (24, 36, 70), (66, 104, 170), (150, 190, 230))
    d = ImageDraw.Draw(art)
    # the chimney: wide, whitewashed, a brick cap, over the farm's own
    cx0, cx1, top = 116, 146, 14
    d.rectangle((cx0, top, cx1, up + 30), fill=INK)
    d.rectangle((cx0 + 1, top + 6, cx1 - 1, up + 30), fill=(238, 236, 222, 255))
    d.line((cx0 + 2, top + 7, cx0 + 2, up + 29), fill=(252, 252, 244, 255))
    d.rectangle((cx1 - 4, top + 7, cx1 - 1, up + 30), fill=(200, 196, 182, 255))
    d.rectangle((cx0 - 2, top, cx1 + 2, top + 6), fill=INK)
    d.rectangle((cx0 - 1, top + 1, cx1 + 1, top + 5), fill=B(BRICK))
    d.line((cx0 - 1, top + 1, cx1 + 1, top + 1), fill=L(BRICK))
    d.line((cx0 - 1, top + 5, cx1 + 1, top + 5), fill=D(BRICK))
    for x in range(cx0 + 3, cx1, 6):
        d.line((x, top + 2, x, top + 4), fill=D(BRICK))
    d.rectangle((cx0 + 8, top - 2, cx1 - 8, top), fill=INK)
    d.rectangle((cx0 + 9, top - 1, cx1 - 9, top), fill=(60, 50, 52, 255))
    d.line((cx0 + 1, up + 30, cx1 - 1, up + 30), fill=(150, 120, 100, 255))
    d.line((cx0 + 1, up + 29, cx1 - 1, up + 29), fill=(200, 196, 182, 255))
    speckle(art, (cx0 + 3, top + 8, cx1 - 5, up + 27), [(214, 210, 196), (226, 222, 208)], 0.12, "chimney")
    haze = Image.new("RGBA", art.size, CLEAR)
    smoke(ImageDraw.Draw(haze), 131, top - 5)
    art.alpha_composite(haze)
    d = ImageDraw.Draw(art)
    # the right window becomes the shop window: warm light and loaves on the sill
    wx0, wy0, wx1, wy1 = 129, up + 76, 139, up + 88
    d.rectangle((wx0, wy0, wx1, wy1), fill=(250, 214, 140, 255))
    d.rectangle((wx0, wy0, wx1, wy0 + 3), fill=(255, 236, 180, 255))
    d.line(((wx0 + wx1) // 2, wy0, (wx0 + wx1) // 2, wy1), fill=(120, 76, 56, 255))
    d.rectangle((126, up + 87, 143, up + 94), fill=(150, 96, 60, 255))
    d.line((126, up + 87, 143, up + 87), fill=(196, 140, 90, 255))
    for x, kind in ((127, "round"), (135, "round")):
        loaf(d, x, up + 85, kind)
    loaf(d, 131, up + 89, "bar")
    # a hanging sign: an iron arm out from the wall and a round board with a loaf painted on it
    d.rectangle((99, up + 68, 117, up + 69), fill=INK)
    d.line((100, up + 70, 104, up + 66), fill=INK)
    d.point([(104, up + 70), (114, up + 70)], fill=INK)
    d.line((104, up + 70, 104, up + 72), fill=INK)
    d.line((114, up + 70, 114, up + 72), fill=INK)
    d.ellipse((100, up + 72, 118, up + 88), fill=WOOD_INK)
    d.ellipse((101, up + 73, 117, up + 87), fill=B(PALE_WOOD))
    d.ellipse((102, up + 74, 108, up + 78), fill=L(PALE_WOOD))
    d.arc((101, up + 73, 117, up + 87), 0, 90, fill=D(PALE_WOOD))
    loaf(d, 104, up + 77, "round")
    d.ellipse((104, up + 77, 112, up + 83), outline=WOOD_INK)
    # a basket of loaves on a stool by the door
    d.rectangle((96, up + 99, 110, up + 106), fill=INK)
    d.rectangle((97, up + 100, 109, up + 105), fill=(188, 146, 88, 255))
    for x in range(98, 109, 2):
        d.line((x, up + 101, x, up + 105), fill=(140, 100, 60, 255))
    loaf(d, 97, up + 95, "round")
    loaf(d, 103, up + 96, "roll")
    return art


def awning(d, x0, x1, y0, y1, a, b):
    """A striped awning from x0 to x1, its scalloped edge at y1."""
    d.polygon([(x0 + 2, y0), (x1 - 2, y0), (x1, y1 - 2), (x0, y1 - 2)], fill=INK)
    for x in range(x0 + 1, x1):
        stripe = a if ((x - x0) // 5) % 2 == 0 else b
        top = y0 + 1 + (1 if x < x0 + 3 or x > x1 - 3 else 0)
        d.line((x, top, x, y1 - 3), fill=rgba(stripe))
        if (x - x0) % 5 in (1, 2, 3):
            d.point((x, y1 - 2), fill=rgba(stripe))
        d.point((x, y0 + 1), fill=rgba(tuple(min(255, c + 30) for c in stripe)))
    for x in range(x0, x1 + 1, 5):
        d.point((x, y1 - 2), fill=INK)


def pan_era():
    """Pan-Era, a village café, from casa_5 with its door where casa_5 has it: a tiled roof, sage walls, two
    tall many-paned windows with flower boxes under a plain teal canopy with a scalloped cream trim, a teal
    door, mustard shutters on the right, a little blackboard by the door, a board over the shutters reading only PAN-ERA, 160 x 112."""
    art = Image.open(BUILDINGS / "casa_5.png").convert("RGBA")
    retint(art, (0, 0, 159, 63), lambda c: not reddish(c) and max(c[:3]) > 60, (70, 38, 36), (150, 78, 58), (214, 132, 98))
    retint(art, (110, 70, 159, 102), greenish, (90, 60, 20), (204, 150, 52), (244, 210, 118))
    retint(art, (66, 74, 94, 110), bluish, (18, 46, 52), (40, 112, 112), (120, 190, 178))
    retint(art, (0, 64, 159, 104), whitewash, (92, 116, 88), (168, 190, 150), (222, 234, 204), lift=-0.06)
    d = ImageDraw.Draw(art)
    sage = art.getpixel((150, 90))
    grain = art.getpixel((152, 84))[:3]
    # the old windows on the left go under plain wall
    d.rectangle((5, 66, 65, 103), fill=sage)
    speckle(art, (5, 66, 65, 103), [grain], 0.08, "pan-era-wall")
    # two tall windows of small panes, white frames, a flower box under each
    frame = (246, 244, 236, 255)
    glass = (250, 226, 160, 255)
    for x0 in (10, 38):
        x1 = x0 + 18
        d.rectangle((x0 - 1, 70, x1 + 1, 99), fill=INK)
        d.rectangle((x0, 71, x1, 98), fill=frame)
        d.rectangle((x0 + 2, 73, x1 - 2, 96), fill=glass)
        d.rectangle((x0 + 2, 73, x1 - 2, 77), fill=(255, 240, 196, 255))
        for x in (x0 + 7, x0 + 12):
            d.line((x, 73, x, 96), fill=frame)
        for y in (80, 88):
            d.line((x0 + 2, y, x1 - 2, y), fill=frame)
        d.point([(x0 + 4, 84), (x0 + 14, 92)], fill=(214, 160, 96, 255))
        d.rectangle((x0 - 2, 98, x1 + 2, 102), fill=WOOD_INK)
        d.rectangle((x0 - 1, 99, x1 + 1, 101), fill=B(SHELF))
        for k, x in enumerate(range(x0 - 1, x1 + 2, 3)):
            d.point((x, 97), fill=D(LEAF))
            d.point((x + 1, 96 + k % 2), fill=(236, 80, 90, 255) if k % 2 else (250, 210, 80, 255))
    # a plain teal canopy over the windows with a scalloped cream trim
    teal = ((96, 186, 180), (40, 132, 132), (24, 84, 88))
    d.polygon([(5, 62), (67, 62), (69, 70), (3, 70)], fill=INK)
    d.polygon([(6, 63), (66, 63), (67, 69), (5, 69)], fill=B(teal))
    d.line((6, 63, 66, 63), fill=L(teal))
    for x in range(4, 68, 6):
        d.pieslice((x, 67, x + 6, 73), 0, 180, fill=INK)
        d.pieslice((x + 1, 67, x + 5, 72), 0, 180, fill=(246, 238, 214, 255))
    d.line((66, 75, 66, 94), fill=sage)
    # a small flat canopy over the door
    d.rectangle((64, 70, 96, 74), fill=INK)
    d.rectangle((65, 71, 95, 73), fill=B(teal))
    d.line((65, 71, 95, 71), fill=L(teal))
    # the blank post of casa_5 goes: plain wall and its stone base drawn over it
    d.rectangle((102, 88, 113, 101), fill=sage)
    speckle(art, (102, 88, 113, 101), [grain], 0.08, "pan-era")
    d.rectangle((98, 102, 113, 112), fill=CLEAR)
    art.alpha_composite(art.crop((40, 102, 56, 112)), (98, 102))
    d.polygon([(100, 92), (111, 92), (113, 111), (98, 111)], fill=WOOD_INK)
    d.rectangle((101, 93, 110, 105), fill=(52, 70, 62, 255))
    chalk = (236, 238, 228, 255)
    d.rectangle((103, 99, 107, 103), outline=chalk)
    d.point([(108, 100), (109, 101), (108, 102)], fill=chalk)
    d.point([(104, 97), (105, 96), (106, 97), (105, 95)], fill=(200, 210, 200, 255))
    d.line((100, 106, 111, 106), fill=B(WOOD))
    # the name board over the shutters, cream capitals on teal
    d.rectangle((103, 64, 151, 75), fill=INK)
    d.rectangle((104, 65, 150, 74), fill=B(teal))
    d.line((104, 65, 150, 65), fill=L(teal))
    d.line((104, 74, 150, 74), fill=D(teal))
    x = 107
    for letter in "PAN-ERA":
        rows = GLYPHS[letter]
        for row, bits in enumerate(rows):
            for col, bit in enumerate(bits):
                if bit == "1":
                    d.point((x + col, 66 + row), fill=(250, 240, 210, 255))
        x += len(rows[0]) + 1
    return art


def bricks(art, box, m, seed, course=4, length=9):
    """Fills `box` with running-bond bricks in the three tones of `m`."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    d.rectangle(box, fill=B(m))
    rng = random.Random(seed)
    for y in range(y0, y1 + 1, course):
        d.line((x0, y + course - 1, x1, y + course - 1), fill=D(m))
        shift = (length // 2) * (((y - y0) // course) % 2)
        for x in range(x0 - shift, x1 + 1, length):
            if x >= x0:
                d.line((x, y, x, y + course - 2), fill=D(m))
            if rng.random() < 0.35:
                d.line((max(x + 1, x0), y, min(x + length - 2, x1), y), fill=L(m))


def clock(d, cx, cy, r):
    """A plain round clock: a white face, a dark rim, hour dots and two hands, no figures."""
    d.ellipse((cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1), fill=INK)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(250, 248, 236, 255))
    d.arc((cx - r, cy - r, cx + r, cy + r), 20, 200, fill=(214, 210, 196, 255))
    for a in range(0, 360, 90):
        t = math.radians(a)
        d.point((round(cx + (r - 1) * math.cos(t)), round(cy + (r - 1) * math.sin(t))), fill=INK)
    d.line((cx, cy, cx, cy - r + 2), fill=INK)
    d.line((cx, cy, cx + r - 3, cy + 1), fill=INK)
    d.point((cx, cy), fill=B(RED))


def halt():
    """A small railway halt: a low brick and plaster building under a slate roof, a canopy with a white
    fretted valance on iron posts, a clock hanging from it, a bench and a ticket window, a platform edge
    at its foot; no letters, 128 x 104."""
    art, d = sheet(128, 104)
    # the slate roof, cut from farm_5's tiles
    roof = Image.open(BUILDINGS / "farm_5.png").convert("RGBA").crop((8, 26, 136, 56))
    roof = recoloured(roof, (34, 38, 52), (92, 100, 120), (176, 186, 204))
    art.alpha_composite(roof, (0, 10))
    d.rectangle((0, 8, 127, 10), fill=INK)
    d.line((1, 9, 126, 9), fill=(150, 160, 180, 255))
    d.rectangle((0, 38, 127, 41), fill=INK)
    d.rectangle((1, 39, 126, 40), fill=(120, 84, 60, 255))
    # the chimney on the roof
    d.rectangle((94, 2, 104, 18), fill=INK)
    bricks(art, (95, 4, 103, 18), BRICK, "halt-chimney", course=3, length=5)
    d.rectangle((93, 1, 105, 3), fill=INK)
    d.line((94, 2, 104, 2), fill=L(STONE))
    # the walls: cream plaster over a brick dado
    plaster = ((250, 242, 216), (234, 222, 186), (196, 180, 140))
    d.rectangle((4, 42, 123, 90), fill=INK)
    d.rectangle((5, 42, 122, 72), fill=B(plaster))
    speckle(art, (5, 42, 122, 72), [plaster[0], plaster[2]], 0.05, "halt-plaster")
    bricks(art, (5, 73, 122, 90), ((200, 104, 76), (168, 76, 56), (120, 52, 44)), "halt-dado")
    d.line((5, 72, 122, 72), fill=L(STONE))
    d.line((5, 73, 122, 73), fill=D(STONE))
    shade = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(shade).rectangle((5, 50, 122, 53), fill=(60, 40, 30, 60))
    art.alpha_composite(shade)
    # the door on the third tile, the ticket window with its grille on the first
    d.rectangle((70, 52, 89, 90), fill=INK)
    d.rectangle((71, 53, 88, 90), fill=B(WOOD))
    d.line((71, 53, 71, 90), fill=L(WOOD))
    d.line((79, 53, 79, 90), fill=D(WOOD))
    d.line((80, 53, 80, 90), fill=L(WOOD))
    for y in (62, 76):
        d.rectangle((73, y, 77, y + 8), outline=D(WOOD))
        d.rectangle((82, y, 86, y + 8), outline=D(WOOD))
    d.point([(77, 71), (82, 71)], fill=B(YELLOW))
    d.rectangle((70, 50, 89, 52), fill=B(STONE))
    d.rectangle((16, 52, 44, 72), fill=INK)
    d.rectangle((17, 53, 43, 71), fill=(120, 170, 200, 255))
    d.rectangle((17, 53, 43, 57), fill=(170, 210, 230, 255))
    for x in range(20, 43, 4):
        d.line((x, 53, x, 66), fill=(70, 74, 90, 255))
    d.rectangle((17, 67, 43, 71), fill=B(WOOD))
    d.line((17, 67, 43, 67), fill=L(WOOD))
    d.rectangle((14, 72, 46, 74), fill=B(STONE))
    d.line((14, 72, 46, 72), fill=L(STONE))
    d.rectangle((101, 54, 115, 68), fill=INK)
    d.rectangle((102, 55, 114, 67), fill=(120, 170, 200, 255))
    d.line((108, 55, 108, 67), fill=INK)
    d.line((102, 60, 114, 60), fill=INK)
    d.line((102, 55, 107, 55), fill=(190, 222, 238, 255))
    # the platform at its foot: paving with a yellow edge line
    d.rectangle((0, 90, 127, 103), fill=INK)
    d.rectangle((0, 91, 127, 98), fill=B(STONE))
    for x in range(4, 128, 12):
        d.line((x, 91, x, 98), fill=D(STONE))
    d.line((0, 91, 127, 91), fill=L(STONE))
    d.rectangle((0, 99, 127, 100), fill=B(YELLOW))
    d.rectangle((0, 101, 127, 102), fill=D(STONE))
    # a bench under the canopy
    d.rectangle((94, 80, 120, 81), fill=INK)
    d.rectangle((94, 84, 120, 85), fill=INK)
    d.rectangle((95, 80, 119, 80), fill=L(WOOD))
    d.rectangle((95, 84, 119, 84), fill=B(WOOD))
    for x in (97, 117):
        d.rectangle((x, 82, x + 1, 90), fill=INK)
    # the canopy: a green board with a white fretted valance, on three iron posts
    green = ((92, 150, 112), (56, 112, 84), (36, 76, 60))
    d.rectangle((0, 42, 127, 48), fill=INK)
    d.rectangle((1, 43, 126, 46), fill=B(green))
    d.line((1, 43, 126, 43), fill=L(green))
    d.rectangle((1, 47, 126, 49), fill=(244, 242, 232, 255))
    for x in range(1, 127, 4):
        d.polygon([(x, 49), (x + 3, 49), (x + 1, 52)], fill=(244, 242, 232, 255))
        d.point((x + 1, 52), fill=INK)
        d.point((x + 3, 50), fill=INK)
    for x in (3, 58, 122):
        d.rectangle((x, 50, x + 2, 90), fill=INK)
        d.line((x + 1, 51, x + 1, 89), fill=B(green))
        d.rectangle((x - 1, 88, x + 3, 90), fill=INK)
    # the clock hangs from the canopy between the window and the door
    d.line((52, 50, 52, 54), fill=INK)
    clock(d, 52, 61, 6)
    return art


CHURCH_BRICK = ((222, 136, 96), (190, 104, 72), (138, 70, 54))
SANDSTONE = ((246, 230, 192), (222, 198, 150), (174, 146, 104))


def quoins(art, x0, x1, y0, y1, seed):
    """Stone corner blocks up both edges of a wall, alternately long and short."""
    d = ImageDraw.Draw(art)
    for i, y in enumerate(range(y0, y1, 7)):
        w = 7 if i % 2 == 0 else 4
        for x, wide in ((x0, w), (x1 - w + 1, w)):
            block(d, (x, y, x + wide - 1, min(y + 6, y1)), SANDSTONE)
            d.line((x, min(y + 6, y1), x + wide - 1, min(y + 6, y1)), fill=D(SANDSTONE))


def cornice(d, x0, x1, y):
    d.rectangle((x0 - 2, y, x1 + 2, y + 3), fill=INK)
    d.rectangle((x0 - 1, y + 1, x1 + 1, y + 2), fill=B(SANDSTONE))
    d.line((x0 - 1, y + 1, x1 + 1, y + 1), fill=L(SANDSTONE))


def arch_opening(d, x0, y0, x1, y1, fill, frame=SANDSTONE):
    """A round-headed opening with a stone frame."""
    d.rectangle((x0 - 2, y0 + (x1 - x0) // 2, x1 + 2, y1 + 1), fill=INK)
    d.pieslice((x0 - 2, y0 - 2, x1 + 2, y0 + (x1 - x0) + 2), 180, 360, fill=INK)
    d.rectangle((x0 - 1, y0 + (x1 - x0) // 2, x1 + 1, y1), fill=B(frame))
    d.pieslice((x0 - 1, y0 - 1, x1 + 1, y0 + (x1 - x0) + 1), 180, 360, fill=L(frame))
    d.rectangle((x0, y0 + (x1 - x0) // 2, x1, y1), fill=fill)
    d.pieslice((x0, y0, x1, y0 + (x1 - x0)), 180, 360, fill=fill)


TILE = ((232, 164, 122), (190, 112, 82), (138, 74, 62))
LIMESTONE = ((232, 218, 188), (208, 191, 158), (164, 146, 118))
ROSE_BRICK = ((226, 164, 132), (200, 134, 104), (156, 94, 74))
SLATE = ((140, 150, 172), (98, 108, 132), (66, 72, 96))
LIME_WASH = ((208, 104, 82), (176, 78, 62), (126, 52, 48))
DEEP = (40, 34, 48, 255)


def ashlar(art, box, m, seed, course=8):
    """Fills `box` with courses of cut stone: blocks of uneven length, a few paler or darker, worn at the edges."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    rng = random.Random(seed)
    joint = mix(m[1], m[2], 0.55)
    d.rectangle(box, fill=B(m))
    for y in range(y0, y1 + 1, course):
        x = x0 - rng.randrange(0, 10)
        foot = min(y + course - 1, y1)
        while x <= x1:
            wide = rng.randrange(11, 20)
            left, right = max(x, x0), min(x + wide - 1, x1)
            if right >= left:
                face = rng.choice((m[1], m[1], m[1], mix(m[1], m[0], 0.5), mix(m[1], m[2], 0.25)))
                d.rectangle((left, y, right, foot), fill=rgba(face))
                d.line((left, y, right, y), fill=rgba(mix(face, m[0], 0.6)))
                d.line((left, foot, right, foot), fill=rgba(joint))
                d.line((right, y, right, foot), fill=rgba(joint))
            x += wide
    speckle(art, box, [m[0], mix(m[1], m[2], 0.4)], 0.035, seed)


def mix(a, b, share):
    """The colour a `share` of the way from `a` to `b`."""
    return tuple(round(p + (q - p) * share) for p, q in zip(a, b))


def spun(art, cx, profile, m, course=4):
    """A slate roof turned round `cx`: `profile` is [(y, half width)] from the top down, lit from the left."""
    px = art.load()
    for (ya, wa), (yb, wb) in zip(profile, profile[1:]):
        for y in range(ya, yb + 1):
            half = round(wa + (wb - wa) * (y - ya) / max(1, yb - ya))
            for x in range(cx - half, cx + half + 1):
                across = (x - cx) / max(1, half)
                tone = m[0] if across < -0.45 else m[1] if across < 0.4 else m[2]
                if y % course == course - 1 or (x + (y // course % 2) * 3) % 6 == 0:
                    tone = mix(tone, m[2], 0.55) if tone != m[2] else mix(m[2], INK[:3], 0.35)
                px[x, y] = rgba(tone)
            px[cx - half - 1, y] = INK
            px[cx + half + 1, y] = INK


def vane(d, cx, top, foot, r=3):
    """A ball on a rod with an arrow and a cross over it."""
    d.line((cx, top, cx, foot), fill=INK)
    d.line((cx - 2, top + 3, cx + 2, top + 3), fill=INK)
    d.line((cx - 6, top + 9, cx + 6, top + 9), fill=INK)
    d.point([(cx - 5, top + 8), (cx - 5, top + 10), (cx + 5, top + 8), (cx + 5, top + 10)], fill=INK)
    d.ellipse((cx - r, foot - 2 * r, cx + r, foot), fill=INK)
    d.ellipse((cx - r + 1, foot - 2 * r + 1, cx + r - 1, foot - 1), fill=B(IRON))
    d.point((cx - 1, foot - 2 * r + 2), fill=(196, 200, 214, 255))


def church():
    """Meco's church from its square: a long plain hall of limestone with stepped buttresses, a red box with a low
    slate pyramid over the crossing, and a tall tower of rose brick with stone corners, two bell arches, a clock
    and a slate cap with its lantern, 224 x 288. The door is on the fourth tile."""
    art, d = sheet(224, 288)
    foot = 269
    # the crossing, behind the hall's roof: a lime-washed box, a low slate pyramid and a small lantern
    cx = 132
    d.rectangle((cx - 27, 108, cx + 27, 150), fill=INK)
    d.rectangle((cx - 26, 109, cx + 26, 150), fill=B(LIME_WASH))
    d.rectangle((cx - 26, 109, cx - 18, 150), fill=L(LIME_WASH))
    d.rectangle((cx + 14, 109, cx + 26, 150), fill=D(LIME_WASH))
    speckle(art, (cx - 26, 109, cx + 26, 150), [LIME_WASH[0], LIME_WASH[2]], 0.05, "crossing")
    d.ellipse((cx - 7, 117, cx + 5, 129), fill=INK)
    d.ellipse((cx - 6, 118, cx + 4, 128), fill=B(SANDSTONE))
    d.ellipse((cx - 4, 120, cx + 2, 126), fill=DEEP)
    cornice(d, cx - 27, cx + 27, 105)
    d.rectangle((cx - 6, 68, cx + 6, 84), fill=INK)
    d.rectangle((cx - 5, 69, cx + 5, 84), fill=B(SLATE))
    d.line((cx - 5, 69, cx - 5, 84), fill=L(SLATE))
    d.rectangle((cx - 2, 71, cx + 2, 81), fill=DEEP)
    spun(art, cx, [(60, 1), (64, 3), (67, 8)], SLATE)
    spun(art, cx, [(83, 7), (92, 15), (104, 28)], SLATE)
    vane(d, cx, 44, 60, 2)
    # the hall's roof: farm_5's tiles, taken to old clay
    tiles = Image.open(BUILDINGS / "farm_5.png").convert("RGBA").crop((8, 26, 152, 58))
    tiles = recoloured(tiles, (84, 50, 48), (176, 112, 82), (232, 178, 136))
    roof = Image.new("RGBA", art.size, CLEAR)
    for x in (2, 146):
        roof.alpha_composite(tiles, (x, 142))
    hold = Image.new("L", art.size, 0)
    ImageDraw.Draw(hold).polygon([(3, 173), (14, 143), (164, 143), (164, 173)], fill=255)
    d.polygon([(1, 174), (13, 141), (164, 141), (164, 174)], fill=INK)
    art.paste(roof, (0, 0), hold)
    d.line((15, 142, 164, 142), fill=(214, 152, 112, 255))
    # the hall's wall, its eaves and the shade under them
    d.rectangle((5, 174, 164, foot), fill=INK)
    ashlar(art, (6, 177, 163, foot), LIMESTONE, "hall")
    d.rectangle((3, 173, 164, 176), fill=INK)
    d.line((4, 174, 163, 174), fill=L(LIMESTONE))
    d.line((4, 175, 163, 175), fill=D(LIMESTONE))
    shade = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(shade).rectangle((6, 177, 163, 180), fill=(50, 36, 44, 80))
    art.alpha_composite(shade)
    # narrow round-headed windows and, over them, round eyes
    for x in (30, 66):
        arch_opening(d, x, 200, x + 7, 232, (58, 70, 96, 255), LIMESTONE)
        d.line((x + 1, 206, x + 1, 230), fill=(110, 132, 164, 255))
        d.line((x + 3, 201, x + 3, 231), fill=INK)
        d.ellipse((x - 1, 184, x + 8, 193), fill=INK)
        d.ellipse((x, 185, x + 7, 192), fill=L(LIMESTONE))
        d.ellipse((x + 2, 187, x + 5, 190), fill=DEEP)
    # buttresses that step out twice on their way down, each step with its slope
    for x in (6, 48, 82, 142):
        for wide, y0, y1 in ((9, 182, 212), (11, 212, 240), (13, 240, foot)):
            left = max(6, x - (wide - 9) // 2)
            right = left + wide - 1
            d.rectangle((left - 1, y0, right + 1, y1), fill=INK)
            ashlar(art, (left, y0 + 1, right, y1), LIMESTONE, f"buttress-{x}-{y0}", 7)
            d.rectangle((left, y0 + 1, right, y0 + 3), fill=L(LIMESTONE))
            d.line((left, y0 + 4, right, y0 + 4), fill=D(LIMESTONE))
            d.rectangle((right - 2, y0 + 4, right, y1), fill=D(LIMESTONE))
            d.line((left, y0 + 4, left, y1), fill=L(LIMESTONE))
    # the doorway on the fourth tile: a stone arch between two half columns under a pediment
    door = 112
    d.polygon([(door - 23, 212), (door, 199), (door + 23, 212)], fill=INK)
    d.polygon([(door - 19, 211), (door, 201), (door + 19, 211)], fill=B(SANDSTONE))
    d.line((door - 18, 210, door, 201), fill=L(SANDSTONE))
    d.ellipse((door - 2, 205, door + 2, 209), fill=D(SANDSTONE))
    d.rectangle((door - 21, 212, door + 21, foot), fill=INK)
    block(d, (door - 20, 213, door + 20, 218), SANDSTONE)
    d.rectangle((door - 20, 219, door + 20, foot), fill=B(SANDSTONE))
    for x in (door - 20, door + 16):
        block(d, (x, 220, x + 4, foot), SANDSTONE)
        d.line((x - 1, 224, x + 5, 224), fill=D(SANDSTONE))
    d.pieslice((door - 14, 221, door + 14, 249), 180, 360, fill=INK)
    d.rectangle((door - 14, 235, door + 14, foot), fill=INK)
    d.pieslice((door - 12, 223, door + 12, 247), 180, 360, fill=B(WOOD))
    d.rectangle((door - 12, 235, door + 12, foot), fill=B(WOOD))
    for x in range(door - 9, door + 12, 4):
        d.line((x, 228, x, foot), fill=D(WOOD))
    d.line((door - 12, 235, door - 12, foot), fill=L(WOOD))
    d.line((door, 223, door, foot), fill=WOOD_INK)
    for y in (239, 250, 261):
        for x in range(door - 11, door + 12, 4):
            d.point((x, y), fill=L(IRON))
    d.point([(door - 3, 254), (door + 3, 254)], fill=B(YELLOW))
    # the tower: rose brick between pale corners, three heights parted by cornices
    tx0, tx1 = 161, 215
    mid = (tx0 + tx1) // 2
    d.rectangle((tx0 - 1, 66, tx1 + 1, foot), fill=INK)
    bricks(art, (tx0, 67, tx1, foot), ROSE_BRICK, "tower", course=3, length=7)
    ImageDraw.Draw(shade).rectangle((0, 0, 224, 288), fill=CLEAR)
    ImageDraw.Draw(shade).rectangle((tx1 - 11, 67, tx1, foot), fill=(60, 30, 50, 46))
    art.alpha_composite(shade)
    quoins(art, tx0, tx1, 68, foot - 1, "tower")
    for y in (136, 204):
        cornice(d, tx0, tx1, y)
    for x in (mid - 17, mid + 5):
        d.rectangle((x - 3, 73, x + 15, 118), outline=D(ROSE_BRICK))
        arch_opening(d, x, 77, x + 12, 114, DEEP)
        d.line((x + 1, 86, x + 11, 86), fill=B(WOOD))
        d.pieslice((x + 2, 88, x + 10, 104), 180, 360, fill=B(METAL))
        d.rectangle((x + 2, 96, x + 10, 101), fill=B(METAL))
        d.line((x + 1, 102, x + 11, 102), fill=D(METAL))
        d.line((x + 3, 93, x + 3, 101), fill=L(METAL))
        d.rectangle((x + 5, 103, x + 7, 105), fill=B(IRON))
    d.rectangle((mid - 9, 120, mid + 9, 135), fill=INK)
    d.rectangle((mid - 8, 120, mid + 8, 135), fill=B(SANDSTONE))
    clock(d, mid, 127, 5)
    for y in (166, 236):
        d.ellipse((mid - 7, y - 7, mid + 7, y + 7), fill=INK)
        d.ellipse((mid - 6, y - 6, mid + 6, y + 6), fill=B(SANDSTONE))
        d.arc((mid - 6, y - 6, mid + 6, y + 6), 150, 300, fill=L(SANDSTONE))
        d.ellipse((mid - 3, y - 3, mid + 3, y + 3), fill=DEEP)
    # its cap of slate: a bell-shaped skirt, a lantern and the vane
    d.rectangle((tx0 - 4, 61, tx1 + 4, 67), fill=INK)
    block(d, (tx0 - 3, 62, tx1 + 3, 66), SANDSTONE)
    spun(art, mid, [(34, 8), (38, 15), (44, 21), (52, 25), (60, 28)], SLATE)
    d.rectangle((mid - 7, 20, mid + 7, 34), fill=INK)
    d.rectangle((mid - 6, 21, mid + 6, 33), fill=B(SLATE))
    d.line((mid - 6, 21, mid - 6, 33), fill=L(SLATE))
    d.rectangle((mid + 4, 21, mid + 6, 33), fill=D(SLATE))
    d.rectangle((mid - 2, 23, mid + 2, 32), fill=DEEP)
    spun(art, mid, [(12, 1), (16, 4), (20, 9)], SLATE)
    vane(d, mid, 0, 13, 2)
    # the plinth and two steps before the door
    d.rectangle((0, 270, 223, 287), fill=INK)
    for x in range(1, 223, 10):
        block(d, (x, 271, min(x + 9, 222), 277), STONE)
    for x in range(-4, 223, 10):
        block(d, (max(x, 1), 278, min(x + 9, 222), 286), STONE)
    d.rectangle((door - 25, 272, door + 25, 287), fill=INK)
    block(d, (door - 22, 273, door + 22, 278), SANDSTONE)
    block(d, (door - 24, 280, door + 24, 286), SANDSTONE)
    return art


def silos():
    """Three round steel grain silos with cone caps, the lift tower beside them with its slanted pipe, and grain
    spilt at their foot, 96 x 152. Nothing written on them."""
    art, d = sheet(96, 152)
    steel = ((226, 232, 236), (186, 194, 204), (138, 148, 166), (98, 106, 130))
    # the lift tower, behind
    d.rectangle((66, 2, 81, 140), fill=INK)
    for y in range(12, 140, 16):
        d.line((68, y, 79, y + 15), fill=B(IRON))
        d.line((79, y, 68, y + 15), fill=D(IRON))
        d.line((67, y, 80, y), fill=L(IRON))
    d.line((67, 4, 67, 140), fill=L(IRON))
    d.line((68, 4, 68, 140), fill=L(IRON))
    d.line((80, 4, 80, 140), fill=B(IRON))
    d.rectangle((62, 1, 85, 13), fill=INK)
    d.rectangle((63, 2, 84, 12), fill=B(METAL))
    d.line((63, 2, 84, 2), fill=L(METAL))
    d.line((63, 12, 84, 12), fill=D(METAL))
    for x0, y0, x1, y1 in ((62, 10, 24, 32),):
        d.line((x0, y0, x1, y1), fill=INK, width=6)
        d.line((x0, y0, x1, y1), fill=B(METAL), width=4)
        d.line((x0, y0 - 1, x1, y1 - 1), fill=L(METAL))
    for left, top, foot in ((34, 52, 146), (2, 46, 146), (62, 58, 146)):
        right = left + 31
        d.rectangle((left, top, right, foot), fill=INK)
        for x in range(left + 1, right):
            across = (x - left) / 31
            m = steel[0] if 0.14 < across < 0.3 else steel[1] if across < 0.56 else steel[2] if across < 0.84 else steel[3]
            d.line((x, top, x, foot - 1), fill=rgba(m))
        for y in range(top + 5, foot - 2, 5):
            for x in range(left + 1, right):
                across = (x - left) / 31
                d.point((x, y), fill=rgba(steel[1] if across < 0.3 else steel[2] if across < 0.56 else steel[3]))
        for y in range(top + 15, foot - 4, 25):
            d.line((left + 1, y, right - 1, y), fill=rgba(steel[3]))
            d.line((left + 1, y + 1, right - 1, y + 1), fill=rgba(steel[0]))
        # the cone, its ribs and its cap
        cx = left + 15
        for y in range(top - 15, top + 1):
            half = 3 + (y - (top - 15)) * 14 // 15
            d.line((cx - half, y, cx + half + 1, y), fill=INK)
            for x in range(cx - half + 1, cx + half + 1):
                across = (x - cx) / max(half, 1)
                m = steel[0] if across < -0.3 else steel[1] if across < 0.25 else steel[2]
                d.point((x, y), fill=rgba(m))
        for dx in (-8, 0, 8):
            d.line((cx + dx // 4, top - 13, cx + dx, top - 1), fill=rgba(steel[2]))
        d.rectangle((cx - 3, top - 19, cx + 4, top - 14), fill=INK)
        d.rectangle((cx - 2, top - 18, cx + 3, top - 15), fill=B(METAL))
        d.line((left, top, right, top), fill=INK)
    # a ladder up the nearest, a hatch and the heap of grain under it
    d.line((10, 56, 10, 144), fill=INK)
    d.line((15, 56, 15, 144), fill=INK)
    for y in range(58, 144, 4):
        d.line((11, y, 14, y), fill=INK)
    d.rectangle((73, 122, 84, 137), fill=INK)
    d.rectangle((74, 123, 83, 136), fill=B(IRON))
    d.line((74, 123, 83, 123), fill=L(IRON))
    d.rectangle((0, 145, 95, 151), fill=INK)
    for x in range(1, 95, 16):
        block(d, (x, 146, min(x + 15, 94), 150), STONE)
    for y in range(136, 150):
        half = (y - 134) * 13 // 14
        d.line((78 - half - 1, y, 78 + half + 1, y), fill=D(STRAW))
        d.line((78 - half, y, 78 + half, y), fill=B(STRAW))
        d.line((78 - half + 1, y, 78 - half // 3, y), fill=L(STRAW))
    speckle(art, (64, 138, 92, 149), [STRAW[2]], 0.12, "grain")
    return art


def wash_house():
    """The village wash house: a tiled lean-to on wooden posts over a long stone trough, a spout in the back wall and
    some washing left out, 128 x 88."""
    art, d = sheet(128, 88)
    d.rectangle((4, 30, 123, 74), fill=INK)
    ashlar(art, (5, 31, 122, 74), LIMESTONE, "wash wall")
    d.rectangle((5, 31, 122, 40), fill=(74, 60, 66, 255))
    d.rectangle((5, 41, 122, 44), fill=D(LIMESTONE))
    # the washing on its line
    d.line((12, 43, 50, 45), fill=INK)
    for x, wide, high, m in ((15, 9, 13, ((255, 255, 250), (232, 236, 240), (188, 196, 210))), (27, 7, 10, SKY), (37, 9, 12, ((250, 200, 190), (232, 146, 138), (184, 98, 104)))):
        d.rectangle((x - 1, 44, x + wide, 44 + high + 1), fill=INK)
        d.rectangle((x, 45, x + wide - 1, 44 + high), fill=B(m))
        d.line((x, 45, x, 44 + high), fill=L(m))
        d.line((x + wide - 1, 46, x + wide - 1, 44 + high), fill=D(m))
    # the spout and its thread of water
    d.ellipse((76, 42, 92, 56), fill=INK)
    d.ellipse((77, 43, 91, 55), fill=B(SANDSTONE))
    d.arc((77, 43, 91, 55), 150, 300, fill=L(SANDSTONE))
    d.rectangle((82, 48, 86, 51), fill=INK)
    d.rectangle((83, 49, 85, 50), fill=B(YELLOW))
    d.line((83, 52, 83, 68), fill=(196, 232, 248, 255))
    d.line((84, 52, 84, 68), fill=B(SKY))
    # the trough: a stone rim, the water and the slope they rubbed on
    d.rectangle((8, 60, 119, 84), fill=INK)
    d.rectangle((9, 61, 118, 70), fill=B(SKY))
    d.rectangle((9, 61, 118, 62), fill=D(SKY))
    for x, y, wide in ((14, 65, 12), (40, 67, 9), (58, 64, 10), (78, 67, 14), (100, 65, 12)):
        d.line((x, y, x + wide, y), fill=(214, 240, 250, 255))
    for x in range(9, 118, 11):
        block(d, (x, 71, min(x + 10, 118), 75), LIMESTONE)
        block(d, (x, 76, min(x + 10, 118), 83), LIMESTONE)
    d.rectangle((0, 84, 127, 87), fill=INK)
    for x in range(1, 127, 14):
        block(d, (x, 85, min(x + 13, 126), 86), STONE)
    # the roof and its posts
    for x in (3, 60, 118):
        d.rectangle((x, 28, x + 6, 84), fill=WOOD_INK)
        d.rectangle((x + 1, 28, x + 5, 83), fill=B(WOOD))
        d.line((x + 1, 28, x + 1, 83), fill=L(WOOD))
        d.line((x + 5, 28, x + 5, 83), fill=D(WOOD))
    tiles = Image.open(BUILDINGS / "farm_5.png").convert("RGBA").crop((8, 26, 136, 58))
    art.alpha_composite(recoloured(tiles, (84, 50, 48), (186, 116, 84), (238, 186, 140)), (0, 0))
    d.line((0, 0, 127, 0), fill=INK)
    d.rectangle((0, 31, 127, 34), fill=WOOD_INK)
    d.rectangle((1, 32, 126, 33), fill=B(WOOD))
    d.line((1, 32, 126, 32), fill=L(WOOD))
    return art


def pelota_wall():
    """A village pelota court's front wall: tall, green, with its metal strip low down and lines of white, patched
    where the ball lands, 128 x 100."""
    art, d = sheet(128, 100)
    green = ((116, 172, 128), (76, 136, 98), (48, 96, 78))
    d.rectangle((0, 0, 127, 99), fill=INK)
    d.rectangle((1, 1, 126, 98), fill=B(green))
    speckle(art, (1, 6, 126, 90), [green[0], green[2]], 0.05, "pelota")
    d.rectangle((1, 1, 126, 5), fill=B(STONE))
    d.line((1, 1, 126, 1), fill=L(STONE))
    d.line((1, 6, 126, 6), fill=INK)
    d.line((1, 7, 1, 90), fill=L(green))
    d.line((2, 7, 2, 90), fill=L(green))
    for x in (124, 125, 126):
        d.line((x, 7, x, 90), fill=D(green))
    white = (244, 244, 234, 255)
    d.rectangle((4, 14, 123, 15), fill=white)
    d.rectangle((4, 16, 5, 90), fill=white)
    d.rectangle((122, 16, 123, 90), fill=white)
    for x0, y0, x1, y1 in ((24, 34, 40, 44), (72, 26, 90, 38), (54, 52, 66, 60), (98, 50, 110, 62)):
        d.rectangle((x0, y0, x1, y1), fill=rgba(mix(green[1], green[0], 0.45)))
        d.line((x0, y1, x1, y1), fill=D(green))
    for cx, cy in ((46, 42), (64, 34), (84, 48), (34, 54), (70, 62), (102, 40), (56, 26)):
        d.ellipse((cx - 2, cy - 2, cx + 2, cy + 1), fill=rgba(mix(green[1], green[2], 0.55)))
    d.rectangle((1, 71, 126, 77), fill=INK)
    d.rectangle((1, 72, 126, 76), fill=B(METAL))
    d.line((1, 72, 126, 72), fill=L(METAL))
    d.line((1, 76, 126, 76), fill=D(METAL))
    for x in range(8, 126, 14):
        d.point((x, 74), fill=INK)
    d.rectangle((1, 91, 126, 98), fill=B(STONE))
    for x in range(1, 126, 14):
        block(d, (x, 92, min(x + 13, 126), 98), STONE)
    d.ellipse((92, 88, 98, 94), fill=INK)
    d.ellipse((93, 89, 97, 93), fill=(250, 246, 232, 255))
    return art


def small_halt():
    """What Meco's station has for a building: a plain white box with a flat blue-grey roof, one door, one ticket
    window with its shutter half down, and a bin of umbrellas nobody claimed, 128 x 104. The door is on the third tile."""
    art, d = sheet(128, 104)
    white = ((255, 255, 250), (232, 234, 232), (184, 190, 200))
    blue = ((170, 200, 220), (120, 156, 186), (78, 108, 146))
    d.rectangle((3, 26, 124, 94), fill=INK)
    d.rectangle((4, 27, 123, 93), fill=B(white))
    speckle(art, (4, 27, 123, 93), [white[0], white[2]], 0.02, "halt wall")
    d.rectangle((4, 27, 5, 93), fill=L(white))
    d.rectangle((118, 27, 123, 93), fill=D(white))
    d.rectangle((4, 32, 123, 36), fill=D(white))
    d.rectangle((4, 80, 123, 93), fill=B(blue))
    d.line((4, 80, 123, 80), fill=L(blue))
    d.rectangle((118, 81, 123, 93), fill=D(blue))
    # the roof slab
    d.polygon([(6, 4), (121, 4), (127, 22), (0, 22)], fill=INK)
    d.polygon([(7, 5), (120, 5), (126, 21), (1, 21)], fill=B(blue))
    d.line((7, 5, 120, 5), fill=L(blue))
    speckle(art, (8, 7, 119, 20), [blue[0], blue[2]], 0.04, "halt roof")
    d.rectangle((0, 22, 127, 31), fill=INK)
    d.rectangle((1, 23, 126, 30), fill=B(white))
    d.line((1, 23, 126, 23), fill=L(white))
    d.line((1, 30, 126, 30), fill=D(white))
    d.rectangle((92, 1, 108, 12), fill=INK)
    block(d, (93, 2, 107, 11), METAL)
    for y in (5, 8):
        d.line((95, y, 105, y), fill=D(METAL))
    # the ticket window
    d.rectangle((14, 44, 50, 72), fill=INK)
    d.rectangle((15, 45, 49, 71), fill=(104, 156, 196, 255))
    d.line((17, 58, 27, 70), fill=(178, 220, 240, 255))
    d.line((18, 58, 28, 70), fill=(178, 220, 240, 255))
    for y in range(45, 57, 3):
        d.rectangle((15, y, 49, y + 1), fill=B(METAL))
        d.line((15, y + 2, 49, y + 2), fill=D(METAL))
    d.rectangle((12, 72, 52, 76), fill=INK)
    d.rectangle((13, 73, 51, 75), fill=B(STONE))
    d.line((13, 73, 51, 73), fill=L(STONE))
    # the door on the third tile
    d.rectangle((68, 44, 91, 94), fill=INK)
    d.rectangle((69, 45, 90, 93), fill=B(blue))
    d.line((69, 45, 69, 93), fill=L(blue))
    d.line((90, 45, 90, 93), fill=D(blue))
    d.rectangle((73, 49, 86, 65), fill=INK)
    d.rectangle((74, 50, 85, 64), fill=(104, 156, 196, 255))
    d.line((74, 60, 81, 50), fill=(178, 220, 240, 255))
    d.rectangle((85, 70, 88, 72), fill=B(YELLOW))
    # a timetable board and the clock
    d.rectangle((99, 62, 114, 78), fill=INK)
    d.rectangle((100, 63, 113, 77), fill=(248, 244, 226, 255))
    for y in range(66, 76, 3):
        d.line((102, y, 111 - y % 4, y), fill=(120, 124, 150, 255))
    clock(d, 106, 48, 6)
    # the ground it stands on
    d.rectangle((0, 94, 127, 103), fill=INK)
    for x in range(1, 127, 14):
        block(d, (x, 95, min(x + 13, 126), 102), STONE)
    d.rectangle((66, 95, 93, 102), fill=D(STONE))
    d.rectangle((67, 96, 92, 101), fill=L(STONE))
    return art


def beehives():
    """Three box hives in different paints on short legs, a stone on the lid of one, a few bees about, 56 x 44."""
    art, d = sheet(56, 44)
    for x, y, m in ((3, 10, ((255, 250, 226), (236, 224, 188), (190, 172, 138))), (38, 11, SKY), (20, 15, YELLOW)):
        for lx in (x + 1, x + 12):
            d.rectangle((lx, y + 22, lx + 1, y + 26), fill=D(WOOD))
        block(d, (x, y + 5, x + 14, y + 13), m)
        block(d, (x, y + 14, x + 14, y + 22), m)
        d.rectangle((x + 4, y + 19, x + 10, y + 20), fill=INK)
        block(d, (x - 1, y, x + 15, y + 4), METAL)
    d.ellipse((24, 11, 31, 16), fill=B(STONE))
    d.line((25, 12, 29, 12), fill=L(STONE))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    for x, y in ((14, 4), (33, 6), (47, 3), (24, 6), (17, 30), (36, 31)):
        d.rectangle((x, y, x + 1, y + 1), fill=B(YELLOW))
        d.point((x + 2, y + 1), fill=INK)
        d.point((x, y - 1), fill=(236, 246, 252, 255))
    return grounded(art, (2, 34, 54, 43))


def town_far_off():
    """Meco seen across the plain: a low rise with a line of tiled roofs, and over them the church tower with its
    slate cap, all softened by the distance, 256 x 72."""
    art, d = sheet(256, 72)
    far = (214, 206, 188)
    rng = random.Random("town far off")
    def soft(colour, share=0.32):
        return rgba(mix(colour, far, share))
    base = [round(58 - 16 * math.sin(math.pi * min(1, max(0, x / 255))) ** 0.8) for x in range(256)]
    for x in range(256):
        d.line((x, base[x], x, 71), fill=soft((132, 150, 96)))
        d.point((x, base[x]), fill=soft((164, 178, 112)))
    # the tower and the hall, over everything
    d.rectangle((122, 14, 135, 46), fill=soft(ROSE_BRICK[2]))
    d.rectangle((123, 15, 134, 46), fill=soft(ROSE_BRICK[1]))
    d.line((123, 15, 123, 46), fill=soft(SANDSTONE[0]))
    d.line((134, 15, 134, 46), fill=soft(SANDSTONE[2]))
    for x in (125, 130):
        d.rectangle((x, 19, x + 2, 25), fill=soft(DEEP[:3], 0.25))
    for y in range(4, 14):
        half = [1, 2, 2, 3, 5, 6, 7, 7, 8, 8][y - 4]
        d.line((128 - half, y, 129 + half, y), fill=soft(SLATE[1], 0.2))
        d.point((128 - half, y), fill=soft(SLATE[0], 0.2))
    d.line((128, 0, 128, 4), fill=soft(SLATE[2], 0.2))
    d.rectangle((90, 34, 122, 46), fill=soft(LIMESTONE[1]))
    d.polygon([(88, 34), (93, 28), (122, 28), (122, 34)], fill=soft(TILE[1]))
    # rows of houses, the farther first
    for row, (lift, count) in enumerate(((14, 9), (6, 11), (-2, 10))):
        for i in range(count):
            wide = rng.randrange(9, 17)
            left, span = ((74, 118), (46, 172), (30, 200))[row]
            x = left + round(i * (span / count)) + rng.randrange(-4, 5)
            foot = base[min(max(x + wide // 2, 0), 255)] + 8 - lift + rng.randrange(-2, 3)
            if row < 2 and rng.random() < 0.4:
                d.ellipse((x + wide, foot - 8, x + wide + 8, foot + 1), fill=soft((84, 122, 84)))
            wall = rng.choice(((240, 232, 214), (232, 214, 184), (222, 202, 176)))
            d.rectangle((x, foot - 7, x + wide, foot), fill=soft(wall, 0.2))
            d.polygon([(x - 1, foot - 7), (x + 1, foot - 11), (x + wide - 1, foot - 11), (x + wide + 1, foot - 7)], fill=soft(TILE[1], 0.3 - row * 0.08))
            d.line((x + 1, foot - 11, x + wide - 1, foot - 11), fill=soft(TILE[0], 0.3 - row * 0.08))
            d.line((x, foot - 6, x + wide, foot - 6), fill=soft(mix(wall, (120, 100, 110), 0.4), 0.2))
            for wx in range(x + 3, x + wide - 2, 5):
                d.rectangle((wx, foot - 4, wx + 1, foot - 2), fill=soft((92, 96, 130), 0.25))
    # trees at its foot, and the haze the rise melts into
    for _ in range(46):
        x = rng.randrange(8, 248)
        y = base[x] + rng.randrange(9, 13)
        d.ellipse((x - 4, y - 3, x + 4, y + 3), fill=soft((84, 122, 84)))
        d.line((x - 2, y - 3, x + 1, y - 3), fill=soft((122, 158, 100)))
    px = art.load()
    for y in range(72):
        for x in range(256):
            if px[x, y][3]:
                edge = min(x, 255 - x)
                fade = min(1, edge / 26)
                if y > 58:
                    fade = min(fade, (71 - y) / 13)
                if fade < 1 and rng.random() > fade:
                    px[x, y] = CLEAR
    return art


# ---------------------------------------------------------------- the industrial estate

METAL = ((176, 190, 206), (132, 148, 170), (92, 106, 130))
GLYPHS = {
    "M": ["10001", "11011", "10101", "10101", "10001", "10001", "10001"],
    "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    "C": ["01111", "10000", "10000", "10000", "10000", "10000", "01111"],
    "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
    "P": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
    "N": ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
    "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
    "-": ["000", "000", "000", "111", "000", "000", "000"],
}


def corrugated(d, box, m, rib=3):
    """Corrugated sheet metal: vertical ribs in three tones."""
    x0, y0, x1, y1 = box
    for x in range(x0, x1 + 1):
        d.line((x, y0, x, y1), fill=(L(m), B(m), D(m))[(x - x0) % rib])


def roller_door(d, x0, y0, x1, y1, open_from=None):
    """A roller door of horizontal slats; `open_from` the row where it stops, the dark bay below it."""
    d.rectangle((x0 - 2, y0 - 2, x1 + 2, y1), fill=INK)
    d.rectangle((x0 - 1, y0 - 1, x1 + 1, y1), fill=D(STONE))
    bottom = open_from if open_from else y1
    for y in range(y0, bottom + 1):
        d.line((x0, y, x1, y), fill=L(STONE) if (y - y0) % 3 == 0 else B(STONE) if (y - y0) % 3 == 1 else D(STONE))
    d.line((x0, bottom, x1, bottom), fill=INK)
    if open_from:
        d.rectangle((x0, bottom + 1, x1, y1), fill=(40, 38, 50, 255))
        d.rectangle((x0, bottom + 1, x1, bottom + 3), fill=(24, 22, 32, 255))


def pallet(d, x, y):
    """A wooden pallet with two boxes on it, its bottom left at (x, y)."""
    d.rectangle((x, y - 3, x + 17, y), fill=WOOD_INK)
    d.line((x + 1, y - 2, x + 16, y - 2), fill=B(PALE_WOOD))
    for bx in (x + 1, x + 8, x + 15):
        d.rectangle((bx, y - 1, bx + 1, y), fill=B(PALE_WOOD))
    box = ((226, 190, 136), (196, 156, 100), (150, 112, 70))
    for bx, by, w, h in ((x + 1, y - 13, 9, 10), (x + 9, y - 11, 8, 8), (x + 4, y - 20, 8, 7)):
        d.rectangle((bx - 1, by - 1, bx + w, by + h), fill=WOOD_INK)
        block(d, (bx, by, bx + w - 1, by + h - 1), box)
        d.line((bx + w // 2, by, bx + w // 2, by + h - 1), fill=D(box))


def warehouse():
    """An industrial warehouse: grey-blue corrugated walls, a low roof, two roller doors (one half open on a
    loading bay with a pallet), a small side door, no letters or marks, 192 x 116."""
    art, d = sheet(192, 116)
    # the low roof: a band of darker sheet, its ridge along the top
    d.polygon([(2, 22), (14, 6), (177, 6), (189, 22)], fill=INK)
    for x in range(4, 188):
        top = max(7, 21 - (x - 3) * 14 // 11) if x < 14 else max(7, 21 - (188 - x) * 14 // 11) if x > 177 else 7
        d.line((x, top, x, 21), fill=(B(IRON), L(IRON), B(IRON), D(IRON))[x % 4])
    d.line((15, 7, 176, 7), fill=(150, 152, 166, 255))
    d.rectangle((0, 21, 191, 24), fill=INK)
    d.rectangle((1, 22, 190, 23), fill=B(STONE))
    # the walls
    d.rectangle((3, 24, 188, 108), fill=INK)
    corrugated(d, (4, 25, 187, 107), METAL)
    # a strip of skylight panels under the eaves
    for x in range(10, 182, 18):
        d.rectangle((x, 29, x + 12, 35), fill=INK)
        d.rectangle((x + 1, 30, x + 11, 34), fill=(190, 214, 220, 255))
        d.line((x + 1, 30, x + 6, 30), fill=(236, 246, 248, 255))
    # downpipes at the corners
    for x in (6, 183):
        d.rectangle((x, 24, x + 2, 106), fill=D(IRON))
        d.line((x, 24, x, 106), fill=B(IRON))
    # the roller doors: the first shut, the second half open on the bay with a pallet inside
    roller_door(d, 18, 48, 70, 107)
    roller_door(d, 84, 48, 136, 107, open_from=74)
    pallet(d, 96, 106)
    d.rectangle((118, 98, 124, 106), fill=B(YELLOW))
    d.line((118, 98, 124, 98), fill=L(YELLOW))
    # a small side door with a light over it
    d.rectangle((152, 72, 170, 107), fill=INK)
    d.rectangle((153, 73, 169, 107), fill=(84, 112, 150, 255))
    d.line((153, 73, 153, 107), fill=(120, 150, 186, 255))
    d.rectangle((156, 77, 166, 86), fill=(190, 214, 220, 255))
    d.point((167, 91), fill=B(YELLOW))
    d.rectangle((158, 66, 164, 69), fill=INK)
    d.rectangle((159, 67, 163, 68), fill=L(EMBER))
    # the concrete apron along the foot, with the bay's step and a yellow edge
    d.rectangle((0, 108, 191, 115), fill=INK)
    d.rectangle((1, 108, 190, 114), fill=B(STONE))
    d.line((1, 108, 190, 108), fill=L(STONE))
    d.rectangle((82, 108, 138, 110), fill=B(YELLOW))
    for x in range(84, 138, 6):
        d.line((x, 108, x + 2, 110), fill=INK)
    speckle(art, (1, 111, 190, 114), [STONE[2]], 0.1, "apron")
    return art


def lorry():
    """A plain delivery lorry seen from the side, facing left: a white box and a muted teal cab, no marks, 64 x 44."""
    art, d = sheet(64, 44)
    box = ((252, 252, 248), (228, 230, 232), (184, 188, 196))
    cab = ((130, 170, 164), (92, 136, 132), (62, 98, 100))
    # the box
    d.rectangle((20, 4, 62, 33), fill=B(box))
    d.line((20, 4, 62, 4), fill=L(box))
    d.line((20, 4, 20, 33), fill=L(box))
    d.rectangle((60, 5, 62, 33), fill=D(box))
    for x in (34, 48):
        d.line((x, 5, x, 32), fill=D(box))
    d.line((21, 31, 61, 31), fill=D(box))
    # the cab
    d.polygon([(4, 30), (4, 18), (8, 11), (19, 11), (19, 33), (4, 33)], fill=B(cab))
    d.polygon([(6, 18), (9, 13), (16, 13), (16, 19), (6, 19)], fill=(170, 206, 222, 255))
    d.line((9, 14, 12, 14), fill=(236, 246, 250, 255))
    d.line((5, 18, 5, 32), fill=L(cab))
    d.line((17, 13, 17, 32), fill=D(cab))
    d.line((8, 22, 16, 22), fill=D(cab))
    d.point((15, 24), fill=L(cab))
    d.rectangle((2, 27, 4, 32), fill=D(IRON))
    d.point((3, 26), fill=L(EMBER))
    d.rectangle((3, 14, 4, 18), fill=D(IRON))
    # chassis and wheels
    d.rectangle((4, 33, 62, 35), fill=D(IRON))
    for cx in (12, 44, 54):
        d.ellipse((cx - 5, 32, cx + 5, 42), fill=(46, 44, 56, 255))
        d.ellipse((cx - 2, 35, cx + 2, 39), fill=B(STONE))
        d.point((cx - 1, 36), fill=L(STONE))
    return grounded(outlined(art), (1, 39, 63, 43))


def empty_roundabout():
    """A small empty roundabout from above: a kerb ring, gravel inside and one weed in the middle, 64 x 48."""
    art, d = sheet(64, 48)
    d.ellipse((1, 6, 62, 46), fill=D(STONE))
    d.ellipse((1, 4, 62, 43), fill=B(STONE))
    for a in range(0, 360, 15):
        t = math.radians(a)
        if (a // 15) % 2:
            d.point((round(31.5 + 30 * math.cos(t)), round(23.5 + 19.2 * math.sin(t))), fill=L(STONE))
    gravel = ((224, 206, 170), (200, 180, 140), (158, 136, 102))
    d.ellipse((5, 7, 58, 40), fill=D(gravel))
    d.ellipse((5, 8, 58, 40), fill=B(gravel))
    speckle(art, (6, 9, 57, 39), [gravel[0], gravel[2], STONE[1]], 0.18, "gravel")
    d.ellipse((5, 8, 58, 40), outline=D(gravel))
    # the one weed
    for (x0, y0), (x1, y1) in ((((31, 26), (28, 20))), (((32, 26), (35, 19))), (((31, 26), (31, 18)))):
        d.line((x0, y0, x1, y1), fill=B(LEAF))
    d.point([(27, 20), (36, 19), (31, 17), (29, 22), (34, 22)], fill=L(LEAF))
    d.point([(30, 26), (32, 26), (31, 27)], fill=D(LEAF))
    d.point((31, 16), fill=B(YELLOW))
    return outlined(art)


def station_name_board():
    """A railway platform name board on two posts: a white board in a dark frame with MECO on it, 64 x 44."""
    art, d = sheet(64, 44)
    for x in (10, 51):
        d.rectangle((x, 24, x + 2, 43), fill=B(IRON))
        d.line((x, 24, x, 43), fill=L(IRON))
    d.rectangle((1, 2, 62, 26), fill=(40, 48, 84, 255))
    d.rectangle((3, 4, 60, 24), fill=(250, 250, 246, 255))
    d.line((3, 4, 60, 4), fill=(255, 255, 255, 255))
    d.line((3, 24, 60, 24), fill=(214, 216, 220, 255))
    ink = (34, 38, 70, 255)
    x = 7
    for letter in "MECO":
        for row, bits in enumerate(GLYPHS[letter]):
            for col, bit in enumerate(bits):
                if bit == "1":
                    d.rectangle((x + col * 2, 7 + row * 2, x + col * 2 + 1, 7 + row * 2 + 1), fill=ink)
        x += 13
    return grounded(outlined(art), (6, 41, 57, 43))


def tent():
    """A small orange camping tent with a little stove and a mug beside it, 48 x 40."""
    art = Image.new("RGBA", (48, 40), CLEAR)
    body, d = sheet(48, 40)
    # the side panel running back, then the front triangle with its open door
    d.polygon([(16, 6), (36, 9), (42, 34), (30, 34)], fill=D(ORANGE))
    d.polygon([(16, 6), (36, 9), (37, 13), (18, 10)], fill=B(ORANGE))
    d.polygon([(16, 6), (2, 34), (30, 34)], fill=B(ORANGE))
    d.polygon([(16, 6), (6, 28), (9, 28)], fill=L(ORANGE))
    d.polygon([(16, 14), (11, 34), (21, 34)], fill=(70, 44, 40, 255))
    d.line((16, 6, 16, 14), fill=D(ORANGE))
    d.line((2, 34, 42, 34), fill=D(ORANGE))
    d.line((16, 4, 16, 6), fill=B(IRON))
    art.alpha_composite(outlined(body))
    # a guy rope and pegs
    d = ImageDraw.Draw(art)
    d.line((3, 33, 0, 38), fill=(220, 220, 210, 255))
    d.point((0, 38), fill=D(IRON))
    # the stove with a blue flame and a pot, and a mug
    stove, d = sheet(48, 40)
    d.rectangle((38, 31, 46, 36), fill=B(IRON))
    d.line((38, 31, 46, 31), fill=L(IRON))
    d.rectangle((40, 27, 45, 30), fill=B(STONE))
    d.line((40, 27, 45, 27), fill=L(STONE))
    d.point([(41, 31), (43, 31)], fill=(100, 170, 240, 255))
    d.rectangle((33, 32, 35, 36), fill=B(RED))
    d.point((36, 33), fill=B(RED))
    d.point((33, 32), fill=L(RED))
    art.alpha_composite(outlined(stove))
    return grounded(art, (1, 34, 47, 39))


## file under assets/ -> the function that draws it.
PICTURES = {
    "objects/espantapajaros.png": scarecrow,
    "objects/abrevadero.png": trough,
    "objects/rebano.png": flock,
    "objects/bandada.png": sparrows,
    "objects/horno.png": oven,
    "objects/boca_horno.png": oven_mouth,
    "objects/estante_pan.png": bread_shelf,
    "objects/sacos_harina.png": flour_sacks,
    "objects/artesa.png": kneading_trough,
    "objects/pala_horno.png": peels,
    "objects/barca_plegada.png": folded_boat,
    "objects/percha.png": perch,
    "objects/cojines.png": cushions,
    "objects/cartel_parlotin.png": parlotin_sign,
    "objects/mostrador_rosquillas.png": doughnut_counter,
    "objects/saco_harina.png": flour_pair,
    "objects/reloj_cuco.png": cuckoo_clock,
    "objects/cartel_edades.png": ages_of_bread,
    "objects/pizarra.png": blackboard,
    "objects/plantas_pared.png": wall_plants,
    "actors/carrito.png": pram,
    "buildings/padel_6.png": padel,
    "buildings/tahona_5.png": bakery,
    "buildings/pan_era_5.png": pan_era,
    "buildings/apeadero_4.png": halt,
    "buildings/iglesia_meco_7.png": church,
    "objects/colmenas.png": beehives,
    "buildings/silos_3.png": silos,
    "buildings/lavadero_4.png": wash_house,
    "buildings/fronton_4.png": pelota_wall,
    "buildings/parada_4.png": small_halt,
    "buildings/meco_lejos.png": town_far_off,
    "buildings/nave_6.png": warehouse,
    "objects/camion.png": lorry,
    "objects/glorieta_vacia.png": empty_roundabout,
    "objects/cartel_meco.png": station_name_board,
    "objects/tienda_campana.png": tent,
    "portraits/parlotin.png": parlotin_portrait,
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
