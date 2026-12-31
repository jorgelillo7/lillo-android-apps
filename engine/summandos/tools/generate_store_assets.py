"""Draws the game's icons and its Google Play graphics, on a page of the game's own notebook.

  assets/icons/ main_192 and adaptive_{foreground,background,monochrome}_432, store/play-icon-512.png
  play/src/main/play/listings/<locale>/graphics/   icon, feature graphic, 8 phone, 4 7" and 4 10" cards
  store/foldable/<locale>/                         3 cards, uploaded by hand

The figures come out of the game itself (tools/pose.gd, run from here into a temporary folder); the cards
frame the raw screenshots of tools/capture_store_screenshots.sh.

Usage (repo root), with the screen unlocked:
    .venv/bin/python engine/summandos/tools/generate_store_assets.py            # everything
    .venv/bin/python engine/summandos/tools/generate_store_assets.py --cards    # only the screenshots' cards
"""

import math
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

GAME = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(GAME.parent.parent / "scripts"))
from store_assets import phone_frame, tablet_frame  # noqa: E402

ICONS, STORE = GAME / "assets/icons", GAME / "store"
LISTINGS = GAME / "play/src/main/play/listings"
TITLES = {"es-ES": "SUMANDOS", "en-US": "SUMMANDOS"}
FONT = GAME.parent / "core/addons/lillo_core/fonts/LuckiestGuy-Regular.ttf"
ICON, ICON_LINE = (47, 155, 255), (78, 172, 255)
PAGE, LINE, MARGIN, INK, WHITE = (172, 222, 255), (125, 192, 238), (240, 110, 130), (39, 48, 107), (255, 254, 249)
CRAYONS = [(255, 91, 107), (255, 201, 40), (69, 176, 250), (93, 203, 99), (255, 150, 50)]
HEADLINES = {
    "es-ES": {
        "01-menu": ("Haz crecer tu pelotón", "con mates de cabeza"),
        "02-gates": ("¿Qué puerta da más?", "Elige bien y suma"),
        "03-boss": ("Jefes de estuche", "cada cinco niveles"),
        "04-battle": ("Cientos de lápices", "contra las manchas"),
        "05-top": ("Compasaurio", "te espera en la cima"),
        "06-think": ("Modo Leyenda", "dos pasos, sin fallar"),
        "07-levels": ("Cuatro rangos", "y 100 niveles"),
        "08-endless": ("Modo Infinito", "¿hasta dónde llegas?"),
    },
    "en-US": {
        "01-menu": ("Grow your squad", "with mental maths"),
        "02-gates": ("Which gate gives more?", "Pick well and add up"),
        "03-boss": ("Pencil case bosses", "every five levels"),
        "04-battle": ("Hundreds of pencils", "against the ink blots"),
        "05-top": ("Compassaurus", "waits at the top"),
        "06-think": ("Legend mode", "two steps, no mistakes"),
        "07-levels": ("Four ranks", "and 100 levels"),
        "08-endless": ("Endless mode", "how far can you go?"),
    },
}
# What pose.gd is asked for, by the name of its picture (pose-<name>.png).
POSES = {
    "lead": "--who=crossbow --at=0.2 --turn=0.28 --tilt=0.1",
    "sky": "--who=barbarian --at=0.35 --squad=sky --turn=0.35",
    "orange": "--who=mage --at=0.5 --squad=orange --turn=0.45",
    "sharpener": "--who=Skeleton_Warrior.glb --turn=-0.45",
    "scissors": "--who=Skeleton_Rogue.glb --turn=-0.4",
    "glue": "--who=Necromancer.glb --turn=-0.45",
    "run-0": "--who=crossbow --clip=Running_A --at=0.0 --turn=0.95",
    "run-1": "--who=crossbow --clip=Running_A --at=0.2 --turn=0.95",
    "run-2": "--who=crossbow --clip=Running_A --at=0.4 --turn=0.95",
    "run-3": "--who=crossbow --clip=Running_A --at=0.6 --turn=0.95",
}
SLATE, SLATE_LIGHT, WOOD, WOOD_DARK = (12, 128, 122), (34, 150, 142), (214, 150, 84), (150, 92, 44)


def grown(alpha: Image.Image, by: float) -> Image.Image:
    """`alpha` spread `by` pixels, with a smooth edge."""
    return alpha.filter(ImageFilter.GaussianBlur(by * 0.62)).point(lambda v: min(255, max(0, int((v - 26) * 9))))


def sticker(image: Image.Image, ink: float, paper: float) -> Image.Image:
    """`image` cut out: a line of ink round it, then an edge of white paper."""
    room = math.ceil(ink + paper) + 4
    whole = Image.new("RGBA", (image.width + 2 * room, image.height + 2 * room))
    whole.paste(image, (room, room))
    alpha = whole.getchannel("A")
    out = Image.new("RGBA", whole.size)
    for by, colour in ((ink + paper, WHITE), (ink, INK)):
        layer = Image.new("RGBA", whole.size, colour + (255,))
        layer.putalpha(ImageChops.lighter(grown(alpha, by), alpha))
        out.alpha_composite(layer)
    out.alpha_composite(whole)
    return out.crop(out.getbbox())


def pose(folder: Path, name: str) -> Image.Image:
    image = Image.open(folder / f"pose-{name}.png").convert("RGBA")
    return image.crop(image.getbbox())


def page(width: int, height: int, pitch: float, line: int, margin: float | None = None, paper: tuple = PAGE, ink: tuple = LINE) -> Image.Image:
    image = Image.new("RGBA", (width, height), paper + (255,))
    pen = ImageDraw.Draw(image)
    for i in range(int(max(width, height) / pitch) + 2):
        at = round((i + 0.5) * pitch)
        pen.line([(at, 0), (at, height)], fill=ink, width=line)
        pen.line([(0, at), (width, at)], fill=ink, width=line)
    if margin is not None:
        pen.line([(margin, 0), (margin, height)], fill=MARGIN, width=line * 2)
    return image


def plus(side: int) -> Image.Image:
    """A fat plus coloured in with yellow crayon."""
    image = Image.new("RGBA", (side, side))
    pen = ImageDraw.Draw(image)
    a, b, r = side * 0.31, side * 0.69, side * 0.09
    for colour, drop in (((224, 143, 16), 0.0), ((255, 208, 52), -side * 0.055)):
        pen.rounded_rectangle([a, side * 0.06 + drop, b, side * 0.94 + drop], r, fill=colour)
        pen.rounded_rectangle([side * 0.06, a + drop, side * 0.94, b + drop], r, fill=colour)
    pen.rounded_rectangle([a + side * 0.05, side * 0.06, a + side * 0.12, side * 0.3], side * 0.035, fill=(255, 240, 170))
    return image.rotate(-9, Image.BICUBIC)


def with_shadow(base: Image.Image, image: Image.Image, at: tuple, drop: float) -> None:
    image = image.crop((0, 0, min(image.width, base.width - max(0, round(at[0]))), min(image.height, base.height - max(0, round(at[1])))))
    shadow = Image.new("RGBA", image.size, (28, 60, 120, 255))
    shadow.putalpha(image.getchannel("A").point(lambda v: v * 90 // 255))
    base.alpha_composite(shadow, (max(0, round(at[0] + drop * 0.5)), max(0, round(at[1] + drop))))
    base.alpha_composite(image, (max(0, round(at[0])), max(0, round(at[1]))))


def icon(folder: Path) -> None:
    unit = 16  # pixels to each of the adaptive icon's 108 units
    size = 108 * unit
    figure = Image.new("RGBA", (size, size))
    lead = pose(folder, "lead")
    # So near that his feet are out of the picture: a face reads at 48 pixels, a whole pencil does not.
    tall = 80 * unit
    lead = sticker(lead.resize((round(lead.width * tall / lead.height), tall), Image.LANCZOS), 1.1 * unit, 1.3 * unit)
    cross = sticker(plus(27 * unit), 1.1 * unit, 1.3 * unit)
    with_shadow(figure, lead, (50 * unit - lead.width / 2, 25 * unit), 1.2 * unit)
    with_shadow(figure, cross, (74 * unit - cross.width / 2, 75 * unit - cross.height / 2), 1.2 * unit)
    back = page(size, size, 12 * unit, round(0.7 * unit), None, ICON, ICON_LINE)
    small = lambda image, side: image.resize((side, side), Image.LANCZOS)  # noqa: E731
    small(figure, 432).save(ICONS / "adaptive_foreground_432.png", optimize=True)
    small(back, 432).convert("RGB").save(ICONS / "adaptive_background_432.png", optimize=True)
    # One colour: the figure whole, with its ink cut out.
    mono = Image.new("RGBA", figure.size, (255, 255, 255, 255))
    light = figure.convert("L").point(lambda v: 255 if v > 84 else 0)
    solid = figure.getchannel("A").point(lambda v: 255 if v > 200 else 0)
    mono.putalpha(ImageChops.multiply(light, solid))
    small(mono, 432).save(ICONS / "adaptive_monochrome_432.png", optimize=True)
    whole = back.copy()
    whole.alpha_composite(figure)
    whole = whole.crop((18 * unit, 18 * unit, 90 * unit, 90 * unit))
    small(whole, 512).convert("RGB").save(STORE / "play-icon-512.png", optimize=True)
    legacy = small(whole, 192)
    mask = Image.new("L", (768, 768), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, 767, 767], 150, fill=255)
    legacy.putalpha(mask.resize((192, 192), Image.LANCZOS))
    legacy.save(ICONS / "main_192.png", optimize=True)


def letters(text: str, size: int) -> Image.Image:
    """The title cut out of coloured paper, as SummandosLetters draws it."""
    font = ImageFont.truetype(str(FONT), size)
    image = Image.new("RGBA", (round(font.getlength(text)) + size, size * 2))
    at = size * 0.5
    for i, letter in enumerate(text):
        wide = font.getlength(letter)
        tile = Image.new("RGBA", (round(wide) + size, size * 2))
        ImageDraw.Draw(tile).text((size * 0.5, size * 0.4), letter, font=font, fill=CRAYONS[i % len(CRAYONS)])
        tile = tile.rotate(-math.degrees(0.07 * math.sin(i * 2.4 + 0.6)), Image.BICUBIC)
        image.alpha_composite(tile, (max(0, round(at - size * 0.5)), max(0, round(size * 0.04 * math.cos(i * 2)))))
        at += wide
    image = image.crop(image.getbbox())
    alpha, room = image.getchannel("A"), round(size * 0.2)
    whole = Image.new("RGBA", (image.width + 2 * room, image.height + 2 * room))
    whole.paste(image, (room, room))
    alpha, out = whole.getchannel("A"), Image.new("RGBA", whole.size)
    for by, colour in ((size * 0.15, INK), (size * 0.09, WHITE)):
        layer = Image.new("RGBA", whole.size, colour + (255,))
        layer.putalpha(grown(alpha, by))
        out.alpha_composite(layer)
    out.alpha_composite(whole)
    return out


def gate(k: int, words: str) -> Image.Image:
    """The game's gate: a blackboard in a wooden frame on two posts, with `words` in chalk."""
    image = Image.new("RGBA", (300 * k, 330 * k))
    pen = ImageDraw.Draw(image)
    for x in (16, 258):
        pen.rounded_rectangle([x * k, 40 * k, (x + 26) * k, 326 * k], 5 * k, fill=WOOD_DARK)
        pen.rounded_rectangle([x * k, 40 * k, (x + 18) * k, 326 * k], 5 * k, fill=WOOD)
    pen.rounded_rectangle([2 * k, 4 * k, 298 * k, 168 * k], 9 * k, fill=WOOD_DARK)
    pen.rounded_rectangle([2 * k, 4 * k, 298 * k, 161 * k], 9 * k, fill=WOOD)
    pen.rectangle([17 * k, 18 * k, 283 * k, 147 * k], fill=SLATE)
    pen.polygon([(190 * k, 18 * k), (232 * k, 18 * k), (150 * k, 147 * k), (108 * k, 147 * k)], fill=SLATE_LIGHT)
    font = ImageFont.truetype(str(FONT), 128 * k)
    pen.text((150 * k, 90 * k), words, font=font, fill=WHITE, anchor="mm", stroke_width=5 * k, stroke_fill=INK)
    return image


def feature(folder: Path, locale: str, title: str) -> None:
    """A squad of small pencils running along the ruler to a gate that doubles it, with the bosses past it."""
    k = 2
    image = page(1024 * k, 500 * k, 42 * k, 2 * k, 60 * k)
    pen = ImageDraw.Draw(image)
    top = 385 * k
    pen.rectangle([0, top, 1024 * k, 500 * k], fill=(255, 178, 92))
    pen.rectangle([0, top, 1024 * k, top + 5 * k], fill=INK)
    small = ImageFont.truetype(str(FONT), 24 * k)
    for i in range(65):
        x = (10 + i * 16) * k
        pen.line([(x, 500 * k), (x, (474 if i % 5 == 0 else 484) * k)], fill=(160, 92, 40), width=2 * k)
        if i % 5 == 0:
            pen.text((x + 5 * k, 462 * k), str(i // 5), font=small, fill=(160, 92, 40), anchor="lm")

    def stand(figure: Image.Image, x: float, foot: float, tall: float, ink: float = 3.5, paper: float = 5) -> None:
        figure = figure.resize((round(figure.width * tall * k / figure.height), round(tall * k)), Image.LANCZOS)
        figure = sticker(figure, ink * k, paper * k)
        # An element may run off the side.
        spot = Image.new("RGBA", (image.width + 800, image.height))
        with_shadow(spot, figure, (400 + x * k - figure.width / 2, foot * k - figure.height), 4 * k)
        image.alpha_composite(spot.crop((400, 0, 400 + image.width, image.height)))

    stand(pose(folder, "scissors"), 838, 414, 182)
    stand(pose(folder, "glue"), 968, 414, 196)
    stand(pose(folder, "sharpener"), 905, 448, 200)
    stand(gate(k, "x2"), 640, 424, 262)
    # Rows from the back to the front, each a step ahead of the last, and the leader out in front.
    for row, (foot, count) in enumerate(((398, 8), (418, 8), (440, 8))):
        for i in range(count):
            stand(pose(folder, f"run-{(i * 3 + row) % 4}"), 34 + i * 59 + row * 16 + (0, 11, -5, 7, -9)[(i * 2 + row * 3) % 5], foot + 5 * (i % 2), 92 + row * 6, 1.8, 2)
    stand(pose(folder, "run-1"), 590, 446, 138, 2.5, 3.5)
    name = letters(title, 118 * k)
    wide = min(1.0, 700 * k / name.width)
    name = name.resize((round(name.width * wide), round(name.height * wide)), Image.LANCZOS)
    with_shadow(image, name, ((image.width - name.width) / 2, 12 * k), 6 * k)
    image.resize((1024, 500), Image.LANCZOS).convert("RGB").save(LISTINGS / locale / "graphics/feature-graphic/feature-graphic.png", optimize=True)


def headline(image: Image.Image, lines: tuple, top: float, size: int, wide: float) -> float:
    """Writes `lines` centred from `top`, the first big, the second on a slip; returns where they end."""
    pen, middle = ImageDraw.Draw(image), image.width / 2
    big = size
    while (font := ImageFont.truetype(str(FONT), big)).getlength(lines[0].upper()) > wide:
        big -= 2
    pen.text((middle, top + size * 0.5), lines[0].upper(), font=font, fill=INK, anchor="mm", stroke_width=round(size * 0.15), stroke_fill=WHITE)
    small = round(size * 0.63)
    while (font := ImageFont.truetype(str(FONT), small)).getlength(lines[1].upper()) > wide * 0.94:
        small -= 2
    half, y = font.getlength(lines[1].upper()) / 2 + size * 0.43, top + size * 1.38
    pen.rounded_rectangle([middle - half, y, middle + half, y + size * 1.13], size * 0.24, fill=INK)
    edge = size * 0.065
    pen.rounded_rectangle([middle - half + edge, y + edge, middle + half - edge, y + size], size * 0.18, fill=CRAYONS[1])
    pen.text((middle, y + size * 0.565), lines[1].upper(), font=font, fill=INK, anchor="mm")
    return y + size * 1.13


def phone_card(raw: Image.Image, lines: tuple) -> Image.Image:
    image = page(1080, 1920, 72, 4, 96)
    headline(image, lines, 86, 92, 960)
    phone = phone_frame(raw, 1500)
    image.paste(phone, ((1080 - phone.width) // 2, 1920 - phone.height + 30), phone)
    return image.convert("RGB")


def tablet_card(raw: Image.Image, lines: tuple) -> Image.Image:
    image = page(2560, 1600, 100, 5, 170)
    end = headline(image, lines, 50, 104, 2200)
    tablet = tablet_frame(raw, 1840)
    image.paste(tablet, ((image.width - tablet.width) // 2, round(end) - 40), tablet)
    return image.convert("RGB")


def foldable_card(raw: Image.Image, lines: tuple) -> Image.Image:
    """The whole screen, on a card of its own size: Play takes 1:1, 3:4 and 10:16 there."""
    wide, tall = raw.size
    image = page(wide, tall, wide / 15, 5, wide * 0.08)
    end = headline(image, lines, tall * 0.03, round(wide * 0.075), wide * 0.88)
    room = tall * 0.98 - end
    device = tablet_frame(raw, round(min(room * wide / tall, wide * 0.9)) - 44)
    image.paste(device, ((wide - device.width) // 2, round(end + (room - device.height) / 2)), device)
    return image.convert("RGB")


def cards() -> None:
    for locale, lines in HEADLINES.items():
        graphics = LISTINGS / locale / "graphics"
        # The tablet pictures are dealt out, odd ones to 10" and even ones to 7": Play's page shows both together.
        sets = {
            graphics / "phone-screenshots": ("raw", phone_card, slice(None)),
            graphics / "large-tablet-screenshots": ("raw-tablet", tablet_card, slice(0, None, 2)),
            graphics / "tablet-screenshots": ("raw-tablet", tablet_card, slice(1, None, 2)),
            STORE / "foldable" / locale: ("raw-foldable", foldable_card, slice(None)),
        }
        for folder, (raws, draw, which) in sets.items():
            folder.mkdir(parents=True, exist_ok=True)
            for old in folder.glob("*.png"):
                old.unlink()
            for i, raw in enumerate(sorted((STORE / raws / locale).glob("*.png"))[which], start=1):
                draw(Image.open(raw).convert("RGB"), lines[raw.stem]).save(folder / f"{i:02d}.png", optimize=True)


def main() -> None:
    cards()
    if "--cards" in sys.argv:
        return
    with tempfile.TemporaryDirectory() as temporary:
        folder = Path(temporary)
        for name, options in POSES.items():
            subprocess.run([GAME.parent.parent / "scripts/godot.sh", "--path", GAME, "--script", "res://tools/pose.gd", "--",
                *options.split(), f"--out={folder}/pose-{name}.png"], check=True, stdout=subprocess.DEVNULL)
        icon(folder)
        for locale, title in TITLES.items():
            feature(folder, locale, title)
            shutil.copy(STORE / "play-icon-512.png", LISTINGS / locale / "graphics/icon/icon.png")


if __name__ == "__main__":
    main()
