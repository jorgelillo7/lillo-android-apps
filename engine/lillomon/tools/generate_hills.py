"""Things of the hills past Alcalá, drawn by code into assets/objects/: the dry plot and the
washed-out path of the gullies, the mast of antennas of Los Santos, and the sacks, the shelf of
casts and the bucket of the plasterer's workshop.

  .venv/bin/python engine/lillomon/tools/generate_hills.py   (from the repo root)
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import OBJECTS  # noqa: E402

INK = (43, 35, 64, 255)
WHITE = (240, 238, 228, 255)
CHALK = (212, 208, 196, 255)
CLAY = (186, 150, 104, 255)
DRY = (150, 118, 80, 255)
THISTLE = (150, 160, 96, 255)
BLOOM = (168, 110, 170, 255)
STEEL = (150, 150, 158, 255)
DARK = (108, 108, 120, 255)
RED = (206, 62, 52, 255)
SACK = (206, 186, 142, 255)
WOOD = (140, 100, 66, 255)
BLUE = (90, 150, 210, 255)


def sheet(wide, high):
    art = Image.new("RGBA", (wide, high), (0, 0, 0, 0))
    return art, ImageDraw.Draw(art)


def doubled(art):
    return art.resize((art.width * 2, art.height * 2), Image.NEAREST)


def dry_plot():
    """A plot of cracked clay with stiff thistles, one tile."""
    art, d = sheet(16, 16)
    d.rectangle((0, 5, 15, 15), fill=INK)
    d.rectangle((1, 6, 14, 14), fill=CLAY)
    for a, b in (((2, 8), (5, 10)), ((5, 10), (4, 13)), ((9, 7), (11, 10)), ((11, 10), (14, 11)), ((8, 12), (11, 13))):
        d.line((a, b), fill=DRY)
    for x, top in ((3, 2), (8, 0), (12, 3)):
        d.line(((x, top + 2), (x, 8)), fill=INK)
        d.point((x - 1, top + 4), fill=THISTLE)
        d.point((x + 1, top + 5), fill=THISTLE)
        d.rectangle((x - 1, top, x + 1, top + 1), fill=INK)
        d.point((x, top), fill=BLOOM)
        d.point((x, top + 1), fill=THISTLE)
    return doubled(art)


def washout():
    """A hole where the path was, one tile."""
    art, d = sheet(16, 16)
    d.ellipse((0, 4, 15, 15), fill=INK)
    d.ellipse((1, 5, 14, 14), fill=CHALK)
    d.ellipse((2, 6, 13, 13), fill=DRY)
    d.ellipse((3, 7, 12, 13), fill=(70, 54, 60, 255))
    d.ellipse((5, 9, 10, 12), fill=INK)
    d.point((2, 5), fill=WHITE)
    d.point((13, 6), fill=WHITE)
    return doubled(art)


def mast():
    """A lattice mast with dishes and a red light, one tile wide and two and a half high."""
    art, d = sheet(16, 40)
    d.rectangle((7, 0, 8, 1), fill=RED)
    d.line(((7, 2), (4, 37)), fill=INK)
    d.line(((8, 2), (11, 37)), fill=INK)
    for y in range(6, 37, 5):
        left = 7 - (y - 2) * 3 // 35
        right = 8 + (y - 2) * 3 // 35
        d.line(((left, y), (right, y)), fill=DARK)
        d.line(((left, y), (right, y - 4)), fill=STEEL)
    for x, y in ((1, 8), (10, 13), (2, 19)):
        d.ellipse((x, y, x + 4, y + 4), fill=INK)
        d.ellipse((x + 1, y + 1, x + 3, y + 3), fill=WHITE)
    d.rectangle((2, 37, 13, 39), fill=INK)
    d.rectangle((3, 38, 12, 38), fill=CHALK)
    return doubled(art)


def sacks():
    """Three sacks of plaster, stacked."""
    art, d = sheet(20, 20)
    for x, y in ((1, 11), (10, 11), (5, 3)):
        d.rounded_rectangle((x, y, x + 9, y + 8), 2, fill=INK)
        d.rounded_rectangle((x + 1, y + 1, x + 8, y + 7), 1, fill=SACK)
        d.rectangle((x + 2, y + 3, x + 7, y + 4), fill=WHITE)
        d.point((x + 1, y + 1), fill=WHITE)
    d.rectangle((2, 19, 17, 19), fill=CHALK)
    return doubled(art)


def casts():
    """A shelf of plaster casts: a rosette, a finial and an ear."""
    art, d = sheet(28, 36)
    d.rectangle((0, 2, 27, 35), fill=INK)
    d.rectangle((1, 3, 26, 34), fill=WOOD)
    for y in (13, 24):
        d.rectangle((1, y, 26, y + 1), fill=INK)
    d.ellipse((3, 4, 11, 12), fill=WHITE)
    d.ellipse((6, 7, 8, 9), fill=CHALK)
    d.polygon(((19, 4), (23, 12), (15, 12)), fill=WHITE)
    d.rectangle((18, 10, 20, 12), fill=CHALK)
    d.ellipse((10, 15, 17, 23), fill=WHITE)
    d.arc((12, 17, 16, 22), 270, 90, fill=CHALK)
    for x in (3, 10, 18):
        d.rectangle((x, 27, x + 5, 33), fill=WHITE)
        d.rectangle((x, 33, x + 5, 33), fill=CHALK)
    return doubled(art)


def bucket():
    """A bucket of wet plaster with a trowel in it."""
    art, d = sheet(14, 18)
    d.line(((9, 0), (7, 8)), fill=WOOD)
    d.polygon(((6, 6), (11, 7), (8, 10)), fill=STEEL)
    d.polygon(((1, 8), (12, 8), (11, 17), (2, 17)), fill=INK)
    d.polygon(((2, 9), (11, 9), (10, 16), (3, 16)), fill=BLUE)
    d.rectangle((2, 9, 11, 10), fill=WHITE)
    d.arc((0, 4, 13, 14), 180, 360, fill=DARK)
    return doubled(art)


if __name__ == "__main__":
    for name, art in (("secano", dry_plot()), ("socavon", washout()), ("antenas", mast()), ("sacos_yeso", sacks()),
            ("moldes_yeso", casts()), ("cubo_llana", bucket())):
        art.save(OBJECTS / f"{name}.png")
        print("made", name, art.size)
