"""Draws the icon and the feature graphic of the notebook look (`--soldier=pencil`) into a folder of your
choice, never over the published ones. The figures come out of the game itself (tools/pose.gd).

  play-icon-512.png, main_192.png, adaptive_{foreground,background,monochrome}_432.png
  feature-graphic-<locale>.png   1024x500
  phone-<n>.png                  1080x1920, from DIR/raw/<n>.png if it is there: 1080x2424 screenshots of
                                 the game (scripts/engine-shot.sh --store ... -- --soldier=pencil)

Usage (repo root), poses first:
    scripts/godot.sh --path engine/summandos --script res://tools/pose.gd -- --who=crossbow --at=0.2 --out=DIR/pose-lead.png
    ... and the same for each of POSES
    .venv/bin/python engine/summandos/tools/generate_notebook_store.py DIR
"""

import math
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

GAME = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(GAME.parent.parent / "scripts"))
from store_assets import phone_frame  # noqa: E402

FONT = GAME.parent / "core/addons/lillo_core/fonts/LuckiestGuy-Regular.ttf"
PAGE, LINE, MARGIN, INK, WHITE = (172, 222, 255), (125, 192, 238), (240, 110, 130), (39, 48, 107), (255, 254, 249)
CRAYONS = [(255, 91, 107), (255, 201, 40), (69, 176, 250), (93, 203, 99), (255, 150, 50)]
HEADLINES = {
    "01-menu": ("Haz crecer tu pelotón", "con mates de cabeza"),
    "02-gates": ("¿Qué puerta da más?", "Elige bien y suma"),
    "03-boss": ("Jefes de estuche", "cada cinco niveles"),
    "04-battle": ("Cientos de lápices", "contra las manchas"),
    "05-top": ("Compasaurio", "te espera en la cima"),
    "06-think": ("Modo Leyenda", "dos pasos, sin fallar"),
    "07-levels": ("Cuatro rangos", "y 100 niveles"),
    "08-endless": ("Modo Infinito", "¿hasta dónde llegas?"),
}
# What pose.gd is asked for, by the name of its picture (pose-<name>.png).
POSES = {
    "lead": "--who=crossbow --at=0.2 --turn=0.28 --tilt=0.1",
    "sky": "--who=barbarian --at=0.35 --squad=sky --turn=0.35",
    "orange": "--who=mage --at=0.5 --squad=orange --turn=0.45",
    "sharpener": "--who=Skeleton_Warrior.glb --colour=2 --turn=-0.45",
    "scissors": "--who=Skeleton_Rogue.glb --colour=1 --turn=-0.4",
    "glue": "--who=Necromancer.glb --colour=4 --turn=-0.45",
}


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


def page(width: int, height: int, pitch: float, line: int, margin: float | None = None) -> Image.Image:
    image = Image.new("RGBA", (width, height), PAGE + (255,))
    pen = ImageDraw.Draw(image)
    for i in range(int(max(width, height) / pitch) + 2):
        at = round((i + 0.5) * pitch)
        pen.line([(at, 0), (at, height)], fill=LINE, width=line)
        pen.line([(0, at), (width, at)], fill=LINE, width=line)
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
    tall = 82 * unit
    lead = sticker(lead.resize((round(lead.width * tall / lead.height), tall), Image.LANCZOS), 1.1 * unit, 1.3 * unit)
    cross = sticker(plus(27 * unit), 1.1 * unit, 1.3 * unit)
    with_shadow(figure, lead, (51 * unit - lead.width / 2, 23 * unit), 1.2 * unit)
    with_shadow(figure, cross, (71 * unit - cross.width / 2, 68 * unit - cross.height / 2), 1.2 * unit)
    back = page(size, size, 12 * unit, round(0.7 * unit))
    small = lambda image, side: image.resize((side, side), Image.LANCZOS)  # noqa: E731
    small(figure, 432).save(folder / "adaptive_foreground_432.png", optimize=True)
    small(back, 432).convert("RGB").save(folder / "adaptive_background_432.png", optimize=True)
    # One colour: the figure whole, with its ink cut out.
    mono = Image.new("RGBA", figure.size, (255, 255, 255, 255))
    light = figure.convert("L").point(lambda v: 255 if v > 84 else 0)
    solid = figure.getchannel("A").point(lambda v: 255 if v > 200 else 0)
    mono.putalpha(ImageChops.multiply(light, solid))
    small(mono, 432).save(folder / "adaptive_monochrome_432.png", optimize=True)
    whole = back.copy()
    whole.alpha_composite(figure)
    whole = whole.crop((18 * unit, 18 * unit, 90 * unit, 90 * unit))
    small(whole, 512).convert("RGB").save(folder / "play-icon-512.png", optimize=True)
    legacy = small(whole, 192)
    mask = Image.new("L", (768, 768), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, 767, 767], 150, fill=255)
    legacy.putalpha(mask.resize((192, 192), Image.LANCZOS))
    legacy.save(folder / "main_192.png", optimize=True)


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


def feature(folder: Path, locale: str, title: str, line: str) -> None:
    k = 2
    image = page(1024 * k, 500 * k, 42 * k, 2 * k, 60 * k)
    # A ruler lies along the foot, for them all to stand on.
    pen = ImageDraw.Draw(image)
    top = 405 * k
    pen.rectangle([0, top, 1024 * k, 500 * k], fill=(255, 178, 92))
    pen.rectangle([0, top, 1024 * k, top + 5 * k], fill=INK)
    small = ImageFont.truetype(str(FONT), 24 * k)
    for i in range(65):
        x = (10 + i * 16) * k
        pen.line([(x, top + 5 * k), (x, top + (30 if i % 5 == 0 else 18) * k)], fill=(160, 92, 40), width=2 * k)
        if i % 5 == 0:
            pen.text((x + 5 * k, top + 50 * k), str(i // 5), font=small, fill=(160, 92, 40), anchor="lm")
    for name, x, foot, tall in (("sky", 78, 428, 200), ("orange", 268, 426, 235), ("lead", 172, 452, 285),
                                ("scissors", 772, 428, 200), ("glue", 958, 428, 222), ("sharpener", 868, 456, 262)):
        figure = pose(folder, name)
        figure = figure.resize((round(figure.width * tall * k / figure.height), tall * k), Image.LANCZOS)
        figure = sticker(figure, 3.5 * k, 5 * k)
        # An element may run off the side.
        spot = Image.new("RGBA", (image.width + 800, image.height))
        with_shadow(spot, figure, (400 + x * k - figure.width / 2, foot * k - figure.height), 6 * k)
        image.alpha_composite(spot.crop((400, 0, 400 + image.width, image.height)))
    name = letters(title, 118 * k)
    wide = min(1.0, 640 * k / name.width)
    name = name.resize((round(name.width * wide), round(name.height * wide)), Image.LANCZOS)
    with_shadow(image, name, ((image.width - name.width) / 2, 26 * k), 6 * k)
    font = ImageFont.truetype(str(FONT), 27 * k)
    pen = ImageDraw.Draw(image)
    for i, words in enumerate(line.split("|")):
        half = font.getlength(words) / 2 + 18 * k
        y = (222 + i * 54) * k
        pen.rounded_rectangle([512 * k - half, y - 21 * k, 512 * k + half, y + 23 * k], 10 * k, fill=INK)
        pen.rounded_rectangle([512 * k - half + 3 * k, y - 18 * k, 512 * k + half - 3 * k, y + 17 * k], 8 * k, fill=WHITE)
        pen.text((512 * k, y + 1 * k), words, font=font, fill=INK, anchor="mm")
    image.resize((1024, 500), Image.LANCZOS).convert("RGB").save(folder / f"feature-graphic-{locale}.png", optimize=True)


def card(raw: Path, lines: tuple) -> Image.Image:
    """A screenshot on the notebook's page, under its headline: the first line big, the second on a slip."""
    image = page(1080, 1920, 72, 4, 96)
    pen = ImageDraw.Draw(image)
    size = 92
    while (font := ImageFont.truetype(str(FONT), size)).getlength(lines[0].upper()) > 960:
        size -= 2
    pen.text((540, 132), lines[0].upper(), font=font, fill=INK, anchor="mm", stroke_width=14, stroke_fill=WHITE)
    font = ImageFont.truetype(str(FONT), 58)
    half = font.getlength(lines[1].upper()) / 2 + 40
    pen.rounded_rectangle([540 - half, 214, 540 + half, 318], 22, fill=INK)
    pen.rounded_rectangle([540 - half + 6, 220, 540 + half - 6, 306], 17, fill=CRAYONS[1])
    pen.text((540, 266), lines[1].upper(), font=font, fill=INK, anchor="mm")
    phone = phone_frame(Image.open(raw).convert("RGB"), 1500)
    image.paste(phone, ((1080 - phone.width) // 2, 1920 - phone.height + 30), phone)
    return image.convert("RGB")


def main() -> None:
    folder = Path(sys.argv[1])
    for name, lines in HEADLINES.items():
        if (folder / "raw" / f"{name}.png").exists():
            card(folder / "raw" / f"{name}.png", lines).save(folder / f"phone-{name}.png", optimize=True)
    icon(folder)
    feature(folder, "es-ES", "SUMANDOS", "Mates de cabeza|Un pelotón enorme|Sin anuncios")
    feature(folder, "en-US", "SUMMANDOS", "Mental maths|A huge squad|No ads")


if __name__ == "__main__":
    main()
