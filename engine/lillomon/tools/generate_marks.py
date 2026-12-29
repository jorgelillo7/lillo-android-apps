"""Draws the game's own marks: the Lejanías sign, the stamps of the pass and the Lillostela, the champion's
certificate, as a stamp and as the full page shown at the end, and the Rural Lillostela's page.

  .venv/bin/python engine/lillomon/tools/generate_marks.py   (from the repo root)
Nothing here is drawn from a real operator's sign or a real way's emblem.
"""
import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
INK = (36, 40, 74, 255)


def lejanias():
    """A snail on a rail, white on violet: the slow train's sign."""
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((1, 1, 30, 30), 6, fill=(122, 82, 170, 255), outline=INK)
    white = (250, 248, 240, 255)
    d.ellipse((12, 8, 24, 20), fill=white)
    d.ellipse((15, 11, 21, 17), fill=(122, 82, 170, 255))
    d.rectangle((17, 13, 19, 15), fill=white)
    d.rectangle((6, 18, 24, 21), fill=white)
    d.rectangle((6, 13, 8, 18), fill=white)
    d.point([(5, 11), (9, 11)], fill=white)
    d.line((5, 12, 6, 13), fill=white)
    d.line((9, 12, 8, 13), fill=white)
    d.rectangle((4, 24, 27, 24), fill=(244, 196, 48, 255))
    for x in range(6, 27, 4):
        d.rectangle((x, 25, x, 26), fill=(244, 196, 48, 255))
    return im.resize((128, 128), Image.NEAREST)


def stamp(colour, draw_inside):
    """A round rubber stamp, slightly broken up, with `draw_inside` painting its middle."""
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((1, 1, 30, 30), outline=colour, width=2)
    d.ellipse((5, 5, 26, 26), outline=colour)
    draw_inside(d, colour)
    px = im.load()
    for i in range(40):
        x, y = (i * 37 + 5) % 32, (i * 53 + 11) % 32
        px[x, y] = (0, 0, 0, 0)
    return im.rotate(-12, resample=Image.NEAREST).resize((96, 96), Image.NEAREST)


def spool(d, colour):
    """A bobbin of thread, for the cloth stamp."""
    d.rectangle((11, 9, 20, 10), fill=colour)
    d.rectangle((11, 21, 20, 22), fill=colour)
    for y in range(12, 21, 2):
        d.rectangle((12, y, 19, y), fill=colour)
    d.line((20, 13, 23, 17), fill=colour)


def cog(d, colour):
    """A nut with its hole, for the scrap stamp."""
    d.polygon([(11, 9), (20, 9), (24, 15), (24, 16), (20, 22), (11, 22), (7, 16), (7, 15)], outline=colour)
    d.polygon([(12, 11), (19, 11), (22, 15), (22, 16), (19, 20), (12, 20), (9, 16), (9, 15)], fill=colour)
    d.ellipse((13, 13, 18, 18), fill=(0, 0, 0, 0))


def turret(d, colour):
    """A small tower with battlements and a door, for the model stamp."""
    for x in (11, 15, 19):
        d.rectangle((x, 8, x + 1, 10), fill=colour)
    d.rectangle((11, 11, 20, 12), fill=colour)
    d.rectangle((12, 13, 19, 22), fill=colour)
    d.rectangle((15, 18, 16, 22), fill=(0, 0, 0, 0))
    d.rectangle((14, 14, 15, 15), fill=(0, 0, 0, 0))
    d.rectangle((10, 23, 21, 23), fill=colour)


def cliff(d, colour):
    """A cliff's edge with a bird over the drop, for the cliff stamp."""
    d.polygon([(8, 23), (8, 13), (13, 13), (15, 16), (15, 19), (18, 23)], fill=colour)
    d.rectangle((8, 23, 23, 23), fill=colour)
    d.line([(17, 9), (19, 11), (21, 9)], fill=colour)
    d.line([(21, 9), (23, 11)], fill=colour)


def arches(d, colour):
    """Two arches of a cloister on their columns, for the cloister stamp."""
    for left in (8, 16):
        d.arc((left, 9, left + 8, 19), 180, 360, fill=colour)
    for x in (8, 16, 24):
        d.line([(x, 14), (x, 23)], fill=colour)
    d.line([(7, 23), (25, 23)], fill=colour)


def trowel(d, colour):
    """A plasterer's trowel over a wall with a crack, for the gypsum stamp."""
    d.rectangle((9, 10, 22, 15), outline=colour)
    d.line([(15, 16), (15, 19)], fill=colour)
    d.rectangle((14, 20, 17, 23), fill=colour)
    d.line([(11, 12), (13, 13), (12, 14)], fill=colour)


def loaf(d, colour):
    """A round loaf with three cuts, for the loaf stamp."""
    d.ellipse((8, 11, 23, 22), outline=colour)
    for x in (12, 15, 18):
        d.line([(x, 14), (x + 2, 18)], fill=colour)
    d.line([(10, 23), (21, 23)], fill=colour)



def reed(d, colour):
    """Three reeds with their heads over a line of water, for the reed stamp."""
    for x, top in ((11, 9), (16, 7), (21, 10)):
        d.line([(x, top + 4), (x, 22)], fill=colour)
        d.rectangle((x - 1, top, x + 1, top + 4), fill=colour)
    d.line([(8, 23), (24, 23)], fill=colour)



def board(d, colour):
    """A dartboard with a dart in its middle, for the neighbourhood stamp."""
    d.ellipse((8, 8, 23, 23), outline=colour)
    d.ellipse((12, 12, 19, 19), outline=colour)
    d.rectangle((15, 15, 16, 16), fill=colour)
    d.line([(17, 14), (23, 8)], fill=colour)
    d.line([(21, 8), (23, 8), (23, 10)], fill=colour)


GOLD = (206, 150, 36, 255)
GOLD_LIGHT = (252, 216, 104, 255)
GOLD_DARK = (150, 96, 26, 255)
PARCHMENT = (246, 232, 196, 255)
PARCHMENT_SHADE = (226, 204, 156, 255)
PARCHMENT_DEEP = (198, 170, 120, 255)
RULE = (178, 150, 112, 255)
WAX = (196, 44, 52, 255)
WAX_LIGHT = (240, 110, 104, 255)
WAX_DARK = (128, 24, 40, 255)
RIBBON = (52, 92, 170, 255)
RIBBON_DARK = (30, 56, 116, 255)
# the colours of the nine stamps of the pass, in the order the dots are laid out
STAMP_COLOURS = [(196, 60, 60, 255), (62, 92, 140, 255), (112, 92, 44, 255),
                 (176, 120, 62, 255), (196, 150, 60, 255), (150, 160, 176, 255),
                 (186, 122, 58, 255), (92, 132, 84, 255), (214, 108, 52, 255)]


def seal(d, cx, cy, r):
    """A round red wax seal with a ribbon's two tails hanging from under it, lit from the top left."""
    for side in (-1, 1):
        x = cx + side * (r // 2)
        d.polygon([(x - 1, cy), (x + 1, cy), (x + 1 + side * 2, cy + r + 3), (x + side * 2, cy + r + 2),
                   (x - 1 + side * 2, cy + r + 3)], fill=RIBBON, outline=INK)
    d.ellipse((cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1), fill=INK)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=WAX_DARK)
    d.ellipse((cx - r, cy - r, cx + r - 1, cy + r - 1), fill=WAX)
    if r >= 4:
        d.ellipse((cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2), outline=WAX_DARK)
    d.point((cx - r + 1, cy - r + 1), fill=WAX_LIGHT)
    d.point((cx - r + 2, cy - r + 1), fill=WAX_LIGHT)


def champion():
    """The Lillostela on the champion's page: a small parchment certificate with a gold edge, rolled at
    its top, nine stamp dots in a block, three ruled lines and a wax seal on a ribbon, drawn at the
    stamps' grain."""
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # the sheet, with a gold edge inside its outline and a shaded right side
    d.rectangle((5, 7, 26, 28), fill=INK)
    d.rectangle((6, 8, 25, 27), fill=GOLD)
    d.line((6, 8, 6, 27), fill=GOLD_LIGHT)
    d.line((25, 8, 25, 27), fill=GOLD_DARK)
    d.line((6, 27, 25, 27), fill=GOLD_DARK)
    d.rectangle((7, 9, 24, 26), fill=PARCHMENT)
    d.line((24, 9, 24, 26), fill=PARCHMENT_SHADE)
    d.line((7, 26, 24, 26), fill=PARCHMENT_SHADE)
    # the roll at the top: a cylinder of parchment wider than the sheet, its curl showing at both ends
    d.rounded_rectangle((3, 3, 28, 8), 2, fill=INK)
    d.rectangle((5, 4, 26, 7), fill=PARCHMENT_SHADE)
    d.line((5, 4, 26, 4), fill=PARCHMENT)
    d.line((5, 7, 26, 7), fill=PARCHMENT_DEEP)
    for x in (4, 26):
        d.rectangle((x, 4, x + 1, 7), fill=PARCHMENT_DEEP)
        d.point((x + (1 if x < 10 else 0), 5), fill=INK)
    # nine dots, one per stamp, in a 3 x 3 block
    for k, colour in enumerate(STAMP_COLOURS):
        x, y = 9 + 3 * (k % 3), 11 + 3 * (k // 3)
        d.rectangle((x, y, x + 1, y + 1), fill=colour)
    # three ruled lines where the words would go
    for y, x1 in ((12, 22), (15, 22), (18, 20)):
        d.line((18, y, x1, y), fill=RULE)
    seal(d, 21, 23, 3)
    return im.resize((96, 96), Image.NEAREST)


# The full-page Lillostela, drawn at the stamps' grain on a 120 x 160 sheet and scaled three times.
PAGE_W, PAGE_H, PAGE_GRAIN = 120, 160, 3
TITLE_BAND = (16, 13, 103, 25)
NAME_BAND = (24, 31, 95, 39)
SLOT_D = 24
SLOT_COLUMNS = (28, 60, 92)
SLOT_ROWS = (62, 92, 122)
PAGE_SEAL = (101, 144, 7)


def slot_boxes():
    """The nine slots as (x0, y0, x1, y1) boxes on the 120 x 160 sheet, row by row."""
    half = SLOT_D // 2
    return [(cx - half, cy - half, cx + half - 1, cy + half - 1) for cy in SLOT_ROWS for cx in SLOT_COLUMNS]


def page_rect(box):
    """A box on the sheet as an (x, y, w, h) rectangle and its centre on the 360 x 480 picture."""
    x0, y0, x1, y1 = box
    g = PAGE_GRAIN
    rect = (x0 * g, y0 * g, (x1 - x0 + 1) * g, (y1 - y0 + 1) * g)
    return rect, (rect[0] + rect[2] / 2, rect[1] + rect[3] / 2)


def lillostela():
    """The Lillostela shown full screen at the end, 360 x 480: a parchment page in a gold frame with
    corner knots, a plain band for the title, a plain band for the name, nine empty round slots for the
    stamps in a 3 x 3 grid and a wax seal on a ribbon at the bottom right; no letters."""
    w, h = PAGE_W, PAGE_H
    im = Image.new("RGBA", (w, h), INK)
    d = ImageDraw.Draw(im)
    px = im.load()
    rng = random.Random("lillostela")
    # the parchment, darker towards its edges and flecked
    for y in range(2, h - 2):
        for x in range(2, w - 2):
            edge = min(x, y, w - 1 - x, h - 1 - y)
            tone = PARCHMENT
            if edge < 12 and rng.random() < (12 - edge) / 16:
                tone = PARCHMENT_SHADE
            if rng.random() < 0.018:
                tone = PARCHMENT_SHADE if tone == PARCHMENT else PARCHMENT_DEEP
            px[x, y] = tone
    # the gold frame: an outer bar lit from the top left, a dark inner line and a thin inner gold rule
    d.rectangle((1, 1, w - 2, h - 2), outline=GOLD_DARK)
    d.rectangle((2, 2, w - 3, h - 3), outline=GOLD, width=3)
    d.line((2, 2, w - 3, 2), fill=GOLD_LIGHT)
    d.line((2, 2, 2, h - 3), fill=GOLD_LIGHT)
    d.line((2, h - 3, w - 3, h - 3), fill=GOLD_DARK)
    d.line((w - 3, 2, w - 3, h - 3), fill=GOLD_DARK)
    d.rectangle((5, 5, w - 6, h - 6), outline=GOLD_DARK)
    # beads along the bar
    for x in range(8, w - 8, 6):
        for y in (3, h - 4):
            d.point((x, y), fill=GOLD_LIGHT if y == 3 else GOLD_DARK)
    for y in range(8, h - 8, 6):
        for x in (3, w - 4):
            d.point((x, y), fill=GOLD_LIGHT if x == 3 else GOLD_DARK)
    d.rectangle((8, 8, w - 9, h - 9), outline=GOLD)
    # a knot of gold at each corner: a diamond with a dark heart, over both frames
    for cx, cy in ((7, 7), (w - 8, 7), (7, h - 8), (w - 8, h - 8)):
        d.polygon([(cx, cy - 6), (cx + 6, cy), (cx, cy + 6), (cx - 6, cy)], fill=INK)
        d.polygon([(cx, cy - 5), (cx + 5, cy), (cx, cy + 5), (cx - 5, cy)], fill=GOLD)
        d.line((cx - 4, cy, cx, cy - 4), fill=GOLD_LIGHT)
        d.line((cx + 4, cy, cx, cy + 4), fill=GOLD_DARK)
        d.polygon([(cx, cy - 2), (cx + 2, cy), (cx, cy + 2), (cx - 2, cy)], fill=WAX)
    # a small gold flourish at the middle of the top and the bottom bars
    for cy, s in ((8, 1), (h - 9, -1)):
        d.polygon([(w // 2 - 6, cy), (w // 2, cy + 3 * s), (w // 2 + 5, cy)], fill=GOLD)
        d.point((w // 2, cy + 3 * s), fill=GOLD_DARK)
    # the title band: a lighter strip between two gold rules with a dot at each end
    x0, y0, x1, y1 = TITLE_BAND
    d.rectangle((x0, y0, x1, y1), fill=(252, 244, 216, 255))
    for y in (y0 - 2, y1 + 2):
        d.line((x0, y, x1, y), fill=GOLD)
        d.line((x0 + 1, y + 1, x1, y + 1), fill=GOLD_DARK)
    for x in (x0 - 4, x1 + 4):
        d.polygon([(x, y0 + 3), (x + 3, (y0 + y1) // 2), (x, y1 - 3), (x - 3, (y0 + y1) // 2)], fill=GOLD)
    # the name band: plain, a ruled line under it
    x0, y0, x1, y1 = NAME_BAND
    d.rectangle((x0, y0, x1, y1), fill=PARCHMENT)
    d.line((x0, y1 + 1, x1, y1 + 1), fill=RULE)
    d.point([(x0 - 2, y1 + 1), (x1 + 2, y1 + 1)], fill=GOLD)
    # nine empty round slots: a faint ring with a soft shaded dish inside
    for x0, y0, x1, y1 in slot_boxes():
        d.ellipse((x0, y0, x1, y1), fill=(240, 224, 186, 255), outline=PARCHMENT_DEEP)
        d.arc((x0 + 1, y0 + 1, x1 - 1, y1 - 1), 200, 290, fill=PARCHMENT_SHADE)
        d.arc((x0 + 1, y0 + 1, x1 - 1, y1 - 1), 20, 110, fill=(250, 240, 212, 255))
    # the wax seal on a ribbon at the bottom right, its tails running off down the frame
    cx, cy, r = PAGE_SEAL
    for side, dx in ((-1, -4), (1, 3)):
        x = cx + dx
        d.polygon([(x - 2, cy), (x + 2, cy), (x + 3 + side * 3, cy + 15), (x + 1 + side * 3, cy + 13),
                   (x - 1 + side * 3, cy + 15)], fill=INK)
        d.polygon([(x - 1, cy), (x + 1, cy), (x + 2 + side * 3, cy + 13), (x + 1 + side * 3, cy + 12),
                   (x + side * 3, cy + 13)], fill=RIBBON)
        d.line((x + 1, cy, x + 2 + side * 3, cy + 12), fill=RIBBON_DARK)
    d.ellipse((cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1), fill=INK)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=WAX_DARK)
    d.ellipse((cx - r, cy - r, cx + r - 1, cy + r - 1), fill=WAX)
    d.ellipse((cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2), outline=WAX_DARK)
    d.ellipse((cx - 2, cy - 2, cx + 1, cy + 1), fill=WAX_DARK)
    d.arc((cx - r + 1, cy - r + 1, cx + r - 2, cy + r - 2), 190, 260, fill=WAX_LIGHT)
    # the wax spilling past the rim in three drops
    for a in (40, 160, 280):
        t = math.radians(a)
        d.point((round(cx + (r + 1) * math.cos(t)), round(cy + (r + 1) * math.sin(t))), fill=WAX_DARK)
    return im.resize((w * PAGE_GRAIN, h * PAGE_GRAIN), Image.NEAREST)


STRAW = (240, 222, 164, 255)
STRAW_SHADE = (222, 198, 130, 255)
STRAW_DEEP = (190, 160, 92, 255)
EAR = (214, 168, 62, 255)
EAR_DARK = (150, 106, 36, 255)
EAR_LIGHT = (250, 220, 122, 255)
CAPITAL = (176, 44, 40, 255)
CAPITAL_DARK = (112, 24, 30, 255)
IRON = (62, 60, 76, 255)
IRON_LIGHT = (120, 118, 136, 255)
HONEY = (226, 160, 48, 255)
HONEY_LIGHT = (250, 210, 116, 255)
HONEY_DARK = (156, 96, 26, 255)
RURAL_TITLE_BAND = (32, 12, 103, 23)


def wheat_ear(d, x, y, across):
    """One ear of wheat four dots long from (x, y), lying `across` or standing."""
    for i in range(4):
        at = (x + i * 2, y) if across else (x, y + i * 2)
        d.point(at, fill=EAR)
        side = (at[0] + 1, at[1] - 1 + 2 * (i % 2)) if across else (at[0] - 1 + 2 * (i % 2), at[1] + 1)
        d.point(side, fill=EAR_LIGHT if i % 2 else EAR_DARK)


def lillostela_rural():
    """The Rural Lillostela, 360 x 480: straw paper in a border of wheat ears, a red capital L in the
    manner of an old manuscript that holds a frying pan, a plain band for the title, open paper for the
    ribbons and a honey seal with a whale's tail at the bottom right; no letters but the capital."""
    w, h = PAGE_W, PAGE_H
    im = Image.new("RGBA", (w, h), INK)
    d = ImageDraw.Draw(im)
    px = im.load()
    rng = random.Random("lillostela rural")
    for y in range(2, h - 2):
        for x in range(2, w - 2):
            edge = min(x, y, w - 1 - x, h - 1 - y)
            tone = STRAW
            if edge < 10 and rng.random() < (10 - edge) / 14:
                tone = STRAW_SHADE
            if rng.random() < 0.03:
                tone = STRAW_SHADE if tone == STRAW else STRAW_DEEP
            px[x, y] = tone
    # straws lying in the paper
    for _ in range(46):
        x, y = rng.randrange(10, w - 16), rng.randrange(10, h - 10)
        d.line((x, y, x + rng.randrange(3, 7), y), fill=STRAW_SHADE)
    # the border: a dark rule and ears of wheat end to end along the four sides
    d.rectangle((2, 2, w - 3, h - 3), outline=EAR_DARK)
    d.rectangle((8, 8, w - 9, h - 9), outline=STRAW_DEEP)
    for x in range(10, w - 14, 9):
        wheat_ear(d, x, 5, True)
        wheat_ear(d, x, h - 6, True)
    for y in range(10, h - 14, 9):
        wheat_ear(d, 5, y, False)
        wheat_ear(d, w - 6, y, False)
    # the capital: a red L on a square of paler paper with a ruled edge, its foot ending in a curl
    d.rectangle((11, 10, 29, 33), fill=(250, 240, 204, 255), outline=CAPITAL_DARK)
    d.rectangle((14, 12, 18, 29), fill=CAPITAL)
    d.rectangle((14, 26, 26, 30), fill=CAPITAL)
    d.line((14, 12, 14, 30), fill=CAPITAL_DARK)
    d.line((14, 30, 26, 30), fill=CAPITAL_DARK)
    d.rectangle((12, 11, 20, 12), fill=CAPITAL)
    d.point([(27, 28), (27, 27), (26, 25)], fill=CAPITAL)
    for at in ((21, 15), (24, 20), (22, 23)):
        d.point(at, fill=EAR)
    # the frying pan the capital holds: its handle crosses the stem, the pan stands to the right of it
    d.line((16, 18, 22, 16), fill=IRON, width=1)
    d.ellipse((21, 12, 28, 19), fill=IRON, outline=INK)
    d.ellipse((23, 14, 26, 17), fill=IRON_LIGHT)
    # the title band: a paler strip between two rules of ear gold
    x0, y0, x1, y1 = RURAL_TITLE_BAND
    d.rectangle((x0, y0, x1, y1), fill=(250, 240, 204, 255))
    for y in (y0 - 1, y1 + 1):
        d.line((x0, y, x1, y), fill=EAR_DARK)
    # a ruled line for who, and one for whoever signs
    d.line((20, 43, 99, 43), fill=STRAW_DEEP)
    d.line((16, 149, 80, 149), fill=STRAW_DEEP)
    # the seal: honey wax with a whale's tail pressed in it
    cx, cy, r = 100, 140, 9
    d.ellipse((cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1), fill=INK)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=HONEY_DARK)
    d.ellipse((cx - r, cy - r, cx + r - 1, cy + r - 1), fill=HONEY)
    d.arc((cx - r + 1, cy - r + 1, cx + r - 2, cy + r - 2), 190, 260, fill=HONEY_LIGHT)
    d.line((cx, cy + 5, cx, cy - 1), fill=HONEY_DARK, width=2)
    d.polygon([(cx, cy - 1), (cx - 6, cy - 5), (cx - 5, cy - 2), (cx - 1, cy + 1)], fill=HONEY_DARK)
    d.polygon([(cx + 1, cy - 1), (cx + 6, cy - 5), (cx + 5, cy - 2), (cx + 1, cy + 1)], fill=HONEY_DARK)
    for a in (30, 150, 270):
        t = math.radians(a)
        d.point((round(cx + (r + 1) * math.cos(t)), round(cy + (r + 1) * math.sin(t))), fill=HONEY_DARK)
    return im.resize((w * PAGE_GRAIN, h * PAGE_GRAIN), Image.NEAREST)


def empty():
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for i in range(0, 360, 20):
        a = math.radians(i)
        x, y = 15.5 + 13 * math.cos(a), 15.5 + 13 * math.sin(a)
        d.point((round(x), round(y)), fill=(150, 150, 170, 255))
    return im.resize((96, 96), Image.NEAREST)


def main():
    (ROOT / "assets" / "stamps").mkdir(exist_ok=True)
    lejanias().save(ROOT / "assets" / "portraits" / "lejanias.png")
    stamp((196, 60, 60, 255), spool).save(ROOT / "assets" / "stamps" / "pano.png")
    stamp((62, 92, 140, 255), cog).save(ROOT / "assets" / "stamps" / "chatarra.png")
    stamp((112, 92, 44, 255), turret).save(ROOT / "assets" / "stamps" / "maqueta.png")
    stamp((176, 120, 62, 255), cliff).save(ROOT / "assets" / "stamps" / "cantil.png")
    stamp((196, 150, 60, 255), arches).save(ROOT / "assets" / "stamps" / "claustro.png")
    stamp((150, 160, 176, 255), trowel).save(ROOT / "assets" / "stamps" / "yeso.png")
    stamp((186, 122, 58, 255), loaf).save(ROOT / "assets" / "stamps" / "hogaza.png")
    stamp((92, 132, 84, 255), reed).save(ROOT / "assets" / "stamps" / "carrizo.png")
    stamp((214, 108, 52, 255), board).save(ROOT / "assets" / "stamps" / "barrio.png")
    champion().save(ROOT / "assets" / "stamps" / "campeon.png")
    empty().save(ROOT / "assets" / "stamps" / "empty.png")
    (ROOT / "assets" / "ui").mkdir(exist_ok=True)
    lillostela().save(ROOT / "assets" / "ui" / "lillostela.png")
    lillostela_rural().save(ROOT / "assets" / "ui" / "lillostela_rural.png")
    for name, box in (("title", TITLE_BAND), ("name", NAME_BAND)):
        print(name, "band rect %s centre %s" % page_rect(box))
    for k, box in enumerate(slot_boxes(), 1):
        print("slot", k, "rect %s centre %s" % page_rect(box))


if __name__ == "__main__":
    main()
