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
from generate_torrejon import (LISBON, ashlar, band, beam, mix, ramp5, slate, tiles, toned, under, window)  # noqa: E402
from kit import (ASSETS, B, BAYER, CLEAR, D, INK, IRON, L, LEAF, PALE_WOOD, RED, SHADOW, SKY, STONE, STRAW, WOOD,  # noqa: E402
                 WOOD_INK, YELLOW, ball, bricks, grounded, outlined, rgba, sheet, speckle)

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


# ---------------------------------------------------------------- the gypsum cliffs

TILE = 32
## Gypsum from the dark of a crack to a bed in full sun, the marl between its beds and the esparto on its top.
YESO = [(84, 64, 62), (132, 112, 104), (174, 154, 134), (206, 192, 168), (230, 222, 204), (246, 242, 230)]
MARL = [(78, 54, 50), (116, 86, 74), (150, 118, 94), (180, 148, 116), (204, 176, 140), (222, 200, 164)]
DRY = [(104, 104, 62), (142, 140, 80), (182, 172, 98), (216, 204, 130)]


def buttresses(wide, seed):
    """Where the face stands out along `wide` pixels that join end to end: [(x, how far)]."""
    r = random.Random(seed)
    at, found = 0, []
    while at < wide - 16:
        found.append((at, r.uniform(0.55, 1.0)))
        at += r.randint(17, 34)
    return found


def relief(ribs, wide, x):
    """(light from -1 to 1, True in the crack between two buttresses) at `x` of a face with those `ribs`."""
    x %= wide
    for i, (at, out) in enumerate(ribs):
        nxt = ribs[(i + 1) % len(ribs)][0] + (wide if i + 1 == len(ribs) else 0)
        if at <= x < nxt:
            t = (x - at) / (nxt - at)
            return (out * (0.9 if t < 0.2 else 0.45 if t < 0.55 else -0.35 if t < 0.82 else -0.9), x - at < 1.5)
    return 0.0, False


def cliff(art, box, crest, toe, seed, holes=2):
    """Paints a gypsum cliff in `box` between the lines `crest`(x) and `toe`(x): flat pale beds with darker marl
    between them, broken into buttresses by upright cracks, `holes` hollows every four tiles and dry grass on top.
    What `box` holds joins end to end."""
    x0, y0, x1, y1 = box
    wide = x1 - x0 + 1
    r = random.Random(f"{seed} beds")
    ribs = buttresses(wide, f"{seed} ribs")
    beds, y = [], y0
    while y <= y1 + 12:
        for ramp, thick, lift in ((YESO, r.randint(6, 10), 0.0), (MARL, r.randint(2, 4), -0.06)):
            beds.append((y, y + thick, ramp, lift + r.uniform(-0.06, 0.06)))
            y += thick
    grain = [[r.uniform(-0.05, 0.05) for _ in range(32)] for _ in range(32)]
    px = art.load()
    turn = 2 * math.pi / wide
    for x in range(x0, x1 + 1):
        side, crack = relief(ribs, wide, x - x0)
        sag = round(1.6 * math.sin((x - x0) * turn * 2) + 1.1 * math.sin((x - x0) * turn * 5 + 1) + (1 if side < 0 else 0))
        a, b = crest(x), toe(x)
        for y in range(max(0, a), min(art.height - 1, b) + 1):
            top, foot, ramp, lift = next(bed for bed in beds if bed[0] <= max(y0, y - sag) < bed[1])
            light = 0.66 + 0.24 * side + lift + grain[y // 2 % 32][(x - x0) // 2 % 32] - 0.16 * (y - a) / max(1, b - a)
            if ramp is YESO:
                light += 0.12 if y - sag == top else -0.14 if y - sag == foot - 1 else 0
            if crack and (y // 5 + x // 40) % 4:
                light -= 0.42
            if y - a < 3:
                light += 0.12
            px[x, y] = toned([rgba(c) for c in ramp], max(0.03, light), x, y)
    # hollows where the choughs and the falcon nest
    d = ImageDraw.Draw(art)
    for i in range(holes * wide // (4 * TILE)):
        x = x0 + round((i + r.uniform(0.25, 0.75)) * wide / (holes * wide // (4 * TILE)))
        a, b = crest(x), toe(x)
        if b - a < 40 or x - x0 < 8 or x1 - x < 8:
            continue
        y = r.randint(a + 12, a + max(13, (b - a) * 6 // 10))
        half = r.choice((3, 4, 5))
        d.pieslice((x - half, y - 2, x + half, y + 6), 180, 360, fill=rgba((52, 38, 44)))
        d.rectangle((x - half, y + 2, x + half - 1, y + 3), fill=rgba((72, 52, 54)))
        d.line((x - half - 1, y + 4, x + half, y + 4), fill=rgba(YESO[5]))
    # what has fallen from it
    for x in range(x0, x1 + 1):
        b = toe(x)
        heap = max(0, round(4 + 3 * math.sin((x - x0) * turn * 7) + 2 * math.sin((x - x0) * turn * 13 + 2)))
        for y in range(max(0, b - heap), b + 1):
            if y < art.height and y > crest(x) + 14:
                px[x, y] = toned([rgba(c) for c in YESO], 0.86 - 0.5 * (y - b + heap) / max(1, heap) + r.uniform(-0.12, 0.12), x, y)
        if b < art.height:
            px[x, b] = rgba(mix(YESO[0], INK[:3], 0.4))


def esparto_top(art, line, x0, x1, seed):
    """Dry grass along the edge `line`(x) of a cliff top, in clumps."""
    r = random.Random(seed)
    px = art.load()
    for x in range(x0, x1 + 1):
        y = line(x)
        tall = r.choice((1, 2, 2, 3, 4)) if r.random() < 0.6 else 1
        for i in range(-1, tall):
            if 0 <= y - i < art.height:
                px[x, y - i] = rgba(DRY[0] if i == -1 else DRY[min(3, 1 + i)])


## A cliff face as the world lays it (LillomonTiles.face_piece): FACE_ACROSS tiles that join end to end, with their
## ends whole, cut on the left, on the right and on both, side by side; alone, the top of a taller one, its middle and
## its foot, one under another. Each piece rises FACE_RISE pixels over its tile.
FACE_ACROSS = 8
FACE_RISE = 14


def cortado_yeso():
    """The gypsum face the cliffs are made of, 1024 x 184."""
    wide, cell = FACE_ACROSS * TILE, TILE + FACE_RISE
    art = Image.new("RGBA", (wide * 4, cell * 4), CLEAR)
    turn = 2 * math.pi / wide

    def crest(x):
        return round(7 + 2 * math.sin(turn * x * 4) + 1.6 * math.sin(turn * x * 9 + 1) + 1.2 * math.sin(turn * x * 17))
    for row, tall in enumerate((1, 3, 3, 3)):
        high = FACE_RISE + tall * TILE
        face, _ = sheet(wide, high)
        cliff(face, (0, 0, wide - 1, high - 1), crest, lambda x: high - 2 - round(1.4 + 1.4 * math.sin(turn * x * 6)), "cortado", 3)
        esparto_top(face, crest, 0, wide - 1, "cortado top")
        cut = (0, 0, TILE, 2 * TILE)[row]
        piece = face.crop((0, cut, wide, cut + cell))
        if row >= 2:
            piece.paste(CLEAR, (0, 0, wide, FACE_RISE))
        for ends in range(4):
            shaped = piece.copy()
            sp = shaped.load()
            for tile in range(FACE_ACROSS):
                for y in range(cell):
                    bite = 2 + round(1.4 * math.sin(y / 4.0 + tile))
                    for i in range(bite + 1):
                        for side in (1, 2):
                            x = tile * TILE + (i if side == 1 else TILE - 1 - i)
                            if ends & side and sp[x, y][3] == 255:
                                sp[x, y] = CLEAR if i < bite else rgba(mix(YESO[0], INK[:3], 0.4))
            art.paste(shaped, (ends * wide, row * cell))
    return art


def shrub(art, x, y, half, r):
    """A low round bush on a slope, lit from the left."""
    d = ImageDraw.Draw(art)
    tones = [(52, 66, 46), (74, 94, 58), (104, 124, 72), (140, 154, 92)]
    d.ellipse((x - half + 2, y - 2, x + half + 2, y + 2), fill=rgba(mix(YESO[1], INK[:3], 0.3)))
    d.ellipse((x - half, y - half, x + half, y + 1), fill=rgba(tones[0]))
    d.ellipse((x - half, y - half, x + half - 2, y - 1), fill=rgba(tones[1]))
    d.ellipse((x - half + 1, y - half, x, y - half // 2), fill=rgba(tones[2]))
    for _ in range(half):
        art.putpixel((x + r.randint(-half + 1, half - 2), y + r.randint(-half + 1, -1)), rgba(r.choice((tones[0], tones[3], tones[2]))))


def dry_top(art, back, crest, x0, x1, seed):
    """The top of a cliff from the line `back`(x) to its edge `crest`(x): dry meadow with paler patches and tufts."""
    r = random.Random(seed)
    px = art.load()
    ramp = [rgba(c) for c in ((132, 128, 74), (160, 152, 90), (184, 172, 108), (204, 190, 128), (220, 208, 150))]
    for x in range(x0, x1 + 1):
        for y in range(max(0, back(x)), min(art.height - 1, crest(x)) + 1):
            light = 0.52 + 0.16 * math.sin(x / 17.0 + y / 5.0) + 0.1 * math.sin(x / 7.0 - y / 3.0) + r.uniform(-0.05, 0.05)
            px[x, y] = toned(ramp, light, x, y)
    d = ImageDraw.Draw(art)
    for _ in range((x1 - x0) // 7):
        x = r.randint(x0 + 4, x1 - 4)
        if crest(x) - back(x) < 12:
            continue
        y = r.randint(back(x) + 8, crest(x) - 2)
        for lean in (-3, -1, 0, 2, 3):
            d.line((x, y, x + lean, y - r.randint(4, 7)), fill=rgba(DRY[0 if lean > 1 else 3 if lean < 0 else 2]))


def cypress(art, cx, foot, tall, half=6):
    """A cypress: a dark flame of leaves, lit down its left side."""
    r = random.Random(f"cypress {cx}")
    px = art.load()
    tones = [rgba(c) for c in ((26, 44, 40), (38, 64, 50), (54, 88, 62), (82, 118, 76))]
    for y in range(foot - tall, foot + 1):
        t = (y - foot + tall) / tall
        out = half * min(1.0, 1.9 * t ** 0.7) * (1 if t < 0.85 else 1 - (t - 0.85) * 2)
        for x in range(round(cx - out), round(cx + out) + 1):
            if 0 <= x < art.width and 0 <= y < art.height:
                n = (x - cx) / max(1.0, out)
                px[x, y] = toned(tones, 0.55 - 0.42 * n + r.uniform(-0.16, 0.16) - (0.2 if (x + y // 3) % 5 == 0 else 0), x, y)
    ImageDraw.Draw(art).line((cx, foot + 1, cx, foot + 3), fill=rgba((84, 60, 52)), width=2)


def acantilado():
    """The cliffs that wall the north side of the lagoon: a dry top with scrub and, under its broken edge, gypsum in
    flat beds, 416 x 168."""
    art, _ = sheet(416, 168)

    def fall(x):
        """How far the hill has come down at `x`, near its two ends: 0 to 1."""
        near = min(x, 415 - x)
        return (1 - near / 34.0) ** 2 if near < 34 else 0.0

    def back(x):
        return round(9 + 5 * math.sin(x / 31.0) + 3 * math.sin(x / 11.0 + 1) + 70 * fall(x))

    def crest(x):
        return round(58 + 7 * math.sin(x / 43.0 + 0.8) + 4 * math.sin(x / 17.0) + 2 * math.sin(x / 5.3) + 62 * fall(x))

    def toe(x):
        return round(161 + 2 * math.sin(x / 13.0) + 1.2 * math.sin(x / 4.1))
    cliff(art, (0, 40, 415, 167), crest, toe, "campillo", 3)
    dry_top(art, back, crest, 0, 415, "campillo top")
    esparto_top(art, crest, 0, 415, "campillo edge")
    r = random.Random("campillo scrub")
    for _ in range(26):
        x = r.randint(10, 405)
        shrub(art, x, r.randint(back(x) + 9, crest(x) - 3), r.choice((4, 5, 6, 7)), r)
    for _ in range(9):
        x = r.randint(10, 405)
        shrub(art, x, r.randint(crest(x) + 50, toe(x) - 3), r.choice((3, 4, 5)), r)
    return under(outlined(art, rgba(mix(YESO[0], INK[:3], 0.6))), lambda s: s.rectangle((2, 156, 415, 167), fill=SHADOW))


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


# ---------------------------------------------------------------- the landmarks

CONVENT = ramp5((226, 196, 160), (106, 78, 66))
CONCRETE = ramp5((214, 211, 202), (104, 100, 98))
CORTEN = ramp5((222, 124, 78), (92, 40, 36))
LOUVRE = ramp5((190, 206, 216), (72, 88, 104))
CREAM = ramp5((252, 240, 214), (150, 130, 112))
HIDE = ramp5((184, 188, 192), (62, 64, 74))
IVORY = ((252, 246, 228), (230, 218, 188), (176, 156, 128))
HONEY = ((244, 196, 118), (214, 154, 76), (152, 98, 52))
TEAL = ((124, 206, 192), (66, 154, 140), (38, 100, 96))
OLD_IRON = ((174, 184, 184), (124, 138, 140), (76, 88, 96))
RAIL_BRICK = ((214, 112, 88), (180, 82, 62), (138, 58, 48))
GREEN = ((110, 176, 92), (64, 128, 62), (40, 86, 50))
BLACK = ((104, 106, 120), (52, 54, 66), (32, 32, 44))


def lump(art, cx, cy, rx, ry, ramp, light=0.6):
    """A round mass lit from the top left."""
    px = art.load()
    for y in range(max(0, round(cy - ry)), min(art.height - 1, round(cy + ry)) + 1):
        for x in range(max(0, round(cx - rx)), min(art.width - 1, round(cx + rx)) + 1):
            nx, ny = (x - cx) / rx, (y - cy) / ry
            if nx * nx + ny * ny <= 1:
                px[x, y] = toned(ramp, max(0.05, light - 0.16 * nx - 0.36 * ny - 0.12 * (nx * nx + ny * ny)), x, y)


def limb(art, points, ramp, light=0.6):
    """A leg or a trunk through `points` [(x, y, half its width)], round across."""
    px = art.load()
    for (xa, ya, ra), (xb, yb, rb) in zip(points, points[1:]):
        steps = max(1, round(math.hypot(xb - xa, yb - ya) * 2))
        for i in range(steps + 1):
            t = i / steps
            cx, cy, half = xa + (xb - xa) * t, ya + (yb - ya) * t, ra + (rb - ra) * t
            for y in range(round(cy - half), round(cy + half) + 1):
                for x in range(round(cx - half), round(cx + half) + 1):
                    if 0 <= x < art.width and 0 <= y < art.height and (x - cx) ** 2 + (y - cy) ** 2 <= half * half + 0.3:
                        px[x, y] = toned(ramp, max(0.05, light - 0.3 * (x - cx) / max(1, half)), x, y)


def elephants():
    """The straight-tusked elephant and her calf at the gate of the centre, trunk to trunk behind a rope, 96 x 116."""
    ink = rgba((44, 42, 56))
    whole, _ = sheet(96, 116)

    def lay(draw):
        part, _ = sheet(96, 116)
        draw(part)
        whole.alpha_composite(outlined(part, ink))
    far = [mix(c, INK[:3], 0.28) for c in HIDE]
    lay(lambda a: (limb(a, [(56, 60, 7), (55, 96, 6)], far, 0.5), limb(a, [(85, 58, 7), (86, 96, 6)], far, 0.5)))

    def body(a):
        limb(a, [(48, 58, 8), (47, 80, 7), (47, 99, 7)], HIDE, 0.6)
        limb(a, [(77, 58, 9), (79, 78, 7), (78, 99, 7)], HIDE, 0.56)
        limb(a, [(93, 40, 2), (94, 62, 1)], HIDE, 0.4)
        lump(a, 70, 47, 25, 22, HIDE, 0.62)
        lump(a, 54, 42, 17, 20, HIDE, 0.64)
        limb(a, [(27, 34, 7), (22, 46, 5), (22, 57, 4), (27, 64, 3)], HIDE, 0.62)
        lump(a, 36, 28, 14, 16, HIDE, 0.7)
        lump(a, 35, 16, 9, 8, HIDE, 0.8)
        d = ImageDraw.Draw(a)
        for x in (44, 49, 74, 79):
            d.arc((x - 2, 99, x + 3, 106), 180, 360, fill=rgba(HIDE[4]))
        for y in (44, 48, 52, 56):
            d.line((18, y, 21, y + 1), fill=rgba(HIDE[1]))
        for x, y in ((62, 34), (72, 40), (82, 52), (66, 58), (58, 50)):
            d.arc((x - 5, y - 4, x + 5, y + 6), 200, 300, fill=rgba(HIDE[1]))
    lay(body)
    lay(lambda a: (lump(a, 47, 34, 7, 13, HIDE, 0.52), limb(a, [(46, 44, 4), (45, 50, 2)], HIDE, 0.5)))

    def tusks(a):
        d = ImageDraw.Draw(a)
        for dx, tone in ((3, IVORY[2]), (0, IVORY[1])):
            d.line([(31 + dx, 42), (20 + dx, 57), (11 + dx, 68), (3 + dx, 75)], fill=rgba(tone), width=4)
        d.line([(30, 41), (19, 56), (10, 67), (3, 74)], fill=rgba(IVORY[0]))
    lay(tusks)
    d = ImageDraw.Draw(whole)
    d.rectangle((29, 27, 31, 29), fill=ink)
    d.point((29, 27), fill=(255, 255, 255, 255))
    d.arc((26, 23, 34, 31), 200, 330, fill=rgba(HIDE[1]))

    def calf(a):
        small = [mix(c, (214, 190, 176), 0.18) for c in HIDE]
        limb(a, [(5, 88, 4), (5, 101, 4)], small, 0.55)
        limb(a, [(17, 88, 4), (17, 101, 4)], small, 0.6)
        lump(a, 11, 84, 11, 9, small, 0.66)
        lump(a, 22, 78, 8, 8, small, 0.72)
        limb(a, [(28, 79, 3), (32, 75, 2), (31, 68, 2)], small, 0.7)
        lump(a, 18, 80, 4, 6, small, 0.5)
    lay(calf)
    d = ImageDraw.Draw(whole)
    d.rectangle((24, 76, 25, 77), fill=ink)
    # the ground they stand on and the rope before them
    front, d = sheet(96, 116)
    for x in (4, 25, 47, 69, 90):
        d.rectangle((x - 2, 97, x + 2, 112), fill=B(HONEY))
        d.line((x - 2, 97, x - 2, 112), fill=L(HONEY))
        d.line((x + 2, 97, x + 2, 112), fill=D(HONEY))
        d.ellipse((x - 2, 95, x + 2, 98), fill=L(HONEY))
    for a, b in ((6, 23), (27, 45), (49, 67), (71, 88)):
        d.arc((a, 95, b, 106), 10, 170, fill=rgba((226, 206, 164)), width=2)
    whole.alpha_composite(outlined(front))
    return under(whole, lambda s: (s.ellipse((0, 96, 95, 114), fill=SHADOW), s.ellipse((2, 98, 93, 112), fill=rgba((196, 176, 128)))))


def visitors_centre_campillo():
    """The visitors' centre on the south shore: a long low box of grey concrete with one ribbon of glass, a square
    tower of rusted steel with a louvred top left of the door, and a wooden pergola over the way in, 224 x 172."""
    art, d = sheet(224, 172)
    # the roof slab and the wall
    ashlar(art, (2, 82, 221, 164), CONCRETE, "centro campillo", 0.72, 14, 34, 0.18)
    d.rectangle((0, 74, 223, 83), fill=rgba(CONCRETE[3]))
    d.line((0, 74, 223, 74), fill=rgba(CONCRETE[4]))
    d.line((0, 83, 223, 83), fill=rgba(CONCRETE[1]))
    d.rectangle((3, 84, 220, 87), fill=rgba(CONCRETE[0]))
    for x in (30, 140, 190):
        d.rectangle((x, 69, x + 14, 73), fill=rgba(LOUVRE[2]))
        d.line((x, 69, x + 14, 69), fill=rgba(LOUVRE[4]))
    # one ribbon of glass from end to end, the lagoon's sky in it
    d.rectangle((7, 94, 216, 134), fill=INK)
    for x in range(8, 216):
        for y in range(95, 134):
            light = 0.62 - 0.4 * (y - 95) / 39
            if (x + (y - 95)) % 58 in range(0, 9) or (x + (y - 95)) % 58 in range(12, 15):
                light += 0.28
            art.putpixel((x, y), toned([rgba(c) for c in ((58, 84, 112), (88, 130, 158), (120, 172, 194), (168, 212, 224), (214, 240, 244))], light, x, y))
    d.line((8, 124, 215, 124), fill=rgba((66, 96, 120)))
    for x in range(8, 216, 13):
        d.line((x, 95, x, 133), fill=rgba((62, 70, 90)))
        d.line((x + 1, 95, x + 1, 133), fill=rgba((176, 196, 206)))
    d.rectangle((5, 134, 218, 137), fill=rgba(CONCRETE[4]))
    d.line((5, 137, 218, 137), fill=rgba(CONCRETE[1]))
    # the tower of rusted plates
    for x in range(48, 90):
        for y in range(28, 165):
            light = 0.74 if x < 76 else 0.34
            light += 0.07 * math.sin(x * 1.3 + y * 0.11) + 0.06 * math.sin(y * 0.37 + x * 0.2)
            if (y - 28) % 23 == 0 or x in (62, 76):
                light -= 0.24
            art.putpixel((x, y), toned([rgba(c) for c in CORTEN], light, x, y))
    r = random.Random("corten")
    for _ in range(16):
        x, y = r.randint(49, 88), r.randint(30, 140)
        d.line((x, y, x, y + r.randint(5, 16)), fill=rgba(CORTEN[r.choice((1, 3))]))
    d.rectangle((46, 4, 91, 28), fill=INK)
    for y in range(5, 28):
        for x in range(47, 91):
            art.putpixel((x, y), rgba(LOUVRE[(4, 3, 1, 0)[y % 4]] if x < 77 else LOUVRE[(2, 2, 1, 0)[y % 4]]))
    d.rectangle((45, 1, 92, 4), fill=rgba(LOUVRE[3]))
    d.line((45, 1, 92, 1), fill=rgba(LOUVRE[4]))
    for x in (47, 61, 76, 90):
        d.line((x, 5, x, 27), fill=rgba(LOUVRE[1]))
    # the glass door and its pergola of logs, whose shade falls in bars
    d.rectangle((98, 106, 125, 165), fill=INK)
    for x0 in (99, 113):
        d.rectangle((x0, 107, x0 + 11, 164), fill=rgba((104, 152, 176)))
        d.polygon([(x0, 107), (x0 + 8, 107), (x0, 126)], fill=rgba((176, 216, 228)))
        d.rectangle((x0, 142, x0 + 11, 164), fill=rgba((80, 122, 150)))
    d.rectangle((109, 134, 110, 143), fill=rgba((230, 234, 238)))
    d.rectangle((114, 134, 115, 143), fill=rgba((230, 234, 238)))
    for x in (92, 131):
        d.rectangle((x - 2, 104, x + 2, 168), fill=B(WOOD))
        d.line((x - 2, 104, x - 2, 168), fill=L(WOOD))
        d.line((x + 2, 104, x + 2, 168), fill=D(WOOD))
    for y in (98, 103, 108):
        d.rectangle((86, y, 137, y + 2), fill=B(WOOD))
        d.line((86, y, 137, y), fill=L(PALE_WOOD))
        d.line((86, y + 3, 137, y + 3), fill=D(WOOD))
    # planters of reeds along the foot
    for x0, x1 in ((8, 42), (142, 214)):
        for x in range(x0, x1, 2):
            tall = r.randint(7, 17)
            d.line((x, 166, x + r.choice((-1, 0, 1)), 166 - tall), fill=rgba(r.choice(REED)))
            if r.random() < 0.3:
                d.line((x, 164 - tall, x, 167 - tall), fill=B(PLUME))
    return under(outlined(art), lambda s: s.rectangle((2, 158, 223, 171), fill=SHADOW))


def rivas_church():
    """The church of the old town: brick with pale corners, a square tower at its left under a sharp slate spire, a
    round window over the door and a stork at home on its roof, 160 x 208."""
    art, d = sheet(160, 208)
    brick = ((206, 108, 82), (178, 82, 62), (130, 56, 50))
    shade = (brick[1], mix(brick[1], brick[2], 0.5), brick[2])
    # the nave behind
    tiles(art, [(58, 92), (148, 92), (158, 124), (46, 124)])
    bricks(art, (106, 124, 153, 200), shade, "nave")
    d = ImageDraw.Draw(art)
    band(d, 104, 156, 122, CREAM, 4)
    for x in (116, 136):
        window(d, x, 138, 9, 22, CREAM, "round")
    # the gabled front with its door
    front = [(50, 200), (50, 118), (80, 84), (110, 118), (110, 200)]
    face, fd = sheet(160, 208)
    bricks(face, (48, 80, 112, 200), brick, "front")
    keep = Image.new("L", art.size, 0)
    ImageDraw.Draw(keep).polygon(front, fill=255)
    art.paste(face, (0, 0), Image.composite(face.getchannel("A"), Image.new("L", art.size, 0), keep))
    d = ImageDraw.Draw(art)
    for a, b in (((47, 119), (80, 82)), ((80, 82), (113, 119))):
        d.line((*a, *b), fill=rgba(CREAM[1]), width=6)
        d.line((*a, *b), fill=rgba(CREAM[4]), width=3)
    d.ellipse((70, 106, 90, 126), fill=rgba(CREAM[4]), outline=rgba(CREAM[1]))
    d.ellipse((73, 109, 87, 123), fill=rgba((58, 72, 104)))
    for a in range(0, 180, 45):
        t = math.radians(a)
        d.line((80 - 7 * math.cos(t), 116 - 7 * math.sin(t), 80 + 7 * math.cos(t), 116 + 7 * math.sin(t)), fill=rgba(CREAM[3]))
    d.arc((73, 109, 87, 123), 180, 270, fill=rgba((150, 190, 214)))
    d.rectangle((64, 150, 96, 200), fill=rgba(CREAM[3]))
    d.pieslice((64, 136, 96, 166), 180, 360, fill=rgba(CREAM[4]))
    d.rectangle((94, 151, 96, 200), fill=rgba(CREAM[1]))
    d.rectangle((69, 152, 91, 200), fill=INK)
    d.pieslice((69, 141, 91, 163), 180, 360, fill=INK)
    d.rectangle((70, 153, 90, 199), fill=B(WOOD))
    d.pieslice((70, 142, 90, 162), 180, 360, fill=B(WOOD))
    for x in range(72, 91, 4):
        d.line((x, 146, x, 199), fill=D(WOOD))
    d.line((80, 142, 80, 199), fill=INK)
    for y in (160, 184):
        d.line((70, y, 90, y), fill=B(IRON))
    # the tower
    bricks(art, (6, 70, 36, 200), brick, "torre")
    bricks(art, (37, 70, 46, 200), shade, "torre2")
    d = ImageDraw.Draw(art)
    for y in range(72, 198, 12):
        for x0, x1, tone in ((6, 11, 4), (33, 36, 3), (43, 46, 2)):
            d.rectangle((x0, y, x1 + (2 if (y // 12) % 2 and tone == 4 else 0), y + 6), fill=rgba(CREAM[tone]))
            d.line((x0, y + 6, x1, y + 6), fill=rgba(CREAM[1]))
    for y in (66, 112):
        band(d, 3, 49, y, CREAM, 5)
    for x in (13, 24):
        window(d, x, 80, 8, 24, CREAM, "round")
        d.polygon([(x + 1, 95), (x + 6, 95), (x + 5, 88), (x + 2, 88)], fill=rgba((226, 176, 76)))
    window(d, 18, 136, 8, 14, CREAM, "round")
    slate(art, 26, [(6, 0), (30, 7), (52, 15), (65, 24)])
    d = ImageDraw.Draw(art)
    d.line((26, 0, 26, 8), fill=INK)
    d.line((23, 3, 29, 3), fill=INK)
    ashlar(art, (3, 192, 156, 202), CONCRETE, "base", 0.6, 6, 15, 0.2)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 203, 159, 207), fill=CLEAR)
    d.rectangle((66, 198, 94, 204), fill=rgba(CONCRETE[4]))
    d.line((66, 204, 94, 204), fill=rgba(CONCRETE[1]))
    stork(art, 128, 91)
    return under(outlined(art), lambda s: s.rectangle((4, 194, 159, 207), fill=SHADOW))


def stork(art, cx, foot):
    """A stork standing in its nest of sticks, whose bottom is at `foot`."""
    d = ImageDraw.Draw(art)
    r = random.Random("nido")
    d.ellipse((cx - 13, foot - 9, cx + 13, foot + 1), fill=rgba((122, 92, 58)))
    for _ in range(26):
        x, y = cx + r.randint(-13, 10), foot - r.randint(0, 9)
        d.line((x, y, x + r.randint(3, 6), y + r.randint(-2, 2)), fill=rgba(r.choice(((168, 132, 84), (92, 66, 46), (196, 162, 108)))))
    red = rgba((222, 82, 54))
    for x in (cx - 1, cx + 2):
        d.line((x, foot - 16, x, foot - 8), fill=red)
    d.ellipse((cx - 6, foot - 25, cx + 8, foot - 15), fill=rgba((248, 248, 242)))
    d.polygon([(cx + 1, foot - 23), (cx + 12, foot - 17), (cx + 2, foot - 16)], fill=rgba((44, 44, 58)))
    d.line([(cx - 4, foot - 21), (cx - 6, foot - 29), (cx - 5, foot - 32)], fill=rgba((248, 248, 242)), width=3)
    d.ellipse((cx - 8, foot - 35, cx - 3, foot - 30), fill=rgba((248, 248, 242)))
    d.line((cx - 15, foot - 29, cx - 8, foot - 32), fill=red, width=2)
    d.point((cx - 6, foot - 33), fill=INK)


def convent():
    """The convent on its cliff over the river: a long stone house with a gallery of small arches under its eaves and
    a brick tower with a slate cap, among cypresses, over gypsum in flat beds, 256 x 232."""
    art, _ = sheet(256, 232)

    def fall(x):
        """How far the hill has come down at `x`, near its east end: 0 to 1."""
        return (1 - (255 - x) / 24.0) ** 2 if x > 231 else 0.0

    def back(x):
        return round(74 - 26 * math.exp(-((x - 60) / 60.0) ** 2) - 14 * math.exp(-((x - 210) / 50.0) ** 2) + 2 * math.sin(x / 9.0) + 52 * fall(x))

    def crest(x):
        return round(140 + 5 * math.sin(x / 37.0 + 1) + 3 * math.sin(x / 13.0) + 1.5 * math.sin(x / 4.7) + 40 * fall(x))

    def toe(x):
        return round(225 + 2 * math.sin(x / 11.0) + math.sin(x / 3.7))
    cliff(art, (0, 124, 255, 231), crest, toe, "convento", 3)
    dry_top(art, back, crest, 0, 255, "convento top")
    esparto_top(art, crest, 0, 255, "convento edge")
    for x, foot, tall in ((14, 122, 54), (28, 126, 62), (228, 120, 48), (240, 126, 56)):
        cypress(art, x, foot, tall, 7)
    # the long house
    ashlar(art, (42, 78, 196, 134), CONVENT, "convento", 0.76, 7, 14, 0.16)
    tiles(art, [(48, 56), (192, 56), (200, 72), (38, 72)])
    d = ImageDraw.Draw(art)
    band(d, 39, 199, 72, CREAM, 4)
    d.rectangle((44, 77, 195, 96), fill=rgba(CREAM[3]))
    for i in range(9):
        x = 47 + i * 16.6
        d.rectangle((x, 84, x + 10, 95), fill=rgba((66, 50, 56)))
        d.pieslice((x, 79, x + 10, 89), 180, 360, fill=rgba((66, 50, 56)))
        d.line((x + 11, 82, x + 11, 95), fill=rgba(CREAM[1]))
        d.line((x + 1, 93, x + 10, 93), fill=rgba((116, 88, 80)))
    band(d, 42, 197, 97, CREAM, 3)
    for i in range(8):
        x = 52 + i * 18
        if i != 4:
            window(d, x, 106, 6, 10, CREAM)
            window(d, x, 122, 6, 7, CREAM)
    d.rectangle((120, 112, 136, 134), fill=rgba(CREAM[4]))
    d.pieslice((120, 104, 136, 120), 180, 360, fill=rgba(CREAM[4]))
    d.rectangle((123, 114, 133, 134), fill=D(WOOD))
    d.pieslice((123, 108, 133, 120), 180, 360, fill=D(WOOD))
    d.line((128, 108, 128, 134), fill=INK)
    # the tower at its right end
    bricks(art, (190, 46, 210, 134), ((206, 134, 96), (172, 100, 68), (128, 72, 56)), "torre")
    bricks(art, (211, 46, 218, 134), ((172, 100, 68), (146, 82, 60), (110, 60, 50)), "torre2")
    d = ImageDraw.Draw(art)
    for y in (42, 76):
        band(d, 187, 221, y, CREAM, 4)
    window(d, 196, 54, 9, 17, CREAM, "round")
    window(d, 198, 88, 6, 12, CREAM, "round")
    slate(art, 204, [(12, 0), (26, 5), (34, 9), (42, 17)])
    d = ImageDraw.Draw(art)
    d.line((204, 4, 204, 14), fill=INK)
    d.line((201, 7, 207, 7), fill=INK)
    r = random.Random("convento scrub")
    for x, y, half in ((44, 137, 5), (74, 139, 6), (104, 137, 4), (152, 138, 6), (180, 138, 5), (222, 138, 6), (8, 134, 6)):
        shrub(art, x, y, half, r)
    for _ in range(8):
        x = r.randint(10, 246)
        shrub(art, x, r.randint(184, 218), r.choice((3, 4, 5)), r)
    return under(outlined(art, rgba(mix(YESO[0], INK[:3], 0.6))), lambda s: s.rectangle((2, 222, 255, 231), fill=SHADOW))


def poveda_bridge():
    """The green railway bridge over the river, from bank to bank: its track, the lattice girder that carries it and two
    stone piers, 512 x 100. The river shows between the piers and the boat goes under it."""
    art, d = sheet(512, 100)
    d.rectangle((0, 86, 511, 90), fill=CLEAR)
    # the piers, with the river breaking on them
    for x in (128, 352):
        ashlar(art, (x + 3, 70, x + 28, 93), CONCRETE, f"pila{x}", 0.66, 7, 13, 0.35)
        d = ImageDraw.Draw(art)
        d.rectangle((x, 66, x + 31, 71), fill=rgba(CONCRETE[4]))
        d.line((x, 71, x + 31, 71), fill=rgba(CONCRETE[1]))
        d.line((x + 1, 94, x + 30, 94), fill=rgba((226, 242, 250)))
        d.line((x - 1, 96, x + 20, 96), fill=rgba((168, 212, 240)))
    # the girder: two chords and the crosses between them
    d.rectangle((0, 30, 511, 66), fill=rgba(mix(TEAL[2], INK[:3], 0.62)))
    for x in range(0, 512, 16):
        beam(d, (x, 62), (x + 16, 34), TEAL, 3)
        beam(d, (x, 34), (x + 16, 62), TEAL, 3)
    for x in range(0, 513, 32):
        d.rectangle((x - 2, 32, x + 2, 64), fill=B(TEAL))
        d.line((x - 2, 32, x - 2, 64), fill=L(TEAL))
        d.line((x + 2, 32, x + 2, 64), fill=D(TEAL))
    for y in (28, 62):
        d.rectangle((0, y, 511, y + 5), fill=B(TEAL))
        d.line((0, y, 511, y), fill=L(TEAL))
        d.line((0, y + 5, 511, y + 5), fill=D(TEAL))
        for x in range(4, 512, 8):
            d.point((x, y + 2), fill=L(TEAL))
            d.point((x + 1, y + 3), fill=D(TEAL))
    # the track on top, as the banks have it, and the far edge of the deck
    ground = Image.open(ASSETS / "tiles/ground.png").convert("RGBA")
    for i in range(16):
        art.paste(ground.crop((i * 5 % 4 * TILE, 9 * TILE, (i * 5 % 4 + 1) * TILE, 10 * TILE - 3)), (i * TILE, 0))
    d.rectangle((0, 0, 511, 2), fill=B(TEAL))
    d.line((0, 0, 511, 0), fill=L(TEAL))
    d.line((0, 3, 511, 3), fill=rgba((58, 48, 52)))
    art = outlined(art)
    return under(art, lambda s: s.rectangle((0, 68, 511, 82), fill=(24, 40, 78, 70)))


def arganda_bridge():
    """The old iron road bridge: three bows of lattice in a row on slim stone piers, with the river under them,
    288 x 98."""
    art, d = sheet(288, 98)
    for y in range(64, 98):
        for x in range(4, 284):
            art.putpixel((x, y), rgba((92, 170, 232) if (y + x // 9 * 3) % 7 or x % 9 > 5 else (150, 206, 246)))
    d.rectangle((4, 64, 283, 70), fill=rgba((58, 118, 190)))
    for x in (2, 92, 184, 274):
        wide = 12
        ashlar(art, (x, 58, x + wide, 92), CONVENT, f"arganda{x}", 0.8, 6, 9, 0.3)
        d = ImageDraw.Draw(art)
        d.rectangle((x - 2, 54, x + wide + 2, 59), fill=rgba(CONVENT[4]))
        d.line((x - 2, 59, x + wide + 2, 59), fill=rgba(CONVENT[1]))
        d.line((x - 2, 93, x + wide + 2, 93), fill=rgba((226, 242, 250)))
    d = ImageDraw.Draw(art)
    for a, b in ((6, 98), (98, 190), (190, 282)):
        def bow(x):
            t = (x - a) / (b - a) * 2 - 1
            return 48 - round(34 * (1 - t * t))
        stops = [a + round((b - a) * i / 8) for i in range(9)]
        # the far bow, seen through the near one
        for xa, xb in zip(stops, stops[1:]):
            d.line((xa + 5, bow(xa) - 5, xb + 5, bow(xb) - 5), fill=D(OLD_IRON), width=2)
        for xa, xb in zip(stops, stops[1:]):
            beam(d, (xa, bow(xa)), (xb, 48), OLD_IRON, 1)
            beam(d, (xa, 48), (xb, bow(xb)), OLD_IRON, 1)
        for x in stops[1:-1]:
            d.line((x, bow(x), x, 48), fill=B(OLD_IRON), width=2)
            d.line((x, bow(x), x, 48), fill=L(OLD_IRON))
        for x in range(a, b):
            y = bow(x)
            d.rectangle((x, y - 2, x + 1, y + 2), fill=B(OLD_IRON))
            d.point([(x, y - 2), (x + 1, y - 2)], fill=L(OLD_IRON))
            d.point([(x, y + 2), (x + 1, y + 2)], fill=D(OLD_IRON))
    d.rectangle((0, 46, 287, 54), fill=B(OLD_IRON))
    d.line((0, 46, 287, 46), fill=L(OLD_IRON))
    d.line((0, 53, 287, 53), fill=D(OLD_IRON))
    d.line((0, 54, 287, 54), fill=D(OLD_IRON))
    for x in range(4, 288, 8):
        d.point((x, 49), fill=L(OLD_IRON))
        d.point((x + 1, 50), fill=D(OLD_IRON))
    return outlined(art)


def steam_train():
    """The little steam train of the lagoon: a green engine with its tall chimney and an open coach, 128 x 60. It
    stands on the track."""
    art, d = sheet(128, 60)
    # the coach
    d.rectangle((62, 14, 126, 17), fill=B(GREEN))
    d.line((62, 14, 126, 14), fill=L(GREEN))
    d.line((62, 17, 126, 17), fill=D(GREEN))
    d.rectangle((66, 18, 122, 32), fill=rgba((72, 58, 60)))
    d.rectangle((66, 26, 122, 32), fill=B(WOOD))
    d.line((66, 26, 122, 26), fill=L(WOOD))
    for x in (65, 79, 93, 107, 121):
        d.rectangle((x, 18, x + 2, 33), fill=rgba(CREAM[4]))
        d.line((x + 2, 18, x + 2, 33), fill=rgba(CREAM[1]))
    d.rectangle((63, 33, 125, 45), fill=B(GREEN))
    d.line((63, 33, 125, 33), fill=L(GREEN))
    d.rectangle((63, 36, 125, 37), fill=rgba(CREAM[3]))
    d.rectangle((63, 44, 125, 47), fill=D(GREEN))
    # the engine: cab, side tanks, boiler and chimney
    d.rectangle((38, 11, 60, 14), fill=B(GREEN))
    d.line((37, 11, 60, 11), fill=L(GREEN))
    d.rectangle((39, 15, 58, 44), fill=B(GREEN))
    d.line((39, 15, 39, 44), fill=L(GREEN))
    d.line((58, 15, 58, 44), fill=D(GREEN))
    d.rounded_rectangle((44, 18, 54, 28), 3, fill=rgba((58, 72, 100)))
    d.line((45, 24, 49, 19), fill=rgba((168, 204, 224)))
    d.rectangle((8, 24, 38, 36), fill=B(BLACK))
    d.rectangle((8, 24, 38, 27), fill=L(BLACK))
    d.rectangle((8, 34, 38, 36), fill=D(BLACK))
    for x in (15, 30):
        d.line((x, 24, x, 36), fill=rgba((226, 184, 86)))
    d.rectangle((14, 33, 38, 44), fill=B(GREEN))
    d.line((14, 33, 38, 33), fill=L(GREEN))
    d.rectangle((17, 36, 36, 41), outline=rgba(CREAM[3]))
    d.ellipse((4, 24, 12, 37), fill=B(BLACK))
    d.arc((4, 24, 12, 37), 150, 280, fill=L(BLACK))
    d.rectangle((10, 8, 15, 24), fill=B(BLACK))
    d.line((10, 8, 10, 24), fill=L(BLACK))
    d.rectangle((8, 5, 17, 8), fill=B(BLACK))
    d.line((8, 5, 17, 5), fill=L(BLACK))
    ball(d, (23, 18, 30, 25), ((255, 232, 140), (232, 184, 74), (160, 112, 48)))
    d.rectangle((2, 42, 6, 48), fill=B(RED))
    d.line((2, 42, 6, 42), fill=L(RED))
    d.rectangle((6, 44, 60, 47), fill=B(RED))
    d.line((6, 47, 60, 47), fill=D(RED))
    for x, half in ((17, 6), (32, 6), (50, 5), (75, 5), (114, 5)):
        d.ellipse((x - half, 54 - 2 * half, x + half, 54), fill=D(BLACK))
        d.ellipse((x - half + 1, 55 - 2 * half, x + half - 1, 53), outline=L(BLACK))
        d.point((x, 54 - half), fill=rgba((240, 214, 130)))
    d.line((17, 49, 32, 49), fill=rgba((190, 196, 206)), width=2)
    return under(outlined(art), lambda s: s.rectangle((4, 50, 127, 57), fill=SHADOW))


def log_rail():
    """A length of the lookout's rail of raw logs, crossed between its posts, that repeats: 32 x 32."""
    art, d = sheet(32, 32)
    log = ((202, 176, 138), (160, 134, 100), (108, 86, 68))
    for a, b in (((3, 27), (30, 13)), ((3, 13), (30, 27))):
        d.line((*a, *b), fill=D(log), width=4)
        d.line((a[0], a[1] - 1, b[0], b[1] - 1), fill=B(log), width=2)
        d.line((a[0], a[1] - 2, b[0], b[1] - 2), fill=L(log))
    d.rectangle((0, 9, 31, 12), fill=B(log))
    d.line((0, 9, 31, 9), fill=L(log))
    d.line((0, 12, 31, 12), fill=D(log))
    d.rectangle((0, 6, 3, 30), fill=B(log))
    d.line((0, 6, 0, 30), fill=L(log))
    d.line((3, 6, 3, 30), fill=D(log))
    d.line((0, 6, 3, 6), fill=L(PALE_WOOD))
    speckle(art, (0, 6, 31, 30), [log[2]], 0.05, "troncos")
    lined = outlined(art)
    for y in range(9, 13):
        for x in (0, 31):
            lined.putpixel((x, y), art.getpixel((x, y)))
    return lined


def ducks():
    """A mallard, his mate and a coot afloat, with the rings they leave, 32 x 26."""
    art, d = sheet(32, 26)
    for x, y, body, head, bill in ((3, 13, ((214, 212, 204), (172, 168, 164), (110, 104, 110)), (48, 128, 86), (246, 200, 72)),
                                   (17, 17, ((206, 170, 124), (164, 124, 86), (112, 82, 64)), (150, 112, 78), (232, 150, 68)),
                                   (18, 5, ((86, 88, 104), (58, 60, 76), (38, 40, 54)), (44, 46, 60), (248, 248, 240))):
        part, pd = sheet(32, 26)
        pd.ellipse((x + 2, y, x + 12, y + 6), fill=B(body))
        pd.line((x + 4, y + 1, x + 8, y + 1), fill=L(body))
        pd.line((x + 4, y + 6, x + 10, y + 6), fill=D(body))
        pd.polygon([(x + 11, y + 1), (x + 13, y - 1), (x + 12, y + 4)], fill=D(body))
        pd.ellipse((x + 1, y - 4, x + 5, y + 1), fill=rgba(head))
        pd.line((x - 1, y - 1, x + 1, y - 1), fill=rgba(bill), width=2)
        part = outlined(part)
        part.putpixel((x + 2, y - 2), (250, 250, 246, 255))
        for a, b, down in ((x, x + 13, 8), (x + 3, x + 10, 9)):
            ImageDraw.Draw(part).line((a, y + down - 1, b, y + down - 1), fill=rgba((226, 242, 250)))
        art.alpha_composite(part)
    return art


def bikes():
    """Two bicycles leant on a rail, a red one and a yellow-green one, 40 x 34."""
    art, d = sheet(40, 34)
    d.rectangle((2, 12, 37, 13), fill=B(IRON))
    for x in (4, 20, 35):
        d.line((x, 12, x, 30), fill=B(IRON), width=2)
    for dx, dy, frame in ((0, 0, ((244, 120, 96), (208, 60, 48), (148, 40, 46))), (12, 3, ((222, 238, 110), (178, 204, 54), (116, 140, 44)))):
        for x in (6 + dx, 21 + dx):
            d.ellipse((x - 6, 17 + dy, x + 6, 29 + dy), outline=INK, width=2)
            d.ellipse((x - 4, 19 + dy, x + 4, 27 + dy), outline=rgba((176, 184, 196)))
            d.point((x, 23 + dy), fill=INK)
        for a, b in (((6, 23), (11, 14)), ((11, 14), (19, 14)), ((19, 14), (13, 23)), ((13, 23), (11, 14)), ((6, 23), (13, 23)), ((21, 23), (18, 11))):
            d.line((a[0] + dx, a[1] + dy, b[0] + dx, b[1] + dy), fill=B(frame), width=2)
            d.line((a[0] + dx, a[1] + dy - 1, b[0] + dx, b[1] + dy - 1), fill=L(frame))
        d.line((8 + dx, 12 + dy, 13 + dx, 12 + dy), fill=INK, width=2)
        d.line((16 + dx, 10 + dy, 20 + dx, 11 + dy), fill=INK, width=2)
    return grounded(art, (1, 29, 38, 33))


def stork_pole():
    """A lattice pole with a stork at home on its top, 32 x 112."""
    art, d = sheet(32, 112)
    for y in range(38, 104, 11):
        half = 3 + (y - 38) // 22
        d.line((16 - half, y, 16 + half, y + 11), fill=D(STEEL_POLE))
        d.line((16 + half, y, 16 - half, y + 11), fill=B(STEEL_POLE))
    d.line((13, 38, 9, 106), fill=L(STEEL_POLE), width=2)
    d.line((19, 38, 23, 106), fill=D(STEEL_POLE), width=2)
    d.rectangle((3, 46, 29, 48), fill=B(STEEL_POLE))
    d.line((3, 46, 29, 46), fill=L(STEEL_POLE))
    for x in (4, 27):
        d.rectangle((x, 49, x + 1, 53), fill=rgba((150, 96, 72)))
    stork(art, 16, 40)
    d.rectangle((6, 104, 26, 108), fill=B(STONE))
    d.line((6, 104, 26, 104), fill=L(STONE))
    return under(outlined(art), lambda s: s.ellipse((3, 102, 31, 111), fill=SHADOW))


STEEL_POLE = ((206, 212, 220), (150, 156, 168), (98, 102, 118))


def goats():
    """Two of Anselmo's goats, one browsing and one looking over it, 40 x 34."""
    art = Image.new("RGBA", (40, 34), CLEAR)
    for x, y, coat, up in ((15, 9, ramp5((150, 118, 98), (56, 40, 44)), True), (2, 17, ramp5((250, 240, 220), (148, 128, 116)), False)):
        part, d = sheet(40, 34)
        for lx in (x + 5, x + 8, x + 16, x + 19):
            d.line((lx, y + 8, lx, y + 14), fill=rgba(coat[1 if lx % 2 else 2]), width=2)
        lump(part, x + 12, y + 6, 10, 5, coat, 0.66)
        head = (x + 2, y - 2) if up else (x + 2, y + 6)
        limb(part, [(x + 6, y + 4, 3), (head[0] + 1, head[1] + 1, 2)], coat, 0.7)
        lump(part, head[0], head[1], 3.4, 2.6, coat, 0.78)
        d = ImageDraw.Draw(part)
        d.line((x + 22, y + 3, x + 23, y), fill=rgba(coat[3]), width=2)
        d.line([(head[0] + 1, head[1] - 3), (head[0] + 4, head[1] - 6), (head[0] + 7, head[1] - 5)], fill=rgba((206, 186, 150)), width=2)
        d.line((head[0] - 2, head[1] + 3, head[0] - 2, head[1] + 5), fill=rgba(coat[1]))
        part = outlined(part)
        part.putpixel((head[0] - 1, head[1] - 1), INK)
        art.alpha_composite(part)
    return under(art, lambda s: s.ellipse((3, 27, 39, 33), fill=SHADOW))


def needle():
    """A needle of gypsum the cliff has left standing, 32 x 84."""
    art, _ = sheet(32, 84)
    half = [(6, 2), (14, 6), (30, 8), (46, 7), (62, 11), (80, 14)]

    def edge(y):
        for (ya, a), (yb, b) in zip(half, half[1:]):
            if y <= yb:
                return a + (b - a) * (y - ya) / (yb - ya)
        return half[-1][1]
    cliff(art, (0, 4, 31, 83), lambda x: 6, lambda x: 79, "aguja", 0)
    px = art.load()
    for y in range(84):
        for x in range(32):
            out = edge(max(6, y)) + (1.2 if y // 7 % 2 else 0)
            if abs(x - 16 - 1.5 * math.sin(y / 15)) > out:
                px[x, y] = CLEAR
            elif px[x, y][3] and x - 16 > out * 0.35:
                px[x, y] = rgba(mix(px[x, y][:3], YESO[0], 0.3))
    return under(outlined(art, rgba(mix(YESO[0], INK[:3], 0.6))), lambda s: s.ellipse((0, 72, 31, 83), fill=SHADOW))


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
    "objects/cortado_yeso.png": cortado_yeso,
    "objects/patos_laguna.png": ducks,
    "objects/bicis.png": bikes,
    "objects/poste_ciguena.png": stork_pole,
    "objects/cabras.png": goats,
    "objects/aguja_yeso.png": needle,
    "buildings/acantilado_13.png": acantilado,
    "buildings/convento_rivas_8.png": convent,
    "buildings/centro_campillo_7.png": visitors_centre_campillo,
    "buildings/elefantes_3.png": elephants,
    "buildings/iglesia_rivas_5.png": rivas_church,
    "buildings/puente_poveda.png": poveda_bridge,
    "buildings/puente_arganda_9.png": arganda_bridge,
    "buildings/tren_vapor.png": steam_train,
    "buildings/baranda_troncos.png": log_rail,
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
