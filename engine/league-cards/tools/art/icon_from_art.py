#!/usr/bin/env python3
"""Builds El Gran Llorón's icons from the drawn icon art (assets/art/icon.png, made by
tools/art/portraits.py): the crying footballer hugging the crying cup, on the night pitch with a
gold glow behind him.

Outputs (engine/league-cards/), the same files tools/generate_icon.py writes:
  assets/icons/main_192.png                                          legacy launcher icon
  assets/icons/adaptive_{foreground,background,monochrome}_432.png   adaptive icon layers
  store/play-icon-512.png                                            Play Store icon

The art sits inside the adaptive safe zone (a circle of radius 33 in the 108 viewport). The
monochrome layer is the art's silhouette with its dark outlines cut out, so the system's tint
still shows the face and the cup.

Usage (repo root): .venv/bin/python engine/league-cards/tools/art/icon_from_art.py
"""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

GAME = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(GAME.parents[1] / "scripts"))
from icon_lib import LEGACY_CROP, STORE_CROP  # noqa: E402

ART = GAME / "assets/art/icon.png"
LAYER = 432
# Colours from game/palette.gd: the pitch at night and the gold.
BG_TOP, BG_BOTTOM = (0x38, 0x89, 0x3F), (0x1B, 0x4A, 0x22)
GLOW = (0xFF, 0xC8, 0x3D)
# How much of the 108 viewport the art spans: the safe zone is 66, the art may spill a little.
ART_SPAN = 68


def background(size: int) -> Image.Image:
    """The pitch at night, lighter at the top, with a soft gold glow in the middle."""
    image = Image.new("RGB", (size, size))
    draw = ImageDraw.Draw(image)
    for y in range(size):
        t = y / (size - 1)
        draw.line([(0, y), (size, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(BG_TOP, BG_BOTTOM)))
    glow = Image.new("L", (size, size), 0)
    ImageDraw.Draw(glow).ellipse([size * 0.2, size * 0.2, size * 0.8, size * 0.8], fill=150)
    glow = glow.filter(ImageFilter.GaussianBlur(size * 0.09))
    image.paste(Image.new("RGB", (size, size), GLOW), (0, 0), glow)
    return image


def foreground(size: int) -> Image.Image:
    """The art centred in a transparent square, ART_SPAN of the 108 viewport wide."""
    art = Image.open(ART).convert("RGBA")
    box = art.getchannel("A").getbbox()
    art = art.crop(box)
    span = int(size * ART_SPAN / 108)
    art.thumbnail((span, span), Image.Resampling.LANCZOS)
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    layer.paste(art, ((size - art.width) // 2, (size - art.height) // 2), art)
    return layer


def monochrome(size: int) -> Image.Image:
    """The art's silhouette in white, its dark outlines cut out."""
    art = foreground(size)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    src = art.load()
    dst = out.load()
    for y in range(size):
        for x in range(size):
            r, g, b, a = src[x, y]
            if a > 40 and (r * 299 + g * 587 + b * 114) / 1000 > 70:
                dst[x, y] = (255, 255, 255, 255)
    return out


def full(size: int, crop: tuple[int, int]) -> Image.Image:
    """Background and foreground together, showing the viewport from crop[0] to crop[1]."""
    whole = background(LAYER)
    front = foreground(LAYER)
    whole.paste(front, (0, 0), front)
    a, b = (int(v * LAYER / 108) for v in crop)
    return whole.crop((a, a, b, b)).resize((size, size), Image.Resampling.LANCZOS)


def main() -> int:
    icons = GAME / "assets/icons"
    icons.mkdir(parents=True, exist_ok=True)
    full(192, LEGACY_CROP).save(icons / "main_192.png", optimize=True)
    foreground(LAYER).save(icons / "adaptive_foreground_432.png", optimize=True)
    background(LAYER).save(icons / "adaptive_background_432.png", optimize=True)
    monochrome(LAYER).save(icons / "adaptive_monochrome_432.png", optimize=True)
    full(512, STORE_CROP).save(GAME / "store/play-icon-512.png", optimize=True)
    print("icons written")
    return 0


if __name__ == "__main__":
    sys.exit(main())
