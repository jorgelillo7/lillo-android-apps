"""Draws the cup won from the six Old Ones, alone and on its shelf: assets/objects/copa.png and copa_balda.png.

  .venv/bin/python engine/lillomon/tools/generate_old_ones.py   (from anywhere)
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "assets" / "objects"
INK, GOLD, LIT, DARK, BASE, SHELF = (0, 0, 66, 255), (240, 190, 70, 255), (255, 236, 160, 255), (196, 138, 44, 255), (112, 78, 58, 255), (170, 120, 78, 255)


def cup() -> Image.Image:
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((4, 1, 11, 2), fill=GOLD, outline=INK)
    d.polygon([(4, 2), (11, 2), (10, 8), (5, 8)], fill=GOLD, outline=INK)
    d.line((6, 3, 6, 7), fill=LIT)
    d.line((9, 3, 9, 7), fill=DARK)
    d.arc((1, 2, 5, 7), 90, 270, fill=INK)
    d.arc((10, 2, 14, 7), 270, 90, fill=INK)
    d.rectangle((7, 9, 8, 11), fill=DARK, outline=INK)
    d.rectangle((4, 12, 11, 14), fill=BASE, outline=INK)
    return im


def shelved() -> Image.Image:
    """The cup on a small wooden shelf, for a wall."""
    im = Image.new("RGBA", (16, 20), (0, 0, 0, 0))
    im.alpha_composite(cup(), (0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((1, 15, 14, 17), fill=SHELF, outline=INK)
    d.line((3, 18, 3, 19), fill=INK)
    d.line((12, 18, 12, 19), fill=INK)
    return im


if __name__ == "__main__":
    cup().save(OUT / "copa.png")
    shelved().save(OUT / "copa_balda.png")
    print("drawn")
