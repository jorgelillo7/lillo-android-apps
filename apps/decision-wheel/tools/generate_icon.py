"""Generates the launcher and store icons of What next? from the drawn icon art (tools/art/icon.png,
made by tools/art/illustrations.py): a glossy six-colour prize wheel with a golden rim, on the
raspberry-to-grape gradient of the app's hero.

Outputs: see scripts/icon_lib.py (write_raster_icon): adaptive layers as PNGs, gradient background,
legacy mipmaps, store/play-icon-512.png. The script fails if the art leaves the adaptive safe zone.

Usage (repo root): .venv/bin/python apps/decision-wheel/tools/generate_icon.py [--preview OUT.png]
"""
import argparse
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from icon_lib import LAYER, outside_safe_zone, place, with_shadow, write_raster_icon  # noqa: E402

ART = ROOT / "tools/art/icon.png"
TOP, BOTTOM = "#C2185B", "#5E1780"
ART_BOX, ART_CENTRE = 64.0, (54.0, 54.0)


def monochrome() -> Image.Image:
    """The wheel as a flat glyph for the themed icon: a ring, six slices with gaps, a hub, the pointer.
    Drawn rather than traced: the glossy art's tones give a blob when thresholded."""
    k = LAYER / 108
    out = Image.new("RGBA", (LAYER, LAYER), (255, 255, 255, 0))
    draw = ImageDraw.Draw(out)
    cx, cy, r = 54 * k, 56 * k, 27 * k
    white, clear = (255, 255, 255, 255), (255, 255, 255, 0)
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=white)
    draw.ellipse([cx - r + 3 * k, cy - r + 3 * k, cx + r - 3 * k, cy + r - 3 * k], fill=clear)
    inner = r - 5 * k
    for i in range(6):
        start = -90 + i * 60 + 4
        draw.pieslice([cx - inner, cy - inner, cx + inner, cy + inner], start, start + 52, fill=white)
    draw.ellipse([cx - 7 * k, cy - 7 * k, cx + 7 * k, cy + 7 * k], fill=clear)
    draw.ellipse([cx - 4.5 * k, cy - 4.5 * k, cx + 4.5 * k, cy + 4.5 * k], fill=white)
    tip = cy - r + 9 * k
    draw.polygon([(cx, tip + 2 * k), (cx - 8 * k, cy - r - 6 * k), (cx + 8 * k, cy - r - 6 * k)], fill=clear)
    draw.polygon([(cx, tip), (cx - 6 * k, cy - r - 4 * k), (cx + 6 * k, cy - r - 4 * k)], fill=white)
    return out


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--preview", type=Path, help="also write the icon preview board here")
    args = parser.parse_args()
    art = place(Image.open(ART).convert("RGBA"), ART_BOX, ART_CENTRE)
    if outside_safe_zone(art) > 0.003:
        sys.exit("The art leaves the adaptive safe zone: shrink ART_BOX.")
    write_raster_icon(ROOT, TOP, BOTTOM, with_shadow(art, (30, 6, 30)), monochrome(), diagonal=True,
                      preview=args.preview, webp=True)


if __name__ == "__main__":
    main()
