"""Things in the way on the road east, drawn by code into assets/objects/: the drift of sand before
Alovera's beach hut and the hut, the bank the play ship of Azuqueca sits on and its bollard, and the
stuck door in the garden wall of Guadalajara's palace.

  .venv/bin/python engine/lillomon/tools/generate_east_obstacles.py   (from the repo root)
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import B, D, IRON, L, OBJECTS, RED, SANDSTONE, SKY, STONE, STRAW, WOOD, ball, block, outlined, sheet, speckle  # noqa: E402

SAND = ((250, 232, 176), (232, 206, 140), (196, 164, 104))
WHITE = (244, 242, 232, 255)
ROPE = ((236, 214, 160), (204, 174, 116), (150, 120, 80))


def drift():
    """Sand blown into a heap as tall as a child, ripples on its windward side, a shovel's handle out of the top."""
    art, d = sheet(32, 32)
    d.polygon([(1, 30), (4, 22), (10, 13), (17, 7), (22, 8), (27, 16), (30, 24), (31, 30)], fill=B(SAND))
    d.polygon([(1, 30), (4, 22), (10, 13), (17, 7), (15, 14), (10, 22), (7, 30)], fill=L(SAND))
    d.polygon([(22, 8), (27, 16), (30, 24), (31, 30), (24, 30), (25, 20)], fill=D(SAND))
    for y, x0, x1 in ((17, 8, 13), (21, 6, 14), (25, 4, 15), (28, 3, 12), (19, 16, 22), (24, 17, 24)):
        d.line((x0, y, x1, y - 1), fill=D(SAND))
    speckle(art, (0, 0, 31, 31), SAND, 0.18, 11)
    d.line((19, 2, 19, 8), fill=B(WOOD)); d.line((20, 2, 20, 8), fill=D(WOOD))
    d.rectangle((17, 1, 22, 2), fill=B(RED))
    return outlined(art)


def hut():
    """A beach hut one tile wide: striped boards, a pitched roof, its door half under the sand."""
    art, d = sheet(32, 52)
    d.polygon([(0, 16), (15, 2), (16, 2), (31, 16)], fill=B(RED))
    d.polygon([(0, 16), (15, 2), (15, 16)], fill=L(RED))
    d.line((0, 16, 31, 16), fill=D(RED))
    d.rectangle((2, 17, 29, 50), fill=WHITE)
    for x in range(2, 30, 8):
        d.rectangle((x, 17, x + 3, 50), fill=B(SKY))
        d.line((x + 3, 17, x + 3, 50), fill=D(SKY))
    block(d, (11, 26, 20, 50), WOOD)
    d.point((18, 38), fill=L(STRAW))
    d.ellipse((13, 20, 18, 24), fill=D(SKY)); d.point((14, 21), fill=WHITE)
    d.polygon([(2, 50), (8, 42), (14, 40), (22, 44), (29, 50)], fill=B(SAND))
    d.polygon([(2, 50), (8, 42), (12, 44), (8, 50)], fill=L(SAND))
    d.rectangle((1, 50, 30, 51), fill=D(SAND))
    return outlined(art)


def bank():
    """A bank of packed sand with the turn of a mooring rope and a lifebuoy left on it."""
    art, d = sheet(32, 32)
    d.polygon([(0, 30), (2, 20), (8, 14), (20, 12), (28, 16), (31, 24), (31, 30)], fill=B(SAND))
    d.polygon([(0, 30), (2, 20), (8, 14), (20, 12), (16, 18), (8, 22), (5, 30)], fill=L(SAND))
    d.polygon([(28, 16), (31, 24), (31, 30), (25, 30), (26, 22)], fill=D(SAND))
    speckle(art, (0, 0, 31, 31), SAND, 0.16, 5)
    d.ellipse((4, 4, 19, 18), fill=B(RED)); d.ellipse((8, 8, 15, 14), fill=(0, 0, 0, 0))
    for box in ((10, 4, 13, 7), (10, 15, 13, 18), (4, 9, 7, 12), (16, 9, 19, 12)):
        d.rectangle(box, fill=WHITE)
    d.ellipse((8, 8, 15, 14), outline=D(RED))
    for points in ([(18, 22), (22, 19), (27, 21), (26, 25), (21, 26), (18, 22)], [(20, 23), (23, 21), (25, 23), (22, 25), (20, 23)]):
        d.line(points, fill=B(ROPE), width=2)
    d.line([(18, 23), (12, 27), (6, 26)], fill=D(ROPE), width=2)
    return outlined(art)


def bollard():
    """An iron mooring bollard with a wide head, set in the sand."""
    art, d = sheet(32, 32)
    d.ellipse((6, 26, 26, 31), fill=D(SAND))
    block(d, (11, 12, 20, 28), IRON)
    d.line((13, 13, 13, 27), fill=L(IRON))
    ball(d, (7, 5, 24, 14), IRON)
    d.rectangle((10, 18, 21, 20), fill=B(ROPE)); d.line((10, 20, 21, 20), fill=D(ROPE))
    return outlined(art)


def door():
    """A door of old boards under a stone lintel, studded with iron, a ring for a handle and rust at the hinges."""
    art, d = sheet(32, 40)
    block(d, (0, 0, 31, 7), SANDSTONE)
    d.line((10, 0, 10, 7), fill=D(SANDSTONE)); d.line((21, 0, 21, 7), fill=D(SANDSTONE))
    block(d, (0, 8, 4, 39), STONE); block(d, (27, 8, 31, 39), STONE)
    d.rectangle((5, 8, 26, 39), fill=B(WOOD))
    for x in (5, 12, 19):
        d.line((x, 8, x, 39), fill=D(WOOD)); d.line((x + 1, 8, x + 1, 39), fill=L(WOOD))
    for y in (13, 24, 35):
        d.rectangle((5, y, 26, y + 2), fill=B(IRON)); d.line((5, y + 2, 26, y + 2), fill=D(IRON))
        for x in (7, 14, 21, 25):
            d.point((x, y + 1), fill=L(IRON))
    for y in (10, 19, 30):
        for x in (8, 15, 22):
            d.point((x, y), fill=D(IRON))
    d.ellipse((20, 26, 25, 32), outline=D(IRON)); d.point((22, 26), fill=L(IRON))
    for x, y in ((6, 15), (6, 16), (7, 26), (6, 37), (25, 15), (25, 27)):
        d.point((x, y), fill=(176, 92, 50, 255))
    return outlined(art)


if __name__ == "__main__":
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else OBJECTS
    for name, art in (("duna", drift()), ("caseta_playa", hut()), ("varada", bank()), ("noray", bollard()), ("porton", door())):
        art.save(out / f"{name}.png")
        print("made", name)
