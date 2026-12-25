"""The fight marks of the special trainers, drawn from the ordinary one (assets/objects/fight.png):
a gold bubble with a star on top for a trainer of a leader's grade, with a crown for a leader, with a
small shaded gold crown and with a big jewelled crown for the last fight.

  .venv/bin/python engine/lillomon/tools/generate_fight_marks.py   (from the repo root)
The shape tells them apart as well as the colour: the star and the crown stand over the bubble.
"""
from pathlib import Path
from PIL import Image

OBJECTS = Path(__file__).resolve().parents[1] / "assets" / "objects"
INK = (40, 45, 59, 255)
GOLD, LIGHT, RIM = (248, 204, 84, 255), (255, 236, 150, 255), (150, 98, 22, 255)
STAR = ["....#....", "...#g#...", "...#g#...", "###ggg###", "#ggggggg#", ".#ggggg#.", "..#ggg#..", ".#gg#gg#.", ".#g#.#g#.", ".##...##."]
CROWN = ["#...#...#", "g#.#g#.#g", "g#.#g#.#g", "gg#ggg#gg", "ggggggggg", "ggrgggrgg", "ggggggggg", "#########"]
OVER = 8


def crown(wide, high, peaks, gems, glint=None):
    """A gold crown as rows of letters for `gilded`: a band along the bottom and a point rising from it at
    each (x, top) of `peaks`, a ball on each tip, lit from the left and shaded to the right and along its
    foot, outlined in ink; `gems` are (x, y, letter) set on it and `glint` the middle of a small sparkle."""
    band = high - 4
    solid = [[False] * wide for _ in range(high)]
    for y in range(band, high - 1):
        for x in range(1, wide - 1):
            solid[y][x] = True
    for px, top in peaks:
        solid[top][px] = True
        for y in range(top + 1, band):
            half = round((y - top) * 2 / max(1, band - 1 - top))
            for x in range(px - half, px + half + 1):
                solid[y][x] = True
    rows = [["."] * wide for _ in range(high)]
    rim = min(y for y in range(high) if all(solid[y][1:wide - 1]))
    for y in range(high):
        for x in range(wide):
            if solid[y][x]:
                left = x == 0 or not solid[y][x - 1]
                right = x == wide - 1 or not solid[y][x + 1]
                rows[y][x] = "d" if y == high - 2 or (right and not left) else "l" if left or y == rim else "G"
            elif any(0 <= x + dx < wide and 0 <= y + dy < high and solid[y + dy][x + dx]
                     for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                rows[y][x] = "#"
    for x, y, letter in gems:
        rows[y][x] = letter
    if glint:
        gx, gy = glint
        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
            rows[gy + dy][gx + dx] = "W" if (dx, dy) == (0, 0) else "w"
    return ["".join(row) for row in rows]


# a shaded gold crown: three points on a band set with a red stone between two blue ones
GOLD_CROWN = crown(15, 9, [(3, 1), (7, 1), (11, 1)], [(4, 6, "b"), (7, 6, "r"), (10, 6, "b")])
# the last fight's crown: taller and wider, the middle point highest, a big round red gem with a light on it
# between two blue stones, and a glint by its corner
BIG_CROWN = crown(17, 13, [(3, 3), (8, 1), (13, 3)],
                  [(7, 7, "R"), (8, 7, "R"), (9, 7, "R"), (6, 8, "R"), (7, 8, "w"), (8, 8, "r"), (9, 8, "r"),
                   (10, 8, "R"), (6, 9, "R"), (7, 9, "r"), (8, 9, "r"), (9, 9, "r"), (10, 9, "R"), (7, 10, "R"),
                   (8, 10, "R"), (9, 10, "R"), (3, 10, "b"), (13, 10, "b")],
                  glint=(15, 1))


def gilded(top, over=OVER):
    """The ordinary mark turned gold, with `top` standing on it, half sunk into its upper rim."""
    plain = Image.open(OBJECTS / "fight.png").convert("RGBA")
    grain = 2
    art = Image.new("RGBA", (plain.width, plain.height + over * grain), (0, 0, 0, 0))
    for y in range(plain.height):
        for x in range(plain.width):
            r, g, b, a = plain.getpixel((x, y))
            if a == 0:
                continue
            edge = any(not (0 <= x + dx < plain.width and 0 <= y + dy < plain.height) or plain.getpixel((x + dx, y + dy))[3] == 0
                for dx, dy in ((2, 0), (-2, 0), (0, 2), (0, -2)))
            if r + g + b > 600:
                colour = LIGHT if y < plain.height // 3 else GOLD
            elif edge:
                colour = RIM
            else:
                colour = (r, g, b, a)
            art.putpixel((x, y + over * grain), colour)
    left = (art.width // grain - len(top[0])) // 2
    colours = {"#": INK, "g": LIGHT, "r": (206, 62, 52, 255), "l": LIGHT, "G": GOLD,
               "d": RIM, "b": (84, 150, 230, 255), "R": (150, 30, 44, 255), "w": (255, 255, 255, 255),
               "W": (255, 255, 236, 255)}
    for y, row in enumerate(top):
        for x, letter in enumerate(row):
            if letter == ".":
                continue
            for dy in range(grain):
                for dx in range(grain):
                    art.putpixel(((left + x) * grain + dx, (y + 1) * grain + dy), colours[letter])
    return art


if __name__ == "__main__":
    gilded(STAR).save(OBJECTS / "fight_grade.png")
    gilded(CROWN + ["#ggggggg#"[:9]]).save(OBJECTS / "fight_leader.png")
    gilded(GOLD_CROWN, len(GOLD_CROWN) - 1).save(OBJECTS / "fight_crown.png")
    gilded(BIG_CROWN, len(BIG_CROWN) - 1).save(OBJECTS / "fight_crown_big.png")
    print("made fight_grade, fight_leader, fight_crown, fight_crown_big")
