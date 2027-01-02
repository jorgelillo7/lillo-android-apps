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
SHORT = {"gabriel": 0.78, "bruno": 0.78, "ruben": 0.82, "arturo": 0.68, "adela": 0.68, "presidente": 0.88}
STYLE = ("Pixel art sprite of a person for a 16-bit handheld monster-collecting RPG battle screen: the whole body from "
  "head to shoes, standing, three-quarter view facing left-front, about three heads tall with a slightly large head, "
  "dark one-pixel outline in deep navy, flat colours with two shading steps, light from the upper left, crisp large "
  "square pixels as if drawn on a 48 by 64 grid, no anti-aliasing, no gradients, no text, no ground, no shadow, no "
  "background scenery, a single figure and nothing else. The figure is small in the picture, with empty margin above the head and below the shoes: legs, feet and shoes must all be visible, never cropped at the waist or knees. The person is the one in the first reference image (same "
  "face, hair and clothes); the second reference image shows only the pixel style, outline and shading to match. An "
  "original character: it must not resemble any character from an existing game, film or series. ")
## The same for a person with no portrait: drawn from the words alone, the reference only for the style.
FROM_TEXT = STYLE.split("The person is the one")[0] + ("The person is the one described below; the only reference image "
  "shows the pixel style, outline and shading to match, not the person. Ordinary everyday clothes, plain "
  "and modest. An original character: it must not resemble any character from an existing game, film or series, "
  "nor any real person. ")
NO_PORTRAIT = {"amaya", "ruben", "bruno", "emma", "gabriel", "amparo", "fulgencio", "casimiro", "candela", "arturo", "reme", "primos", "sereno",
               "fermin", "marga", "elvira", "presidente", "javi", "diego", "manu", "adela", "alberto", "pablo"}
## sheet -> two people drawn in one picture: the words for both, the two names left to right, and the canvas the
## picture is fitted into, feet on its bottom edge. Each half is kept as a source of its own for its portrait.
PAIRS = {
  "primos": ("Two invented cartoon grown-up men, cousins, standing side by side and apart, each whole from head to shoes, "
    "the same height, both in the same three-quarter view facing left-front. On the LEFT, Rubén: dark hair combed straight "
    "back into a small bun at the back of his head, a full dark beard, relaxed and easy-going, a plain cream T-shirt with no "
    "print, blue jeans, brown shoes; in one hand, held up at chest height, a small bright-orange 3D-printed figurine of a "
    "round little parrot-like bird, all one flat orange with fine horizontal layer lines; in the other hand, raised at "
    "shoulder height, a single throwing dart with an orange flight, about to throw it without even looking. On the RIGHT, "
    "Fabio: thick dark curly hair, clean-shaven, an easy half smile, an open black hooded jacket with thin white piping "
    "down the front edges and along the sleeves over a plain black T-shirt with no print, dark trousers, white trainers; "
    "one hand holds a dart up at eye level, one eye half closed, aiming; the other hand holds at chest height a tall clear "
    "glass of dark cola with ice cubes, a straw and a slice of lemon on the rim, plainly a soft drink. Every hand is at "
    "chest height or higher. No dartboard, no table, no text, no letters, no logos anywhere.",
    ("primo_ruben", "primo_fabio"), (176, 160)),
}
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
  "ruben": ("ruben", "Standing with his chest out and chin up, the half-finished build of building bricks held up in one hand, the other fist on his hip.", "green"),
  "bruno": ("bruno", "Short and slight, standing with feet apart, both hands on the orange handheld console, looking down at it.", "magenta"),
  "emma": ("emma", "Mid dance step with one arm up and one foot lifted a little, the phone held out in the other hand.", "green"),
  "gabriel": ("gabriel", "Very short, much shorter than everyone else, standing proudly with the long wooden stick held up high in one hand.", "magenta"),
  "amparo": ("amparo", "Standing very upright, one hand raised flat like a marshal giving clearance, the other on the binoculars.", "magenta"),
  "fulgencio": ("fulgencio", "Standing straight with his heels together, the brass lantern held low at his side in one hand, the other hand resting on the key ring at his belt; both hands below the waist, nothing raised.", "magenta"),
  "casimiro": ("casimiro", "Standing square and relaxed with his feet apart, the plastering trowel held low at his side in one hand, the other thumb hooked in a dungaree strap; both hands below the chest, nothing raised. No fishing rod, no bucket, no text, no logo, no badge.", "magenta"),
  "arturo": ("arturo", "Very short, much shorter than everyone else, standing proudly with his feet apart and a big grin, holding the model boat up in front of his chest with BOTH hands, one hand on each end of it. The boat has no sail and no mast: it is a chunky little hull built of plain red and white building blocks stacked like bricks, red below and white on top. The red cape hangs behind his back down to his knees. On the chest of the navy sweatshirt, one big plain solid yellow five-point star, as wide as a hand, with nothing inside it and nothing round it. No letters, no logo, no shield, no emblem other than the star, no text.", "green"),
  "adela": ("adela", "Very short, much shorter than everyone else, and drawn chunky like the smallest child of the game: a big round head that is a third of her whole height, a short round body and short sturdy legs. She stands proudly with her feet apart in the pink wellington boots, both fists on her hips and her chin up, with a wide open happy grin. The long green sleeves reach her wrists, the gold sash is tied at her waist and the full green skirt is long: it hangs halfway down her shins, almost to the tops of the boots, so only a thin strip of cream tights shows. Her long wavy dark brown hair hangs down her back, with the gold clip at one side.", "magenta"),
  "reme": ("reme", "Standing upright and still with her feet together, the small field notebook held low at her side in one hand, the index finger of the other hand raised to her lips asking for silence; calm sharp eyes and a half smile. Clearly a grown woman with an adult's proportions and a small head for the body. Drawn at the same fine pixel grain as the reference, small crisp pixels. No text, no logo, no badge.", "magenta"),
  "candela": ("candela", "Standing square and cheerful with her feet apart, the round golden loaf held low against her hip in one hand, the other fist resting on her hip; both hands below the chest, nothing raised. Clearly a grown woman with an adult's proportions, the head no bigger than the reference figures' heads. Drawn at the same fine pixel grain as the reference, small crisp pixels. No text, no logo, no badge.", "green"),
  "sereno": ("sereno", "Standing tall and stiff with his feet together, the lit torch held up at chest height in one hand with its warm beam pointing forward, the other hand resting on the ring of keys at his belt; a stern tired look. Clearly a grown-up with a grown-up's proportions and a small head for the body, tall and thin. Drawn at the same fine pixel grain as the reference, small crisp pixels. No text, no logo, no badge.", "magenta"),
  "fermin": ("fermin", "Standing square with his feet apart and his belly out, the rolled plan tucked under one arm, the other arm stretched out pointing ahead as if giving orders on a building site; a hearty bossy grin. Clearly a grown-up with a grown-up's proportions and a small head for the body, heavy and broad. Drawn at the same fine pixel grain as the reference, small crisp pixels. No text, no logo, no badge.", "green"),
  "marga": ("marga", "Standing upright with her feet together, a rubber stamp raised a little in each hand at waist height as if about to stamp twice, a strict look over the top of her glasses. Clearly a grown-up woman with a grown-up's proportions and a small head for the body, thin. Drawn at the same fine pixel grain as the reference, small crisp pixels. The stamps are plain wooden stamps: no letters. No text, no logo, no badge.", "green"),
  "elvira": ("elvira", "Striding briskly with one foot forward, the watering can held low in one hand tipped so a few drops fall, the clipboard held against her chest in the other; a no-nonsense look. Clearly a grown-up woman with a grown-up's proportions and a small head for the body. Drawn at the same fine pixel grain as the reference, small crisp pixels. The clipboard sheet is blank. No text, no logo, no badge.", "magenta"),
  "presidente": ("presidente", "Standing very upright with his heels together and his chin raised, holding the huge plain wooden rubber stamp in both hands in front of his chest, its handle up, never above his head; a solemn proud look. Small, shorter than the other grown-ups, but clearly a grown-up with a grown-up's proportions and a small head for the body. Drawn at the same fine pixel grain as the reference, small crisp pixels. No text, no letters, no logo, no badge, no sash, no flag, no emblem.", "green"),
  "javi": ("javi", "About to hit a padel ball: side-on with his weight on the back foot, the plain racket drawn back at shoulder height in one hand, the other hand pointing at a small yellow ball in the air in front of him at shoulder height, never above his head; a wide grin. Clearly a grown-up with a grown-up's proportions and a small head for the body. Drawn at the same fine pixel grain as the reference, small crisp pixels. A padel shirt, not a football kit. No text, no number, no logo, no crest, no badge.", "green"),
  "diego": ("diego", "Standing relaxed with his feet a little apart, the folder of coloured bar charts held under one arm, the other hand held out open, palm up, inviting you in; a bright smile. Clearly a grown-up with a grown-up's proportions and a small head for the body, tall and slim. Drawn at the same fine pixel grain as the reference, small crisp pixels. No text, no numbers, no logo, no badge.", "green"),
  "manu": ("manu", "Standing easy with his weight on one leg, the mate gourd held at chest height in one hand, its metal straw upright, the small closed notebook held low at his side in the other hand; an easy smile. Clearly a grown-up with a grown-up's proportions and a small head for the body. Drawn at the same fine pixel grain as the reference, small crisp pixels. No text, no logo, no badge.", "green"),
  "alberto": ("alberto", "Standing with his weight on one leg, one hand on the back of his neck, the other held low in front of him with a small plain car key dangling from one finger; amiable and resigned, a calm half smile, eyebrows a little raised. Dark charcoal trousers and plain black shoes. Clearly a grown-up with a grown-up's proportions and a small head for the body, broad-shouldered. Drawn at the same fine pixel grain as the reference, small crisp pixels. No car, no text, no logo, no badge.", "green"),
  "pablo": ("pablo", "Standing with his feet apart and both arms held open wide at chest height, palms up, like a mayor who welcomes everybody; a wide friendly smile. A simple plain sash of one flat deep blue across his chest from shoulder to hip, cream shorts, white trainers with no logo. Clearly a grown-up with a grown-up's proportions and a small head for the body, broad-shouldered. Drawn at the same fine pixel grain as the reference, small crisp pixels. No flag, no coat of arms, no medal, no number, no text, no logo, no crest, no badge.", "green"),
  "ruth": ("ruth", "Standing straight and at ease, one hand holding a big cream-white fossil bone up at chest height as if showing it to somebody, the other hand open beside it; a wide warm smile. The mustard-yellow coat reaches her calves and is buttoned, with dark tights and plain brown ankle boots, and a small brown bag hangs across her on a strap. Clearly a grown-up with a grown-up's proportions and a small head for the body. Drawn at the same fine pixel grain as the reference, small crisp pixels. The bone is whole and clean: no skull. No badge, no text, no logo.", "green"),
  "archivero": ("archivero", "Standing with a tall untidy pile of old papers tied with a red ribbon hugged under one arm, the other hand raised with one finger up, as if he had just remembered where something was; a friendly open smile. Dark blue jeans and plain brown shoes. Clearly a grown-up with a grown-up's proportions and a small head for the body. Drawn at the same fine pixel grain as the reference, small crisp pixels. The papers are blank: no letters, no seal. No badge, no text, no logo.", "green"),
  "primos": ("primos", "Both stand relaxed with their feet on one line, the gap between them clear all the way down.", "green"),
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


def pair_text(text):
    """The style words for one figure turned into the words for the two of a pair."""
    for one, two in (("Pixel art sprite of a person", "Pixel art sprite of two people side by side"),
                     ("a single figure and nothing else", "exactly two whole figures standing apart with a clear gap of empty background between them, and nothing else"),
                     ("The figure is small in the picture", "The two figures are small in the picture"),
                     ("The person is the one described below", "The two people are the ones described below")):
        assert one in text
        text = text.replace(one, two)
    return text


def halves(name):
    """Splits the pair's drawing at the widest empty gap near its middle into source/trainers/<left|right>.png."""
    im = Image.open(SOURCE / f"{name}.png").convert("RGBA")
    alpha = im.getchannel("A").point(lambda a: 255 if a > 127 else 0)
    x0, _, x1, _ = alpha.getbbox()
    empty = [alpha.crop((x, 0, x + 1, im.height)).getbbox() is None for x in range(im.width)]
    best, run, start = None, 0, 0
    for x in range(x0 + (x1 - x0) // 4, x0 + 3 * (x1 - x0) // 4):
        if empty[x]:
            start, run = (x, 1) if run == 0 else (start, run + 1)
            if best is None or run > best[1]:
                best = (start, run)
        else:
            run = 0
    middle = best[0] + best[1] // 2 if best else (x0 + x1) // 2
    left, right = PAIRS[name][1]
    im.crop((0, 0, middle, im.height)).save(SOURCE / f"{left}.png")
    im.crop((middle, 0, im.width, im.height)).save(SOURCE / f"{right}.png")
    return middle, best


PAIR_GAP = 4


def paired(name):
    """The pair's two halves, each trimmed to its figure, scaled alike as tall as the canvas lets them stand with
    PAIR_GAP pixels between them, feet on the bottom edge, colours flattened together."""
    wide, high = PAIRS[name][2]
    parts = []
    for half in PAIRS[name][1]:
        im = unpaper(Image.open(SOURCE / f"{half}.png").convert("RGBA"))
        parts.append(im.crop(im.getchannel("A").point(lambda a: 255 if a > 127 else 0).getbbox()))
    scale = min(high / max(p.height for p in parts), (wide - PAIR_GAP) / sum(p.width for p in parts))
    sized = [p.resize((max(1, round(p.width * scale)), max(1, round(p.height * scale))), Image.BOX) for p in parts]
    whole = Image.new("RGBA", (wide, high), (0, 0, 0, 0))
    spare = wide - sum(p.width for p in sized) - PAIR_GAP
    whole.alpha_composite(sized[0], (spare // 2, high - sized[0].height))
    whole.alpha_composite(sized[1], (wide - spare + spare // 2 - sized[1].width, high - sized[1].height))
    alpha = whole.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    flat = whole.convert("RGB").quantize(COLOURS, method=Image.MEDIANCUT, dither=Image.Dither.NONE, kmeans=2).convert("RGB")
    flat.putalpha(alpha)
    return flat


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
    if name in PAIRS:
        flat = paired(name)
    elif tall < TALL:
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
            if name in PAIRS:
                refs, text = ["--ref", str(style)], pair_text(FROM_TEXT) + PAIRS[name][0] + " " + more
            elif name in NO_PORTRAIT:
                refs, text = ["--ref", str(style)], FROM_TEXT + PEOPLE[face] + " " + more
            else:
                refs, text = ["--ref", str(FACES / f"{face}.png"), "--ref", str(style)], STYLE + PEOPLE[face] + " " + more
            subprocess.run([sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(source), text,
                "--transparent", "--key", key, "--aspect", "4:3" if name in PAIRS else "3:4", *refs], check=True)
            source.with_suffix(".prompt.txt").unlink(missing_ok=True)
            drawn = Image.open(source).convert("RGBA")
            drawn.thumbnail((512, 512), Image.LANCZOS)
            drawn.save(source, optimize=True)
        if name in TOUCH:
            TOUCH[name](source)
        if name in PAIRS:
            print("split", name, halves(name))
        print("made", name, cut(name))
    style.unlink()


if __name__ == "__main__":
    main(sys.argv[1:])
