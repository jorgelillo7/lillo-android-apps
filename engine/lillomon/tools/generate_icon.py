#!/usr/bin/env python3
"""Draws the launcher icon into assets/icons/ and the Play Store icon into store/play-icon-512.png:
Parlotín, the mascot, waving out of a wheat field under a sunset burst over the valley's town.

  .venv/bin/python engine/lillomon/tools/generate_icon.py [root]   (root: another folder to write into)
The close-up is assets/icons/source/parlotin_bust.png (tools/art/icon.py). Every picture is composed on
a small canvas, one cell a pixel of the close-up, and enlarged whole with NEAREST: nothing is blurred.
"""
import math, sys
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
BUST = ROOT / "assets" / "icons" / "source" / "parlotin_bust.png"
PAPER = (248, 246, 234, 255)
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
SKY = ("#C83F6E", "#DD4F58", "#EE6B4D", "#F68F4A", "#FBB24A", "#FFD56A", "#FFEFA8")
RIDGE, RIDGE_LIT = "#A04A7C", "#C2638A"
WALL, WALL_SHADE, ROOF, WINDOW = "#F3C98B", "#C98A5A", "#D9483A", "#28304E"
POPLAR, POPLAR_SHADE = "#3E8A5A", "#2A6050"
FIELD = ("#F6CE5A", "#EDB843", "#DFA038")
WHEAT_EAR, WHEAT, WHEAT_SHADE, WHEAT_INK = "#FFE89A", "#F2C24A", "#D9972F", "#7A4A1C"
## Rays in the burst, and how far up the canvas the horizon sits.
RAYS, HORIZON = 14, 0.7
## Where the close-up's top left goes from the canvas's centre, and the wheat's top, for each picture:
## (cell size, close-up, wheat). The adaptive one keeps the face inside the middle 66% circle; only the
## wing's tip and the rim of the feather cross it (SPILL cells at most).
ADAPTIVE = (4, (-30, -29), 26)
LEGACY = (2, (-30, -26), 29)
SPILL = 36
PLAY = (7, (-29, -33), 24)


def rgb(colour):
    return tuple(int(colour[i:i + 2], 16) for i in (1, 3, 5)) + (255,)


def dithered(t, x, y, soft=0.28):
    """The band of `t`, the next one mixed in by an ordered dither over the last `soft` of each band."""
    band = int(t)
    return band + ((t - band - (1 - soft)) / soft > (BAYER[y % 4][x % 4] + 0.5) / 16)


def scene(n):
    """The background, n cells a side: a stepped sunset with a burst of rays, a ridge, a town and a field."""
    horizon, cx = round(n * HORIZON), n // 2
    sky = [rgb(c) for c in SKY]
    field = [rgb(c) for c in FIELD]
    im = Image.new("RGBA", (n, n))
    px = im.load()
    for y in range(n):
        for x in range(n):
            if y < horizon:
                band = dithered(y / horizon * (len(sky) - 1), x, y)
                band += int((math.atan2(y - horizon, x - cx) + math.pi) / (math.pi / RAYS)) % 2
                px[x, y] = sky[min(band, len(sky) - 1)]
            else:
                px[x, y] = field[min(dithered((y - horizon) / (n - horizon) * 2.2, x, y, 1.0), 2)]
    d = ImageDraw.Draw(im)
    for x in range(n):
        top = horizon - 5 - round(3 * math.sin(x / n * 5.2 + 0.6) + 1.5 * math.sin(x / n * 13))
        d.line((x, top, x, horizon - 1), fill=rgb(RIDGE))
        px[x, top] = rgb(RIDGE_LIT)
    tower = round(n * 0.13)
    for left, wide, tall in ((tower - 8, 6, 5), (tower + 6, 7, 4), (tower + 15, 5, 6)):
        d.rectangle((left, horizon - tall, left + wide, horizon - 1), fill=rgb(WALL))
        d.rectangle((left - 1, horizon - tall - 2, left + wide + 1, horizon - tall), fill=rgb(ROOF))
        d.line((left + wide, horizon - tall + 1, left + wide, horizon - 1), fill=rgb(WALL_SHADE))
    d.rectangle((tower, horizon - 17, tower + 4, horizon - 1), fill=rgb(WALL))
    d.line((tower + 4, horizon - 17, tower + 4, horizon - 1), fill=rgb(WALL_SHADE))
    d.polygon(((tower - 1, horizon - 17), (tower + 2, horizon - 22), (tower + 5, horizon - 17)), fill=rgb(ROOF))
    d.line((tower + 2, horizon - 14, tower + 2, horizon - 13), fill=rgb(WINDOW))
    for i, tall in enumerate((13, 18, 11, 15)):
        left = round(n * 0.76) + i * 6
        d.ellipse((left, horizon - tall, left + 4, horizon + 2), fill=rgb(POPLAR))
        d.rectangle((left + 3, horizon - tall + 4, left + 4, horizon), fill=rgb(POPLAR_SHADE))
    d.line((0, horizon, n, horizon), fill=rgb(WHEAT_EAR))
    return im


def wheat(n, top):
    """A strip of wheat across the bottom of a clear canvas, its ears `top` cells under the centre."""
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    px = im.load()
    for x in range(n):
        seed = (x * 7919 + 13) % 31
        head = n // 2 + top + (seed % 4) - (2 if x % 5 == 0 else 0)
        for y in range(head, n):
            depth = y - head
            if depth == 0:
                px[x, y] = rgb(WHEAT_INK)
            elif depth <= 2 + seed % 2:
                px[x, y] = rgb(WHEAT_EAR if x % 2 else WHEAT)
            else:
                px[x, y] = rgb(WHEAT if (x + seed) % 3 and depth < 9 + seed % 5 else WHEAT_SHADE)
    return im


def grown(mask):
    """`mask` one cell wider all round."""
    out = mask
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            out = ImageChops.lighter(out, ImageChops.offset(mask, dx, dy))
    return out


def hero(n, at, top):
    """The foreground: the close-up with a paper rim round its outside, behind the wheat."""
    bust = Image.open(BUST).convert("RGBA")
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    im.paste(bust, (n // 2 + at[0], n // 2 + at[1]), bust)
    outside = Image.new("L", (n + 2, n + 2), 0)
    outside.paste(im.getchannel("A"), (1, 1))
    ImageDraw.floodfill(outside, (0, 0), 128)
    solid = outside.crop((1, 1, n + 1, n + 1)).point(lambda v: 0 if v == 128 else 255)
    out = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    out.paste(Image.new("RGBA", (n, n), PAPER), (0, 0), grown(solid))
    out.alpha_composite(im)
    out.alpha_composite(wheat(n, top))
    return out


def monochrome(front):
    """White where the foreground is lit, clear along its dark lines and between the wheat's stalks, so the
    face still reads in one colour."""
    out = Image.new("RGBA", front.size, (0, 0, 0, 0))
    src, dst = front.load(), out.load()
    for y in range(front.height):
        for x in range(front.width):
            r, g, b, a = src[x, y]
            if a and r + g + b > 300 and (r, g, b, a) != rgb(WHEAT_SHADE):
                dst[x, y] = (255, 255, 255, 255)
    return out


def enlarged(im, cell, side):
    """`im` with square cells `cell` pixels wide, cut to the middle `side` pixels."""
    big = im.resize((im.width * cell, im.height * cell), Image.NEAREST)
    left, top = (big.width - side) // 2, (big.height - side) // 2
    return big.crop((left, top, left + side, top + side))


def spill(layout, side=432):
    """How many cells of the mascot, above the wheat, lie outside the adaptive icon's safe circle."""
    cell, at, top = layout
    n = -(-side // cell)
    n += n % 2
    front, stalks = hero(n, at, top).load(), wheat(n, top).load()
    return sum(1 for y in range(n) for x in range(n) if front[x, y][3] and not stalks[x, y][3]
        and math.hypot(x - (n - 1) / 2, y - (n - 1) / 2) > side * 0.33 / cell)


def layers(side, layout):
    """(background, foreground) `side` pixels wide for a (cell size, close-up, wheat) layout."""
    cell, at, top = layout
    n = -(-side // cell)
    n += n % 2
    return enlarged(scene(n), cell, side), enlarged(hero(n, at, top), cell, side)


def main(root):
    icons = root / "assets" / "icons"
    icons.mkdir(parents=True, exist_ok=True)
    if spill(ADAPTIVE) > SPILL:
        sys.exit(f"the mascot leaves the safe circle by {spill(ADAPTIVE)} cells")
    back, front = layers(432, ADAPTIVE)
    back.save(icons / "adaptive_background_432.png")
    front.save(icons / "adaptive_foreground_432.png")
    monochrome(front).save(icons / "adaptive_monochrome_432.png")
    back, front = layers(192, LEGACY)
    legacy = Image.alpha_composite(back, front)
    disc = Image.new("L", (192 * 4, 192 * 4), 0)
    ImageDraw.Draw(disc).ellipse((0, 0, 192 * 4 - 1, 192 * 4 - 1), fill=255)
    legacy.putalpha(disc.resize((192, 192), Image.LANCZOS))
    legacy.save(icons / "main_192.png")
    # Play rounds the corners itself and cuts no circle: the square whole, the mascot larger.
    back, front = layers(512, PLAY)
    (root / "store").mkdir(exist_ok=True)
    Image.alpha_composite(back, front).convert("RGB").save(root / "store" / "play-icon-512.png")
    print(icons)


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT)
