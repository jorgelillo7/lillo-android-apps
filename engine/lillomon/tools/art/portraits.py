"""Dialogue portraits drawn by Gemini, into assets/portraits/<id>.png (square, transparent).

  .venv/bin/python engine/lillomon/tools/art/portraits.py [id...]   (no ids: all; from the repo root)
Billed per image; `--recut` makes them again from tools/art/source/portraits/, with no new
image: each is drawn smooth at SIDE pixels, or BIG_SIDE for those shown big. The first portrait
(chica) is the style reference of the others. Every character is invented: none is drawn from a
real person or an existing character.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image, ImageChops, ImageFilter

OUT = Path(__file__).resolve().parents[2] / "assets" / "portraits"
RAW = Path(tempfile.gettempdir()) / "lillomon-art"
## The portraits as drawn, kept out of the game.
SOURCE = Path(__file__).resolve().parent / "source" / "portraits"
## The dialogue box shows a face 220 units wide: this is two pixels a unit, a 1440-pixel phone's.
SIDE = 440
## The portraits shown big, as drawn: the heroes' where the player picks one, Aunt Tere's in her
## introduction.
BIG = {"chica", "chico", "tere"}
BIG_SIDE = 640
STYLE = ("Anime style character portrait for a dialogue box in a 2D role-playing game: head and shoulders bust, "
  "facing the viewer slightly turned, clean confident line art, cel shading with two tones, bright saturated "
  "colours, large expressive anime eyes, simple readable shapes. A single character, centred, nothing else in "
  "the picture: no text, no frame, no background scenery. An original character: it must not resemble any "
  "character from an existing game, film or series. ")
PEOPLE = {
  "chica": "A cheerful 12-year-old girl from a Spanish town, long dark brown hair in a loose ponytail with a fringe, brown eyes, a yellow zip jacket over a white t-shirt, a small teal backpack strap, determined bright smile.",
  "chico": "A cheerful 12-year-old boy from a Spanish town, messy short brown hair, brown eyes, a teal hoodie with white drawstrings, a small red backpack strap, eager confident grin.",
  "rival": "A 13-year-old boy from a Spanish commuter town, the neighbourhood show-off: short dark curly hair shaved short at the sides, thick eyebrows, warm brown eyes, light brown skin, a zipped-up sports tracksuit jacket in deep purple with black sleeves and a plain white stripe on the shoulder, white earbuds hanging round his neck, chin up, arms crossed, cocky lopsided grin, competitive but likeable.",
  "luisin": "A big, broad-shouldered, stocky man, the cool local champion of creature fights: short dark hair with a receding hairline, a full thick well-kept dark beard, strong dark eyebrows, warm brown eyes, light olive skin, a warm confident closed-mouth smile, a crisp white button-up shirt with an open collar and no logos except a small round gold league pin (a stylised bell) on the chest, a thick knitted plain solid cobalt blue champion's scarf with no stripes and no pattern, a short gold fringe at the tip of each end wrapped round his neck like a collar, its two ends hanging down in front over the white shirt, clearly visible, arms crossed, friendly, heroic and flattering.",
  "alberto": "A broad-shouldered adult man: very dark full hair combed back, the hairline barely high at the temples, a thick full dark beard with a moustache, dark eyebrows, brown eyes, fair to olive skin, a calm half smile, a black leather jacket with a few zips worn open over a pale grey hooded top with no logos and no letters.",
  "pablo": "A broad-shouldered adult man: short dark brown hair with the front lifted a little upwards, a short full dark beard with a moustache, brown eyes, fair skin, a wide friendly open smile, a plain red football shirt with a yellow collar and yellow cuffs, no crest, no badge, no brand and no letters.",
  "ruth": "An adult woman who works in a museum: long wavy dark brown hair falling loose over both shoulders, thin light-gold glasses with angular lenses, brown eyes, fair skin, a wide warm smile, a mustard-yellow coat with a turned-down collar and dark round buttons. No badge, no lettering, no brooch.",
  "archivero": "An adult man who works in an archive: short brown hair with the front brushed a little up and to one side, a full dark brown beard with a moustache, brown eyes, fair skin, a friendly open smile, a rust-brown knitted jumper with a round neck and a plain rib at the collar. No glasses, no badge, no lettering.",
  "tere": "A warm sturdy woman farmer in her sixties, grey hair in a short braid under a straw hat, sun-tanned face with laugh lines, green work overalls over a checked shirt, kind amused smile.",
  "hilaria": "A tall dignified woman in her fifties, master weaver and leader of a town's cloth guild: magenta-plum hair gathered in a high bun held by a wooden weaving shuttle, sharp calm eyes, a long deep purple robe with a golden sash and a golden silk scarf round her neck, a faint proud smile, the look of someone who has never lost a stitch.",
  "madre": "A kind woman of forty from a Spanish town, long chestnut hair worn loose over her shoulders, warm brown eyes, a soft pink cardigan over a white top, gentle reassuring smile, a mother seeing her child off.",
  "vet": "A friendly woman veterinarian of thirty, copper-red hair in a ponytail, round glasses, a white lab coat over a turquoise top, a small turquoise paw-print pin on the lapel, bright caring smile.",
  "vet_realsitio": "A calm tall woman veterinarian of thirty-five, dark brown skin, black hair in a neat high bun, a white lab coat over a turquoise top, a small turquoise paw-print pin on the lapel, serene confident smile.",
  "tendero": "A stout cheerful shopkeeper of fifty-five from a Spanish corner shop, bald on top with dark hair at the sides, a thick dark moustache, rosy cheeks, a light blue shirt under a cream apron, a pencil behind his ear, big welcoming grin.",
  "tendero_realsitio": "A tall thin shopkeeper of thirty from a Spanish greengrocer's, light brown skin, short black hair, rectangular glasses, a leaf-green shirt under a cream apron, polite attentive half smile.",
  "abuelo": "A slight grandfather of seventy-five from a Castilian town, bald under a dark flat beret, white hair at the temples, a bushy white moustache, deep laugh lines, an olive knitted waistcoat over a cream shirt, twinkling knowing eyes.",
  "guardia": "A tall municipal guard of forty, short dark brown hair under a dark green peaked cap with a small white badge, a moss-green uniform shirt with a yellow badge on the chest, firm but good-natured expression, one eyebrow slightly raised, the bust cut straight across at the chest like the reference, not in a rounded shape.",
  "pescador": "A big weathered angler of sixty-five, sun-tanned, grey stubble beard, a khaki bucket hat with a fishing fly hooked in it, an olive fishing waistcoat with pockets over a sand shirt, squinting contented smile.",
  "patinadora": "A lively 14-year-old skater girl, copper-red hair in a ponytail sticking out from under a sky-blue skate helmet, freckles, a bright yellow t-shirt, a sticking plaster on her cheek, fearless wide grin.",
  "viajero": "A tall commuter of thirty-five, dark brown skin, short black hair, a short trimmed beard, a brick-red jacket over a cream shirt, the strap of a dark green backpack on one shoulder, tired but friendly smile.",
  "ciclista": "A sporty boy cyclist of slight build, short brown hair under a red cycling helmet, a royal blue cycling jersey with one yellow band across the chest, flushed cheeks, competitive eager grin.",
  "exploradora": "A curious girl explorer of slight build, tanned skin, long straight black hair under a sand-coloured bucket hat, a light green field waistcoat over a cream t-shirt, the strap of a leather backpack, bright inquisitive eyes and a small smile.",
  "corredor": "A tall lean runner of twenty-five, short blond hair under a red sweatband, a white running vest, flushed cheeks, breathing hard with an open friendly grin.",
  "revisor": "A railway ticket inspector of forty-five, short brown hair under a navy peaked cap with a small white badge, a navy uniform jacket with a red tie and a brass badge, a neat moustache, a stern look with a hint of a smile.",
  "aprendiz": "A 16-year-old apprentice boy of a cloth guild, short blond hair, a lilac shirt under a pale yellow weaver's apron, a golden scarf round his neck, earnest nervous smile.",
  "aprendiza": "A 16-year-old apprentice girl of a cloth guild, dark brown skin, a big round cloud of black curly hair, a lilac dress under a pale yellow weaver's apron, a golden scarf round her neck, confident playful smirk.",
  "piraguista": "A sporty 16-year-old girl kayaker, sun-tanned, short wet sandy-blonde hair pushed back under a white sun visor, a bright orange life vest over a navy long-sleeved swim top, a small whistle on a cord, zinc sun cream across her nose, bold challenging grin.",
  "chatarrero": "A big friendly scrap dealer of sixty, broad shoulders, tanned, a shaved bald head, a full short grey beard, bushy grey eyebrows, an olive-green boiler suit zipped to the chest with a bright orange high-visibility waistcoat over it, safety goggles pushed up on his forehead, thick tan leather gloves tucked in a chest pocket, a sly bargaining smile. No cap, no hat, no overalls with braces, no moustache on its own.",
  "remero": "A strong cheerful rower of twenty-two, sun-tanned, short dark brown hair wet and swept back, a white sweatband on his forehead, a sleeveless sky-blue rowing vest with one white band across the chest, a towel round his neck, broad shoulders, easy confident grin.",
  "hortelana": "A lively market gardener woman of sixty, sun-tanned with rosy cheeks, grey hair in a bun under a wide straw hat with a red ribbon, a flowered blue blouse under a dark green gardening apron, a bunch of leeks and carrots held against her shoulder, shrewd warm smile.",
  "soldadora": "A wiry woman welder of thirty, brown skin, dark hair in a short braid, a dark grey welding mask pushed up on top of her head, a soot smudge on one cheek, a brown leather apron over a mustard yellow work shirt with rolled sleeves, sharp focused eyes and a small confident smile.",
  "maximo": "A fussy proud model maker of sixty who leads a town's trainers: short neat grey hair, a short trimmed grey beard, round wire glasses pushed up on his forehead, bushy grey eyebrows, a moss-green workshop coat with three pencils in the breast pocket over a cream shirt, holding up a tiny model of a lattice tower between finger and thumb and looking at it with a proud, slightly fussy smile.",
  "amaya": "A calm bookish slight character, light brown hair tied up in a short messy ponytail with a red bow and a small blue hair clip, a pink tartan shirt, a long green patchwork skirt down to her feet, brown boots, reading an open book held in both hands, a calm half smile. Pink and green are the colours that stand out.",
  "ruben": "A cocky cheerful slight character, light brown straight tousled hair with a long fringe, a plain red T-shirt with one small simple orange flame shape on the chest and no letters, light blue jeans, bright blue trainers, holding a half-finished build of plain coloured building bricks in one hand, a big grin. Red is the colour that stands out.",
  "bruno": "A deadpan short character, short brown curly hair, a light blue short-sleeved shirt with thin white vertical pinstripes (stripes only, never checks or tartan), beige trousers, dark trainers, both hands holding a small orange handheld game console with a dark screen in its middle, a cross pad on its left and two round buttons on its right, no logo, eyes down on its screen, concentrating. Drawn at the same fine pixel grain as the reference, small crisp pixels, a head of normal size for the body. Orange and light blue are the colours that stand out.",
  "emma": "A cheerful lively slight character of the same build as the others of the group, light brown to dark blond hair pulled up into one big round bun on top of her head with a black ribbon tied round it, festive face paint: a small wreath of green leaves with red and yellow dots painted round one eye and two little round Christmas baubles painted on the other cheek, small gold hoop earrings, a loose black long-sleeved top, loose black trousers with a thin gold belt, bright multicoloured trainers, doing a little dance step with one arm up while the other hand holds a plain phone with no logo out in front of her to film herself, a bright smile. Black with gold and bright trainers; the black clothes have a lighter grey edge so they read on a dark background.",
  "gabriel": "A very short character, much shorter than the others, a mop of light brown curls, a light blue button-up shirt a bit too big for him, beige trousers, dark shoes with a yellow stripe, proudly holding up a long plain wooden stick in one hand like a treasure, a delighted serious face. Light blue is the colour that stands out.",
  "fulgencio": "Fulgencio, the old beadle of a university, who has every key and turns off every light: a thin upright man in his late sixties, bald on top with a short fringe of white hair round the sides, bushy white eyebrows, a neat white moustache, small round gold-rimmed spectacles, a long deep brick-red porter's jacket with one row of plain round brass buttons and no badge, crest or emblem, a white shirt and a plain dark grey tie, charcoal grey trousers, polished black shoes, a big iron ring of old keys hanging from his belt at his hip, an old brass lantern carried low in one hand at his side, a dry stern look with the hint of a smile. Brick red and brass are the colours that stand out.",
  "casimiro": "Casimiro, the plasterer of a hill village who has plastered every white wall in sight, unhurried and dry-humoured: a broad, sturdy, sun-weathered man in his fifties with thick forearms, short dark hair greying at the temples under a dark brown flat cap, grey stubble on a square jaw, a plain cream short-sleeved work shirt, faded denim-blue work dungarees, both dusted and spattered with white plaster from cap to boots, tan leather work boots white with dust, a flat steel plastering trowel with a wooden handle held low in one hand, a calm unhurried half smile. Denim blue and plaster white are the colours that stand out. No text, no logo, no badge.",
  "amparo": "A retired air-traffic controller in her sixties who leads a town's trainers and still talks like the tower: a neat silver bob, a slim headset with a small microphone resting round her neck, a navy cardigan over a white blouse, a sky-blue neckerchief, a small paper-aeroplane brooch, grey trousers, sensible shoes, binoculars hanging on a strap, an upright calm commanding look with a half smile. Navy and sky blue are the colours that stand out.",
  "arturo": "a very short character, cheerful with a big grin, short brown hair, a red cape tied at the neck and hanging down his back over a navy blue sweatshirt with one plain five-point yellow star on the chest and nothing else on it, grey trousers, white trainers, a model boat built of plain red and white blocks with no logo and no text held up proudly in both hands, a big proud grin. Red, navy and yellow are the colours that stand out. The star is a plain five-point star with nothing inside it: no letter, no shield, no other emblem.",
  "adela": "a very short character, the smallest of the group, cheerful and sure of herself with a huge bright smile, fair skin, dark brown eyes, long wavy dark brown hair that falls past her shoulders, half of it held back at one side with a small gold hair clip. She wears a play princess dress of an everyday kind that covers her fully: a green dress with a plain round neck and long green sleeves down to the wrists, a wide gold sash tied round the waist, and a full skirt that reaches below the knees with a few tiny gold dots near its hem; cream tights and bright pink wellington rain boots. Green, gold and pink are the colours that stand out. No crown, no tiara, no wand, no wings, no necklace, no earrings, no letters, no logo.",
  "librada": "The keeper of a very old book in a small hill town, who runs a play tournament for children and lends them the pots: clearly a grown-up woman, a short sturdy grandmother with a kind, sharp, amused look and smile lines, white-grey hair in a neat low bun, small round gold reading glasses low on her nose, an oxblood-red knitted cardigan over a cream blouse buttoned to the neck, a mustard-yellow apron; she hugs a big old leather-bound book with a plain blank cover against her chest with one arm, and in the other hand holds up a small black iron frying pan beside her shoulder, as a judge would hold a gavel. Oxblood red and mustard are the colours that stand out. No text, no letters on the book, no logo, no badge, no jewellery.",
  "sereno": "Nicasio, the night watchman of a closed fairground by a lake: clearly a grown-up man, tall and thin, a stern tired face with a grey moustache, a dark peaked cap, a long dark navy coat buttoned down to his knees over dark trousers and black shoes, a ring of big iron keys at his belt, a lit torch in one hand. No badge, no lettering.",
  "reme": "Reme, who keeps the bird hide of a lagoon and asks everyone for silence: clearly a woman, a wiry woman in her sixties with a short grey bob under an olive bucket hat, small binoculars on a strap round her neck, a khaki field vest with many pockets over a cream shirt, dark green trousers tucked into green rubber boots, a small field notebook in one hand, calm sharp eyes and a half smile. Olive and khaki are the colours that stand out. No text, no logo, no badge.",
  "candela": "Candela, the baker of a farming town who has the first oven lit before dawn, cheerful and sturdy: clearly a woman, a sturdy cheerful baker of about fifty with a round rosy face and a wide smile, chestnut hair gathered under a white headscarf, the sleeves of a brick-red blouse rolled to the elbows, forearms dusted white with flour, a long white apron dusted with flour over brown trousers, brown shoes, a round golden loaf of bread held low against her hip in one hand, a broad warm smile. Brick red and flour white are the colours that stand out. No text, no logo, no badge.",
  "fermin": "The foreman of a town hall's works office, bossy and hearty: clearly a grown-up man, heavy and broad with a round belly, a ruddy cheerful face, short dark hair under a plain white site helmet with no logo, a dark grey suit with the jacket open over a white shirt and a red tie, black shoes, a big rolled-up pale blue paper plan tucked under one arm. No badge, no lettering, no logo.",
  "marga": "A strict registry clerk of a town hall: clearly a grown-up woman, thin and upright, brown hair in a tight bun, glasses with a thin gold chain hanging from them round her neck, a plum cardigan with black sleeve protectors over the forearms, a grey skirt, dark shoes, a small wooden rubber stamp with a round knob in each hand. The stamps are plain: no letters, no numbers. No badge, no lettering.",
  "elvira": "A brisk parks clerk of a town hall: clearly a grown-up woman, chestnut hair in a ponytail, a dark green quilted waistcoat over a cream shirt, khaki trousers, brown boots, a small green metal watering can in one hand and a clipboard with a blank sheet in the other. No badge, no lettering.",
  "presidente": "The senior clerk of a town hall, very formal and proud: clearly a grown-up man, small but very upright, neat white hair combed back and a thick white moustache, a dark charcoal three-piece suit with a waistcoat and a plum tie, a fountain pen clipped in the breast pocket, black shoes, a huge wooden rubber stamp as big as his head. The stamp is plain: no letters. No badge, no sash, no flag, no emblem, no coat of arms, no lettering.",
  "javi": "A cheerful sporty grown-up man: short black hair a little tousled, a thin moustache and a hint of stubble, a wide friendly smile, sunglasses pushed up on his head, a plain coral padel shirt, a soft pinkish orange, with teal sleeves and thin yellow piping, not a football kit: no crest, no star, no number, no stripes, no print; navy shorts, white trainers, a white wristband, a plain padel racket with no logo.",
  "diego": "A cheerful grown-up man who always has an idea: tall and slim, very short dark hair, a neat short goatee, the bright smile of somebody with an idea, a plain navy T-shirt with no print, cream shorts, white trainers with a small red detail and no logo, a light-blue sports watch, a blue folder with sheets of coloured bar charts sticking out under one arm. No lettering, no numbers.",
  "manu": "An easy-going grown-up man: chin-length brown hair with a fringe, a short brown beard, an easy smile, a short-sleeved open-collar shirt with a black and white speckled print, black shorts, pale trainers with no logo, a small black bag worn across the chest on a strap, a round brown mate gourd with a metal straw in one hand and a small closed notebook in the other. No lettering, no logo.",
}
## People drawn after their own fight figure, given as a second reference so that the two agree.
AFTER_FIGURE = {"gabriel", "bruno", "emma", "amaya", "ruben", "arturo", "adela"}
## People drawn only as a fight figure: their portrait is cut from it (--from-figure), with no new image.
FROM_FIGURE = {"amparo", "fulgencio", "casimiro", "candela", "reme", "paqui", "primo_ruben", "primo_fabio", "sereno",
               "fermin", "marga", "elvira", "presidente", "javi", "diego", "manu"}
## How much of a figure's height its bust takes, where the half most figures need is wrong.
BUST = {"gabriel": 0.56, "fulgencio": 0.6, "arturo": 0.5, "primo_ruben": 0.64, "fermin": 0.6, "presidente": 0.62}
## name -> where the bust is centred, as a share of the figure's width, when something held above the head
## pulls the head's box off centre.
MIDDLE = {"sereno": 0.5}
## People in green or teal, whose picture a green screen would eat.
MAGENTA = {"elvira", "tere", "guardia", "pescador", "exploradora", "tendero_realsitio", "vet", "vet_realsitio", "abuelo", "chatarrero", "hortelana", "maximo", "bruno", "amaya", "gabriel", "amparo", "fulgencio", "casimiro", "reme", "adela"}

def enlarged(im, side, grain=4):
    """`im` drawn at `side` pixels with its lines kept sharp: enlarged, sharpened hard, and held
    between the darkest and lightest colour around each pixel so no pale halo is left."""
    size = (im.width * grain, im.height * grain)
    big = im.convert("RGBa").resize(size, Image.BICUBIC).filter(ImageFilter.GaussianBlur(grain * 0.4))
    reach = grain * 2 + 1
    sharp = big.filter(ImageFilter.UnsharpMask(radius=grain * 1.5, percent=300, threshold=0))
    sharp = ImageChops.lighter(sharp, big.filter(ImageFilter.MinFilter(reach)))
    sharp = ImageChops.darker(sharp, big.filter(ImageFilter.MaxFilter(reach)))
    return sharp.convert("RGBA").resize((side, side), Image.LANCZOS)


def from_figure(name):
    """Writes source/portraits/<name>.png from the fight figure's drawing: the head and shoulders, cut
    square across the shoulders and set on the bottom edge, as the drawn portraits are."""
    im = Image.open(SOURCE.parent / "trainers" / f"{name}.png").convert("RGBA")
    im.putalpha(im.getchannel("A").point(lambda a: 255 if a > 127 else 0))
    im = im.crop(im.getbbox())
    # The bust: the head and the shoulders below it, centred on the head, with room above it.
    head = im.crop((0, 0, im.width, round(im.height * 0.22))).getbbox() or (0, 0, im.width, 1)
    middle = round(im.width * MIDDLE[name]) if name in MIDDLE else (head[0] + head[2]) // 2
    tall = round(im.height * BUST.get(name, 0.5))
    side = round(tall * 1.12)
    bust = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    bust.alpha_composite(im.crop((middle - side // 2, 0, middle - side // 2 + side, tall)), (0, side - tall))
    SOURCE.mkdir(parents=True, exist_ok=True)
    bust.resize((256, 256), Image.LANCZOS).save(SOURCE / f"{name}.png")


def main(names):
    recut = "--recut" in names
    if "--from-figure" in names:
        # No image is drawn: each portrait is cut from its fight figure.
        names = [n for n in names if n != "--from-figure"] or sorted(FROM_FIGURE)
        OUT.mkdir(parents=True, exist_ok=True)
        for name in names:
            from_figure(name)
            enlarged(Image.open(SOURCE / f"{name}.png").convert("RGBA"), SIDE).save(OUT / f"{name}.png", optimize=True)
            print("made", name)
        return
    names = [n for n in names if n != "--recut"]
    RAW.mkdir(exist_ok=True)
    ref = SOURCE / "chica.png"
    for name in names or [n for n in PEOPLE if n not in FROM_FIGURE]:
        raw = RAW / f"portrait_{name}.png"
        cmd = [sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(raw), STYLE + PEOPLE[name], "--transparent", "--key", "magenta" if name in MAGENTA else "green", "--aspect", "1:1"]
        if name != "chica" and ref.exists():
            cmd += ["--ref", str(ref)]
            cmd[5] += " Match the reference image's drawing style, line weight and shading exactly; the reference shows the style only, draw the character described."
            if name in AFTER_FIGURE:
                cmd += ["--ref", str(SOURCE.parent / "trainers" / f"{name}.png")]
                cmd[5] += " The second reference image is this same character as a small pixel-art figure: keep its hair, clothes, colours and what it holds, drawn in the first reference's smooth style."
        source = SOURCE / f"{name}.png"
        if not (recut and source.exists()):
            subprocess.run(cmd, check=True)
            im = Image.open(raw).convert("RGBA")
            im = im.crop(im.getbbox())
            side = max(im.size)
            sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
            sq.paste(im, ((side - im.width) // 2, side - im.height))
            SOURCE.mkdir(parents=True, exist_ok=True)
            sq.resize((256, 256), Image.LANCZOS).save(source)
        OUT.mkdir(parents=True, exist_ok=True)
        enlarged(Image.open(source).convert("RGBA"), BIG_SIDE if name in BIG else SIDE).save(OUT / f"{name}.png", optimize=True)
        print("made", name)

if __name__ == "__main__":
    main(sys.argv[1:])
