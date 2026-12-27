"""Draws the places between the towns of the Corredor: the railway on its bridge, the pool and the birds of El Cerro,
the palace and the walls of Alcalá, the church and the lagoon of Velilla (assets/buildings/, assets/objects/).
Needs Pillow.

    python tools/generate_corredor.py [name ...]
"""

import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_street import CONCRETE, SHADE  # noqa: E402
from kit import ASSETS, CLEAR, INK, IRON, B, D, L, sheet  # noqa: E402

GROUND = ASSETS / "tiles" / "ground.png"
TRACK_ROW = 9
MAST = ((150, 158, 176), (112, 120, 140), (76, 82, 102))
WIRE = (70, 74, 96, 255)


def track_strip(wide):
    """A single line of track going across, as the ground draws it, `wide` x 32."""
    ground = Image.open(GROUND).convert("RGBA")
    strip = Image.new("RGBA", (wide, 32), CLEAR)
    for x in range(0, wide, 32):
        column = (x // 32 * 3) % 4 * 32
        strip.paste(ground.crop((column, TRACK_ROW * 32, column + 32, (TRACK_ROW + 1) * 32)), (x, 0))
    return strip


def parapet(d, x, y0, y1, right=False):
    """The concrete edge of a bridge that goes up the picture, eight pixels wide."""
    d.rectangle((x, y0, x + 7, y1), fill=B(CONCRETE))
    d.line((x, y0, x, y1), fill=L(CONCRETE) if not right else INK)
    d.line((x + 1, y0, x + 1, y1), fill=L(CONCRETE))
    d.line((x + 7, y0, x + 7, y1), fill=INK if not right else D(CONCRETE))
    d.line((x + 6, y0, x + 6, y1), fill=D(CONCRETE))


def rail_bridge():
    """The railway on its bridge, going up the picture, two lines and a portal for the wires: it joins itself from top
    to bottom, and its shade falls to its right, 96 x 256."""
    art, d = sheet(96, 256)
    d.rectangle((82, 0, 95, 255), fill=SHADE)
    art.alpha_composite(rail_bridge_deck(256))
    for x in (25, 57):
        d.line((x, 0, x, 255), fill=WIRE)
    portal(d, 1, 80, 120)
    return art


def rail_curve():
    """The same bridge turning from the foot of the picture to its right side, where it lands on the ground's own two
    lines, 142 x 142."""
    inner, across = 60, 82
    edge = inner + across
    art, _ = sheet(edge, edge)
    straight = rail_bridge_deck(512)
    src, px = straight.load(), art.load()
    for y in range(edge):
        for x in range(edge):
            dx, dy = edge - x - 0.5, edge - y - 0.5
            far = math.hypot(dx, dy)
            u = round(edge - far - 0.5)
            along = math.atan2(dy, dx) * (inner + across / 2)
            if 0 <= u < across:
                px[x, y] = src[u, round(along) % 512]
            elif across <= u < across + 14:
                px[x, y] = SHADE
    return art


def rail_bridge_deck(high):
    """The deck of the bridge alone, 82 wide: two parapets and the lines between them."""
    art, d = sheet(82, high)
    d.rectangle((0, 0, 81, high - 1), fill=INK)
    lines = track_strip(high).rotate(90, expand=True)
    for x in (9, 41):
        art.alpha_composite(lines, (x, 0))
    parapet(d, 1, 0, high - 1)
    parapet(d, 73, 0, high - 1, True)
    for y in range(0, high, 32):
        for x in (1, 73):
            d.line((x, y, x + 7, y), fill=D(CONCRETE))
            d.line((x, y + 1, x + 7, y + 1), fill=L(CONCRETE))
    return art


def portal(d, x0, x1, y):
    """A steel portal over the lines, from x0 to x1, the feet of its posts at `y`."""
    for x in (x0, x1 - 5):
        d.rectangle((x, y - 40, x + 5, y), fill=INK)
        d.rectangle((x + 1, y - 39, x + 4, y - 1), fill=B(MAST))
        d.line((x + 1, y - 39, x + 1, y - 1), fill=L(MAST))
        d.line((x + 4, y - 39, x + 4, y - 1), fill=D(MAST))
    d.rectangle((x0, y - 46, x1, y - 37), fill=INK)
    d.rectangle((x0 + 1, y - 45, x1 - 1, y - 38), fill=B(IRON))
    d.line((x0 + 1, y - 45, x1 - 1, y - 45), fill=L(MAST))
    d.line((x0 + 1, y - 38, x1 - 1, y - 38), fill=D(MAST))
    for x in range(x0 + 3, x1 - 6, 8):
        d.line((x, y - 44, x + 4, y - 39), fill=L(MAST))
        d.line((x + 4, y - 39, x + 8, y - 44), fill=L(MAST))


PICTURES = {
    "buildings/puente_tren.png": rail_bridge,
    "buildings/puente_tren_curva.png": rail_curve,
}


def main(names):
    for path, draw in PICTURES.items():
        if names and Path(path).stem not in names:
            continue
        picture = draw()
        picture.save(ASSETS / path, optimize=True)
        print("made", path, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
