"""The people who fight, drawn whole by Gemini for the fight's grain, into assets/trainers/<sheet>.png.

  .venv/bin/python engine/lillomon/tools/art/trainers.py [--recut] [name...]   (no names: all; from the repo root)
Billed per image; `--recut` cuts them again from tools/art/source/trainers/, with no new image.
A name is the person's walking sheet (a map's `actor`), which the fight looks its figure up by. Each is
drawn from the person's own portrait and a creature's picture, which shows the pixel style, then
trimmed and cut to TALL pixels and COLOURS colours with a hard edge.
"""
import subprocess, sys
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from portraits import PEOPLE

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "trainers"
SOURCE = Path(__file__).resolve().parent / "source" / "trainers"
FACES = Path(__file__).resolve().parent / "source" / "portraits"
TALL = 160
COLOURS = 48
## sheet -> how tall a small person stands in a fight, as a share of an adult. The picture keeps
## TALL pixels, empty over the head, so the fight seats everybody's feet on one line.
SHORT = {"gabriel": 0.78, "bruno": 0.78, "ruben": 0.82, "arturo": 0.68}
STYLE = ("Pixel art sprite of a person for a 16-bit handheld monster-collecting RPG battle screen: the whole body from "
  "head to shoes, standing, three-quarter view facing left-front, about three heads tall with a slightly large head, "
  "dark one-pixel outline in deep navy, flat colours with two shading steps, light from the upper left, crisp large "
  "square pixels as if drawn on a 48 by 64 grid, no anti-aliasing, no gradients, no text, no ground, no shadow, no "
  "background scenery, a single figure and nothing else. The figure is small in the picture, with empty margin above the head and below the shoes: legs, feet and shoes must all be visible, never cropped at the waist or knees. The person is the one in the first reference image (same "
  "face, hair and clothes); the second reference image shows only the pixel style, outline and shading to match. An "
  "original character: it must not resemble any character from an existing game, film or series. ")
## The same for a person with no portrait: drawn from the words alone, the reference only for the style.
FROM_TEXT = STYLE.split("The person is the one")[0] + ("The person is the one described below; the only reference image "
  "shows the pixel style, outline and shading to match, not the person. Ordinary everyday clothes, childlike and "
  "age-appropriate. An original character: it must not resemble any character from an existing game, film or series, "
  "nor any real person. ")
NO_PORTRAIT = {"amaya", "ruben", "bruno", "emma", "gabriel", "amparo", "fulgencio", "casimiro", "candela", "arturo", "reme"}
## sheet -> (the portrait it is drawn from, what the whole figure adds to it, the screen colour to key out)
TRAINERS = {
  "lider": ("hilaria", "Hands folded in front, the long robe down to her ankles, a calm proud stance.", "green"),
  "luisin": ("luisin", "A big broad-shouldered stocky adult man, clearly grown up, short dark hair with a receding hairline and a full thick dark beard. A crisp white button-up shirt with an open collar and a small gold pin, no other logos, a thick knitted plain solid cobalt blue champion's scarf with no stripes and no pattern, a short gold fringe at the tip of each end wrapped round his neck like a collar, its two ends hanging down in front over the white shirt, clearly visible, dark jeans and smart dark shoes, a black watch strap on one wrist. Standing tall, arms crossed, a warm confident smile.", "green"),
  "rival": ("rival", "Arms crossed, tracksuit trousers and white trainers, chin up.", "green"),
  "pescador": ("pescador", "A fishing rod held upright in one hand, wading boots.", "magenta"),
  "patinadora": ("patinadora", "A skateboard under one arm, knee pads, dark shorts and red trainers.", "green"),
  "viajero": ("viajero", "One hand on his backpack strap, khaki trousers.", "green"),
  "ciclista": ("ciclista", "Black cycling shorts, white trainers, one fist raised, eager.", "green"),
  "exploradora": ("exploradora", "Khaki trousers and boots, binoculars in one hand.", "magenta"),
  "corredor": ("corredor", "Black running shorts, lime green running shoes, jogging on the spot.", "magenta"),
  "revisor": ("revisor", "Navy uniform trousers, black shoes, a ticket punch in one hand.", "green"),
  "aprendiz": ("aprendiz", "A roll of cloth under one arm, dark trousers.", "green"),
  "aprendiza": ("aprendiza", "A big wooden spool of golden thread in her hands, confident stance.", "green"),
  "piraguista": ("piraguista", "A kayak paddle held upright in one hand, navy shorts and water sandals.", "green"),
  "chatarrero": ("chatarrero", "The olive boiler suit down to brown work boots, a dented car door carried under one arm.", "magenta"),
  "remero": ("remero", "Navy rowing shorts and white trainers, one long wooden oar held upright in one hand.", "green"),
  "hortelana": ("hortelana", "A long dark skirt and green rubber boots, a wicker basket of vegetables on one arm.", "magenta"),
  "soldadora": ("soldadora", "Dark work trousers and boots, a welding torch held low in one gloved hand, the leather apron down to her knees.", "green"),
  "maquetista": ("maximo", "The moss-green workshop coat down to his knees over brown corduroy trousers and brown shoes, a tiny model tower held up in one hand, the other hand on his hip, a proud fussy stance.", "magenta"),
  "amaya": ("amaya", "Standing relaxed, reading the open book held in both hands, the long skirt down to her boots.", "magenta"),
  "ruben": ("ruben", "Standing with his chest out and chin up, the half-finished build of toy bricks held up in one hand, the other fist on his hip.", "green"),
  "bruno": ("bruno", "A short child, clearly smaller than an adult, standing with feet apart, both hands on the orange handheld console, looking down at it.", "magenta"),
  "emma": ("emma", "Mid dance step with one arm up and one foot lifted a little, the phone held out in the other hand.", "green"),
  "gabriel": ("gabriel", "A very small child, much shorter than everyone else, standing proudly with the long wooden stick held up high in one hand.", "magenta"),
  "amparo": ("amparo", "Standing very upright, one hand raised flat like a marshal giving clearance, the other on the binoculars.", "magenta"),
  "fulgencio": ("fulgencio", "Standing straight with his heels together, the brass lantern held low at his side in one hand, the other hand resting on the key ring at his belt; both hands below the waist, nothing raised.", "magenta"),
  "casimiro": ("casimiro", "Standing square and relaxed with his feet apart, the plastering trowel held low at his side in one hand, the other thumb hooked in a dungaree strap; both hands below the chest, nothing raised. No fishing rod, no bucket, no text, no logo, no badge.", "magenta"),
  "arturo": ("arturo", "A very small child, much shorter than everyone else, standing proudly with his feet apart and a big grin, holding the toy boat up in front of his chest with BOTH hands, one hand on each end of it. The boat has no sail and no mast: it is a chunky little hull built of plain red and white toy blocks stacked like bricks, red below and white on top. The red cape hangs behind his back down to his knees. On the chest of the navy sweatshirt, one big plain solid yellow five-point star, as wide as a hand, with nothing inside it and nothing round it. No letters, no logo, no shield, no emblem other than the star, no text.", "green"),
  "reme": ("reme", "Standing upright and still with her feet together, the small field notebook held low at her side in one hand, the index finger of the other hand raised to her lips asking for silence; calm sharp eyes and a half smile. Clearly a grown woman with an adult's proportions and a small head for the body. Drawn at the same fine pixel grain as the reference, small crisp pixels. No text, no logo, no badge.", "magenta"),
  "candela": ("candela", "Standing square and cheerful with her feet apart, the round golden loaf held low against her hip in one hand, the other fist resting on her hip; both hands below the chest, nothing raised. Clearly a grown woman with an adult's proportions, the head no bigger than the reference figures' heads. Drawn at the same fine pixel grain as the reference, small crisp pixels. No text, no logo, no badge.", "green"),
}


def gold_rims(source):
    """Turns the grey spectacle rims of Fulgencio's drawing gold, as his walking sheet draws them. The box is in
    the pixels of source/trainers/fulgencio.png; gold pixels no longer match, so running it again changes nothing."""
    im = Image.open(source).convert("RGBA")
    px = im.load()
    for y in range(183, 200):
        for x in range(140, 235):
            r, g, b, a = px[x, y]
            light = 0.3 * r + 0.59 * g + 0.11 * b
            if a > 127 and max(r, g, b) - min(r, g, b) < 40 and 60 < light < 170:
                px[x, y] = (150, 104, 40, a) if light < 105 else (204, 152, 58, a) if light < 140 else (236, 196, 96, a)
    im.save(source)


def plain_star(source):
    """Draws the plain yellow five-point star on Arturo's sweatshirt:
    the drawn yellow there goes navy and a clean star with a dark edge goes over it. The box is in the
    pixels of source/trainers/arturo.png; running it again draws the same star."""
    import math
    from PIL import ImageDraw
    im = Image.open(source).convert("RGBA")
    px = im.load()
    for y in range(244, 320):
        for x in range(146, 206):
            r, g, b, a = px[x, y]
            if a > 127 and r > 150 and g > 110 and b < 110:
                px[x, y] = (52, 70, 112, a)
    cx, cy, outer, inner = 178, 298, 17, 7
    points = [(cx + (outer if i % 2 == 0 else inner) * math.sin(math.pi * i / 5),
               cy - (outer if i % 2 == 0 else inner) * math.cos(math.pi * i / 5)) for i in range(10)]
    d = ImageDraw.Draw(im)
    d.polygon(points, fill=(36, 40, 74, 255))
    small = [(cx + (x - cx) * 0.78, cy + (y - cy) * 0.78) for x, y in points]
    d.polygon(small, fill=(250, 204, 60, 255))
    im.save(source)


## sheet -> what is drawn over its drawing before it is cut.
TOUCH = {"fulgencio": gold_rims, "arturo": plain_star}


def unpaper(im):
    """Clears a sheet of white the model left behind the figure: whatever near-white reaches the picture's edge."""
    from PIL import ImageDraw
    px = im.load()
    for x in range(im.width):
        for y in (0, im.height - 1):
            if px[x, y][3] > 127 and min(px[x, y][:3]) > 235:
                ImageDraw.floodfill(im, (x, y), (0, 0, 0, 0), thresh=40)
    for y in range(im.height):
        for x in (0, im.width - 1):
            if px[x, y][3] > 127 and min(px[x, y][:3]) > 235:
                ImageDraw.floodfill(im, (x, y), (0, 0, 0, 0), thresh=40)
    return im


def cut(name):
    im = unpaper(Image.open(SOURCE / f"{name}.png").convert("RGBA"))
    im = im.crop(im.getchannel("A").point(lambda a: 255 if a > 127 else 0).getbbox())
    tall = round(TALL * SHORT.get(name, 1.0))
    small = im.resize((max(1, round(im.width * tall / im.height)), tall), Image.BOX)
    alpha = small.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    flat = small.convert("RGB").quantize(COLOURS, method=Image.MEDIANCUT, dither=Image.Dither.NONE, kmeans=2).convert("RGB")
    flat.putalpha(alpha)
    if tall < TALL:
        whole = Image.new("RGBA", (flat.width, TALL), (0, 0, 0, 0))
        whole.paste(flat, (0, TALL - tall))
        flat = whole
    OUT.mkdir(parents=True, exist_ok=True)
    flat.save(OUT / f"{name}.png")
    return flat.size


def main(names):
    recut = "--recut" in names
    names = [n for n in names if n != "--recut"] or list(TRAINERS)
    SOURCE.mkdir(parents=True, exist_ok=True)
    style = SOURCE / "_style.png"
    creature = Image.open(ROOT / "assets" / "creatures" / "pinzarro.png").convert("RGBA").resize((512, 512), Image.NEAREST)
    sheet = Image.new("RGB", creature.size, "white")
    sheet.paste(creature, (0, 0), creature)
    sheet.save(style)
    for name in names:
        face, more, key = TRAINERS[name]
        source = SOURCE / f"{name}.png"
        if not (recut and source.exists()):
            if name in NO_PORTRAIT:
                refs, text = ["--ref", str(style)], FROM_TEXT + PEOPLE[face] + " " + more
            else:
                refs, text = ["--ref", str(FACES / f"{face}.png"), "--ref", str(style)], STYLE + PEOPLE[face] + " " + more
            subprocess.run([sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(source), text,
                "--transparent", "--key", key, "--aspect", "3:4", *refs], check=True)
            source.with_suffix(".prompt.txt").unlink(missing_ok=True)
            drawn = Image.open(source).convert("RGBA")
            drawn.thumbnail((512, 512), Image.LANCZOS)
            drawn.save(source, optimize=True)
        if name in TOUCH:
            TOUCH[name](source)
        print("made", name, cut(name))
    style.unlink()


if __name__ == "__main__":
    main(sys.argv[1:])
