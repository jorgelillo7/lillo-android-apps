"""What code changes in a creature's picture after it is drawn: Garabato's lines made about twice as thick with its
head joined to its body and a fluorescent edge all round it seen from behind, Porrazo's rounded top cut flat and slanted as on its back, copper tips on the pincers of
Cangrillo and Pinzarro seen from behind, the closed thistle bud on Cardillo's head, the lamb asleep on Carlancón's
back, the first black band on Sisillo's neck, one pose each of Granducón and Taludín put right, and Praderón's cream
ruff turned to the fur of its body, with its ear flowers set again where the cut lost them; a clear mouth and a pink tongue on Derrapón, Relatón's
slate body lighter, Algodogo's ears paler with a clean edge and a flatter topknot, a coral band round
Piruetina's head, and Palosaurio's bark kept to its shoulder and its
tail made one with its stick when it strikes, and seen from behind the specks off Encajón's cream back, its block
back in its hand when it is hit, and Derrapón's smoke down from its hip to its shoe. The seams of Tortugón's shell are filled with pale plaster and the light
between Legajón's sheets is made a lamp's yellow. Chupetoso's three poses from behind are made here from its
front poses, the face painted over. Sisillo's band and these last five fronts, and those two, go before their sheets are drawn, which copy them.

  .venv/bin/python engine/lillomon/tools/art/by_code.py   (from the repo root)
The step that follows the drawing: it reads each picture as drawn from source/as_drawn/ and writes the one the game
shows into assets/creatures/, so it can be run again at any time. A creature drawn again has its new picture copied
into source/as_drawn/ first; the places written here are those of the pictures as they are drawn today. Billed nothing.
"""
from pathlib import Path
from PIL import Image, ImageDraw

DRAWN = Path(__file__).resolve().parent / "source" / "as_drawn"
OUT = Path(__file__).resolve().parents[2] / "assets" / "creatures"


def garabato():
    im = Image.open(DRAWN / "garabato.png").convert("RGBA"); p = im.load()
    black = lambda c: c[3] and sum(c[:3]) < 150
    green = lambda c: c[3] and c[1] > c[0] + 40 and c[1] > c[2] + 40
    ink = next(p[x, y] for y in range(64) for x in range(64) if black(p[x, y]))
    lime = next(p[x, y] for y in range(64) for x in range(64) if green(p[x, y]))
    # The neck: the head's stroke runs on into the top of the zigzag.
    for x, y in ((28, 25), (29, 25), (30, 26), (31, 26), (32, 26), (32, 27), (33, 27), (34, 27)):
        for j in (0, 1): p[x, y + j] = ink
    grow = [(x, y) for y in range(64) for x in range(64) if not black(p[x, y]) and (not p[x, y][3] or green(p[x, y]))
        and any(0 <= x + i < 64 and 0 <= y + j < 64 and black(p[x + i, y + j]) for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    for q in grow: p[q] = ink
    # The fluorescent edge again, outside the thicker line: along the upper left of every stroke, so it reads on a dark backdrop.
    edge = [(x, y) for y in range(64) for x in range(64) if not p[x, y][3]
        and any(0 <= x + i < 64 and 0 <= y + j < 64 and black(p[x + i, y + j]) for i, j in ((1, 0), (0, 1)))]
    for q in edge: p[q] = lime
    im.save(OUT / "garabato.png")


def garabato_back():
    """A thin fluorescent edge all round Garabato seen from behind: dark paint on a night backdrop is lost without it."""
    lime = next(c for c in Image.open(OUT / "garabato.png").convert("RGBA").getdata() if c[3] and c[1] > c[0] + 40 and c[1] > c[2] + 40)
    for folder in ("back", "back/poses"):
        im = Image.open(DRAWN / folder / "garabato.png").convert("RGBA"); p = im.load(); w, h = im.size
        dark = lambda c: c[3] and sum(c[:3]) < 150
        edge = [(x, y) for y in range(h) for x in range(w) if not p[x, y][3]
            and any(0 <= x + i < w and 0 <= y + j < h and dark(p[x + i, y + j]) for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
        for q in edge: p[q] = lime
        im.save(OUT / folder / "garabato.png")


def porrazo():
    im = Image.open(DRAWN / "porrazo.png").convert("RGBA"); p = im.load()
    ink = p[26, 16]; steam = p[36, 9]
    for y in range(11, 15):
        for x in range(24, 47): p[x, y] = (0, 0, 0, 0)
    for x in range(27, 44):
        top = round(15 - (x - 27) * 3 / 16)
        p[x, top] = ink
        for y in range(top + 1, 15): p[x, y] = p[x, 16] if y > top + 1 else tuple(min(255, v + 26) for v in p[x, 16][:3]) + (255,)
    for y in range(12, 17): p[44, y] = ink
    p[26, 15] = ink; p[27, 15] = p[27, 16]
    for y in range(10, 13): p[36, y] = steam
    im.save(OUT / "porrazo.png")


COPPER, COPPER_DARK = (235, 143, 75, 255), (209, 101, 58, 255)
PINCERS = {"cangrillo": {(151, 130, 125, 255): COPPER},
    "pinzarro": {(182, 145, 119, 255): COPPER, (141, 118, 112, 255): COPPER, (131, 86, 80, 255): COPPER_DARK}}


def blobs(im, colours):
    """The groups of touching pixels of `colours`, so that a stray pixel of a pincer's colour elsewhere is left alone."""
    px = im.load(); left = {(x, y) for y in range(im.height) for x in range(im.width) if px[x, y] in colours}
    while left:
        group, stack = [], [left.pop()]
        while stack:
            x, y = stack.pop(); group.append((x, y))
            for q in ((x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)):
                if q in left: left.remove(q); stack.append(q)
        yield group


def pincers():
    for name, swap in PINCERS.items():
        for folder in ("back", "back/poses"):
            im = Image.open(DRAWN / folder / f"{name}.png").convert("RGBA"); px = im.load()
            for group in blobs(im, set(swap)):
                if len(group) >= 5:
                    for q in group: px[q] = swap[px[q]]
            im.save(OUT / folder / f"{name}.png")


INK, P1, P2, G1, G2 = (0, 0, 88, 255), (176, 92, 196, 255), (214, 140, 226, 255), (92, 150, 84, 255), (58, 110, 66, 255)
BUD = ["...###...", "..#121#..", ".#12111#.", ".#11111#.", "#3411143#", "#3344433#", ".#33433#.", "..#343#..", "...#3#...", "...#3#..."]
KEY = {"#": INK, "1": P1, "2": P2, "3": G1, "4": G2}


def bud(im, x0, x1):
    """Sets the closed bud on the highest point of the creature between columns x0 and x1."""
    px = im.load()
    top = next(y for y in range(im.height) if any(px[x, y][3] for x in range(x0, x1)))
    xs = [x for x in range(x0, x1) if px[x, top][3]]
    cx = (xs[0] + xs[-1]) // 2
    y = max(0, top - 7)
    for j, row in enumerate(BUD):
        for i, c in enumerate(row):
            if c != "." and x0 <= cx - 4 + i < x1: px[cx - 4 + i, y + j] = KEY[c]


def cardillo():
    for folder, cells in (("", 1), ("back", 1), ("poses", 3), ("back/poses", 3)):
        im = Image.open(DRAWN / folder / "cardillo.png").convert("RGBA"); w = im.width // cells
        for k in range(cells): bud(im, k * w, (k + 1) * w)
        im.save(OUT / folder / "cardillo.png")


LAMB = ["........####.###.....", "......##WWWW#WWW##...", "..##.#WWWWWWWWWWWW#..", ".#KK##WWSWWWWSWWWWW#.", ".#KKKKK#WWWSWWWWSWW#.", "#KKKKKKK#WWWWWWWWWS#.",
    "#KeeKKKK#WWWSWWSWSS#.", "#KKKKKK#KWSSWWSSSS#..", ".#KKKK##KKSSSSKKS#...", "..####..#KK#.#KK#....", "........#KK#.#KK#....", ".........##...##....."]
WOOL = {"#": (0, 0, 66, 255), "W": (255, 247, 231, 255), "S": (226, 211, 184, 255), "K": (67, 60, 62, 255), "e": (226, 211, 184, 255)}


def carlancon():
    """The lamb, with its black legs hanging, over the white lump each picture has on its back."""
    white = lambda c: c[3] and c[0] > 200 and c[1] > 190 and c[2] > 165 and c[0] > c[2]
    for folder, cells in (("", 1), ("back", 1), ("poses", 3), ("back/poses", 3)):
        im = Image.open(DRAWN / folder / "carlancon.png").convert("RGBA"); p = im.load(); w = im.width // cells
        for k in range(cells):
            lump = max(blobs(im.crop((k * w, 0, (k + 1) * w, im.height)), {c for _, c in im.getcolors(1 << 16) if white(c)}), key=len)
            xs, ys = [x for x, _ in lump], [y for _, y in lump]
            for x in range(min(xs) - 1, max(xs) + 2):
                for y in range(max(0, min(ys) - 3), max(ys) - 2):
                    if x < w: p[k * w + x, y] = (0, 0, 0, 0)
            left, top = k * w + min((min(xs) + max(xs)) // 2 - (10 if folder else 6), w - 21), max(0, max(ys) - 9)
            for j, row in enumerate(LAMB):
                for i, c in enumerate(row):
                    if c != ".": p[left + i, top + j] = WOOL["K" if c == "e" and folder.startswith("back") else c]
        im.save(OUT / folder / "carlancon.png")


def sisillo():
    im = Image.open(DRAWN / "sisillo.png").convert("RGBA"); p = im.load()
    for y in range(34, 37):
        for x in range(20, 32):
            if p[x, y][3] and sum(p[x, y][:3]) > 150: p[x, y] = (47, 49, 72, 255)
    im.save(OUT / "sisillo.png")


def granducon():
    """Hit and seen from behind it was drawn with its breast: the breast becomes the slate of its cape."""
    im = Image.open(DRAWN / "back" / "poses" / "granducon.png").convert("RGBA"); p = im.load(); w = im.width // 3
    left, top, right, bottom = im.crop((2 * w, 0, 3 * w, im.height)).getbbox()
    for y in range(top + round((bottom - top) * 0.44), bottom):
        for x in range(2 * w + left, 2 * w + right):
            r, g, b, a = p[x, y]
            if a and r > g + 25 and r > b + 25: p[x, y] = (74, 88, 108, 255) if r > 140 else (52, 58, 80, 255)
    im.save(OUT / "back" / "poses" / "granducon.png")


def taludin():
    """Hit, it was drawn facing the other way."""
    im = Image.open(DRAWN / "poses" / "taludin.png").convert("RGBA"); w = im.width // 3
    im.paste(im.crop((2 * w, 0, 3 * w, im.height)).transpose(Image.Transpose.FLIP_LEFT_RIGHT), (2 * w, 0))
    im.save(OUT / "poses" / "taludin.png")


def paler(c, fur, by=90):
    """Whether `c` is paler than Praderón's `fur` by `by` and of its cream's hue: its belly, its ruff and the steps
    between them and the fur, but none of its flowers and not the pink of its ears."""
    r, g, b, a = c
    return a and r > 150 and g > b + 10 and r + g + b > sum(fur[:3]) + by and (b >= 100 or r + g + b < 520)


## Praderón's ruff, hand-placed on each picture as drawn. folder -> a row a cell: the box the ruff lies in (left, top,
## right, bottom, all counted), the line the belly's top is drawn along as (x, y) points left to right (cream above
## it goes; none: all the cream in the box goes), and the boxes of cream to leave alone (the muzzle).
RUFF = {
    "": [((14, 29, 48, 45), [(14, 45), (17, 42), (21, 40), (33, 40), (37, 42), (40, 45)], [(21, 25, 35, 32)])],
    "poses": [((20, 29, 56, 46), [(24, 46), (27, 42), (31, 41), (40, 41), (44, 44), (48, 46)], [(33, 23, 46, 30), (37, 31, 42, 31)]),
        ((90, 28, 121, 47), [(92, 40), (99, 43), (106, 46), (111, 42), (115, 39), (116, 38)], [(96, 26, 109, 34)]),
        ((184, 27, 221, 48), [(190, 47), (194, 44), (198, 43), (215, 43), (218, 45), (221, 48)], [(198, 23, 208, 30), (201, 31, 204, 31)])],
    "back": [((0, 26, 63, 36), None, [])],
    "back/poses": [((0, 26, 85, 35), None, []), ((86, 21, 171, 29), None, []), ((172, 26, 257, 36), None, [])],
}
## The bunch of meadow flowers at the base of the folded ear, and where it is set again seen from behind (its left, top).
POSY = [".pp...", ".pWW..", "..WyRR", "...RRg", "....gg"]
PETALS = {"p": (236, 128, 160, 255), "W": (250, 254, 248, 255), "y": (246, 206, 70, 255), "R": (228, 66, 48, 255), "g": (92, 160, 72, 255)}
POSIES = {"back/poses": [(109, 11), (221, 14)]}


def praderon():
    """The cream ruff becomes the brown fur of the body, lighter cream to the body's brown and its shaded scallops to a
    darker step, so the neck reads as fur and not as a collar; the belly, the muzzle and the tail keep their cream."""
    for folder, cells in RUFF.items():
        im = Image.open(DRAWN / folder / "praderon.png").convert("RGBA"); p = im.load()
        browns = sorted(((n, c) for n, c in im.getcolors(1 << 16) if c[3] and c[0] > c[1] + 30 > c[2] + 45 and 110 < c[0] < 180), reverse=True)
        fur = browns[0][1]
        shade = tuple(round(v * 0.86) for v in fur[:3]) + (255,)
        for (left, top, right, bottom), line, kept in cells:
            for x in range(left, right + 1):
                under = bottom + 1
                if line:
                    (x0, y0), (x1, y1) = line[0], line[-1]
                    under = y0 if x <= x0 else y1
                    for (xa, ya), (xb, yb) in zip(line, line[1:]):
                        if xa <= x <= xb: under = round(ya + (yb - ya) * (x - xa) / max(1, xb - xa))
                for y in range(top, min(under, bottom + 1)):
                    # Seen from behind the ruff is a band with no belly under it: every step of it goes, to one flat fur.
                    if paler(p[x, y], fur, 90 if line else 25) and not any(l <= x <= r and t <= y <= b for l, t, r, b in kept):
                        p[x, y] = fur if sum(p[x, y][:3]) > 560 or not line else shade
        for left, top in POSIES.get(folder, []):
            for j, row in enumerate(POSY):
                for i, c in enumerate(row):
                    if c != ".": p[left + i, top + j] = PETALS[c]
        im.save(OUT / folder / "praderon.png")


def chupetoso():
    """Its three poses seen from behind are its front poses with the face gone: what the honey of the head holds (eyes,
    muzzle, cheeks, the bubble, the paw at the mouth) is painted the head's own honey, with a darker rim below, as its
    back at rest is. The shield, the ears, the ring and the tilt of each pose stay. Run again after backs.py cuts its sheet,
    whose three poses are not used."""
    im = Image.open(OUT / "poses" / "chupetoso.png").convert("RGBA"); p = im.load()
    wide, high = im.size; cell = wide // 3
    honey = lambda c: c[3] and c[0] > 190 and 100 < c[1] < 215 and c[2] < 145 and c[0] - c[2] > 95 and c[1] - c[2] > 40
    blue = lambda c: c[3] and c[2] > c[0] + 20 and sum(c[:3]) > 300
    ink = lambda c: c[3] and sum(c[:3]) < 200
    base, light, dark, line, cream = (234, 168, 90, 255), (250, 205, 138, 255), (210, 120, 65, 255), (23, 16, 62, 255), (248, 225, 187, 255)
    for left in range(0, cell * 3, cell):
        inside = lambda n: left <= n[0] < left + cell and 0 <= n[1] < high
        patches, seen = [], set()
        for start in [(x, y) for y in range(high) for x in range(left, left + cell) if honey(p[x, y])]:
            if start in seen: continue
            patch, todo = {start}, [start]
            while todo:
                x, y = todo.pop()
                for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if inside(n) and n not in patch and honey(p[n]): patch.add(n); todo.append(n)
            seen |= patch; patches.append(patch)
        patches.sort(key=len, reverse=True)
        head = set(patches[0])
        low, west, east = max(y for _, y in head), min(x for x, _ in head), max(x for x, _ in head)
        for patch in patches[1:]:
            # A part of the face the muzzle or a cheek cuts off; the paws hang below the head and stay out.
            if len(patch) >= 6 and max(y for _, y in patch) <= low and min(x for x, _ in patch) >= west - 2 and max(x for x, _ in patch) <= east + 2:
                head |= patch
        def half(points):
            hull = []
            for q in points:
                while len(hull) > 1 and (hull[-1][0] - hull[-2][0]) * (q[1] - hull[-2][1]) - (hull[-1][1] - hull[-2][1]) * (q[0] - hull[-2][0]) <= 0: hull.pop()
                hull.append(q)
            return hull
        points = sorted(head)
        shape = Image.new("1", im.size)
        ImageDraw.Draw(shape).polygon(half(points)[:-1] + half(points[::-1])[:-1], fill=1, outline=1)
        covered = {(x, y) for y in range(high) for x in range(left, left + cell) if shape.getpixel((x, y))}
        rows, columns = {}, {}
        for x, y in covered:
            a = rows.setdefault(y, [x, x]); a[0] = min(a[0], x); a[1] = max(a[1], x)
            b = columns.setdefault(x, [y, y]); b[0] = min(b[0], y); b[1] = max(b[1], y)
        top, bottom = min(rows), max(rows)
        ears = top + (bottom - top) * 0.3
        # Between the tilted ears the shape takes in a notch of nothing and the line under it: both stay.
        clear = {n for n in covered if not p[n][3]}
        edge = clear | {(x, y) for x, y in covered if ink(p[x, y]) and any((x + i, y + j) in clear or not inside((x + i, y + j)) or not p[x + i, y + j][3] for i in (-1, 0, 1) for j in (-1, 0, 1))}
        for x, y in covered:
            # The top of the head, with the ears and the line between them, stays as drawn.
            if y >= ears and (x, y) not in edge: p[x, y] = base
        for x, y in covered:
            u, v = (x - rows[y][0]) / max(1, rows[y][1] - rows[y][0]), (y - top) / max(1, bottom - top)
            if y >= ears and (x, y) not in edge and (u - 0.3) ** 2 + ((v - 0.42) * 1.6) ** 2 < 0.02: p[x, y] = light
        for x, y in covered:
            if y > top + (bottom - top) * 0.55 and (columns[x][1] - y < 2 or rows[y][1] - x < 2) and (x, y) not in edge: p[x, y] = dark
        for y, (west, east) in rows.items():
            for x in (west - 1, east + 1):
                if inside((x, y)) and p[x, y][3] and not ink(p[x, y]) and (x, y) not in covered: p[x, y] = line
        for y in range(high):
            for x in range(left, left + cell):
                if blue(p[x, y]): p[x, y] = cream
    im.save(OUT / "back" / "poses" / "chupetoso.png")
PINK, PINK_DARK = (243, 144, 150, 255), (207, 90, 109, 255)


def derrapon():
    """The mouth as one long line that turns up at its end, with a pink tongue out below it."""
    im = Image.open(DRAWN / "derrapon.png").convert("RGBA"); p = im.load()
    ink, skin = p[21, 36], p[17, 37]
    for y in range(35, 39):
        for x in range(17, 30): p[x, y] = skin
    for x in range(18, 29): p[x, 36] = ink
    p[29, 35] = ink
    for y, row in enumerate(("#ooo#", "#oOo#", ".###."), 37):
        for x, c in enumerate(row, 23):
            if c != ".": p[x, y] = {"#": ink, "o": PINK, "O": PINK_DARK}[c]
    im.save(OUT / "derrapon.png")


def relaton():
    """The slate of its body, arms and feet a step lighter, so that it holds on a dark backdrop; the face stays."""
    im = Image.open(DRAWN / "relaton.png").convert("RGBA"); p = im.load()
    lighter = {(74, 93, 115): (101, 130, 172, 255), (47, 61, 85): (69, 92, 134, 255), (136, 151, 166): (166, 189, 214, 255)}
    for y in range(64):
        for x in range(64):
            if p[x, y][3] and not (18 <= x <= 35 and y < 37): p[x, y] = lighter.get(p[x, y][:3], p[x, y])
    im.save(OUT / "relaton.png")


def algodogo():
    """Ears nearly as pale as the coat, no burr on the right one, and the topknot cut lower with its curl softened."""
    im = Image.open(DRAWN / "algodogo.png").convert("RGBA"); p = im.load()
    ink, coat, shade, ear, fold = p[22, 4], p[22, 5], p[28, 7], p[36, 14], p[37, 30]
    for y in range(4, 6):
        for x in range(20, 30): p[x, y] = (0, 0, 0, 0)
    for x in range(17, 28): p[x, 6] = ink
    for y in range(11, 17):
        for x in range(16, 28):
            if p[x, y][:3] == (137, 150, 183): p[x, y] = shade
            elif p[x, y] == shade: p[x, y] = coat
    p[43, 15] = (0, 0, 0, 0)
    for y in range(15, 21):
        for x in range(38, 46):
            if p[x, y][:3] in ((126, 80, 67), (178, 128, 88), (123, 123, 143)): p[x, y] = ear
    pale = {ear[:3]: (250, 240, 220, 255), fold[:3]: (238, 222, 196, 255), (141, 111, 104): (176, 160, 146, 255)}
    for y in range(64):
        for x in range(64):
            if p[x, y][3]: p[x, y] = pale.get(p[x, y][:3], p[x, y])
    im.save(OUT / "algodogo.png")


def piruetina():
    """A coral band painted round the head, above the eyes, like the bands of its body."""
    im = Image.open(DRAWN / "piruetina.png").convert("RGBA"); p = im.load()
    ink = p[22, 19]
    for y in (15, 16):
        row = [x for x in range(24, 41) if p[x, y][3] and p[x, y] != ink]
        for x in row:
            p[x, y] = (243, 148, 116, 255) if x < row[0] + 5 else (190, 72, 74, 255) if x > row[-1] - 4 else (231, 110, 83, 255)
    im.save(OUT / "piruetina.png")


def palosaurio():
    """The bark down its back becomes green skin below the shoulder: beside the wooden tail it read as a second stick."""
    im = Image.open(DRAWN / "palosaurio.png").convert("RGBA"); p = im.load()
    skin = {(188, 130, 76): (122, 163, 91, 255), (132, 79, 58): (76, 117, 81, 255), (66, 36, 34): (17, 22, 53, 255)}
    for y in range(36, 48):
        for x in range(10, 21): p[x, y] = skin.get(p[x, y][:3], p[x, y]) if p[x, y][3] else p[x, y]
    im.save(OUT / "palosaurio.png")


def palosaurio_strike():
    """Striking, it was drawn with a green tail behind it and a stick in its hands: the one behind goes, and the stick's
    near end runs on as green tail across its belly and round its hip."""
    im = Image.open(DRAWN / "poses" / "palosaurio.png").convert("RGBA"); p = im.load(); left = im.width // 3
    ink, light, mid, dark = (17, 22, 53, 255), (122, 163, 91, 255), (115, 162, 80, 255), (76, 117, 81, 255)
    clear = (0, 0, 0, 0)
    for y in range(28, 38):
        gap = min(x for x in range(46, 58) if not p[left + x, y][3])
        for x in range(gap, 86): p[left + x, y] = clear
    for y, edge in zip(range(38, 48), (53, 53, 54, 55, 55, 56, 57, 58, 59, 59)):
        for x in range(edge, 86): p[left + x, y] = clear
        p[left + edge, y] = ink
    # It leaves the hip on the right, thicker there and with no line over it, and thins toward the wood.
    for x in range(39, 61):
        middle, half = 48 - round((x - 39) * 0.1), 2 + (x > 46) + (x > 53)
        for j in range(-half, half + 1):
            p[left + x, middle + j] = ink if x == 60 else light if j == -half and x < 53 else dark if j > half - 2 else mid
        if x < 60:
            p[left + x, middle + half + 1] = ink
            if x < 53: p[left + x, middle - half - 1] = ink
    for y, edge in zip(range(41, 52), (54, 56, 57, 58, 59, 59, 59, 59, 58, 57, 56)):
        for x in range(edge, 64): p[left + x, y] = ink if x == edge else clear
    p[left + 55, 42] = ink
    # A ragged edge where the skin turns to wood.
    for x, y in ((39, 47), (40, 48), (39, 49), (41, 48), (40, 50)): p[left + x, y] = (188, 130, 76, 255)
    # Level lids in place of a frown.
    lid, eye, skin = (28, 34, 56, 255), (57, 50, 55, 255), (115, 162, 80, 255)
    for y, first, colours in ((21, 32, (skin,) * 5), (22, 30, (skin, skin, lid, lid, lid, lid, lid)), (23, 29, (skin, skin, lid, eye, eye, eye)),
            (22, 22, (lid, skin)), (23, 22, (eye, skin))):
        for x, colour in enumerate(colours, first): p[left + x, y] = colour
    im.save(OUT / "poses" / "palosaurio.png")


def encajon_back():
    """The greenish specks the cut left on the cream of its back take the colour most common round them."""
    for folder in ("back", "back/poses"):
        im = Image.open(DRAWN / folder / "encajon.png").convert("RGBA"); p = im.load(); w, h = im.size
        cream = lambda c: c[3] and c[0] > 195 and c[0] > c[2] + 25 and c[2] > 115
        specks = {}
        for y in range(1, h - 1):
            for x in range(1, w - 1):
                r, g, b, a = p[x, y]
                if a and g > r and r > 85 and g > b:
                    near = [p[x + i, y + j] for i in (-1, 0, 1) for j in (-1, 0, 1) if cream(p[x + i, y + j])]
                    if len(near) >= 3: specks[x, y] = max(near, key=near.count)
        for at, c in specks.items(): p[at] = c
        if folder == "back/poses":
            # Hit, it had let go of its yellow block: the one it holds when it strikes, set on its hand again.
            cell = w // 3; block = im.crop((cell + 5, 12, cell + 17, 20))
            im.paste(block, (2 * cell + 13, 24), block.getchannel("A"))
            for x in range(15, 23): p[2 * cell + x, 32] = (16, 20, 65, 255)
        im.save(OUT / folder / "encajon.png")


## Derrapón's puff of smoke in its front picture: row -> the first column of it.
PUFF = {46: 54, 47: 53, 48: 52, 49: 52, 50: 51, 51: 50, 52: 48, 53: 48, 54: 48, 55: 49, 56: 49, 57: 48, 58: 47, 59: 46, 60: 46, 61: 46}
## Seen from behind, the smoke was drawn over its hip. (file, left of the cell) -> the first column painted as tyre, row -> the
## column of the tyre's edge (with nothing beyond it), row -> the last column kept, and how far the front's puff moves to its shoe.
HIP = {
    ("back/derrapon.png", 0): (36, {46: 43, 47: 42, 48: 41, 49: 40, 50: 38, 51: 37},
        {43: 52, 44: 51, 45: 50, 46: 47, 47: 45, 52: 38, 53: 38, 54: 38, 55: 38, 56: 39}, (-4, 0)),
    ("back/poses/derrapon.png", 0): (46, {41: 52, 42: 51, 43: 50, 44: 49, 45: 48},
        {35: 58, 36: 57, 37: 54, 38: 53, 39: 53, 40: 53, 46: 50, 47: 52, 48: 52, 49: 53}, None),
    ("back/poses/derrapon.png", 1): (43, {30: 51, 31: 51, 32: 51, 33: 51, 34: 51, 35: 50, 36: 50, 37: 49, 38: 49, 39: 48, 40: 48, 41: 47, 42: 46},
        {26: 51, 27: 51, 28: 51, 29: 51}, (10, -7)),
    ("back/poses/derrapon.png", 2): (46, {40: 52, 41: 52, 42: 51, 43: 50, 44: 48},
        {45: 47, 46: 45, 47: 43, 48: 43, 49: 43, 50: 43, 51: 44, 52: 44, 53: 45}, None),
}


def derrapon_back():
    """Seen from behind: the smoke off its hip in every picture, the tyre painted whole where it lay, and at rest and
    striking the front picture's puff on the ground behind its shoe; the grey patch that lay there goes."""
    ink, tyre = (0, 0, 66, 255), (25, 31, 46, 255)
    front = Image.open(OUT / "derrapon.png").convert("RGBA").load()
    pictures = {name: Image.open(DRAWN / name).convert("RGBA") for name, _ in HIP}
    for (name, cell), (first, edges, kept, move) in HIP.items():
        im = pictures[name]; p = im.load(); wide = im.width // 3 if "poses" in name else im.width; left = cell * wide
        for y, last in (edges | kept).items():
            for x in range(last + 1, wide): p[left + x, y] = (0, 0, 0, 0)
        for y, edge in edges.items():
            for x in range(first, edge): p[left + x, y] = tyre
            p[left + edge, y] = ink
        for y, last in kept.items():
            if p[left + last, y][3] and p[left + last, y][0] > 70: p[left + last, y] = ink
        if move:
            if cell:
                for y in range(47, im.height):
                    for x in range(left + 50, left + wide):
                        r, g, b, a = p[x, y]
                        if a and r > 130 and b > r: p[x, y] = ink if p[x - 1, y][0] > 130 and p[x - 1, y][3] else (0, 0, 0, 0)
            for y, start in PUFF.items():
                for x in range(start, 64):
                    if front[x, y][3]: p[left + x + move[0], y + move[1]] = front[x, y]
    for name, im in pictures.items(): im.save(OUT / name)


## A small five-point star of the rabbits' dresses.
STAR = ("..#..", "#####", ".###.", ".#.#.")


def starred(p, places):
    """Stamps STAR on `p` at each (left, top, colour) of `places`."""
    for left, top, colour in places:
        for j, row in enumerate(STAR):
            for i, c in enumerate(row):
                if c == "#": p[left + i, top + j] = colour


def patty():
    """The stars of her dress whole and evenly set, pale blue and warm grey."""
    im = Image.open(DRAWN / "patty.png").convert("RGBA"); p = im.load()
    cream, blue, grey, fold = p[24, 45], p[30, 42], (184, 174, 163, 255), p[20, 50]
    for left, top, right, bottom in ((21, 37, 25, 41), (28, 41, 35, 45), (34, 50, 41, 54), (24, 52, 29, 55), (18, 48, 22, 50), (42, 52, 43, 53)):
        for y in range(top, bottom):
            for x in range(left, right):
                if p[x, y] in (blue, (159, 161, 158, 255)): p[x, y] = fold if p[x - 1, y] == fold else cream
    starred(p, ((21, 37, blue), (30, 41, blue), (23, 51, blue), (37, 50, blue), (16, 48, grey), (30, 51, grey), (23, 44, grey)))
    im.save(OUT / "patty.png")


def pattyreina():
    """Her fur in her first form's blue, her long ears seen to loop into the bow and fall from it as one piece, the mouth the cut lost, whole stars on the gown, a plain green shoulder, and the open paw clean."""
    im = Image.open(DRAWN / "pattyreina.png").convert("RGBA"); p = im.load()
    small = Image.open(DRAWN / "patty.png").convert("RGBA").load()
    ink = (0, 0, 66, 255)
    fur, shade, line = (166, 196, 215, 255), (125, 158, 183, 255), (88, 119, 148, 255)
    cream, gown, deep = (235, 226, 211, 255), (40, 155, 99, 255), (23, 106, 69, 255)
    # Each loop of the bow runs on into the ear that falls beside the head, with no line between them.
    for x, y, colour in ((22, 12, fur), (22, 13, ink), (23, 13, fur), (24, 13, fur), (25, 13, fur), (42, 12, shade), (43, 12, ink),
            (38, 13, shade), (39, 13, shade), (40, 13, shade), (41, 13, shade), (42, 13, ink)): p[x, y] = colour
    # Eyes as black as her first form's, and the stitched mouth.
    black = small[18, 20]
    for y in range(18, 23):
        for x in (*range(21, 26), *range(33, 38)):
            if p[x, y] == (18, 22, 55, 255): p[x, y] = black
    for y in (24, 25, 26):
        for x in range(26, 31): p[x, y] = cream
    for at in ((27, 23), (28, 23), (28, 24), (26, 25), (28, 25), (30, 25), (27, 26), (29, 26)): p[at] = black
    p[29, 23] = black
    # The shoulder plate and its strap go, for the green shoulder and sleeve that were under them; the open paw is drawn
    # clean. (left, top) -> rows of: g gown, d its shadow, m a fold, # outline, f fur, s its shadow, . nothing, space as it is.
    for at in ((32, 34), (33, 34), (31, 35), (30, 36), (31, 34), (32, 35), (33, 35), (30, 35), (31, 36)): p[at] = gown
    paint = {"g": gown, "d": deep, "m": (26, 43, 75, 255), "#": ink, "f": fur, "s": shade, ".": (0, 0, 0, 0)}
    for (left, top), rows in {(33, 30): ("##......", " gg#.....", "gggg#.....", "ggggg#.....", "gggggd#.....", "ggggggd#....", "ggmgggggd#..", "gggmgggggd#", "ggddmgg"),
            (42, 39): ("  ####", "  mfff#", " mfffff#", "mffffff#", "mfffffs#", " msffs#.", "  ####")}.items():
        for y, row in enumerate(rows, top):
            for x, c in enumerate(row, left):
                if c != " ": p[x, y] = paint[c]
    for y in range(46, 56):
        for x in range(18, 43):
            if p[x, y] == cream: p[x, y] = deep if x > 37 else gown
    starred(p, ((21, 46, cream), (32, 47, cream), (26, 51, cream), (38, 52, cream)))
    same = {fur: small[14, 41], shade: small[12, 38], line: small[8, 38]}
    for y in range(64):
        for x in range(64): p[x, y] = same.get(p[x, y], p[x, y])
    im.save(OUT / "pattyreina.png")


def rabbit_mouths():
    """A pink tongue in the open mouth of Patty and Pattyreina when they strike, where the cut left it blue and grey."""
    for name, box in (("patty", (127, 30, 135, 35)), ("pattyreina", (78, 27, 85, 31))):
        im = Image.open(DRAWN / "poses" / f"{name}.png").convert("RGBA"); p = im.load()
        for y in range(box[1], box[3]):
            for x in range(box[0], box[2]):
                if p[x, y][:3] in ((92, 112, 136), (159, 161, 158), (68, 87, 117), (127, 163, 171), (72, 100, 131)): p[x, y] = PINK_DARK
        if name == "patty":
            for x in (130, 131, 132): p[x, 29] = (246, 236, 214, 255)
        im.save(OUT / "poses" / f"{name}.png")


## Patty striking, seen from behind: row -> the first column, in its cell, of the head and ears over the arm and the dress.
EARS_FROM = {24: 18, 25: 22, 26: 27, 27: 29, 28: 40, 29: 41, 30: 43, 31: 46, 32: 49}


def patty_strike_back():
    """Striking, seen from behind, her ears trailed behind her: her head and ears are turned about, so that they swing
    forward as they do from the front, and the dress is drawn on where they lay. Each cell grows by 8 on both sides."""
    im = Image.open(DRAWN / "back" / "poses" / "patty.png").convert("RGBA"); old = im.width // 3; wide = old + 16
    out = Image.new("RGBA", (wide * 3, im.height), (0, 0, 0, 0))
    for cell in range(3): out.paste(im.crop((cell * old, 0, (cell + 1) * old, im.height)), (cell * wide + 8, 0))
    p = out.load(); left = wide + 8
    fur, cream, fold, ink = (192, 213, 224, 255), (246, 236, 214, 255), (205, 196, 182, 255), (0, 0, 66, 255)
    top = {}
    for y in range(33):
        for x in range(EARS_FROM.get(y, 0), old):
            c = p[left + x, y]
            if c[3]:
                top[66 - x, y] = fur if c[:3] in ((219, 226, 220), (246, 236, 214), (247, 237, 215)) else c
                p[left + x, y] = (0, 0, 0, 0)
    for y, edge in zip(range(23, 33), (42, 43, 44, 45, 45, 46, 46, 47, 47, 48)):
        for x in range(26, edge + 1):
            if not p[left + x, y][3]: p[left + x, y] = ink if x == edge else fold if x > edge - 3 else cream
    for (x, y), c in top.items(): p[left + x, y] = c
    for x in range(39, 53):
        low = max((y for y in range(18, 27) if (x, y) in top), default=None)
        if low: p[left + x, low] = ink
    out.save(OUT / "back" / "poses" / "patty.png")


def tortugon():
    """The seams between the plates of its shell filled with pale plaster, like a skeleton put together in a museum."""
    im = Image.open(DRAWN / "tortugon.png").convert("RGBA"); p = im.load()
    seam, plaster = (109, 67, 47, 255), (240, 214, 159, 255)
    for y in range(23, 45):
        for x in range(21, 58):
            if p[x, y] == seam: p[x, y] = plaster
    im.save(OUT / "tortugon.png")


def legajon():
    """The light between its sheets, as bright as a lamp: as drawn it is the yellow of old paper."""
    im = Image.open(DRAWN / "legajon.png").convert("RGBA"); p = im.load()
    for y in range(64):
        for x in range(64):
            if p[x, y] == (255, 251, 172, 255): p[x, y] = (255, 217, 74, 255)
    im.save(OUT / "legajon.png")


if __name__ == "__main__":
    garabato(); garabato_back(); porrazo(); pincers(); cardillo(); carlancon(); sisillo(); granducon(); taludin(); praderon(); chupetoso()
    derrapon(); relaton(); algodogo(); piruetina(); palosaurio(); palosaurio_strike(); encajon_back(); derrapon_back()
    patty(); pattyreina(); rabbit_mouths(); patty_strike_back()
    tortugon(); legajon()
    print("done")
