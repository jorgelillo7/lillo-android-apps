#!/usr/bin/env python3
"""Draws the town's buildings, and the things that stand on the map, with Gemini at the world's grain.

  .venv/bin/python engine/lillomon/tools/art/buildings.py [--cut] [building or sheet of things ...]

Each building starts from its block-in, the code drawing of tools/generate_buildings.py: that
fixes its width in tiles, its height and where its doors are. The block-in is laid on a magenta
grid of 128 cells across, one cell to two art pixels, and given to the model as the layout to
keep; the model draws at twice the grid, which is the world's grain. The answer is read back
cell by cell on that finer grid, one palette colour a cell, and trimmed to the building's width.

source/buildings/<name>.png is the model's answer, with its prompt beside it; `--cut` reads the
answers again without asking for new ones. assets/buildings/<name>.png is what the game loads.
The things of THINGS are drawn the same way, several to a sheet (source/things/<sheet>.png), each
over its code drawing from tools/generate_tiles.py and cut to that drawing's box in assets/objects.
Billed by tokens: every call is a new image.
"""
import subprocess
import sys
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
REPO = ROOT.parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import generate_buildings as blockin  # noqa: E402

SOURCE = HERE / "source" / "buildings"
OUT = ROOT / "assets" / "buildings"
MODEL = "gemini-nano-banana-3"
## Template cells across, pixels a cell, and art pixels the model draws to a cell.
CELLS, CELL, FINER = 128, 8, 2
MAGENTA = (255, 0, 255)

STYLE = (
    "Pixel art for the overworld map of a 16-bit handheld role-playing game, drawn at a low resolution of exactly "
    "256 pixels across shown enlarged: every pixel is a hard square of one flat colour, no anti-aliasing, no blur, "
    "no gradients, no dithering noise. A soft light palette lit from the top left: warm creams, soft terracotta and "
    "slate blues, fresh greens; each surface has three tones (light, base, shade). Outlines are one pixel wide in a "
    "dark shade of the colour they border, never pure black. The building is seen from the front and slightly from "
    "above, the way a top-down role-playing game shows a town: a front wall and the roof behind it. Flat pure magenta "
    "(#FF00FF) everywhere outside the building: no ground, no grass, no cast shadow on the ground, no people, no text, "
    "no letters, no numbers, no logos: signboards are blank. An original design, not from any existing game. "
    "The first reference image is the exact layout: a rough block-in of the building on magenta. Redraw it as a "
    "finished, charming building with much richer detail, keeping exactly the same outline, the same width and "
    "height, the same position, and every door in exactly the same place and size, reaching the bottom edge of the wall."
)
MATCH = " The second reference image is a finished building of the same town: match its pixel size, palette, outline and level of detail."

## name -> what the model is asked to draw. The anchor comes first: the others are drawn to match it.
ANCHOR = "casa_4"
BUILDINGS = {
    "casa_4": "a small Spanish village house with a terracotta tiled roof drawn as rows of curved tiles, a chimney, whitewashed cream walls with a darker stone base, a wooden front door with a small step, two windows with green shutters and flower boxes, a wall lantern by the door.",
    "casa_5": "a low Spanish cottage with a moss-green tiled roof, a chimney, cream walls with a stone base, a blue wooden front door, three windows with green shutters, a climbing plant on one corner.",
    "casa_6": "a two-storey village house with a plum-purple slate roof, pale plaster walls, a wooden front door, windows with shutters on both floors and a small iron balcony with flower pots.",
    "farm_5": "a farmhouse with a terracotta tiled roof, whitewashed walls with a stone base, a green wooden stable door, small windows with shutters, and a stork's nest of twigs on the chimney.",
    "block_4": "a three-storey brick block of flats from the 1970s with a flat roof, a television aerial, rows of windows with small green awnings and washing hung at one, and a glass entrance door.",
    "block_6": "a wide three-storey brick block of flats from the 1970s with a flat roof, a television aerial, rows of windows with small orange awnings, a few balconies with plants, and a glass entrance door.",
    "brick_4": "a two-storey old town house of brick and pale flint stone with a terracotta tiled roof, iron balconies on the upper floor and a heavy wooden door.",
    "factory_8": "a long two-storey royal factory of the eighteenth century in brick and pale flint stone, with a terracotta tiled roof, a row of tall windows with iron balconies and a big arched wooden gate.",
    "shop_4": "a small corner grocery shop with a flat roof and cream parapet, an orange and white striped awning, a wide display window, crates of fruit and vegetables outside, a glass door and a blank signboard.",
    "vet_4": "a small veterinary clinic with clean white walls, a mint-green band under a flat roof, a wide window, a glass door and a mint-green plus sign on the wall.",
    "rambla_7": "a modern two-storey shopping arcade with a dark flat roof, pale panelled walls on a stone base, a ribbon of glass shopfronts, and a canopy over its two glass doors.",
    "poli_7": "a municipal sports centre with a curved metal roof, cream walls with a blue band, a ribbon of high windows and two blue doors.",
    "central_7": "a modern commuter railway station hall with white walls, a dark flat roof with a deep overhang, a navy blue band, a glass front along the ground floor with four narrow glass doors and a blank sign.",
    "hospital_7": "a three-storey town hospital with white walls, ribbons of windows on every floor, a glass ground floor, a canopy over its two glass doors and a mint-green plus sign near the roof.",
    "ayuntamiento_6": "a three-storey brick town hall, perfectly symmetrical, with rows of small square windows, a stone cornice and a clock without numbers. In the very middle of the ground floor, a grand entrance a third of the facade wide: two wide glass double doors side by side under one broad stone porch with a balcony over it and a plain single-colour flag at each end of the balcony. Ignore the position of the door in the block-in.",
    "library_6": "a modern three-storey public library in pale concrete with a zinc roof, warm orange window ribbons, a glass ground floor and a glass door.",
    "station_7": "a small low suburban railway station in pale concrete with a flat roof and deep eaves, a teal band, a glass front with two glass doors and a round clock without numbers.",
    "iglesia_6": "the old parish church of a hill village of central Spain, in rough pale stone with brick corners: a plain tall front wall, a big round-arched wooden double door with iron studs under a stone arch in the middle, one small round window above it, a terracotta tiled roof, and rising from the top of the front wall a flat bell gable with two arched openings, a bronze bell in each, and a stork's nest of twigs on top; the bell gable stands above the roof, in the empty space the block-in leaves over it. No cross, no statue, no figure, no clock.",
    "ermita_5": "a small country hermitage on a hilltop: one low whitewashed room with a terracotta tiled roof, a porch across the front held by two thick wooden posts with its own little tiled roof, a low wooden door, one tiny window with an iron grille, a stone bench by the door, and a small whitewashed bell gable with one bell on the roof ridge. No cross, no statue, no figure.",
    "catedral_7": "a towering hall built by hand out of scrap: walls of patched rusty sheet metal, teal and ochre panels, old doors and pipes, three storeys tall with a flat top crowned by a small tower, a huge old cart wheel as a rose window, and a tall steel double door.",
}
## Buildings taller than the usual template: they get a square one.
SQUARE = ("catedral_7", "iglesia_6")


def is_key(c):
    return c[0] > 180 and c[2] > 180 and c[1] < 100


def template(name):
    """The block-in of `name` on the magenta grid, and where its box is, in cells."""
    rows = CELLS if name in SQUARE else CELLS * 3 // 4
    b = blockin.build(name, blockin.BUILDINGS[name]).convert("RGBA")
    x0, y0 = (CELLS - b.width) // 2, rows - 4 - b.height
    im = Image.new("RGB", (CELLS * CELL, rows * CELL), MAGENTA)
    big = b.resize((b.width * CELL, b.height * CELL), Image.NEAREST)
    im.paste(big, (x0 * CELL, y0 * CELL), big)
    return im, (x0, y0, b.width, b.height)


def purity(px, size, ox, oy, pitch, nx, ny, step=4):
    """The mean share of a cell that holds the cell's commonest colour, over a sample of cells."""
    total = cells = 0
    for cy in range(0, ny, step):
        for cx in range(0, nx, step):
            inside = [px[x, y] for y in range(int(oy + cy * pitch + 1.5), int(oy + (cy + 1) * pitch - 0.5))
                      for x in range(int(ox + cx * pitch + 1.5), int(ox + (cx + 1) * pitch - 0.5)) if 0 <= x < size[0] and 0 <= y < size[1]]
            if not inside or (is_key(inside[0]) and is_key(inside[-1])):
                continue
            total += Counter((c[0] >> 4, c[1] >> 4, c[2] >> 4) for c in inside).most_common(1)[0][1] / len(inside)
            cells += 1
    return total / max(cells, 1)


def fit(raw, across):
    """(pitch, x offset, y offset, purity) of the grid of `across` pixels the model drew on, searched near the template's."""
    px = raw.load()
    expected = raw.width / across
    best = (expected, 0.0, 0.0, 0.0)
    for scale in (1.0, 0.99, 1.01):
        pitch = expected * scale
        nx, ny = int(raw.width / pitch), int(raw.height / pitch)
        for i in range(4):
            for j in range(4):
                ox, oy = -pitch / 2 + i * pitch / 4, -pitch / 2 + j * pitch / 4
                p = purity(px, raw.size, ox, oy, pitch, nx, ny)
                if p > best[3]:
                    best = (pitch, ox, oy, p)
    return best


def read(raw, across=CELLS * FINER, colours=56):
    """The model's picture as `across` pixels a row: one palette colour a cell, magenta gone. Also the grid's purity."""
    pitch, ox, oy, p = fit(raw, across)
    nx, ny = int((raw.width - ox) / pitch), int((raw.height - oy) / pitch)
    indexed = raw.quantize(colours, method=Image.Quantize.MAXCOVERAGE, kmeans=2, dither=Image.Dither.NONE)
    pal, ip = indexed.getpalette(), indexed.load()
    out = Image.new("RGBA", (nx, ny), (0, 0, 0, 0))
    for cy in range(ny):
        for cx in range(nx):
            votes = Counter()
            for fy in (0.25, 0.42, 0.58, 0.75):
                for fx in (0.25, 0.42, 0.58, 0.75):
                    x, y = int(ox + (cx + fx) * pitch), int(oy + (cy + fy) * pitch)
                    if 0 <= x < raw.width and 0 <= y < raw.height:
                        votes[ip[x, y]] += 1
            if votes:
                i = votes.most_common(1)[0][0]
                colour = tuple(pal[i * 3:i * 3 + 3])
                if not is_key(colour):
                    out.putpixel((cx, cy), colour + (255,))
    return out, p


def body(im):
    """`im` without specks: only the largest connected shape stays."""
    w, h = im.size
    px = im.load()
    seen, best = set(), []
    for sy in range(h):
        for sx in range(w):
            if px[sx, sy][3] == 0 or (sx, sy) in seen:
                continue
            shape, stack = [], [(sx, sy)]
            seen.add((sx, sy))
            while stack:
                x, y = stack.pop()
                shape.append((x, y))
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] and (nx, ny) not in seen:
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            if len(shape) > len(best):
                best = shape
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    op = out.load()
    for x, y in best:
        op[x, y] = px[x, y]
    return out


def unfringed(frame):
    """`frame` without the pink rim the magenta leaves on a shape's edge."""
    px = frame.load()
    wide, tall = frame.size
    rim = [(x, y) for y in range(tall) for x in range(wide)
           if px[x, y][3] and px[x, y][0] - px[x, y][1] > 60 and px[x, y][2] - px[x, y][1] > 60
           and any(not (0 <= x + dx < wide and 0 <= y + dy < tall) or px[x + dx, y + dy][3] == 0 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    for at in rim:
        px[at] = (0, 0, 0, 0)
    return frame


def softened(im):
    """`im` with its loudest oranges and reds brought toward the terracotta of the world's soft palette."""
    import colorsys
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if not a:
                continue
            h, sat, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if (h < 0.09 or h > 0.97) and sat > 0.55:
                sat = 0.55 + (sat - 0.55) * 0.35
                v = min(1.0, v * 1.04)
                px[x, y] = tuple(round(c * 255) for c in colorsys.hsv_to_rgb(h, sat, v)) + (a,)
    return im


def cut(name):
    """Reads source/buildings/<name>.png into assets/buildings/<name>.png; returns what to report."""
    raw = Image.open(SOURCE / f"{name}.png").convert("RGB")
    _, (_, _, wide, tall) = template(name)
    picture, p = read(raw)
    picture = body(unfringed(unfringed(picture)))
    box = picture.getbbox()
    want = wide * FINER
    # The building is as wide as its tiles: a little too wide loses the same from both sides.
    left = box[0] + (box[2] - box[0] - want) // 2
    picture = softened(picture.crop((left, box[1], left + want, box[3])))
    picture.save(OUT / f"{name}.png")
    return f"{name}: {picture.size}, drawn {box[2] - box[0]} wide for {want}, block-in {tall * FINER} tall, purity {p:.2f}"


def slim(path):
    """Keeps the model's answer in 256 colours: a fifth of the file, and the cut reads the same picture."""
    Image.open(path).convert("RGB").quantize(256, method=Image.Quantize.MAXCOVERAGE, dither=Image.Dither.NONE).save(path, optimize=True)


## sheet -> the things on it, each with what the model is told it is. A thing's block-in is its code
## drawing in tools/generate_tiles.py, and its picture keeps that drawing's box: twice its size.
THINGS = {
    "campo": {
        "statue": "a white stone statue of a king on a tall plinth", "mujer": "a bronze bust of a woman, green with age, on a pale stone plinth",
        "playground": "a children's playground tower with a red roof, a blue ladder and a yellow slide on pastel rubber flooring",
        "cedar": "a tall dark green conifer tree", "olive": "an olive tree with a round grey-green crown and a twisted trunk",
        "poplar": "a tall narrow poplar tree", "hay": "a round bale of straw", "sign": "a wooden signpost with a blank board",
        "rock": "a grey boulder", "reeds": "a clump of green reeds with brown cattails",
    },
    "casa": {
        "estante": "a wooden shop shelf full of goods", "libreria": "a wooden bookcase full of colourful books", "sofa": "a teal sofa with two yellow cushions",
        "mesa": "a wooden table with a red and white checked cloth and a bowl of fruit", "cocina": "a white kitchen counter with a sink, a hob and a red pot",
        "tele": "an old television set on a wooden cabinet", "planta": "a leafy houseplant in a terracotta pot", "nevera": "a white fridge with magnets",
        "cajas": "a stack of wooden crates", "camilla": "a clinic examination table with a mint sheet", "botiquin": "a white medicine cabinet with jars",
        "bed": "a single bed seen from above, with a white pillow and a teal quilt",
    },
    "taller": {
        "loom": "a wooden hand loom with cream warp threads and a purple and yellow cloth", "bobinas": "a wooden rack of coloured spools of thread",
        "rollos": "a basket of rolls of coloured cloth", "tapiz": "a purple wall tapestry with yellow diamonds, hanging from a wooden rod",
        "scrap": "a heap of scrap metal: a rusty car door, a washing machine, tyres and pipes", "junk": "a small pile of scrap: a rusty box and a tyre",
        "drum": "a teal oil drum with a rust band", "pillar": "a pillar welded from scrap: bands of teal, rust and grey steel",
    },
    "plaza": {
        "court_6": "a five-a-side football pitch seen straight from above: a green surface with crisp white lines, a centre circle, two small white goals, and a terracotta-red surround",
        "gradas_3": "a round stone bandstand floor seen straight from above: three low concentric steps of pale warm stone with a paved rosette in the middle",
        "window": "a pointed window made of coloured bottle ends set in a dark steel frame",
        "rug": "a square red rug with a gold diamond pattern and a fringe", "alert": "a white speech bubble with a red exclamation mark",
        "fight": "a white speech bubble with two crossed orange swords",
    },
    "friki": {
        "consola": "a flat-screen television on a low dark cabinet, a small white games console and two controllers on the cabinet, the screen glowing blue with a pixel landscape",
        "vitrina": "a glass trophy cabinet of pale wood: one big gold cup with two handles in the middle of the top shelf, small silver cups and medals on ribbons beside and below it",
        "pc": "a wooden desk seen from the front with two computer monitors side by side glowing teal, a keyboard, a mouse and a dark computer tower with a purple light",
        "comics": "two uneven stacks of thin colourful comic books lying on the floor, one stack taller, their covers plain blocks of colour",
        "silla": "a gaming chair seen from the front: a tall black bucket seat with red side stripes and a headrest, on a five-wheeled base",
    },
}
## Things with no pink of their own: a speck of the key colour left inside them takes its darkest neighbour.
KEY_FREE = ("silla", "comics")
## Things whose picture is not among the objects.
ELSEWHERE = {"court_6": "buildings", "gradas_3": "buildings"}
THING_STYLE = (
    "Pixel art props for the overworld map of a 16-bit handheld role-playing game, drawn at a low resolution of exactly "
    "256 pixels across shown enlarged: every pixel is a hard square of one flat colour, no anti-aliasing, no blur, no "
    "gradients, no dithering noise. A soft light palette lit from the top left; each surface has three tones (light, "
    "base, shade). Outlines are one pixel wide in a dark shade of the colour they border, never pure black. Each prop "
    "is seen from the front and slightly from above. Flat pure magenta (#FF00FF) everywhere outside the props: no "
    "ground, no cast shadow, no text, no letters, no frames. Original designs, not from any existing game. "
    "The first reference image is the exact layout: a sheet of separate rough block-ins on magenta. Redraw every one as "
    "a finished prop with much richer detail, exactly where its block-in is and exactly its width and height, never "
    "larger, with clear magenta between neighbours. "
    "The second reference image is a finished building of the same game: match its pixel size, palette and outline. "
    "The props, row by row from the top, left to right: "
)
GAP = 4


def thing_sheet(sheet):
    """The block-ins of a sheet's things on the magenta grid, and each thing's box in cells."""
    import generate_tiles as unit
    drawn = {**unit.furniture(), "statue": unit.statue(), "mujer": unit.bust(), "playground": unit.playground(), "cedar": unit.cedar(),
             "olive": unit.olive(), "poplar": unit.poplar(), "hay": unit.hay(), "sign": unit.sign(), "rock": unit.rock(), "reeds": unit.reeds(),
             "bed": unit.bed(), "loom": unit.loom(), "scrap": unit.scrap(), "junk": unit.junk(), "drum": unit.drum(), "pillar": unit.pillar(),
             "court_6": unit.court(), "gradas_3": unit.steps(), "window": unit.window(), "rug": unit.rug(), "alert": unit.alert(), "fight": unit.swords()}
    room = unit.furniture()
    drawn.update({"consola": room["tele"], "vitrina": room["estante"], "pc": room["mesa"], "comics": room["cajas"], "silla": unit.chair()})
    im = Image.new("RGB", (CELLS * CELL, CELLS * CELL), MAGENTA)
    boxes, x, y, tall = {}, GAP, GAP, 0
    for name in THINGS[sheet]:
        b = drawn[name].convert("RGBA")
        if x + b.width + GAP > CELLS:
            x, y, tall = GAP, y + tall + GAP, 0
        big = b.resize((b.width * CELL, b.height * CELL), Image.NEAREST)
        im.paste(big, (x * CELL, y * CELL), big)
        boxes[name] = (x, y, b.width, b.height)
        x, tall = x + b.width + GAP, max(tall, b.height)
    return im, boxes


def cut_things(sheet):
    """Reads a sheet's answer into assets/objects/<name>.png, each thing in its block-in's box."""
    raw = Image.open(SOURCE.parent / "things" / f"{sheet}.png").convert("RGB")
    picture, p = read(raw)
    _, boxes = thing_sheet(sheet)
    for name, (x, y, wide, tall) in boxes.items():
        # A thing may lean a pixel or two out of its box: it is read with a margin and brought back in.
        m = GAP
        around = body(unfringed(unfringed(unfringed(picture.crop((x * FINER - m, y * FINER - m, (x + wide) * FINER + m, (y + tall) * FINER + m))))))
        found = around.getbbox()
        out = Image.new("RGBA", (wide * FINER, tall * FINER), (0, 0, 0, 0))
        figure = around.crop(found)
        if figure.width > out.width or figure.height > out.height:
            left, top = max(figure.width - out.width, 0) // 2, max(figure.height - out.height, 0)
            figure = figure.crop((left, top, left + min(figure.width, out.width), figure.height))
        out.alpha_composite(figure, ((out.width - figure.width) // 2, out.height - figure.height))
        if name in KEY_FREE:
            px = out.load()
            for py in range(out.height):
                for qx in range(out.width):
                    r, g, bl, alpha = px[qx, py]
                    if alpha and r - g > 60 and bl - g > 60:
                        near = [px[i, j] for i, j in ((qx - 1, py), (qx + 1, py), (qx, py - 1), (qx, py + 1))
                                if 0 <= i < out.width and 0 <= j < out.height and px[i, j][3] and not (px[i, j][0] - px[i, j][1] > 60 and px[i, j][2] - px[i, j][1] > 60)]
                        px[qx, py] = min(near, key=sum) if near else (0, 0, 0, 0)
        out.save(ROOT / "assets" / ELSEWHERE.get(name, "objects") / f"{name}.png")
    return f"{sheet}: {len(boxes)} things, purity {p:.2f}"


def small(creature, tall, wide=None):
    """One of the game's own creatures at `tall` pixels, and no wider than `wide`: a figure, a plush or a poster's picture."""
    im = Image.open(ROOT / "assets" / "creatures" / f"{creature}.png").convert("RGBA")
    im = im.crop(im.getbbox())
    if wide:
        tall = min(tall, wide * im.height // im.width)
    size = (max(1, round(im.width * tall / im.height)), tall)
    alpha = im.getchannel("A").resize(size, Image.BOX).point(lambda a: 255 if a >= 110 else 0)
    flat = im.convert("RGB").resize(size, Image.BOX).quantize(12, method=Image.MEDIANCUT, dither=Image.Dither.NONE).convert("RGBA")
    flat.putalpha(alpha)
    return flat


INK = (52, 44, 66, 255)
FAN_POSTERS = (("chisparron", (122, 136, 162), (236, 190, 60), 30, 46, 0), ("trasnochon", (150, 200, 230), (70, 96, 170), 28, 40, 8))
FAN_FIGURES = (("chispin", "cangrillo", "lagarroca"), ("parlotin", "ciguin", "cardillo"), ("nocturcio", "lucerna", "barbillo"))


def fan_room():
    """What a collector's room shows of the game's own creatures: posters, a shelf of figures and a plush on the bed."""
    objects = ROOT / "assets" / "objects"
    poster = Image.new("RGBA", (64, 60), (0, 0, 0, 0))
    d = ImageDraw.Draw(poster)
    x = 2
    for creature, paper, band, wide, tall, top in FAN_POSTERS:
        d.rectangle((x, top, x + wide - 1, top + tall - 1), fill=(250, 248, 240, 255), outline=INK)
        d.rectangle((x + 2, top + 2, x + wide - 3, top + tall - 3), fill=paper)
        rays = Image.new("RGBA", (wide - 4, tall - 4), paper)
        for ray in range(0, wide + tall, 6):
            ImageDraw.Draw(rays).line((ray, 0, 0, ray), fill=tuple(min(c + 22, 255) for c in paper))
        poster.paste(rays, (x + 2, top + 2))
        d.rectangle((x + wide - 2, top + 1, x + wide - 2, top + tall - 2), fill=(250, 248, 240, 255))
        d.rectangle((x + 1, top + tall - 2, x + wide - 2, top + tall - 2), fill=(250, 248, 240, 255))
        d.rectangle((x + 2, top + tall - 9, x + wide - 3, top + tall - 3), fill=band)
        for star in range(3):
            d.rectangle((x + 6 + star * 6, top + tall - 7, x + 8 + star * 6, top + tall - 5), fill=(250, 236, 150, 255))
        picture = small(creature, tall - 16, wide - 6)
        poster.alpha_composite(picture, (x + (wide - picture.width) // 2, top + tall - 10 - picture.height))
        d.point((x + wide // 2, top + 1), fill=(214, 60, 70, 255))
        x += wide + 2
    poster.save(objects / "poster.png")

    wood, light, dark = (150, 104, 74, 255), (186, 138, 98, 255), (104, 70, 56, 255)
    shelf = Image.new("RGBA", (56, 72), (0, 0, 0, 0))
    d = ImageDraw.Draw(shelf)
    d.rectangle((0, 0, 55, 69), fill=wood, outline=INK)
    d.line((1, 1, 54, 1), fill=light)
    d.line((3, 70, 52, 70), fill=(0, 0, 0, 60))
    for row, names in enumerate(FAN_FIGURES):
        top = 4 + row * 22
        d.rectangle((3, top, 52, top + 18), fill=(84, 60, 62, 255))
        d.rectangle((3, top, 52, top + 2), fill=(62, 46, 54, 255))
        d.rectangle((2, top + 19, 53, top + 20), fill=light)
        d.line((2, top + 21, 53, top + 21), fill=dark)
        for i, creature in enumerate(names):
            figure = small(creature, 13 if (row + i) % 2 else 14, 15)
            cx = 11 + i * 17
            d.rectangle((cx - 5, top + 17, cx + 5, top + 18), fill=(60, 60, 78, 255))
            d.line((cx - 5, top + 17, cx + 5, top + 17), fill=(120, 126, 146, 255))
            shelf.alpha_composite(figure, (cx - figure.width // 2, top + 17 - figure.height))
    shelf.save(objects / "figuras.png")

    bed = Image.open(objects / "bed.png").convert("RGBA")
    plush = small("parlotin", 20)
    under = Image.new("RGBA", bed.size, (0, 0, 0, 0))
    ImageDraw.Draw(under).ellipse((bed.width // 2 - 8, 40, bed.width // 2 + 8, 45), fill=(0, 0, 0, 50))
    bed.alpha_composite(under)
    bed.alpha_composite(plush, ((bed.width - plush.width) // 2, 43 - plush.height))
    bed.save(objects / "cama_peluche.png")
    return "fan room: poster, figuras, cama_peluche"


def ask_things(sheet):
    folder = SOURCE.parent / "things"
    folder.mkdir(parents=True, exist_ok=True)
    layout = folder / f"{sheet}.template.png"
    im, boxes = thing_sheet(sheet)
    im.save(layout)
    rows, last = [], None
    for name, (x, y, _, _) in boxes.items():
        if y != last:
            rows.append([])
            last = y
        rows[-1].append(THINGS[sheet][name])
    prompt = THING_STYLE + " Next row: ".join("; ".join(row) for row in rows) + "."
    done = subprocess.run([sys.executable, str(REPO / "scripts" / "gemini_image.py"), str(folder / f"{sheet}.png"), prompt, "--ref", str(layout),
                           "--ref", str(SOURCE / f"{ANCHOR}.png"), "--model", MODEL, "--aspect", "1:1"], capture_output=True, text=True)
    if done.returncode == 0:
        slim(folder / f"{sheet}.png")
    return sheet, done.returncode, (done.stdout + done.stderr).strip().splitlines()[-2:]


def ask(name):
    SOURCE.mkdir(parents=True, exist_ok=True)
    layout = SOURCE / f"{name}.template.png"
    template(name)[0].save(layout)
    refs = ["--ref", str(layout)]
    prompt = STYLE
    if name != ANCHOR:
        refs += ["--ref", str(SOURCE / f"{ANCHOR}.png")]
        prompt += MATCH
    prompt += " The building: " + BUILDINGS[name]
    done = subprocess.run([sys.executable, str(REPO / "scripts" / "gemini_image.py"), str(SOURCE / f"{name}.png"), prompt, *refs,
                           "--model", MODEL, "--aspect", "1:1" if name in SQUARE else "4:3"], capture_output=True, text=True)
    if done.returncode == 0:
        slim(SOURCE / f"{name}.png")
    return name, done.returncode, (done.stdout + done.stderr).strip().splitlines()[-2:]


def main(args):
    names = [a for a in args if not a.startswith("--")] or [*BUILDINGS, *THINGS]
    sheets = [name for name in names if name in THINGS]
    names = [name for name in names if name in BUILDINGS]
    if "--cut" not in args:
        with ThreadPoolExecutor(4) as pool:
            for name, code, tail in [*pool.map(ask, names), *pool.map(ask_things, sheets)]:
                print(name, "asked", code, *tail)
    for name in names:
        if (SOURCE / f"{name}.png").exists():
            print(cut(name))
    for sheet in sheets:
        if (SOURCE.parent / "things" / f"{sheet}.png").exists():
            print(cut_things(sheet))
            if sheet == "friki":
                print(fan_room())


if __name__ == "__main__":
    main(sys.argv[1:])
