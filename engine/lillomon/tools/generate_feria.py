"""The pictures of the Feria del Lago, stamp 10, drawn by code: the closed fairground at night with its ghost
train, booths, cable-car hut, kiosk, carousel and big wheel, and what stands about between them.

  .venv/bin/python engine/lillomon/tools/generate_feria.py [name ...]   (no names: all; from anywhere)

Drawn with the helpers of kit.py at the world's grain: three tones a material lit from the top
left and an outline round each silhouette. The colours are the day's: the game lays the night's blue over
them, so only a few bulbs are drawn lit and the rest are grey glass. The fair is invented and nothing on it
carries a word. Nothing is read from outside the repo, and the noise is seeded, so a run makes the same files.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import (ASSETS, B, BRASS, CHARCOAL, CLEAR, D, GALVANISED, INK, IRON, L, PALE_WOOD, PURPLE, RED,  # noqa: E402
                 TEAL, WARM_GLASS, WARM_GLASS_LIGHT, WOOD, WOOD_INK, YELLOW, awning, ball, block, grounded,
                 outlined, rgba, sheet)

NIGHT_BOARD = ((96, 88, 150), (70, 62, 120), (50, 44, 92))
CREAM = ((252, 244, 222), (234, 220, 188), (196, 178, 146))
STEEL = ((236, 238, 244), (190, 196, 210), (130, 138, 158))
PINK = ((250, 160, 190), (226, 110, 150), (170, 70, 110))
KIOSK_GREEN = ((120, 190, 120), (70, 146, 92), (44, 100, 70))
CABIN_RED = ((240, 120, 96), (210, 80, 64), (150, 52, 50))
DOUGH_GOLD = ((250, 210, 120), (226, 160, 70), (170, 104, 44))
SUGAR = (255, 252, 240, 255)
TUNNEL = (26, 22, 38, 255)
GLASS = (104, 140, 170, 255)
GLASS_LIGHT = (160, 196, 220, 255)
GLOW = (255, 210, 120)


def bulb(d, x, y, on):
    """A 3 x 3 bulb with its top-left pixel at (x, y): a warm near-white core when lit, grey glass when off."""
    if on:
        corners, edges, core = (236, 150, 60, 255), (255, 208, 100, 255), (255, 252, 226, 255)
    else:
        corners, edges, core = (84, 82, 96, 255), (122, 120, 136, 255), (128, 126, 142, 255)
    d.point([(x, y), (x + 2, y), (x, y + 2), (x + 2, y + 2)], fill=corners)
    d.point([(x + 1, y), (x, y + 1), (x + 2, y + 1), (x + 1, y + 2)], fill=edges)
    d.point((x + 1, y + 1), fill=core)
    if not on:
        d.point((x, y + 1), fill=(176, 176, 190, 255))


def glow(art, x, y, r=4, share=0.4):
    """Warms the solid pixels round (x, y) as a lit bulb would, fading out at `r`."""
    px = art.load()
    for yy in range(y - r, y + r + 1):
        for xx in range(x - r, x + r + 1):
            if not (0 <= xx < art.width and 0 <= yy < art.height):
                continue
            c = px[xx, yy]
            dist = math.hypot(xx - x, yy - y)
            if c[3] == 255 and dist <= r and c[:3] != INK[:3]:
                t = share * (1 - dist / (r + 1))
                px[xx, yy] = tuple(round(a + (b - a) * t) for a, b in zip(c[:3], GLOW)) + (255,)


def bulbs(art, points, lit):
    """A bulb at each point, lit where its index is in `lit`, the lit ones glowing on what is round them."""
    d = ImageDraw.Draw(art)
    for i, (x, y) in enumerate(points):
        if i in lit:
            glow(art, x + 1, y + 1)
    for i, (x, y) in enumerate(points):
        bulb(d, x, y, i in lit)


def planks(d, box, m, width=6, seed="planks"):
    """Vertical boards in the base tone of `m`, a dark seam between them and a light left edge."""
    x0, y0, x1, y1 = box
    rng = random.Random(seed)
    d.rectangle(box, fill=B(m))
    for x in range(x0, x1 + 1, width):
        d.line((x, y0, x, y1), fill=D(m))
        if x + 1 <= x1:
            d.line((x + 1, y0, x + 1, y1), fill=L(m))
        if rng.random() < 0.5:
            k = rng.randint(y0 + 2, max(y0 + 2, y1 - 2))
            d.point((min(x + 3, x1), k), fill=D(m))


def shutter(d, x0, y0, x1, y1, m=GALVANISED, lock=True):
    """A rolled-down shutter: its box on top, the guides at the sides, the slats and a bottom bar."""
    d.rectangle((x0 - 1, y0 - 1, x1 + 1, y1 + 1), fill=INK)
    block(d, (x0, y0, x1, y0 + 4), m)
    d.line((x0, y0 + 5, x1, y0 + 5), fill=INK)
    for y in range(y0 + 6, y1 - 2):
        d.line((x0 + 2, y, x1 - 2, y), fill=(L, B, B, D)[(y - y0 - 6) % 4](m))
    for x in (x0, x1 - 1):
        d.line((x, y0 + 6, x, y1), fill=D(m))
        d.line((x + (1 if x == x0 else -0), y0 + 6, x + (1 if x == x0 else -0), y1), fill=INK)
    d.rectangle((x0 + 2, y1 - 2, x1 - 2, y1), fill=D(m))
    d.line((x0 + 2, y1 - 2, x1 - 2, y1 - 2), fill=INK)
    if lock:
        cx = (x0 + x1) // 2
        d.rectangle((cx - 2, y1 - 3, cx + 1, y1 + 1), fill=INK)
        d.rectangle((cx - 1, y1 - 2, cx, y1), fill=B(BRASS))
        d.arc((cx - 2, y1 - 6, cx + 1, y1 - 1), 180, 360, fill=D(IRON))


def deck(d, x0, x1, y0, y1, m=WOOD):
    """The low wooden platform a ride or booth stands on, along the bottom of the picture."""
    d.rectangle((x0, y0, x1, y1), fill=INK)
    d.rectangle((x0 + 1, y0 + 1, x1 - 1, y1 - 1), fill=B(m))
    d.line((x0 + 1, y0 + 1, x1 - 1, y0 + 1), fill=L(m))
    for x in range(x0 + 7, x1, 12):
        d.line((x, y0 + 2, x, y1 - 1), fill=D(m))


def star(d, cx, cy, r, fill, inner=0.45):
    """A five-pointed star, point up."""
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * inner
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    d.polygon(pts, fill=fill)


def bat(d, cx, cy, s=1):
    """A small cartoon bat, wings spread, in ink with lighter wing bones."""
    w = [(cx - 6 * s, cy - 2 * s), (cx - 3 * s, cy - 1 * s), (cx - 1 * s, cy - 2 * s), (cx, cy - 1 * s),
         (cx + 1 * s, cy - 2 * s), (cx + 3 * s, cy - 1 * s), (cx + 6 * s, cy - 2 * s), (cx + 5 * s, cy + 1 * s),
         (cx + 3 * s, cy), (cx + 2 * s, cy + 2 * s), (cx, cy + 1 * s), (cx - 2 * s, cy + 2 * s), (cx - 3 * s, cy),
         (cx - 5 * s, cy + 1 * s)]
    d.polygon(w, fill=(30, 26, 40, 255))
    d.point([(cx - 1, cy - 1), (cx + 1, cy - 1)], fill=(255, 220, 120, 255))


# ---------------------------------------------------------------- buildings


def ghost_train():
    """The front of a ghost-train ride: purple and charcoal boards, a tunnel mouth with rails in the middle
    tile as its door, a cardboard moon and bats on the roof board, a row of bulbs mostly off, 160 x 112."""
    art, d = sheet(160, 112)
    # the roof board, jagged like torn card, and the moon standing up behind it
    d.ellipse((22, 1, 48, 27), fill=(250, 232, 150, 255))
    d.ellipse((30, -3, 56, 23), fill=CLEAR)
    d.arc((22, 1, 48, 27), 100, 250, fill=(214, 186, 96, 255))
    d.point([(27, 10), (26, 15), (29, 19)], fill=(214, 186, 96, 255))
    d.rectangle((33, 20, 35, 30), fill=B(PALE_WOOD))
    board = [(14, 34), (18, 16), (30, 20), (44, 10), (60, 16), (80, 6), (100, 16), (116, 10), (130, 20), (142, 16),
             (146, 34)]
    d.polygon(board, fill=B(NIGHT_BOARD))
    d.line(board[:-1], fill=L(NIGHT_BOARD))
    rng = random.Random("ghost-train-stars")
    for _ in range(14):
        x, y = rng.randint(24, 136), rng.randint(18, 30)
        if art.getpixel((x, y)) == B(NIGHT_BOARD):
            d.point((x, y), fill=(220, 214, 250, 255))
    for cx, cy, s in ((62, 24, 1), (84, 16, 2), (106, 25, 1), (124, 22, 1)):
        bat(d, cx, cy, s)
    # the facade: purple boards between charcoal bands, its top cut in teeth
    teeth = [(4, 40)]
    for x in range(4, 156, 8):
        teeth += [(x, 36), (x + 4, 32), (x + 8, 36)]
    teeth += [(155, 40), (155, 104), (4, 104)]
    d.polygon(teeth, fill=B(PURPLE))
    planks(d, (5, 40, 154, 100), PURPLE, 7, "ghost-train-boards")
    d.rectangle((4, 34, 155, 41), fill=B(CHARCOAL))
    d.line((4, 34, 155, 34), fill=L(CHARCOAL))
    d.line((4, 41, 155, 41), fill=INK)
    d.rectangle((4, 96, 155, 103), fill=B(CHARCOAL))
    d.line((4, 96, 155, 96), fill=INK)
    d.line((4, 97, 155, 97), fill=L(CHARCOAL))
    # a sheet ghost painted on the left, a web and its spider on the right
    d.rounded_rectangle((18, 50, 46, 86), radius=12, fill=INK)
    d.rounded_rectangle((19, 51, 45, 86), radius=11, fill=rgba(CREAM[0]))
    for x in range(19, 46, 7):
        d.polygon([(x, 86), (x + 3, 91), (x + 6, 86)], fill=rgba(CREAM[0]))
        d.line((x + 3, 91, x + 6, 86), fill=INK)
        d.line((x, 86, x + 3, 91), fill=INK)
    d.line((44, 56, 44, 84), fill=rgba(CREAM[2]))
    d.ellipse((25, 62, 29, 68), fill=INK)
    d.ellipse((35, 62, 39, 68), fill=INK)
    d.ellipse((29, 72, 35, 79), fill=INK)
    d.point([(26, 63), (36, 63)], fill=(255, 255, 255, 255))
    for a in range(0, 100, 18):
        t = math.radians(a)
        d.line((154, 42, 154 - 40 * math.cos(t), 42 + 40 * math.sin(t)), fill=rgba(CREAM[1]))
    for r in (12, 22, 32):
        d.arc((154 - r, 42 - r, 154 + r, 42 + r), 90, 180, fill=rgba(CREAM[1]))
    d.line((128, 42, 128, 66), fill=rgba(CREAM[1]))
    d.ellipse((124, 66, 132, 73), fill=(30, 26, 40, 255))
    for k in (-1, 1):
        for j in range(3):
            d.line((128 + k * 3, 68 + j * 2, 128 + k * 7, 66 + j * 3), fill=(30, 26, 40, 255))
    d.point([(126, 68), (129, 68)], fill=(255, 90, 90, 255))
    # the tunnel mouth in the middle tile, painted fangs over it, the rails running in
    d.rectangle((62, 60, 97, 104), fill=INK)
    d.pieslice((62, 42, 97, 78), 180, 360, fill=INK)
    d.rectangle((64, 60, 95, 104), fill=B(CHARCOAL))
    d.pieslice((64, 44, 95, 76), 180, 360, fill=L(CHARCOAL))
    d.rectangle((67, 62, 92, 104), fill=TUNNEL)
    d.pieslice((67, 47, 92, 77), 180, 360, fill=TUNNEL)
    for x in range(69, 91, 5):
        d.polygon([(x, 56 if x in (69, 89) else 51), (x + 4, 56 if x in (69, 89) else 51), (x + 2, 61)],
                  fill=rgba(CREAM[0]))
    for y, half in ((76, 3), (84, 5), (92, 7), (100, 9)):
        d.line((79 - half - 2, y, 80 + half + 2, y), fill=(70, 52, 46, 255))
    d.line((77, 72, 70, 104), fill=STEEL[0] + (255,))
    d.line((82, 72, 89, 104), fill=STEEL[0] + (255,))
    d.line((76, 72, 69, 104), fill=rgba(STEEL[2]))
    d.line((83, 72, 90, 104), fill=rgba(STEEL[2]))
    # the bulbs along the band, a few lit
    bulbs(art, [(x, 36) for x in range(8, 152, 9)], {2, 7, 11})
    art = outlined(art)
    d = ImageDraw.Draw(art)
    deck(d, 0, 159, 103, 111, CHARCOAL)
    for y, half in ((105, 11), (109, 13)):
        d.line((79 - half - 2, y, 80 + half + 2, y), fill=(70, 52, 46, 255))
    d.line((69, 104, 67, 111), fill=STEEL[0] + (255,))
    d.line((90, 104, 92, 111), fill=STEEL[0] + (255,))
    return art


def booth(art, top_colour, stripes, lit, seed, shutter_top=46, slit=False, board_pictures=None):
    """A fair booth 160 x 112 with its shutter down: a painted top board, a striped awning, the shutter over
    the counter and a panelled front, a row of bulbs along the board."""
    d = ImageDraw.Draw(art)
    d.rectangle((6, 8, 153, 30), fill=B(top_colour))
    d.line((6, 8, 153, 8), fill=L(top_colour))
    d.line((6, 30, 153, 30), fill=D(top_colour))
    d.rectangle((8, 30, 151, 104), fill=B(CREAM))
    if board_pictures:
        board_pictures(d)
    awning(d, 4, 155, 30, shutter_top - 2, *stripes)
    shutter(d, 12, shutter_top, 147, 88)
    if slit:
        d.rectangle((14, 89, 145, 91), fill=TUNNEL)
        d.line((14, 89, 145, 89), fill=(12, 10, 18, 255))
    d.rectangle((6, 90 + (2 if slit else 0), 153, 94 + (2 if slit else 0)), fill=B(WOOD))
    d.line((6, 90 + (2 if slit else 0), 153, 90 + (2 if slit else 0)), fill=L(WOOD))
    d.line((6, 94 + (2 if slit else 0), 153, 94 + (2 if slit else 0)), fill=INK)
    lower = 95 + (2 if slit else 0)
    d.rectangle((8, lower, 151, 104), fill=B(top_colour))
    for x in range(8, 152, 24):
        d.rectangle((x + 3, lower + 2, x + 20, 102), fill=D(top_colour))
        d.line((x + 3, lower + 2, x + 20, lower + 2), fill=INK)
    for x in (6, 153):
        d.rectangle((x - 1, 8, x + 1, 104), fill=B(PALE_WOOD))
    d.rectangle((6, 6, 153, 7), fill=B(PALE_WOOD))
    bulbs(art, [(x, 3) for x in range(10, 150, 10)], lit)
    out = outlined(art)
    d = ImageDraw.Draw(out)
    deck(d, 0, 159, 104, 111, PALE_WOOD)
    return out


def shooting_gallery():
    """A shooting-gallery booth, shutter down, under a red and cream awning; a painted target and two
    painted ducks on its board, no door, 160 x 112."""
    def pictures(d):
        for r, c in ((10, INK), (9, rgba(CREAM[0])), (7, B(RED)), (5, rgba(CREAM[0])), (3, B(RED))):
            d.ellipse((80 - r, 19 - r, 80 + r, 19 + r), fill=c)
        for cx in (34, 126):
            d.ellipse((cx - 8, 14, cx + 6, 26), fill=INK)
            d.ellipse((cx - 7, 15, cx + 5, 25), fill=B(YELLOW))
            d.ellipse((cx + 1, 10, cx + 9, 18), fill=INK)
            d.ellipse((cx + 2, 11, cx + 8, 17), fill=B(YELLOW))
            d.polygon([(cx + 8, 13), (cx + 12, 14), (cx + 8, 16)], fill=(240, 130, 50, 255))
            d.point((cx + 6, 13), fill=INK)
            d.line((cx - 6, 21, cx + 3, 21), fill=D(YELLOW))
        for x in (52, 108):
            star(d, x, 19, 5, L(YELLOW))
    art, _ = sheet(160, 112)
    return booth(art, ((226, 92, 80), (196, 60, 56), (140, 40, 44)), ((200, 52, 52), (250, 240, 220)), {3, 9},
                 "tiro", board_pictures=pictures)


def churros_stall():
    """A fried-dough stall, shutter down, under a yellow awning: a painted loop of dough on its board, a big
    fryer chimney rising at the right, 160 x 112."""
    def pictures(d):
        d.rectangle((50, 10, 110, 28), fill=D(YELLOW))
        d.rectangle((51, 11, 109, 27), fill=B(YELLOW))
        loop = [(66 + 14 * math.cos(t) * (1 - 0.3 * math.sin(t)), 19 + 7 * math.sin(2 * t) / 1.6)
                for t in [i * math.pi / 40 for i in range(81)]]
        for w, c in ((7, INK), (5, B(DOUGH_GOLD))):
            d.line(loop, fill=c, width=w, joint="curve")
        d.line([(x, y - 1) for x, y in loop], fill=L(DOUGH_GOLD), width=1)
        for i, (x, y) in enumerate(loop[::5]):
            d.point((round(x) + (i % 2), round(y) + 1), fill=SUGAR)
        d.line((88, 26, 104, 12), fill=INK, width=5)
        d.line((88, 26, 104, 12), fill=B(DOUGH_GOLD), width=3)
        d.line((89, 24, 103, 12), fill=L(DOUGH_GOLD))
        for x, y in ((22, 14), (30, 22), (130, 16), (138, 24)):
            d.ellipse((x - 3, y - 3, x + 3, y + 3), fill=INK)
            d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=SUGAR)
    art, _ = sheet(160, 112)
    art = booth(art, ((250, 200, 90), (236, 160, 50), (180, 110, 40)), ((236, 186, 40), (252, 246, 226)), {5, 11},
                "churros", board_pictures=pictures)
    # the fryer's flue, a wide steel pipe from the awning up past the roof, a rain hood on top and a collar
    d = ImageDraw.Draw(art)
    d.rectangle((126, 6, 143, 40), fill=INK)
    for x in range(127, 143):
        tone = L(STEEL) if x < 130 else D(STEEL) if x > 139 else B(STEEL)
        d.line((x, 7, x, 39), fill=tone)
    for y in (16, 28):
        d.rectangle((125, y, 144, y + 2), fill=INK)
        d.line((126, y + 1, 143, y + 1), fill=D(STEEL))
    d.polygon([(120, 6), (134, 0), (135, 0), (149, 6)], fill=INK)
    d.polygon([(122, 5), (134, 1), (135, 1), (147, 5)], fill=B(STEEL))
    d.line((122, 5, 134, 1), fill=L(STEEL))
    return art


def raffle_booth():
    """A raffle booth, shutter down with a thin dark slit under it, teal and pink, a painted prize drum and gift
    boxes on its board, its row of bulbs all dark, 160 x 112."""
    def pictures(d):
        d.ellipse((66, 11, 94, 27), fill=INK)
        d.ellipse((67, 12, 93, 26), fill=B(BRASS))
        for x in range(70, 92, 4):
            d.line((x, 12, x, 26), fill=D(BRASS))
        d.line((80, 26, 74, 29), fill=INK)
        d.line((80, 26, 86, 29), fill=INK)
        d.line((94, 19, 99, 19), fill=INK)
        d.line((99, 19, 99, 23), fill=INK)
        for x, c in ((24, PINK), (42, YELLOW), (112, YELLOW), (130, PINK)):
            d.rectangle((x - 1, 13, x + 11, 27), fill=INK)
            d.rectangle((x, 14, x + 10, 26), fill=B(c))
            d.line((x + 5, 14, x + 5, 26), fill=rgba(CREAM[0]))
            d.line((x, 19, x + 10, 19), fill=rgba(CREAM[0]))
            d.ellipse((x + 2, 10, x + 5, 14), outline=rgba(CREAM[0]))
            d.ellipse((x + 5, 10, x + 8, 14), outline=rgba(CREAM[0]))
    art, _ = sheet(160, 112)
    return booth(art, TEAL, ((226, 110, 150), (252, 244, 228)), set(), "tombola", slit=True, board_pictures=pictures)


def cable_car_hut():
    """The hut of an old cable car: a small station of ribbed sheet metal and glass with the door in the
    middle tile, the bull wheel on its roof, a cabin hanging at the right and the cable leaving up off the
    picture, 160 x 112."""
    art, d = sheet(160, 112)
    # the hut
    d.rectangle((40, 44, 155, 104), fill=B(GALVANISED))
    for x in range(40, 156, 3):
        d.line((x, 44, x, 104), fill=(L, B, D)[(x - 40) % 3](GALVANISED))
    d.polygon([(34, 46), (40, 36), (155, 36), (159, 46)], fill=B(CABIN_RED))
    d.line((40, 36, 155, 36), fill=L(CABIN_RED))
    d.line((34, 46, 159, 46), fill=D(CABIN_RED))
    # the windows each side of the door
    for x0, x1 in ((46, 60), (100, 120), (126, 148)):
        d.rectangle((x0 - 1, 54, x1 + 1, 80), fill=INK)
        d.rectangle((x0, 55, x1, 79), fill=GLASS)
        d.line((x0, 55, x1, 55), fill=GLASS_LIGHT)
        d.line((x0 + 2, 57, x0 + 6, 61), fill=GLASS_LIGHT)
        d.line(((x0 + x1) // 2, 55, (x0 + x1) // 2, 79), fill=INK)
        d.rectangle((x0 - 2, 80, x1 + 2, 82), fill=D(GALVANISED))
    # the door on the middle tile, glazed, a lamp lit over it
    d.rectangle((67, 58, 92, 104), fill=INK)
    d.rectangle((68, 59, 91, 104), fill=B(CABIN_RED))
    d.line((68, 59, 68, 104), fill=L(CABIN_RED))
    d.rectangle((71, 62, 88, 84), fill=INK)
    d.rectangle((72, 63, 87, 83), fill=GLASS)
    d.line((72, 63, 87, 63), fill=GLASS_LIGHT)
    d.line((79, 63, 79, 83), fill=INK)
    d.rectangle((72, 88, 87, 100), fill=D(CABIN_RED))
    d.point((89, 92), fill=B(BRASS))
    d.rectangle((76, 50, 83, 53), fill=INK)
    d.rectangle((77, 51, 82, 52), fill=D(IRON))
    # the bull wheel on the roof, on a steel stand
    d.polygon([(56, 36), (62, 24), (74, 24), (80, 36)], fill=B(STEEL))
    d.line((56, 36, 62, 24), fill=L(STEEL))
    d.ellipse((54, 12, 82, 30), fill=INK)
    d.ellipse((56, 14, 80, 28), fill=B(IRON))
    d.ellipse((60, 17, 76, 25), fill=D(IRON))
    d.ellipse((65, 19, 71, 23), fill=B(BRASS))
    # the cable from the wheel up and off the picture, and a cabin hanging from it
    cable = [(0, 2), (56, 21)]
    d.line(cable, fill=INK, width=2)
    d.line([(0, 8), (56, 25)], fill=INK, width=1)
    hx = 18
    hy = round(2 + hx * 19 / 56)
    d.rectangle((hx - 3, hy - 2, hx + 3, hy + 2), fill=INK)
    d.rectangle((hx - 2, hy - 1, hx + 2, hy + 1), fill=B(IRON))
    d.line((hx, hy + 2, hx, hy + 14), fill=INK, width=2)
    d.rectangle((4, hy + 14, 32, hy + 40), fill=B(CABIN_RED))
    d.polygon([(6, hy + 14), (10, hy + 11), (26, hy + 11), (30, hy + 14)], fill=L(CABIN_RED))
    d.rectangle((7, hy + 18, 29, hy + 28), fill=GLASS)
    d.line((7, hy + 18, 29, hy + 18), fill=GLASS_LIGHT)
    d.line((18, hy + 18, 18, hy + 28), fill=INK)
    d.line((4, hy + 40, 32, hy + 40), fill=D(CABIN_RED))
    d.line((32, hy + 14, 32, hy + 40), fill=D(CABIN_RED))
    d.rectangle((4, hy + 31, 32, hy + 33), fill=rgba(CREAM[0]))
    bulbs(art, [(78, 47)] + [(x, 40) for x in (46, 98, 112, 126, 140)], {0})
    art = outlined(art.transpose(Image.Transpose.FLIP_LEFT_RIGHT))
    d = ImageDraw.Draw(art)
    deck(d, 0, 159, 104, 111, ((214, 208, 196), (176, 168, 156), (128, 120, 114)))
    return art


def kiosk():
    """A park kiosk, open and lit: a green iron frame under a scalloped zinc roof, a wall panel, the lit
    counter window, the door in the third tile and another panel (B W D B), 128 x 96."""
    art, d = sheet(128, 96)
    # the roof, a low dome with a finial and a scalloped fringe
    d.ellipse((58, 0, 69, 9), fill=B(BRASS))
    d.point((61, 2), fill=L(BRASS))
    d.polygon([(10, 26), (34, 10), (94, 10), (118, 26)], fill=B(KIOSK_GREEN))
    d.line((34, 10, 94, 10), fill=L(KIOSK_GREEN))
    for x in range(36, 94, 8):
        d.line((x, 11, x - (x - 64) // 3, 25), fill=D(KIOSK_GREEN))
    d.rectangle((4, 24, 123, 30), fill=B(KIOSK_GREEN))
    d.line((4, 24, 123, 24), fill=L(KIOSK_GREEN))
    for x in range(4, 124, 6):
        d.pieslice((x, 27, x + 6, 33), 0, 180, fill=B(KIOSK_GREEN))
    # the body: panels, the window and the door between green posts
    d.rectangle((8, 33, 119, 90), fill=B(CREAM))
    for x0 in (8, 100):
        d.rectangle((x0 + 4, 40, x0 + 19, 84), fill=INK)
        d.rectangle((x0 + 5, 41, x0 + 18, 83), fill=B(KIOSK_GREEN))
        d.rectangle((x0 + 7, 43, x0 + 16, 81), fill=D(KIOSK_GREEN))
        star(d, x0 + 11.5, 60, 4, L(YELLOW))
    d.rectangle((33, 38, 63, 74), fill=INK)
    d.rectangle((34, 39, 62, 73), fill=WARM_GLASS)
    d.rectangle((34, 39, 62, 44), fill=WARM_GLASS_LIGHT)
    for y in (52, 64):
        d.line((34, y, 62, y), fill=B(WOOD))
    for i, (x, c) in enumerate(((36, PINK), (42, YELLOW), (48, TEAL), (55, RED))):
        d.rectangle((x, 46, x + 4, 51), fill=B(c))
        d.point((x + 1, 47), fill=L(c))
    for x in (37, 45, 53):
        d.ellipse((x, 57, x + 6, 63), fill=(240, 160, 90, 255))
        d.point((x + 2, 58), fill=WARM_GLASS_LIGHT)
    d.rectangle((30, 74, 66, 78), fill=B(WOOD))
    d.line((30, 74, 66, 74), fill=L(WOOD))
    d.line((30, 78, 66, 78), fill=INK)
    d.rectangle((68, 38, 91, 90), fill=INK)
    d.rectangle((69, 39, 90, 90), fill=B(KIOSK_GREEN))
    d.line((69, 39, 69, 90), fill=L(KIOSK_GREEN))
    d.rectangle((72, 42, 87, 64), fill=WARM_GLASS)
    d.line((72, 42, 87, 42), fill=WARM_GLASS_LIGHT)
    d.rectangle((72, 68, 87, 86), fill=D(KIOSK_GREEN))
    d.point((88, 72), fill=B(BRASS))
    for x in (8, 31, 65, 94, 117):
        d.rectangle((x, 31, x + 2, 90), fill=B(KIOSK_GREEN))
        d.line((x, 31, x, 90), fill=L(KIOSK_GREEN))
        d.line((x + 2, 31, x + 2, 90), fill=D(KIOSK_GREEN))
    glow(art, 48, 56, r=24, share=0.25)
    bulbs(art, [(x, 34) for x in range(14, 116, 12)], {0, 1, 2, 3, 5, 6, 7, 8})
    art = outlined(art)
    d = ImageDraw.Draw(art)
    deck(d, 2, 125, 89, 95, ((214, 208, 196), (176, 168, 156), (128, 120, 114)))
    return art


def horse(d, x, y, coat, saddle):
    """A carousel horse facing left in a 26 x 22 box from (x, y): head up on an arched neck, the front legs
    tucked high, the hind legs down, a flowing tail and a saddle where its pole passes."""
    mane = (coat[2][0] * 3 // 4, coat[2][1] * 3 // 4, coat[2][2] * 3 // 4, 255)
    d.polygon([(x + 21, y + 8), (x + 25, y + 11), (x + 25, y + 18), (x + 22, y + 13)], fill=mane)
    for (a, b) in (((18, 15), (18, 21)), ((21, 14), (23, 20))):
        d.line((x + a[0], y + a[1], x + b[0], y + b[1]), fill=D(coat), width=2)
        d.point((x + b[0], y + b[1]), fill=INK)
    for (a, k, b) in (((8, 14), (4, 16), (6, 19)), ((11, 15), (8, 18), (10, 21))):
        d.line((x + a[0], y + a[1], x + k[0], y + k[1]), fill=B(coat), width=2)
        d.line((x + k[0], y + k[1], x + b[0], y + b[1]), fill=B(coat), width=2)
        d.point((x + b[0], y + b[1]), fill=INK)
    ball(d, (x + 6, y + 7, x + 23, y + 16), coat)
    d.polygon([(x + 6, y + 13), (x + 4, y + 6), (x + 6, y + 2), (x + 11, y + 3), (x + 12, y + 10)], fill=B(coat))
    d.polygon([(x, y + 6), (x + 4, y + 1), (x + 8, y + 1), (x + 7, y + 6), (x + 3, y + 9), (x, y + 8)], fill=B(coat))
    d.line((x + 4, y + 2, x + 7, y + 2), fill=L(coat))
    d.line((x + 5, y + 6, x + 5, y + 11), fill=L(coat))
    d.polygon([(x + 7, y - 1), (x + 8, y - 3), (x + 9, y + 1)], fill=B(coat))
    d.line((x + 8, y + 1, x + 12, y + 8), fill=mane, width=2)
    d.point((x + 3, y + 3), fill=INK)
    d.point((x, y + 7), fill=INK)
    d.line((x + 1, y + 4, x + 7, y + 5), fill=B(saddle))
    d.rectangle((x + 12, y + 6, x + 18, y + 10), fill=B(saddle))
    d.line((x + 12, y + 6, x + 18, y + 6), fill=L(saddle))
    d.line((x + 15, y + 11, x + 15, y + 15), fill=D(saddle))


def twisted_pole(d, x, y0, y1):
    """A two-pixel golden pole wound with a spiral stripe."""
    for y in range(y0, y1 + 1):
        d.point((x, y), fill=(L, L, D, B)[y % 4](BRASS))
        d.point((x + 1, y), fill=(L, L, D, B)[(y + 1) % 4](BRASS))


def carousel():
    """A carousel, stopped: a striped red and cream canopy with a ring of bulbs, three of them out, and four
    horses on twisted golden poles over a round platform, 128 x 128."""
    art, d = sheet(128, 128)
    # the canopy, a cone of fanned stripes, a flag on top
    d.line((64, 2, 64, 10), fill=B(BRASS))
    d.polygon([(65, 2), (72, 4), (65, 6)], fill=B(RED))
    apex, base = (64, 10), 42
    for i in range(16):
        xa, xb = 6 + i * 116 / 16, 6 + (i + 1) * 116 / 16
        colour = B(RED) if i % 2 == 0 else rgba(CREAM[1])
        d.polygon([apex, (xa, base), (xb, base)], fill=colour)
    d.line((64, 10, 6, 42), fill=L(RED))
    d.line((64, 10, 122, 42), fill=D(RED))
    d.ellipse((58, 6, 70, 14), fill=B(BRASS))
    d.point((61, 8), fill=L(BRASS))
    # the valance, scalloped, with its ring of bulbs
    d.rectangle((4, 42, 123, 52), fill=B(CREAM))
    d.line((4, 42, 123, 42), fill=L(CREAM))
    for x in range(4, 124, 8):
        d.pieslice((x, 48, x + 8, 56), 0, 180, fill=B(RED) if (x // 8) % 2 == 0 else rgba(CREAM[1]))
    # the centre drum with its mirrors, behind the horses
    d.rectangle((40, 54, 87, 104), fill=B(PURPLE))
    for x in range(42, 86, 11):
        d.rectangle((x, 58, x + 8, 76), fill=INK)
        d.rectangle((x + 1, 59, x + 7, 75), fill=GLASS_LIGHT)
        d.line((x + 2, 60, x + 4, 62), fill=(240, 246, 250, 255))
        d.rectangle((x, 82, x + 8, 100), fill=D(PURPLE))
    d.line((40, 54, 40, 104), fill=L(PURPLE))
    d.line((87, 54, 87, 104), fill=D(PURPLE))
    # the platform
    d.ellipse((2, 98, 125, 122), fill=B(PALE_WOOD))
    d.ellipse((2, 98, 125, 116), fill=L(PALE_WOOD))
    d.rectangle((2, 108, 125, 112), fill=B(PALE_WOOD))
    d.pieslice((2, 102, 125, 122), 0, 180, fill=D(PALE_WOOD))
    d.ellipse((6, 100, 121, 114), fill=L(PALE_WOOD))
    # four horses, stopped at different heights on their poles
    for (px, hy, coat, saddle) in ((22, 66, CREAM, RED), (50, 78, ((210, 160, 110), (176, 120, 78), (122, 80, 52)), TEAL),
                                   (80, 64, ((214, 212, 222), (172, 170, 184), (124, 122, 140)), PINK),
                                   (110, 76, ((120, 92, 84), (86, 64, 60), (60, 44, 44)), YELLOW)):
        twisted_pole(d, px, 53, 108)
        horse(d, px - 15, hy, coat, saddle)
        twisted_pole(d, px, hy + 5, hy + 12)
    ring = [(round(6 + i * 112 / 13), 45) for i in range(14)]
    bulbs(art, ring, set(range(14)) - {3, 8, 11})
    art = outlined(art)
    return art


CABIN_COLOURS = [RED, ((255, 170, 80), (236, 120, 40), (184, 80, 34)), YELLOW, KIOSK_GREEN, TEAL,
                 ((120, 160, 236), (76, 116, 208), (50, 78, 158)), PURPLE, PINK]


def big_wheel():
    """A big wheel seen from the front: a double rim with bracing, spokes, eight cabins of different colours,
    bulbs along the rim mostly off, standing on an A frame over a base with its control hut, 160 x 224."""
    art, d = sheet(160, 224)
    cx, cy, r = 80, 80, 70
    # the A frame behind the wheel
    for foot in (26, 134):
        d.line((cx, cy, foot, 206), fill=INK, width=6)
        d.line((cx, cy, foot, 206), fill=B(STEEL), width=4)
        d.line((cx - 1, cy, foot - 1, 206), fill=L(STEEL), width=1)
    d.line((48, 150, 112, 150), fill=INK, width=4)
    d.line((48, 150, 112, 150), fill=B(STEEL), width=2)
    # spokes and the double rim with its zigzag bracing
    for k in range(16):
        t = math.radians(k * 22.5 + 11.25)
        ex, ey = cx + r * math.cos(t), cy + r * math.sin(t)
        d.line((cx, cy, ex, ey), fill=INK, width=3)
    for k in range(16):
        t = math.radians(k * 22.5 + 11.25)
        ex, ey = cx + r * math.cos(t), cy + r * math.sin(t)
        d.line((cx, cy, ex, ey), fill=B(STEEL), width=1)
    for rr, w in ((r + 1, 5), (r - 8, 4)):
        d.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), outline=INK, width=w)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=B(STEEL), width=3)
    d.arc((cx - r, cy - r, cx + r, cy + r), 150, 300, fill=L(STEEL), width=1)
    d.ellipse((cx - r + 7, cy - r + 7, cx + r - 7, cy + r - 7), outline=B(STEEL), width=2)
    pts = []
    for k in range(49):
        t = math.radians(k * 7.5)
        rr = r - 1 if k % 2 == 0 else r - 7
        pts.append((cx + rr * math.cos(t), cy + rr * math.sin(t)))
    d.line(pts, fill=D(STEEL), width=1)
    # the hub
    d.ellipse((cx - 11, cy - 11, cx + 11, cy + 11), fill=INK)
    ball(d, (cx - 10, cy - 10, cx + 10, cy + 10), STEEL)
    d.ellipse((cx - 4, cy - 4, cx + 4, cy + 4), fill=B(RED))
    # the bulbs on the rim, a few lit
    rim = [(round(cx + (r - 1) * math.cos(math.radians(k * 15))) - 1, round(cy + (r - 1) * math.sin(math.radians(k * 15))) - 1)
           for k in range(24)]
    bulbs(art, rim, {1, 9, 14, 20})
    # the base: a boarding platform, its steps and the control hut
    d.rectangle((10, 204, 150, 223), fill=INK)
    d.rectangle((11, 205, 149, 222), fill=B(((214, 208, 196), (176, 168, 156), (128, 120, 114))))
    d.line((11, 205, 149, 205), fill=(232, 228, 218, 255))
    for x in range(20, 150, 14):
        d.line((x, 206, x, 222), fill=(150, 142, 132, 255))
    d.rectangle((60, 196, 100, 205), fill=INK)
    d.rectangle((61, 197, 99, 204), fill=B(PALE_WOOD))
    d.line((61, 197, 99, 197), fill=L(PALE_WOOD))
    d.rectangle((112, 176, 146, 205), fill=INK)
    d.rectangle((113, 177, 145, 205), fill=B(CREAM))
    d.rectangle((110, 172, 148, 178), fill=INK)
    d.rectangle((111, 173, 147, 177), fill=B(RED))
    d.line((111, 173, 147, 173), fill=L(RED))
    d.rectangle((117, 182, 133, 194), fill=INK)
    d.rectangle((118, 183, 132, 193), fill=WARM_GLASS)
    d.line((118, 183, 132, 183), fill=WARM_GLASS_LIGHT)
    d.rectangle((136, 184, 143, 205), fill=INK)
    d.rectangle((137, 185, 142, 205), fill=B(WOOD))
    glow(art, 125, 188, r=10, share=0.3)
    # the eight cabins, hanging from the rim
    for k in range(8):
        t = math.radians(k * 45 - 90)
        hx, hy = round(cx + r * math.cos(t)), round(cy + r * math.sin(t))
        m = CABIN_COLOURS[k]
        d.line((hx, hy, hx, hy + 5), fill=INK, width=2)
        d.rectangle((hx - 9, hy + 5, hx + 9, hy + 21), fill=INK)
        d.rectangle((hx - 8, hy + 6, hx + 8, hy + 20), fill=B(m))
        d.rectangle((hx - 8, hy + 6, hx + 8, hy + 8), fill=L(m))
        d.rectangle((hx - 6, hy + 10, hx + 6, hy + 15), fill=GLASS)
        d.line((hx - 6, hy + 10, hx + 6, hy + 10), fill=GLASS_LIGHT)
        d.line((hx, hy + 10, hx, hy + 15), fill=INK)
        d.line((hx - 8, hy + 20, hx + 8, hy + 20), fill=D(m))
        d.line((hx + 8, hy + 6, hx + 8, hy + 20), fill=D(m))
    return art


# ---------------------------------------------------------------- objects


def plush_heap():
    """A heap of invented plush prizes: two plain bears, a yellow star and a blue fish, 32 x 36."""
    art, d = sheet(32, 36)
    brown = ((214, 160, 110), (180, 124, 80), (130, 86, 56))
    pink = PINK
    # the brown bear at the back
    for ex in (6, 15):
        ball(d, (ex, 4, ex + 6, 10), brown)
    ball(d, (7, 6, 20, 18), brown)
    ball(d, (6, 15, 21, 30), brown)
    d.ellipse((11, 12, 16, 16), fill=L(brown))
    d.point([(11, 10), (16, 10)], fill=INK)
    d.point((13, 13), fill=INK)
    # the pink bear in front at the right
    for ex in (18, 26):
        ball(d, (ex, 12, ex + 5, 17), pink)
    ball(d, (18, 14, 30, 25), pink)
    ball(d, (17, 23, 30, 34), pink)
    d.ellipse((22, 19, 26, 23), fill=L(pink))
    d.point([(21, 18), (27, 18)], fill=INK)
    d.point((24, 20), fill=INK)
    # the fish lying at the front left, the star leaning on it
    d.ellipse((1, 25, 15, 33), fill=D(((120, 160, 236), (76, 116, 208), (50, 78, 158))))
    d.ellipse((1, 25, 14, 31), fill=B(((120, 160, 236), (76, 116, 208), (50, 78, 158))))
    d.polygon([(13, 29), (19, 24), (19, 34)], fill=B(((120, 160, 236), (76, 116, 208), (50, 78, 158))))
    d.point((4, 27), fill=INK)
    d.line((8, 26, 8, 31), fill=L(((120, 160, 236), (76, 116, 208), (50, 78, 158))))
    star(d, 15, 21, 6, B(YELLOW))
    star(d, 14, 20, 3, L(YELLOW))
    d.point([(13, 21), (16, 21)], fill=INK)
    art = outlined(art)
    return grounded(art, (1, 32, 30, 35))


def cardboard_witch():
    """A cardboard cut-out of a cartoon witch on a wooden stand, one arm raised, no broom, the card's brown
    edge showing, 32 x 36."""
    art, d = sheet(32, 36)
    card = ((214, 176, 120), (184, 144, 92), (140, 104, 64))
    # the stand behind: a prop leg and a foot
    d.rectangle((5, 31, 22, 34), fill=B(WOOD))
    d.line((5, 31, 22, 31), fill=L(WOOD))
    d.polygon([(19, 31), (23, 24), (23, 31)], fill=D(WOOD))
    # the card silhouette, thickened to show its edge
    hat = [(9, 10), (14, 0), (16, 1), (17, 10), (21, 10), (21, 12), (5, 12), (5, 10)]
    body = [(8, 18), (18, 18), (22, 32), (4, 32)]
    for dx in (1,):
        d.polygon([(x + dx, y + 1) for x, y in hat], fill=D(card))
        d.polygon([(x + dx, y + 1) for x, y in body], fill=D(card))
        d.ellipse((8 + dx, 10, 18 + dx, 20), fill=D(card))
        d.line((18 + dx, 20, 25 + dx, 9), fill=D(card), width=3)
    d.line((18, 20, 25, 9), fill=(150, 90, 170, 255), width=3)
    d.ellipse((23, 4, 28, 9), fill=(164, 214, 140, 255))
    d.point([(24, 4), (26, 3), (28, 4)], fill=(164, 214, 140, 255))
    d.polygon(body, fill=(130, 80, 160, 255))
    d.line((8, 18, 4, 32), fill=(160, 110, 190, 255))
    d.polygon([(10, 22), (16, 22), (17, 25), (9, 25)], fill=(250, 170, 70, 255))
    d.ellipse((8, 10, 18, 20), fill=(164, 214, 140, 255))
    d.point((9, 12), fill=(196, 236, 176, 255))
    d.polygon([(4, 17), (8, 12), (9, 20)], fill=(70, 50, 80, 255))
    d.polygon([(17, 12), (19, 17), (16, 19)], fill=(70, 50, 80, 255))
    d.polygon(hat, fill=(60, 44, 80, 255))
    d.line((5, 11, 21, 11), fill=(250, 170, 70, 255))
    d.line((14, 0, 10, 9), fill=(96, 76, 120, 255))
    d.point([(11, 14), (15, 14)], fill=INK)
    d.line((12, 17, 14, 17), fill=INK)
    d.point((14, 15), fill=(120, 180, 100, 255))
    d.line((7, 29, 19, 29), fill=(100, 60, 130, 255))
    d.point([(7, 26), (20, 27)], fill=D(card))
    art = outlined(art)
    return grounded(art, (4, 32, 29, 35))


def cauldron():
    """A round iron cauldron on three stubby legs, brimming with a glowing green brew and bubbles, 32 x 36."""
    art, d = sheet(32, 36)
    green = ((190, 255, 150), (120, 230, 100), (70, 170, 80))
    for x in (6, 15, 23):
        d.rectangle((x, 30, x + 2, 33), fill=B(IRON))
    ball(d, (2, 13, 29, 33), IRON)
    d.ellipse((2, 11, 29, 18), fill=D(IRON))
    d.ellipse((4, 12, 27, 17), fill=B(green))
    d.ellipse((6, 12, 20, 15), fill=L(green))
    for (x, y, s) in ((8, 8, 3), (17, 7, 4), (23, 10, 2), (12, 3, 2), (21, 2, 2)):
        d.ellipse((x, y, x + s, y + s), fill=B(green))
        d.point((x + 1, y + 1) if s > 2 else (x, y), fill=(240, 255, 230, 255))
    d.polygon([(4, 16), (6, 22), (8, 16)], fill=B(green))
    d.polygon([(22, 16), (23, 20), (25, 16)], fill=B(green))
    d.rectangle((1, 15, 30, 17), fill=INK)
    block(d, (1, 15, 30, 16), IRON)
    d.line((4, 15, 12, 15), fill=(160, 220, 150, 255))
    art = outlined(art)
    px = art.load()
    for y in range(0, 36):
        for x in range(32):
            if px[x, y][3] == 0 and y < 16 and math.hypot(x - 15, y - 12) < 13:
                px[x, y] = (150, 255, 140, round(70 * (1 - math.hypot(x - 15, y - 12) / 13)))
    return grounded(art, (1, 32, 30, 35))


def coaster_car():
    """A parked roller-coaster car seen from the side: a red rounded nose, a seat with its lap bar, wheels on
    a short piece of rail, 32 x 36."""
    art, d = sheet(32, 36)
    d.rounded_rectangle((2, 14, 29, 28), radius=5, fill=D(CABIN_RED))
    d.rounded_rectangle((2, 14, 28, 26), radius=5, fill=B(CABIN_RED))
    d.polygon([(2, 20), (1, 26), (8, 27)], fill=B(CABIN_RED))
    d.line((5, 15, 24, 15), fill=L(CABIN_RED))
    d.rounded_rectangle((19, 9, 26, 16), radius=2, fill=B(CHARCOAL))
    d.line((20, 9, 25, 9), fill=L(CHARCOAL))
    d.line((12, 11, 18, 11), fill=B(STEEL), width=2)
    d.line((12, 11, 12, 15), fill=B(STEEL), width=2)
    d.ellipse((2, 17, 5, 20), fill=B(YELLOW))
    d.rectangle((3, 20, 27, 22), fill=B(YELLOW))
    d.line((3, 20, 27, 20), fill=L(YELLOW))
    star(d, 10, 21, 3, rgba(CREAM[0]))
    for x in (6, 21):
        d.ellipse((x, 26, x + 5, 31), fill=D(IRON))
        d.ellipse((x + 1, 27, x + 3, 29), fill=B(STEEL))
    d.rectangle((0, 31, 31, 33), fill=B(STEEL))
    d.line((0, 31, 31, 31), fill=L(STEEL))
    art = outlined(art)
    return grounded(art, (0, 33, 31, 35))


def trestle():
    """A section of wooden trestle under a steel rail, the edge of a tier of track, that tiles sideways: no
    outline at its sides, the bracing meeting itself across the seam, 32 x 36."""
    art, d = sheet(32, 36)
    wood = WOOD
    # the rail and the ties on the top beam
    d.rectangle((0, 0, 31, 3), fill=INK)
    d.rectangle((0, 1, 31, 2), fill=B(STEEL))
    d.line((0, 1, 31, 1), fill=L(STEEL))
    d.rectangle((0, 4, 31, 9), fill=INK)
    for x in range(0, 32, 8):
        d.rectangle((x, 4, x + 5, 5), fill=D(wood))
    d.rectangle((0, 6, 31, 9), fill=B(wood))
    d.line((0, 6, 31, 6), fill=L(wood))
    d.line((0, 9, 31, 9), fill=D(wood))
    d.line((0, 10, 31, 10), fill=WOOD_INK)
    # the posts, the cross braces and the bottom sill
    for x in (6, 22):
        d.rectangle((x - 1, 10, x + 3, 33), fill=WOOD_INK)
        d.rectangle((x, 10, x + 2, 33), fill=B(wood))
        d.line((x, 10, x, 33), fill=L(wood))
    for x0, x1 in ((0, 16), (16, 32)):
        d.line((x0, 12, x1 - 1, 30), fill=WOOD_INK, width=3)
        d.line((x0, 30, x1 - 1, 12), fill=WOOD_INK, width=3)
    for x0, x1 in ((0, 16), (16, 32)):
        d.line((x0, 12, x1 - 1, 30), fill=D(wood), width=1)
        d.line((x0, 30, x1 - 1, 12), fill=B(wood), width=1)
    for x in (6, 22):
        d.rectangle((x, 13, x + 2, 29), fill=B(wood))
        d.line((x, 13, x, 29), fill=L(wood))
        d.point((x + 1, 21), fill=B(IRON))
    d.rectangle((0, 30, 31, 35), fill=WOOD_INK)
    d.rectangle((0, 31, 31, 34), fill=B(wood))
    d.line((0, 31, 31, 31), fill=L(wood))
    return art


def generator_set():
    """A generator set, switched off: a yellow tube frame round a grey engine, a fuel tank on top, a muffler,
    a dark dial and a pull cord with its handle, 32 x 36."""
    art, d = sheet(32, 36)
    d.rectangle((4, 12, 27, 30), fill=B(IRON))
    ball(d, (6, 15, 18, 27), ((150, 150, 164), (112, 112, 126), (76, 76, 90)))
    d.ellipse((9, 18, 15, 24), fill=D(IRON))
    d.rectangle((19, 16, 26, 22), fill=B(CHARCOAL))
    d.ellipse((20, 17, 24, 21), fill=(40, 40, 50, 255))
    d.line((22, 19, 23, 18), fill=(200, 200, 210, 255))
    d.rectangle((19, 24, 26, 28), fill=D(STEEL))
    for x in range(20, 26, 2):
        d.line((x, 25, x, 27), fill=INK)
    d.rounded_rectangle((6, 4, 25, 12), radius=3, fill=B(RED))
    d.line((8, 5, 22, 5), fill=L(RED))
    d.rectangle((18, 2, 21, 4), fill=B(CHARCOAL))
    for (a, b) in (((3, 10), (3, 31)), ((28, 10), (28, 31)), ((3, 10), (28, 10)), ((3, 31), (28, 31))):
        d.line((a, b), fill=B(YELLOW), width=2)
    d.line((3, 10, 28, 10), fill=L(YELLOW))
    d.line((3, 10, 3, 31), fill=L(YELLOW))
    d.line((5, 22, 1, 25), fill=(40, 40, 50, 255))
    d.rectangle((0, 25, 2, 27), fill=B(CHARCOAL))
    art = outlined(art)
    return grounded(art, (1, 32, 30, 35))


def raffle_shutter():
    """A raffle booth's front one tile wide as an obstacle: a teal frame, the shutter down, a thin dark slit
    under it, a pink counter and three dark bulbs on top, 32 x 36."""
    art, d = sheet(32, 36)
    d.rectangle((1, 1, 30, 35), fill=B(TEAL))
    d.line((1, 1, 30, 1), fill=L(TEAL))
    d.line((1, 1, 1, 35), fill=L(TEAL))
    d.line((30, 1, 30, 35), fill=D(TEAL))
    awning(d, 0, 31, 5, 11, (226, 110, 150), (252, 244, 228))
    shutter(d, 4, 12, 27, 24, lock=False)
    d.rectangle((4, 25, 27, 26), fill=TUNNEL)
    d.rectangle((2, 27, 29, 29), fill=B(PINK))
    d.line((2, 27, 29, 27), fill=L(PINK))
    d.line((2, 29, 29, 29), fill=INK)
    d.rectangle((4, 30, 27, 34), fill=D(TEAL))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    for x in (6, 14, 22):
        bulb(d, x, 1, False)
    return grounded(art, (0, 33, 31, 35))


def turnstile():
    """A fair turnstile: a red pillar with a brass cap and a three-armed rotor at its side, 32 x 36."""
    art, d = sheet(32, 36)
    d.rectangle((4, 8, 14, 33), fill=B(RED))
    d.line((4, 8, 4, 33), fill=L(RED))
    d.line((14, 8, 14, 33), fill=D(RED))
    block(d, (3, 5, 15, 8), BRASS)
    d.rectangle((6, 12, 12, 16), fill=B(CHARCOAL))
    d.line((7, 14, 11, 14), fill=TUNNEL)
    d.rectangle((6, 20, 12, 22), fill=D(RED))
    hx, hy = 17, 17
    for a in (0, 120, 240):
        t = math.radians(a)
        ex, ey = hx + 13 * math.cos(t), hy + 13 * math.sin(t) * 0.7 + (6 if a == 0 else 0)
        if a == 0:
            ex, ey = 30, 17
        d.line((hx, hy, ex, ey), fill=B(STEEL), width=2)
        d.point((round(ex), round(ey)), fill=D(STEEL))
    d.line((hx, hy - 1, 30, hy - 1), fill=L(STEEL))
    d.ellipse((hx - 3, hy - 3, hx + 3, hy + 3), fill=B(STEEL))
    d.point((hx - 1, hy - 1), fill=L(STEEL))
    d.rectangle((2, 32, 16, 34), fill=B(IRON))
    art = outlined(art)
    return grounded(art, (1, 32, 30, 35))

RAIL = ((236, 96, 78), (200, 55, 45), (132, 36, 44))
LATTICE = ((178, 184, 196), (132, 138, 154), (88, 92, 112))
TRAIN = ((255, 176, 84), (240, 132, 44), (176, 84, 36))


def coaster_track():
    """The line of the ride from left to right, a point every pixel or so: the station, the lift hill, the first
    drop, the loop and the brake run."""
    line = []

    def run(points):
        for (ax, ay), (bx, by) in zip(points, points[1:]):
            steps = max(2, int(math.hypot(bx - ax, by - ay)))
            for i in range(steps):
                t = i / steps
                ease = (1 - math.cos(t * math.pi)) / 2
                line.append((ax + (bx - ax) * t, ay + (by - ay) * ease))
    run([(8, 152), (44, 152), (196, 26), (212, 22), (228, 26), (292, 156), (320, 158), (348, 158)])
    for i in range(0, 721):
        a = math.radians(90 + i / 2)
        line.append((348 + i / 24 - 60 * math.cos(a), 98 + 60 * math.sin(a)))
    run([(378, 158), (408, 158), (440, 152), (504, 152)])
    return line


def coaster():
    """The ride that hangs over the top deck: a red rail that climbs, drops and turns a whole loop, on grey lattice
    towers, with an orange train of three cars near the top of the climb, 512 x 192. Its foot is the
    scaffold under the deck, so it is seen through and walked under."""
    art, d = sheet(512, 192)
    track = coaster_track()
    foot = 190
    # the towers stand under the outer run of the track, never inside the loop
    for x in list(range(20, 300, 34)) + list(range(424, 500, 34)):
        top = min(y for tx, y in track if abs(tx - x) < 3) + 5
        if foot - top < 10:
            continue
        for side in (-4, 4):
            d.line((x + side, top, x + side, foot), fill=rgba(LATTICE[1]), width=2)
            d.line((x + side, top, x + side, foot), fill=rgba(LATTICE[0] if side < 0 else LATTICE[2]))
        for y in range(int(top), foot - 8, 10):
            d.line((x - 4, y, x + 4, y + 9), fill=rgba(LATTICE[2]))
            d.line((x + 4, y, x - 4, y + 9), fill=rgba(LATTICE[1]))
        d.rectangle((x - 7, foot - 3, x + 7, foot), fill=rgba(LATTICE[2]))
    # two legs hold the loop from outside
    for x0, x1 in ((300, 322), (440, 418)):
        d.line((x0, foot, x1, 110), fill=rgba(LATTICE[1]), width=3)
        d.line((x0, foot, x1, 110), fill=rgba(LATTICE[0]))
    # the rail: two red tubes with ties between them and a dark spine under
    for i, (x, y) in enumerate(track):
        nx, ny = track[min(i + 1, len(track) - 1)]
        px_, py_ = track[max(i - 1, 0)]
        dx, dy = nx - px_, ny - py_
        long = math.hypot(dx, dy) or 1.0
        ox, oy = -dy / long, dx / long
        if oy > 0:
            ox, oy = -ox, -oy
        for off, tone in ((3.2, RAIL[2]), (2.2, RAIL[2]), (0.0, RAIL[1]), (-1.0, RAIL[0]), (-3.0, RAIL[1]), (-4.0, RAIL[0])):
            art.putpixel((max(0, min(511, round(x + ox * off))), max(0, min(191, round(y + oy * off)))), rgba(tone))
        if i % 9 == 0:
            for off in (-2.0, 1.0):
                art.putpixel((max(0, min(511, round(x + ox * off))), max(0, min(191, round(y + oy * off)))), rgba(RAIL[2]))
    # the train, on the climb
    at = [i for i, (x, y) in enumerate(track) if 120 < x < 190 and i < 300]
    for car in range(3):
        x, y = track[at[0] + 8 + car * 24]
        nx, ny = track[at[0] + 20 + car * 24]
        slope = math.atan2(ny - y, nx - x)
        body = Image.new("RGBA", (26, 20), CLEAR)
        b = ImageDraw.Draw(body)
        b.rounded_rectangle((1, 6, 24, 15), 4, fill=rgba(TRAIN[1]), outline=rgba(INK[:3]))
        b.line((3, 7, 20, 7), fill=rgba(TRAIN[0]))
        b.rectangle((3, 13, 22, 14), fill=rgba(TRAIN[2]))
        b.rectangle((8, 3, 15, 7), fill=rgba((66, 70, 92)))
        b.ellipse((9, 0, 14, 5), fill=rgba((236, 200, 170)), outline=rgba(INK[:3]))
        for wx in (5, 18):
            b.ellipse((wx - 2, 15, wx + 2, 19), fill=rgba((52, 52, 66)))
        body = body.rotate(-math.degrees(slope), resample=Image.NEAREST, expand=True)
        art.alpha_composite(body, (round(x - body.width / 2 + 6 * math.sin(slope)), round(y - body.height / 2 - 9)))
    return outlined(art)

BLUE = ((130, 176, 240), (76, 120, 210), (48, 76, 156))
WHITEWASH = ((255, 252, 244), (238, 230, 220), (196, 186, 184))


def fair_gate():
    """The gate of the fair, a front of painted boards as wide as a street and as tall as four people: two towers with domed caps
    and flags, a wide open arch between two painted panels, waves of the lake over it under a moon, and bulbs along every
    edge, half of them lit. Its opening is two tiles wide, 256 x 208."""
    art, d = sheet(256, 208)

    def arch(x, r, top):
        return top + r - math.sqrt(max(0, r * r - x * x))
    # the panels, their caps stepping up to the middle
    for x in range(28, 228):
        t = abs(x - 127.5) / 100
        crest = round(40 + 34 * t + 5 * math.sin(t * 15))
        d.line((x, crest, x, 203), fill=B(PURPLE))
        d.line((x, crest, x, crest + 3), fill=L(BRASS))
        d.line((x, crest + 4, x, crest + 5), fill=D(BRASS))
    for x in range(28, 228, 10):
        for y in range(96, 203):
            if art.getpixel((x, y))[3]:
                d.point((x, y), fill=D(PURPLE))
    # the lake over the arch: rows of waves, a moon and its stars
    for row, tone in enumerate((D(BLUE), B(BLUE), L(BLUE))):
        for x in range(50, 206):
            y = 78 + row * 7 + round(2.4 * math.sin(x / 5.0 + row * 2))
            if (x - 127.5) ** 2 / 78 ** 2 < 1:
                d.line((x, y, x, y + 6), fill=tone)
    d.ellipse((112, 50, 142, 80), fill=B(BRASS))
    d.ellipse((112, 50, 138, 76), fill=L(YELLOW))
    d.ellipse((121, 46, 147, 72), fill=B(PURPLE))
    for x, y, r in ((92, 66, 5), (164, 66, 5), (76, 82, 4), (180, 82, 4), (140, 58, 3)):
        star(d, x, y, r, L(YELLOW))
    # the painted panels at each side: a horse and a wheel, each in its frame
    for x0 in (34, 172):
        d.rounded_rectangle((x0, 122, x0 + 50, 190), 8, fill=INK)
        d.rounded_rectangle((x0 + 2, 124, x0 + 48, 188), 7, fill=B(TEAL))
        d.rounded_rectangle((x0 + 2, 124, x0 + 48, 140), 7, fill=L(TEAL))
        d.rectangle((x0 + 2, 178, x0 + 48, 184), fill=D(TEAL))
    twisted_pole(d, 59, 126, 184)
    horse(d, 44, 144, CREAM, RED)
    for r, tone in ((21, INK), (19, L(CREAM)), (16, B(TEAL))):
        d.ellipse((197 - r, 153 - r, 197 + r, 153 + r), fill=tone)
    for k in range(8):
        a = math.radians(45 * k)
        ex, ey = 197 + 18 * math.cos(a), 153 + 18 * math.sin(a)
        d.line((197, 153, ex, ey), fill=L(CREAM), width=2)
        d.ellipse((ex - 4, ey - 4, ex + 4, ey + 4), fill=INK)
        d.ellipse((ex - 3, ey - 3, ex + 3, ey + 3), fill=B(CABIN_COLOURS_GATE[k % 4]))
    d.line((197, 156, 184, 184), fill=L(CREAM), width=3)
    d.line((197, 156, 210, 184), fill=L(CREAM), width=3)
    # the open arch
    hole = Image.new("L", art.size, 0)
    h = ImageDraw.Draw(hole)
    for x in range(-34, 35):
        h.line((128 + x, round(arch(x, 36, 106)), 128 + x, 207), fill=255)
    rim = Image.new("L", art.size, 0)
    h = ImageDraw.Draw(rim)
    for x in range(-42, 43):
        h.line((128 + x, round(arch(x, 43, 98)), 128 + x, 203), fill=255)
    art.paste(B(RED), (0, 0), rim)
    d = ImageDraw.Draw(art)
    for k in range(0, 13):
        a = math.radians(180 + 15 * k)
        d.line((128 + 36 * math.cos(a), 141 + 36 * math.sin(a), 128 + 43 * math.cos(a), 141 + 43 * math.sin(a)), fill=L(CREAM), width=4)
    for y in range(146, 203, 14):
        for x0 in (86, 163):
            d.rectangle((x0, y, x0 + 7, y + 6), fill=L(CREAM))
    art.paste(CLEAR, (0, 0), hole)
    # the two towers
    d = ImageDraw.Draw(art)
    for x0 in (2, 222):
        d.rectangle((x0, 62, x0 + 31, 203), fill=INK)
        for x in range(x0 + 1, x0 + 31):
            for y in range(63, 203):
                tone = RED if ((x - x0) + (y - 63)) // 9 % 2 == 0 else CREAM
                d.point((x, y), fill=(L if x < x0 + 6 else D if x > x0 + 25 else B)(tone))
        d.rectangle((x0 - 1, 56, x0 + 32, 63), fill=INK)
        d.rectangle((x0, 57, x0 + 31, 62), fill=B(BRASS))
        d.line((x0, 57, x0 + 31, 57), fill=L(BRASS))
        d.pieslice((x0 + 1, 26, x0 + 30, 86), 180, 360, fill=B(BLUE))
        d.pieslice((x0 + 4, 28, x0 + 16, 84), 180, 360, fill=L(BLUE))
        d.pieslice((x0 + 23, 30, x0 + 30, 84), 180, 360, fill=D(BLUE))
        d.line((x0 + 15, 6, x0 + 15, 27), fill=B(BRASS), width=2)
        d.polygon([(x0 + 17, 6), (x0 + 30, 11), (x0 + 17, 16)], fill=B(YELLOW))
        d.rectangle((x0 - 1, 196, x0 + 32, 203), fill=INK)
        d.rectangle((x0, 197, x0 + 31, 202), fill=B(PALE_WOOD))
    art = outlined(art)
    edge = [(x, round(40 + 34 * abs(x - 127.5) / 100 + 5 * math.sin(abs(x - 127.5) / 100 * 15)) - 4) for x in range(38, 220, 11)]
    ring = [(round(128 + 40 * math.cos(math.radians(a))) - 1, round(141 + 40 * math.sin(math.radians(a))) - 1) for a in range(180, 361, 18)]
    posts = [(x0 + 14, y) for x0 in (2, 222) for y in range(72, 194, 14)]
    every = edge + ring + posts
    bulbs(art, every, {i for i in range(len(every)) if i % 5 not in (1, 3)})
    return art


CABIN_COLOURS_GATE = [RED, YELLOW, BLUE, PINK]


def bumper_car(d, x, y, m, turned=False):
    """A bumper car seen from the front, 34 wide with its top left at (x, y), its pole rising behind the seat."""
    pole = x + (8 if turned else 26)
    d.line((pole, y - 40, pole, y + 6), fill=B(STEEL))
    d.rounded_rectangle((x, y + 8, x + 34, y + 24), 6, fill=INK)
    d.rounded_rectangle((x + 1, y + 16, x + 33, y + 23), 4, fill=B(CHARCOAL))
    d.line((x + 4, y + 17, x + 30, y + 17), fill=L(CHARCOAL))
    d.rounded_rectangle((x + 3, y, x + 31, y + 17), 6, fill=INK)
    d.rounded_rectangle((x + 4, y + 1, x + 30, y + 16), 5, fill=B(m))
    d.rounded_rectangle((x + 8, y + 1, x + 26, y + 7), 3, fill=D(CHARCOAL))
    d.line((x + 6, y + 9, x + 24, y + 9), fill=L(m))
    star(d, x + 17, y + 12, 3, rgba(CREAM[0]))
    for lx in (x + 7, x + 25):
        d.ellipse((lx - 2, y + 11, lx + 3, y + 15), fill=INK)
        d.ellipse((lx - 1, y + 12, lx + 2, y + 14), fill=WARM_GLASS)


def bumper_cars():
    """The bumper cars, stopped where the power went: a striped roof with its scallops and bulbs over a shining floor, five
    cars facing every way and one row of posts, 256 x 176."""
    art, d = sheet(256, 176)
    d.rectangle((6, 52, 249, 164), fill=(38, 34, 58, 255))
    d.rectangle((6, 52, 249, 84), fill=(28, 26, 46, 255))
    for x in range(10, 250, 12):
        d.line((x, 56, x, 84), fill=(58, 54, 84, 255))
    d.line((6, 70, 249, 70), fill=(58, 54, 84, 255))
    # the back wall, painted with lightning and stars, then the floor
    for x in range(22, 240, 36):
        d.polygon([(x + 6, 62), (x, 74), (x + 5, 74), (x + 1, 84), (x + 12, 71), (x + 7, 71), (x + 11, 62)], fill=B(YELLOW))
    for y in range(88, 164):
        for x in range(6, 250):
            tile = (x + (y - 88) // 2) // 18 + (y - 88) // 13
            d.point((x, y), fill=(122, 134, 176, 255) if tile % 2 else (98, 108, 152, 255))
    for x in range(30, 230, 48):
        d.line((x, 96, x + 22, 90), fill=(170, 184, 220, 255))
        d.line((x + 10, 128, x + 36, 121), fill=(160, 174, 212, 255))
    for x, y, m, t in ((24, 94, RED, False), (86, 100, YELLOW, True), (146, 92, TEAL, False), (200, 104, PINK, True), (50, 128, BLUE, True), (122, 132, KIOSK_GREEN, False), (180, 134, RED, True)):
        bumper_car(d, x, y, m, t)
    # the rail and the kerb in front
    d.rectangle((2, 160, 253, 175), fill=INK)
    d.rectangle((3, 161, 252, 174), fill=B(PALE_WOOD))
    for i, x in enumerate(range(3, 253, 14)):
        d.polygon([(x, 161), (x + 7, 161), (x + 13, 174), (x + 6, 174)], fill=B(RED))
    d.line((3, 161, 252, 161), fill=L(PALE_WOOD))
    for x in (4, 84, 166, 245):
        d.rectangle((x, 44, x + 7, 164), fill=INK)
        d.rectangle((x + 1, 44, x + 6, 163), fill=B(BRASS))
        d.line((x + 1, 44, x + 1, 163), fill=L(BRASS))
    # the roof
    for x in range(256):
        rise = round(26 - 18 * (1 - ((x - 128) / 128) ** 2))
        stripe = RED if (x // 16) % 2 == 0 else CREAM
        d.line((x, rise, x, 44), fill=B(stripe))
        d.line((x, rise, x, rise + 3), fill=L(stripe))
    for x in range(0, 256, 16):
        d.pieslice((x, 36, x + 15, 56), 0, 180, fill=D(RED) if (x // 16) % 2 == 0 else D(CREAM))
    star(d, 128, 24, 13, INK)
    star(d, 128, 24, 11, L(YELLOW))
    art = outlined(art)
    row = [(x, 43) for x in range(6, 252, 12)]
    bulbs(art, row, {i for i in range(len(row)) if i % 4 != 2})
    return art


def duck_pond():
    """The duck-fishing stall: a round tub of water with yellow ducks going round, a ring of rods on hooks and a striped roof on
    four poles with a great duck on top, 160 x 136."""
    art, d = sheet(160, 136)
    d.ellipse((6, 78, 153, 134), fill=INK)
    d.ellipse((7, 86, 152, 133), fill=B(BLUE))
    for x in range(12, 150, 12):
        half = math.sqrt(max(0, 1 - ((x - 80) / 73) ** 2)) * 23
        d.line((x, 109 + half - 9, x, 109 + half), fill=L(CREAM), width=5)
    d.ellipse((7, 78, 152, 122), fill=L(CREAM))
    d.ellipse((13, 82, 146, 118), fill=INK)
    d.ellipse((14, 83, 145, 117), fill=(72, 142, 206, 255))
    d.ellipse((14, 87, 145, 117), fill=(104, 176, 232, 255))
    for x, y in ((34, 92), (62, 110), (104, 90), (116, 106), (78, 95)):
        d.line((x - 6, y, x + 8, y), fill=(206, 236, 252, 255))
    for x, y, m in ((28, 92, YELLOW), (54, 100, YELLOW), (84, 104, PINK), (112, 97, YELLOW), (92, 86, YELLOW), (62, 86, BLUE)):
        d.ellipse((x - 1, y + 2, x + 15, y + 12), fill=INK)
        ball(d, (x, y + 3, x + 14, y + 11), m)
        d.ellipse((x + 7, y - 6, x + 17, y + 4), fill=INK)
        ball(d, (x + 8, y - 5, x + 16, y + 3), m)
        d.point((x + 13, y - 2), fill=INK)
        d.rectangle((x + 16, y - 1, x + 19, y), fill=(240, 130, 50, 255))
    for x in (24, 132):
        d.rectangle((x, 44, x + 4, 100), fill=INK)
        d.rectangle((x + 1, 44, x + 3, 99), fill=B(BRASS))
    for x in (40, 54, 104, 118):
        d.line((x, 52, x + 3, 80), fill=B(WOOD), width=2)
        d.line((x + 3, 54, x + 9, 72), fill=(230, 230, 240, 255))
    for i in range(12):
        xa, xb = 12 + i * 136 / 12, 12 + (i + 1) * 136 / 12
        d.polygon([(80, 22), (xa, 50), (xb, 50)], fill=B(YELLOW if i % 2 else BLUE))
        d.pieslice((xa, 44, xb, 58), 0, 180, fill=D(YELLOW if i % 2 else BLUE))
    d.ellipse((62, 10, 94, 32), fill=B(YELLOW))
    d.ellipse((62, 10, 90, 26), fill=L(YELLOW))
    ball(d, (84, 0, 104, 18), YELLOW)
    d.polygon([(103, 8), (113, 11), (103, 14)], fill=(240, 130, 50, 255))
    d.rectangle((97, 6, 99, 8), fill=INK)
    art = outlined(art)
    row = [(round(14 + i * 129 / 11), 47) for i in range(12)]
    bulbs(art, row, {0, 1, 3, 4, 6, 7, 9, 10})
    return art


def high_striker():
    """A strength tester: a tall painted board with a bell on top, a puck stuck half way up its lane, and the mallet leaning on
    its block, 48 x 156."""
    art, d = sheet(48, 156)
    d.rectangle((13, 18, 33, 140), fill=B(PURPLE))
    d.line((13, 18, 13, 140), fill=L(PURPLE))
    d.line((33, 18, 33, 140), fill=D(PURPLE))
    for i, y in enumerate(range(22, 136, 15)):
        m = (RED, ORANGE_PAINT, YELLOW, KIOSK_GREEN, TEAL, BLUE, PINK, CREAM)[i]
        d.rectangle((15, y, 20, y + 11), fill=B(m))
        d.rectangle((27, y, 31, y + 11), fill=B(m))
    d.rectangle((22, 20, 25, 138), fill=TUNNEL)
    d.rectangle((20, 78, 27, 82), fill=INK)
    d.rectangle((21, 79, 26, 81), fill=B(STEEL))
    ball(d, (14, 4, 33, 20), BRASS)
    d.rectangle((12, 16, 35, 19), fill=B(BRASS))
    d.line((23, 0, 23, 4), fill=D(BRASS))
    d.rectangle((8, 138, 38, 150), fill=B(WOOD))
    d.line((8, 138, 38, 138), fill=L(WOOD))
    d.ellipse((16, 134, 31, 141), fill=B(RED))
    d.line((44, 146, 37, 118), fill=B(PALE_WOOD), width=3)
    d.rounded_rectangle((29, 110, 45, 120), 2, fill=B(RED))
    d.line((30, 111, 44, 111), fill=L(RED))
    art = outlined(art)
    points = [(10, y) for y in range(24, 134, 18)] + [(34, y) for y in range(24, 134, 18)]
    bulbs(art, points, {0, 2, 3, 5, 6, 8, 9, 11, 13})
    return grounded(art, (4, 146, 44, 155))


ORANGE_PAINT = ((255, 170, 80), (236, 120, 40), (184, 80, 34))


def floss_cart():
    """A candy-floss cart: a red cart on two wheels with a striped awning and three clouds of floss on sticks, 48 x 68."""
    art, d = sheet(48, 68)
    for x in (8, 38):
        d.line((x, 14, x, 40), fill=B(BRASS), width=2)
    for x, y, m in ((13, 24, PINK), (23, 21, ((200, 226, 255), (156, 196, 244), (112, 150, 214))), (33, 24, PINK)):
        d.line((x + 1, y + 8, x + 1, y + 18), fill=L(CREAM))
        ball(d, (x - 5, y - 6, x + 6, y + 6), m)
        ball(d, (x - 3, y - 9, x + 5, y - 1), m)
    d.rectangle((5, 40, 42, 57), fill=B(RED))
    d.line((5, 40, 42, 40), fill=L(RED))
    d.rectangle((9, 44, 38, 53), fill=B(CREAM))
    star(d, 23, 49, 4, B(PINK))
    d.rectangle((3, 37, 44, 40), fill=B(PALE_WOOD))
    for x in (6, 30):
        d.ellipse((x, 51, x + 13, 64), fill=INK)
        d.ellipse((x + 2, 53, x + 11, 62), fill=B(BRASS))
        d.line((x + 6, 53, x + 6, 62), fill=INK)
        d.line((x + 2, 57, x + 11, 57), fill=INK)
    awning(d, 1, 46, 4, 15, (226, 110, 150), (252, 244, 228))
    return grounded(outlined(art), (2, 59, 46, 67))


def paper_lanterns(tiles=7):
    """Paper lanterns, red, white and yellow, on a string that sags between two lamps `tiles` apart: every third one is out."""
    wide = tiles * 32
    art, d = sheet(wide, 52)

    def sag(x):
        half = wide / 2
        return 4 + 18 * (1 - ((x % half - half / 2) / (half / 2)) ** 2)
    d.line([(x, sag(x)) for x in range(wide)], fill=INK, width=2)
    for i, x in enumerate(range(13, wide - 8, 22)):
        y = round(sag(x)) + 2
        m = (RED, CREAM, YELLOW)[i % 3]
        if i % 4 != 2:
            halo = Image.new("RGBA", art.size, CLEAR)
            ImageDraw.Draw(halo).ellipse((x - 11, y - 4, x + 11, y + 20), fill=(*L(m)[:3], 70))
            art.alpha_composite(halo)
            d = ImageDraw.Draw(art)
        d.ellipse((x - 7, y, x + 7, y + 16), fill=INK)
        ball(d, (x - 6, y + 1, x + 6, y + 15), m)
        for dx in (-3, 0, 3):
            d.line((x + dx, y + 2, x + dx, y + 14), fill=D(m))
        d.rectangle((x - 2, y - 1, x + 2, y + 1), fill=B(BRASS))
        d.line((x, y + 17, x, y + 19), fill=B(BRASS))
    return art


PICTURES = {
    "buildings/portada_feria_8.png": fair_gate,
    "buildings/coches_choque_8.png": bumper_cars,
    "buildings/pesca_patos_5.png": duck_pond,
    "buildings/farolillos_7.png": paper_lanterns,
    "objects/martillo_feria.png": high_striker,
    "objects/carrito_algodon.png": floss_cart,
    "buildings/tren_bruja_5.png": ghost_train,
    "buildings/caseta_tiro_5.png": shooting_gallery,
    "buildings/caseta_churros_5.png": churros_stall,
    "buildings/caseta_tombola_5.png": raffle_booth,
    "buildings/teleferico_5.png": cable_car_hut,
    "buildings/quiosco_4.png": kiosk,
    "buildings/tiovivo_4.png": carousel,
    "buildings/noria_5.png": big_wheel,
    "objects/peluches.png": plush_heap,
    "objects/bruja_carton.png": cardboard_witch,
    "objects/caldero.png": cauldron,
    "objects/vagoneta.png": coaster_car,
    "buildings/montana_rusa.png": coaster,
    "objects/andamio.png": trestle,
    "objects/generador.png": generator_set,
    "objects/tombola.png": raffle_shutter,
    "objects/torno.png": turnstile,
}


def main(names, out=ASSETS):
    for path, draw in PICTURES.items():
        if names and Path(path).stem not in names:
            continue
        picture = draw()
        target = Path(out) / path
        target.parent.mkdir(parents=True, exist_ok=True)
        picture.save(target, optimize=True)
        print("made", path, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
