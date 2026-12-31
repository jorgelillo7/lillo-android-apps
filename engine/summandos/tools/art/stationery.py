"""Draws what the screens of the notebook look are made of, in assets/desk/:
- sheet.png: a squared sheet torn out of the notebook and taped at its corners, a 9-slice for every card;
- slip.png: a small strip of plain paper, for the run's counts;
- button-<colour>.png: a piece of card coloured in with crayon, a 9-slice for the buttons;
- stickers.png: the icons, cut out like the drawings beside the ruler, in the order of STICKERS
  (SummandosStationery.STICKERS in the game).

Usage (repo root):
    .venv/bin/python engine/summandos/tools/art/stationery.py
"""

import math

from PIL import Image, ImageDraw, ImageFilter

import doodles as kit

BUTTONS = {"yellow": "#FFC21F", "green": "#5CCB57", "blue": "#4DB5FF", "orange": "#FF9A2E", "red": "#FF6F69", "purple": "#B48BFF", "grey": "#C3C9DC"}
FINE = 4
LINE, MARGIN, PAPER, EDGE = (196, 224, 244), (250, 130, 142), (255, 254, 249), (39, 48, 107)
STICKER = 192


def soft_shadow(shape, blur, strength):
    shade = Image.new("RGBA", shape.size, (30, 34, 80, 0))
    shade.putalpha(shape.filter(ImageFilter.GaussianBlur(blur * FINE)).point(lambda v: int(v * strength)))
    return shade


def sheet():
    """192 square with 64 of margin at the top and 56 on the other sides: the middle repeats by squares."""
    size = 256
    big = size * FINE
    out = Image.new("L", (big, big), 0)
    pen = ImageDraw.Draw(out)
    left, top, right, bottom = 12, 16, size - 12, size - 16
    pen.rounded_rectangle([left * FINE, top * FINE, right * FINE, bottom * FINE], 8 * FINE, fill=255)
    # The slots the wire left when the sheet was torn out.
    for x in range(28, size - 12, 32):
        pen.rounded_rectangle([(x - 6) * FINE, (top - 4) * FINE, (x + 6) * FINE, (top + 13) * FINE], 5 * FINE, fill=0)
    page = Image.new("RGBA", (big, big), PAPER + (255,))
    pen = ImageDraw.Draw(page)
    for at in range(0, size, 32):
        pen.line([(at * FINE, 0), (at * FINE, big)], fill=LINE, width=int(1.6 * FINE))
        pen.line([(0, at * FINE), (big, at * FINE)], fill=LINE, width=int(1.6 * FINE))
    pen.line([(34 * FINE, 0), (34 * FINE, big)], fill=MARGIN, width=2 * FINE)
    page.putalpha(out)
    whole = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    under = Image.new("L", (big, big), 0)
    under.paste(out, (0, 5 * FINE))
    whole.alpha_composite(soft_shadow(under, 4, 0.42))
    whole.alpha_composite(page)
    for x, turn, colour in ((26, 38, (255, 205, 70, 225)), (size - 26, -38, (120, 205, 255, 225))):
        tape = Image.new("RGBA", (74 * FINE, 24 * FINE), colour)
        ink = ImageDraw.Draw(tape)
        for k in range(0, 74, 9):
            ink.line([(k * FINE, 0), ((k + 6) * FINE, 24 * FINE)], fill=tuple(min(255, c + 34) for c in colour[:3]) + (235,), width=3 * FINE)
        tape = tape.rotate(turn, Image.BICUBIC, expand=True)
        whole.alpha_composite(tape, (max(0, min(big - tape.width, x * FINE - tape.width // 2)), max(0, 26 * FINE - tape.height // 2)))
    return whole.resize((size, size), Image.LANCZOS)


def slip():
    size = 96
    big = size * FINE
    out = Image.new("L", (big, big), 0)
    ImageDraw.Draw(out).rounded_rectangle([6 * FINE, 5 * FINE, (size - 6) * FINE, (size - 11) * FINE], 12 * FINE, fill=255)
    page = Image.new("RGBA", (big, big), PAPER + (255,))
    page.putalpha(out)
    whole = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    under = Image.new("L", (big, big), 0)
    under.paste(out, (0, 4 * FINE))
    whole.alpha_composite(soft_shadow(under, 2, 0.5))
    whole.alpha_composite(page)
    ImageDraw.Draw(whole).rounded_rectangle([6 * FINE, 5 * FINE, (size - 6) * FINE, (size - 11) * FINE], 12 * FINE, outline=EDGE + (255,), width=3 * FINE)
    return whole.resize((size, size), Image.LANCZOS)


def button(colour):
    """96 square with 28 of margin: a crayon-coloured face inside a white edge, on a darker thickness."""
    size = 96
    fine = kit.FINE
    crayon = kit.Sheet((size, size))
    box = [(8, 8), (size - 8, 8), (size - 8, size - 16), (8, size - 16)]
    crayon.fill(box, colour, 12, 0.5, wash=0.82, cover=0.62)
    art = crayon.image.resize((size * FINE, size * FINE), Image.BICUBIC)
    big = size * FINE
    whole = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    pen = ImageDraw.Draw(whole)
    dark = tuple(int(c * 0.55) for c in kit.rgb(colour))
    pen.rounded_rectangle([2 * FINE, 8 * FINE, (size - 2) * FINE, (size - 2) * FINE], 18 * FINE, fill=EDGE + (255,))
    pen.rounded_rectangle([5 * FINE, 11 * FINE, (size - 5) * FINE, (size - 5) * FINE], 15 * FINE, fill=dark + (255,))
    pen.rounded_rectangle([2 * FINE, 2 * FINE, (size - 2) * FINE, (size - 10) * FINE], 18 * FINE, fill=EDGE + (255,))
    pen.rounded_rectangle([5 * FINE, 5 * FINE, (size - 5) * FINE, (size - 13) * FINE], 15 * FINE, fill=PAPER + (255,))
    face = Image.new("L", (big, big), 0)
    ImageDraw.Draw(face).rounded_rectangle([10 * FINE, 10 * FINE, (size - 10) * FINE, (size - 18) * FINE], 11 * FINE, fill=255)
    flat = Image.new("RGBA", (big, big), tuple(min(255, int(c + (255 - c) * 0.25)) for c in kit.rgb(colour)) + (255,))
    flat.alpha_composite(art)
    whole.paste(flat, (0, 0), face)
    return whole.resize((size, size), Image.LANCZOS)


INK, WOOD_LINE = kit.INK, "#7A4A2A"


def pencil(s):
    s.shape([(96, 340), (44, 288), (236, 96), (288, 148)], kit.SUN, kit.SUN_LINE, 11, wash=0.7)
    s.shape([(236, 96), (288, 148), (344, 40)], "#FFE3B4", WOOD_LINE, 10, wash=0.8)
    s.fill([(318, 90), (294, 66), (344, 40)], INK, wash=1.0)
    s.shape([(96, 340), (44, 288), (70, 262), (122, 314)], kit.RED, kit.RED_LINE, 10, wash=0.8)


def ruler(s):
    s.shape([(36, 268), (268, 36), (348, 116), (116, 348)], "#FFB84D", WOOD_LINE, 11, wash=0.7)
    for i in range(6):
        x, y = 70 + i * 36, 266 - i * 36
        deep = 40 if i % 2 == 0 else 24
        s.line([(x, y), (x + deep, y + deep)], WOOD_LINE, 9, 1.0)


def compass(s):
    s.shape([(176, 92), (208, 92), (120, 352), (86, 352)], "#9FB4D8", INK, 9, slope=1.4, wash=0.8)
    s.shape([(176, 92), (208, 92), (290, 300), (250, 316)], "#9FB4D8", INK, 9, slope=1.4, wash=0.8)
    s.shape([(250, 316), (290, 300), (294, 360)], kit.SUN, kit.SUN_LINE, 9, wash=0.9)
    s.shape(kit.ring(192, 78, 40), kit.RED, kit.RED_LINE, 10, wash=0.8)
    s.line(kit.ring(180, 300, 120, 44, 20, 160), kit.SKY, 9, 1.0)


def crown(s):
    s.shape([(56, 316), (40, 116), (120, 208), (192, 66), (264, 208), (344, 116), (328, 316)], kit.SUN, kit.SUN_LINE, 12, wash=0.75)
    for x, y, colour in ((40, 104, kit.RED), (192, 56, kit.SKY), (344, 104, kit.RED)):
        s.shape(kit.ring(x, y, 22), colour, INK, 7, wash=0.9)
    for x in (120, 192, 264):
        s.fill(kit.ring(x, 268, 16), kit.RED_LINE, wash=1.0)


def infinity(s):
    path = [(192 + 140 * math.cos(t) / (1 + math.sin(t) ** 2), 196 + 220 * math.sin(t) * math.cos(t) / (1 + math.sin(t) ** 2)) for t in (math.tau * i / 60 for i in range(61))]
    s.line(path, "#5B2FA8", 62, 1.0)
    s.line(path, "#B07CFF", 38, 0.95)


def board(s):
    for x in (84, 300):
        s.line([(x, 210), (x, 356)], kit.WOOD, 24, 1.0)
    s.shape([(36, 56), (348, 56), (348, 240), (36, 240)], "#12857E", WOOD_LINE, 20, wash=0.9)
    s.line([(96, 148), (166, 148)], "#FFFFFF", 20, 1.0)
    s.line([(131, 113), (131, 183)], "#FFFFFF", 20, 1.0)
    s.line([(222, 114), (290, 182)], "#FFFFFF", 20, 1.0)
    s.line([(290, 114), (222, 182)], "#FFFFFF", 20, 1.0)


def target(s):
    s.shape(kit.ring(192, 192, 148), kit.RED, kit.RED_LINE, 11, wash=0.8)
    s.shape(kit.ring(192, 192, 98), "#FFFFFF", kit.RED_LINE, 8, wash=1.0)
    s.shape(kit.ring(192, 192, 50), kit.RED, kit.RED_LINE, 8, wash=0.9)


def monster(s):
    s.shape([(64, 118), (320, 118), (346, 340), (38, 340)], "#9FB4D8", INK, 12, wash=0.8)
    s.shape(kit.ring(192, 262, 92, 46), "#3A3F70", INK, 9, wash=1.0)
    for x in (134, 192, 250):
        s.fill([(x - 24, 226), (x + 24, 226), (x, 262)], "#FFFFFF", wash=1.0)
    for x in (134, 250):
        s.shape(kit.ring(x, 166, 27), "#FFFFFF", INK, 8, wash=1.0)
        s.fill(kit.ring(x, 172, 11), INK, wash=1.0)
    s.line([(98, 122), (164, 146)], INK, 13, 1.0)
    s.line([(286, 122), (220, 146)], INK, 13, 1.0)
    s.shape(kit.puffs([(160, 88, 34), (210, 70, 40), (246, 94, 26)]), "#FFD9A0", WOOD_LINE, 9, wash=0.8)


def star(s):
    points = [(192 + r * math.sin(math.radians(36 * i)), 206 - r * math.cos(math.radians(36 * i))) for i, r in enumerate([164, 74] * 5)]
    s.shape(points, kit.SUN, kit.SUN_LINE, 13, wash=0.75)


def calendar(s):
    s.shape([(48, 72), (336, 72), (336, 344), (48, 344)], "#FFFFFF", INK, 11, wash=1.0)
    s.shape([(48, 72), (336, 72), (336, 144), (48, 144)], kit.RED, kit.RED_LINE, 10, wash=0.9)
    for x in (116, 268):
        s.line([(x, 44), (x, 98)], INK, 17, 1.0)
    s.line([(126, 246), (174, 294), (266, 192)], kit.GRASS_LINE, 26, 1.0)


def abacus(s):
    s.shape([(44, 60), (340, 60), (340, 340), (44, 340)], "#FFF3D0", WOOD_LINE, 20, wash=0.9)
    for y, beads, colour in ((128, (96, 142, 280), kit.RED), (200, (110, 240, 286), kit.SKY), (272, (96, 142, 188, 286), kit.GRASS)):
        s.line([(56, y), (328, y)], WOOD_LINE, 8, 1.0)
        for x in beads:
            s.shape(kit.ring(x, y, 21, 27), colour, INK, 6, wash=0.9)


STICKERS = {"pencil": pencil, "ruler": ruler, "compass": compass, "crown": crown, "infinity": infinity, "board": board,
            "target": target, "monster": monster, "star": star, "calendar": calendar, "abacus": abacus}


def stickers():
    out = Image.new("RGBA", (STICKER * 4, STICKER * 3), (255, 255, 255, 0))
    for i, draw in enumerate(STICKERS.values()):
        out.paste(kit.cut_out(draw).resize((STICKER, STICKER), Image.LANCZOS), (i % 4 * STICKER, i // 4 * STICKER))
    return out


def main():
    images = {"sheet": sheet(), "slip": slip(), "stickers": stickers()} | {f"button-{name}": button(colour) for name, colour in BUTTONS.items()}
    for name, image in images.items():
        path = kit.OUT / f"{name}.png"
        image.save(path, optimize=True)
        print(f"wrote {path} {image.size} {path.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
