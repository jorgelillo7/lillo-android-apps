"""What code changes in a creature's picture after it is drawn: Garabato's lines made about twice as thick with its
head joined to its body and a fluorescent edge all round it seen from behind, Porrazo's rounded top cut flat and slanted as on its back, copper tips on the pincers of
Cangrillo and Pinzarro seen from behind, and the closed thistle bud on Cardillo's head, more nest holes down Cortadón's front and its bone-white head.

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


SKIN = (195, 147, 129, 255)
BONE = ((245, 235, 222, 255), (214, 199, 176, 255), (160, 150, 136, 255))


def bone_head(im, cells=1):
    """Turns the bare skin of Cortadón's head and neck bone white in each of the picture's `cells`: the highest patch of
    its skin colour and what touches it, as far as the ruff."""
    p = im.load(); wide = im.width // cells
    skin = lambda c: c[3] and c[0] > c[2] + 20 and c[0] - c[1] < 70 and not (c[1] > c[2] + 60 and c[0] > 190 and c[2] < 100)
    for k in range(cells):
        left = {(x, y) for y in range(im.height) for x in range(k * wide, (k + 1) * wide) if p[x, y] == SKIN}
        patches = []
        while left:
            patch, todo = set(), [left.pop()]
            while todo:
                x, y = todo.pop(); patch.add((x, y))
                for q in [q for q in left if abs(q[0] - x) <= 2 and abs(q[1] - y) <= 2]:
                    left.discard(q); todo.append(q)
            patches.append(patch)
        seeds = min([q for q in patches if len(q) >= 6], key=lambda q: sum(y for _, y in q) / len(q), default=set())
        if not seeds:
            # No patch of that colour: the head is what stands highest.
            cell = range(k * wide, (k + 1) * wide)
            top = next(y for y in range(im.height) if any(p[x, y][3] for x in cell))
            seeds = {(x, y) for y in range(top, top + 9) for x in cell if skin(p[x, y]) and sum(p[x, y][:3]) > 330}
        seen, todo = set(seeds), list(seeds)
        while todo:
            x, y = todo.pop()
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                near = any(abs(q[0] - sx) + abs(q[1] - sy) <= 4 for sx, sy in seeds)
                if q not in seen and k * wide <= q[0] < (k + 1) * wide and 0 <= q[1] < im.height and near and skin(p[q]) and sum(p[q][:3]) > 330:
                    seen.add(q); todo.append(q)
        for x, y in seen:
            light = sum(p[x, y][:3])
            p[x, y] = BONE[0] if light > 600 else BONE[1] if light > 440 else BONE[2]


def cortadon():
    """Nest holes down its front instead of one pair on its chest, and the bone-white head of a vulture."""
    im = Image.open(DRAWN / "cortadon.png").convert("RGBA"); p = im.load()
    ink = p[49, 38]
    p[31, 38] = p[32, 38]
    for x, y in ((38, 47), (57, 51), (45, 58), (33, 55), (61, 62)):
        for i in (0, 1):
            for j in (0, 1): p[x + i, y + j] = ink
    bone_head(im)
    im.save(OUT / "cortadon.png")
    poses = Image.open(DRAWN / "poses" / "cortadon.png").convert("RGBA")
    bone_head(poses, 3)
    poses.save(OUT / "poses" / "cortadon.png")


if __name__ == "__main__":
    garabato(); garabato_back(); porrazo(); pincers(); cardillo(); cortadon()
    print("done")
