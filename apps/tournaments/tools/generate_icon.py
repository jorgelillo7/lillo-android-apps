"""Generates the launcher and store icons of Last one standing? from the drawn icon art (tools/art/icon.png,
made by tools/art/illustrations.py): a gleaming golden trophy with a star, on a blue-into-navy
gradient (the app's in-progress blue).

Outputs: see scripts/icon_lib.py (write_raster_icon): adaptive layers as PNGs, gradient background,
legacy mipmaps, store/play-icon-512.png. The script fails if the art leaves the adaptive safe zone.

Usage (repo root): .venv/bin/python apps/tournaments/tools/generate_icon.py [--preview OUT.png]
"""
import argparse
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from icon_lib import outside_safe_zone, place, silhouette, with_shadow, write_raster_icon  # noqa: E402

ART = ROOT / "tools/art/icon.png"
TOP, BOTTOM = "#3346E0", "#141B52"
ART_BOX, ART_CENTRE = 62.0, (54.0, 54.0)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--preview", type=Path, help="also write the icon preview board here")
    args = parser.parse_args()
    art = place(Image.open(ART).convert("RGBA"), ART_BOX, ART_CENTRE)
    if outside_safe_zone(art) > 0.003:
        sys.exit("The art leaves the adaptive safe zone: shrink ART_BOX.")
    write_raster_icon(ROOT, TOP, BOTTOM, with_shadow(art, (6, 10, 40)), silhouette(art, 0), diagonal=True,
                      preview=args.preview, webp=True)


if __name__ == "__main__":
    main()
