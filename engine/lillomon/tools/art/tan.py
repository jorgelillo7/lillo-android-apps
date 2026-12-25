"""Gives a person's pictures a warm brown skin, keeping the shading: only skin tones change.

  .venv/bin/python engine/lillomon/tools/art/tan.py     (from the repo root)
A picture already brown is left as it is. The pair pictures are made again afterwards with
tools/generate_pairs.py.
"""
import colorsys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
TANNED = {"javi": ["assets/trainers/javi.png", "assets/portraits/javi.png", "assets/actors/javi.png"]}
# Skin is the warm, soft, bright band; a coral shirt is redder and hair and wood darker.
HUE, SOFT, BRIGHT = (0.045, 0.105), (0.25, 0.62), 0.6
DARKER, RICHER, TOWARDS = 0.76, 1.22, 0.062
PALE = 0.9


def skin(r: int, g: int, b: int) -> tuple | None:
    h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
    return (h, s, v) if HUE[0] <= h <= HUE[1] and SOFT[0] <= s <= SOFT[1] and v >= BRIGHT else None


def tan(path: Path) -> bool:
    image = Image.open(path).convert("RGBA")
    pixels = image.load()
    found = [(x, y, skin(*pixels[x, y][:3])) for y in range(image.height) for x in range(image.width) if pixels[x, y][3] > 0]
    found = [(x, y, tone) for x, y, tone in found if tone]
    if not found or max(tone[2] for _, _, tone in found) < PALE:
        return False
    for x, y, (h, s, v) in found:
        r, g, b = colorsys.hsv_to_rgb((h + TOWARDS) / 2, min(1.0, s * RICHER), v * DARKER)
        pixels[x, y] = (round(r * 255), round(g * 255), round(b * 255), pixels[x, y][3])
    image.save(path)
    return True


if __name__ == "__main__":
    for person, pictures in TANNED.items():
        for picture in pictures:
            print(person, picture, "tanned" if tan(ROOT / picture) else "left")
