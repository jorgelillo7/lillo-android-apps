"""Draws the picture behind a fight on a padel court at dusk: sky, glass back wall, blue floor.

Run from the repo root: python3 engine/lillomon/tools/generate_court.py
"""
import random
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "assets" / "battle" / "pista.png"
SIZE = (420, 560)
# Where the wall's mesh, its glass and the floor begin, from the top.
MESH, GLASS, FLOOR = 196, 236, 322
POST_EVERY = 42
# Where the roofs and poplars beyond the glass stand.
HILLS = 300
SKY = [(52, 44, 110), (84, 58, 132), (130, 72, 140), (186, 92, 132), (232, 124, 110), (248, 168, 96), (252, 206, 120)]
CLOUD = [(250, 190, 130), (226, 130, 128), (150, 86, 140)]
INK = (26, 28, 58)
FAR = (58, 46, 96)
STEEL, STEEL_LIT = (70, 84, 112), (150, 168, 190)
GLASS_TINT, GLASS_SHINE = (104, 150, 196), (190, 222, 240)
COURT, COURT_DARK, COURT_LIGHT = (44, 110, 190), (36, 92, 168), (60, 130, 206)
LINE = (236, 242, 248)
LAMP, GLOW = (255, 246, 200), (255, 222, 140)


def dither(draw: ImageDraw.ImageDraw, y: int, a: tuple, b: tuple, share: float) -> None:
    """One row of the sky: colour a with b checkered in for `share` of the pixels."""
    for x in range(SIZE[0]):
        mixed = (x + y) % 2 == 0 and share > 0.5 or (x % 4 == 0 and y % 4 == 0 and share > 0.2)
        draw.point((x, y), b if mixed else a)


def sky(draw: ImageDraw.ImageDraw) -> None:
    band = FLOOR
    step = band / (len(SKY) - 1)
    for y in range(band):
        at = min(int(y / step), len(SKY) - 2)
        dither(draw, y, SKY[at], SKY[at + 1], (y - at * step) / step)


def cloud(draw: ImageDraw.ImageDraw, x: int, y: int, wide: int) -> None:
    for row, tone in enumerate(CLOUD):
        for k in range(0, wide, 14):
            high = 7 + (k * 7 + row * 3) % 6 - row * 2
            draw.ellipse((x + k + row * 3, y - high + row * 5, x + k + 22 - row * 3, y + 8 + row * 4), fill=tone)
    draw.rectangle((x + 4, y + 8, x + wide + 6, y + 13), fill=CLOUD[2])


def far(draw: ImageDraw.ImageDraw) -> None:
    rnd = random.Random(7)
    x = -6
    while x < SIZE[0]:
        if rnd.random() < 0.45:
            tall = rnd.randint(26, 44)
            draw.ellipse((x, HILLS - tall, x + 12, FLOOR), fill=FAR)
            x += 13
        else:
            wide, tall = rnd.randint(22, 40), rnd.randint(10, 18)
            draw.rectangle((x, HILLS + 6 - tall, x + wide, FLOOR), fill=FAR)
            draw.polygon([(x - 2, HILLS + 6 - tall), (x + wide // 2, HILLS - 1 - tall), (x + wide + 2, HILLS + 6 - tall)], fill=FAR)
            x += wide + 3


def wall(image: Image.Image, draw: ImageDraw.ImageDraw) -> None:
    for y in range(MESH, GLASS):
        for x in range(SIZE[0]):
            if (x + y) % 4 == 0 or (x - y) % 4 == 0:
                draw.point((x, y), STEEL)
    glass = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    pane = ImageDraw.Draw(glass)
    pane.rectangle((0, GLASS, SIZE[0], FLOOR), fill=GLASS_TINT + (70,))
    for x in range(-40, SIZE[0], POST_EVERY):
        pane.polygon([(x + 14, GLASS), (x + 22, GLASS), (x + 2, FLOOR), (x - 6, FLOOR)], fill=GLASS_SHINE + (110,))
        pane.polygon([(x + 30, GLASS), (x + 33, GLASS), (x + 13, FLOOR), (x + 10, FLOOR)], fill=GLASS_SHINE + (80,))
    image.alpha_composite(glass)
    draw = ImageDraw.Draw(image)
    for x in range(0, SIZE[0] + 1, POST_EVERY):
        draw.rectangle((x - 2, MESH - 4, x + 2, FLOOR), fill=INK)
        draw.line((x - 1, MESH - 3, x - 1, FLOOR - 1), fill=STEEL_LIT)
    for y, high in ((MESH - 4, 3), (GLASS - 2, 4), (FLOOR - 5, 5)):
        draw.rectangle((0, y, SIZE[0], y + high), fill=INK)
        draw.line((0, y + 1, SIZE[0], y + 1), fill=STEEL_LIT)


def lamps(image: Image.Image) -> None:
    glow = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    lit = ImageDraw.Draw(glow)
    for x in range(POST_EVERY * 2, SIZE[0], POST_EVERY * 3):
        for ring, alpha in ((26, 28), (18, 46), (11, 80)):
            lit.ellipse((x - ring, MESH - 46 - ring, x + ring, MESH - 46 + ring), fill=GLOW + (alpha,))
    image.alpha_composite(glow)
    draw = ImageDraw.Draw(image)
    for x in range(POST_EVERY * 2, SIZE[0], POST_EVERY * 3):
        draw.rectangle((x - 1, MESH - 40, x + 1, MESH - 4), fill=INK)
        draw.rectangle((x - 9, MESH - 50, x + 9, MESH - 41), fill=INK)
        draw.rectangle((x - 7, MESH - 48, x + 7, MESH - 43), fill=LAMP)


def floor(draw: ImageDraw.ImageDraw) -> None:
    rnd = random.Random(3)
    draw.rectangle((0, FLOOR, SIZE[0], SIZE[1]), fill=COURT)
    for y in range(FLOOR, SIZE[1], 2):
        for _ in range(60):
            x = rnd.randrange(SIZE[0])
            draw.point((x, y), COURT_DARK if rnd.random() < 0.6 else COURT_LIGHT)
    draw.rectangle((0, FLOOR, SIZE[0], FLOOR + 5), fill=COURT_DARK)
    draw.rectangle((0, FLOOR + 16, SIZE[0], FLOOR + 18), fill=LINE)
    middle = SIZE[0] // 2
    draw.rectangle((middle - 1, FLOOR + 18, middle + 1, FLOOR + 70), fill=LINE)
    draw.rectangle((0, FLOOR + 70, SIZE[0], FLOOR + 73), fill=LINE)


def main() -> None:
    image = Image.new("RGBA", SIZE, INK + (255,))
    draw = ImageDraw.Draw(image)
    sky(draw)
    cloud(draw, 30, 70, 90)
    cloud(draw, 250, 112, 120)
    cloud(draw, 150, 30, 60)
    far(draw)
    lamps(image)
    wall(image, ImageDraw.Draw(image))
    floor(ImageDraw.Draw(image))
    image.convert("RGB").save(OUT)
    print(OUT.name)


if __name__ == "__main__":
    main()
