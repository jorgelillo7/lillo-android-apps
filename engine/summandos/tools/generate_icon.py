"""Generates Summandos' icons: a cheering crossbowman of the squad beside a big golden plus, on the
sunset palette's sky with soft rays.

The subject is the Gemini-drawn store/icon-art.png (tools/art/illustrations.py icon-art, in the key
art's style); this script lays it out on the shared scripts/icon_lib.py canvas. Outputs
(engine/summandos/):
  assets/icons/main_192.png                       legacy launcher icon (Godot's main_192x192)
  assets/icons/adaptive_{foreground,background,monochrome}_432.png   adaptive icon layers
  store/play-icon-512.png                  Play Store icon

Usage (repo root): .venv/bin/python engine/summandos/tools/generate_icon.py
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from icon_lib import LEGACY_CROP, STORE_CROP, canvas  # noqa: E402

# Colours from game/palette.gd ("sunset").
BG_TOP, BG_BOTTOM = "#FF8F6B", "#FFD3A8"
RAYS = (255, 236, 200, 70)
ART = ROOT / "store/icon-art.png"
# Where the subject sits in the 108-unit adaptive viewport: its box's centre and largest side. The
# adaptive mask may cut to a circle of radius 33 round the centre; the subject's body stays inside.
CENTRE = (54.0, 55.5)
SIDE = 70.0
# Monochrome: what is darker than this (outlines, eyes) is cut out, so the figure keeps its lines.
MONO_CUT = 0.3


def subject(px_per_unit: float, lo: float) -> tuple:
    """The subject scaled to `px_per_unit` and where its top-left goes on a canvas starting at `lo`."""
    art = Image.open(ART).convert("RGBA")
    scale = SIDE * px_per_unit / max(art.size)
    art = art.resize((round(art.width * scale), round(art.height * scale)), Image.LANCZOS)
    x = (CENTRE[0] - lo) * px_per_unit - art.width / 2
    y = (CENTRE[1] - lo) * px_per_unit - art.height / 2
    return art, (round(x), round(y))


def rays(img: Image.Image, P, k: float) -> None:
    """Soft sunbeams fanning out from behind the subject."""
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    cx, cy = P(*CENTRE)
    reach = 120 * k
    for i in range(12):
        a = i * math.tau / 12
        w = math.tau / 48
        draw.polygon([(cx, cy), (cx + reach * math.cos(a - w), cy + reach * math.sin(a - w)),
                      (cx + reach * math.cos(a + w), cy + reach * math.sin(a + w))], fill=RAYS)
    layer = layer.filter(ImageFilter.GaussianBlur(2 * k))
    img.paste(layer, (0, 0), layer)


def background(size: int, crop: tuple) -> Image.Image:
    img, P, k = canvas(size, crop, BG_TOP, BG_BOTTOM)
    img = img.convert("RGBA")
    rays(img, P, k)
    return img


def full(size: int, crop: tuple) -> Image.Image:
    """Sky, rays and subject, `crop` of the viewport, supersampled then shrunk to `size`."""
    img = background(size, crop)
    k = img.width / (crop[1] - crop[0])
    art, at = subject(k, crop[0])
    img.alpha_composite(art, at)
    return img.resize((size, size), Image.LANCZOS)


def foreground(size: int) -> Image.Image:
    s = size * 4
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    art, at = subject(s / 108, 0)
    img.alpha_composite(art, at)
    return img.resize((size, size), Image.LANCZOS)


def monochrome(size: int) -> Image.Image:
    """White where the subject is, its dark lines cut out."""
    layer = foreground(size)
    alpha = layer.getchannel("A")
    light = layer.convert("L").point(lambda v: 255 if v > MONO_CUT * 255 else 0)
    mask = Image.composite(alpha, Image.new("L", layer.size, 0), light)
    out = Image.new("RGBA", layer.size, (255, 255, 255, 0))
    out.putalpha(mask)
    return out


if __name__ == "__main__":
    icons = ROOT / "assets/icons"
    icons.mkdir(parents=True, exist_ok=True)
    legacy = full(192, LEGACY_CROP)
    mask = Image.new("L", (768, 768), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, 767, 767], radius=154, fill=255)
    legacy.putalpha(mask.resize((192, 192), Image.LANCZOS))
    legacy.save(icons / "main_192.png", optimize=True)
    foreground(432).save(icons / "adaptive_foreground_432.png", optimize=True)
    background(432, (0, 108)).resize((432, 432), Image.LANCZOS).convert("RGB").save(
        icons / "adaptive_background_432.png", optimize=True)
    monochrome(432).save(icons / "adaptive_monochrome_432.png", optimize=True)
    full(512, STORE_CROP).convert("RGB").save(ROOT / "store/play-icon-512.png", optimize=True)
    print("Icons generated.")
