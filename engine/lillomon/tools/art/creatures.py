"""Creature sprites drawn by Gemini and snapped to a real 64x64 pixel grid, into assets/creatures/.

  .venv/bin/python engine/lillomon/tools/art/creatures.py [name...]   (no names: all; from the repo root)
Billed per image. The mascot (REFERENCE) is the style reference of the others.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "creatures"
RAW = Path(tempfile.gettempdir()) / "lillomon-art"
STYLE = ("Pixel art sprite of an original creature for a 16-bit handheld monster-collecting RPG, battle front "
  "view, three-quarter pose facing left-front, whole body in frame and centred with empty margin around it. "
  "Chunky readable silhouette, large head, big expressive eyes with one white highlight, dark one-pixel outline "
  "in a deep navy (not black), flat colours with two shading steps, light from the upper left, a limited "
  "palette of about 12 colours, crisp square pixels on a 64 by 64 grid, no anti-aliasing, no gradients, no "
  "text, no ground shadow, no background scenery, a single creature. An original design: it must not resemble "
  "any character from an existing game, film or series. ")
CUTE = ("A simplified cartoon mascot creature, not a realistic animal: a few big simple rounded shapes, head and "
  "body soft and round, short stubby limbs, large glossy eyes set wide apart, no drawn fur or feather detail, "
  "smooth flat areas of colour. Friendly and charming with a hint of mischief, a toy you would want to hold. ")
BABY = "First stage: tiny, round and clumsy. "
MIDDLE = "Middle stage of the same family: bigger and cockier than a baby, still a rounded simple cartoon. "
FINAL = "Final stage of the same family: big and impressive, broad and strong, still a simplified rounded cartoon with a friendly face. "
LOW = "Unlike the round creatures, this family is long and low to the ground and walks on four legs: it never stands upright. "
## The mascot is the style reference of the others.
REFERENCE = "parlotin"
CREATURES = {
  "parlotin": ("A little parakeet creature shaped like a round green pear with a big head, bright leaf-green with a pale grey face mask and belly, two large round dark eyes with a big white highlight, a tiny bright saturated orange beak open in a cheerful chatter, one single long curled feather on top of its head like a question mark, tiny stubby wings, two small orange feet, and a long tail that ends in a leaf shape and curls upward behind it. It tilts its head as if listening to gossip. No blue anywhere on the creature. Plant element.", "blue"),
  "ciguin":   (BABY + "A baby stork chick that is a round white ball of fluff, an oversized bright orange-red beak, two long thin red legs it has not grown into, a tuft of three feathers on its head, tiny black-tipped wings held out for balance, curious look. Wind element.", "green"),
  "cigona":   (MIDDLE + "A plump young white stork balancing on one leg, long bright red beak, black wing tips, a scarf of twigs round its neck blowing in the wind, proud chest puffed out. Wind element.", "green"),
  "campanaria": (FINAL + "A large round-bodied white stork with broad black-edged wings half open, a bronze church bell hanging from its neck on a rope, clearly a bell with a clapper, a small nest of twigs on its back, long red beak, calm kind look. Wind element.", "green"),
  "cangrillo": (BABY + LOW + "A baby river crayfish crouched on the ground on four short walking legs, its body horizontal, big in the frame: a big round head with two very large glossy round dark eyes on short stalks and a wide happy open smile, a smooth bright olive-green shell with lime highlights, two chubby mitten pincers stretched forward with bright amber-orange tips, a short segmented tail held up behind it ending in a small fan edged in amber-orange, two long thin whiskers swept back, a single big bright sky-blue droplet of water balanced on its head. Cheerful and bright, not drab or grumpy. The shell is olive-green: no red, no orange body, no cream belly, no belly bands. River element.", "magenta"),
  "pinzarro": (MIDDLE + LOW + "A sturdy river crayfish crouched low on four short walking legs, seen from the side and a little from the front, with one clear simple silhouette: a long horizontal bright olive-green armoured body in three big smooth segments, a broad segmented fan tail raised behind it like a flag, one pincer much bigger than the other held forward on the ground like a shield, both pincers tipped in bright amber-orange, the small pincer tucked beside it, eyes on short stalks, two long whiskers swept back, a green reed stuck behind its head like a feather in a cap, a big round head with two very large glossy round dark eyes and a cocky grin, lime highlights on the shell. Bright and cheerful like the baby of its family, not drab. The shell is olive-green: no red, no orange body, no cream belly, no belly bands. River element.", "magenta"),
  "acequion": (FINAL + LOW + "A big, wide, imposing river crayfish that fills the frame, crouched low on four thick walking legs, with one clear simple silhouette: a long heavy bright olive-green armoured body in big smooth segments with lime highlights, two huge rounded pincers planted forward on the ground with bright amber-orange tips, a broad segmented fan tail raised behind it edged in amber-orange, a clear wooden waterwheel standing upright on the middle of its back with a stream of bright sky-blue water pouring from it, long whiskers, two large glossy eyes on stalks and a steady kind smile. Drawn with a few big flat shapes like the baby of its family: large flat areas of one colour, two shading steps, no speckles, no dithering, no texture, no moss. Bright clean colours, not muddy. The shell is olive-green: no red, no orange body, no cream belly, no belly bands. River element.", "magenta"),
  "chivasco": (BABY + "A baby goat kid with a big round head, warm tan coat and cream muzzle, a dark navy outline all round, two tiny horn buds that are bright glowing orange embers with a yellow core, a short stubby goat tail held up, with no fire on it, playful hopping pose. The only fire is in the horn buds. Fire element.", "blue"),
  "cabrasa":  (MIDDLE + "A young goat with a charcoal-grey coat and cream legs, short curved horns glowing orange like hot coals at the tips, a small beard that is a flame, hooves leaving two sparks, bold grin. Fire element.", "blue"),
  "hornazo":  (FINAL + "A broad round billy goat built like a brick kiln, a dark navy outline all round it: body of warm red brick, big spiralling horns white-hot at the tips, a fire glowing inside its chest through a small arched kiln door, a puff of smoke from its back. Fire element.", "blue"),
  "cardillo": (BABY + "A baby common hedgehog curled into a round ball on four tiny feet: warm chestnut-brown fur on its face, ears and paws with a lighter tan muzzle and a black button nose, its whole back a cap of short stiff grey-blue spines with silvery tips, like the prickles of a thistle, pointing up and back. Nothing grows on its head or back: no flower, no bud, no leaves, no grass. Shy smile. The face is brown, never cream or white, and the back is grey-blue, never green. Plant element.", "green"),
  "erizal": (MIDDLE + "A round common hedgehog walking on four short legs: warm chestnut-brown fur on its face, ears, belly and paws with a lighter tan muzzle and a black nose, its back a thick coat of long stiff grey-blue spines with silvery tips, and from the middle of its back one big thistle head on a short thorny stalk: a globe of thin spiky bright purple bristles above a spiny grey-green cup. Cheeky look. The face is brown, never cream or white, and the back is grey-blue and spiny, never a green lawn. Plant element.", "green"),
  "cardonal": (FINAL + "A big broad common hedgehog standing firmly on four sturdy legs, never upright: warm chestnut-brown fur on its face, ears, chest and legs with a tan muzzle and a black nose, a great mane of long stiff grey-blue spines with silvery tips swept back over its whole back, and three large thistle heads rising from it on thorny stalks, each a globe of thin spiky bright purple bristles above a spiny grey-green cup, one small bee beside them. Proud friendly smile. Few big shapes. The face is brown, never cream or white, and the back is grey-blue and spiny, never green. Plant element.", "green"),
  "pregonal": ("The grown form of the reference parakeet for an early riser, same family and same pear shape but bigger and prouder: bright leaf-green body with a pale grey face mask and belly, a tall crest of feathers fanned out like the rays of a rising sun in warm yellow and orange, chest puffed out and beak wide open as if calling out the morning news, small wings spread, a long tail ending in a golden leaf, bright orange beak and feet. No blue anywhere on the creature. Light element.", "blue"),
  "siestal":  ("The grown form of the reference parakeet for one that loves naps, same family but big, round and heavy like a cushion: bright leaf-green body with a pale grey face mask and belly, eyes half closed in a contented doze, a broad leaf held over its head like a sunshade, a curled head feather drooping, stubby wings folded on its belly, a thick leafy tail wrapped round itself like a blanket, bright orange beak and feet. No blue anywhere on the creature. Plant element.", "blue"),
  "verbenal": ("The grown form of the reference parakeet for a night owl, same family and same pear shape but taller and livelier: bright leaf-green body with a pale grey face mask and belly, wide awake sparkling eyes, a head feather that zigzags like a little lightning bolt, a long tail carrying a string of four glowing round party bulbs in yellow, red and orange, one wing raised as if dancing, bright orange beak and feet. No blue anywhere on the creature. Electric element.", "blue"),
  "madejo": ("A chubby round silkworm caterpillar sitting inside a ball of pale golden thread like a nest, leaf-green segmented body with a cream belly, a big round head with two tiny feelers, one loose thread held in its mouth like a lasso, a small green mulberry leaf stuck on top of the ball, pleased cheeky look. Plant element.", "blue"),
  "sedalia": (FINAL + "The grown form of a silkworm: a plump round silk moth with a fluffy cream body, a small leaf-green face with two big feathery feelers, four broad rounded wings of pale gold silk with one green leaf-shaped mark on each, a loose thread trailing from its feet like a ribbon, calm proud look. Plant and wind elements.", "blue"),
  "liebarro": ("A round little hare made of smooth wet brown mud with a dark navy outline all round it, two long floppy ears that droop and end in a drip, a pale clay belly, big round back feet, a small twig stuck behind one ear like a pencil, bright curious eyes. Mud element.", "green"),
  "barrizal": (FINAL + "The grown form of a mud hare: a big sturdy hare made of smooth brown mud with a dark navy outline all round it, very long ears swept back that end in drips, a pale clay belly and chest, huge strong back feet caked in dry cracked earth, a tuft of green reeds growing on its back, a twig behind one ear, confident grin. Mud element.", "green"),
  "chispin": ("A sparrow creature that is a round fluffy ball, a dark charcoal-grey head, back and wings, a bright crimson-red bib on its chest and throat only, a cream lower belly, feathers puffed up by static, a crest of three short feathers and a short fan tail each tipped with a big bright lemon-yellow zigzag spark, a bold yellow lightning-bolt mark across the red bib, two large glossy round dark eyes with a big white highlight, a short black beak, cheeky grin. The head is dark grey, never red or orange; the red is only the bib. The yellow bolts are pure lemon yellow zigzags: no orange, no flames, no fire shapes anywhere. Electric element.", "green"),
  "lagarroca": (BABY + LOW + "A baby wall lizard lying flat on its belly to sunbathe: a long slim body close to the ground, four short legs splayed out to the sides with stubby toes, a long tapering tail as long as its body curving round to one side, a big round head with half-closed happy eyes, warm sandy tan skin with a line of darker brown speckles down each flank. Along its spine lies one single row of four small flat dark grey slate tiles, loose and slightly askew like roof tiles about to slide, each one separate with sandy skin showing between and all round them. A lizard, not a tortoise: no dome, no shell, bare skin on its sides and legs. Stone element.", "green"),
  "lagarrisco": (MIDDLE + LOW + "A sturdy wall lizard on all four legs doing a push-up, chest lifted and head raised with a cheeky grin: a long body, warm sandy tan skin with darker brown speckles down each flank, a long tapering tail held out behind it as long as its body. Along its spine from neck to tail runs one single row of six flat dark grey slate tiles overlapping like roof tiles, each separate, and three small slates stand upright along its head like a crest. Sandy skin shows on its sides, legs and tail. A lizard, not a tortoise: no dome, no shell, and it never stands on its hind legs. Stone element.", "green"),
  "murallon": (FINAL + LOW + "A big, heavy wall lizard that fills the frame, sprawled low on four short thick legs splayed out to the sides with its belly almost on the ground, a wide flat head held low with a strong jaw and a calm kind smile, warm sandy tan skin with darker brown speckles down its flanks, a very long thick tapering tail curving round on the ground behind it, ringed with three bands of flat grey stones. Its back is covered by flat dark grey slate tiles lying down and overlapping like the tiles of a roof, all lying flat on the back, none standing up: no plates, no spikes, no crest. One tiny black swift bird perched on its head. Much bigger and heavier than a small lizard, but clearly a lizard: low and long, not tall. A lizard, not a tortoise, not a dinosaur and not a stegosaurus: no dome, no shell, no upright plates, and it never stands on its hind legs. Stone element.", "green"),
  "chisparron": (MIDDLE + "A plump sparrow perched with its chest out, a dark charcoal-grey head, back and wings, a big bright crimson-red bib on its chest and throat, a cream lower belly, feathers puffed by static, a crest of feathers shaped like a small jagged crown tipped in bright lemon yellow, a bold yellow lightning-bolt mark across the red bib, a forked tail with lemon-yellow zigzag sparks at both tips, two large glossy round dark eyes with a big white highlight, cocky look. The head is dark grey, never red or orange; the red is only the bib. The yellow bolts are pure lemon yellow zigzags: no orange, no flames, no fire shapes anywhere. Electric element.", "green"),
  "relampardal": (FINAL + "A big, very round and heavy sparrow sitting upright with its wings folded, not flying and with no wings spread: a dark charcoal-grey head, back and wings, a broad bright crimson-red bib across its chest and throat, a cream lower belly, its neck and shoulders wrapped in a thick pale grey storm cloud like a fluffy scarf. Three large bright lemon-yellow lightning bolts hang down from the cloud across its red bib and cream belly, clearly visible. A short tail shaped like one bright yellow zigzag lightning bolt. No crest on its head. Two large round wide-open eyes with bright yellow irises and a white highlight, a confident friendly grin, stubby dark feet. The yellow is vivid and stands out against the grey cloud. The head is dark grey, never red or orange; the red is only the bib. The yellow bolts are pure lemon yellow zigzags: no orange, no flames, no fire shapes anywhere. Electric element.", "green"),
  "lucerna":  ("A round firefly beetle with a dark navy outline all round it, dark teal shell, a big round belly that is a warm glowing yellow lantern, two short feelers ending in small lights, two tiny clear wings, gentle sleepy smile. Light element.", "blue"),
  "farolera": (FINAL + "The grown form of a firefly beetle: a tall round beetle with a dark navy outline all round it, a dark teal shell shaped like an old street lamp with a little pointed cap on top, a big belly that is a glowing warm orange-yellow lantern with a small flame shape inside, two long feelers ending in bright lights, four clear wings, kind watchful smile. Light and fire elements.", "blue"),
  "nocturcio": ("A round little bat standing upright with its wings wrapped round it like a dark violet cape with a collar, two large pointed ears, big round amber eyes, one tiny fang showing in a shy smile, a wisp of grey mist round its feet. Shadow element.", "green"),
  "trasnochon": (FINAL + "The grown form of a small bat: a large bat standing upright with broad dark violet wings held open like a long cape with a high collar, big pointed ears with pale tufts, large round amber eyes with heavy sleepy lids, two small fangs in a lazy grin, a swirl of grey night mist and three tiny stars round its feet. Shadow and wind elements.", "green"),
  "latacol":  ("A round snail whose shell is a dented old tin can lying on its side, silver-grey metal with a strip of red paint and a ring pull on top, soft pale grey body with a wide smile, two eye stalks with big round eyes, slow stubborn look. Plain can, no text, no logo. Metal element.", "green"),
  "bidoncol": (FINAL + "The grown form of a tin-can snail: a big heavy snail whose shell is a dented steel oil drum standing upright, grey metal with two ridges, a band of red paint and patches of orange rust, a round lid on top with a small chimney pipe, a broad pale grey body with a wide stubborn smile, two thick eye stalks with big round eyes, three small stones stuck to its side. Plain drum, no text, no logo. Metal and rock elements.", "green"),
  "barbillo": (BABY + "A baby river fish drawn as a toy: a smooth round ball of a body in bright olive-gold with a clean pale yellow belly, smooth flat colour with no scale texture at all, two very large glossy round dark eyes with a big white highlight set wide apart, a small happy open smile, two short soft whiskers at each corner of the mouth like a tiny moustache, two stubby front fins it stands on like little feet, a small rounded tail fin held up, one bright red bottle cap worn on its head like a beret. Plain cap, no text, no logo. Cheerful, not grumpy. River water element.", "magenta"),
  "barbazo":  (FINAL + "The grown form of a little round river fish, drawn as a toy: a big, short and squat barrel-shaped fish, almost as wide as it is tall, standing upright on a fan-shaped tail fin that is fully visible at the bottom with empty margin under it, nothing cut off by the frame, bright olive-gold back and a clean pale yellow belly, smooth flat colour with no scale texture at all, two large glossy round dark eyes with a big white highlight, a wide friendly confident smile, two long neat whiskers curling down at each side like a grand moustache, two strong rounded front fins on its hips, a plain black rubber ring worn round its middle like a swimming float, a shiny silver saucepan worn upside down on its head as a helmet with its handle pointing back. Few big simple shapes, clean outlines, nothing murky. Plain objects, no text, no logo. River water and metal elements.", "magenta"),
  "chatarraca": ("A round plump magpie that hoards scrap: glossy black head, back and long straight tail with a teal-blue sheen on the wings, clean white belly and shoulder patches, a short black beak holding one bent silver spoon, a necklace of three rusty nuts on a wire round its neck, a small steel cog stuck in its head feathers like a comb, bright greedy sparkling eyes. Metal and wind elements.", "magenta"),
  "muellin":  ("A small round marsh frog that lives in a rusty coiled bed spring and bounces on it: mud-brown back with an orange-ochre belly, wide mouth in a silly grin, big round eyes on top of its head, short front legs gripping the top ring of the spring, its body sitting in the spring so that three orange-rust coils show below it like a skirt and no hind legs show, one green duckweed leaf stuck on its head. Mud and metal elements.", "magenta"),
  "castasca": ("A roasted chestnut creature drawn as a toy: a smooth round glossy chestnut-brown body with a pale tan cap on top like a little beret, one long split down its front glowing bright orange and yellow like an ember inside, two very large glossy round dark eyes with a big white highlight set wide apart above a tiny happy smile, rosy warm cheeks, two tiny stubby feet, two tiny arms, sitting in the lower half of an open green spiky chestnut husk like a nest, one small wisp of pale steam rising from its cap. No flame on any tail, no tail at all. Fire element.", "magenta"),
}

def snap(src: Path, dst: Path, grid=64, colours=24, scale=6):
    """Crop to the subject, fit it on a grid x grid canvas, cut the palette, save 1x and a big preview."""
    im = Image.open(src).convert("RGBA")
    box = im.getbbox() or (0, 0, *im.size)
    im = im.crop(box)
    side = max(im.size)
    sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    sq.paste(im, ((side - im.width) // 2, side - im.height))
    small = sq.resize((grid - 4, grid - 4), Image.LANCZOS)
    alpha = small.getchannel("A").point(lambda a: 255 if a > 110 else 0)
    rgb = small.convert("RGB").quantize(colours, method=Image.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    out = Image.new("RGBA", (grid, grid), (0, 0, 0, 0))
    cut = Image.merge("RGBA", (*rgb.split(), alpha))
    out.paste(cut, (2, 4))
    out.save(dst)

def key_blue(path: Path):
    """Turns a flat pure-blue background into alpha, flood-filled from the corners so blue inside the subject stays."""
    from PIL import ImageDraw
    im = Image.open(path).convert("RGBA")
    px = im.load()
    def is_bg(p): return p[2] > 150 and p[0] < 110 and p[1] < 130
    mask = Image.new("L", im.size, 0)
    mp = mask.load()
    stack = [(0, 0), (im.width - 1, 0), (0, im.height - 1), (im.width - 1, im.height - 1)]
    while stack:
        x, y = stack.pop()
        if 0 <= x < im.width and 0 <= y < im.height and not mp[x, y] and is_bg(px[x, y]):
            mp[x, y] = 255
            stack += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    for y in range(im.height):
        for x in range(im.width):
            if mp[x, y]:
                px[x, y] = (0, 0, 0, 0)
    im.save(path)

def main(names):
    RAW.mkdir(exist_ok=True)
    ref = RAW / f"raw_{REFERENCE}.png"
    if not ref.exists() and (OUT / f"{REFERENCE}.png").exists():
        # The finished mascot, enlarged on white, stands in for its lost raw picture.
        done = Image.open(OUT / f"{REFERENCE}.png").convert("RGBA").resize((768, 768), Image.NEAREST)
        sheet = Image.new("RGB", done.size, "white")
        sheet.paste(done, (0, 0), done)
        sheet.save(ref)
    for name in names or CREATURES:
        text, key = CREATURES[name]
        raw = RAW / f"raw_{name}.png"
        if key == "blue":
            cmd = [sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(raw), STYLE + CUTE + text + " The background is one flat solid pure blue (#0000FF), edge to edge, nothing else on it.", "--aspect", "1:1"]
        else:
            cmd = [sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(raw), STYLE + CUTE + text, "--transparent", "--key", key, "--aspect", "1:1"]
        if name != REFERENCE and ref.exists():
            cmd += ["--ref", str(ref)]
            cmd[5] += " Match the reference image's pixel size, outline colour, shading, roundness and palette handling exactly; the reference shows the style only, draw the creature described."
        subprocess.run(cmd, check=True)
        if key == "blue":
            key_blue(raw)
        snap(raw, OUT / f"{name}.png")
        print("made", name)

if __name__ == "__main__":
    main(sys.argv[1:])
