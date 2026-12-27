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


ALBERTO_SHIRT = {(250, 143, 52): (150, 184, 220), (231, 143, 57): (128, 164, 208), (209, 111, 42): (100, 136, 186), (195, 93, 31): (84, 116, 168),
                 (138, 69, 26): (58, 84, 134), (175, 66, 35): (70, 98, 150)}
ALBERTO_HAIR = {(60, 49, 53): (124, 88, 60), (43, 39, 34): (90, 62, 46), (79, 73, 81): (156, 116, 82)}
PABLO_SHIRT = {(244, 231, 193): (218, 44, 50), (228, 211, 174): (200, 38, 46), (215, 188, 145): (178, 30, 44), (195, 164, 128): (156, 26, 42),
               (154, 134, 111): (128, 22, 38), (142, 110, 95): (110, 20, 36), (133, 95, 75): (96, 18, 34), (219, 188, 172): (200, 38, 46)}
PABLO_TRIM = (250, 204, 40)
PABLO_HAIR = {(73, 52, 55): (62, 60, 70), (45, 36, 33): (38, 36, 46), (61, 32, 47): (48, 46, 58), (101, 79, 86): (96, 94, 108), (31, 14, 26): (26, 24, 34)}


def alberto():
    """Alberto, a grown-up: vecino's sheet with brown hair and a pale blue shirt."""
    sheet = Image.open(ACTORS / "vecino.png").convert("RGBA")
    swap(sheet, ALBERTO_HAIR, rows=(0, 30))
    swap(sheet, ALBERTO_SHIRT, rows=(28, 50))
    blues = set(ALBERTO_SHIRT.values())

    def seam(px, x, y):
        beside = [px[x + dx, y + dy][:3] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + dx < sheet.width and 0 <= y + dy < sheet.height]
        return sum(c in blues for c in beside) >= 2
    swap(sheet, {(148, 58, 44): (58, 84, 134), (148, 48, 72): (58, 84, 134), (163, 75, 61): (70, 98, 150)}, rows=(28, 50), test=seam)
    return sheet


def pablo():
    """Pablo, a grown-up: primo_ruben's sheet with dark grey hair and a plain red shirt, yellow at the collar and at the
    end of each sleeve."""
    sheet = Image.open(ACTORS / "primo_ruben.png").convert("RGBA")
    swap(sheet, PABLO_HAIR, rows=(0, 30))
    swap(sheet, PABLO_SHIRT, rows=(30, 50))
    px = sheet.load()
    red = {c + (255,) for c in PABLO_SHIRT.values()}

    def skin(p):
        return p[3] == 255 and p[0] > 200 and 120 < p[1] < 210 and p[2] < 170 and p[0] - p[2] > 60
    for facing, frame, x0, y0 in frames(sheet):
        trim = []
        for x in range(FW):
            column = [y for y in range(28, 52) if px[x0 + x, y0 + y] in red]
            if not column:
                continue
            if skin(px[x0 + x, y0 + column[-1] + 1]) and column[-1] < 44:
                trim.append((x, column[-1]))
            if skin(px[x0 + x, y0 + column[0] - 1]) and 11 <= x <= 20:
                trim.append((x, column[0]))
        for x, y in trim:
            px[x0 + x, y0 + y] = PABLO_TRIM + (255,)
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


SHEETS = {"paqui": paqui, "tabernero": tabernero, "alberto": alberto, "pablo": pablo}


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
