#!/usr/bin/env python3
"""Draws the people of the world into assets/actors/<id>.png by recolouring the CC0 pack's walking
figure (tools/art/pack/character.png) and adding hair, hats and scarves.

  .venv/bin/python engine/lillomon/tools/generate_actors.py

Each sheet is four 16x32 frames across and four rows down: facing down, right, up, left.
"""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
BASE = Image.open(ROOT / "tools" / "art" / "pack" / "character.png").convert("RGBA").crop((0, 0, 64, 128))
INK = (23, 23, 23, 255)
HAIR = [(67, 46, 39), (106, 72, 52)]
SKIN = [(191, 167, 135), (232, 212, 178)]
TOP = [(104, 28, 28), (136, 46, 46), (196, 60, 60)]
LEGS = [(101, 101, 155), (85, 134, 185)]
DOWN, RIGHT, UP, LEFT = range(4)


def ramp(colour, n):
    """`n` shades of `colour`, darkest first."""
    return [tuple(int(c * (0.55 + 0.45 * i / max(1, n - 1))) for c in colour) for i in range(n)]


HALO = (255, 246, 214, 255)

## id -> hair, top, legs colours, the extras drawn on the figure and, for the two heroes, a pale
## rim (`halo`) that lifts them off the ground and the crowd.
ACTORS = {
    "chico": {"hair": (122, 78, 52), "top": (30, 176, 164), "legs": (60, 84, 160), "extras": ["pack"], "pack": (214, 64, 58),
              "halo": True},
    "chica": {"hair": (84, 52, 40), "top": (255, 206, 40), "legs": (60, 110, 196), "extras": ["long", "pack"], "pack": (36, 150, 150),
              "halo": True},
    "rival": {"hair": (206, 212, 226), "top": (52, 50, 66), "legs": (40, 40, 54), "extras": ["spikes", "scarf"]},
    "charo": {"hair": (176, 176, 184), "top": (204, 70, 70), "legs": (80, 130, 90), "extras": ["hat"]},
    "madre": {"hair": (150, 84, 50), "top": (232, 130, 150), "legs": (110, 90, 150), "extras": ["long"]},
    "abuelo": {"hair": (214, 214, 220), "top": (130, 150, 110), "legs": (110, 96, 80), "extras": ["cap"], "cap": (96, 80, 70)},
    "nina": {"hair": (232, 180, 80), "top": (240, 120, 170), "legs": (150, 110, 200), "extras": ["pigtails"]},
    "vecino": {"hair": (40, 40, 48), "top": (240, 150, 60), "legs": (70, 80, 110), "extras": []},
    "guardia": {"hair": (60, 44, 36), "top": (74, 110, 70), "legs": (58, 84, 56), "extras": ["cap"], "cap": (40, 46, 42)},
    "vet": {"hair": (120, 70, 44), "top": (236, 240, 244), "legs": (70, 150, 150), "extras": ["long"]},
    "lider": {"hair": (150, 60, 110), "top": (120, 70, 150), "legs": (60, 50, 90), "extras": ["long", "scarf"]},
    "tendero": {"hair": (52, 44, 40), "top": (90, 150, 200), "legs": (90, 84, 78), "extras": ["long"]},
    "revisor": {"hair": (70, 50, 40), "top": (48, 70, 130), "legs": (40, 52, 96), "extras": ["cap"], "cap": (40, 58, 116)},
}


def recoloured(spec):
    swaps = {}
    for old, new in ((HAIR, ramp(spec["hair"], 2)), (TOP, ramp(spec["top"], 3)), (LEGS, ramp(spec["legs"], 2))):
        swaps.update(dict(zip(old, new)))
    out = BASE.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a == 255 and (r, g, b) in swaps:
                px[x, y] = swaps[(r, g, b)] + (255,)
    return out


def head(frame):
    """The box of the head in a frame: left, top, right, of its opaque pixels above the neck."""
    box = frame.crop((0, 0, 16, 17)).getbbox()
    return box[0], box[1], box[2] - 1


def outline(frame, before):
    """Inks the empty pixels beside anything painted since `before`."""
    new, old = frame.load(), before.load()
    todo = []
    for y in range(32):
        for x in range(16):
            if new[x, y][3] == 255 and old[x, y][3] != 255:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < 16 and 0 <= ny < 32 and new[nx, ny][3] != 255:
                        todo.append((nx, ny))
    for at in todo:
        frame.putpixel(at, INK)


def halo(frame):
    """A pale rim round the figure, on the empty pixels that touch it."""
    px = frame.load()
    rim = [(x, y) for y in range(32) for x in range(16) if px[x, y][3] == 0 and any(
        0 <= x + dx < 16 and 0 <= y + dy < 32 and px[x + dx, y + dy][3] == 255 and px[x + dx, y + dy] != HALO
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    for at in rim:
        frame.putpixel(at, HALO)


def dress(frame, facing, spec):
    before = frame.copy()
    left, top, right = head(frame)
    dark, light = [c + (255,) for c in ramp(spec["hair"], 2)]
    mid = (left + right) // 2
    for extra in spec["extras"]:
        if extra == "long":
            if facing == UP:
                for y in range(top + 9, top + 16):
                    for x in range(left + 2, right - 1):
                        frame.putpixel((x, y), dark if x in (left + 2, right - 2) or y == top + 15 else light)
            elif facing == DOWN:
                for y in range(top + 8, top + 15):
                    for x in (left + 1, left + 2, right - 2, right - 1):
                        frame.putpixel((x, y), light if x in (left + 2, right - 2) else dark)
            else:
                back = range(left + 1, left + 4) if facing == RIGHT else range(right - 3, right)
                for y in range(top + 8, top + 15):
                    for x in back:
                        frame.putpixel((x, y), dark if y == top + 14 else light)
        elif extra == "pack":
            pack = spec["pack"] + (255,)
            shade = tuple(int(c * 0.65) for c in spec["pack"]) + (255,)
            rows = range(top + 12, top + 17)
            if facing == UP:
                for y in rows:
                    for x in range(left + 3, right - 2):
                        frame.putpixel((x, y), shade if y == top + 16 or x in (left + 3, right - 3) else pack)
            elif facing == DOWN:
                for y in range(top + 12, top + 15):
                    for x in (left + 3, right - 3):
                        if frame.getpixel((x, y))[3] == 255:
                            frame.putpixel((x, y), pack)
            else:
                back = (left + 1, left + 2) if facing == RIGHT else (right - 2, right - 1)
                for y in rows:
                    for x in back:
                        frame.putpixel((x, y), shade if y == top + 16 else pack)
        elif extra == "pigtails":
            sides = (left, right) if facing in (DOWN, UP) else ((left,) if facing == RIGHT else (right,))
            for x in sides:
                for y in range(top + 6, top + 10):
                    frame.putpixel((x, y), light)
                    frame.putpixel((x + (1 if x == left else -1), y), dark if y == top + 6 else light)
        elif extra == "spikes":
            for x in range(left + 2, right - 1):
                frame.putpixel((x, top - 1), light)
                if (x - left) % 4 < 2:
                    frame.putpixel((x, top - 2), light)
        elif extra == "scarf":
            for x in range(left + 4, right - 3):
                for y in (top + 12, top + 13):
                    if frame.getpixel((x, y))[3] == 255:
                        frame.putpixel((x, y), (130, 80, 190, 255) if y == top + 12 else (96, 56, 150, 255))
        elif extra == "hat":
            for x in range(left - 1, right + 2):
                if 0 <= x < 16:
                    frame.putpixel((x, top + 4), (214, 170, 80, 255))
                    frame.putpixel((x, top + 5), (176, 132, 56, 255))
            for y in range(top, top + 4):
                for x in range(left + 2, right - 1):
                    frame.putpixel((x, y), (240, 206, 110, 255) if y < top + 3 else (190, 70, 60, 255))
        elif extra == "cap":
            cap = spec["cap"] + (255,)
            shade = tuple(int(c * 0.7) for c in spec["cap"]) + (255,)
            for y in range(top + 1, top + 5):
                for x in range(left + 1, right):
                    if frame.getpixel((x, y))[3] == 255:
                        frame.putpixel((x, y), shade if y == top + 4 else cap)
    outline(frame, before)
    if spec.get("halo"):
        halo(frame)
    return frame


def main():
    out = ROOT / "assets" / "actors"
    for name, spec in ACTORS.items():
        sheet = recoloured(spec)
        for facing in range(4):
            for i in range(4):
                box = (i * 16, facing * 32, i * 16 + 16, facing * 32 + 32)
                sheet.paste(dress(sheet.crop(box), facing, spec), box)
        sheet.save(out / f"{name}.png")
    print(out)


if __name__ == "__main__":
    main()
