#!/usr/bin/env python3
"""Draws the footballers' kit on Kenney's skater skin (assets/players/skaterMaleA.png, CC0).

Writes assets/players/kit.png (the skin with the kit in light grey, shaded) and kit_mask.png (red
shirt, green shorts, blue socks), which view/kit.gdshader colours per team, and ball.png (a white
football with black patches, wrapped round a sphere). Regions are the
model's UV layout: head top left, torso in the middle of the lower half, an arm on each side of
it (shoulder next to the torso), legs bottom right (hip at the top), boots right of the head.

Usage: .venv/bin/python engine/league-cards/tools/generate_kit.py
"""
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent.parent / "assets" / "players"
KIT = (232, 232, 232)
KIT_SHADE = (200, 200, 200)
SKIN = (245, 150, 118)
BOOT = (34, 34, 38)
STRIPE = (240, 240, 240)

TORSO = (150, 490, 490, 1024)
SLEEVES = [(95, 640, 155, 840), (485, 640, 545, 840)]
FOREARMS = [(10, 640, 95, 840), (545, 640, 615, 840)]
LEGS = (611, 764, 1024, 1024)
SHORTS = (611, 764, 1024, 880)
KNEES = (611, 880, 1024, 935)
SOCKS = (611, 935, 1024, 1024)
BOOTS = (640, 135, 824, 524)


def main() -> None:
    skin = Image.open(HERE / "skaterMaleA.png").convert("RGB")
    mask = Image.new("RGB", skin.size, (0, 0, 0))
    draw = ImageDraw.Draw(skin)
    paint = ImageDraw.Draw(mask)

    draw.rectangle(TORSO, fill=KIT)
    for x in range(TORSO[0], TORSO[2], 34):
        draw.line((x, TORSO[1], x, TORSO[3]), fill=KIT_SHADE, width=2)
    draw.rectangle((TORSO[0], TORSO[3] - 26, TORSO[2], TORSO[3]), fill=KIT_SHADE)
    collar = (TORSO[0] + TORSO[2]) // 2
    draw.polygon([(collar - 55, TORSO[1]), (collar + 55, TORSO[1]), (collar, TORSO[1] + 70)], fill=STRIPE)
    paint.rectangle(TORSO, fill=(255, 0, 0))
    paint.polygon([(collar - 55, TORSO[1]), (collar + 55, TORSO[1]), (collar, TORSO[1] + 70)], fill=(0, 0, 0))

    for box in SLEEVES:
        draw.rectangle(box, fill=KIT)
        paint.rectangle(box, fill=(255, 0, 0))
    for box in FOREARMS:
        draw.rectangle(box, fill=SKIN)

    draw.rectangle(SHORTS, fill=KIT_SHADE)
    paint.rectangle(SHORTS, fill=(0, 255, 0))
    draw.rectangle(KNEES, fill=SKIN)
    draw.rectangle(SOCKS, fill=KIT)
    draw.line((LEGS[0], SOCKS[1] + 14, LEGS[2], SOCKS[1] + 14), fill=KIT_SHADE, width=8)
    paint.rectangle(SOCKS, fill=(0, 0, 255))

    draw.rectangle(BOOTS, fill=BOOT)
    for y in range(BOOTS[1] + 60, BOOTS[3], 190):
        draw.line((BOOTS[0] + 20, y, BOOTS[2] - 20, y + 40), fill=STRIPE, width=12)

    ball = Image.new("RGB", (256, 128), (245, 245, 245))
    spots = ImageDraw.Draw(ball)
    for row, y in enumerate((18, 64, 110)):
        for k in range(5 if row != 1 else 6):
            x = (k + (0.5 if row == 1 else 0.0)) * (256 / (5 if row != 1 else 6))
            r = 13 if row == 1 else 10
            spots.regular_polygon((x, y, r), 5, fill=(30, 30, 34))
    ball.save(HERE / "ball.png", optimize=True)

    skin.save(HERE / "kit.png", optimize=True)
    mask.save(HERE / "kit_mask.png", optimize=True)


if __name__ == "__main__":
    main()
