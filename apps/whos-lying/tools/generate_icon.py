"""Generates the launcher and store icons of Who's lying? from the drawn icon art (tools/art/, made by
tools/art/illustrations.py): the masked impostor's head and, clear of it, an orange speech bubble, on
the sunset gradient.

Outputs: see scripts/icon_lib.py (write_raster_icon): adaptive layers as PNGs, gradient background,
legacy mipmaps, store/play-icon-512.png.

Head and bubble are placed apart so the bubble never covers the face, and both stay inside the
adaptive safe zone (a circle of radius 33 in the 108 viewport); the script fails if either breaks
that. The monochrome layer is the art's silhouette with its dark parts (mask, hat band, eyes) cut
out, so the system's tint still shows a face.

Usage (repo root): .venv/bin/python apps/whos-lying/tools/generate_icon.py [--preview OUT.png]
"""
import argparse
import sys
from pathlib import Path

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from icon_lib import LAYER, outside_safe_zone, place, silhouette, with_shadow, write_raster_icon  # noqa: E402

HEAD, BUBBLE = ROOT / "tools/art/icon.png", ROOT / "tools/art/icon_bubble.png"
TOP, BOTTOM = "#E8571E", "#A3122C"
# Boxes the pieces fit in and their centres, in the 108 viewport.
HEAD_BOX, HEAD_CENTRE = 54.0, (48.0, 60.0)
BUBBLE_BOX, BUBBLE_CENTRE = 16.0, (71.0, 35.0)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--preview", type=Path, help="also write the icon preview board here")
    args = parser.parse_args()
    head = place(Image.open(HEAD).convert("RGBA"), HEAD_BOX, HEAD_CENTRE)
    bubble = place(Image.open(BUBBLE).convert("RGBA"), BUBBLE_BOX, BUBBLE_CENTRE)
    near_head = head.getchannel("A").point(lambda a: 255 if a > 128 else 0).filter(ImageFilter.MaxFilter(13))
    clash = Image.composite(bubble.getchannel("A"), Image.new("L", head.size, 0), near_head).point(lambda a: 255 if a > 128 else 0)
    if clash.getbbox():
        sys.exit("The bubble touches the head: move BUBBLE_CENTRE.")
    art = Image.new("RGBA", (LAYER, LAYER), (0, 0, 0, 0))
    art.alpha_composite(head)
    art.alpha_composite(bubble)
    if outside_safe_zone(art) > 0.003:
        sys.exit("The art leaves the adaptive safe zone: shrink the boxes.")
    write_raster_icon(ROOT, TOP, BOTTOM, with_shadow(art, (40, 6, 20)), silhouette(art), diagonal=True, preview=args.preview)


if __name__ == "__main__":
    main()
