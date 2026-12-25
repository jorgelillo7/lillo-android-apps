"""Draws the picture of two who fight as one, side by side, from their own fight figures.

Run from the repo root: .venv/bin/python engine/lillomon/tools/generate_pairs.py
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
TRAINERS = ROOT / "assets" / "trainers"
# picture -> (who stands in front on the left, who stands behind on the right, how far they overlap)
PAIRS = {"javi_pareja": ("javi", "corredor", 6)}


def pair(front: str, behind: str, overlap: int) -> Image.Image:
    left = Image.open(TRAINERS / f"{front}.png").convert("RGBA")
    right = Image.open(TRAINERS / f"{behind}.png").convert("RGBA")
    sheet = Image.new("RGBA", (left.width + right.width - overlap, max(left.height, right.height)), (0, 0, 0, 0))
    sheet.alpha_composite(right, (left.width - overlap, sheet.height - right.height))
    sheet.alpha_composite(left, (0, sheet.height - left.height))
    return sheet


def main() -> None:
    for name, (front, behind, overlap) in PAIRS.items():
        pair(front, behind, overlap).save(TRAINERS / f"{name}.png")
        print(name)


if __name__ == "__main__":
    main()
