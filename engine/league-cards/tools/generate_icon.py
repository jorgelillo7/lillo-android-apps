"""Generates El Gran Llorón's icons: the crying cup from the royal box, a gold trophy with a sad
face and a big tear, on the pitch at night.

Drawn with the apps' shared scripts/icon_lib.py. Outputs (engine/league-cards/):
  assets/icons/main_192.png                       legacy launcher icon (Godot's main_192x192)
  assets/icons/adaptive_{foreground,background,monochrome}_432.png   adaptive icon layers
  store/play-icon-512.png                  Play Store icon

Usage (repo root): .venv/bin/python engine/league-cards/tools/generate_icon.py
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from icon_lib import LEGACY_CROP, STORE_CROP, canvas  # noqa: E402

# Colours from game/palette.gd: the pitch at night, gold, the deck's tear blue, ink.
BG_TOP, BG_BOTTOM = "#38893F", "#1B4A22"
GOLD, GOLD_DARK, GOLD_LIGHT = "#FFC83D", "#C98F12", "#FFE38A"
TEAR, TEAR_LIGHT = "#53BDEB", "#BDEBFF"
INK = "#1B1630"


def shapes():
    """(kind, data, colour) in drawing order, inside the adaptive safe zone (radius 33)."""
    return [
        # Handles behind the bowl.
        ("ring", (27, 30, 43, 48, 3.2), GOLD_DARK),
        ("ring", (65, 30, 81, 48, 3.2), GOLD_DARK),
        # The bowl: a cup narrowing to the stem.
        ("poly", [(35, 26), (73, 26), (71, 44), (64, 55), (44, 55), (37, 44)], GOLD),
        ("poly", [(35, 26), (73, 26), (72.6, 30), (35.4, 30)], GOLD_LIGHT),
        ("poly", [(66, 30), (72.6, 30), (71, 44), (64, 55), (60, 55), (66, 44)], GOLD_DARK),
        # Stem and base.
        ("rect", (50, 55, 58, 66), GOLD_DARK),
        ("round", (43, 65, 65, 71, 2), GOLD),
        ("round", (39, 71, 69, 78, 2.5), GOLD_DARK),
        # The sad face: brows up in the middle, closed weeping eyes, a wobbly mouth.
        ("line", [(42, 34), (49, 31.5)], INK, 2.0),
        ("line", [(59, 31.5), (66, 34)], INK, 2.0),
        ("arc", (42, 35.5, 50, 41.5), INK, 2.0),
        ("arc", (58, 35.5, 66, 41.5), INK, 2.0),
        ("frown", (49, 45, 59, 51), INK, 2.0),
        # The tear, big, falling from the right eye.
        ("tear", (64, 42, 75, 61), TEAR),
        ("ellipse", (67.2, 52.5, 69.8, 56), TEAR_LIGHT),
    ]


def paint(img, P, colour_of=lambda c: c):
    d = ImageDraw.Draw(img)
    scale = P(1, 0)[0] - P(0, 0)[0]
    for item in shapes():
        kind, data, colour = item[0], item[1], colour_of(item[2])
        if colour == (0, 0, 0, 0):
            continue
        if kind == "poly":
            d.polygon([P(x, y) for x, y in data], fill=colour)
        elif kind == "rect":
            d.rectangle([*P(data[0], data[1]), *P(data[2], data[3])], fill=colour)
        elif kind == "round":
            d.rounded_rectangle([*P(data[0], data[1]), *P(data[2], data[3])], radius=data[4] * scale, fill=colour)
        elif kind == "ellipse":
            d.ellipse([*P(data[0], data[1]), *P(data[2], data[3])], fill=colour)
        elif kind == "ring":
            d.ellipse([*P(data[0], data[1]), *P(data[2], data[3])], outline=colour, width=int(data[4] * scale))
        elif kind == "line":
            d.line([P(x, y) for x, y in data], fill=colour, width=int(item[3] * scale))
        elif kind == "arc":
            d.arc([*P(data[0], data[1]), *P(data[2], data[3])], 20, 160, fill=colour, width=int(item[3] * scale))
        elif kind == "frown":
            d.arc([*P(data[0], data[1]), *P(data[2], data[3] + 4)], 200, 340, fill=colour, width=int(item[3] * scale))
        elif kind == "tear":
            x0, y0, x1, y1 = data
            cx, r = (x0 + x1) / 2, (x1 - x0) / 2
            d.ellipse([*P(x0, y1 - 2 * r), *P(x1, y1)], fill=colour)
            d.polygon([P(cx, y0), P(x0 + 0.3, y1 - r), P(x1 - 0.3, y1 - r)], fill=colour)


def monochrome(colour):
    """White cup; the face and the tear are cut out so it still reads in one colour."""
    if colour in (INK, TEAR, TEAR_LIGHT, GOLD_LIGHT):
        return (0, 0, 0, 0)
    return "#FFFFFF"


def layer(size, crop, colour_of=lambda c: c):
    """A transparent layer with the shapes, supersampled."""
    s = size * 4
    lo, hi = crop
    k = s / (hi - lo)
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    paint(img, lambda x, y: ((x - lo) * k, (y - lo) * k), colour_of)
    return img.resize((size, size), Image.LANCZOS)


def full(size, crop):
    img, P, _ = canvas(size, crop, BG_TOP, BG_BOTTOM)
    paint(img, P)
    return img.resize((size, size), Image.LANCZOS)


if __name__ == "__main__":
    icons = ROOT / "assets/icons"
    icons.mkdir(parents=True, exist_ok=True)
    (ROOT / "store").mkdir(exist_ok=True)
    legacy = full(192, LEGACY_CROP).convert("RGBA")
    mask = Image.new("L", (768, 768), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, 767, 767], radius=154, fill=255)
    legacy.putalpha(mask.resize((192, 192), Image.LANCZOS))
    legacy.save(icons / "main_192.png", optimize=True)
    layer(432, (0, 108)).save(icons / "adaptive_foreground_432.png", optimize=True)
    canvas(432, (0, 108), BG_TOP, BG_BOTTOM)[0].resize((432, 432), Image.LANCZOS).save(
        icons / "adaptive_background_432.png", optimize=True)
    layer(432, (0, 108), monochrome).save(icons / "adaptive_monochrome_432.png", optimize=True)
    full(512, STORE_CROP).save(ROOT / "store/play-icon-512.png", optimize=True)
    print("Icons generated.")
