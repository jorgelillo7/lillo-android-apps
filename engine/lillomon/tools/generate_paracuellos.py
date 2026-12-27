"""The landmarks of the road up to Paracuellos and down to the Jarama, drawn by code on the pixel of the world and in
its colours (assets/buildings/, assets/objects/, assets/tiles/). Needs Pillow; it reads nothing outside the repo:

    python engine/lillomon/tools/generate_paracuellos.py [name ...]        (no names: all)
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_torrejon import (GLASS, LIME, LISBON, RED_BRICK, TILE, along, ashlar, band, boulder, clock_face, mix, ramp5, tiles,  # noqa: E402
                               toned, under, window)
from kit import ASSETS, INK, LEAF, SHADOW, B, D, L, ball, block, bricks, outlined, rgba, sheet, speckle  # noqa: E402

TOWER_BRICK = ((206, 146, 108), (172, 112, 82), (128, 80, 66))
RUBBLE = ramp5((226, 200, 158), (122, 96, 84))
DOOR = ((168, 106, 66), (128, 76, 52), (86, 50, 44))
GOLD_EARTH = ramp5((238, 206, 146), (120, 84, 62))
STRAW_EARTH = ramp5((236, 212, 142), (150, 118, 74))
HOLE = (43, 35, 64)
WHITE = ((255, 255, 250), (232, 234, 234), (178, 186, 198))
IRONWORK = (56, 52, 72)
TARMAC = ((132, 134, 152), (112, 114, 134), (92, 94, 116))


# ---------------------------------------------------------------- the town


def rubble(art, box, seed, light=0.66):
    """A panel of rough stones set in mortar."""
    x0, y0, x1, y1 = box
    rng = random.Random(seed)
    d = ImageDraw.Draw(art)
    d.rectangle(box, fill=rgba(RUBBLE[1] if light < 0.5 else RUBBLE[2]))
    y = y0
    while y <= y1:
        high = rng.randint(4, 6)
        x = x0 - rng.randrange(4)
        while x <= x1:
            wide = rng.randint(5, 10)
            tone = max(0, min(4, round((light + rng.uniform(-0.18, 0.2)) * 4)))
            a, b, c, e = max(x, x0), y, min(x + wide - 2, x1), min(y + high - 2, y1)
            if c > a and e >= b:
                d.rectangle((a, b, c, e), fill=rgba(RUBBLE[tone]))
                d.line((a, b, c - 1, b), fill=rgba(RUBBLE[min(4, tone + 1)]))
                d.point((c, e), fill=rgba(RUBBLE[max(0, tone - 1)]))
            x += wide
        y += high


def panels(art, x0, x1, tops, seed, light=0.66, inset=0):
    """A chain of rubble panels up a brick wall between x0 and x1, one for each (top, bottom)."""
    for i, (y0, y1) in enumerate(tops):
        rubble(art, (x0 + inset, y0, x1 - inset, y1), f"{seed}{i}", light)
        d = ImageDraw.Draw(art)
        # the brick bites into the stone at its sides
        for y in range(y0 + 3, y1 - 2, 12):
            for x in (x0 + inset, x1 - inset - 2):
                d.rectangle((x, y, x + 2, y + 4), fill=B(TOWER_BRICK if light > 0.5 else (TOWER_BRICK[1], TOWER_BRICK[2], TOWER_BRICK[2])))


def round_door(art, x0, x1, top, foot, seed):
    """A round-arched wooden door in a ring of brick."""
    d = ImageDraw.Draw(art)
    r = (x1 - x0) // 2
    cx = (x0 + x1) // 2
    d.pieslice((x0 - 7, top - 7, x1 + 7, top + 2 * r + 7), 180, 360, fill=INK)
    d.rectangle((x0 - 7, top + r, x1 + 7, foot), fill=INK)
    d.pieslice((x0 - 6, top - 6, x1 + 6, top + 2 * r + 6), 180, 360, fill=L(TOWER_BRICK))
    d.rectangle((x0 - 6, top + r, x1 + 6, foot), fill=B(TOWER_BRICK))
    for i in range(13):
        t = math.pi + math.pi * i / 12
        d.line((cx + (r + 1) * math.cos(t), top + r + (r + 1) * math.sin(t), cx + (r + 6) * math.cos(t), top + r + (r + 6) * math.sin(t)), fill=D(TOWER_BRICK))
    for y in range(top + r + 4, foot, 5):
        d.line((x0 - 6, y, x0 - 2, y), fill=D(TOWER_BRICK))
        d.line((x1 + 2, y, x1 + 6, y), fill=D(TOWER_BRICK))
    d.pieslice((x0 - 1, top - 1, x1 + 1, top + 2 * r + 1), 180, 360, fill=INK)
    d.rectangle((x0 - 1, top + r, x1 + 1, foot), fill=INK)
    d.pieslice((x0, top, x1, top + 2 * r), 180, 360, fill=B(DOOR))
    d.rectangle((x0, top + r, x1, foot), fill=B(DOOR))
    for x in range(x0 + 3, x1, 5):
        high = top + r - round(math.sqrt(max(0, r * r - (x - cx) ** 2)))
        d.line((x, high + 1, x, foot), fill=D(DOOR))
        d.line((x + 1, high + 2, x + 1, foot), fill=L(DOOR))
    d.line((cx, top, cx, foot), fill=INK)
    for y in (top + r + 2, foot - 10):
        d.line((x0, y, x1, y), fill=D(DOOR), width=2)
    d.rectangle((cx + 3, top + r + 10, cx + 4, top + r + 12), fill=(236, 196, 96, 255))


def san_vicente():
    """The church on the square: a square tower of brick, twice the height of its nave, with chains of rough stone up
    it and two bells under a roof almost flat, 224 x 288."""
    art, d = sheet(224, 288)
    foot = 279
    dim = (TOWER_BRICK[1], mix(TOWER_BRICK[1], TOWER_BRICK[2], 0.55), TOWER_BRICK[2])
    # the nave
    bricks(art, (6, 164, 140, foot), TOWER_BRICK, "nave")
    tiles(art, [(16, 136), (140, 136), (140, 160), (1, 160)])
    d = ImageDraw.Draw(art)
    band(d, 2, 140, 160, LIME, 4)
    panels(art, 14, 34, [(172, 200), (208, 236), (244, 264)], "a")
    panels(art, 104, 128, [(172, 200), (208, 236)], "b")
    d = ImageDraw.Draw(art)
    band(d, 5, 140, 204, RUBBLE, 3)
    for x in (56, 78):
        window(d, x, 176, 11, 18, LIME, "round")
    # a lower chapel at its end, under tiles of its own
    bricks(art, (2, 224, 42, foot), TOWER_BRICK, "chapel")
    tiles(art, [(8, 208), (42, 208), (45, 225), (0, 225)], 2)
    panels(art, 8, 36, [(232, 262)], "c")
    d = ImageDraw.Draw(art)
    window(d, 18, 238, 8, 13, LIME)
    round_door(art, 60, 90, 226, foot, "door")
    # the tower: its lit face and its side in shade
    bricks(art, (142, 26, 206, foot), TOWER_BRICK, "tower")
    bricks(art, (207, 26, 221, foot), dim, "side")
    stages = [(94, 116), (122, 146), (158, 182), (188, 212), (222, 244), (250, 268)]
    panels(art, 152, 169, stages, "t")
    panels(art, 180, 197, stages, "u")
    panels(art, 211, 217, stages, "s", 0.4)
    d = ImageDraw.Draw(art)
    for y in (84, 151, 216):
        band(d, 140, 222, y, RUBBLE, 4)
    # two bells side by side
    for x in (152, 178):
        d.rectangle((x - 3, 44, x + 20, 79), fill=L(TOWER_BRICK))
        d.pieslice((x - 3, 32, x + 20, 56), 180, 360, fill=L(TOWER_BRICK))
        for i in range(9):
            t = math.pi + math.pi * i / 8
            d.line((x + 8.5 + 9 * math.cos(t), 44 + 9 * math.sin(t), x + 8.5 + 11 * math.cos(t), 44 + 11 * math.sin(t)), fill=D(TOWER_BRICK))
        d.rectangle((x, 45, x + 17, 79), fill=rgba(HOLE))
        d.pieslice((x, 36, x + 17, 53), 180, 360, fill=rgba(HOLE))
        d.line((x, 48, x + 17, 48), fill=rgba((96, 72, 72)), width=2)
        d.polygon([(x + 6, 50), (x + 11, 50), (x + 14, 62), (x + 3, 62)], fill=rgba((206, 158, 76)))
        d.line((x + 6, 51, x + 5, 61), fill=rgba((250, 214, 130)), width=2)
        d.line((x + 3, 63, x + 14, 63), fill=rgba((140, 96, 58)))
        d.rectangle((x + 8, 64, x + 9, 66), fill=rgba((140, 96, 58)))
        for bar in range(x, x + 18, 3):
            d.line((bar, 71, bar, 79), fill=rgba((108, 104, 128)))
        d.line((x, 70, x + 17, 70), fill=rgba((150, 146, 168)))
    d.rectangle((212, 48, 217, 78), fill=rgba(HOLE))
    d.pieslice((212, 44, 217, 52), 180, 360, fill=rgba(HOLE))
    for x in (157, 184):
        d.rectangle((x - 1, 125, x + 9, 137), fill=L(TOWER_BRICK))
        d.rectangle((x, 126, x + 8, 136), fill=rgba(HOLE))
        d.line((x, 126, x, 136), fill=INK)
    # the eaves and the flat roof
    d.rectangle((138, 20, 223, 26), fill=INK)
    for x in range(139, 223, 4):
        d.rectangle((x, 21, x + 2, 25), fill=L(TOWER_BRICK) if x < 206 else B(TOWER_BRICK))
    tiles(art, [(160, 8), (200, 8), (223, 19), (137, 19)], 1)
    d = ImageDraw.Draw(art)
    d.line((180, 0, 180, 9), fill=INK)
    d.line((177, 3, 183, 3), fill=INK)
    # the socle, the pavement at its foot and the step of the door
    ashlar(art, (2, 270, 57, foot), RUBBLE, "socle", 0.7, 5, 12)
    ashlar(art, (97, 270, 221, foot), RUBBLE, "socle2", 0.66, 5, 12, 0.2)
    d = ImageDraw.Draw(art)
    d.rectangle((52, 277, 98, 281), fill=rgba(LIME[4]))
    d.line((52, 281, 98, 281), fill=rgba(LIME[1]))
    return under(outlined(art), lambda s: s.rectangle((2, 276, 223, 287), fill=SHADOW))


# ---------------------------------------------------------------- the view


VEGA = [(196, 176, 112), (208, 188, 124), (184, 164, 100), (220, 202, 140)]
WOODS = [(40, 74, 60), (54, 94, 66), (76, 122, 74), (108, 154, 90)]
VIEW_WIDE, VIEW_HIGH = 672, 832


def small_tree(d, x, y, r, shade):
    """A round tree seen from far above, with its shade to the right."""
    d.ellipse((x - r + 2, y - r + 3, x + r + 3, y + r + 3), fill=rgba((112, 104, 78)))
    d.ellipse((x - r, y - r, x + r, y + r), fill=rgba(WOODS[shade]))
    d.ellipse((x - r, y - r, x + r - 2, y + r - 2), fill=rgba(WOODS[shade + 1]))
    d.point((x - 1, y - r + 1), fill=rgba(WOODS[min(3, shade + 2)]))
    d.point((x - 2, y - r + 2), fill=rgba(WOODS[min(3, shade + 2)]))


def airliner(tail):
    """A white airliner seen from above, 48 x 56, with one plain colour on its tail."""
    art, d = sheet(48, 56)
    d.polygon([(24, 18), (2, 36), (2, 40), (24, 31), (45, 40), (45, 36)], fill=B(WHITE))
    d.line((3, 36, 22, 21), fill=L(WHITE))
    d.line((3, 40, 23, 31), fill=D(WHITE))
    d.line((25, 31, 44, 40), fill=D(WHITE))
    for x in (12, 34):
        d.rectangle((x, 25, x + 2, 31), fill=D(WHITE))
        d.point((x, 25), fill=INK)
        d.point((x + 2, 25), fill=INK)
    d.polygon([(24, 42), (15, 50), (15, 52), (24, 49), (32, 52), (32, 50)], fill=B(WHITE))
    d.rectangle((21, 6, 26, 50), fill=B(WHITE))
    d.ellipse((21, 1, 26, 12), fill=B(WHITE))
    d.line((21, 6, 21, 49), fill=L(WHITE))
    d.line((22, 3, 22, 49), fill=L(WHITE))
    d.line((26, 7, 26, 49), fill=D(WHITE))
    d.rectangle((22, 5, 25, 6), fill=rgba((72, 96, 136)))
    d.rectangle((22, 43, 25, 52), fill=rgba(tail))
    d.line((22, 43, 22, 52), fill=rgba(mix(tail, (255, 255, 255), 0.4)))
    return outlined(art)


def shaded(plane, far=5):
    """`plane` over its own shade on the runway."""
    big = Image.new("RGBA", (plane.width + far, plane.height + far), (0, 0, 0, 0))
    dark = Image.new("RGBA", plane.size, (*INK[:3], 70))
    dark.putalpha(plane.getchannel("A").point(lambda a: 80 if a else 0))
    big.alpha_composite(dark, (far, far))
    big.alpha_composite(plane)
    return big


def strip(art, x0, x1, seed):
    """A runway going up the picture: its edges, its broken middle line and its rows of lamps."""
    d = ImageDraw.Draw(art)
    d.rectangle((x0 - 3, 0, x1 + 3, VIEW_HIGH), fill=rgba((168, 158, 118)))
    d.rectangle((x0, 0, x1, VIEW_HIGH), fill=B(TARMAC))
    speckle(art, (x0, 0, x1, VIEW_HIGH - 1), [TARMAC[0], TARMAC[2]], 0.05, seed)
    d.line((x0, 0, x0, VIEW_HIGH), fill=L(TARMAC))
    for x in (x0 + 3, x1 - 3):
        d.line((x, 0, x, VIEW_HIGH), fill=(236, 234, 222, 255))
    mid = (x0 + x1) // 2
    for y in range(4, VIEW_HIGH, 26):
        d.rectangle((mid, y, mid + 1, y + 13), fill=(244, 242, 230, 255))
    for y in range(0, VIEW_HIGH, 16):
        for x in (x0 - 2, x1 + 2):
            d.point((x, y + 6), fill=(255, 238, 150, 255))
            d.point((x, y + 7), fill=(206, 170, 90, 255))


def shed(d, x, y, wide, deep, roof, face=5):
    """A works shed seen from high up: its ribbed roof and a strip of its front."""
    d.rectangle((x + 3, y + 3, x + wide + 3, y + deep + face + 2), fill=rgba((122, 110, 84)))
    d.rectangle((x, y, x + wide, y + deep + face), fill=INK)
    d.rectangle((x + 1, y + 1, x + wide - 1, y + deep), fill=B(roof))
    d.line((x + 1, y + 1, x + wide - 1, y + 1), fill=L(roof))
    for at in range(x + 4, x + wide - 1, 4):
        d.line((at, y + 2, at, y + deep), fill=D(roof))
    d.rectangle((x + 1, y + deep + 1, x + wide - 1, y + deep + face - 1), fill=rgba((224, 218, 202)))
    d.rectangle((x + wide // 2 - 1, y + deep + 2, x + wide // 2 + 1, y + deep + face - 1), fill=rgba((92, 104, 132)))


def terminal(art, x, y0, y1):
    """The long terminal: a low hall whose roof goes up and down in waves along it."""
    d = ImageDraw.Draw(art)
    d.rectangle((x + 4, y0 + 5, x + 48, y1 + 6), fill=rgba((128, 116, 92)))
    d.rectangle((x - 1, y0 - 1, x + 44, y1 + 1), fill=INK)
    ramp = ramp5((255, 248, 224), (176, 146, 104))
    px = art.load()
    for y in range(y0, y1 + 1):
        light = 0.62 + 0.34 * math.sin((y - y0) / 22 * 2 * math.pi)
        for at in range(x, x + 44):
            px[at, y] = toned(ramp, light - 0.25 * (at > x + 33), at, y)
    for y in range(y0 + 5, y1, 22):
        d.ellipse((x + 18, y, x + 24, y + 4), fill=rgba((120, 168, 200)))
    for at, inner in ((x - 5, x), (x + 44, x + 48)):
        d.rectangle((at, y0 + 3, inner, y1 - 3), fill=rgba((104, 142, 178)))
        for y in range(y0 + 3, y1 - 3, 6):
            d.line((at, y, inner, y), fill=rgba((66, 86, 124)))


def far_tower(d, x, foot, high, tones):
    """One of the four slim towers at the edge of the city."""
    d.rectangle((x + 3, foot - 2, x + 16, foot + 3), fill=rgba((126, 122, 112)))
    d.rectangle((x - 1, foot - high - 1, x + 11, foot + 1), fill=INK)
    d.rectangle((x, foot - high, x + 10, foot), fill=rgba(tones[1]))
    d.rectangle((x, foot - high, x + 3, foot), fill=rgba(tones[0]))
    d.rectangle((x + 8, foot - high, x + 10, foot), fill=rgba(tones[2]))
    for y in range(foot - high + 4, foot, 4):
        d.line((x, y, x + 10, y), fill=rgba(tones[2]))


def vega():
    """What is seen from the edge of the plateau: the ochre face falling away, the Jarama in its dark wood, sheds, the
    runways with aeroplanes waiting, the wavy terminal and, at the far side, the first blocks and the four towers of
    Madrid. It joins itself from top to bottom, 672 x 832."""
    art, d = sheet(VIEW_WIDE, VIEW_HIGH)
    r = random.Random("vega")
    turn = 2 * math.pi / VIEW_HIGH
    d.rectangle((0, 0, VIEW_WIDE, VIEW_HIGH), fill=rgba(VEGA[0]))
    speckle(art, (0, 0, VIEW_WIDE - 1, VIEW_HIGH - 1), VEGA[1:3], 0.12, "vega")
    d = ImageDraw.Draw(art)
    # fields and their edges between the runways
    for x0, x1, y0, y1, tone in ((440, 540, 200, 330, 3), (440, 540, 540, 660, 2)):
        d.rectangle((x0, y0, x1, y1), fill=rgba(VEGA[tone]))
        for y in range(y0 + 2, y1, 5):
            d.line((x0, y, x1, y), fill=rgba(mix(VEGA[tone], (150, 126, 74), 0.25)))
    # the city, far off
    for y in range(-10, VIEW_HIGH, 26):
        for x in range(-6, 128, 30):
            if (x > 74 and 330 < y < 520) or r.random() < 0.14:
                continue
            wide, deep = r.randint(17, 24), r.randint(9, 13)
            tone = r.choice((((222, 142, 104), (190, 104, 80), (146, 74, 66)), ((236, 222, 196), (208, 190, 162), (160, 142, 126)), ((214, 214, 216), (178, 180, 188), (130, 132, 150))))
            at = (x + r.randrange(4), y + r.randrange(4))
            for lift in (0, VIEW_HIGH):
                shed(d, at[0], at[1] + lift, wide, deep, tone, 9)
    for i, (x, high) in enumerate(((66, 74), (82, 82), (98, 78), (114, 86))):
        far_tower(d, x, 476 + i * 9, high, (((206, 226, 240), (144, 176, 206), (88, 112, 152)), ((232, 226, 214), (188, 182, 178), (128, 124, 138)))[i % 2])
    # a road, then the far runway, the terminal and the near runways
    d.rectangle((140, 0, 151, VIEW_HIGH), fill=rgba((150, 148, 156)))
    d.line((145, 0, 145, VIEW_HIGH), fill=(236, 234, 222, 255))
    strip(art, 176, 212, "far runway")
    d = ImageDraw.Draw(art)
    d.rectangle((228, 118, 366, 700), fill=rgba((172, 170, 170)))
    speckle(art, (228, 118, 366, 700), [(184, 182, 180), (158, 156, 160)], 0.06, "apron")
    terminal(art, 274, 150, 660)
    d = ImageDraw.Draw(art)
    d.rectangle((336, 730, 344, 790), fill=INK)
    d.polygon([(328, 716), (352, 716), (346, 734), (334, 734)], fill=INK)
    d.rectangle((337, 732, 343, 789), fill=rgba((232, 226, 214)))
    d.polygon([(330, 717), (350, 717), (345, 732), (335, 732)], fill=rgba((112, 156, 190)))
    d.line((330, 717, 350, 717), fill=rgba((200, 226, 240)), width=2)
    strip(art, 388, 424, "middle runway")
    for y in (90, 392, 690):
        d = ImageDraw.Draw(art)
        d.polygon([(424, y), (566, y + 46), (566, y + 60), (424, y + 14)], fill=B(TARMAC))
        d.line((426, y + 7, 564, y + 52), fill=(240, 206, 96, 255))
    strip(art, 564, 598, "near runway")
    tails = ((206, 84, 74), (76, 132, 190), (240, 184, 72), (92, 158, 118), (150, 98, 168))
    planes = [(236, 180), (236, 262), (236, 344), (236, 470), (236, 580), (322, 214), (322, 318), (322, 430), (322, 540),
              (170, 380), (382, 40), (382, 610), (557, 40), (557, 262), (557, 330), (557, 398), (557, 560), (557, 740)]
    for i, (x, y) in enumerate(planes):
        art.alpha_composite(shaded(airliner(tails[i % 5])), (x, y))
    # the river in its wood
    d = ImageDraw.Draw(art)
    river = [(round(620 + 4 * math.sin(3 * turn * y) + 2 * math.sin(7 * turn * y)), y) for y in range(VIEW_HIGH + 1)]
    for x, y in river:
        d.line((x - 7, y, x + 7, y), fill=rgba((96, 122, 78)))
    grove = [(r.randrange(607, 637), r.randrange(VIEW_HIGH), r.randint(3, 4), r.randrange(2)) for _ in range(330)]
    for x, y, size, tone in sorted(grove, key=lambda t: t[1]):
        bed = river[y][0]
        if abs(x - bed) < 4 + size:
            continue
        for lift in (-VIEW_HIGH, 0, VIEW_HIGH):
            small_tree(d, x, y + lift, size, tone)
    for x, y in river:
        d.line((x - 5, y, x + 5, y), fill=rgba((56, 96, 146)))
        d.line((x - 4, y, x + 4, y), fill=rgba((92, 156, 206)))
        if y % 9 < 5:
            d.line((x - 2 + y % 3, y, x + y % 3, y), fill=rgba((158, 208, 234)))
    # the face of the plateau, ribbed by the rain
    px = art.load()
    ribs = [(k, r.uniform(0, 6.28), r.uniform(0.3, 1)) for k in (9, 17, 31, 52)]
    for y in range(VIEW_HIGH):
        rib = sum(w * math.sin(k * turn * y + p) for k, p, w in ribs) / 2.4
        edge = 634 + round(3 * rib)
        for x in range(edge, VIEW_WIDE):
            t = (x - edge) / (VIEW_WIDE - edge)
            deep = sum(w * math.sin(k * turn * (y + 9 * t) + p) for k, p, w in ribs) / 2.4
            light = 0.34 + 0.42 * t + 0.30 * deep * (1 - 0.5 * t)
            if 0.46 < t < 0.50 or 0.78 < t < 0.81:
                light -= 0.2
            elif 0.50 <= t < 0.56 or 0.81 <= t < 0.86:
                light += 0.12
            px[x, y] = toned(GOLD_EARTH, light, x, y)
    d = ImageDraw.Draw(art)
    for _ in range(64):
        x, y = r.randrange(640, 664), r.randrange(4, VIEW_HIGH - 6)
        small = r.randint(1, 2)
        d.ellipse((x - small, y - small, x + small + 1, y + small), fill=rgba((112, 122, 70)))
        d.point((x - small, y - small + 1), fill=rgba((158, 162, 94)))
    d.line((VIEW_WIDE - 2, 0, VIEW_WIDE - 2, VIEW_HIGH), fill=rgba(GOLD_EARTH[4]))
    d.line((VIEW_WIDE - 1, 0, VIEW_WIDE - 1, VIEW_HIGH), fill=rgba((172, 150, 92)))
    return art.convert("RGB").quantize(200, dither=Image.Dither.NONE).convert("RGBA")


def ironwork(d, x0, x1, top, foot):
    """The rail of a balcony: uprights between two bars, over a slab."""
    d.rectangle((x0, top, x1, foot), fill=rgba((74, 58, 66)))
    for x in range(x0 + 1, x1, 3):
        d.line((x, top + 1, x, foot - 1), fill=rgba((132, 130, 150)))
    d.line((x0, top, x1, top), fill=rgba((168, 166, 186)))
    d.line((x0, foot, x1, foot), fill=INK)


def french_window(d, x, y, w, h):
    """A tall window in a white surround, with its leaves and a line of light."""
    d.rectangle((x - 4, y - 5, x + w + 3, y + h - 1), fill=rgba(LISBON[4]))
    d.line((x + w + 3, y - 4, x + w + 3, y + h - 1), fill=rgba(LISBON[2]))
    d.line((x - 4, y - 1, x + w + 3, y - 1), fill=rgba(LISBON[2]))
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=rgba(GLASS[0]))
    d.rectangle((x + 1, y + 1, x + w - 2, y + h - 2), fill=rgba(GLASS[2]))
    d.rectangle((x + 1, y + 1, x + w - 2, y + h // 3), fill=rgba(GLASS[1]))
    d.line((x + 2, y + h - 4, x + w // 2 - 1, y + h // 2), fill=rgba(GLASS[4]))
    d.line((x + w // 2, y, x + w // 2, y + h - 1), fill=rgba(LISBON[3]))


def town_hall():
    """The town hall on the square: long and low, white below and brick above, one iron balcony from end to end, and in
    the middle a gable of white curves with the clock and a bell on top, 256 x 192."""
    art, d = sheet(256, 192)
    foot, eaves = 183, 82
    bricks(art, (4, eaves, 251, 132), RED_BRICK, "upper")
    tiles(art, [(14, 62), (241, 62), (255, 78), (0, 78)])
    d = ImageDraw.Draw(art)
    band(d, 1, 254, 78, LISBON, 5)
    d.rectangle((4, 133, 251, foot), fill=rgba(LISBON[4]))
    speckle(art, (4, 134, 251, foot), [LISBON[3]], 0.05, "white")
    d = ImageDraw.Draw(art)
    d.rectangle((230, 134, 251, foot), fill=rgba(LISBON[3]))
    for x0, x1 in ((4, 10), (245, 251)):
        for y in range(eaves + 3, 132, 10):
            d.rectangle((x0, y, x1, y + 5), fill=rgba(LISBON[4]))
            d.line((x0, y + 5, x1, y + 5), fill=rgba(LISBON[2]))
    # the gable: steps and curves edged in white
    half = [(26, 13), (30, 14), (31, 22), (38, 23), (41, 27), (46, 33), (47, 41), (58, 42), (62, 45), (82, 46), (132, 46)]
    gable = [(128 - w, y) for y, w in half] + [(128 + w, y) for y, w in reversed(half)]
    d.polygon(gable, fill=rgba(LISBON[4]))
    inner = Image.new("L", art.size, 0)
    ImageDraw.Draw(inner).polygon([(128 - w + 6, y + 6) for y, w in half] + [(128 + w - 6, y + 6) for y, w in reversed(half)], fill=255)
    face = Image.new("RGBA", art.size, (0, 0, 0, 0))
    bricks(face, (70, 26, 186, 132), RED_BRICK, "gable")
    art.paste(face, (0, 0), inner)
    d = ImageDraw.Draw(art)
    for (ya, a), (yb, b) in zip(half, half[1:]):
        d.line((128 + a, ya, 128 + b, yb), fill=rgba(LISBON[2]), width=2)
    for x in (128 - 23, 128 + 23, 128 - 42, 128 + 42):
        y = 25 if abs(x - 128) == 23 else 40
        d.rectangle((x - 3, y - 2, x + 3, y + 4), fill=rgba(LISBON[4]))
        ball(d, (x - 3, y - 8, x + 3, y - 2), (LISBON[4], LISBON[3], LISBON[1]))
    d.ellipse((111, 38, 145, 72), fill=rgba(LISBON[3]))
    clock_face(d, 128, 55, 14)
    # the bell in its iron frame
    d.rectangle((117, 23, 139, 27), fill=rgba(LISBON[3]))
    for x in (120, 136):
        d.line((x, 8, x, 23), fill=INK, width=2)
    d.arc((120, 0, 137, 16), 180, 360, fill=INK, width=2)
    d.line((128, 0, 128, 7), fill=INK)
    d.polygon([(126, 8), (131, 8), (134, 19), (123, 19)], fill=rgba((214, 166, 80)))
    d.line((126, 9, 125, 18), fill=rgba((252, 220, 140)), width=2)
    d.line((123, 20, 134, 20), fill=rgba((140, 96, 58)))
    # the upper windows and the balcony
    for x in (22, 52, 182 + 10, 222):
        french_window(d, x, 94, 14, 37)
    for x in (94, 121, 148):
        french_window(d, x, 94, 14, 37)
    ironwork(d, 2, 253, 117, 133)
    d.rectangle((2, 134, 253, 137), fill=rgba(LISBON[2]))
    d.line((2, 138, 253, 138), fill=rgba(LISBON[1]))
    # the ground floor: barred windows, and the doors under a lintel of brick
    for x in (20, 50, 192, 222):
        d.rectangle((x - 3, 146, x + 18, 173), fill=B(RED_BRICK))
        d.line((x - 3, 146, x + 18, 146), fill=L(RED_BRICK))
        d.rectangle((x, 149, x + 15, 170), fill=rgba(GLASS[1]))
        d.line((x + 2, 166, x + 8, 152), fill=rgba(GLASS[3]))
        for bar in range(x + 1, x + 15, 4):
            d.line((bar, 149, bar, 170), fill=INK)
        d.line((x, 159, x + 15, 159), fill=INK)
        d.rectangle((x - 4, 172, x + 19, 174), fill=rgba(LISBON[2]))
    d.rectangle((92, 142, 164, foot), fill=B(RED_BRICK))
    d.line((92, 142, 164, 142), fill=L(RED_BRICK))
    for x in range(94, 164, 6):
        d.line((x, 143, x, 148), fill=D(RED_BRICK))
    d.rectangle((98, 149, 158, foot), fill=INK)
    for x in (100, 120, 140):
        d.rectangle((x, 151, x + 17, foot), fill=B(DOOR) if x != 120 else rgba(GLASS[2]))
        if x != 120:
            for y in (154, 165):
                d.rectangle((x + 3, y, x + 14, y + 8), fill=D(DOOR))
                d.line((x + 3, y + 8, x + 14, y + 8), fill=L(DOOR))
        else:
            d.line((x + 8, 151, x + 8, foot), fill=INK, width=2)
            d.line((x + 2, 176, x + 6, 160), fill=rgba(GLASS[4]))
            d.line((x + 12, 176, x + 16, 160), fill=rgba(GLASS[4]))
    # plain pennants, one colour each
    for x, c in ((107, (236, 92, 84)), (128, (252, 206, 84)), (149, (126, 200, 120))):
        d.line((x, 112, x, 140), fill=rgba((214, 218, 226)), width=2)
        d.polygon([(x + 2, 112), (x + 10, 116), (x + 8, 128), (x + 2, 131)], fill=rgba(c))
        d.line((x + 5, 114, x + 5, 129), fill=rgba(mix(c, INK[:3], 0.25)))
    ashlar(art, (4, 178, 91, foot), LIME, "socle", 0.5, 6, 14)
    ashlar(art, (165, 178, 251, foot), LIME, "socle2", 0.45, 6, 14)
    return under(outlined(art), lambda s: s.rectangle((2, 180, 255, 191), fill=SHADOW))


def panel_ball(art, cx, cy, r, floor):
    """A white dome of flat triangles, cut at `floor`."""
    px = art.load()
    ramp = ramp5((255, 255, 250), (128, 142, 166))
    for y in range(cy - r, floor + 1):
        for x in range(cx - r, cx + r + 1):
            nx, ny = (x - cx) / r, (y - cy) / r
            if nx * nx + ny * ny > 1:
                continue
            nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
            px[x, y] = toned(ramp, 0.42 + 0.62 * (-0.45 * nx - 0.55 * ny + 0.42 * nz), x, y)
    seam = rgba((164, 176, 194))
    d = ImageDraw.Draw(art)
    rows = [(-78, 1), (-50, 5), (-22, 7), (6, 8), (32, 7), (56, 6)]
    spots = []
    for i, (lat, count) in enumerate(rows):
        t = math.radians(lat)
        line = []
        for k in range(count):
            lon = 0 if count == 1 else math.radians(-84 + 168 * k / (count - 1))
            line.append((cx + r * math.cos(t) * math.sin(lon), cy + r * math.sin(t)))
        spots.append(line)
    layer = Image.new("RGBA", art.size, (0, 0, 0, 0))
    s = ImageDraw.Draw(layer)
    for a, b in zip(spots, spots[1:]):
        s.line(b, fill=seam)
        for p in a:
            near = sorted(b, key=lambda q: abs(q[0] - p[0]))[:2 if len(a) > 1 else 5]
            for q in near:
                s.line((*p, *q), fill=seam)
    lx, ax = layer.load(), art.load()
    for y in range(cy - r + 1, floor):
        for x in range(cx - r + 1, cx + r):
            if lx[x, y][3] and (x - cx) ** 2 + (y - cy) ** 2 < (r - 1) ** 2:
                ax[x, y] = lx[x, y]
    d.ellipse((cx - round(r * 0.5), cy - round(r * 0.66), cx - round(r * 0.26), cy - round(r * 0.5)), fill=(255, 255, 255, 255))


def radome():
    """The radar on the plateau: a great white ball of triangles on a short drum of concrete, with a red lamp on top,
    112 x 136."""
    art, d = sheet(112, 136)
    concrete = ramp5((226, 220, 206), (118, 112, 118))
    for y0, y1, x0, x1 in ((108, 127, 22, 90),):
        for x in range(x0, x1 + 1):
            n = (x - 56) / 34
            for y in range(y0, y1 + 1):
                art.putpixel((x, y), toned(concrete, 0.74 - 0.5 * max(0, n + 0.2) - 0.1 * (y in (113, 120)), x, y))
    d.rectangle((48, 111, 60, 127), fill=INK)
    d.rectangle((49, 112, 59, 127), fill=rgba((86, 122, 146)))
    d.line((49, 112, 59, 112), fill=rgba((148, 186, 204)))
    d.point((57, 120), fill=(250, 214, 120, 255))
    d.polygon([(70, 122), (75, 113), (80, 122)], fill=INK)
    d.polygon([(72, 121), (75, 115), (78, 121)], fill=(250, 204, 40, 255))
    d.line((75, 117, 75, 119), fill=INK)
    panel_ball(art, 56, 60, 50, 105)
    d = ImageDraw.Draw(art)
    d.rectangle((24, 104, 88, 109), fill=INK)
    d.rectangle((25, 105, 87, 108), fill=rgba(concrete[3]))
    d.line((25, 105, 87, 105), fill=rgba(concrete[4]))
    d.rectangle((54, 5, 58, 11), fill=rgba((92, 92, 112)))
    d.ellipse((52, 1, 60, 8), fill=rgba((214, 64, 60)))
    d.ellipse((53, 2, 56, 5), fill=rgba((255, 178, 156)))
    return under(outlined(art), lambda s: s.ellipse((10, 116, 110, 135), fill=SHADOW))


def control_room():
    """The old control room of a small airfield: a long white hall, a glass cab whose panes lean outwards on its stem, a
    white ball and a wind sock on the roof, 224 x 208."""
    art, d = sheet(224, 208)
    foot = 199
    wall = ramp5((255, 252, 242), (156, 160, 172))
    slab = ramp5((206, 206, 212), (82, 86, 108))
    # the stem of the cab, behind the hall
    ashlar(art, (36, 78, 84, 140), wall, "stem", 0.86, 12, 60, 0.35)
    d = ImageDraw.Draw(art)
    for y in (90, 104, 118):
        d.rectangle((54, y, 64, y + 6), fill=rgba(GLASS[1]))
        d.line((54, y, 64, y), fill=rgba(GLASS[3]))
    # the hall
    ashlar(art, (6, 136, 217, foot), wall, "hall", 0.88, 16, 90, 0.18)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 126, 223, 135), fill=rgba(slab[2]))
    d.rectangle((0, 126, 223, 128), fill=rgba(slab[4]))
    d.line((0, 135, 223, 135), fill=rgba(slab[0]))
    d.rectangle((6, 136, 217, 138), fill=rgba(wall[1]))
    # the cab: a floor, eight leaning panes and a dark roof
    d.polygon([(28, 72), (92, 72), (86, 80), (34, 80)], fill=rgba(slab[3]))
    d.line((34, 80, 86, 80), fill=rgba(slab[0]))
    d.polygon([(18, 40), (102, 40), (90, 70), (30, 70)], fill=rgba(GLASS[2]))
    d.polygon([(18, 40), (102, 40), (98, 50), (22, 50)], fill=rgba(GLASS[1]))
    for a, b in ((22, 33), (36, 43), (58, 58), (62, 62), (84, 77)):
        d.line((a + 6, 42, b + 4, 69), fill=rgba(GLASS[3]))
        d.line((a + 7, 42, b + 5, 69), fill=rgba(GLASS[4]))
    for a, b in ((18, 30), (36, 42), (60, 60), (84, 78), (102, 90)):
        d.line((a, 40, b, 70), fill=rgba(wall[4]), width=3)
        d.line((a + 2, 40, b + 2, 70), fill=rgba(wall[1]))
    d.rectangle((28, 69, 92, 73), fill=rgba(wall[4]))
    d.line((28, 74, 92, 74), fill=rgba(wall[0]))
    d.polygon([(24, 30), (96, 30), (106, 41), (14, 41)], fill=rgba((74, 79, 95)))
    d.line((24, 30, 96, 30), fill=rgba((146, 152, 172)), width=2)
    d.line((14, 41, 106, 41), fill=INK)
    d.rectangle((44, 24, 76, 30), fill=rgba((98, 104, 124)))
    d.line((44, 24, 76, 24), fill=rgba((160, 166, 186)))
    for x, top in ((50, 6), (70, 0)):
        d.line((x, top, x, 24), fill=INK, width=2)
        for i in range(3):
            d.line((x - 5 + i, top + 4 + i * 4, x + 6 - i, top + 4 + i * 4), fill=INK)
    d.ellipse((58, 17, 64, 23), fill=rgba((214, 64, 60)))
    d.ellipse((59, 18, 61, 20), fill=rgba((255, 178, 156)))
    # the ball on the roof and the wind sock
    d.rectangle((160, 116, 186, 127), fill=rgba(slab[2]))
    d.line((160, 116, 186, 116), fill=rgba(slab[4]))
    panel_ball(art, 173, 97, 24, 116)
    d = ImageDraw.Draw(art)
    d.line((108, 78, 108, 127), fill=INK, width=3)
    d.line((108, 79, 108, 126), fill=rgba((206, 210, 222)))
    sock = [(109, 78, 90), (116, 79, 90), (123, 81, 91), (130, 83, 92), (136, 86, 93)]
    for i, ((x, a, b), (u, v, w)) in enumerate(zip(sock, sock[1:])):
        tone = ((224, 122, 58), (250, 244, 232))[i % 2]
        d.polygon([(x, a), (u, v), (u, w), (x, b)], fill=rgba(tone))
        d.line((x, b, u, w), fill=rgba(mix(tone, INK[:3], 0.35)))
        d.line((x, a, u, v), fill=rgba(mix(tone, (255, 255, 255), 0.4)))
    # the front: a long window, the door and a blue band
    d.rectangle((6, 144, 217, 149), fill=rgba((88, 138, 184)))
    d.line((6, 144, 217, 144), fill=rgba((150, 194, 226)))
    for x0, x1 in ((16, 82), (142, 208)):
        d.rectangle((x0 - 2, 155, x1 + 2, 181), fill=INK)
        d.rectangle((x0, 157, x1, 179), fill=rgba(GLASS[1]))
        d.rectangle((x0, 157, x1, 163), fill=rgba(GLASS[0]))
        for x in range(x0, x1, 17):
            d.polygon([(x + 3, 178), (x + 8, 178), (x + 14, 164), (x + 10, 164)], fill=rgba(GLASS[3]))
            d.rectangle((x + 15, 157, x + 16, 179), fill=rgba(wall[3]))
        d.rectangle((x0 - 3, 181, x1 + 3, 183), fill=rgba(slab[3]))
    d.rectangle((90, 150, 134, foot), fill=rgba(slab[3]))
    d.rectangle((84, 146, 140, 151), fill=rgba(slab[2]))
    d.line((84, 146, 140, 146), fill=rgba(slab[4]))
    d.line((84, 152, 140, 152), fill=rgba(slab[0]))
    d.rectangle((97, 157, 127, foot), fill=INK)
    for x in (98, 113):
        d.rectangle((x, 158, x + 13, foot), fill=rgba((92, 126, 160)))
        d.rectangle((x + 2, 161, x + 11, 178), fill=rgba(GLASS[1]))
        d.line((x + 4, 176, x + 9, 164), fill=rgba(GLASS[4]))
        d.line((x, 158, x, foot), fill=rgba((150, 184, 208)))
    d.rectangle((110, 180, 111, 186), fill=(236, 206, 120, 255))
    d.rectangle((114, 180, 115, 186), fill=(236, 206, 120, 255))
    ashlar(art, (6, 190, 89, foot), slab, "s1", 0.6, 9, 22)
    ashlar(art, (135, 190, 217, foot), slab, "s2", 0.5, 9, 22)
    return under(outlined(art), lambda s: s.rectangle((4, 196, 223, 207), fill=SHADOW))


def water_tank():
    """The round water tank over the main street: a fat drum on slim pillars, with the sky under it, 72 x 144."""
    art, d = sheet(72, 144)
    drum = ramp5((248, 244, 228), (142, 134, 136))
    pillar = ((206, 198, 184), (164, 156, 148), (112, 104, 110))
    for x in (26, 42):
        d.rectangle((x, 62, x + 3, 120), fill=D(pillar))
    d.line((14, 96, 57, 78), fill=D(pillar), width=2)
    for x in (12, 32, 53):
        d.rectangle((x, 62, x + 6, 134), fill=B(pillar))
        d.line((x, 62, x, 134), fill=L(pillar), width=2)
        d.line((x + 6, 62, x + 6, 134), fill=D(pillar))
        d.rectangle((x - 2, 130, x + 8, 136), fill=B(pillar))
        d.line((x - 2, 130, x + 8, 130), fill=L(pillar))
    for y in (84, 108):
        d.rectangle((12, y, 59, y + 3), fill=B(pillar))
        d.line((12, y, 59, y), fill=L(pillar))
        d.line((12, y + 4, 59, y + 4), fill=D(pillar))
    for x in range(4, 68):
        n = (x - 35.5) / 32
        bow = round(5 * math.sqrt(max(0, 1 - n * n)))
        for y in range(16, 60 + bow):
            light = 0.86 - 0.62 * max(0, n + 0.3) - 0.34 * max(0, -n - 0.45)
            if 26 + bow <= y <= 28 + bow or 48 + bow <= y <= 50 + bow:
                light -= 0.2
            art.putpixel((x, y), toned(drum, light, x, y))
    d = ImageDraw.Draw(art)
    d.ellipse((2, 6, 69, 26), fill=INK)
    d.ellipse((3, 7, 68, 24), fill=rgba(drum[2]))
    d.ellipse((5, 8, 64, 21), fill=rgba(drum[4]))
    d.ellipse((30, 10, 42, 16), fill=rgba(drum[1]))
    d.rectangle((33, 6, 39, 13), fill=rgba(drum[3]))
    for x, y0, y1 in ((20, 36, 54), (47, 58, 63), (54, 34, 50)):
        d.line((x, y0, x, y1), fill=rgba((190, 128, 88)))
        d.line((x + 1, y0 + 4, x + 1, y1 - 3), fill=rgba((214, 164, 122)))
    for x in (60, 65):
        d.line((x, 26, x, 130), fill=INK)
    for y in range(30, 130, 6):
        d.line((60, y, 65, y), fill=rgba((92, 88, 108)))
    return under(outlined(art), lambda s: s.ellipse((4, 126, 71, 143), fill=SHADOW))


def post_box():
    """A post box: a yellow pillar with a round cap and its slot, and nothing written on it, 32 x 32."""
    art, d = sheet(32, 32)
    paint = ramp5((255, 240, 120), (196, 128, 26))
    for x in range(9, 23):
        n = (x - 15.5) / 7
        for y in range(7, 28):
            art.putpixel((x, y), toned(paint, 0.88 - 0.7 * max(0, n + 0.1) - 0.3 * max(0, -n - 0.5), x, y))
    d.ellipse((7, 1, 24, 10), fill=rgba(paint[2]))
    d.ellipse((8, 1, 21, 8), fill=rgba(paint[3]))
    d.ellipse((10, 2, 15, 4), fill=rgba(paint[4]))
    d.line((7, 8, 24, 8), fill=rgba(paint[1]))
    d.rectangle((11, 11, 19, 13), fill=INK)
    d.line((11, 14, 19, 14), fill=rgba(paint[4]))
    d.rectangle((12, 17, 18, 22), fill=rgba((250, 246, 226)))
    d.line((13, 19, 17, 19), fill=rgba((172, 160, 150)))
    d.rectangle((7, 27, 24, 29), fill=rgba(paint[1]))
    d.line((7, 27, 24, 27), fill=rgba(paint[3]))
    return under(outlined(art), lambda s: s.ellipse((6, 25, 31, 31), fill=SHADOW))


def slabs(seed, tones, band_tones):
    """A square's paving, four tiles a side: slabs of 16 with bands of another stone crossing it."""
    art, d = sheet(128, 128)
    rng = random.Random(seed)
    for y in range(0, 128, 16):
        for x in range(0, 128, 16):
            ramp = band_tones if x < 16 or y < 16 else tones
            tone = ramp[rng.choice((1, 1, 2, 2, 3))]
            d.rectangle((x, y, x + 15, y + 15), fill=rgba(tone))
            d.line((x, y, x + 14, y), fill=rgba(mix(tone, (255, 255, 255), 0.18)))
            d.line((x, y, x, y + 14), fill=rgba(mix(tone, (255, 255, 255), 0.12)))
            d.line((x, y + 15, x + 15, y + 15), fill=rgba(ramp[0]))
            d.line((x + 15, y, x + 15, y + 15), fill=rgba(ramp[0]))
            for _ in range(5):
                d.point((x + rng.randrange(2, 14), y + rng.randrange(2, 14)), fill=rgba(mix(tone, ramp[0], 0.45)))
    return art


def pink_square():
    return slabs("square", [(170, 112, 108), (206, 146, 136), (212, 154, 142), (218, 162, 150)], [(150, 146, 146), (190, 186, 180), (198, 194, 188), (204, 200, 194)])


def rail():
    """The parapet of the viewpoint, in the sixteen pieces of a fence (bit 1 joins left, 2 right, 4 up, 8 down): a low
    wall of brick with its stone cap, and an iron rail on it."""
    art, d = sheet(512, 32)
    stone = ((236, 224, 200), (206, 190, 164), (150, 132, 122))
    iron = ((132, 128, 150), (78, 72, 96))
    for mask in range(16):
        x = mask * 32
        if mask & 12:
            top, foot = 0 if mask & 4 else 8, 31 if mask & 8 else 27
            d.rectangle((x + 9, top, x + 22, foot), fill=INK)
            d.rectangle((x + 10, top, x + 18, foot), fill=B(stone))
            d.line((x + 10, top, x + 10, foot), fill=L(stone), width=2)
            d.rectangle((x + 19, top, x + 21, foot), fill=B(RED_BRICK))
            for y in range(top + 3, foot, 4):
                d.line((x + 19, y, x + 21, y), fill=D(RED_BRICK))
            for y in range(top + 15, foot, 16):
                d.line((x + 10, y, x + 18, y), fill=D(stone))
            d.rectangle((x + 13, top, x + 15, foot), fill=rgba(iron[1]))
            d.line((x + 13, top, x + 13, foot), fill=rgba(iron[0]))
            for y in (6, 22):
                if top <= y <= foot:
                    d.rectangle((x + 12, y - 3, x + 16, y + 3), fill=INK)
                    d.rectangle((x + 13, y - 3, x + 15, y + 1), fill=rgba(iron[0]))
        if mask & 3 or not mask:
            left, right = x if mask & 1 else x + 9, x + 31 if mask & 2 else x + 22
            d.rectangle((left, 18, right, 29), fill=INK)
            bricks(art, (left, 21, right, 28), RED_BRICK, f"rail{mask}")
            d = ImageDraw.Draw(art)
            d.rectangle((left, 18, right, 20), fill=L(stone))
            d.line((left, 21, right, 21), fill=D(stone))
            for y in (7, 12):
                d.line((left, y, right, y), fill=rgba(iron[0]))
                d.line((left, y + 1, right, y + 1), fill=INK)
            d.rectangle((x + 14, 5, x + 17, 18), fill=INK)
            d.rectangle((x + 15, 5, x + 16, 17), fill=rgba(iron[0]))
    return art


# ---------------------------------------------------------------- the slope


def castle_hill():
    """The hill of the old castle: a cone of dry earth with its top cut flat, furrowed by the rain, two stumps of wall on
    it and a cave at its foot, 224 x 176."""
    art, d = sheet(224, 176)
    r = random.Random("malsobaco")
    waves = [(k, r.uniform(0, 6.28), r.uniform(0.4, 1)) for k in (5, 9, 14, 23)]
    top, foot, cx = 38, 169, 110
    px = art.load()

    def rim(y, side):
        t = (y - top) / (foot - top)
        wide = 38 + (70 * t ** 0.82)
        return cx + side * (wide + 1.6 * math.sin(y / 5 + side) + 1.2 * math.sin(y / 2.3 + side * 2))
    for y in range(top, foot + 1):
        a, b = rim(y, -1), rim(y, 1)
        t = (y - top) / (foot - top)
        for x in range(max(0, round(a)), min(223, round(b)) + 1):
            n = (x - (a + b) / 2) / ((b - a) / 2)
            furrow = sum(w * math.sin(k * n * 1.9 + p + 0.8 * t) for k, p, w in waves) / 2.6
            light = 0.66 - 0.34 * max(0, n + 0.15) + 0.06 * (n < -0.4) + 0.30 * furrow * (0.3 + 0.7 * t)
            if 0.40 < t < 0.44 or 0.70 < t < 0.73:
                light -= 0.12
            px[x, y] = toned(STRAW_EARTH, light, x, y)
    d = ImageDraw.Draw(art)
    # the flat top, and the pale scars of plaster under its rim
    d.polygon([(74, top - 5), (146, top - 5), (150, top + 1), (70, top + 1)], fill=rgba((206, 194, 128)))
    d.line((74, top - 5, 146, top - 5), fill=rgba((238, 226, 160)))
    d.line((70, top + 2, 150, top + 2), fill=rgba((122, 102, 72)))
    for x, y, wide, high in ((76, 44, 22, 7), (108, 46, 14, 9), (130, 43, 13, 6), (88, 58, 12, 5)):
        rubble(art, (x, y, x + wide, y + high), f"scar{x}", 0.8)
    d = ImageDraw.Draw(art)
    for x0, x1, y0, cut in ((80, 97, 8, 9), (124, 137, 18, 6)):
        rubble(art, (x0, y0, x1, top - 3), f"stump{x0}", 0.72)
        d = ImageDraw.Draw(art)
        d.polygon([(x0, y0), (x0 + cut, y0), (x0, y0 + cut + 3)], fill=(0, 0, 0, 0))
        d.rectangle((x1 - 4, y0 + 3, x1, top - 3), fill=rgba(RUBBLE[1]))
        d.rectangle((x1 - 3, y0, x1, y0 + 3), fill=(0, 0, 0, 0))
        d.rectangle((x0 + 6, y0 + 13, x0 + 9, y0 + 17), fill=rgba(HOLE))
    # the cave
    d.pieslice((150, 134, 178, 178), 180, 360, fill=rgba((112, 86, 64)))
    d.pieslice((153, 138, 176, 180), 180, 360, fill=rgba(HOLE))
    d.rectangle((153, 159, 176, 168), fill=rgba(HOLE))
    d.arc((150, 134, 178, 178), 190, 300, fill=rgba((244, 224, 166)), width=2)
    # scrub on its flanks and stones at its foot
    for _ in range(46):
        y = r.randrange(top + 16, foot - 4)
        a, b = rim(y, -1), rim(y, 1)
        x = r.randrange(round(a) + 6, round(b) - 6)
        if 146 < x < 182 and y > 128:
            continue
        size = r.randint(2, 4)
        d.ellipse((x - size, y - size + 2, x + size + 1, y + size), fill=rgba((82, 92, 58)))
        d.ellipse((x - size, y - size, x + size, y + size - 2), fill=rgba((122, 132, 74)))
        d.line((x - size + 1, y - size, x + size - 2, y - size), fill=rgba((170, 176, 100)))
    for box in ((26, 158, 46, 172), (66, 162, 80, 173), (184, 156, 206, 172), (128, 163, 142, 173)):
        boulder(art, box, STRAW_EARTH, f"stone{box}")
    return under(outlined(art), lambda s: s.ellipse((2, 150, 223, 175), fill=SHADOW))


def scarp():
    """The face of a terrace one tile wide: a lip of dry grass over earth cut by the rain, in uneven ribs and beds. It
    joins itself from side to side."""
    art, d = sheet(32, 32)
    px = art.load()
    r = random.Random("scarp")
    grain = [[r.uniform(-0.09, 0.09) for _ in range(16)] for _ in range(16)]
    ribs = [(3, 0.10, 0.0), (17, 0.16, 0.3), (26, 0.08, 0.6)]
    for x in range(32):
        a = 2 * math.pi * x / 32
        lip = 6 + round(1.2 * math.sin(2 * a) + 0.8 * math.sin(3 * a + 1))
        foot = 27 + round(1.3 * math.sin(a + 2) + 0.7 * math.sin(4 * a))
        for y in range(lip, foot + 1):
            t = (y - lip) / (foot - lip)
            light = 0.70 - 0.32 * t + grain[y // 2 % 16][x // 2 % 16]
            for at, deep, start in ribs:
                far = ((x - at - round(2 * t) + 16) % 32) - 16
                if t >= start and 0 <= far <= 2:
                    light -= deep * (3 - far) * 0.8
                elif t >= start and far == -1:
                    light += 0.16
            if y - lip in (8, 9) or (y - lip == 15 and 6 < x < 24):
                light -= 0.13
            elif y - lip == 10:
                light += 0.1
            px[x, y] = toned(GOLD_EARTH, light, x, y)
        px[x, lip] = rgba((116, 88, 58))
        for y in range(lip - 4, lip):
            px[x, y] = rgba(((214, 208, 134), (206, 200, 122), (178, 178, 104), (146, 150, 88))[y - lip + 4])
        if x % 5 == 2 or x % 7 == 4:
            px[x, lip + 1] = rgba((146, 150, 88))
        px[x, foot + 1] = rgba((104, 76, 60))
        px[x, foot + 2] = (*INK[:3], 60)
    for x, y in ((6, 26), (20, 27), (27, 25)):
        d.rectangle((x, y, x + 2, y + 1), fill=rgba(GOLD_EARTH[4]))
        d.line((x, y + 2, x + 2, y + 2), fill=rgba(GOLD_EARTH[0]))
    return art


def broom(seed, wide, high, leaf, flower):
    """A bush of broom: a fan of thin green rods, with `flower` on them."""
    art, d = sheet(wide, high)
    r = random.Random(seed)
    cx, foot = wide // 2, high - 5
    rods = []
    for _ in range(wide * 3):
        a = math.radians(r.uniform(196, 344))
        far = r.uniform(0.55, 1.0)
        rods.append((far, cx + (wide / 2 - 4) * far * math.cos(a), foot + (high - 9) * far * math.sin(a)))
    d.ellipse((cx - wide // 3, foot - high // 2, cx + wide // 3, foot + 1), fill=rgba(leaf[0]))
    for far, x, y in sorted(rods, key=lambda t: -t[0]):
        lean = (x - cx) / wide
        tone = leaf[max(0, min(3, round(2.4 - 2.6 * lean - 0.9 * (1 - far))))]
        d.line((cx + (x - cx) * 0.25, foot, (cx + x) / 2, (foot + y) / 2 - 1, x, y), fill=rgba(leaf[0]), width=3)
        d.line((cx + (x - cx) * 0.25, foot, (cx + x) / 2, (foot + y) / 2 - 1, x, y), fill=rgba(tone), width=2)
    for far, x, y in rods:
        if flower and r.random() < 0.3:
            d.rectangle((round(x), round(y), round(x) + 1, round(y) + 1), fill=rgba(flower[1]))
            d.point((round(x), round(y)), fill=rgba(flower[0]))
    return under(outlined(art, rgba(mix(leaf[0], INK[:3], 0.45))), lambda s: s.ellipse((cx - wide // 2 + 3, foot - 4, cx + wide // 2 - 1, high - 1), fill=SHADOW))


BROOM = [(62, 82, 56), (92, 114, 64), (126, 146, 76), (166, 180, 98)]
DRY = [(122, 98, 60), (164, 134, 78), (202, 172, 102), (232, 208, 136)]


# ---------------------------------------------------------------- the river


VIVEROS = ramp5((216, 210, 186), (98, 98, 96))


def cobbles():
    """The roadway of the old bridge: rows of worn setts, four tiles a side."""
    art, d = sheet(128, 128)
    r = random.Random("setts")
    d.rectangle((0, 0, 127, 127), fill=rgba((132, 126, 118)))
    for row in range(16):
        x = -(row % 2) * 5
        while x < 128:
            wide = 9 if row % 2 else 11
            wide = min(wide, 128 - x)
            tone = VIVEROS[r.choice((2, 2, 3, 3, 3, 4))]
            if x + wide - 2 >= 0:
                d.rectangle((max(0, x), row * 8, x + wide - 2, row * 8 + 6), fill=rgba(mix(tone, (206, 190, 156), 0.35)))
                d.line((max(0, x), row * 8, x + wide - 3, row * 8), fill=rgba(mix(tone, (255, 248, 226), 0.45)))
                d.line((max(0, x), row * 8 + 6, x + wide - 2, row * 8 + 6), fill=rgba(mix(tone, (90, 84, 88), 0.35)))
            x += wide
    for _ in range(26):
        x, y = r.randrange(1, 126), r.randrange(16) * 8 + 7
        d.line((x, y, x + 1, y), fill=rgba((112, 132, 78)))
    return art


def far_parapet():
    """The parapet on the far side of the bridge, 192 x 20."""
    art, d = sheet(192, 20)
    ashlar(art, (0, 5, 191, 18), VIVEROS, "far", 0.5, 7, 18)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 1, 191, 5), fill=rgba(VIVEROS[3]))
    d.line((0, 1, 191, 1), fill=rgba(VIVEROS[4]))
    d.line((0, 6, 191, 6), fill=rgba(VIVEROS[0]))
    for x in range(20, 192, 34):
        d.line((x, 2, x, 5), fill=rgba(VIVEROS[1]))
    for x in (0, 178):
        block(d, (x, 0, x + 13, 18), (VIVEROS[4], VIVEROS[3], VIVEROS[1]))
    return outlined(art)


def stone_bridge():
    """The near side of the Viveros bridge: a parapet, a wall of cut stone, two great round arches with their rings of
    wedges and the cutwater between them standing in the river, 192 x 96."""
    art, d = sheet(192, 96)
    ashlar(art, (0, 13, 191, 84), VIVEROS, "wall", 0.62, 8, 18, 0.12)
    px = art.load()
    for y in range(66, 85):
        for x in range(192):
            if px[x, y][3] and (x * 7 + y * 5) % 11 < (y - 62) // 3:
                px[x, y] = rgba((108, 118, 92))
    d = ImageDraw.Draw(art)
    for cx, r in ((52, 34), (126, 34)):
        cy = 64
        d.ellipse((cx - r - 9, cy - r - 9, cx + r + 9, cy + r + 9), fill=rgba(VIVEROS[0]))
        d.ellipse((cx - r - 8, cy - r - 8, cx + r + 8, cy + r + 8), fill=rgba(VIVEROS[3]))
        for i in range(17):
            t = math.pi + math.pi * i / 16
            d.line((cx + r * math.cos(t), cy + r * math.sin(t), cx + (r + 8) * math.cos(t), cy + (r + 8) * math.sin(t)), fill=rgba(VIVEROS[1]))
        d.arc((cx - r - 8, cy - r - 8, cx + r + 8, cy + r + 8), 190, 300, fill=rgba(VIVEROS[4]), width=2)
        d.rectangle((cx - r - 9, cy + 1, cx + r + 9, 95), fill=(0, 0, 0, 0))
        ashlar(art, (cx - r - 9, cy + 1, cx - r, 84), VIVEROS, f"jamb{cx}", 0.6, 8, 10)
        ashlar(art, (cx + r, cy + 1, cx + r + 9, 84), VIVEROS, f"jam{cx}", 0.5, 8, 10)
        d = ImageDraw.Draw(art)
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=INK)
        d.rectangle((cx - r, cy, cx + r, 95), fill=(0, 0, 0, 0))
        # the vault: its far mouth lighter, then the river coming out of the dark
        for y in range(cy - r + 1, 91):
            half = r - 1 if y >= cy else round(math.sqrt(max(0, (r - 1) ** 2 - (y - cy) ** 2)))
            t = (y - (cy - r)) / (90 - (cy - r))
            tone = mix((40, 38, 58), (64, 62, 80), min(1, t * 1.6)) if y < cy + 4 else mix((40, 62, 104), (92, 156, 206), (y - cy - 4) / (87 - cy))
            d.line((cx - half, y, cx + half, y), fill=rgba(tone))
            if y >= cy + 6 and y % 5 == 0:
                for x in range(cx - half + (y * 7) % 13, cx + half - 7, 17):
                    d.line((x, y, x + 6, y), fill=rgba((150, 202, 232)))
        d.arc((cx - r + 1, cy - r + 1, cx + r - 1, cy + r - 1), 185, 262, fill=rgba((104, 98, 112)), width=3)
    # the cutwater between the arches, and half of one at each bank
    for cx in (89,):
        d.polygon([(cx - 13, 44), (cx, 34), (cx + 13, 44)], fill=rgba(VIVEROS[4]))
        d.line((cx - 13, 45, cx + 13, 45), fill=rgba(VIVEROS[0]))
        ashlar(art, (cx - 12, 46, cx, 90), VIVEROS, "cutl", 0.8, 8, 12)
        ashlar(art, (cx + 1, 46, cx + 12, 90), VIVEROS, "cutr", 0.36, 8, 12)
        d = ImageDraw.Draw(art)
        d.rectangle((cx - 12, 82, cx + 12, 90), fill=rgba((96, 108, 88)))
        d.line((cx - 14, 91, cx + 14, 91), fill=rgba((190, 226, 240)))
    # the parapet
    ashlar(art, (0, 3, 191, 12), VIVEROS, "near", 0.72, 10, 20)
    d = ImageDraw.Draw(art)
    d.rectangle((0, 0, 191, 4), fill=rgba(VIVEROS[4]))
    d.line((0, 5, 191, 5), fill=rgba(VIVEROS[1]))
    for x in range(12, 192, 28):
        d.line((x, 1, x, 4), fill=rgba(VIVEROS[2]))
    d.rectangle((0, 12, 191, 15), fill=rgba(VIVEROS[3]))
    d.line((0, 16, 191, 16), fill=rgba(VIVEROS[0]))
    for x, y in ((14, 17), (70, 6), (108, 17), (150, 7), (176, 40), (8, 52)):
        d.line((x, y, x + 3, y - 3), fill=rgba((92, 124, 66)))
        d.line((x + 2, y, x + 1, y - 4), fill=rgba((140, 170, 90)))
    return outlined(art)


def chalet():
    """A house of the estate: cream walls under a hip roof, a porch, a garage and a clipped hedge, 128 x 128."""
    art, d = sheet(128, 128)
    wall = ramp5((255, 244, 214), (176, 150, 128))
    foot = 119
    ashlar(art, (8, 50, 119, foot), wall, "wall", 0.86, 30, 200, 0.0)
    d = ImageDraw.Draw(art)
    speckle(art, (8, 50, 119, foot), [wall[3], wall[2]], 0.05, "render")
    d = ImageDraw.Draw(art)
    # chimney and hip roof
    d.rectangle((88, 4, 100, 24), fill=B(RED_BRICK))
    d.line((88, 4, 88, 24), fill=L(RED_BRICK))
    d.rectangle((86, 2, 102, 5), fill=rgba(LISBON[3]))
    tiles(art, [(34, 12), (94, 12), (127, 50), (0, 50)])
    d = ImageDraw.Draw(art)
    for a, b in (((34, 12), (0, 50)), ((94, 12), (127, 50))):
        d.line((*a, *b), fill=rgba(TILE[4]), width=2)
        d.line((a[0], a[1] + 2, b[0], b[1] + 2), fill=rgba(TILE[0]))
    d.line((34, 12, 94, 12), fill=rgba(TILE[4]), width=2)
    d.rectangle((2, 51, 125, 54), fill=rgba(LISBON[3]))
    d.line((8, 55, 119, 55), fill=rgba(wall[1]))
    for x in (18,):
        window(d, x, 64, 16, 17, LISBON)
        for side in (x - 7, x + 18):
            d.rectangle((side, 62, side + 4, 82), fill=rgba((86, 126, 106)))
            for y in range(63, 82, 3):
                d.line((side, y, side + 4, y), fill=rgba((58, 92, 82)))
    # the porch over the door
    d.rectangle((50, 74, 78, foot), fill=rgba((92, 72, 78)))
    d.pieslice((50, 62, 78, 90), 180, 360, fill=rgba((92, 72, 78)))
    d.rectangle((56, 86, 72, foot), fill=B(DOOR))
    d.line((56, 86, 56, foot), fill=L(DOOR))
    for y in (90, 104):
        d.rectangle((59, y, 69, y + 10), fill=D(DOOR))
    d.point((70, 102), fill=(248, 214, 120, 255))
    tiles(art, [(48, 56), (80, 56), (86, 68), (42, 68)], 2)
    d = ImageDraw.Draw(art)
    for x in (45, 79):
        d.rectangle((x, 69, x + 4, foot), fill=rgba(LISBON[4]))
        d.line((x + 4, 69, x + 4, foot), fill=rgba(LISBON[1]))
    # the garage
    d.rectangle((88, 78, 116, foot), fill=rgba(LISBON[3]))
    d.rectangle((91, 81, 113, foot), fill=rgba((111, 127, 106)))
    for y in range(81, foot, 6):
        d.line((91, y, 113, y), fill=rgba((82, 98, 84)))
        d.line((91, y + 1, 113, y + 1), fill=rgba((150, 166, 138)))
    d.rectangle((98, 64, 106, 72), fill=rgba(GLASS[2]), outline=rgba(LISBON[4]))
    # the hedge along the front, with roses in it
    r = random.Random("hedge")
    d.rectangle((4, 106, 42, foot + 2), fill=D(LEAF))
    for _ in range(90):
        x, y = r.randrange(5, 41), r.randrange(103, foot + 1)
        d.ellipse((x - 2, y - 1, x + 2, y + 2), fill=rgba(((58, 118, 60), (96, 170, 74), (120, 186, 86))[min(2, max(0, 2 - (y - 102) // 6))]))
    for x, y in ((9, 107), (20, 110), (31, 106), (38, 112)):
        d.rectangle((x, y, x + 1, y + 1), fill=rgba((236, 110, 116)))
    d.rectangle((50, foot, 79, foot + 2), fill=rgba(LIME[4]))
    return under(outlined(art), lambda s: s.rectangle((6, 116, 127, 127), fill=SHADOW))


BUILDINGS = {
    "iglesia_sanvicente_7": san_vicente,
    "ayuntamiento_paracuellos_8": town_hall,
    "control_7": control_room,
    "vista_vega": vega,
    "malsobaco": castle_hill,
    "puente_viveros": stone_bridge,
    "viveros_pretil": far_parapet,
    "chalet_4": chalet,
}
OBJECTS = {
    "radomo": radome,
    "deposito": water_tank,
    "mailbox": post_box,
    "baranda": rail,
    "escarpe": scarp,
    "retama": lambda: broom("retama", 52, 46, BROOM, ((255, 236, 96), (240, 196, 48))),
    "retama_seca": lambda: broom("seca", 36, 28, DRY, None),
}
TILES = {"losas_rosas": pink_square, "losas_puente": cobbles}


def main(names):
    for folder, pictures in (("buildings", BUILDINGS), ("objects", OBJECTS), ("tiles", TILES)):
        for name, draw in pictures.items():
            if names and name not in names:
                continue
            picture = draw()
            picture.save(ASSETS / folder / f"{name}.png", optimize=True)
            print("made", name, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
