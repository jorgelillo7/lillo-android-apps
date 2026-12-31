#!/usr/bin/env python3
"""Draws the ruler deck's two small textures into assets/desk/: digits.png, 0 to 9 in ten equal cells
(Fredoka, from lillo_core, OFL), and grain.png, wood grain that tiles both ways. Both are greys: the
colours come from the palette (view/ruler.gdshader).

Usage (repo root): .venv/bin/python engine/summandos/tools/generate_deck.py
"""

import math
import os
import random

from PIL import Image, ImageDraw, ImageFilter, ImageFont

GAME = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(GAME, "assets", "desk")
FONT = os.path.join(GAME, "addons", "lillo_core", "fonts", "Fredoka.ttf")
CELL = (64, 96)
GRAIN = 256


def digits() -> Image.Image:
    sheet = Image.new("L", (CELL[0] * 10, CELL[1]), 0)
    font = ImageFont.truetype(FONT, 100)
    font.set_variation_by_axes([600] + [100] * (len(font.get_variation_axes()) - 1))
    draw = ImageDraw.Draw(sheet)
    for n in range(10):
        draw.text((CELL[0] * (n + 0.5), CELL[1] / 2), str(n), font=font, fill=255, anchor="mm")
    return sheet


def grain() -> Image.Image:
    """Long fibres along v that waver a little, over broad soft bands."""
    chance = random.Random(4)
    waves = [(chance.randint(1, 3), chance.uniform(0, math.tau), chance.uniform(1, 5)) for _ in range(3)]
    fibres = [(k, chance.uniform(0, math.tau), 1.0 / k ** 0.55) for k in (2, 3, 5, 7, 11, 17, 23, 31, 41)]
    total = sum(f[2] for f in fibres)
    image = Image.new("L", (GRAIN, GRAIN))
    for y in range(GRAIN):
        bend = sum(math.sin(math.tau * k * y / GRAIN + phase) * reach for k, phase, reach in waves)
        for x in range(GRAIN):
            across = math.tau * (x + bend) / GRAIN
            value = sum(math.sin(k * across + phase) * weight for k, phase, weight in fibres) / total
            image.putpixel((x, y), int(128 + 170 * max(-0.7, min(0.7, value))))
    return image.filter(ImageFilter.GaussianBlur(0.6))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    digits().save(os.path.join(OUT, "digits.png"), optimize=True)
    grain().save(os.path.join(OUT, "grain.png"), optimize=True)
