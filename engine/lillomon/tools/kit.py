"""What the pictures drawn by code share: the ink they are outlined in, their colours, each in
three tones from light to dark, and the shapes and finishes every generator draws with. The picture's
own unit is one pixel; see each function for what it takes."""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets"
OBJECTS = ASSETS / "objects"
BUILDINGS = ASSETS / "buildings"
INK = (44, 40, 62, 255)
WOOD_INK = (67, 46, 39, 255)
CLEAR = (0, 0, 0, 0)
## material -> (light, base, dark): three tones, light from the top left.
WOOD = ((204, 152, 98), (164, 112, 70), (118, 78, 50))
PALE_WOOD = ((226, 192, 136), (196, 158, 104), (150, 112, 72))
STRAW = ((248, 222, 132), (226, 184, 86), (178, 134, 58))
STONE = ((214, 208, 196), (176, 168, 156), (128, 120, 114))
SOIL = ((158, 112, 78), (124, 86, 60), (92, 62, 46))
LEAF = ((150, 210, 100), (96, 170, 74), (58, 118, 60))
BRICK = ((214, 112, 78), (178, 82, 58), (128, 56, 46))
IRON = ((120, 120, 132), (84, 84, 98), (56, 54, 68))
YELLOW = ((255, 236, 96), (250, 204, 40), (214, 150, 30))
ORANGE = ((255, 170, 80), (236, 120, 40), (184, 80, 34))
SKY = ((150, 206, 240), (96, 166, 222), (62, 116, 184))
RED = ((232, 110, 92), (204, 70, 58), (150, 46, 48))
SHADOW = (40, 44, 40, 90)
CHURCH_BRICK = ((222, 136, 96), (190, 104, 72), (138, 70, 54))
SANDSTONE = ((246, 230, 192), (222, 198, 150), (174, 146, 104))
PURPLE = ((168, 112, 204), (128, 78, 168), (88, 52, 124))
CHARCOAL = ((100, 96, 112), (74, 70, 86), (54, 52, 64))
GALVANISED = ((222, 226, 230), (178, 186, 194), (128, 136, 150))
BRASS = ((252, 224, 130), (224, 178, 72), (160, 118, 48))
WARM_GLASS = (255, 226, 150, 255)
WARM_GLASS_LIGHT = (255, 244, 200, 255)
# The order a 4 x 4 square of pixels is filled in to go from one tone to another by dots.
DEEP = (40, 34, 48, 255)
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
TEAL = ((110, 206, 196), (60, 160, 156), (36, 112, 116))


def rgba(c):
    return tuple(c[:3]) + (255,)


def L(m):
    return rgba(m[0])


def B(m):
    return rgba(m[1])


def D(m):
    return rgba(m[2])


def sheet(wide, high):
    art = Image.new("RGBA", (wide, high), CLEAR)
    return art, ImageDraw.Draw(art)


def outlined(art, ink=INK):
    """`art` with a one-pixel outline round every silhouette, on the four sides of each solid pixel."""
    out = art.copy()
    src, px = art.load(), out.load()
    for y in range(art.height):
        for x in range(art.width):
            if src[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < art.width and 0 <= ny < art.height and src[nx, ny][3] == 255:
                    px[x, y] = ink
                    break
    return out


def ball(d, box, m, light=True):
    """An ellipse in three tones: dark rim to the bottom right, base, a light spot to the top left."""
    x0, y0, x1, y1 = box
    d.ellipse(box, fill=D(m))
    d.ellipse((x0, y0, x1 - max(1, (x1 - x0) // 6), y1 - max(1, (y1 - y0) // 5)), fill=B(m))
    if light and x1 - x0 >= 4:
        w, h = max(1, (x1 - x0) // 3), max(1, (y1 - y0) // 3)
        d.ellipse((x0 + 1, y0 + 1, x0 + 1 + w, y0 + 1 + h), fill=L(m))


def block(d, box, m):
    """A box lit from the top left: a light top and left edge, a dark bottom and right edge."""
    x0, y0, x1, y1 = box
    d.rectangle(box, fill=B(m))
    d.line((x0, y0, x1, y0), fill=L(m))
    d.line((x0, y0, x0, y1), fill=L(m))
    d.line((x0, y1, x1, y1), fill=D(m))
    d.line((x1, y0, x1, y1), fill=D(m))


def speckle(art, box, colours, share, seed):
    """Scatters `colours` over the solid pixels of `box`, a `share` of them, for grain."""
    rng = random.Random(seed)
    px = art.load()
    x0, y0, x1, y1 = box
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if 0 <= x < art.width and 0 <= y < art.height and px[x, y][3] == 255 and rng.random() < share:
                px[x, y] = rgba(rng.choice(colours))


def shadow(d, box):
    """A soft shadow on the ground under a thing."""
    d.ellipse(box, fill=SHADOW)


def grounded(art, box):
    """`art` standing on a soft shadow drawn under it."""
    under = Image.new("RGBA", art.size, CLEAR)
    shadow(ImageDraw.Draw(under), box)
    under.alpha_composite(art)
    return under


def awning(d, x0, x1, y0, y1, a, b):
    """A striped awning from x0 to x1, its scalloped edge at y1."""
    d.polygon([(x0 + 2, y0), (x1 - 2, y0), (x1, y1 - 2), (x0, y1 - 2)], fill=INK)
    for x in range(x0 + 1, x1):
        stripe = a if ((x - x0) // 5) % 2 == 0 else b
        top = y0 + 1 + (1 if x < x0 + 3 or x > x1 - 3 else 0)
        d.line((x, top, x, y1 - 3), fill=rgba(stripe))
        if (x - x0) % 5 in (1, 2, 3):
            d.point((x, y1 - 2), fill=rgba(stripe))
        d.point((x, y0 + 1), fill=rgba(tuple(min(255, c + 30) for c in stripe)))
    for x in range(x0, x1 + 1, 5):
        d.point((x, y1 - 2), fill=INK)


def bricks(art, box, m, seed, course=4, length=9):
    """Fills `box` with running-bond bricks in the three tones of `m`."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    d.rectangle(box, fill=B(m))
    rng = random.Random(seed)
    for y in range(y0, y1 + 1, course):
        d.line((x0, y + course - 1, x1, y + course - 1), fill=D(m))
        shift = (length // 2) * (((y - y0) // course) % 2)
        for x in range(x0 - shift, x1 + 1, length):
            if x >= x0:
                d.line((x, y, x, y + course - 2), fill=D(m))
            if rng.random() < 0.35:
                d.line((max(x + 1, x0), y, min(x + length - 2, x1), y), fill=L(m))


def clock(d, cx, cy, r):
    """A plain round clock: a white face, a dark rim, hour dots and two hands, no figures."""
    d.ellipse((cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1), fill=INK)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(250, 248, 236, 255))
    d.arc((cx - r, cy - r, cx + r, cy + r), 20, 200, fill=(214, 210, 196, 255))
    for a in range(0, 360, 90):
        t = math.radians(a)
        d.point((round(cx + (r - 1) * math.cos(t)), round(cy + (r - 1) * math.sin(t))), fill=INK)
    d.line((cx, cy, cx, cy - r + 2), fill=INK)
    d.line((cx, cy, cx + r - 3, cy + 1), fill=INK)
    d.point((cx, cy), fill=B(RED))


def cornice(d, x0, x1, y):
    d.rectangle((x0 - 2, y, x1 + 2, y + 3), fill=INK)
    d.rectangle((x0 - 1, y + 1, x1 + 1, y + 2), fill=B(SANDSTONE))
    d.line((x0 - 1, y + 1, x1 + 1, y + 1), fill=L(SANDSTONE))


def arch_opening(d, x0, y0, x1, y1, fill, frame=SANDSTONE):
    """A round-headed opening with a stone frame."""
    d.rectangle((x0 - 2, y0 + (x1 - x0) // 2, x1 + 2, y1 + 1), fill=INK)
    d.pieslice((x0 - 2, y0 - 2, x1 + 2, y0 + (x1 - x0) + 2), 180, 360, fill=INK)
    d.rectangle((x0 - 1, y0 + (x1 - x0) // 2, x1 + 1, y1), fill=B(frame))
    d.pieslice((x0 - 1, y0 - 1, x1 + 1, y0 + (x1 - x0) + 1), 180, 360, fill=L(frame))
    d.rectangle((x0, y0 + (x1 - x0) // 2, x1, y1), fill=fill)
    d.pieslice((x0, y0, x1, y0 + (x1 - x0)), 180, 360, fill=fill)


def grown(im):
    """A picture drawn on the 16-pixel unit, at the world's 32."""
    return im.resize((im.width * 2, im.height * 2), Image.NEAREST)


def mix(a, b, share):
    """The colour a `share` of the way from `a` to `b`."""
    return tuple(round(p + (q - p) * share) for p, q in zip(a, b))


def ashlar(art, box, m, seed, course=8):
    """Fills `box` with courses of cut stone: blocks of uneven length, a few paler or darker, worn at the edges."""
    d = ImageDraw.Draw(art)
    x0, y0, x1, y1 = box
    rng = random.Random(seed)
    joint = mix(m[1], m[2], 0.55)
    d.rectangle(box, fill=B(m))
    for y in range(y0, y1 + 1, course):
        x = x0 - rng.randrange(0, 10)
        foot = min(y + course - 1, y1)
        while x <= x1:
            wide = rng.randrange(11, 20)
            left, right = max(x, x0), min(x + wide - 1, x1)
            if right >= left:
                face = rng.choice((m[1], m[1], m[1], mix(m[1], m[0], 0.5), mix(m[1], m[2], 0.25)))
                d.rectangle((left, y, right, foot), fill=rgba(face))
                d.line((left, y, right, y), fill=rgba(mix(face, m[0], 0.6)))
                d.line((left, foot, right, foot), fill=rgba(joint))
                d.line((right, y, right, foot), fill=rgba(joint))
            x += wide
    speckle(art, box, [m[0], mix(m[1], m[2], 0.4)], 0.035, seed)


def spun(art, cx, profile, m, course=4):
    """A slate roof turned round `cx`: `profile` is [(y, half width)] from the top down, lit from the left."""
    px = art.load()
    for (ya, wa), (yb, wb) in zip(profile, profile[1:]):
        for y in range(ya, yb + 1):
            half = round(wa + (wb - wa) * (y - ya) / max(1, yb - ya))
            for x in range(cx - half, cx + half + 1):
                across = (x - cx) / max(1, half)
                tone = m[0] if across < -0.45 else m[1] if across < 0.4 else m[2]
                if y % course == course - 1 or (x + (y // course % 2) * 3) % 6 == 0:
                    tone = mix(tone, m[2], 0.55) if tone != m[2] else mix(m[2], INK[:3], 0.35)
                px[x, y] = rgba(tone)
            px[cx - half - 1, y] = INK
            px[cx + half + 1, y] = INK


def vane(d, cx, top, foot, r=3):
    """A ball on a rod with an arrow and a cross over it."""
    d.line((cx, top, cx, foot), fill=INK)
    d.line((cx - 2, top + 3, cx + 2, top + 3), fill=INK)
    d.line((cx - 6, top + 9, cx + 6, top + 9), fill=INK)
    d.point([(cx - 5, top + 8), (cx - 5, top + 10), (cx + 5, top + 8), (cx + 5, top + 10)], fill=INK)
    d.ellipse((cx - r, foot - 2 * r, cx + r, foot), fill=INK)
    d.ellipse((cx - r + 1, foot - 2 * r + 1, cx + r - 1, foot - 1), fill=B(IRON))
    d.point((cx - 1, foot - 2 * r + 2), fill=(196, 200, 214, 255))
