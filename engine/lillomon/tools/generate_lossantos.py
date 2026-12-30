"""Draws the hills south of the Henares: the badlands of Los Cerros and their survey pillar, Villalbilla's church
and wash-house, the great gully and the ochre banks of the gullies, the church, the culture house and the view of Los Santos, and the hermitage by the
river, on the pixel of the world and in its colours (assets/buildings/, assets/objects/). Needs Pillow.

    python tools/generate_lossantos.py [name ...]
"""

import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_torrejon import ashlar, band, mix, ramp5, tiles, toned, under, window  # noqa: E402
from kit import BUILDINGS, CLEAR, INK, OBJECTS, SHADOW, bricks, outlined, rgba, sheet, speckle  # noqa: E402

TILE = 32
MARL = [(112, 88, 70), (148, 120, 90), (184, 156, 116), (212, 188, 144), (232, 214, 174), (246, 236, 208)]
RED_EARTH = [(92, 40, 36), (128, 54, 40), (166, 76, 48), (196, 100, 62), (220, 134, 88), (238, 170, 122)]
GYPSUM = (250, 246, 234)
DRY = [(104, 104, 62), (142, 140, 80), (182, 172, 98), (216, 204, 130)]
SCRUB = [(52, 66, 46), (74, 94, 58), (104, 124, 72), (140, 154, 92)]


# ---------------------------------------------------------------- earth cut by the rain


def ribs(wide, seed, gap=(11, 19)):
    """Where the ridges of a face stand along `wide` pixels that join end to end: [(x, how far it stands out)]."""
    r = random.Random(seed)
    at, found = 0, []
    while at < wide - gap[0]:
        found.append((at, r.uniform(0.6, 1.0)))
        at += r.randint(*gap)
    return found


def furrowed(ridges, wide, x, y):
    """(light from -1 to 1, how near the ridge from 0 to 1) at `x` of a face with those `ridges`, `y` down it."""
    x = (x - 2.2 * math.sin(2 * math.pi * y / 64)) % wide
    for i, (at, out) in enumerate(ridges):
        nxt = ridges[(i + 1) % len(ridges)][0] + (wide if i + 1 == len(ridges) else 0)
        if at <= x < nxt:
            t = (x - at) / (nxt - at)
            # The far side of a ridge falls away in shade to the gully, whose other bank faces the light.
            return (-out if t < 0.46 else out * 0.85, abs(t - 0.46) / 0.54) if t > 0.06 else (0.9 * out, 1.0)
    return 0.0, 1.0


def earth_face(art, box, ridges, ramp, seed, top=None, foot=None, beds=(), wide=None):
    """Paints a face of furrowed earth in `box`, between the lines `top`(x) and `foot`(x), with pale `beds` of gypsum
    at those heights."""
    x0, y0, x1, y1 = box
    wide = wide or x1 - x0 + 1
    px = art.load()
    r = random.Random(seed)
    grain = [[r.uniform(-0.05, 0.05) for _ in range(16)] for _ in range(16)]
    for x in range(x0, x1 + 1):
        a, b = (top(x) if top else y0), (foot(x) if foot else y1)
        for y in range(max(0, a), min(art.height - 1, b) + 1):
            side, near = furrowed(ridges, wide, x - x0, y)
            light = 0.62 + 0.27 * side - 0.12 * (1 - near) + grain[y // 2 % 16][x // 2 % 16]
            if y - a < 3:
                light += 0.12
            if b - y < 5:
                light -= 0.08 * (5 - (b - y)) / 5
            tone = toned([rgba(c) for c in ramp], light, x, y)
            for bed in beds:
                lift = round(1.6 * math.sin((x - x0) * 2 * math.pi / wide * 3))
                if bed <= y - lift <= bed + 1:
                    tone = rgba(mix(tone[:3], GYPSUM, 0.85 if side > 0 else 0.4))
                elif y - lift == bed + 2:
                    tone = rgba(mix(tone[:3], ramp[0], 0.35))
            px[x, y] = tone


def tufts(art, line, x0, x1, seed, tones=DRY, share=0.62):
    """Dry grass along the top edge `line`(x) of a face."""
    r = random.Random(seed)
    px = art.load()
    for x in range(x0, x1 + 1):
        y = line(x)
        tall = r.choice((1, 2, 2, 3, 4)) if r.random() < share else 1
        for i in range(-1, tall):
            if 0 <= y - i < art.height:
                px[x, y - i] = rgba(tones[0] if i == -1 else tones[min(3, 1 + i)])


## A face of the badlands as the world lays it: FACE_ACROSS tiles that join end to end, four kinds of ends (none, left,
## right, both) side by side, and four heights (alone, the top of a taller one, its middle, its foot) one under another.
## Each piece rises FACE_RISE pixels over its tile.
FACE_ACROSS = 8
FACE_RISE = 14


def carcava(ramp=MARL, seed="carcava", beds=(9, 37), gap=(11, 19)):
    """The sheet of a furrowed face in the tones of `ramp`, with pale `beds` that far under its top and its ridges
    `gap` pixels apart."""
    wide = FACE_ACROSS * TILE
    cell = TILE + FACE_RISE
    art = Image.new("RGBA", (wide * 4, cell * 4), CLEAR)
    ridges = ribs(wide, seed, gap)

    def crest(x):
        out = max((o * max(0.0, 1 - min(abs(x % wide - a), wide - abs(x % wide - a)) / 9) for a, o in ridges), default=0)
        return round(9 - 6 * out + 1.5 * math.sin(2 * math.pi * x / wide * 4))

    def toe(x):
        out = max((o * max(0.0, 1 - min(abs(x % wide - a), wide - abs(x % wide - a)) / 9) for a, o in ridges), default=0)
        return round(-6 + 4 * out)
    for row, tall in enumerate((1, 2, 3, 2)):
        high = FACE_RISE + tall * TILE
        face, _ = sheet(wide, high)
        earth_face(face, (0, 0, wide - 1, high - 1), ridges, ramp, "marl", crest, lambda x: high - 1 + toe(x), [FACE_RISE + bed for bed in beds if bed < tall * TILE])
        px = face.load()
        for x in range(wide):
            y = high + toe(x)
            px[x, y] = rgba(mix(ramp[0], INK[:3], 0.4))
            for i in (1, 2):
                if y + i < high:
                    px[x, y + i] = (*INK[:3], 60 - 20 * i)
        tufts(face, crest, 0, wide - 1, "cap")
        cut = [(0, cell), (0, cell), (TILE, TILE + cell), (high - cell, high)][row]
        piece = face.crop((0, cut[0], wide, cut[1]))
        if row >= 2:
            piece.paste(CLEAR, (0, 0, wide, FACE_RISE))
        for ends in range(4):
            shaped = piece.copy()
            sp = shaped.load()
            for tile in range(FACE_ACROSS):
                for y in range(cell):
                    bite = 2 + round(1.4 * math.sin(y / 5.0 + tile)) + (3 if row in (0, 1) and y < FACE_RISE + 3 else 0)
                    for i in range(bite + 1):
                        for side in (1, 2):
                            if ends & side:
                                x = tile * TILE + (i if side == 1 else TILE - 1 - i)
                                if sp[x, y][3] == 255:
                                    sp[x, y] = CLEAR if i < bite else rgba(mix(ramp[0], INK[:3], 0.4))
            art.paste(shaped, (ends * wide, row * cell))
    return art


def hill(wide, high, humps, ramp, seed, beds=(), scrub=9, base=6):
    """A bare hill of furrowed earth: `humps` are [(where its middle is, half its width, how high)]."""
    art, d = sheet(wide, high)
    r = random.Random(seed)

    def crest(x):
        up = max(h * max(0.0, math.cos(min(1.0, abs(x - c) / w) * math.pi / 2)) ** 0.62 for c, w, h in humps)
        return round(high - base - up + 1.3 * math.sin(x / 5.0) + 0.8 * math.sin(x / 2.3))
    ridges = ribs(wide, seed, (12, 21))

    def toe(x):
        return high - base + round(2 * math.sin(x / 7.0) + math.sin(x / 3.1))
    # The ridges open out from the crest: each column is read where it was at the top.
    px = art.load()
    grain = [[r.uniform(-0.05, 0.05) for _ in range(16)] for _ in range(16)]
    for x in range(wide):
        a, b = crest(x), toe(x)
        if b - a < 3:
            continue
        near = max(humps, key=lambda h: h[2] * max(0.0, math.cos(min(1.0, abs(x - h[0]) / h[1]) * math.pi / 2)) ** 0.62)
        for y in range(max(0, a), b + 1):
            down = (y - (high - base - near[2])) / near[2]
            spread = 0.55 + 0.45 * max(0.0, min(1.0, down))
            side, shape = furrowed(ridges, wide, near[0] + (x - near[0]) / spread, y)
            light = 0.6 + 0.25 * side - 0.12 * (1 - shape) - 0.16 * (x - near[0]) / near[1] + grain[y // 2 % 16][x // 2 % 16]
            if y - a < 4:
                light += 0.14
            tone = toned([rgba(c) for c in ramp], max(0.02, light), x, y)
            for bed in beds:
                lift = round(2.2 * math.sin(x / 13.0))
                if bed <= y - lift <= bed + 1:
                    tone = rgba(mix(tone[:3], GYPSUM, 0.8 if side > 0 else 0.4))
                elif y - lift == bed + 2:
                    tone = rgba(mix(tone[:3], ramp[0], 0.35))
            px[x, y] = tone
    for x in range(wide):
        if toe(x) - crest(x) > 6 and r.random() < 0.5:
            y = crest(x)
            for i in range(r.choice((1, 2, 3))):
                px[x, max(0, y - i)] = rgba(DRY[min(3, i + 1)])
    for _ in range(scrub):
        x = r.randrange(8, wide - 8)
        if toe(x) - crest(x) > 16:
            bush(art, x, r.randrange(crest(x) + 8, toe(x) - 2), r.choice((4, 5, 6)), r)
    return art


def bush(art, x, y, half, r, tones=SCRUB):
    """A low round bush of `half` pixels, lit from the left, with its shade on the slope."""
    d = ImageDraw.Draw(art)
    d.ellipse((x - half + 2, y - 2, x + half + 2, y + 2), fill=rgba(mix(MARL[1], INK[:3], 0.3)))
    d.ellipse((x - half, y - half, x + half, y + 1), fill=rgba(tones[0]))
    d.ellipse((x - half, y - half, x + half - 2, y - 1), fill=rgba(tones[1]))
    d.ellipse((x - half + 1, y - half, x, y - half // 2), fill=rgba(tones[2]))
    for _ in range(half):
        art.putpixel((x + r.randint(-half + 1, half - 2), y + r.randint(-half + 1, -1)), rgba(r.choice((tones[0], tones[3], tones[2]))))


def laid(art, edge):
    """`art` with a line round it and its shade on the ground."""
    wide, high = art.size
    return under(outlined(art, rgba(edge)), lambda s: s.ellipse((1, high - 14, wide - 1, high - 1), fill=SHADOW))


def barranco_5():
    """A bare hill of the badlands, 160 x 100."""
    return laid(hill(160, 100, [(60, 60, 90), (116, 42, 66)], MARL, "barranco 5", (46, 74), 7), mix(MARL[0], INK[:3], 0.6))


def red_pyramid():
    """A steep pointed hill of brick-red earth, its gullies opening out from the top and its foot among dark pines and
    scrub, 256 x 136."""
    wide, high, base = 256, 136, 8
    art, d = sheet(wide, high)
    r = random.Random("red pyramid")
    top, peak = 122, 122
    gullies = [(-0.93, 0.3), (-0.74, 0.8), (-0.55, 0.55), (-0.37, 1.0), (-0.2, 0.6), (-0.04, 0.95), (0.14, 0.6), (0.32, 1.0), (0.5, 0.7), (0.7, 0.9), (0.9, 0.4)]
    grain = [[r.uniform(-0.05, 0.05) for _ in range(16)] for _ in range(16)]
    ramp = [rgba(c) for c in RED_EARTH]
    px = art.load()
    for y in range(high - base - peak, high - base + 3):
        down = (y - (high - base - peak)) / peak
        half = 1 + 119 * down ** 0.96 + 1.6 * min(1, 4 * down) * math.sin(y / 6.0)
        for x in range(wide):
            at = (x - top) / half
            if abs(at) > 1 or y > high - base + 2 * math.sin(x / 7.0) + math.sin(x / 3.1):
                continue
            at += 0.03 * math.sin(y / 9.0 + 3 * at)
            left = max((g for g in gullies if g[0] <= at), default=(-1.05, 0.3))
            right = min((g for g in gullies if g[0] > at), default=(1.05, 0.3))
            t = (at - left[0]) / (right[0] - left[0])
            # each spur between two gullies: its left bank lit, its right one in shade
            light = 0.62 + 0.2 * (0.5 - t) * 2 * max(left[1], right[1]) - 0.22 * at + grain[y // 2 % 16][x // 2 % 16]
            cut = min(t * left[1] ** -1, (1 - t) * right[1] ** -1) * (right[0] - left[0]) * half
            if cut < 0.8 + 2.2 * down:
                light -= 0.3
            light += 0.1 if abs(at) > 0.97 or down < 0.03 else 0
            px[x, y] = toned(ramp, max(0.02, min(0.97, light)), x, y)
    spots = sorted((r.uniform(0.42, 0.97), r.uniform(-0.92, 0.92)) for _ in range(46))
    for down, at in spots:
        bush(art, round(top + at * (1 + 119 * down ** 0.96)), round(high - base - peak + down * peak), r.choice((2, 3, 3, 4)), r,
             SCRUB if r.random() < 0.6 else DRY)
    pine = [(30, 48, 44), (42, 68, 52), (62, 94, 62), (92, 122, 74)]
    for x in (*range(10, 92, 13), *range(150, 250, 14)):
        bush(art, x + r.randint(-3, 3), high - base + r.randint(-2, 3), r.choice((7, 8, 9)), r, pine)
    return laid(art, mix(RED_EARTH[0], INK[:3], 0.5))


# ---------------------------------------------------------------- things of the open country


def esparto():
    """A tuft of esparto grass: a fountain of thin blades, straw on the light side, 32 x 32."""
    art, d = sheet(32, 32)
    r = random.Random("esparto")
    blades = []
    for i in range(34):
        lean = -13 + 26 * i / 33 + r.uniform(-1.5, 1.5)
        blades.append((r.random(), lean, 21 - abs(lean) * 0.55 + r.uniform(-3, 2)))
    for depth, lean, tall in sorted(blades):
        tone = DRY[min(3, int(depth * 3.2) + (1 if lean < -3 else 0))]
        last = None
        for step in range(11):
            t = step / 10
            at = (round(16 + lean * t ** 1.4), round(28 - tall * (t - 0.32 * t * t * abs(lean) / 13)))
            if last:
                d.line((*last, *at), fill=rgba(tone))
            last = at
    d.line((12, 28, 20, 28), fill=rgba(DRY[0]))
    return under(outlined(art, rgba((70, 66, 46))), lambda s: s.ellipse((5, 25, 29, 31), fill=SHADOW))


CEMENT = ramp5((232, 228, 214), (112, 106, 100))


def vertice():
    """A survey pillar on its summit: a round post on a square block, chipped and stained by the weather, 32 x 60."""
    art, d = sheet(32, 60)
    for x in range(10, 22):
        n = (x - 15.5) / 6
        for y in range(6, 38):
            art.putpixel((x, y), toned(CEMENT, 0.92 - 0.6 * max(0.0, n + 0.2) - 0.15 * max(0.0, -n - 0.5) - (0.12 if (x * 7 + y * 3) % 23 == 0 else 0), x, y))
    d.ellipse((10, 3, 21, 9), fill=rgba(CEMENT[4]))
    d.arc((10, 3, 21, 9), 10, 170, fill=rgba(CEMENT[2]))
    d.rectangle((4, 38, 27, 54), fill=rgba(CEMENT[3]))
    d.rectangle((21, 38, 27, 54), fill=rgba(CEMENT[1]))
    d.rectangle((4, 38, 27, 40), fill=rgba(CEMENT[4]))
    d.line((4, 54, 27, 54), fill=rgba(CEMENT[1]))
    speckle(art, (4, 38, 27, 54), [CEMENT[2], CEMENT[1]], 0.06, "block")
    for x, y0, y1 in ((13, 12, 20), (18, 24, 33), (9, 41, 49)):
        d.line((x, y0, x, y1), fill=rgba(CEMENT[1]))
    for spot in ((4, 38), (5, 38), (4, 39), (27, 54), (26, 54)):
        art.putpixel(spot, CLEAR)
    return under(outlined(art), lambda s: s.ellipse((1, 49, 31, 59), fill=SHADOW))


OAK = [(38, 56, 44), (54, 78, 54), (76, 104, 62), (108, 136, 78), (146, 168, 100)]


def encina():
    """A holm oak: a round close crown on a short dark trunk, 56 x 60."""
    art, d = sheet(56, 60)
    r = random.Random("encina")
    d.rectangle((25, 40, 30, 54), fill=rgba((92, 72, 62)))
    d.line((25, 40, 25, 54), fill=rgba((128, 104, 86)))
    d.line((30, 40, 30, 54), fill=rgba((62, 48, 46)))
    d.line((23, 55, 32, 55), fill=rgba((62, 48, 46)))
    clumps = [(28, 26, 21), (14, 30, 12), (42, 30, 12), (20, 18, 13), (37, 17, 13), (28, 12, 10), (28, 37, 12)]
    inside = lambda x, y: any((x - cx) ** 2 + ((y - cy) * 1.12) ** 2 <= rad * rad for cx, cy, rad in clumps)
    for y in range(60):
        for x in range(56):
            if inside(x, y):
                near = min(((x - cx + rad * 0.35) ** 2 + (y - cy + rad * 0.45) ** 2) ** 0.5 / rad for cx, cy, rad in clumps)
                art.putpixel((x, y), toned([rgba(c) for c in OAK], 0.86 - 0.36 * near - 0.34 * (y - 4) / 44 - 0.12 * (x - 28) / 28, x, y))
    for _ in range(70):
        x, y = r.randrange(6, 50), r.randrange(4, 44)
        if inside(x, y) and inside(x + 2, y + 1):
            tone = OAK[4] if x + y < 46 else OAK[1]
            d.line((x, y, x + 1, y), fill=rgba(tone))
            art.putpixel((x, y + 1), rgba(OAK[0] if x + y > 46 else OAK[2]))
    return under(outlined(art), lambda s: s.ellipse((8, 48, 50, 59), fill=SHADOW))


# ---------------------------------------------------------------- walls


GREY_STONE = ramp5((232, 218, 186), (108, 94, 80))
PALE_STONE = ramp5((252, 240, 208), (140, 118, 92))
PLASTER = ramp5((255, 246, 222), (164, 142, 116))
WARM_BRICK = ((226, 148, 108), (190, 104, 74), (142, 72, 58))
OLD_BRICK = ((214, 142, 104), (178, 100, 72), (128, 66, 54))
MORTAR = ramp5((226, 218, 200), (116, 106, 98))
DARK = (44, 36, 46)
PLANK = ((150, 104, 72), (112, 74, 56), (70, 46, 44))
GREEN = ((92, 134, 104), (52, 88, 72), (32, 54, 52))


def rubble(art, box, seed, ramp=MORTAR, light=0.7):
    """Rough stones of all sizes set in mortar."""
    x0, y0, x1, y1 = box
    r = random.Random(seed)
    d = ImageDraw.Draw(art)
    d.rectangle(box, fill=rgba(mix(ramp[1], ramp[2], 0.6)))
    y = y0
    while y <= y1:
        x = x0 - r.randrange(4)
        high = r.randint(5, 7)
        while x <= x1:
            wide = r.randint(5, 10)
            a, b, c, e = max(x0, x), max(y0, y + r.randrange(2)), min(x1, x + wide - 1), min(y1, y + high - 1 - r.randrange(2))
            if c - a >= 2 and e - b >= 2:
                tone = ramp[max(1, min(4, round((light + r.uniform(-0.16, 0.2)) * 4)))]
                d.rectangle((a, b + 1, c, e - 1), fill=rgba(tone))
                d.rectangle((a + 1, b, c - 1, e), fill=rgba(tone))
                d.line((a + 1, b, c - 1, b), fill=rgba(mix(tone, (255, 255, 250), 0.35)))
                d.line((a + 1, e, c - 1, e), fill=rgba(mix(tone, ramp[0], 0.45)))
            x += wide + 1
        y += high


def shaded(art, box, tone=(48, 34, 52, 64)):
    """Lays a shade on a part of a wall."""
    over = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(over).rectangle(box, fill=tone)
    art.alpha_composite(over)


def arch(art, x0, x1, top, foot, ramp, inside=DARK, door=None):
    """A round arch between x0 and x1 with its ring of cut stones and its two jambs, dark within, or a `door` of planks."""
    d = ImageDraw.Draw(art)
    r = (x1 - x0) / 2
    cx, cy = (x0 + x1) / 2, top + r
    for y in range(round(top - 5), foot + 1):
        for x in range(x0 - 5, x1 + 6):
            far = math.hypot(x - cx, y - cy) if y < cy else abs(x - cx)
            if far <= r:
                art.putpixel((x, y), rgba(inside))
            elif far <= r + 4.5:
                turn = math.degrees(math.atan2(cy - y, x - cx)) if y < cy else 0
                joint = (turn % 24 < 4) if y < cy else (y - round(cy)) % 9 == 0
                light = 0.82 - 0.22 * (x - cx) / (r + 5) - (0.3 if joint else 0) - (0.28 if far > r + 3.6 else 0)
                art.putpixel((x, y), toned(ramp, light, x, y))
    if door:
        for y in range(round(top + 2), foot + 1):
            for x in range(x0 + 2, x1 - 1):
                if (math.hypot(x - cx, y - cy) if y < cy else abs(x - cx)) <= r - 2:
                    line = (x - x0) % 5 == 0
                    art.putpixel((x, y), rgba(door[2] if line or x == round(cx) else door[0] if (x - x0) % 5 == 1 else door[1]))
        for y in range(round(cy), foot, 9):
            for x in range(x0 + 4, x1 - 3, 5):
                art.putpixel((x, y), rgba((206, 190, 150)))
    d.line((x0 - 4, foot, x0 - 1, foot), fill=rgba(ramp[0]))
    d.line((x1 + 1, foot, x1 + 4, foot), fill=rgba(ramp[0]))


def bell(d, x, y, half=4):
    """A bronze bell hanging from its yoke at (x, y)."""
    d.line((x - half - 1, y, x + half + 1, y), fill=rgba((112, 78, 58)))
    d.rectangle((x - half + 1, y + 1, x + half - 1, y + half + 1), fill=rgba((206, 164, 78)))
    d.rectangle((x - half, y + half + 2, x + half, y + half + 4), fill=rgba((176, 130, 60)))
    d.line((x - half + 1, y + 1, x - half + 1, y + half + 2), fill=rgba((244, 214, 130)))
    d.rectangle((x - 1, y + half + 5, x, y + half + 6), fill=rgba((92, 62, 44)))


def eaves(art, x0, x1, y, ramp=GREY_STONE):
    """A stone cornice with the shade it throws on the wall under it."""
    band(ImageDraw.Draw(art), x0, x1, y, ramp, 4)
    shaded(art, (x0 + 2, y + 4, x1 - 2, y + 8), (48, 34, 52, 70))


def finial(d, x, foot):
    """A small ball on its rod at the tip of a roof."""
    d.line((x, foot - 9, x, foot), fill=INK)
    d.ellipse((x - 2, foot - 6, x + 2, foot - 2), fill=rgba((150, 146, 150)))
    d.point((x - 1, foot - 5), fill=rgba((226, 226, 226)))


def santos_church():
    """The church on the highest point of Los Santos: a plain square tower of grey stone, a nave as tall and bare as a
    fort's, its far end rounded, and a low porch of three arches at the foot of the tower, 224 x 250."""
    art, _ = sheet(224, 250)
    # the nave, its rounded end in two faces that turn from the light
    ashlar(art, (58, 112, 176, 240), GREY_STONE, "nave", 0.74, 6, 11, 0.1)
    ashlar(art, (177, 112, 197, 240), GREY_STONE, "end", 0.56, 6, 9)
    ashlar(art, (198, 112, 212, 240), GREY_STONE, "far end", 0.36, 6, 8)
    tiles(art, [(74, 82), (176, 82), (218, 112), (54, 112)], 2)
    d = ImageDraw.Draw(art)
    d.polygon([(177, 83), (218, 112), (190, 112)], fill=rgba((150, 88, 70)))
    for i in range(0, 28, 5):
        d.line((177 + round(i * 0.5), 84 + i, 178 + round(i * 1.4), 84 + i), fill=rgba((122, 68, 58)))
    d.line((74, 81, 177, 81), fill=rgba((236, 182, 140)))
    eaves(art, 56, 216, 112)
    # buttresses as flat as strips of the same wall
    for x in (108, 142, 173):
        ashlar(art, (x, 121, x + 8, 240), GREY_STONE, f"strip {x}", 0.9, 6, 8)
        shaded(art, (x + 9, 124, x + 11, 240))
        ImageDraw.Draw(art).polygon([(x, 121), (x + 8, 121), (x + 6, 117), (x + 2, 117)], fill=rgba(GREY_STONE[4]))
    d = ImageDraw.Draw(art)
    for x in (123, 156):
        window(d, x, 132, 7, 26, GREY_STONE, "round")
    window(d, 184, 134, 6, 24, GREY_STONE, "round")
    # the tower
    ashlar(art, (6, 48, 50, 240), GREY_STONE, "tower", 0.82, 7, 12, 0.08)
    ashlar(art, (51, 48, 66, 240), GREY_STONE, "tower side", 0.42, 7, 9)
    for y in range(50, 238, 9):
        d = ImageDraw.Draw(art)
        wide = 9 if (y // 9) % 2 else 6
        for x in (6, 51 - wide):
            d.rectangle((x, y, x + wide - 1, y + 6), fill=rgba(GREY_STONE[4]))
            d.line((x, y + 7, x + wide - 1, y + 7), fill=rgba(GREY_STONE[1]))
    for x in (14, 32):
        arch(art, x, x + 10, 56, 82, GREY_STONE)
        bell(ImageDraw.Draw(art), x + 5, 64)
    d = ImageDraw.Draw(art)
    d.rectangle((56, 62, 60, 82), fill=rgba(DARK))
    band(d, 4, 68, 94, GREY_STONE, 4)
    window(d, 26, 128, 5, 12, GREY_STONE)
    window(d, 26, 168, 5, 12, GREY_STONE)
    tiles(art, [(33, 18), (36, 18), (56, 46), (2, 46)], 1)
    d = ImageDraw.Draw(art)
    d.polygon([(36, 18), (71, 46), (56, 46)], fill=rgba((142, 80, 66)))
    for i in range(3, 28, 5):
        d.line((37 + round(i * 0.7), 18 + i, 36 + round(i * 1.24), 18 + i), fill=rgba((112, 62, 56)))
    band(d, 3, 70, 45, GREY_STONE, 4)
    finial(d, 35, 18)
    # the porch: a lean-to roof over three arches, the door behind the middle one
    ashlar(art, (56, 194, 158, 240), PALE_STONE, "porch", 0.78, 7, 12, 0.08)
    tiles(art, [(66, 172), (150, 172), (164, 195), (50, 195)], 4)
    eaves(art, 52, 162, 194, PALE_STONE)
    for x in (66, 100, 134):
        arch(art, x, x + 20, 205, 239, PALE_STONE, (54, 44, 54), PLANK if x == 100 else None)
    d = ImageDraw.Draw(art)
    for x in (66, 134):
        d.rectangle((x + 3, 216, x + 20, 239), fill=rgba((78, 64, 68)))
        d.line((x + 3, 216, x + 20, 216), fill=rgba((98, 82, 80)))
    # the footing and a step before the door
    ashlar(art, (3, 236, 216, 245), GREY_STONE, "footing", 0.6, 5, 16, 0.2)
    d = ImageDraw.Draw(art)
    d.rectangle((92, 238, 130, 247), fill=rgba(PALE_STONE[4]))
    d.line((92, 242, 130, 242), fill=rgba(PALE_STONE[1]))
    d.line((92, 247, 130, 247), fill=rgba(PALE_STONE[1]))
    return under(outlined(art), lambda s: s.rectangle((2, 240, 223, 249), fill=SHADOW))


SLATE = ((150, 160, 176), (104, 114, 134), (70, 78, 98))


def gable_church():
    """Villalbilla's church: one plain gable front of pale rubble stone with a single arched door under a small
    pediment and a round window over it, a low wing under slate to its left and, set back behind the wing, a square
    belfry with two openings; stone steps before the door, 224 x 230."""
    art, _ = sheet(224, 230)
    # the belfry, behind
    ashlar(art, (16, 58, 58, 222), PALE_STONE, "belfry", 0.6, 6, 11, 0.12)
    ashlar(art, (59, 58, 68, 150), PALE_STONE, "belfry side", 0.36, 6, 9)
    for x in (22, 40):
        arch(art, x, x + 11, 70, 98, PALE_STONE)
        bell(ImageDraw.Draw(art), x + 5, 80)
    d = ImageDraw.Draw(art)
    band(d, 14, 70, 104, PALE_STONE, 4)
    tiles(art, [(36, 38), (40, 38), (64, 58), (10, 58)], 2)
    d = ImageDraw.Draw(art)
    d.polygon([(40, 38), (74, 58), (64, 58)], fill=rgba((158, 84, 66)))
    band(d, 10, 73, 57, PALE_STONE, 3)
    finial(d, 38, 38)
    # the low wing under slate
    ashlar(art, (4, 164, 76, 222), PALE_STONE, "wing", 0.7, 6, 12, 0.14)
    d = ImageDraw.Draw(art)
    d.polygon([(18, 140), (70, 140), (80, 164), (2, 164)], fill=rgba(SLATE[1]))
    d.polygon([(18, 140), (44, 140), (30, 164), (2, 164)], fill=rgba(SLATE[0]))
    for y in range(144, 164, 5):
        d.line((4 + (164 - y) // 2, y, 78 - (164 - y) // 3, y), fill=rgba(SLATE[2]))
    eaves(art, 2, 80, 164, PALE_STONE)
    window(ImageDraw.Draw(art), 34, 184, 7, 12, PALE_STONE, "round")
    # the gable front
    ashlar(art, (72, 60, 218, 222), PALE_STONE, "front", 0.8, 7, 13, 0.16)
    px = art.load()
    for x in range(72, 219):
        edge = 100 - round((1 - abs(x - 145) / 73) * 40)
        for y in range(56, edge):
            px[x, y] = CLEAR
        for y in range(edge, edge + 3):
            px[x, y] = rgba(PALE_STONE[4] if y == edge else PALE_STONE[1 if y == edge + 2 else 3])
    d = ImageDraw.Draw(art)
    d.line((72, 100, 72, 222), fill=rgba(PALE_STONE[4]))
    d.rectangle((214, 100, 218, 222), fill=rgba(PALE_STONE[1]))
    # the round window
    d.ellipse((146, 96, 166, 116), fill=rgba(PALE_STONE[4]), outline=rgba(PALE_STONE[0]))
    d.ellipse((150, 100, 162, 112), fill=rgba(DARK))
    d.line((156, 100, 156, 112), fill=rgba(PALE_STONE[2]))
    d.line((150, 106, 162, 106), fill=rgba(PALE_STONE[2]))
    # the door in its frame
    d.rectangle((126, 168, 132, 221), fill=rgba(PALE_STONE[4]))
    d.rectangle((162, 168, 168, 221), fill=rgba(PALE_STONE[3]))
    d.rectangle((124, 162, 170, 168), fill=rgba(PALE_STONE[4]))
    d.line((124, 168, 170, 168), fill=rgba(PALE_STONE[1]))
    d.polygon([(124, 162), (147, 148), (170, 162)], fill=rgba(PALE_STONE[3]), outline=rgba(PALE_STONE[0]))
    d.rectangle((144, 154, 150, 160), fill=rgba(PALE_STONE[1]))
    arch(art, 135, 159, 176, 221, PALE_STONE, (52, 42, 52), PLANK)
    ashlar(art, (2, 218, 220, 226), PALE_STONE, "footing", 0.6, 5, 16, 0.15)
    d = ImageDraw.Draw(art)
    for k, (a, b) in enumerate(((120, 174), (114, 180), (108, 186))):
        d.rectangle((a, 219 + k * 3, b, 221 + k * 3), fill=rgba(PALE_STONE[4 - k]))
        d.line((a, 222 + k * 3 - 1, b, 222 + k * 3 - 1), fill=rgba(PALE_STONE[1]))
    return under(outlined(art), lambda sh: sh.rectangle((2, 221, 223, 229), fill=SHADOW))


def humosa_hermitage():
    """The hermitage by the river: a long low nave of brick with panels of white rubble and a bell on its roof, a taller
    square chapel with a brick lantern on top, and a porch on two brick posts before the door, 224 x 196."""
    art, _ = sheet(224, 196)

    def wall(x0, x1, y0, y1, panes, seed):
        bricks(art, (x0, y0, x1, y1), OLD_BRICK, seed, 3, 7)
        for a, b in panes:
            for i, top in enumerate(range(y0 + 9, y1 - 14, 22)):
                rubble(art, (a, top, b, min(top + 17, y1 - 8)), f"{seed} {a} {i}")
    # the nave
    wall(4, 156, 92, 186, [(14, 32), (42, 62), (72, 86), (136, 152)], "nave")
    tiles(art, [(14, 62), (156, 62), (156, 92), (2, 92)], 2)
    d = ImageDraw.Draw(art)
    d.line((14, 61, 156, 61), fill=rgba((230, 172, 136)))
    d.rectangle((2, 91, 156, 93), fill=rgba(OLD_BRICK[0]))
    d.line((2, 93, 156, 93), fill=rgba(OLD_BRICK[2]))
    shaded(art, (4, 94, 156, 99))
    # its little bell gable
    bricks(art, (104, 38, 124, 68), OLD_BRICK, "gable", 3, 6)
    arch(art, 110, 118, 44, 60, [OLD_BRICK[2], OLD_BRICK[1], OLD_BRICK[1], OLD_BRICK[0], OLD_BRICK[0]])
    bell(ImageDraw.Draw(art), 114, 48, 3)
    d = ImageDraw.Draw(art)
    d.polygon([(101, 38), (114, 30), (127, 38)], fill=rgba(OLD_BRICK[0]))
    d.line((101, 38, 127, 38), fill=rgba(OLD_BRICK[2]))
    # the chapel, with its side turned from the light
    wall(152, 206, 58, 186, [(161, 175), (184, 198)], "chapel")
    bricks(art, (207, 58, 219, 186), (OLD_BRICK[1], mix(OLD_BRICK[1], OLD_BRICK[2], 0.6), OLD_BRICK[2]), "chapel side", 3, 7)
    window(ImageDraw.Draw(art), 176, 96, 7, 12, MORTAR)
    tiles(art, [(172, 36), (194, 36), (209, 57), (148, 57)], 1)
    d = ImageDraw.Draw(art)
    d.polygon([(194, 36), (223, 57), (209, 57)], fill=rgba((142, 80, 66)))
    d.rectangle((149, 56, 222, 58), fill=rgba(OLD_BRICK[0]))
    d.line((149, 59, 222, 59), fill=rgba(OLD_BRICK[2]))
    shaded(art, (152, 60, 219, 64))
    # the lantern
    bricks(art, (173, 16, 190, 38), OLD_BRICK, "lantern", 3, 6)
    bricks(art, (191, 16, 196, 38), (OLD_BRICK[1], OLD_BRICK[2], OLD_BRICK[2]), "lantern side", 3, 6)
    d = ImageDraw.Draw(art)
    for x in (176, 184):
        d.rectangle((x, 21, x + 3, 33), fill=rgba(DARK))
        d.line((x - 1, 21, x - 1, 33), fill=rgba(OLD_BRICK[0]))
    tiles(art, [(182, 6), (185, 6), (200, 16), (168, 16)], 0)
    d = ImageDraw.Draw(art)
    d.line((168, 17, 200, 17), fill=rgba(OLD_BRICK[2]))
    finial(d, 184, 7)
    # the stone the walls stand on
    ashlar(art, (3, 180, 219, 189), MORTAR, "socle", 0.66, 5, 13, 0.15)
    # the door in its pale jambs, and the porch before it
    d = ImageDraw.Draw(art)
    d.rectangle((97, 122, 126, 188), fill=rgba(MORTAR[4]))
    d.rectangle((101, 126, 122, 188), fill=rgba(PLANK[2]))
    for x in range(102, 122, 4):
        d.line((x, 127, x, 188), fill=rgba(PLANK[1]))
        for y in range(132, 186, 9):
            d.point((x + 1, y), fill=rgba((196, 178, 140)))
    shaded(art, (90, 116, 134, 146), (36, 24, 44, 96))
    for x in (84, 134):
        bricks(art, (x, 118, x + 7, 190), WARM_BRICK, f"post {x}", 4, 8)
        d = ImageDraw.Draw(art)
        d.line((x, 118, x, 190), fill=rgba(WARM_BRICK[0]))
        d.line((x + 7, 118, x + 7, 190), fill=rgba(WARM_BRICK[2]))
        d.rectangle((x - 1, 115, x + 8, 118), fill=rgba(MORTAR[4]))
        d.rectangle((x - 1, 188, x + 8, 192), fill=rgba(MORTAR[3]))
    d.rectangle((78, 111, 147, 115), fill=rgba(PLANK[2]))
    for x in range(80, 147, 6):
        d.rectangle((x, 112, x + 2, 115), fill=rgba(PLANK[0]))
    tiles(art, [(100, 92), (126, 92), (152, 111), (74, 111)], 3)
    ImageDraw.Draw(art).line((100, 91, 126, 91), fill=rgba((230, 172, 136)))
    return under(outlined(art), lambda s: s.rectangle((4, 186, 223, 195), fill=SHADOW))


def wash_house():
    """Villalbilla's wash-house: one long slope of tiles that falls to the left, held by brick posts over a rubble wall, and at
    its high end the fountain, a block of cut stone with a ball on top and two spouts, 192 x 128."""
    art, d = sheet(192, 128)
    # what is seen within: the dark, the far wall and its bars
    d.polygon([(8, 62), (146, 30), (146, 112), (8, 112)], fill=rgba((58, 48, 58)))
    rubble(art, (12, 78, 142, 92), "far wall", MORTAR, 0.36)
    d = ImageDraw.Draw(art)
    for x in range(16, 142, 5):
        d.line((x, 62, x, 80), fill=rgba((34, 28, 42)))
    # the high end wall of rubble, leaning with the slope
    for y in range(16, 113):
        edge = 150 + round((y - 16) * 0.12)
        for x in range(143, edge + 1):
            art.putpixel((x, y), rgba(MORTAR[2]))
    rubble(art, (143, 40, 158, 112), "end wall", MORTAR, 0.62)
    # the low wall and the posts
    rubble(art, (8, 90, 142, 112), "low wall", MORTAR, 0.78)
    d = ImageDraw.Draw(art)
    d.rectangle((6, 87, 143, 90), fill=rgba(MORTAR[4]))
    d.line((6, 91, 143, 91), fill=rgba(MORTAR[1]))
    for x, top in ((7, 60), (40, 53), (76, 45), (112, 36), (138, 22)):
        bricks(art, (x, top, x + 9, 112), WARM_BRICK, f"post {x}", 4, 8)
        d = ImageDraw.Draw(art)
        d.line((x, top, x, 112), fill=rgba(WARM_BRICK[0]))
        d.line((x + 9, top, x + 9, 112), fill=rgba(WARM_BRICK[2]))
    # the roof: rows of clay tiles that climb to the right
    tiles(art, [(30, 34), (146, 4), (156, 34), (2, 66)], 2)
    d = ImageDraw.Draw(art)
    d.line((2, 66, 156, 34), fill=rgba((112, 62, 56)), width=2)
    d.line((30, 33, 146, 3), fill=rgba((248, 190, 148)))
    # the fountain
    ashlar(art, (152, 66, 180, 113), GREY_STONE, "fountain", 0.8, 8, 13, 0.12)
    ashlar(art, (181, 66, 187, 113), GREY_STONE, "fountain side", 0.4, 8, 8)
    d = ImageDraw.Draw(art)
    band(d, 149, 190, 62, GREY_STONE, 5)
    d.polygon([(154, 61), (186, 61), (176, 53), (164, 53)], fill=rgba(GREY_STONE[3]))
    d.polygon([(176, 53), (186, 61), (180, 61)], fill=rgba(GREY_STONE[1]))
    d.ellipse((163, 38, 177, 52), fill=rgba(GREY_STONE[1]))
    d.ellipse((163, 38, 175, 50), fill=rgba(GREY_STONE[3]))
    d.ellipse((165, 40, 170, 44), fill=rgba(GREY_STONE[4]))
    for x in (160, 173):
        d.ellipse((x - 4, 84, x + 4, 92), fill=rgba(GREY_STONE[1]))
        d.rectangle((x - 1, 87, x + 1, 90), fill=rgba((226, 186, 92)))
        d.line((x, 91, x, 118), fill=rgba((222, 244, 252)))
        d.line((x + 1, 92, x + 1, 118), fill=rgba((134, 196, 232)))
    # the rim of the trough, whose water is the ground before it
    for x0, x1 in ((4, 190),):
        ashlar(art, (x0, 113, x1, 124), GREY_STONE, "rim", 0.84, 6, 20, 0.1)
        d = ImageDraw.Draw(art)
        d.rectangle((x0 + 5, 115, x1 - 5, 120), fill=rgba((92, 164, 216)))
        d.line((x0 + 5, 115, x1 - 5, 115), fill=rgba((58, 112, 168)))
        for x in range(12, 184, 17):
            d.line((x, 118, x + 8, 118), fill=rgba((206, 236, 250)))
    for x in (160, 173):
        d.line((x - 3, 118, x + 4, 118), fill=rgba((255, 255, 255)))
    return under(outlined(art), lambda s: s.rectangle((3, 120, 191, 127), fill=SHADOW))


def culture_house():
    """The old school of Los Santos, now its culture house: two floors of brick, a gable that climbs in steps in the
    middle, tall windows and green doors, 192 x 136."""
    art, _ = sheet(192, 136)
    bricks(art, (4, 40, 176, 128), WARM_BRICK, "front", 4, 8)
    bricks(art, (177, 40, 187, 128), (WARM_BRICK[1], mix(WARM_BRICK[1], WARM_BRICK[2], 0.6), WARM_BRICK[2]), "side", 4, 8)
    tiles(art, [(22, 16), (166, 16), (190, 39), (1, 39)], 2)
    d = ImageDraw.Draw(art)
    d.line((22, 15, 166, 15), fill=rgba((248, 190, 148)))
    for y, m in ((39, WARM_BRICK[0]), (40, WARM_BRICK[0]), (41, WARM_BRICK[2])):
        d.line((2, y, 189, y), fill=rgba(m))
    for x in range(4, 188, 4):
        d.point((x, 42), fill=rgba(WARM_BRICK[0]))
    shaded(art, (4, 43, 187, 46))
    for y in (83, 84):
        d.line((4, y, 187, y), fill=rgba(WARM_BRICK[0] if y == 83 else WARM_BRICK[2]))
    # the stepped gable
    for i, half in enumerate((26, 21, 16, 10, 6)):
        top = 30 - i * 6
        bricks(art, (96 - half, top, 95 + half, 44), WARM_BRICK, f"step {i}", 4, 8)
        d = ImageDraw.Draw(art)
        d.rectangle((95 - half, top - 2, 96 + half, top - 1), fill=rgba(PALE_STONE[4]))
        d.line((95 - half, top, 96 + half, top), fill=rgba(WARM_BRICK[2]))

    def pane(x, y, wide, high, balcony):
        d = ImageDraw.Draw(art)
        d.rectangle((x - 2, y - 4, x + wide + 1, y - 1), fill=rgba(WARM_BRICK[0]))
        d.line((x - 2, y - 1, x + wide + 1, y - 1), fill=rgba(WARM_BRICK[2]))
        d.rectangle((x, y, x + wide - 1, y + high - 1), fill=rgba(GREEN[1]))
        d.rectangle((x + 2, y + 2, x + wide - 3, y + high - 2), fill=rgba((74, 98, 118)))
        d.polygon([(x + 2, y + 2), (x + wide - 4, y + 2), (x + 2, y + high // 2)], fill=rgba((128, 164, 180)))
        d.line((x + wide // 2, y, x + wide // 2, y + high - 1), fill=rgba(GREEN[1]))
        d.line((x, y + high // 2, x + wide - 1, y + high // 2), fill=rgba(GREEN[1]))
        d.line((x, y, x, y + high - 1), fill=rgba(GREEN[0]))
        if balcony:
            d.rectangle((x - 2, y + high - 9, x + wide + 1, y + high - 8), fill=INK)
            for at in range(x - 2, x + wide + 2, 3):
                d.line((at, y + high - 8, at, y + high), fill=INK)
            d.line((x - 2, y + high + 1, x + wide + 1, y + high + 1), fill=rgba(PALE_STONE[4]))
        else:
            d.line((x - 1, y + high, x + wide, y + high), fill=rgba(PALE_STONE[4]))
    for x in (12, 36, 60, 122, 146):
        pane(x, 51, 11, 26, True)
    pane(90, 48, 12, 18, False)
    d = ImageDraw.Draw(art)
    d.rectangle((84, 70, 107, 77), fill=rgba(PALE_STONE[3]))
    d.line((84, 77, 107, 77), fill=rgba(PALE_STONE[1]))
    for x in (12, 60, 122):
        pane(x, 94, 11, 22, False)

    def leaves(x, wide):
        d = ImageDraw.Draw(art)
        d.rectangle((x - 3, 88, x + wide + 2, 127), fill=rgba(WARM_BRICK[0]))
        d.line((x + wide + 2, 88, x + wide + 2, 127), fill=rgba(WARM_BRICK[2]))
        d.rectangle((x, 92, x + wide - 1, 127), fill=rgba(GREEN[1]))
        d.line((x, 92, x + wide - 1, 92), fill=rgba(GREEN[2]))
        d.line((x + wide // 2, 92, x + wide // 2, 127), fill=rgba(GREEN[2]))
        for a in (x + 2, x + wide // 2 + 2):
            for y in (96, 111):
                d.rectangle((a, y, a + wide // 2 - 5, y + 11), outline=rgba(GREEN[0]))
                d.line((a, y + 11, a + wide // 2 - 5, y + 11), fill=rgba(GREEN[2]))
        d.point((x + wide // 2 - 2, 110), fill=rgba((244, 214, 130)))
    leaves(86, 20)
    leaves(34, 16)
    leaves(145, 16)
    ashlar(art, (4, 122, 187, 130), GREY_STONE, "socle", 0.66, 5, 14, 0.2)
    for x, wide in ((86, 20), (34, 16), (145, 16)):
        d = ImageDraw.Draw(art)
        d.rectangle((x, 122, x + wide - 1, 128), fill=rgba(GREEN[1]))
        d.line((x + wide // 2, 122, x + wide // 2, 128), fill=rgba(GREEN[2]))
        d.rectangle((x - 4, 129, x + wide + 3, 133), fill=rgba(PALE_STONE[4]))
        d.line((x - 4, 133, x + wide + 3, 133), fill=rgba(PALE_STONE[1]))
    return under(outlined(art), lambda s: s.rectangle((3, 128, 191, 135), fill=SHADOW))


# ---------------------------------------------------------------- the view


STUBBLE = [(196, 160, 92), (216, 182, 108), (232, 204, 132)]
FALLOW = [(170, 124, 82), (190, 144, 96), (206, 164, 112)]
GREENISH = [(150, 156, 88), (170, 176, 102), (190, 194, 120)]


def valley():
    """What is seen from the railing of Los Santos: the slope falling away in gullies and scrub, with the road that winds
    down it, the fields and their rows of olives, the Henares in its dark wood, the towns on its far bank, the hills
    beyond and the sky, 1824 x 320. Its last 24 rows are clear, for the railing's own ground."""
    wide, high = 1824, 320
    art, d = sheet(wide, high)
    r = random.Random("valley")
    horizon, river, near, edge = 170, 216, 262, 298
    for y in range(horizon):
        t = y / horizon
        d.line((0, y, wide, y), fill=rgba(mix((116, 176, 226), (222, 236, 238), t ** 1.1)))
    for _ in range(26):
        x, y, long = r.randrange(wide), r.randrange(20, 146), r.randrange(40, 100)
        for i in range(r.randrange(4, 8)):
            a, half = x + r.randrange(long), r.randrange(8, 20)
            d.ellipse((a - half, y - half // 3, a + half, y + half // 3), fill=rgba((206, 222, 232)))
            d.ellipse((a - half, y - half // 3 - 2, a + half - 3, y + half // 3 - 3), fill=rgba((248, 250, 246)))
    # the hills beyond, paler the further they are
    for base, lift, tone in ((horizon + 2, 13, (164, 186, 204)), (horizon + 7, 8, (150, 166, 170)), (horizon + 12, 5, (184, 178, 138))):
        for x in range(wide):
            top = base - lift - round(lift * 0.5 * math.sin(x / 71 + lift) + lift * 0.3 * math.sin(x / 29 + 2 * lift))
            d.line((x, top, x, river), fill=rgba(tone))
            d.point((x, top), fill=rgba(mix(tone, (255, 255, 255), 0.25)))
    # the fields: strips that grow as they come near
    d.rectangle((0, horizon + 14, wide, edge - 12), fill=rgba(STUBBLE[1]))
    y = horizon + 14
    while y < near + 30:
        deep = max(4, round((y - horizon) * 0.16))
        x = -r.randrange(60)
        while x < wide:
            long = r.randrange(40, 90) * (1 + (y - horizon) // 30)
            m = r.choice((STUBBLE, STUBBLE, STUBBLE, FALLOW, GREENISH))
            haze = max(0.0, 1 - (y - horizon) / 90) * 0.4
            tones = [mix(c, (206, 210, 206), haze) for c in m]
            slant = r.randrange(-8, 9)
            d.polygon([(x, y), (x + long, y), (x + long + slant, y + deep), (x + slant, y + deep)], fill=rgba(tones[1]))
            for k in range(0, deep, 3):
                d.line((x + slant * k // deep, y + k, x + long + slant * k // deep, y + k), fill=rgba(tones[2] if k % 2 else tones[0]))
            if m is GREENISH and deep > 8:
                for a in range(x + 5, x + long - 4, 9):
                    for k in range(3, deep - 1, 6):
                        d.ellipse((a - 2, y + k - 2, a + 2, y + k + 1), fill=rgba((92, 108, 72)))
                        d.point((a - 1, y + k - 2), fill=rgba((146, 158, 104)))
            x += long + 1
        y += deep
    # the towns of the far bank: pale walls and clay roofs, a tower here and there
    for cx, spread, count in ((250, 120, 90), (760, 210, 190), (1240, 90, 60), (1600, 130, 80)):
        for _ in range(count):
            x = round(r.gauss(cx, spread * 0.55))
            y = river - 13 - r.randrange(0, 15) - (3 if abs(x - cx) < spread // 3 else 0)
            w, h = r.randrange(4, 11), r.randrange(3, 7)
            d.rectangle((x, y, x + w, y + h), fill=rgba(r.choice(((226, 220, 208), (212, 204, 194), (236, 230, 216)))))
            d.rectangle((x + w - 1, y, x + w, y + h), fill=rgba((182, 174, 172)))
            d.line((x, y - 1, x + w, y - 1), fill=rgba(r.choice(((196, 128, 98), (182, 114, 90), (168, 170, 178)))))
    for x, tall in ((756, 20), (802, 15), (243, 14), (1236, 13)):
        d.rectangle((x, river - 27 - tall // 2, x + 5, river - 14), fill=rgba((206, 170, 142)))
        d.line((x + 5, river - 27 - tall // 2, x + 5, river - 14), fill=rgba((158, 122, 108)))
        d.polygon([(x - 1, river - 27 - tall // 2), (x + 2, river - 33 - tall // 2), (x + 6, river - 27 - tall // 2)], fill=rgba((150, 88, 74)))
    # the river, seen by its wood
    bend = lambda x: river + round(9 * math.sin(x / 150) + 5 * math.sin(x / 57))
    for x in range(wide):
        d.line((x, bend(x) - 1, x, bend(x) + 3), fill=rgba((118, 176, 206) if (x // 7) % 5 else (196, 224, 232)))
    for _ in range(1500):
        x = r.randrange(wide)
        y = bend(x) + r.choice((-5, -4, -3, 6, 7, 8))
        rad = r.randrange(3, 6)
        d.ellipse((x - rad, y - rad, x + rad, y + rad // 2), fill=rgba((62, 90, 66)))
        d.ellipse((x - rad, y - rad, x + rad - 2, y - 1), fill=rgba(r.choice(((84, 116, 74), (98, 130, 80), (76, 106, 72)))))
    # the road down to the river, in bends
    path = [(544, edge + 14), (544, 292), (566, 282), (612, 274), (606, 264), (580, 256), (596, 242), (640, 232), (634, bend(634))]
    broad_at = lambda y: 60 if y >= edge else max(4, round((y - river) ** 1.75 / 60))

    def lip(x):
        return near + round(7 * math.sin(x / 97) + 4 * math.sin(x / 41 + 1) + 2 * math.sin(x / 17))

    def toe(x):
        return edge - 6 + round(3 * math.sin(x / 11) + 2 * math.sin(x / 4.3))
    # the near slope: furrowed earth under the scrub, and nothing below it
    for x in range(wide):
        d.line((x, toe(x) - 2, x, high), fill=CLEAR)
    ridges = ribs(wide, "slope", (15, 34))
    face, _ = sheet(wide, high)
    earth_face(face, (0, near - 20, wide - 1, edge), ridges, [mix(c, (206, 178, 110), 0.35) for c in MARL], "slope", lip, toe, [near + 22])
    tufts(face, lip, 0, wide - 1, "lip")
    art.alpha_composite(face)
    d = ImageDraw.Draw(art)
    for a, b in zip(path, path[1:]):
        broad = broad_at((a[1] + b[1]) / 2)
        d.line((*a, *b), fill=rgba((146, 122, 92)), width=broad + 2)
    for a, b in zip(path, path[1:]):
        broad = broad_at((a[1] + b[1]) / 2)
        d.line((*a, *b), fill=rgba((236, 216, 168)), width=broad)
        d.ellipse((b[0] - broad // 2, b[1] - broad // 2, b[0] + broad // 2, b[1] + broad // 2), fill=rgba((236, 216, 168)))
    on_road = lambda x, y: any(abs(x - (a[0] + (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]))) < 8 + broad_at(y) / 2 for a, b in zip(path, path[1:]) if min(a[1], b[1]) - 6 <= y <= max(a[1], b[1]) + 6 and a[1] != b[1])
    spots = sorted((r.randrange(near - 6, edge - 2), r.randrange(6, wide - 6)) for _ in range(330))
    for y, x in spots:
        if y > lip(x) + 5 and not on_road(x, y):
            bush(art, x, y, r.choice((3, 4, 5)) + (y - near) // 12, r, SCRUB if r.random() < 0.75 else [(92, 92, 54), (134, 130, 72), (176, 164, 92), (212, 196, 124)])
    return art


CLAY = [(98, 66, 46), (138, 98, 64), (176, 132, 86), (204, 166, 112), (226, 198, 150), (240, 224, 186)]
BROOM = [(70, 84, 44), (104, 120, 54), (150, 158, 66), (214, 196, 76)]


OCRE_GAP = (23, 43)


def carcava_ocre(ramp=CLAY):
    """The cut bank of a gully in the tones of `ramp`, with no bed of gypsum: the sheet `carcava` lays, in broad uneven
    buttresses, with a cleft between each two that opens downhill and takes in a smaller one from either side."""
    art = carcava(ramp, "carcava ocre", (), OCRE_GAP)
    wide, cell = FACE_ACROSS * TILE, TILE + FACE_RISE
    ridges = ribs(wide, "carcava ocre", OCRE_GAP)
    px = art.load()
    dark = mix(ramp[0], (56, 42, 48), 0.45)

    def cut(x, y, block, row, amount):
        x = block * wide + x % wide
        y = row * cell + y
        if px[x, y][3] == 255:
            px[x, y] = rgba(mix(px[x, y][:3], dark, amount))
    for i, (at, _) in enumerate(ridges):
        nxt = ridges[(i + 1) % len(ridges)][0] + (wide if i + 1 == len(ridges) else 0)
        middle = at + 0.46 * (nxt - at)
        reach = (nxt - at) * 0.3
        for block in range(4):
            for row in range(4):
                first = FACE_RISE - 4 if row < 2 else 0
                for y in range(first, cell):
                    down = (y - first) / (cell - first)
                    lean = 2.2 * math.sin(2 * math.pi * y / 64)
                    half = 0.6 + (reach * 0.42) * down ** 1.5
                    for dx in range(-int(half) - 1, int(half) + 2):
                        if abs(dx) <= half:
                            cut(round(middle + lean) + dx, y, block, row, 0.85 if dx <= 0 else 0.6)
                    if row < 2 and 0.12 < down < 0.62:
                        for side in (-1, 1):
                            away = reach * (0.62 - down) * 1.5
                            cut(round(middle + lean + side * (half + away)), y, block, row, 0.6)
    return art


CREAM_MARL = [(132, 112, 92), (170, 148, 120), (204, 184, 150), (228, 212, 178), (242, 230, 200), (250, 242, 220)]
GREY_MARL = [(104, 104, 92), (138, 138, 120), (170, 170, 148), (198, 196, 172), (220, 216, 192), (236, 232, 212)]
WASHED_RED = [mix(red, clay, 0.4) for red, clay in zip(RED_EARTH, CLAY)]
# The beds of the gullies, from the top of a bank three tiles high to its foot: (where it ends, its tones).
BEDS = ((24, CREAM_MARL), (50, CLAY), (66, WASHED_RED), (82, GREY_MARL), (100, WASHED_RED), (999, CLAY))


def bed_at(down, x, wide):
    """Which of BEDS lies `down` pixels under the top of a bank, at `x` of a face that joins end to end every `wide`."""
    turn = 2 * math.pi * x / wide
    down += 2.6 * math.sin(3 * turn) + 1.4 * math.sin(7 * turn + 1)
    return next(i for i, (end, _) in enumerate(BEDS) if down < end)


def carcava_estratos():
    """The banks of the gullies: the sheet of `carcava_ocre` cut through beds of cream, ochre, red and grey clay that run
    level from one buttress to the next, whole in a bank three tiles high."""
    lays = [carcava_ocre(ramp) for _, ramp in BEDS]
    wide, cell = FACE_ACROSS * TILE, TILE + FACE_RISE
    art = Image.new("RGBA", lays[0].size, CLEAR)
    px = art.load()
    for y in range(art.height):
        row, inside = divmod(y, cell)
        down = inside + {0: 0, 1: 0, 2: TILE, 3: 2 * TILE}[row]
        for x in range(art.width):
            bed = bed_at(down, x % wide, wide)
            tone = lays[bed].getpixel((x, y))
            if tone[3] == 255 and down > 6 and bed != bed_at(down - 1, x % wide, wide):
                tone = rgba(mix(tone[:3], (70, 48, 48), 0.35))
            px[x, y] = tone
    return art


def pena_bermeja():
    """The Peña Bermeja: a broad round hill of red earth with two bare humps, gullies down its sides, a skirt of white gypsum
    at its foot and two pines on its top, 256 x 272."""
    wide, high = 256, 272
    humps = [(104, 104, 160), (192, 63, 116)]
    art = hill(wide, high, humps, RED_EARTH, "pena bermeja", (), 26)
    pale = hill(wide, high, humps, CREAM_MARL, "pena bermeja", (), 26)
    px, white = art.load(), pale.load()
    for x in range(wide):
        edge = high - 34 + round(5 * math.sin(x / 11.0) + 3 * math.sin(x / 4.3) - 9 * math.sin(math.pi * x / wide))
        for y in range(edge, high):
            if px[x, y][3]:
                px[x, y] = white[x, y]
        for y in (edge - 1, edge):
            if px[x, y][3]:
                px[x, y] = rgba(mix(px[x, y][:3], RED_EARTH[0], 0.4))
    out = Image.new("RGBA", (wide, high), CLEAR)
    pine = Image.open(OBJECTS / "pino.png").convert("RGBA")
    for x, foot in ((82, 124), (122, 119)):
        out.alpha_composite(pine, (x - pine.width // 2, foot - pine.height))
    out.alpha_composite(laid(art, mix(RED_EARTH[0], INK[:3], 0.5)))
    return out


def carcava_grande():
    """The great gully from below: a bowl the rain has bitten out of the bank, its beds of clay bending round it, its flutes
    running together down to one dark cleft that spills a fan of washed mud, 256 x 184."""
    wide, high, mouth = 256, 184, 122
    art, _ = sheet(wide, high)
    px = art.load()
    r = random.Random("carcava grande")
    ridges = ribs(360, "carcava grande", (15, 27))
    grain = [[r.uniform(-0.05, 0.05) for _ in range(16)] for _ in range(16)]

    def crest(x):
        in_bowl = max(0.0, 1 - abs(x - mouth) / 96)
        return round(16 + 40 * in_bowl ** 0.7 + 4 * math.sin(x / 6.0) + 3 * math.sin(x / 2.9 + 1))
    foot = high - 8
    for x in range(wide):
        top = crest(x)
        for y in range(max(0, top), foot + round(2 * math.sin(x / 7.0))):
            down = max(0.0, (y - 16) / (foot - 16))
            off = x - mouth
            # The flutes of the bowl lean in towards its mouth; the shoulders at both ends stand straight.
            draw_in = 1 + 1.7 * down ** 1.3 * math.exp(-(off / 74) ** 2)
            side, near = furrowed(ridges, 360, 150 + off * draw_in, y)
            hollow = math.exp(-(off / 62) ** 2)
            light = 0.66 + 0.25 * side - 0.14 * (1 - near) - 0.24 * hollow * down - 0.12 * hollow * (1 if off < 0 else -0.6) + grain[y // 2 % 16][x // 2 % 16]
            if y - top < 4:
                light += 0.14
            cleft = 1 + 15 * max(0.0, (y - 66) / (foot - 66)) ** 1.3
            dark = abs(off + 5 * math.sin(y / 13.0)) < cleft and y > 66
            for branch in (-1, 1):
                at = off - branch * (118 - (y - 40)) * 0.52 + 3 * math.sin(y / 7.0)
                if 62 < y < 132 and abs(at) < 1.5 + 3.4 * (y - 62) / 70:
                    light = min(light, 0.16)
            bed = bed_at((y - 16 - 16 * hollow) * 110 / (foot - 16), x, wide)
            tone = toned([rgba(c) for c in BEDS[bed][1]], max(0.02, min(0.97, light)), x, y)
            px[x, y] = rgba(mix(BEDS[bed][1][0], (46, 32, 42), 0.7)) if dark else tone
    d = ImageDraw.Draw(art)
    for y in range(foot - 26, foot + 7):
        spread = 5 + 40 * ((y - foot + 26) / 32) ** 1.6
        for x in range(round(mouth - spread), round(mouth + spread) + 1):
            across = (x - mouth) / spread
            rill = math.sin(across * 13) > 0.8
            px[x, y] = toned([rgba(c) for c in CREAM_MARL], 0.4 if rill else 0.8 - 0.3 * across, x, y)
    tufts(art, crest, 0, wide - 1, "great cap", share=0.5)
    for x, y in ((20, 60), (40, 140), (222, 74), (236, 132), (206, 150), (12, 104)):
        bush(art, x, y, r.choice((5, 6)), r, BROOM)
    return laid(art, mix(CLAY[0], INK[:3], 0.55))


def bee_eaters():
    """What a colony of bee-eaters leaves on a bank of clay: rows of round holes, and three of the birds, one at its door, one on a
    root and one coming in to land, 96 x 72."""
    art, d = sheet(96, 72)
    for x, y in ((10, 30), (24, 22), (39, 31), (55, 24), (70, 32), (84, 25), (17, 45), (33, 48), (62, 47), (79, 46)):
        d.ellipse((x - 5, y - 4, x + 5, y + 4), fill=rgba((112, 72, 52)))
        d.ellipse((x - 4, y - 4, x + 4, y + 3), fill=(38, 28, 36, 255))
        d.line((x - 3, y + 5, x + 3, y + 5), fill=rgba((238, 216, 172)))
    d.line([(38, 58), (48, 55), (60, 57)], fill=rgba((104, 78, 58)), width=2)
    teal, gold, rust, sea = (54, 168, 172), (250, 206, 66), (176, 86, 48), (110, 208, 190)
    for x, y, flying in ((46, 46, False), (72, 26, False), (22, 8, True)):
        bird, b = sheet(96, 72)
        b.ellipse((x, y, x + 8, y + 9), fill=rgba(teal))
        b.line((x + 6, y + 8, x + 10, y + 14), fill=rgba(teal), width=2)
        b.ellipse((x - 1, y - 4, x + 6, y + 2), fill=rgba(rust))
        b.rectangle((x, y + 1, x + 4, y + 3), fill=rgba(gold))
        b.line((x - 6, y, x - 1, y - 1), fill=INK)
        b.point((x + 1, y - 2), fill=INK)
        b.line((x + 5, y + 2, x + 7, y + 7), fill=rgba(rust), width=2)
        if flying:
            b.polygon([(x + 3, y + 3), (x + 16, y - 7), (x + 10, y + 5)], fill=rgba(sea))
            b.polygon([(x + 4, y + 3), (x - 2, y + 15), (x + 8, y + 7)], fill=rgba(teal))
        art.alpha_composite(outlined(bird))
    return art


def owl_hole():
    """A deep hole in the clay with two orange eyes in it, 32 x 32."""
    art, d = sheet(32, 32)
    d.ellipse((3, 5, 29, 25), fill=rgba((112, 72, 52)))
    d.ellipse((5, 5, 28, 23), fill=(30, 22, 32, 255))
    d.line((8, 26, 24, 26), fill=rgba((238, 216, 172)))
    for x in (10, 18):
        d.ellipse((x, 11, x + 5, 16), fill=rgba((244, 140, 40)))
        d.point([(x + 2, 13), (x + 3, 13), (x + 2, 14), (x + 3, 14)], fill=INK)
    return art


def easel():
    """A painter's easel with a small canvas on it: a red round thing on white, 32 x 46."""
    art, d = sheet(32, 46)
    wood = ((206, 158, 104), (164, 116, 74), (118, 80, 52))
    for x0, x1 in ((15, 5), (17, 27), (16, 16)):
        d.line((x0, 4, x1, 42), fill=rgba(wood[1]), width=2)
    d.rectangle((4, 8, 27, 28), fill=INK)
    d.rectangle((5, 9, 26, 27), fill=rgba((250, 246, 234)))
    d.ellipse((9, 12, 22, 25), fill=rgba((198, 58, 44)))
    d.ellipse((11, 13, 16, 17), fill=rgba((236, 116, 92)))
    d.line((15, 10, 17, 13), fill=rgba((76, 132, 70)), width=2)
    d.rectangle((3, 29, 28, 31), fill=rgba(wood[0]))
    return under(outlined(art), lambda s: s.ellipse((3, 39, 30, 45), fill=SHADOW))


DRAWN = {
    "carcava_grande_8": (BUILDINGS, carcava_grande),
    "carcava_estratos": (OBJECTS, carcava_estratos), "pena_bermeja_8": (BUILDINGS, pena_bermeja), "caballete": (OBJECTS, easel),
    "abejarucos": (BUILDINGS, bee_eaters), "hueco_buho": (BUILDINGS, owl_hole),
    "carcava": (OBJECTS, carcava), "barranco_5": (BUILDINGS, barranco_5), "cerro_rojo_8": (BUILDINGS, red_pyramid),
    "esparto": (OBJECTS, esparto), "vertice": (OBJECTS, vertice), "encina": (OBJECTS, encina),
    "iglesia_santos_7": (BUILDINGS, santos_church), "casa_cultura_6": (BUILDINGS, culture_house),
    "iglesia_hastial_7": (BUILDINGS, gable_church), "lavadero_6": (BUILDINGS, wash_house), "ermita_humosa_7": (BUILDINGS, humosa_hermitage), "vista_henares": (BUILDINGS, valley),
}


def main(names):
    for name in names or DRAWN:
        folder, draw = DRAWN[name]
        draw().save(folder / f"{name}.png")


if __name__ == "__main__":
    main(sys.argv[1:])
