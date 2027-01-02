#!/usr/bin/env python3
"""Every lillomon of the bestiary in one picture, in the order of its pages.

  .venv/bin/python engine/lillomon/tools/sheet.py [--hide] [--lang es|en] [--game DIR] [--out DIR]

Names, elements, their colours and the order are read from the game's files; each creature has a dot
per element, the Old Ones and the legendaries a background of their own. --hide draws those two as
shapes with no name, for somebody still playing. --game reads another checkout's `engine/lillomon`.
Writes one PNG into a new temporary folder or DIR. Needs Pillow; starts no Godot.
"""
import argparse
import re
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

GAME = Path(__file__).resolve().parent.parent
WIDE, TALL, GAP, TOP = 212, 250, 8, 200
NIGHT, PAPER, GOLD, INK, MUTED = (43, 35, 64), (248, 246, 234), (255, 214, 92), (43, 35, 64), (120, 110, 130)
GROUNDS = {"OLD_ONES": (222, 212, 240), "LEGEND_PAGES": (255, 232, 160)}
WORDS = {"es": {"title": "LOS %d LILLOMON", "OLD_ONES": "Los Antiguos", "LEGEND_PAGES": "Legendarios"},
         "en": {"title": "THE %d LILLOMON", "OLD_ONES": "The Old Ones", "LEGEND_PAGES": "Legendaries"}}


class Bestiary:
    """The species of `game` and the order of their pages, as LillomonBestiary.pages() gives it."""

    def __init__(self, game: Path):
        self.text = (game / "game" / "bestiary.gd").read_text()
        self.species, self.grows = {}, {}
        for line in self.text.splitlines():
            found = re.match(r'\t"(\w+)": \{"name": "([^"]+)"', line)
            if not found:
                continue
            self.species[found[1]] = (found[2], re.findall(r'"(?:element|second)": "(\w+)"', line))
            branches = re.search(r'"branches": \{([^}]*)\}', line)
            grown = re.search(r'"evolves": "(\w+)"', line)
            self.grows[found[1]] = re.findall(r': "(\w+)"', branches[1]) if branches else [grown[1]] if grown else []
        colours = (game / "game" / "palette.gd").read_text().split("const ELEMENT := {")[1].split("}")[0]
        self.colours = {name: "#" + value for name, value in re.findall(r'"(\w+)": Color\("(\w{6})"\)', colours)}

    def listed(self, name: str) -> list:
        return re.findall(r'"(\w+)"', re.search(r"const %s := \[(.*?)\]" % name, self.text)[1])

    def line(self, first: str) -> list:
        return [first] + [one for grown in self.grows[first] for one in self.line(grown)]

    def pages(self) -> list:
        late, once, apart = self.listed("LATE_PAGES"), self.listed("ONCE_PAGES"), self.listed("OLD_ONES") + self.listed("LEGEND_PAGES")
        grown = {one for forms in self.grows.values() for one in forms}
        ordinary = [one for one in self.species if one not in grown and one not in late + once + apart]
        starters = self.listed("STARTERS")
        firsts = starters + [one for one in ordinary if one not in starters] + late + once
        out = [one for first in firsts for one in self.line(first)] + apart
        if sorted(out) != sorted(self.species):
            raise SystemExit("the pages and the species differ: %s" % sorted(set(out) ^ set(self.species)))
        return out


def abreast(count: int) -> int:
    """How many creatures go in a row: of six to eight, what leaves the fewest holes in the last one, and the most of those."""
    return min(range(8, 5, -1), key=lambda columns: -count % columns)


def draw(game: Path, lang: str, hide: bool) -> Image.Image:
    book = Bestiary(game)
    pages = book.pages()
    ground = {one: name for name in GROUNDS for one in book.listed(name)}

    def font(size):
        return ImageFont.truetype(str(game / "assets" / "fonts" / "Jersey15-Regular.ttf"), size)

    columns = abreast(len(pages))
    rows = -(-len(pages) // columns)
    sheet = Image.new("RGB", (columns * (WIDE + GAP) + GAP + 40, TOP + rows * (TALL + GAP) + 30), NIGHT)
    pen = ImageDraw.Draw(sheet)
    pen.text((28, 16), WORDS[lang]["title"] % len(pages), font=font(100), fill=GOLD)
    x = 30
    for name, colour in GROUNDS.items():
        pen.rounded_rectangle((x, 146, x + 30, 176), 6, fill=colour)
        pen.text((x + 40, 140), WORDS[lang][name], font=font(40), fill=PAPER)
        x += 80 + int(pen.textlength(WORDS[lang][name], font=font(40)))
    for i, one in enumerate(pages):
        name, elements = book.species[one]
        apart = one in ground
        x, y = 24 + (i % columns) * (WIDE + GAP), TOP + (i // columns) * (TALL + GAP)
        pen.rounded_rectangle((x, y, x + WIDE, y + TALL), 12, fill=GROUNDS[ground[one]] if apart else PAPER)
        art = Image.open(game / "assets" / "creatures" / (one + ".png")).convert("RGBA")
        art = art.crop(art.getbbox())
        zoom = min(188 / art.width, 164 / art.height) * (1.0 if apart else 0.94)
        # Enlarged by whole pixels first, so the pixels stay square at any size.
        art = art.resize((art.width * 6, art.height * 6), Image.NEAREST).resize((round(art.width * zoom), round(art.height * zoom)), Image.LANCZOS)
        if apart and hide:
            shape = Image.new("RGBA", art.size, INK + (255,))
            shape.putalpha(art.getchannel("A"))
            art, name, elements = shape, "???", []
        sheet.paste(art, (x + WIDE // 2 - art.width // 2, y + 202 - art.height), art)
        pen.text((x + 10, y + 4), str(i + 1), font=font(30), fill=MUTED)
        for j, element in enumerate(elements):
            pen.ellipse((x + WIDE - 28 - j * 24, y + 10, x + WIDE - 10 - j * 24, y + 28), fill=book.colours[element])
        size = 38 if pen.textlength(name, font=font(38)) <= WIDE - 10 else 32
        pen.text((x + WIDE // 2, y + 206), name, font=font(size), fill=INK, anchor="ma")
    return sheet


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--hide", action="store_true")
    ap.add_argument("--lang", choices=sorted(WORDS), default="es")
    ap.add_argument("--game", type=Path, default=GAME)
    ap.add_argument("--out", type=Path)
    args = ap.parse_args()
    folder = args.out or Path(tempfile.mkdtemp(prefix="lillomon-sheet-"))
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / ("lillomon-hidden.png" if args.hide else "lillomon.png")
    draw(args.game, args.lang, args.hide).save(path)
    print(path)


if __name__ == "__main__":
    main()
