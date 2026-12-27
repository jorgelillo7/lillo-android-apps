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
from generate_lossantos import carcava  # noqa: E402
from generate_street import CONCRETE, SHADE  # noqa: E402
from kit import (ASSETS, CLEAR, INK, IRON, ORANGE, RED, SKY, YELLOW, B, D, L, block, grounded, mix,  # noqa: E402
                 outlined, rgba, sheet, speckle)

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


POOL = ((168, 238, 244), (104, 208, 228), (62, 168, 206))
SLAB = ((250, 244, 230), (228, 216, 194), (184, 168, 148))
WHITE = ((255, 255, 250), (226, 230, 232), (166, 176, 188))


def pool():
    """The summer pool from above, a rim of pale slabs round three lanes, a ladder and a ring adrift, 192 x 128."""
    art, d = sheet(192, 128)
    rng = random.Random("pool")
    d.rounded_rectangle((0, 0, 191, 127), 5, fill=INK)
    d.rounded_rectangle((1, 1, 190, 126), 4, fill=B(SLAB))
    for x in range(1, 190, 16):
        d.line((x, 1, x, 126), fill=D(SLAB))
        d.line((x + 1, 1, x + 1, 126), fill=L(SLAB))
    for y in range(1, 126, 16):
        for x0, x1 in ((1, 12), (179, 190)):
            d.line((x0, y, x1, y), fill=D(SLAB))
            d.line((x0, y + 1, x1, y + 1), fill=L(SLAB))
    speckle(art, (2, 2, 189, 125), [SLAB[0], mix(SLAB[1], SLAB[2], 0.5)], 0.05, "slabs")
    d.rectangle((11, 11, 180, 116), fill=INK)
    d.rectangle((12, 12, 179, 115), fill=B(POOL))
    # the far wall of the basin, in small tiles, and its line of blue ones
    d.rectangle((12, 12, 179, 21), fill=L(POOL))
    for x in range(12, 180, 5):
        d.line((x, 12, x, 21), fill=B(POOL))
    d.rectangle((12, 12, 179, 14), fill=D(SKY))
    d.line((12, 18, 179, 18), fill=B(POOL))
    d.line((12, 22, 179, 22), fill=D(POOL))
    d.rectangle((12, 23, 15, 115), fill=D(POOL))
    # the lines on the bottom, bent by the water
    for y in (42, 90):
        for x in range(28, 168):
            bend = round(math.sin(x / 5 + y) * 1.2)
            d.line((x, y + bend, x, y + 2 + bend), fill=rgba(mix(SKY[2], POOL[2], 0.35)))
        for x in (28, 167):
            d.rectangle((x - 1, y - 4, x + 1, y + 7), fill=rgba(mix(SKY[2], POOL[2], 0.35)))
    # light on the water
    for _ in range(74):
        x, y, wide = rng.randrange(18, 166), rng.randrange(26, 112), rng.randrange(4, 11)
        d.line((x, y, x + wide, y), fill=L(POOL))
        d.point([(x - 1, y + 1), (x + wide + 1, y - 1)], fill=L(POOL))
        if rng.random() < 0.4:
            d.line((x + 1, y - 1, x + wide - 2, y - 1), fill=(236, 252, 252, 255))
    # the rope between lanes, its floats red and white
    for x in range(13, 179, 6):
        d.rectangle((x, 65, x + 4, 68), fill=B(RED) if (x // 6) % 2 else L(WHITE))
        d.line((x, 68, x + 4, 68), fill=D(RED) if (x // 6) % 2 else D(WHITE))
        d.line((x, 70, x + 4, 70), fill=D(POOL))
    # a ladder on the near side, and a starting block at the head of each lane
    for x in (150, 162):
        d.rectangle((x, 104, x + 2, 122), fill=INK)
        d.line((x + 1, 105, x + 1, 121), fill=L(MAST))
    for y in (108, 113):
        d.line((153, y, 161, y), fill=B(MAST))
    for y in (36, 84):
        d.rectangle((2, y, 14, y + 15), fill=INK)
        block(d, (3, y + 1, 13, y + 14), WHITE)
        d.rectangle((3, y + 1, 5, y + 14), fill=B(SKY))
    ring(d, 118, 96, 11)
    return art


def ring(d, cx, cy, r):
    """A swimming ring lying on the water, red and white by quarters."""
    d.ellipse((cx - r, cy - r + 4, cx + r, cy + r + 2), fill=D(POOL))
    d.ellipse((cx - r, cy - r, cx + r, cy + r - 2), fill=INK)
    for quarter in range(8):
        d.pieslice((cx - r + 1, cy - r + 1, cx + r - 1, cy + r - 3), quarter * 45, quarter * 45 + 45, fill=B(RED) if quarter % 2 else L(WHITE))
    d.arc((cx - r + 1, cy - r + 1, cx + r - 1, cy + r - 3), 10, 100, fill=D(RED))
    d.ellipse((cx - 5, cy - 5, cx + 5, cy + 3), fill=INK)
    d.ellipse((cx - 4, cy - 4, cx + 4, cy + 2), fill=B(POOL))


def lifeguard_chair():
    """A lifeguard's tall white chair with its red parasol and a ring hung on it, 48 x 84."""
    art, d = sheet(48, 84)
    for x0, x1 in ((14, 9), (33, 38)):
        d.line((x0, 42, x1, 80), fill=D(WHITE), width=4)
        d.line((x0 - 1, 42, x1 - 1, 80), fill=L(WHITE), width=2)
    for y in (52, 61, 70):
        half = 11 + (y - 42) // 8
        d.rectangle((24 - half, y, 24 + half, y + 2), fill=L(WHITE))
        d.line((24 - half, y + 2, 24 + half, y + 2), fill=D(WHITE))
    d.rectangle((23, 8, 25, 40), fill=B(MAST))
    d.line((25, 8, 25, 40), fill=D(MAST))
    d.rectangle((12, 28, 35, 39), fill=L(WHITE))
    for y in (31, 35):
        d.line((12, y, 35, y), fill=D(WHITE))
    block(d, (9, 40, 38, 44), WHITE)
    d.polygon([(24, 2), (4, 17), (43, 17)], fill=B(RED))
    d.polygon([(24, 2), (4, 17), (14, 17)], fill=L(RED))
    d.polygon([(24, 2), (14, 17), (22, 17)], fill=L(WHITE))
    d.polygon([(24, 2), (31, 17), (37, 17)], fill=B(WHITE))
    d.polygon([(24, 2), (37, 17), (43, 17)], fill=D(RED))
    for x in range(4, 43, 8):
        d.rectangle((x, 17, x + 5, 19), fill=B(RED))
    for k in range(6):
        d.pieslice((17, 47, 31, 61), k * 60, k * 60 + 60, fill=B(RED) if k % 2 else L(WHITE))
    d.ellipse((21, 51, 27, 57), fill=INK)
    return grounded(outlined(art), (6, 74, 44, 83))


def parasol():
    """A blue and white parasol planted in the lawn with a towel and a bag in its shade, 48 x 56."""
    art, d = sheet(48, 56)
    d.polygon([(6, 44), (30, 44), (26, 53), (2, 53)], fill=B(YELLOW))
    for x in (9, 17, 25):
        d.line((x, 44, x - 4, 53), fill=B(ORANGE), width=3)
    d.line((2, 53, 26, 53), fill=D(ORANGE))
    d.rectangle((23, 18, 25, 51), fill=L(WHITE))
    d.line((25, 18, 25, 51), fill=D(WHITE))
    d.pieslice((3, 3, 45, 41), 180, 360, fill=B(SKY))
    d.pieslice((8, 3, 40, 41), 180, 360, fill=L(WHITE))
    d.pieslice((15, 3, 33, 41), 180, 360, fill=B(SKY))
    d.pieslice((21, 3, 27, 41), 180, 360, fill=L(SKY))
    d.arc((3, 3, 45, 41), 180, 235, fill=L(SKY))
    d.pieslice((36, 9, 45, 35), 270, 360, fill=D(SKY))
    for x in range(4, 44, 6):
        d.rectangle((x, 21, x + 3, 23), fill=B(SKY) if x % 12 else B(WHITE))
    block(d, (32, 44, 42, 52), RED)
    d.arc((33, 39, 41, 48), 180, 360, fill=D(RED))
    return grounded(outlined(art), (4, 46, 46, 55))


OCHRE_EARTH = [(120, 80, 56), (160, 110, 70), (190, 138, 86), (212, 164, 106), (232, 192, 134)]


def ochre_bank():
    """The faces of a bank of ochre earth: the same pieces as the gullies' (LillomonTiles.face_piece), without their
    pale ribs, and roots at the lip."""
    art = carcava()
    px = art.load()
    rng = random.Random("bank")
    for y in range(art.height):
        for x in range(art.width):
            r, g, b, a = px[x, y]
            if a == 0 or r + g + b < 260 or g > r + 6:
                continue
            tone = 2.2 + ((r + g + b) / 3 - 176) / 60 + (0.5 - rng.random()) * 0.9
            px[x, y] = rgba(OCHRE_EARTH[max(0, min(4, round(tone)))])
    return art


PICTURES = {
    "buildings/puente_tren.png": rail_bridge,
    "buildings/puente_tren_curva.png": rail_curve,
    "buildings/piscina.png": pool,
    "objects/talud_ocre.png": ochre_bank,
    "objects/silla_socorrista.png": lifeguard_chair,
    "objects/sombrilla.png": parasol,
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
