"""Draws the game's own marks: the Lejanías sign and the stamps of the pass.

  .venv/bin/python engine/lillomon/tools/generate_marks.py   (from the repo root)
Nothing here is drawn from a real operator's sign or a real way's emblem.
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
INK = (36, 40, 74, 255)


def lejanias():
    """A snail on a rail, white on violet: the slow train's sign."""
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((1, 1, 30, 30), 6, fill=(122, 82, 170, 255), outline=INK)
    white = (250, 248, 240, 255)
    d.ellipse((12, 8, 24, 20), fill=white)
    d.ellipse((15, 11, 21, 17), fill=(122, 82, 170, 255))
    d.rectangle((17, 13, 19, 15), fill=white)
    d.rectangle((6, 18, 24, 21), fill=white)
    d.rectangle((6, 13, 8, 18), fill=white)
    d.point([(5, 11), (9, 11)], fill=white)
    d.line((5, 12, 6, 13), fill=white)
    d.line((9, 12, 8, 13), fill=white)
    d.rectangle((4, 24, 27, 24), fill=(244, 196, 48, 255))
    for x in range(6, 27, 4):
        d.rectangle((x, 25, x, 26), fill=(244, 196, 48, 255))
    return im.resize((128, 128), Image.NEAREST)


def stamp(colour, draw_inside):
    """A round rubber stamp, slightly broken up, with `draw_inside` painting its middle."""
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((1, 1, 30, 30), outline=colour, width=2)
    d.ellipse((5, 5, 26, 26), outline=colour)
    draw_inside(d, colour)
    px = im.load()
    for i in range(40):
        x, y = (i * 37 + 5) % 32, (i * 53 + 11) % 32
        px[x, y] = (0, 0, 0, 0)
    return im.rotate(-12, resample=Image.NEAREST).resize((96, 96), Image.NEAREST)


def spool(d, colour):
    """A bobbin of thread, for the cloth stamp."""
    d.rectangle((11, 9, 20, 10), fill=colour)
    d.rectangle((11, 21, 20, 22), fill=colour)
    for y in range(12, 21, 2):
        d.rectangle((12, y, 19, y), fill=colour)
    d.line((20, 13, 23, 17), fill=colour)


def cog(d, colour):
    """A nut with its hole, for the scrap stamp."""
    d.polygon([(11, 9), (20, 9), (24, 15), (24, 16), (20, 22), (11, 22), (7, 16), (7, 15)], outline=colour)
    d.polygon([(12, 11), (19, 11), (22, 15), (22, 16), (19, 20), (12, 20), (9, 16), (9, 15)], fill=colour)
    d.ellipse((13, 13, 18, 18), fill=(0, 0, 0, 0))


def turret(d, colour):
    """A small tower with battlements and a door, for the model stamp."""
    for x in (11, 15, 19):
        d.rectangle((x, 8, x + 1, 10), fill=colour)
    d.rectangle((11, 11, 20, 12), fill=colour)
    d.rectangle((12, 13, 19, 22), fill=colour)
    d.rectangle((15, 18, 16, 22), fill=(0, 0, 0, 0))
    d.rectangle((14, 14, 15, 15), fill=(0, 0, 0, 0))
    d.rectangle((10, 23, 21, 23), fill=colour)


def cliff(d, colour):
    """A cliff's edge with a bird over the drop, for the cliff stamp."""
    d.polygon([(8, 23), (8, 13), (13, 13), (15, 16), (15, 19), (18, 23)], fill=colour)
    d.rectangle((8, 23, 23, 23), fill=colour)
    d.line([(17, 9), (19, 11), (21, 9)], fill=colour)
    d.line([(21, 9), (23, 11)], fill=colour)


def arches(d, colour):
    """Two arches of a cloister on their columns, for the cloister stamp."""
    for left in (8, 16):
        d.arc((left, 9, left + 8, 19), 180, 360, fill=colour)
    for x in (8, 16, 24):
        d.line([(x, 14), (x, 23)], fill=colour)
    d.line([(7, 23), (25, 23)], fill=colour)


def trowel(d, colour):
    """A plasterer's trowel over a wall with a crack, for the gypsum stamp."""
    d.rectangle((9, 10, 22, 15), outline=colour)
    d.line([(15, 16), (15, 19)], fill=colour)
    d.rectangle((14, 20, 17, 23), fill=colour)
    d.line([(11, 12), (13, 13), (12, 14)], fill=colour)


def loaf(d, colour):
    """A round loaf with three cuts, for the loaf stamp."""
    d.ellipse((8, 11, 23, 22), outline=colour)
    for x in (12, 15, 18):
        d.line([(x, 14), (x + 2, 18)], fill=colour)
    d.line([(10, 23), (21, 23)], fill=colour)



def reed(d, colour):
    """Three reeds with their heads over a line of water, for the reed stamp."""
    for x, top in ((11, 9), (16, 7), (21, 10)):
        d.line([(x, top + 4), (x, 22)], fill=colour)
        d.rectangle((x - 1, top, x + 1, top + 4), fill=colour)
    d.line([(8, 23), (24, 23)], fill=colour)



def board(d, colour):
    """A dartboard with a dart in its middle, for the neighbourhood stamp."""
    d.ellipse((8, 8, 23, 23), outline=colour)
    d.ellipse((12, 12, 19, 19), outline=colour)
    d.rectangle((15, 15, 16, 16), fill=colour)
    d.line([(17, 14), (23, 8)], fill=colour)
    d.line([(21, 8), (23, 8), (23, 10)], fill=colour)


GOLD = (206, 150, 36, 255)


def cup(d, colour):
    """A cup with two handles on its foot, for the champion's stamp."""
    d.rectangle((11, 9, 20, 10), fill=colour)
    d.rectangle((12, 11, 19, 15), fill=colour)
    d.rectangle((13, 16, 18, 17), fill=colour)
    d.rectangle((15, 18, 16, 20), fill=colour)
    d.rectangle((12, 21, 19, 22), fill=colour)
    d.line((9, 10, 9, 13), fill=colour)
    d.line((10, 14, 11, 14), fill=colour)
    d.line((22, 10, 22, 13), fill=colour)
    d.line((20, 14, 21, 14), fill=colour)
    d.point([(10, 10), (21, 10)], fill=colour)


def champion():
    """The champion's stamp: a leader's stamp in gold, a cup in its middle and a ring of points round it."""
    def inside(d, colour):
        cup(d, colour)
        for i in range(0, 360, 30):
            a = math.radians(i + 15)
            d.point((round(15.5 + 11.5 * math.cos(a)), round(15.5 + 11.5 * math.sin(a))), fill=colour)
    return stamp(GOLD, inside)


def empty():
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for i in range(0, 360, 20):
        a = math.radians(i)
        x, y = 15.5 + 13 * math.cos(a), 15.5 + 13 * math.sin(a)
        d.point((round(x), round(y)), fill=(150, 150, 170, 255))
    return im.resize((96, 96), Image.NEAREST)


def main():
    (ROOT / "assets" / "stamps").mkdir(exist_ok=True)
    lejanias().save(ROOT / "assets" / "portraits" / "lejanias.png")
    stamp((196, 60, 60, 255), spool).save(ROOT / "assets" / "stamps" / "pano.png")
    stamp((62, 92, 140, 255), cog).save(ROOT / "assets" / "stamps" / "chatarra.png")
    stamp((112, 92, 44, 255), turret).save(ROOT / "assets" / "stamps" / "maqueta.png")
    stamp((176, 120, 62, 255), cliff).save(ROOT / "assets" / "stamps" / "cantil.png")
    stamp((196, 150, 60, 255), arches).save(ROOT / "assets" / "stamps" / "claustro.png")
    stamp((150, 160, 176, 255), trowel).save(ROOT / "assets" / "stamps" / "yeso.png")
    stamp((186, 122, 58, 255), loaf).save(ROOT / "assets" / "stamps" / "hogaza.png")
    stamp((92, 132, 84, 255), reed).save(ROOT / "assets" / "stamps" / "carrizo.png")
    stamp((214, 108, 52, 255), board).save(ROOT / "assets" / "stamps" / "barrio.png")
    champion().save(ROOT / "assets" / "stamps" / "campeon.png")
    empty().save(ROOT / "assets" / "stamps" / "empty.png")


if __name__ == "__main__":
    main()
