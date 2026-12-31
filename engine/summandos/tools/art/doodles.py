"""Draws the crayon world of the notebook, in assets/desk/:
- drawing.png: what the child drew on the page that stands up behind everything (see-through where the
  paper shows, and its left edge meets its right one);
- cutouts.png: the drawings cut out of paper that pop up beside the ruler, in a sheet of COLUMNS x ROWS
  cells, in the order of CARDS (SummandosNotebook.CARDS in the game).
All of it is made here, stroke by stroke; the same seed gives the same drawing.

Usage (repo root):
    .venv/bin/python engine/summandos/tools/art/doodles.py
"""

import math
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parents[2] / "assets" / "desk"
PAGE = (2048, 1024)
CELL, COLUMNS, ROWS = 384, 4, 3
FINE = 2  # everything is drawn this many times larger, then reduced

SKY, SKY_MID, SKY_LOW, SUN, SUN_LINE = "#35A7F2", "#74CFF7", "#C9F0FA", "#FFC928", "#F08A1D"
GRASS, GRASS_LINE, HILL, HILL_LINE = "#83D348", "#3C8F37", "#3FBF93", "#1F7E6B"
RED, RED_LINE, WOOD, INK, PAPER = "#FA5F55", "#BE332C", "#B87B4B", "#4A5A9C", "#FFFFFF"

chance = random.Random(4)
grain = np.random.default_rng(4)


def rgb(text):
    return tuple(int(text[i:i + 2], 16) for i in (1, 3, 5))


class Sheet:
    """A see-through sheet drawn on with wax crayons. `wrap` repeats every stroke across the sides."""

    def __init__(self, size, wrap=False):
        self.size = (size[0] * FINE, size[1] * FINE)
        self.wrap = wrap
        self.image = Image.new("RGBA", self.size, (0, 0, 0, 0))
        noise = Image.fromarray((grain.random((self.size[1] // 3, self.size[0] // 3)) * 255).astype("uint8"))
        self.tooth = np.asarray(noise.resize(self.size, Image.BICUBIC).filter(ImageFilter.GaussianBlur(1.2)), dtype=float) / 255

    def blank(self):
        return Image.new("L", self.size, 0)

    def lay(self, mask, colour, cover):
        """Rubs `colour` through `mask`; the paper's tooth keeps some of it back, less with more `cover`."""
        wax = np.clip((self.tooth - 0.5 + (cover - 0.5) * 0.7) * 7 + 0.5, 0, 1) * np.asarray(mask, dtype=float)
        coat = Image.new("RGBA", self.size, rgb(colour) + (0,))
        coat.putalpha(Image.fromarray(wax.astype("uint8")))
        self.image.alpha_composite(coat)

    def paths(self, points):
        turns = (-1, 0, 1) if self.wrap else (0,)
        return [[(x * FINE + t * self.size[0], y * FINE) for x, y in points] for t in turns]

    def line(self, points, colour, width=9, cover=0.8):
        mask = self.blank()
        pen = ImageDraw.Draw(mask)
        for path in self.paths(points):
            for _ in range(2):
                off = [(x + chance.uniform(-1, 1) * width * 0.3, y + chance.uniform(-1, 1) * width * 0.3) for x, y in path]
                pen.line(off, fill=255, width=int(width * FINE * 0.72), joint="curve")
                for x, y in (off[0], off[-1]):
                    r = width * FINE * 0.34
                    pen.ellipse((x - r, y - r, x + r, y + r), fill=255)
        self.lay(mask, colour, cover)

    def fill(self, points, colour, width=11, slope=0.6, wash=0.0, cover=0.72):
        """Colours a shape in with side-to-side strokes, over a flat `wash` of the same colour."""
        shape = self.blank()
        for path in self.paths(points):
            ImageDraw.Draw(shape).polygon(path, fill=255)
        if wash:
            tone = Image.new("RGBA", self.size, rgb(colour) + (0,))
            tone.putalpha(shape.point(lambda v: int(v * wash)))
            self.image.alpha_composite(tone)
        strokes = self.blank()
        pen = ImageDraw.Draw(strokes)
        wide = self.size[0]
        y = -abs(slope) * wide
        while y < self.size[1] + abs(slope) * wide:
            start, end = (y, y + slope * wide)
            # A wrapped sheet's strokes must meet at its sides, so they run level there.
            if self.wrap:
                wave = [(x, y + 26 * FINE * math.sin(2 * math.pi * 3 * x / wide) * slope) for x in range(0, wide + 1, 32)]
                pen.line(wave, fill=255, width=int(width * FINE * chance.uniform(0.6, 1.0)), joint="curve")
            else:
                pen.line([(0, start + chance.uniform(-5, 5)), (wide, end + chance.uniform(-5, 5))], fill=255, width=int(width * FINE * chance.uniform(0.7, 1.1)))
            y += width * FINE * 1.12
        self.lay(Image.composite(strokes, self.blank(), shape), colour, cover)

    def shape(self, points, colour, edge, width=9, **how):
        self.fill(points, colour, **how)
        self.line(points + points[:1], edge, width)

    def reduced(self):
        return self.image.resize((self.size[0] // FINE, self.size[1] // FINE), Image.LANCZOS)


def ring(x, y, rx, ry=None, start=0.0, end=360.0, steps=36):
    ry = ry or rx
    return [(x + rx * math.cos(math.radians(start + (end - start) * i / steps)), y + ry * math.sin(math.radians(start + (end - start) * i / steps))) for i in range(steps + 1)]


def puffs(lobes):
    """The outline round overlapping circles (x, y, r), as a cloud or a tree top is drawn."""
    middle = (sum(p[0] for p in lobes) / len(lobes), sum(p[1] for p in lobes) / len(lobes))
    outline = []
    for i in range(120):
        turn = 2 * math.pi * i / 120
        far = 0.0
        for x, y, r in lobes:
            dx, dy = x - middle[0], y - middle[1]
            along = dx * math.cos(turn) + dy * math.sin(turn)
            side = dx * math.sin(turn) - dy * math.cos(turn)
            if abs(side) < r:
                far = max(far, along + math.sqrt(r * r - side * side))
        outline.append((middle[0] + far * math.cos(turn), middle[1] + far * math.sin(turn)))
    return outline


def drawing():
    page = Sheet(PAGE, wrap=True)
    wide, tall = PAGE

    def wave(base, height, turns, shift):
        return [(x, base - height * math.sin(2 * math.pi * turns * x / wide + shift) - height * 0.35 * math.sin(2 * math.pi * (turns + 2) * x / wide + shift * 2)) for x in range(0, wide + 1, 16)]

    def edge(y):
        return [(x, y + 26 * math.sin(2 * math.pi * 5 * x / wide)) for x in range(0, wide + 1, 16)]

    for above, below, colour, wash in ((0, 400, SKY, 0.5), (400, 640, SKY_MID, 0.5), (640, 1000, SKY_LOW, 0.55)):
        top = [(wide, 0), (0, 0)] if above == 0 else edge(above)[::-1]
        page.fill(edge(below) + top, colour, 15, 0.6, wash=wash, cover=0.74)
    for base, height, turns, shift, colour, edge in ((868, 44, 3, 0.6, HILL, HILL_LINE), (938, 26, 4, 2.4, GRASS, GRASS_LINE)):
        ridge = wave(base, height, turns, shift)
        page.fill(ridge + [(wide, tall), (0, tall)], colour, 13, 0.9, wash=0.62)
        page.line(ridge, edge, 10)
    return page.reduced()


def tree(s):
    s.shape([(172, 372), (178, 230), (208, 230), (216, 372)], WOOD, "#7A4A2A", slope=2.0, wash=0.6)
    s.shape(puffs([(192, 150, 92), (116, 178, 62), (268, 178, 62), (150, 96, 62), (236, 92, 62)]), GRASS, GRASS_LINE, wash=0.55)
    for x, y in ((140, 140), (232, 120), (196, 196)):
        s.shape(ring(x, y, 15), RED, RED_LINE, 6, wash=0.7)


def flower(s):
    s.line([(192, 376), (186, 300), (194, 210)], GRASS_LINE, 14)
    s.shape(ring(236, 306, 42, 20), GRASS, GRASS_LINE, wash=0.5)
    for i in range(6):
        t = math.radians(60 * i + 15)
        s.shape(ring(194 + 66 * math.cos(t), 140 + 66 * math.sin(t), 42), RED, RED_LINE, wash=0.5)
    s.shape(ring(194, 140, 40), SUN, SUN_LINE, wash=0.7)


def house(s):
    s.shape([(76, 372), (76, 190), (308, 190), (308, 372)], "#FFE3A0", SUN_LINE, slope=0.3, wash=0.6)
    s.shape([(44, 196), (192, 44), (340, 196)], RED, RED_LINE, wash=0.55)
    s.shape([(160, 372), (160, 276), (226, 276), (226, 372)], WOOD, "#7A4A2A", 8, slope=2.0, wash=0.6)
    for x in (96, 246):
        s.shape([(x, 224), (x + 44, 224), (x + 44, 268), (x, 268)], SKY, INK, 7, wash=0.6)


def cat(s):
    s.line([(250, 346), (322, 340), (344, 280), (326, 236)], SUN_LINE, 24)
    s.shape(ring(192, 330, 92, 112, 180, 360) + [(284, 372), (100, 372)], SUN, SUN_LINE, wash=0.55)
    s.shape([(88, 180), (84, 50), (146, 88), (192, 80), (238, 88), (300, 50), (296, 180), (262, 236), (192, 254), (122, 236)], SUN, SUN_LINE, wash=0.6)
    for x in (150, 234):
        s.fill(ring(x, 156, 14, 17), INK, wash=1.0)
    s.fill([(180, 184), (204, 184), (192, 198)], RED_LINE, wash=1.0)
    s.line([(166, 204), (180, 214), (192, 202), (204, 214), (218, 204)], INK, 7, 1.0)
    for y in (182, 200):
        s.line([(122, y), (66, y + (y - 191) * 1.6)], INK, 5)
        s.line([(262, y), (318, y + (y - 191) * 1.6)], INK, 5)


def rocket(s):
    s.shape([(160, 300), (192, 376), (224, 300)], SUN, SUN_LINE, wash=0.7)
    for side in (-1, 1):
        s.shape([(192 + side * 52, 220), (192 + side * 104, 306), (192 + side * 46, 292)], RED, RED_LINE, wash=0.6)
    s.shape([(192, 22), (238, 90), (250, 190), (238, 300), (146, 300), (134, 190), (146, 90)], "#BFE3F7", INK, wash=0.6)
    s.shape(ring(192, 150, 30), SUN, INK, 8, wash=0.7)


def star(s):
    s.line([(192, 376), (192, 250)], WOOD, 14)
    points = [(192 + r * math.sin(math.radians(36 * i)), 160 - r * math.cos(math.radians(36 * i))) for i, r in enumerate([136, 60] * 5)]
    s.shape(points, SUN, SUN_LINE, 10, wash=0.6)


def snail(s):
    s.shape([(40, 366), (56, 330), (250, 326), (268, 220), (318, 214), (336, 250), (316, 366)], GRASS, GRASS_LINE, wash=0.5)
    for x in (282, 312):
        s.line([(x, 220), (x + 8, 172)], GRASS_LINE, 9)
    s.shape(ring(160, 250, 94), RED, RED_LINE, wash=0.5)
    s.line([(160 + (78 - 5.6 * i / 3) * math.cos(i * 0.42), 250 + (78 - 5.6 * i / 3) * math.sin(i * 0.42)) for i in range(38)], RED_LINE, 9)
    s.line(ring(306, 254, 5), INK, 9, 1.0)


def boat(s):
    s.shape([(188, 40), (188, 250), (66, 250)], PAPER, INK, wash=0.9)
    s.shape([(206, 76), (206, 250), (306, 250)], SKY, INK, wash=0.6)
    s.shape([(36, 266), (348, 266), (296, 356), (92, 356)], RED, RED_LINE, wash=0.55)


def cloud(s, lobes):
    s.shape(puffs(lobes), "#FFFFFF", "#3E8FD6", 13, wash=0.9, cover=0.5)


def sun(s):
    for i in range(12):
        t = math.radians(30 * i)
        s.line([(192 + r * math.cos(t), 192 + r * math.sin(t)) for r in (128, 172)], SUN_LINE, 15)
    s.shape(ring(192, 192, 104), SUN, SUN_LINE, 11, wash=0.7)
    face(s, 192, 196)


def moon(s):
    s.shape(ring(180, 192, 150, None, 50, 310) + ring(262, 192, 118, None, 262, 98)[::1], "#FFF0B0", SUN_LINE, 11, wash=0.8)
    s.line(ring(118, 176, 10, 6, 0, 180), INK, 9, 1.0)
    s.line(ring(128, 226, 22, 14, 20, 160), INK, 8, 1.0)


def face(s, x, y):
    for side in (-1, 1):
        s.fill(ring(x + side * 34, y - 16, 12), INK, wash=1.0)
    s.line(ring(x, y + 10, 32, 24, 20, 160), INK, 9, 1.0)


CARDS = {
    "tree": tree, "flower": flower, "house": house, "cat": cat, "rocket": rocket, "star": star, "snail": snail, "boat": boat,
    "cloud_a": lambda s: cloud(s, [(90, 220, 62), (160, 170, 76), (240, 180, 70), (300, 226, 56), (196, 236, 70)]),
    "cloud_b": lambda s: cloud(s, [(120, 210, 66), (206, 178, 78), (272, 222, 60), (190, 236, 64)]),
    "sun": sun, "moon": moon,
}


def cutouts():
    sheet = Image.new("RGBA", (CELL * COLUMNS, CELL * ROWS), (255, 255, 255, 0))
    for i, draw in enumerate(CARDS.values()):
        s = Sheet((CELL, CELL))
        draw(s)
        # Shrunk a little, so the paper left round the drawing stays in its cell.
        art = s.reduced().resize((340, 340), Image.LANCZOS)
        cell = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        cell.alpha_composite(art, (22, 30))
        solid = cell.getchannel("A").point(lambda v: 255 if v > 40 else 0).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))
        # The holes inside a drawing are paper too: only what the outside reaches is cut away.
        outside = solid.copy()
        ImageDraw.floodfill(outside, (0, 0), 128)
        body = outside.point(lambda v: 0 if v == 128 else 255)
        cut = body.filter(ImageFilter.GaussianBlur(9)).point(lambda v: 255 if v > 26 else 0).filter(ImageFilter.GaussianBlur(1.2))
        card = Image.new("RGBA", (CELL, CELL), (255, 253, 246, 0))
        card.putalpha(cut)
        merged = Image.new("RGBA", (CELL, CELL), (255, 253, 246, 255))
        merged.alpha_composite(cell)
        merged.putalpha(cut)
        sheet.paste(merged, (i % COLUMNS * CELL, i // COLUMNS * CELL))
    return sheet


def main():
    for name, image in (("drawing", drawing()), ("cutouts", cutouts())):
        path = OUT / f"{name}.png"
        image.quantize(160, Image.Quantize.FASTOCTREE).save(path, optimize=True)
        print(f"wrote {path} {image.size} {path.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
