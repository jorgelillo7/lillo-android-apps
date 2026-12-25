"""The pictures of the Casa de los Sellos, the last stage, drawn by code: the stately office block with
the rubber stamp on its pediment and its clock stopped at five to twelve, the shut counter hut on the
square, and the things of the square, the waiting room, the three departments, the President's office
and the clock room.

  .venv/bin/python engine/lillomon/tools/generate_casa.py [name ...]   (no names: all; from anywhere)

Drawn with the helpers of generate_meco.py at the world's grain: three tones a material lit from the top
left and an outline round each silhouette. Pieces hung on a room's back wall are 32 x 32 with no ground
shadow, as Meco's are; things standing on a floor are 32 x 36 on a soft shadow, taller where the thing is
as tall as a person. The building and everything in it are invented: no flag, crest, emblem of any real
body or word; the only marks are single invented figures on the queue display and the tickets. Nothing
is read from outside the repo, and the noise is seeded, so a run makes the same files.
"""
import math
import random
import sys
from pathlib import Path

from PIL import ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_feria import BRASS, CHARCOAL, GALVANISED, PURPLE, TEAL  # noqa: E402
from generate_meco import (ASSETS, INK, IRON, LEAF, ORANGE, PALE_WOOD, RED, SANDSTONE, SKY, SOIL,  # noqa: E402
                           STONE, WOOD, YELLOW, B, D, L, ball, block, cornice, grounded, outlined, sheet,
                           speckle)

STUCCO = ((240, 242, 218), (218, 224, 192), (172, 180, 148))
RUSTIC = ((226, 218, 196), (198, 188, 164), (150, 140, 120))
SLATE = ((146, 162, 196), (108, 122, 160), (74, 84, 122))
DOOR = ((96, 168, 170), (58, 124, 134), (38, 86, 100))
MINT = ((176, 222, 196), (126, 188, 164), (82, 140, 124))
BLIND = ((246, 240, 214), (222, 212, 180), (178, 164, 132))
PAPER = ((255, 255, 250), (236, 234, 222), (196, 192, 178))
MANILA = ((248, 226, 164), (228, 196, 124), (178, 146, 84))
OFFICE_GREEN = ((132, 196, 140), (82, 150, 100), (50, 104, 76))
LAMP_GREEN = ((110, 200, 140), (46, 150, 96), (28, 100, 70))
GREY_METAL = ((206, 210, 216), (164, 170, 180), (116, 122, 136))
HAZARD = (250, 204, 40, 255)
GLASS = (120, 168, 192, 255)
GLASS_LIGHT = (176, 212, 228, 255)
WARM_GLASS = (255, 226, 150, 255)
WARM_GLASS_LIGHT = (255, 244, 200, 255)
DARK = (34, 30, 46, 255)
FACE = (250, 248, 236, 255)


def hands(d, cx, cy, r, width=1, face_back=False):
    """The two hands of a clock at five to twelve from (cx, cy): the hour hand short and nearly upright,
    the minute hand long and leaning a sixth of a turn to the left; mirrored when seen from behind."""
    side = 1 if face_back else -1
    mx, my = cx + side * round(r * 0.5), cy - round(r * 0.86)
    d.line((cx, cy, mx, my), fill=INK, width=width)
    d.line((cx, cy, cx + side * (1 if r > 8 else 0), cy - round(r * 0.6)), fill=INK, width=width + (1 if r > 8 else 0))


def stuck_clock(d, cx, cy, r, rim=SANDSTONE):
    """A round clock with a stone rim, twelve tick marks and no figures, stopped at five to twelve."""
    d.ellipse((cx - r - 3, cy - r - 3, cx + r + 3, cy + r + 3), fill=INK)
    d.ellipse((cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2), fill=B(rim))
    d.arc((cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2), 160, 300, fill=L(rim))
    d.arc((cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2), 340, 120, fill=D(rim))
    d.ellipse((cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1), fill=INK)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=FACE)
    d.arc((cx - r, cy - r, cx + r, cy + r), 20, 160, fill=(222, 218, 200, 255))
    for k in range(12):
        t = math.radians(k * 30)
        far = r - 1
        near = r - (3 if k % 3 == 0 else 2)
        d.line((round(cx + near * math.sin(t)), round(cy - near * math.cos(t)),
                round(cx + far * math.sin(t)), round(cy - far * math.cos(t))), fill=INK)
    hands(d, cx, cy, r - 2, width=2 if r > 10 else 1)
    d.point((cx, cy), fill=B(BRASS))


def rubber_stamp(d, cx, top, scale=1, ink=PURPLE):
    """A rubber stamp standing up, `cx` its middle and `top` the top of its knob: a varnished wooden knob on
    a neck, a brass base plate and the inked rubber under it. One unit of `scale` makes it 12 x 20."""
    s = scale
    knob_w, knob_h = 4 * s, 3 * s
    d.ellipse((cx - knob_w, top, cx + knob_w - 1, top + 2 * knob_h), fill=D(WOOD))
    d.ellipse((cx - knob_w, top, cx + knob_w - 2, top + 2 * knob_h - 1), fill=B(WOOD))
    d.ellipse((cx - knob_w + 1, top + 1, cx - 1, top + knob_h), fill=L(WOOD))
    neck_top = top + 2 * knob_h - 1
    neck_bottom = neck_top + 5 * s
    d.polygon([(cx - 2 * s, neck_top), (cx + 2 * s - 1, neck_top), (cx + 3 * s - 1, neck_bottom),
               (cx - 3 * s, neck_bottom)], fill=B(WOOD))
    d.line((cx - 2 * s, neck_top, cx - 3 * s, neck_bottom), fill=L(WOOD))
    d.line((cx + 2 * s - 1, neck_top, cx + 3 * s - 1, neck_bottom), fill=D(WOOD))
    base_bottom = neck_bottom + 3 * s
    block(d, (cx - 6 * s, neck_bottom, cx + 6 * s - 1, base_bottom), BRASS)
    d.rectangle((cx - 6 * s + 1, base_bottom + 1, cx + 6 * s - 2, base_bottom + 2 * s), fill=B(ink))
    d.line((cx - 6 * s + 1, base_bottom + 2 * s, cx + 6 * s - 2, base_bottom + 2 * s), fill=D(ink))
    return base_bottom + 2 * s


def window(d, x0, y0, x1, y1, blind=0.0, lit=False, frame=SANDSTONE, arch=False):
    """A sash window with a stone frame and a sill: the glass split by its bars, a blind pulled down over a
    `blind` share of it; warm glass when `lit`."""
    d.rectangle((x0 - 2, y0 - 2, x1 + 2, y1 + 1), fill=INK)
    if arch:
        d.pieslice((x0 - 2, y0 - 2 - (x1 - x0) // 2, x1 + 2, y0 + (x1 - x0) // 2 + 2), 180, 360, fill=INK)
    d.rectangle((x0 - 1, y0 - 1, x1 + 1, y1), fill=B(frame))
    d.line((x0 - 1, y0 - 1, x0 - 1, y1), fill=L(frame))
    if arch:
        d.pieslice((x0 - 1, y0 - 1 - (x1 - x0) // 2, x1 + 1, y0 + (x1 - x0) // 2 + 1), 180, 360, fill=L(frame))
    glass, light = (WARM_GLASS, WARM_GLASS_LIGHT) if lit else (GLASS, GLASS_LIGHT)
    d.rectangle((x0, y0, x1, y1 - 1), fill=glass)
    if arch:
        d.pieslice((x0, y0 - (x1 - x0) // 2, x1, y0 + (x1 - x0) // 2), 180, 360, fill=glass)
    d.line((x0 + 1, y0 + 1, x0 + 1, y0 + (y1 - y0) // 3), fill=light)
    d.point((x0 + 2, y0 + 1), fill=light)
    cut = y0 + round((y1 - y0) * blind)
    if blind > 0:
        top = y0 - (x1 - x0) // 2 if arch else y0
        for y in range(top, cut):
            for x in range(x0, x1 + 1):
                if d._image.getpixel((x, y)) in (glass, light):
                    d.point((x, y), fill=L(BLIND) if (y - top) % 3 == 0 else B(BLIND))
        d.line((x0, cut, x1, cut), fill=D(BLIND))
    mid_x = (x0 + x1) // 2
    d.line((mid_x, max(cut + 1, y0), mid_x, y1 - 1), fill=B(frame))
    mid_y = (y0 + y1) // 2
    if mid_y > cut:
        d.line((x0, mid_y, x1, mid_y), fill=B(frame))
    d.rectangle((x0 - 3, y1 + 1, x1 + 3, y1 + 2), fill=B(frame))
    d.line((x0 - 3, y1 + 1, x1 + 3, y1 + 1), fill=L(frame))
    d.line((x0 - 3, y1 + 3, x1 + 3, y1 + 3), fill=INK)


def pediment_cap(d, x0, x1, y):
    """A small triangular stone cap over a window, its base at `y`."""
    cx = (x0 + x1) / 2
    d.polygon([(x0 - 4, y), (x1 + 4, y), (cx, y - 5)], fill=INK)
    d.polygon([(x0 - 3, y - 1), (x1 + 3, y - 1), (cx, y - 4)], fill=B(SANDSTONE))
    d.line((x0 - 3, y - 1, cx, y - 4), fill=L(SANDSTONE))


def rustication(d, box, m=RUSTIC, course=6):
    """A ground floor of smooth stone blocks: deep joints between the courses, staggered upright joints."""
    x0, y0, x1, y1 = box
    d.rectangle(box, fill=B(m))
    for i, y in enumerate(range(y0, y1 + 1, course)):
        d.line((x0, y, x1, y), fill=D(m))
        d.line((x0, y + 1, x1, y + 1), fill=L(m))
        shift = 8 if i % 2 else 0
        for x in range(x0 + shift, x1, 16):
            d.line((x, y + 1, x, min(y + course - 1, y1)), fill=D(m))


def stucco_wall(art, box, seed):
    d = ImageDraw.Draw(art)
    d.rectangle(box, fill=B(STUCCO))
    speckle(art, box, [STUCCO[0], STUCCO[2]], 0.04, seed)


def column(d, x0, x1, y0, y1):
    """A stone pilaster with a capital and a base."""
    block(d, (x0, y0 + 3, x1, y1 - 3), SANDSTONE)
    for x in range(x0 + 2, x1 - 1, 2):
        d.line((x, y0 + 5, x, y1 - 5), fill=D(SANDSTONE) if x % 4 else L(SANDSTONE))
    block(d, (x0 - 2, y0, x1 + 2, y0 + 3), SANDSTONE)
    block(d, (x0 - 2, y1 - 3, x1 + 2, y1), SANDSTONE)


def deck_stone(d, x0, x1, y0, y1):
    """The pavement strip a building stands on, in stone slabs."""
    d.rectangle((x0, y0, x1, y1), fill=INK)
    d.rectangle((x0 + 1, y0 + 1, x1 - 1, y1 - 1), fill=B(STONE))
    d.line((x0 + 1, y0 + 1, x1 - 1, y0 + 1), fill=L(STONE))
    for x in range(x0 + 9, x1, 16):
        d.line((x, y0 + 2, x, y1 - 1), fill=D(STONE))


# ---------------------------------------------------------------- buildings


def casa_sellos():
    """The Casa de los Sellos: a stately three-storey office block in pale pistachio stucco over a stone
    ground floor, slate mansards on its wings; the middle bay rises to a clock stopped at five to twelve and
    a pediment carrying a big rubber stamp in relief; blinds down at every height, papers escaping one
    window, the door on the fifth tile of nine, 288 x 216."""
    art, d = sheet(288, 200)
    # the mansards of the wings, with round dormers
    for x0, x1 in ((6, 101), (186, 281)):
        d.polygon([(x0, 66), (x0 + 6, 50), (x1 - 6, 50), (x1, 66)], fill=B(SLATE))
        for y in range(52, 66, 3):
            d.line((x0 + 2, y, x1 - 2, y), fill=D(SLATE))
        for x in range(x0 + 6, x1 - 4, 5):
            d.point([(x, y) for y in range(51, 66, 6)], fill=L(SLATE))
        d.line((x0 + 6, 50, x1 - 6, 50), fill=L(SLATE))
        d.rectangle((x0 + 6, 48, x1 - 6, 49), fill=D(IRON))
    for cx in (37, 69, 218, 250):
        d.ellipse((cx - 6, 51, cx + 6, 63), fill=B(SANDSTONE))
        d.ellipse((cx - 4, 53, cx + 4, 61), fill=GLASS)
        d.point((cx - 2, 55), fill=GLASS_LIGHT)
        d.line((cx, 53, cx, 61), fill=B(SANDSTONE))
    # the walls: stucco upper floors over a rusticated ground floor
    stucco_wall(art, (6, 67, 281, 141), "casa-stucco")
    rustication(d, (6, 142, 281, 191))
    cornice(d, 6, 101, 66)
    cornice(d, 186, 281, 66)
    for y in (102, 139):
        d.rectangle((6, y, 281, y + 2), fill=B(SANDSTONE))
        d.line((6, y, 281, y), fill=L(SANDSTONE))
        d.line((6, y + 3, 281, y + 3), fill=D(STUCCO))
    # corner quoins up the wings
    for x0 in (6, 274):
        for i, y in enumerate(range(70, 139, 7)):
            w = 8 if i % 2 == 0 else 5
            xx = x0 if x0 < 100 else 281 - w + 1
            block(d, (xx, y, xx + w - 1, y + 5), SANDSTONE)
    # the windows of the wings, blinds at every height
    rng = random.Random("casa-blinds")
    for cx in (24, 56, 86, 201, 231, 263):
        for y0, y1, cap in ((76, 96, False), (112, 134, True)):
            share = rng.choice((0.0, 0.25, 0.45, 0.7, 0.9))
            window(d, cx - 6, y0, cx + 6, y1, share)
            if cap:
                pediment_cap(d, cx - 6, cx + 6, y0 - 3)
        window(d, cx - 6, 160, cx + 6, 184, rng.choice((0.3, 0.6, 0.85)), arch=True)
    # the middle bay stands forward: pilasters, a balcony and the lit window over the door
    d.rectangle((102, 67, 185, 191), fill=INK)
    stucco_wall(art, (103, 68, 184, 141), "casa-bay")
    rustication(d, (103, 142, 184, 191))
    d.rectangle((103, 102, 184, 104), fill=B(SANDSTONE))
    d.line((103, 102, 184, 102), fill=L(SANDSTONE))
    d.rectangle((103, 139, 184, 141), fill=B(SANDSTONE))
    d.line((103, 139, 184, 139), fill=L(SANDSTONE))
    for x0 in (104, 177):
        column(d, x0, x0 + 6, 68, 139)
    for cx in (124, 163):
        window(d, cx - 5, 78, cx + 5, 96, 0.5)
    window(d, 137, 76, 150, 96, 0.2, lit=True)
    window(d, 133, 108, 154, 132, 0.15, arch=True)
    d.rectangle((129, 132, 158, 138), fill=INK)
    d.rectangle((130, 133, 157, 137), fill=D(IRON))
    for x in range(131, 157, 3):
        d.line((x, 134, x, 136), fill=B(IRON))
    d.line((130, 133, 157, 133), fill=L(IRON))
    # the door, on the fifth tile: a tall arched opening with columns, double teal doors and a fanlight
    for x0 in (116, 166):
        column(d, x0, x0 + 5, 144, 191)
    d.rectangle((128, 156, 159, 191), fill=INK)
    d.pieslice((128, 141, 159, 172), 180, 360, fill=INK)
    d.rectangle((129, 156, 158, 191), fill=B(SANDSTONE))
    d.pieslice((129, 142, 158, 171), 180, 360, fill=L(SANDSTONE))
    d.rectangle((132, 157, 155, 191), fill=D(DOOR))
    d.pieslice((132, 145, 155, 168), 180, 360, fill=GLASS)
    for a in (210, 240, 270, 300, 330):
        t = math.radians(a)
        d.line((143.5, 156, 143.5 + 11 * math.cos(t), 156 + 11 * math.sin(t)), fill=B(SANDSTONE))
    d.line((132, 156, 155, 156), fill=B(SANDSTONE))
    for x0 in (133, 144):
        block(d, (x0, 158, x0 + 10, 190), DOOR)
        d.rectangle((x0 + 2, 161, x0 + 8, 172), fill=D(DOOR))
        d.rectangle((x0 + 2, 176, x0 + 8, 187), fill=D(DOOR))
        d.line((x0 + 2, 161, x0 + 8, 161), fill=INK)
        d.line((x0 + 2, 176, x0 + 8, 176), fill=INK)
    d.line((143, 158, 143, 190), fill=INK)
    d.point([(141, 174), (146, 174)], fill=L(BRASS))
    # the keystone over the door: a little stamp mark in relief
    block(d, (140, 141, 147, 147), SANDSTONE)
    d.ellipse((141, 142, 146, 146), outline=D(PURPLE))
    # the attic of the middle bay with the clock, scrolls down to the wings
    d.rectangle((110, 44, 177, 67), fill=INK)
    stucco_wall(art, (111, 45, 176, 66), "casa-attic")
    for x0, x1, sx in ((98, 111, 1), (176, 189, -1)):
        d.polygon([(x0, 66), (x1, 66), (x1, 48)] if sx > 0 else [(x0, 66), (x1, 66), (x0, 48)], fill=B(SANDSTONE))
        cx = x0 + 3 if sx > 0 else x1 - 3
        d.ellipse((cx - 3, 59, cx + 3, 65), fill=L(SANDSTONE))
        d.ellipse((cx - 1, 61, cx + 1, 63), fill=D(SANDSTONE))
    cornice(d, 101, 186, 66)
    stuck_clock(d, 143, 54, 11)
    # the body is drawn 16 px down on the final canvas, leaving the sky above for the big pediment
    body = art
    art, d = sheet(288, 216)
    art.alpha_composite(body, (0, 16))
    # the pediment: a wide triangle of stone over the attic, the big stamp in relief in its field
    d.polygon([(84, 63), (203, 63), (143.5, 8)], fill=INK)
    d.polygon([(87, 61), (200, 61), (143.5, 11)], fill=B(SANDSTONE))
    d.line((87, 61, 143.5, 11), fill=L(SANDSTONE))
    d.line((143.5, 11, 200, 61), fill=D(SANDSTONE))
    d.polygon([(96, 58), (191, 58), (143.5, 17)], fill=B(MINT))
    d.line((96, 58, 143.5, 17), fill=D(MINT))
    d.line((143.5, 17, 191, 58), fill=L(MINT))
    d.rectangle((84, 59, 203, 62), fill=B(SANDSTONE))
    d.line((84, 59, 203, 59), fill=L(SANDSTONE))
    d.line((84, 62, 203, 62), fill=INK)
    # the clock breaks through the pediment's base band
    stuck_clock(d, 143, 70, 11)
    # rays of importance round the stamp
    for sx in (-1, 1):
        for dy, length in ((-6, 6), (0, 8), (6, 6)):
            x = 144 + sx * 17
            d.line((x, 42 + dy, x + sx * length, 42 + dy + dy // 3), fill=L(MINT), width=2)
    bottom = rubber_stamp(d, 144, 20, 2)
    d.rectangle((128, bottom + 1, 159, bottom + 2), fill=D(PURPLE))
    # papers escaping a ground-floor window of the right wing, fanned over its sill
    for i, (x, y, tilt) in enumerate(((254, 200, -2), (260, 195, 1), (266, 199, 3), (270, 192, -1), (276, 196, 2))):
        sheet_pts = [(x, y), (x + 7, y + tilt // 2), (x + 7 - tilt // 2, y + 6), (x - tilt // 2, y + 6 - tilt // 2)]
        d.polygon(sheet_pts, fill=INK)
        inner = [(px + (1 if k in (0, 3) else -1), py + (1 if k in (0, 1) else -1)) for k, (px, py) in enumerate(sheet_pts)]
        d.polygon(inner, fill=L(PAPER) if i % 2 else B(PAPER))
        d.line((x + 2, y + 2, x + 5, y + 2), fill=D(PAPER))
        d.line((x + 2, y + 4, x + 4, y + 4), fill=D(PAPER))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    deck_stone(d, 0, 287, 207, 215)
    # three steps up to the door
    for i, (x0, x1) in enumerate(((122, 165), (125, 162), (128, 159))):
        y = 213 - i * 3
        d.rectangle((x0, y - 2, x1, y), fill=INK)
        d.rectangle((x0 + 1, y - 1, x1 - 1, y), fill=B(SANDSTONE))
        d.line((x0 + 1, y - 1, x1 - 1, y - 1), fill=L(SANDSTONE))
    return art


def ticket_dispenser(d, cx, top):
    """A red take-a-number dispenser, a round body with a ticket curling out of its mouth."""
    ball(d, (cx - 5, top, cx + 5, top + 10), RED)
    d.rectangle((cx - 3, top + 6, cx + 3, top + 8), fill=DARK)
    d.polygon([(cx - 2, top + 8), (cx + 2, top + 8), (cx + 3, top + 13), (cx - 1, top + 12)], fill=L(PAPER))
    d.line((cx - 1, top + 10, cx + 1, top + 10), fill=D(PAPER))


def ventanilla():
    """The single counter on the square, shut: a small pavilion in the Casa's stucco and stone under a slate
    roof, two counter windows with striped blinds pulled down to their sills, a red take-a-number dispenser
    on a post beside the right one, a shut teal door on the third tile of five, 160 x 112."""
    art, d = sheet(160, 112)
    d.polygon([(2, 36), (12, 14), (147, 14), (157, 36)], fill=B(SLATE))
    for y in range(17, 36, 3):
        d.line((4, y, 155, y), fill=D(SLATE))
    for x in range(14, 150, 6):
        d.point([(x, y) for y in range(15, 36, 6)], fill=L(SLATE))
    d.line((12, 14, 147, 14), fill=L(SLATE))
    d.rectangle((10, 11, 149, 13), fill=D(IRON))
    # a little gable over the door with a round window
    d.polygon([(58, 36), (101, 36), (79.5, 18)], fill=INK)
    d.polygon([(61, 35), (98, 35), (79.5, 21)], fill=B(SANDSTONE))
    d.line((61, 35, 79.5, 21), fill=L(SANDSTONE))
    d.ellipse((75, 26, 84, 34), fill=INK)
    d.ellipse((76, 27, 83, 33), fill=GLASS)
    d.point((77, 28), fill=GLASS_LIGHT)
    stucco_wall(art, (6, 37, 153, 81), "ventanilla-stucco")
    rustication(d, (6, 82, 153, 103))
    cornice(d, 6, 153, 36)
    d.rectangle((6, 80, 153, 82), fill=B(SANDSTONE))
    d.line((6, 80, 153, 80), fill=L(SANDSTONE))
    # the two counter windows, blinds down to the sill, a ledge under each
    for x0, x1 in ((14, 54), (106, 140)):
        d.rectangle((x0 - 3, 45, x1 + 3, 84), fill=INK)
        block(d, (x0 - 2, 46, x1 + 2, 83), SANDSTONE)
        d.rectangle((x0, 49, x1, 79), fill=B(BLIND))
        for y in range(49, 79):
            d.line((x0, y, x1, y), fill=(L, B, B, D)[(y - 49) % 4](MINT if (y - 49) // 4 % 2 else BLIND))
        d.rectangle((x0, 49, x1, 52), fill=D(SANDSTONE))
        d.line((x0, 79, x1, 79), fill=D(MINT))
        cx = (x0 + x1) // 2
        d.rectangle((cx - 2, 77, cx + 1, 79), fill=INK)
        d.rectangle((x0 - 5, 83, x1 + 5, 87), fill=B(PALE_WOOD))
        d.line((x0 - 5, 83, x1 + 5, 83), fill=L(PALE_WOOD))
        d.line((x0 - 5, 87, x1 + 5, 87), fill=INK)
    # a little speaking grille in each blind's top band
    for cx in (34, 123):
        d.ellipse((cx - 4, 54, cx + 4, 62), fill=INK)
        d.ellipse((cx - 3, 55, cx + 3, 61), fill=B(GALVANISED))
        for y in (56, 58, 60):
            d.line((cx - 2, y, cx + 2, y), fill=D(GALVANISED))
    # the shut door on the third tile
    d.rectangle((66, 52, 93, 103), fill=INK)
    block(d, (67, 53, 92, 103), SANDSTONE)
    d.rectangle((70, 56, 89, 103), fill=D(DOOR))
    block(d, (71, 57, 88, 103), DOOR)
    d.rectangle((74, 60, 85, 74), fill=D(DOOR))
    d.rectangle((74, 80, 85, 98), fill=D(DOOR))
    d.line((74, 60, 85, 60), fill=INK)
    d.line((74, 80, 85, 80), fill=INK)
    d.rectangle((84, 77, 86, 78), fill=B(BRASS))
    d.point((85, 77), fill=L(BRASS))
    # a padlocked hasp: it is not opening today
    d.rectangle((86, 84, 90, 86), fill=B(IRON))
    d.rectangle((86, 87, 90, 91), fill=B(BRASS))
    d.arc((86, 82, 90, 89), 180, 360, fill=D(IRON))
    # the dispenser on its post, right of the right window
    d.rectangle((147, 62, 149, 103), fill=B(IRON))
    d.line((147, 62, 147, 103), fill=L(IRON))
    ticket_dispenser(d, 148, 52)
    art = outlined(art)
    d = ImageDraw.Draw(art)
    deck_stone(d, 0, 159, 103, 111)
    return art


# ---------------------------------------------------------------- objects

BRONZE = ((236, 190, 110), (196, 142, 70), (136, 92, 46))
CORK = ((222, 170, 110), (196, 140, 84), (150, 102, 60))
PLAN_BLUE = ((96, 150, 220), (62, 112, 190), (44, 78, 146))
TERRACOTTA = ((236, 150, 100), (204, 110, 70), (150, 74, 52))
CONCRETE = ((214, 214, 206), (180, 180, 172), (136, 136, 132))
PARK_GREEN = ((120, 186, 110), (72, 140, 84), (46, 98, 64))
VELVET = ((220, 90, 96), (176, 52, 70), (120, 34, 54))
SEAT = ((110, 196, 210), (60, 150, 176), (40, 104, 130))
WHITE = (252, 252, 246, 255)
LED = (255, 86, 70, 255)

DIGITS = {"0": "111101101101111", "1": "010110010010111", "2": "111001111100111", "3": "111001111001111",
          "4": "101101111001001", "5": "111100111001111", "6": "111100111101111", "7": "111001010010010",
          "8": "111101111101111", "9": "111101111001111"}


def digits(d, x, y, text, fill, scale=1):
    """Figures in a 3 x 5 pixel face, top left at (x, y), a pixel of gap between them."""
    for k, ch in enumerate(text):
        bits = DIGITS[ch]
        for i, bit in enumerate(bits):
            if bit == "1":
                px, py = x + k * 4 * scale + (i % 3) * scale, y + (i // 3) * scale
                d.rectangle((px, py, px + scale - 1, py + scale - 1), fill=fill)


def standing(art):
    """A floor piece: outlined and set on a soft shadow along the bottom of its canvas."""
    h = art.height
    return grounded(outlined(art), (1, h - 4, art.width - 2, h - 1))


PIT_DEEP, PIT_COOL = (12, 12, 20), (18, 20, 32)
PIT_BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def pit_tile():
    """The works shaft on the square, a 32 x 32 tile that repeats without a seam: a near-black hole with a
    faint cool sheen drifting across it on the diagonal and a few pale specks of dust caught in the air."""
    art, d = sheet(32, 32)
    px = art.load()
    for y in range(32):
        for x in range(32):
            # a whole wave along the diagonal each tile, so every edge meets its neighbour; dithered in
            # two close tones so it stays a soft drift and never a shape per tile
            v = 0.5 + 0.5 * math.cos((x + y) / 32 * 2 * math.pi)
            px[x, y] = (PIT_COOL if v * 16 > PIT_BAYER[y % 4][x % 4] + 4 else PIT_DEEP) + (255,)
    rng = random.Random("pozo")
    for _ in range(5):
        x, y = rng.randrange(32), rng.randrange(32)
        px[x, y] = rng.choice(((52, 60, 84, 255), (40, 46, 66, 255), (70, 76, 96, 255)))
    return art


def in_pit(art, top):
    """`art`, the part of a thing below row `top` sunk into the dark of the pit: no outline there, and
    darker the deeper it goes."""
    px = art.load()
    for y in range(top, art.height):
        sink = min(1.0, 0.3 + 0.75 * (y - top) / (art.height - top))
        for x in range(art.width):
            r, g, b, a = px[x, y]
            if not a:
                continue
            if (r, g, b, a) == INK:
                px[x, y] = (0, 0, 0, 0)
                continue
            px[x, y] = tuple(round(c + (k - c) * sink) for c, k in zip((r, g, b), PIT_DEEP)) + (255,)
    return art


def on_pit(art):
    """`art` laid over the pit tile filling the bottom 32 rows of its canvas, so it stands in the hole."""
    under, _ = sheet(art.width, art.height)
    under.paste(pit_tile(), (0, art.height - 32))
    under.alpha_composite(in_pit(outlined(art), art.height - 32))
    return under


def pit_scaffold():
    """A scaffold rising out of the works pit: two galvanised standards, ledgers and a diagonal brace, a deck
    of planks with a striped toe board at the top and another deck lost in the dark below, 32 x 52; its
    bottom 32 rows are the pit tile itself."""
    art, d = sheet(32, 52)
    for x in (5, 25):
        d.rectangle((x, 1, x + 1, 51), fill=B(GALVANISED))
        d.line((x, 1, x, 51), fill=L(GALVANISED))
        d.rectangle((x - 1, 0, x + 2, 1), fill=D(GALVANISED))
    for y in (11, 21, 36):
        d.rectangle((3, y, 28, y + 1), fill=B(GALVANISED))
        d.line((3, y, 28, y), fill=L(GALVANISED))
    d.line((7, 21, 24, 3), fill=D(GALVANISED), width=2)
    d.line((7, 20, 24, 2), fill=L(GALVANISED))
    d.line((7, 36, 24, 22), fill=D(GALVANISED), width=2)
    for x in (5, 25):
        for y in (11, 21, 36):
            d.rectangle((x - 1, y - 1, x + 2, y + 2), fill=D(GALVANISED))
            d.point((x, y - 1), fill=L(GALVANISED))
    # the top deck: three planks end on, and a toe board in yellow and black along its edge
    block(d, (2, 7, 29, 10), PALE_WOOD)
    for x in (11, 20):
        d.line((x, 7, x, 10), fill=D(PALE_WOOD))
    for x in range(2, 30):
        d.point((x, 6), fill=HAZARD if (x // 3) % 2 == 0 else CHARCOAL[2] + (255,))
    # a second deck below the rim, already in the dark
    block(d, (3, 32, 28, 34), PALE_WOOD)
    return on_pit(art)


def pit_ladder():
    """The top of a wooden ladder leaning out of the works pit, two rails and their rungs, the rungs fading
    into the dark below the rim, 32 x 48; its bottom 32 rows are the pit tile itself."""
    art, d = sheet(32, 48)

    def rail_x(left, y):
        return left + round(5 * (47 - y) / 47)

    for y in range(2, 48):
        for left in (8, 19):
            x = rail_x(left, y)
            d.point((x, y), fill=L(PALE_WOOD))
            d.point((x + 1, y), fill=B(PALE_WOOD))
            d.point((x + 2, y), fill=D(PALE_WOOD))
    for y in range(5, 48, 5):
        x0, x1 = rail_x(8, y) + 3, rail_x(19, y) - 1
        d.line((x0, y, x1, y), fill=B(PALE_WOOD))
        d.line((x0, y + 1, x1, y + 1), fill=D(PALE_WOOD))
    for left in (8, 19):
        x = rail_x(left, 2)
        d.rectangle((x, 1, x + 2, 2), fill=D(WOOD))
    return on_pit(art)


def triple_lamp():
    """An ornate cast-iron street lamp with three lanterns, one on top and two on curled arms, a fluted
    post on a heavy base, 32 x 64."""
    art, d = sheet(32, 64)
    # the base and the fluted post
    block(d, (9, 52, 22, 60), IRON)
    block(d, (11, 46, 20, 52), IRON)
    d.rectangle((14, 14, 17, 46), fill=B(IRON))
    d.line((14, 14, 14, 46), fill=L(IRON))
    d.line((17, 14, 17, 46), fill=D(IRON))
    for y in (24, 36):
        d.rectangle((13, y, 18, y + 2), fill=B(IRON))
        d.line((13, y, 18, y), fill=L(IRON))
    # the arms curling out to the side lanterns
    for sx in (-1, 1):
        d.arc((15 + (-12 if sx < 0 else 0), 16, 16 + (12 if sx > 0 else 0), 28), 180, 360, fill=B(IRON), width=2)
        d.arc((15 + sx * 3 - 3, 22, 15 + sx * 3 + 3, 28), 0, 360, fill=B(IRON))
    for cx, top in ((4, 10), (27, 10), (15, 0)):
        d.polygon([(cx - 3, top + 4), (cx + 4, top + 4), (cx + 1, top)], fill=B(IRON))
        d.rectangle((cx - 3, top + 4, cx + 4, top + 5), fill=D(IRON))
        d.rectangle((cx - 2, top + 6, cx + 3, top + 12), fill=WARM_GLASS)
        d.line((cx - 1, top + 7, cx - 1, top + 10), fill=WARM_GLASS_LIGHT)
        d.line((cx + 1, top + 6, cx + 1, top + 12), fill=B(IRON))
        d.rectangle((cx - 3, top + 13, cx + 4, top + 14), fill=B(IRON))
        d.point((cx + 1, top - 1), fill=L(BRASS))
    return standing(art)


def stamp_portrait():
    """A wall piece: a solemn portrait of a rubber stamp in a heavy gilt frame, a dark green ground, a
    small blank brass plate on the frame, 32 x 32."""
    art, d = sheet(32, 32)
    d.rectangle((1, 1, 30, 29), fill=B(BRASS))
    d.line((1, 1, 30, 1), fill=L(BRASS))
    d.line((1, 1, 1, 29), fill=L(BRASS))
    d.line((30, 1, 30, 29), fill=D(BRASS))
    d.line((1, 29, 30, 29), fill=D(BRASS))
    for x, y in ((2, 2), (28, 2), (2, 27), (28, 27)):
        d.point([(x, y), (x + 1, y + 1)], fill=L(BRASS))
    d.rectangle((4, 4, 27, 26), fill=D(BRASS))
    d.rectangle((5, 5, 26, 25), fill=(46, 86, 70, 255))
    d.ellipse((7, 6, 24, 24), fill=(64, 112, 88, 255))
    rubber_stamp(d, 16, 7, 1)
    d.rectangle((12, 27, 19, 29), fill=L(BRASS))
    d.line((12, 29, 19, 29), fill=D(BRASS))
    return outlined(art)


def umbrella_stand():
    """A brass-rimmed umbrella stand with a red umbrella hooked over its rim and a furled teal one, 32 x 36."""
    art, d = sheet(32, 36)
    # the umbrellas behind the rim
    d.line((19, 2, 19, 18), fill=D(IRON))
    d.polygon([(17, 6), (21, 6), (23, 20), (15, 20)], fill=B(TEAL))
    d.line((17, 6, 15, 20), fill=L(TEAL))
    d.line((21, 6, 23, 20), fill=D(TEAL))
    d.point((19, 1), fill=B(BRASS))
    d.line((12, 6, 12, 20), fill=D(IRON))
    d.arc((8, 1, 14, 8), 180, 360, fill=B(WOOD), width=2)
    d.polygon([(10, 9), (14, 9), (16, 21), (8, 21)], fill=B(RED))
    d.line((10, 9, 8, 21), fill=L(RED))
    d.line((12, 10, 12, 21), fill=D(RED))
    # the stand
    d.rectangle((7, 18, 24, 33), fill=B(GREY_METAL))
    d.line((7, 18, 7, 33), fill=L(GREY_METAL))
    d.line((24, 18, 24, 33), fill=D(GREY_METAL))
    for x in range(10, 23, 4):
        d.line((x, 21, x, 31), fill=D(GREY_METAL))
    block(d, (6, 17, 25, 19), BRASS)
    block(d, (6, 32, 25, 33), BRASS)
    return standing(art)


def waiting_seats():
    """A row of three joined waiting-room seats in teal plastic on a steel beam, one seat tipped up, 32 x 36."""
    art, d = sheet(32, 36)
    d.rectangle((1, 25, 30, 27), fill=B(GREY_METAL))
    d.line((1, 25, 30, 25), fill=L(GREY_METAL))
    for x in (4, 27):
        d.rectangle((x - 1, 27, x, 33), fill=B(GREY_METAL))
        d.rectangle((x - 3, 33, x + 2, 33), fill=D(GREY_METAL))
    for k, x0 in enumerate((1, 11, 21)):
        if k == 1:
            block(d, (x0 + 1, 9, x0 + 8, 24), SEAT)
            d.line((x0 + 2, 12, x0 + 7, 12), fill=D(SEAT))
            continue
        d.rounded_rectangle((x0 + 1, 8, x0 + 8, 19), 2, fill=B(SEAT))
        d.line((x0 + 2, 9, x0 + 2, 18), fill=L(SEAT))
        d.rounded_rectangle((x0, 19, x0 + 9, 24), 2, fill=D(SEAT))
        d.line((x0 + 1, 19, x0 + 8, 19), fill=L(SEAT))
    # a forgotten ticket on the first seat
    d.rectangle((4, 18, 7, 19), fill=WHITE)
    return standing(art)


def office_plant():
    """A tall office rubber plant in a white square pot, broad glossy leaves up a thin stem, 32 x 40."""
    art, d = sheet(32, 40)
    d.line((16, 6, 16, 28), fill=D(WOOD))
    leaves = [(9, 6, -1), (21, 4, 1), (8, 13, -1), (22, 11, 1), (10, 20, -1), (21, 18, 1), (15, 1, 0)]
    for x, y, side in leaves:
        box = (x - 5, y, x + 5, y + 7) if side else (x - 3, y, x + 3, y + 8)
        d.ellipse(box, fill=D(LEAF))
        d.ellipse((box[0], box[1], box[2] - 1, box[3] - 1), fill=B(LEAF))
        d.line((box[0] + 2, box[1] + 2, box[0] + 4, box[1] + 1), fill=L(LEAF))
        d.line(((box[0] + box[2]) // 2, box[1] + 2, (box[0] + box[2]) // 2 + side * 2, box[3] - 1), fill=D(LEAF))
    d.polygon([(8, 27), (24, 27), (22, 37), (10, 37)], fill=B(PAPER))
    d.line((8, 27, 10, 37), fill=L(PAPER))
    d.line((24, 27, 22, 37), fill=D(PAPER))
    d.rectangle((7, 26, 25, 28), fill=L(PAPER))
    d.line((7, 28, 25, 28), fill=D(PAPER))
    d.rectangle((10, 26, 22, 26), fill=B(SOIL))
    return standing(art)


def queue_display():
    """A take-a-number post: a black display on a pole showing the number 47 in red figures, a red ticket
    dispenser at waist height with a ticket hanging out, a round heavy foot, 32 x 44."""
    art, d = sheet(32, 44)
    d.rectangle((15, 14, 17, 40), fill=B(GREY_METAL))
    d.line((15, 14, 15, 40), fill=L(GREY_METAL))
    d.ellipse((8, 38, 24, 42), fill=D(GREY_METAL))
    d.ellipse((8, 37, 24, 41), fill=B(GREY_METAL))
    d.rounded_rectangle((4, 1, 28, 14), 2, fill=CHARCOAL[2] + (255,))
    d.rectangle((6, 3, 26, 12), fill=DARK)
    digits(d, 8, 4, "47", LED)
    d.ellipse((19, 5, 24, 10), fill=(60, 150, 90, 255))
    d.point((20, 6), fill=(170, 240, 180, 255))
    ticket_dispenser(d, 16, 20)
    return standing(art)


def wall_clock():
    """A wall piece: a big round office clock with a brass rim, stopped at five to twelve, 32 x 32."""
    art, d = sheet(32, 32)
    stuck_clock(d, 16, 16, 11, rim=BRASS)
    return art


def works_plan():
    """A wall piece: a cork board with a blue plan of a tunnel pinned at its corners, a red pin through the
    middle, a sticky note, 32 x 32."""
    art, d = sheet(32, 32)
    block(d, (1, 3, 30, 28), WOOD)
    d.rectangle((3, 5, 28, 26), fill=B(CORK))
    speckle(art, (3, 5, 28, 26), [D(CORK)[:3], L(CORK)[:3]], 0.2, "plan-cork")
    d.polygon([(5, 7), (25, 6), (26, 23), (6, 24)], fill=B(PLAN_BLUE))
    d.line((5, 7, 25, 6), fill=L(PLAN_BLUE))
    # the plan: a winding tunnel between two stations, a grid
    for x in range(8, 25, 4):
        d.line((x, 8, x, 22), fill=D(PLAN_BLUE))
    d.line((8, 18, 12, 13, 18, 16, 23, 10), fill=WHITE, width=1)
    d.rectangle((7, 17, 9, 19), outline=WHITE)
    d.rectangle((22, 9, 24, 11), outline=WHITE)
    for x, y in ((5, 7), (25, 6), (26, 23), (6, 24), (16, 15)):
        d.point((x, y), fill=B(RED))
        d.point((x - 1, y - 1), fill=L(RED))
    d.rectangle((20, 18, 26, 24), fill=B(YELLOW))
    d.line((21, 20, 25, 20), fill=D(YELLOW))
    d.line((21, 22, 24, 22), fill=D(YELLOW))
    return outlined(art)


def helmets():
    """A wall piece: a wooden rail of pegs with three hard hats hung on it, yellow, white and orange, a
    high-visibility vest under the middle one, 32 x 32."""
    art, d = sheet(32, 32)
    block(d, (0, 6, 31, 9), WOOD)
    for x in (5, 16, 27):
        d.rectangle((x - 1, 9, x, 12), fill=D(WOOD))
    d.polygon([(11, 15), (21, 15), (22, 29), (10, 29)], fill=B(ORANGE))
    d.line((11, 21, 21, 21), fill=WHITE)
    d.line((10, 25, 22, 25), fill=WHITE)
    d.line((16, 15, 16, 29), fill=D(ORANGE))
    for x, m in ((5, YELLOW), (16, PAPER), (27, ORANGE)):
        d.pieslice((x - 6, 9, x + 6, 21), 180, 360, fill=B(m))
        d.arc((x - 6, 9, x + 6, 21), 200, 260, fill=L(m))
        d.rectangle((x - 7, 15, x + 7, 16), fill=D(m))
        d.line((x, 10, x, 14), fill=L(m))
    return outlined(art)


def tunnel_model():
    """A scale model on a trestle table: a green hill with a tunnel through it, a tiny track and a toy
    tunnelling machine stuck half inside, 32 x 36."""
    art, d = sheet(32, 36)
    for x in (4, 26):
        d.line((x, 22, x - 2, 33), fill=D(WOOD), width=2)
        d.line((x + 1, 22, x + 3, 33), fill=B(WOOD), width=1)
    block(d, (1, 20, 30, 23), PALE_WOOD)
    d.pieslice((4, 6, 26, 30), 180, 360, fill=B(LEAF))
    d.arc((4, 6, 26, 30), 190, 250, fill=L(LEAF), width=2)
    d.arc((4, 6, 26, 30), 300, 350, fill=D(LEAF))
    d.point([(10, 12), (19, 10), (14, 15)], fill=D(LEAF))
    d.rectangle((9, 16, 14, 19), fill=B(STONE))
    d.pieslice((9, 13, 14, 19), 180, 360, fill=B(STONE))
    d.pieslice((10, 14, 13, 19), 180, 360, fill=DARK)
    d.rectangle((10, 17, 13, 19), fill=DARK)
    d.line((1, 19, 30, 19), fill=D(IRON))
    for x in range(2, 30, 3):
        d.point((x, 18), fill=B(WOOD))
    block(d, (17, 14, 24, 18), YELLOW)
    d.ellipse((15, 13, 19, 18), fill=B(GREY_METAL))
    d.point((16, 14), fill=L(GREY_METAL))
    return standing(art)


def cones():
    """A big orange traffic cone with white bands and a small one tipped over beside it, 32 x 36."""
    art, d = sheet(32, 36)
    d.polygon([(19, 26), (30, 22), (31, 27), (21, 31)], fill=B(ORANGE))
    d.line((24, 24, 26, 29), fill=WHITE)
    d.rectangle((2, 28, 21, 31), fill=D(ORANGE))
    d.line((2, 28, 21, 28), fill=B(ORANGE))
    d.polygon([(9, 3), (13, 3), (19, 28), (4, 28)], fill=B(ORANGE))
    d.line((9, 3, 4, 28), fill=L(ORANGE))
    d.polygon([(13, 3), (19, 28), (15, 28), (12, 3)], fill=D(ORANGE))
    for y0, y1 in ((9, 12), (17, 20)):
        w0, w1 = (y0 - 3) * 7 // 25, (y1 - 3) * 7 // 25
        d.polygon([(9 - w0, y0), (13 + w0 + 1, y0), (13 + w1 + 1, y1), (9 - w1, y1)], fill=WHITE)
    return standing(art)


def shovels():
    """Two shovels and a pick leaning against each other, their wooden handles crossed, 32 x 36."""
    art, d = sheet(32, 36)
    d.line((6, 3, 22, 30), fill=B(WOOD), width=2)
    d.line((26, 2, 10, 30), fill=B(WOOD), width=2)
    d.line((6, 2, 22, 29), fill=L(WOOD))
    for cx, x in ((22, 22), (10, 10)):
        d.polygon([(x - 4, 27), (x + 4, 27), (x + 3, 33), (x, 34), (x - 3, 33)], fill=B(GALVANISED))
        d.line((x - 4, 27, x - 3, 33), fill=L(GALVANISED))
        d.line((x + 4, 27, x + 3, 33), fill=D(GALVANISED))
    d.rectangle((4, 1, 8, 3), fill=D(WOOD))
    d.rectangle((24, 0, 28, 2), fill=D(WOOD))
    # the pick, lying across the foot
    d.line((14, 25, 26, 33), fill=D(WOOD), width=2)
    d.arc((22, 24, 32, 36), 200, 340, fill=B(IRON), width=2)
    return standing(art)


def mini_barrier():
    """A small folding works barrier: a red and white striped board on two A-shaped feet, a yellow lamp
    on one corner, 32 x 36."""
    art, d = sheet(32, 36)
    for x in (5, 26):
        d.line((x, 14, x - 3, 33), fill=B(GREY_METAL), width=2)
        d.line((x, 14, x + 3, 33), fill=D(GREY_METAL), width=2)
    d.rectangle((1, 14, 30, 21), fill=WHITE)
    for x in range(-6, 32, 8):
        d.polygon([(x, 21), (x + 4, 14), (x + 8, 14), (x + 4, 21)], fill=B(RED))
    d.line((1, 14, 30, 14), fill=L(PAPER))
    d.line((1, 21, 30, 21), fill=D(RED))
    d.rectangle((24, 7, 29, 13), fill=B(IRON))
    d.ellipse((24, 6, 29, 11), fill=B(YELLOW))
    d.point((25, 7), fill=WARM_GLASS_LIGHT)
    return standing(art)


def filing_cabinet():
    """A grey-green steel filing cabinet of four drawers, the top one pulled out and stuffed with manila
    folders, a label slot and a handle on each, 32 x 44."""
    art, d = sheet(32, 44)
    block(d, (5, 5, 26, 41), OFFICE_GREEN)
    for y in (6, 15, 24, 33):
        d.rectangle((7, y + 1, 24, y + 7), fill=B(OFFICE_GREEN))
        d.line((7, y + 1, 24, y + 1), fill=L(OFFICE_GREEN))
        d.line((7, y + 8, 24, y + 8), fill=D(OFFICE_GREEN))
        d.rectangle((13, y + 3, 18, y + 4), fill=L(PAPER))
        d.rectangle((14, y + 6, 17, y + 6), fill=B(GREY_METAL))
    # the top drawer pulled out towards us
    block(d, (4, 2, 27, 11), OFFICE_GREEN)
    for k, x in enumerate(range(6, 26, 3)):
        d.rectangle((x, 0 + k % 2, x + 2, 4), fill=B(MANILA) if k % 2 else L(MANILA))
        d.line((x + 2, 0 + k % 2, x + 2, 4), fill=D(MANILA))
    d.rectangle((13, 6, 18, 7), fill=L(PAPER))
    d.rectangle((14, 9, 17, 9), fill=B(GREY_METAL))
    return standing(art)


def stamp_rack():
    """A wall piece: a wooden rack with two shelves of rubber stamps standing in a row, knobs of different
    colours, and a purple ink pad, 32 x 32."""
    art, d = sheet(32, 32)
    block(d, (1, 1, 30, 30), WOOD)
    d.rectangle((3, 3, 28, 28), fill=D(WOOD))
    knobs = [RED, TEAL, YELLOW, PURPLE, LEAF, ORANGE]
    for row, y in enumerate((4, 17)):
        block(d, (3, y + 10, 28, y + 11), PALE_WOOD)
        for k, x in enumerate(range(5, 27, 6)):
            if row == 1 and k == 3:
                d.rectangle((x - 1, y + 7, x + 4, y + 9), fill=B(PURPLE))
                d.line((x - 1, y + 7, x + 4, y + 7), fill=L(PURPLE))
                continue
            m = knobs[(k + row * 2) % len(knobs)]
            ball(d, (x, y, x + 4, y + 4), m)
            d.rectangle((x + 1, y + 4, x + 3, y + 6), fill=B(WOOD))
            block(d, (x - 1, y + 7, x + 5, y + 9), BRASS)
    return outlined(art)


def paper_tower():
    """A leaning tower of paper as tall as a person: reams and folders stacked in a wobbling column with a
    paper clip on top and sheets sticking out, 32 x 48."""
    art, d = sheet(32, 48)
    y = 44
    rng = random.Random("paper-tower")
    lean = 0.0
    while y > 4:
        h = rng.choice((3, 4, 5))
        lean += 0.55
        x = 8 + round(lean) + rng.randint(-1, 1)
        w = rng.randint(13, 16)
        m = rng.choice((PAPER, PAPER, MANILA, PAPER))
        d.rectangle((x, y - h, x + w, y), fill=B(m))
        d.line((x, y - h, x + w, y - h), fill=L(m))
        d.line((x + w, y - h, x + w, y), fill=D(m))
        if m is PAPER:
            for yy in range(y - h + 2, y, 2):
                d.line((x + 1, yy, x + w - 1, yy), fill=D(m))
        if rng.random() < 0.35:
            sx = x + w if rng.random() < 0.5 else x - 4
            d.polygon([(sx, y - h + 1), (sx + 4, y - h), (sx + 4, y - h + 2), (sx, y - h + 3)], fill=L(PAPER))
        y -= h
    d.arc((x + 4, y - 2, x + 9, y + 3), 180, 360, fill=B(GREY_METAL))
    return standing(art)


def desk_window():
    """A counter desk with its own glass window on top, the blind pulled right down in green and cream
    stripes, a brass bell on the ledge that nobody answers, 32 x 40."""
    art, d = sheet(32, 40)
    block(d, (1, 22, 30, 37), PALE_WOOD)
    for x in (10, 21):
        d.line((x, 25, x, 36), fill=D(PALE_WOOD))
    d.rectangle((3, 3, 28, 22), fill=B(WOOD))
    d.line((3, 3, 28, 3), fill=L(WOOD))
    for y in range(5, 20):
        d.line((5, y, 26, y), fill=(L, B, B, D)[(y - 5) % 4](MINT if (y - 5) // 4 % 2 else BLIND))
    d.rectangle((14, 18, 17, 20), fill=INK)
    block(d, (0, 21, 31, 23), PALE_WOOD)
    d.pieslice((22, 16, 28, 22), 180, 360, fill=B(BRASS))
    d.point((24, 18), fill=L(BRASS))
    d.point((25, 16), fill=D(BRASS))
    return standing(art)


def tray_cabinet(full):
    """A low pale-wood cabinet with a wire tray on it: heaped with papers when `full`, empty under a
    cobweb when not, 32 x 36."""
    art, d = sheet(32, 36)
    block(d, (3, 19, 28, 33), PALE_WOOD)
    d.rectangle((6, 22, 25, 26), fill=D(PALE_WOOD))
    d.rectangle((6, 28, 25, 31), fill=D(PALE_WOOD))
    d.point([(15, 24), (16, 24), (15, 29), (16, 29)], fill=B(BRASS))
    if full:
        rng = random.Random("tray-full")
        for k, y in enumerate(range(16, 2, -2)):
            x = 6 + rng.randint(-2, 2)
            d.rectangle((x, y, x + 18, y + 2), fill=L(PAPER) if k % 2 else B(PAPER))
            d.line((x + 18, y, x + 18, y + 2), fill=D(PAPER))
        d.polygon([(22, 3), (28, 0), (29, 2), (23, 5)], fill=L(PAPER))
        d.rectangle((9, 10, 14, 11), fill=B(MANILA))
    d.rectangle((4, 15, 27, 19), fill=B(GREY_METAL))
    for x in range(6, 27, 3):
        d.line((x, 15, x, 19), fill=D(GREY_METAL))
    d.line((4, 15, 27, 15), fill=L(GREY_METAL))
    if not full:
        web = (236, 236, 240, 255)
        for a in range(0, 91, 30):
            t = math.radians(a)
            d.line((27, 15, 27 - round(10 * math.cos(t)), 15 - round(10 * math.sin(t)) + 10), fill=web)
        for r in (4, 7, 10):
            d.arc((27 - r, 15 + 10 - r, 27 + r, 15 + 10 + r), 180, 270, fill=web)
    return standing(art)


def in_tray():
    return tray_cabinet(True)


def out_tray():
    return tray_cabinet(False)


def planter():
    """A long concrete planter of clipped box with red and yellow flowers, 32 x 36."""
    art, d = sheet(32, 36)
    for k, x in enumerate(range(2, 30, 6)):
        ball(d, (x - 1, 8 + (k % 2) * 2, x + 7, 22), LEAF)
    for x, y, c in ((6, 11, RED), (13, 9, YELLOW), (19, 12, RED), (25, 10, YELLOW), (9, 16, YELLOW), (22, 16, RED)):
        d.point([(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)], fill=B(c))
        d.point((x, y), fill=L(c))
    block(d, (1, 19, 30, 33), CONCRETE)
    d.line((1, 22, 30, 22), fill=D(CONCRETE))
    speckle(art, (2, 23, 29, 32), [D(CONCRETE)[:3]], 0.12, "planter")
    return standing(art)


def park_sign():
    """A wall piece: a green park sign with a white border and a white pictogram of a bench, two bolts,
    32 x 32."""
    art, d = sheet(32, 32)
    d.rounded_rectangle((1, 4, 30, 27), 3, fill=B(PARK_GREEN))
    d.rounded_rectangle((3, 6, 28, 25), 2, outline=WHITE)
    d.line((2, 5, 29, 5), fill=L(PARK_GREEN))
    # the bench pictogram
    d.rectangle((8, 11, 23, 12), fill=WHITE)
    d.rectangle((8, 14, 23, 15), fill=WHITE)
    d.rectangle((7, 17, 24, 18), fill=WHITE)
    for x in (9, 22):
        d.line((x, 18, x, 22), fill=WHITE)
    d.line((8, 13, 8, 17), fill=WHITE)
    d.line((23, 13, 23, 17), fill=WHITE)
    for x in (4, 27):
        d.point((x, 15), fill=B(GREY_METAL))
    return outlined(art)


def watering_can():
    """A green watering can with a long spout and its rose, a few drops falling, 32 x 36."""
    art, d = sheet(32, 36)
    d.arc((8, 6, 22, 22), 180, 360, fill=B(PARK_GREEN), width=3)
    d.line((21, 22, 29, 12), fill=B(PARK_GREEN), width=3)
    d.ellipse((26, 8, 31, 14), fill=B(GALVANISED))
    d.point((27, 9), fill=L(GALVANISED))
    block(d, (5, 16, 23, 32), PARK_GREEN)
    d.line((6, 20, 22, 20), fill=D(PARK_GREEN))
    d.line((6, 17, 6, 31), fill=L(PARK_GREEN))
    for x, y in ((29, 18), (31, 23), (28, 26)):
        d.point([(x, y), (x, y + 1)], fill=L(SKY))
    return standing(art)


def flower_pot():
    """A terracotta pot of red geraniums, round leaves and three heads of flowers, 32 x 36."""
    art, d = sheet(32, 36)
    for x, y in ((7, 12), (17, 10), (11, 6), (20, 15), (5, 17)):
        ball(d, (x, y, x + 9, y + 8), LEAF)
    for x, y in ((10, 3), (19, 6), (5, 9)):
        for dx, dy in ((0, 0), (3, 0), (1, 2), (4, 2), (2, -1)):
            d.ellipse((x + dx, y + dy, x + dx + 2, y + dy + 2), fill=B(RED))
        d.point((x + 2, y), fill=L(RED))
    d.polygon([(7, 22), (25, 22), (22, 33), (10, 33)], fill=B(TERRACOTTA))
    d.line((7, 22, 10, 33), fill=L(TERRACOTTA))
    d.line((25, 22, 22, 33), fill=D(TERRACOTTA))
    block(d, (6, 21, 26, 24), TERRACOTTA)
    return standing(art)


def park_bench():
    """A classic park bench: green slats for the seat and back on curled cast-iron ends, 32 x 36."""
    art, d = sheet(32, 36)
    for x in (3, 26):
        d.line((x, 10, x, 33), fill=B(IRON), width=2)
        d.arc((x - 3, 22, x + 3, 30), 270, 90, fill=B(IRON))
    for y in (10, 14):
        block(d, (1, y, 30, y + 2), PARK_GREEN)
    for y in (21, 24):
        block(d, (0, y, 31, y + 2), PARK_GREEN)
    d.line((2, 27, 29, 27), fill=D(IRON))
    return standing(art)


def litter_bin():
    """A green steel litter bin on a short post, slotted sides, a crumpled form poking out of it, 32 x 36."""
    art, d = sheet(32, 36)
    d.rectangle((15, 26, 17, 33), fill=B(IRON))
    d.polygon([(8, 10), (24, 10), (22, 27), (10, 27)], fill=B(PARK_GREEN))
    d.line((8, 10, 10, 27), fill=L(PARK_GREEN))
    d.line((24, 10, 22, 27), fill=D(PARK_GREEN))
    for x in (12, 16, 20):
        d.line((x, 13, x, 24), fill=D(PARK_GREEN))
    block(d, (7, 8, 25, 10), PARK_GREEN)
    d.polygon([(13, 8), (15, 3), (19, 4), (20, 8)], fill=L(PAPER))
    d.line((15, 5, 18, 6), fill=D(PAPER))
    return standing(art)


def tall_window():
    """A wall piece: a tall window of the President's office, small panes of blue sky, heavy red velvet
    curtains tied back, a stone sill, 32 x 48."""
    art, d = sheet(32, 48)
    block(d, (4, 2, 27, 43), SANDSTONE)
    d.rectangle((7, 5, 24, 40), fill=B(SKY))
    d.rectangle((7, 30, 24, 40), fill=L(SKY))
    d.ellipse((15, 9, 22, 14), fill=L(PAPER))
    for x in (12, 18):
        d.line((x, 5, x, 40), fill=B(PAPER))
    for y in (14, 23, 32):
        d.line((7, y, 24, y), fill=B(PAPER))
    for sx in (0, 1):
        x0 = 2 if sx == 0 else 23
        d.polygon([(x0, 0), (x0 + 7, 0), (x0 + (5 if sx == 0 else 2), 24), (x0 + 6 if sx == 0 else x0 + 1, 44),
                   (x0, 44)] if sx == 0 else
                  [(x0 + 7, 0), (x0, 0), (x0 + 2, 24), (x0 + 1, 44), (x0 + 7, 44)], fill=B(VELVET))
        for k in range(1, 4):
            xx = x0 + k * 2
            d.line((xx, 1, xx, 43), fill=D(VELVET) if k % 2 else L(VELVET))
        d.rectangle((x0, 24, x0 + 7, 26), fill=B(BRASS))
    block(d, (1, 0, 30, 1), BRASS)
    block(d, (2, 43, 29, 46), SANDSTONE)
    return outlined(art)


def globe():
    """A terrestrial globe on a turned wooden stand, a brass half meridian, invented green continents on a
    blue sea, 32 x 40."""
    art, d = sheet(32, 40)
    d.ellipse((5, 2, 27, 24), fill=B(SKY))
    d.ellipse((6, 3, 22, 18), fill=L(SKY))
    for box in ((9, 6, 16, 12), (12, 11, 17, 19), (18, 8, 24, 13), (20, 15, 24, 20)):
        d.ellipse(box, fill=B(LEAF))
    d.point([(10, 7), (19, 9)], fill=L(LEAF))
    d.arc((5, 2, 27, 24), 60, 220, fill=D(SKY), width=2)
    d.arc((3, 0, 29, 26), 270, 120, fill=B(BRASS), width=2)
    d.rectangle((15, 25, 17, 30), fill=B(WOOD))
    d.ellipse((12, 28, 20, 32), fill=B(WOOD))
    for sx in (-1, 1):
        d.line((16, 31, 16 + sx * 8, 37), fill=B(WOOD), width=2)
    d.line((16, 31, 16, 37), fill=D(WOOD), width=2)
    return standing(art)


def coat_stand():
    """A bentwood coat stand as tall as a person with a dark overcoat and a round black hat on its hooks,
    an umbrella leaning on its foot, 32 x 52."""
    art, d = sheet(32, 52)
    d.line((16, 4, 16, 46), fill=B(WOOD), width=2)
    d.line((16, 4, 16, 46), fill=L(WOOD))
    for sx in (-1, 1):
        d.arc((16 + sx * 7 - 4, 4, 16 + sx * 7 + 4, 12), 180 if sx < 0 else 270, 270 if sx < 0 else 360, fill=B(WOOD), width=2)
        d.line((16, 46, 16 + sx * 10, 49), fill=B(WOOD), width=2)
    ball(d, (14, 1, 18, 5), WOOD)
    # the overcoat on the left hook
    d.polygon([(8, 10), (14, 10), (15, 36), (5, 36), (6, 16)], fill=B(CHARCOAL))
    d.line((8, 10, 6, 16), fill=L(CHARCOAL))
    d.line((11, 12, 11, 34), fill=D(CHARCOAL))
    d.polygon([(9, 10), (11, 16), (13, 10)], fill=L(PAPER))
    # the hat on the right hook
    d.ellipse((17, 9, 29, 13), fill=DARK)
    d.pieslice((19, 3, 27, 15), 180, 360, fill=(48, 44, 62, 255))
    d.line((20, 8, 26, 8), fill=B(RED))
    # the umbrella
    d.line((24, 22, 26, 47), fill=B(TEAL), width=2)
    d.arc((22, 19, 27, 25), 180, 360, fill=B(WOOD))
    return standing(art)


def giant_stamp():
    """A rubber stamp as tall as a person on a low velvet-topped plinth, inked purple, a brass plate on the
    plinth, 32 x 52."""
    art, d = sheet(32, 52)
    block(d, (3, 40, 28, 48), WOOD)
    d.rectangle((3, 38, 28, 40), fill=B(VELVET))
    d.line((3, 38, 28, 38), fill=L(VELVET))
    d.rectangle((12, 43, 19, 45), fill=L(BRASS))
    rubber_stamp(d, 16, 6, 2)
    return standing(art)


def form_cupboard():
    """A tall wooden cupboard bursting with forms: its doors pushed open by the stacks inside, sheets
    escaping onto the floor, a key still in the lock, 32 x 52."""
    art, d = sheet(32, 52)
    block(d, (5, 3, 26, 48), WOOD)
    block(d, (3, 1, 28, 4), WOOD)
    d.rectangle((7, 6, 24, 45), fill=D(WOOD))
    rng = random.Random("cupboard")
    for y in range(7, 45, 3):
        x = 7 + rng.randint(0, 2)
        m = MANILA if rng.random() < 0.3 else PAPER
        d.rectangle((x, y, x + 16, y + 2), fill=B(m))
        d.line((x, y, x + 16, y), fill=L(m))
    for y in (17, 30):
        d.line((7, y, 24, y), fill=B(WOOD))
    # the doors swung open at the sides
    d.polygon([(5, 6), (1, 9), (1, 44), (5, 46)], fill=B(WOOD))
    d.polygon([(26, 6), (30, 9), (30, 44), (26, 46)], fill=D(WOOD))
    d.point((25, 26), fill=B(BRASS))
    for x, y, tilt in ((2, 46, 1), (20, 47, -1), (11, 48, 0)):
        d.polygon([(x, y), (x + 7, y + tilt), (x + 7, y + 3 + tilt), (x, y + 3)], fill=L(PAPER))
    d.polygon([(22, 10), (28, 7), (30, 10), (24, 13)], fill=L(PAPER))
    return standing(art)


def president_desk():
    """A desk of the President's office: dark polished wood with a panelled pedestal, a green banker's lamp,
    a stack of forms and an inkwell, 32 x 44."""
    art, d = sheet(32, 44)
    dark = ((168, 104, 70), (126, 72, 50), (86, 48, 38))
    d.rectangle((0, 18, 31, 22), fill=B(dark))
    d.line((0, 18, 31, 18), fill=L(dark))
    d.line((0, 22, 31, 22), fill=D(dark))
    block(d, (5, 22, 26, 41), dark)
    for y in (24, 32):
        d.rectangle((7, y, 24, y + 6), fill=D(dark))
        d.line((7, y, 24, y), fill=INK)
        d.rectangle((14, y + 3, 17, y + 3), fill=B(BRASS))
    # the lamp
    d.rectangle((3, 15, 10, 17), fill=B(BRASS))
    d.line((6, 15, 6, 9), fill=B(BRASS))
    d.pieslice((0, 3, 14, 14), 180, 360, fill=B(LAMP_GREEN))
    d.arc((0, 3, 14, 14), 190, 260, fill=L(LAMP_GREEN))
    d.rectangle((0, 8, 14, 9), fill=D(LAMP_GREEN))
    d.line((2, 10, 12, 10), fill=WARM_GLASS)
    # forms and the inkwell
    for k, y in enumerate(range(16, 9, -2)):
        d.rectangle((16 + k % 2, y, 26 + k % 2, y + 1), fill=L(PAPER) if k % 2 else B(PAPER))
    d.rectangle((27, 13, 30, 17), fill=DARK)
    d.point((28, 14), fill=(120, 120, 160, 255))
    d.line((29, 13, 31, 8), fill=L(PAPER))
    art = outlined(art)
    return grounded(art, (1, 40, 30, 43))


def clock_face_back():
    """A wall piece: the back of the great clock face, a disc of frosted glass letting the daylight through,
    its tick marks and hands seen from behind at five to twelve, an iron spider of struts, 32 x 32."""
    art, d = sheet(32, 32)
    d.ellipse((0, 0, 31, 31), fill=B(IRON))
    d.ellipse((2, 2, 29, 29), fill=(255, 246, 214, 255))
    d.ellipse((5, 4, 22, 20), fill=(255, 252, 236, 255))
    for k in range(12):
        t = math.radians(k * 30)
        for r in (11, 12):
            d.point((round(16 + r * math.sin(t)), round(16 - r * math.cos(t))), fill=(176, 160, 130, 255))
    for a in (45, 135, 225, 315):
        t = math.radians(a)
        d.line((16, 16, 16 + 13 * math.cos(t), 16 + 13 * math.sin(t)), fill=D(IRON))
    hands(d, 16, 16, 10, width=1, face_back=True)
    ball(d, (13, 13, 19, 19), IRON)
    return outlined(art)


def cog(d, cx, cy, r, m, teeth):
    """A cog of radius `r` with `teeth`, three tones and a dark hub."""
    pts = []
    for k in range(teeth * 4):
        t = 2 * math.pi * k / (teeth * 4)
        rr = r if k % 4 in (0, 1) else r - 2
        pts.append((cx + rr * math.cos(t), cy + rr * math.sin(t)))
    d.polygon(pts, fill=B(m))
    d.ellipse((cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2), fill=B(m))
    d.arc((cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2), 180, 270, fill=L(m))
    d.arc((cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2), 0, 90, fill=D(m))
    d.ellipse((cx - r // 2, cy - r // 2, cx + r // 2, cy + r // 2), outline=D(m))
    d.ellipse((cx - 1, cy - 1, cx + 1, cy + 1), fill=INK)


def cogs():
    """A wall piece: three meshed cogs in brass and iron on their spindles, 32 x 32."""
    art, d = sheet(32, 32)
    cog(d, 11, 12, 10, BRASS, 10)
    cog(d, 24, 20, 7, IRON, 8)
    cog(d, 10, 26, 5, BRASS, 6)
    return outlined(art)


def clock_weights():
    """Two long iron clock weights hanging on chains at different heights from a beam on two posts,
    32 x 48."""
    art, d = sheet(32, 48)
    for x in (2, 27):
        block(d, (x, 2, x + 2, 45), WOOD)
    block(d, (1, 0, 30, 3), WOOD)
    for x, top in ((11, 16), (21, 24)):
        for y in range(4, top, 2):
            d.point((x, y), fill=B(GALVANISED))
            d.point((x, y + 1), fill=D(GALVANISED))
        d.rectangle((x - 1, top, x + 1, top + 2), fill=B(BRASS))
        d.rounded_rectangle((x - 4, top + 3, x + 4, top + 17), 2, fill=B(IRON))
        d.line((x - 3, top + 4, x - 3, top + 16), fill=L(IRON))
        d.line((x + 3, top + 4, x + 3, top + 16), fill=D(IRON))
        for y in (top + 6, top + 14):
            d.line((x - 4, y, x + 4, y), fill=D(IRON))
    return standing(art)


def bell():
    """A bronze bell hung in a squat oak frame on the floor, its clapper showing, 32 x 44."""
    art, d = sheet(32, 44)
    for x in (3, 27):
        block(d, (x, 6, x + 2, 41), WOOD)
    block(d, (1, 3, 31, 7), WOOD)
    block(d, (1, 38, 31, 41), WOOD)
    d.rectangle((14, 7, 18, 10), fill=B(IRON))
    d.polygon([(12, 11), (20, 11), (22, 20), (26, 30), (6, 30), (10, 20)], fill=B(BRONZE))
    d.pieslice((11, 8, 21, 16), 180, 360, fill=B(BRONZE))
    d.line((12, 13, 9, 26), fill=L(BRONZE), width=2)
    d.line((21, 18, 24, 28), fill=D(BRONZE))
    d.rectangle((5, 29, 27, 31), fill=D(BRONZE))
    d.line((6, 29, 26, 29), fill=B(BRONZE))
    d.ellipse((14, 31, 18, 35), fill=B(IRON))
    return standing(art)


def clockwork():
    """The clock's movement: an iron frame on four legs packed with brass wheels, an escapement and a
    pendulum hanging below, 32 x 40."""
    art, d = sheet(32, 40)
    for x in (3, 27):
        d.rectangle((x, 4, x + 2, 36), fill=B(IRON))
        d.line((x, 4, x, 36), fill=L(IRON))
    d.rectangle((3, 4, 29, 6), fill=B(IRON))
    d.rectangle((3, 24, 29, 26), fill=B(IRON))
    d.line((3, 4, 29, 4), fill=L(IRON))
    cog(d, 11, 14, 7, BRASS, 9)
    cog(d, 21, 12, 5, BRASS, 7)
    cog(d, 22, 20, 3, GALVANISED, 5)
    d.line((16, 26, 16, 34), fill=B(BRASS))
    d.ellipse((13, 31, 19, 37), fill=B(BRASS))
    d.point((14, 32), fill=L(BRASS))
    return standing(art)


def gilt_ball():
    """A golden time ball stuck half way down its mast: a striped pole on a stone foot, the ball jammed
    with a wedge of paper under it, 32 x 48."""
    art, d = sheet(32, 48)
    block(d, (9, 39, 22, 45), STONE)
    d.rectangle((15, 2, 17, 39), fill=B(GREY_METAL))
    d.line((15, 2, 15, 39), fill=L(GREY_METAL))
    ball(d, (14, 0, 18, 4), BRASS)
    ball(d, (7, 17, 25, 35), BRASS)
    d.arc((10, 17, 22, 35), 90, 270, fill=D(BRASS))
    d.line((8, 26, 24, 26), fill=D(BRASS))
    d.ellipse((10, 19, 15, 23), fill=WARM_GLASS_LIGHT)
    d.polygon([(12, 35), (21, 35), (20, 38), (13, 38)], fill=L(PAPER))
    return standing(art)


PICTURES = {
    "buildings/casa_sellos_9.png": casa_sellos,
    "buildings/ventanilla_5.png": ventanilla,
    "objects/pozo_obra.png": pit_tile,
    "objects/andamio_pozo.png": pit_scaffold,
    "objects/escalera_pozo.png": pit_ladder,
    "objects/farola_sol.png": triple_lamp,
    "objects/retrato_sello.png": stamp_portrait,
    "objects/paraguero.png": umbrella_stand,
    "objects/banco_espera.png": waiting_seats,
    "objects/planta_oficina.png": office_plant,
    "objects/numero_turno.png": queue_display,
    "objects/reloj_pared.png": wall_clock,
    "objects/plano_obra.png": works_plan,
    "objects/casco_obra.png": helmets,
    "objects/maqueta_tunel.png": tunnel_model,
    "objects/cono.png": cones,
    "objects/pala.png": shovels,
    "objects/valla_mini.png": mini_barrier,
    "objects/archivador.png": filing_cabinet,
    "objects/sello_goma.png": stamp_rack,
    "objects/torre_papel.png": paper_tower,
    "objects/ventanilla_mini.png": desk_window,
    "objects/bandeja_entrada.png": in_tray,
    "objects/bandeja_salida.png": out_tray,
    "objects/jardinera.png": planter,
    "objects/cartel_parque.png": park_sign,
    "objects/regadera.png": watering_can,
    "objects/maceta.png": flower_pot,
    "objects/banco_parque.png": park_bench,
    "objects/papelera.png": litter_bin,
    "objects/ventanal.png": tall_window,
    "objects/globo_terraqueo.png": globe,
    "objects/perchero.png": coat_stand,
    "objects/sello_gigante.png": giant_stamp,
    "objects/armario_formularios.png": form_cupboard,
    "objects/mesa_presidente.png": president_desk,
    "objects/esfera_reloj.png": clock_face_back,
    "objects/engranaje.png": cogs,
    "objects/pesas.png": clock_weights,
    "objects/campana.png": bell,
    "objects/maquinaria.png": clockwork,
    "objects/bola_dorada.png": gilt_ball,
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
