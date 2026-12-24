"""The fight marks of the special trainers, drawn from the ordinary one (assets/objects/fight.png):
a gold bubble with a star on top for a trainer of a leader's grade, and with a crown for a leader.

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


def gilded(top):
    """The ordinary mark turned gold, with `top` standing on it, half sunk into its upper rim."""
    plain = Image.open(OBJECTS / "fight.png").convert("RGBA")
    grain = 2
    art = Image.new("RGBA", (plain.width, plain.height + OVER * grain), (0, 0, 0, 0))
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
            art.putpixel((x, y + OVER * grain), colour)
    left = (art.width // grain - len(top[0])) // 2
    colours = {"#": INK, "g": LIGHT, "r": (206, 62, 52, 255)}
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
    print("made fight_grade, fight_leader")
