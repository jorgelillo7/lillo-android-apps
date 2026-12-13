"""Hand retouches on generated creature sprites, so each looks like nobody else's creature.

Run once after tools/art/creatures.py regenerates one of these sprites; a retouched sprite is
left as it is.
Usage (repo root): .venv/bin/python engine/lillomon/tools/art/retouch.py
"""
from pathlib import Path

from PIL import Image

CREATURES = Path(__file__).resolve().parent.parent.parent / "assets" / "creatures"
TAN = (220, 160, 91, 255)
INK = (0, 0, 88, 255)
CLEAR = (0, 0, 0, 0)


def chivasco(px) -> None:
    """The flame leaves the tail: what is left is a short stub held up."""
    if not px[57, 20][3]:
        return
    for y in range(30):
        for x in range(50, 64):
            if y < 24 or not 55 <= x <= 58:
                px[x, y] = CLEAR
    for y in range(26, 36):
        for x in range(50, 64):
            r, g, b, a = px[x, y]
            if a and r > 190 and g < 200 and b < 120 and (r, g, b, a) != TAN:
                px[x, y] = TAN
    for y in range(26, 30):
        px[54, y] = px[59, y] = INK
        for x in range(55, 59):
            px[x, y] = TAN
    for x in range(55, 59):
        px[x, 25] = INK
        px[x, 24] = CLEAR


def main() -> None:
    for name, retouch in (("chivasco", chivasco),):
        image = Image.open(CREATURES / f"{name}.png").convert("RGBA")
        retouch(image.load())
        image.save(CREATURES / f"{name}.png")


if __name__ == "__main__":
    main()
