#!/usr/bin/env python3
"""People made without an image model: walking sheets and fight figures recoloured and recombined from
drawings already in the repo.

  .venv/bin/python engine/lillomon/tools/art/recoloured.py [name ...]        (no names: all; `figures` for the fight figures)

A walking sheet starts from a sheet in assets/actors/: its exact palette colours are swapped, a head can
be taken from another sheet, and small features (headphones) are painted per facing. A fight figure starts
from a drawing in source/trainers/, recoloured by hue inside regions, and is written as source/trainers/<name>.png and cut the way trainers.py cuts the drawn ones, so
`portraits.py --from-figure <name>` cuts its face like the others'. Nothing is sent to a paid service.
"""
import colorsys
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
import trainers  # noqa: E402

ACTORS = ROOT / "assets" / "actors"
FIGURES = HERE / "source" / "trainers"
FW, FH = 32, 64
DOWN, RIGHT, UP, LEFT = range(4)


# ---------------------------------------------------------------- walking sheets


def frames(sheet):
    """Yields (facing, frame, x0, y0) for the sixteen frames of a walking sheet."""
    for facing in range(4):
        for frame in range(4):
            yield facing, frame, frame * FW, facing * FH


def swap(sheet, colours, rows=None, test=None):
    """Swaps exact colours (rgb -> rgb) in every frame, only on frame rows in `rows` if given, and only where
    `test(px, x, y)` holds if given."""
    px = sheet.load()
    for facing, frame, x0, y0 in frames(sheet):
        for y in range(FH):
            if rows and not rows[0] <= y <= rows[1]:
                continue
            for x in range(FW):
                p = px[x0 + x, y0 + y]
                if p[3] and p[:3] in colours and (test is None or test(px, x0 + x, y0 + y)):
                    px[x0 + x, y0 + y] = colours[p[:3]] + (p[3],)
    return sheet


def with_head(body, head, cut):
    """`body` with the rows above `cut` of every frame taken from `head` instead."""
    out = body.copy()
    for facing, frame, x0, y0 in frames(body):
        out.paste((0, 0, 0, 0), (x0, y0, x0 + FW, y0 + cut))
        out.alpha_composite(head.crop((x0, y0, x0 + FW, y0 + cut)), (x0, y0))
    return out


def paint(sheet, facing, dots):
    """Paints {(x, y): rgb} on the four frames of one facing, in frame coordinates."""
    px = sheet.load()
    for frame in range(4):
        for (x, y), colour in dots.items():
            px[frame * FW + x, facing * FH + y] = colour + (255,)


TENDERO2_HAIR = {(63, 58, 52): (176, 176, 184), (52, 35, 51): (112, 110, 120), (31, 26, 32): (62, 60, 70), (66, 76, 71): (146, 146, 156)}
TENDERO2_SHIRT = {(120, 168, 87): (246, 246, 242), (85, 134, 78): (216, 218, 226), (47, 91, 46): (156, 160, 174), (66, 76, 71): (120, 124, 138),
                  (25, 46, 15): (70, 72, 86)}
TENDERO2_APRON = {(209, 215, 229): (70, 56, 54), (165, 173, 191): (52, 42, 42), (138, 144, 158): (42, 34, 36), (84, 81, 96): (26, 22, 28),
                  (93, 106, 127): (60, 50, 52), (246, 244, 241): (92, 76, 72)}


def tabernero():
    """The barman, a grown-up: tendero2's sheet with grey hair, a white shirt and a dark apron."""
    sheet = Image.open(ACTORS / "tendero2.png").convert("RGBA")
    swap(sheet, TENDERO2_HAIR, rows=(0, 29))
    swap(sheet, TENDERO2_APRON, rows=(30, 63))
    swap(sheet, TENDERO2_SHIRT, rows=(29, 63))
    return sheet


CELADORA_SCRUBS = [(44, 73, 131), (52, 85, 131), (69, 116, 158), (71, 141, 183), (78, 129, 178), (94, 165, 209)]
CELADORA_SKIN = {(218, 138, 100): (232, 176, 134), (208, 130, 83): (222, 164, 118), (181, 103, 73): (200, 136, 100), (165, 80, 65): (176, 104, 80),
                 (122, 54, 54): (132, 70, 60), (182, 145, 118): (226, 190, 160), (137, 72, 57): (150, 86, 68), (155, 95, 76): (184, 122, 92)}
VECINA_SKIN = {(238, 171, 110): (232, 176, 134), (216, 136, 97): (214, 154, 112), (196, 117, 76): (200, 136, 100), (153, 91, 61): (170, 104, 78),
               (123, 65, 51): (132, 70, 60), (232, 168, 131): (236, 184, 146), (197, 151, 113): (220, 176, 140), (160, 111, 88): (176, 120, 96),
               (147, 62, 75): (156, 76, 80), (178, 82, 84): (186, 96, 96)}
VECINA_HAIR = {(74, 56, 56): (104, 100, 108), (55, 35, 35): (66, 62, 72), (104, 76, 76): (156, 154, 164), (35, 21, 23): (38, 34, 44),
               (54, 22, 51): (50, 46, 58), (98, 25, 82): (60, 56, 68), (99, 47, 112): (90, 88, 100), (140, 29, 113): (80, 78, 90)}


def paqui():
    """Paqui, a grown-up: celadora's body under vecina's short bob, hair gone salt and pepper, a mustard work jacket, dark work
    trousers and boots, a pair of headphones round her neck."""
    body = Image.open(ACTORS / "celadora.png").convert("RGBA")
    head = Image.open(ACTORS / "vecina.png").convert("RGBA")
    swap(body, CELADORA_SKIN)
    swap(head, VECINA_SKIN)
    swap(head, VECINA_HAIR, rows=(0, 29))
    swap(body, dict(zip(CELADORA_SCRUBS, [(118, 74, 34), (146, 96, 38), (184, 128, 42), (204, 148, 46), (196, 140, 46), (232, 180, 62)])), rows=(30, 47))
    swap(body, dict(zip(CELADORA_SCRUBS, [(28, 28, 36), (38, 38, 48), (50, 50, 60), (60, 60, 72), (56, 56, 68), (72, 72, 86)])), rows=(48, 63))
    swap(body, {(254, 253, 254): (110, 80, 62), (234, 227, 229): (96, 70, 54), (186, 185, 206): (78, 56, 46), (141, 160, 177): (86, 62, 50),
                (103, 103, 131): (56, 40, 36), (83, 85, 104): (46, 34, 32)}, rows=(52, 63))
    sheet = with_head(body, head, 30)
    cup, rim, shine = (52, 52, 64), (18, 18, 26), (150, 150, 170)

    def phone(x0, y0, light_left):
        dots = {}
        for y in range(y0, y0 + 4):
            for x in range(x0, x0 + 3):
                edge = y in (y0, y0 + 3) or x in (x0, x0 + 2)
                dots[(x, y)] = rim if edge else cup
        dots[(x0 + 1 if light_left else x0 + 1, y0 + 1)] = shine
        return dots
    paint(sheet, DOWN, {**phone(9, 28, True), **phone(20, 28, False)})
    paint(sheet, RIGHT, phone(14, 28, True))
    paint(sheet, LEFT, phone(15, 28, True))
    paint(sheet, UP, {(8, 29): rim, (8, 30): rim, (23, 29): rim, (23, 30): rim})
    return sheet


ALBERTO_HAIR = {(95, 67, 61): (44, 38, 44), (67, 51, 49): (28, 24, 30), (58, 35, 28): (20, 16, 22)}
ALBERTO_JACKET = {(235, 119, 39): (46, 46, 56), (205, 87, 27): (32, 32, 40), (129, 55, 20): (18, 18, 24), (155, 52, 35): (22, 22, 30),
                  (255, 216, 127): (54, 54, 66), (239, 205, 107): (48, 48, 60), (217, 160, 83): (34, 34, 44), (211, 144, 51): (34, 34, 44),
                  (171, 103, 57): (24, 24, 32)}
ALBERTO_TROUSERS = {(103, 107, 63): (38, 38, 48), (67, 51, 49): (20, 20, 28), (90, 83, 93): (70, 70, 84)}
ALBERTO_RIM = (104, 108, 126)
ALBERTO_TOP = ((206, 210, 218), (168, 172, 184), (112, 116, 128))
PABLO_SHIRT = {(62, 76, 97): (212, 44, 50), (34, 56, 97): (176, 30, 44), (39, 36, 63): (118, 20, 38)}
PABLO_TRIM = (250, 204, 40)
PABLO_HAIR = {(54, 50, 48): (84, 56, 40), (38, 34, 32): (56, 36, 28), (42, 38, 36): (60, 40, 30), (43, 50, 26): (60, 40, 30)}
PABLO_BEARD = (62, 40, 34)
PABLO_HELD = {(57, 129, 203), (94, 164, 228), (48, 92, 153), (93, 138, 197), (244, 238, 100), (120, 188, 86), (195, 195, 50), (219, 57, 105), (222, 37, 65), (237, 108, 145)}
PABLO_HELD_PALE = {(240, 246, 253), (248, 223, 227), (175, 178, 202)}


def alberto():
    """Alberto, a grown-up: chatarrero's sheet with very dark hair combed back, the hairline a little high at the temples, a little longer
    behind, a dark full beard, a black leather jacket with pale edges and zips, open over a pale grey hooded top with a
    plain dark smudge, black trousers."""
    sheet = Image.open(ACTORS / "chatarrero.png").convert("RGBA")
    swap(sheet, ALBERTO_HAIR, rows=(0, 30))
    swap(sheet, ALBERTO_JACKET, rows=(27, 52))
    swap(sheet, ALBERTO_TROUSERS, rows=(44, 63))
    blacks = set(ALBERTO_JACKET.values())

    def seam(px, x, y):
        beside = [px[x + dx, y + dy] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + dx < sheet.width and 0 <= y + dy < sheet.height]
        return any(c[:3] in blacks for c in beside) and any(c[3] == 0 for c in beside)
    swap(sheet, {(133, 66, 42): ALBERTO_RIM, (129, 55, 20): ALBERTO_RIM, (18, 18, 24): ALBERTO_RIM}, rows=(27, 50), test=seam)

    def inside(px, x, y):
        return sum(px[x + dx, y + dy][:3] in blacks for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))) >= 2
    swap(sheet, {(133, 66, 42): (18, 18, 24), (129, 55, 20): (18, 18, 24), (155, 52, 35): (18, 18, 24)}, rows=(27, 50), test=inside)
    px = sheet.load()
    hair, top, shade, smudge = ALBERTO_HAIR[(95, 67, 61)], *ALBERTO_TOP

    def skin(p):
        return p[3] == 255 and p[0] > 190 and 110 < p[1] < 210 and p[2] < 180 and p[0] - p[2] > 60
    # the hair: over the crown and down the back
    grown = {DOWN: [(y, 5, 26) for y in range(9, 16)] + [(16, 11, 20), (16, 5, 6), (16, 25, 26), (17, 5, 6), (17, 25, 26)],
             RIGHT: [(y, 3, 25) for y in range(9, 15)] + [(15, 3, 21), (16, 3, 18)] + [(y, 3, 11) for y in range(17, 30)],
             LEFT: [(y, 6, 28) for y in range(9, 15)] + [(15, 10, 28), (16, 13, 28)] + [(y, 20, 28) for y in range(17, 30)],
             UP: [(y, 4, 27) for y in range(8, 30)]}
    for facing, frame, x0, y0 in frames(sheet):
        for y, xa, xb in grown[facing]:
            for x in range(xa, xb + 1):
                if skin(px[x0 + x, y0 + y]):
                    px[x0 + x, y0 + y] = hair + (255,)
    # the hooded top between the open fronts of the jacket, and the zips
    front = {(x, y): top for y in range(32, 47) for x in range(13, 19)}
    front |= {(13, y): shade for y in range(32, 47)} | {(x, 31): shade for x in (12, 13, 18, 19)}
    front |= {(x, y): smudge for x in (15, 16, 17) for y in (37, 38)} | {(16, 39): smudge}
    front |= {(10, 36): ALBERTO_RIM, (21, 36): ALBERTO_RIM, (10, 41): ALBERTO_RIM, (21, 41): ALBERTO_RIM} | {(12, y): ALBERTO_RIM for y in range(33, 46, 3)}
    paint(sheet, DOWN, front)
    paint(sheet, RIGHT, {(x, y): top for x in (20, 21) for y in range(31, 44)} | {(19, 36): ALBERTO_RIM, (19, 41): ALBERTO_RIM})
    paint(sheet, LEFT, {(x, y): top for x in (10, 11) for y in range(31, 44)} | {(12, 36): ALBERTO_RIM, (12, 41): ALBERTO_RIM})
    return sheet


def empty_hand(sheet):
    """Takes what diego's sheet holds out of every frame: seen from the front and the back the arm of that side becomes
    the mirror of the other; seen from the right what sticks out behind is cleared, and the frames seen from the left are
    those mirrored."""
    px = sheet.load()

    def held(x, y):
        p = px[x, y]
        return p[3] and (p[:3] in PABLO_HELD or (p[:3] in PABLO_HELD_PALE and y % FH < 50))
    for facing, frame, x0, y0 in frames(sheet):
        mine = [(x, y) for y in range(28, 56) for x in range(FW) if held(x0 + x, y0 + y)]
        if facing == LEFT:
            right = sheet.crop((x0, RIGHT * FH, x0 + FW, RIGHT * FH + FH)).transpose(Image.FLIP_LEFT_RIGHT)
            sheet.paste(right, (x0, y0))
            px = sheet.load()
        elif facing == RIGHT:
            edges = [(x, y) for y in range(28, 56) for x in range(17, FW) if px[x0 + x, y0 + y][:3] in ((34, 56, 97), (39, 36, 63)) and px[x0 + x, y0 + y][3]
                     and not any(px[x0 + x + dx, y0 + y + dy][:3] == (62, 76, 97) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if x + dx < FW)]
            for x, y in mine + edges:
                px[x0 + x, y0 + y] = (0, 0, 0, 0)
        elif mine:
            left = sum(x for x, _ in mine) / len(mine) < FW / 2
            xa, xb = (0, 15) if left else (16, FW - 1)
            for y in range(min(y for _, y in mine) - 2, max(y for _, y in mine) + 3):
                for x in range(xa, xb + 1):
                    px[x0 + x, y0 + y] = px[x0 + FW - 1 - x, y0 + y]
    # what is left loose beside the body goes too
    for facing, frame, x0, y0 in frames(sheet):
        solid = {(x, y) for y in range(FH - 4) for x in range(FW) if px[x0 + x, y0 + y][3]}
        while solid:
            piece, edge = set(), [next(iter(solid))]
            while edge:
                at = edge.pop()
                if at in solid:
                    solid.discard(at)
                    piece.add(at)
                    edge += [(at[0] + dx, at[1] + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            if len(piece) < 20:
                for x, y in piece:
                    px[x0 + x, y0 + y] = (0, 0, 0, 0)


def pablo():
    """Pablo, a grown-up: diego's sheet with dark brown hair that stands up a little at the front, a full short beard, a wide
    smile, a plain red shirt with yellow at the collar and at the end of each sleeve, and nothing in his hands."""
    sheet = Image.open(ACTORS / "diego.png").convert("RGBA")
    empty_hand(sheet)
    swap(sheet, PABLO_HAIR, rows=(0, 30))
    swap(sheet, PABLO_SHIRT, rows=(26, 50))
    px = sheet.load()
    red = {c + (255,) for c in PABLO_SHIRT.values()}

    def skin(p):
        return p[3] == 255 and p[0] > 200 and 120 < p[1] < 210 and p[2] < 180 and p[0] - p[2] > 60
    for facing, frame, x0, y0 in frames(sheet):
        trim = []
        for x in range(FW):
            column = [y for y in range(26, 52) if px[x0 + x, y0 + y] in red]
            if not column:
                continue
            if skin(px[x0 + x, y0 + column[-1] + 1]) and column[-1] < 42:
                trim.append((x, column[-1]))
            if 11 <= x <= 20 and facing == DOWN:
                trim.append((x, column[0]))
        for x, y in trim:
            px[x0 + x, y0 + y] = PABLO_TRIM + (255,)
    hair, teeth = PABLO_HAIR[(54, 50, 48)], (250, 250, 246)
    dark = PABLO_HAIR[(38, 34, 32)]
    beard = {(x, y): PABLO_BEARD for x, y in ((8, 21), (9, 22), (9, 23), (10, 24), (11, 22), (12, 22), (13, 22), (14, 22), (15, 22), (16, 22), (17, 22), (18, 22),
                                              (19, 22), (20, 22), (20, 23), (19, 24), (21, 21))}
    paint(sheet, DOWN, {**beard, **{(x, 23): teeth for x in range(12, 18)}})
    # the tuft: two rows standing on the front of the hair
    px = sheet.load()
    for facing, frame, x0, y0 in frames(sheet):
        top = next(y for y in range(FH) if any(px[x0 + x, y0 + y][3] for x in range(FW)))
        across = [x for x in range(FW) if px[x0 + x, y0 + top + 1][3]]
        if facing == UP:
            continue
        across = [x for x in range(FW) if px[x0 + x, y0 + top + 2][3]]
        a, b = across[0], across[-1]
        if facing == DOWN:
            lifted = [(x, top, hair) for x in range(a + 1, b)] + [(x, top - 1, hair) for x in range(a + 3, b - 2)]
            lifted += [(x, top - 2, dark) for x in range(a + 3, b - 2)] + [(a, top, dark), (b, top, dark), (a + 1, top - 1, dark), (a + 2, top - 1, dark), (b - 1, top - 1, dark), (b - 2, top - 1, dark)]
        else:
            step = 1 if facing == RIGHT else -1
            front = b - 1 if facing == RIGHT else a + 1
            lifted = [(front - step * i, top, hair) for i in range(0, 9)] + [(front - step * i, top - 1, hair) for i in range(0, 5)]
            lifted += [(front - step * i, top - 2, dark) for i in range(0, 5)] + [(front + step, top, dark), (front + step, top - 1, dark)]
            lifted += [(front - step * i, top - 1, dark) for i in range(5, 9)]
        for x, y, colour in lifted:
            px[x0 + x, y0 + y] = colour + (255,)
        if facing == RIGHT:
            reds = {c + (255,) for c in PABLO_SHIRT.values()}
            for y in range(28, 56):
                for x in range(18, FW - 1):
                    if px[x0 + x, y0 + y] in reds and (y >= 45 or (px[x0 + x - 1, y0 + y] not in reds and px[x0 + x + 1, y0 + y] not in reds)):
                        px[x0 + x, y0 + y] = (0, 0, 0, 0)
    for frame in range(4):
        sheet.paste(sheet.crop((frame * FW, RIGHT * FH, frame * FW + FW, RIGHT * FH + FH)).transpose(Image.FLIP_LEFT_RIGHT), (frame * FW, LEFT * FH))
    return sheet


ADELA_HAIR = {(56, 42, 54): (58, 36, 30), (74, 62, 79): (94, 60, 42), (112, 109, 113): (136, 94, 64)}
ADELA_SKIN = {(254, 165, 120): (252, 214, 188), (243, 182, 129): (252, 222, 198), (226, 148, 104): (238, 190, 160), (218, 126, 80): (224, 168, 138),
              (175, 103, 80): (194, 134, 112), (218, 177, 161): (240, 204, 184)}
ADELA_SKIN_EDGE = {(136, 50, 50): (150, 86, 74), (163, 53, 51): (176, 108, 90), (97, 44, 68): (130, 72, 66), (164, 43, 80): (214, 120, 120),
                   (131, 58, 24): (150, 86, 74), (174, 64, 40): (176, 108, 90), (208, 80, 42): (194, 134, 112)}
ADELA_DRESS = {(254, 144, 45): (86, 170, 98), (231, 94, 37): (62, 140, 80), (208, 80, 42): (52, 124, 72), (174, 64, 40): (44, 110, 66),
               (163, 53, 51): (34, 88, 56), (136, 50, 50): (28, 72, 50), (97, 44, 68): (28, 72, 50), (56, 42, 54): (28, 72, 50), (74, 62, 79): (34, 88, 56),
               (81, 124, 167): (86, 170, 98), (65, 87, 137): (62, 140, 80), (50, 54, 102): (34, 88, 56), (22, 65, 92): (44, 110, 66),
               (45, 72, 142): (62, 140, 80), (98, 44, 210): (62, 140, 80), (123, 58, 111): (34, 88, 56)}
ADELA_GOLD = ((244, 204, 84), (204, 152, 52))
ADELA_BOOT = ((246, 150, 190), (236, 104, 156), (160, 48, 104))
ADELA_TIGHTS = ((240, 230, 208), (206, 190, 168))
ADELA_SMILE = (206, 96, 100)
## The rows of chavala's frame that go, both of the body: Adela stands as tall as the smallest of the cast.
ADELA_ROWS_OUT = (44, 47)
## facing -> the hair that falls past the shoulders, as (row, first column, last column) of the finished frame.
ADELA_LOCKS = {
    DOWN: [(42, 3, 6), (43, 3, 6), (44, 2, 5), (45, 2, 5), (46, 3, 5), (47, 3, 6), (48, 4, 5),
           (42, 21, 24), (43, 21, 24), (44, 22, 25), (45, 22, 25), (46, 22, 24), (47, 21, 24), (48, 22, 23)],
    UP: [(y, 7, 23) for y in range(40, 46)] + [(46, 8, 22), (47, 8, 22), (48, 9, 12), (48, 14, 18), (48, 20, 21), (49, 10, 11), (49, 15, 17)],
    RIGHT: [(y, 9, 15) for y in range(40, 45)] + [(45, 10, 15), (46, 10, 14), (47, 11, 14), (48, 11, 13), (49, 12, 13)],
    LEFT: [(y, 16, 22) for y in range(40, 45)] + [(45, 16, 21), (46, 17, 21), (47, 17, 20), (48, 18, 20), (49, 18, 19)],
}
## facing -> the gold clip, worn over her left temple, as (column, row) dots.
ADELA_CLIP = {DOWN: [(19, 28), (20, 29)], LEFT: [(13, 28), (14, 29)], UP: [(8, 29)]}
## facing -> the columns of the waist the gold sash crosses.
ADELA_WAIST = {DOWN: (7, 18), UP: (9, 19), RIGHT: (16, 25), LEFT: (8, 17)}


def adela():
    """Adela, the smallest build: chavala's sheet two rows shorter, with fair skin, her bob grown into long wavy dark brown hair
    held by a gold clip, a green dress with a gold sash, cream tights and pink wellingtons."""
    drawn = Image.open(ACTORS / "chavala.png").convert("RGBA")
    sheet = Image.new("RGBA", drawn.size, (0, 0, 0, 0))
    for facing, frame, x0, y0 in frames(drawn):
        kept = [y for y in range(FH) if y not in ADELA_ROWS_OUT]
        for at, y in enumerate(kept, FH - len(kept)):
            sheet.paste(drawn.crop((x0, y0 + y, x0 + FW, y0 + y + 1)), (x0, y0 + at))
    swap(sheet, ADELA_HAIR, rows=(0, 41))
    swap(sheet, ADELA_SKIN)
    swap(sheet, ADELA_SKIN_EDGE, rows=(0, 41))
    swap(sheet, ADELA_DRESS, rows=(42, 55))
    px = sheet.load()
    light, pink, edge = ADELA_BOOT
    for facing, frame, x0, y0 in frames(sheet):
        for y in range(50, 54):
            for x in range(FW):
                p = px[x0 + x, y0 + y]
                beside = [px[x0 + x + dx, y0 + y + dy][:3] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + dx < FW]
                if p[3] == 255 and p[:3] in ADELA_DRESS.values() and p[:3] != ADELA_DRESS[(254, 144, 45)] and any(c in ADELA_SKIN.values() for c in beside) \
                        and sum(c in ADELA_DRESS.values() for c in beside) <= 2 and p[:3] in (ADELA_DRESS[(136, 50, 50)], ADELA_DRESS[(163, 53, 51)]):
                    px[x0 + x, y0 + y] = ADELA_SKIN_EDGE[(136, 50, 50)] + (255,)
        first, last = ADELA_WAIST[facing]
        for x in range(first, last + 1):
            for y, gold in zip((50, 51), ADELA_GOLD):
                if px[x0 + x, y0 + y][3] == 255 and px[x0 + x, y0 + y][:3] in ADELA_DRESS.values():
                    px[x0 + x, y0 + y] = gold + (255,)
        for y in range(57, FH):
            for x in range(FW):
                p = px[x0 + x, y0 + y]
                if p[3] != 255:
                    continue
                dark = sum(p[:3]) < 330
                if y == 57:
                    px[x0 + x, y0 + y] = ADELA_TIGHTS[dark] + (255,)
                else:
                    px[x0 + x, y0 + y] = (edge if dark else light if sum(p[:3]) > 640 else pink) + (255,)
        # The skirt is full: its last rows flare past the hips and a hem with gold dots covers the knees.
        green = [x for x in range(FW) if px[x0 + x, y0 + 54][3] == 255 and px[x0 + x, y0 + 54][:3] in ADELA_DRESS.values()]
        if green:
            cloth, shade, line = ADELA_DRESS[(254, 144, 45)], ADELA_DRESS[(231, 94, 37)], ADELA_DRESS[(163, 53, 51)]
            for y, wider in ((54, 1), (55, 2), (56, 2)):
                first, last = max(green[0] - wider, 0), min(green[-1] + wider, FW - 1)
                for x in range(first, last + 1):
                    colour = line if x in (first, last) else shade if y == 56 or x > last - 4 else cloth
                    if y == 56 and first < x < last and (x - first) % 4 == 2:
                        colour = ADELA_GOLD[0]
                    px[x0 + x, y0 + y] = colour + (255,)
    dark, mid, shine = ADELA_HAIR[(56, 42, 54)], ADELA_HAIR[(74, 62, 79)], ADELA_HAIR[(112, 109, 113)]
    for facing, spans in ADELA_LOCKS.items():
        dots = {}
        for y, first, last in spans:
            for x in range(first, last + 1):
                dots[(x, y)] = mid
        for (x, y) in list(dots):
            if any((x + dx, y + dy) not in dots and not (dy == -1 and y == min(row for _, row in dots)) for dx, dy in ((1, 0), (-1, 0), (0, 1))):
                dots[(x, y)] = dark
        for (x, y) in list(dots):
            if dots[(x, y)] == mid and (x + y // 2 % 2) % 4 == 0 and y % 4 != 3:
                dots[(x, y)] = shine
        paint(sheet, facing, dots)
    for facing, dots in ADELA_CLIP.items():
        paint(sheet, facing, {dot: gold for dot, gold in zip(dots, ADELA_GOLD)})
    paint(sheet, DOWN, {(13, 40): ADELA_SMILE, (14, 40): ADELA_SMILE, (15, 40): ADELA_SMILE})
    return sheet


# ---------------------------------------------------------------- fight figures


def hsv(p):
    h, s, v = colorsys.rgb_to_hsv(p[0] / 255, p[1] / 255, p[2] / 255)
    return h * 360, s, v


def toned(target, v, ref, soft=0.0):
    """`target` lit as a pixel of value `v` is lit against a reference value `ref`, so shading is kept;
    `soft` keeps that share of the target whatever the light, for a skin lifted from a much darker one."""
    k = soft + (1 - soft) * v / ref
    return tuple(max(0, min(255, round(c * k))) for c in target)


def recolour(im, rules):
    """Applies the first matching rule to each solid pixel. A rule is (box or None, test(h, s, v, x, y),
    change(rgb, h, s, v) -> rgb)."""
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            p = px[x, y]
            if p[3] < 128:
                continue
            h, s, v = hsv(p)
            for box, test, change in rules:
                if box and not (box[0] <= x <= box[2] and box[1] <= y <= box[3]):
                    continue
                if test(h, s, v, x, y):
                    px[x, y] = change(p, h, s, v) + (p[3],)
                    break
    return im


def outline_colour(h, s, v):
    return s > 0.6 and v < 0.3 and 200 <= h <= 260


def figure_paqui():
    """Paqui, a grown-up sound and light technician: soldadora's drawing with the welding mask gone for short salt and pepper
    hair, lighter skin, the cheek wiped clean, the apron turned into dark work dungarees, headphones round
    her neck."""
    im = Image.open(FIGURES / "soldadora.png").convert("RGBA")
    px = im.load()
    ink = (12, 14, 46)
    cx, cy, rx, ry = 192, 122, 64, 56
    inside = lambda x, y: ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1  # noqa: E731
    helmet = lambda p: 195 <= hsv(p)[0] <= 220 and hsv(p)[1] <= 0.35 and 0.2 <= hsv(p)[2] <= 0.6  # noqa: E731
    hair = set()
    for y in range(40, 140):
        for x in range(110, 280):
            p = px[x, y]
            skin = p[3] >= 128 and 12 <= hsv(p)[0] <= 35 and hsv(p)[1] >= 0.35 and hsv(p)[2] >= 0.45
            mask_line = p[3] >= 128 and (helmet(p) or outline_colour(*hsv(p)))
            if inside(x, y) and y <= 110 and not skin:
                hair.add((x, y))
            elif inside(x, y) and mask_line and hsv(p)[1] < 0.6:
                hair.add((x, y))
            elif not inside(x, y) and y < 118 and (mask_line or p[3] < 255):
                px[x, y] = (0, 0, 0, 0)
    # a fringe of short locks hanging over the brow
    for x0 in range(140, 236, 13):
        tip = 124 + (x0 * 7) % 5
        for y in range(108, tip + 1):
            half = 6 * (tip - y) / (tip - 108)
            for x in range(round(x0 + 6 - half), round(x0 + 6 + half) + 1):
                hair.add((x, y))
    grey = ((66, 64, 76), (104, 100, 112), (146, 144, 154), (196, 194, 204))
    for x, y in hair:
        near_edge = any((x + dx, y + dy) not in hair and (not inside(x + dx, y + dy) or px[x + dx, y + dy][3] < 128 or y + dy > 110)
                        for dx, dy in ((4, 0), (-4, 0), (0, -4), (0, 4)))
        if near_edge:
            px[x, y] = ink + (255,)
            continue
        # locks combed down from the crown: bands by angle, darker to the right and low, lighter strands for the grey
        a = math.degrees(math.atan2(y - (cy - ry + 6), x - cx))
        lock = int((a + 180) // 9)
        edge_of_lock = (a + 180) % 9 < 1.6
        colour = grey[1]
        if edge_of_lock:
            colour = grey[0]
        elif lock % 3 == 0 and y < 100:
            colour = grey[2]
        if x > cx + 25 or y > 112:
            colour = grey[0] if edge_of_lock or y > 116 else grey[1]
        if x < cx - 5 and 74 < y < 92 and not edge_of_lock and lock % 2:
            colour = grey[3]
        px[x, y] = colour + (255,)
    recolour(im, [
        (None, lambda h, s, v, x, y: outline_colour(h, s, v), lambda p, h, s, v: p[:3]),
        ((120, 100, 270, 260), lambda h, s, v, x, y: v < 0.2 and s < 0.5, lambda p, h, s, v: toned((96, 94, 104), v, 0.15)),
        ((140, 240, 255, 430), lambda h, s, v, x, y: 15 <= h <= 32 and s >= 0.45 and v <= 0.55, lambda p, h, s, v: toned((62, 64, 78), v, 0.5)),
        (None, lambda h, s, v, x, y: 12 <= h <= 32 and s >= 0.4 and v >= 0.6, lambda p, h, s, v: toned((236, 186, 148), v, 0.76)),
    ])
    # the smudge on her cheek wiped to the skin round it
    clean = px[192, 158]
    for y in range(153, 182):
        for x in range(200, 232):
            h, s, v = hsv(px[x, y])
            if px[x, y][3] and not outline_colour(h, s, v) and v < 0.8 and abs(v - hsv(clean)[2]) > 0.06:
                px[x, y] = clean
    d = ImageDraw.Draw(im)
    for x0, y0 in ((150, 192), (226, 188)):
        d.rounded_rectangle((x0, y0, x0 + 22, y0 + 30), 8, fill=ink + (255,))
        d.rounded_rectangle((x0 + 4, y0 + 4, x0 + 18, y0 + 26), 6, fill=(44, 44, 54, 255))
        d.rectangle((x0 + 6, y0 + 7, x0 + 9, y0 + 14), fill=(150, 150, 170, 255))
    d.arc((158, 196, 240, 236), 20, 160, fill=ink + (255,), width=6)
    d.arc((161, 198, 237, 233), 20, 160, fill=(44, 44, 54, 255), width=2)
    return im


FIGURE_MAKERS = {"paqui": figure_paqui}


def cut_figure(source):
    """The fight figure trainers.py would cut from `source`: TALL pixels high, its colours flattened."""
    im = trainers.unpaper(source.copy())
    im = im.crop(im.getchannel("A").point(lambda a: 255 if a > 127 else 0).getbbox())
    small = im.resize((max(1, round(im.width * trainers.TALL / im.height)), trainers.TALL), Image.BOX)
    alpha = small.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    flat = small.convert("RGB").quantize(trainers.COLOURS, method=Image.MEDIANCUT, dither=Image.Dither.NONE, kmeans=2).convert("RGB")
    flat.putalpha(alpha)
    return flat


def figures(out):
    made = {}
    for name, make in FIGURE_MAKERS.items():
        source = make()
        FIGURES.mkdir(parents=True, exist_ok=True)
        source.save(FIGURES / f"{name}.png", optimize=True)
        made[name] = cut_figure(source)
    (out / "trainers").mkdir(parents=True, exist_ok=True)
    made["paqui"].save(out / "trainers" / "paqui.png")
    print("made trainers/paqui.png", made["paqui"].size)


SHEETS = {"paqui": paqui, "tabernero": tabernero, "alberto": alberto, "pablo": pablo, "adela": adela}


def main(names, out=None):
    out = Path(out) if out else ROOT / "assets"
    for name, make in SHEETS.items():
        if names and name not in names:
            continue
        target = out / "actors" / f"{name}.png"
        target.parent.mkdir(parents=True, exist_ok=True)
        make().save(target, optimize=True)
        print("made", target.relative_to(out))
    if not names or "figures" in names:
        figures(out)


if __name__ == "__main__":
    main(sys.argv[1:])
