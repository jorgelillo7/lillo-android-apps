"""Draws what stands on the shelf at home: the cup won from the six Old Ones (assets/objects/copa.png), the Big Match's
trophy and racket (trofeo.png, raqueta.png), the shelf with each lot (copa_balda.png, partido_balda.png,
todo_balda.png) and the diploma of a trial (assets/stamps/diploma.png).

  .venv/bin/python engine/lillomon/tools/generate_old_ones.py   (from anywhere)
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import OBJECTS  # noqa: E402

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


BALL, BALL_LIT, TUBE, TUBE_DARK, RED, RED_DARK, GRIP = (236, 214, 64, 255), (252, 240, 150, 255), (120, 190, 210, 255), (70, 130, 160, 255), (214, 70, 60, 255), (150, 44, 44, 255), (40, 40, 70, 255)
PAPER, PAPER_DARK, GREEN, GREEN_DARK = (250, 244, 224, 255), (214, 200, 168, 255), (90, 170, 96, 255), (52, 116, 70, 255)


def match_trophy() -> Image.Image:
    """A golden ball on top of a tube of balls."""
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((4, 0, 11, 7), fill=BALL, outline=INK)
    d.arc((5, 1, 12, 8), 200, 290, fill=BALL_LIT)
    d.point((6, 2), fill=BALL_LIT)
    d.rectangle((5, 8, 10, 14), fill=TUBE, outline=INK)
    d.line((9, 9, 9, 13), fill=TUBE_DARK)
    d.line((6, 11, 8, 11), fill=BALL)
    return im


def racket() -> Image.Image:
    """A padel racket standing on its handle: a solid round face with holes."""
    im = Image.new("RGBA", (12, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((1, 0, 10, 9), fill=RED, outline=INK)
    for x, y in ((4, 3), (7, 3), (5, 5), (4, 7), (7, 7), (8, 5)):
        d.point((x, y), fill=RED_DARK)
    d.polygon([(4, 9), (7, 9), (6, 11), (5, 11)], fill=RED_DARK, outline=INK)
    d.rectangle((5, 11, 6, 15), fill=GRIP)
    return im


def shelf_with(things: list) -> Image.Image:
    """`things` side by side on a wooden shelf, for a wall."""
    wide = sum(t.width for t in things) + len(things) - 1
    im = Image.new("RGBA", (max(16, wide + 2), 20), (0, 0, 0, 0))
    x = (im.width - wide) // 2
    for t in things:
        im.alpha_composite(t, (x, 16 - t.height))
        x += t.width + 1
    d = ImageDraw.Draw(im)
    d.rectangle((1, 15, im.width - 2, 17), fill=SHELF, outline=INK)
    d.line((3, 18, 3, 19), fill=INK)
    d.line((im.width - 4, 18, im.width - 4, 19), fill=INK)
    return im


def diploma() -> Image.Image:
    """A sheet with lines of writing and a green seal: the diploma of a trial, drawn at the size of a Wayfarer's mark."""
    im = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((3, 2, 20, 21), fill=PAPER, outline=INK)
    d.line((4, 20, 19, 20), fill=PAPER_DARK)
    d.line((6, 5, 17, 5), fill=INK)
    for y in (8, 10, 12):
        d.line((6, y, 17, y), fill=PAPER_DARK)
    d.ellipse((12, 13, 18, 19), fill=GREEN, outline=GREEN_DARK)
    d.point((14, 15), fill=PAPER)
    d.line((6, 16, 9, 16), fill=INK)
    return im


if __name__ == "__main__":
    cup().save(OBJECTS / "copa.png")
    shelved().save(OBJECTS / "copa_balda.png")
    match_trophy().save(OBJECTS / "trofeo.png")
    racket().save(OBJECTS / "raqueta.png")
    shelf_with([match_trophy(), racket()]).save(OBJECTS / "partido_balda.png")
    shelf_with([cup(), match_trophy(), racket()]).save(OBJECTS / "todo_balda.png")
    diploma().save(OBJECTS.parent / "stamps" / "diploma.png")
    print("drawn")
