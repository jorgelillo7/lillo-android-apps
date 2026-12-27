"""The pictures of Vallecas, stamp 9, drawn by code: the old church with its tower, the block of flats, the
corner bar, the market hall, what blocks its streets, the bar's furniture and the hills that are something
asleep.

  .venv/bin/python engine/lillomon/tools/generate_vallecas.py [name ...]   (no names: all; from anywhere)

Drawn with the helpers of kit.py at the world's grain: three tones a material lit from the top
left and an outline round each silhouette. The only words drawn are BAR on the bar's sign. Nothing is
read from outside the repo, and the noise is seeded, so a run makes the same files.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import (ASSETS, B, BAYER, CHURCH_BRICK, CLEAR, D, INK, IRON, L, PALE_WOOD, RED, SANDSTONE, STONE,  # noqa: E402
                 WOOD, WOOD_INK, YELLOW, arch_opening, awning, ball, block, bricks, clock, cornice, grounded,
                 outlined, rgba, sheet, speckle)

TILE_ROOF = ((226, 120, 88), (192, 86, 62), (140, 60, 50))
RUBBLE = ((222, 206, 176), (192, 174, 142), (146, 130, 106))
FLAT_BRICK = ((214, 140, 96), (184, 110, 74), (132, 78, 58))
CONCRETE = ((226, 224, 216), (196, 194, 186), (150, 148, 142))
GLASS = (120, 168, 192, 255)
GLASS_LIGHT = (176, 212, 228, 255)
## Pixel capitals five wide and seven tall, for the bar's sign.
GLYPHS = {
    "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
    "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
}


def word(d, text, x, y, scale, fill):
    for letter in text:
        for row, bits in enumerate(GLYPHS[letter]):
            for col, bit in enumerate(bits):
                if bit == "1":
                    d.rectangle((x + col * scale, y + row * scale, x + col * scale + scale - 1, y + row * scale + scale - 1), fill=fill)
        x += 6 * scale


def rubble(art, box, seed):
    """A panel of rough stone set in mortar."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    d.rectangle(box, fill=D(RUBBLE))
    rng = random.Random(seed)
    y = y0
    while y <= y1:
        h = rng.randint(3, 5)
        x = x0 - rng.randint(0, 4)
        while x <= x1:
            w = rng.randint(4, 8)
            sx0, sx1, sy1 = max(x, x0), min(x + w - 2, x1), min(y + h - 2, y1)
            if sx1 >= sx0 and sy1 >= y:
                d.rectangle((sx0, y, sx1, sy1), fill=B(RUBBLE))
                d.line((sx0, y, sx1, y), fill=L(RUBBLE))
            x += w
        y += h


def tile_roof(d, polygon_box):
    """A band of curved clay tiles: rows of half-round caps."""
    x0, y0, x1, y1 = polygon_box
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            row = (y - y0) // 4
            u = (x + (row % 2) * 3) % 6
            tone = L(TILE_ROOF) if u == 1 else D(TILE_ROOF) if u in (4, 5) or (y - y0) % 4 == 3 else B(TILE_ROOF)
            d.point((x, y), fill=tone)


# ---------------------------------------------------------------- buildings


def church_with_tower():
    """An old village church: a long nave of rubble stone framed in brick under a tiled roof, an arcaded porch
    in the middle with the door on the fourth tile, one square bell tower to the right with a stork's nest,
    224 x 224."""
    art, d = sheet(224, 224)
    # the nave's roof, a long slope of tiles
    d.polygon([(4, 116), (20, 82), (162, 82), (162, 116)], fill=INK)
    roof = Image.new("RGBA", art.size, CLEAR)
    tile_roof(ImageDraw.Draw(roof), (5, 83, 161, 115))
    mask = Image.new("L", art.size, 0)
    ImageDraw.Draw(mask).polygon([(6, 115), (21, 83), (161, 83), (161, 115)], fill=255)
    art.paste(roof, (0, 0), mask)
    d.line((20, 82, 162, 82), fill=INK)
    d.rectangle((18, 80, 162, 82), fill=D(TILE_ROOF))
    # the nave's wall: stone panels in a frame of brick bands and piers
    d.rectangle((8, 115, 162, 206), fill=INK)
    bricks(art, (9, 116, 161, 206), CHURCH_BRICK, "nave-brick", course=3, length=7)
    for x0 in range(15, 158, 24):
        for y0, y1 in ((126, 158), (166, 200)):
            rubble(art, (x0, y0, x0 + 15, y1), f"nave-{x0}-{y0}")
    d.rectangle((9, 115, 161, 118), fill=D(CHURCH_BRICK))
    # small round-headed windows high in the wall
    for x in (24, 48, 132):
        arch_opening(d, x, 124, x + 5, 140, (50, 56, 80, 255))
    # the porch: three arches on stone columns under a lean-to roof, the door in the middle arch
    d.polygon([(74, 152), (150, 152), (154, 160), (70, 160)], fill=INK)
    tile_roof(d, (72, 153, 151, 159))
    d.rectangle((76, 160, 148, 206), fill=INK)
    d.rectangle((77, 161, 147, 206), fill=(70, 56, 50, 255))
    d.rectangle((77, 161, 147, 166), fill=B(SANDSTONE))
    d.line((77, 161, 147, 161), fill=L(SANDSTONE))
    for x in (77, 100, 124, 145):
        d.rectangle((x, 166, x + 2, 206), fill=B(SANDSTONE))
        d.line((x, 166, x, 206), fill=L(SANDSTONE))
        d.rectangle((x - 1, 166, x + 3, 168), fill=L(SANDSTONE))
    for x0, x1 in ((80, 100), (103, 124), (127, 145)):
        d.pieslice((x0, 166, x1, 186), 180, 360, fill=B(SANDSTONE))
        d.pieslice((x0 + 2, 168, x1 - 2, 188), 180, 360, fill=(70, 56, 50, 255))
    d.rectangle((104, 180, 123, 206), fill=WOOD_INK)
    d.pieslice((104, 172, 123, 190), 180, 360, fill=WOOD_INK)
    d.rectangle((105, 181, 122, 206), fill=B(WOOD))
    d.pieslice((105, 173, 122, 189), 180, 360, fill=B(WOOD))
    d.line((113, 174, 113, 206), fill=WOOD_INK)
    for y in (186, 198):
        for x in range(107, 122, 3):
            d.point((x, y), fill=B(IRON))
    d.line((106, 180, 106, 206), fill=L(WOOD))
    # the square bell tower to the right: brick and stone, a belfry, a low pyramid roof and a stork's nest
    tx0, tx1 = 160, 214
    d.rectangle((tx0 - 1, 30, tx1 + 1, 206), fill=INK)
    bricks(art, (tx0, 31, tx1, 206), CHURCH_BRICK, "tower-brick", course=3, length=7)
    for y0, y1 in ((96, 130), (138, 172), (178, 204)):
        rubble(art, (tx0 + 6, y0, tx1 - 6, y1), f"tower-{y0}")
    for y in (90, 134, 174):
        cornice(d, tx0, tx1, y)
    for x in (tx0 + 8, tx0 + 31):
        arch_opening(d, x, 44, x + 14, 82, (40, 34, 48, 255))
        d.pieslice((x + 2, 66, x + 12, 80), 0, 180, fill=B(YELLOW))
        d.line((x + 7, 56, x + 7, 66), fill=B(IRON))
    clock(d, (tx0 + tx1) // 2, 112, 6)
    cornice(d, tx0, tx1, 30)
    for y in range(14, 30):
        half = 4 + (y - 14) * 25 // 16
        cx = (tx0 + tx1) // 2
        d.line((cx - half, y, cx + half, y), fill=D(TILE_ROOF) if y % 3 == 2 else B(TILE_ROOF))
        d.point((cx - half - 1, y), fill=INK)
        d.point((cx + half + 1, y), fill=INK)
    cx = (tx0 + tx1) // 2
    d.ellipse((cx - 10, 4, cx + 10, 15), fill=WOOD_INK)
    d.ellipse((cx - 9, 5, cx + 9, 13), fill=(150, 116, 80, 255))
    for x in range(cx - 8, cx + 9, 3):
        d.line((x, 6, x + 2, 12), fill=(110, 82, 60, 255))
    # the stork standing in it: white body, black wing edge, red bill and legs
    d.ellipse((cx - 3, 0, cx + 4, 7), fill=(248, 248, 244, 255))
    d.line((cx - 3, 4, cx + 3, 7), fill=(40, 40, 48, 255))
    d.rectangle((cx + 3, 0, cx + 6, 1), fill=B(RED))
    # the plinth and two steps before the porch
    d.rectangle((0, 206, 223, 223), fill=INK)
    for x in range(1, 223, 10):
        block(d, (x, 207, min(x + 9, 222), 213), STONE)
    for x in range(-4, 223, 10):
        block(d, (max(x, 1), 214, min(x + 9, 222), 222), STONE)
    d.rectangle((86, 210, 140, 223), fill=INK)
    block(d, (87, 211, 139, 215), SANDSTONE)
    block(d, (84, 217, 142, 222), SANDSTONE)
    return art


def flats():
    """A five-storey block of flats of the 1970s: brick between concrete floor slabs, balconies with faded
    awnings and washing on a line, a flat roof with an aerial, a plain doorway on the third tile, 160 x 168."""
    art, d = sheet(160, 168)
    d.rectangle((4, 14, 155, 158), fill=INK)
    bricks(art, (5, 15, 154, 158), FLAT_BRICK, "flats")
    # the roof: a parapet, a water tank and an aerial
    d.rectangle((3, 10, 156, 15), fill=INK)
    block(d, (4, 11, 155, 14), CONCRETE)
    d.rectangle((118, 0, 136, 10), fill=INK)
    block(d, (119, 1, 135, 9), CONCRETE)
    d.line((30, 0, 30, 10), fill=D(IRON))
    for y, w in ((2, 6), (5, 4)):
        d.line((30 - w, y, 30 + w, y), fill=D(IRON))
    awnings = [((150, 176, 150), (118, 146, 120)), ((236, 196, 130), (214, 160, 96)), ((170, 190, 214), (130, 150, 180))]
    rng = random.Random("flats")
    floors = [16, 42, 68, 94]
    for i, top in enumerate(floors):
        d.rectangle((4, top + 24, 155, top + 26), fill=INK)
        d.rectangle((5, top + 25, 154, top + 25), fill=B(CONCRETE))
        for j, x in enumerate((12, 62, 112)):
            # a window behind each balcony, half shaded by its awning
            d.rectangle((x + 4, top + 5, x + 31, top + 23), fill=INK)
            d.rectangle((x + 5, top + 6, x + 30, top + 23), fill=GLASS)
            d.line((x + 18, top + 6, x + 18, top + 23), fill=INK)
            d.polygon([(x + 5, top + 6), (x + 11, top + 6), (x + 5, top + 14)], fill=GLASS_LIGHT)
            a, b = awnings[(i + j) % 3] if rng.random() < 0.8 else awnings[(i * 2 + j) % 3]
            if rng.random() < 0.75:
                drop = rng.randint(6, 11)
                d.rectangle((x + 3, top + 3, x + 32, top + 3 + drop), fill=INK)
                for xx in range(x + 4, x + 32):
                    d.line((xx, top + 4, xx, top + 2 + drop), fill=rgba(a if ((xx - x) // 3) % 2 == 0 else b))
                d.line((x + 4, top + 4, x + 31, top + 4), fill=rgba(tuple(min(255, c + 24) for c in a)))
            # the balcony: a slab and an iron railing
            d.rectangle((x + 1, top + 16, x + 34, top + 24), fill=INK)
            d.rectangle((x + 2, top + 23, x + 33, top + 24), fill=B(CONCRETE))
            for xx in range(x + 3, x + 33, 3):
                d.line((xx, top + 17, xx, top + 22), fill=B(IRON))
            d.line((x + 2, top + 17, x + 33, top + 17), fill=L(IRON))
            # washing on a line on some of them
            if (i, j) in ((1, 2), (3, 0), (2, 1)):
                d.line((x + 3, top + 13, x + 32, top + 13), fill=(220, 220, 214, 255))
                for k, (cx, col) in enumerate(((x + 6, (240, 240, 236)), (x + 13, (230, 120, 120)), (x + 20, (120, 160, 220)), (x + 26, (250, 214, 90)))):
                    w, h = (5, 7) if k % 2 == 0 else (4, 5)
                    d.rectangle((cx, top + 13, cx + w, top + 13 + h), fill=rgba(col))
                    d.point((cx, top + 13), fill=INK)
    # the ground floor: a plain doorway on the third tile and two barred windows
    d.rectangle((68, 128, 92, 158), fill=INK)
    d.rectangle((69, 129, 91, 158), fill=(110, 84, 60, 255))
    d.rectangle((71, 131, 89, 146), fill=GLASS)
    d.line((80, 129, 80, 158), fill=INK)
    d.line((69, 129, 69, 158), fill=(140, 110, 80, 255))
    d.rectangle((64, 123, 96, 127), fill=INK)
    d.rectangle((65, 124, 95, 126), fill=B(CONCRETE))
    for x in (18, 116):
        d.rectangle((x, 130, x + 24, 150), fill=INK)
        d.rectangle((x + 1, 131, x + 23, 149), fill=GLASS)
        d.polygon([(x + 1, 131), (x + 8, 131), (x + 1, 140)], fill=GLASS_LIGHT)
        for xx in range(x + 3, x + 24, 4):
            d.line((xx, 131, xx, 149), fill=D(IRON))
        d.rectangle((x - 1, 150, x + 25, 152), fill=B(CONCRETE))
    d.line((4, 14, 4, 158), fill=INK)
    d.line((155, 14, 155, 158), fill=INK)
    d.rectangle((0, 158, 159, 167), fill=INK)
    d.rectangle((1, 159, 158, 166), fill=B(CONCRETE))
    d.line((1, 159, 158, 159), fill=L(CONCRETE))
    return art


def corner_bar():
    """A corner neighbourhood bar on the ground floor of a brick block: a big window, a striped awning, the door
    on the third tile and a lit sign reading only BAR, two floors of flats above, 160 x 132."""
    art, d = sheet(160, 132)
    d.rectangle((4, 8, 155, 122), fill=INK)
    bricks(art, (5, 9, 154, 122), FLAT_BRICK, "bar-block")
    d.rectangle((3, 4, 156, 9), fill=INK)
    block(d, (4, 5, 155, 8), CONCRETE)
    # two floors of windows with shutters above
    for top in (14, 46):
        d.rectangle((4, top + 28, 155, top + 30), fill=INK)
        d.rectangle((5, top + 29, 154, top + 29), fill=B(CONCRETE))
        for x in (14, 58, 102, 136):
            w = 18 if x < 136 else 12
            d.rectangle((x - 1, top + 5, x + w, top + 25), fill=INK)
            d.rectangle((x, top + 6, x + w - 1, top + 24), fill=GLASS)
            d.rectangle((x, top + 6, x + w - 1, top + 12), fill=(196, 186, 160, 255))
            for y in range(top + 7, top + 12, 2):
                d.line((x, y, x + w - 1, y), fill=(160, 150, 126, 255))
            d.rectangle((x - 2, top + 25, x + w + 1, top + 26), fill=B(CONCRETE))
    # the bar's front: a band of dark green tiles round a big window and the door
    front = ((70, 130, 100), (44, 96, 74), (30, 66, 54))
    d.rectangle((4, 80, 155, 122), fill=INK)
    d.rectangle((5, 81, 154, 122), fill=B(front))
    for y in range(83, 122, 4):
        d.line((5, y, 154, y), fill=D(front))
    for x in range(5, 155, 6):
        d.line((x, 81, x, 122), fill=D(front))
    d.rectangle((8, 92, 58, 118), fill=INK)
    d.rectangle((9, 93, 57, 117), fill=(250, 220, 150, 255))
    d.rectangle((9, 93, 57, 99), fill=(255, 238, 190, 255))
    d.line((33, 93, 33, 117), fill=INK)
    for x in (14, 40):
        d.rectangle((x, 106, x + 8, 117), fill=(150, 96, 60, 255))
        d.ellipse((x - 2, 103, x + 10, 107), fill=(170, 110, 70, 255))
    d.rectangle((9, 113, 57, 117), fill=(150, 96, 60, 255))
    d.rectangle((100, 92, 150, 118), fill=INK)
    d.rectangle((101, 93, 149, 117), fill=(250, 220, 150, 255))
    d.rectangle((101, 93, 149, 99), fill=(255, 238, 190, 255))
    d.line((125, 93, 125, 117), fill=INK)
    d.rectangle((101, 110, 149, 117), fill=(150, 96, 60, 255))
    d.line((101, 110, 149, 110), fill=(196, 196, 204, 255))
    # the door on the third tile, glazed, under its own bit of awning
    d.rectangle((70, 90, 89, 122), fill=INK)
    d.rectangle((71, 91, 88, 122), fill=B(WOOD))
    d.rectangle((73, 93, 86, 110), fill=(250, 220, 150, 255))
    d.line((71, 91, 71, 122), fill=L(WOOD))
    d.point((86, 114), fill=B(YELLOW))
    awning(d, 4, 60, 82, 92, (200, 60, 56), (248, 240, 220))
    awning(d, 99, 155, 82, 92, (200, 60, 56), (248, 240, 220))
    # the sign over the door: a lit box reading BAR
    d.rectangle((57, 68, 102, 88), fill=INK)
    d.rectangle((58, 69, 101, 87), fill=(252, 246, 224, 255))
    d.line((58, 69, 101, 69), fill=(255, 255, 255, 255))
    d.line((58, 87, 101, 87), fill=(214, 204, 176, 255))
    word(d, "BAR", 63, 71, 2, (200, 40, 40, 255))
    for y in range(71, 85):
        for x in range(63, 97):
            if art.getpixel((x, y)) == (200, 40, 40, 255) and art.getpixel((x, y + 1)) != (200, 40, 40, 255):
                d.point((x, y + 1), fill=(130, 30, 34, 255)) if y + 1 < 86 else None
    d.line((4, 8, 4, 122), fill=INK)
    d.line((155, 8, 155, 122), fill=INK)
    # the pavement
    d.rectangle((0, 122, 159, 131), fill=INK)
    d.rectangle((1, 123, 158, 130), fill=B(CONCRETE))
    d.line((1, 123, 158, 123), fill=L(CONCRETE))
    for x in range(8, 158, 16):
        d.line((x, 124, x, 130), fill=D(CONCRETE))
    return art


def market():
    """A small covered market hall: a saw-tooth roof of glazed north lights, brick walls, four roller shutters
    down and the way in open on the third tile, no lettering, 160 x 112."""
    art, d = sheet(160, 112)
    # the saw-tooth roof: five teeth, each a sloped sheet and an upright glazed face
    for i in range(5):
        x0 = 4 + i * 30
        d.polygon([(x0, 34), (x0, 8), (x0 + 30, 34)], fill=INK)
        d.polygon([(x0 + 1, 33), (x0 + 1, 11), (x0 + 28, 33)], fill=B(IRON))
        d.line((x0 + 2, 12, x0 + 26, 32), fill=L(IRON))
        d.rectangle((x0 - 2, 8, x0 + 1, 34), fill=INK)
        d.rectangle((x0 - 1, 10, x0, 33), fill=GLASS_LIGHT)
    d.rectangle((2, 33, 157, 37), fill=INK)
    block(d, (3, 34, 156, 36), CONCRETE)
    # the walls: brick with a band of ventilation lattice
    d.rectangle((4, 37, 155, 102), fill=INK)
    bricks(art, (5, 38, 154, 102), FLAT_BRICK, "market")
    for x in range(8, 154, 6):
        d.rectangle((x, 42, x + 3, 48), fill=(80, 54, 46, 255))
        d.line((x, 42, x + 3, 42), fill=L(FLAT_BRICK))
    # roller shutters down, the way in on the third tile left open
    for x0 in (10, 102, 128):
        x1 = x0 + 22
        d.rectangle((x0 - 1, 56, x1 + 1, 102), fill=INK)
        for y in range(57, 102):
            d.line((x0, y, x1, y), fill=(L(STONE), B(STONE), D(STONE))[(y - 57) % 3])
        d.rectangle((x0 - 2, 52, x1 + 2, 56), fill=INK)
        d.rectangle((x0 - 1, 53, x1 + 1, 55), fill=B(IRON))
    d.rectangle((38, 56, 60, 102), fill=INK)
    for y in range(57, 102):
        d.line((39, y, 59, y), fill=(L(STONE), B(STONE), D(STONE))[(y - 57) % 3])
    d.rectangle((66, 52, 93, 102), fill=INK)
    d.rectangle((67, 53, 92, 102), fill=(54, 44, 46, 255))
    for y in range(53, 62):
        d.line((67, y, 92, y), fill=(L(STONE), B(STONE), D(STONE))[(y - 53) % 3])
    d.line((67, 62, 92, 62), fill=INK)
    d.line((4, 37, 4, 102), fill=INK)
    d.line((155, 37, 155, 102), fill=INK)
    # fruit crates glimpsed inside
    for x, col in ((70, (230, 110, 60)), (80, (120, 180, 70)), (86, (240, 200, 70))):
        d.rectangle((x, 92, x + 6, 101), fill=(176, 130, 80, 255))
        d.rectangle((x + 1, 90, x + 5, 92), fill=rgba(col))
    # the pavement
    d.rectangle((0, 102, 159, 111), fill=INK)
    d.rectangle((1, 103, 158, 110), fill=B(CONCRETE))
    d.line((1, 103, 158, 103), fill=L(CONCRETE))
    return art


# ---------------------------------------------------------------- what blocks the streets

BRAMBLE = ((126, 170, 72), (82, 130, 56), (50, 90, 48))
CANE = ((168, 96, 96), (126, 62, 74), (86, 40, 56))
GALVANISED = ((222, 226, 230), (178, 186, 194), (128, 136, 150))
SPEAKER = ((84, 86, 96), (52, 54, 62), (30, 30, 38))
STAGE = ((132, 104, 84), (100, 76, 62), (70, 52, 46))
TABBY = ((250, 186, 104), (230, 146, 70), (184, 100, 52))
RAIL = ((112, 168, 132), (66, 128, 98), (40, 86, 70))


def brambles():
    """Thick brambles and weeds grown across a path: arching thorny canes, leaves, a few berries, 32 x 40."""
    art, d = sheet(32, 40)
    rng = random.Random("maleza")
    # the mound of leaves
    for cx, cy, r in ((8, 30, 9), (22, 29, 10), (15, 22, 9), (6, 20, 6), (25, 18, 6), (16, 33, 8)):
        ball(d, (cx - r, cy - r, cx + r, cy + r), BRAMBLE, light=False)
    for _ in range(70):
        x, y = rng.randint(1, 30), rng.randint(10, 37)
        if art.getpixel((x, y))[3]:
            d.point((x, y), fill=L(BRAMBLE) if y < 26 or rng.random() < 0.3 else D(BRAMBLE))
    # arching canes with thorns, sticking out of the mound
    for (x0, y0), (xm, ym), (x1, y1) in (((3, 36), (6, 6), (16, 9)), ((28, 36), (27, 4), (14, 12)), ((10, 36), (18, 2), (29, 12)),
                                         ((20, 36), (4, 12), (1, 22))):
        pts = []
        for i in range(21):
            t = i / 20
            x = (1 - t) ** 2 * x0 + 2 * (1 - t) * t * xm + t * t * x1
            y = (1 - t) ** 2 * y0 + 2 * (1 - t) * t * ym + t * t * y1
            pts.append((round(x), round(y)))
        for i, (x, y) in enumerate(pts):
            d.point((x, y), fill=L(CANE))
            d.point((x, y + 1), fill=D(CANE))
            if i % 4 == 2:
                d.point((x + 1, y - 1), fill=(240, 220, 200, 255))
    # leaves on the canes and blackberries
    for x, y in ((10, 6), (19, 4), (25, 8), (5, 12), (28, 12), (14, 10)):
        d.rectangle((x, y, x + 1, y + 1), fill=B(BRAMBLE))
        d.point((x, y), fill=L(BRAMBLE))
    for x, y, ripe in ((12, 20, True), (21, 24, True), (7, 27, False), (25, 30, True), (17, 15, False)):
        d.rectangle((x, y, x + 1, y + 1), fill=(46, 30, 60, 255) if ripe else (200, 60, 70, 255))
        d.point((x, y), fill=(120, 100, 150, 255) if ripe else (240, 120, 120, 255))
    # tall weeds, a thistle head
    d.line((30, 37, 30, 14), fill=D(BRAMBLE))
    d.ellipse((28, 10, 31, 14), fill=(180, 110, 190, 255))
    d.line((2, 37, 2, 24), fill=D(BRAMBLE))
    d.point([(1, 24), (3, 25), (1, 28)], fill=B(BRAMBLE))
    return grounded(outlined(art, (36, 58, 40, 255)), (0, 36, 31, 39))


def site_shutter():
    """The front of a site hut, its roller shutter pulled down and locked, a dent and a padlock, 32 x 44."""
    art, d = sheet(32, 44)
    d.rectangle((0, 0, 31, 43), fill=INK)
    d.rectangle((1, 1, 30, 43), fill=B(((236, 214, 120), (214, 184, 80), (160, 132, 60))))
    d.line((1, 1, 30, 1), fill=(250, 234, 160, 255))
    for x in (1, 30):
        d.line((x, 2, x, 43), fill=(160, 132, 60, 255))
    # the shutter's box and its guides
    d.rectangle((3, 4, 28, 9), fill=INK)
    block(d, (4, 5, 27, 8), GALVANISED)
    for x in (3, 26):
        d.rectangle((x, 9, x + 2, 42), fill=INK)
        d.line((x + 1, 10, x + 1, 42), fill=D(GALVANISED))
    # the slats
    for y in range(10, 42):
        tone = (L, B, B, D)[(y - 10) % 4](GALVANISED)
        d.line((6, y, 25, y), fill=tone)
    # a dent, a strip of rust and the bottom bar with its padlock
    d.line((10, 22, 13, 23), fill=D(GALVANISED))
    d.point([(11, 21), (12, 21)], fill=L(GALVANISED))
    for y in range(34, 42, 2):
        d.point((7 + y % 5, y), fill=(170, 100, 60, 255))
    d.rectangle((6, 40, 25, 42), fill=D(GALVANISED))
    d.line((6, 40, 25, 40), fill=INK)
    d.rectangle((14, 39, 17, 43), fill=INK)
    d.rectangle((15, 40, 16, 42), fill=B(YELLOW))
    d.arc((14, 36, 17, 41), 180, 360, fill=D(IRON))
    return grounded(art, (0, 41, 31, 43))


def loafing_cat():
    """A big calm ginger cat loafing across the way, paws tucked under, tail round its side, eyes half shut,
    32 x 28."""
    art, d = sheet(32, 28)
    # the loaf of a body, seen a little from the side
    ball(d, (3, 11, 30, 26), TABBY)
    # the tail wrapped round the front
    d.ellipse((4, 21, 28, 27), fill=D(TABBY))
    d.ellipse((5, 22, 26, 25), fill=B(TABBY))
    d.line((7, 23, 24, 23), fill=L(TABBY))
    # the head resting low at the front left
    ball(d, (1, 6, 17, 20), TABBY)
    d.polygon([(2, 9), (3, 1), (8, 6)], fill=B(TABBY))
    d.polygon([(10, 6), (15, 1), (16, 9)], fill=B(TABBY))
    d.polygon([(4, 7), (4, 3), (6, 6)], fill=(240, 160, 150, 255))
    d.polygon([(12, 6), (14, 3), (14, 7)], fill=(240, 160, 150, 255))
    # stripes on the head and back
    for x in (7, 9, 11):
        d.line((x, 7, x, 9), fill=D(TABBY))
    for x in (19, 23, 27):
        d.line((x, 12, x - 1, 16), fill=D(TABBY))
    # the white muzzle, the half shut eyes, a pink nose
    d.ellipse((5, 13, 13, 19), fill=(250, 240, 226, 255))
    for x in (4, 11):
        d.line((x, 11, x + 2, 11), fill=INK)
        d.line((x, 12, x + 2, 12), fill=(120, 160, 60, 255))
        d.point((x + 1, 12), fill=INK)
    d.point([(8, 14), (9, 14)], fill=(220, 110, 120, 255))
    d.point([(7, 16), (10, 16)], fill=(200, 180, 170, 255))
    d.line((8, 16, 9, 16), fill=(200, 180, 170, 255))
    # whiskers
    d.point([(2, 15), (1, 16), (15, 15), (16, 16)], fill=(250, 240, 226, 255))
    return grounded(outlined(art, (90, 50, 40, 255)), (2, 24, 31, 27))


def plastic_crates():
    """A leaning stack of three plastic crates in faded colours, hand holes and grid sides, 32 x 48."""
    art = Image.new("RGBA", (32, 48), CLEAR)
    colours = [((236, 96, 84), (204, 60, 56), (150, 40, 44)), ((92, 160, 220), (56, 120, 190), (40, 82, 140)),
               ((150, 200, 90), (104, 162, 62), (70, 116, 48))]
    for i, (m, dx) in enumerate(zip(colours, (0, 2, -1))):
        crate, d = sheet(32, 48)
        top = 34 - i * 14
        x0, x1 = 3 + dx, 28 + dx
        d.rectangle((x0, top, x1, top + 13), fill=B(m))
        d.line((x0, top, x1, top), fill=L(m))
        d.line((x0, top + 1, x1, top + 1), fill=L(m))
        d.line((x0, top + 13, x1, top + 13), fill=D(m))
        # the grid on the side
        for x in range(x0 + 2, x1 - 1, 3):
            d.line((x, top + 6, x, top + 11), fill=D(m))
        d.line((x0 + 2, top + 8, x1 - 2, top + 8), fill=D(m))
        # the hand hole
        d.rectangle((x0 + 9, top + 3, x1 - 9, top + 4), fill=D(m))
        d.line((x0 + 9, top + 3, x1 - 9, top + 3), fill=INK)
        d.line((x1 - 1, top + 2, x1 - 1, top + 12), fill=D(m))
        art.alpha_composite(outlined(crate))
    return grounded(art, (1, 45, 31, 47))


def speaker():
    """A black stage speaker cabinet on castors: a grille with a big cone and a horn, metal corners, a handle,
    32 x 48."""
    art, d = sheet(32, 48)
    d.rectangle((3, 2, 28, 42), fill=B(SPEAKER))
    d.line((3, 2, 28, 2), fill=L(SPEAKER))
    d.line((3, 2, 3, 42), fill=L(SPEAKER))
    d.line((28, 3, 28, 42), fill=D(SPEAKER))
    # the horn at the top
    d.rectangle((9, 6, 22, 12), fill=D(SPEAKER))
    d.polygon([(10, 7), (21, 7), (17, 11), (14, 11)], fill=(20, 20, 26, 255))
    d.line((10, 7, 21, 7), fill=L(SPEAKER))
    # the big cone behind a grille
    d.ellipse((6, 16, 25, 35), fill=D(SPEAKER))
    d.ellipse((8, 18, 23, 33), fill=(22, 22, 28, 255))
    d.ellipse((12, 22, 19, 29), fill=L(SPEAKER))
    d.ellipse((14, 24, 17, 27), fill=(150, 154, 166, 255))
    d.arc((8, 18, 23, 33), 200, 260, fill=(120, 124, 136, 255))
    for y in range(17, 35, 2):
        for x in range(7 + y % 4 // 2, 25, 2):
            if art.getpixel((x, y))[:3] == (22, 22, 28):
                d.point((x, y), fill=(36, 36, 44, 255))
    # metal corners and a handle on the side
    for x, y in ((3, 2), (26, 2), (3, 40), (26, 40)):
        d.rectangle((x, y, x + 2, y + 2), fill=(196, 200, 208, 255))
        d.point((x + 1, y + 1), fill=(240, 242, 246, 255))
    d.rectangle((12, 37, 19, 39), fill=(196, 200, 208, 255))
    d.line((13, 38, 18, 38), fill=(30, 30, 38, 255))
    # the castors
    for x in (5, 22):
        d.rectangle((x + 1, 42, x + 3, 43), fill=B(IRON))
        d.ellipse((x, 43, x + 4, 47), fill=(40, 40, 46, 255))
        d.point((x + 2, 45), fill=(170, 170, 180, 255))
    return grounded(outlined(art), (2, 45, 29, 47))


def stage_boards():
    """A flat tile of stage boards, dark planks with their screws, that tiles with itself on all sides, 32 x 32."""
    art, d = sheet(32, 32)
    for row in range(4):
        y0 = row * 8
        for y in range(y0, y0 + 8):
            tone = (L(STAGE), B(STAGE), B(STAGE), B(STAGE), B(STAGE), B(STAGE), D(STAGE), (52, 38, 36, 255))[y - y0]
            d.line((0, y, 31, y), fill=tone)
        joint = (row * 13 + 5) % 32
        d.line((joint, y0, joint, y0 + 6), fill=(52, 38, 36, 255))
        d.line((joint + 1, y0, joint + 1, y0 + 6), fill=L(STAGE))
        for x in ((joint + 3) % 32, (joint - 3) % 32):
            d.point((x, y0 + 3), fill=(190, 186, 176, 255))
    speckle(art, (0, 0, 31, 31), [D(STAGE), L(STAGE)], 0.05, "tarima")
    return art


def metro_mouth():
    """A closed underground entrance: green iron railings round a stairwell going down, a shutter pulled across
    its mouth and a blank white square plate on a post, 64 x 48."""
    art, d = sheet(64, 48)
    # the paving round it
    d.rectangle((2, 10, 61, 46), fill=INK)
    d.rectangle((3, 11, 60, 45), fill=B(CONCRETE))
    for x in range(3, 61, 8):
        d.line((x, 11, x, 45), fill=D(CONCRETE))
    for y in range(11, 46, 8):
        d.line((3, y, 60, y), fill=D(CONCRETE))
    # the stairwell, its steps going down and darkening away from the viewer
    d.rectangle((14, 12, 49, 40), fill=INK)
    for i, y in enumerate(range(13, 30, 3)):
        shade = max(30, 150 - i * 22)
        d.rectangle((15, y, 48, y + 2), fill=(shade, shade - 4, shade + 8, 255))
        d.line((15, y + 2, 48, y + 2), fill=(max(20, shade - 30), max(16, shade - 34), max(24, shade - 22), 255))
    # the shutter pulled across the mouth, at the near edge
    d.rectangle((13, 30, 50, 41), fill=INK)
    for y in range(31, 41):
        d.line((14, y, 49, y), fill=(L, B, B, D)[(y - 31) % 4](GALVANISED))
    d.rectangle((29, 38, 34, 41), fill=INK)
    d.rectangle((30, 39, 33, 40), fill=B(YELLOW))
    # green iron railings on the far side and the two sides, a handrail on posts
    rails = Image.new("RGBA", (64, 48), CLEAR)
    r = ImageDraw.Draw(rails)
    r.line((11, 4, 52, 4), fill=B(RAIL), width=2)
    for x in (11, 51):
        r.rectangle((x, 4, x + 1, 32), fill=B(RAIL))
    for x in range(14, 51, 4):
        r.line((x, 6, x, 11), fill=B(RAIL))
    for y in range(8, 30, 4):
        for x in (11, 51):
            r.line((x, y, x + 1, y), fill=D(RAIL))
    r.line((11, 4, 52, 4), fill=L(RAIL))
    art.alpha_composite(outlined(rails))
    d.line((12, 5, 12, 31), fill=L(RAIL))
    # the post with its blank square plate
    d.rectangle((55, 8, 57, 42), fill=INK)
    d.line((56, 9, 56, 42), fill=B(IRON))
    d.rectangle((50, 0, 62, 12), fill=INK)
    d.rectangle((51, 1, 61, 11), fill=(70, 74, 88, 255))
    d.rectangle((52, 2, 60, 10), fill=(248, 246, 240, 255))
    d.line((52, 2, 60, 2), fill=(255, 255, 255, 255))
    d.line((52, 10, 60, 10), fill=(220, 218, 210, 255))
    return grounded(art, (0, 44, 63, 47))


# ---------------------------------------------------------------- inside the bar

ZINC = ((226, 230, 236), (184, 190, 200), (130, 136, 150))
BAR_WOOD = ((176, 112, 74), (138, 82, 56), (96, 56, 44))
BRASS = ((252, 220, 120), (220, 176, 70), (160, 120, 50))


def counter(d, top):
    """A counter segment from `top` to `top + 33` that tiles sideways: a zinc top, panelled wood, a brass rail."""
    d.rectangle((0, top, 31, top + 33), fill=INK)
    d.rectangle((0, top + 1, 31, top + 5), fill=B(ZINC))
    d.line((0, top + 1, 31, top + 1), fill=(246, 248, 250, 255))
    for x in (3, 4, 17, 18):
        d.point((x, top + 2), fill=(250, 252, 255, 255))
    d.line((0, top + 5, 31, top + 5), fill=D(ZINC))
    d.rectangle((0, top + 6, 31, top + 7), fill=L(ZINC))
    d.rectangle((0, top + 8, 31, top + 32), fill=B(BAR_WOOD))
    for x0 in (2, 18):
        d.rectangle((x0, top + 10, x0 + 11, top + 26), fill=D(BAR_WOOD))
        d.rectangle((x0 + 1, top + 11, x0 + 10, top + 25), fill=B(BAR_WOOD))
        d.line((x0 + 1, top + 11, x0 + 10, top + 11), fill=L(BAR_WOOD))
        d.line((x0 + 1, top + 11, x0 + 1, top + 25), fill=L(BAR_WOOD))
    d.line((0, top + 29, 31, top + 29), fill=D(BRASS))
    d.line((0, top + 28, 31, top + 28), fill=B(BRASS))
    d.point([(6, top + 28), (22, top + 28)], fill=L(BRASS))
    d.line((0, top + 32, 31, top + 32), fill=D(BAR_WOOD))


def zinc_counter():
    """A segment of the bar's counter with a zinc top, tiling sideways, 32 x 34."""
    art, d = sheet(32, 34)
    counter(d, 0)
    return art


def tapas_counter():
    """The same counter with a glass cover on it holding a potato omelette and a dish of bravas, 32 x 50."""
    art, d = sheet(32, 50)
    counter(d, 16)
    # the omelette, a slice out of it, on a white plate
    d.ellipse((2, 13, 17, 18), fill=INK)
    d.ellipse((3, 14, 16, 17), fill=(250, 250, 244, 255))
    d.rectangle((4, 9, 15, 15), fill=INK)
    d.rectangle((5, 10, 14, 15), fill=(246, 204, 104, 255))
    d.line((5, 10, 14, 10), fill=(214, 150, 70, 255))
    d.line((5, 11, 14, 11), fill=(252, 226, 150, 255))
    d.polygon([(12, 10), (15, 10), (15, 15), (13, 15)], fill=(250, 250, 244, 255))
    d.line((12, 10, 13, 15), fill=(232, 186, 90, 255))
    for x, y in ((7, 12), (10, 13), (8, 14)):
        d.point((x, y), fill=(252, 236, 180, 255))
    # the bravas in an earthenware dish, red sauce and white on top
    d.ellipse((17, 11, 29, 17), fill=INK)
    d.ellipse((18, 12, 28, 16), fill=(196, 110, 64, 255))
    for x, y in ((20, 12), (23, 11), (26, 12), (21, 14), (25, 14)):
        d.rectangle((x, y, x + 1, y + 1), fill=(246, 210, 120, 255))
    for x, y in ((21, 12), (24, 12), (25, 13)):
        d.point((x, y), fill=(220, 60, 40, 255))
    d.point([(22, 11), (26, 11)], fill=(250, 250, 240, 255))
    # the glass cover over both
    cover = Image.new("RGBA", (32, 50), CLEAR)
    c = ImageDraw.Draw(cover)
    c.rectangle((1, 4, 30, 17), fill=(200, 226, 236, 70))
    c.rectangle((1, 2, 30, 4), fill=(200, 226, 236, 120))
    c.line((1, 2, 30, 2), fill=(240, 250, 255, 220))
    c.line((1, 2, 1, 17), fill=(160, 190, 206, 230))
    c.line((30, 2, 30, 17), fill=(120, 150, 170, 230))
    c.line((3, 6, 3, 14), fill=(255, 255, 255, 170))
    c.line((5, 5, 8, 5), fill=(255, 255, 255, 170))
    art.alpha_composite(cover)
    d.line((0, 1, 31, 1), fill=INK)
    d.line((0, 2, 0, 17), fill=INK)
    d.line((31, 2, 31, 17), fill=INK)
    return art


def dartboard():
    """A wall piece: a dartboard on its round backing, three darts in it, 32 x 32."""
    art, d = sheet(32, 32)
    cx = cy = 15.5
    black, cream, red, green = (34, 32, 38, 255), (238, 224, 186, 255), (214, 52, 52, 255), (54, 150, 84, 255)
    px = art.load()
    for y in range(32):
        for x in range(32):
            r = math.hypot(x - cx, y - cy)
            seg = int(((math.degrees(math.atan2(y - cy, x - cx)) + 9) % 360) // 18) % 2
            if r <= 1.3:
                px[x, y] = red
            elif r <= 2.6:
                px[x, y] = green
            elif r <= 6.2 or 7.6 < r <= 10.4:
                px[x, y] = black if seg else cream
            elif r <= 7.6 or r <= 11.8:
                px[x, y] = (red if seg else green)
            elif r <= 14.2:
                px[x, y] = (54, 50, 58, 255)
            elif r <= 15.4:
                px[x, y] = INK
    # the number ring left blank: a dot for each number
    for k in range(20):
        t = math.radians(k * 18)
        d.point((round(cx + 13 * math.cos(t) - 0.5), round(cy + 13 * math.sin(t) - 0.5)), fill=(200, 196, 190, 255))
    d.arc((3, 3, 28, 28), 200, 250, fill=(96, 92, 104, 255))
    # three darts, flights pointing up and to the right
    for (x, y), col in (((14, 13), (250, 200, 60)), ((19, 18), (80, 170, 230)), ((10, 19), (250, 200, 60))):
        d.line((x + 1, y - 1, x + 4, y - 4), fill=(210, 214, 224, 255))
        d.point((x, y), fill=INK)
        d.polygon([(x + 4, y - 4), (x + 7, y - 4), (x + 4, y - 7)], fill=rgba(col))
        d.line((x + 4, y - 4, x + 6, y - 6), fill=INK)
    return art


def printer_3d():
    """A small 3D printer on the end of the counter, half way through printing a bright orange figure, its
    spool on top; the counter is the same as barra_zinc so they line up, 32 x 52."""
    art, d = sheet(32, 52)
    counter(d, 18)
    d.line((0, 18, 0, 51), fill=INK)
    d.line((31, 18, 31, 51), fill=INK)
    # the printer: a black frame, a gantry, a bed, the print growing on it
    frame = (40, 42, 52, 255)
    d.rectangle((5, 5, 26, 23), fill=INK)
    d.rectangle((6, 6, 25, 22), fill=(70, 74, 88, 255))
    d.rectangle((8, 8, 23, 19), fill=(28, 30, 38, 255))
    d.rectangle((7, 19, 24, 21), fill=(150, 156, 170, 255))
    d.line((7, 19, 24, 19), fill=(210, 214, 224, 255))
    # the half printed figure: a little round body, the top layers still missing
    d.rectangle((12, 15, 19, 18), fill=(250, 140, 40, 255))
    d.rectangle((13, 13, 18, 14), fill=(255, 172, 70, 255))
    d.line((12, 18, 19, 18), fill=(200, 96, 30, 255))
    for y in range(13, 18, 2):
        d.line((12, y, 19, y), fill=(220, 110, 30, 255))
    # the gantry and the hot end above the print, a glowing tip
    d.rectangle((7, 10, 24, 11), fill=(170, 176, 190, 255))
    d.rectangle((14, 9, 17, 12), fill=frame)
    d.point((15, 12), fill=(255, 220, 120, 255))
    d.rectangle((15, 12, 16, 12), fill=(255, 200, 80, 255))
    # a small screen and knob on the front
    d.rectangle((19, 20, 24, 21), fill=(100, 200, 230, 255))
    # the spool on top, the filament running down
    d.rectangle((9, 3, 22, 5), fill=INK)
    d.ellipse((10, 0, 21, 6), fill=INK)
    d.ellipse((11, 1, 20, 5), fill=(250, 140, 40, 255))
    d.ellipse((14, 2, 17, 4), fill=(70, 74, 88, 255))
    d.line((12, 2, 14, 1), fill=(255, 190, 110, 255))
    d.line((20, 4, 22, 6), fill=(250, 140, 40, 255))
    d.line((22, 6, 22, 8), fill=(250, 140, 40, 255))
    return art


def printed_figures():
    """A wall piece: two shelves holding a row of tiny printed figures, each one flat odd colour, 32 x 32."""
    art, d = sheet(32, 32)
    odd = [(170, 230, 60), (240, 80, 200), (60, 210, 200), (250, 150, 40), (150, 110, 240), (250, 230, 70), (100, 230, 140),
           (240, 100, 100)]
    shapes = ["robot", "cat", "rocket", "ball", "star", "ghost", "tree", "frog"]
    for row, base in enumerate((13, 28)):
        d.rectangle((1, base, 30, base + 2), fill=WOOD_INK)
        d.line((2, base + 1, 29, base + 1), fill=B(PALE_WOOD))
        d.point([(4, base + 3), (27, base + 3)], fill=WOOD_INK)
        for k in range(4):
            col = odd[row * 4 + k]
            x = 3 + k * 7
            kind = shapes[row * 4 + k]
            fig = Image.new("RGBA", (32, 32), CLEAR)
            f = ImageDraw.Draw(fig)
            c = rgba(col)
            dark = rgba(tuple(int(v * 0.72) for v in col))
            if kind == "robot":
                f.rectangle((x, base - 9, x + 4, base - 6), fill=c); f.rectangle((x + 1, base - 5, x + 3, base - 1), fill=c)
                f.point((x + 2, base - 10), fill=c)
            elif kind == "cat":
                f.rectangle((x, base - 6, x + 4, base - 1), fill=c); f.point([(x, base - 7), (x + 4, base - 7)], fill=c)
            elif kind == "rocket":
                f.rectangle((x + 1, base - 8, x + 3, base - 2), fill=c); f.point((x + 2, base - 9), fill=c)
                f.line((x, base - 2, x + 4, base - 2), fill=c); f.point([(x, base - 1), (x + 4, base - 1)], fill=c)
            elif kind == "ball":
                f.ellipse((x, base - 6, x + 5, base - 1), fill=c)
            elif kind == "star":
                f.line((x + 2, base - 8, x + 2, base - 1), fill=c); f.line((x, base - 5, x + 4, base - 5), fill=c)
                f.point([(x + 1, base - 4), (x + 3, base - 4), (x + 1, base - 1), (x + 3, base - 1)], fill=c)
                f.rectangle((x + 1, base - 6, x + 3, base - 3), fill=c)
            elif kind == "ghost":
                f.rectangle((x, base - 6, x + 4, base - 1), fill=c); f.rectangle((x + 1, base - 7, x + 3, base - 7), fill=c)
            elif kind == "tree":
                f.polygon([(x + 2, base - 9), (x, base - 3), (x + 4, base - 3)], fill=c); f.line((x + 2, base - 3, x + 2, base - 1), fill=c)
            else:
                f.ellipse((x, base - 5, x + 5, base - 1), fill=c); f.point([(x + 1, base - 6), (x + 4, base - 6)], fill=c)
            for yy in range(base - 10, base):
                for xx in range(x, x + 6):
                    p = fig.getpixel((xx, yy))
                    if p[3] and (xx == x + 5 or not fig.getpixel((xx + 1, yy))[3]):
                        f.point((xx, yy), fill=dark)
            if kind in ("robot", "cat", "ghost", "frog"):
                eye_y = base - 8 if kind == "robot" else base - 5 if kind != "frog" else base - 4
                f.point([(x + 1, eye_y), (x + 3, eye_y)], fill=INK)
            art.alpha_composite(outlined(fig))
    return art


def tally_board():
    """A wall piece: a home-made scoreboard in a printed orange frame, two columns of tally marks in two
    colours, no letters, 32 x 32."""
    art, d = sheet(32, 32)
    d.rectangle((2, 2, 29, 29), fill=INK)
    d.rectangle((3, 3, 28, 28), fill=(250, 140, 40, 255))
    d.line((3, 3, 28, 3), fill=(255, 186, 110, 255))
    d.line((3, 3, 3, 28), fill=(255, 186, 110, 255))
    d.rectangle((5, 5, 26, 26), fill=INK)
    d.rectangle((6, 6, 25, 25), fill=(246, 246, 240, 255))
    d.line((15, 6, 15, 25), fill=(160, 160, 170, 255))
    d.line((6, 9, 25, 9), fill=(160, 160, 170, 255))
    # a coloured dot over each column for the two sides
    d.rectangle((9, 7, 11, 8), fill=(220, 60, 60, 255))
    d.rectangle((19, 7, 21, 8), fill=(60, 110, 220, 255))
    for col, (x0, groups, rest) in (((200, 40, 40, 255), (7, 2, 3)), ((40, 80, 200, 255), (17, 2, 1))):
        y = 11
        for g in range(groups):
            for k in range(4):
                d.line((x0 + k * 2, y, x0 + k * 2, y + 3), fill=col)
            d.line((x0 - 1, y + 3, x0 + 7, y), fill=col)
            y += 5
        for k in range(rest):
            d.line((x0 + k * 2, y, x0 + k * 2, y + 3), fill=col)
    # the screw holes of the frame
    for x, y in ((4, 4), (27, 4), (4, 27), (27, 27)):
        d.point((x, y), fill=(160, 80, 20, 255))
    return art


def scarves():
    """A wall piece: two football scarves in invented colour pairs hung from a rail, fringed, and paper napkins
    pinned up between them, no crest and no letters, 32 x 32."""
    art, d = sheet(32, 32)
    d.rectangle((0, 2, 31, 4), fill=WOOD_INK)
    d.line((1, 3, 30, 3), fill=B(PALE_WOOD))
    for (x0, x1), (a, b), drop in (((1, 11), ((120, 60, 170), (250, 210, 60)), (26, 23)), ((20, 30), ((40, 170, 160), (250, 120, 60)), (22, 26))):
        scarf, s_ = sheet(32, 32)
        # the scarf folded over the rail, both ends hanging, the near end a little longer
        for tail, (tx, bottom) in enumerate(zip((x0, x1 - 3), drop)):
            for y in range(4, bottom + 1):
                band = ((y - 4) // 3) % 2
                s_.line((tx, y, tx + 3, y), fill=rgba(a if band == 0 else b))
            s_.line((tx, 4, tx, bottom), fill=rgba(tuple(min(255, v + 30) for v in (a if tail == 0 else b))))
        s_.rectangle((x0, 3, x1, 5), fill=rgba(a))
        art.alpha_composite(outlined(scarf))
        for tx, bottom in zip((x0, x1 - 3), drop):
            for k in range(4):
                if k % 2 == 0:
                    d.line((tx + k, bottom + 2, tx + k, bottom + 3), fill=rgba(b))
                else:
                    d.point((tx + k, bottom + 2), fill=rgba(a))
    # the napkins, pinned between the scarves at odd angles, a scribble on one
    for (x, y), tilt in (((13, 8), 1), ((14, 17), -1), ((12, 25), 0)):
        pts = [(x, y + max(tilt, 0)), (x + 5, y + max(-tilt, 0)), (x + 5, y + 5 + max(-tilt, 0)), (x, y + 5 + max(tilt, 0))]
        d.polygon(pts, fill=(250, 250, 246, 255), outline=(176, 176, 186, 255))
        d.point((x + 2, y + 1), fill=(220, 50, 50, 255))
    d.line((15, 20, 17, 20), fill=(110, 130, 190, 255))
    d.line((14, 28, 16, 28), fill=(110, 130, 190, 255))
    return art


def bar_table():
    """A small round bar table with a marble top on an iron foot and two stools, 32 x 36."""
    art = Image.new("RGBA", (32, 36), CLEAR)
    for sx in (0, 23):
        stool, s = sheet(32, 36)
        s.ellipse((sx, 22, sx + 8, 25), fill=B(BAR_WOOD))
        s.line((sx + 1, 22, sx + 6, 22), fill=L(BAR_WOOD))
        s.line((sx + 4, 26, sx + 4, 33), fill=D(IRON))
        s.line((sx + 1, 33, sx + 7, 33), fill=D(IRON))
        s.line((sx + 2, 29, sx + 6, 29), fill=B(IRON))
        art.alpha_composite(outlined(stool))
    table, d = sheet(32, 36)
    d.ellipse((5, 10, 26, 17), fill=(214, 212, 206, 255))
    d.ellipse((5, 9, 26, 15), fill=(246, 244, 238, 255))
    d.line((9, 11, 13, 13), fill=(200, 200, 204, 255))
    d.line((18, 11, 21, 12), fill=(200, 200, 204, 255))
    d.rectangle((14, 16, 17, 31), fill=B(IRON))
    d.line((14, 16, 14, 31), fill=L(IRON))
    d.ellipse((9, 30, 22, 34), fill=D(IRON))
    d.ellipse((11, 30, 20, 32), fill=B(IRON))
    art.alpha_composite(outlined(table))
    return grounded(art, (0, 32, 31, 35))


def cola_table():
    """A small high table with one tall glass of dark cola with ice, a straw and a slice of lemon, 32 x 40."""
    art, d = sheet(32, 40)
    d.ellipse((7, 18, 24, 23), fill=(150, 110, 80, 255))
    d.ellipse((7, 17, 24, 21), fill=B(BAR_WOOD))
    d.line((10, 18, 20, 18), fill=L(BAR_WOOD))
    d.rectangle((14, 22, 17, 36), fill=B(IRON))
    d.line((14, 22, 14, 36), fill=L(IRON))
    d.ellipse((9, 35, 22, 39), fill=D(IRON))
    d.ellipse((11, 35, 20, 37), fill=B(IRON))
    art = outlined(art)
    d = ImageDraw.Draw(art)
    # the tall glass
    d.rectangle((12, 4, 19, 19), fill=INK)
    d.rectangle((13, 5, 18, 18), fill=(200, 226, 236, 255))
    d.rectangle((13, 7, 18, 18), fill=(70, 34, 26, 255))
    d.line((13, 7, 18, 7), fill=(150, 90, 60, 255))
    d.rectangle((14, 8, 15, 9), fill=(214, 232, 240, 255))
    d.rectangle((16, 11, 17, 12), fill=(214, 232, 240, 255))
    d.point((14, 14), fill=(214, 232, 240, 255))
    for y in (9, 13, 16):
        d.point((17, y), fill=(120, 70, 50, 255))
    d.line((13, 5, 13, 18), fill=(240, 250, 255, 255))
    # the straw and the slice of lemon on the rim
    d.line((17, 0, 16, 7), fill=(240, 80, 80, 255))
    d.point((17, 0), fill=(250, 250, 250, 255))
    d.ellipse((17, 2, 23, 8), fill=INK)
    d.ellipse((18, 3, 22, 7), fill=(250, 230, 80, 255))
    d.ellipse((19, 4, 21, 6), fill=(255, 248, 180, 255))
    d.point((20, 5), fill=(250, 230, 80, 255))
    return grounded(art, (6, 36, 25, 39))


# ---------------------------------------------------------------- what sleeps on the edge of the map


def sleeping_hills():
    """A row of soft dusk-violet hills that is something huge asleep: a low head with one amber eye open at the
    left, seven humps of a back, the last tapering into a tail curled on the ground, a faint thread of light
    from hump to hump, the edges dithered into mist, 160 x 80."""
    w, h = 160, 80
    mask = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(mask)
    ground = 70
    d.ellipse((2, 52, 34, 76), fill=255)                  # the head resting on the ground
    d.polygon([(0, 70), (6, 60), (14, 70)], fill=255)      # the snout
    d.ellipse((20, 40, 44, 78), fill=255)                  # the neck rising into the first hump
    # seven domes rising from one back line, touching only at its foot so the valleys between run deep
    back = 58
    humps = [(35, 24, 9), (53, 14, 9), (71, 20, 9), (89, 27, 9), (106, 33, 8), (121, 37, 7), (134, 40, 7)]
    crests = []
    for cx, top, r in humps:
        d.ellipse((cx - r, top, cx + r, 2 * back - top), fill=255)
        crests.append((cx, top))
    d.rectangle((14, back + 2, 138, ground + 4), fill=255)  # the body along the ground
    # the tail running out along the ground past the last hump and curling up on itself
    for i in range(61):
        t = i / 60
        if t < 0.3:
            x, y = 136 + 12 * t / 0.3, 69
        else:
            u = (t - 0.3) / 0.7
            angle = math.radians(90 - 330 * u)
            r = 6 - 3.5 * u
            x, y = 151 + r * math.cos(angle), 63 + r * math.sin(angle)
        half = 2.8 - 1.9 * t
        d.ellipse((x - half, y - half, x + half, y + half), fill=255)
    soft = mask.filter(ImageFilter.GaussianBlur(1.8))
    art = Image.new("RGBA", (w, h), CLEAR)
    px, sp = art.load(), soft.load()
    for y in range(h):
        for x in range(w):
            v = sp[x, y] / 255
            v *= 0.84 + 0.16 * math.sin(y / 5.0 + math.sin(x / 11.0) * 1.7)
            if y > 72:
                v *= max(0.0, 1 - (y - 72) / 8)
            if v > 0.62:
                fade = min(1.0, max(0.0, (y - 30) / 40))
                px[x, y] = (round(140 - 22 * fade), round(98 - 14 * fade), round(190 - 18 * fade), 200)
            elif v * 16 * 1.3 > BAYER[y % 4][x % 4] + 1:
                px[x, y] = (166, 132, 206, round(70 + 120 * v))
    dd = ImageDraw.Draw(art)
    # the faint thread of light running along the back from crest to crest, down into each valley
    for x in range(crests[0][0], crests[-1][0] + 1):
        top = next((y for y in range(h) if sp[x, y] > 170), None)
        if top is None:
            continue
        glow = 0.5 + 0.5 * math.sin(x / 3.0)
        dd.point((x, top + 3), fill=(236, 226, 255, round(70 + 90 * glow)))
    # wisps of mist drifting along the ground at its foot
    rng = random.Random("lomas")
    for y0, x0, x1 in ((75, 6, 70), (77, 50, 130), (75, 100, 158)):
        for x in range(x0, x1):
            y = y0 + round(1.5 * math.sin(x / 6.0 + y0))
            if rng.random() < 0.55:
                dd.point((x, y), fill=(226, 218, 244, rng.choice((70, 100, 130))))
    # one small amber eye open at the low end
    dd.rectangle((20, 61, 22, 62), fill=(250, 170, 40, 255))
    dd.point((21, 61), fill=(255, 230, 140, 255))
    dd.point((22, 62), fill=(120, 60, 20, 255))
    return art


def free_wall():
    """The wall lent for painting, four tiles long and two high: a brick base and coping, a rendered face and,
    on it, bright shapes that are no letter and no word."""
    art = Image.new("RGBA", (128, 64), CLEAR)
    d = ImageDraw.Draw(art)
    d.rectangle((2, 8, 125, 61), fill=B(CONCRETE))
    d.rectangle((2, 8, 125, 12), fill=L(CONCRETE))
    d.rectangle((2, 52, 125, 61), fill=B(FLAT_BRICK))
    for y in (52, 57):
        d.line((2, y, 125, y), fill=D(FLAT_BRICK))
        for x in range(6 if y == 52 else 12, 126, 12):
            d.line((x, y, x, y + 4), fill=D(FLAT_BRICK))
    d.rectangle((0, 3, 127, 8), fill=B(FLAT_BRICK))
    d.line((0, 3, 127, 3), fill=L(FLAT_BRICK))
    d.line((0, 8, 127, 8), fill=D(FLAT_BRICK))
    rng = random.Random(91)
    for _ in range(26):
        x, y = rng.randint(4, 122), rng.randint(14, 50)
        d.point((x, y), fill=D(CONCRETE))
    paint = [(236, 86, 128), (72, 190, 120), (250, 200, 60), (70, 150, 230), (150, 96, 210), (244, 130, 50)]
    d.ellipse((10, 18, 34, 42), fill=paint[2])
    for k in range(8):
        a = k * math.pi / 4
        d.line((22 + 15 * math.cos(a), 30 + 15 * math.sin(a), 22 + 19 * math.cos(a), 30 + 19 * math.sin(a)), fill=paint[5], width=2)
    d.arc((40, 16, 84, 60), 200, 340, fill=paint[0], width=4)
    d.arc((44, 21, 80, 57), 200, 340, fill=paint[3], width=4)
    d.arc((48, 26, 76, 54), 200, 340, fill=paint[1], width=4)
    d.ellipse((92, 18, 118, 44), outline=paint[4], width=3)
    d.ellipse((99, 25, 111, 37), outline=paint[0], width=2)
    d.rectangle((104, 30, 106, 32), fill=paint[2])
    for x, y, c in ((92, 46, 0), (104, 18, 1), (116, 46, 2), (60, 44, 5), (36, 46, 3)):
        d.rectangle((x, y, x + 3, y + 3), fill=paint[c])
    for x, c in ((30, 2), (57, 0), (99, 4)):
        d.line((x, 44, x, 44 + rng.randint(4, 7)), fill=paint[c])
    return outlined(art, INK)


def stand_back():
    """The back of a football ground's stand, seen from its street: bare grey concrete on raking piers, a flat canopy that
    flies out over it, a stair that climbs across, blank hoardings and a wall at the pavement; nothing written on it,
    192 x 176."""
    art, d = sheet(192, 176)
    grey = ((206, 206, 200), (172, 172, 170), (122, 122, 130))
    dark = ((112, 114, 126), (80, 82, 96), (56, 58, 74))
    pale = ((250, 250, 246), (228, 230, 230), (178, 182, 190))
    foot = 172
    # the canopy, thin at its edge, and the shade it throws
    d.polygon([(0, 18), (12, 10), (191, 6), (191, 22), (12, 26)], fill=INK)
    d.polygon([(2, 18), (12, 12), (190, 8), (190, 14), (12, 19)], fill=L(grey))
    d.polygon([(4, 19), (12, 20), (190, 15), (190, 20), (12, 24)], fill=D(grey))
    # the raked underside of the seats, in long steps that hang over the street
    for i, y in enumerate(range(30, 112, 9)):
        x0 = 14 + i * 2
        d.rectangle((x0 - 1, y - 1, 190, y + 8), fill=INK)
        d.rectangle((x0, y, 189, y + 7), fill=B(grey))
        d.line((x0, y, 189, y), fill=L(grey))
        d.rectangle((x0, y + 5, 189, y + 7), fill=D(grey))
    speckle(art, (14, 28, 189, 111), [grey[0], (156, 154, 150)], 0.05, "rake")
    for x in (40, 84, 128, 172):
        d.line((x, 20, x, 30), fill=INK, width=4)
        d.line((x, 20, x, 30), fill=B(grey), width=2)
        d.polygon([(x - 7, 28), (x + 7, 28), (x + 5, foot), (x - 4, foot)], fill=INK)
        d.polygon([(x - 6, 28), (x + 6, 28), (x + 4, foot), (x - 3, foot)], fill=B(grey))
        d.polygon([(x - 6, 28), (x - 3, 28), (x - 1, foot), (x - 3, foot)], fill=L(grey))
        d.polygon([(x + 3, 28), (x + 6, 28), (x + 4, foot), (x + 2, foot)], fill=D(grey))
    # under the seats: the dark of the passages between the piers
    for x0, x1 in ((47, 78), (91, 122), (135, 166)):
        d.rectangle((x0, 113, x1, 134), fill=B(dark))
        d.rectangle((x0, 113, x1, 117), fill=D(dark))
        for x in range(x0 + 4, x1, 6):
            d.line((x, 124, x, 134), fill=L(grey))
        d.line((x0, 124, x1, 124), fill=L(grey))
    # the stair that climbs across the left end to a door high up
    d.polygon([(0, 150), (0, 136), (66, 60), (84, 60), (84, 72), (74, 72), (12, 150)], fill=INK)
    d.polygon([(1, 149), (1, 138), (67, 62), (83, 62), (83, 70), (73, 70), (11, 149)], fill=B(pale))
    d.line((1, 138, 67, 62), fill=L(pale), width=2)
    d.line((11, 149, 73, 70), fill=D(pale), width=2)
    for i in range(1, 11):
        x, y = 4 + i * 6, 141 - i * 7
        d.line((x, y - 9, x, y), fill=INK)
    d.line((4, 128, 66, 52), fill=INK)
    d.line((66, 52, 84, 52), fill=INK)
    d.rectangle((78, 44, 90, 62), fill=INK)
    d.rectangle((79, 45, 89, 62), fill=D(dark))
    # blank hoardings over a wall of plain panels
    for x in range(0, 192, 48):
        d.rectangle((x, 134, min(191, x + 47), 150), fill=INK)
        d.rectangle((x + 1, 135, min(190, x + 46), 149), fill=B(pale))
        d.line((x + 1, 135, min(190, x + 46), 135), fill=L(pale))
        d.line((x + 1, 149, min(190, x + 46), 149), fill=D(pale))
    d.rectangle((0, 151, 191, foot + 3), fill=INK)
    for x in range(0, 192, 24):
        block(d, (x + 1, 152, min(190, x + 23), foot + 1), grey)
    speckle(art, (0, 152, 190, foot + 1), [grey[0], (156, 154, 150)], 0.06, "wall")
    for x in (108, 156):
        d.rectangle((x - 9, 152, x + 9, foot + 2), fill=INK)
        d.rectangle((x - 8, 153, x + 8, foot + 2), fill=B(dark))
        for y in range(155, foot + 2, 3):
            d.line((x - 8, y, x + 8, y), fill=L(dark))
    return art


PICTURES = {
    "buildings/grada_estadio_6.png": stand_back,
    "buildings/iglesia_torre_7.png": church_with_tower,
    "buildings/bloque_5.png": flats,
    "buildings/bar_5.png": corner_bar,
    "buildings/mercado_5.png": market,
    "objects/maleza.png": brambles,
    "objects/cierre.png": site_shutter,
    "objects/gato.png": loafing_cat,
    "objects/cajas_plastico.png": plastic_crates,
    "objects/bafle.png": speaker,
    "objects/tarima.png": stage_boards,
    "objects/boca_metro.png": metro_mouth,
    "objects/barra_zinc.png": zinc_counter,
    "objects/barra_tapas.png": tapas_counter,
    "objects/diana.png": dartboard,
    "objects/impresora_3d.png": printer_3d,
    "objects/figuras_impresas.png": printed_figures,
    "objects/marcador_impreso.png": tally_board,
    "objects/bufandas.png": scarves,
    "objects/mesa_bar.png": bar_table,
    "objects/vaso_cola.png": cola_table,
    "objects/lomas_niebla.png": sleeping_hills,
    "buildings/muro_4.png": free_wall,
}


def main(names, out=ASSETS):
    for path, draw in PICTURES.items():
        if names and Path(path).stem not in names:
            continue
        picture = draw()
        target = Path(out) / path
        target.parent.mkdir(parents=True, exist_ok=True)
        picture.save(target, optimize=True)
        print("made", path, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
