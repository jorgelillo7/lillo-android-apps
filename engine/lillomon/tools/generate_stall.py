"""Draws the folding table of the park twice: set up for business, and as a lemonade stall.

Run from the repo root: python3 engine/lillomon/tools/generate_stall.py
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import INK, OBJECTS  # noqa: E402

SIZE = (60, 48)
TOP, TOP_LIT, TOP_EDGE = (214, 216, 222, 255), (236, 238, 242, 255), (150, 154, 168, 255)
LEG, LEG_LIT = (96, 102, 122, 255), (160, 168, 186, 255)
PAPER, PAPER_LINE = (250, 248, 240, 255), (150, 160, 190, 255)
CARD, CARD_INK = (252, 232, 170, 255), (70, 50, 40, 255)
SHELL, SCREEN, SCREEN_LIT = (70, 76, 96, 255), (120, 200, 230, 255), (200, 236, 248, 255)
GREEN, RED = (96, 190, 110, 255), (226, 92, 84, 255)
CLOTH, CLOTH_STRIPE = (252, 248, 226, 255), (246, 208, 80, 255)
GLASS, GLASS_LIT = (190, 226, 240, 255), (236, 248, 252, 255)
JUICE, LEMON, LEMON_DARK, LEAF = (250, 222, 96, 255), (252, 226, 70, 255), (214, 170, 40, 255), (96, 170, 84, 255)


def box(d: ImageDraw.ImageDraw, rect: tuple, fill: tuple) -> None:
    """A filled shape with the ink line every thing of the map has."""
    d.rectangle(rect, fill=fill, outline=INK)


def table(front: tuple | None = None, stripe: tuple | None = None) -> tuple:
    """The bare folding table: crossed legs, a top seen a little from above, a cloth over its front if asked."""
    im = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for a, b in (((8, 24), (20, 46)), ((20, 24), (8, 46)), ((40, 24), (52, 46)), ((52, 24), (40, 46))):
        d.line((a, b), fill=INK, width=4)
        d.line((a, b), fill=LEG, width=2)
    d.line((14, 35, 14, 36), fill=LEG_LIT)
    d.line((46, 35, 46, 36), fill=LEG_LIT)
    d.polygon([(6, 14), (54, 14), (58, 24), (2, 24)], fill=TOP, outline=INK)
    d.polygon([(8, 15), (52, 15), (53, 18), (7, 18)], fill=TOP_LIT)
    box(d, (2, 24, 58, 27), TOP_EDGE)
    if front is not None:
        box(d, (4, 27, 56, 38), front)
        for x in range(8, 56, 8):
            d.rectangle((x, 28, x + 3, 37), fill=stripe)
        d.line((4, 38, 56, 38), fill=INK)
    return im, d


def business() -> Image.Image:
    im, d = table()
    box(d, (8, 16, 19, 22), PAPER)
    box(d, (10, 14, 21, 20), PAPER)
    for y in (16, 18):
        d.line((12, y, 19, y), fill=PAPER_LINE)
    box(d, (24, 6, 38, 16), SHELL)
    d.rectangle((26, 8, 36, 14), fill=SCREEN)
    for x, tall, colour in ((27, 2, RED), (30, 4, GREEN), (33, 3, GREEN)):
        d.rectangle((x, 14 - tall, x + 1, 14), fill=colour)
    d.line((26, 8, 29, 8), fill=SCREEN_LIT)
    d.polygon([(22, 17), (40, 17), (42, 21), (20, 21)], fill=SHELL, outline=INK)
    d.line((24, 19, 38, 19), fill=LEG_LIT)
    box(d, (43, 8, 56, 19), CARD)
    for y, ends in ((11, (45, 54)), (14, (45, 52)), (16, (47, 54))):
        d.line((ends[0], y, ends[1], y), fill=CARD_INK)
    d.polygon([(43, 19), (56, 19), (57, 22), (42, 22)], fill=CARD, outline=INK)
    return im


def lemonade() -> Image.Image:
    im, d = table(CLOTH, CLOTH_STRIPE)
    box(d, (8, 4, 18, 20), GLASS)
    d.rectangle((9, 9, 17, 19), fill=JUICE)
    d.line((10, 6, 10, 17), fill=GLASS_LIT)
    d.arc((16, 8, 23, 16), 270, 90, fill=INK)
    d.ellipse((11, 10, 14, 13), fill=LEMON, outline=LEMON_DARK)
    for x in (26, 33):
        box(d, (x, 13, x + 5, 21), GLASS)
        d.rectangle((x + 1, 16, x + 4, 20), fill=JUICE)
        d.line((x + 1, 14, x + 1, 19), fill=GLASS_LIT)
    for x, y in ((42, 17), (48, 16), (45, 12)):
        d.ellipse((x, y, x + 7, y + 6), fill=LEMON, outline=INK)
        d.point((x + 2, y + 2), fill=GLASS_LIT)
    d.rectangle((48, 10, 50, 11), fill=LEAF)
    d.ellipse((26, 29, 34, 36), fill=LEMON, outline=INK)
    d.line((30, 30, 30, 35), fill=LEMON_DARK)
    d.line((27, 32, 33, 32), fill=LEMON_DARK)
    return im


def main() -> None:
    for name, picture in (("mesa_negocios", business()), ("mesa_limonada", lemonade())):
        picture.save(OBJECTS / f"{name}.png")
        print(name)


if __name__ == "__main__":
    main()
