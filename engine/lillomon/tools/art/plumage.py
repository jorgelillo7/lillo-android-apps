"""The kestrel chick's colours, laid over its cut pictures: grey down and windsock bands on the wing tips. Its later
forms are drawn in their own colours and are not passed through it.

  .venv/bin/python engine/lillomon/tools/art/plumage.py [--show out.png]   (from the repo root)
creatures.py, poses.py and backs.py pass what they cut through `recoloured`. The regions are hand-placed on the
pictures drawn now (PLACES, in each picture's or pose cell's own pixels): a redrawn picture needs them placed again.
Feather colours are told apart by hue, so the outline, eyes, beak, feet, cream and the windsock tail keep theirs;
a recoloured picture comes out the same if passed again.
"""
import colorsys
import math
from pathlib import Path
from PIL import Image

## Three steps of shade, dark to light, for each new feather colour.
SLATE = [(46, 54, 78), (78, 92, 122), (118, 134, 164)]
DOWN = [(132, 138, 156), (180, 186, 200), (220, 224, 232)]
ORANGE = [(198, 76, 40), (242, 120, 56), (250, 160, 96)]
WHITE = [(196, 196, 200), (236, 234, 228), (250, 248, 242)]
BAND = (30, 34, 56)
## A legendary's own colours: its body turned to one hue and its glowing parts to a clean bright ramp.
## body: (from hue, to hue, the hue it becomes, how much richer); glow: (from hue, to hue, least saturation,
## darkest to lightest); pale: what the palest of the glow becomes.
LIT = {
  "travesierpe": {"body": (205, 300, 228, 1.3), "glow": (22, 62, 0.28, [(176, 104, 16), (232, 160, 24), (255, 204, 44), (255, 236, 128)]), "pale": (255, 252, 236)},
  "mayriton": {},
  "cantanoche": {},
}
## Drawn pink where it is dry clay: darkest to lightest, the moss of its back, and where its cracks start (as
## shares of the figure's box) with the steps each takes.
CLAYED = {"alcarrion"}
CLAY = [(112, 98, 84), (150, 134, 108), (186, 172, 138), (212, 200, 166)]
MOSS = [(122, 158, 84), (84, 118, 74)]
CRACKS = [(0.42, 0.38, [(0, 1), (1, 1), (0, 1), (-1, 1), (0, 1), (1, 1)]), (0.66, 0.34, [(0, 1), (-1, 1), (0, 1), (1, 1), (1, 1)]),
    (0.8, 0.5, [(0, 1), (-1, 1), (0, 1), (-1, 1)]), (0.54, 0.6, [(1, 0), (1, 1), (1, 0), (1, 1)]), (0.3, 0.62, [(1, 1), (0, 1), (1, 1)])]
## name -> the head's colours, the body's (None keeps the rufous), the wing tips' bands and how far they reach;
## "cap" greys only the top half of the head, a grey crown coming in.
FORMS = {
    "cernillo": {"head": DOWN, "body": DOWN, "tips": "windsock", "reach": 8.5},
}
NAMES = set(FORMS)
## name -> picture -> (head (x, y, r) or None, wing tips [(x, y)], tail (x, y, r) left as drawn[, more circles left as drawn]).
## Pictures: "front", "back", and the cells of the strips: "poses0".."poses2", "backposes0".."backposes2".
PLACES = {
    "cernillo": {
        "front": (None, [(8, 33), (56, 30)], (48, 53, 7)),
        "poses0": (None, [(34, 8), (62, 24)], (57, 37, 6)),
        "poses1": (None, [(39, 6), (64, 8)], (60, 40, 6)),
        "poses2": (None, [(8, 10), (58, 12)], (46, 47, 6)),
        "back": (None, [(8, 38), (57, 33)], (49, 57, 7)),
        "backposes0": (None, [(8, 6), (55, 2)], (46, 35, 6)),
        "backposes1": (None, [(2, 14), (47, 4)], (47, 27, 6)),
        "backposes2": (None, [(9, 2), (55, 5)], (40, 37, 6), [(16, 31, 4)]),
    },
}


def _hls(c):
    h, l, s = colorsys.rgb_to_hls(*[v / 255 for v in c[:3]])
    return h * 360, l, s


def feather(c):
    """A rufous, brown or ochre feather colour: warm, not the yellow-orange beak and feet, not cream, not near black or grey."""
    h, l, s = _hls(c)
    return h < 34 and 0.18 < l < 0.63 and s > 0.25 and not (h >= 26 and s >= 0.64)


def cream(c):
    h, l, s = _hls(c)
    return 25 < h < 50 and l >= 0.63 and s > 0.2


def lit(im, name):
    """`im` in the legendary `name`'s own colours. A picture passed again comes out the same."""
    tones = LIT[name]
    out = im.convert("RGBA").copy()
    if not tones:
        return out
    px = out.load()
    low, high, hue, richer = tones["body"]
    first, last, least, ramp = tones["glow"]
    for y in range(out.height):
        for x in range(out.width):
            c = px[x, y]
            if not c[3]:
                continue
            h, l, s = _hls(c)
            if first <= h <= last and s >= least and l > 0.2:
                px[x, y] = (tones["pale"] if l > 0.8 else ramp[min(len(ramp) - 1, int((l - 0.2) / 0.6 * len(ramp)))]) + (c[3],)
            elif low <= h <= high and s > 0.08 and l < 0.75:
                r, g, b = colorsys.hls_to_rgb(hue / 360, l, min(1.0, max(s, 0.3) * richer if abs(h - hue) > 1 else s))
                px[x, y] = (round(r * 255), round(g * 255), round(b * 255), c[3])
    return out


def clayed(im, cells=1):
    """`im` with its pink skin as dry clay, a few cracks across it and a cap of moss along its back, cell by cell.
    A picture passed again comes out the same."""
    out = im.convert("RGBA").copy()
    px = out.load()
    wide = out.width // cells
    for cell in range(cells):
        left = cell * wide
        box = out.crop((left, 0, left + wide, out.height)).getbbox()
        if not box:
            continue
        x0, y0, x1, y1 = box[0] + left, box[1], box[2] + left, box[3]
        skin = set()
        for y in range(y0, y1):
            for x in range(x0, x1):
                c = px[x, y]
                h, l, s = _hls(c)
                if c[3] and (h < 36 or h > 345) and s > 0.27 and 0.3 < l < 0.9:
                    skin.add((x, y))
                    px[x, y] = CLAY[0 if l < 0.5 else 1 if l < 0.66 else 2 if l < 0.8 else 3] + (c[3],)
        if not skin:
            continue
        for x in range(x0, x1):
            top = [y for y in range(y0, y1) if (x, y) in skin][:3]
            if top and top[0] < y0 + 0.5 * (y1 - y0):
                for k, y in enumerate(top):
                    px[x, y] = MOSS[0 if k < 2 else 1] + (255,)
        for fx, fy, steps in CRACKS:
            x, y = round(x0 + fx * (x1 - x0)), round(y0 + fy * (y1 - y0))
            for dx, dy in steps:
                x, y = x + dx, y + dy
                if (x, y) in skin and px[x, y][:3] in CLAY[1:]:
                    px[x, y] = CLAY[0] + (255,)
    return out


def recoloured(im, name, picture, cells=1):
    """`im` in the colours of form `name`: `picture` is "front", "back", "poses" or "backposes"; a strip has `cells`
    cells across. Other names come back as they are."""
    if name in LIT:
        return lit(im, name)
    if name in CLAYED:
        return clayed(im, cells)
    if name not in FORMS:
        return im
    form, places = FORMS[name], PLACES[name]
    out = im.convert("RGBA").copy()
    px = out.load()
    tones = sorted({_hls(c)[1] for _, c in out.getcolors(1 << 16) if c[3] and feather(c)})
    low, high = (tones[0], tones[-1]) if tones else (0, 1)

    def step(c):
        return min(2, int(3 * (_hls(c)[1] - low) / max(high - low, 1e-6)))

    wide = out.width // cells
    for cell in range(cells):
        head, tips, tail, *more = places[picture + (str(cell) if cells > 1 else "")]
        kept = [tail] + (more[0] if more else [])
        box = out.crop((cell * wide, 0, (cell + 1) * wide, out.height)).getbbox() or (0, 0, wide, out.height)
        # The legs and feet stay as drawn: in the figure's lowest fifth, the warm yellow-orange of a front, and
        # everything of a back, whose feet were cut in the feathers' own orange.
        legs = box[1] + 0.78 * (box[3] - box[1])
        for y in range(out.height):
            for x in range(cell * wide, (cell + 1) * wide):
                c = px[x, y]
                if not c[3]:
                    continue
                at = (x - cell * wide, y)
                if any(math.dist(at, k[:2]) <= k[2] for k in kept) or (y > legs and (picture.startswith("back") or _hls(c)[0] >= 22)):
                    continue
                near = min((math.dist(at, t) for t in tips), default=99)
                if feather(c) and form["tips"] and near <= form["reach"]:
                    if form["tips"] == "windsock":
                        px[x, y] = (ORANGE if int((near + 0.5) / 2) % 2 == 0 else WHITE)[step(c)] + (255,)
                    elif near < 3 or near >= 4.5:
                        px[x, y] = BAND + (255,)
                elif feather(c):
                    inside = head and math.dist(at, head[:2]) <= head[2] and not (form.get("cap") and at[1] > head[1])
                    ramp = form["head"] if inside else form["body"]
                    if ramp:
                        px[x, y] = ramp[step(c)] + (255,)
                elif cream(c) and form["body"] is DOWN:
                    px[x, y] = WHITE[2 if _hls(c)[1] > 0.75 else 1] + (255,)
    return out


## Seen from behind, a smooth body of one flat colour: the shares of the figure's height between which its
## shading is taken off, so that a round back reads as a back and nothing else.
PLAIN_BACK = {"grafiton": (0.38, 0.9)}


def plain_back(im, name, cells=1):
    """`im`, a back picture or a strip of `cells` back poses, with the inside of the figure in one flat colour
    between the heights PLAIN_BACK gives. The outline and its coloured rims stay. A picture passed again comes out
    the same."""
    out = im.convert("RGBA").copy()
    px = out.load()
    wide = out.width // cells
    low, high = PLAIN_BACK[name]
    for cell in range(cells):
        box = out.crop((cell * wide, 0, (cell + 1) * wide, out.height)).getbbox()
        if not box:
            continue
        left = cell * wide

        def inside(x, y, far=3):
            for dx in range(-far, far + 1):
                for dy in range(-far, far + 1):
                    nx, ny = x + dx, y + dy
                    if not (left <= nx < left + wide and 0 <= ny < out.height) or px[nx, ny][3] == 0:
                        return False
            return True

        def rim(colour):
            r, g, b, _ = colour
            return (g > r + 25 and g > b + 10) or (r > g + 30 and r > b)

        body = [(x, y) for y in range(box[1], box[3]) for x in range(left + box[0], left + box[2])
            if px[x, y][3] and not rim(px[x, y]) and inside(x, y)]
        if not body:
            continue
        counts = {}
        for x, y in body:
            counts[px[x, y]] = counts.get(px[x, y], 0) + 1
        flat = max(counts, key=counts.get)
        top, bottom = box[1] + (box[3] - box[1]) * low, box[1] + (box[3] - box[1]) * high
        for x, y in body:
            if top <= y <= bottom:
                px[x, y] = flat
    return out


def recolour_file(path, name, picture, cells=1):
    """Recolours the picture at `path` in place."""
    if name in FORMS or name in LIT or name in CLAYED:
        recoloured(Image.open(path), name, picture, cells).save(path)
    if name in PLAIN_BACK and picture in ("back", "backposes"):
        plain_back(Image.open(path), name, cells).save(path)


def show(path):
    """Every kestrel picture as it is beside it recoloured, four times the size, with the hand-placed regions marked."""
    root = Path(__file__).resolve().parents[2] / "assets" / "creatures"
    rows = []
    for name in FORMS:
        for sub, picture, cells in (("", "front", 1), ("poses/", "poses", 3), ("back/", "back", 1), ("back/poses/", "backposes", 3)):
            im = Image.open(root / f"{sub}{name}.png").convert("RGBA")
            marked = im.copy()
            mpx = marked.load()
            wide = im.width // cells
            for cell in range(cells):
                head, tips, tail, *_ = PLACES[name][picture + (str(cell) if cells > 1 else "")]
                for y in range(im.height):
                    for x in range(cell * wide, (cell + 1) * wide):
                        at = (x - cell * wide, y)
                        if not mpx[x, y][3]:
                            continue
                        if head and math.dist(at, head[:2]) <= head[2]:
                            mpx[x, y] = (255, 0, 255, 255)
                        elif tips and min(math.dist(at, t) for t in tips) <= max(FORMS[name]["reach"], 4):
                            mpx[x, y] = (0, 220, 255, 255)
                        elif math.dist(at, tail[:2]) <= tail[2]:
                            mpx[x, y] = (255, 255, 0, 255)
            rows.append((marked, recoloured(im, name, picture, cells)))
    wide = max(a.width + b.width for a, b in rows) * 4 + 40
    tall = sum(max(a.height, b.height) for a, b in rows) * 4 + 10 * len(rows)
    sheet = Image.new("RGBA", (wide, tall), (112, 128, 108, 255))
    y = 0
    for a, b in rows:
        sheet.alpha_composite(a.resize((a.width * 4, a.height * 4), Image.NEAREST), (0, y))
        sheet.alpha_composite(b.resize((b.width * 4, b.height * 4), Image.NEAREST), (a.width * 4 + 30, y))
        y += max(a.height, b.height) * 4 + 10
    sheet.save(path)


if __name__ == "__main__":
    import sys
    if "--show" in sys.argv:
        show(sys.argv[sys.argv.index("--show") + 1])
