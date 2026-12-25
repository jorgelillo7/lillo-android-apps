"""Each creature's fighting poses (winding up, striking, hit), drawn by Gemini from its own picture
and cut into assets/creatures/poses/<name>.png: three cells in a row, feet centred on the bottom edge.

  .venv/bin/python engine/lillomon/tools/art/poses.py [--cut] [name...]   (no names: all; from the repo root)
One billed image per creature: a sheet of four frames, kept as drawn in tools/art/source/sheets/.
A creature whose sheet is already there is not drawn again; --cut draws nothing. The first frame of
a sheet is the creature at rest: it sets the scale, so a pose is as big as the picture it replaces.
Figures that touch are cut apart where least of them crosses.
"""
import subprocess, sys
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from creatures import CREATURES
import plumage

ROOT = Path(__file__).resolve().parents[2]
PICTURES = ROOT / "assets" / "creatures"
OUT = PICTURES / "poses"
SHEETS = Path(__file__).parent / "source" / "sheets"
PROMPT = ("Pixel art sprite sheet of the same creature as in the reference image, the very same character in every "
  "frame: same colours, proportions, markings, pixel size and dark navy one-pixel outline, flat colours with two "
  "shading steps, crisp square pixels, no anti-aliasing, zero glow, zero drop shadow, no ground, no text, no frame "
  "borders. Only the creature: no sparks, no stars, no motion lines, no dust, no sweat drops, no effect marks of "
  "any kind. Four frames in one row, evenly spaced with a wide empty gap between them, each the same size, left to "
  "right: standing at rest exactly as in the reference; winding up to attack, leaning back; attacking, lunging "
  "forward to the left with its mouth open; recoiling after being hit, flinching back to the right with its eyes "
  "squeezed shut.")
## What the model gets wrong about one creature's poses, said to it.
NOTES = {
  "lagarroca": " The creature, the same in all four frames: A baby wall lizard of warm stone grey with a brick-red throat and a brick-red band along each flank, whose tail ends in one big red brick, joined to the tail with no gap. The brick is part of its body and is there in all four frames, as big as its head: it swings the brick forward on its tail when it attacks. In every frame it keeps the round cartoon head, the two big round glossy dark eyes and the soft face of the reference, never a realistic reptile's head, and it stays on four legs: it never stands or sits up on its hind legs, not even when hit.",
  "lagarrisco": " The creature, the same in all four frames: A young wall lizard of warm stone grey with a brick-red throat and flank bands, whose tail stands up like a mast with a stack of three red bricks at its top, there in all four frames and never fewer than three. In every frame it keeps the round cartoon head, the two big round glossy dark eyes and the soft face of the reference, never a realistic reptile's head, and it stays on four legs: it never stands or sits up on its hind legs, not even when hit.",
  "murallon": " The creature, the same in all four frames: A big wall lizard of warm stone grey with a brick-red throat and flank bands, whose tail is a red brick wall: behind its hips the wall stands up taller than its back with a stepped top like a staircase of bricks, then curves round on the ground to the front. The wall is the same size and the same stepped shape in all four frames: it is a wall of bricks standing on the ground behind it, never a fin, a sail or a crest on its back. In every frame it keeps the round cartoon head, the two big round glossy dark eyes and the soft face of the reference, never a realistic reptile's head, and it stays on four legs: it never stands or sits up on its hind legs, not even when hit.",
  "chisparron": " The creature, the same in all four frames: A teenage sparrow with a chestnut cap, charcoal wings and a cream belly, wearing a lemon-yellow neckerchief cut in the shape of a lightning bolt: in all four frames its two ends stick out sideways as sharp points and the part hanging down its chest is one big zigzag bolt, never a plain triangle.",
  "almendrin": " The creature, the same in all four frames: An almond in its pale, pitted shell, standing on two tiny feet, with two green leaves on top like untidy hair and a sulky look.",
  "garrapinon": " The creature, the same in all four frames: The shell cracked open and coated in lumpy dark-amber caramel that shines, with strands of it pulled out as two short arms; a wisp of steam; a pleased grin.",
  "legionin": " The creature, the same in all four frames: A small round beetle with a terracotta-red shell and a short brush of stiff bristles front to back on its head, like a helmet's crest. It stands very straight.",
  "centuron": " The creature, the same in all four frames: The beetle upright on its hind legs, crest now turned side to side, one wing case held in front like a curved shield with an earth-brown rim. A stern brow.",
  "pretorion": " The creature, the same in all four frames: A massive beetle in bronze-edged plates the colour of fired clay, a tall red-brown crest, both wing cases open and held forward as two tall rectangular shields. No weapon.",
  "birretin": " The creature, the same in all four frames: A round black academic cap with a fringe of pale blue threads all round its rim, floating like a small jellyfish; two shy eyes under the brim.",
  "raposin": " The creature, the same in all four frames: A fox cub with a tawny coat dusted white as if it had rolled in flour, big ears, a short tail whose tip is one clear crystal shard. It leaves white paw prints.",
  "raposal": " The creature, the same in all four frames: A lean grown fox, the coat plaster white with tawny showing at the joints like cracks in a wall, dark legs and a dark mask, the tail a fan of translucent crystal blades.",
  "yesin": " The creature, the same in all four frames: A rounded lump of chalk-white gypsum, like a pebble with two sleepy eyes; it leaves a white streak where it drags itself. No arms.",
  "cristalejo": " The creature, the same in all four frames: The lump now carries flat honey-clear crystal plates on its back, like panes of glass set on edge; light bounces off them in small squares.",
  "rosayeso": " The creature, the same in all four frames: A \"desert rose\": a low rosette of curved sand-coloured crystal blades arranged like petals round a small calm face. It sits rather than stands.",
  "miliarin": " The creature, the same in all four frames: A short stone milestone, a weathered cylinder with a cap of moss and worn strokes that are not numbers; two small eyes in a crack. It hops. No numbers, no letters.",
  "retrasin": " The creature, the same in all four frames: A small round platform clock on two short legs, cream face with dots for hours, the two hands drooping to twenty-five to five like a sad moustache, sleepy eyes above them. No numbers on the face.",
  "adelanton": " The creature, the same in all four frames: A sleek clock with a bright yellow rim, hands swept forward to five to, a seconds hand like a small bolt of lightning, long legs caught in mid-stride. No numbers on the face.",
  "paradon": " The creature, the same in all four frames: A fat square clock half sunk in a block of concrete, both hands on twelve, a cobweb in one corner, heavy eyelids. No numbers on the face.",
  "retrason": " The creature, the same in all four frames: A tall thin two-faced clock on a post, dark blue, each face showing a different wrong time, a small red lamp lit on top. No words on it. No numbers on the faces.",
  "charquin": " The creature, the same in all four frames: A plump tadpole with a clay-coloured back cracked like dry mud, asleep in a puddle no bigger than itself, a single blade of reed stuck to its head.",
  "ninfilla": " The creature, the same in all four frames: A dragonfly nymph: a stubby mud-brown water bug with six short legs, enormous round eyes and three little leaf-shaped tails, a bubble on its nose.",
  "libelin": " The creature, the same in all four frames: A slim young dragonfly, pale and still damp, its four wings crumpled like wet paper, clinging to a reed; eyes too big for its head. A few tiny yellow-white sparks jump along the edges of its wings, and a first band of electric blue and yellow shows on its body.",
  "libelulon": " The creature, the same in all four frames: A large dragonfly with a body banded electric blue and yellow like a live cable, four long glassy wings that shimmer pink to green, eyes like two domes of honeycomb. It hovers level, never looping.",
  "gravilla": " The creature, the same in all four frames: A handful of wet rounded river pebbles in greys and ochres stuck together, the largest carrying two eyes; it rattles when it walks.",
  "graveron": " The creature, the same in all four frames: A heap of river cobbles the size of a small car, hollow on top, the hollow full of clear water with one reed growing in it: a walking gravel pit turned lagoon. Small bright eyes under a brow of flat stones.",
  "alcionin": " The creature, the same in all four frames: A kingfisher chick: a round turquoise back, an orange belly, a beak a little too long for it that catches the light like a blade.",
  "cubillo": " The creature, the same in all four frames: A child's plastic beach bucket, bright blue, brim-full of water that slops as it hops; two eyes on the side, the handle up like a quiff.",
  "barrenon": " The creature, the same in all four frames: A dented zinc washtub with two handles like ears, a wave always about to go over its rim, a rubber duck riding in it that is not part of the creature and looks worried.",
  "bocarriega": " The creature, the same in all four frames: A squat street hydrant of red-painted iron and worn brass, cap pushed back like a beret, two brass outlets as fists, water standing in a fan behind it like a peacock's tail of spray.",
  "garabato": " The creature, the same in all four frames: A scribble come off a wall: a tangle of one thick black line with two dots for eyes, three drips for legs. Flat, like a drawing standing up. It spells nothing: no letter, no word.",
  "grafiton": " The creature, the same in all four frames: A big rounded bubble-letter shape (no real letter) in black with a fluorescent green and pink outline that glows, arrow tips for hands, a halo of spray dots, drips for feet. The shape spells nothing: no letter, no word, no tag.",
  "atardecin": " The creature, the same in all four frames: A small round cloud lit from below: rose on top, burning orange underneath, two half-closed contented eyes, a wisp of a tail going violet.",
  "churrin": " The creature, the same in all four frames: A loop of freshly fried ridged dough, golden, tied in a knot like a ribbon, steam rising, two bright eyes on the knot and a dusting of sugar like freckles.",
  "porrazo": " The creature, the same in all four frames: A thick, dark, day-old fried dough club as big as a forearm with two short arms and a scowl, hard as a brick, wrapped round the middle in a cone of grey paper stained with oil.",
  "caballitin": " The creature, the same in all four frames: A small carousel horse come off its ride: cream paint a little chipped, a red saddle, a golden twisted pole still through its back, which it carries proudly like a lance.",
  "tiovivon": " The creature, the same in all four frames: A whole small carousel walking on its base: a striped red and cream canopy for a hat, a ring of warm bulbs (three of them out), four tiny empty horses going round its middle, a sleepy fairground face on the central drum. Its ring of warm bulbs is its pride: bright yellow-white lights with small sparks between them.",
  "escobruja": " The creature, the same in all four frames: A witch's broom flying by itself: a crooked handle with a knot for an eye, bristles of straw blown back like hair, a small purple rag tied on that flutters like a cape. No witch.",
  "cuartillo": " It is a folded sheet of cream paper with a face on it in all four frames, with no arms and two tiny paper feet; to attack it flaps forward with its mouth open. No letters.",
  "incunablo": " It is an open flying book in all four frames, its leather covers beating like wings, a face on its pages and a red ribbon tail; it has no arms or legs. To attack it swoops forward with its mouth open. No letters.",
  "espartin": " It is a tied tuft of straw-yellow grass with two eyes in all four frames, with no arms; to attack it leans forward and whips its top blades.",
  "alpargaton": " It is the same rope-soled shoe creature in all four frames, standing in its coil of rope with its two dark ribbon arms; to attack it swings a ribbon arm forward.",
  "chicharrin": " It is a round pale cicada nymph with big red eyes, tiny clear wings and a glowing orange belly in all four frames.",
  "achicharron": " It is an upright brown cicada with a glowing orange belly and long folded wings in all four frames.",
  "caniculon": " It is a brown cicada with four wide clear wings rimmed in orange, spread in all four frames.",
  "juncalin": " It is one bulrush in all four frames: a brown velvet head with a face on a thin green stalk with two leaf arms, rooted in a tiny puddle; it has no legs. To attack it bends forward like a whip and butts with its head.",
  "espadanon": " It is a brown bulrush head with a white fluffy wig, long green sword leaves and a ball of mud for a base in all four frames; to attack it swings a leaf forward like a sword.",
  "altavocin": " It is a small cream and orange speaker box with a round grille mouth, knob eyes, a carry handle and a wire tail in all four frames; no sparks, no notes, no sound rings. To attack it leans forward with its grille mouth wide.",
  "bafleton": " It is a tall black speaker cabinet on castor wheels with two round grilles, red eyes and two cable arms in all four frames; no sound rings. To attack it leans forward and thrusts a cable arm.",
  "cortadon": " It is made of banded layered rock in all four frames, never of feathers, and keeps its grass collar and pale bald head. It stays perched upright on its two feet; to attack it leans forward and thrusts its head and beak out.",
  "teselonte": " It is a round fish of mosaic tiles floating in the air in all four frames, with no legs and no arms; to attack it darts forward with its mouth open, and the tiles stay in neat rows.",
  "alcarrion": " It is a huge hairless clay boar with a ridge of pale crystal blades on its back and a few small plants in all four frames. At rest it lies down; to attack it heaves up onto its short legs and thrusts its crystal tusks forward. It never loses its crystals.",
  "avutarca": " It is a tall great bustard on two long sturdy legs in all four frames, chest out, with a long thick neck, a small pale grey head with long pale whiskers swept back, brown and black bars across its back and folded wings, and a short low tail. It never flies, never opens its wings wide and never fans its tail; to attack it stretches its long neck forward and pecks.",
  "martinebla": " It is a hunched short-necked heron standing on thin legs with its wings folded in all four frames, with one round red eye, two long white head plumes and wisps of white mist at its wing tips. It never spreads its wings; to attack it shoots its thick beak forward.",
  "sietelomas": " It is an immense lizard lying low on its belly in all four frames, with the row of green grassy hillocks on its back, violet flanks and its long tail curled round a small street lamp. It never stands upright and never loses its hills; to attack it lifts its broad head and lunges with its mouth open.",
  "mayriton": ' It is the same tall teal newt standing on four slender legs in all four frames, with its broad flat head held high; the fan of flint ribs glowing orange on each flank and the tail that turns into a curling sheet of pale-blue water stay in every frame. It attacks by sweeping the water of its tail forward over its back while the ribs flare brighter; when hurt it lowers its head and the ribs fold. It never stands on two legs. No flames on the head, no wings.',
  "cantanoche": " It is the same tall violet toad on four long legs in all four frames, with its wide toad's face and raised eyes; the huge bright globe of starry sky under its jaw, the two long comet ribbons above its eyes and the pointed mantle on its back stay in every frame. It attacks by swelling the globe even bigger and brighter with its head thrown back; when hurt it shrinks behind its mantle. No tongue, no wings.",
  "travesierpe": ' It is the same great legless snake in all four frames, one smooth midnight-blue body with no limbs, reared up with its head high; the golden track along its back and the crest of thin wire arcs with white sparks behind its head stay in every frame. It attacks by lunging its head forward and down, the crest sparking; when hurt it recoils with its head thrown back. No hood, no fangs, no forked tongue.',
  "huchin": (" It is a round clay jar on two short legs in all four frames: no snout, no ears, no tail, no lid; the coin slot "
    "stays on top and the cork stays in its belly. It sways and hops on its short legs, it never opens."),
  "tortillin": (" It stays sitting on its small white plate in all four frames, the plate under it like a saucer, and the "
    "wisp of steam stays above it; it leans and hops on the plate but never leaves it."),
  "estelilla": (" It is a long flat streak of cloud in all four frames, about three times as wide as it is tall: it never coils, curls up, bunches into a heap or rears up on its tail, and it has no segments. Winding up, it draws back and stretches longer and thinner; attacking, it shoots forward to the left like a gust; hit, it bends into a shallow arc with its tail flicked up."),
  "tejagato": (" It stays on its two curved terracotta roof tiles in all four frames, the tiles always under its feet as in the "
    "reference, and leans, crouches and lunges on them without leaving them."),
}


def figures(sheet):
    """The four figures of a sheet, left to right, each cropped to itself; ValueError when one comes out empty."""
    solid = sheet.getchannel("A").point(lambda a: 255 if a > 120 else 0)
    columns = solid.resize((sheet.width, 1), Image.BOX).load()
    runs, start = [], None
    for x in range(sheet.width + 1):
        on = x < sheet.width and columns[x, 0] > 0
        if on and start is None:
            start = x
        elif not on and start is not None:
            runs.append([start, x])
            start = None
    # A drop or a feeler may float a little way from its body: narrow gaps join.
    joined = []
    for run in runs:
        if joined and run[0] - joined[-1][1] < sheet.width // 60:
            joined[-1][1] = run[1]
        else:
            joined.append(run)
    joined = [r for r in joined if r[1] - r[0] > sheet.width // 40]
    if len(joined) != 4:
        # Big creatures touch: cut where the least of them crosses, near each quarter.
        count = solid.resize((sheet.width, 1), Image.BOX).load()
        edges = [joined[0][0]]
        for quarter in (1, 2, 3):
            middle, reach = sheet.width * quarter // 4, sheet.width // 14
            edges.append(min(range(middle - reach, middle + reach), key=lambda x: (count[x, 0], abs(x - middle))))
        edges.append(joined[-1][1])
        joined = [[edges[i], edges[i + 1]] for i in range(4)]
    cut = []
    for left, right in joined:
        piece = sheet.crop((left, 0, right, sheet.height))
        mask = solid.crop((left, 0, right, sheet.height))
        _drop_strays(piece, mask)
        if mask.getbbox() is None or mask.histogram()[255] < sheet.height * sheet.height // 40:
            raise ValueError("a frame of the sheet is empty")
        cut.append(piece.crop(mask.getbbox()))
    return cut


def _drop_strays(piece, mask):
    """Clears what a neighbour left at the sides of `piece`: small bits touching its left or right edge."""
    from PIL import ImageDraw
    work = mask.copy()
    px = work.load()
    for x in (0, piece.width - 1):
        for y in range(piece.height):
            if px[x, y] == 255:
                ImageDraw.floodfill(work, (x, y), 128)
                bit = work.point(lambda v: 255 if v == 128 else 0)
                if bit.histogram()[255] < mask.histogram()[255] * 0.06:
                    piece.paste((0, 0, 0, 0), mask=bit)
                    mask.paste(0, mask=bit)
                work = work.point(lambda v: 0 if v == 128 else v)
                px = work.load()


def feet(figure):
    """Where the figure stands, as an x in it: the middle of its lowest tenth."""
    low = figure.getchannel("A").crop((0, int(figure.height * 0.9), figure.width, figure.height)).point(lambda a: 255 if a > 120 else 0)
    box = low.getbbox() or (0, 0, figure.width, 1)
    return (box[0] + box[2]) / 2


def cut(name):
    """Writes the creature's poses from its sheet; returns (cell width, cell height)."""
    rest, *poses = figures(Image.open(SHEETS / f"{name}.png").convert("RGBA"))
    picture = Image.open(PICTURES / f"{name}.png").convert("RGBA")
    box = picture.getbbox()
    scale = (box[3] - box[1]) / rest.height
    # The picture is centred on its width, not on its feet: a pose leans as far as it does.
    lean = feet(rest) - rest.width / 2
    small = []
    for pose in poses:
        size = (max(1, round(pose.width * scale)), max(1, round(pose.height * scale)))
        shrunk = pose.resize(size, Image.LANCZOS)
        shrunk.putalpha(shrunk.getchannel("A").point(lambda a: 255 if a > 110 else 0))
        small.append((shrunk, round((feet(pose) - lean) * scale)))
    half = max(max(stand, image.width - stand) for image, stand in small) + 1
    wide, tall = half * 2, max(image.height for image, _ in small) + 1
    strip = Image.new("RGBA", (wide * 3, tall), (0, 0, 0, 0))
    for index, (image, stand) in enumerate(small):
        strip.alpha_composite(image, (index * wide + half - stand, tall - image.height))
    # The picture's own colours come first, so a pose does not change shade when it replaces it.
    own = [c for _, c in picture.convert("RGB").getcolors(4096) or []][:40]
    extra = strip.convert("RGB").quantize(16, method=Image.MEDIANCUT, dither=Image.Dither.NONE).getpalette()[:48]
    colours = own + [tuple(extra[i:i + 3]) for i in range(0, 48, 3)]
    palette = Image.new("P", (1, 1))
    palette.putpalette([v for c in colours for v in c] + [0] * (768 - 3 * len(colours)))
    flat = strip.convert("RGB").quantize(palette=palette, dither=Image.Dither.NONE).convert("RGB")
    OUT.mkdir(exist_ok=True)
    Image.merge("RGBA", (*flat.split(), strip.getchannel("A"))).save(OUT / f"{name}.png")
    plumage.recolour_file(OUT / f"{name}.png", name, "poses", 3)
    return wide, tall


def main(names):
    cut_only = "--cut" in names
    names = [n for n in names if n != "--cut"] or list(CREATURES)
    SHEETS.mkdir(parents=True, exist_ok=True)
    failed = []
    for name in names:
        sheet = SHEETS / f"{name}.png"
        if not sheet.exists() and not cut_only:
            picture = Image.open(PICTURES / f"{name}.png").convert("RGBA")
            big = SHEETS / f"_{name}_reference.png"
            picture.resize((picture.width * 8, picture.height * 8), Image.NEAREST).save(big)
            drawn = subprocess.run([sys.executable, "scripts/gemini_image.py", str(sheet), PROMPT + NOTES.get(name, ""), "--model", "gemini-nano-banana-3",
                "--transparent", "--aspect", "4:1", "--ref", str(big)])
            big.unlink()
            sheet.with_suffix(".prompt.txt").unlink(missing_ok=True)
            if drawn.returncode:
                failed.append(f"{name}: not drawn")
                continue
            # Kept as drawn but light: a sheet has few colours.
            Image.open(sheet).convert("RGBA").quantize(255, method=Image.Quantize.FASTOCTREE).save(sheet, optimize=True)
        if not sheet.exists():
            failed.append(f"{name}: no sheet")
            continue
        try:
            print("made", name, cut(name))
        except ValueError as problem:
            failed.append(f"{name}: {problem}")
    if failed:
        print("left out:\n  " + "\n  ".join(failed))


if __name__ == "__main__":
    main(sys.argv[1:])
