"""The monuments of Parque Europa and the landmarks of Torrejón and its iron bridge, drawn by code on the pixel of
the world and in its colours (assets/buildings/). Needs Pillow; run from anywhere, it reads nothing outside the repo:

    python engine/lillomon/tools/generate_torrejon.py [name ...]        (no names: all)

What is open in a monument is clear, so the trees, the water and whoever walks behind show through it.
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kit import BAYER, BUILDINGS, CLEAR, INK, SHADOW, B, D, L, ball, block, bricks, outlined, rgba, sheet, speckle  # noqa: E402

GIRDER = ((176, 138, 108), (126, 96, 82), (82, 62, 66))
FAR_GIRDER = ((112, 88, 82), (86, 68, 72), (62, 50, 62))
STEEL = [(62, 70, 98), (92, 104, 134), (128, 142, 170), (166, 180, 202), (204, 216, 230), (238, 244, 250)]
GRANITE = ((226, 222, 210), (190, 186, 176), (140, 138, 140))


def mix(a, b, share):
    """The colour a `share` of the way from `a` to `b`."""
    return tuple(round(p + (q - p) * share) for p, q in zip(a, b))


def toned(ramp, light, x, y):
    """The colour of `ramp`, dark to light, for a `light` of 0 to 1 at pixel (x, y), stepped by dots."""
    at = max(0.0, min(0.999, light)) * (len(ramp) - 1)
    low = int(at)
    # Dots only where two tones meet: a whole band of them reads as noise.
    over = ((at - low) - 0.5) * 4 + 0.5
    return rgba(ramp[min(low + (1 if over * 16 > BAYER[y % 4][x % 4] else 0), len(ramp) - 1)])


def beam(d, a, b, m, width=2):
    """An iron bar from `a` to `b`: its lit face, with its shade under and to the right."""
    d.line((a[0] + 1, a[1] + 1, b[0] + 1, b[1] + 1), fill=D(m), width=width)
    d.line((*a, *b), fill=B(m), width=width)
    d.line((*a, *b), fill=L(m), width=1)


def under(art, cast):
    """`art` on a shade cast on the ground, `cast` being what draws it."""
    shade = Image.new("RGBA", art.size, CLEAR)
    cast(ImageDraw.Draw(shade))
    shade.alpha_composite(art)
    return shade


# ---------------------------------------------------------------- the tower

## Height over the ground -> half the width of the tower there.
TOWER_OUT = [(0, 107), (30, 91), (60, 77), (96, 62), (130, 49), (168, 37), (210, 26), (250, 18), (300, 12), (350, 8), (400, 6)]
## Height -> how wide a leg is there, until the four are one.
TOWER_LEG = [(0, 44), (60, 34), (96, 28), (168, 21), (214, 27)]


def along(points, at):
    """The value at `at` of a line through `points`."""
    for (xa, ya), (xb, yb) in zip(points, points[1:]):
        if at <= xb:
            return ya + (yb - ya) * (at - xa) / (xb - xa)
    return points[-1][1]


def lattice_leg(d, side, cx, foot, m, scale=1.0, top=214, back=False):
    """One leg of the tower seen from the front: its outer face lit, the inner one in shade, laced with crosses."""
    def spot(h, share):
        out = along(TOWER_OUT, h) * scale
        wide = along(TOWER_LEG, h) * scale
        return (round(cx + side * (out - wide * share)), round(foot - h))
    stops = [0]
    while stops[-1] < top:
        stops.append(min(top, stops[-1] + max(9, round(along(TOWER_LEG, stops[-1]) * 0.52))))
    lit = m if side < 0 else (m[1], mix(m[1], m[2], 0.4), m[2])
    dim = (m[1], m[2], mix(m[2], INK[:3], 0.5))
    for low, high in zip(stops, stops[1:]):
        for a, b, tone in ((0.0, 0.55, lit), (0.55, 1.0, dim)):
            if back and a > 0:
                continue
            beam(d, spot(low, a), spot(high, b), tone, 1)
            beam(d, spot(low, b), spot(high, a), tone, 1)
            beam(d, spot(high, a), spot(high, b), tone, 1)
    for share, tone in ((0.55, dim), (0.0, lit)) if back else ((1.0, dim), (0.55, lit), (0.0, lit)):
        for low, high in zip(stops, stops[1:]):
            beam(d, spot(low, share), spot(high, share), tone, 3 if share != 1.0 else 2)
    for low, high in zip(stops, stops[1:]):
        a, b = spot(low, 0.0), spot(high, 0.0)
        d.line((a[0] + side * 2, a[1], b[0] + side * 2, b[1]), fill=INK)


def gallery(art, cx, y, half, high, m):
    """A platform of the tower: a rail, a floor and the row of little arches that carries it."""
    d = ImageDraw.Draw(art)
    d.rectangle((cx - half, y, cx + half, y + high), fill=INK)
    d.rectangle((cx - half + 1, y + 4, cx + half - 1, y + high - 1), fill=B(m))
    d.line((cx - half + 1, y + 4, cx + half - 1, y + 4), fill=L(m))
    d.rectangle((cx + half // 2, y + 5, cx + half - 1, y + high - 1), fill=rgba(mix(m[1], m[2], 0.5)))
    d.line((cx - half + 1, y + high - 1, cx + half - 1, y + high - 1), fill=D(m))
    for x in range(cx - half + 1, cx + half, 2):
        d.point((x, y + 1), fill=L(m))
        d.point((x, y + 2), fill=B(m))
    d.line((cx - half - 1, y, cx + half + 1, y), fill=INK)
    d.line((cx - half, y, cx + half, y), fill=rgba(mix(m[0], (255, 236, 200), 0.3)))
    if high > 10:
        for x in range(cx - half + 4, cx + half - 5, 8):
            d.rectangle((x, y + 8, x + 4, y + high - 3), fill=D(m))
            d.line((x + 1, y + 7, x + 3, y + 7), fill=D(m))


def eiffel():
    """The iron tower at a tenth: four legs that curve in, laced so that the sky shows through, the arch between
    them, three platforms and a mast, 224 x 448. Its middle three tiles are open at the ground."""
    art, d = sheet(224, 448)
    cx, foot = 112, 434
    # the legs behind, further off and in shade
    for side in (-1, 1):
        lattice_leg(d, side, cx, foot - 26, FAR_GIRDER, 0.62, 74, True)
        x = cx + side * 57
        d.rectangle((x - 13, foot - 28, x + 13, foot - 16), fill=INK)
        block(d, (x - 12, foot - 27, x + 12, foot - 17), (GRANITE[1], GRANITE[2], mix(GRANITE[2], INK[:3], 0.4)))
    # the arches, then the legs in front
    deck = foot - 96
    for r, tone in ((67, GIRDER), (57, GIRDER)):
        box = (cx - r, deck + 8, cx + r, deck + 8 + 2 * r)
        d.arc((box[0] + 1, box[1] + 1, box[2] + 1, box[3] + 1), 197, 343, fill=INK, width=4)
        d.arc(box, 197, 343, fill=B(tone), width=3)
        d.arc(box, 197, 300, fill=L(tone), width=1)
    for a in range(200, 342, 7):
        t, u = math.radians(a), math.radians(a + 7)
        c = (cx, deck + 75)
        d.line((c[0] + 65 * math.cos(t), c[1] + 67 * math.sin(t), c[0] + 57 * math.cos(u), c[1] + 58 * math.sin(u)), fill=B(GIRDER))
        d.line((c[0] + 57 * math.cos(t), c[1] + 58 * math.sin(t), c[0] + 65 * math.cos(u), c[1] + 67 * math.sin(u)), fill=D(GIRDER))
    for side in (-1, 1):
        lattice_leg(d, side, cx, foot, GIRDER)
    # over the second platform the four are one
    stops = [212]
    while stops[-1] < 392:
        stops.append(min(392, stops[-1] + max(6, round(along(TOWER_OUT, stops[-1]) * 0.62))))
    for low, high in zip(stops, stops[1:]):
        a, b = round(along(TOWER_OUT, low)), round(along(TOWER_OUT, high))
        ya, yb = foot - low, foot - high
        shade = (GIRDER[1], mix(GIRDER[1], GIRDER[2], 0.5), GIRDER[2])
        if b > 9:
            beam(d, (cx - a, ya), (cx, yb), GIRDER, 1)
            beam(d, (cx, ya), (cx - b, yb), GIRDER, 1)
            beam(d, (cx, ya), (cx + b, yb), shade, 1)
            beam(d, (cx + a, ya), (cx, yb), shade, 1)
        else:
            beam(d, (cx - a, ya), (cx + b, yb), GIRDER, 1)
            beam(d, (cx + a, ya), (cx - b, yb), shade, 1)
        d.line((cx - b, yb, cx + b, yb), fill=D(GIRDER))
        beam(d, (cx - a, ya), (cx - b, yb), GIRDER, 3 if b > 12 else 2)
        beam(d, (cx + a, ya), (cx + b, yb), shade, 3 if b > 12 else 2)
        d.line((cx - a - 2, ya, cx - b - 2, yb), fill=INK)
        d.line((cx + a + 2, ya, cx + b + 2, yb), fill=INK)
    gallery(art, cx, foot - 108, 72, 17, GIRDER)
    gallery(art, cx, foot - 178, 44, 13, GIRDER)
    gallery(art, cx, foot - 398, 12, 9, GIRDER)
    d.rectangle((cx - 6, foot - 407, cx + 6, foot - 399), fill=INK)
    d.rectangle((cx - 5, foot - 406, cx + 5, foot - 400), fill=B(GIRDER))
    d.line((cx - 5, foot - 406, cx - 5, foot - 400), fill=L(GIRDER))
    d.pieslice((cx - 5, foot - 413, cx + 5, foot - 401), 180, 360, fill=INK)
    d.pieslice((cx - 4, foot - 412, cx + 4, foot - 402), 180, 360, fill=L(GIRDER))
    d.line((cx, foot - 432, cx, foot - 411), fill=INK, width=3)
    d.line((cx, foot - 431, cx, foot - 412), fill=L(GIRDER))
    d.line((cx - 3, foot - 421, cx + 3, foot - 421), fill=INK)
    # the four blocks of stone it stands on
    for side in (-1, 1):
        x = cx + side * 85
        d.rectangle((x - 27, foot - 9, x + 26, foot + 12), fill=INK)
        block(d, (x - 26, foot - 8, x + 25, foot - 4), (GRANITE[0], mix(GRANITE[0], GRANITE[1], 0.4), GRANITE[1]))
        for y in (foot - 3, foot + 4):
            for i in range(4):
                left = x - 26 + i * 13
                block(d, (left, y, left + 12, y + 6), GRANITE)
        speckle(art, (x - 26, foot - 3, x + 25, foot + 10), [GRANITE[0], GRANITE[2]], 0.05, f"foot{side}")

    def cast(s):
        s.ellipse((2, 424, 74, 447), fill=SHADOW)
        s.ellipse((152, 424, 223, 447), fill=SHADOW)
    return under(art, cast)


# ---------------------------------------------------------------- the atom


def globe(art, cx, cy, r):
    """A steel sphere: light from the top left, the sky and the ground mirrored in it, its plates and a porthole band."""
    px = art.load()
    for y in range(cy - r - 1, cy + r + 2):
        for x in range(cx - r - 1, cx + r + 2):
            far = math.hypot(x - cx, y - cy)
            if far > r + 0.9 or not (0 <= x < art.width and 0 <= y < art.height):
                continue
            if far > r - 0.4:
                px[x, y] = INK
                continue
            nx, ny = (x - cx) / r, (y - cy) / r
            nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
            light = 0.30 + 0.72 * (-0.50 * nx - 0.60 * ny + 0.50 * nz)
            # the pale ground comes back up into its under side
            if ny > 0.35:
                light += 0.42 * (ny - 0.35) * (1 - abs(nx))
            seam = abs((math.atan2(nx, max(nz, 0.01)) * 2.4) % 1.0) < 0.10 or abs(((math.asin(ny) + 1.6) * 2.4) % 1.0) < 0.10
            if seam and far < r * 0.93:
                light -= 0.08
            px[x, y] = toned(STEEL, light, x, y)
    d = ImageDraw.Draw(art)
    gx, gy = cx - round(r * 0.42), cy - round(r * 0.48)
    d.ellipse((gx - 4, gy - 3, gx + 3, gy + 2), fill=(255, 255, 255, 255))
    d.line((gx + 5, gy - 4, gx + 7, gy - 4), fill=(255, 255, 255, 255))


def tube(art, a, b, wide, dim=0.0):
    """A steel tube from `a` to `b`, round in its light, with an ink edge."""
    px = art.load()
    ax, ay = a
    bx, by = b
    length = math.hypot(bx - ax, by - ay)
    ux, uy = (bx - ax) / length, (by - ay) / length
    nx, ny = -uy, ux
    # The lit edge is the one that looks up and to the left.
    if nx * -0.5 + ny * -0.8 < 0:
        nx, ny = -nx, -ny
    half = wide / 2
    for y in range(max(0, int(min(ay, by) - wide)), min(art.height, int(max(ay, by) + wide) + 1)):
        for x in range(max(0, int(min(ax, bx) - wide)), min(art.width, int(max(ax, bx) + wide) + 1)):
            t = (x - ax) * ux + (y - ay) * uy
            off = (x - ax) * nx + (y - ay) * ny
            if t < 0 or t > length or abs(off) > half + 0.8:
                continue
            if abs(off) > half - 0.3:
                px[x, y] = INK
                continue
            light = 0.5 + 0.42 * off / half - dim
            if int(t) % 16 == 0:
                light -= 0.14
            px[x, y] = toned(STEEL, light, x, y)


def atomium():
    """The iron crystal at a ninth: nine steel spheres on the corners and in the heart of a cube stood on its point,
    the tubes that join them, and three pairs of legs, 288 x 288. The lowest sphere rests on a round plinth."""
    art, d = sheet(288, 288)
    cx, low, tall = 144, 246, 214
    ring = tall * math.sqrt(2) / 3
    tilt = 0.17

    def spot(up, around=None):
        depth = 0.0 if around is None else ring * math.sin(math.radians(around))
        x = cx if around is None else cx + ring * math.cos(math.radians(around))
        return (round(x), round(low - tall * up - depth * tilt), depth)
    nodes = {"low": spot(0), "top": spot(1), "heart": spot(0.5)}
    turn = 73
    for i in range(3):
        nodes["a%d" % i] = spot(1 / 3, turn + 120 * i)
        nodes["b%d" % i] = spot(2 / 3, turn + 60 + 120 * i)
    bars = [("low", "a%d" % i) for i in range(3)] + [("top", "b%d" % i) for i in range(3)]
    bars += [("a%d" % i, "b%d" % i) for i in range(3)] + [("a%d" % i, "b%d" % ((i + 2) % 3)) for i in range(3)]
    bars += [("heart", name) for name in nodes if name != "heart"]
    # the plinth
    d.ellipse((cx - 38, 256, cx + 38, 284), fill=INK)
    d.ellipse((cx - 37, 258, cx + 37, 283), fill=D(GRANITE))
    d.ellipse((cx - 37, 257, cx + 37, 278), fill=B(GRANITE))
    d.arc((cx - 37, 257, cx + 37, 278), 150, 300, fill=L(GRANITE))
    d.ellipse((cx - 24, 260, cx + 24, 273), fill=rgba(mix(GRANITE[1], GRANITE[2], 0.6)))
    size = {name: round(25 - 2.4 * at[2] / ring) for name, at in nodes.items()}

    def skin(a, b):
        """Where the tube from node `a` to node `b` leaves the sphere of `a`."""
        (ax, ay, az), (bx, by, bz) = nodes[a], nodes[b]
        share = size[a] * 0.88 / math.sqrt((ax - bx) ** 2 + (ay - by) ** 2 + (az - bz) ** 2)
        return ax + (bx - ax) * share, ay + (by - ay) * share
    drawn = []
    for name, feet in (("a0", ((86, 252), (206, 252))), ("a1", ((10, 280), (48, 280))), ("a2", ((232, 280), (272, 280)))):
        for foot in feet:
            drawn.append((nodes[name][2] + 2, "leg", nodes[name], foot))
    for a, b in bars:
        drawn.append(((nodes[a][2] + nodes[b][2]) / 2, "bar", skin(a, b), skin(b, a)))
    for at in nodes.values():
        drawn.append((at[2], "globe", at, None))
    for depth, kind, a, b in sorted(drawn, key=lambda one: -one[0]):
        if kind == "globe":
            globe(art, a[0], a[1], round(25 - 2.4 * depth / ring))
        elif kind == "bar":
            tube(art, a, b, 11, 0.10 if depth > 20 else 0.0)
        else:
            tube(art, a[:2], b, 6, 0.08 if depth > 20 else 0.0)
            d = ImageDraw.Draw(art)
            d.rectangle((b[0] - 6, b[1] - 1, b[0] + 6, b[1] + 5), fill=INK)
            block(d, (b[0] - 5, b[1], b[0] + 5, b[1] + 4), GRANITE)

    def cast(s):
        s.ellipse((cx - 46, 262, cx + 52, 287), fill=SHADOW)
        for x in (10, 48, 232, 272):
            s.ellipse((x - 10, 280, x + 12, 287), fill=SHADOW)
        for x in (86, 206):
            s.ellipse((x - 10, 252, x + 12, 260), fill=SHADOW)
    return under(art, cast)


# ---------------------------------------------------------------- stone


def ramp5(light, dark):
    """Five tones from `dark` to `light`."""
    return [mix(dark, light, i / 4) for i in range(5)]


PORTLAND = ramp5((222, 232, 228), (92, 108, 118))
SLATE = ramp5((138, 158, 182), (44, 56, 80))
BERLIN = ramp5((222, 210, 182), (92, 84, 82))
BRONZE = ramp5((168, 216, 208), (44, 72, 88))
LISBON = ramp5((250, 250, 240), (138, 146, 146))
MADRID = ramp5((232, 234, 232), (96, 100, 108))
GOLD = ramp5((255, 236, 140), (140, 92, 40))
BLUE = ((128, 184, 244), (58, 116, 208), (34, 66, 144))
GLASS = ramp5((150, 190, 214), (40, 52, 78))


def three(ramp):
    """The light, middle and dark tones of a ramp, for the brushes that take three."""
    return ramp[4], ramp[2], ramp[0]


def ashlar(art, box, ramp, seed, light=0.62, high=7, long=13, fall=0.0):
    """Fills `box` with courses of cut stone at `light` (0 dark, 1 light), losing `fall` of it from left to right."""
    rng = random.Random(seed)
    px = art.load()
    x0, y0, x1, y1 = box
    joints = {}
    for y in range(y0, y1 + 1):
        row = (y - y0) // high
        if row not in joints:
            at, cuts = x0 - rng.randrange(long), []
            while at < x1:
                cuts.append((at, light + rng.uniform(-0.1, 0.1) - fall * (at - x0) / max(1, x1 - x0)))
                at += rng.randint(long - 3, long + 4)
            joints[row] = cuts
        for x in range(x0, x1 + 1):
            here = [c for c in joints[row] if c[0] <= x][-1]
            tone = here[1]
            if (y - y0) % high == high - 1 or x == here[0]:
                tone -= 0.16
            elif (y - y0) % high == 0:
                tone += 0.08
            px[x, y] = rgba(ramp[max(0, min(len(ramp) - 1, round(tone * (len(ramp) - 1))))])


def shaft(art, x0, x1, y0, y1, ramp, flutes=0, dim=0.0):
    """A round column or turret between x0 and x1: lit left of its middle, dark to the right, with `flutes`."""
    px = art.load()
    r = (x1 - x0 + 1) / 2
    cx = x0 + r - 0.5
    for x in range(x0, x1 + 1):
        n = (x - cx) / r
        light = 0.86 - 0.62 * max(0.0, n + 0.35) - 0.42 * max(0.0, -n - 0.35) - dim
        if flutes and (x - x0) % max(2, (x1 - x0 + 1) // flutes) == 1:
            light -= 0.2
        for y in range(y0, y1 + 1):
            px[x, y] = toned(ramp, light, x, y)


def cone(art, cx, y0, y1, half, ramp, bulge=0.0):
    """A pointed roof from its tip at y0 to a base `half` wide each side at y1; `bulge` rounds it to a dome."""
    px = art.load()
    for y in range(y0, y1 + 1):
        t = (y - y0) / max(1, y1 - y0)
        wide = half * ((1 - bulge) * t + bulge * math.sqrt(max(0.0, 1 - (1 - t) ** 2)))
        for x in range(round(cx - wide), round(cx + wide) + 1):
            n = (x - cx) / max(1.0, wide)
            px[x, y] = toned(ramp, 0.78 - 0.62 * max(0.0, n + 0.3) - 0.2 * max(0.0, -n - 0.3), x, y)


def band(d, x0, x1, y, ramp, high=3):
    """A string course that juts out of a wall, with the shade it casts under it."""
    d.rectangle((x0, y, x1, y + high - 1), fill=rgba(ramp[3]))
    d.line((x0, y, x1, y), fill=rgba(ramp[4]))
    d.line((x0, y + high - 1, x1, y + high - 1), fill=rgba(ramp[1]))
    d.line((x0 + 1, y + high, x1 - 1, y + high), fill=rgba(ramp[0]))


def window(d, x, y, w, h, ramp, head="flat"):
    """A window with its stone frame: `head` flat, round or pointed; the sky in its panes."""
    x1, y1 = x + w - 1, y + h - 1
    d.rectangle((x - 1, y - 1, x1 + 1, y1 + 1), fill=rgba(ramp[4]))
    d.line((x - 1, y1 + 2, x1 + 1, y1 + 2), fill=rgba(ramp[0]))
    d.rectangle((x, y, x1, y1), fill=rgba(GLASS[0]))
    d.rectangle((x, y + h // 2, x1, y1), fill=rgba(GLASS[1]))
    d.point((x, y1 - 1), fill=rgba(GLASS[4]))
    if w > 4:
        d.line((x + w // 2, y, x + w // 2, y1), fill=rgba(ramp[2]))
    if head != "flat":
        for i in range(1 if head == "round" else max(1, w // 2)):
            for side in (x + i, x1 - i):
                d.line((side, y, side, y + max(0, w // 2 - 1 - i)), fill=rgba(ramp[4]))


def merlons(d, x0, x1, y, ramp, wide=6, gap=3, high=7, shield=False):
    """A row of battlements standing on `y`; with `shield`, rounded at the foot of their face."""
    count = max(1, (x1 - x0 + 1 + gap) // (wide + gap))
    start = x0 + ((x1 - x0 + 1) - count * wide - (count - 1) * gap) // 2
    for i in range(count):
        x = start + i * (wide + gap)
        d.rectangle((x, y - high, x + wide - 1, y), fill=rgba(ramp[3]))
        d.line((x, y - high, x + wide - 1, y - high), fill=rgba(ramp[4]))
        d.line((x + wide - 1, y - high + 1, x + wide - 1, y), fill=rgba(ramp[1]))
        if shield:
            d.polygon([(x + 1, y - high + 2), (x + wide - 2, y - high + 2), (x + wide - 2, y - 3), (x + wide // 2, y - 1), (x + 1, y - 3)], fill=rgba(ramp[4]))
            d.line((x + wide - 2, y - high + 2, x + wide - 2, y - 3), fill=rgba(ramp[1]))


def figure(d, cx, foot, high, ramp, lean=0):
    """A small stone or bronze person, seen from afar: a head, a robe and a raised or resting arm."""
    head = max(2, high // 6)
    d.polygon([(cx - high // 5, foot), (cx + high // 5, foot), (cx + high // 7 + lean, foot - high + head * 2), (cx - high // 7 + lean, foot - high + head * 2)], fill=rgba(ramp[3]))
    d.line((cx + high // 5, foot, cx + high // 7 + lean, foot - high + head * 2), fill=rgba(ramp[1]))
    d.line((cx, foot, cx + lean, foot - high // 2), fill=rgba(ramp[1]))
    d.ellipse((cx + lean - head // 2, foot - high, cx + lean + (head + 1) // 2, foot - high + head), fill=rgba(ramp[4]))
    d.line((cx + lean + high // 7, foot - high + head * 2 + 1, cx + lean + high // 3, foot - high + head * 3), fill=rgba(ramp[2]), width=2)


# ---------------------------------------------------------------- the bridge of the two towers


def bridge_tower(art, cx, foot):
    """One tower of the bridge: a square body with a turret at each corner, a steep roof and a white pier."""
    d = ImageDraw.Draw(art)
    # the pier in the water
    d.rounded_rectangle((cx - 46, foot - 46, cx + 46, foot - 1), 8, fill=rgba((232, 236, 236)))
    ashlar(art, (cx - 45, foot - 42, cx + 44, foot - 4), [mix((150, 164, 176), (248, 250, 248), i / 4) for i in range(5)], f"pier{cx}", 0.86, 7, 14, 0.34)
    d.rectangle((cx - 48, foot - 48, cx + 48, foot - 43), fill=rgba((244, 246, 244)))
    d.line((cx - 48, foot - 43, cx + 48, foot - 43), fill=rgba((150, 164, 176)))
    # the turrets behind, only their spires over the roof line
    for side in (-1, 1):
        x = cx + side * 21
        shaft(art, x - 5, x + 5, 62, 92, PORTLAND, dim=0.2)
        cone(art, x, 34, 62, 6, SLATE)
        d.line((x, 28, x, 34), fill=rgba(GOLD[2]))
    # the roof
    px = art.load()
    for y in range(40, 88):
        half = 10 + (y - 40) * 20 // 48
        for x in range(cx - half, cx + half + 1):
            n = (x - cx) / half
            light = 0.62 - 0.4 * max(0, n) - (0.14 if (y % 5 == 0 or (x + (y // 5) * 3) % 6 == 0) else 0)
            px[x, y] = toned(SLATE, light, x, y)
    for i in range(-9, 10, 3):
        d.line((cx + i, 34 + abs(i) // 5, cx + i, 40), fill=rgba(GOLD[3]))
        d.point((cx + i, 33 + abs(i) // 5), fill=rgba(GOLD[4]))
    d.line((cx - 11, 40, cx + 11, 40), fill=rgba(GOLD[1]))
    d.line((cx, 27, cx, 38), fill=rgba(GOLD[4]))
    d.line((cx - 2, 30, cx + 2, 30), fill=rgba(GOLD[4]))
    # the body
    ashlar(art, (cx - 33, 88, cx + 33, foot - 49), PORTLAND, f"tower{cx}", 0.68, 6, 11, 0.12)
    d = ImageDraw.Draw(art)
    # the gable of the front, with its rose
    d.polygon([(cx - 14, 92), (cx, 66), (cx + 14, 92)], fill=rgba(PORTLAND[3]))
    d.line((cx - 14, 92, cx, 66), fill=rgba(PORTLAND[4]), width=2)
    d.line((cx, 66, cx + 14, 92), fill=rgba(PORTLAND[1]), width=2)
    d.ellipse((cx - 5, 78, cx + 5, 88), fill=rgba(GLASS[0]), outline=rgba(PORTLAND[4]))
    for y in (92, 124, 156):
        band(d, cx - 33, cx + 33, y, PORTLAND, 4)
    for y, h in ((101, 18), (133, 18)):
        for x in (-20, -7, 7, 20):
            window(d, cx + x - 3, y, 7, h, PORTLAND, "pointed")
    for x in (-20, 14):
        window(d, cx + x, 166, 7, 16, PORTLAND, "pointed")
    # the gate of the road, a pointed arch in shade
    d.rectangle((cx - 11, 174, cx + 11, foot - 49), fill=rgba(PORTLAND[4]))
    d.polygon([(cx - 11, 174), (cx, 160), (cx + 11, 174)], fill=rgba(PORTLAND[4]))
    d.rectangle((cx - 8, 176, cx + 8, foot - 49), fill=rgba((44, 50, 70)))
    d.polygon([(cx - 8, 176), (cx, 165), (cx + 8, 176)], fill=rgba((44, 50, 70)))
    d.rectangle((cx - 8, foot - 62, cx + 8, foot - 49), fill=rgba((66, 74, 94)))
    # the turrets in front
    for side in (-1, 1):
        x = cx + side * 33
        shaft(art, x - 8, x + 8, 66, foot - 49, PORTLAND, dim=0.0 if side < 0 else 0.08)
        d = ImageDraw.Draw(art)
        for y in (92, 124, 156, 186):
            band(d, x - 9, x + 9, y, PORTLAND, 4)
        for y in (74, 104, 136, 168):
            d.rectangle((x - 2, y, x, y + 9), fill=rgba(GLASS[0]))
            d.line((x + 1, y, x + 1, y + 9), fill=rgba(PORTLAND[4]))
        band(d, x - 10, x + 10, 62, PORTLAND, 5)
        cone(art, x, 22, 61, 9, SLATE)
        d = ImageDraw.Draw(art)
        d.line((x, 13, x, 22), fill=rgba(GOLD[3]))
        d.line((x - 2, 16, x + 2, 16), fill=rgba(GOLD[4]))


def tower_bridge():
    """The bridge of London at the lake: two towers of pale stone on white piers and the blue walkway between them
    over open air, 352 x 256. The deck is the row of tiles in front of it."""
    art, d = sheet(352, 256)
    # the high walkway, with the sky between its bars
    for y, high in ((100, 4), (124, 4)):
        d.rectangle((112, y, 240, y + high), fill=B(BLUE))
        d.line((112, y, 240, y), fill=L(BLUE))
        d.line((112, y + high, 240, y + high), fill=D(BLUE))
    for x in range(112, 240, 16):
        d.line((x, 105, x + 16, 123), fill=rgba((236, 242, 250)), width=2)
        d.line((x + 16, 105, x, 123), fill=B(BLUE), width=2)
        d.rectangle((x - 1, 104, x + 1, 124), fill=B(BLUE))
        d.line((x - 1, 104, x - 1, 124), fill=L(BLUE))
    d.rectangle((166, 90, 186, 100), fill=rgba((236, 242, 250)))
    d.rectangle((168, 92, 184, 98), fill=B(BLUE))
    d.polygon([(166, 90), (176, 83), (186, 90)], fill=rgba((236, 242, 250)))
    # the rail behind the deck and its girders
    d.rectangle((0, 246, 351, 255), fill=D(BLUE))
    for x in range(0, 352, 16):
        d.line((x, 247, x + 8, 255), fill=B(BLUE))
        d.line((x + 8, 255, x + 16, 247), fill=B(BLUE))
    bridge_tower(art, 76, 246)
    bridge_tower(art, 276, 246)
    d = ImageDraw.Draw(art)
    rail(d, 0, 351, 230, 250)
    return outlined(art)


def rail(d, x0, x1, y0, y1, m=BLUE):
    """An iron railing from x0 to x1, its bars apart."""
    for x in range(x0, x1 + 1, 6):
        d.line((x, y0 + 2, x, y1), fill=B(m))
    for x in range(x0, x1 + 1, 48):
        d.rectangle((x, y0 - 2, x + 3, y1), fill=B(m))
        d.line((x, y0 - 2, x, y1), fill=L(m))
        d.line((x + 3, y0 - 2, x + 3, y1), fill=D(m))
    d.rectangle((x0, y0, x1, y0 + 2), fill=B(m))
    d.line((x0, y0, x1, y0), fill=L(m))
    d.rectangle((x0, y1 - 2, x1, y1), fill=B(m))
    d.line((x0, y1, x1, y1), fill=D(m))


def near_rail():
    """The rail of the bridge on the side of whoever looks, 448 x 32: only its top is there, over the walkers' feet."""
    art, d = sheet(448, 32)
    d.rectangle((0, 8, 447, 16), fill=D(BLUE))
    for x in range(0, 448, 16):
        d.line((x, 9, x + 8, 16), fill=B(BLUE))
        d.line((x + 8, 16, x + 16, 9), fill=B(BLUE))
    d.line((0, 8, 447, 8), fill=L(BLUE))
    rail(d, 0, 447, 1, 8)
    return outlined(art)


# ---------------------------------------------------------------- the gate of Berlin

HORSE = [
    ".........h..h.......", "........hmhhmh......", ".......hmmmmmdh.....", "......hmbmmmmmdh....", ".....hmmmmmmmmmdh...",
    "...hhmmmmmhmmmmddh..", "..hmmmmmddhmmmmmdd..", "..hbmmdd..hmmmmmddh.", "..hmdd....hmmmmmmdd.", "...d......hmmmmmmddh",
    ".........hhmmmmmmmdd", ".........hmmmmmmmmdd", "........hhmmmmmmmmdd", ".......hhmmmmmmmmmdd", ".......hmmmmmmmmmmdd",
    ".......hmmmmmmmmmmdd", ".......hmmmmmmmmmmdd", "...hh..hhmmmmmmmmmdd", "..hmmhhhmmmmmmmmmmd.", "..hmmmmmmmdhmmmmmdd.",
    "..hmdddddd.hmmddmmd.", "..hmd......hmmd.hmd.", "..hmd......hmd..hmd.", "...hd......hmd..hmd.", "...........hmd..hmd.",
    "...........hmd..hmd.", "...........hmd..hmd.", "...........hmd..hmd.", "...........hmd..hmd.", "...........hmd..hmd.",
    "..........hhmd.hhmd.", "..........hmmd.hmmd."]


def stamped(art, at, rows, ink, turned=False):
    """Draws `rows` of letters at `at`, each letter in its colour of `ink`."""
    px = art.load()
    for y, row in enumerate(rows):
        for x, c in enumerate(row[::-1] if turned else row):
            if c in ink:
                px[at[0] + x, at[1] + y] = rgba(ink[c])


def brandenburg():
    """The gate of Berlin: six fluted columns with five passages between them, a heavy entablature, and on its flat
    roof a bronze car with four horses abreast, 352 x 256."""
    art, d = sheet(352, 256)
    # the walls that run back from the columns, in shade
    for i in range(6):
        cx = 16 + 64 * i
        ashlar(art, (max(2, cx - 11), 112, min(349, cx + 15), 246), BERLIN, f"wall{i}", 0.2, 10, 15)
    d.rectangle((3, 108, 348, 121), fill=rgba(BERLIN[0]))
    for i in range(6):
        cx = 16 + 64 * i
        shaft(art, cx - 12, cx + 11, 118, 240, BERLIN, 6)
        d = ImageDraw.Draw(art)
        for y, half in ((108, 15), (112, 14), (115, 13)):
            d.rectangle((cx - half, y, cx + half - 1, y + 3), fill=rgba(BERLIN[3]))
            d.line((cx - half, y, cx + half - 1, y), fill=rgba(BERLIN[4]))
            d.line((cx + 2, y + 3, cx + half - 1, y + 3), fill=rgba(BERLIN[1]))
        for y, half in ((239, 13), (244, 14), (249, 15)):
            d.rectangle((cx - half, y, cx + half - 1, y + 5), fill=rgba(BERLIN[3]))
            d.line((cx - half, y, cx + half - 1, y), fill=rgba(BERLIN[4]))
            d.rectangle((cx + half - 5, y + 1, cx + half - 1, y + 5), fill=rgba(BERLIN[1]))
    # entablature: a plain beam, a frieze of carved panels, a cornice that juts out
    ashlar(art, (3, 98, 348, 107), BERLIN, "beam", 0.72, 10, 40, 0.1)
    d = ImageDraw.Draw(art)
    d.rectangle((3, 86, 348, 97), fill=rgba(BERLIN[2]))
    for x in range(5, 346, 16):
        d.rectangle((x, 87, x + 5, 96), fill=rgba(BERLIN[4]))
        d.line((x + 2, 87, x + 2, 96), fill=rgba(BERLIN[1]))
        d.line((x + 5, 87, x + 5, 96), fill=rgba(BERLIN[1]))
        d.rectangle((x + 9, 89, x + 12, 94), fill=rgba(BERLIN[1]))
        d.point((x + 9, 89), fill=rgba(BERLIN[4]))
    d.line((3, 97, 348, 97), fill=rgba(BERLIN[0]))
    d.rectangle((0, 78, 351, 85), fill=rgba(BERLIN[3]))
    d.line((0, 78, 351, 78), fill=rgba(BERLIN[4]))
    d.line((0, 83, 351, 83), fill=rgba(BERLIN[1]))
    for x in range(3, 350, 5):
        d.rectangle((x, 84, x + 2, 86), fill=rgba(BERLIN[1]))
    # the attic, its carved panel in the middle
    ashlar(art, (24, 60, 327, 77), BERLIN, "attic", 0.7, 9, 24, 0.12)
    ashlar(art, (112, 52, 239, 77), BERLIN, "attic2", 0.76, 9, 24, 0.1)
    d = ImageDraw.Draw(art)
    band(d, 22, 329, 57, BERLIN, 4)
    band(d, 109, 242, 49, BERLIN, 4)
    d.rectangle((122, 57, 229, 73), fill=rgba(BERLIN[1]), outline=rgba(BERLIN[4]))
    rng = random.Random("relief")
    for x in range(127, 226, 7):
        figure(d, x, 72, rng.randint(11, 14), BERLIN, rng.randint(-1, 1))
    # the car, its driver with the ring on her staff, and the four horses
    bronze = {"h": BRONZE[4], "m": BRONZE[2], "d": BRONZE[1], "b": BRONZE[0]}
    d.rectangle((160, 32, 191, 47), fill=rgba(BRONZE[1]))
    d.rectangle((162, 30, 189, 33), fill=rgba(BRONZE[3]))
    figure(d, 175, 34, 26, BRONZE)
    d.line((186, 4, 186, 34), fill=rgba(BRONZE[3]), width=2)
    d.ellipse((181, 1, 191, 11), outline=rgba(BRONZE[4]), width=2)
    for x, turned in ((144, False), (125, False), (187, True), (206, True)):
        stamped(art, (x, 17), HORSE, bronze, turned)
    return under(outlined(art), lambda s: [s.ellipse((c - 18, 244, c + 20, 255), fill=SHADOW) for c in range(16, 352, 64)])


# ---------------------------------------------------------------- the tower of Belem


def pepper_pot(art, cx, top, deep, half=9, dim=0.0):
    """A round watch turret hung on a corner: a ribbed dome with its ball, slits, and a pointed foot, `deep` tall."""
    d = ImageDraw.Draw(art)
    body = top + half + 8
    foot = top + deep
    shaft(art, cx - half + 1, cx + half - 1, body, foot - half, LISBON, dim=dim)
    px = art.load()
    for i in range(half + 1):
        wide = round((half - 1) * (1 - i / (half + 1)))
        for x in range(cx - wide, cx + wide + 1):
            n = (x - cx) / max(1, wide)
            px[x, foot - half + i] = toned(LISBON, 0.6 - 0.45 * max(0, n + 0.2) - dim, x, foot - half + i)
    cone(art, cx, top + 5, body, half - 1, LISBON, 0.9)
    d = ImageDraw.Draw(art)
    for x in range(-half + 4, half - 1, 4):
        d.line((cx + round(x * 0.4), top + 7, cx + x, body - 1), fill=rgba(LISBON[1]))
    d.rectangle((cx - 1, top, cx + 1, top + 4), fill=rgba(LISBON[4]))
    d.point((cx + 1, top + 3), fill=rgba(LISBON[1]))
    band(d, cx - half, cx + half, body, LISBON, 4)
    band(d, cx - half, cx + half, foot - half - 3, LISBON, 3)
    middle = (body + foot - half) // 2
    d.rectangle((cx - 3, middle - 4, cx - 2, middle + 2), fill=rgba(GLASS[0]))
    d.rectangle((cx + 2, middle - 4, cx + 3, middle + 2), fill=rgba(GLASS[0]))


def belem():
    """The white tower of Lisbon in its pond: a square keep with a balcony of arches and, round its foot, a low
    bastion with a ribbed turret on every corner, 192 x 288."""
    art, d = sheet(192, 288)
    # the keep: its face and, in shade, its right side
    ashlar(art, (30, 92, 104, 214), LISBON, "keep", 0.74, 6, 12)
    ashlar(art, (105, 92, 128, 214), LISBON, "side", 0.42, 6, 12)
    # the gallery on its corbels
    ashlar(art, (22, 78, 107, 91), LISBON, "gallery", 0.82, 6, 12)
    ashlar(art, (108, 78, 136, 91), LISBON, "gallery2", 0.5, 6, 12)
    # the upper room, set back
    ashlar(art, (38, 40, 100, 70), LISBON, "upper", 0.74, 6, 11)
    ashlar(art, (101, 40, 119, 70), LISBON, "upper2", 0.44, 6, 11)
    d = ImageDraw.Draw(art)
    merlons(d, 38, 100, 39, LISBON, 7, 3, 7)
    merlons(d, 102, 119, 39, [mix(c, LISBON[0], 0.4) for c in LISBON], 6, 3, 7)
    window(d, 62, 50, 8, 12, LISBON, "round")
    window(d, 78, 50, 8, 12, LISBON, "round")
    merlons(d, 22, 107, 78, LISBON, 9, 3, 11, True)
    merlons(d, 109, 136, 78, [mix(c, LISBON[0], 0.4) for c in LISBON], 8, 3, 11, True)
    d.line((22, 79, 136, 79), fill=rgba(LISBON[1]))
    for x in range(24, 136, 6):
        d.polygon([(x, 92), (x + 3, 92), (x + 3, 95), (x, 98)], fill=rgba(LISBON[3] if x < 106 else LISBON[1]))
        d.line((x + 4, 92, x + 5, 98), fill=rgba(LISBON[0]), width=2)
    pepper_pot(art, 38, 12, 58, 8)
    pepper_pot(art, 118, 14, 56, 8, 0.18)
    pepper_pot(art, 78, 6, 46, 8)
    d = ImageDraw.Draw(art)
    # windows and the balcony of arches
    for x in (48, 80):
        window(d, x, 106, 6, 13, LISBON, "round")
        window(d, x + 8, 106, 6, 13, LISBON, "round")
    d.ellipse((64, 106, 74, 118), fill=rgba(LISBON[4]), outline=rgba(LISBON[1]))
    window(d, 114, 108, 6, 13, [mix(c, LISBON[0], 0.4) for c in LISBON], "round")
    window(d, 114, 146, 6, 13, [mix(c, LISBON[0], 0.4) for c in LISBON], "round")
    d.rectangle((38, 134, 97, 156), fill=rgba(LISBON[4]))
    for i in range(7):
        x = 41 + i * 8
        d.rectangle((x, 140, x + 5, 150), fill=rgba(GLASS[0]))
        d.point((x, 140), fill=rgba(LISBON[4]))
        d.point((x + 5, 140), fill=rgba(LISBON[4]))
    d.rectangle((35, 151, 100, 160), fill=rgba(LISBON[3]))
    d.line((35, 151, 100, 151), fill=rgba(LISBON[4]))
    for x in range(37, 100, 4):
        d.rectangle((x, 154, x + 1, 157), fill=rgba(LISBON[0]))
    d.line((35, 160, 100, 160), fill=rgba(LISBON[1]))
    for x in range(40, 98, 12):
        d.polygon([(x, 161), (x + 5, 161), (x + 5, 164), (x + 2, 168)], fill=rgba(LISBON[2]))
    d.line((36, 161, 100, 161), fill=rgba(LISBON[0]))
    # the bastion
    ashlar(art, (8, 212, 183, 272), LISBON, "bastion", 0.8, 7, 14, 0.22)
    d = ImageDraw.Draw(art)
    merlons(d, 10, 182, 211, LISBON, 11, 4, 13, True)
    band(d, 8, 183, 212, LISBON, 4)
    band(d, 8, 183, 232, LISBON, 3)
    for x in (32, 52, 88, 108, 140, 160):
        d.rectangle((x - 1, 243, x + 10, 252), fill=rgba(LISBON[4]))
        d.rectangle((x, 244, x + 9, 251), fill=rgba((52, 58, 76)))
        d.line((x, 251, x + 9, 251), fill=rgba(LISBON[1]))
    for x, dim in ((16, 0.0), (72, 0.02), (126, 0.08), (175, 0.16)):
        pepper_pot(art, x, 180, 66, 10, dim)
    # the white boulders at the waterline
    rng = random.Random("rocks")
    for y in (268, 275):
        x = -4
        while x < 188:
            w = rng.randint(13, 22)
            boulder(art, (x, y - rng.randint(0, 3), x + w, y + 12), [mix(c, (240, 224, 196), 0.25) for c in LISBON], f"{x}{y}")
            x += w - 5
    return outlined(art)


# ---------------------------------------------------------------- the gate of Alcala


def alcala():
    """The gate of Madrid in grey granite: three round arches to walk through, a blind doorway at each end, and over
    the middle a taller piece with a blank tablet and its carving, 288 x 224."""
    art, d = sheet(288, 224)
    ashlar(art, (6, 78, 281, 218), MADRID, "alcala", 0.6, 8, 16, 0.08)
    d = ImageDraw.Draw(art)
    # arches: a frame of wedge stones, the inside wall in shade, then open air
    for left in (64, 128, 192):
        x0, x1 = left - 3, left + 34
        top = 118 if left != 128 else 112
        r = (x1 - x0) // 2
        d.rectangle((x0 - 5, top + r, x1 + 5, 218), fill=rgba(MADRID[3]))
        d.pieslice((x0 - 5, top - 5, x1 + 5, top + 2 * r + 6), 180, 360, fill=rgba(MADRID[4]))
        for a in range(190, 360, 17):
            t = math.radians(a)
            c = ((x0 + x1) / 2, top + r)
            d.line((c[0] + r * math.cos(t), c[1] + r * math.sin(t), c[0] + (r + 5) * math.cos(t), c[1] + (r + 5) * math.sin(t)), fill=rgba(MADRID[1]))
        d.rectangle((x0, top + r, x1, 218), fill=rgba(MADRID[0]))
        d.pieslice((x0, top, x1, top + 2 * r), 180, 360, fill=rgba(MADRID[0]))
        d.rectangle((x0 + 5, top + r + 4, x1 - 1, 223), fill=CLEAR)
        d.pieslice((x0 + 5, top + 6, x1 - 1, top + 2 * r + 4), 180, 360, fill=CLEAR)
        d.rectangle(((x0 + x1) // 2 - 4, top - 9, (x0 + x1) // 2 + 4, top + 3), fill=rgba(MADRID[4]))
        d.rectangle(((x0 + x1) // 2 + 2, top - 8, (x0 + x1) // 2 + 4, top + 3), fill=rgba(MADRID[1]))
    # the doorways at the ends, shut
    for x in (22, 250):
        d.rectangle((x - 3, 162, x + 18, 218), fill=rgba(MADRID[4]))
        d.rectangle((x, 165, x + 15, 218), fill=rgba((58, 62, 80)))
        d.rectangle((x, 165, x + 3, 218), fill=rgba((40, 42, 58)))
        d.rectangle((x - 1, 128, x + 16, 148), fill=rgba(MADRID[2]), outline=rgba(MADRID[4]))
        for i in (3, 8, 13):
            figure(d, x + i, 146, 13, MADRID)
    # columns, in pairs beside the middle arch
    for x0, x1 in ((8, 18), (44, 55), (103, 111), (113, 121), (166, 174), (176, 184), (232, 243), (269, 279)):
        shaft(art, x0, x1, 106, 206, MADRID)
        d = ImageDraw.Draw(art)
        d.rectangle((x0 - 2, 98, x1 + 2, 105), fill=rgba(MADRID[3]))
        d.line((x0 - 2, 98, x1 + 2, 98), fill=rgba(MADRID[4]))
        for x in range(x0 - 1, x1 + 2, 3):
            d.line((x, 101, x, 104), fill=rgba(MADRID[1]))
        d.rectangle((x0 - 2, 206, x1 + 2, 218), fill=rgba(MADRID[3]))
        d.line((x0 - 2, 206, x1 + 2, 206), fill=rgba(MADRID[4]))
        d.rectangle((x1 - 1, 207, x1 + 2, 218), fill=rgba(MADRID[1]))
    # the entablature, stepping out over the columns
    d.rectangle((4, 82, 283, 96), fill=rgba(MADRID[3]))
    band(d, 2, 285, 78, MADRID, 5)
    band(d, 5, 282, 92, MADRID, 3)
    for x in range(6, 282, 6):
        d.rectangle((x, 84, x + 2, 86), fill=rgba(MADRID[1]))
    # the low parapet with its small figures
    ashlar(art, (10, 68, 277, 77), MADRID, "parapet", 0.7, 10, 22, 0.1)
    # the middle, taller
    ashlar(art, (100, 40, 187, 96), MADRID, "middle", 0.68, 8, 16, 0.1)
    d = ImageDraw.Draw(art)
    band(d, 97, 190, 78, MADRID, 6)
    band(d, 97, 190, 36, MADRID, 6)
    for x in (103, 173):
        d.rectangle((x, 43, x + 11, 74), fill=rgba(MADRID[4]))
        d.rectangle((x + 8, 44, x + 11, 74), fill=rgba(MADRID[1]))
    d.rectangle((120, 46, 167, 72), fill=rgba(MADRID[4]))
    d.rectangle((122, 48, 165, 70), fill=rgba(mix(MADRID[3], MADRID[2], 0.4)))
    d.line((122, 48, 165, 48), fill=rgba(MADRID[1]))
    d.line((122, 48, 122, 70), fill=rgba(MADRID[1]))
    for y, x0, x1 in ((54, 130, 157), (59, 134, 153), (64, 128, 159)):
        for x in range(x0, x1, 5):
            d.line((x, y, x + 3, y), fill=rgba(MADRID[1]))
    # the carving on top: two figures leaning on a plain round shield
    d.polygon([(112, 35), (176, 35), (160, 24), (128, 24)], fill=rgba(MADRID[2]))
    d.ellipse((133, 8, 154, 33), fill=rgba(MADRID[4]), outline=rgba(MADRID[1]))
    d.ellipse((137, 12, 150, 29), fill=rgba(MADRID[3]))
    d.arc((137, 12, 150, 29), 300, 120, fill=rgba(MADRID[1]))
    figure(d, 125, 35, 24, MADRID, 4)
    figure(d, 163, 35, 24, MADRID, -4)
    d.polygon([(134, 9), (143, 2), (153, 9)], fill=rgba(MADRID[3]))
    for x in (20, 46, 78, 210, 240, 266):
        if x in (46, 240):
            d.rectangle((x - 4, 61, x + 4, 67), fill=rgba(MADRID[3]))
            d.ellipse((x - 5, 53, x + 5, 62), fill=rgba(MADRID[3]))
            d.line((x + 4, 55, x + 4, 66), fill=rgba(MADRID[1]))
        else:
            figure(d, x, 67, 18, MADRID, 2 if x < 144 else -2)
    return under(outlined(art), lambda s: s.rectangle((0, 214, 287, 223), fill=(40, 44, 40, 60)) or [s.rectangle((x, 200, x + 28, 223), fill=(40, 44, 40, 60)) for x in (66, 130, 194)])


# ---------------------------------------------------------------- the mills, the ship and the square


THATCH = ramp5((206, 176, 122), (78, 58, 50))
PLANK = ((168, 126, 88), (124, 88, 66), (82, 56, 52))
SAIL = ((250, 240, 212), (222, 204, 166), (164, 138, 110))
ROCK = ramp5((214, 206, 188), (88, 82, 84))
MARBLE = ramp5((252, 252, 250), (132, 142, 158))
FOAM = ((255, 255, 255), (206, 236, 250), (138, 196, 232))
POOL = ((150, 214, 226), (96, 176, 206), (58, 124, 172))
GREEN_BRONZE = ramp5((150, 196, 178), (38, 66, 72))
GOLDEN = ramp5((255, 236, 140), (128, 82, 36))
OCHRE = ((248, 204, 110), (220, 160, 66), (156, 100, 44))


def dutch_mill(s=1.0):
    """A Dutch mill of timber and thatch on its brick foot, with its gallery, its boat-shaped cap and four sails of
    lattice in a cross, 128 x 256 for `s` 1."""
    def z(v):
        return round(v * s)
    art, d = sheet(z(128), z(256))
    px = art.load()
    cx, hub, foot = z(64), z(66), z(250)

    def body(y0, y1, half0, half1, ramp, course, dark):
        for y in range(y0, y1 + 1):
            half = half0 + (half1 - half0) * (y - y0) / (y1 - y0)
            for x in range(round(cx - half), round(cx + half) + 1):
                n = (x - cx) / half
                light = 0.8 if n < -0.42 else 0.62 if n < 0.42 else 0.3
                row = (y - y0) // course
                if (y - y0) % course == 0 or (x + row * 5) % 9 == 0 and dark:
                    light -= 0.16
                elif not dark and (x * 7 + row * 13) % 5 == 0:
                    light -= 0.1
                if abs(abs(n) - 0.42) < 0.03:
                    light -= 0.12
                px[x, y] = toned(ramp, light, x, y)
    # the brick foot, the smock of thatch over it
    body(z(176), foot, z(30), z(36), ramp5((226, 150, 112), (112, 56, 54)), 4, True)
    body(z(66), z(176), z(18), z(31), THATCH, 5, False)
    # the door and the windows
    d.rectangle((cx - z(9), z(214), cx + z(9), foot), fill=rgba((246, 240, 224)))
    d.pieslice((cx - z(9), z(205), cx + z(9), z(223)), 180, 360, fill=rgba((246, 240, 224)))
    d.rectangle((cx - z(6), z(216), cx + z(6), foot), fill=rgba((58, 128, 96)))
    d.pieslice((cx - z(6), z(208), cx + z(6), z(222)), 180, 360, fill=rgba((58, 128, 96)))
    d.line((cx, z(210), cx, foot), fill=rgba((36, 84, 74)))
    d.line((cx - z(6), z(216), cx - z(6), foot), fill=rgba((104, 176, 130)))
    for x, y in ((-3, 120), (-3, 148), (-22, 196), (16, 196)):
        window(d, cx + z(x), z(y), max(5, z(7)), max(7, z(10)), LISBON)
    # the gallery all round
    top = z(166)
    for x in (-40, -20, 20, 40):
        d.line((cx + z(x), top + z(14), cx + z(x * 0.72), top + z(30)), fill=D(PLANK), width=2)
    d.rectangle((cx - z(48), top + z(11), cx + z(48), top + z(15)), fill=B(PLANK))
    d.line((cx - z(48), top + z(11), cx + z(48), top + z(11)), fill=L(PLANK))
    d.line((cx - z(48), top + z(15), cx + z(48), top + z(15)), fill=D(PLANK))
    for x in range(cx - z(47), cx + z(48), max(5, z(8))):
        d.line((x, top, x, top + z(11)), fill=L(SAIL))
    d.line((cx - z(48), top, cx + z(48), top), fill=L(SAIL), width=2)
    d.line((cx - z(48), top + z(6), cx + z(48), top + z(6)), fill=B(SAIL))
    # the cap like a boat upside down
    cone(art, cx, z(38), z(66), z(23), THATCH, 0.95)
    d = ImageDraw.Draw(art)
    d.rectangle((cx - z(23), z(64), cx + z(23), z(68)), fill=rgba((58, 128, 96)))
    d.line((cx - z(23), z(64), cx + z(23), z(64)), fill=rgba((104, 176, 130)))
    art = outlined(art)
    # the sails
    d = ImageDraw.Draw(art)
    reach = 62 * s
    for i in range(4):
        a = math.radians(38 + 90 * i)
        ux, uy = math.cos(a), math.sin(a)
        nx, ny = -uy, ux

        def spot(along_it, aside):
            return (round(cx + ux * along_it + nx * aside), round(hub + uy * along_it + ny * aside))
        wide = 15 * s
        frame = [spot(reach * 0.2, 0), spot(reach * 0.2, wide), spot(reach, wide), spot(reach, 0)]
        d.polygon(frame, outline=INK, width=3)
        d.polygon(frame, fill=rgba(SAIL[1]) if i % 2 else rgba(SAIL[0]))
        for k in range(1, 9):
            at = reach * (0.2 + 0.1 * k)
            d.line((*spot(at, 0), *spot(at, wide)), fill=D(SAIL))
        d.line((*spot(reach * 0.2, wide / 2), *spot(reach, wide / 2)), fill=D(SAIL))
        d.line((*spot(reach * 0.2, wide), *spot(reach, wide)), fill=B(PLANK))
        d.line((*spot(0, 0), *spot(reach, 0)), fill=INK, width=max(4, z(5)))
        d.line((*spot(0, 0), *spot(reach, 0)), fill=B(PLANK), width=max(2, z(3)))
        d.line((*spot(0, 0), *spot(reach, 0)), fill=L(PLANK))
    d.ellipse((cx - z(6), hub - z(6), cx + z(6), hub + z(6)), fill=INK)
    ball(d, (cx - z(5), hub - z(5), cx + z(5), hub + z(5)), (GOLD[4], GOLD[3], GOLD[1]))
    return under(art, lambda g: g.ellipse((cx - z(38), z(238), cx + z(48), z(255)), fill=SHADOW))


def small_mill():
    """The second mill, further off, 80 x 160."""
    return dutch_mill(0.625)


def post_house():
    """The clock house of the Puerta del Sol: grey stone, red panels with their balconies, and the clock tower with
    its open belfry, 256 x 224."""
    art, d = sheet(256, 224)
    ashlar(art, (2, 112, 253, 219), MADRID, "post", 0.68, 8, 16, 0.1)
    d = ImageDraw.Draw(art)
    red = ((230, 116, 92), (200, 74, 64), (142, 46, 54))
    for left in (4, 172):
        for x in range(4):
            for y in (122, 160):
                x0 = left + 3 + x * 19
                d.rectangle((x0, y, x0 + 15, y + 25), fill=B(red))
                d.line((x0, y, x0 + 15, y), fill=L(red))
                d.line((x0 + 15, y, x0 + 15, y + 25), fill=D(red))
                window(d, x0 + 5, y + 4, 6, 15, MADRID)
                d.rectangle((x0 + 1, y + 17, x0 + 14, y + 22), fill=INK)
                for bar in range(x0 + 2, x0 + 14, 2):
                    d.line((bar, y + 18, bar, y + 21), fill=rgba((112, 118, 136)))
        for x in range(4):
            x0 = left + 7 + x * 19
            window(d, x0, 198, 8, 13, MADRID)
    band(d, 0, 255, 192, MADRID, 3)
    band(d, 0, 255, 152, MADRID, 3)
    # the middle of the front, under its pediment
    ashlar(art, (88, 112, 167, 219), MADRID, "front", 0.82, 8, 16)
    d = ImageDraw.Draw(art)
    for x in (90, 160):
        d.rectangle((x, 114, x + 5, 219), fill=rgba(MADRID[4]))
        d.line((x + 5, 114, x + 5, 219), fill=rgba(MADRID[1]))
    for x in (102, 124, 146):
        window(d, x, 128, 8, 18, MADRID, "round")
        window(d, x, 164, 8, 18, MADRID, "round")
        d.rectangle((x - 4, 180, x + 11, 187), fill=INK)
        for bar in range(x - 3, x + 11, 2):
            d.line((bar, 181, bar, 186), fill=rgba((112, 118, 136)))
    d.rectangle((112, 194, 143, 219), fill=rgba(MADRID[4]))
    d.pieslice((112, 188, 143, 214), 180, 360, fill=rgba(MADRID[4]))
    d.rectangle((117, 200, 138, 219), fill=rgba((52, 108, 88)))
    d.pieslice((117, 192, 138, 210), 180, 360, fill=rgba((52, 108, 88)))
    d.line((127, 194, 127, 219), fill=rgba((32, 72, 66)))
    d.line((117, 201, 117, 219), fill=rgba((98, 160, 122)))
    # the roof line, its parapet and the pediment
    band(d, 0, 255, 108, MADRID, 5)
    for x in range(4, 252, 6):
        d.rectangle((x, 100, x + 2, 107), fill=rgba(MADRID[3]))
        d.line((x + 2, 101, x + 2, 107), fill=rgba(MADRID[1]))
    d.rectangle((0, 97, 255, 100), fill=rgba(MADRID[4]))
    d.line((0, 100, 255, 100), fill=rgba(MADRID[1]))
    d.polygon([(82, 108), (127, 86), (173, 108)], fill=rgba(MADRID[4]))
    d.polygon([(92, 106), (127, 90), (163, 106)], fill=rgba(MADRID[2]))
    d.ellipse((121, 94, 133, 105), fill=rgba(MADRID[4]))
    # the clock tower
    ashlar(art, (106, 44, 149, 90), MADRID, "clocks", 0.8, 8, 14, 0.18)
    d = ImageDraw.Draw(art)
    d.rectangle((112, 52, 143, 84), fill=B(red))
    d.line((112, 52, 143, 52), fill=L(red))
    d.line((143, 52, 143, 84), fill=D(red))
    clock_face(d, 128, 68, 13)
    band(d, 102, 153, 40, MADRID, 5)
    band(d, 104, 151, 88, MADRID, 3)
    for x in (112, 120, 134, 142):
        d.line((x, 20, x, 40), fill=INK, width=3)
        d.line((x, 20, x, 40), fill=rgba(SLATE[3]))
    d.ellipse((123, 26, 132, 37), fill=rgba(GOLD[2]))
    d.rectangle((121, 34, 134, 36), fill=rgba(GOLD[3]))
    cone(art, 127, 8, 21, 20, SLATE, 0.8)
    d = ImageDraw.Draw(art)
    d.line((127, 0, 127, 8), fill=rgba(GOLD[3]))
    ball(d, (124, 2, 130, 8), (GOLD[4], GOLD[3], GOLD[1]))
    return under(outlined(art), lambda s: s.rectangle((0, 212, 255, 223), fill=SHADOW))


def clock_face(d, cx, cy, r):
    """A white clock with its twelve marks and two hands, no figures."""
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=INK)
    d.ellipse((cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2), fill=(252, 250, 240, 255))
    d.arc((cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2), 0, 100, fill=(196, 200, 210, 255))
    for a in range(0, 360, 30):
        t = math.radians(a)
        d.point((round(cx + (r - 4) * math.cos(t)), round(cy + (r - 4) * math.sin(t))), fill=INK)
    d.line((cx, cy, cx, cy - r + 5), fill=INK, width=2)
    d.line((cx, cy, cx + r - 6, cy + 2), fill=INK, width=2)


def boulder(art, box, ramp, seed):
    """A rough rock in planes: light on top, dark underneath, chipped by `seed`."""
    x0, y0, x1, y1 = box
    rng = random.Random(seed)
    cx, cy, rx, ry = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2
    rim = [(cx + rx * rng.uniform(0.84, 1) * math.cos(a * math.pi / 5), cy + ry * rng.uniform(0.84, 1) * math.sin(a * math.pi / 5)) for a in range(10)]
    d = ImageDraw.Draw(art)
    d.polygon(rim, fill=rgba(ramp[2]), outline=rgba(ramp[0]))
    d.polygon([(cx + (x - cx) * 0.86, cy + (y - cy) * 0.86) for x, y in rim[1:5]] + [(cx, cy + ry * 0.3)], fill=rgba(ramp[1]))
    d.polygon([(cx - rx * 0.1 + (x - cx) * 0.72, cy - ry * 0.16 + (y - cy) * 0.72) for x, y in rim[5:9]] + [(cx, cy - ry * 0.1)], fill=rgba(ramp[4]))


def trevi():
    """The sea god of Rome on his shell among the rocks, his two winged horses, and the water that falls into the
    basin; there is no palace behind, 160 x 128."""
    art, d = sheet(160, 128)
    # the basin
    d.rounded_rectangle((1, 86, 158, 125), 12, fill=rgba(MARBLE[1]))
    d.rounded_rectangle((1, 84, 158, 121), 12, fill=rgba(MARBLE[4]))
    d.rounded_rectangle((6, 86, 153, 116), 9, fill=D(POOL))
    d.rounded_rectangle((6, 89, 153, 116), 9, fill=B(POOL))
    # the rocks
    for i, box in enumerate([(8, 62, 44, 94), (116, 62, 152, 94), (30, 56, 70, 92), (90, 56, 130, 92), (54, 50, 106, 88), (20, 76, 50, 100), (108, 76, 140, 100), (50, 74, 82, 98), (80, 74, 112, 98)]):
        boulder(art, box, ROCK, f"trevi{i}")
    d = ImageDraw.Draw(art)
    # the water: three falls and the rings they make
    for x0, x1, y0, y1 in ((66, 94, 70, 104), (36, 46, 82, 104), (114, 124, 82, 104)):
        d.rectangle((x0, y0, x1, y1), fill=B(FOAM))
        for x in range(x0, x1 + 1, 3):
            d.line((x, y0, x, y1), fill=L(FOAM))
            d.line((x + 1, y0 + 4, x + 1, y1 - 3), fill=D(FOAM))
        d.ellipse((x0 - 5, y1 - 4, x1 + 5, y1 + 5), fill=L(FOAM))
        d.ellipse((x0 - 2, y1 - 2, x1 + 2, y1 + 3), fill=B(FOAM))
    for x0, y in ((14, 104), (134, 106), (52, 112), (100, 112), (24, 111)):
        d.line((x0, y, x0 + 9, y), fill=L(POOL))
    # the shell and the god on it
    d.pieslice((60, 46, 100, 78), 0, 180, fill=rgba(MARBLE[1]))
    d.pieslice((60, 44, 100, 74), 0, 180, fill=rgba(MARBLE[4]))
    for x in range(64, 100, 6):
        d.line((80, 72, x, 60), fill=rgba(MARBLE[2]))
    statue(art, 80, 60, 50, MARBLE)
    # the horses that rise from the water
    ink = {"h": MARBLE[4], "m": MARBLE[3], "d": MARBLE[1], "b": MARBLE[0]}
    stamped(art, (26, 48), HORSE[:21], ink)
    stamped(art, (114, 48), HORSE[:21], ink, True)
    return under(outlined(art), lambda s: s.rounded_rectangle((0, 96, 159, 127), 12, fill=SHADOW))


def statue(art, cx, foot, high, ramp):
    """A bearded giant in a cloak that blows, `high` pixels tall: one arm out, one at his hip."""
    d = ImageDraw.Draw(art)
    u = high / 50

    def shape(points, tone):
        d.polygon([(round(cx + x * u), round(foot - y * u)) for x, y in points], fill=rgba(ramp[tone]))
    shape([(-14, 30), (-4, 38), (12, 6), (6, 0), (-2, 10)], 1)
    shape([(-6, 0), (-7, 18), (-1, 20), (0, 0)], 3)
    shape([(2, 0), (0, 20), (7, 18), (7, 0)], 2)
    shape([(-8, 14), (-9, 24), (9, 22), (9, 10), (0, 17)], 4)
    shape([(1, 16), (9, 22), (9, 10)], 1)
    shape([(-8, 22), (-9, 36), (-5, 39), (5, 39), (9, 36), (7, 22)], 3)
    shape([(2, 22), (3, 38), (9, 36), (7, 22)], 1)
    shape([(-7, 26), (-7, 35), (-2, 36), (-2, 26)], 4)
    shape([(-9, 36), (-19, 31), (-18, 28), (-7, 32)], 4)
    shape([(8, 36), (14, 28), (9, 23), (8, 26), (11, 29), (7, 32)], 2)
    d.ellipse((cx - 4 * u, foot - 50 * u, cx + 4 * u, foot - 40 * u), fill=rgba(ramp[4]))
    d.pieslice((cx - 5 * u, foot - 52 * u, cx + 5 * u, foot - 42 * u), 170, 370, fill=rgba(ramp[2]))
    shape([(3, 48), (6, 46), (6, 38), (3, 40)], 1)
    shape([(-4, 43), (4, 43), (3, 37), (0, 34), (-3, 37)], 1)
    d.point((round(cx - 2 * u), round(foot - 45 * u)), fill=rgba(ramp[0]))
    d.point((round(cx + 1 * u), round(foot - 45 * u)), fill=rgba(ramp[0]))


def viking_ship():
    """The bow of a Viking ship among painted waves: a golden dragon that arches its neck, and a hull of overlapping
    planks with its row of round shields that goes under at the stern, 128 x 192."""
    art, d = sheet(128, 192)
    mask = Image.new("L", art.size, 0)
    rim = [(30, 86), (40, 104), (56, 115), (76, 122), (94, 129), (108, 141), (116, 158)]
    ImageDraw.Draw(mask).polygon(rim + [(118, 182), (44, 182), (28, 164), (19, 136), (17, 100), (20, 86)], fill=255)
    px, inside = art.load(), mask.load()
    wood = ramp5((220, 170, 116), (74, 48, 50))
    for x in range(12, 126):
        top = next((y for y in range(80, 184) if inside[x, y]), None)
        for y in range(80, 184):
            if inside[x, y]:
                plank = (y - top) % 10
                light = 0.8 - 0.5 * (y - top) / 80 - (0.26 if plank == 9 else -0.1 if plank == 0 else 0) - (0.14 if x < 24 else 0)
                px[x, y] = toned(wood, light, x, y)
                if plank == 4 and (x + (y - top)) % 14 == 0:
                    px[x, y] = rgba(GOLD[3])
    d.line(rim, fill=INK, width=7)
    d.line(rim, fill=rgba(GOLDEN[2]), width=5)
    d.line([(x, y - 2) for x, y in rim], fill=rgba(GOLDEN[4]), width=1)
    # the neck, one ring over the other, and its crest
    path = [(26, 112), (24, 96), (25, 80), (31, 64), (42, 52), (52, 41), (53, 29), (44, 20), (32, 19)]
    dots = [(xa + (xb - xa) * k / 6, ya + (yb - ya) * k / 6) for (xa, ya), (xb, yb) in zip(path, path[1:]) for k in range(6)]
    for i, (x, y) in enumerate(dots):
        if i % 5 == 2 and 4 < i < 44:
            d.polygon([(x + 5, y - 5), (x + 16 - i * 0.12, y - 9), (x + 7, y + 6)], fill=rgba((214, 76, 62)))
            d.line((x + 6, y - 5, x + 15 - i * 0.12, y - 8), fill=rgba((248, 142, 110)))
    for shade, off, less in ((0, 1.5, 0), (2, -0.5, 1.5), (4, -2.5, 4.5)):
        for i, (x, y) in enumerate(dots):
            r = 11 - i * 0.1 - less
            d.ellipse((x - r + off, y - r + off, x + r + off, y + r + off), fill=rgba(GOLDEN[shade]))
    for i, (x, y) in enumerate(dots):
        if i % 4 == 1 and i < 42:
            d.arc((x - 9, y - 4, x + 8, y + 7), 20, 150, fill=rgba(GOLDEN[1]))
    # the head: brow, long jaws a little open, ears and an eye that means it
    d.polygon([(40, 8), (48, 14), (50, 26), (42, 34), (30, 33), (10, 35), (4, 30), (6, 24), (20, 19), (28, 10)], fill=rgba(GOLDEN[3]))
    d.polygon([(38, 9), (29, 11), (21, 19), (7, 24), (6, 27), (24, 23), (36, 16)], fill=rgba(GOLDEN[4]))
    d.polygon([(40, 33), (30, 34), (14, 40), (12, 43), (28, 43), (42, 39)], fill=rgba(GOLDEN[1]))
    d.polygon([(10, 35), (32, 33), (14, 40)], fill=rgba((150, 40, 52)))
    for x in (11, 17, 23):
        d.polygon([(x, 34), (x + 3, 34), (x + 1, 38)], fill=(255, 255, 255, 255))
    d.ellipse((27, 16, 34, 23), fill=(255, 255, 255, 255))
    d.ellipse((27, 18, 30, 22), fill=INK)
    d.line((25, 15, 36, 14), fill=rgba(GOLDEN[0]), width=2)
    d.ellipse((7, 26, 9, 28), fill=rgba(GOLDEN[0]))
    for x, y in ((38, 12), (45, 16)):
        d.polygon([(x - 2, y), (x + 9, y - 12), (x + 6, y + 4)], fill=rgba(GOLDEN[3]))
        d.line((x + 9, y - 12, x + 6, y + 3), fill=rgba(GOLDEN[1]))
    # the shields along the side
    red, blue = ((240, 110, 90), (206, 66, 60), (142, 40, 52)), ((120, 180, 226), (66, 128, 190), (40, 80, 136))
    for x, y, m in ((50, 130, red), (74, 138, (GOLDEN[4], GOLDEN[3], GOLDEN[1])), (97, 148, blue)):
        d.ellipse((x - 11, y - 11, x + 11, y + 11), fill=INK)
        ball(d, (x - 10, y - 10, x + 10, y + 10), m, False)
        d.pieslice((x - 10, y - 10, x + 10, y + 10), 270, 360, fill=rgba((244, 236, 214)))
        d.pieslice((x - 10, y - 10, x + 10, y + 10), 90, 180, fill=rgba((226, 212, 184)))
        d.ellipse((x - 4, y - 4, x + 4, y + 4), fill=INK)
        ball(d, (x - 3, y - 3, x + 3, y + 3), (STEEL[5], STEEL[3], STEEL[1]))
    # the waves, blue and carved
    for row, (y, m) in enumerate(((162, D(BLUE)), (169, B(BLUE)), (177, L(BLUE)))):
        for x in range(-4 + row * 8, 116 - row * 4, 22):
            d.pieslice((x, y - 10, x + 26, y + 20), 180, 360, fill=m)
            d.arc((x, y - 10, x + 26, y + 20), 185, 300, fill=L(FOAM), width=2)
            d.arc((x + 12, y - 7, x + 24, y + 5), 200, 70, fill=L(FOAM), width=2)
        d.rectangle((2 + row * 4, y + 5, 125 - row * 4, y + 12), fill=m)
    d.rectangle((0, 186, 127, 191), fill=CLEAR)
    for x in range(12, 116, 14):
        d.line((x, 185, x + 8, 185), fill=L(FOAM), width=2)
    return outlined(art)


def drawbridge():
    """The yellow drawbridge of the painter: two tall frames of timber, the arms over them and their chains, the
    planks between, 128 x 128. Its deck is the two rows of tiles in front."""
    art, d = sheet(128, 128)
    for x in (16, 112):
        lean = 5 if x < 64 else -5
        # a frame narrows as it goes up
        for side, tone in ((-1, B(OCHRE)), (1, D(OCHRE))):
            d.line((x + side * 12, 124, x + side * 6 + lean, 32), fill=tone, width=6)
            d.line((x + side * 12 - 2, 124, x + side * 6 + lean - 2, 32), fill=L(OCHRE) if side < 0 else B(OCHRE), width=2)
        for y, half in ((34, 12), (62, 10), (92, 11)):
            d.rectangle((x + lean * (124 - y) // 92 - half, y, x + lean * (124 - y) // 92 + half, y + 5), fill=B(OCHRE))
            d.line((x + lean * (124 - y) // 92 - half, y, x + lean * (124 - y) // 92 + half, y), fill=L(OCHRE))
            d.line((x + lean * (124 - y) // 92 - half, y + 5, x + lean * (124 - y) // 92 + half, y + 5), fill=D(OCHRE))
        boulder(art, (x - 16, 114, x + 2, 127), ROCK, f"vg{x}")
        boulder(art, (x - 2, 112, x + 15, 127), ROCK, f"vh{x}")
        d = ImageDraw.Draw(art)
    # the two arms that lift the deck, high in the air
    for a, b in (((2, 40), (60, 14)), ((126, 40), (68, 14))):
        d.line((a[0], a[1] + 2, b[0], b[1] + 2), fill=D(OCHRE), width=6)
        d.line((*a, *b), fill=B(OCHRE), width=5)
        d.line((a[0], a[1] - 2, b[0], b[1] - 2), fill=L(OCHRE), width=2)
        for k in range(16, 108, 6):
            d.line((b[0], k, b[0], k + 3), fill=rgba((92, 92, 108)))
        d.rectangle((a[0] - 1 if a[0] > 64 else a[0] - 2, 36, a[0] + (3 if a[0] < 64 else 1), 50), fill=rgba((104, 100, 112)))
    # the far rail of the deck
    d.rectangle((28, 104, 100, 107), fill=B(OCHRE))
    d.line((28, 104, 100, 104), fill=L(OCHRE))
    d.rectangle((28, 120, 100, 127), fill=D(PLANK))
    d.line((28, 120, 100, 120), fill=L(PLANK))
    for x in range(30, 100, 14):
        d.rectangle((x, 104, x + 2, 120), fill=B(OCHRE))
        d.line((x + 2, 105, x + 2, 120), fill=D(OCHRE))
    return outlined(art)


# ---------------------------------------------------------------- the pieces to walk round


def wall_piece():
    """A real slab of the wall of Berlin, faded paint and rusty bars, in its black frame, 48 x 120."""
    art, d = sheet(48, 120)
    grey = ramp5((222, 224, 222), (118, 120, 128))
    px = art.load()
    rng = random.Random("berlin")
    spots = [(rng.randint(10, 38), rng.randint(20, 100), rng.randint(3, 9), rng.uniform(-0.16, 0.1)) for _ in range(26)]
    for y in range(14, 106):
        for x in range(9, 39):
            light = 0.78 - 0.22 * (x - 9) / 30 + sum(k for a, b, r, k in spots if (x - a) ** 2 + (y - b) ** 2 < r * r)
            px[x, y] = toned(grey, light, x, y)
    # what is left of somebody's painting: a heart, a sun, a scribble; no words
    d.ellipse((12, 28, 21, 37), fill=rgba((238, 138, 128)))
    d.ellipse((19, 28, 28, 37), fill=rgba((238, 138, 128)))
    d.polygon([(12, 34), (28, 34), (20, 46)], fill=rgba((238, 138, 128)))
    d.ellipse((26, 50, 36, 60), fill=rgba((248, 214, 110)))
    d.line([(11, 66), (16, 60), (20, 68), (25, 62), (30, 70), (37, 64)], fill=rgba((92, 150, 206)), width=3)
    d.line([(10, 76), (18, 74), (27, 79), (37, 75)], fill=rgba((126, 190, 128)), width=3)
    # the hole with its bars
    d.polygon([(22, 84), (33, 82), (37, 93), (28, 99), (20, 93)], fill=rgba((92, 92, 100)))
    for x in (24, 28, 32):
        d.line((x, 83, x + 1, 98), fill=rgba((182, 98, 60)))
    d.line((21, 90, 36, 88), fill=rgba((182, 98, 60)))
    steel = ((104, 104, 120), (62, 62, 78), (42, 40, 56))
    for box in ((4, 8, 8, 112), (39, 8, 43, 112), (4, 4, 43, 13), (4, 104, 43, 111)):
        block(d, box, steel)
    block(d, (1, 111, 46, 117), GRANITE)
    for x in range(2, 46, 8):
        d.arc((x, 96, x + 7, 108), 180, 360, fill=INK)
        d.line((x, 102, x, 112), fill=INK)
        d.line((x + 7, 102, x + 7, 112), fill=INK)
    return under(outlined(art), lambda s: s.ellipse((2, 106, 47, 119), fill=SHADOW))


def mermaid():
    """The mermaid of Copenhagen, of green bronze, sitting on her boulder and looking at the lake, 64 x 88."""
    art, d = sheet(64, 88)
    boulder(art, (4, 46, 59, 84), ramp5((236, 190, 150), (118, 74, 66)), "mermaid")
    boulder(art, (0, 68, 24, 87), ramp5((236, 190, 150), (118, 74, 66)), "m2")
    boulder(art, (42, 70, 63, 87), ramp5((236, 190, 150), (118, 74, 66)), "m3")
    d = ImageDraw.Draw(art)
    g = [rgba(c) for c in GREEN_BRONZE]
    # the tail folded under her, its fin over the edge
    d.polygon([(20, 54), (24, 44), (40, 43), (52, 50), (54, 57), (44, 59), (26, 58)], fill=g[2])
    d.polygon([(24, 46), (40, 43), (49, 48), (36, 50)], fill=g[3])
    d.polygon([(48, 50), (58, 54), (62, 64), (54, 61), (50, 68), (48, 58)], fill=g[2])
    d.line((50, 53, 58, 62), fill=g[4])
    for x, y in ((28, 54), (33, 52), (38, 55), (43, 52), (46, 56)):
        d.arc((x - 3, y - 2, x + 3, y + 3), 0, 180, fill=g[0])
    # her back, the arm she leans on, the one on her lap
    d.polygon([(22, 48), (23, 28), (30, 24), (37, 28), (37, 44), (33, 49)], fill=g[2])
    d.polygon([(23, 46), (24, 29), (29, 26), (30, 46)], fill=g[3])
    d.line((23, 29, 17, 42, 19, 54), fill=g[3], width=4)
    d.line((36, 29, 41, 38, 35, 46), fill=g[1], width=4)
    # her head bent, and her long hair down the back
    d.ellipse((24, 8, 38, 24), fill=g[2])
    d.ellipse((28, 11, 38, 23), fill=g[4])
    d.point((35, 17), fill=g[0])
    d.line((33, 20, 36, 20), fill=g[1])
    d.polygon([(23, 14), (30, 8), (36, 10), (29, 14), (27, 24), (28, 36), (21, 36), (20, 24)], fill=g[1])
    d.line((25, 14, 23, 34), fill=g[3])
    return under(outlined(art), lambda s: s.ellipse((2, 74, 63, 87), fill=SHADOW))


def graces():
    """Three stone sisters in long robes, arm in arm on their pedestal, 64 x 96."""
    art, d = sheet(64, 96)
    block(d, (8, 70, 55, 90), GRANITE)
    d.rectangle((12, 74, 51, 86), fill=rgba(mix(GRANITE[0], GRANITE[1], 0.5)))
    block(d, (5, 66, 58, 70), GRANITE)
    block(d, (5, 89, 58, 93), GRANITE)
    m = [rgba(c) for c in MARBLE]
    for cx, dark in ((32, 1), (18, 0), (46, 0)):
        d.polygon([(cx - 8, 66), (cx - 5, 40), (cx - 6, 26), (cx + 6, 26), (cx + 5, 40), (cx + 8, 66)], fill=m[3 - dark])
        d.polygon([(cx + 2, 66), (cx + 1, 28), (cx + 6, 26), (cx + 5, 40), (cx + 8, 66)], fill=m[2 - dark])
        for x in (-5, -1, 3):
            d.line((cx + x // 2, 42, cx + x, 65), fill=m[1])
        d.line((cx - 5, 41, cx + 5, 41), fill=m[1])
        d.ellipse((cx - 6, 9, cx + 6, 24), fill=m[2 - dark])
        d.ellipse((cx - 3, 5, cx + 3, 11), fill=m[2 - dark])
        d.arc((cx - 5, 10, cx + 5, 20), 190, 300, fill=m[4 - dark])
        d.ellipse((cx - 4, 14, cx + 4, 25), fill=m[4 - dark])
        for x in (-2, 2):
            d.line((cx + x, 18, cx + x, 19), fill=m[0])
        d.point((cx, 22), fill=m[1])
        d.rectangle((cx - 1, 23, cx + 1, 27), fill=m[3 - dark])
    d.line((13, 29, 18, 37, 32, 33), fill=m[4], width=3)
    d.line((51, 29, 46, 37, 32, 33), fill=m[3], width=3)
    for x in range(9, 56, 5):
        ball(d, (x - 2, 86, x + 4, 92), ((120, 196, 108), (74, 146, 88), (44, 100, 78)))
        d.rectangle((x, 86, x + 1, 87), fill=rgba((236, 92, 92)))
    return under(outlined(art), lambda s: s.ellipse((4, 84, 62, 95), fill=SHADOW))


def greek_stage():
    """What stands over the Greek theatre: a small temple front between loose columns, one of them broken, on three
    steps, 128 x 112."""
    art, d = sheet(128, 112)
    warm = ramp5((250, 226, 160), (142, 98, 70))
    for i, y in enumerate((90, 96, 102)):
        d.rectangle((6 - i * 3, y, 121 + i * 3, y + 6), fill=rgba(warm[3]))
        d.line((6 - i * 3, y, 121 + i * 3, y), fill=rgba(warm[4]))
        d.line((6 - i * 3, y + 5, 121 + i * 3, y + 5), fill=rgba(warm[1]))
    for x, top in ((10, 26), (110, 46), (40, 36), (56, 36), (72, 36), (84, 36)):
        shaft(art, x, x + 8, top + 4, 86, warm, 3)
        d = ImageDraw.Draw(art)
        d.rectangle((x - 2, 86, x + 10, 89), fill=rgba(warm[3]))
        d.line((x + 4, 89, x + 10, 89), fill=rgba(warm[1]))
        if x != 110:
            d.rectangle((x - 2, top, x + 10, top + 4), fill=rgba(warm[4]))
            d.line((x - 1, top + 4, x + 10, top + 4), fill=rgba(warm[1]))
    d.polygon([(110, 50), (113, 46), (115, 49), (118, 45), (118, 52), (110, 53)], fill=rgba(warm[4]))
    d.rectangle((34, 28, 98, 35), fill=rgba(warm[3]))
    d.line((34, 28, 98, 28), fill=rgba(warm[4]))
    for x in range(37, 97, 7):
        d.rectangle((x, 30, x + 2, 34), fill=rgba(warm[1]))
    d.polygon([(30, 28), (66, 8), (102, 28)], fill=rgba(warm[4]))
    d.polygon([(40, 26), (66, 12), (92, 26)], fill=rgba(warm[2]))
    ball(d, (62, 17, 70, 25), (warm[4], warm[3], warm[1]))
    return under(outlined(art), lambda s: s.rectangle((0, 100, 127, 111), fill=SHADOW))


def sleeping_giant():
    """The head of a sleeping giant woman with leaves in her hair, chin on her hand, 96 x 104: children play in her."""
    art, d = sheet(96, 104)
    hair = ramp5((222, 212, 150), (98, 96, 66))
    skin = ramp5((250, 238, 200), (166, 138, 108))
    d.ellipse((12, 4, 84, 84), fill=rgba(hair[2]))
    d.polygon([(16, 30), (2, 100), (94, 100), (80, 30)], fill=rgba(hair[2]))
    for i in range(13):
        x = 6 + i * 7
        d.line([(48 + (x - 48) * 0.35, 6 + abs(i - 6)), (48 + (x - 48) * 0.95, 40), (x, 100)], fill=rgba(hair[1 if i % 2 else 4 if i < 7 else 3]), width=2)
    d.ellipse((25, 22, 71, 84), fill=rgba(skin[3]))
    d.pieslice((25, 22, 71, 84), 290, 80, fill=rgba(skin[2]))
    d.ellipse((27, 24, 62, 80), fill=rgba(skin[3]))
    d.ellipse((30, 28, 50, 44), fill=rgba(skin[4]))
    d.polygon([(22, 44), (30, 24), (48, 17), (66, 24), (74, 44), (64, 32), (48, 26), (34, 32)], fill=rgba(hair[3]))
    d.line([(24, 40), (33, 27), (48, 21), (62, 27)], fill=rgba(hair[4]), width=2)
    for x in (33, 54):
        d.arc((x, 42, x + 13, 54), 15, 165, fill=INK, width=2)
        d.arc((x, 36, x + 13, 46), 200, 340, fill=rgba(hair[0]), width=2)
        for k in (2, 6, 10):
            d.line((x + k, 53, x + k - (1 if x < 48 else -1), 56), fill=INK)
    d.line([(47, 48), (45, 60), (51, 61)], fill=rgba(skin[1]), width=2)
    d.arc((40, 60, 58, 74), 20, 160, fill=rgba((186, 82, 84)), width=3)
    for x in (31, 58):
        d.ellipse((x, 57, x + 8, 63), fill=rgba((244, 188, 156)))
    d.rounded_rectangle((20, 84, 78, 99), 7, fill=rgba(skin[3]))
    d.line((24, 85, 74, 85), fill=rgba(skin[4]), width=2)
    d.line((24, 98, 76, 98), fill=rgba(skin[1]), width=2)
    for x in (30, 40, 50):
        d.line((x, 88, x, 98), fill=rgba(skin[1]))
    leaf = ((150, 214, 110), (92, 164, 84), (54, 112, 72))
    for x, y in ((22, 26), (32, 14), (46, 9), (62, 14), (73, 26), (14, 52), (82, 56), (10, 76), (86, 80)):
        ball(d, (x - 4, y - 3, x + 4, y + 3), leaf)
    for x, y in ((27, 19), (54, 9), (68, 19)):
        d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=rgba((246, 150, 130)))
    return under(outlined(art), lambda s: s.ellipse((0, 90, 95, 103), fill=SHADOW))


def waterfall():
    """A wall of brown rock with its wooden rail on top and the water falling over it in threads, 128 x 112."""
    art, d = sheet(128, 112)
    brown = ramp5((226, 194, 148), (88, 62, 58))
    for i, box in enumerate([(2, 26, 40, 100), (94, 32, 127, 102), (22, 20, 62, 56), (52, 20, 92, 56), (80, 24, 116, 60)]):
        boulder(art, box, brown, f"fall{i}")
    d = ImageDraw.Draw(art)
    d.rectangle((30, 44, 102, 104), fill=rgba((66, 50, 58)))
    for x0, x1, y0 in ((34, 52, 36), (56, 66, 40), (70, 84, 37), (88, 98, 42)):
        d.rectangle((x0, y0, x1, 103), fill=B(FOAM))
        d.rectangle((x0, y0, x1, y0 + 3), fill=L(FOAM))
        for x in range(x0, x1 + 1, 4):
            d.line((x, y0, x, 104), fill=L(FOAM))
            d.line((x + 2, y0 + 8, x + 2, 98), fill=D(FOAM))
    for i, box in enumerate([(8, 86, 34, 109), (48, 92, 74, 110), (92, 86, 122, 110)]):
        boulder(art, box, brown, f"low{i}")
    d = ImageDraw.Draw(art)
    for x in (34, 58, 74, 88):
        d.ellipse((x - 5, 98, x + 14, 109), fill=L(FOAM))
        d.ellipse((x - 1, 101, x + 10, 107), fill=B(FOAM))
    for x in range(12, 120, 21):
        d.rectangle((x, 6, x + 3, 26), fill=B(PLANK))
        d.line((x, 6, x, 26), fill=L(PLANK))
    for y in (9, 16):
        d.line((6, y + 1, 122, y + 3), fill=D(PLANK), width=3)
        d.line((6, y, 122, y + 2), fill=L(PLANK), width=2)
    return outlined(art)


def flags_fountain():
    """The round fountain of the square of Europe, with coloured pennants on poles about it, 64 x 96."""
    art, d = sheet(64, 96)
    colours = [(236, 92, 84), (252, 206, 84), (92, 170, 232), (126, 200, 120)]
    for i, (x, top) in enumerate(((6, 14), (21, 4), (36, 4), (50, 14))):
        d.line((x, top, x, 74), fill=rgba((232, 234, 240)))
        d.line((x + 1, top, x + 1, 74), fill=rgba((150, 154, 170)))
        c = colours[i]
        d.polygon([(x + 2, top + 1), (x + 12, top + 4), (x + 2, top + 12)], fill=rgba(c))
        d.line((x + 2, top + 11, x + 8, top + 7), fill=rgba(mix(c, INK[:3], 0.3)))
    d.ellipse((1, 62, 62, 94), fill=rgba(GRANITE[2]))
    d.ellipse((1, 58, 62, 90), fill=rgba(GRANITE[0]))
    d.ellipse((6, 61, 57, 86), fill=D(POOL))
    d.ellipse((6, 64, 57, 86), fill=B(POOL))
    for r, y in ((14, 0), (8, 4)):
        d.arc((31 - r, 40 + y, 31 + r, 90 - y), 180, 360, fill=L(FOAM), width=2)
    d.line((31, 34, 31, 76), fill=L(FOAM), width=3)
    d.line((32, 38, 32, 76), fill=B(FOAM))
    for x, y in ((31, 78), (17, 70), (45, 70)):
        d.ellipse((x - 6, y - 2, x + 6, y + 3), outline=L(FOAM))
    return under(outlined(art), lambda s: s.ellipse((0, 72, 63, 95), fill=SHADOW))


# ---------------------------------------------------------------- Torrejon


LIME = ramp5((252, 240, 210), (142, 120, 108))
OCHRE_BRICK = ((246, 206, 160), (226, 176, 126), (178, 126, 92))
RED_BRICK = ((220, 136, 104), (186, 98, 76), (134, 64, 60))
TILE = ramp5((226, 142, 98), (118, 62, 56))
LETTERS = {"A": "010101111101101", "E": "111100110100111", "I": "111010010010111", "J": "001001001101010", "L": "100100100100111",
           "M": "101111111101101", "N": "110101101101101", "O": "111101101101111", "S": "011100010001110", "T": "111010010010010",
           "U": "101101101101111", "Y": "101101010010010"}


def lettered(d, x, y, word, ink, size=1):
    """Writes `word` in letters of 3 x 5 dots from (x, y), a dot being `size` pixels."""
    for c in word:
        for i, on in enumerate(LETTERS[c]):
            if on == "1":
                d.rectangle((x + i % 3 * size, y + i // 3 * size, x + i % 3 * size + size - 1, y + i // 3 * size + size - 1), fill=ink)
        x += 4 * size


def tiles(art, corners, seed=0):
    """A roof of round clay tiles inside the four `corners` (top left, top right, bottom right, bottom left)."""
    mask = Image.new("L", art.size, 0)
    ImageDraw.Draw(mask).polygon(corners, fill=255)
    px, inside = art.load(), mask.load()
    y0, y1 = min(c[1] for c in corners), max(c[1] for c in corners)
    for y in range(max(0, y0), min(art.height, y1 + 1)):
        for x in range(art.width):
            if inside[x, y]:
                wave = (x + seed) % 6
                light = (0.55, 0.8, 0.95, 0.7, 0.4, 0.15)[wave] - 0.18 * ((y - y0) % 7 == 6) - 0.15 * (y - y0) / max(1, y1 - y0) + 0.05
                px[x, y] = toned(TILE, light, x, y)
    ImageDraw.Draw(art).line((corners[3], corners[2]), fill=rgba(TILE[0]))


def slate(art, cx, points):
    """A roof of slate whose half width is given at heights: [(y, half)]."""
    px = art.load()
    for y in range(points[0][0], points[-1][0] + 1):
        half = along(points, y)
        for x in range(round(cx - half), round(cx + half) + 1):
            n = (x - cx) / max(1.0, half)
            light = 0.72 - 0.5 * max(0.0, n + 0.2) - 0.12 * ((y % 6 == 0) or (x + y // 6 * 4) % 8 == 0)
            px[x, y] = toned(SLATE, light, x, y)


def san_juan():
    """The church on the square: a tower of pale stone with its clock and its needle of slate, and beside it the long
    nave of ochre brick with a lantern at its end, 224 x 320."""
    art, d = sheet(224, 320)
    # the nave, its far end and the lantern over it
    ashlar(art, (176, 126, 199, 158), LIME, "lantern", 0.8, 6, 10, 0.3)
    slate(art, 187, [(88, 1), (106, 4), (118, 9), (126, 15)])
    d = ImageDraw.Draw(art)
    d.line((187, 74, 187, 88), fill=INK)
    d.line((184, 79, 190, 79), fill=INK)
    window(d, 184, 134, 7, 13, LIME, "round")
    tiles(art, [(78, 166), (196, 150), (222, 176), (70, 176)])
    bricks(art, (76, 176, 218, 312), OCHRE_BRICK, "nave")
    bricks(art, (172, 176, 218, 312), (OCHRE_BRICK[1], mix(OCHRE_BRICK[1], OCHRE_BRICK[2], 0.5), OCHRE_BRICK[2]), "end")
    d = ImageDraw.Draw(art)
    band(d, 74, 220, 175, LIME, 4)
    # the chapel that juts out, under its own tiles
    bricks(art, (132, 236, 188, 312), OCHRE_BRICK, "chapel")
    tiles(art, [(134, 218), (180, 218), (194, 238), (126, 238)], 3)
    d = ImageDraw.Draw(art)
    for x, y, w, h in ((96, 196, 9, 19), (118, 196, 9, 19), (154, 194, 9, 17), (196, 200, 9, 19), (154, 250, 11, 18), (200, 252, 8, 18)):
        window(d, x, y, w, h, LIME, "round")
    for x0, x1 in ((76, 80), (168, 172), (214, 218)):
        for y in range(180, 312, 10):
            d.rectangle((x0, y, x1, y + 5), fill=rgba(LIME[4]))
            d.line((x0, y + 5, x1, y + 5), fill=rgba(LIME[1]))
    ashlar(art, (76, 300, 218, 313), LIME, "socle", 0.6, 7, 14, 0.2)
    # the stone doorway
    ashlar(art, (92, 250, 125, 313), LIME, "porch", 0.88, 8, 12)
    d = ImageDraw.Draw(art)
    d.polygon([(88, 250), (108, 236), (129, 250)], fill=rgba(LIME[4]))
    d.polygon([(97, 249), (108, 241), (120, 249)], fill=rgba(LIME[2]))
    band(d, 88, 129, 249, LIME, 4)
    d.rectangle((99, 268, 118, 313), fill=rgba((112, 74, 58)))
    d.pieslice((99, 259, 118, 278), 180, 360, fill=rgba((112, 74, 58)))
    d.line((108, 260, 108, 313), fill=rgba((66, 42, 44)))
    for x in (102, 112):
        for y in (272, 286, 299):
            d.rectangle((x, y, x + 3, y + 8), fill=rgba((148, 100, 72)))
            d.line((x + 3, y, x + 3, y + 8), fill=rgba((82, 52, 48)))
    # the tower: four stages, each with its string course
    ashlar(art, (6, 112, 60, 313), LIME, "torre", 0.82, 8, 15)
    ashlar(art, (61, 112, 75, 313), LIME, "costado", 0.36, 8, 12)
    d = ImageDraw.Draw(art)
    for y in (160, 206, 262):
        band(d, 4, 77, y, LIME, 4)
    for x in (13, 24, 38, 49):
        d.rectangle((x - 1, 122, x + 7, 152), fill=rgba(LIME[4]))
        d.rectangle((x, 128, x + 6, 151), fill=rgba((60, 58, 80)))
        d.pieslice((x, 123, x + 6, 133), 180, 360, fill=rgba((60, 58, 80)))
        d.line((x, 128, x, 151), fill=rgba((38, 36, 56)))
        ball(d, (x + 1, 136, x + 5, 142), (GOLD[4], GOLD[3], GOLD[1]))
    clock_face(d, 33, 183, 14)
    window(d, 28, 222, 9, 18, LIME, "round")
    window(d, 30, 280, 7, 12, LIME, "round")
    band(d, 2, 79, 107, LIME, 6)
    # the flared slate, the little drum with its openings, and the needle
    slate(art, 40, [(74, 9), (84, 12), (95, 22), (106, 40)])
    d = ImageDraw.Draw(art)
    slate(art, 40, [(50, 8), (74, 8)])
    band(d, 30, 50, 46, SLATE, 5)
    slate(art, 40, [(10, 0), (30, 3), (46, 9)])
    for x in (35, 42):
        d.rectangle((x, 56, x + 3, 69), fill=rgba((34, 38, 56)))
    for x in (20, 54):
        d.polygon([(x - 4, 102), (x + 1, 94), (x + 6, 102)], fill=rgba(SLATE[4]))
        d.rectangle((x - 1, 98, x + 3, 102), fill=rgba((34, 38, 56)))
    d.line((40, 0, 40, 12), fill=INK)
    d.line((37, 3, 43, 3), fill=INK)
    ball(d, (37, 8, 43, 14), (GOLD[4], GOLD[3], GOLD[1]))
    return under(outlined(art), lambda s: s.rectangle((2, 306, 223, 319), fill=SHADOW))


def town_hall():
    """The town hall on the square: a white front of three bays with the blue panel over it, and brick wings with an
    arch at the ground, 256 x 224."""
    art, d = sheet(256, 224)
    # the wings
    for x0, x1 in ((2, 80), (176, 253)):
        bricks(art, (x0, 44, x1, 216), RED_BRICK, f"ala{x0}")
        tiles(art, [(x0 + 8, 18), (x1 - 8, 18), (min(255, x1 + 4), 36), (max(0, x0 - 4), 36)])
        d = ImageDraw.Draw(art)
        band(d, max(0, x0 - 2), min(255, x1 + 2), 37, LISBON, 6)
        for x in (x0 + 12, x0 + 34, x0 + 56):
            window(d, x, 54, 10, 16, LISBON, "round")
            window(d, x, 92, 10, 22, LISBON)
            d.rectangle((x - 3, 108, x + 12, 115), fill=INK)
            for bar in range(x - 2, x + 12, 2):
                d.line((bar, 109, bar, 114), fill=rgba((120, 122, 140)))
        ashlar(art, (x0, 138, x1, 217), LISBON, f"zocalo{x0}", 0.8, 8, 15)
        d = ImageDraw.Draw(art)
        band(d, x0, x1, 134, LISBON, 4)
        mid = (x0 + x1) // 2
        d.rectangle((mid - 25, 176, mid + 25, 217), fill=rgba(LISBON[4]))
        d.pieslice((mid - 25, 150, mid + 25, 202), 180, 360, fill=rgba(LISBON[4]))
        d.rectangle((mid - 20, 177, mid + 20, 217), fill=rgba((66, 62, 84)))
        d.pieslice((mid - 20, 156, mid + 20, 198), 180, 360, fill=rgba((66, 62, 84)))
        for x in (mid - 12, mid, mid + 12):
            d.line((x, 162, x, 217), fill=rgba((96, 92, 116)), width=2)
        d.line((mid - 20, 178, mid + 20, 178), fill=rgba((96, 92, 116)), width=2)
        d.rectangle((mid - 19, 196, mid + 19, 216), fill=rgba((234, 190, 118)))
        d.line((mid, 196, mid, 217), fill=rgba((96, 92, 116)), width=2)
    # the white front
    ashlar(art, (78, 40, 178, 217), LISBON, "ayto", 0.9, 9, 17)
    tiles(art, [(80, 22), (176, 22), (184, 36), (72, 36)], 2)
    d = ImageDraw.Draw(art)
    band(d, 74, 182, 36, LISBON, 5)
    d.rectangle((86, 46, 170, 72), fill=INK)
    d.rectangle((87, 47, 169, 71), fill=rgba((126, 190, 232)))
    d.line((87, 47, 169, 47), fill=rgba((184, 224, 246)))
    d.line((87, 71, 169, 71), fill=rgba((78, 138, 192)))
    lettered(d, 105, 57, "AYUNTAMIENTO", rgba((64, 62, 140)))
    for y, h in ((82, 13), (112, 20)):
        for x in (90, 158):
            window(d, x, y, 9, h, LISBON)
    d.rectangle((118, 78, 138, 102), fill=rgba((86, 122, 104)))
    d.rectangle((121, 81, 135, 99), fill=rgba(LIME[3]), outline=rgba(LIME[4]))
    window(d, 124, 112, 9, 20, LISBON)
    d.rectangle((82, 126, 174, 137), fill=INK)
    for bar in range(83, 174, 3):
        d.line((bar, 128, bar, 136), fill=rgba((120, 122, 140)))
    d.line((82, 126, 174, 126), fill=rgba((156, 160, 176)))
    band(d, 80, 176, 138, LISBON, 4)
    # plain flags, one colour each
    for x, c in ((98, (236, 92, 84)), (116, (252, 206, 84)), (136, (126, 200, 120)), (154, (92, 170, 232))):
        d.line((x, 104, x, 140), fill=rgba((214, 218, 226)), width=2)
        d.polygon([(x + 2, 105), (x + 11, 109), (x + 9, 126), (x + 2, 129)], fill=rgba(c))
        d.line((x + 6, 108, x + 6, 126), fill=rgba(mix(c, INK[:3], 0.25)))
    # the porch: piers and glass doors
    d.rectangle((84, 152, 172, 217), fill=rgba((62, 64, 88)))
    for x in range(88, 172, 14):
        d.rectangle((x, 162, x + 10, 216), fill=rgba((104, 132, 160)))
        d.line((x + 2, 164, x + 8, 176), fill=rgba((186, 214, 232)))
    d.line((84, 153, 172, 153), fill=rgba((40, 40, 60)), width=3)
    for x in (82, 108, 140, 166):
        d.rectangle((x, 146, x + 8, 217), fill=rgba(LISBON[4]))
        d.rectangle((x + 6, 146, x + 8, 217), fill=rgba(LISBON[1]))
    return under(outlined(art), lambda s: s.rectangle((0, 210, 255, 223), fill=SHADOW))


def torrejon_station():
    """The railway station: a long brick front with a ribbon of windows, its square clock tower, two blue parasols
    and a palm, 224 x 192."""
    art, d = sheet(224, 192)
    bricks(art, (60, 40, 176, 78), (RED_BRICK[1], mix(RED_BRICK[1], RED_BRICK[2], 0.5), RED_BRICK[2]), "alto")
    d.rectangle((66, 30, 160, 42), fill=rgba((86, 90, 108)))
    for x in range(68, 160, 8):
        d.rectangle((x, 32, x + 5, 40), fill=rgba((132, 150, 172)))
        d.line((x, 32, x + 5, 32), fill=rgba((186, 204, 220)))
    bricks(art, (2, 70, 190, 186), RED_BRICK, "bajo")
    d = ImageDraw.Draw(art)
    band(d, 56, 180, 42, LISBON, 5)
    band(d, 0, 192, 68, LISBON, 5)
    for x in range(8, 184, 15):
        window(d, x, 80, 11, 17, LISBON)
    band(d, 0, 192, 106, LISBON, 4)
    d.rectangle((74, 111, 170, 127), fill=INK)
    d.rectangle((75, 112, 169, 126), fill=rgba((58, 122, 186)))
    d.line((75, 112, 169, 112), fill=rgba((128, 184, 232)))
    lettered(d, 91, 115, "LEJANIAS", (255, 255, 255, 255), 2)
    d.rectangle((134, 113, 135, 113), fill=(255, 255, 255, 255))
    d.rectangle((4, 130, 188, 134), fill=rgba(LISBON[4]))
    d.line((4, 134, 188, 134), fill=rgba(LISBON[1]))
    d.rectangle((6, 135, 186, 186), fill=rgba((58, 60, 84)))
    for x in range(8, 184, 18):
        d.rectangle((x, 140, x + 14, 185), fill=rgba((106, 140, 168)))
        d.rectangle((x, 164, x + 14, 185), fill=rgba((82, 108, 142)))
        d.line((x + 3, 143, x + 10, 157), fill=rgba((194, 222, 238)), width=2)
    d.rectangle((98, 140, 130, 186), fill=rgba((252, 228, 160)))
    d.line((114, 140, 114, 186), fill=INK, width=2)
    d.rectangle((98, 140, 130, 186), outline=INK)
    # the clock tower
    bricks(art, (178, 12, 208, 186), RED_BRICK, "reloj")
    bricks(art, (209, 12, 220, 186), (RED_BRICK[2], mix(RED_BRICK[1], RED_BRICK[2], 0.8), mix(RED_BRICK[2], INK[:3], 0.3)), "reloj2")
    d = ImageDraw.Draw(art)
    band(d, 176, 222, 8, LISBON, 5)
    d.rectangle((182, 18, 204, 40), fill=rgba(LISBON[4]), outline=INK)
    clock_face(d, 193, 29, 10)
    for y in (64, 92, 120):
        d.rectangle((191, y, 194, y + 14), fill=rgba((52, 56, 80)))
    # parasols like pyramids upside down, and a palm in its tub
    for x in (28, 152):
        d.line((x, 146, x, 188), fill=rgba((216, 222, 232)), width=3)
        d.line((x + 1, 146, x + 1, 188), fill=rgba((130, 136, 156)))
        d.polygon([(x - 24, 136), (x + 24, 136), (x + 2, 154), (x - 2, 154)], fill=B(BLUE))
        d.polygon([(x - 24, 136), (x - 4, 136), (x - 1, 154)], fill=L(BLUE))
        d.polygon([(x + 24, 136), (x + 8, 136), (x + 1, 154)], fill=D(BLUE))
        d.line((x - 24, 135, x + 24, 135), fill=INK)
    palm(art, 60, 184)
    return under(outlined(art), lambda s: s.rectangle((0, 180, 223, 191), fill=SHADOW))


def palm(art, cx, foot):
    """A palm in a white tub."""
    d = ImageDraw.Draw(art)
    for y in range(foot - 50, foot - 8):
        d.line((cx - 2, y, cx + 2, y), fill=rgba(THATCH[3 if y % 4 else 1]))
        d.point((cx + 2, y), fill=rgba(THATCH[0]))
    for a, far in ((200, 24), (225, 24), (250, 20), (290, 20), (315, 24), (340, 24), (170, 18), (10, 18)):
        t = math.radians(a)
        tip = (cx + far * math.cos(t), foot - 50 + far * 0.8 * math.sin(t) + 6)
        mid = (cx + far * 0.55 * math.cos(t), foot - 50 + far * math.sin(t) * 0.8 - 5)
        d.line([(cx, foot - 50), mid, tip], fill=rgba((44, 104, 78)), width=5)
        d.line([(cx, foot - 51), (mid[0], mid[1] - 1), (tip[0], tip[1] - 1)], fill=rgba((104, 180, 100)), width=2)
    d.polygon([(cx - 9, foot - 10), (cx + 9, foot - 10), (cx + 6, foot), (cx - 6, foot)], fill=rgba(LISBON[3]))
    d.line((cx - 9, foot - 10, cx + 9, foot - 10), fill=rgba(LISBON[4]), width=2)


# ---------------------------------------------------------------- the iron bridge


def iron_bridge():
    """The iron bridge over the Henares seen along its deck: two walls of riveted lattice that lean out, tied over
    the walkers' heads, and its ends on blocks of stone, 128 x 256. Its two middle columns are open."""
    art, d = sheet(128, 256)
    iron = ((206, 124, 86), (152, 78, 54), (98, 48, 46))
    inner = ((160, 90, 64), (114, 58, 48), (76, 40, 46))
    rust = (222, 146, 98)
    near, far, high = 246, 80, 76
    # the stone it rests on, the far side first
    for y0 in (62, 226):
        for x0 in (0, 98):
            ashlar(art, (x0, y0, x0 + 29, y0 + 27), LIME, f"estribo{x0}{y0}", 0.5 if x0 else 0.62, 9, 14)
            block(ImageDraw.Draw(art), (x0, y0 - 4, x0 + 29, y0), three(LIME))
    d = ImageDraw.Draw(art)
    panels = 6
    step = (near - far) / panels
    for side in (0, 1):
        low, top = (30, 9) if side == 0 else (97, 118)
        m = iron if side == 0 else inner
        for i in range(panels):
            ya, yb = near - i * step, near - (i + 1) * step
            beam(d, (low, ya), (top, yb - high), m, 2)
            beam(d, (top, ya - high), (low, yb), m, 2)
            middle = ((low + top) // 2, round((ya + yb) / 2 - high / 2))
            d.rectangle((middle[0] - 2, middle[1] - 2, middle[0] + 2, middle[1] + 2), fill=D(m))
            d.point((middle[0], middle[1]), fill=L(m))
        for i in range(panels + 1):
            y = near - i * step
            beam(d, (low, y), (top, y - high), m, 3)
        for x, lift in ((low, 0), (top, high)):
            d.rectangle((x - 3, far - lift, x + 3, near - lift), fill=INK)
            d.rectangle((x - 2, far - lift, x + 2, near - lift), fill=B(m))
            d.line((x - 2, far - lift, x - 2, near - lift), fill=L(m))
            d.line((x + 2, far - lift, x + 2, near - lift), fill=D(m))
            for y in range(round(far - lift) + 4, round(near - lift), 7):
                d.point((x, y), fill=L(iron))
            for y in range(round(far - lift) + 20, round(near - lift), 47):
                d.line((x + 1, y, x + 1, y + 5), fill=rgba(rust))
    # the ties overhead
    for i in range(panels + 1):
        y = round(near - i * step - high)
        if i < panels:
            next_y = round(near - (i + 1) * step - high)
            d.line((12, y, 116, next_y), fill=D(iron), width=1)
            d.line((116, y, 12, next_y), fill=D(iron), width=1)
        d.rectangle((9, y - 2, 118, y + 1), fill=INK)
        d.line((10, y - 1, 117, y - 1), fill=L(iron))
        d.line((10, y, 117, y), fill=B(iron))
    # the gate at the near end: its lintel of lattice and its brackets
    y = near - high
    d.rectangle((6, y - 8, 121, y + 6), fill=INK)
    d.rectangle((7, y - 7, 120, y + 5), fill=D(iron))
    for x in range(8, 118, 10):
        d.line((x, y - 5, x + 10, y + 3), fill=B(iron))
        d.line((x + 10, y - 5, x, y + 3), fill=L(iron))
    for yy, tone in ((y - 7, L(iron)), (y - 6, B(iron)), (y + 4, B(iron)), (y + 5, D(iron))):
        d.line((7, yy, 120, yy), fill=tone)
    for x, side in ((14, 1), (113, -1)):
        d.arc((x - 20 if side < 0 else x, y + 5, x if side < 0 else x + 20, y + 29), 270 if side < 0 else 180, 360 if side < 0 else 270, fill=B(iron), width=2)
    d.rectangle((52, y - 6, 75, y + 4), fill=INK)
    d.rectangle((53, y - 5, 74, y + 3), fill=rgba(GOLD[2]))
    for i, digit in enumerate(("010110010010111", "111101111101111", "111101111101111", "111101111001111")):
        for k, on in enumerate(digit):
            if on == "1":
                d.point((56 + i * 4 + k % 3, y - 3 + k // 3), fill=INK)
    return outlined(art)


# ---------------------------------------------------------------- small things


def urn():
    """A stone urn of red flowers on its pedestal, which lines the avenue of the tower."""
    art, d = sheet(32, 56)
    d.rectangle((6, 34, 25, 53), fill=INK)
    block(d, (7, 38, 24, 48), GRANITE)
    d.rectangle((10, 41, 21, 46), fill=rgba(mix(GRANITE[1], GRANITE[2], 0.4)))
    block(d, (7, 35, 24, 37), (GRANITE[0], GRANITE[0], GRANITE[1]))
    block(d, (6, 49, 25, 52), GRANITE)
    d.rectangle((12, 29, 19, 34), fill=INK)
    block(d, (13, 29, 18, 34), GRANITE)
    d.pieslice((5, 12, 26, 32), 0, 180, fill=INK)
    d.pieslice((6, 12, 25, 31), 0, 180, fill=B(GRANITE))
    d.line((9, 23, 11, 28), fill=L(GRANITE), width=2)
    d.line((22, 23, 19, 28), fill=D(GRANITE), width=2)
    d.rectangle((3, 18, 28, 22), fill=INK)
    block(d, (4, 19, 27, 21), GRANITE)
    green, red = ((104, 178, 96), (62, 134, 84), (40, 96, 76)), ((255, 150, 120), (226, 72, 72), (168, 44, 66))
    for x, y, r in ((9, 14, 6), (22, 14, 6), (15, 10, 7), (16, 15, 6)):
        ball(d, (x - r, y - r, x + r, y + r), green)
    d.rectangle((4, 18, 27, 18), fill=INK)
    for x, y in ((8, 12), (14, 7), (20, 10), (24, 15), (13, 14), (18, 15), (6, 16)):
        d.rectangle((x - 1, y - 1, x + 2, y + 2), fill=D(red))
        d.rectangle((x - 1, y - 1, x + 1, y + 1), fill=B(red))
        d.point((x - 1, y - 1), fill=L(red))
    return under(art, lambda s: s.ellipse((4, 47, 30, 55), fill=SHADOW))


WHITE_WALL = ramp5((252, 250, 244), (150, 148, 160))
OLD_RED = ((226, 150, 112), (196, 112, 84), (142, 74, 64))
CONCRETE = ramp5((236, 226, 202), (128, 118, 110))
IRON = (46, 44, 58)


def long_balcony(d, x0, x1, y, high=7):
    """A balcony of black iron along a front: its floor, its rail and its thin bars."""
    d.rectangle((x0, y, x1, y + 1), fill=rgba((92, 88, 100)))
    d.line((x0, y - high, x1, y - high), fill=rgba(IRON))
    for x in range(x0, x1 + 1, 3):
        d.line((x, y - high, x, y), fill=rgba(IRON))


def striped(d, x0, x1, y, colour, deep=5):
    """An awning in stripes of `colour` and white."""
    for i, x in enumerate(range(x0, x1 + 1, 3)):
        d.rectangle((x, y, min(x + 2, x1), y + deep - 1), fill=rgba(colour if i % 2 == 0 else (248, 244, 234)))
    d.line((x0, y + deep, x1, y + deep), fill=rgba(mix(colour, INK[:3], 0.4)))


def arcaded_flats(across, door, seed):
    """Flats of the main square, `across` tiles wide and 140 high: white piers and low arches at the ground with shops
    in their shade, two white floors behind long iron balconies, a top floor of brick under a tile roof; the way in
    is under the arch of the tile `door`."""
    wide, foot = across * 32, 133
    art, d = sheet(wide, 140)
    tiles(art, [(6, 3), (wide - 7, 3), (wide - 2, 16), (1, 16)], seed)
    bricks(art, (3, 17, wide - 4, 44), RED_BRICK, f"soportal{seed}")
    d = ImageDraw.Draw(art)
    band(d, 1, wide - 2, 15, LISBON, 3)
    d.rectangle((3, 45, wide - 4, 101), fill=rgba(WHITE_WALL[4]))
    speckle(art, (3, 45, wide - 4, 101), [WHITE_WALL[3]], 0.06, seed)
    band(d, 2, wide - 3, 44, LISBON, 2)
    for t in range(across):
        mid = t * 32 + 16
        for x in (mid - 10, mid + 4):
            window(d, x, 23, 7, 13, LISBON)
            for y in (50, 78):
                d.rectangle((x - 1, y - 1, x + 7, y + 17), fill=rgba(WHITE_WALL[2]))
                d.rectangle((x, y, x + 6, y + 16), fill=rgba(GLASS[0]))
                d.rectangle((x, y, x + 2, y + 7), fill=rgba(GLASS[2]))
    for y in (71, 99):
        long_balcony(d, 4, wide - 5, y)
    d.rectangle((3, 102, wide - 4, foot), fill=rgba((58, 56, 76)))
    for t in range(across):
        x0 = t * 32
        if t == door:
            d.rectangle((x0 + 9, 113, x0 + 22, foot), fill=rgba(PLANK[1]), outline=rgba(PLANK[2]))
            d.line((x0 + 16, 114, x0 + 16, foot), fill=rgba(PLANK[2]))
        else:
            d.rectangle((x0 + 8, 114, x0 + 23, foot - 5), fill=rgba(GLASS[1]))
            d.rectangle((x0 + 8, 114, x0 + 13, 120), fill=rgba(GLASS[3]))
            d.rectangle((x0 + 8, foot - 4, x0 + 23, foot), fill=rgba((84, 80, 98)))
    d.rectangle((2, 102, wide - 3, 109), fill=rgba(WHITE_WALL[4]))
    d.line((2, 102, wide - 3, 102), fill=rgba(WHITE_WALL[2]))
    for t in range(across):
        d.pieslice((t * 32 + 5, 105, t * 32 + 26, 119), 180, 360, fill=rgba((58, 56, 76)))
    for t in range(across + 1):
        x = min(max(t * 32 - 3, 2), wide - 9)
        d.rectangle((x, 105, x + 6, foot), fill=rgba(WHITE_WALL[4]))
        d.line((x + 6, 108, x + 6, foot), fill=rgba(WHITE_WALL[1]))
        d.rectangle((x - 1, foot - 3, x + 7, foot), fill=rgba(WHITE_WALL[2]))
    return under(outlined(art), lambda s: s.rectangle((0, foot - 4, wide - 1, 139), fill=SHADOW))


def brick_flats(across, door, seed, awning):
    """Flats of the town's streets, `across` tiles wide and 168 high: four floors of red brick, each window behind a
    rail of iron and some under a striped awning, over a ground floor of shops; a flat roof behind its parapet."""
    wide, foot = across * 32, 161
    art, d = sheet(wide, 168)
    bricks(art, (3, 12, wide - 4, 132), RED_BRICK, f"pisos{seed}")
    d = ImageDraw.Draw(art)
    d.rectangle((wide - 34, 1, wide - 22, 7), fill=rgba(LISBON[2]), outline=rgba(LISBON[0]))
    d.rectangle((1, 6, wide - 2, 12), fill=rgba(LISBON[3]), outline=rgba(LISBON[1]))
    d.line((2, 7, wide - 3, 7), fill=rgba(LISBON[4]))
    rng = random.Random(seed)
    for floor in range(4):
        y = 19 + floor * 29
        band(d, 3, wide - 4, y + 23, LISBON, 2)
        for t in range(across):
            x = t * 32 + 9
            d.rectangle((x - 1, y - 1, x + 14, y + 17), fill=rgba(LISBON[4]))
            d.rectangle((x, y, x + 13, y + 16), fill=rgba(GLASS[0]))
            d.rectangle((x, y, x + 5, y + 7), fill=rgba(GLASS[2]))
            d.line((x + 7, y, x + 7, y + 16), fill=rgba(LISBON[4]))
            if rng.random() < 0.55:
                striped(d, x - 2, x + 15, y - 2, awning)
            long_balcony(d, x - 3, x + 16, y + 19, 6)
    d.rectangle((3, 133, wide - 4, foot), fill=rgba(LISBON[3]))
    band(d, 2, wide - 3, 131, LISBON, 3)
    for t in range(across):
        x0 = t * 32
        if t == door:
            d.rectangle((x0 + 7, 139, x0 + 24, foot), fill=rgba((58, 54, 68)))
            for x in (x0 + 9, x0 + 17):
                d.rectangle((x, 141, x + 5, foot), fill=rgba(GLASS[1]))
                d.line((x, 141, x, 150), fill=rgba(GLASS[3]))
        else:
            d.rectangle((x0 + 5, 139, x0 + 26, foot - 5), fill=rgba((58, 54, 68)))
            d.rectangle((x0 + 7, 141, x0 + 24, foot - 7), fill=rgba(GLASS[1]))
            d.rectangle((x0 + 7, 141, x0 + 12, 147), fill=rgba(GLASS[3]))
            striped(d, x0 + 4, x0 + 27, 135, awning, 4)
    return under(outlined(art), lambda s: s.rectangle((0, foot - 4, wide - 1, 167), fill=SHADOW))


def city_museum():
    """The city's museum: half its front a wall of blue glass over a glazed ground floor, a narrow brick tower with
    a strip of glass and a thin flat cap, and a brick wing with panels of pale stone and wooden shutters, 224 x 140."""
    art, d = sheet(224, 140)
    foot = 133
    sky = ((150, 214, 230), (92, 172, 204), (58, 128, 172), (40, 92, 136))
    # the glass front
    d.rectangle((4, 30, 132, 96), fill=rgba(sky[1]))
    for x in range(4, 132, 16):
        for y in range(30, 96, 13):
            d.rectangle((x + 1, y + 1, x + 15, y + 12), fill=rgba(sky[2] if (x // 16 + y // 13) % 3 else sky[1]))
            d.line((x + 2, y + 2, x + 6, y + 2), fill=rgba(sky[0]))
    pale = rgba((206, 236, 244))
    for i, on in enumerate("1000111011101011000110001"):
        if on == "1":
            d.rectangle((16 + i % 5 * 4, 44 + i // 5 * 4, 19 + i % 5 * 4, 47 + i // 5 * 4), fill=pale)
    lettered(d, 42, 44, "USEO", pale, 4)
    d.rectangle((2, 27, 134, 30), fill=rgba((196, 200, 210)), outline=rgba((120, 124, 140)))
    for x in range(8, 132, 12):
        d.line((x, 21, x, 27), fill=rgba((150, 154, 168)))
    d.line((6, 21, 132, 21), fill=rgba((150, 154, 168)))
    d.rectangle((0, 96, 136, 100), fill=rgba((70, 74, 92)))
    d.rectangle((4, 101, 132, foot), fill=rgba(sky[3]))
    for x in range(6, 100, 18):
        d.rectangle((x, 104, x + 15, foot - 12), fill=rgba(sky[2]))
        d.line((x + 1, 105, x + 5, 105), fill=rgba(sky[0]))
    d.rectangle((4, foot - 10, 100, foot), fill=rgba(CONCRETE[3]))
    d.rectangle((104, 104, 126, foot), fill=rgba(PLANK[0]), outline=rgba(PLANK[2]))
    d.line((115, 105, 115, foot), fill=rgba(PLANK[2]))
    # the tower
    bricks(art, (134, 8, 158, foot), RED_BRICK, "museo torre")
    d = ImageDraw.Draw(art)
    d.rectangle((141, 12, 151, 110), fill=rgba(sky[2]))
    for y in range(12, 110, 14):
        d.line((141, y, 151, y), fill=rgba(sky[3]))
        d.line((142, y + 2, 145, y + 2), fill=rgba(sky[0]))
    d.rectangle((128, 4, 166, 7), fill=rgba((206, 210, 220)), outline=rgba((120, 124, 140)))
    # the brick wing
    bricks(art, (160, 54, 219, foot - 12), RED_BRICK, "museo ala")
    d = ImageDraw.Draw(art)
    d.rectangle((160, 40, 219, 54), fill=rgba(sky[1]))
    for x in range(160, 219, 12):
        d.rectangle((x + 1, 42, x + 11, 53), fill=rgba(sky[2]))
        d.line((x + 2, 43, x + 5, 43), fill=rgba(sky[0]))
    d.rectangle((158, 37, 221, 40), fill=rgba((196, 200, 210)), outline=rgba((120, 124, 140)))
    for row, y in enumerate((60, 92)):
        for i in range(4):
            x = 164 + i * 14
            if i == 1:
                d.rectangle((x, y, x + 9, y + 20), fill=rgba(PLANK[1]), outline=rgba(PLANK[2]))
                for bar in range(y + 3, y + 20, 3):
                    d.line((x + 1, bar, x + 8, bar), fill=rgba(PLANK[2]))
            else:
                d.rectangle((x, y + 2 * (i % 2), x + 10, y + 9 + 2 * (i % 2)), fill=rgba(CONCRETE[4]), outline=rgba(CONCRETE[2]))
                d.rectangle((x, y + 13, x + 10, y + 20), fill=rgba(CONCRETE[4]), outline=rgba(CONCRETE[2]))
    band(d, 160, 219, 86, LISBON, 2)
    d.rectangle((160, foot - 12, 219, foot), fill=rgba(CONCRETE[3]))
    d.line((160, foot - 12, 219, foot - 12), fill=rgba(CONCRETE[1]))
    return under(outlined(art), lambda s: s.rectangle((0, foot - 4, 223, 139), fill=SHADOW))


def cobbled(art, box, seed):
    """A panel of rough pale stones bedded in mortar."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    d.rectangle(box, fill=rgba((214, 202, 180)))
    rng = random.Random(seed)
    for y in range(y0 + 1, y1 - 2, 5):
        x = x0 + 1 + rng.randrange(3)
        while x < x1 - 3:
            w = rng.choice((4, 5, 6, 7))
            tone = rng.choice(((246, 240, 224), (232, 222, 200), (238, 230, 212), (222, 210, 190)))
            d.rectangle((x, y, min(x + w - 1, x1 - 1), y + 3), fill=rgba(tone))
            d.line((x, y + 3, min(x + w - 1, x1 - 1), y + 3), fill=rgba((176, 162, 144)))
            x += w + 1
    d.rectangle(box, outline=rgba((168, 120, 98)))


def big_house():
    """The big old house of the farm: a long front of two floors in old brick with panels of rough stone between the
    brick below, small dark windows above, a hipped roof of tiles with two tall chimneys, ivy over its left corner
    and a stone doorway near the right end, 288 x 120."""
    art, d = sheet(288, 120)
    foot = 113
    for x in (176, 196):
        bricks(art, (x, 0, x + 9, 20), OLD_RED, f"chimenea{x}", 3, 6)
        d = ImageDraw.Draw(art)
        d.rectangle((x - 1, 0, x + 10, 2), fill=rgba(OLD_RED[2]))
    tiles(art, [(16, 9), (271, 9), (286, 34), (1, 34)], 7)
    bricks(art, (4, 38, 283, foot), OLD_RED, "casa grande")
    d = ImageDraw.Draw(art)
    for x in range(4, 284, 6):
        d.rectangle((x, 35, x + 2, 38), fill=rgba(OLD_RED[2]))
    d.line((2, 34, 285, 34), fill=rgba(OLD_RED[0]))
    band(d, 4, 283, 73, LIME, 2)
    for t in range(9):
        x0 = t * 32
        d.rectangle((x0 + 10, 46, x0 + 21, 65), fill=rgba(OLD_RED[2]))
        d.rectangle((x0 + 11, 47, x0 + 20, 64), fill=rgba((84, 60, 52)))
        d.line((x0 + 15, 47, x0 + 15, 64), fill=rgba((54, 40, 44)), width=2)
        d.line((x0 + 11, 55, x0 + 20, 55), fill=rgba((54, 40, 44)))
        d.line((x0 + 9, 66, x0 + 22, 66), fill=rgba(LIME[3]))
        if t == 7:
            d.rectangle((x0 + 5, 80, x0 + 26, foot), fill=rgba(LIME[3]), outline=rgba(LIME[1]))
            d.rectangle((x0 + 9, 86, x0 + 22, foot), fill=rgba(PLANK[1]), outline=rgba(PLANK[2]))
            d.line((x0 + 16, 87, x0 + 16, foot), fill=rgba(PLANK[2]))
        else:
            cobbled(art, (x0 + 6, 80, x0 + 25, 104), f"cajon{t}")
            d = ImageDraw.Draw(art)
            if t in (2, 5):
                d.rectangle((x0 + 12, 86, x0 + 19, 98), fill=rgba((54, 44, 52)), outline=rgba(OLD_RED[2]))
                for bar in (x0 + 14, x0 + 17):
                    d.line((bar, 87, bar, 97), fill=rgba((110, 104, 112)))
    d.rectangle((3, 106, 284, foot), fill=rgba(LIME[2]))
    d.line((3, 106, 284, 106), fill=rgba(LIME[4]))
    # the ivy on the left corner
    rng = random.Random("hiedra")
    for _ in range(900):
        x, y = rng.randrange(3, 66), rng.randrange(28, 106)
        if rng.random() < 1.25 - x / 46 - abs(y - 60) / 150:
            tone = rng.choice(((98, 150, 76), (126, 176, 84), (74, 122, 66), (62, 104, 62), (150, 192, 98)))
            d.rectangle((x, y, x + 1, y + 1), fill=rgba(tone))
    return under(outlined(art), lambda s: s.rectangle((0, foot - 4, 287, 119), fill=SHADOW))


def culture_house():
    """The house of culture, which holds the theatre: a long base of wide pink panels with thin green lines between them, and
    set back over it a block of pale concrete with three tall green panels between concrete fins, small windows to
    their left and wide ones to their right, a rail on the flat roof; glass doors under a flat canopy, 256 x 168."""
    art, d = sheet(256, 168)
    foot = 161
    d.rectangle((12, 16, 243, 84), fill=rgba(CONCRETE[3]))
    speckle(art, (12, 16, 243, 84), [CONCRETE[4], CONCRETE[2]], 0.08, "cultura")
    d.rectangle((10, 13, 245, 16), fill=rgba(CONCRETE[4]), outline=rgba(CONCRETE[1]))
    for x in range(160, 244, 7):
        d.line((x, 6, x, 13), fill=rgba((120, 124, 136)))
    d.line((158, 6, 244, 6), fill=rgba((120, 124, 136)))
    for x in (72, 100, 128):
        d.rectangle((x, 22, x + 19, 82), fill=rgba((66, 118, 100)))
        for y in range(24, 82, 3):
            d.line((x + 1, y, x + 18, y), fill=rgba((92, 148, 124)))
        d.rectangle((x - 5, 18, x - 1, 84), fill=rgba(CONCRETE[4]))
        d.line((x - 1, 18, x - 1, 84), fill=rgba(CONCRETE[1]))
    d.rectangle((148, 18, 152, 84), fill=rgba(CONCRETE[4]))
    d.rectangle((66, 16, 153, 19), fill=rgba(CONCRETE[4]), outline=rgba(CONCRETE[1]))
    for x in (22, 36, 50):
        d.rectangle((x, 60, x + 7, 67), fill=rgba(GLASS[0]), outline=rgba(CONCRETE[1]))
    for x in (168, 204):
        d.rectangle((x, 54, x + 26, 68), fill=rgba(GLASS[1]), outline=rgba(CONCRETE[1]))
        d.line((x + 13, 54, x + 13, 68), fill=rgba(CONCRETE[1]))
        d.rectangle((x + 1, 55, x + 6, 60), fill=rgba(GLASS[3]))
    pink, green = (198, 104, 136), (58, 132, 110)
    d.rectangle((3, 86, 252, foot), fill=rgba(pink))
    speckle(art, (3, 86, 252, foot), [mix(pink, (255, 255, 255), 0.12), mix(pink, INK[:3], 0.12)], 0.05, "rosa")
    for y in range(86, foot, 13):
        d.line((3, y, 252, y), fill=rgba(green))
        d.line((3, y + 1, 252, y + 1), fill=rgba(mix(pink, INK[:3], 0.25)))
    d.rectangle((2, 83, 253, 86), fill=rgba(green), outline=rgba(mix(green, INK[:3], 0.4)))
    d.rectangle((100, 126, 155, foot), fill=rgba((50, 50, 68)))
    for x in range(102, 154, 13):
        d.rectangle((x, 128, x + 10, foot), fill=rgba(GLASS[1]))
        d.line((x + 1, 129, x + 1, 140), fill=rgba(GLASS[3]))
    d.rectangle((92, 120, 163, 125), fill=rgba(CONCRETE[4]), outline=rgba(CONCRETE[1]))
    return under(outlined(art), lambda s: s.rectangle((0, foot - 4, 255, 167), fill=SHADOW))


def pond():
    """A park's pond in its rim of stone, a jet of water rising from the middle, reeds at one end, 160 x 96."""
    art, d = sheet(160, 96)
    d.ellipse((3, 26, 156, 93), fill=rgba(GRANITE[2]))
    d.ellipse((4, 24, 155, 90), fill=rgba(GRANITE[0]))
    d.ellipse((9, 28, 150, 86), fill=rgba(GRANITE[1]))
    d.ellipse((11, 31, 148, 85), fill=rgba(POOL[2]))
    d.ellipse((13, 33, 146, 83), fill=rgba(POOL[1]))
    rng = random.Random("estanque")
    for _ in range(26):
        x, y = rng.randrange(26, 132), rng.randrange(40, 78)
        d.line((x, y, x + rng.randrange(4, 9), y), fill=rgba(POOL[0]))
    d.ellipse((66, 50, 94, 62), fill=rgba(FOAM[1]))
    d.ellipse((71, 52, 89, 59), fill=rgba(FOAM[0]))
    d.rectangle((78, 8, 81, 55), fill=rgba(FOAM[1]))
    d.line((79, 4, 79, 55), fill=rgba(FOAM[0]), width=2)
    for x, y in ((75, 10), (84, 13), (74, 20), (85, 24), (76, 31), (83, 36), (73, 42), (86, 46)):
        d.point((x, y), fill=rgba(FOAM[0]))
        d.point((x, y + 1), fill=rgba(FOAM[1]))
    for x in range(20, 44, 3):
        high = rng.randrange(10, 22)
        d.line((x, 62 - high, x + rng.choice((-1, 0, 1)), 64), fill=rgba((84, 132, 72)))
        d.point((x, 62 - high), fill=rgba((150, 118, 76)))
    return outlined(art)


def island_lake():
    """A park's lake in its rim of stone with a small green island in it, a young tree on the island and reeds at
    one end, 160 x 96."""
    art, d = sheet(160, 96)
    d.ellipse((3, 26, 156, 93), fill=rgba(GRANITE[2]))
    d.ellipse((4, 24, 155, 90), fill=rgba(GRANITE[0]))
    d.ellipse((9, 28, 150, 86), fill=rgba(GRANITE[1]))
    d.ellipse((11, 31, 148, 85), fill=rgba(POOL[2]))
    d.ellipse((13, 33, 146, 83), fill=rgba(POOL[1]))
    rng = random.Random("lago")
    for _ in range(26):
        x, y = rng.randrange(26, 132), rng.randrange(40, 78)
        d.line((x, y, x + rng.randrange(4, 9), y), fill=rgba(POOL[0]))
    d.ellipse((62, 50, 110, 72), fill=rgba(POOL[2]))
    d.ellipse((64, 48, 108, 68), fill=rgba((168, 150, 112)))
    d.ellipse((66, 48, 106, 65), fill=rgba((112, 168, 84)))
    d.ellipse((70, 50, 96, 58), fill=rgba((140, 190, 98)))
    d.rectangle((88, 36, 90, 58), fill=rgba((112, 84, 64)))
    d.ellipse((78, 18, 100, 42), fill=rgba((62, 122, 70)))
    d.ellipse((81, 20, 93, 32), fill=rgba((92, 152, 86)))
    for x in range(22, 44, 3):
        high = rng.randrange(10, 22)
        d.line((x, 62 - high, x + rng.choice((-1, 0, 1)), 64), fill=rgba((84, 132, 72)))
        d.point((x, 62 - high), fill=rgba((150, 118, 76)))
    return outlined(art)


def openwork_obelisk():
    """A tall white obelisk pierced all over like lace, on a round base in a ring of low jets of water in a round
    pool, 96 x 208."""
    art, d = sheet(96, 208)
    d.ellipse((2, 160, 93, 205), fill=rgba(GRANITE[2]))
    d.ellipse((3, 158, 92, 202), fill=rgba(GRANITE[0]))
    d.ellipse((7, 162, 88, 199), fill=rgba(POOL[2]))
    d.ellipse((9, 164, 86, 197), fill=rgba(POOL[1]))
    d.ellipse((30, 170, 65, 190), fill=rgba(GRANITE[1]), outline=rgba(GRANITE[2]))
    d.rectangle((38, 164, 57, 180), fill=rgba(GRANITE[0]), outline=rgba(GRANITE[2]))
    pale, shade = (244, 244, 238), (176, 180, 190)
    d.polygon([(40, 164), (55, 164), (51, 14), (48, 4), (44, 14)], fill=rgba(pale))
    d.line((51, 14, 55, 164), fill=rgba(shade))
    rng = random.Random("calado")
    for y in range(18, 160, 4):
        half = 2 + (y - 14) * 5 // 150
        for x in range(48 - half, 48 + half, 3):
            if rng.random() < 0.7:
                d.rectangle((x, y, x + 1, y + 1 + rng.randrange(2)), fill=CLEAR)
    for i, (x, y) in enumerate(((14, 180), (24, 188), (40, 192), (56, 192), (72, 188), (82, 180), (20, 172), (76, 172))):
        d.line((x, y - 16, x, y), fill=rgba(FOAM[1]), width=2)
        d.line((x, y - 20, x, y - 14), fill=rgba(FOAM[0]))
        d.ellipse((x - 3, y - 1, x + 4, y + 3), fill=rgba(FOAM[0]))
    return outlined(art)


def bronze_band():
    """Three musicians of bronze round a bench: one standing with a saxophone, one standing with a trumpet raised,
    one sat on the bench with a double bass, 72 x 56."""
    art, d = sheet(72, 56)
    bronze, dark, lit = (128, 136, 110), (78, 88, 76), (176, 186, 150)
    d.rectangle((24, 36, 52, 39), fill=rgba((112, 84, 64)), outline=rgba((70, 50, 48)))
    for x in (26, 48):
        d.rectangle((x, 39, x + 2, 48), fill=rgba((70, 50, 48)))
    d.rectangle((24, 28, 52, 30), fill=rgba((112, 84, 64)))
    # the saxophone
    d.ellipse((6, 8, 14, 16), fill=rgba(bronze)); d.rectangle((5, 7, 15, 9), fill=rgba(dark))
    d.polygon([(5, 17), (16, 17), (17, 36), (4, 36)], fill=rgba(bronze))
    d.rectangle((5, 36, 9, 50), fill=rgba(dark)); d.rectangle((12, 36, 16, 50), fill=rgba(dark))
    d.line((15, 18, 19, 34), fill=rgba(lit), width=2); d.arc((14, 30, 22, 40), 0, 180, fill=rgba(lit), width=2)
    # the trumpet
    d.ellipse((28, 4, 36, 12), fill=rgba(bronze))
    d.polygon([(27, 13), (38, 13), (39, 30), (26, 30)], fill=rgba(bronze))
    d.rectangle((28, 30, 32, 36), fill=rgba(dark)); d.rectangle((34, 30, 38, 36), fill=rgba(dark))
    d.line((36, 8, 47, 5), fill=rgba(lit), width=2); d.rectangle((46, 3, 48, 8), fill=rgba(lit))
    # the double bass, played sitting
    d.ellipse((52, 12, 60, 20), fill=rgba(bronze))
    d.polygon([(50, 21), (62, 21), (63, 36), (49, 36)], fill=rgba(bronze))
    d.rectangle((50, 36, 54, 50), fill=rgba(dark))
    d.ellipse((56, 28, 70, 50), fill=rgba(dark)); d.ellipse((58, 30, 68, 46), fill=rgba(bronze))
    d.line((63, 8, 63, 30), fill=rgba(dark), width=2); d.line((61, 32, 65, 44), fill=rgba(lit))
    return under(outlined(art), lambda s: s.ellipse((2, 46, 70, 55), fill=SHADOW))


def bronze_bench():
    """Two figures of bronze sat on a bench of stone, one bent over a book and one with the hands on the knees,
    48 x 46."""
    art, d = sheet(48, 46)
    bronze, dark, lit = (150, 116, 70), (98, 74, 52), (196, 160, 98)
    d.rectangle((3, 30, 44, 35), fill=rgba(GRANITE[0]), outline=rgba(GRANITE[2]))
    for x in (6, 38):
        d.rectangle((x, 35, x + 3, 42), fill=rgba(GRANITE[1]), outline=rgba(GRANITE[2]))
    # the reader, bent forward
    d.ellipse((10, 11, 18, 19), fill=rgba(bronze))
    d.polygon([(8, 19), (20, 19), (21, 31), (7, 31)], fill=rgba(bronze))
    d.rectangle((7, 31, 20, 34), fill=rgba(dark))
    d.rectangle((9, 34, 12, 42), fill=rgba(dark)); d.rectangle((15, 34, 18, 42), fill=rgba(dark))
    d.rectangle((10, 25, 18, 28), fill=rgba((226, 216, 190)), outline=rgba(dark))
    d.line((11, 12, 16, 12), fill=rgba(lit))
    # the one who waits, upright
    d.ellipse((29, 6, 37, 14), fill=rgba(bronze))
    d.polygon([(27, 15), (39, 15), (40, 31), (26, 31)], fill=rgba(bronze))
    d.rectangle((26, 31, 40, 34), fill=rgba(dark))
    d.rectangle((28, 34, 31, 42), fill=rgba(dark)); d.rectangle((35, 34, 38, 42), fill=rgba(dark))
    d.line((30, 7, 35, 7), fill=rgba(lit)); d.line((28, 17, 28, 28), fill=rgba(lit))
    d.rectangle((27, 27, 30, 30), fill=rgba(lit)); d.rectangle((36, 27, 39, 30), fill=rgba(lit))
    return under(outlined(art), lambda s: s.ellipse((2, 38, 46, 45), fill=SHADOW))


OBJECTS = {"copa_piedra": urn, "banco_mayores": bronze_bench, "musicos_bronce": bronze_band}
PICTURES = {
    "eiffel": eiffel,
    "atomium": atomium,
    "puente_torre": tower_bridge,
    "puente_torre_baranda": near_rail,
    "brandeburgo": brandenburg,
    "belem": belem,
    "puerta_alcala": alcala,
    "molino": dutch_mill,
    "molino_chico": small_mill,
    "puerta_sol": post_house,
    "trevi": trevi,
    "barco_vikingo": viking_ship,
    "puente_van_gogh": drawbridge,
    "muro": wall_piece,
    "sirenita": mermaid,
    "tres_gracias": graces,
    "teatro_griego": greek_stage,
    "giganta": sleeping_giant,
    "cascada": waterfall,
    "fuente_europa": flags_fountain,
    "iglesia_torrejon_7": san_juan,
    "ayuntamiento_torrejon_8": town_hall,
    "estacion_torrejon_7": torrejon_station,
    "puente_hierro": iron_bridge,
    "pisos_soportal_torrejon_5": lambda: arcaded_flats(5, 2, 5),
    "pisos_soportal_torrejon_6": lambda: arcaded_flats(6, 3, 6),
    "pisos_torrejon_5": lambda: brick_flats(5, 2, 15, (72, 140, 92)),
    "pisos_torrejon_6": lambda: brick_flats(6, 3, 16, (226, 150, 70)),
    "museo_torrejon_7": city_museum,
    "casa_grande_9": big_house,
    "casa_cultura_torrejon_8": culture_house,
    "estanque_5": pond,
    "lago_isla_5": island_lake,
    "obelisco_calado_3": openwork_obelisk,
}


def main(names):
    for name, draw in (PICTURES | OBJECTS).items():
        if names and name not in names:
            continue
        picture = draw()
        picture.save((BUILDINGS if name in PICTURES else BUILDINGS.parent / "objects") / f"{name}.png", optimize=True)
        print("made", name, picture.size)


if __name__ == "__main__":
    main(sys.argv[1:])
