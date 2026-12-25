"""Draws what the Wayfarers' places and stamps need: the Roman well, the rain pond and the three way stamps.

Run from the repo root: python3 engine/lillomon/tools/generate_wayfarers.py
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

ASSETS = Path(__file__).resolve().parent.parent / "assets"
INK = (44, 40, 62, 255)
STONE, STONE_LIT, STONE_DARK = (168, 160, 148, 255), (206, 200, 186, 255), (118, 110, 104, 255)
DEEP, DEEP_LIT = (18, 22, 44, 255), (40, 60, 98, 255)
NIGHT, NIGHT_LIT, STAR = (28, 30, 72, 255), (58, 62, 120, 255), (250, 246, 214, 255)
MUD, SAND, SAND_LIT, SAND_DARK = (120, 104, 84, 255), (214, 190, 140, 255), (236, 218, 172, 255), (170, 142, 100, 255)
STAMP_INK = (52, 78, 138, 255)
SNAKE, SNAKE_LIT, SNAKE_DARK, SNAKE_INK, RAIL = (234, 183, 92, 255), (249, 226, 166, 255), (199, 135, 68, 255), (0, 0, 66, 255), (38, 46, 70, 255)


def well() -> Image.Image:
    """A round rim of worn stone blocks, seen a little from above, with black water far down."""
    im = Image.new("RGBA", (32, 34), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((2, 14, 29, 33), fill=STONE_DARK, outline=INK)
    d.rectangle((2, 14, 29, 24), fill=STONE_DARK)
    d.line((2, 14, 2, 24), fill=INK)
    d.line((29, 14, 29, 24), fill=INK)
    for x in (9, 16, 23):
        d.line((x, 19, x, 31), fill=INK)
    d.line((3, 25, 28, 25), fill=STONE)
    d.ellipse((2, 4, 29, 23), fill=STONE, outline=INK)
    d.arc((4, 5, 27, 20), 180, 320, fill=STONE_LIT)
    d.ellipse((7, 8, 24, 19), fill=DEEP, outline=INK)
    d.arc((9, 12, 22, 19), 20, 160, fill=DEEP_LIT)
    for x, y in ((5, 9), (15, 5), (26, 10), (12, 21), (22, 20)):
        d.point((x, y), fill=INK)
    return im


def pond() -> Image.Image:
    """A rain pond with the night sky in it, and beside it a low mound of sand."""
    im = Image.new("RGBA", (32, 30), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((0, 12, 27, 29), fill=MUD, outline=INK)
    d.ellipse((2, 14, 25, 27), fill=NIGHT, outline=INK)
    d.arc((4, 15, 23, 26), 200, 330, fill=NIGHT_LIT)
    for x, y in ((7, 19), (12, 17), (17, 22), (21, 19), (10, 24), (15, 19)):
        d.point((x, y), fill=STAR)
    d.line((13, 21, 13, 23), fill=STAR)
    d.line((12, 22, 14, 22), fill=STAR)
    d.pieslice((18, 5, 31, 23), 180, 360, fill=SAND, outline=INK)
    d.line((18, 14, 31, 14), fill=INK)
    d.arc((20, 7, 29, 19), 200, 290, fill=SAND_LIT)
    d.line((25, 11, 28, 12), fill=SAND_DARK)
    d.line((22, 12, 24, 12), fill=SAND_DARK)
    return im


def body() -> Image.Image:
    """The snake's body lying along a track, eight tiles long at twice its size: ochre, the two rails and their rungs on its
    back, its left end the thicker one and its right end the tip of the tail."""
    long, tall = 128, 16
    im = Image.new("RGBA", (long, tall), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for x in range(long):
        half = 6 if x < 70 else max(1, round(6 * (long - 1 - x) / (long - 71)))
        wave = round(1.2 * math.sin(x / 9.0))
        top, low = 8 - half + wave, 8 + half - 1 + wave
        d.line((x, top, x, low), fill=SNAKE)
        d.point((x, top), fill=SNAKE_INK)
        d.point((x, low), fill=SNAKE_INK)
        if half > 2:
            d.point((x, low - 1), fill=SNAKE_DARK)
            d.point((x, top + 1), fill=SNAKE_LIT)
        if half > 3:
            d.point((x, top + 3), fill=RAIL)
            d.point((x, low - 3), fill=RAIL)
            if x % 5 == 0:
                d.line((x, top + 3, x, low - 3), fill=RAIL)
    d.point((long - 1, 8), fill=SNAKE_INK)
    return im


def risen() -> Image.Image:
    """The snake's front picture without the tip of its tail, for the scene where its body goes on along the track."""
    im = Image.open(ASSETS / "creatures" / "travesierpe.png").convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            if (y >= 42 and x >= 49) or (y >= 50 and x >= 47) or (y >= 55 and x >= 43) or (y >= 57 and x >= 40) or y >= 59:
                px[x, y] = (0, 0, 0, 0)
    return im


def stamp(mark) -> Image.Image:
    """A small round ink stamp with `mark` drawn in its middle, on a 24-pixel grid shown at twice the size."""
    im = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((1, 1, 22, 22), outline=STAMP_INK)
    d.ellipse((3, 3, 20, 20), outline=STAMP_INK)
    mark(d)
    return im.resize((48, 48), Image.NEAREST)


def rung(d: ImageDraw.ImageDraw) -> None:
    for x in (9, 14):
        d.line((x, 6, x, 17), fill=STAMP_INK)
    for y in (8, 11, 14):
        d.line((7, y, 16, y), fill=STAMP_INK)


def drop(d: ImageDraw.ImageDraw) -> None:
    d.polygon([(12, 6), (16, 13), (15, 16), (12, 17), (9, 16), (8, 13)], outline=STAMP_INK)
    d.point((11, 14), fill=STAMP_INK)


def star(d: ImageDraw.ImageDraw) -> None:
    points = []
    for i in range(10):
        reach = 6.0 if i % 2 == 0 else 2.6
        turn = -math.pi / 2 + i * math.pi / 5
        points.append((12 + reach * math.cos(turn), 12 + reach * math.sin(turn)))
    d.polygon(points, outline=STAMP_INK)


if __name__ == "__main__":
    well().save(ASSETS / "objects" / "pozo_romano.png")
    pond().save(ASSETS / "objects" / "charca.png")
    body().save(ASSETS / "objects" / "via_viva.png")
    risen().save(ASSETS / "objects" / "travesierpe_alza.png")
    for name, mark in (("travesierpe", rung), ("mayriton", drop), ("cantanoche", star)):
        stamp(mark).save(ASSETS / "stamps" / f"paso_{name}.png")
    print("drawn")
