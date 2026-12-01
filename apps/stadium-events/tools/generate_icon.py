"""Generates the launcher and store icons of Busy around the stadium? from the drawn icon art (tools/art/icon.png,
made by tools/art/illustrations.py): a ringing amber bell with a stadium floodlight behind it, on
the house's dark-blue gradient: something on at the stadium, told in time. No club colours or crest.

Outputs: see scripts/icon_lib.py (write_raster_icon): adaptive layers as PNGs, gradient background,
legacy mipmaps, store/play-icon-512.png. The script fails if the art leaves the adaptive safe zone.

Usage (repo root): .venv/bin/python apps/stadium-events/tools/generate_icon.py [--preview OUT.png]
"""
import argparse
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from icon_lib import LAYER, outside_safe_zone, place, with_shadow, write_raster_icon  # noqa: E402

ART = ROOT / "tools/art/icon.png"
TOP, BOTTOM = "#2A5682", "#13263A"
ART_BOX, ART_CENTRE = 54.0, (54.0, 54.0)


def monochrome() -> Image.Image:
    """Bell and floodlight as a flat glyph for the themed icon; the glossy art thresholds to a blob."""
    k = LAYER / 108
    out = Image.new("RGBA", (LAYER, LAYER), (255, 255, 255, 0))
    draw = ImageDraw.Draw(out)
    white, clear = (255, 255, 255, 255), (255, 255, 255, 0)
    # Floodlight: a pole and a panel of lamps, up and to the right.
    draw.rectangle([70.5 * k, 40 * k, 73.5 * k, 62 * k], fill=white)
    draw.rounded_rectangle([61 * k, 28 * k, 82 * k, 43 * k], radius=2.5 * k, fill=white)
    for row in range(2):
        for col in range(4):
            x, y = 65 * k + col * 4.5 * k, 32 * k + row * 5 * k
            draw.ellipse([x - 1.4 * k, y - 1.4 * k, x + 1.4 * k, y + 1.4 * k], fill=clear)
    # Bell: a knob, a dome flaring to a rim, a clapper.
    draw.ellipse([46.5 * k, 32 * k, 51.5 * k, 37 * k], fill=white)
    draw.ellipse([38 * k, 35 * k, 60 * k, 60 * k], fill=white)
    draw.polygon([(38 * k, 50 * k), (60 * k, 50 * k), (66 * k, 70 * k), (32 * k, 70 * k)], fill=white)
    draw.rounded_rectangle([30 * k, 67 * k, 68 * k, 73 * k], radius=3 * k, fill=white)
    draw.ellipse([45 * k, 72 * k, 53 * k, 80 * k], fill=white)
    return out


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--preview", type=Path, help="also write the icon preview board here")
    args = parser.parse_args()
    art = place(Image.open(ART).convert("RGBA"), ART_BOX, ART_CENTRE)
    if outside_safe_zone(art) > 0.003:
        sys.exit("The art leaves the adaptive safe zone: shrink ART_BOX.")
    write_raster_icon(ROOT, TOP, BOTTOM, with_shadow(art, (4, 12, 24)), monochrome(), diagonal=True,
                      preview=args.preview, webp=True)


if __name__ == "__main__":
    main()
