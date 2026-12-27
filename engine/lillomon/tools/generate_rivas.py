"""The pictures of Rivas, stamp 8, drawn by code: the boat, the reeds and the broken cliff top that bar the
way, the visitors' centre and the bird hide, the hide's furniture, the heron glimpsed in the mist and the
works fence.

  .venv/bin/python engine/lillomon/tools/generate_rivas.py [name ...]   (no names: all; from anywhere)

Drawn with the helpers of kit.py at the world's grain: three tones a material lit from the top
left and an outline round each silhouette. Nothing is read from outside the repo, and the noise is
seeded, so a run makes the same files.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import (ASSETS, B, BAYER, CLEAR, D, INK, IRON, L, LEAF, PALE_WOOD, RED, SKY, STONE, STRAW, WOOD,  # noqa: E402
                 WOOD_INK, YELLOW, grounded, outlined, rgba, sheet, speckle)

TUBE = ((250, 130, 90), (226, 82, 52), (164, 50, 40))
REED = ((176, 196, 110), (126, 152, 76), (82, 104, 58))
PLUME = ((226, 206, 170), (184, 156, 120), (130, 104, 86))
EARTH = ((190, 146, 104), (150, 108, 76), (104, 72, 56))
RUBBER = ((120, 176, 96), (72, 130, 70), (44, 88, 54))
PLANK = ((200, 160, 112), (166, 124, 82), (120, 86, 60))


def boat():
    """A small inflatable boat from the game's angle: orange-red tubes round a dark floor, drawn under whoever
    stands on its tile so the feet read as inside, 44 x 22."""
    art, d = sheet(44, 22)
    d.ellipse((0, 1, 43, 21), fill=D(TUBE))
    d.ellipse((0, 0, 43, 19), fill=B(TUBE))
    d.arc((2, 1, 41, 17), 190, 300, fill=L(TUBE))
    d.ellipse((6, 4, 37, 15), fill=D(TUBE))
    d.ellipse((7, 5, 36, 15), fill=(70, 74, 86, 255))
    d.ellipse((10, 7, 33, 14), fill=(48, 50, 62, 255))
    # seams on the tubes and a grab line
    for x in (11, 32):
        d.line((x, 1, x, 4), fill=D(TUBE))
        d.line((x, 15, x, 19), fill=D(TUBE))
    d.point([(21, 1), (22, 1), (21, 18), (22, 18)], fill=(236, 236, 232, 255))
    return outlined(art)


def kayak():
    """A kayak seen from its side, high enough to hide the legs of whoever sits in it, its paddle across: 48 x 24."""
    art, d = sheet(48, 24)
    hull = ((250, 196, 92), (232, 140, 48), (176, 88, 40))
    d.polygon([(1, 11), (7, 8), (40, 8), (46, 11), (40, 18), (34, 20), (13, 20), (7, 18)], fill=B(hull))
    d.line([(2, 11), (7, 9), (40, 9), (45, 11)], fill=L(hull))
    d.polygon([(3, 14), (8, 17), (14, 19), (33, 19), (39, 17), (44, 14), (34, 20), (13, 20)], fill=D(hull))
    d.line((9, 13, 38, 13), fill=(246, 244, 232, 255))
    d.ellipse((13, 5, 34, 11), fill=(48, 50, 62, 255))
    d.rectangle((13, 8, 34, 9), fill=L(hull))
    d.line((5, 3, 42, 10), fill=B(PALE_WOOD), width=2)
    for x, y in ((1, 1), (39, 8)):
        d.ellipse((x, y, x + 7, y + 5), fill=(84, 160, 196, 255))
        d.line((x + 2, y + 1, x + 5, y + 1), fill=(150, 210, 232, 255))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    for x0, x1, y in ((4, 14, 21), (20, 34, 22), (38, 44, 20)):
        d.line((x0, y, x1, y), fill=(226, 242, 250, 255))
    return art


def reeds():
    """A dense wall of tall reeds with feathery tops, taller than a person, 36 x 52."""
    art, d = sheet(36, 52)
    rng = random.Random("carrizo")
    stems = sorted(((rng.randint(2, 33), rng.randint(6, 18)) for _ in range(22)), key=lambda s: s[1])
    for x, top in stems:
        lean = rng.choice((-1, 0, 0, 1))
        tone = rng.choice(REED)
        d.line((x, 51, x + lean, top + 6), fill=rgba(tone))
        d.line((x + 1, 51, x + 1 + lean, top + 10), fill=rgba(REED[2]))
        # a leaf off the stem
        ly = rng.randint(top + 14, 44)
        side = rng.choice((-1, 1))
        d.line((x, ly, x + side * 4, ly - 5), fill=rgba(REED[0] if side < 0 else REED[1]))
        # the plume: a soft drooping tuft
        px, py = x + lean, top
        d.ellipse((px - 2, py, px + 3, py + 7), fill=B(PLUME))
        d.point([(px - 1, py + 1), (px, py)], fill=L(PLUME))
        d.point([(px + 2, py + 5), (px + 3, py + 7), (px + 1, py + 6)], fill=D(PLUME))
    d.rectangle((1, 46, 34, 51), fill=B(REED))
    for x in range(1, 35, 2):
        d.point((x, 46 - (x % 3)), fill=L(REED))
    speckle(art, (1, 20, 34, 51), [REED[2]], 0.05, "carrizo-shade")
    return grounded(outlined(art, (36, 58, 40, 255)), (0, 48, 35, 51))


def cliff_gap():
    """A gap in a cliff top: the path ends in a broken edge over a dark drop to the far lip, a small warning
    stake on the near side, 32 x 40."""
    art, d = sheet(32, 40)
    # the far lip, its grass and its face falling away into the dark
    d.rectangle((0, 10, 31, 20), fill=B(EARTH))
    d.line((0, 10, 31, 10), fill=L(EARTH))
    for x in range(1, 31, 3):
        d.line((x, 10, x, 8 + x % 2), fill=B(LEAF))
    far = [(0, 16), (5, 17), (9, 16), (14, 18), (19, 16), (24, 17), (28, 16), (31, 17)]
    near = [(31, 31), (27, 29), (23, 32), (18, 29), (14, 31), (9, 28), (5, 31), (0, 29)]
    d.polygon(far + near, fill=(26, 20, 28, 255))
    for x in range(32):
        (xa, ya), (xb, yb) = next((p, q) for p, q in zip(far, far[1:]) if p[0] <= x <= q[0])
        edge = round(ya + (yb - ya) * (x - xa) / max(xb - xa, 1))
        for y, tone in ((edge, D(EARTH)), (edge + 1, D(EARTH)), (edge + 2, (96, 68, 58, 255)), (edge + 3, (96, 68, 58, 255)),
                        (edge + 4, (64, 46, 46, 255)), (edge + 5, (64, 46, 46, 255)), (edge + 6, (44, 32, 38, 255))):
            d.point((x, y), fill=tone)
    # the near lip: broken earth with crumbs falling off its edge
    d.polygon(near + [(0, 39), (31, 39)], fill=B(EARTH))
    d.line(near, fill=L(EARTH))
    speckle(art, (0, 30, 31, 39), [EARTH[0], EARTH[2]], 0.12, "cortado")
    d.point([(10, 26), (19, 24), (15, 27)], fill=D(EARTH))
    d.point([(6, 36), (22, 37), (13, 38)], fill=B(STONE))
    # the warning stake: a short post striped red and white with a little flag
    d.rectangle((26, 22, 28, 37), fill=(250, 250, 244, 255))
    for y in (23, 29):
        d.rectangle((26, y, 28, y + 2), fill=B(RED))
    d.polygon([(29, 22), (31, 24), (29, 26)], fill=B(RED))
    return outlined(art)


def visitors_centre():
    """A low modern visitors' centre: wood cladding and big glass panes under a flat green roof with grass on it,
    a glass door on the third tile and a blank information panel beside it, 160 x 96."""
    art, d = sheet(160, 96)
    # the green roof: a slab with a lip and tufts of grass growing on it
    d.rectangle((2, 18, 157, 30), fill=INK)
    d.rectangle((3, 19, 156, 26), fill=B(LEAF))
    d.rectangle((3, 27, 156, 29), fill=(110, 104, 96, 255))
    d.line((3, 27, 156, 27), fill=(150, 146, 136, 255))
    rng = random.Random("centro-roof")
    for x in range(4, 156, 3):
        h = rng.randint(1, 4)
        d.line((x, 19, x, 19 - h), fill=rgba(rng.choice(LEAF)))
    speckle(art, (3, 19, 156, 26), [LEAF[0], LEAF[2], (220, 210, 120)], 0.15, "centro-grass")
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


def thatch(d, x0, x1, y0, y1, seed):
    """Reed thatch: short straw strokes in three tones, a darker fringe at the eaves."""
    rng = random.Random(seed)
    d.rectangle((x0, y0, x1, y1), fill=B(STRAW))
    for _ in range((x1 - x0) * (y1 - y0) // 3):
        x, y = rng.randint(x0, x1), rng.randint(y0, y1 - 2)
        d.line((x, y, x + rng.choice((-1, 0, 1)), y + 2), fill=rgba(rng.choice(STRAW)))
    for x in range(x0, x1 + 1):
        d.line((x, y1 - 1 + (x % 2), x, y1 + 1 + (x % 3 == 0)), fill=D(STRAW))


def hide():
    """A wooden bird hide on stilts: a plank box under a reed-thatched roof with one long narrow viewing slit,
    steps up to its door on the third tile, 160 x 112."""
    art, d = sheet(160, 112)
    # stilts and cross braces
    for x in (12, 46, 112, 144):
        d.rectangle((x, 78, x + 3, 104), fill=INK)
        d.rectangle((x + 1, 78, x + 2, 104), fill=B(WOOD))
    for x0, x1 in ((15, 46), (115, 144)):
        d.line((x0, 82, x1, 100), fill=D(WOOD), width=2)
        d.line((x0, 100, x1, 82), fill=B(WOOD), width=2)
    # the plank box
    d.rectangle((6, 34, 153, 80), fill=INK)
    for y in range(35, 80):
        d.line((7, y, 152, y), fill=(L(PLANK), B(PLANK), B(PLANK), D(PLANK))[(y - 35) % 4])
    for x in range(26, 152, 30):
        d.line((x, 35, x, 79), fill=D(PLANK))
    speckle(art, (7, 35, 152, 79), [PLANK[2]], 0.04, "hide")
    # the long narrow viewing slit, with a little flap above it
    d.rectangle((14, 44, 146, 49), fill=INK)
    d.rectangle((15, 45, 145, 48), fill=(30, 26, 34, 255))
    d.rectangle((14, 41, 146, 43), fill=D(PLANK))
    # the roof of reed thatch, its eaves over the walls
    d.polygon([(0, 36), (20, 6), (139, 6), (159, 36)], fill=INK)
    straw = Image.new("RGBA", art.size, CLEAR)
    thatch(ImageDraw.Draw(straw), 2, 157, 8, 34, "hide-thatch")
    mask = Image.new("L", art.size, 0)
    ImageDraw.Draw(mask).polygon([(1, 36), (21, 7), (138, 7), (158, 36)], fill=255)
    art.paste(straw, (0, 0), mask)
    d = ImageDraw.Draw(art)
    d.polygon([(0, 36), (20, 6), (139, 6), (159, 36)], outline=INK)
    d.line((20, 6, 139, 6), fill=INK)
    d.rectangle((18, 4, 141, 7), fill=D(STRAW))
    # the door on the third tile and the steps down to the ground
    d.rectangle((70, 52, 89, 80), fill=INK)
    d.rectangle((71, 53, 88, 79), fill=B(WOOD))
    d.line((71, 53, 71, 79), fill=L(WOOD))
    d.line((79, 53, 79, 79), fill=D(WOOD))
    d.point((86, 67), fill=B(IRON))
    d.rectangle((66, 80, 93, 82), fill=INK)
    for i, y in enumerate(range(83, 111, 4)):
        d.rectangle((68, y, 91, y + 3), fill=INK)
        d.rectangle((69, y, 90, y + 2), fill=B(WOOD))
        d.line((69, y, 90, y), fill=L(WOOD))
    for x in (66, 92):
        d.line((x, 70, x, 110), fill=INK)
        d.line((x + (1 if x < 80 else -1), 70, x + (1 if x < 80 else -1), 110), fill=B(WOOD))
    d.line((66, 70, 66, 80), fill=INK)
    # reeds at the foot of the stilts
    rng = random.Random("hide-reeds")
    for x in list(range(0, 62, 3)) + list(range(98, 160, 3)):
        h = rng.randint(6, 14)
        d.line((x, 111, x + rng.choice((-1, 0, 1)), 111 - h), fill=rgba(rng.choice(REED)))
    return art


# ---------------------------------------------------------------- inside the hide


def planks(d, box):
    x0, y0, x1, y1 = box
    for y in range(y0, y1 + 1):
        d.line((x0, y, x1, y), fill=(L(PLANK), B(PLANK), B(PLANK), D(PLANK))[(y - y0) % 4])


def slit():
    """A narrow viewing slit in a plank wall, the lagoon and its reeds seen through it, 32 x 32."""
    art, d = sheet(32, 32)
    d.rectangle((0, 2, 31, 31), fill=WOOD_INK)
    planks(d, (1, 3, 30, 30))
    d.rectangle((2, 12, 29, 19), fill=INK)
    d.rectangle((3, 13, 28, 18), fill=(176, 214, 232, 255))
    d.rectangle((3, 16, 28, 18), fill=B(SKY))
    d.line((5, 17, 10, 17), fill=L(SKY))
    d.line((17, 18, 22, 18), fill=L(SKY))
    for x in (4, 6, 24, 26, 27):
        d.line((x, 18, x, 14 + x % 3), fill=B(REED))
    d.rectangle((2, 9, 29, 11), fill=D(PLANK))
    d.line((2, 9, 29, 9), fill=L(PLANK))
    d.rectangle((2, 20, 29, 21), fill=B(PLANK))
    return art


def bird_chart():
    """A wall chart of bird silhouettes in rows, pinned at the corners, no letters, 32 x 32."""
    art, d = sheet(32, 32)
    d.rectangle((3, 2, 28, 30), fill=INK)
    d.rectangle((4, 3, 27, 29), fill=(246, 240, 220, 255))
    d.rectangle((4, 3, 27, 5), fill=(120, 160, 120, 255))
    ink = (70, 76, 96, 255)
    # a heron, a duck, a little bird, a bird of prey, a wader, a swallow
    d.line((7, 13, 7, 9), fill=ink); d.point([(8, 8), (9, 8), (6, 14), (8, 14)], fill=ink)
    d.ellipse((6, 11, 10, 14), fill=ink)
    d.ellipse((13, 11, 18, 14), fill=ink); d.rectangle((17, 9, 18, 11), fill=ink); d.point((19, 10), fill=ink)
    d.ellipse((22, 11, 25, 14), fill=ink); d.point([(25, 10), (26, 10), (21, 13)], fill=ink)
    d.polygon([(6, 20), (12, 18), (9, 21)], fill=ink); d.polygon([(6, 20), (0 + 6, 22), (10, 21)], fill=ink)
    d.ellipse((14, 18, 17, 21), fill=ink); d.line((15, 21, 15, 25), fill=ink); d.line((17, 21, 17, 25), fill=ink); d.point((18, 18), fill=ink)
    d.polygon([(21, 20), (26, 18), (24, 21), (27, 23), (23, 22)], fill=ink)
    for x, y in ((8, 27), (18, 27)):
        d.line((x - 3, y, x + 3, y), fill=(190, 184, 166, 255))
    for x, y in ((4, 3), (27, 3)):
        d.point((x, y), fill=B(RED))
    return art


def scope():
    """A spotting scope on a tripod, 32 x 48."""
    art, d = sheet(32, 48)
    for top, foot in (((16, 22), (6, 46)), ((16, 22), (26, 46)), ((16, 22), (16, 46))):
        d.line(top + foot, fill=B(IRON), width=1)
        d.line((top[0] + 1, top[1], foot[0] + 1, foot[1]), fill=D(IRON))
    d.rectangle((14, 18, 18, 23), fill=B(IRON))
    # the scope: a long body angled up with a sunshade and an eyepiece
    d.polygon([(4, 16), (24, 10), (26, 15), (6, 21)], fill=(70, 110, 84, 255))
    d.line((4, 16, 24, 10), fill=(110, 150, 120, 255))
    d.polygon([(22, 9), (29, 7), (30, 13), (24, 15)], fill=(50, 80, 62, 255))
    d.ellipse((27, 7, 31, 13), fill=(120, 170, 200, 255))
    d.rectangle((1, 17, 5, 21), fill=(40, 40, 50, 255))
    d.rectangle((11, 16, 14, 19), fill=B(IRON))
    return grounded(outlined(art), (4, 44, 28, 47))


def boots():
    """A pair of green rubber boots standing side by side, 32 x 32."""
    art = Image.new("RGBA", (32, 32), CLEAR)
    for x in (4, 16):
        layer, d = sheet(32, 32)
        d.rectangle((x + 1, 8, x + 8, 26), fill=B(RUBBER))
        d.rounded_rectangle((x + 1, 22, x + 12, 29), 2, fill=B(RUBBER))
        d.line((x + 2, 9, x + 2, 25), fill=L(RUBBER))
        d.line((x + 8, 9, x + 8, 23), fill=D(RUBBER))
        d.rectangle((x + 1, 8, x + 8, 10), fill=D(RUBBER))
        d.rectangle((x + 1, 28, x + 12, 29), fill=(50, 54, 52, 255))
        d.point([(x + 4, 18), (x + 6, 24)], fill=(120, 96, 70, 255))
        art.alpha_composite(outlined(layer))
    return grounded(art, (2, 28, 30, 31))


def shears():
    """Long-handled pruning shears leaning on the wall, 32 x 48."""
    art, d = sheet(32, 48)
    for (a, b) in (((9, 46), (19, 14)), ((16, 46), (19, 14))):
        d.line(a + b, fill=B(WOOD), width=2)
        d.line((a[0] + 1, a[1], b[0] + 1, b[1]), fill=D(WOOD))
    for a in ((9, 46), (16, 46)):
        d.rectangle((a[0] - 1, a[1] - 6, a[0] + 2, a[1]), fill=B(RED))
    d.polygon([(18, 14), (21, 13), (26, 2), (23, 3)], fill=L(STONE))
    d.polygon([(20, 14), (22, 12), (20, 1), (19, 4)], fill=B(STONE))
    d.line((23, 3, 26, 2), fill=D(STONE))
    d.ellipse((18, 12, 22, 16), fill=D(IRON))
    return grounded(outlined(art), (6, 45, 22, 47))


def notebook_lectern():
    """An open field notebook on a small wooden lectern, its lines drawn as squiggles, 32 x 40."""
    art, d = sheet(32, 40)
    d.rectangle((14, 18, 17, 37), fill=B(WOOD))
    d.line((14, 18, 14, 37), fill=L(WOOD))
    d.rectangle((9, 36, 22, 38), fill=B(WOOD))
    d.polygon([(3, 16), (28, 16), (30, 22), (1, 22)], fill=B(WOOD))
    d.line((1, 22, 30, 22), fill=D(WOOD))
    d.polygon([(4, 8), (15, 10), (15, 19), (3, 17)], fill=(248, 244, 228, 255))
    d.polygon([(16, 10), (27, 8), (28, 17), (16, 19)], fill=(236, 230, 212, 255))
    d.line((15, 10, 15, 19), fill=(190, 180, 160, 255))
    for y in (11, 13, 15):
        for x in range(5, 14):
            d.point((x, y + (x // 2) % 2), fill=(110, 120, 150, 255))
        for x in range(17, 26):
            d.point((x, y - 1 + (x // 2) % 2), fill=(110, 120, 150, 255))
    d.point([(22, 16), (23, 16), (21, 17)], fill=(80, 90, 120, 255))
    d.line((26, 6, 22, 12), fill=B(YELLOW))
    d.point((22, 12), fill=INK)
    return grounded(outlined(art, WOOD_INK), (6, 37, 25, 39))


# ---------------------------------------------------------------- the mist and the works




def heron_in_mist():
    """A giant night heron glimpsed in the mist: only a soft grey-blue silhouette on one leg, hunched, two long
    nape plumes, its edges fraying into the fog, one small round red eye, 96 x 128."""
    w, h = 96, 128
    mask = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(mask)
    d.ellipse((30, 54, 82, 98), fill=255)            # the hunched body
    d.polygon([(76, 68), (90, 96), (70, 94)], fill=255)  # the wing tips past the tail
    d.ellipse((16, 30, 42, 52), fill=255)            # the head, low on the shoulders
    d.polygon([(30, 48), (42, 46), (44, 58), (32, 58)], fill=255)  # the short neck
    d.polygon([(19, 39), (0, 43), (19, 46)], fill=255)  # the thick dagger bill
    for k in range(2):                                # two long nape plumes trailing back
        d.line((38, 34 + k * 3, 62 + k * 4, 44 + k * 9), fill=255, width=2)
    d.rectangle((54, 96, 57, 122), fill=255)          # the one leg
    d.polygon([(46, 126), (55, 120), (66, 126)], fill=255)
    soft = mask.filter(ImageFilter.GaussianBlur(1.6))
    art = Image.new("RGBA", (w, h), CLEAR)
    px, sp = art.load(), soft.load()
    for y in range(h):
        for x in range(w):
            v = sp[x, y] / 255
            # fog drifts across in soft bands, thinning the shape where it is thick
            v *= 0.86 + 0.14 * math.sin(y / 6.0 + math.sin(x / 9.0) * 1.5)
            if v > 0.62:
                px[x, y] = (118, 134, 160, 214)
            elif v * 16 * 1.3 > BAYER[y % 4][x % 4] + 1:
                px[x, y] = (138, 152, 176, round(90 + 120 * v))
    dd = ImageDraw.Draw(art)
    # the two plumes drawn again over the blur so their length reads, fading as they go
    for k, (x1, y1) in enumerate(((66, 46), (72, 56))):
        steps = 30
        for i in range(steps):
            x = 38 + (x1 - 38) * i / steps
            y = 33 + k * 3 + (y1 - 33 - k * 3) * i / steps
            if i < steps * 0.6 or (i + k) % 2 == 0:
                dd.point((round(x), round(y)), fill=(118, 134, 160, 214 - i * 3))
    # wisps of mist in front of the leg
    for y, x0, x1 in ((100, 20, 70), (112, 34, 86), (118, 8, 50)):
        for x in range(x0, x1, 2):
            dd.point((x, y + (x // 6) % 2), fill=(214, 224, 236, 120))
    # one small round red eye
    dd.rectangle((24, 38, 25, 39), fill=(230, 40, 40, 255))
    dd.point((25, 38), fill=(255, 140, 120, 255))
    return art


def works_fence():
    """A works fence across a road: two red-and-white striped barriers and a blank yellow panel, reeds growing
    through it, 64 x 40."""
    art = Image.new("RGBA", (64, 40), CLEAR)
    back, d = sheet(64, 40)
    rng = random.Random("valla")
    for x in range(2, 62, 3):
        top = rng.randint(14, 26)
        d.line((x, 39, x + rng.choice((-1, 0, 1)), top), fill=rgba(rng.choice(REED)))
    art.alpha_composite(outlined(back, (36, 58, 40, 255)))
    for x0 in (1, 39):
        bar, d = sheet(64, 40)
        for x in (x0 + 2, x0 + 20):
            d.rectangle((x, 22, x + 1, 37), fill=B(IRON))
            d.rectangle((x - 2, 36, x + 3, 37), fill=D(IRON))
        d.rectangle((x0, 18, x0 + 23, 25), fill=(250, 250, 244, 255))
        for x in range(x0, x0 + 24):
            if ((x - x0) // 4) % 2 == 0:
                d.line((x, 18, x, 25), fill=B(RED))
        d.line((x0, 25, x0 + 23, 25), fill=(200, 200, 196, 255))
        art.alpha_composite(outlined(bar))
    panel, d = sheet(64, 40)
    d.rectangle((30, 26, 31, 38), fill=B(IRON))
    d.rectangle((26, 8, 37, 27), fill=B(YELLOW))
    d.line((26, 8, 37, 8), fill=L(YELLOW))
    d.rectangle((28, 10, 35, 25), outline=D(YELLOW))
    art.alpha_composite(outlined(panel))
    front, d = sheet(64, 40)
    for x in (5, 9, 33, 52, 58):
        top = rng.randint(20, 30)
        d.line((x, 39, x, top), fill=B(REED))
        d.point((x - 1, top + 2), fill=L(REED))
    art.alpha_composite(front)
    return grounded(art, (0, 36, 63, 39))


## file under assets/ -> the function that draws it.
PICTURES = {
    "objects/barca.png": boat,
    "objects/piragua.png": kayak,
    "objects/carrizo.png": reeds,
    "objects/cortado.png": cliff_gap,
    "buildings/centro_5.png": visitors_centre,
    "buildings/observatorio_5.png": hide,
    "objects/ventanuco.png": slit,
    "objects/lamina_aves.png": bird_chart,
    "objects/telescopio.png": scope,
    "objects/botas_agua.png": boots,
    "objects/tijeras_podar.png": shears,
    "objects/cuaderno_campo.png": notebook_lectern,
    "objects/garza_niebla.png": heron_in_mist,
    "objects/valla_obras.png": works_fence,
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
