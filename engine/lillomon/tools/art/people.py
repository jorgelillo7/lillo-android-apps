#!/usr/bin/env python3
"""Draws the people who walk the map with Gemini at the world's grain and cuts their walking sheets.

  .venv/bin/python engine/lillomon/tools/art/people.py [--cut] [--sheet out.png] [name ...]

A person is one image: twelve boxes, six across and two down, each a frame of 32 x 64 art pixels.
The top row is the person seen from the front and then facing right, the bottom row from the back
and then facing left; each view is standing, one step, the other step. The template lays a
mannequin in every box, built from the person's entry in tools/generate_actors.py (build, skin,
hair and clothes): a head box and a body box in the proportions of the build, which is what tells
a short one from a grown-up from an elder. The approved hero goes with every request as the second
reference, so the whole cast shares her pixel size, outline and shading.

The hero herself (chica) was drawn first, in two sheets of two views and frames of 32 x 48;
`--cut chica` reads them.
source/people/<name>.png is the model's answer with its prompt beside it; assets/actors/<name>.png
is the walking sheet the game loads: 4 frames (stand, step, stand, other step) by 4 rows (down,
right, up, left). Billed by tokens: every call is a new image.
"""
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
REPO = ROOT.parents[1]
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(HERE))
import generate_actors as cast  # noqa: E402
from buildings import MAGENTA, MODEL, body, read, slim, unfringed  # noqa: E402

SOURCE = HERE / "source" / "people"
OUT = ROOT / "assets" / "actors"
## A frame in art pixels, and the row its feet stand on; the hero's own frame is shorter.
FRAME = (32, 64)
FEET = 62
HERO_FRAME = (32, 48)
HERO_FEET = 46
## The template: a cell is two art pixels; the model draws at twice the grid.
CELL, FINER = 16, 2
ACROSS, DOWN, MARGIN = 6, 2, 4
HERO = "chica"
SHADOW = (42, 43, 53, 102)

## build -> (height, head height, head width, body width) in art pixels, hair included in the head.
BUILDS = {
    "short": (44, 22, 20, 16),
    "slight": (48, 20, 20, 16),
    "adult": (52, 19, 18, 18),
    "tall": (56, 19, 18, 18),
    "heavy": (52, 19, 20, 24),
    "elder": (48, 18, 18, 18),
    "small": (38, 20, 19, 15),
    "grown-up": (52, 19, 18, 18),
    "stout grown-up": (52, 19, 20, 24),
    "tall grown-up": (56, 19, 18, 18),
    "small grown-up": (46, 16, 16, 16),
}
PROPORTIONS = {
    "short": "short, about two heads tall: a big round head on a small body",
    "slight": "slight of build, a little over two heads tall",
    "adult": "an adult, about two and three quarter heads tall: clearly taller than the short ones, with a smaller head for the body This is NOT one of the short ones and must not look like the hero: the head is small, about a third of the height, and the legs are long, as the mannequin shows",
    "tall": "a tall adult, about three heads tall: long legs, a small head for the body This is NOT one of the short ones and must not look like the hero: the head is small, about a third of the height, and the legs are long, as the mannequin shows",
    "heavy": "a stout adult, about two and three quarter heads tall, broad in the shoulders and the waist This is NOT one of the short ones and must not look like the hero: the head is small, about a third of the height, and the legs are long, as the mannequin shows",
    "elder": "an elderly person, shorter than the other adults, the back a little stooped and the head carried forward",
    "small": "very short, clearly shorter than the other short ones, a big round head on a short little body, as the mannequin shows",
    "grown-up": "a grown-up, about two and three quarter heads tall: clearly taller than the short ones, with a smaller head for the body This is NOT one of the short ones and must not look like the hero: the head is small, about a third of the height, and the legs are long, as the mannequin shows",
    "stout grown-up": "a stout grown-up, about two and three quarter heads tall, broad in the shoulders and the waist with a round belly, as broad as the mannequin. This is NOT one of the short ones and must not look like the hero: the head is small, about a third of the height, and the legs are long, as the mannequin shows",
    "tall grown-up": "a tall slim grown-up, about three heads tall: long legs, a small head for the body. This is NOT one of the short ones and must not look like the hero: the head is small, about a third of the height, and the legs are long, as the mannequin shows",
    "small grown-up": "a small grown-up, shorter than the other grown-ups but with a grown-up's proportions, standing very straight with the chin up: a small head, about a third of the height, as the mannequin shows. This is NOT one of the short ones and must not look like the hero",
}
## The people whose build the game's story fixes, whatever the code drawing used.
BUILD_OF = {"chica": "short", "chico": "short", "rival": "short", "gabriel": "small", "arturo": "small",
            "primo_ruben": "grown-up", "primo_fabio": "grown-up",
            "sereno": "grown-up", "fermin": "stout grown-up", "marga": "grown-up", "elvira": "grown-up",
            "presidente": "small grown-up", "javi": "grown-up", "diego": "tall grown-up", "manu": "grown-up"}

STYLE = (
    "Pixel art walk-cycle sprite sheet of one character for the overworld map of a 16-bit handheld role-playing game, "
    "drawn at a low resolution of exactly 192 pixels across shown enlarged: every pixel is a hard square of one flat "
    "colour, no anti-aliasing, no blur, no gradients. A limited palette of about 20 colours, three tones a surface, lit "
    "from the top left. The outline is one pixel wide in a dark shade of the colour it borders, never pure black. Flat "
    "pure magenta (#FF00FF) everywhere outside the figures: no ground, no shadow, no text, no frames. An original "
    "character, not from any existing game and not a real person. "
    "The first reference image is the exact layout: twelve boxes, six across and two down, with a rough mannequin in "
    "each. Draw the SAME character twelve times, one in each box, exactly where its mannequin stands, the same height "
    "as the mannequin, feet on the same line, never touching the edge of its box. Top row: the first three boxes show "
    "the character from the front, the next three facing right. Bottom row: the first three from the back, the next "
    "three facing left. In each group of three: standing still, then walking with one leg forward and the arms "
    "swinging, then walking with the other leg forward and the arms swinging the other way. The head, hair, clothes "
    "and anything carried are identical in all twelve; only the legs and arms move. "
    "The second reference image is the game's hero, already finished: match her pixel size, outline, shading and the "
    "way her face is drawn, but not her looks or her proportions. "
)

## The town's mascot walks the map too: a creature, drawn from its fight picture.
MASCOT = "parlotin"
MASCOT_STYLE = (
    "Pixel art walk-cycle sprite sheet of one small creature for the overworld map of a 16-bit handheld role-playing "
    "game, drawn at a low resolution of exactly 192 pixels across shown enlarged: every pixel is a hard square of one "
    "flat colour, no anti-aliasing, no blur, no gradients. A limited palette of about 16 colours, three tones a surface, "
    "lit from the top left. The outline is one pixel wide in a dark shade of the colour it borders, never pure black. "
    "Flat pure magenta (#FF00FF) everywhere outside the figures: no ground, no shadow, no text, no frames. An original "
    "creature, not from any existing game. "
    "The first reference image is the exact layout: twelve boxes, six across and two down, with a green blob in each. "
    "Draw the SAME creature twelve times, one in each box, exactly where its blob sits and the same size as the blob, "
    "feet on the same line. Top row: the first three boxes show it from the front, the next three facing right. Bottom "
    "row: the first three from the back, the next three facing left. In each group of three: standing still, then a "
    "small hop with one foot forward, then a small hop with the other foot forward and the wings a little open. "
    "The second reference image is the creature itself, as it looks in a fight: a little round pear-shaped parakeet, "
    "leaf green with a pale grey face and belly, big round dark eyes, a small orange beak and feet, a leaf-like crest. "
    "Keep its colours and its face; it is small, less than half as tall as a person."
)


def blob(step):
    """The mascot's box of the template: a round body on two feet."""
    im = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    lift = 2 if step else 0
    d.ellipse((6, FEET - 24 - lift, 25, FEET - 3 - lift), fill=(110, 190, 90))
    d.rectangle((11, FEET - 3 - lift, 13, FEET - 1 - (lift if step == 1 else 0)), fill=(236, 150, 60))
    d.rectangle((18, FEET - 3 - lift, 20, FEET - 1 - (lift if step == 2 else 0)), fill=(236, 150, 60))
    return im


COLOURS = {
    "white": (244, 244, 240), "cream": (236, 226, 196), "pale grey": (200, 200, 208), "grey": (130, 130, 140), "charcoal": (52, 52, 64),
    "black": (30, 30, 36), "red": (214, 64, 58), "brick red": (170, 80, 70), "orange": (240, 130, 40), "amber yellow": (250, 206, 60),
    "straw yellow": (240, 206, 110), "olive green": (110, 130, 84), "green": (80, 170, 110), "dark green": (60, 100, 66),
    "teal": (36, 150, 150), "sky blue": (100, 175, 225), "blue": (60, 110, 190), "navy blue": (40, 52, 100), "denim blue": (80, 110, 170),
    "purple": (120, 70, 150), "lilac": (150, 110, 190), "pink": (236, 125, 160), "plum": (150, 60, 110), "khaki": (176, 160, 116),
    "brown": (110, 84, 62), "chestnut brown": (140, 80, 50), "blonde": (236, 200, 110), "ginger red": (200, 90, 50), "silver white": (230, 230, 236),
}
HAIR = {"spiky": "short spiky hair", "ponytail": "hair in a high ponytail", "curly": "curly hair", "bun": "hair up in a bun",
        "long": "long loose hair", "short": "short hair", "bald": "a bald head", "pigtails": "two pigtails", "bob": "a bob haircut"}
HATS = {"straw": "a {} straw hat", "boina": "a {} beret", "cap": "a {} peaked cap", "bucket": "a {} bucket hat", "helmet": "a {} helmet",
        "headband": "a {} headband", "kerchief": "a {} kerchief over the hair"}
OUTFITS = {"hoodie": "a {top} hoodie and {legs} trousers", "jacket": "a {top} jacket and {legs} trousers",
           "tracksuit": "a {top} tracksuit top and {legs} tracksuit bottoms", "overalls": "{legs} dungarees over a {top} shirt",
           "cardigan": "a {top} cardigan and a {legs} skirt", "vest": "a {top} waistcoat over a {detail} shirt and {legs} trousers",
           "dress": "a {top} dress", "uniform": "a {top} uniform with {legs} trousers", "coat": "a {top} clinic coat over {legs} scrubs",
           "robe": "a long {top} robe with {detail} trim", "apron": "a {detail} apron over a {top} shirt and {legs} trousers",
           "shorts": "a {top} t-shirt and {legs} shorts", "shawl": "a {top} shawl over a {legs} skirt", "skirt": "a {top} top and a {legs} skirt",
           "suit": "a {top} suit with a {detail} tie", "kit": "a {top} sports kit with {legs} shorts",
           "greatcoat": "a long {top} coat down to the knees over {legs} trousers",
           "apron_dress": "a {top} dress under a {detail} apron", None: "a {top} top and {legs} trousers"}
EXTRAS = {"pack": "a {} backpack", "cane": "a walking cane", "moustache": "a moustache", "badge": "a small badge on the chest", "glasses": "glasses",
          "scarf": "a {} scarf", "bag": "a {} handbag", "beard": "a beard", "staff": "a wooden staff", "crook": "a shepherd's crook",
          "binoculars": "binoculars round the neck", "backwards": "the cap worn backwards, a tuft of fringe showing under its strap",
          "headphones": "big white over-ear headphones resting round his neck", "patch": "gold cuffs and a round gold patch on the chest"}
SKIN_WORDS = {"fair": "fair skin", "tan": "tanned skin", "brown": "brown skin", "pale": "pale skin"}
## What the spec cannot say: who each of the story's people is.
WHO = {
    "chico": "the game's hero as a boy of about twelve, bright and eager",
    "rival": "the hero's rival, a cocky child of about twelve",
    "madre": "the hero's mother, warm, in her forties",
    "luisin": "Luisín, the local champion, a big broad-shouldered stocky man of about thirty, cool and confident, with short dark hair and a receding hairline, a full thick dark beard, a crisp white button-up shirt with an open collar, a small gold league pin on the chest and a thick knitted plain solid cobalt blue champion's scarf with no stripes and no pattern, a short gold fringe at the tip of each end wrapped round his neck like a collar, its two short ends hanging over the front of the shirt, clearly a scarf and not a tie",
    "tere": "Aunt Tere, a cheerful stout woman farmer in her sixties: clearly a woman, with a round rosy face, a grey braid over one shoulder, a full bust and wide hips, as broad as the mannequin",
    "lider": "Hilaria, the master weaver who leads the town's trainers, elegant, in her fifties",
    "vet": "the town vet, kind and brisk", "veterinaria": "a vet at the clinic", "tendero": "a grocer", "tendera": "a shopkeeper", "tendero2": "a greengrocer",
    "abuelo": "a village grandfather", "abuela": "a village grandmother",
    "amaya": ("a calm bookish character, slight of build, with light brown hair up in a short messy ponytail with a red bow, a pink tartan shirt, "
        "a long green patchwork skirt down to her feet, brown boots, an open book held in her hands"),
    "ruben": ("a cocky cheerful character, slight of build, with light sandy-brown tousled hair (brown, never red or ginger) and a long fringe, a plain red T-shirt with a small orange "
        "flame shape on the chest, light blue jeans, bright blue trainers, a small build of coloured building bricks in one hand"),
    "bruno": ("a deadpan character, short and slight, with short brown curly hair, a light blue striped shirt, beige trousers, dark trainers, "
        "holding a plain orange handheld game console in both hands"),
    "emma": ("a cheerful lively character, slight of build, with dark blond hair in one big round bun on top of her head with a black ribbon, "
        "a dot of green and red face paint by one eye, a loose black long-sleeved top, loose black trousers with a thin "
        "gold belt, bright multicoloured trainers, a plain phone held in one hand; the black clothes keep a lighter grey edge"),
    "gabriel": ("a very short character, the shortest of everyone, with a mop of light sandy-brown curls (brown, never red or ginger), a light blue shirt a bit too big, "
        "beige trousers, dark shoes, a long plain wooden stick held upright in one hand"),
    "amparo": ("Amparo, a retired air-traffic controller in her sixties who leads a town's trainers and still talks like the tower: a neat silver bob, a slim headset with a small microphone resting round her neck, a navy cardigan over a white blouse, a sky-blue neckerchief, a small paper-aeroplane brooch, grey trousers, sensible shoes, binoculars hanging on a strap"),
    "fulgencio": ("Fulgencio, the old beadle of a university, who has every key and turns off every light: a thin upright man in his late sixties, bald on top with a short fringe of white hair round the sides, bushy white eyebrows, a neat white moustache, small round gold-rimmed spectacles, a long deep brick-red porter's jacket with one row of plain round brass buttons and no badge, crest or emblem, a white shirt and a plain dark grey tie, charcoal grey trousers, polished black shoes, a big iron ring of old keys hanging from his belt at his hip, an old brass lantern carried low in one hand at his side, the same lantern in the same hand in all twelve frames"),
    "casimiro": ("Casimiro, the plasterer of a hill village who has plastered every white wall in sight, unhurried and dry-humoured: a broad, sturdy, sun-weathered man in his fifties with thick forearms, short dark hair greying at the temples under a dark brown flat cap, grey stubble on a square jaw, a plain cream short-sleeved work shirt, faded denim-blue work dungarees, both dusted and spattered with white plaster from cap to boots, tan leather work boots white with dust, a flat steel plastering trowel with a wooden handle held low in one hand, the same trowel in the same hand in all twelve frames"),
    "arturo": ("a very short character, cheerful with a big grin, short brown hair, a red cape tied at the neck and hanging down his back over a navy blue sweatshirt with one plain five-point yellow star on the chest and nothing else on it, grey trousers, white trainers, a model boat built of plain red and white blocks with no logo and no text held up proudly in both hands, the boat held in both hands in front of his chest in all twelve frames, the cape behind him"),
    "reme": ("Reme, who keeps the bird hide of a lagoon and asks everyone for silence: clearly a woman, a wiry woman in her sixties with a short grey bob under an olive bucket hat, small binoculars on a strap round her neck, a khaki field vest with many pockets over a cream shirt, dark green trousers tucked into green rubber boots, a small field notebook in one hand, calm sharp eyes and a half smile, the notebook in the same hand in all twelve frames"),
    "candela": ("Candela, the baker of a farming town who has the first oven lit before dawn, cheerful and sturdy: clearly a woman, a sturdy cheerful baker of about fifty with a round rosy face and a wide smile, chestnut hair gathered under a white headscarf, the sleeves of a brick-red blouse rolled to the elbows, forearms dusted white with flour, a long white apron dusted with flour over brown trousers, brown shoes, a round golden loaf of bread held low against her hip in one hand, the same loaf in the same hand in all twelve frames"),
    "sereno": ("Nicasio, the night watchman who keeps the closed fairground by the lake and leads its trainers, stern and tired: clearly a grown-up man, tall and thin, a long dark navy coat buttoned down to his knees, a dark peaked cap, a grey moustache, a stern tired face, a ring of big iron keys hanging at his belt, a lit torch held in his right hand in all twelve frames, its warm beam pointing forward, never put down; no badge, no lettering"),
    "primo_ruben": ("Rubén, one of two cousins who run the darts at a neighbourhood bar, relaxed and easy-going: clearly a "
        "grown-up man, dark hair combed straight back into a small bun at the back of his head, a full dark beard, a plain "
        "cream T-shirt with no print, blue jeans, brown shoes, nothing in his hands"),
    "primo_fabio": ("Fabio, his cousin, with an easy half smile: clearly a grown-up man, thick dark curly hair, clean-shaven, "
        "an open black hooded jacket with thin white piping down the front edges and along the sleeves over a plain black "
        "T-shirt with no print, dark trousers, white trainers, nothing in his hands"),
    "fermin": ("the foreman of a town hall's works office, bossy and hearty: clearly a grown-up man, heavy and broad with a "
        "round belly, a ruddy cheerful face, short dark hair under a plain white site helmet, a dark grey suit with the jacket "
        "open over a white shirt and a red tie, black shoes, a big rolled-up pale blue paper plan tucked under his left arm in "
        "all twelve frames, never put down; no badge, no lettering, no logo"),
    "marga": ("a strict registry clerk of a town hall: clearly a grown-up woman, thin and upright, brown hair in a tight bun, "
        "glasses with a thin gold chain hanging from them round her neck, a plum cardigan with black sleeve protectors over "
        "the forearms, a grey skirt, dark shoes, a small wooden rubber stamp with a round knob held in each hand in all twelve "
        "frames, never put down; the stamps are plain, no letters, no badge"),
    "elvira": ("a brisk parks clerk of a town hall: clearly a grown-up woman, chestnut hair in a ponytail, a dark green "
        "quilted waistcoat over a cream shirt, khaki trousers, brown boots, a small green metal watering can held low in her "
        "right hand and a clipboard with a blank sheet in her left hand in all twelve frames, never put down; no badge, no "
        "lettering"),
    "presidente": ("the senior clerk of a town hall, very formal and proud: clearly a grown-up man, small but very upright, "
        "neat white hair combed back and a thick white moustache, a dark charcoal three-piece suit with a waistcoat and a plum "
        "tie, a fountain pen clipped in the breast pocket, black shoes, a huge wooden rubber stamp as big as his head held in "
        "both hands in front of his chest in all twelve frames, never put down; no badge, no sash, no flag, no emblem, no "
        "lettering"),
    "javi": ("a cheerful sporty grown-up man: short black hair a little tousled, a thin moustache and a hint of stubble, a "
        "wide friendly smile, sunglasses pushed up on his head, a plain coral padel shirt, a soft pinkish orange, with teal "
        "sleeves and thin yellow piping, not a football kit: no crest, no number, no stripes, no print; navy shorts, white "
        "trainers, a white wristband, a plain dark grey padel racket with no logo held low in his right hand, its head "
        "hanging beside his knee; the racket is in his right hand in every one of the twelve frames, the walking ones "
        "too, never put down and never hidden"),
    "diego": ("a cheerful grown-up man who always has an idea: tall and slim, very short dark hair, a neat short goatee, a "
        "bright smile, a plain navy T-shirt with no print, cream shorts, white trainers with a small red detail and no logo, "
        "a light-blue sports watch, a blue folder with sheets of coloured bar charts sticking out held under his left arm in "
        "all twelve frames, never put down; no lettering"),
    "manu": ("an easy-going grown-up man: chin-length brown hair with a fringe, a short brown beard, an easy smile, a "
        "short-sleeved open-collar shirt with a black and white speckled print, black shorts, pale trainers with no logo, a "
        "small black bag worn across the chest on a strap, a round brown mate gourd with a metal straw held in his right hand "
        "and a small closed notebook in his left hand in all twelve frames, never put down; no lettering, no logo"),
    "maquetista": ("Máximo, the fussy proud model maker of sixty who leads the town's trainers: short neat grey hair, a short "
        "grey beard, round glasses pushed up on his forehead, a moss-green workshop coat down to his knees with pencils in "
        "the breast pocket, brown trousers, a tiny model tower held in his right hand against his chest in all twelve frames, "
        "never put down, in the same place in every frame"),
}


def named(colour):
    """The plain name of the colour nearest to `colour`."""
    return min(COLOURS, key=lambda name: sum((a - b) ** 2 for a, b in zip(COLOURS[name], colour[:3])))


def build_of(name):
    return BUILD_OF.get(name, cast.CAST[name]["build"])


def described(name):
    """A sentence for the model from the person's entry in the cast."""
    spec = cast.CAST[name]
    words = {key: named(spec[key]) for key in ("top", "legs", "detail") if key in spec}
    words.setdefault("detail", "cream")
    parts = [SKIN_WORDS[spec.get("skin", "fair")]]
    hair = HAIR[spec["style"]]
    parts.append(hair if spec["style"] == "bald" else f"{named(spec['hair'])} {hair}")
    if "hat" in spec:
        parts.append(HATS[spec["hat"][0]].format(named(spec["hat"][1])))
    parts.append(OUTFITS[spec.get("outfit")].format(**words))
    if "shoes" in spec:
        parts.append(f"{named(spec['shoes'])} shoes")
    for extra in spec.get("extras", []):
        parts.append(EXTRAS[extra].format(named(spec.get(extra, (110, 84, 62)))))
    who = WHO.get(name, "a townsperson")
    return f"The character: {who}; {PROPORTIONS[build_of(name)]}. " + ", ".join(parts) + "."


def mannequin(name, facing, step):
    """One box of the template in art pixels: a head box and a body box in the build's proportions."""
    spec = cast.CAST[name]
    tall, head, head_wide, body_wide = BUILDS[build_of(name)]
    skin = cast.SKINS[spec.get("skin", "fair")][0]
    hair, top, legs = spec["hair"][:3], spec["top"][:3], spec["legs"][:3]
    shoes = spec.get("shoes", (70, 60, 60))[:3]
    im = Image.new("RGBA", FRAME, (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    middle, y0 = FRAME[0] // 2, FEET - tall
    lean = {"right": 2, "left": -2}.get(facing, 0) if build_of(name) == "elder" else 0
    body_top, hip = y0 + head - 2, FEET - (tall - head) * 2 // 5
    # legs: a step lifts one of them, or parts them when seen from the side
    for side, x in ((-1, middle - 5), (1, middle + 1)):
        lift = 4 if step and (side == 1) == (step == 1) else 0
        spread = side * 3 * (1 if step == 1 else -1) if step and facing in ("left", "right") else 0
        d.rectangle((x + spread, hip, x + spread + 3, FEET - 2 - (lift if facing in ("down", "up") else 0)), fill=legs)
        d.rectangle((x + spread, FEET - 3 - (lift if facing in ("down", "up") else 0), x + spread + 3, FEET - 1 - (lift if facing in ("down", "up") else 0)), fill=shoes)
    d.rectangle((middle - body_wide // 2, body_top, middle + body_wide // 2 - 1, hip), fill=top)
    hx0, hx1 = middle - head_wide // 2 + lean, middle + head_wide // 2 - 1 + lean
    d.rounded_rectangle((hx0, y0, hx1, y0 + head - 1), radius=6, fill=skin)
    if spec["style"] != "bald":
        if facing == "up":
            d.rounded_rectangle((hx0, y0, hx1, y0 + head - 3), radius=6, fill=hair)
        elif facing == "down":
            d.rounded_rectangle((hx0, y0, hx1, y0 + head // 2 - 1), radius=5, fill=hair)
        else:
            back = hx0 if facing == "right" else hx0 + head_wide // 2
            d.rounded_rectangle((hx0, y0, hx1, y0 + head // 2 - 1), radius=5, fill=hair)
            d.rectangle((back, y0 + 4, back + head_wide // 2 - 1, y0 + head - 4), fill=hair)
    eye = y0 + head * 5 // 8
    if facing == "down":
        d.rectangle((middle - 5, eye, middle - 4, eye + 2), fill=(40, 34, 40))
        d.rectangle((middle + 3, eye, middle + 4, eye + 2), fill=(40, 34, 40))
    elif facing in ("left", "right"):
        x = hx1 - 4 if facing == "right" else hx0 + 3
        d.rectangle((x, eye, x + 1, eye + 2), fill=(40, 34, 40))
    return im


VIEWS = [["down", "right"], ["up", "left"]]


def box(row, group, frame):
    """The top-left corner of a frame's box, in art pixels of the template."""
    return (group * 3 + frame) * FRAME[0], MARGIN * FINER + row * FRAME[1]


def template(name):
    wide, tall = ACROSS * FRAME[0], DOWN * FRAME[1] + 2 * MARGIN * FINER
    art = Image.new("RGBA", (wide, tall), MAGENTA + (255,))
    for row in range(DOWN):
        for group in range(2):
            for frame in range(3):
                art.alpha_composite(blob(frame) if name == MASCOT else mannequin(name, VIEWS[row][group], frame), box(row, group, frame))
    half = art.convert("RGB").resize((wide // FINER, tall // FINER), Image.NEAREST)
    return half.resize((half.width * CELL, half.height * CELL), Image.NEAREST)


SPILL = 12


def settled(picture, at, size, feet):
    """The frame whose box starts at `at` in the cut picture: the figure whole even where it leans out of
    its box, without its magenta rim, moved inside the frame, its feet on the row `feet`, over a shadow."""
    wide, tall = size
    around = picture.crop((at[0] - SPILL, at[1], at[0] + wide + SPILL, at[1] + tall))
    around = body(unfringed(unfringed(around)))
    found = around.getbbox()
    out = Image.new("RGBA", size, (0, 0, 0, 0))
    if found:
        figure = around.crop(found)
        if figure.width > wide:
            left = (figure.width - wide) // 2
            figure = figure.crop((left, 0, left + wide, figure.height))
            x = 0
        else:
            x = min(max(found[0] - SPILL, 0), wide - figure.width)
        ImageDraw.Draw(out).ellipse((wide // 2 - 10, feet - 3, wide // 2 + 9, feet + 1), fill=SHADOW)
        out.alpha_composite(figure, (x, max(feet + 1 - figure.height, 0)))
    return out


def sheet_of(frames):
    """The game's walking sheet from frames[view][0..2]: stand, step, stand, other step, a row a view."""
    wide, tall = frames["down"][0].size
    sheet = Image.new("RGBA", (4 * wide, 4 * tall), (0, 0, 0, 0))
    for row, view in enumerate(("down", "right", "up", "left")):
        for at, frame in enumerate((0, 1, 0, 2)):
            sheet.alpha_composite(frames[view][frame], (at * wide, row * tall))
    return sheet


def tailed(frame, sway):
    """The hero seen from behind, her ponytail drawn over the hair: a tie at the crown and the tail hanging down the middle."""
    px = frame.load()
    hair = [(x, y) for y in range(frame.height // 2) for x in range(frame.width) if px[x, y][3] and px[x, y][0] < 130 and px[x, y][1] < 90]
    if not hair:
        return frame
    top = min(y for _, y in hair)
    middle = (min(x for x, _ in hair) + max(x for x, _ in hair) + 1) // 2
    ink, base, light, tie = (47, 19, 19, 255), (89, 42, 47, 255), (134, 83, 67, 255), (134, 83, 67, 255)
    for step in range(19):
        y = top + 4 + step
        lean = round(sway * step / 9)
        half = 2 if step < 2 else 4 if step < 13 else 3 if step < 16 else 2 if step < 18 else 1
        for x in range(middle - half + lean, middle + half + lean):
            px[x, y] = light if x == middle - half + lean + 1 and 3 < step < 14 else base
        px[middle - half + lean - 1, y] = ink
        px[middle + half + lean, y] = ink
    for x in range(middle - 2, middle + 2):
        px[x, top + 23] = ink
        px[x, top + 4] = tie
        px[x, top + 5] = ink
    return frame


def _cells(sheet):
    """The boxes of the frames of a finished walking sheet, four across and four down."""
    wide, tall = sheet.width // 4, sheet.height // 4
    return [(x * wide, y * tall, (x + 1) * wide, (y + 1) * tall) for y in range(4) for x in range(4)]


def long_skirt(sheet):
    """The skirt of every frame drawn down over the legs to the boots, its last row repeated."""
    px = sheet.load()
    skirt = lambda c: c[3] == 255 and c[1] >= c[0] - 12 and c[2] < 110 and 90 < c[1] < 200
    for x0, y0, x1, y1 in _cells(sheet):
        rows = [y for y in range(y0, y1) if sum(skirt(px[x, y]) for x in range(x0, x1)) >= 4]
        solid = [y for y in range(y0, y1) if any(px[x, y][3] == 255 for x in range(x0, x1))]
        if not rows or not solid:
            continue
        last, feet = rows[-1], solid[-1]
        hem = [px[x, last] for x in range(x0, x1)]
        for y in range(last + 1, feet - 2):
            for i, colour in enumerate(hem):
                if colour[3] == 255:
                    px[x0 + i, y] = colour
    return sheet


def lighter_legs(sheet):
    """The near-black of the lower half of every frame lifted a step, its outline left as it is."""
    px = sheet.load()
    for x0, y0, x1, y1 in _cells(sheet):
        solid = [y for y in range(y0, y1) if any(px[x, y][3] == 255 for x in range(x0, x1))]
        if not solid:
            continue
        for y in range((solid[0] + solid[-1]) // 2 + 3, solid[-1] + 1):
            for x in range(x0 + 1, x1 - 1):
                c = px[x, y]
                inside = all(px[x + dx, y + dy][3] == 255 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if y0 <= y + dy < y1)
                if c[3] == 255 and max(c[:3]) < 80 and inside:
                    px[x, y] = (c[0] + 34, c[1] + 34, c[2] + 44, 255)
    return sheet


def black_hair(sheet):
    """The dark blue of the top two fifths of every frame turned black: hair and beard the palette cut made navy."""
    px = sheet.load()
    for x0, y0, x1, y1 in _cells(sheet):
        solid = [y for y in range(y0, y1) if any(px[x, y][3] == 255 for x in range(x0, x1))]
        if not solid:
            continue
        for y in range(solid[0], solid[0] + (solid[-1] - solid[0]) * 4 // 10):
            for x in range(x0, x1):
                c = px[x, y]
                if c[3] == 255 and c[2] > c[0] + 8 and max(c[:3]) < 120:
                    grey = (c[0] + c[1]) // 4 + 14
                    px[x, y] = (grey + 6, grey + 2, grey, 255)
    return sheet


def torch_right_from_behind(sheet):
    """Frames seen from behind whose flame is left of the body mirrored, so the torch stays in the right hand."""
    wide, tall = sheet.width // 4, sheet.height // 4
    for f in range(4):
        box = (f * wide, 2 * tall, (f + 1) * wide, 3 * tall)
        frame = sheet.crop(box)
        px = frame.load()
        flame = [x for y in range(tall) for x in range(wide) if px[x, y][3] == 255 and px[x, y][0] > 220 and 110 < px[x, y][1] and px[x, y][2] < 110]
        if flame and sum(flame) / len(flame) < wide / 2:
            sheet.paste(frame.transpose(Image.FLIP_LEFT_RIGHT), box)
    return sheet


def held_from_stand(row, is_prop):
    """A touch: every frame of `row` that drops what the person holds gets it back, with the hand round it, from the
    standing frame: the box round the pixels `is_prop` finds in the standing frame, one pixel wider, pasted over it."""
    def touch(sheet):
        wide, tall = sheet.width // 4, sheet.height // 4
        stand = sheet.crop((0, row * tall, wide, (row + 1) * tall))
        def prop(frame):
            px = frame.load()
            return [(x, y) for y in range(tall) for x in range(wide) if px[x, y][3] == 255 and is_prop(px[x, y])]
        held = prop(stand)
        if not held:
            return sheet
        box = (max(min(x for x, _ in held) - 1, 0), max(min(y for _, y in held) - 1, 0),
               min(max(x for x, _ in held) + 2, wide), min(max(y for _, y in held) + 2, tall))
        piece = stand.crop(box)
        for f in range(1, 4):
            frame = sheet.crop((f * wide, row * tall, (f + 1) * wide, (row + 1) * tall))
            if len(prop(frame)) < len(held) // 2:
                sheet.paste(piece, (f * wide + box[0], row * tall + box[1]))
        return sheet
    return touch


def laid_from_stand(row, frame, box):
    """A touch: what the standing frame of `row` shows inside `box` (in frame pixels) laid over frame `frame` of the
    row, only where the standing frame is drawn: a held thing that frame dropped, given back."""
    def touch(sheet):
        wide, tall = sheet.width // 4, sheet.height // 4
        piece = sheet.crop((box[0], row * tall + box[1], box[2], row * tall + box[3]))
        sheet.alpha_composite(piece, (frame * wide + box[0], row * tall + box[1]))
        return sheet
    return touch


def pale_blue(c):
    return c[2] > 150 and c[2] > c[0] + 30


## sheet -> what is drawn over it once cut, where the answer reads badly at the size of the map.
TOUCH = {"diego": black_hair, "amaya": long_skirt, "emma": lighter_legs, "sereno": torch_right_from_behind, "fermin": held_from_stand(0, pale_blue),
         "javi": laid_from_stand(0, 3, (0, 41, 7, 62))}


def cut(name):
    """Reads the person's answer into assets/actors/<name>.png; returns what to report."""
    frames, purities = {}, []
    if name == HERO:
        for part, views in (("a", ("down", "right")), ("b", ("up", "left"))):
            picture, p = read(Image.open(SOURCE / f"{name}_{part}.png").convert("RGB"), 3 * HERO_FRAME[0], colours=48)
            purities.append(p)
            wide, tall = HERO_FRAME
            for row, view in enumerate(views):
                frames[view] = [settled(picture, (f * wide, row * tall), HERO_FRAME, HERO_FEET) for f in range(3)]
        frames["up"] = [tailed(frame, sway) for frame, sway in zip(frames["up"], (0, -1, 1))]
    else:
        picture, p = read(Image.open(SOURCE / f"{name}.png").convert("RGB"), ACROSS * FRAME[0], colours=40)
        purities.append(p)
        for row in range(DOWN):
            for group in range(2):
                frames[VIEWS[row][group]] = []
                for f in range(3):
                    frames[VIEWS[row][group]].append(settled(picture, box(row, group, f), FRAME, FEET))
    TOUCH.get(name, lambda sheet: sheet)(sheet_of(frames)).save(OUT / f"{name}.png")
    stand = frames["down"][0]
    tall = stand.getbbox()[3] - stand.getbbox()[1]
    return f"{name}: {'mascot' if name == MASCOT else build_of(name)}, {tall} px tall, purity {min(purities):.2f}"


def hero_reference():
    """The approved hero's twelve frames on magenta, enlarged, in the template's layout."""
    path = SOURCE / "hero.reference.png"
    sheet = Image.open(OUT / f"{HERO}.png").convert("RGBA")
    # The shadow under her feet is the only thing in the sheet that is not solid: it stays out.
    sheet.putalpha(sheet.getchannel("A").point(lambda a: 255 if a == 255 else 0))
    art = Image.new("RGBA", (ACROSS * FRAME[0], DOWN * FRAME[1] + 2 * MARGIN * FINER), MAGENTA + (255,))
    rows = {"down": 0, "right": 1, "up": 2, "left": 3}
    for row in range(DOWN):
        for group in range(2):
            for f in range(3):
                x, y = (0, 1, 3)[f] * HERO_FRAME[0], rows[VIEWS[row][group]] * HERO_FRAME[1]
                at = box(row, group, f)
                art.alpha_composite(sheet.crop((x, y, x + HERO_FRAME[0], y + HERO_FRAME[1])), (at[0], at[1] + FEET - HERO_FEET))
    art.convert("RGB").resize((art.width * 8, art.height * 8), Image.NEAREST).save(path)
    return path


def ask(name):
    layout = SOURCE / f"{name}.template.png"
    template(name).save(layout)
    if name == MASCOT:
        prompt, second = MASCOT_STYLE, ROOT / "assets" / "creatures" / f"{MASCOT}.png"
    else:
        prompt, second = STYLE + described(name), SOURCE / "hero.reference.png"
    done = subprocess.run([sys.executable, str(REPO / "scripts" / "gemini_image.py"), str(SOURCE / f"{name}.png"), prompt,
                           "--ref", str(layout), "--ref", str(second), "--model", MODEL, "--aspect", "4:3"], capture_output=True, text=True)
    if done.returncode == 0:
        slim(SOURCE / f"{name}.png")
    return name, done.returncode, (done.stdout + done.stderr).strip().splitlines()[-2:]


def main(args):
    names = [a for a in args if not a.startswith("--") and not a.endswith(".png")] or [*cast.CAST, MASCOT]
    if "--cut" not in args:
        hero_reference()
        with ThreadPoolExecutor(4) as pool:
            for name, code, tail in pool.map(ask, [n for n in names if n != HERO]):
                print(name, "asked", code, *tail)
    made = []
    for name in names:
        if (SOURCE / f"{name}.png").exists() or name == HERO:
            print(cut(name))
            made.append(name)
    if "--sheet" in args:
        board = Image.new("RGBA", (len(made) * 4 * FRAME[0], 4 * FRAME[1]), (144, 210, 150, 255))
        for i, name in enumerate(made):
            sheet = Image.open(OUT / f"{name}.png").convert("RGBA")
            for row in range(4):
                strip = sheet.crop((0, row * sheet.height // 4, sheet.width, (row + 1) * sheet.height // 4))
                board.alpha_composite(strip, (i * 4 * FRAME[0], (row + 1) * FRAME[1] - strip.height))
        board.resize((board.width * 4, board.height * 4), Image.NEAREST).convert("RGB").save(args[args.index("--sheet") + 1])


if __name__ == "__main__":
    main(sys.argv[1:])
