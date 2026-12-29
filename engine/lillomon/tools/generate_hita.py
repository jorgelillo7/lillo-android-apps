"""The pictures of the countryside east of Guadalajara and of Hita, drawn by code: the two hills over the cereal, the
monastery in its poplars, the church of the bell-gable, the bridge and the wake in the wheat; Hita's cone, its gate
and walls, the two squares' landmarks, the cave doors and the lists under the wall.

  python3 engine/lillomon/tools/generate_hita.py [name ...]   (no names: all)

Nothing carries a name, a date or a coat of arms: shields are blank and pennants plain. Nothing is read from outside
the repo and the noise is seeded.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_lossantos import DRY, PLANK, RED_EARTH, SCRUB, STUBBLE, bell, bush, carcava, rubble  # noqa: E402
from generate_torrejon import GLASS, TILE, band, mix, ramp5, tiles, toned, under, window  # noqa: E402
from kit import BUILDINGS, CLEAR, INK, OBJECTS, SHADOW, bricks, clock, outlined, rgba, sheet, speckle  # noqa: E402

HONEY = ramp5((238, 216, 170), (124, 100, 78))
GREY_HONEY = ramp5((226, 214, 190), (112, 102, 92))
CREAM = ramp5((250, 238, 208), (158, 138, 112))
OCHRE = ramp5((240, 200, 130), (150, 106, 66))
WHITE = ramp5((252, 250, 242), (150, 150, 160))
BRICK = ramp5((214, 126, 96), (112, 58, 52))
BRICK3 = (BRICK[4], BRICK[3], BRICK[1])
IRON = (52, 50, 62)
OXBLOOD = ((168, 62, 54), (143, 47, 42), (98, 32, 36))
WHEAT = ((244, 214, 128), (226, 184, 86), (190, 146, 62))
GREEN_CROP = ((150, 190, 92), (118, 162, 74), (84, 128, 62))
CLAY = ((186, 112, 78), (156, 90, 60), (118, 64, 48))
BRONZE = ramp5((176, 150, 96), (62, 54, 48))
SKY_TOP, SKY_LOW = (112, 174, 226), (224, 236, 238)
SKY_ZENITH = (84, 150, 216)


def plank_door(d, mid, top, foot, half=8, arched=False, m=PLANK):
    """A door of planks with its two hinges and its step."""
    d.rectangle((mid - half - 2, top - 2, mid + half + 2, foot), fill=rgba(HONEY[1]))
    if arched:
        d.pieslice((mid - half - 2, top - half - 4, mid + half + 2, top + half), 180, 360, fill=rgba(HONEY[1]))
        d.pieslice((mid - half, top - half - 1, mid + half, top + half - 1), 180, 360, fill=rgba(m[1]))
    d.rectangle((mid - half, top, mid + half, foot), fill=rgba(m[1]))
    for x in range(mid - half + 3, mid + half, 4):
        d.line((x, top - (half - 2 if arched else 0), x, foot), fill=rgba(m[2]))
    d.line((mid - half, top, mid - half, foot), fill=rgba(m[0]))
    d.point((mid + half - 3, (top + foot) // 2 + 2), fill=rgba((226, 196, 110)))
    d.rectangle((mid - half - 3, foot - 1, mid + half + 3, foot), fill=rgba(GREY_HONEY[3]))


def shuttered(d, x, y, w=9, h=12, m=PLANK, flowers=False):
    """A window with a wooden frame, two panes and a sill."""
    d.rectangle((x - 1, y - 1, x + w, y + h), fill=rgba(m[2]))
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=rgba(GLASS[0]))
    d.rectangle((x, y + h // 2, x + w - 1, y + h - 1), fill=rgba(GLASS[1]))
    d.line((x + w // 2, y, x + w // 2, y + h - 1), fill=rgba(m[1]))
    d.line((x - 2, y + h + 1, x + w + 1, y + h + 1), fill=rgba(GREY_HONEY[4]))
    if flowers:
        for i in range(x - 1, x + w + 1, 3):
            d.point((i, y + h), fill=rgba((214, 60, 70)))
            d.point((i + 1, y + h - 1), fill=rgba((78, 128, 64)))


def balcony(d, x0, x1, y, high=7):
    """An iron balcony: a slab, a rail and thin bars."""
    d.line((x0 - 1, y + high, x1 + 1, y + high), fill=rgba(GREY_HONEY[1]))
    d.line((x0, y, x1, y), fill=rgba(IRON))
    for x in range(x0, x1 + 1, 2):
        d.line((x, y, x, y + high - 1), fill=rgba(IRON))


def roof(art, x0, x1, top, eave, seed, hang=3, lean=6):
    """A tiled roof seen from the front: its slope between `top` and `eave`, and the shade of its eave on the wall."""
    tiles(art, [(x0 + lean, top), (x1 - lean, top), (x1 + hang, eave), (x0 - hang, eave)], seed)
    d = ImageDraw.Draw(art)
    d.line((x0 + lean, top, x1 - lean, top), fill=rgba(TILE[4]))
    d.line((x0 - hang + 1, eave + 1, x1 + hang - 1, eave + 1), fill=rgba(mix(TILE[0], INK[:3], 0.4)))
    d.line((x0, eave + 2, x1, eave + 3), fill=(48, 34, 52, 80), width=2)


def render(art, box, m, seed, share=0.05):
    """A rendered wall with its stains."""
    d = ImageDraw.Draw(art)
    d.rectangle(box, fill=rgba(m[3]))
    speckle(art, box, [m[2], m[4]], share, seed)
    d.line((box[0], box[1], box[0], box[3]), fill=rgba(m[4]))
    d.rectangle((box[2] - 2, box[1], box[2], box[3]), fill=rgba(m[2]))


def plinth(d, x0, x1, foot, high=6, m=GREY_HONEY):
    d.rectangle((x0, foot - high, x1, foot), fill=rgba(m[2]))
    for x in range(x0 + 3, x1, 9):
        d.line((x, foot - high + 1, x, foot - 1), fill=rgba(m[1]))
    d.line((x0, foot - high, x1, foot - high), fill=rgba(m[4]))


def grounded(art, foot, x0=None, x1=None):
    """`art` outlined, on the shade it casts at its `foot`."""
    x0 = 2 if x0 is None else x0
    x1 = art.width - 1 if x1 is None else x1
    return under(outlined(art), lambda sh: sh.rectangle((x0, foot - 2, x1, art.height - 1), fill=SHADOW))


# ---------------------------------------------------------------- the countryside

def village_house(wall=CREAM, seed="casa hita", brick_panel=False):
    """A plain village house of two low floors: a rendered or brick front, a deep tiled roof, a plank door, 128 x 108."""
    art, d = sheet(128, 108)
    foot = 102
    if brick_panel:
        bricks(art, (6, 44, 121, foot), BRICK3, seed, 3, 8)
        d = ImageDraw.Draw(art)
        for cx in (30, 62):
            for i in range(0, 7):
                d.line((cx - i, 52 + i, cx + i, 52 + i), fill=rgba(BRICK[4] if i % 2 else BRICK[0]))
                d.line((cx - 6 + i, 59 + i, cx + 6 - i, 59 + i), fill=rgba(BRICK[4] if i % 2 else BRICK[0]))
    else:
        render(art, (6, 44, 121, foot), wall, seed)
    roof(art, 6, 121, 10, 44, len(seed))
    d = ImageDraw.Draw(art)
    d.rectangle((96, 2, 104, 16), fill=rgba(BRICK[2]), outline=rgba(BRICK[0]))
    d.rectangle((94, 1, 106, 3), fill=rgba(TILE[2]))
    plinth(d, 6, 121, foot)
    for x in (14, 40):
        shuttered(d, x + (0 if not brick_panel else 80 - 2 * x + 14 if False else 0), 78 if not brick_panel else 80, flowers=not brick_panel)
    shuttered(d, 104, 74, 9, 12)
    plank_door(d, 80, 76, foot)
    if brick_panel:
        d.rectangle((98, 60, 118, 61), fill=rgba(PLANK[2]))
        for x in range(98, 119, 3):
            d.line((x, 54, x, 60), fill=rgba(PLANK[1]))
        d.line((98, 54, 118, 54), fill=rgba(PLANK[2]))
    return grounded(art, foot, 6)


def village_house_brick():
    return village_house(seed="casa ladrillo", brick_panel=True)


def monastery():
    """The monastery in its poplars, seen from the road: a long wing of grey stone in two floors of small windows,
    its left end roofless and ragged, and a square tower with a low tiled roof at its right end, 224 x 108."""
    art, d = sheet(224, 108)
    foot = 102
    stone = ramp5((222, 214, 196), (112, 104, 98))
    rubble(art, (6, 46, 168, foot), "sopetran wing", stone, 0.62)
    rubble(art, (166, 16, 214, foot), "sopetran tower", stone, 0.7)
    px = art.load()
    r = random.Random("sopetran top")
    cut = 10
    for x in range(6, 92):
        if x % 4 == 0:
            cut = max(0, min(20, cut + r.choice((-5, -3, 0, 3, 4))))
        for y in range(46, 46 + cut * (92 - x) // 60):
            px[x, y] = CLEAR
    roof(art, 90, 168, 38, 50, 3, 2, 3)
    tiles(art, [(176, 6), (204, 6), (217, 18), (163, 18)], 5)
    d = ImageDraw.Draw(art)
    d.line((163, 19, 217, 19), fill=rgba(mix(TILE[0], INK[:3], 0.4)))
    band(d, 6, 168, 72, stone, 2)
    for x in range(16, 160, 15):
        if x > 40 or x % 2:
            d.rectangle((x, 56, x + 5, 64), fill=rgba((52, 44, 56)))
            d.line((x - 1, 65, x + 6, 65), fill=rgba(stone[4]))
        d.rectangle((x, 80, x + 5, 89), fill=rgba((52, 44, 56)))
        d.line((x - 1, 90, x + 6, 90), fill=rgba(stone[4]))
    for y in (30, 52, 76):
        for x in (176, 196):
            d.rectangle((x, y, x + 6, y + 9), fill=rgba((52, 44, 56)))
            d.line((x - 1, y + 10, x + 7, y + 10), fill=rgba(stone[4]))
    d.line((166, 20, 166, foot), fill=rgba(stone[4]))
    ivy = random.Random("sopetran ivy")
    for _ in range(70):
        x, y = 150 + ivy.randrange(22), 56 + ivy.randrange(44)
        if abs(x - 161) * 2 < y - 50:
            d.ellipse((x - 2, y - 2, x + 2, y + 1), fill=rgba(ivy.choice(((62, 92, 60), (84, 116, 70), (48, 74, 54)))))
    return grounded(art, foot, 6)


def gable_church():
    """The church on its rise: a block of pale rubble over a brick base, and over its west end a white bell-gable
    with two round openings side by side, a third above them and a small clock below, 160 x 108."""
    art, d = sheet(160, 108)
    foot = 102
    stone = ramp5((236, 226, 204), (128, 116, 104))
    rubble(art, (16, 52, 143, foot), "tortola", stone, 0.7)
    bricks(art, (16, 88, 143, foot), BRICK3, "tortola base", 3, 8)
    roof(art, 76, 143, 40, 54, 2, 2, 5)
    d = ImageDraw.Draw(art)
    d.rectangle((40, 22, 96, 56), fill=rgba(WHITE[3]))
    d.polygon([(46, 22), (58, 6), (78, 6), (90, 22)], fill=rgba(WHITE[3]))
    d.rectangle((38, 20, 98, 22), fill=rgba(WHITE[4]))
    d.line((58, 6, 78, 6), fill=rgba(WHITE[4]))
    d.rectangle((94, 22, 96, 56), fill=rgba(WHITE[1]))
    for x in (47, 73):
        d.rectangle((x, 30, x + 14, 46), fill=CLEAR)
        d.pieslice((x, 23, x + 14, 37), 180, 360, fill=CLEAR)
    d.rectangle((63, 12, 73, 20), fill=CLEAR)
    d.pieslice((63, 8, 73, 16), 180, 360, fill=CLEAR)
    art = outlined(art)
    d = ImageDraw.Draw(art)
    for x in (54, 80):
        bell(d, x, 33, 4)
    bell(d, 68, 12, 3)
    clock(d, 68, 51, 4)
    d.line((68, 5, 68, 0), fill=rgba(IRON))
    d.line((65, 2, 71, 2), fill=rgba(IRON))
    plank_door(d, 80, 74, foot, 9, True)
    for x in (112, 130):
        d.rectangle((x, 62, x + 5, 74), fill=rgba((52, 44, 56)))
        d.pieslice((x, 58, x + 5, 66), 180, 360, fill=rgba((52, 44, 56)))
    return under(art, lambda sh: sh.rectangle((16, foot - 2, 159, 107), fill=SHADOW))


def far_hills(d, wide, base, r):
    for lift, tone, a, b in ((16, (158, 182, 206), 83, 37), (9, (166, 178, 178), 61, 23)):
        for x in range(wide):
            top = base - lift - round(lift * 0.45 * math.sin(x / a + lift) + lift * 0.3 * math.sin(x / b + 2 * lift))
            d.line((x, top, x, base + 30), fill=rgba(tone))
            d.point((x, top), fill=rgba(mix(tone, (255, 255, 255), 0.3)))


def sky(d, wide, horizon, r, clouds=18):
    for y in range(horizon + 1):
        d.line((0, y, wide, y), fill=rgba(mix(SKY_TOP, SKY_LOW, (y / horizon) ** 1.1)))
    for _ in range(clouds):
        x, y, long = r.randrange(wide), r.randrange(14, horizon - 60), r.randrange(40, 110)
        for _ in range(r.randrange(4, 8)):
            a, half = x + r.randrange(long), r.randrange(8, 20)
            d.ellipse((a - half, y - half // 3, a + half, y + half // 3), fill=rgba((208, 224, 234)))
            d.ellipse((a - half, y - half // 3 - 2, a + half - 3, y + half // 3 - 3), fill=rgba((248, 250, 246)))


def strips(d, wide, y0, y1, horizon, r, ground):
    """Fields in strips that grow as they come near, mostly cereal, with ploughed red clay and green among it."""
    d.rectangle((0, y0, wide, y1), fill=rgba(ground[1]))
    y = y0
    while y < y1:
        deep = max(4, round((y - horizon) * 0.17))
        x = -r.randrange(60)
        while x < wide:
            long = r.randrange(50, 110) * (1 + (y - horizon) // 34)
            m = r.choice((ground, ground, ground, ground, CLAY, GREEN_CROP))
            haze = max(0.0, 1 - (y - horizon) / 80) * 0.45
            tones = [mix(c, (214, 214, 204), haze) for c in m]
            slant = r.randrange(-8, 9)
            d.polygon([(x, y), (x + long, y), (x + long + slant, y + deep), (x + slant, y + deep)], fill=rgba(tones[1]))
            for k in range(0, deep, 3):
                d.line((x + slant * k // deep, y + k, x + long + slant * k // deep, y + k), fill=rgba(tones[0] if k % 2 else tones[2]))
            x += long + 1
        y += deep


def noise(seed, wide, high, cell):
    """Smooth noise of 0 to 1 over `wide` x `high`, in blots about `cell` pixels across."""
    r = random.Random(seed)
    cols, rows = wide // cell + 2, high // cell + 2
    grid = [[r.random() for _ in range(cols)] for _ in range(rows)]

    def at(x, y):
        gx, gy = x / cell, y / cell
        fx, fy = gx - int(gx), gy - int(gy)
        x0, y0 = int(gx) % (cols - 1), int(gy) % (rows - 1)
        fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
        top = grid[y0][x0] + (grid[y0][x0 + 1] - grid[y0][x0]) * fx
        low = grid[y0 + 1][x0] + (grid[y0 + 1][x0 + 1] - grid[y0 + 1][x0]) * fx
        return top + (low - top) * fy
    return at


def cone(art, cx, top, base, half, seed, crown=10, haze=0.0, crag=5):
    """A cone hill lit from the left, its slopes hollow and steeper toward the top: blots of olive scrub on ochre
    earth, gullies that fan out from the summit, a broken belt of red clay low down and a flat crown of pale rock."""
    px = art.load()
    high = base - top
    r = random.Random(seed)
    gullies = [r.uniform(-0.09, 0.09) for _ in range(160)]
    blots, fine = noise(seed + " blots", art.width, art.height, max(14, half // 9)), noise(seed + " fine", art.width, art.height, max(5, half // 40))
    olive = [(92, 100, 58), (126, 132, 72), (158, 158, 88), (190, 184, 110)]
    earth = [(134, 102, 66), (174, 140, 88), (206, 174, 112), (228, 204, 142)]
    red = [RED_EARTH[1], RED_EARTH[2], RED_EARTH[3], RED_EARTH[4]]
    rock = [(150, 132, 108), (196, 180, 150), (226, 214, 186), (244, 236, 214)]
    for y in range(top, base):
        t = (y - top) / high
        reach = crown + (half - crown) * t ** 1.45
        for x in range(max(0, int(cx - reach)), min(art.width, int(cx + reach) + 1)):
            side = (x - cx) / max(1.0, reach)
            light = 0.7 - 0.4 * side + gullies[int((side + 1) * 79.5)] * min(1.0, t * 3) + 0.1 * (fine(x, y) - 0.5)
            b = blots(x, y)
            if y - top < crag + round(1.5 * math.sin(x / 4.0)):
                tone = toned(rock, light + 0.12 - 0.3 * ((y - top) > crag - 2), x, y)
            elif abs(t - 0.6 - 0.07 * (b - 0.5)) < 0.03 + 0.03 * fine(x, y) and fine(x + 300, y) > 0.3:
                tone = toned(red, light, x, y)
            elif b + 0.25 * fine(x, y) > 0.5 + 0.22 * t:
                tone = toned(olive, light, x, y)
            else:
                tone = toned(earth, light, x, y)
            px[x, y] = rgba(mix(tone[:3], (206, 214, 212), haze))


def under_more_sky(art, seed, more=320, beside=96):
    """`art` with `more` rows of deeper sky above it and `beside` columns more at each end, its own edge mirrored:
    the screen shows as far as LillomonWorld.BORDER past a map's edge, and climbs its `lookout` over that."""
    wide, high = art.size
    tall, d = sheet(wide + beside * 2, high + more)
    r = random.Random(seed)
    for y in range(more):
        d.line((0, y, wide + beside * 2, y), fill=rgba(mix(SKY_ZENITH, SKY_TOP, y / more)))
    for _ in range(16):
        x, y, long = r.randrange(wide + beside * 2), r.randrange(60, more - 10), r.randrange(40, 110)
        for _ in range(r.randrange(4, 8)):
            a, half = x + r.randrange(long), r.randrange(8, 20)
            d.ellipse((a - half, y - half // 3, a + half, y + half // 3), fill=rgba((208, 224, 234)))
            d.ellipse((a - half, y - half // 3 - 2, a + half - 3, y + half // 3 - 3), fill=rgba((248, 250, 246)))
    tall.alpha_composite(art, (beside, more))
    tall.alpha_composite(ImageOps.mirror(art.crop((0, 0, beside, high))), (0, more))
    tall.alpha_composite(ImageOps.mirror(art.crop((wide - beside, 0, wide, high))), (wide + beside, more))
    return tall


def countryside_view():
    """What rises beyond the cereal north of the stream: the sky, a far sierra, on the left a table hill with a flat
    top and banded scarps, lower than the pointed cone on the right, which carries a village and one tower on its
    near flank; fields in strips come down to the map, 2016 x 640. Its last 24 rows are clear."""
    wide, high = 1824, 320
    art, d = sheet(wide, high)
    r = random.Random("vista campina")
    horizon = 196
    sky(d, wide, horizon, r)
    far_hills(d, wide, horizon - 4, r)
    # the table hill: a flat top, a pale cap, scarps banded in ochre and red
    px = art.load()
    mx, top = 520, 122
    for x in range(mx - 250, mx + 251):
        away = abs(x - mx)
        lift = top if away < 112 else top + round((away - 112) ** 1.12 * 0.62)
        lift += round(1.5 * math.sin(x / 7.0)) if away >= 112 else 0
        for y in range(lift, horizon + 6):
            t = (y - top) / (horizon - top)
            light = 0.66 - 0.3 * (x - mx) / 250 + 0.1 * math.sin(x / 4.3) * (t > 0.12)
            if y - lift < 4 and away < 118:
                tone = (232, 220, 190)
            elif int(t * 9) in (2, 5):
                tone = toned([RED_EARTH[2], RED_EARTH[3], RED_EARTH[4]], light, x, y)[:3]
            else:
                tone = toned([(150, 118, 78), (190, 156, 100), (218, 190, 130), (236, 214, 160)], light, x, y)[:3]
            px[x, y] = rgba(mix(tone, (206, 214, 212), 0.22))
    for x in range(mx - 240, mx + 240, 9):
        d.ellipse((x, horizon - 1 + (x % 4), x + 5, horizon + 3 + (x % 4)), fill=rgba((92, 112, 78)))
    # a small pointed hill beside it
    d.polygon([(mx + 250, horizon + 4), (mx + 292, 164), (mx + 300, 164), (mx + 350, horizon + 4)], fill=rgba((186, 160, 116)))
    # a glider over the table hill
    gx, gy = mx + 40, 78
    d.arc((gx - 13, gy - 6, gx + 13, gy + 12), 190, 350, fill=rgba((226, 70, 60)), width=3)
    d.line((gx - 11, gy + 1, gx, gy + 15), fill=rgba((80, 80, 96)))
    d.line((gx + 11, gy + 1, gx, gy + 15), fill=rgba((80, 80, 96)))
    d.rectangle((gx - 1, gy + 14, gx + 1, gy + 17), fill=rgba((60, 60, 76)))
    # the cone, taller, with its village
    cx = 1190
    cone(art, cx, 84, horizon + 8, 270, "cerro lejos", 12, 0.16, 4)
    d = ImageDraw.Draw(art)
    v = random.Random("hita lejos")
    for _ in range(110):
        x = cx + 10 + round(v.gauss(70, 42))
        y = 160 + round((x - cx) * 0.1) + v.randrange(-9, 12)
        w, h = v.randrange(4, 10), v.randrange(3, 6)
        d.rectangle((x, y, x + w, y + h), fill=rgba(v.choice(((232, 222, 200), (220, 206, 184), (238, 230, 212)))))
        d.line((x, y - 1, x + w, y - 1), fill=rgba(v.choice(((196, 124, 96), (180, 110, 88)))))
    d.rectangle((cx + 150, 146, cx + 155, 168), fill=rgba((216, 200, 172)))
    d.line((cx + 155, 146, cx + 155, 168), fill=rgba((160, 140, 120)))
    d.polygon([(cx + 149, 146), (cx + 152, 141), (cx + 156, 146)], fill=rgba((170, 100, 84)))
    strips(d, wide, horizon + 6, high - 24, horizon, r, WHEAT)
    for x in range(wide):
        d.line((x, high - 24, x, high), fill=CLEAR)
    return under_more_sky(art, "cielo campina")


def hill_view():
    """The hill over the village, close: its slopes of olive scrub and ochre earth scored by gullies, a belt of red
    clay, and the flat crown of pale rock with the white survey pillar on it; the plain and the sky to the west of it, its summit right of the middle,
    2016 x 640. Its last 24 rows are clear."""
    wide, high = 1824, 320
    art, d = sheet(wide, high)
    r = random.Random("vista cerro")
    horizon = 232
    sky(d, wide, horizon, r, 14)
    far_hills(d, wide, horizon - 2, r)
    strips(d, wide, horizon + 6, high - 24, horizon, r, WHEAT)
    cone(art, 1152, 70, high - 24, 900, "cerro cerca", 40, 0.0, 11)
    d = ImageDraw.Draw(art)
    s = random.Random("cerro matas")
    for _ in range(300):
        y = s.randrange(110, high - 30)
        reach = 40 + (900 - 40) * ((y - 70) / (high - 94)) ** 1.45
        x = 1152 + round(s.uniform(-0.94, 0.94) * reach)
        bush(art, x, y, s.choice((2, 3, 3, 4)), s, SCRUB if s.random() < 0.7 else DRY)
    d = ImageDraw.Draw(art)
    d.rectangle((1167, 59, 1171, 70), fill=rgba((250, 250, 246)), outline=rgba((150, 150, 160)))
    d.rectangle((1165, 69, 1173, 72), fill=rgba((236, 236, 230)), outline=rgba((150, 150, 160)))
    for x in range(wide):
        d.line((x, high - 24, x, high), fill=CLEAR)
    return under_more_sky(art, "cielo cerro")


def wheat_wake():
    """Wheat pressed flat in one broad curved line that climbs from the lower right to the upper left, laid on the
    field, 288 x 128."""
    art, d = sheet(288, 128)
    r = random.Random("estela campina")
    px = art.load()

    def middle(x):
        return 20 + 92 * (x / 288) ** 1.6 + 6 * math.sin(x / 31)

    for x in range(288):
        half = 9 + 9 * x / 288 + 2 * math.sin(x / 17)
        mid = middle(x)
        for y in range(int(mid - half), int(mid + half) + 1):
            if 0 <= y < 128:
                edge = abs(y - mid) / half
                lay = (x * 3 + int((y - mid) * (2 if y < mid else -2))) % 9
                tone = (176, 128, 52) if edge > 0.84 else (242, 212, 138) if lay < 5 else (228, 190, 108)
                px[x, y] = rgba((250, 228, 168) if edge <= 0.84 and r.random() < 0.06 else tone)
    for x in range(8, 288, 14):
        mid = middle(x)
        d.line((x, mid - 6, x - 6, mid), fill=rgba((196, 150, 70)))
        d.line((x - 6, mid, x, mid + 6), fill=rgba((196, 150, 70)))
    return art


def wake_resting():
    """The wake that stays: a low strip of cereal lying parted along its middle, the stalks combed to
    both sides, chaff over it and two poppies bent with it, 88 x 30."""
    art, d = sheet(88, 30)
    r = random.Random("estela en reposo")
    px = art.load()
    for x in range(88):
        t = x / 87
        rise = 12 * math.sin(math.pi * t) ** 0.8
        top = 28 - round(rise)
        for y in range(top, 30):
            depth = (y - top) / max(1.0, 30 - top)
            fade = min(1.0, min(x, 87 - x) / 10)
            light = 0.9 - 0.5 * depth + (0.2 if (x * 2 + y * 3) % 7 == 0 else 0)
            if r.random() < fade:
                px[x, y] = toned([WHEAT[2], WHEAT[1], WHEAT[0], (252, 236, 176)], light, x, y)
        if rise > 5 and x % 2 == 0:
            lean = -3 if x < 44 else 3
            d.line((x, top + 1, x + lean, top - r.randrange(2, 6)), fill=rgba(WHEAT[1] if x % 4 else WHEAT[2]))
    d.line((16, 24, 72, 24), fill=rgba((176, 128, 52)))
    d.line((22, 26, 66, 26), fill=rgba((150, 104, 40)))
    for _ in range(14):
        x, y = r.randrange(14, 74), r.randrange(8, 18)
        d.point((x, y), fill=rgba(r.choice(((250, 232, 160), (226, 190, 100)))))
    for x, y, lean in ((30, 13, -3), (58, 12, 3)):
        d.line((x, y + 8, x + lean, y + 2), fill=rgba((84, 128, 62)))
        d.ellipse((x + lean - 2, y - 1, x + lean + 2, y + 3), fill=rgba((222, 56, 52)))
        d.point((x + lean, y + 1), fill=rgba((52, 40, 48)))
    return art


def cloth_tails():
    """Two tails of cloth standing out of a tuft of cereal, each tied in a round knot: one terracotta with a
    white knot dotted in navy, one white with navy dots and a terracotta knot, 32 x 30."""
    art, d = sheet(32, 30)
    r = random.Random("nudos de trapo")
    white, grey, navy, clay, clay_dark = (242, 239, 232), (193, 197, 197), (27, 36, 74), (223, 117, 78), (180, 83, 64)
    d.polygon([(7, 28), (9, 18), (13, 11), (16, 9), (18, 12), (15, 17), (13, 28)], fill=rgba(clay))
    d.line((12, 27, 14, 18), fill=rgba(clay_dark))
    d.line((14, 18, 17, 12), fill=rgba(clay_dark))
    d.ellipse((14, 3, 22, 11), fill=rgba(white))
    d.arc((14, 3, 22, 11), 10, 150, fill=rgba(grey))
    for x, y in ((16, 5), (19, 6), (17, 8), (20, 9)):
        d.point((x, y), fill=rgba(navy))
    d.polygon([(19, 28), (20, 21), (23, 16), (26, 17), (25, 22), (24, 28)], fill=rgba(white))
    d.line((24, 27, 25, 20), fill=rgba(grey))
    for x, y in ((21, 22), (23, 19), (22, 25)):
        d.point((x, y), fill=rgba(navy))
    d.ellipse((23, 11, 29, 17), fill=rgba(clay))
    d.arc((23, 11, 29, 17), 10, 150, fill=rgba(clay_dark))
    art = outlined(art, rgba((0, 0, 66)))
    d = ImageDraw.Draw(art)
    for x in range(1, 31, 2):
        tall = r.randrange(5, 12)
        lean = r.choice((-1, 0, 0, 1))
        d.line((x, 29, x + lean, 29 - tall), fill=rgba(r.choice(WHEAT)))
        if r.random() < 0.6:
            d.line((x + lean, 29 - tall, x + lean, 27 - tall), fill=rgba(WHEAT[2]))
    return art


def wake_alive():
    """What is seen for a moment in the cereal: the wheat heaved up in a long low swell with its crest parted,
    chaff thrown over it and three poppies riding it, 160 x 56."""
    art, d = sheet(160, 56)
    r = random.Random("estela viva")
    px = art.load()
    for x in range(160):
        t = x / 159
        rise = 26 * math.sin(math.pi * t) ** 1.6
        top = 52 - round(rise)
        for y in range(top, 56):
            depth = (y - top) / max(1.0, 56 - top)
            fade = min(1.0, min(x, 159 - x) / 26, (56 - y) / 6)
            light = 0.95 - 0.6 * depth + (0.18 if (x * 2 + y * 3) % 7 == 0 else 0)
            tone = toned([WHEAT[2], WHEAT[1], WHEAT[0], (252, 236, 176)], light, x, y)
            if r.random() < fade:
                px[x, y] = tone
        if rise > 6:
            for k in range(r.randrange(2, 6)):
                px[x, max(0, top - 1 - k)] = rgba(WHEAT[1] if (x + k) % 2 else WHEAT[2])
    for x in range(44, 118, 3):
        top = 52 - round(26 * math.sin(math.pi * x / 159) ** 1.6)
        d.line((x, top + 3, x - 3 if x < 80 else x + 3, top + 9), fill=rgba((176, 128, 52)))
    for _ in range(40):
        x, y = r.randrange(40, 120), r.randrange(4, 22)
        d.line((x, y, x + r.choice((-2, 2)), y + 3), fill=rgba(r.choice(((250, 232, 160), (226, 190, 100)))))
    for x, y in ((66, 20), (82, 17), (97, 21)):
        d.line((x, y + 2, x, y + 8), fill=rgba((84, 128, 62)))
        d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=rgba((222, 56, 52)))
        d.point((x, y), fill=rgba((52, 40, 48)))
    return art


def stream_bridge():
    """The road's bridge over the stream, laid on the ground: a deck two tiles wide between two low stone parapets,
    and its shade on the water, 128 x 128."""
    art, d = sheet(128, 128)
    d.rectangle((24, 28, 108, 106), fill=(30, 44, 60, 70))
    d.rectangle((30, 22, 97, 102), fill=rgba((132, 128, 132)))
    for y in range(26, 102, 8):
        d.line((32, y, 95, y), fill=rgba((118, 114, 120)))
    d.line((63, 22, 63, 102), fill=rgba((230, 226, 210)))
    for x in (24, 97):
        d.rectangle((x, 18, x + 6, 106), fill=rgba(GREY_HONEY[3]), outline=rgba(INK[:3]))
        for y in range(22, 104, 9):
            d.line((x + 1, y, x + 5, y), fill=rgba(GREY_HONEY[1]))
        d.line((x + 1, 19, x + 1, 105), fill=rgba(GREY_HONEY[4]))
        for y in (16, 102):
            d.rectangle((x - 1, y, x + 7, y + 6), fill=rgba(GREY_HONEY[4]), outline=rgba(INK[:3]))
    return art


def plaiter():
    """A bronze of somebody sitting on a low stool plaiting a long braid of esparto, on a stone block, 40 x 60."""
    art, d = sheet(40, 60)
    d.rectangle((6, 42, 33, 54), fill=rgba(GREY_HONEY[3]), outline=rgba(GREY_HONEY[0]))
    d.line((7, 43, 32, 43), fill=rgba(GREY_HONEY[4]))
    m = BRONZE
    d.rectangle((13, 36, 22, 42), fill=rgba(m[1]))
    d.polygon([(12, 22), (22, 20), (25, 36), (11, 38)], fill=rgba(m[2]))
    d.polygon([(18, 32), (30, 33), (30, 42), (26, 42), (25, 37), (18, 38)], fill=rgba(m[2]))
    d.ellipse((13, 10, 22, 20), fill=rgba(m[3]))
    d.rectangle((11, 9, 24, 11), fill=rgba(m[1]))
    d.line((20, 25, 28, 30), fill=rgba(m[3]), width=2)
    for i in range(7):
        d.point((29 + (i % 2), 30 + i * 2), fill=rgba(m[4]))
        d.point((30 - (i % 2), 31 + i * 2), fill=rgba(m[1]))
    d.line((13, 22, 13, 36), fill=rgba(m[4]))
    return under(outlined(art), lambda sh: sh.ellipse((3, 49, 37, 59), fill=SHADOW))


def mastiff():
    """A big tawny mastiff sitting with the end of a long red cape held in its mouth, 48 x 44."""
    art, d = sheet(48, 44)
    fur = ((232, 196, 136), (204, 160, 100), (156, 112, 72))
    d.ellipse((14, 18, 38, 38), fill=rgba(fur[1]))
    d.ellipse((17, 22, 30, 36), fill=rgba(fur[0]))
    d.rectangle((16, 30, 21, 38), fill=rgba(fur[1]))
    d.rectangle((27, 30, 32, 38), fill=rgba(fur[1]))
    d.ellipse((12, 4, 30, 21), fill=rgba(fur[1]))
    d.ellipse((10, 12, 22, 21), fill=rgba(fur[0]))
    d.polygon([(26, 5), (32, 9), (30, 17)], fill=rgba(fur[2]))
    d.polygon([(14, 5), (11, 12), (16, 9)], fill=rgba(fur[2]))
    d.point((18, 11), fill=rgba(INK[:3]))
    d.point((24, 11), fill=rgba(INK[:3]))
    d.rectangle((13, 14, 15, 15), fill=rgba((60, 44, 48)))
    d.line((34, 34, 42, 30), fill=rgba(fur[1]), width=3)
    d.rectangle((17, 21, 27, 23), fill=rgba((110, 110, 124)))
    d.point((22, 24), fill=rgba((236, 206, 96)))
    d.polygon([(11, 17), (1, 22), (0, 36), (8, 38), (12, 21)], fill=rgba((204, 58, 56)))
    d.line((2, 24, 2, 35), fill=rgba((36, 52, 104)))
    d.point((6, 30), fill=rgba((250, 212, 70)))
    return under(outlined(art), lambda sh: sh.ellipse((6, 34, 44, 43), fill=SHADOW))


# ---------------------------------------------------------------- hita

def cave_door():
    """A dwelling dug into the hill: the cut bank of red clay with a patch of pale rubble walling round one low
    round-headed door ringed in brick, 96 x 84."""
    art, d = sheet(96, 84)
    foot = 78
    px = art.load()
    r = random.Random("bodego")
    flute = [r.uniform(-0.1, 0.1) for _ in range(96)]
    for x in range(96):
        top = 8 + round(3 * math.sin(x / 9.0) + 2 * math.sin(x / 3.7))
        for y in range(top, foot + 1):
            light = 0.62 + flute[x] + 0.12 * math.sin(x / 2.6) - 0.2 * (y - top < 3) + 0.12 * (y - top) / 70
            px[x, y] = toned([RED_EARTH[1], RED_EARTH[2], RED_EARTH[3], RED_EARTH[4]], light, x, y)
    rubble(art, (24, 30, 72, foot), "bodego wall", ramp5((240, 232, 214), (140, 126, 112)), 0.72)
    px = art.load()
    w = random.Random("bodego edge")
    for y in range(30, foot + 1):
        for x in list(range(24, 30)) + list(range(66, 73)):
            if w.random() < 0.45 or (y < 36 and w.random() < 0.7):
                light = 0.62 + flute[x] + 0.12 * math.sin(x / 2.6)
                px[x, y] = toned([RED_EARTH[1], RED_EARTH[2], RED_EARTH[3], RED_EARTH[4]], light, x, y)
    d = ImageDraw.Draw(art)
    d.pieslice((35, 38, 61, 64), 180, 360, fill=rgba(BRICK[2]))
    d.rectangle((35, 51, 61, foot), fill=rgba(BRICK[2]))
    for a in range(0, 13):
        d.point((36 + a * 2, 51 - round(12 * math.sin(math.pi * a / 12))), fill=rgba(BRICK[0]))
    d.pieslice((39, 42, 57, 60), 180, 360, fill=rgba(PLANK[1]))
    d.rectangle((39, 51, 57, foot), fill=rgba(PLANK[1]))
    for x in range(42, 57, 4):
        d.line((x, 45, x, foot), fill=rgba(PLANK[2]))
    d.rectangle((46, 56, 50, 60), fill=rgba((40, 30, 40)))
    d.point((54, 66), fill=rgba((226, 196, 110)))
    for x in (8, 18, 80, 88):
        bush(art, x, foot - 1, 3, r, SCRUB)
    art = outlined(art, rgba(mix(RED_EARTH[0], INK[:3], 0.5)))
    return art


def town_hall():
    """The town hall on the upper square: two floors of ochre render under a tiled roof, three iron balconies, a
    plain door, and on the roof a small brick turret with a clock and a bell in an iron frame over it, 96 x 140."""
    art, d = sheet(96, 140)
    foot = 134
    render(art, (6, 62, 89, foot), OCHRE, "ayuntamiento hita")
    roof(art, 6, 89, 46, 62, 4, 3, 4)
    d = ImageDraw.Draw(art)
    bricks(art, (36, 22, 59, 50), BRICK3, "reloj hita", 3, 7)
    d = ImageDraw.Draw(art)
    d.rectangle((34, 20, 61, 22), fill=rgba(TILE[2]), outline=rgba(TILE[0]))
    clock(d, 48, 35, 8)
    for x in (40, 55):
        d.line((x, 20, x, 8), fill=rgba(IRON))
    d.arc((40, 2, 55, 16), 180, 360, fill=rgba(IRON))
    bell(d, 48, 9, 4)
    d.line((48, 2, 48, 0), fill=rgba(IRON))
    band(d, 6, 89, 96, OCHRE, 2)
    for x in (14, 40, 66):
        d.rectangle((x, 70, x + 15, 92), fill=rgba(OCHRE[4]), outline=rgba(OCHRE[1]))
        d.rectangle((x + 3, 72, x + 12, 92), fill=rgba(GLASS[0]))
        d.rectangle((x + 3, 82, x + 12, 92), fill=rgba(GLASS[1]))
        d.line((x + 7, 72, x + 7, 92), fill=rgba(PLANK[1]))
        balcony(d, x - 2, x + 17, 86)
    plinth(d, 6, 89, foot, 8, GREY_HONEY)
    for x in (16, 70):
        d.rectangle((x, 108, x + 9, 118), fill=rgba(GLASS[0]), outline=rgba(OCHRE[1]))
        for i in range(x + 2, x + 9, 2):
            d.line((i, 108, i, 118), fill=rgba(IRON))
    plank_door(d, 48, 106, foot, 8)
    return grounded(art, foot, 6)


def book_house():
    """The house where the book is kept: two tall floors of red brick banded in pale stone, a deep wooden eave on
    brackets, barred windows with plain cloths hung from two of them, a blank long banner and a wide doorway,
    160 x 140."""
    art, d = sheet(160, 140)
    foot = 134
    bricks(art, (6, 34, 153, foot), BRICK3, "casa museo", 3, 8)
    roof(art, 6, 153, 18, 30, 6, 4, 4)
    d = ImageDraw.Draw(art)
    d.rectangle((4, 30, 155, 34), fill=rgba(PLANK[1]))
    for x in range(8, 154, 8):
        d.rectangle((x, 34, x + 2, 38), fill=rgba(PLANK[2]))
    d.line((6, 39, 153, 39), fill=(48, 34, 52, 90))
    for y in (62, 96):
        d.rectangle((6, y, 153, y + 3), fill=rgba(CREAM[3]))
        d.line((6, y + 4, 153, y + 4), fill=rgba(BRICK[0]))
    for i, x in enumerate((34, 62, 104, 132)):
        d.rectangle((x - 2, 42, x + 12, 60), fill=rgba(CREAM[3]))
        d.rectangle((x, 44, x + 10, 60), fill=rgba((46, 38, 52)))
        for k in range(x + 2, x + 10, 3):
            d.line((k, 44, k, 60), fill=rgba(IRON))
        if i in (0, 2):
            d.line((x - 4, 58, x + 14, 54), fill=rgba(PLANK[2]))
            tone = ((140, 84, 168), (236, 206, 96)) if i == 0 else ((84, 150, 110), (232, 120, 150))
            d.polygon([(x - 2, 59), (x + 12, 56), (x + 12, 78), (x + 5, 84), (x - 2, 78)], fill=rgba(tone[0]), outline=rgba(INK[:3]))
            d.line((x - 1, 68, x + 11, 66), fill=rgba(tone[1]), width=2)
    d.rectangle((12, 40, 24, 92), fill=rgba((244, 240, 230)), outline=rgba(INK[:3]))
    d.polygon([(15, 52), (21, 52), (21, 60), (18, 63), (15, 60)], fill=rgba((150, 70, 66)))
    for x in (34, 126):
        d.rectangle((x, 108, x + 12, 122), fill=rgba((46, 38, 52)), outline=rgba(CREAM[2]))
        for k in range(x + 2, x + 12, 3):
            d.line((k, 108, k, 122), fill=rgba(IRON))
    d.rectangle((66, 100, 94, foot), fill=rgba(CREAM[3]))
    d.rectangle((69, 103, 91, foot), fill=rgba((52, 40, 48)))
    for x in range(71, 91, 3):
        d.line((x, 104, x, foot - 1), fill=rgba(IRON))
    d.rectangle((6, foot - 5, 65, foot), fill=rgba(mix(BRICK[1], (60, 40, 44), 0.3)))
    d.rectangle((95, foot - 5, 153, foot), fill=rgba(mix(BRICK[1], (60, 40, 44), 0.3)))
    return grounded(art, foot, 6)


def roofless_church():
    """What stands of the church without a roof: low ragged walls of rubble coursed with brick, a small round
    window, and one great round arch of brick standing free with the sky through it, 160 x 108."""
    art, d = sheet(160, 108)
    foot = 102
    stone = ramp5((232, 216, 186), (124, 106, 92))
    rubble(art, (6, 52, 153, foot), "san pedro", stone, 0.66)
    for y in (64, 82):
        bricks(art, (6, y, 153, y + 3), BRICK3, "san pedro %d" % y, 2, 6)
    rubble(art, (112, 22, 153, 60), "san pedro alto", stone, 0.72)
    px = art.load()
    r = random.Random("san pedro top")
    cut = 6
    for x in range(6, 154):
        if x % 4 == 0:
            cut = max(0, min(16, cut + r.choice((-4, -2, 0, 2, 4))))
        base = 22 if x >= 112 else 52
        for y in range(base, base + cut + (max(0, 126 - x) if x >= 112 else 0)):
            px[x, y] = CLEAR
    # the great arch: a ring of brick on two piers, clear within
    cx, cy, ro, ri = 66, 52, 46, 37
    for y in range(4, foot + 1):
        for x in range(cx - ro, cx + ro + 1):
            far = math.hypot(x - cx, y - cy) if y < cy else abs(x - cx)
            if ri < far <= ro:
                if y < cy:
                    turn = int(math.atan2(cy - y, x - cx) * 14)
                    px[x, y] = rgba(BRICK[3] if turn % 2 else BRICK[2])
                    if far > ro - 1.5:
                        px[x, y] = rgba(BRICK[4])
                elif y < 64:
                    px[x, y] = rgba(BRICK[3] if (y // 3) % 2 else BRICK[2])
            elif far <= ri and y < 86:
                px[x, y] = CLEAR
    d = ImageDraw.Draw(art)
    d.ellipse((124, 62, 138, 76), fill=rgba(BRICK[2]))
    d.ellipse((127, 65, 135, 73), fill=CLEAR)
    d.pieslice((138, 78, 150, 92), 180, 360, fill=rgba(BRICK[2]))
    d.rectangle((140, 84, 148, foot), fill=rgba(PLANK[2]))
    d.rectangle((34, 86, 98, 90), fill=rgba(stone[4]))
    d.line((34, 91, 98, 91), fill=rgba(stone[1]))
    art = outlined(art)
    for x in (20, 108, 146):
        bush(art, x, 51 if x < 112 else 26, 3, r, SCRUB)
    return under(art, lambda sh: sh.rectangle((6, foot - 2, 159, 107), fill=SHADOW))


def tower_church():
    """The church with the tower: at its left a square tower of pale stone with a round medallion, a belfry of round
    openings and a low tiled cap; to its right the long nave under a tiled roof, with a round-arched stone doorway,
    224 x 140."""
    art, d = sheet(224, 140)
    foot = 134
    stone = ramp5((240, 226, 196), (130, 112, 96))
    rubble(art, (56, 76, 217, foot), "san juan nave", stone, 0.66)
    roof(art, 56, 217, 56, 76, 8, 3, 6)
    rubble(art, (8, 18, 58, foot), "san juan torre", stone, 0.74)
    tiles(art, [(22, 4), (44, 4), (62, 18), (4, 18)], 2)
    d = ImageDraw.Draw(art)
    d.line((4, 19, 62, 19), fill=rgba(mix(TILE[0], INK[:3], 0.4)))
    d.line((33, 4, 33, 0), fill=rgba(IRON))
    d.line((31, 1, 35, 1), fill=rgba(IRON))
    band(d, 8, 58, 54, stone, 3)
    band(d, 8, 58, 24, stone, 2)
    for x in (16, 36):
        d.rectangle((x, 34, x + 13, 50), fill=rgba((46, 38, 52)))
        d.pieslice((x, 27, x + 13, 41), 180, 360, fill=rgba((46, 38, 52)))
        bell(d, x + 6, 36, 4)
    d.ellipse((26, 66, 40, 80), fill=rgba(stone[4]), outline=rgba(stone[0]))
    d.ellipse((30, 70, 36, 76), fill=rgba(stone[2]))
    d.rectangle((30, 96, 36, 108), fill=rgba((46, 38, 52)))
    d.line((58, 22, 58, foot), fill=rgba(stone[1]))
    for x in (76, 150, 190):
        d.rectangle((x, 88, x + 6, 102), fill=rgba((46, 38, 52)))
        d.pieslice((x, 84, x + 6, 92), 180, 360, fill=rgba((46, 38, 52)))
        d.line((x - 1, 103, x + 7, 103), fill=rgba(stone[4]))
    d.rectangle((168, 76, 176, foot), fill=rgba(stone[3]), outline=rgba(stone[1]))
    d.rectangle((96, 92, 128, foot), fill=rgba(stone[4]))
    d.pieslice((96, 78, 128, 108), 180, 360, fill=rgba(stone[4]))
    d.arc((96, 78, 128, 108), 180, 360, fill=rgba(stone[1]))
    plank_door(d, 112, 102, foot, 10, True)
    plinth(d, 8, 217, foot, 5, stone)
    return grounded(art, foot, 8)


def arcaded_house():
    """The house on the square's arcade: a cream upper floor under a tiled roof, carried on a dark timber beam over
    two stone columns with carved capitals and a wooden post, its ground floor back in the shade, geraniums on the
    sills, 128 x 108."""
    art, d = sheet(128, 108)
    foot = 102
    render(art, (6, 36, 121, 68), CREAM, "soportal")
    roof(art, 6, 121, 10, 36, 7)
    d = ImageDraw.Draw(art)
    d.rectangle((6, 68, 121, foot), fill=rgba((70, 56, 62)))
    d.rectangle((10, 74, 117, foot), fill=rgba(mix(CREAM[1], (60, 50, 60), 0.45)))
    plank_door(d, 80, 80, foot, 7)
    d.rectangle((28, 82, 38, 92), fill=rgba((40, 34, 46)))
    d.rectangle((4, 66, 123, 72), fill=rgba(PLANK[2]), outline=rgba(INK[:3]))
    d.line((5, 67, 122, 67), fill=rgba(PLANK[1]))
    for x in (22, 58):
        d.rectangle((x - 3, 78, x + 3, foot - 4), fill=rgba(GREY_HONEY[3]))
        d.line((x - 3, 78, x - 3, foot - 4), fill=rgba(GREY_HONEY[4]))
        d.line((x + 3, 78, x + 3, foot - 4), fill=rgba(GREY_HONEY[1]))
        d.polygon([(x - 6, 72), (x + 6, 72), (x + 4, 78), (x - 4, 78)], fill=rgba(GREY_HONEY[4]), outline=rgba(GREY_HONEY[1]))
        d.rectangle((x - 5, foot - 4, x + 5, foot), fill=rgba(GREY_HONEY[2]), outline=rgba(GREY_HONEY[0]))
    d.rectangle((102, 72, 105, foot), fill=rgba(PLANK[1]), outline=rgba(PLANK[2]))
    d.rectangle((99, foot - 3, 108, foot), fill=rgba(GREY_HONEY[2]))
    for x in (20, 50, 80, 104):
        shuttered(d, x, 44, 9, 13, PLANK, True)
    return grounded(art, foot, 6)


def wall_piece(wide, seed):
    """A stretch of the town wall of honey rubble, rough along its top, with thin courses of flat stone."""
    art, d = sheet(wide, 100)
    foot = 94
    rubble(art, (0, 22, wide - 1, foot), seed, HONEY, 0.68)
    px = art.load()
    r = random.Random(seed + " top")
    cut = 3
    for x in range(wide):
        if x % 5 == 0:
            cut = max(0, min(8, cut + r.choice((-2, -1, 0, 1, 2))))
        for y in range(22, 22 + cut):
            px[x, y] = CLEAR
    d = ImageDraw.Draw(art)
    d.rectangle((0, foot - 8, wide - 1, foot), fill=(60, 44, 52, 50))
    art = outlined(art)
    return under(art, lambda sh: sh.rectangle((0, foot - 2, wide - 1, 99), fill=SHADOW))


def wall_four():
    return wall_piece(128, "muralla hita 4")


def wall_two():
    return wall_piece(64, "muralla hita 2")


def gate():
    """The gate of the wall: a tall block of honey stone with one pointed arch through it, a blank shield over the
    arch, and above it a gallery on a row of brackets between two round turrets that hang from the wall on ringed
    cones, all crowned by merlons with pointed caps, 128 x 168."""
    art, d = sheet(128, 168)
    foot = 162
    rubble(art, (4, 40, 123, foot), "puerta hita", HONEY, 0.66)
    d = ImageDraw.Draw(art)
    stone = HONEY
    d.rectangle((28, 56, 99, foot), fill=rgba(stone[3]))
    for y in range(60, foot, 8):
        d.line((28, y, 99, y), fill=rgba(stone[2]))
        for x in range(32 + (y // 8 % 2) * 6, 99, 13):
            d.line((x, y, x, min(foot, y + 8)), fill=rgba(stone[2]))
    px = art.load()
    cx = 64
    for y in range(84, foot + 1):
        for x in range(30, 99):
            if y >= 122:
                far = abs(x - cx)
            else:
                # two arcs that meet in a point
                far = max(math.hypot(x - (cx - 10), y - 122), math.hypot(x - (cx + 10), y - 122)) - 10
            if far <= 27:
                px[x, y] = CLEAR
            elif far <= 31:
                px[x, y] = rgba(stone[4] if (x + y) % 6 else stone[2])
    d = ImageDraw.Draw(art)
    d.polygon([(58, 64), (70, 64), (70, 72), (64, 78), (58, 72)], fill=rgba(stone[4]), outline=rgba(stone[1]))
    # the gallery between the turrets, on its brackets
    d.rectangle((14, 22, 113, 52), fill=rgba(stone[3]))
    for y in range(26, 52, 7):
        d.line((14, y, 113, y), fill=rgba(stone[2]))
    d.line((14, 22, 113, 22), fill=rgba(stone[4]))
    for x in range(40, 90, 9):
        d.polygon([(x, 52), (x + 6, 52), (x + 5, 60), (x + 1, 60)], fill=rgba(stone[2]), outline=rgba(stone[0]))
        d.rectangle((x + 7, 52, x + 8, 57), fill=rgba((52, 40, 50)))
    for x in range(14, 112, 11):
        d.rectangle((x, 12, x + 6, 22), fill=rgba(stone[3]), outline=rgba(stone[1]))
        d.polygon([(x - 1, 12), (x + 3, 7), (x + 7, 12)], fill=rgba(stone[4]), outline=rgba(stone[1]))
    for tx in (24, 104):
        for y in range(20, 70):
            for x in range(tx - 13, tx + 14):
                light = 0.8 - 0.5 * (x - tx + 13) / 26
                px[x, y] = toned(stone, light - 0.08 * (y % 8 == 0), x, y)
        for i, y in enumerate(range(70, 94, 4)):
            half = 13 - i * 2 - 1
            d.rectangle((tx - half, y, tx + half, y + 3), fill=rgba(stone[3 - (i % 2)]), outline=rgba(stone[1]))
        d.polygon([(tx - 3, 94), (tx + 3, 94), (tx, 99)], fill=rgba(stone[2]), outline=rgba(stone[0]))
        d.rectangle((tx - 14, 18, tx + 14, 21), fill=rgba(stone[4]), outline=rgba(stone[1]))
        for x in range(tx - 13, tx + 12, 9):
            d.rectangle((x, 8, x + 6, 18), fill=rgba(stone[3]), outline=rgba(stone[1]))
            d.polygon([(x - 1, 8), (x + 3, 3), (x + 7, 8)], fill=rgba(stone[4]), outline=rgba(stone[1]))
        d.rectangle((tx - 1, 38, tx + 1, 48), fill=rgba((52, 40, 50)))
    art = outlined(art)
    return under(art, lambda sh: (sh.rectangle((4, foot - 2, 43, 167), fill=SHADOW), sh.rectangle((86, foot - 2, 127, 167), fill=SHADOW)))


def lists_steps():
    """The north side of the lists: the town wall of honey rubble along the top, and under it five long steps of
    grey stone for those who watch, with a small stone arch at the head of the stair at its west end and plain
    pennants on poles along the wall, 480 x 140."""
    art, d = sheet(480, 140)
    foot = 134
    rubble(art, (0, 26, 479, 74), "muralla palenque", HONEY, 0.66)
    px = art.load()
    r = random.Random("muralla palenque top")
    cut = 3
    for x in range(480):
        if x % 5 == 0:
            cut = max(0, min(9, cut + r.choice((-2, -1, 0, 1, 2))))
        for y in range(26, 26 + cut):
            px[x, y] = CLEAR
    d = ImageDraw.Draw(art)
    for i in range(5):
        y = 74 + i * 12
        d.rectangle((0, y, 479, y + 6), fill=rgba(GREY_HONEY[4 if i % 2 else 3]))
        d.rectangle((0, y + 7, 479, y + 11), fill=rgba(GREY_HONEY[2]))
        d.line((0, y + 11, 479, y + 11), fill=rgba(GREY_HONEY[0]))
        for x in range((i * 13) % 29, 480, 29):
            d.line((x, y, x, y + 6), fill=rgba(GREY_HONEY[2]))
            d.line((x + 11, y + 7, x + 11, y + 11), fill=rgba(GREY_HONEY[1]))
    # the stair up through the steps and the arch at its head
    d.rectangle((40, 74, 63, foot), fill=rgba(GREY_HONEY[2]))
    for y in range(76, foot, 5):
        d.line((40, y, 63, y), fill=rgba(GREY_HONEY[4]))
        d.line((40, y + 1, 63, y + 1), fill=rgba(GREY_HONEY[0]))
    d.rectangle((34, 40, 69, 74), fill=rgba(HONEY[3]), outline=rgba(HONEY[0]))
    d.rectangle((32, 36, 71, 40), fill=rgba(HONEY[4]), outline=rgba(HONEY[1]))
    d.pieslice((42, 48, 61, 68), 180, 360, fill=rgba((52, 40, 50)))
    d.rectangle((42, 58, 61, 74), fill=rgba((52, 40, 50)))
    for i, x in enumerate(range(100, 470, 56)):
        tone = ((204, 70, 60), (236, 196, 84), (70, 120, 180), (120, 160, 90), (150, 90, 160), (232, 130, 60), (240, 236, 224), (60, 140, 140))[i % 8]
        d.line((x, 4, x, 34), fill=rgba(PLANK[2]))
        d.polygon([(x + 1, 5), (x + 17, 10), (x + 1, 16)], fill=rgba(tone), outline=rgba(INK[:3]))
    art = outlined(art)
    return under(art, lambda sh: sh.rectangle((0, foot - 2, 479, 139), fill=SHADOW))


def lists_barrier():
    """The barrier of the lists: sixteen pieces, a black post and oxblood planks toward each neighbour (left 1,
    right 2, up 4, down 8), 512 x 32."""
    art, d = sheet(512, 32)
    for mask in range(16):
        x0 = mask * 32
        if mask & 1:
            d.rectangle((x0, 12, x0 + 15, 24), fill=rgba(OXBLOOD[1]))
            d.line((x0, 12, x0 + 15, 12), fill=rgba(OXBLOOD[0]))
            d.line((x0, 18, x0 + 15, 18), fill=rgba(OXBLOOD[2]))
            d.line((x0, 24, x0 + 15, 24), fill=rgba(INK[:3]))
            d.line((x0, 8, x0 + 15, 8), fill=rgba((120, 120, 132)))
        if mask & 2:
            d.rectangle((x0 + 16, 12, x0 + 31, 24), fill=rgba(OXBLOOD[1]))
            d.line((x0 + 16, 12, x0 + 31, 12), fill=rgba(OXBLOOD[0]))
            d.line((x0 + 16, 18, x0 + 31, 18), fill=rgba(OXBLOOD[2]))
            d.line((x0 + 16, 24, x0 + 31, 24), fill=rgba(INK[:3]))
            d.line((x0 + 16, 8, x0 + 31, 8), fill=rgba((120, 120, 132)))
        if mask & 4:
            d.rectangle((x0 + 11, 0, x0 + 20, 14), fill=rgba(OXBLOOD[1]), outline=rgba(OXBLOOD[2]))
            d.line((x0 + 12, 0, x0 + 12, 14), fill=rgba(OXBLOOD[0]))
        if mask & 8:
            d.rectangle((x0 + 11, 18, x0 + 20, 31), fill=rgba(OXBLOOD[1]), outline=rgba(OXBLOOD[2]))
            d.line((x0 + 12, 18, x0 + 12, 31), fill=rgba(OXBLOOD[0]))
        d.rectangle((x0 + 13, 5, x0 + 18, 27), fill=rgba((40, 38, 48)), outline=rgba(INK[:3]))
        d.line((x0 + 14, 6, x0 + 14, 26), fill=rgba((84, 82, 96)))
        d.rectangle((x0 + 12, 27, x0 + 19, 29), fill=(40, 44, 40, 90))
    return art


def tilt():
    """One tile of the barrier down the middle of the sand, which two riders keep between them: a low rail of
    oxblood planks with a white band, 32 x 32."""
    art, d = sheet(32, 32)
    d.rectangle((0, 25, 31, 28), fill=(40, 44, 40, 80))
    d.rectangle((0, 12, 31, 24), fill=rgba(OXBLOOD[1]))
    d.rectangle((0, 15, 31, 18), fill=rgba((244, 238, 224)))
    d.line((0, 12, 31, 12), fill=rgba(OXBLOOD[0]))
    d.line((0, 24, 31, 24), fill=rgba(INK[:3]))
    d.line((0, 11, 31, 11), fill=rgba(INK[:3]))
    for x in (4, 20):
        d.rectangle((x, 8, x + 3, 26), fill=rgba((40, 38, 48)))
    return art


def wall_side():
    """One tile of the town wall seen along its length: honey rubble with its top, 32 x 64."""
    art, d = sheet(32, 64)
    rubble(art, (4, 6, 27, 58), "muralla lado", HONEY, 0.66)
    d = ImageDraw.Draw(art)
    d.rectangle((4, 6, 27, 16), fill=rgba(HONEY[4]))
    speckle(art, (4, 6, 27, 16), [HONEY[3]], 0.2, "muralla lado top")
    d.line((4, 17, 27, 17), fill=rgba(HONEY[1]))
    d.line((4, 6, 4, 58), fill=rgba(INK[:3]))
    d.line((27, 6, 27, 58), fill=rgba(INK[:3]))
    d.line((4, 58, 27, 58), fill=rgba(INK[:3]))
    return under(art, lambda sh: sh.rectangle((27, 20, 31, 61), fill=SHADOW))


def parapet():
    """One tile of the chest-high rubble wall that holds the upper square, 32 x 36."""
    art, d = sheet(32, 36)
    rubble(art, (0, 8, 31, 31), "parapeto", GREY_HONEY, 0.62)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 5, 31, 10), fill=rgba(GREY_HONEY[4]))
    for x in range(3, 32, 7):
        d.line((x, 6, x, 9), fill=rgba(GREY_HONEY[2]))
    d.line((0, 4, 31, 4), fill=rgba(INK[:3]))
    d.line((0, 11, 31, 11), fill=rgba(GREY_HONEY[1]))
    d.line((0, 31, 31, 31), fill=rgba(INK[:3]))
    return under(art, lambda sh: sh.rectangle((0, 31, 31, 35), fill=SHADOW))


def trough():
    """A long stone trough with a spout post at one end, 44 x 34."""
    art, d = sheet(44, 34)
    d.rectangle((4, 16, 39, 28), fill=rgba(GREY_HONEY[3]), outline=rgba(GREY_HONEY[0]))
    d.rectangle((7, 18, 36, 22), fill=rgba((104, 160, 190)))
    d.line((8, 19, 30, 19), fill=rgba((196, 224, 232)))
    d.rectangle((4, 2, 11, 16), fill=rgba(GREY_HONEY[4]), outline=rgba(GREY_HONEY[0]))
    d.line((11, 9, 15, 9), fill=rgba(IRON))
    d.line((15, 10, 15, 17), fill=rgba((150, 200, 226)))
    return under(outlined(art), lambda sh: sh.ellipse((2, 24, 42, 33), fill=SHADOW))


def pillory():
    """A plain stone column on a square base of three steps, 44 x 88."""
    art, d = sheet(44, 88)
    for i, (half, y) in enumerate(((20, 74), (15, 66), (10, 58))):
        d.rectangle((22 - half, y, 22 + half, y + 8), fill=rgba(GREY_HONEY[3 if i % 2 else 4]), outline=rgba(GREY_HONEY[0]))
        d.line((22 - half + 1, y + 7, 22 + half - 1, y + 7), fill=rgba(GREY_HONEY[2]))
    for y in range(8, 58):
        for x in range(17, 28):
            art.putpixel((x, y), toned(GREY_HONEY, 0.85 - 0.5 * (x - 17) / 10 - 0.1 * (y % 13 == 0), x, y))
    d.rectangle((15, 4, 29, 8), fill=rgba(GREY_HONEY[4]), outline=rgba(GREY_HONEY[1]))
    d.rectangle((15, 54, 29, 58), fill=rgba(GREY_HONEY[3]), outline=rgba(GREY_HONEY[1]))
    return under(outlined(art), lambda sh: sh.ellipse((0, 76, 43, 87), fill=SHADOW))


def warrior():
    """A white stone warrior standing on a brick plinth, in a pointed helmet, a round shield on one arm and a long
    wooden lance in the other hand, 44 x 96."""
    art, d = sheet(44, 96)
    bricks(art, (8, 66, 35, 88), BRICK3, "guerrero", 3, 7)
    d = ImageDraw.Draw(art)
    d.rectangle((6, 63, 37, 66), fill=rgba(GREY_HONEY[4]), outline=rgba(GREY_HONEY[1]))
    m = WHITE
    d.rectangle((16, 46, 20, 63), fill=rgba(m[3]))
    d.rectangle((23, 46, 27, 63), fill=rgba(m[2]))
    d.polygon([(14, 28), (29, 28), (30, 48), (13, 48)], fill=rgba(m[3]))
    d.line((14, 28, 13, 48), fill=rgba(m[4]))
    d.rectangle((26, 30, 29, 47), fill=rgba(m[1]))
    d.ellipse((16, 16, 27, 28), fill=rgba(m[4]))
    d.polygon([(15, 19), (21, 5), (28, 19)], fill=rgba(m[3]), outline=rgba(m[1]))
    d.line((21, 19, 21, 24), fill=rgba(m[1]))
    d.ellipse((5, 32, 18, 46), fill=rgba(m[3]), outline=rgba(m[1]))
    d.point((11, 39), fill=rgba(m[1]))
    d.line((34, 2, 34, 63), fill=rgba(PLANK[1]), width=2)
    d.polygon([(33, 2), (35, 2), (34, -3)], fill=rgba(PLANK[2]))
    d.rectangle((30, 36, 35, 40), fill=rgba(m[4]))
    return under(outlined(art), lambda sh: sh.ellipse((3, 82, 41, 95), fill=SHADOW))


def quintain():
    """A dummy on a post that turns: a painted wooden shield on one arm and a sandbag hung from the other, a pot
    on its head, 52 x 76."""
    art, d = sheet(52, 76)
    d.rectangle((24, 22, 27, 68), fill=rgba(PLANK[1]), outline=rgba(PLANK[2]))
    d.polygon([(16, 68), (35, 68), (38, 71), (13, 71)], fill=rgba(PLANK[2]))
    d.rectangle((6, 24, 45, 27), fill=rgba(PLANK[0]), outline=rgba(PLANK[2]))
    d.ellipse((20, 8, 31, 20), fill=rgba((232, 214, 170)))
    d.rectangle((19, 6, 32, 12), fill=rgba((120, 120, 132)), outline=rgba(IRON))
    d.line((32, 9, 37, 9), fill=rgba(IRON), width=2)
    d.point((23, 15), fill=rgba(INK[:3]))
    d.point((28, 15), fill=rgba(INK[:3]))
    d.line((23, 18, 28, 18), fill=rgba(INK[:3]))
    d.ellipse((1, 20, 17, 38), fill=rgba(OXBLOOD[1]), outline=rgba(INK[:3]))
    d.ellipse((6, 25, 12, 33), fill=rgba((244, 238, 224)))
    d.line((43, 27, 43, 38), fill=rgba((150, 130, 100)))
    d.ellipse((38, 38, 48, 52), fill=rgba((206, 180, 130)), outline=rgba((120, 96, 70)))
    d.line((40, 41, 46, 41), fill=rgba((120, 96, 70)))
    return under(outlined(art), lambda sh: sh.ellipse((8, 66, 44, 75), fill=SHADOW))


def straw_bales():
    """Three straw bales tied with twine, two on the ground and one across them, 32 x 40."""
    art, d = sheet(32, 40)
    r = random.Random("pacas")
    for x0, y0, x1, y1 in ((1, 22, 15, 36), (16, 22, 30, 36), (7, 7, 24, 21)):
        d.rectangle((x0, y0, x1, y1), fill=rgba(WHEAT[1]))
        d.rectangle((x0, y0, x1, y0 + 2), fill=rgba(WHEAT[0]))
        d.rectangle((x0, y1 - 2, x1, y1), fill=rgba(WHEAT[2]))
        for _ in range(26):
            x, y = r.randrange(x0 + 1, x1), r.randrange(y0 + 3, y1 - 2)
            d.line((x, y, x + r.choice((1, 2)), y), fill=rgba(r.choice((WHEAT[0], WHEAT[2]))))
        for x in (x0 + 4, x1 - 4):
            d.line((x, y0, x, y1), fill=rgba((150, 104, 52)))
    return under(outlined(art), lambda sh: sh.ellipse((1, 32, 31, 39), fill=SHADOW))


def dark_back_room():
    """The dark of a room nobody has lit, one tile of it, with two round shapes that catch what light there is, 32 x 32."""
    art, d = sheet(32, 32)
    r = random.Random("fondo oscuro")
    d.rounded_rectangle((0, 0, 31, 31), 5, fill=rgba((28, 22, 38)), outline=rgba((43, 35, 64)))
    for _ in range(14):
        x, y = r.randrange(3, 28), r.randrange(3, 28)
        d.point((x, y), fill=rgba((43, 35, 64)))
    for x in (9, 19):
        d.ellipse((x, 11, x + 4, 15), fill=rgba((248, 246, 234)))
        d.point((x + 3, 13), fill=rgba((43, 35, 64)))
    return art


def lectern():
    """A wooden reading stand with a big book open on it, 32 x 56."""
    art, d = sheet(32, 56)
    d.rectangle((14, 26, 17, 48), fill=rgba(PLANK[1]))
    d.polygon([(8, 48), (23, 48), (26, 52), (5, 52)], fill=rgba(PLANK[2]))
    d.polygon([(3, 24), (28, 24), (30, 30), (1, 30)], fill=rgba(PLANK[0]), outline=rgba(PLANK[2]))
    d.polygon([(4, 12), (15, 15), (15, 26), (4, 23)], fill=rgba((250, 244, 224)), outline=rgba((150, 130, 100)))
    d.polygon([(27, 12), (16, 15), (16, 26), (27, 23)], fill=rgba((240, 232, 208)), outline=rgba((150, 130, 100)))
    for y in range(16, 23, 2):
        d.line((6, y, 13, y + 1), fill=rgba((120, 104, 96)))
        d.line((18, y + 1, 25, y), fill=rgba((120, 104, 96)))
    d.rectangle((6, 14, 8, 17), fill=rgba((204, 60, 56)))
    d.line((15, 15, 15, 30), fill=rgba((150, 60, 60)))
    return under(outlined(art), lambda sh: sh.ellipse((3, 48, 29, 55), fill=SHADOW))


def red_bank():
    """The cut bank of the hill in red clay: the sheet of faces that `carcava` lays."""
    return carcava(RED_EARTH, "talud rojo", (), (23, 43))


PICTURES = {
    "vista_campina": (BUILDINGS, countryside_view), "vista_cerro": (BUILDINGS, hill_view),
    "sopetran_7": (BUILDINGS, monastery), "iglesia_tortola_5": (BUILDINGS, gable_church),
    "casa_hita_4": (BUILDINGS, village_house), "casa_ladrillo_4": (BUILDINGS, village_house_brick),
    "estela_campina": (BUILDINGS, wheat_wake), "puente_badiel": (BUILDINGS, stream_bridge),
    "estela_viva": (OBJECTS, wake_alive), "estela_reposo": (OBJECTS, wake_resting), "nudos_trapo": (OBJECTS, cloth_tails), "espartero": (OBJECTS, plaiter), "mastin_capa": (OBJECTS, mastiff),
    "bodego_3": (BUILDINGS, cave_door), "ayuntamiento_hita_3": (BUILDINGS, town_hall), "casa_museo_5": (BUILDINGS, book_house),
    "san_pedro_5": (BUILDINGS, roofless_church), "san_juan_7": (BUILDINGS, tower_church), "casa_soportal_4": (BUILDINGS, arcaded_house),
    "muralla_hita_4": (BUILDINGS, wall_four), "muralla_hita_2": (BUILDINGS, wall_two), "puerta_hita": (BUILDINGS, gate),
    "gradas_palenque_15": (BUILDINGS, lists_steps), "valla_palenque": (OBJECTS, lists_barrier), "tela_justa": (OBJECTS, tilt),
    "muralla_lado": (OBJECTS, wall_side), "parapeto": (OBJECTS, parapet), "pilon": (OBJECTS, trough), "picota": (OBJECTS, pillory),
    "guerrero": (OBJECTS, warrior), "estafermo": (OBJECTS, quintain), "atril_libro": (OBJECTS, lectern), "talud_rojo": (OBJECTS, red_bank),
    "pacas": (OBJECTS, straw_bales), "fondo_oscuro": (OBJECTS, dark_back_room),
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
