"""Things of the roads past Torrejón, drawn by code into assets/objects/: the propeller plane of El
Avalón's roundabout, the barrier and the dead beacon; Alcalá's bandstand, the cold brazier, the
padlocked grille and the storks' nests.

  .venv/bin/python engine/lillomon/tools/generate_roadside.py   (from the repo root)
"""
import sys
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import OBJECTS, WOOD, ball, outlined, sheet, speckle  # noqa: E402

INK = (43, 35, 64, 255)
COLOURS = {"#": INK, "w": (236, 236, 228, 255), "W": (196, 200, 204, 255), "r": (206, 62, 52, 255), "R": (150, 40, 40, 255),
    "g": (150, 150, 158, 255), "G": (108, 108, 120, 255), "y": (240, 200, 80, 255), "b": (90, 150, 210, 255),
    "s": (168, 163, 155, 255), "S": (127, 122, 116, 255), "o": (120, 110, 100, 255)}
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
    pillar = Image.open(OBJECTS / "pillar.png").convert("RGBA")
    stone = ImageOps.colorize(ImageOps.grayscale(pillar.convert("RGB")), black=(52, 42, 46), white=(246, 228, 180), mid=(196, 164, 110)).convert("RGBA")
    stone.putalpha(pillar.getchannel("A"))
    return stone


def plane():
    """The retired propeller plane of the roundabout on its post: a high wing, a red stripe and tail, 64 by 60."""
    from PIL import ImageDraw
    im = Image.new("RGBA", (64, 60), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    white, shade, red, dark, grey, glass, yellow = COLOURS["w"], COLOURS["W"], COLOURS["r"], COLOURS["R"], COLOURS["g"], COLOURS["b"], COLOURS["y"]
    d.rectangle((29, 36, 35, 52), fill=COLOURS["G"], outline=INK); d.line((31, 37, 31, 51), fill=grey)   # the post
    d.polygon([(16, 59), (20, 51), (44, 51), (48, 59)], fill=COLOURS["s"], outline=INK)                  # its base
    d.line((21, 55, 43, 55), fill=COLOURS["S"]); d.line((22, 53, 42, 53), fill=(190, 186, 178, 255))
    d.polygon([(45, 20), (57, 6), (62, 6), (61, 25), (49, 28)], fill=red, outline=INK)                   # the tail fin
    d.line((56, 11, 59, 22), fill=dark); d.line((55, 12, 58, 22), fill=dark)
    d.polygon([(50, 24), (62, 22), (63, 26), (51, 29)], fill=white, outline=INK)                         # the tailplane
    d.polygon([(8, 21), (14, 17), (44, 17), (60, 24), (60, 28), (44, 36), (15, 38), (8, 33)], fill=white, outline=INK)  # the body
    d.polygon([(10, 33), (15, 36), (44, 34), (56, 28), (44, 32), (15, 34)], fill=shade)
    d.polygon([(9, 27), (58, 27), (55, 30), (9, 30)], fill=red); d.line((9, 30, 54, 30), fill=dark)     # the stripe
    d.rectangle((15, 19, 23, 25), fill=glass, outline=INK); d.line((17, 21, 19, 21), fill=(200, 226, 248, 255))
    for x in (27, 33, 39):
        d.rectangle((x, 20, x + 3, 24), fill=glass, outline=INK)
    d.polygon([(11, 8), (48, 8), (51, 15), (9, 15)], fill=white, outline=INK)                            # the wing, over the cabin
    d.line((12, 13, 49, 13), fill=shade); d.rectangle((11, 10, 16, 11), fill=red); d.rectangle((44, 10, 49, 11), fill=red)
    d.line((24, 15, 20, 19), fill=INK); d.line((36, 15, 40, 19), fill=INK)                               # the struts
    d.polygon([(8, 21), (4, 23), (4, 31), (8, 33)], fill=grey, outline=INK)                              # the nose
    d.rectangle((1, 9, 3, 45), fill=COLOURS["o"], outline=INK); d.rectangle((0, 25, 4, 29), fill=yellow, outline=INK)  # the propeller
    d.line((20, 37, 18, 42), fill=INK); d.ellipse((14, 40, 22, 48), fill=COLOURS["G"], outline=INK); d.point((18, 44), fill=grey)  # a wheel
    return im


def radar():
    """The old radar of the control room: a desk with a round green screen and its sweep, 52 by 56 as the set it replaces."""
    from PIL import ImageDraw
    im = Image.new("RGBA", (52, 56), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    steel, steel_dark, steel_light = (128, 140, 150, 255), (92, 102, 116, 255), (168, 178, 186, 255)
    d.rectangle((2, 30, 49, 54), fill=steel, outline=INK); d.rectangle((3, 31, 48, 33), fill=steel_light)
    d.rectangle((6, 38, 23, 51), fill=steel_dark, outline=INK); d.rectangle((28, 38, 45, 51), fill=steel_dark, outline=INK)
    d.rectangle((12, 43, 17, 44), fill=steel_light); d.rectangle((34, 43, 39, 44), fill=steel_light)
    d.polygon([(6, 30), (10, 4), (41, 4), (45, 30)], fill=steel, outline=INK)
    d.line((11, 5, 40, 5), fill=steel_light)
    d.ellipse((13, 6, 37, 30), fill=(20, 52, 40, 255), outline=INK)
    d.ellipse((15, 8, 35, 28), fill=(28, 84, 58, 255)); d.ellipse((20, 13, 30, 23), outline=(50, 130, 84, 255))
    d.line((25, 9, 25, 27), fill=(50, 130, 84, 255)); d.line((16, 18, 34, 18), fill=(50, 130, 84, 255))
    d.polygon([(25, 18), (33, 11), (34, 14)], fill=(84, 190, 110, 255)); d.line((25, 18, 34, 11), fill=(170, 255, 170, 255))
    d.rectangle((18, 20, 22, 23), fill=(120, 230, 130, 255)); d.point((30, 23), fill=(170, 255, 170, 255)); d.point((21, 13), fill=(170, 255, 170, 255))
    for k, colour in enumerate(((206, 62, 52, 255), (240, 200, 80, 255), (84, 190, 110, 255))):
        d.rectangle((40, 9 + k * 6, 42, 11 + k * 6), fill=colour, outline=INK)
    d.rectangle((8, 9, 10, 11), fill=steel_dark, outline=INK); d.rectangle((8, 15, 10, 17), fill=steel_dark, outline=INK)
    d.rectangle((4, 54, 8, 55), fill=INK); d.rectangle((43, 54, 47, 55), fill=INK)
    return im


def runway_window():
    """The control room's window on the runway: sky, a strip with its marks and a windsock, 56 by 72 as the shelf it replaces."""
    from PIL import ImageDraw
    im = Image.new("RGBA", (56, 72), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    frame, frame_light = (92, 102, 116, 255), (168, 178, 186, 255)
    d.rectangle((1, 8, 54, 56), fill=frame, outline=INK); d.line((2, 9, 53, 9), fill=frame_light)
    d.rectangle((5, 12, 50, 52), fill=(132, 190, 236, 255), outline=INK)
    d.rectangle((6, 13, 49, 22), fill=(104, 168, 226, 255))
    for x, y, w in ((9, 17, 12), (30, 15, 14), (22, 24, 9)):
        d.ellipse((x, y, x + w, y + 6), fill=(246, 248, 250, 255)); d.ellipse((x + 3, y - 3, x + w - 3, y + 3), fill=(246, 248, 250, 255))
    d.rectangle((6, 36, 49, 51), fill=(124, 178, 96, 255)); d.line((6, 36, 49, 36), fill=(92, 150, 84, 255))
    d.polygon([(22, 36), (33, 36), (44, 51), (11, 51)], fill=(120, 124, 134, 255))
    for y in (38, 42, 47): d.line((27, y, 28, y + 2), fill=(244, 244, 236, 255))
    d.line((40, 26, 40, 38), fill=INK); d.polygon([(41, 26), (47, 27), (47, 30), (41, 30)], fill=(232, 120, 52, 255), outline=INK); d.line((44, 27, 44, 29), fill=(244, 244, 236, 255))
    d.line((27, 12, 27, 52), fill=INK)
    d.rectangle((0, 56, 55, 60), fill=frame_light, outline=INK)
    return im


OLIVE_LEAF = ((150, 172, 110), (104, 132, 84), (66, 92, 68))
BOULDER = ((206, 200, 190), (158, 150, 146), (108, 100, 108))


def olive_branch():
    """A bough of olive bent to the ground by its load, over a gap of the hedge."""
    art, d = sheet(32, 32)
    d.line([(1, 9), (9, 13), (18, 15), (30, 24)], fill=WOOD[2] + (255,), width=3)
    d.line([(1, 8), (9, 12), (18, 14), (30, 23)], fill=WOOD[1] + (255,), width=1)
    for box in ((1, 3, 12, 14), (9, 7, 21, 19), (17, 10, 29, 22), (2, 13, 13, 25), (12, 17, 24, 29), (21, 19, 30, 29)):
        ball(d, box, OLIVE_LEAF)
    speckle(art, (0, 0, 31, 31), OLIVE_LEAF, 0.3, 3)
    for x, y in ((5, 9), (13, 12), (22, 15), (6, 19), (16, 22), (25, 24), (10, 22), (19, 18), (27, 19), (8, 14)):
        d.rectangle((x, y, x + 1, y + 2), fill=(62, 44, 74, 255))
        d.point((x, y), fill=(140, 116, 160, 255))
    return outlined(art)


def kites():
    """Kites knotted together across the gap of a fence, their tails hanging."""
    art, d = sheet(32, 32)
    d.rectangle((1, 6, 3, 30), fill=WOOD[1] + (255,)); d.line((3, 6, 3, 30), fill=WOOD[2] + (255,))
    d.rectangle((28, 6, 30, 30), fill=WOOD[1] + (255,)); d.line((30, 6, 30, 30), fill=WOOD[2] + (255,))
    for x, y, r, a, b in ((9, 9, 7, (206, 62, 52), (240, 200, 80)), (22, 8, 6, (90, 150, 210), (236, 236, 228)),
            (16, 18, 8, (84, 176, 110), (240, 200, 80)), (25, 20, 5, (170, 96, 190), (240, 200, 80)), (6, 21, 5, (232, 120, 52), (236, 236, 228))):
        d.polygon([(x, y - r), (x + r - 1, y), (x, y + r), (x - r + 1, y)], fill=a + (255,), outline=INK)
        d.polygon([(x, y - r + 2), (x + r - 3, y), (x, y)], fill=b + (255,))
        d.polygon([(x, y + r - 2), (x - r + 3, y), (x, y)], fill=b + (255,))
    for x, y, c in ((16, 26, COLOURS["r"]), (6, 26, COLOURS["b"]), (25, 25, COLOURS["y"])):
        d.line([(x, y), (x + 2, y + 2), (x, y + 4)], fill=INK)
        d.rectangle((x + 1, y + 1, x + 3, y + 2), fill=c)
    return outlined(art)


def boulder():
    """One round boulder, bigger than the rocks round it."""
    art, d = sheet(32, 32)
    ball(d, (2, 3, 29, 29), BOULDER)
    d.ellipse((6, 6, 14, 12), fill=BOULDER[0] + (255,))
    speckle(art, (2, 3, 29, 29), BOULDER, 0.12, 7)
    for points in ([(19, 5), (17, 11), (21, 15), (18, 21)], [(17, 11), (12, 14)], [(21, 15), (26, 16)]):
        d.line(points, fill=(84, 76, 90, 255))
    d.line((7, 30, 24, 30), fill=(60, 84, 66, 255))
    return outlined(art)


if __name__ == "__main__":
    for name, art in (("rama", olive_branch()), ("cometas", kites()), ("penasco", boulder())):
        art.save(OBJECTS / f"{name}.png")
        print("made", name)
    plane().save(OBJECTS / "avion_glorieta.png")
    radar().save(OBJECTS / "radar.png")
    runway_window().save(OBJECTS / "ventana_pista.png")
    print("made avion_glorieta, radar, ventana_pista")
    for name, rows in (("barrera", BARRIER), ("baliza", BEACON), ("brasero", BRAZIER),
            ("candado", PADLOCK), ("nidos", NESTS)):
        picture(rows).save(OBJECTS / f"{name}.png")
        print("made", name)
    bandstand().save(OBJECTS / "quiosco.png")
    column().save(OBJECTS / "columna.png")
    print("made quiosco, columna")
