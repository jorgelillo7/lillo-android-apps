"""Each creature seen from behind, for the player's side of a fight: at rest and in its three poses,
drawn by Gemini from its own picture into assets/creatures/back/<name>.png (the picture's size) and
assets/creatures/back/poses/<name>.png (the strip poses.py cuts for the front).

  .venv/bin/python engine/lillomon/tools/art/backs.py [--cut] [name...]   (from the repo root)
One billed image per creature: a sheet of four frames, kept as drawn in tools/art/source/backs/;
a creature whose sheet is there is not drawn again, and --cut draws nothing. With no names it does
every creature that has a back (EARLY, in the order they were drawn). They are drawn turned away to the
left, like the front pictures face left: the fight mirrors the player's side. A creature with no
back keeps its front picture there.
"""
import subprocess, sys
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import poses
import plumage

ROOT = Path(__file__).resolve().parents[2]
PICTURES = ROOT / "assets" / "creatures"
OUT = PICTURES / "back"
SHEETS = Path(__file__).parent / "source" / "backs"
EARLY = ["cangrillo", "lagarroca", "chispin", "pinzarro", "lagarrisco", "chisparron", "liebarro", "cardillo", "latacol",
    "ciguin", "chivasco", "lucerna", "nocturcio", "parlotin",
    "cigona", "cabrasa", "erizal", "barrizal", "pregonal", "siestal", "verbenal", "parlanchon",
    "acequion", "murallon", "relampardal", "campanaria", "hornazo", "cardonal", "sedalia", "farolera", "trasnochon",
    "bidoncol", "madejo", "barbillo", "barbazo", "chatarraca", "muellin", "castasca",
    "aceitun", "patuco", "torrejin", "vencejin", "callejin", "tortillin",
    "castanazo", "olivarro", "anadon", "urracero", "somierana", "torreon", "vencejet", "tejagato",
    "regalin", "lazileo", "navileon",
    "cernillo", "planeon", "mangaviento", "maletin", "extravion", "antenillo", "radiogrillo", "estelilla", "huchin", "travesierpe", "mayriton", "cantanoche",
    "cuartillo", "incunablo", "espartin", "alpargaton", "chicharrin", "achicharron", "caniculon", "juncalin", "espadanon", "altavocin", "bafleton",
    "almendrin", "garrapinon", "legionin", "centuron", "pretorion", "birretin", "raposin", "raposal", "yesin", "cristalejo", "rosayeso", "miliarin", "retrasin", "adelanton", "paradon", "retrason", "charquin",
    "ninfilla", "libelin", "libelulon", "gravilla", "graveron", "alcionin", "cubillo", "barrenon", "bocarriega", "garabato", "grafiton", "atardecin", "churrin", "porrazo", "caballitin", "tiovivon", "escobruja"]
PROMPT = ("Pixel art sprite sheet of the same creature as in the reference image, the very same character in every frame, "
  "but seen from behind: a three-quarter back view, the creature turned away from the viewer toward the upper left, "
  "so we see its back, the back of its head, its tail and only a sliver of its left cheek; its face and belly are "
  "hidden. Same colours, proportions, markings, pixel size and dark navy one-pixel outline as the reference, flat "
  "colours with two shading steps, crisp square pixels, no anti-aliasing, zero glow, zero drop shadow, no ground, no "
  "text, no frame borders. Only the creature: no sparks, no stars, no motion lines, no dust, no effect marks of any "
  "kind. Four frames in one row, evenly spaced with a wide empty gap between them, each the same size, all four from "
  "behind, left to right: standing at rest; winding up to attack, crouching back toward the viewer; attacking, "
  "lunging away toward the upper left; recoiling after being hit, flinching back toward the viewer.")

## What the model gets wrong about one creature's back, said to it.
NOTES = {
  "lagarroca": " The creature, the same in all four frames: A baby wall lizard of warm stone grey with a brick-red throat and a brick-red band along each flank, whose tail ends in one big red brick, joined to the tail with no gap. The brick is part of its body and is there in all four frames, as big as its head: it swings the brick forward on its tail when it attacks. It stays on four legs in every frame: it never stands up on its hind legs. From behind we see its back and the back of its head, no face.",
  "lagarrisco": " The creature, the same in all four frames: A young wall lizard of warm stone grey with a brick-red throat and flank bands, whose tail stands up like a mast with a stack of three red bricks at its top, there in all four frames and never fewer than three. It stays on four legs in every frame: it never stands up on its hind legs. From behind we see its back and the back of its head, no face.",
  "murallon": " The creature, the same in all four frames: A big wall lizard of warm stone grey with a brick-red throat and flank bands, whose tail is a red brick wall: behind its hips the wall stands up taller than its back with a stepped top like a staircase of bricks, then curves round on the ground to the front. The wall is the same size and the same stepped shape in all four frames: it is a wall of bricks standing on the ground behind it, never a fin, a sail or a crest on its back. It stays on four legs in every frame: it never stands up on its hind legs. From behind we see its back and the back of its head, no face.",
  "chisparron": " The creature, the same in all four frames: A teenage sparrow with a chestnut cap, charcoal wings and a cream belly, wearing a lemon-yellow neckerchief cut in the shape of a lightning bolt: in all four frames its two ends stick out sideways as sharp points and the part hanging down its chest is one big zigzag bolt, never a plain triangle. From behind we see its back and the back of its head, its chestnut cap and the knot of the yellow neckerchief with its two points: in all four frames, the fourth too, it is turned away and its face is hidden.",
  "relampardal": " The creature, the same in all four frames: A big plump sparrow with a chestnut cap, charcoal back and wings and a thick ruff of pale grey cloud round its neck, seen from behind with both wings raised and spread wide in a V in every frame, the first one too, exactly as wide as in the reference; the outer third of every long wing feather is saturated lemon yellow, the same pure yellow as a lightning bolt and never tan, beige or grey, so each raised wing ends in a broad yellow zigzag edge that is clear from far away in all four frames. From behind we see its back and the back of its head, no face.",
  "almendrin": " The creature, the same in all four frames: An almond in its pale, pitted shell, standing on two tiny feet, with two green leaves on top like untidy hair and a sulky look. From behind we see its back and the back of its head, no face.",
  "garrapinon": " The creature, the same in all four frames: The shell cracked open and coated in lumpy dark-amber caramel that shines, with strands of it pulled out as two short arms; a wisp of steam; a pleased grin. From behind we see its back and the back of its head, no face.",
  "legionin": " The creature, the same in all four frames: A small round beetle with a terracotta-red shell and a short brush of stiff bristles front to back on its head, like a helmet's crest. It stands very straight. From behind we see its back and the back of its head, no face.",
  "centuron": " The creature, the same in all four frames: The beetle upright on its hind legs, crest now turned side to side, one wing case held in front like a curved shield with an earth-brown rim. A stern brow. From behind we see its back and the back of its head, no face.",
  "pretorion": " The creature, the same in all four frames: A massive beetle in bronze-edged plates the colour of fired clay, a tall red-brown crest, both wing cases open and held forward as two tall rectangular shields. No weapon. From behind we see its back and the back of its head, no face.",
  "birretin": " The creature, the same in all four frames: A round black academic cap with a fringe of pale blue threads all round its rim, floating like a small jellyfish; two shy eyes under the brim. From behind we see its back and the back of its head, no face.",
  "raposin": " The creature, the same in all four frames: A fox cub with a tawny coat dusted white as if it had rolled in flour, big ears, a short tail whose tip is one clear crystal shard. It leaves white paw prints. From behind we see its back and the back of its head, no face.",
  "raposal": " The creature, the same in all four frames: A lean grown fox, the coat plaster white with tawny showing at the joints like cracks in a wall, dark legs and a dark mask, the tail a fan of translucent crystal blades. From behind we see its back and the back of its head, no face.",
  "yesin": " The creature, the same in all four frames: A rounded lump of chalk-white gypsum, like a pebble with two sleepy eyes; it leaves a white streak where it drags itself. No arms. From behind we see its back and the back of its head, no face.",
  "cristalejo": " The creature, the same in all four frames: The lump now carries flat honey-clear crystal plates on its back, like panes of glass set on edge; light bounces off them in small squares. From behind we see its back and the back of its head, no face.",
  "rosayeso": " The creature, the same in all four frames: A \"desert rose\": a low rosette of curved sand-coloured crystal blades arranged like petals round a small calm face. It sits rather than stands. From behind we see its back and the back of its head, no face.",
  "miliarin": " The creature, the same in all four frames: A short stone milestone, a weathered cylinder with a cap of moss and worn strokes that are not numbers; two small eyes in a crack. It hops. From behind we see its back and the back of its head, no face.",
  "retrasin": " The creature, the same in all four frames: A small round platform clock on two short legs, cream face with dots for hours, the two hands drooping to twenty-five to five like a sad moustache, sleepy eyes above them. From behind we see its back and the back of its head, no face.",
  "adelanton": " The creature, the same in all four frames: A sleek clock with a bright yellow rim, hands swept forward to five to, a seconds hand like a small bolt of lightning, long legs caught in mid-stride. From behind we see its back and the back of its head, no face.",
  "paradon": " The creature, the same in all four frames: A fat square clock half sunk in a block of concrete, both hands on twelve, a cobweb in one corner, heavy eyelids. From behind we see its back and the back of its head, no face.",
  "retrason": " The creature, the same in all four frames: A tall thin two-faced clock on a post, dark blue, each face showing a different wrong time, a small red lamp lit on top. No words on it. From behind we see its back and the back of its head, no face.",
  "charquin": " The creature, the same in all four frames: A plump tadpole with a clay-coloured back cracked like dry mud, asleep in a puddle no bigger than itself, a single blade of reed stuck to its head. From behind we see its back and the back of its head, no face.",
  "ninfilla": " The creature, the same in all four frames: A dragonfly nymph: a stubby mud-brown water bug with six short legs, enormous round eyes and three little leaf-shaped tails, a bubble on its nose. From behind we see its back and the back of its head, no face.",
  "libelin": " The creature, the same in all four frames: A slim young dragonfly, pale and still damp, its four wings crumpled like wet paper, clinging to a reed; eyes too big for its head. From behind we see its back and the back of its head, no face.",
  "libelulon": " The creature, the same in all four frames: A large dragonfly with a body banded electric blue and yellow like a live cable, four long glassy wings that shimmer pink to green, eyes like two domes of honeycomb. It hovers level, never looping. From behind we see its back and the back of its head, no face.",
  "gravilla": " The creature, the same in all four frames: A handful of wet rounded river pebbles in greys and ochres stuck together, the largest carrying two eyes; it rattles when it walks. From behind we see its back and the back of its head, no face.",
  "graveron": " The creature, the same in all four frames: A heap of river cobbles the size of a small car, hollow on top, the hollow full of clear water with one reed growing in it: a walking gravel pit turned lagoon. Small bright eyes under a brow of flat stones. From behind we see its back and the back of its head, no face.",
  "alcionin": " The creature, the same in all four frames: A kingfisher chick: a round turquoise back, an orange belly, a beak a little too long for it that catches the light like a blade. From behind we see its back and the back of its head, no face.",
  "cubillo": " The creature, the same in all four frames: A child's plastic beach bucket, bright blue, brim-full of water that slops as it hops; two eyes on the side, the handle up like a quiff. From behind we see its back and the back of its head, no face.",
  "barrenon": " The creature, the same in all four frames: A dented zinc washtub with two handles like ears, a wave always about to go over its rim, a rubber duck riding in it that is not part of the creature and looks worried. From behind we see its back and the back of its head, no face.",
  "bocarriega": " The creature, the same in all four frames: A squat street hydrant of red-painted iron and worn brass, cap pushed back like a beret, two brass outlets as fists, water standing in a fan behind it like a peacock's tail of spray. From behind we see its back and the back of its head, no face.",
  "garabato": " The creature, the same in all four frames: A scribble come off a wall: a tangle of one thick black line with two dots for eyes, three drips for legs. Flat, like a drawing standing up. From behind we see its back and the back of its head, no face.",
  "grafiton": " The creature, the same in all four frames: A big rounded bubble-letter shape (no real letter) in black with a fluorescent green and pink outline that glows, arrow tips for hands, a halo of spray dots, drips for feet. From behind we see its back and the back of its head, no face.",
  "atardecin": " The creature, the same in all four frames: A small round cloud lit from below: rose on top, burning orange underneath, two half-closed contented eyes, a wisp of a tail going violet. From behind we see its back and the back of its head, no face.",
  "churrin": " The creature, the same in all four frames: A loop of freshly fried ridged dough, golden, tied in a knot like a ribbon, steam rising, two bright eyes on the knot and a dusting of sugar like freckles. From behind we see its back and the back of its head, no face.",
  "porrazo": " The creature, the same in all four frames: A thick, dark, day-old fried dough club as big as a forearm with two short arms and a scowl, hard as a brick, wrapped round the middle in a cone of grey paper stained with oil. From behind we see its back and the back of its head, no face.",
  "caballitin": " The creature, the same in all four frames: A small carousel horse come off its ride: cream paint a little chipped, a red saddle, a golden twisted pole still through its back, which it carries proudly like a lance. From behind we see its back and the back of its head, no face.",
  "tiovivon": " The creature, the same in all four frames: A whole small carousel walking on its base: a striped red and cream canopy for a hat, a ring of warm bulbs (three of them out), four tiny empty horses going round its middle, a sleepy fairground face on the central drum. From behind we see its back and the back of its head, no face.",
  "escobruja": " The creature, the same in all four frames: A witch's broom flying by itself: a crooked handle with a knot for an eye, bristles of straw blown back like hair, a small purple rag tied on that flutters like a cape. No witch. From behind we see its back and the back of its head, no face.",
  "radiogrillo": " It is a round bright green cricket standing upright in all four frames: from behind we see its round green back and the back of its round green head with the two grey aerial feelers, and only two SMALL grey wing cases like little shoulder pads high on its back, each no bigger than its hand. Most of its back is bright green. It has no shell: nothing like a turtle or a beetle dome.",
  "cuartillo": " It is a folded sheet of cream paper in all four frames: from behind we see its blank cream back with the fold down the middle and the turned-down corner, no face and no scribble, two tiny paper feet.",
  "incunablo": " It is an open flying book in all four frames: from behind we see its two brown leather covers with brass corners spread like wings and the spine between them, the red ribbon hanging down, no pages and no face.",
  "espartin": " It is a tied tuft of straw-yellow grass in all four frames: from behind we see only the blades and the tie round its middle, no eyes.",
  "alpargaton": " It is the same rope-soled shoe creature in all four frames: from behind we see the back of its cream canvas, its coil of rope and its two dark ribbon arms, no face.",
  "chicharrin": " It is a round pale cicada nymph in all four frames: from behind we see its round back, the back of its head with the two feelers and its two tiny clear wings; the orange belly only shows at the sides.",
  "achicharron": " It is an upright brown cicada in all four frames: from behind we see its two long veined wings folded down its back and the back of its head with two feelers.",
  "caniculon": " It is a brown cicada in all four frames: from behind we see its four wide clear wings rimmed in orange, spread, and a round yellow-orange sun disc on its back.",
  "juncalin": " It is one bulrush in all four frames: from behind we see the plain brown velvet head with its little dry tip, no face, on its thin green stalk with two leaf arms, in a tiny puddle.",
  "espadanon": " It is a brown bulrush head with a white fluffy wig in all four frames: from behind we see the wig, the plain brown back of the head, the long green sword leaves and the ball of mud, no face.",
  "altavocin": " It is a small cream and orange speaker box in all four frames: from behind we see its plain orange back panel with a few vent slots, the carry handle on top and the wire tail, no grille and no eyes; no sparks.",
  "bafleton": " It is a tall black speaker cabinet on castor wheels in all four frames: from behind we see its plain black back panel with a metal plate and corner guards and its two cable arms, no grilles and no eyes.",
  "mayriton": ' It is the same tall teal newt on four slender legs in all four frames: from behind we see its back and the back of its broad flat head, the flint ribs glowing orange spreading to both sides like a fan, and nearest to us the tail turning into a curling sheet of pale-blue water; no face.',
  "cantanoche": ' It is the same tall violet toad on four long legs in all four frames: from behind we see mostly the wide pointed mantle of darker violet night spread over its back with white stars on its hem, the back of its wide head with the two raised eyes as bumps and the two long comet ribbons streaming back toward us; only the rim of the bright globe shows under the jaw, glowing pale blue.',
  "travesierpe": ' It is the same great legless snake in all four frames, one smooth midnight-blue body reared up in an S: from behind we see the back of its head with the crest of thin wire arcs and white sparks, and the golden track of two bright lines and rungs running down the whole back toward us; no face.',
  "siestal": (" It carries a half-open green parasol with ribs on a short pole over its shoulder, as in the reference. Its "
    "back is smooth plain leaf-green feathers. It is a bird: no shell, no plates, no hexagons, no scales, no stripes, "
    "nothing like a turtle or a tortoise."),
  "tortillin": (" It is a thick round omelette cake lying flat as in the reference, never standing up on its edge like a "
    "wheel: from behind we see its toasted golden top and the back of its rounded side, its tiny arms and feet, and the "
    "wisp of steam above it. It sits on its small white plate in all four frames and never leaves it."),
  "cernillo": (" It hovers in the air in all four frames, as in the reference: its long pointed wings spread wide and open, seen from behind, never folded, never standing on the ground; we see its rust-brown back and the upper side of both wings, the back of its small flat head, and its ringed orange-and-white windsock tail streaming out behind it."),
  "planeon": (" It hovers in the air in all four frames, as in the reference: its wings spread wide and open, seen from behind, never folded, never standing on the ground; we see its slate blue-grey back and the upper side of both wings with their orange-and-white rings, the back of its grey head, and its ringed orange-and-white windsock tail streaming out behind it. No brown anywhere."),
  "mangaviento": (" It hovers in the air in all four frames, as in the reference: its wings spread wide and open, seen from behind, never folded, never standing on the ground; we see its slate blue-grey back and the upper side of both wings with their orange-and-white rings, the back of its grey head, and its ringed orange-and-white windsock tail streaming out behind it. No brown anywhere."),
  "estelilla": (" It is a long flat streak of cloud in all four frames, about three times as wide as it is tall: it never coils, curls up, bunches into a heap or rears up on its tail, and it has no segments. From behind we see the round back of its head at the front end and the long band of cloud trailing toward the viewer, white on top and glowing pink and gold underneath."),
  "tejagato": (" It stays on its two curved terracotta roof tiles in all four frames, the tiles always under its feet as in the "
    "reference, and leans, crouches and lunges on them without leaving them. Its tail curls up like a question mark."),
}
## Creatures whose back must not stand taller than their front picture: open wings seen from behind are
## taller than wide, and scaling by the longer side would blow them up.
NO_TALLER = {"cernillo", "planeon", "mangaviento"}

def cut(name):
    """Writes the creature's back picture and its strip of poses from its sheet."""
    rest, *others = poses.figures(Image.open(SHEETS / f"{name}.png").convert("RGBA"))
    picture = Image.open(PICTURES / f"{name}.png").convert("RGBA")
    box = picture.getbbox()
    # As big as the front picture along its longer side: a long creature seen from behind is not a small one.
    scale = max(box[2] - box[0], box[3] - box[1]) / max(rest.size)
    if name in NO_TALLER:
        scale = min(scale, (box[3] - box[1]) / rest.height)
    lean = poses.feet(rest) - rest.width / 2

    def shrunk(figure):
        size = (max(1, round(figure.width * scale)), max(1, round(figure.height * scale)))
        small = figure.resize(size, Image.LANCZOS)
        small.putalpha(small.getchannel("A").point(lambda a: 255 if a > 110 else 0))
        return small

    def flat(image):
        colours = image.convert("RGB").quantize(40, method=Image.MEDIANCUT, dither=Image.Dither.NONE, palette=None)
        return Image.merge("RGBA", (*colours.convert("RGB").split(), image.getchannel("A")))

    small = [(shrunk(pose), round((poses.feet(pose) - lean) * scale)) for pose in others]
    half = max(max(stand, image.width - stand) for image, stand in small) + 1
    wide, tall = half * 2, max(image.height for image, _ in small) + 1
    strip = Image.new("RGBA", (wide * 3, tall), (0, 0, 0, 0))
    for index, (image, stand) in enumerate(small):
        strip.alpha_composite(image, (index * wide + half - stand, tall - image.height))
    still = shrunk(rest)
    back = Image.new("RGBA", picture.size, (0, 0, 0, 0))
    back.alpha_composite(still.crop((0, 0, min(still.width, picture.width), still.height)),
        (max(0, (picture.width - still.width) // 2), box[3] - still.height))
    # One palette for both, so a pose does not change shade when it takes the picture's place.
    both = Image.new("RGBA", (max(strip.width, back.width), strip.height + back.height), (0, 0, 0, 0))
    both.alpha_composite(strip, (0, 0))
    both.alpha_composite(back, (0, strip.height))
    both = flat(both)
    (OUT / "poses").mkdir(parents=True, exist_ok=True)
    both.crop((0, 0, strip.width, strip.height)).save(OUT / "poses" / f"{name}.png")
    both.crop((0, strip.height, back.width, strip.height + back.height)).save(OUT / f"{name}.png")
    plumage.recolour_file(OUT / "poses" / f"{name}.png", name, "backposes", 3)
    plumage.recolour_file(OUT / f"{name}.png", name, "back")
    return wide, tall


def main(names):
    cut_only = "--cut" in names
    names = [n for n in names if n != "--cut"] or EARLY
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
