"""The fight backdrop of a place with no light, made from the scrap cathedral's: the same hall with
its colours taken down to a dark blue, so that only pillars and arches are read.

  .venv/bin/python engine/lillomon/tools/generate_dark_hall.py   (from the repo root)
"""
from pathlib import Path
from PIL import Image, ImageEnhance, ImageOps

BATTLE = Path(__file__).resolve().parents[1] / "assets" / "battle"

if __name__ == "__main__":
    hall = Image.open(BATTLE / "catedral.png").convert("RGB")
    grey = ImageOps.grayscale(hall)
    dark = ImageOps.colorize(grey, black=(6, 7, 16), white=(120, 110, 96), mid=(40, 40, 58))
    ImageEnhance.Contrast(dark).enhance(1.15).save(BATTLE / "galeria.png")
    print("made galeria")
