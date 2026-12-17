"""Dialogue portraits drawn by Gemini, into assets/portraits/<id>.png (GRID x GRID, transparent).

  .venv/bin/python engine/lillomon/tools/art/portraits.py [id...]   (no ids: all; from the repo root)
Billed per image; `--recut` cuts them again from tools/art/source/portraits/, with no new image:
each is cut to a GRID pixel grid and COLOURS colours. The first portrait (chica) is the style
reference of the others. Every
character is invented: none is drawn from a real person or an existing character.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image, ImageChops, ImageFilter

OUT = Path(__file__).resolve().parents[2] / "assets" / "portraits"
RAW = Path(tempfile.gettempdir()) / "lillomon-art"
## The portraits as drawn, kept out of the game, and the grid and colours they are cut to.
SOURCE = Path(__file__).resolve().parent / "source" / "portraits"
GRID = 55
## The portraits shown big, as drawn: the heroes' where the player picks one, Aunt Tere's in her
## introduction. A 55-pixel face blown up looks coarse there.
FINE = OUT / "fine"
BIG = {"chica", "chico", "tere"}
FINE_SIDE = 640
COLOURS = 32
STYLE = ("Anime style character portrait for a dialogue box in a 2D role-playing game: head and shoulders bust, "
  "facing the viewer slightly turned, clean confident line art, cel shading with two tones, bright saturated "
  "colours, large expressive anime eyes, simple readable shapes. A single character, centred, nothing else in "
  "the picture: no text, no frame, no background scenery. An original character: it must not resemble any "
  "character from an existing game, film or series. ")
PEOPLE = {
  "chica": "A cheerful 12-year-old girl from a Spanish town, long dark brown hair in a loose ponytail with a fringe, brown eyes, a yellow zip jacket over a white t-shirt, a small teal backpack strap, determined bright smile.",
  "chico": "A cheerful 12-year-old boy from a Spanish town, messy short brown hair, brown eyes, a teal hoodie with white drawstrings, a small red backpack strap, eager confident grin.",
  "rival": "A 13-year-old boy from a Spanish commuter town, the neighbourhood show-off: short dark curly hair shaved short at the sides, thick eyebrows, warm brown eyes, light brown skin, a zipped-up sports tracksuit jacket in deep purple with black sleeves and a plain white stripe on the shoulder, white earbuds hanging round his neck, chin up, arms crossed, cocky lopsided grin, competitive but likeable.",
  "luisin": "A big, broad-shouldered, stocky man of about thirty, the cool champion of a small-town creature league: short dark hair with a receding hairline, a full thick well-kept dark beard, strong dark eyebrows, warm brown eyes, light olive skin, a warm confident closed-mouth smile, a crisp white button-up shirt with an open collar and no logos except a small round gold league pin (a stylised bell) on the chest, a thick knitted plain solid cobalt blue champion's scarf with no stripes and no pattern, a short gold fringe at the tip of each end wrapped round his neck like a collar, its two ends hanging down in front over the white shirt, clearly visible, arms crossed, friendly, heroic and flattering.",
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
  "ciclista": "A sporty 15-year-old boy cyclist, short brown hair under a red cycling helmet, a royal blue cycling jersey with one yellow band across the chest, flushed cheeks, competitive eager grin.",
  "exploradora": "A curious 15-year-old girl explorer, tanned skin, long straight black hair under a sand-coloured bucket hat, a light green field waistcoat over a cream t-shirt, the strap of a leather backpack, bright inquisitive eyes and a small smile.",
  "corredor": "A tall lean runner of twenty-five, short blond hair under a red sweatband, a white running vest, flushed cheeks, breathing hard with an open friendly grin.",
  "revisor": "A railway ticket inspector of forty-five, short brown hair under a navy peaked cap with a small white badge, a navy uniform jacket with a red tie and a brass badge, a neat moustache, a stern look with a hint of a smile.",
  "aprendiz": "A 16-year-old apprentice boy of a cloth guild, short blond hair, a lilac shirt under a pale yellow weaver's apron, a golden scarf round his neck, earnest nervous smile.",
  "aprendiza": "A 16-year-old apprentice girl of a cloth guild, dark brown skin, a big round cloud of black curly hair, a lilac dress under a pale yellow weaver's apron, a golden scarf round her neck, confident playful smirk.",
  "piraguista": "A sporty 16-year-old girl kayaker, sun-tanned, short wet sandy-blonde hair pushed back under a white sun visor, a bright orange life vest over a navy long-sleeved swim top, a small whistle on a cord, zinc sun cream across her nose, bold challenging grin.",
  "chatarrero": "A big friendly scrap dealer of sixty, broad shoulders, tanned, a shaved bald head, a full short grey beard, bushy grey eyebrows, an olive-green boiler suit zipped to the chest with a bright orange high-visibility waistcoat over it, safety goggles pushed up on his forehead, thick tan leather gloves tucked in a chest pocket, a sly bargaining smile. No cap, no hat, no overalls with braces, no moustache on its own.",
  "remero": "A strong cheerful rower of twenty-two, sun-tanned, short dark brown hair wet and swept back, a white sweatband on his forehead, a sleeveless sky-blue rowing vest with one white band across the chest, a towel round his neck, broad shoulders, easy confident grin.",
  "hortelana": "A lively market gardener woman of sixty, sun-tanned with rosy cheeks, grey hair in a bun under a wide straw hat with a red ribbon, a flowered blue blouse under a dark green gardening apron, a bunch of leeks and carrots held against her shoulder, shrewd warm smile.",
  "soldadora": "A wiry woman welder of thirty, brown skin, dark hair in a short braid, a dark grey welding mask pushed up on top of her head, a soot smudge on one cheek, a brown leather apron over a mustard yellow work shirt with rolled sleeves, sharp focused eyes and a small confident smile.",
}
## People in green or teal, whose picture a green screen would eat.
MAGENTA = {"tere", "guardia", "pescador", "exploradora", "tendero_realsitio", "vet", "vet_realsitio", "abuelo", "chatarrero", "hortelana"}

def pixels(im):
    """`im` cut to GRID pixels a side and COLOURS colours, with a hard edge: the creatures' grain."""
    small = im.resize((GRID, GRID), Image.BOX)
    alpha = small.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    flat = small.convert("RGB").quantize(COLOURS, method=Image.MEDIANCUT, dither=Image.Dither.NONE, kmeans=2).convert("RGB")
    flat.putalpha(alpha)
    return flat


def enlarged(im, side=FINE_SIDE, grain=4):
    """`im` drawn at `side` pixels with its lines kept sharp: enlarged, sharpened hard, and held
    between the darkest and lightest colour around each pixel so no pale halo is left."""
    size = (im.width * grain, im.height * grain)
    big = im.convert("RGBa").resize(size, Image.BICUBIC).filter(ImageFilter.GaussianBlur(grain * 0.4))
    reach = grain * 2 + 1
    sharp = big.filter(ImageFilter.UnsharpMask(radius=grain * 1.5, percent=300, threshold=0))
    sharp = ImageChops.lighter(sharp, big.filter(ImageFilter.MinFilter(reach)))
    sharp = ImageChops.darker(sharp, big.filter(ImageFilter.MaxFilter(reach)))
    return sharp.convert("RGBA").resize((side, side), Image.LANCZOS)


def main(names):
    recut = "--recut" in names
    names = [n for n in names if n != "--recut"]
    RAW.mkdir(exist_ok=True)
    ref = SOURCE / "chica.png"
    for name in names or PEOPLE:
        raw = RAW / f"portrait_{name}.png"
        cmd = [sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(raw), STYLE + PEOPLE[name], "--transparent", "--key", "magenta" if name in MAGENTA else "green", "--aspect", "1:1"]
        if name != "chica" and ref.exists():
            cmd += ["--ref", str(ref)]
            cmd[5] += " Match the reference image's drawing style, line weight and shading exactly; the reference shows the style only, draw the character described."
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
        pixels(Image.open(source).convert("RGBA")).save(OUT / f"{name}.png")
        if name in BIG:
            FINE.mkdir(parents=True, exist_ok=True)
            enlarged(Image.open(source).convert("RGBA")).save(FINE / f"{name}.png")
        print("made", name)

if __name__ == "__main__":
    main(sys.argv[1:])
