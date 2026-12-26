#!/usr/bin/env python3
"""Draws what stands in La Subterránea into assets/objects/: wall panels half tiled, each in another
pattern, boxes of tiles, the pallet that shuts the way to the den, the heap in it and the mask found there.

  .venv/bin/python engine/lillomon/tools/generate_subterranea.py

Each picture is drawn on the 16-pixel unit and grown twice, as the world's own things are.
"""
import random
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "assets" / "objects"
INK = (44, 40, 62, 255)
CLEAR = (0, 0, 0, 0)
PLASTER = [(168, 160, 156, 255), (150, 142, 140, 255), (186, 178, 172, 255)]
GROUT = (206, 200, 190, 255)
PATTERNS = {
    "damero": [(72, 150, 120, 255), (240, 240, 232, 255)],
    "rayas": [(232, 150, 70, 255), (248, 232, 196, 255)],
    "azul": [(244, 244, 240, 255), (86, 138, 200, 255)],
}
CARD = [(196, 150, 100, 255), (168, 122, 82, 255), (222, 184, 132, 255)]


def grown(im: Image.Image) -> Image.Image:
    return im.resize((im.width * 2, im.height * 2), Image.NEAREST)


def tile_colour(name: str, column: int, row: int) -> tuple:
    a, b = PATTERNS[name]
    if name == "damero":
        return a if (column + row) % 2 == 0 else b
    if name == "rayas":
        return a if column % 2 == 0 else b
    return b if (column % 3 == 1 and row % 3 == 1) else a


def panel(name: str, seed: int) -> Image.Image:
    """A stretch of wall 16 wide and 24 tall: bare plaster, tiled from one corner up to a stepped edge."""
    rnd = random.Random(seed)
    im = Image.new("RGBA", (16, 24), PLASTER[0])
    draw = ImageDraw.Draw(im)
    for _ in range(26):
        x, y = rnd.randrange(16), rnd.randrange(24)
        draw.line((x, y, x + rnd.randrange(1, 4), y), fill=PLASTER[rnd.randrange(1, 3)])
    reach = [rnd.randrange(2, 6) for _ in range(6)]
    reach.sort(reverse=seed % 2 == 0)
    for row in range(6):
        for column in range(reach[row] if seed % 3 else 4):
            x = column * 4 if seed % 2 == 0 else 12 - column * 4
            y = 20 - row * 4
            if 0 <= x < 16:
                draw.rectangle((x, y, x + 3, y + 3), fill=GROUT)
                draw.rectangle((x, y, x + 2, y + 2), fill=tile_colour(name, column, row))
    draw.rectangle((0, 0, 15, 23), outline=INK)
    return grown(im)


def boxes() -> Image.Image:
    """Boxes of tiles in a stack, one open with a tile leaning on it."""
    im = Image.new("RGBA", (16, 20), CLEAR)
    draw = ImageDraw.Draw(im)
    for x, y, wide in [(1, 11, 14), (2, 5, 12)]:
        draw.rectangle((x, y, x + wide - 1, y + 6), fill=CARD[0], outline=INK)
        draw.line((x + 1, y + 1, x + wide - 2, y + 1), fill=CARD[2])
        draw.line((x + wide // 2, y + 1, x + wide // 2, y + 5), fill=CARD[1])
    draw.rectangle((5, 1, 10, 5), fill=PATTERNS["damero"][1], outline=INK)
    draw.point([(6, 2), (8, 2), (7, 3), (9, 3), (6, 4), (8, 4)], fill=PATTERNS["damero"][0])
    draw.rectangle((10, 14, 13, 17), fill=PATTERNS["rayas"][0], outline=INK)
    return grown(im)


WOOD = [(214, 158, 88, 255), (170, 112, 58, 255), (238, 194, 126, 255)]
STRAP = (232, 72, 58, 255)


def pallet() -> Image.Image:
    """The pallet across the passage: bare wood, wider than a tile so that it reaches both walls,
    with loose tiles in two uneven piles strapped to it. No cardboard: nothing of the room's boxes."""
    im = Image.new("RGBA", (20, 28), CLEAR)
    draw = ImageDraw.Draw(im)
    piles = [(1, 9, 5, "damero"), (10, 9, 2, "azul")]
    for left, wide, top, pattern in piles:
        a, b = PATTERNS[pattern]
        draw.rectangle((left, top, left + wide - 1, 19), fill=b, outline=INK)
        for n, y in enumerate(range(top + 1, 19, 2)):
            draw.line((left + 1, y, left + wide - 2, y), fill=a if n % 2 == 0 else b)
            draw.line((left + 1, y + 1, left + wide - 2, y + 1), fill=GROUT)
            draw.point((left + wide - 2, y), fill=INK if n % 3 == 2 else GROUT)
        draw.line((left + 1, 18, left + wide - 2, 18), fill=INK)
        draw.line((left + wide // 2, top, left + wide // 2, 19), fill=STRAP)
    draw.line((0, 12, 19, 12), fill=STRAP)
    for x, y in ((1, 2), (3, 0)):
        draw.rectangle((x, y, x + 7, y + 3), fill=PATTERNS["rayas"][0], outline=INK)
        draw.line((x + 1, y + 1, x + 6, y + 1), fill=PATTERNS["rayas"][1])
    draw.rectangle((0, 24, 19, 27), fill=WOOD[1], outline=INK)
    for x in (0, 8, 16):
        draw.rectangle((x, 21, x + 3, 27), fill=WOOD[1], outline=INK)
    draw.rectangle((0, 19, 19, 22), fill=WOOD[0], outline=INK)
    draw.line((1, 20, 18, 20), fill=WOOD[2])
    return grown(im)


def heap() -> Image.Image:
    """The den's hoard: a heap of small things kept just in case."""
    im = Image.new("RGBA", (24, 18), CLEAR)
    draw = ImageDraw.Draw(im)
    draw.ellipse((1, 8, 22, 17), fill=(120, 104, 110, 255), outline=INK)
    draw.ellipse((4, 4, 14, 13), fill=(150, 154, 168, 255), outline=INK)
    draw.rectangle((13, 6, 19, 12), fill=CARD[0], outline=INK)
    draw.ellipse((16, 2, 21, 7), fill=(236, 200, 96, 255), outline=INK)
    draw.line((3, 3, 7, 8), fill=(214, 214, 224, 255), width=1)
    draw.ellipse((1, 1, 4, 4), fill=(214, 214, 224, 255), outline=INK)
    draw.rectangle((8, 11, 11, 14), fill=PATTERNS["azul"][1], outline=INK)
    draw.point([(6, 7), (10, 6), (17, 4)], fill=(250, 250, 250, 255))
    return grown(im)


def mask() -> Image.Image:
    """The mask, at the size the bag's things are drawn."""
    im = Image.new("RGBA", (16, 12), CLEAR)
    draw = ImageDraw.Draw(im)
    draw.rounded_rectangle((1, 3, 14, 9), radius=3, fill=(52, 50, 70, 255), outline=INK)
    draw.ellipse((3, 4, 6, 7), fill=(240, 240, 236, 255))
    draw.ellipse((9, 4, 12, 7), fill=(240, 240, 236, 255))
    draw.point([(5, 6), (10, 6)], fill=INK)
    draw.line((0, 5, 1, 4), fill=INK)
    draw.line((14, 4, 15, 5), fill=INK)
    return im


def main() -> None:
    for seed, name in enumerate(PATTERNS):
        panel(name, seed + 1).save(OUT / f"alicatado_{name}.png")
    boxes().save(OUT / "cajas_baldosas.png")
    pallet().save(OUT / "palet.png")
    heap().save(OUT / "monton_guarida.png")
    mask().save(OUT / "antifaz.png")


if __name__ == "__main__":
    main()
