"""The kestrel line's colours, laid over its cut pictures: a slate head coming in through the three forms, rufous
back and wings, a downy grey chick, and windsock or dark bands on the wing tips.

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
## name -> the head's colours, the body's (None keeps the rufous), the wing tips' bands and how far they reach;
## "cap" greys only the top half of the head, a grey crown coming in.
FORMS = {
    "cernillo": {"head": DOWN, "body": DOWN, "tips": "windsock", "reach": 8.5},
    "planeon": {"head": SLATE, "body": None, "tips": None, "reach": 0, "cap": True},
    "mangaviento": {"head": SLATE, "body": None, "tips": "dark", "reach": 6.5},
}
NAMES = set(FORMS)
## name -> picture -> (head (x, y, r) or None, wing tips [(x, y)], tail (x, y, r) left as drawn).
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
        "backposes2": (None, [(9, 2), (55, 5)], (40, 37, 6)),
    },
    "planeon": {
        "front": ((26, 33, 6), [], (47, 58, 7)),
        "poses0": ((39, 22, 7), [], (70, 41, 7)),
        "poses1": ((43, 24, 7), [], (75, 42, 7)),
        "poses2": ((57, 12, 7), [], (52, 47, 6)),
        "back": ((29, 33, 6), [], (48, 59, 7)),
        "backposes0": ((38, 14, 7), [], (60, 35, 6)),
        "backposes1": ((41, 13, 7), [], (66, 33, 7)),
        "backposes2": ((44, 15, 7), [], (64, 29, 7)),
    },
    "mangaviento": {
        "front": ((24, 33, 6), [(3, 13), (60, 12)], (50, 57, 8)),
        "poses0": ((44, 24, 6), [(59, 1), (80, 6)], (60, 47, 8)),
        "poses1": ((49, 30, 6), [(61, 5), (93, 7)], (82, 42, 8)),
        "poses2": ((61, 19, 6), [(36, 16), (92, 24)], (60, 47, 7)),
        "back": ((31, 28, 6), [(3, 15), (60, 13)], (52, 57, 8)),
        "backposes0": ((40, 14, 6), [(25, 24), (66, 27)], (57, 40, 9)),
        "backposes1": ((36, 19, 6), [(9, 5), (66, 1)], (56, 42, 8)),
        "backposes2": ((45, 18, 6), [(14, 32), (75, 25)], (54, 43, 8)),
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


def recoloured(im, name, picture, cells=1):
    """`im` in the colours of form `name`: `picture` is "front", "back", "poses" or "backposes"; a strip has `cells`
    cells across. Other names come back as they are."""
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
        head, tips, tail = places[picture + (str(cell) if cells > 1 else "")]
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
                if math.dist(at, tail[:2]) <= tail[2] or (y > legs and (picture.startswith("back") or _hls(c)[0] >= 22)):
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


def recolour_file(path, name, picture, cells=1):
    """Recolours the picture at `path` in place."""
    if name in FORMS:
        recoloured(Image.open(path), name, picture, cells).save(path)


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
                head, tips, tail = PLACES[name][picture + (str(cell) if cells > 1 else "")]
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
