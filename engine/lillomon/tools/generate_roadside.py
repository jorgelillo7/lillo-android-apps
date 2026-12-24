"""Things of the roads past Torrejón, drawn by code into assets/objects/: the propeller plane of El
Avalón's roundabout, the barrier and the dead beacon; Alcalá's bandstand, the cold brazier, the
padlocked grille and the storks' nests.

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


BRAZIER = [
    "................", "................", "................", "................", "................", "..############..",
    ".#GGGGGGGGGGGG#.", ".#GooooooooooG#.", ".#GoGoGoGoGooG#.", "..#GGGGGGGGGG#..", "...##########...", "....#g#..#g#....",
    "....#g#..#g#....", "...#gg#..#gg#...", "...###....###...", "................",
]
PADLOCK = [
    "#.#.#.#.#.#.#.#.", "#g#g#g#g#g#g#g#.", "#g#g#g#g#g#g#g#.", "###############.", "#g#g#g#g#g#g#g#.", "#g#g###g###g#g#.",
    "#g#g#.#g#.#g#g#.", "#g#g#.###.#g#g#.", "#g#g#yyyyy#g#g#.", "###.#yy#yy#.###.", "#g#g#yy#yy#g#g#.", "#g#g#yyyyy#g#g#.",
    "#g#g#######g#g#.", "###############.", "#g#g#g#g#g#g#g#.", "#g#g#g#g#g#g#g#.",
]
NESTS = [
    "................", ".....##.........", "....#ww#...##...", "....#ww##.#ww#..", ".....#w#r##ww#..", ".....#ww#.#w#...",
    "....#wwww##ww#..", "...#wwWWww#WW#..", "..##oooooooooo##", ".#oSoSoSoSoSoSo#", ".#SoSoSoSoSoSoS#", "..#oSoSoSoSoSo#.",
    "...############.", "................", "................", "................",
]


def picture(rows):
    small = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, letter in enumerate(row):
            if letter != ".":
                small.putpixel((x, y), COLOURS[letter])
    return small.resize((32, 32), Image.NEAREST)


def bandstand():
    """Alcalá's bandstand: a red roof on six posts over a stone base, 30 by 40 before doubling."""
    from PIL import ImageDraw
    art = Image.new("RGBA", (30, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(art)
    d.polygon([(15, 1), (29, 13), (0, 13)], fill=INK)
    d.polygon([(15, 3), (26, 12), (3, 12)], fill=COLOURS["r"])
    d.polygon([(15, 3), (20, 12), (10, 12)], fill=(228, 96, 80, 255))
    d.rectangle((14, 0, 15, 2), fill=COLOURS["y"])
    d.rectangle((1, 13, 28, 15), fill=INK)
    d.rectangle((2, 14, 27, 14), fill=COLOURS["R"])
    for x in (3, 8, 14, 20, 25):
        d.rectangle((x, 16, x + 1, 30), fill=INK)
    for x in (3, 25):
        d.rectangle((x, 16, x, 30), fill=COLOURS["W"])
    d.rectangle((3, 26, 26, 27), fill=INK)
    for x in range(5, 25, 3):
        d.point((x, 28), fill=INK)
        d.point((x, 29), fill=INK)
    d.rectangle((1, 30, 28, 37), fill=INK)
    d.rectangle((2, 31, 27, 33), fill=COLOURS["s"])
    d.rectangle((2, 34, 27, 36), fill=COLOURS["S"])
    d.rectangle((0, 37, 29, 39), fill=INK)
    d.rectangle((1, 38, 28, 38), fill=COLOURS["o"])
    return art.resize((60, 80), Image.NEAREST)


def column():
    """A column of golden stone, from the scrap cathedral's pillar with its colours taken to stone."""
    from PIL import ImageOps
    pillar = Image.open(OUT / "pillar.png").convert("RGBA")
    stone = ImageOps.colorize(ImageOps.grayscale(pillar.convert("RGB")), black=(52, 42, 46), white=(246, 228, 180), mid=(196, 164, 110)).convert("RGBA")
    stone.putalpha(pillar.getchannel("A"))
    return stone


if __name__ == "__main__":
    for name, rows in (("avion_glorieta", PLANE), ("barrera", BARRIER), ("baliza", BEACON), ("brasero", BRAZIER),
            ("candado", PADLOCK), ("nidos", NESTS)):
        picture(rows).save(OUT / f"{name}.png")
        print("made", name)
    bandstand().save(OUT / "quiosco.png")
    column().save(OUT / "columna.png")
    print("made quiosco, columna")
