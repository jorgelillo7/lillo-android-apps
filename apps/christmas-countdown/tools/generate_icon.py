"""Generates the launcher and store icons of Is it Christmas yet? from the drawn icon art
(tools/art/icon.png, made by tools/art/illustrations.py): a red Christmas bauble with a clock face,
on a pine-green gradient.

Outputs: see scripts/icon_lib.py (write_raster_icon): adaptive layers as PNGs, gradient background,
legacy mipmaps, store/play-icon-512.png. The script fails if the art leaves the adaptive safe zone.

Usage (repo root): .venv/bin/python apps/christmas-countdown/tools/generate_icon.py [--preview OUT.png]
"""
import argparse
import sys
from pathlib import Path

import math

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from icon_lib import LAYER, outside_safe_zone, place, with_shadow, write_raster_icon  # noqa: E402

ART = ROOT / "tools/art/icon.png"
TOP, BOTTOM = "#2A9D5C", "#0E4A2C"
ART_BOX, ART_CENTRE = 64.0, (54.0, 54.0)


def monochrome() -> Image.Image:
    """The bauble-clock as a flat glyph for the themed icon: loop, cap, a ring round the face, the
    hour marks and the hands at five to midnight. Drawn rather than traced: the art thresholds to a blob."""
    k = LAYER / 108
    out = Image.new("RGBA", (LAYER, LAYER), (255, 255, 255, 0))
    draw = ImageDraw.Draw(out)
    white, clear = (255, 255, 255, 255), (255, 255, 255, 0)
    cx, cy = 54 * k, 60 * k
    draw.ellipse([49 * k, 22 * k, 59 * k, 32 * k], outline=white, width=int(2.2 * k))
    draw.rounded_rectangle([46 * k, 29 * k, 62 * k, 37 * k], radius=2 * k, fill=white)
    draw.ellipse([cx - 24 * k, cy - 24 * k, cx + 24 * k, cy + 24 * k], fill=white)
    draw.ellipse([cx - 18 * k, cy - 18 * k, cx + 18 * k, cy + 18 * k], fill=clear)
    for hour in range(12):
        a = math.radians(hour * 30)
        x, y = cx + math.sin(a) * 14.5 * k, cy - math.cos(a) * 14.5 * k
        draw.ellipse([x - 1.3 * k, y - 1.3 * k, x + 1.3 * k, y + 1.3 * k], fill=white)
    # Minute hand at 11:55 (-30°), hour hand just short of 12 (-15°): length and width in viewport units.
    for degrees, length, width in ((-30, 11, 2.6), (-15, 8, 3.2)):
        a = math.radians(degrees)
        draw.line([(cx, cy), (cx + math.sin(a) * length * k, cy - math.cos(a) * length * k)],
                  fill=white, width=int(width * k))
    draw.ellipse([cx - 2.6 * k, cy - 2.6 * k, cx + 2.6 * k, cy + 2.6 * k], fill=white)
    return out


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--preview", type=Path, help="also write the icon preview board here")
    args = parser.parse_args()
    art = place(Image.open(ART).convert("RGBA"), ART_BOX, ART_CENTRE)
    if outside_safe_zone(art) > 0.003:
        sys.exit("The art leaves the adaptive safe zone: shrink ART_BOX.")
    write_raster_icon(ROOT, TOP, BOTTOM, with_shadow(art, (6, 30, 16)), monochrome(), diagonal=True,
                      preview=args.preview, webp=True)


if __name__ == "__main__":
    main()
