#!/usr/bin/env python3
"""Draws the footballers' kit on Kenney's skater skin (assets/players/skaterMaleA.png, CC0).

Writes assets/players/kit.png (the skin with the kit in light grey, shaded) and kit_mask.png (red
shirt, green shorts, blue socks), which view/kit.gdshader colours per team, look_mask.png (red
skin, green hair), which lets the crowd vary them, and ball.png (a classic 32-panel football,
latitude-longitude for a SphereMesh). Regions are the
model's UV layout: head top left, torso in the middle of the lower half, an arm on each side of
it (shoulder next to the torso), legs bottom right (hip at the top), boots right of the head.

Usage: .venv/bin/python engine/league-cards/tools/generate_kit.py
"""
from pathlib import Path

import math

from PIL import Image, ImageDraw

HAIR = (77, 22, 14)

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

    _ball().save(HERE / "ball.png", optimize=True)
    _look_mask(skin, mask).save(HERE / "look_mask.png", optimize=True)

    skin.save(HERE / "kit.png", optimize=True)
    mask.save(HERE / "kit_mask.png", optimize=True)


def _look_mask(skin: Image.Image, kit_mask: Image.Image) -> Image.Image:
    """Red where the skin shows (face, neck, hands, knees), green on the hair, off the kit."""
    out = Image.new("RGB", skin.size, (0, 0, 0))
    src, kit, dst = skin.load(), kit_mask.load(), out.load()
    for y in range(skin.height):
        for x in range(skin.width):
            if kit[x, y] != (0, 0, 0):
                continue
            r, g, b = src[x, y]
            if abs(r - HAIR[0]) < 12 and abs(g - HAIR[1]) < 12 and abs(b - HAIR[2]) < 12:
                dst[x, y] = (0, 255, 0)
            elif r > 225 and 110 < g < 175 and 80 < b < 140:
                dst[x, y] = (255, 0, 0)
    return out


def _ball(width: int = 1024) -> Image.Image:
    """A truncated icosahedron drawn per texel: black pentagons round the 12 icosahedron vertices,
    white hexagons round the 20 face centres, a dark seam where two panels meet."""
    t = (1 + 5 ** 0.5) / 2
    ico = [(0, s1, s2 * t) for s1 in (1, -1) for s2 in (1, -1)]
    ico += [(s1, s2 * t, 0) for s1 in (1, -1) for s2 in (1, -1)]
    ico += [(s2 * t, 0, s1) for s1 in (1, -1) for s2 in (1, -1)]
    ico = [_unit(v) for v in ico]
    faces = []
    for i in range(12):
        for j in range(i + 1, 12):
            for k in range(j + 1, 12):
                if min(_dot(ico[i], ico[j]), _dot(ico[j], ico[k]), _dot(ico[i], ico[k])) > 0.4:
                    faces.append(_unit(tuple(ico[i][n] + ico[j][n] + ico[k][n] for n in range(3))))
    centres = [(c, True) for c in ico] + [(c, False) for c in faces]
    height = width // 2
    img = Image.new("RGB", (width, height))
    px = img.load()
    for y in range(height):
        theta = (y + 0.5) / height * math.pi
        for x in range(width):
            phi = (x + 0.5) / width * 2 * math.pi
            d = (math.sin(theta) * math.sin(phi), math.cos(theta), math.sin(theta) * math.cos(phi))
            best, second, dark = -2.0, -2.0, False
            for c, pent in centres:
                k = _dot(d, c)
                if k > best:
                    best, second, dark = k, best, pent
                elif k > second:
                    second = k
            if best - second < 0.012:
                px[x, y] = (70, 70, 78)
            elif dark:
                px[x, y] = (28, 28, 34)
            else:
                px[x, y] = (250, 250, 252)
    return img


def _unit(v: tuple) -> tuple:
    n = math.sqrt(sum(c * c for c in v))
    return tuple(c / n for c in v)


def _dot(a: tuple, b: tuple) -> float:
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


if __name__ == "__main__":
    main()
