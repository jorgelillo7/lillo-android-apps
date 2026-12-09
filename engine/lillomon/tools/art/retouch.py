"""Hand retouches on generated creature sprites, so each looks like nobody else's creature.

Run once after tools/art/creatures.py regenerates one of these sprites; a retouched sprite is
left as it is.
Usage (repo root): .venv/bin/python engine/lillomon/tools/art/retouch.py
"""
from pathlib import Path

from PIL import Image

CREATURES = Path(__file__).resolve().parent.parent.parent / "assets" / "creatures"
BAND = (214, 172, 130, 255)
TAN = (220, 160, 91, 255)
INK = (0, 0, 88, 255)
CLEAR = (0, 0, 0, 0)


def cream(pixel) -> bool:
    r, g, b, a = pixel
    return a == 255 and r > 215 and g > 200 and b > 150


def band(px, rows, columns) -> None:
    """Crosses a cream belly with tan lines, as a shellfish's segments."""
    for y in rows:
        for x in columns:
            if cream(px[x, y]):
                px[x, y] = BAND


def cangrillo(px) -> None:
    """The pale drop on its head becomes water blue; the belly is banded."""
    if any(px[x, y] == (120, 190, 245, 255) for y in range(13) for x in range(64)):
        return
    drop = {(x, y) for y in range(13) for x in range(64) if cream(px[x, y])}
    for x, y in drop:
        edge = (x + 1, y) not in drop or (x, y + 1) not in drop
        lit = y <= 7 and x <= min(a for a, b in drop if b == y) + 1
        px[x, y] = (60, 120, 210, 255) if edge else (235, 248, 255, 255) if lit else (120, 190, 245, 255)
    band(px, (45, 49, 53, 57), range(64))


def pinzarro(px) -> None:
    band(px, (34, 39, 44, 49, 54), range(24, 42))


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
    for name, retouch in (("cangrillo", cangrillo), ("pinzarro", pinzarro), ("chivasco", chivasco)):
        image = Image.open(CREATURES / f"{name}.png").convert("RGBA")
        retouch(image.load())
        image.save(CREATURES / f"{name}.png")


if __name__ == "__main__":
    main()
