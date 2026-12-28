"""The pictures of Guadalajara, drawn by code: the station and the old bridge over the Henares with the zoo beside
it, the palace of the diamond points and the old town's landmarks, and the pantheon of the purple dome.

  python3 engine/lillomon/tools/generate_guadalajara.py [name ...]   (no names: all)

Nothing carries a name or a board but the zoo's gate. Nothing is read from outside the repo and the noise is seeded.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_lossantos import DARK, OLD_BRICK, PALE_STONE, PLANK, WARM_BRICK, arch, bell, eaves, rubble  # noqa: E402
from generate_torrejon import ashlar, band, mix, ramp5, tiles, under, window  # noqa: E402
from kit import BUILDINGS, CLEAR, INK, OBJECTS, SHADOW, bricks, outlined, rgba, sheet, speckle  # noqa: E402

SALMON = ramp5((244, 176, 150), (170, 104, 92))
WHITE = ramp5((250, 248, 240), (150, 150, 160))
BRIDGE = ramp5((214, 198, 170), (120, 104, 92))
GOLD = ramp5((236, 212, 160), (150, 118, 76))
IVORY = ramp5((244, 234, 208), (160, 146, 120))
GLASS = ((44, 52, 74), (70, 86, 112), (120, 146, 170))
GREEN = ((122, 168, 84), (78, 128, 64), (46, 88, 56))
WATER = (104, 160, 190)


def station():
    """The station at the end of the line: two floors of salmon wall with a white centre bay under a low gable,
    tall windows, a canopy on thin posts along the front and tall red posts before it, 224 x 150."""
    art, d = sheet(224, 150)
    d.rectangle((6, 44, 218, 140), fill=rgba(SALMON[3]))
    speckle(art, (6, 44, 218, 140), [SALMON[2], SALMON[4]], 0.04, "station")
    tiles(art, [(12, 28), (212, 28), (222, 46), (2, 46)], 11)
    d = ImageDraw.Draw(art)
    d.rectangle((84, 30, 140, 140), fill=rgba(WHITE[4]))
    d.polygon([(80, 30), (112, 10), (144, 30)], fill=rgba(WHITE[4]), outline=rgba(WHITE[1]))
    d.ellipse((104, 16, 120, 30), fill=rgba((248, 246, 236)), outline=rgba(INK[:3]))
    d.line((112, 23, 112, 18), fill=rgba(INK[:3]))
    d.line((112, 23, 116, 24), fill=rgba(INK[:3]))
    d.line((84, 30, 84, 140), fill=rgba(WHITE[1]))
    d.line((140, 30, 140, 140), fill=rgba(WHITE[1]))
    for x in (16, 38, 60, 92, 122, 152, 174, 196):
        d.rectangle((x - 1, 52, x + 11, 78), fill=rgba(WHITE[4]))
        d.rectangle((x, 53, x + 10, 77), fill=rgba(GLASS[0]))
        d.rectangle((x, 53, x + 4, 64), fill=rgba(GLASS[1]))
        d.rectangle((x - 2, 78, x + 12, 80), fill=rgba(WHITE[2]))
    d.rectangle((2, 90, 222, 96), fill=rgba((84, 82, 100)), outline=rgba(INK[:3]))
    d.rectangle((10, 86, 80, 90), fill=rgba((176, 44, 48)))
    for x in (8, 44, 80, 144, 180, 214):
        d.line((x, 96, x, 138), fill=rgba((70, 68, 84)))
    for x in (16, 38, 60, 152, 174, 196):
        arch(art, x - 2, x + 12, 104, 139, WHITE, (52, 42, 52))
        d = ImageDraw.Draw(art)
        d.rectangle((x + 1, 114, x + 9, 138), fill=rgba(GLASS[0]))
    arch(art, 98, 126, 100, 139, WHITE, (52, 42, 52), PLANK)
    d = ImageDraw.Draw(art)
    d.rectangle((4, 138, 220, 142), fill=rgba(PALE_STONE[2]))
    return under(outlined(art), lambda sh: sh.rectangle((4, 140, 223, 148), fill=SHADOW))


def red_post():
    """One of the tall red posts that stand before the station, with its two lamps, 20 x 92."""
    art, d = sheet(20, 92)
    d.rectangle((8, 10, 11, 86), fill=rgba((206, 52, 48)))
    d.line((11, 10, 11, 86), fill=rgba((140, 30, 40)))
    d.rectangle((2, 8, 17, 11), fill=rgba((206, 52, 48)))
    for x in (2, 14):
        d.rectangle((x, 11, x + 3, 16), fill=rgba((250, 240, 190)), outline=rgba(INK[:3]))
    d.rectangle((6, 84, 13, 88), fill=rgba((84, 82, 96)))
    return under(outlined(art), lambda sh: sh.ellipse((2, 84, 18, 91), fill=SHADOW))


def old_bridge():
    """The south face of the old bridge over the Henares, laid on the water under its deck: pale brown-grey
    ashlar, a small arch at the west end, then four large round arches of unequal width between heavy rounded
    piers, a little horseshoe opening high in one pier, and at the town end the rubble wall with its stone pillar,
    352 x 96."""
    art, d = sheet(352, 96)
    ashlar(art, (0, 0, 351, 70), BRIDGE, "bridge", 0.6, 7, 14, 0.14)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 0, 351, 9), fill=rgba(BRIDGE[4]))
    d.line((0, 10, 351, 10), fill=rgba(BRIDGE[1]))
    d.line((0, 1, 351, 1), fill=rgba((58, 60, 74)))
    d.line((0, 5, 351, 5), fill=rgba((84, 86, 100)))
    for x in range(3, 352, 16):
        d.line((x, 0, x, 9), fill=rgba((58, 60, 74)))
        d.rectangle((x - 2, 9, x + 2, 12), fill=rgba(BRIDGE[2]))
    spans = ((22, 26), (66, 52), (136, 64), (218, 56), (290, 40))
    px = art.load()
    for x0, wide in spans:
        rad = wide / 2
        cx = x0 + rad
        spring = 70 - min(rad, 30) * 0.2
        for x in range(int(x0), int(x0 + wide) + 1):
            rise = math.sqrt(max(0.0, rad * rad - (x - cx) ** 2)) * min(1.0, 46 / rad)
            top = int(spring - rise)
            for y in range(max(top, 12), 96):
                shade = 1 - min(1.0, (y - top) / 46)
                px[x, y] = rgba(mix(WATER, (36, 48, 70), 0.75 * shade + 0.1))
            if top >= 12:
                px[x, top] = rgba(BRIDGE[0])
                px[x, top - 1] = rgba(BRIDGE[4])
                if top - 2 >= 8:
                    px[x, top - 2] = rgba(BRIDGE[4])
    d = ImageDraw.Draw(art)
    for (x0, wide), (x1, _) in zip(spans, spans[1:]):
        mid = (x0 + wide + x1) // 2
        half = max(5, (x1 - x0 - wide) // 2 - 1)
        d.rectangle((mid - half, 28, mid + half, 95), fill=rgba(BRIDGE[3]))
        d.pieslice((mid - half, 18, mid + half, 38), 180, 360, fill=rgba(BRIDGE[4]), outline=rgba(BRIDGE[1]))
        d.line((mid + half, 28, mid + half, 95), fill=rgba(BRIDGE[1]))
        d.line((mid - half, 28, mid - half, 95), fill=rgba(BRIDGE[4]))
        for y in range(40, 96, 9):
            d.line((mid - half + 1, y, mid + half - 1, y), fill=rgba(BRIDGE[2]))
    d.pieslice((206, 34, 214, 44), 150, 390, fill=rgba((52, 46, 60)))
    d.rectangle((207, 40, 213, 48), fill=rgba((52, 46, 60)))
    rubble(art, (334, 10, 351, 95), "town wall")
    d = ImageDraw.Draw(art)
    d.rectangle((0, 10, 20, 95), fill=rgba(BRIDGE[2]))
    for y in range(72, 96, 6):
        for x in range(24 + (y // 6 % 2) * 8, 334, 26):
            if px[x, y][:3] != BRIDGE[3] and px[x, y][3]:
                d.line((x, y, x + 7, y), fill=rgba((176, 214, 226)))
    return art


def pillar():
    """The stone pillar that stands at the town end of the bridge, 24 x 60."""
    art, d = sheet(24, 60)
    d.rectangle((7, 14, 16, 50), fill=rgba(BRIDGE[3]))
    d.line((16, 14, 16, 50), fill=rgba(BRIDGE[1]))
    d.rectangle((5, 10, 18, 14), fill=rgba(BRIDGE[4]))
    d.polygon([(7, 10), (12, 2), (16, 10)], fill=rgba(BRIDGE[4]))
    d.rectangle((9, 24, 14, 34), fill=rgba(BRIDGE[2]))
    d.rectangle((4, 50, 19, 55), fill=rgba(BRIDGE[2]))
    return under(outlined(art), lambda sh: sh.ellipse((2, 50, 22, 59), fill=SHADOW))


def _deer(stag):
    art, d = sheet(48, 46)
    coat, dark, pale, horn = (170, 108, 66), (116, 72, 50), (240, 230, 208), (226, 206, 160)
    for x in (10, 15, 28, 33):
        d.rectangle((x, 28, x + 2, 41), fill=rgba(dark))
        d.rectangle((x, 40, x + 2, 41), fill=rgba((60, 44, 44)))
    d.ellipse((5, 17, 37, 31), fill=rgba(coat))
    d.ellipse((4, 18, 11, 27), fill=rgba(pale))
    d.polygon([(4, 20), (2, 24), (5, 24)], fill=rgba(dark))
    d.polygon([(30, 19), (37, 12), (42, 15), (36, 26)], fill=rgba(coat))
    d.polygon([(36, 10), (42, 9), (47, 14), (46, 17), (40, 17), (36, 14)], fill=rgba(coat))
    d.rectangle((44, 14, 46, 16), fill=rgba((60, 44, 44)))
    d.polygon([(36, 10), (34, 6), (38, 9)], fill=rgba(coat))
    d.point((41, 12), fill=rgba(INK[:3]))
    d.line((8, 30, 34, 30), fill=rgba(dark))
    if stag:
        for bx, lean in ((38, -1), (40, 1)):
            d.line((bx, 9, bx + lean * 3, 1), fill=rgba(horn), width=1)
            d.line((bx + lean, 6, bx + lean * 5, 5), fill=rgba(horn))
            d.line((bx + lean * 2, 3, bx + lean * 6, 1), fill=rgba(horn))
            d.line((bx + lean * 3, 1, bx + lean * 2, 0), fill=rgba(horn))
            d.line((bx, 8, bx + lean * 3, 9 - 1), fill=rgba(horn))
    return under(outlined(art), lambda sh: sh.ellipse((6, 38, 38, 45), fill=SHADOW))


def deer():
    """A red deer stag in its paddock: low neck held forward, a muzzle, the pale rump and a branched pair of
    antlers, 48 x 46."""
    return _deer(True)


def hind():
    """The hind: the same deer with no antlers, 48 x 46."""
    return _deer(False)


def bridge_rail():
    """The thin iron rail of the bridge's north side, on its stone brackets, 352 x 14."""
    art, d = sheet(352, 14)
    d.rectangle((0, 10, 351, 13), fill=rgba(BRIDGE[4]))
    d.line((0, 13, 351, 13), fill=rgba(BRIDGE[1]))
    d.line((0, 2, 351, 2), fill=rgba((58, 60, 74)))
    d.line((0, 6, 351, 6), fill=rgba((84, 86, 100)))
    for x in range(3, 352, 16):
        d.line((x, 1, x, 10), fill=rgba((58, 60, 74)))
        d.rectangle((x - 2, 9, x + 2, 11), fill=rgba(BRIDGE[2]))
    return art


def mouflon():
    """A mouflon ram with its curled horns and pale saddle, 36 x 34."""
    art, d = sheet(36, 34)
    coat, dark, pale = (132, 92, 66), (84, 58, 48), (232, 220, 196)
    for x in (9, 13, 22, 26):
        d.rectangle((x, 20, x + 2, 30), fill=rgba(dark))
    d.ellipse((5, 10, 29, 23), fill=rgba(coat), outline=rgba(INK[:3]))
    d.ellipse((12, 12, 20, 18), fill=rgba(pale))
    d.ellipse((24, 5, 34, 15), fill=rgba(coat), outline=rgba(INK[:3]))
    d.rectangle((31, 11, 34, 14), fill=rgba(pale))
    d.arc((21, 2, 31, 14), 150, 420, fill=rgba((206, 186, 140)), width=3)
    d.point((31, 8), fill=rgba(INK[:3]))
    return under(outlined(art), lambda sh: sh.ellipse((5, 27, 29, 33), fill=SHADOW))


def zoo_gate():
    """The zoo's gate: two trunks, a plank across them with the word ZOO and a little roof of planks, 64 x 72."""
    art, d = sheet(64, 72)
    for x in (4, 54):
        d.rectangle((x, 18, x + 5, 66), fill=rgba(PLANK[1]), outline=rgba(INK[:3]))
        d.line((x + 2, 20, x + 2, 64), fill=rgba(PLANK[2]))
    d.polygon([(0, 16), (32, 2), (63, 16), (63, 20), (0, 20)], fill=rgba(GREEN[2]), outline=rgba(INK[:3]))
    d.rectangle((8, 22, 55, 38), fill=rgba((236, 212, 160)), outline=rgba(INK[:3]))
    letters = {"Z": ("11111", "....1", "...1.", "..1..", ".1...", "1....", "11111"), "O": (".111.", "1...1", "1...1", "1...1", "1...1", "1...1", ".111.")}
    x = 13
    for ch in "ZOO":
        for row, bits in enumerate(letters[ch]):
            for col, bit in enumerate(bits):
                if bit == "1":
                    d.rectangle((x + col * 2, 24 + row * 2, x + col * 2 + 1, 25 + row * 2), fill=rgba((74, 44, 36)))
        x += 14
    return under(art, lambda sh: sh.rectangle((2, 62, 62, 70), fill=SHADOW))


def buffer_stop():
    """The buffer stop where the line ends: a red and white beam on two posts, 32 x 30."""
    art, d = sheet(32, 30)
    for x in (6, 22):
        d.rectangle((x, 8, x + 3, 26), fill=rgba((84, 82, 96)), outline=rgba(INK[:3]))
    for i, x in enumerate(range(2, 30, 7)):
        d.rectangle((x, 8, x + 6, 15), fill=rgba((214, 52, 48) if i % 2 == 0 else (250, 248, 240)))
    d.rectangle((2, 8, 29, 15), outline=rgba(INK[:3]))
    return art


PICTURES = {
    "estacion_guadalajara_7": (BUILDINGS, station), "puente_arabe_cara": (BUILDINGS, old_bridge),
    "poste_rojo": (OBJECTS, red_post), "pilar_puente": (OBJECTS, pillar), "ciervo": (OBJECTS, deer), "cierva": (OBJECTS, hind), "baranda_puente": (BUILDINGS, bridge_rail), "muflon": (OBJECTS, mouflon),
    "puerta_zoo": (OBJECTS, zoo_gate), "tope_via": (OBJECTS, buffer_stop),
}


def main(names):
    for name, (folder, draw) in PICTURES.items():
        if names and name not in names:
            continue
        picture = draw()
        picture.save(folder / f"{name}.png", optimize=True)
        print("made", name, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
