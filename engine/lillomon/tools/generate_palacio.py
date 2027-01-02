"""The archbishops' palace of Alcalá, its walls with a nest on every tower, the arch in them, the convent beside it, the
archaeology museum across the square, and what the two errands of Alcalá need (the archive's house and its desk, the
pieces of the fossil and its papers), drawn by code on the pixel of the world (assets/buildings/, assets/objects/). Needs Pillow:

    python engine/lillomon/tools/generate_palacio.py [name ...]        (no names: all)
"""
import random
import sys
from pathlib import Path

from PIL import ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_alcala import DARK, IRONWORK, balcony, grille, nest, opening, pinnacle, slate, stork  # noqa: E402
from generate_stall import CARD, CARD_INK, PAPER, PAPER_LINE, box, table  # noqa: E402
from generate_torrejon import ashlar, band, merlons, mix, ramp5, three, tiles, under, window  # noqa: E402
from kit import (BUILDINGS, CLEAR, INK, IRON, OBJECTS, SHADOW, WOOD, YELLOW, B, D, L, ball, bricks,  # noqa: E402
                 grounded, outlined, rgba, sheet, speckle)

HONEY = ramp5((244, 218, 170), (138, 100, 74))
RUBBLE = ramp5((238, 224, 196), (142, 118, 100))
STONE = ramp5((246, 236, 214), (136, 118, 108))
WALL_BRICK = ((214, 138, 98), (184, 104, 70), (136, 72, 58))
TOWER_BRICK = ((222, 146, 104), (190, 110, 76), (140, 76, 62))
PINK_BRICK = ((222, 148, 122), (196, 112, 90), (150, 78, 70))
TOP = ramp5((228, 150, 108), (120, 64, 54))


def rubble(art, box, seed, light=0.7):
    """Small stones of every pale shade bedded in mortar."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    rng = random.Random(seed)
    d.rectangle(box, fill=rgba(mix(RUBBLE[1], RUBBLE[2], light)))
    for y in range(y0, y1 + 1, 5):
        x = x0 - rng.randrange(5)
        while x <= x1:
            wide = rng.randrange(4, 9)
            a, b = max(x, x0), min(x + wide - 2, x1)
            if b > a:
                tone = rng.choice((RUBBLE[2], RUBBLE[3], RUBBLE[3], RUBBLE[4], mix(RUBBLE[3], HONEY[2], 0.4)))
                foot = min(y1, y + 3 - rng.randrange(2))
                d.rectangle((a, y, b, foot), fill=rgba(tone))
                d.line((a, y, b, y), fill=rgba(mix(tone, (255, 250, 236), 0.4)))
                d.line((b, y, b, foot), fill=rgba(mix(tone, RUBBLE[0], 0.4)))
            x += wide


def panels(art, box, seed, wide=34, high=19):
    """A curtain of rubble framed in brick: a brick course every `high` pixels and a strip every `wide`."""
    x0, y0, x1, y1 = box
    rubble(art, box, seed)
    for y in range(y0, y1 + 1, high):
        bricks(art, (x0, y, x1, min(y + 3, y1)), WALL_BRICK, f"{seed}{y}", 2, 7)
    for x in range(x0, x1 + 1, wide):
        bricks(art, (x, y0, min(x + 5, x1), y1), WALL_BRICK, f"{seed}-{x}", 3, 6)


def wall_tower(art, x0, x1, top, foot, seed, birds):
    """A square tower that stands out of the wall: brick corners, courses of brick, battlements and its nest."""
    side = (x1 - x0) // 5
    rubble(art, (x0, top, x1 - side, foot), seed)
    rubble(art, (x1 - side + 1, top, x1, foot), f"{seed}side", 0.2)
    for y in range(top + 6, foot - 22, 17):
        bricks(art, (x0, y, x1, y + 2), WALL_BRICK, f"{seed}{y}", 3, 7)
    for a, b in ((x0, x0 + 8), (x1 - side - 8, x1 - side)):
        bricks(art, (a, top, b, foot - 24), WALL_BRICK, f"{seed}{a}", 3, 7)
    ashlar(art, (x0 - 2, foot - 22, x1 + 1, foot), RUBBLE, f"{seed}foot", 0.62, 7, 14, 0.24)
    bricks(art, (x0 - 1, top, x1 + 1, top + 8), WALL_BRICK, f"{seed}top", 3, 7)
    shade = art.load()
    for y in range(top, foot + 1):
        for x in range(x1 - side + 1, x1 + 2):
            shade[x, y] = rgba(mix(shade[x, y], (74, 54, 84), 0.36))
    d = ImageDraw.Draw(art)
    d.line((x1 - side + 1, top, x1 - side + 1, foot), fill=rgba(mix(WALL_BRICK[2], INK[:3], 0.3)))
    band(d, x0 - 3, x1 + 3, top + 9, TOP, 3)
    merlons(d, x0 - 2, x1 + 2, top - 1, TOP, 9, 5, 10)
    mid = (x0 + x1 - side) // 2
    d.rectangle((mid - 1, top + 34, mid + 1, top + 46), fill=DARK)
    d.line((mid - 2, top + 33, mid + 2, top + 33), fill=rgba(STONE[4]))
    d.rectangle((mid - 1, top + 66, mid + 1, top + 78), fill=DARK)
    nest(d, (x0 + x1) // 2 + (7 if birds == 1 else -4), top - 9, birds, seed)


def wall(wide, towers, seed):
    """A length of the wall seen from outside the town, `towers` being [(where it starts, how many storks)]; a tower is
    60 wide and 126 tall, the curtain 76."""
    high, foot = 160, 152
    art, d = sheet(wide, high)
    top = foot - 66
    panels(art, (0, top, wide - 1, foot - 9), seed)
    ashlar(art, (0, foot - 12, wide - 1, foot), RUBBLE, f"{seed}foot", 0.6, 6, 13)
    d = ImageDraw.Draw(art)
    band(d, 0, wide - 1, top - 3, TOP, 4)
    merlons(d, 1, wide - 2, top - 4, TOP, 8, 6, 8)
    for x, birds in towers:
        wall_tower(art, x, x + 58, foot - 116, foot, f"{seed}{x}", birds)
    # grass and a creeper at its foot
    rng = random.Random(seed)
    d = ImageDraw.Draw(art)
    for x in range(1, wide - 2, 3):
        tall = rng.randrange(1, 5)
        d.line((x, foot - tall, x, foot), fill=rng.choice(((96, 150, 84, 255), (70, 122, 74, 255), (134, 178, 96, 255))))
    return under(outlined(art), lambda s: s.rectangle((2, foot, wide - 1, high - 1), fill=SHADOW))


def creeper(art, x0, x1, top, foot, seed):
    """Ivy that climbs a wall, thick at its foot."""
    rng = random.Random(seed)
    d = ImageDraw.Draw(art)
    tones = ((44, 92, 66), (66, 128, 72), (98, 164, 84), (142, 200, 106))
    spots = []
    for _ in range(520):
        x, share = rng.uniform(x0, x1), rng.random() ** 0.8
        bow = 1 - ((x - (x0 + x1) / 2) / ((x1 - x0) / 2)) ** 2
        y = foot - (foot - top) * share * max(0.2, bow ** 0.6)
        spots.append((round(x), round(y)))
    for x, y in spots:
        d.ellipse((x - 3, y - 2, x + 3, y + 3), fill=rgba(tones[0]))
    for x, y in sorted(spots, key=lambda at: -at[1]):
        d.ellipse((x - 2, y - 2, x + 1, y + 1), fill=rgba(tones[rng.choice((1, 1, 2))]))
        if rng.random() < 0.4:
            d.point((x - 1, y - 2), fill=rgba(tones[3]))


def wall_west():
    art = wall(384, [(36, 2), (162, 1), (292, 2)], "west")
    creeper(art, 226, 288, 84, 151, "ivy")
    return art


def wall_east():
    return wall(448, [(34, 1), (178, 2), (330, 1)], "east")


def arch():
    """The way through the wall: a round arch of big cut stones in a brick wall, 128 x 112. Its middle two tiles are
    open."""
    art, d = sheet(128, 112)
    foot = 110
    panels(art, (0, 28, 127, foot - 9), "arch")
    ashlar(art, (0, foot - 12, 127, foot), RUBBLE, "archfoot", 0.6, 6, 13)
    bricks(art, (0, 18, 127, 30), WALL_BRICK, "archtop", 3, 8)
    d = ImageDraw.Draw(art)
    band(d, 0, 127, 15, TOP, 4)
    merlons(d, 1, 126, 14, TOP, 8, 6, 8)
    r, cx, spring = 30, 64, 66
    for step in range(9):
        # the voussoirs, light and dark by turns
        a, b = 180 + step * 20, 180 + step * 20 + 20
        tone = STONE[4] if step < 3 else STONE[3] if step < 6 else STONE[2]
        d.pieslice((cx - r - 13, spring - r - 13, cx + r + 13, spring + r + 13), a, b, fill=rgba(tone), outline=rgba(STONE[1]))
    for x0, x1, light in ((cx - r - 13, cx - r - 1, 0.86), (cx + r + 1, cx + r + 13, 0.6)):
        ashlar(art, (x0, spring, x1, foot), STONE, f"jamb{x0}", light, 11, 16)
    d = ImageDraw.Draw(art)
    d.pieslice((cx - r, spring - r, cx + r, spring + r), 180, 360, fill=CLEAR)
    d.rectangle((cx - r, spring, cx + r, 111), fill=CLEAR)
    d.arc((cx - r, spring - r, cx + r, spring + r), 180, 360, fill=INK, width=2)
    for x, tone in ((cx - r, 0), (cx - r + 1, 1), (cx + r - 1, 4), (cx + r, 3)):
        d.line((x, spring, x, foot), fill=rgba(STONE[tone]))
    d.polygon([(cx - 5, spring - r - 14), (cx + 5, spring - r - 14), (cx + 3, spring - r + 2), (cx - 3, spring - r + 2)], fill=rgba(STONE[4]))
    d.line((cx + 5, spring - r - 14, cx + 3, spring - r + 2), fill=rgba(STONE[1]))
    out = outlined(art)
    ImageDraw.Draw(out).rectangle((cx - r + 2, spring, cx + r - 2, 111), fill=CLEAR)
    return out


def palace():
    """The palace across its square: a long front of honey stone, small round arches in a row under the eaves, a balcony
    with its carved stone over a plain door, and at its right end the tower of brick with its lace of white stone,
    448 x 250. The door is on the sixth tile."""
    art, d = sheet(448, 250)
    foot = 242
    tiles(art, [(8, 62), (346, 62), (352, 74), (0, 74)])
    ashlar(art, (3, 78, 348, foot), HONEY, "front", 0.74, 7, 14, 0.1)
    speckle(art, (3, 78, 348, foot), [HONEY[4], HONEY[1], mix(HONEY[2], (214, 150, 110), 0.5)], 0.05, "front")
    ashlar(art, (3, foot - 16, 348, foot), HONEY, "socle", 0.46, 8, 18, 0.1)
    ashlar(art, (3, 78, 348, 118), HONEY, "attic", 0.84, 10, 26, 0.08)
    d = ImageDraw.Draw(art)
    band(d, 0, 352, 73, STONE, 5)
    for x in range(4, 349, 6):
        d.rectangle((x, 78, x + 2, 80), fill=rgba(HONEY[1]))
    # the gallery: arches two by two, with a slim column between
    for i in range(10):
        x = 13 + i * 34
        for k in (0, 13):
            opening(d, x + k, 88, x + k + 9, 111, STONE, (70, 58, 66, 255), 2)
            d.rectangle((x + k + 1, 104, x + k + 8, 111), fill=(112, 130, 152, 255))
            d.line((x + k + 5, 93, x + k + 5, 111), fill=rgba(STONE[2]))
        d.rectangle((x - 3, 112, x + 25, 114), fill=rgba(STONE[4]))
        d.line((x - 3, 114, x + 25, 114), fill=rgba(STONE[1]))
    band(d, 1, 350, 119, STONE, 5)
    # upstairs, tall windows with a round head; downstairs, small ones behind their bars
    for x in (24, 74, 124, 214, 264, 314):
        opening(d, x, 140, x + 11, 166, STONE, (74, 90, 118, 255), 3)
        d.polygon([(x + 1, 146), (x + 6, 142), (x + 6, 148), (x + 1, 154)], fill=(140, 166, 192, 255))
        d.line((x + 6, 141, x + 6, 166), fill=rgba(STONE[4]))
        d.line((x + 1, 153, x + 10, 153), fill=rgba(STONE[4]))
        d.rectangle((x - 5, 167, x + 16, 169), fill=rgba(STONE[4]))
        d.line((x - 5, 170, x + 16, 170), fill=rgba(HONEY[0]))
        grille(d, x, 200, 12, 16, STONE)
    # the plain round medals between floors
    for x in (104, 250):
        ball(d, (x - 5, 128, x + 5, 138), three(HONEY))
    # the middle: carved stone over a balcony, and under it the door
    d.rectangle((156, 116, 198, 142), fill=rgba(HONEY[1]))
    speckle(art, (156, 116, 198, 142), [(206, 134, 96), (170, 102, 78), HONEY[3], HONEY[0]], 0.5, "carved")
    d = ImageDraw.Draw(art)
    for x in (156, 198):
        d.polygon([(x - 4, 142), (x + 4, 142), (x, 108)], fill=rgba(HONEY[3 if x == 156 else 1]))
    d.polygon([(160, 116), (177, 98), (194, 116)], fill=rgba(HONEY[2]))
    d.line((160, 116, 177, 98), fill=rgba(HONEY[4]), width=2)
    ball(d, (168, 107, 186, 129), three(STONE))
    d.arc((165, 104, 189, 132), 200, 340, fill=rgba(HONEY[4]), width=2)
    for k in range(4):
        d.line((160 + k * 2, 132 + k * 2, 166 + k, 126 + k), fill=rgba(HONEY[4]))
        d.line((194 - k * 2, 132 + k * 2, 188 - k, 126 + k), fill=rgba(HONEY[0]))
    balcony(d, 170, 142, 15, 34, three(STONE))
    opening(d, 168, 204, 186, foot, STONE, rgba(WOOD[2]), 5)
    for x in range(169, 187, 4):
        d.line((x, 212, x, foot), fill=(84, 54, 44, 255))
        d.line((x + 1, 212, x + 1, foot), fill=B(WOOD))
    d.line((177, 206, 177, foot), fill=INK)
    for y in (220, 230):
        d.point([(x, y) for x in range(171, 186, 4)], fill=B(YELLOW))
    d.rectangle((160, foot - 2, 194, foot + 5), fill=rgba(STONE[3]))
    d.line((160, foot - 2, 194, foot - 2), fill=rgba(STONE[4]))
    d.line((160, foot + 2, 194, foot + 2), fill=rgba(STONE[1]))
    # the tower: brick from top to foot, blind arches in the brick, and white stone cut like lace round its roof
    x0, x1 = 352, 442
    bricks(art, (x0, 44, x1, foot), TOWER_BRICK, "tower", 4, 9)
    ashlar(art, (x0, foot - 20, x1, foot), STONE, "tower foot", 0.6, 8, 16, 0.2)
    px = art.load()
    for y in range(44, foot + 1):
        for x in range(x1 - 17, x1 + 1):
            px[x, y] = rgba(mix(px[x, y], (74, 48, 84), 0.34))
    d = ImageDraw.Draw(art)
    for y in range(52, foot - 22, 11):
        for a, b in ((x0, x0 + 8), (x1 - 26, x1 - 18)):
            d.rectangle((a, y, b, y + 5), fill=rgba(STONE[3]))
            d.line((a, y, b, y), fill=rgba(STONE[4]))
            d.line((a, y + 5, b, y + 5), fill=rgba(STONE[1]))
    band(d, x0 - 3, x1 + 3, 40, STONE, 6)
    for x in range(x0 + 2, x1 - 2, 9):
        d.rectangle((x, 28, x + 5, 39), fill=rgba(STONE[3]))
        d.rectangle((x + 2, 31, x + 3, 37), fill=(96, 70, 74, 255))
        d.line((x + 5, 28, x + 5, 39), fill=rgba(STONE[1]))
        d.polygon([(x, 28), (x + 5, 28), (x + 2, 23)], fill=rgba(STONE[4]))
        d.line((x + 6, 34, x + 8, 34), fill=rgba(STONE[2]))
    d.rectangle((x0 - 2, 37, x1 + 2, 39), fill=rgba(STONE[4]))
    for x in (x0 + 1, x1 - 18, x1 - 2):
        pinnacle(d, x, 38, 26, STONE)
    for i in range(6):
        x = x0 + 12 + i * 9
        opening(d, x, 56, x + 5, 74, TOP, (128, 68, 56, 255), 1)
    band(d, x0, x1, 80, STONE, 4)
    for x in (x0 + 18, x0 + 44):
        opening(d, x, 94, x + 10, 124, STONE, (66, 56, 72, 255), 2)
        d.line((x + 5, 98, x + 5, 124), fill=rgba(STONE[2]))
        d.rectangle((x + 1, 114, x + 9, 124), fill=(104, 122, 146, 255))
    band(d, x0, x1, 136, STONE, 3)
    for x in (x0 + 18, x0 + 44):
        grille(d, x, 154, 11, 20, STONE)
        grille(d, x, 196, 11, 18, STONE)
    d.line((x0 + 60, 2, x0 + 60, 26), fill=INK)
    d.line((x0 + 60, 5, x0 + 66, 7), fill=INK)
    d.line((x0 + 57, 11, x0 + 63, 11), fill=INK)
    nest(d, x0 + 30, 27, 2, "palace tower")
    nest(d, 30, 64, 1, "palace west")
    nest(d, 262, 63, 2, "palace east")
    return under(outlined(art), lambda s: s.rectangle((6, foot, 447, 249), fill=SHADOW))


def convent():
    """The convent church next door: a tall gable of pink brick between bands of white stone, its corners of cut stone, a
    doorway with a pediment, a figure in a niche over it and an oval window each side, 224 x 236. The door is on the
    fourth tile."""
    art, d = sheet(224, 236)
    foot, cx = 228, 112
    shape = [(4, foot), (4, 110), (40, 110), (46, 96), (58, 80), (70, 70), (78, 52), (146, 52), (154, 70), (166, 80), (178, 96), (184, 110), (219, 110), (219, foot)]
    whole, _ = sheet(224, 236)
    bricks(whole, (0, 0, 223, foot), PINK_BRICK, "convent", 4, 9)
    mask, m = sheet(224, 236)
    m.polygon(shape, fill=INK)
    art.paste(whole, (0, 0), mask)
    d = ImageDraw.Draw(art)
    for a, b in zip(shape[2:7], shape[3:7]):
        d.line((*a, *b), fill=rgba(STONE[4]), width=3)
    for a, b in zip(shape[7:11], shape[8:12]):
        d.line((*a, *b), fill=rgba(STONE[1]), width=3)
    d.polygon([(72, 52), (cx, 30), (152, 52)], fill=rgba(STONE[3]))
    d.polygon([(86, 49), (cx, 35), (138, 49)], fill=B(PINK_BRICK))
    d.line((72, 52, cx, 30), fill=rgba(STONE[4]), width=2)
    d.line((cx, 30, 152, 52), fill=rgba(STONE[1]), width=2)
    band(d, 72, 152, 52, STONE, 4)
    for y, x0, x1 in ((108, 2, 221), (150, 4, 219)):
        band(d, x0, x1, y, STONE, 6)
    for y in range(116, foot - 14, 10):
        for a, b in ((4, 13), (210, 219)):
            d.rectangle((a, y, b, y + 5), fill=rgba(STONE[4 if a == 4 else 2]))
            d.line((a, y + 5, b, y + 5), fill=rgba(STONE[1]))
    ashlar(art, (4, foot - 14, 219, foot), STONE, "convent foot", 0.62, 7, 18, 0.16)
    d = ImageDraw.Draw(art)
    ball(d, (16, 92, 28, 104), three(STONE))
    d.rectangle((18, 103, 26, 108), fill=rgba(STONE[2]))
    # a framed stone high in the gable, left plain
    d.rectangle((101, 62, 123, 82), fill=rgba(STONE[1]))
    d.rectangle((102, 63, 122, 81), fill=rgba(STONE[3]))
    ball(d, (106, 66, 118, 78), three(STONE))
    # the niche and its figure
    d.polygon([(94, 98), (cx, 86), (130, 98)], fill=rgba(STONE[4]))
    d.line((cx, 86, 130, 98), fill=rgba(STONE[1]), width=2)
    d.rectangle((97, 98, 127, 148), fill=rgba(STONE[3]))
    d.line((127, 98, 127, 148), fill=rgba(STONE[1]))
    opening(d, 104, 104, 120, 144, STONE, (128, 108, 106, 255), 1)
    d.polygon([(107, 143), (117, 143), (115, 120), (109, 120)], fill=rgba(STONE[4]))
    d.line((116, 121, 117, 143), fill=rgba(STONE[1]))
    d.ellipse((109, 112, 115, 119), fill=rgba(STONE[4]))
    for x in (76, 148):
        d.ellipse((x - 9, 118, x + 9, 142), fill=rgba(STONE[3]))
        d.arc((x - 9, 118, x + 9, 142), 0, 110, fill=rgba(STONE[1]))
        d.ellipse((x - 6, 121, x + 6, 139), fill=(66, 56, 72, 255))
        for k in (-3, 0, 3):
            d.line((x + k, 122, x + k, 138), fill=IRONWORK)
        d.line((x - 6, 130, x + 6, 130), fill=IRONWORK)
    # the doorway
    d.pieslice((82, 150, 142, 178), 180, 360, fill=rgba(STONE[3]))
    d.arc((82, 150, 142, 178), 180, 280, fill=rgba(STONE[4]), width=2)
    d.arc((82, 150, 142, 178), 280, 360, fill=rgba(STONE[1]), width=2)
    band(d, 82, 142, 163, STONE, 5)
    ashlar(art, (86, 169, 138, foot), STONE, "doorway", 0.8, 9, 14, 0.2)
    d = ImageDraw.Draw(art)
    opening(d, 97, 176, 127, foot, STONE, rgba(WOOD[2]), 3)
    for x in range(98, 127, 6):
        for y in range(190, foot, 9):
            d.rectangle((x, y, x + 4, y + 6), fill=(96, 62, 48, 255))
            d.line((x, y, x + 4, y), fill=B(WOOD))
    d.line((cx, 177, cx, foot), fill=INK)
    for x in (30, 180):
        d.rectangle((x - 4, 178, x + 16, foot), fill=rgba(STONE[3]))
        band(d, x - 7, x + 19, 174, STONE, 4)
        d.rectangle((x, 184, x + 12, foot), fill=D(WOOD))
        d.line((x + 6, 184, x + 6, foot), fill=INK)
        d.line((x + 1, 184, x + 1, foot), fill=B(WOOD))
        window(d, x + 1, 124, 11, 18, STONE)
    d.rectangle((88, foot - 2, 136, foot + 4), fill=rgba(STONE[4]))
    d.line((88, foot + 1, 136, foot + 1), fill=rgba(STONE[1]))
    d.line((cx, 12, cx, 30), fill=INK, width=2)
    d.line((cx - 5, 18, cx + 6, 18), fill=INK, width=2)
    nest(d, 200, 109, 1, "convent")
    return under(outlined(art), lambda s: s.rectangle((8, foot, 223, 235), fill=SHADOW))


MUSEUM_BRICK = ((226, 178, 130), (202, 150, 104), (154, 108, 78))
MUSEUM_RAMP = ramp5((232, 190, 144), (132, 92, 72))
BLIND = ((248, 218, 170), (234, 198, 148), (200, 158, 114))
BANNER = ((236, 158, 190), (212, 116, 156), (164, 78, 118))
MOUNT = ramp5((250, 232, 190), (142, 112, 88))


def blind_window(art, x, y, w, h, seed):
    """A tall window walled up with paler brick under a flat arch."""
    bricks(art, (x, y, x + w - 1, y + h - 1), BLIND, seed, 3, 6)
    d = ImageDraw.Draw(art)
    d.line((x - 1, y - 1, x + w, y - 1), fill=D(MUSEUM_BRICK))
    d.line((x, y, x, y + h - 1), fill=D(BLIND))
    d.rectangle((x - 2, y + h, x + w + 1, y + h + 1), fill=rgba(STONE[3]))


def banner(d, x, y, w, h):
    """A long pink cloth hung from a bar, with nothing on it but three faint lines."""
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=B(BANNER))
    d.line((x, y, x, y + h - 1), fill=L(BANNER))
    d.line((x + w - 1, y, x + w - 1, y + h - 1), fill=D(BANNER))
    d.line((x - 1, y - 1, x + w, y - 1), fill=IRONWORK)
    d.line((x, y + h - 1, x + w - 1, y + h - 1), fill=D(BANNER))
    for k in range(3):
        d.line((x + 3, y + 26 + k * 4, x + w - 5 - k, y + 26 + k * 4), fill=L(BANNER))


def museum():
    """The museum that was a convent, 288 x 228: at the left the front of its church, a gable of pale brick with its windows
    walled up and the lantern of the dome behind; to the right the long wing of brick with strips of rubble, barred windows
    under small balconies, and the round stone doorway with a ball on its pediment between two pink banners. The door
    is on the sixth tile."""
    art, d = sheet(288, 228)
    foot, eave = 220, 98
    # the dome's lantern, behind the gable
    bricks(art, (78, 40, 112, 100), MUSEUM_BRICK, "drum", 3, 6)
    d = ImageDraw.Draw(art)
    d.rectangle((100, 40, 112, 100), fill=D(MUSEUM_BRICK))
    for x in (83, 92, 103):
        opening(d, x, 48, x + 4, 64, MOUNT, DARK, 1)
    band(d, 74, 116, 38, MOUNT, 4)
    slate(art, 95.5, [(18, 2), (21, 6), (26, 13), (32, 18), (38, 20)])
    d = ImageDraw.Draw(art)
    nest(d, 95, 20, 1, "museum")
    # the wing
    tiles(art, [(100, eave - 24), (279, eave - 24), (285, eave), (100, eave)], 2)
    bricks(art, (100, eave + 1, 283, foot), MUSEUM_BRICK, "wing", 3, 7)
    for i, x in enumerate((106, 130, 214, 236, 259)):
        rubble(art, (x, eave + 10, x + 7, foot - 20), f"strip{i}")
    for y in (eave + 38, eave + 74):
        bricks(art, (100, y, 283, y + 5), MUSEUM_BRICK, f"course{y}", 3, 7)
    ashlar(art, (100, foot - 16, 283, foot), STONE, "museum foot", 0.6, 8, 17, 0.1)
    d = ImageDraw.Draw(art)
    band(d, 98, 285, eave, MOUNT, 4)
    for x in (117, 223, 246, 268):
        balcony(d, x, eave + 9, 10, 23, three(STONE))
        grille(d, x, eave + 60, 10, 24, STONE)
    # the doorway and its banners
    ashlar(art, (154, 152, 198, foot), MOUNT, "museum door", 0.78, 9, 13, 0.14)
    d = ImageDraw.Draw(art)
    opening(d, 163, 164, 189, foot, MOUNT, (52, 38, 50, 255), 4)
    for x0, x1 in ((164, 167), (185, 188)):
        d.rectangle((x0, 182, x1, foot), fill=B(WOOD))
        d.line((x0, 182, x0, foot), fill=L(WOOD))
    d.rectangle((168, 204, 184, foot), fill=(84, 60, 62, 255))
    d.pieslice((157, 130, 195, 168), 180, 360, fill=rgba(MOUNT[3]))
    d.arc((157, 130, 195, 168), 180, 290, fill=rgba(MOUNT[4]), width=2)
    d.arc((157, 130, 195, 168), 290, 360, fill=rgba(MOUNT[1]), width=2)
    d.ellipse((171, 137, 181, 147), fill=rgba(MOUNT[2]))
    d.ellipse((173, 139, 179, 145), fill=rgba(MOUNT[4]))
    band(d, 151, 201, 149, MOUNT, 5)
    for cx, y in ((176, 124), (155, 142), (197, 142)):
        ball(d, (cx - 3, y, cx + 3, y + 6), three(MOUNT))
    banner(d, 139, eave + 12, 12, 70)
    banner(d, 201, eave + 12, 12, 70)
    # the church's front: a gable with curved shoulders, set a step before the wing
    shape = [(4, foot), (4, 96), (14, 90), (24, 74), (30, 62), (54, 44), (78, 62), (84, 74), (94, 90), (104, 96), (104, foot)]
    whole, _ = sheet(288, 228)
    bricks(whole, (0, 0, 120, foot), MUSEUM_BRICK, "church", 3, 7)
    mask, m = sheet(288, 228)
    m.polygon(shape, fill=INK)
    art.paste(whole, (0, 0), mask)
    d = ImageDraw.Draw(art)
    for a, b in zip(shape[1:5], shape[2:6]):
        d.line((*a, *b), fill=rgba(MOUNT[4]), width=2)
    for a, b in zip(shape[5:9], shape[6:10]):
        d.line((*a, *b), fill=rgba(MOUNT[1]), width=2)
    for cx, y in ((54, 35), (8, 85), (100, 85)):
        ball(d, (cx - 3, y, cx + 3, y + 7), three(MOUNT))
    d.ellipse((48, 62, 60, 74), fill=rgba(MOUNT[3]))
    d.ellipse((50, 64, 58, 72), fill=DARK)
    band(d, 4, 104, 97, MUSEUM_RAMP, 3)
    for x in (12, 84):
        for y in (110, 128, 146, 164, 182):
            rubble(art, (x, y, x + 11, y + 9), f"box{x}{y}")
    for x in (30, 64):
        blind_window(art, x, 108, 14, 30, f"high{x}")
        blind_window(art, x, 158, 14, 34, f"low{x}")
    ashlar(art, (4, foot - 20, 104, foot), STONE, "church foot", 0.58, 9, 18, 0.16)
    shade, s = sheet(288, 228)
    s.rectangle((105, 102, 109, foot), fill=(50, 30, 60, 70))
    art.alpha_composite(shade)
    return under(outlined(art), lambda s: s.rectangle((8, foot - 4, 287, 227), fill=SHADOW))


ARCHIVE_WALL = ramp5((234, 222, 196), (150, 122, 104))
RIBBON = ((226, 74, 66, 255), (160, 40, 52, 255))
BONE = ((250, 240, 212, 255), (224, 204, 164, 255), (178, 148, 112, 255))
BOX = ((212, 176, 124, 255), (178, 138, 92, 255), (134, 98, 68, 255))


def bundle(d, x, y, w, h, seed):
    """A pile of old papers tied with a red ribbon, its foot at y + h."""
    rng = random.Random(seed)
    for k in range(0, h, 3):
        a, b = x + rng.randrange(3), x + w - rng.randrange(3)
        d.rectangle((a, y + k, b, y + k + 2), fill=rng.choice((PAPER, CARD, (240, 228, 196, 255))))
        d.line((a, y + k + 2, b, y + k + 2), fill=(178, 152, 120, 255))
    mid = x + w // 2
    d.rectangle((mid - 1, y, mid, y + h - 1), fill=RIBBON[0])
    d.line((mid, y, mid, y + h - 1), fill=RIBBON[1])


def archive():
    """A house given over to papers, 128 x 128: a plain pale front, shelves of bundles behind both windows, one window so full that
    it does not shut, and the door on the third tile, wedged open by boxes."""
    art, d = sheet(128, 128)
    foot, eave = 121, 42
    tiles(art, [(8, 16), (119, 16), (125, eave), (2, eave)], 3)
    d = ImageDraw.Draw(art)
    d.rectangle((6, eave + 1, 121, foot), fill=rgba(ARCHIVE_WALL[3]))
    speckle(art, (7, eave + 2, 120, foot - 15), [rgba(ARCHIVE_WALL[2]), rgba(ARCHIVE_WALL[4])], 0.05, "archive")
    d.rectangle((6, eave + 1, 9, foot), fill=rgba(ARCHIVE_WALL[4]))
    d.rectangle((118, eave + 1, 121, foot), fill=rgba(ARCHIVE_WALL[2]))
    ashlar(art, (6, foot - 14, 121, foot), STONE, "archive foot", 0.6, 7, 15, 0.1)
    d = ImageDraw.Draw(art)
    band(d, 3, 124, eave, STONE, 4)
    for x in (18, 54, 90):
        d.rectangle((x - 2, 52, x + 19, 73), fill=rgba(STONE[3]))
        d.rectangle((x, 54, x + 17, 71), fill=DARK)
        for i, high in enumerate((13, 16, 10)):
            bundle(d, x + 1 + i * 6, 72 - high, 4, high, f"high{x}{i}")
        d.rectangle((x - 3, 73, x + 20, 75), fill=rgba(STONE[2]))
    d.rectangle((16, 84, 49, 108), fill=rgba(STONE[3]))
    d.rectangle((18, 86, 47, 105), fill=DARK)
    for i, high in enumerate((18, 14, 19, 12)):
        bundle(d, 19 + i * 7, 106 - high, 5, high, f"low{i}")
    d.rectangle((15, 106, 50, 108), fill=rgba(STONE[2]))
    bundle(d, 37, 96, 11, 11, "sill")
    ashlar(art, (64, 78, 95, foot), STONE, "archive door", 0.8, 8, 11, 0.12)
    d = ImageDraw.Draw(art)
    d.rectangle((68, 83, 91, foot), fill=(52, 38, 50, 255))
    d.rectangle((68, 83, 73, foot), fill=B(WOOD))
    d.line((68, 83, 68, foot), fill=L(WOOD))
    for y, seed in ((91, "a"), (101, "b"), (111, "c")):
        bundle(d, 80, y, 11, 10, "door" + seed)
    d.rectangle((68, 78, 91, 81), fill=rgba(STONE[4]))
    for x, y in ((99, 107), (101, 94)):
        d.rectangle((x, y, x + 17, y + 13), fill=BOX[0], outline=INK)
        d.rectangle((x + 1, y + 1, x + 16, y + 3), fill=BOX[1])
        d.rectangle((x + 6, y + 6, x + 11, y + 9), fill=PAPER, outline=BOX[2])
    return under(outlined(art), lambda s: s.rectangle((10, foot - 3, 127, 127), fill=SHADOW))


def archive_desk():
    """The folding table of the park under three piles of papers, a mug and an ink pad with its stamp."""
    im, d = table()
    for x, y, w, h in ((6, 2, 13, 18), (22, 8, 12, 12), (41, 2, 14, 18)):
        bundle(d, x, y, w, h, f"desk{x}")
        d.rectangle((x - 1, y - 1, x + w + 1, y + h), outline=INK)
    d.rectangle((35, 15, 39, 20), fill=(112, 170, 196, 255), outline=INK)
    d.rectangle((26, 20, 34, 23), fill=RIBBON[1], outline=INK)
    d.rectangle((16, 19, 21, 22), fill=CARD, outline=CARD_INK)
    d.line((17, 20, 20, 20), fill=PAPER_LINE)
    return im


def archive_desk_note():
    """The desk while its keeper is out: a folded white note stands on the papers in the middle."""
    im = archive_desk()
    d = ImageDraw.Draw(im)
    d.rectangle((20, 3, 36, 15), fill=(252, 250, 240, 255), outline=INK)
    for y, last in ((6, 33), (9, 31), (12, 27)):
        d.line((23, y, last, y), fill=RIBBON[1] if y == 6 else CARD_INK)
    return im


def _thing(draw):
    """A thing of the bag, 16 x 16, with its ink line."""
    art, d = sheet(16, 16)
    draw(d)
    return outlined(art)


def _bone_leg(d):
    light, mid, dark = BONE
    d.line((5, 11, 10, 5), fill=mid, width=3)
    d.line((5, 10, 9, 5), fill=light)
    for x, y in ((2, 9), (4, 12), (9, 2), (11, 5)):
        d.ellipse((x, y, x + 3, y + 2), fill=light if y < 8 else mid)
    d.point([(8, 8), (7, 9), (12, 7), (5, 13)], fill=dark)


def _shell(d):
    light, mid, dark = BONE
    d.pieslice((1, 3, 14, 20), 180, 360, fill=mid)
    d.arc((1, 3, 14, 20), 180, 280, fill=light)
    d.polygon([(6, 5), (9, 5), (11, 8), (9, 11), (6, 11), (4, 8)], outline=dark, fill=light)
    d.line((1, 12, 14, 12), fill=dark)
    d.line((12, 5, 11, 8), fill=dark)
    d.polygon([(12, 12), (14, 9), (15, 12)], fill=CLEAR)


def _rib(d):
    light, mid, dark = BONE
    d.arc((2, 2, 18, 20), 170, 285, fill=mid, width=3)
    d.arc((2, 2, 18, 20), 180, 285, fill=light)
    d.rectangle((9, 9, 14, 12), fill=PAPER)
    d.line((10, 10, 13, 10), fill=PAPER_LINE)
    d.line((8, 5, 11, 8), fill=dark)


def _file(d):
    d.rectangle((2, 3, 13, 13), fill=CARD)
    d.rectangle((2, 2, 7, 3), fill=CARD)
    d.line((2, 13, 13, 13), fill=BOX[1])
    d.rectangle((7, 3, 8, 13), fill=RIBBON[0])
    d.line((2, 8, 13, 8), fill=RIBBON[0])
    d.ellipse((9, 9, 12, 12), outline=(70, 90, 170, 255))


def standing_stork():
    """A stork on the lawn, at the size it has beside a person, 36 x 44."""
    art, d = sheet(36, 44)
    white, grey = (252, 252, 246, 255), (206, 208, 214, 255)
    for x in (14, 19):
        d.line((x, 27, x, 40), fill=(206, 66, 48, 255), width=2)
        d.line((x - 3, 40, x + 1, 40), fill=(170, 48, 44, 255))
    d.ellipse((7, 14, 27, 29), fill=white)
    d.arc((7, 14, 27, 29), 30, 150, fill=grey, width=2)
    d.polygon([(16, 18), (33, 24), (32, 28), (20, 27)], fill=(46, 42, 60, 255))
    d.line((17, 19, 31, 25), fill=(92, 90, 112, 255))
    d.line((10, 19, 9, 9), fill=white, width=5)
    d.ellipse((5, 3, 14, 11), fill=white)
    d.point((8, 6), fill=INK)
    d.polygon([(5, 6), (0, 11), (1, 13), (7, 9)], fill=(226, 84, 50, 255))
    return grounded(outlined(art), (6, 36, 30, 43))


def orchard_tree():
    """A small round fruit tree in blossom, 56 x 68."""
    art, d = sheet(56, 68)
    rng = random.Random("orchard")
    d.rectangle((25, 40, 30, 63), fill=B(WOOD))
    d.line((25, 40, 25, 63), fill=L(WOOD))
    d.line((30, 40, 30, 63), fill=D(WOOD))
    spots = [(rng.gauss(28, 11), rng.gauss(24, 8)) for _ in range(120)]
    spots = [(round(x), round(y)) for x, y in spots if ((x - 28) / 23) ** 2 + ((y - 24) / 18) ** 2 < 1]
    for x, y in spots:
        d.ellipse((x - 5, y - 3, x + 5, y + 5), fill=(70, 118, 72, 255))
    for x, y in sorted(spots, key=lambda at: -at[1]):
        lit = (y - 24) / 18 + (x - 28) / 30 + rng.uniform(-0.4, 0.4)
        d.ellipse((x - 3, y - 3, x + 3, y + 1), fill=(120, 172, 88, 255) if lit < 0 else (92, 146, 78, 255))
        if rng.random() < 0.75:
            d.ellipse((x - 1, y - 3, x + 1, y - 1), fill=(255, 240, 244, 255) if lit < 0.3 else (240, 200, 212, 255))
    return grounded(outlined(art), (12, 57, 44, 66))


PICTURES = {
    "palacio_14": (BUILDINGS, palace), "bernardas_7": (BUILDINGS, convent),
    "muralla_oeste_12": (BUILDINGS, wall_west), "muralla_este_14": (BUILDINGS, wall_east),
    "arco_bernardo": (BUILDINGS, arch), "museo_9": (BUILDINGS, museum),
    "archivo_4": (BUILDINGS, archive), "mesa_archivo": (OBJECTS, archive_desk), "mesa_archivo_nota": (OBJECTS, archive_desk_note),
    "fosil_pata": (OBJECTS, lambda: _thing(_bone_leg)), "fosil_caparazon": (OBJECTS, lambda: _thing(_shell)),
    "fosil_costilla": (OBJECTS, lambda: _thing(_rib)), "expediente": (OBJECTS, lambda: _thing(_file)),
    "ciguena": (OBJECTS, standing_stork), "frutal": (OBJECTS, orchard_tree),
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
