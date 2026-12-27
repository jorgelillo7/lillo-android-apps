"""What code changes in a creature's picture after it is drawn: Garabato's lines made about twice as thick with its
head joined to its body and a fluorescent edge all round it seen from behind, Porrazo's rounded top cut flat and slanted as on its back, copper tips on the pincers of
Cangrillo and Pinzarro seen from behind, the closed thistle bud on Cardillo's head, the lamb asleep on Carlancón's
back, the first black band on Sisillo's neck, and one pose each of Granducón and Taludín put right. Sisillo's band
goes before its sheets are drawn, which copy it.

  .venv/bin/python engine/lillomon/tools/art/by_code.py   (from the repo root)
The step that follows the drawing: it reads each picture as drawn from source/as_drawn/ and writes the one the game
shows into assets/creatures/, so it can be run again at any time. A creature drawn again has its new picture copied
into source/as_drawn/ first; the places written here are those of the pictures as they are drawn today. Billed nothing.
"""
from pathlib import Path
from PIL import Image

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


if __name__ == "__main__":
    garabato(); garabato_back(); porrazo(); pincers(); cardillo(); carlancon(); sisillo(); granducon(); taludin()
    print("done")
