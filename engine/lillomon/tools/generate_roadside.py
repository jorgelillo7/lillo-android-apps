"""The things by the road to Paracuellos, drawn by code into assets/objects/: the propeller plane
of the roundabout, the barrier across the lane and the dead beacon on the slope.

  .venv/bin/python engine/lillomon/tools/generate_roadside.py   (from the repo root)
"""
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parents[1] / "assets" / "objects"
INK = (43, 35, 64, 255)
COLOURS = {"#": INK, "w": (236, 236, 228, 255), "W": (196, 200, 204, 255), "r": (206, 62, 52, 255), "R": (150, 40, 40, 255),
    "g": (150, 150, 158, 255), "G": (108, 108, 120, 255), "y": (240, 200, 80, 255), "b": (90, 150, 210, 255),
    "s": (168, 163, 155, 255), "S": (127, 122, 116, 255), "o": (120, 110, 100, 255)}
PLANE = [
    "................", "......#.........", ".....#y#........", "......#.........", "..####r####.....", ".#wwwwrwwww#....",
    "#wbwwwrwwwww###.", "#wwwwwrwwwwwwWr#", ".#WWWWrWWWW###r#", "..####r####..#r#", "......#.......#.", "......#g#.......",
    ".....#gGg#......", "....#sssss#.....", "...#sSsSsSs#....", "...#########....",
]
BARRIER = [
    "................", "................", "................", "................", ".##..........##.", "#gG#........#gG#",
    "#gG##########gG#", "#gGrrwwrrwwrr#G#", "#gGrwwrrwwrrw#G#", "#gG##########gG#", "#gG#........#gG#", "#gG#........#gG#",
    "#gG#........#gG#", "#gG#........#gG#", "####........####", "................",
]
BEACON = [
    "................", "......####......", ".....#oooo#.....", ".....#oGGo#.....", ".....#oGGo#.....", ".....#oooo#.....",
    "......####......", ".......##.......", ".......#g#......", ".......#g#......", ".......#g#......", ".......#g#......",
    "......##g##.....", ".....#sssss#....", "....#sSsSsSs#...", "....#########...",
]


def picture(rows):
    small = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, letter in enumerate(row):
            if letter != ".":
                small.putpixel((x, y), COLOURS[letter])
    return small.resize((32, 32), Image.NEAREST)


if __name__ == "__main__":
    for name, rows in (("avion_glorieta", PLANE), ("barrera", BARRIER), ("baliza", BEACON)):
        picture(rows).save(OUT / f"{name}.png")
        print("made", name)
