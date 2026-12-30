"""The road east of Meco, drawn by code on the pixel of the world (assets/buildings/, assets/objects/): the hump of the
tractor track with the car left on it, the furrow that crosses the track, Villanueva de la Torre, Alovera and the hollow in
the sand of its beach works. Needs Pillow.

    python engine/lillomon/tools/generate_villanueva.py [name ...]        (no names: all; the noise is seeded)

The car and the chalet start from pictures already in assets/; nothing is read from outside
the repo.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_alcala import nest, opening  # noqa: E402
from generate_terraces import balcony  # noqa: E402
from generate_torrejon import ashlar, band, lettered, ramp5, tiles, toned, under, window  # noqa: E402
from kit import (BUILDINGS, CLEAR, INK, IRON, OBJECTS, RED, SHADOW, WOOD, YELLOW, B, D, L, bricks,  # noqa: E402
                 clock, grounded, mix, outlined, rgba, sheet, speckle, spun)

EARTH = [(96, 62, 40), (125, 85, 40), (138, 95, 48), (169, 121, 63), (196, 150, 86), (222, 184, 118)]
RUT = (112, 74, 36)
TUFT = ((226, 208, 122), (201, 178, 90), (150, 128, 62))


# ---------------------------------------------------------------- the track


CAR = ((91, 155, 216), (47, 111, 181), (31, 74, 128))
GLASS = ((226, 242, 248), (191, 224, 238), (132, 176, 204))
TYRE = (42, 42, 48)
TRACK = ((238, 210, 164), (226, 192, 142), (208, 172, 122), (176, 138, 94))
BANK = ((204, 166, 116), (180, 140, 94), (150, 112, 74), (120, 86, 58))


def small_car():
    """A blue five-door hatchback seen from its side, nose to the right, three tiles long: a short sloping bonnet, a
    laid-back windscreen, the roof falling gently to an upright tailgate under a small spoiler, the window line rising
    to the back; well kept, with no badge and no plate. 96 x 54, the wheels its lowest pixels."""
    art, d = sheet(96, 54)
    # the body: tailgate, spoiler, roof, windscreen, bonnet, nose
    body = [(3, 40), (3, 30), (5, 20), (8, 10), (5, 8), (12, 7), (38, 5), (50, 6), (68, 20), (86, 24), (92, 28), (93, 33), (93, 40)]
    d.polygon(body, fill=B(CAR))
    d.polygon([(12, 7), (38, 5), (50, 6), (52, 8), (38, 7), (13, 9)], fill=L(CAR))
    d.line((5, 8, 12, 7), fill=D(CAR))
    d.line((68, 20, 86, 24), fill=L(CAR))
    d.line((69, 21, 85, 25), fill=L(CAR))
    d.rectangle((3, 34, 93, 40), fill=D(CAR))
    d.line((4, 33, 92, 33), fill=rgba(mix(CAR[1], CAR[2], 0.5)))
    # the crease along the doors, rising to the back like the window line
    d.line((12, 24, 80, 28), fill=L(CAR))
    # the glass: a quarter light and two door windows, the sky on them
    panes = ([(12, 10), (25, 9), (25, 18), (11, 17)], [(28, 9), (44, 8), (44, 19), (28, 18)], [(47, 8), (51, 8), (66, 20), (47, 19)])
    for pane in panes:
        d.polygon(pane, fill=B(GLASS))
        d.line(pane + [pane[0]], fill=D(GLASS))
    d.polygon([(30, 10), (35, 10), (31, 17), (29, 17)], fill=L(GLASS))
    d.polygon([(49, 9), (52, 10), (50, 18), (48, 18)], fill=L(GLASS))
    d.line((15, 11, 13, 16), fill=L(GLASS))
    # two doors, their handles, the mirror
    for x in (26, 45, 67):
        d.line((x, 19 if x < 67 else 21, x, 37), fill=D(CAR))
    d.rectangle((39, 22, 43, 23), fill=L(CAR))
    d.rectangle((60, 23, 64, 24), fill=L(CAR))
    d.polygon([(66, 17), (70, 16), (71, 19), (67, 20)], fill=D(CAR))
    # a long headlight swept back over the wing, rear lights high and wide
    d.polygon([(93, 30), (92, 27), (80, 24), (79, 25), (88, 30)], fill=rgba((236, 240, 248)))
    d.line((82, 25, 91, 28), fill=rgba((255, 252, 224)))
    d.polygon([(4, 21), (11, 20), (13, 23), (11, 26), (4, 27)], fill=rgba((206, 48, 50)))
    d.line((5, 22, 10, 21), fill=rgba((244, 120, 110)))
    d.rectangle((1, 36, 6, 40), fill=D(CAR))
    d.rectangle((89, 36, 95, 40), fill=D(CAR))
    d.line((90, 36, 94, 36), fill=rgba((30, 34, 48)))
    # alloy wheels, under their arches
    for cx in (21, 75):
        d.pieslice((cx - 13, 28, cx + 13, 54), 180, 360, fill=rgba((24, 34, 56)))
        d.ellipse((cx - 10, 33, cx + 10, 53), fill=rgba(TYRE))
        d.arc((cx - 10, 33, cx + 10, 53), 190, 300, fill=rgba((84, 84, 96)))
        d.ellipse((cx - 7, 36, cx + 7, 50), fill=rgba((206, 210, 220)))
        for spoke in range(5):
            a = math.radians(spoke * 72 - 90 + 36)
            d.polygon([(cx, 43), (cx + 7 * math.cos(a - 0.3), 43 + 7 * math.sin(a - 0.3)), (cx + 7 * math.cos(a + 0.3), 43 + 7 * math.sin(a + 0.3))],
                      fill=rgba((66, 70, 84)))
        d.ellipse((cx - 2, 41, cx + 2, 45), fill=rgba((150, 154, 166)))
        d.arc((cx - 7, 36, cx + 7, 50), 0, 360, fill=rgba((240, 242, 246)))
    return outlined(art)


def tilted(art, drop):
    """`art` with each column lowered a little more toward the right, `drop` pixels in all: a nose pointing down."""
    out = Image.new("RGBA", (art.width, art.height + drop), CLEAR)
    for x in range(art.width):
        out.alpha_composite(art.crop((x, 0, x + 1, art.height)), (x, round(drop * x / (art.width - 1))))
    return out


def hump_with_car():
    """The hump of the tractor track: the track's own earth heaped across it from verge to verge, ten tiles long, the
    way up one side and down the other worn into two deep ruts, and on its narrow crest a small blue car resting on
    its belly with no wheel on the ground. Seen as the map is, from the south and a little above: the bank's near
    side below, the top of the track over it. 320 x 176; the three rows of the track are its footprint."""
    art, d = sheet(328, 176)
    r = random.Random("resalto")
    front, deep, tall, mid = 175, 100, 52, 164

    def rise(x):
        away = abs(x - mid)
        bell = 0.55 / (1 + (away / 84.0) ** 2.6) + 0.45 / (1 + (away / 32.0) ** 2.6)
        fade = min(1.0, max(0.0, (164 - away) / 60.0))
        return max(0.0, tall * (bell - 0.1) / 0.9) * fade * fade * (3 - 2 * fade)

    px = art.load()
    track = [rgba(c) for c in reversed(TRACK)]
    bank = [rgba(c) for c in reversed(BANK)]
    for x in range(0, 328):
        h = rise(x)
        slope = rise(x - 2) - rise(x + 2)
        top = round(front - deep - h)
        edge = round(front - h)
        # the top of the track, lit on the side that faces west
        for y in range(top, edge):
            light = 0.6 + 0.16 * slope + r.uniform(-0.05, 0.05)
            px[x, y] = toned(track, light, x, y)
        # the near side of the bank, in strata
        for y in range(edge, min(front + 1, 176)):
            depth = (y - edge) / max(1.0, h)
            light = 0.72 - 0.45 * depth + 0.04 * slope + r.uniform(-0.06, 0.06) - 0.12 * (int(depth * 5) % 2)
            px[x, y] = toned(bank, light, x, y)
        if h >= 1:
            px[x, edge] = rgba(TRACK[0])
            px[x, edge + 1] = rgba(BANK[0])
    # the two ruts of the tractors, each a pair of grooves, running the whole length over the crest
    for at in (26, 66):
        for x in range(0, 328):
            h = rise(x)
            if h < 1.5 and x % 7 > 3:
                continue
            for k, tone in ((0, TRACK[3]), (1, BANK[2]), (2, TRACK[3]), (3, TRACK[0])):
                y = round(front - at - k - h)
                px[x, y] = rgba(tone if (x + k) % 9 else TRACK[2])
            if x % 6 == 0:
                px[x, round(front - at - 5 - h)] = rgba(TRACK[3])
    d = ImageDraw.Draw(art)
    # stones, and dry tufts along the foot
    for _ in range(26):
        x = r.randrange(40, 290)
        if rise(x) > 10:
            y = round(front - r.uniform(0.12, 0.8) * rise(x))
            d.rectangle((x, y, x + 2, y + 1), fill=rgba(BANK[0]))
            d.line((x, y + 2, x + 2, y + 2), fill=rgba(BANK[3]))
    for _ in range(22):
        x = r.randrange(20, 300)
        for k, tall_ in ((-2, 3), (0, 5), (2, 4)):
            d.line((x + k, front, x + k + k // 2, front - tall_), fill=rgba(TUFT[1 if k else 0]))
        d.point((x + 1, front), fill=rgba(TUFT[2]))
    art = outlined(art, rgba(mix(BANK[3], INK[:3], 0.3))).crop((4, 0, 324, 176))
    mid -= 4
    d = ImageDraw.Draw(art)
    # the car on the crest, nose a little down: its shade on the earth, the scrape where its floor rests
    belly = front - 46 - tall
    d.ellipse((mid - 40, belly + 2, mid + 44, belly + 16), fill=rgba(TRACK[3]))
    d.ellipse((mid - 15, belly - 2, mid + 16, belly + 4), fill=rgba(BANK[3]))
    for x in range(mid - 14, mid + 15, 3):
        d.line((x, belly + 3, x + 6, belly + 5), fill=rgba((244, 226, 184)))
    d.line((mid + 15, belly + 6, mid + 28, belly + 14), fill=rgba((244, 226, 184)))
    car = tilted(small_car(), 5)
    art.alpha_composite(car, (mid - 49, belly - 42))
    return art


def warning_triangle():
    """A red warning triangle on its two feet, as left behind a stopped car, 32 x 32."""
    art, d = sheet(32, 32)
    d.polygon([(16, 5), (28, 26), (4, 26)], fill=B(RED))
    d.polygon([(16, 7), (26, 25), (6, 25)], fill=L(RED))
    d.polygon([(16, 12), (22, 23), (10, 23)], fill=(250, 248, 240, 255))
    d.line((17, 7, 27, 25), fill=D(RED))
    d.line((8, 27, 6, 29), fill=B(IRON))
    d.line((24, 27, 26, 29), fill=B(IRON))
    return grounded(outlined(art), (3, 27, 29, 31))


def boundary_stone():
    """A province marker: a squat stone with a rounded head and a red band, 24 x 34."""
    art, d = sheet(24, 34)
    stone = ((236, 230, 214), (204, 196, 180), (150, 142, 134))
    d.rectangle((6, 10, 17, 30), fill=B(stone))
    d.pieslice((6, 4, 17, 16), 180, 360, fill=B(stone))
    d.line((6, 10, 6, 30), fill=L(stone))
    d.arc((6, 4, 17, 16), 180, 270, fill=L(stone))
    d.rectangle((15, 9, 17, 30), fill=D(stone))
    d.rectangle((6, 11, 17, 15), fill=B(RED))
    d.line((6, 11, 6, 15), fill=L(RED))
    d.rectangle((15, 11, 17, 15), fill=D(RED))
    for x, y in ((9, 19), (12, 19), (9, 22), (11, 22), (13, 22)):
        d.point((x, y), fill=D(stone))
    speckle(art, (7, 16, 14, 29), [stone[0], stone[2]], 0.08, "mojon")
    return grounded(outlined(art), (3, 28, 21, 33))


def dry_reeds():
    """The reeds of assets/objects gone to straw: what is left of a stream in summer, 32 x 32."""
    art = Image.open(OBJECTS / "reeds.png").convert("RGBA")
    px = art.load()
    straw = [(120, 96, 58), (166, 138, 78), (201, 178, 100), (226, 208, 134)]
    for y in range(art.height):
        for x in range(art.width):
            r, g, b, a = px[x, y]
            if a == 255 and g > r and g > b:
                light = (0.3 * r + 0.59 * g + 0.11 * b) / 255
                px[x, y] = rgba(straw[max(0, min(3, int((light - 0.25) * 6.5)))])
    return art


# ---------------------------------------------------------------- Villanueva de la Torre

PALE = ramp5((246, 236, 212), (150, 128, 108))
WHITEWASH = ramp5((250, 246, 234), (168, 160, 158))
TOWER_BRICK = ((214, 160, 122), (185, 142, 104), (136, 98, 78))
GOLD = ramp5((246, 232, 196), (156, 126, 88))
COBBLE = ((226, 208, 172), (205, 180, 142), (160, 134, 102))
HALL_BRICK = ((208, 120, 100), (181, 88, 74), (130, 58, 54))
SALMON = ((226, 168, 142), (201, 139, 115), (150, 96, 84))
ALOVERA_BRICK = ((214, 142, 98), (184, 115, 74), (143, 84, 54))
DARK = (52, 44, 60, 255)
SLATE = ((112, 118, 138), (59, 63, 77), (40, 42, 56))
PLASTER = ((244, 240, 226), (232, 226, 210), (185, 176, 154))
LEAN_TO = ((176, 122, 88), (140, 92, 66), (100, 64, 50))


def shaded(art, box, tone=(60, 34, 50, 48)):
    """Darkens `box` of `art` with a veil of `tone`."""
    veil = Image.new("RGBA", art.size, CLEAR)
    ImageDraw.Draw(veil).rectangle(box, fill=tone)
    px, src = veil.load(), art.load()
    for y in range(box[1], box[3] + 1):
        for x in range(box[0], box[2] + 1):
            if src[x, y][3] < 255:
                px[x, y] = CLEAR
    art.alpha_composite(veil)


def arches(art, x0, x1, top, foot, count, ramp, column=3, back=DARK, brick=None):
    """A row of `count` round arches on slim columns between x0 and x1: the wall over them in `ramp`, or of `brick`."""
    d = ImageDraw.Draw(art)
    if brick:
        bricks(art, (x0, top, x1, foot), brick, f"arches{x0}", 3, 7)
        d = ImageDraw.Draw(art)
    else:
        d.rectangle((x0, top, x1, foot), fill=rgba(ramp[3]))
    span = (x1 - x0 + 1) / count
    for i in range(count):
        a = round(x0 + i * span) + column
        b = round(x0 + (i + 1) * span) - column
        r = (b - a) // 2
        d.pieslice((a, top + 3, b, top + 3 + 2 * r), 180, 360, fill=back)
        d.rectangle((a, top + 3 + r, b, foot), fill=back)
        d.arc((a - 1, top + 2, b + 1, top + 4 + 2 * r), 180, 270, fill=rgba(ramp[4]))
        d.arc((a - 1, top + 2, b + 1, top + 4 + 2 * r), 270, 360, fill=rgba(ramp[1]))
        # the shade the arch throws inside, and the floor catching the sun
        d.line((a, foot - 2, b, foot - 2), fill=(104, 90, 96, 255))
        d.line((a, foot - 1, b, foot), fill=(134, 118, 116, 255))
    for i in range(count + 1):
        x = round(x0 + i * span)
        left, right = max(x0, x - column + 1), min(x1, x + column - 1)
        d.rectangle((left, top + 3 + r, right, foot), fill=rgba(ramp[3]))
        d.line((left, top + 3 + r, left, foot), fill=rgba(ramp[4]))
        d.line((right, top + 3 + r, right, foot), fill=rgba(ramp[1]))
        d.rectangle((left - 1, top + 2 + r, right + 1, top + 4 + r), fill=rgba(ramp[4]))
        d.rectangle((left - 1, foot - 2, right + 1, foot), fill=rgba(ramp[2]))


def door_leaf(d, x0, y0, x1, y1):
    """A wooden door of two leaves with its studs."""
    d.rectangle((x0, y0, x1, y1), fill=B(WOOD))
    d.line((x0, y0, x0, y1), fill=L(WOOD))
    for x in range(x0 + 3, x1, 4):
        d.line((x, y0 + 1, x, y1), fill=D(WOOD))
    mid = (x0 + x1) // 2
    d.line((mid, y0, mid, y1), fill=INK)
    d.point([(mid - 2, (y0 + y1) // 2 + 2), (mid + 2, (y0 + y1) // 2 + 2)], fill=B(YELLOW))


def cobbles(art, box, seed):
    """A panel of river cobbles set in mortar inside `box`."""
    x0, y0, x1, y1 = box
    d = ImageDraw.Draw(art)
    d.rectangle(box, fill=B(COBBLE))
    r = random.Random(seed)
    for y in range(y0 + 1, y1 - 1, 4):
        for x in range(x0 + 1 + (y // 4 % 2) * 2, x1 - 2, 5):
            tone = r.choice((COBBLE[0], COBBLE[0], COBBLE[1], COBBLE[2]))
            d.rectangle((x, y, x + 2, y + 1), fill=rgba(tone))
            d.point((x + 3, y + 2), fill=D(COBBLE))


def villanueva_church():
    """Villanueva's church from the south: a square tower at its left, twice as tall as the nave, in three stages of
    brick bands and panels of river cobbles, one round bell arch and a low cap of tiles; a nave of the same brick and
    cobble, and before it a low porch of golden stone with five round arches on slim columns, 224 x 276. The door is
    on the fifth tile, inside the porch."""
    art, d = sheet(224, 276)
    foot = 262
    # the nave: its roof, its wall of brick with cobble panels
    tiles(art, [(66, 150), (214, 150), (220, 180), (58, 180)], 2)
    bricks(art, (58, 180, 219, foot), TOWER_BRICK, "nave", 3, 7)
    for x in range(64, 212, 38):
        cobbles(art, (x, 186, x + 30, 210), f"nave{x}")
    d = ImageDraw.Draw(art)
    band(d, 56, 221, 178, GOLD, 3)
    for x in (112, 168):
        d.rectangle((x - 1, 190, x + 8, 201), fill=rgba(GOLD[3]))
        d.rectangle((x + 1, 192, x + 6, 200), fill=DARK)
    shaded(art, (214, 181, 219, foot))
    # the lean-to over the porch and its five arches of golden stone
    tiles(art, [(62, 214), (216, 214), (220, 226), (58, 226)], 5)
    d = ImageDraw.Draw(art)
    d.line((58, 227, 220, 227), fill=rgba(GOLD[0]))
    arches(art, 60, 217, 228, foot, 5, GOLD)
    d = ImageDraw.Draw(art)
    span = (217 - 60 + 1) / 5
    for i in range(1, 5):
        x = round(60 + i * span)
        d.ellipse((x - 2, 231, x + 2, 235), fill=rgba(GOLD[1]))
        d.point((x - 1, 232), fill=rgba(GOLD[4]))
    for i in (0, 1, 3, 4):
        a = round(60 + i * span) + 4
        for x in range(a, round(60 + (i + 1) * span) - 3, 3):
            d.line((x, foot - 12, x, foot - 1), fill=B(IRON))
        d.line((a, foot - 12, round(60 + (i + 1) * span) - 4, foot - 12), fill=B(IRON))
    a = round(60 + 2 * span) + 9
    door_leaf(d, a, 242, a + 13, foot - 3)
    # the tower: three stages between thin bands of stone
    x0, x1 = 6, 56
    mid = (x0 + x1) // 2
    bricks(art, (x0, 40, x1, foot), TOWER_BRICK, "tower", 3, 7)
    for top, low in ((158, 200), (210, 254)):
        cobbles(art, (x0 + 6, top, x1 - 6, low), f"tower{top}")
    cobbles(art, (x0 + 6, 102, x1 - 6, 146), "tower mid")
    d = ImageDraw.Draw(art)
    for k in range(4):
        cx, cy = mid, 124
        d.line((cx - 12 + k * 2, cy, cx, cy - 14 + k * 2), fill=B(TOWER_BRICK))
        d.line((cx, cy - 14 + k * 2, cx + 12 - k * 2, cy), fill=D(TOWER_BRICK))
        d.line((cx - 12 + k * 2, cy, cx, cy + 14 - k * 2), fill=D(TOWER_BRICK))
        d.line((cx, cy + 14 - k * 2, cx + 12 - k * 2, cy), fill=B(TOWER_BRICK))
    for y in (40, 94, 150, 204):
        band(d, x0 - 2, x1 + 2, y, GOLD, 4)
    opening(d, mid - 8, 52, mid + 8, 90, GOLD, DARK, 2)
    d.line((mid - 7, 62, mid + 7, 62), fill=B(WOOD))
    d.pieslice((mid - 6, 64, mid + 6, 84), 180, 360, fill=B(IRON))
    d.rectangle((mid - 6, 74, mid + 6, 80), fill=B(IRON))
    d.line((mid - 7, 81, mid + 7, 81), fill=D(IRON))
    d.line((mid - 4, 68, mid - 4, 79), fill=L(IRON))
    d.rectangle((mid - 1, 82, mid + 1, 85), fill=D(IRON))
    shaded(art, (x1 - 8, 44, x1, foot))
    d = ImageDraw.Draw(art)
    # its low cap of tiles and the cross
    tiles(art, [(mid - 3, 18), (mid + 3, 18), (x1 + 5, 40), (x0 - 5, 40)], 1)
    d = ImageDraw.Draw(art)
    d.line((mid, 4, mid, 18), fill=INK, width=2)
    d.line((mid - 4, 9, mid + 5, 9), fill=INK, width=2)
    # the step along the front
    d.rectangle((2, foot + 1, 221, foot + 6), fill=rgba(GOLD[2]))
    d.line((2, foot + 1, 221, foot + 1), fill=rgba(GOLD[4]))
    d.line((2, foot + 6, 221, foot + 6), fill=rgba(GOLD[0]))
    return under(outlined(art), lambda s: s.rectangle((8, foot + 2, 223, 275), fill=SHADOW))


def villanueva_town_hall():
    """The town hall: two floors of salmon brick, a white gallery of columns below and a balcony all along above, and at
    its left a squat white turret with a clock under a brown roof, 192 x 176. The door is on the fourth tile."""
    art, d = sheet(192, 176)
    foot = 164
    tiles(art, [(44, 44), (182, 44), (188, 70), (38, 70)], 3)
    bricks(art, (40, 70, 187, foot), HALL_BRICK, "ayto", 3, 7)
    d = ImageDraw.Draw(art)
    band(d, 38, 189, 68, WHITEWASH, 3)
    band(d, 38, 189, 112, WHITEWASH, 4)
    # the upper floor: tall windows on a long balcony
    for x in (58, 86, 114, 142, 168):
        d.rectangle((x - 2, 78, x + 11, 111), fill=rgba(WHITEWASH[4]))
        d.rectangle((x, 80, x + 9, 111), fill=(74, 96, 130, 255))
        d.line((x + 1, 82, x + 1, 108), fill=(150, 186, 214, 255))
        d.line((x + 5, 80, x + 5, 111), fill=rgba(WHITEWASH[3]))
    d.rectangle((44, 104, 186, 105), fill=DARK)
    for x in range(44, 187, 3):
        d.line((x, 105, x, 111), fill=DARK)
    # the gallery: five bays between white columns, the wall in shade behind
    arches(art, 44, 187, 118, foot, 5, WHITEWASH, 3, (92, 70, 78, 255))
    d = ImageDraw.Draw(art)
    span = (187 - 44 + 1) / 5
    for i in (0, 1, 3, 4):
        a = round(44 + i * span) + 9
        d.rectangle((a, 138, a + 10, 152), fill=(66, 80, 110, 255))
        d.rectangle((a, 138, a + 10, 139), fill=rgba(WHITEWASH[3]))
    a = round(44 + 2 * span) + 7
    door_leaf(d, a, 136, a + 14, foot - 3)
    # the turret
    d.rectangle((6, 34, 42, foot), fill=rgba(WHITEWASH[4]))
    ashlar(art, (6, 34, 42, foot), WHITEWASH, "turret", 0.84, 9, 16, 0.2)
    d = ImageDraw.Draw(art)
    band(d, 4, 44, 34, WHITEWASH, 3)
    band(d, 4, 44, 112, WHITEWASH, 4)
    bricks(art, (11, 72, 37, 108), HALL_BRICK, "turret panel", 3, 7)
    d = ImageDraw.Draw(art)
    clock(d, 24, 58, 9)
    window(d, 20, 82, 8, 16, WHITEWASH)
    window(d, 20, 130, 8, 18, WHITEWASH)
    roof = [(80, 52, 44), (112, 76, 58), (140, 98, 72), (170, 124, 92), (196, 150, 112)]
    px = art.load()
    for y in range(12, 34):
        half = round(3 + (y - 12) * 21 / 21)
        for x in range(24 - half, 24 + half + 1):
            light = 0.75 - 0.5 * (x - 24 + half) / max(1, 2 * half) - 0.2 * (y % 4 == 3)
            px[x, y] = toned([rgba(c) for c in roof], light, x, y)
    d.line((24, 4, 24, 12), fill=INK)
    d.ellipse((22, 2, 26, 6), fill=B(YELLOW))
    d.rectangle((2, foot + 1, 189, foot + 5), fill=rgba(PALE[2]))
    d.line((2, foot + 1, 189, foot + 1), fill=rgba(PALE[4]))
    return under(outlined(art), lambda s: s.rectangle((8, foot + 2, 191, 175), fill=SHADOW))


def feathered(d, edge, tips, tones, rows=3):
    """A wing between its leading `edge` and the `tips` of its long feathers, both lists of points from the shoulder
    out: the small feathers in scales along the edge, the long ones one by one, each ending in its own step."""
    light, base, dark = (rgba(t) for t in tones)
    d.polygon(edge + tips[::-1], fill=base)
    n = len(edge)
    for i in range(n - 1):
        (ax, ay), (bx, by) = edge[i], edge[i + 1]
        (cx, cy), (ex, ey) = tips[i], tips[i + 1]
        # the long feathers: a fan of four from this stretch of the edge to its stretch of the tips
        for k in range(4):
            t = k / 4.0
            x0, y0 = ax + (bx - ax) * t, ay + (by - ay) * t
            x1, y1 = cx + (ex - cx) * t, cy + (ey - cy) * t
            mx, my = x0 + (x1 - x0) * 0.42, y0 + (y1 - y0) * 0.42
            d.line((mx, my, x1, y1), fill=dark)
            d.line((mx + 1, my, x1 + 1, y1 - 1), fill=light)
            d.line((x1, y1, x1 + 2, y1 - 2), fill=dark)
        # the scales of the small feathers
        for r in range(1, rows + 1):
            for k in range(3):
                t = (k + (r % 2) * 0.5) / 3.0
                x0, y0 = ax + (bx - ax) * t, ay + (by - ay) * t
                x1, y1 = cx + (ex - cx) * t, cy + (ey - cy) * t
                x, y = x0 + (x1 - x0) * 0.13 * r, y0 + (y1 - y0) * 0.13 * r
                d.arc((x - 3, y - 2, x + 3, y + 3), 0, 180, fill=dark)
    d.line(edge, fill=light, width=2)
    d.line(tips, fill=dark)


def victory():
    """The roundabout's statue, after the ancient one: a figure with no head and no arms striding into the wind on
    the prow of a ship, her dress pressed to her body and streaming behind, two great wings swept up and back, all in
    cream plaster on a low round plinth; a small standing figure at each side. 128 x 168."""
    art, d = sheet(128, 168)
    foot = 158
    grey = ((226, 222, 212), (190, 184, 174), (140, 134, 132))
    deep = rgba(mix(PLASTER[2], INK[:3], 0.3))

    def at(points):
        return [(x, foot - h) for x, h in points]

    # the plinth and the prow of the ship, its bow to the right
    d.ellipse((6, foot - 16, 121, foot), fill=D(grey))
    d.rectangle((6, foot - 14, 121, foot - 8), fill=D(grey))
    d.ellipse((6, foot - 24, 121, foot - 6), fill=B(grey))
    d.arc((6, foot - 24, 121, foot - 6), 150, 280, fill=L(grey))
    d.polygon(at([(34, 14), (32, 40), (78, 40), (104, 50), (96, 32), (84, 14)]), fill=B(grey))
    d.polygon(at([(32, 40), (78, 40), (104, 50), (80, 46), (36, 45)]), fill=L(grey))
    d.polygon(at([(78, 40), (104, 50), (96, 32), (84, 14), (76, 14)]), fill=D(grey))
    for h in (22, 30):
        d.line(at([(34, h), (76, h)]), fill=D(grey))
    for x in range(40, 76, 9):
        d.rectangle((x, foot - 37, x + 4, foot - 33), fill=D(grey))
    # the far wing, behind the body and darker; then the near one
    feathered(d, at([(74, 104), (72, 126), (62, 144), (48, 155), (34, 156)]), at([(64, 94), (57, 112), (49, 128), (41, 143), (34, 156)]),
              (PLASTER[1], PLASTER[2], deep[:3]), 2)
    # the dress blown back from the hips and between the legs
    d.polygon(at([(58, 80), (40, 72), (24, 58), (14, 44), (26, 46), (34, 52), (42, 43), (52, 45), (54, 40)]), fill=D(PLASTER))
    for points in ([(56, 76), (38, 64), (22, 48)], [(56, 66), (42, 56), (32, 48)], [(56, 56), (48, 50), (44, 44)]):
        d.line(at(points), fill=deep)
        d.line(at([(x, h + 2) for x, h in points]), fill=B(PLASTER))
    # the body, leaning into its stride: shoulders, chest, the waist tied, the hips, and the right leg forward
    body = [(50, 40), (52, 56), (56, 72), (60, 84), (58, 96), (60, 104), (68, 108), (70, 112), (77, 112), (78, 108), (86, 104), (88, 96), (84, 86),
            (82, 78), (88, 68), (90, 58), (86, 48), (84, 40)]
    d.polygon(at(body), fill=B(PLASTER))
    d.polygon(at([(70, 78), (88, 68), (90, 58), (86, 42), (76, 42), (72, 60)]), fill=L(PLASTER))
    d.polygon(at([(50, 40), (52, 56), (56, 72), (62, 76), (62, 56), (64, 40)]), fill=D(PLASTER))
    d.polygon(at([(66, 104), (70, 108), (78, 108), (86, 104), (88, 96), (80, 92), (70, 94)]), fill=L(PLASTER))
    d.polygon(at([(58, 96), (60, 104), (66, 104), (66, 90), (60, 86)]), fill=D(PLASTER))
    d.ellipse((75, foot - 102, 85, foot - 93), fill=rgba(PLASTER[0]))
    d.arc((74, foot - 102, 86, foot - 92), 20, 160, fill=D(PLASTER))
    d.line(at([(60, 86), (70, 83), (84, 86)]), fill=deep)
    d.line(at([(60, 88), (70, 85), (84, 88)]), fill=D(PLASTER))
    for points in ([(64, 82), (66, 70), (74, 56), (76, 44)], [(70, 82), (76, 70), (82, 60)], [(60, 80), (60, 66), (66, 52), (68, 42)],
                   [(78, 82), (84, 72)], [(80, 56), (82, 44)]):
        d.line(at(points), fill=D(PLASTER))
    d.line(at([(70, 112), (77, 112)]), fill=deep)
    d.line(at([(86, 104), (89, 99), (88, 95)]), fill=deep)
    d.polygon(at([(50, 40), (44, 42), (42, 40)]), fill=B(PLASTER))
    d.polygon(at([(84, 40), (90, 42), (92, 40)]), fill=B(PLASTER))
    # the near wing from the shoulder: arched, swept back, ending in a point
    feathered(d, at([(64, 104), (52, 124), (36, 136), (16, 138), (2, 128)]), at([(58, 88), (44, 96), (30, 106), (16, 116), (2, 128)]),
              (PLASTER[0], PLASTER[1], PLASTER[2]))
    # the two small figures
    for x in (18, 110):
        d.rectangle((x - 6, foot - 20, x + 6, foot - 12), fill=B(grey))
        d.line((x - 6, foot - 20, x + 6, foot - 20), fill=L(grey))
        d.polygon([(x - 5, foot - 20), (x - 3, foot - 42), (x + 3, foot - 42), (x + 5, foot - 20)], fill=B(PLASTER))
        d.line((x - 3, foot - 41, x - 5, foot - 21), fill=L(PLASTER))
        d.line((x + 2, foot - 40, x + 4, foot - 21), fill=D(PLASTER))
        d.line((x, foot - 34, x, foot - 21), fill=D(PLASTER))
        d.ellipse((x - 3, foot - 50, x + 3, foot - 42), fill=B(PLASTER))
        d.point((x - 1, foot - 48), fill=L(PLASTER))
    return under(outlined(art), lambda s: s.ellipse((4, foot - 8, 125, foot + 7), fill=SHADOW))


def lightness(c):
    return (0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]) / 255


def french_chalet():
    """The mayor's chalet: the chalet of assets/buildings with its front painted in three upright bands, blue, white and
    red, and a flag of the same three on a pole in the garden, 128 x 150."""
    house = Image.open(BUILDINGS / "chalet_4.png").convert("RGBA")
    art, d = sheet(128, 150)
    art.alpha_composite(house, (0, 22))
    px = art.load()
    bands = ([(22, 44, 110), (38, 74, 158), (62, 108, 196), (104, 150, 226)], [(176, 178, 190), (214, 216, 224), (240, 240, 240), (255, 255, 252)],
             [(120, 30, 40), (170, 44, 50), (212, 62, 62), (238, 104, 96)])
    for y in range(22, 150):
        for x in range(128):
            r, g, b, a = px[x, y]
            cream = a == 255 and r > 200 and g > 180 and 120 < b < 235 and r - b > 14 and r - b < 90
            if cream and y > 70:
                tones = bands[0 if x < 46 else 1 if x < 86 else 2]
                px[x, y] = rgba(tones[max(1, min(3, int((lightness((r, g, b)) - 0.72) * 14)))])
    # the pole and the flag, flying to the right
    d.rectangle((6, 6, 7, 138), fill=B(IRON))
    d.line((6, 6, 6, 138), fill=L(IRON))
    d.ellipse((4, 2, 9, 7), fill=B(YELLOW))
    for i, tones in enumerate(bands):
        x = 9 + i * 8
        for k in range(8):
            wave = round(1.4 * math.sin((x + k) / 3.2))
            d.line((x + k, 9 + wave, x + k, 24 + wave), fill=rgba(tones[2]))
            d.point((x + k, 9 + wave), fill=rgba(tones[3]))
            d.point((x + k, 24 + wave), fill=rgba(tones[1]))
    out = outlined(art)
    out.alpha_composite(house.crop((0, 0, 1, 1)), (0, 0))
    return out


# ---------------------------------------------------------------- Alovera


def alovera_church():
    """Alovera's San Miguel from its square, all of warm brick: a square tower at the left under a dark pyramid of slate
    with a spike and a stork's nest on its shoulder, a long arcade of eight round arches under a lean-to roof, and a
    taller plain block at the right, 224 x 268. The door is on the fifth tile, inside the arcade."""
    art, d = sheet(224, 268)
    foot = 254
    # the nave behind the arcade
    tiles(art, [(62, 150), (176, 150), (180, 176), (58, 176)], 4)
    bricks(art, (58, 176, 180, foot), ALOVERA_BRICK, "nave", 3, 7)
    d = ImageDraw.Draw(art)
    band(d, 56, 182, 174, PALE, 3)
    for x in (78, 112, 146):
        window(d, x, 184, 7, 13, PALE, "round")
    # the block at the right, taller and plain
    tiles(art, [(182, 122), (214, 122), (220, 140), (176, 140)], 6)
    bricks(art, (178, 140, 218, foot), ALOVERA_BRICK, "block", 3, 7)
    d = ImageDraw.Draw(art)
    band(d, 176, 220, 138, PALE, 3)
    window(d, 194, 156, 9, 18, PALE, "round")
    d.ellipse((193, 196, 205, 208), fill=rgba(PALE[3]))
    d.ellipse((195, 198, 203, 206), fill=DARK)
    shaded(art, (211, 141, 218, foot))
    d = ImageDraw.Draw(art)
    # the lean-to and the eight arches of brick
    px = art.load()
    for y in range(206, 222):
        for x in range(56 - (y - 206) // 4, 180):
            light = 0.8 - 0.035 * (y - 206) - 0.25 * ((x + y // 3) % 5 == 0) - 0.2 * (y % 5 == 4)
            px[x, y] = toned([rgba(c) for c in (LEAN_TO[2], mix(LEAN_TO[2], LEAN_TO[1], 0.5), LEAN_TO[1], mix(LEAN_TO[1], LEAN_TO[0], 0.5), LEAN_TO[0])], light, x, y)
    d = ImageDraw.Draw(art)
    d.line((54, 222, 179, 222), fill=rgba(LEAN_TO[2]))
    arches(art, 58, 179, 223, foot, 8, PALE, 2, DARK, ALOVERA_BRICK)
    d = ImageDraw.Draw(art)
    span = (179 - 58 + 1) / 8
    a = round(58 + 5 * span) + 3
    door_leaf(d, a, 238, a + 9, foot - 3)
    # the tower
    x0, x1 = 8, 56
    mid = (x0 + x1) // 2
    bricks(art, (x0, 74, x1, foot), ALOVERA_BRICK, "tower", 3, 7)
    d = ImageDraw.Draw(art)
    for y in (74, 126, 176):
        band(d, x0 - 2, x1 + 2, y, PALE, 3)
    for x in (mid - 14, mid + 3):
        opening(d, x, 86, x + 11, 122, PALE, DARK, 1)
        d.pieslice((x + 2, 98, x + 9, 112), 180, 360, fill=B(IRON))
        d.rectangle((x + 2, 105, x + 9, 109), fill=B(IRON))
        d.line((x + 1, 110, x + 10, 110), fill=D(IRON))
    window(d, mid - 3, 144, 7, 16, PALE, "round")
    clock(d, mid, 196, 8)
    shaded(art, (x1 - 8, 77, x1, foot))
    d = ImageDraw.Draw(art)
    # the slate pyramid, its spike, and the nest on its shoulder
    spun(art, mid, [(30, 1), (44, 8), (58, 17), (72, 27)], SLATE)
    d = ImageDraw.Draw(art)
    d.line((mid, 8, mid, 30), fill=INK, width=2)
    d.ellipse((mid - 2, 12, mid + 2, 16), fill=B(IRON))
    d.line((mid - 3, 21, mid + 4, 21), fill=INK)
    nest(d, x1 - 8, 60, 1, "alovera")
    d.rectangle((2, foot + 1, 221, foot + 6), fill=rgba(PALE[2]))
    d.line((2, foot + 1, 221, foot + 1), fill=rgba(PALE[4]))
    return under(outlined(art), lambda s: s.rectangle((10, foot + 2, 223, 267), fill=SHADOW))


def alovera_hall():
    """Alovera's town hall after a photograph: warm brick with white round every window, a glazed gallery of wood on a
    white slab over the arch of its porch, tiled eaves at three heights and a small clock turret in the middle,
    192 x 176. Its doors are under the arch, on the third and the fourth tile."""
    art, d = sheet(192, 176)
    foot = 168
    # the wings, then the taller middle
    tiles(art, [(4, 34), (187, 34), (190, 44), (1, 44)], 2)
    bricks(art, (4, 45, 187, foot), ALOVERA_BRICK, "alovera hall", 3, 7)
    tiles(art, [(50, 24), (141, 24), (145, 35), (46, 35)], 5)
    bricks(art, (49, 36, 142, foot), ALOVERA_BRICK, "alovera middle", 3, 7)
    d = ImageDraw.Draw(art)
    d.line((48, 45, 48, foot), fill=D(ALOVERA_BRICK)); d.line((143, 45, 143, foot), fill=D(ALOVERA_BRICK))
    shaded(art, (4, 45, 48, 48)); shaded(art, (143, 45, 187, 48)); shaded(art, (49, 36, 142, 39))
    # the turret and its clock
    bricks(art, (83, 10, 108, 34), ALOVERA_BRICK, "alovera turret", 3, 7)
    tiles(art, [(84, 2), (107, 2), (113, 10), (78, 10)], 1)
    d = ImageDraw.Draw(art)
    clock(d, 96, 21, 7)
    # the name on a white slab
    d.rectangle((67, 42, 124, 53), fill=rgba(PALE[4]), outline=rgba(PALE[1]))
    lettered(d, 72, 45, "AYUNTAMIENTO", rgba((70, 66, 84)))
    # the wings: small windows under the eaves, tall ones with a rail, square ones behind bars
    for x in (12, 31, 150, 169):
        window(d, x, 54, 11, 9, PALE)
        window(d, x, 76, 11, 26, PALE)
        balcony(d, x - 4, x + 14, 104)
        window(d, x, 124, 11, 18, PALE)
        for gx in range(x + 1, x + 11, 3):
            d.line((gx, 124, gx, 141), fill=INK)
    # the gallery of wood, its little roof and its slab
    d.rectangle((62, 66, 129, 104), fill=D(WOOD))
    for x in (65, 87, 109):
        d.rectangle((x, 70, x + 17, 90), fill=rgba((70, 100, 128)))
        d.polygon([(x, 90), (x, 82), (x + 11, 70), (x + 17, 70)], fill=rgba((126, 164, 188)))
        d.line((x + 9, 70, x + 9, 90), fill=B(WOOD))
        d.rectangle((x, 91, x + 17, 91), fill=L(WOOD))
        for gx in range(x + 1, x + 17, 4):
            d.line((gx, 93, gx, 102), fill=B(WOOD))
    for x in (62, 84, 106, 128):
        d.line((x, 67, x, 103), fill=B(WOOD))
    tiles(art, [(62, 59), (129, 59), (135, 67), (56, 67)], 3)
    d = ImageDraw.Draw(art)
    d.rectangle((58, 104, 133, 109), fill=rgba(PALE[4]), outline=rgba(PALE[1]))
    d.line((59, 108, 132, 108), fill=rgba(PALE[2]))
    # the porch: a wide low arch with the doors in its shade, and a gate at each side
    d.pieslice((64, 114, 127, 142), 180, 360, fill=rgba(PALE[3]))
    d.pieslice((67, 117, 124, 145), 180, 360, fill=DARK)
    d.rectangle((64, 128, 127, foot), fill=rgba(PALE[3]))
    d.rectangle((67, 130, 124, foot), fill=DARK)
    door_leaf(d, 80, 132, 111, foot - 2)
    for x in (52, 131):
        d.rectangle((x - 1, 128, x + 9, foot), fill=rgba(PALE[3]))
        d.rectangle((x, 129, x + 8, foot), fill=DARK)
        for gx in range(x + 1, x + 9, 3):
            d.line((gx, 134, gx, foot), fill=L(IRON))
        d.line((x, 140, x + 8, 140), fill=L(IRON))
    # the plinth of white stone
    for x0, x1 in ((4, 49), (142, 187)):
        d.rectangle((x0, 151, x1, foot), fill=rgba(PALE[3]))
        d.line((x0, 151, x1, 151), fill=rgba(PALE[4]))
        d.line((x0, 160, x1, 160), fill=rgba(PALE[2]))
        for x in range(x0 + 10, x1, 14):
            d.line((x, 152, x, 159), fill=rgba(PALE[2]))
            d.line((x - 6, 161, x - 6, foot), fill=rgba(PALE[2]))
    d.rectangle((62, foot - 1, 129, foot + 2), fill=rgba(PALE[3]))
    d.line((62, foot - 1, 129, foot - 1), fill=rgba(PALE[4]))
    return under(outlined(art), lambda sh: sh.rectangle((2, foot - 1, 191, 175), fill=SHADOW))


FLAT_WHITE = ((254, 252, 246), (240, 236, 226), (204, 200, 196))
SLATE = ((126, 130, 146), (92, 96, 114), (62, 64, 82))
SAND_PANEL = ((226, 184, 134), (202, 152, 104), (156, 112, 78))


def new_flats():
    """Flats just finished: white render with panels the colour of sand, terraces behind glass with a plant or a folded
    chair, a set-back top floor under a slatted shade, and a glass way in between two garage doors, 160 x 148. The
    door is on the third tile."""
    art, d = sheet(160, 148)
    foot = 141
    # the set-back top floor and its shade of slats
    d.rectangle((26, 8, 133, 36), fill=B(SLATE))
    for x in (34, 62, 90, 112):
        d.rectangle((x, 16, x + 14, 35), fill=B(GLASS))
        d.polygon([(x, 35), (x, 27), (x + 9, 16), (x + 14, 16)], fill=L(GLASS))
        d.line((x + 7, 16, x + 7, 35), fill=D(SLATE))
    d.rectangle((14, 4, 145, 7), fill=B(SAND_PANEL))
    d.line((14, 4, 145, 4), fill=L(SAND_PANEL))
    for x in range(16, 146, 6):
        d.line((x, 8, x, 10), fill=D(SAND_PANEL))
    for x in (15, 143):
        d.rectangle((x, 8, x + 1, 36), fill=D(SLATE))
    # the body
    d.rectangle((3, 34, 156, foot), fill=B(FLAT_WHITE))
    speckle(art, (3, 34, 156, foot), [FLAT_WHITE[0], mix(FLAT_WHITE[1], FLAT_WHITE[2], 0.3)], 0.04, "new flats")
    d.rectangle((2, 33, 157, 36), fill=rgba(FLAT_WHITE[0]))
    d.line((2, 37, 157, 37), fill=D(FLAT_WHITE))
    d.rectangle((68, 38, 91, 108), fill=B(SAND_PANEL))
    for y in range(41, 108, 4):
        d.line((68, y, 91, y), fill=rgba(mix(SAND_PANEL[1], SAND_PANEL[2], 0.5)))
    for floor in range(3):
        y = 41 + floor * 23
        # the stair's window in the middle
        d.rectangle((74, y + 2, 85, y + 13), fill=D(SLATE))
        d.rectangle((75, y + 3, 84, y + 12), fill=B(GLASS))
        d.line((76, y + 10, 82, y + 4), fill=L(GLASS))
        for side, x0 in enumerate((8, 98)):
            # a deep terrace, dark behind its glass
            d.rectangle((x0, y, x0 + 53, y + 19), fill=rgba((112, 118, 138)))
            d.rectangle((x0, y, x0 + 53, y + 2), fill=rgba((82, 84, 104)))
            for x in (x0 + 4, x0 + 30):
                d.rectangle((x, y + 4, x + 18, y + 19), fill=rgba((66, 92, 120)))
                d.line((x + 9, y + 4, x + 9, y + 19), fill=L(FLAT_WHITE))
                if (floor + side + (x > x0 + 9)) % 3 == 0:
                    for row in range(y + 4, y + 10):
                        d.line((x, row, x + 18, row), fill=rgba((232, 226, 212) if row % 2 else (200, 192, 178)))
            at = x0 + 25 if (floor + side) % 2 else x0 + 46
            d.ellipse((at - 3, y + 6, at + 3, y + 12), fill=rgba((74, 134, 78)))
            d.ellipse((at - 2, y + 6, at + 1, y + 9), fill=rgba((124, 178, 98)))
            d.rectangle((x0, y + 11, x0 + 53, y + 19), fill=rgba((176, 214, 226)))
            d.line((x0, y + 11, x0 + 53, y + 11), fill=rgba((236, 248, 250)))
            for x in range(x0 + 13, x0 + 53, 14):
                d.line((x, y + 12, x, y + 19), fill=rgba((128, 168, 186)))
            for x in range(x0 + 4, x0 + 50, 14):
                d.line((x, y + 18, x + 5, y + 13), fill=rgba((222, 242, 246)))
            d.rectangle((x0 - 1, y + 20, x0 + 54, y + 21), fill=D(FLAT_WHITE))
    # the ground floor: a glass way in, a garage door at each side and the row of letter boxes
    d.rectangle((3, 110, 156, foot), fill=B(SLATE))
    for x in range(3, 157, 12):
        d.line((x, 111, x, foot), fill=D(SLATE))
    d.line((3, 110, 156, 110), fill=L(SLATE))
    for x0 in (10, 112):
        d.rectangle((x0, 116, x0 + 38, foot), fill=INK)
        d.rectangle((x0 + 1, 117, x0 + 37, foot), fill=B(FLAT_WHITE))
        for y in range(121, foot, 5):
            d.line((x0 + 1, y, x0 + 37, y), fill=D(FLAT_WHITE))
    d.rectangle((60, 108, 99, 113), fill=rgba(FLAT_WHITE[0]), outline=INK)
    d.rectangle((62, 114, 97, foot), fill=INK)
    d.rectangle((63, 114, 96, foot), fill=B(GLASS))
    d.rectangle((63, 114, 96, 118), fill=D(GLASS))
    for x in (72, 87):
        d.line((x, 114, x, foot), fill=INK)
    d.line((74, 134, 83, 121), fill=L(GLASS)); d.line((77, 135, 85, 125), fill=L(GLASS))
    d.line((85, 126, 85, 132), fill=INK)
    d.rectangle((60, foot - 1, 99, foot + 2), fill=rgba(FLAT_WHITE[0]))
    return under(outlined(art), lambda sh: sh.rectangle((2, foot - 1, 159, 147), fill=SHADOW))


def needle_fountain():
    """The fountain of Alovera's square: a plain obelisk of pale stone on a square pedestal, a low curved wall to each
    side ending in a short pillar with a stone ball on top, a half-round basin at the front, all on a round platform
    of two steps, 112 x 96."""
    art, d = sheet(112, 96)
    foot = 88
    stone = ((232, 226, 212), (207, 200, 184), (154, 146, 138))
    rubble = ((190, 178, 160), (168, 156, 138), (128, 118, 106))
    water = ((176, 226, 240), (106, 178, 214), (62, 122, 170))
    mid = 56
    # the platform of two steps
    d.ellipse((4, foot - 14, 107, foot + 2), fill=D(stone))
    d.ellipse((4, foot - 18, 107, foot - 2), fill=B(stone))
    d.ellipse((12, foot - 20, 99, foot - 7), fill=D(stone))
    d.ellipse((12, foot - 23, 99, foot - 10), fill=B(stone))
    d.arc((12, foot - 23, 99, foot - 10), 150, 290, fill=L(stone))
    # the curved wing walls, their pillars and balls
    for s_ in (-1, 1):
        for k in range(0, 30):
            x = mid + s_ * (10 + k)
            top = foot - 34 + round(8 * (k / 29.0) ** 1.6)
            d.line((x, top, x, foot - 16 + round(2 * (k / 29.0))), fill=B(rubble) if (k // 3) % 2 else L(rubble))
            d.point((x, top), fill=L(stone))
            d.point((x, top + 1), fill=B(stone))
        px_ = mid + s_ * 42
        d.rectangle((px_ - 4, foot - 32, px_ + 4, foot - 15), fill=B(stone))
        d.line((px_ - 4, foot - 32, px_ - 4, foot - 15), fill=L(stone))
        d.line((px_ + 4, foot - 32, px_ + 4, foot - 15), fill=D(stone))
        d.rectangle((px_ - 5, foot - 34, px_ + 5, foot - 32), fill=L(stone))
        d.ellipse((px_ - 4, foot - 42, px_ + 4, foot - 34), fill=B(stone))
        d.arc((px_ - 4, foot - 42, px_ + 4, foot - 34), 150, 290, fill=L(stone))
        d.arc((px_ - 4, foot - 42, px_ + 4, foot - 34), 330, 90, fill=D(stone))
    # the pedestal and the obelisk
    d.rectangle((mid - 9, foot - 40, mid + 9, foot - 18), fill=B(stone))
    d.line((mid - 9, foot - 40, mid - 9, foot - 18), fill=L(stone))
    d.rectangle((mid + 6, foot - 40, mid + 9, foot - 18), fill=D(stone))
    d.rectangle((mid - 11, foot - 43, mid + 11, foot - 40), fill=L(stone))
    d.rectangle((mid - 11, foot - 21, mid + 11, foot - 18), fill=L(stone))
    d.polygon([(mid - 6, foot - 43), (mid - 2, 8), (mid, 3), (mid + 2, 8), (mid + 6, foot - 43)], fill=B(stone))
    d.polygon([(mid - 6, foot - 43), (mid - 2, 8), (mid, 3), (mid - 1, foot - 43)], fill=L(stone))
    d.polygon([(mid + 2, 8), (mid + 6, foot - 43), (mid + 3, foot - 43), (mid + 1, 10)], fill=D(stone))
    # the half-round basin at the front, a spout over it
    d.pieslice((mid - 14, foot - 26, mid + 14, foot - 8), 0, 180, fill=D(stone))
    d.rectangle((mid - 14, foot - 19, mid + 14, foot - 17), fill=L(stone))
    d.pieslice((mid - 11, foot - 25, mid + 11, foot - 11), 0, 180, fill=B(water))
    d.line((mid - 8, foot - 16, mid + 2, foot - 16), fill=L(water))
    d.line((mid, foot - 28, mid, foot - 18), fill=L(water))
    d.rectangle((mid - 1, foot - 30, mid + 1, foot - 28), fill=D(IRON))
    return grounded(outlined(art), (2, foot - 6, 110, foot + 6))


def road_tile(lane, line=""):
    """One tile of the tarmac road seen beyond the stream, where nobody walks: the lane by the bike
    lane ("side") or the far one ("middle"), each with its side line and its half of the broken line, or the bike lane. 32 x 32, and repeats."""
    art, d = sheet(32, 32)
    tar, red = ((150, 152, 162), (132, 134, 146), (112, 114, 128)), ((204, 108, 96), (184, 84, 74), (150, 62, 60))
    white = (240, 238, 230, 255)
    tone = red if lane else tar
    d.rectangle((0, 0, 31, 31), fill=B(tone))
    r = random.Random(f"road{lane}{line}")
    for _ in range(26):
        d.point((r.randrange(32), r.randrange(32)), fill=r.choice((L(tone), D(tone))))
    if lane:
        d.line((30, 0, 30, 31), fill=white)
        d.line((31, 0, 31, 31), fill=B(tar))
        d.line((0, 0, 0, 31), fill=D(red))
    elif line == "side":
        d.rectangle((3, 0, 4, 31), fill=white)
        d.rectangle((30, 6, 31, 23), fill=white)
    else:
        d.rectangle((0, 6, 1, 23), fill=white)
        d.rectangle((27, 0, 28, 31), fill=white)
    return art


COMBINE = ((120, 190, 96), (72, 148, 70), (44, 100, 58))


def big_wheel(d, cx, cy, r, hub):
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(42, 42, 50, 255))
    d.arc((cx - r, cy - r, cx + r, cy + r), 180, 300, fill=(86, 86, 98, 255), width=2)
    for a in range(0, 360, 30):
        t = math.radians(a)
        d.line((cx + (r - 3) * math.cos(t), cy + (r - 3) * math.sin(t), cx + r * math.cos(t), cy + r * math.sin(t)), fill=(24, 24, 32, 255))
    h = r // 2
    d.ellipse((cx - h, cy - h, cx + h, cy + h), fill=B(hub))
    d.arc((cx - h, cy - h, cx + h, cy + h), 150, 280, fill=L(hub))
    d.ellipse((cx - 2, cy - 2, cx + 2, cy + 2), fill=D(hub))


def combine():
    """A combine harvester stopped across a lane, seen from its side: the reel and the cutter bar ahead at the left, the
    cab of glass, the green body with its grain tank and unloading pipe, an engine cover left open, 192 x 112."""
    art, d = sheet(192, 112)
    foot = 104
    # the header: the cutter bar, the reel and its feeder
    d.polygon([(4, foot - 6), (4, foot - 22), (40, foot - 30), (46, foot - 6)], fill=B(RED))
    d.polygon([(4, foot - 22), (40, foot - 30), (40, foot - 26), (4, foot - 18)], fill=L(RED))
    d.rectangle((2, foot - 6, 48, foot - 2), fill=D(RED))
    for x in range(4, 48, 4):
        d.line((x, foot - 2, x - 2, foot + 1), fill=B(IRON))
    cx, cy = 22, foot - 34
    for a in range(0, 360, 60):
        t = math.radians(a + 12)
        x, y = cx + 17 * math.cos(t), cy + 14 * math.sin(t)
        d.line((cx, cy, x, y), fill=D(YELLOW))
        d.rectangle((x - 2, y - 1, x + 2, y + 1), fill=B(YELLOW))
        d.line((x, y + 1, x, y + 5), fill=B(IRON))
    d.ellipse((cx - 3, cy - 3, cx + 3, cy + 3), fill=B(IRON))
    d.polygon([(40, foot - 28), (66, foot - 44), (66, foot - 22), (46, foot - 8)], fill=D(COMBINE))
    d.line((40, foot - 28, 66, foot - 44), fill=B(COMBINE))
    # the body and the grain tank
    d.rounded_rectangle((60, foot - 58, 178, foot - 16), 5, fill=B(COMBINE))
    d.rectangle((62, foot - 58, 176, foot - 54), fill=L(COMBINE))
    d.rectangle((60, foot - 24, 178, foot - 16), fill=D(COMBINE))
    d.rectangle((166, foot - 54, 178, foot - 18), fill=D(COMBINE))
    d.rectangle((98, foot - 74, 160, foot - 58), fill=B(COMBINE))
    d.line((98, foot - 74, 160, foot - 74), fill=L(COMBINE))
    d.rectangle((152, foot - 72, 160, foot - 58), fill=D(COMBINE))
    for x in range(102, 150, 4):
        d.point((x, foot - 76), fill=B(YELLOW))
        d.point((x + 2, foot - 77), fill=L(YELLOW))
    d.rectangle((60, foot - 40, 178, foot - 37), fill=B(YELLOW))
    d.line((60, foot - 40, 178, foot - 40), fill=L(YELLOW))
    # the unloading pipe, folded back along the top
    d.rectangle((104, foot - 84, 186, foot - 79), fill=B(COMBINE))
    d.line((104, foot - 84, 186, foot - 84), fill=L(COMBINE))
    d.rectangle((182, foot - 84, 188, foot - 72), fill=D(COMBINE))
    # the cab
    d.rectangle((66, foot - 86, 96, foot - 52), fill=D(COMBINE))
    d.rectangle((69, foot - 83, 93, foot - 58), fill=(150, 206, 232, 255))
    d.polygon([(69, foot - 83), (80, foot - 83), (69, foot - 66)], fill=(206, 236, 248, 255))
    d.line((82, foot - 83, 82, foot - 58), fill=D(COMBINE))
    d.rectangle((64, foot - 89, 98, foot - 86), fill=B(COMBINE))
    d.line((64, foot - 89, 98, foot - 89), fill=L(COMBINE))
    d.rectangle((72, foot - 94, 78, foot - 90), fill=B(YELLOW))
    # the engine cover left open, and what is under it
    d.rectangle((122, foot - 52, 152, foot - 30), fill=(54, 50, 62, 255))
    for x in (127, 134, 141, 147):
        d.line((x, foot - 50, x, foot - 32), fill=B(IRON))
    d.ellipse((130, foot - 46, 140, foot - 36), fill=D(IRON))
    d.point((133, foot - 43), fill=L(IRON))
    d.polygon([(122, foot - 52), (152, foot - 52), (160, foot - 66), (130, foot - 66)], fill=L(COMBINE))
    d.line((152, foot - 52, 160, foot - 66), fill=D(COMBINE))
    # ladder, wheels
    for y in range(foot - 50, foot - 8, 6):
        d.line((100, y, 108, y), fill=B(IRON))
    d.line((100, foot - 52, 100, foot - 8), fill=D(IRON))
    d.line((108, foot - 52, 108, foot - 8), fill=D(IRON))
    big_wheel(d, 84, foot - 20, 20, YELLOW)
    big_wheel(d, 158, foot - 12, 12, YELLOW)
    # the toolbox on the ground
    d.rectangle((116, foot - 7, 130, foot), fill=B(RED))
    d.line((116, foot - 7, 130, foot - 7), fill=L(RED))
    d.rectangle((121, foot - 10, 125, foot - 8), fill=B(IRON))
    return under(outlined(art), lambda s: s.ellipse((4, foot - 6, 190, foot + 7), fill=SHADOW))


def works_fence():
    """Sixteen pieces of a site fence, in the order LillomonTiles.fence asks for them (1 joins left, 2 right, 4 up,
    8 down): grey posts and red and white boards, 512 x 32."""
    art = Image.new("RGBA", (512, 32), CLEAR)
    white, red = (246, 244, 236, 255), B(RED)
    for mask in range(16):
        im, d = sheet(32, 32)
        for bit, (a, b) in ((1, (0, 14)), (2, (17, 31))):
            if mask & bit:
                for y0 in (8, 18):
                    for x in range(a, b + 1):
                        d.line((x, y0, x, y0 + 5), fill=red if ((x + y0) // 5) % 2 == 0 else white)
                    d.line((a, y0 + 5, b, y0 + 5), fill=(170, 160, 160, 255))
        if mask & 4:
            d.rectangle((14, 0, 17, 12), fill=red)
            d.rectangle((14, 4, 17, 8), fill=white)
        if mask & 8:
            d.rectangle((14, 18, 17, 31), fill=white)
            d.rectangle((14, 22, 17, 27), fill=red)
        d.rectangle((13, 3, 18, 28), fill=B(IRON))
        d.line((13, 3, 13, 28), fill=L(IRON))
        d.line((18, 3, 18, 28), fill=D(IRON))
        d.rectangle((12, 2, 19, 4), fill=B(YELLOW))
        im = outlined(im)
        ImageDraw.Draw(im).line((11, 30, 22, 30), fill=SHADOW)
        art.paste(im, (mask * 32, 0))
    return art


def ground_tile(base, dark, light, seed, ruts=False):
    """One tile of bare ground to lay where nobody walks, 32 x 32: `base` with a few grains of `dark` and `light`."""
    art, d = sheet(32, 32)
    d.rectangle((0, 0, 31, 31), fill=rgba(base))
    r = random.Random(seed)
    for _ in range(22):
        x, y = r.randrange(32), r.randrange(32)
        d.point((x, y), fill=rgba(r.choice((dark, light))))
    for _ in range(3):
        x, y = r.randrange(2, 24), r.randrange(3, 29)
        d.line((x, y, x + r.randrange(3, 7), y), fill=rgba(light))
    if ruts:
        for x in (7, 23):
            for y in range(0, 32, 2):
                d.point((x + (y // 6) % 2, y), fill=rgba(dark))
    return art


def works_sand():
    """The sand already spread inside the works, crossed by a digger's tracks."""
    return ground_tile((230, 211, 164), (208, 186, 136), (246, 232, 194), "arena obra", True)


def shut_lane():
    """The lane beyond what blocks it: the same earth as any track, which nobody reaches."""
    return ground_tile((226, 192, 142), (208, 172, 122), (238, 210, 164), "camino cortado")


def sand_heap():
    """A heap of pale sand with a spade stuck in it, for a beach that is not there yet, 52 x 44."""
    art, d = sheet(52, 44)
    r = random.Random("arena")
    sand = [(196, 170, 116), (222, 198, 140), (240, 222, 170), (252, 242, 204)]
    px = art.load()
    for x in range(3, 49):
        rise = 28 * max(0.0, 1 - abs(x - 24) / (22 if x < 24 else 25)) ** 0.8 + 1.2 * math.sin(x / 2.3)
        for y in range(round(38 - rise), 40):
            light = 0.9 - 0.5 * (x - 10) / 38 - 0.012 * (y - 38 + rise) + r.uniform(-0.1, 0.1)
            px[x, y] = toned([rgba(c) for c in sand], light, x, y)
    art = outlined(art, rgba((132, 108, 84)))
    d = ImageDraw.Draw(art)
    d.line((36, 4, 31, 22), fill=B(WOOD), width=2)
    d.rectangle((34, 2, 40, 4), fill=D(WOOD))
    d.polygon([(27, 21), (35, 23), (33, 31), (26, 28)], fill=B(IRON))
    d.line((27, 21, 35, 23), fill=L(IRON))
    return grounded(art, (1, 34, 51, 43))


def furrow():
    """One furrow a tile wide, as something heavy and soft leaves it and no wheel does: over the wheat at its left
    end the stalks lie flat and combed, over the verge and the track the earth is pressed smooth between two low
    ridges, and no rut crosses it, 288 x 32."""
    art, d = sheet(288, 32)
    r = random.Random("surco")
    px = art.load()
    for x in range(288):
        mid = 16 + 2.2 * math.sin(x / 19)
        half = 8.5 + 1.2 * math.sin(x / 11 + 1)
        fade = min(1.0, x / 14, (287 - x) / 14)
        straw = x < 128 + 3 * math.sin(x / 3)
        for y in range(32):
            edge = abs(y - mid) / half
            if edge > 1 or r.random() > fade + 0.15 * (1 - edge):
                continue
            if straw:
                lay = (x * 3 + int((y - mid) * (2 if y < mid else -2))) % 9
                tone = (176, 128, 52) if edge > 0.84 else (242, 212, 138) if lay < 5 else (228, 190, 108)
                if edge <= 0.84 and r.random() < 0.06:
                    tone = (250, 228, 168)
            elif edge > 0.8:
                tone = EARTH[2] if y > mid else EARTH[5]
            else:
                tone = EARTH[4] if (x + 2 * y) % 11 else EARTH[5]
                if r.random() < 0.05:
                    tone = EARTH[3]
            px[x, y] = rgba(tone)
    for x in range(10, 122, 14):
        mid = 16 + 2.2 * math.sin(x / 19)
        d.line((x - 5, mid - 5, x, mid), fill=rgba((196, 150, 70)))
        d.line((x, mid, x - 5, mid + 5), fill=rgba((196, 150, 70)))
    for x in range(140, 276, 17):
        mid = 16 + 2.2 * math.sin(x / 19)
        d.line((x - 3, mid - 3, x, mid), fill=rgba(EARTH[3]))
        d.line((x, mid, x - 3, mid + 3), fill=rgba(EARTH[3]))
    return art


def sand_hollow():
    """The shape something large left where it lay on the sand of the works: a long shallow hollow, wider at one end
    where two lobes spread, shaded under its near rim and lit on the far one, 96 x 32."""
    art, d = sheet(96, 32)
    r = random.Random("hueco")
    sand = [(170, 142, 96), (196, 170, 116), (222, 198, 140), (240, 222, 170)]
    px = art.load()

    def inside(x, y):
        body = ((x - 52) / 40) ** 2 + ((y - 16) / 9.5) ** 2
        lobes = min(((x - 12) / 11) ** 2 + ((y - 9) / 6) ** 2, ((x - 12) / 11) ** 2 + ((y - 23) / 6) ** 2)
        return min(body, lobes)

    for y in range(32):
        for x in range(96):
            depth = inside(x, y)
            if depth > 1:
                continue
            shade = 0.25 + 0.5 * (y / 31) + 0.25 * depth * (1 if y > 16 else -0.6) + r.uniform(-0.08, 0.08)
            px[x, y] = toned([rgba(c) for c in sand], shade, x, y)
    for y in range(1, 31):
        for x in range(1, 95):
            if inside(x, y) <= 1:
                if inside(x, y - 1) > 1:
                    px[x, y] = rgba((140, 114, 80))
                elif inside(x, y + 1) > 1:
                    px[x, y] = rgba((252, 242, 204))
    return art


PICTURES = {
    "resalto_coche_10": (BUILDINGS, hump_with_car),
    "triangulo": (OBJECTS, warning_triangle),
    "mojon_linde": (OBJECTS, boundary_stone),
    "carrizo_seco": (OBJECTS, dry_reeds),
    "iglesia_villanueva_7": (BUILDINGS, villanueva_church),
    "ayto_villanueva_6": (BUILDINGS, villanueva_town_hall),
    "victoria_3": (BUILDINGS, victory),
    "chalet_frances_4": (BUILDINGS, french_chalet),
    "iglesia_alovera_7": (BUILDINGS, alovera_church),
    "ayto_alovera_6": (BUILDINGS, alovera_hall),
    "pisos_alovera_5": (BUILDINGS, new_flats),
    "fuente_obelisco": (OBJECTS, needle_fountain),
    "cosechadora_6": (BUILDINGS, combine),
    "valla_playa": (OBJECTS, works_fence),
    "monton_arena": (OBJECTS, sand_heap),
    "arena_obra": (OBJECTS, works_sand),
    "surco_camino": (BUILDINGS, furrow),
    "hueco_arena": (BUILDINGS, sand_hollow),
    "camino_cortado": (OBJECTS, shut_lane),
    "asfalto_lejos": (OBJECTS, lambda: road_tile(False, "side")),
    "asfalto_rayas": (OBJECTS, lambda: road_tile(False, "middle")),
    "carril_bici": (OBJECTS, lambda: road_tile(True)),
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
