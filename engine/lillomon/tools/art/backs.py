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
    "cuartillo", "incunablo", "espartin", "alpargaton", "chicharrin", "achicharron", "caniculon", "juncalin", "espadanon", "altavocin", "bafleton"]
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
  "mayriton": (" It is a long low newt on four short legs in all four frames and never stands upright: from behind we see "
    "its dark olive-grey back, the back of its wide flat head, its long flat paddle tail toward the viewer, and along "
    "each flank one row of small glowing orange embers with pale flint tips. Two small wisps of white steam rise from its "
    "back. No flame, no fins, no crest."),
  "cantanoche": (" It is a squat toad in all four frames, wider than tall: from behind we see its broad dark "
    "indigo-violet back with a few paler round warts and one thin bright yellow line running straight down the middle "
    "of it, like the line painted down the middle of a road, the back of its head with the two eye bumps, and at one "
    "side just the edge of its round midnight-blue throat sac full of tiny stars. It leans and shuffles, it does not leap."),
  "travesierpe": (" It is a legless snake in all four frames, one smooth thick body with no limbs, lying in two loose coils "
    "on the ground with its neck raised: from behind we see the back of its rounded head and, along the whole of its back, "
    "the two thin dark lines joined by short rungs, like a railway track seen from above. No hood, no fangs, no forked "
    "tongue, no body rings."),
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
