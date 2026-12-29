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
    "ninfilla", "libelin", "libelulon", "gravilla", "graveron", "alcionin", "cubillo", "barrenon", "bocarriega", "garabato", "grafiton", "atardecin", "churrin", "porrazo", "caballitin", "tiovivon", "escobruja", "avutarca", "cubitin", "galletin", "mapillo", "mapachorro",
    "vellocin", "trashumon", "mastuelo", "carlancon", "duquin", "granducon", "sisillo", "sisonazo", "taludin", "abejarrayo", "ballenares", "praderon", "dudu", "dudurrey", "chupetoso",
    "pelotazo", "derrapon", "encajon", "tumbon", "relaton", "palosaurio", "algodogo", "piruetina"]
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
  "birretin": " The creature, the same in all four frames: A floating academic cap with no body under it: a square flat black mortarboard, a short round black crown beneath it, a fringe of pale blue threads hanging all round like the tentacles of a small jellyfish, one golden tassel, and exactly two round glowing eyes in the shadow under the board. It hovers in every frame: no chick, no head, no arms, no legs. From behind we see the board from above and behind, the tassel and the fringe; its eyes are hidden.",
  "raposin": " The creature, the same in all four frames: A fox cub with a tawny coat dusted white as if it had rolled in flour, big ears, a short tail whose tip is one clear crystal shard. It leaves white paw prints. From behind we see its back and the back of its head, no face.",
  "raposal": " The creature, the same in all four frames: A lean grown fox with an orange head, big pointed ears and a cream muzzle; from the shoulders back its coat is covered in cracked matt white plaster with orange showing through the cracks, its paws are white, and its tail is a fan of five pale blue-green crystal blades. No dark mask, no black legs, no grey. From behind we see its white plastered back, the crystal fan of its tail and the back of its orange head, no face.",
  "yesin": " The creature, the same in all four frames: A rounded lump of chalk-white gypsum, like a pebble with two sleepy eyes; it leaves a white streak where it drags itself. No arms. From behind we see its back and the back of its head, no face.",
  "cristalejo": " The creature, the same in all four frames: An upright rounded chalk-white lump of gypsum with a sleepy face low on its front, two stub feet and no arms, carrying five large flat honey-amber crystal plates on its back and the top of its head. It is a lump of rock: never an animal, no tail, no snout, no ears. From behind we see the crystal plates standing on its white back, no face.",
  "rosayeso": " The creature, the same in all four frames: A \"desert rose\": a low rosette of curved sand-coloured crystal blades arranged like petals round a small calm face. It sits rather than stands. From behind we see its back and the back of its head, no face.",
  "miliarin": " The creature, the same in all four frames: An old roadside milestone that walks: a tall leaning cylinder of pale granite with a domed top and a red painted band round it, on a wide square stone foot with two small stone feet under it, and a worn tablet with no letters above its two small eyes. No arms, no moss. From behind we see its back and the back of its head, no face.",
  "retrasin": " The creature, the same in all four frames: A small round platform clock on two short legs, cream face with dots for hours, the two hands drooping to twenty-five to five like a sad moustache, sleepy eyes above them. From behind we see its back and the back of its head, no face.",
  "adelanton": " The creature, the same in all four frames: A sleek clock with a bright yellow rim, hands swept forward to five to, a seconds hand like a small bolt of lightning, long legs caught in mid-stride. From behind we see its back and the back of its head, no face.",
  "paradon": " The creature, the same in all four frames: A fat square clock half sunk in a block of concrete, both hands on twelve, a cobweb in one corner, heavy eyelids. From behind we see its back and the back of its head, no face.",
  "retrason": " The creature, the same in all four frames: A tall thin two-faced clock on a post, dark blue, each face showing a different wrong time, a small red lamp lit on top. No words on it. From behind we see its back and the back of its head, no face.",
  "charquin": " The creature, the same in all four frames: A plump tadpole with a clay-coloured back cracked like dry mud, asleep in a puddle no bigger than itself, a single blade of reed stuck to its head. From behind we see its back and the back of its head, no face.",
  "ninfilla": " The creature, the same in all four frames: A dragonfly nymph: a stubby, flat, armoured pond-green water insect in four hard segments, with six thin jointed legs, a very wide head with two huge round eyes at its corners, and three flat leaf-shaped gills fanned out at its end. No fur, no whiskers, never an otter or a seal. From behind we see its segmented green back and the three gills, no face.",
  "libelin": " The creature, the same in all four frames: A slim young dragonfly, pale and still damp, its four wings crumpled like wet paper, clinging to a reed; eyes too big for its head. From behind we see its back and the back of its head, no face.",
  "libelulon": " The creature, the same in all four frames: A large dragonfly with a body banded electric blue and yellow like a live cable, four long glassy wings that shimmer pink to green, eyes like two domes of honeycomb. It hovers level, never looping. From behind we see its back and the back of its head, no face.",
  "gravilla": " The creature, the same in all four frames: A handful of wet rounded river pebbles in greys and ochres stuck together, the largest carrying two eyes; it rattles when it walks. From behind we see its back and the back of its head, no face.",
  "graveron": " The creature, the same in all four frames: A walking pond, low and wide like a round table: a thick ring of loose rounded river cobbles in greys, ochres, cream and tan, holding a small lagoon of blue-green water with a strip of gravel beach, two reeds and one tiny white duck, seen a little from above; its face is low on the front of the ring, and it walks on four very short stumps of stacked pebbles. No arms, no hands, no head above the ring in any frame: never a golem or a turtle. To attack it tips forward and splashes; it never stands up on two legs. From behind we see the back of the ring of cobbles with the lagoon, its reeds and the duck inside it, no face.",
  "alcionin": " The creature, the same in all four frames: A kingfisher chick with a huge black dagger beak longer than its head: cobalt-blue head and wings with pale turquoise dots, orange belly and cheek, white throat, red feet and a very short stub of a tail. No crest, no curl, no long tail. From behind we see its back and the back of its head, no face.",
  "cubillo": " The creature, the same in all four frames: A child's plastic beach bucket, bright blue, brim-full of water that slops as it hops; two eyes on the side, the handle up like a quiff. From behind we see its back and the back of its head, no face.",
  "barrenon": " The creature, the same in all four frames: A dented zinc washtub with two handles like ears, a wave always about to go over its rim, a rubber duck riding in it that is not part of the creature and looks worried. From behind we see its back and the back of its head, no face.",
  "bocarriega": " The creature, the same in all four frames: A squat street hydrant of red-painted iron and worn brass, cap pushed back like a beret, two brass outlets as fists, water standing in a fan behind it like a peacock's tail of spray. From behind we see its back and the back of its head, no face.",
  "garabato": " The creature, the same in all four frames: A graffiti doodle made only of thick black spray-paint lines with a thin fluorescent green edge: a short thick tilted swipe of black paint for a head, with two round white eyes side by side, joined to a body that is one line scribbled in a loose zigzag, two line arms ending in arrow tips, and three thick paint drips for legs, each ending in a drop; a small chip of grey brick on its zigzag. Flat like a drawing standing up, in every frame: never a ball, never solid, no curls. From behind we see the same swipe, zigzag, arrows and drips from behind, flat, with no eyes.",
  "grafiton": " The creature, the same in all four frames: A big rounded bubble-letter shape (no real letter) in black with a fluorescent green and pink outline that glows, arrow tips for hands, a halo of spray dots, drips for feet. From behind we see its back and the back of its head, no face.",
  "atardecin": " The creature, the same in all four frames: A small round cloud lit from below: rose on top, burning orange underneath, two half-closed contented eyes, a wisp of a tail going violet. From behind we see its back and the back of its head, no face.",
  "churrin": " The creature, the same in all four frames: A loop of freshly fried ridged dough, golden, tied in a knot like a ribbon, steam rising, two bright eyes on the knot and a dusting of sugar like freckles. From behind we see its back and the back of its head, no face.",
  "porrazo": " The creature, the same in all four frames: One very thick straight stick of ridged golden-brown fried dough standing upright, three times as tall as it is wide, with a scowling face half way up, two short thick arms and two stubby legs. No paper, no wrapping, no cone. To attack it swings its whole body forward like a club. From behind we see its ridged back and, at its left edge, its heavy scowling brow. In every frame its two thick arms are held up and out to the sides with the fists clenched, like a strongman showing his muscles, well away from its body and never down at its hips; its legs stand wide apart. Its top end is cut off flat and a little slanted, like a stick of dough sliced with a knife, never rounded.",
  "caballitin": " The creature, the same in all four frames: A small carousel horse come off its ride: cream paint a little chipped, a red saddle, a golden twisted pole still through its back, which it carries proudly like a lance. From behind we see its back and the back of its head, no face.",
  "tiovivon": " The creature, the same in all four frames: A whole small carousel walking on its base: a striped red and cream canopy for a hat, a ring of warm bulbs (three of them out), four tiny empty horses going round its middle, a sleepy fairground face on the central drum. From behind we see its back and the back of its head, no face.",
  "escobruja": " The creature, the same in all four frames: A witch's broom flying by itself: a crooked handle with a knot for an eye, bristles of straw blown back like hair, a small purple rag tied on that flutters like a cape. No witch. From behind we see its back and the back of its head, no face.",
  "radiogrillo": " It is a round bright green cricket standing upright in all four frames: from behind we see its round green back and the back of its round green head with the two grey aerial feelers, and only two SMALL grey wing cases like little shoulder pads high on its back, each no bigger than its hand. Most of its back is bright green. It has no shell: nothing like a turtle or a beetle dome.",
  "cuartillo": " It is a folded sheet of cream paper in all four frames: from behind we see its blank cream back with the fold down the middle and the turned-down corner, no face and no scribble, two tiny paper feet.",
  "incunablo": " It is an open flying book in all four frames: from behind we see its two brown leather covers with brass corners spread like wings and the spine between them, the red ribbon hanging down, no pages and no face.",
  "espartin": " It is a tied tuft of straw-yellow grass in all four frames: from behind we see only the blades and the tie round its middle, no eyes.",
  "alpargaton": " The creature, the same in all four frames: A long flat espadrille lying on its thick sole of coiled straw-yellow rope, with a low cream canvas upper, its face on the toe cap, and two long dark blue ribbons rising from the heel as its arms. Wider than tall in every frame: never a boot, never standing on its heel. To attack it lashes a ribbon forward. From behind we see its heel with a tuft of straw and the two ribbons, the rope sole, no face.",
  "chicharrin": " It is a round pale cicada nymph in all four frames: from behind we see its round back, the back of its head with the two feelers and its two tiny clear wings; the orange belly only shows at the sides.",
  "achicharron": " It is an upright brown cicada in all four frames: from behind we see its two long veined wings folded down its back and the back of its head with two feelers.",
  "caniculon": " The creature, the same in all four frames: A sunny cicada with a wide flat head and two red eyes far apart, a light sand-gold body with no stripes, a yellow-orange sun disc on its chest, and four long clear wings veined and rimmed in orange, held open to both sides in all four frames, never folded, never dark. From behind we see its four open clear wings and a round sun disc on its sand-gold back, no face.",
  "juncalin": " It is one bulrush in all four frames: from behind we see the plain brown velvet head with its little dry tip, no face, on its thin green stalk with two leaf arms, in a tiny puddle.",
  "espadanon": " It is a brown bulrush head with a white fluffy wig in all four frames: from behind we see the wig, the plain brown back of the head, the long green sword leaves and the ball of mud, no face.",
  "altavocin": " It is a small cream and orange speaker box in all four frames: from behind we see its plain orange back panel with a few vent slots, the carry handle on top and the wire tail, no grille and no eyes; no sparks.",
  "bafleton": " It is a tall black speaker cabinet on castor wheels in all four frames: from behind we see its plain black back panel with a metal plate and corner guards and its two cable arms, no grilles and no eyes.",
  "mayriton": ' It is the same tall teal newt on four slender legs in all four frames: from behind we see its back and the back of its broad flat head, the flint ribs glowing orange spreading to both sides like a fan, and nearest to us the tail turning into a curling sheet of pale-blue water; no face.',
  "cantanoche": ' It is the same tall violet toad on four long legs in all four frames: from behind we see mostly the wide pointed mantle of darker violet night spread over its back with white stars on its hem, the back of its wide head with the two raised eyes as bumps and the two long comet ribbons streaming back toward us; only the rim of the bright globe shows under the jaw, glowing pale blue.',
  "travesierpe": ' It is the same great legless snake in all four frames, one smooth midnight-blue body reared up in an S: from behind we see the back of its head with the crest of thin wire arcs and white sparks, and the golden track of two bright lines and rungs running down the whole back toward us; no face.',
  "ballenares": " It is the same great straw-gold whale rising out of the same wave of ripe wheat in all four frames, swimming away from us through the wheat: from behind we see its long broad back ploughed in parallel furrows like a field, straw gold with red-clay grooves, the two round straw bales riding on it, the small white stork standing between them, the back of its head with the small chaff spout and its poppy far from us, and nearest to us its broad tail raised out of the wheat, the edge of the flukes ragged like cut stubble; the wheat parts round it along the bottom. No face, no water, nothing blue.",
  "chupetoso": " It is the same tiny dummy that is a bear cub in all four frames, seen from behind: nearest to us is the back of the dummy's shield, one flat butterfly-shaped plate wider than tall in the same chequerboard of cream, sand and soft coral, with a small round hole in each lobe; above it show the back of the round honey head and its two tiny honey ears, and below hangs the cream ring it sits on, with a paw at each side. No face is seen from behind, and nothing large stands on top of its head. It never leaves its ring: it rocks back to wind up, rocks forward to strike, and tips over on the ring when hit.",
  "praderon": " It is the same huge round fluffy brown hare in all four frames: from behind we see its broad round chocolate-brown back, the round fluffy cream tail nearest to us, the backs of its two long brown ears, one up and one folded, and the little bunch of meadow flowers at the base of the folded ear; only the edge of the cream ruff shows at its neck. No face, no mud, no drips.",
  "siestal": (" It carries a half-open green parasol with ribs on a short pole over its shoulder, as in the reference. Its "
    "back is smooth plain leaf-green feathers. It is a bird: no shell, no plates, no hexagons, no scales, no stripes, "
    "nothing like a turtle or a tortoise."),
  "tortillin": (" It is a thick round omelette cake lying flat as in the reference, never standing up on its edge like a "
    "wheel: from behind we see its toasted golden top and the back of its rounded side, its tiny arms and feet, and the "
    "wisp of steam above it. It sits on its small white plate in all four frames and never leaves it."),
  "cernillo": (" It hovers in the air in all four frames, as in the reference: its long pointed wings spread wide and open, seen from behind, never folded, never standing on the ground; we see its rust-brown back and the upper side of both wings, the back of its small flat head, and its ringed orange-and-white windsock tail streaming out behind it."),
  "planeon": " The creature, the same in all four frames: A young slate blue-grey falcon gliding, with a big round head, a white face and belly, a short plain grey tail and two very long straight stiff wings held flat like a sailplane's, one orange-and-white ring near each wing tip. It stays in the air with its wings spread and rigid in all four frames: never folded, never flapping, never standing on the ground. No windsock, no striped tail, no brown. From behind we see its slate back and the upper side of both long straight wings with their rings, the back of its grey head and its short plain grey tail.",
  "mangaviento": (" It hovers in the air in all four frames, as in the reference: its wings spread wide and open, seen from behind, never folded, never standing on the ground; we see its slate blue-grey back and the upper side of both wings with their orange-and-white rings, the back of its grey head, and its ringed orange-and-white windsock tail streaming out behind it. No brown anywhere."),
  "estelilla": (" It is a long flat streak of cloud in all four frames, about three times as wide as it is tall: it never coils, curls up, bunches into a heap or rears up on its tail, and it has no segments. From behind we see the round back of its head at the front end and the long band of cloud trailing toward the viewer, white on top and glowing pink and gold underneath."),
  "tejagato": " The creature, the same in all four frames: A big charcoal-grey cat on all four legs whose back is a ridge of overlapping terracotta roof tiles from neck to tail, and whose upright tail is a small square brick chimney with a wisp of white smoke; amber eyes, one white sock. The tiled back and the chimney tail are there in every frame. From behind we see the tiled roof of its back and the chimney tail, and the back of its grey head, no face.",
  "aceitun": " The creature, the same in all four frames: A small glossy olive-green olive lying on its side, wider than tall, with two big eyes, tiny arms and feet, and one long narrow silver-green leaf swept back from a short stalk at one end. Never a pear, an apple or a lime. From behind we see its smooth green back and the leaf, no face.",
  "vencejin": " The creature, the same in all four frames: A round sooty-brown swift chick with a cream throat, a tiny black beak and huge eyes, and two stiff narrow sickle-shaped feathered wings far too long for it, held crossed over its back like open scissors. The wings are stiff feathered blades in every frame: never limp, never tentacles or flippers. From behind we see its brown back and the two long crossed wings, no face.",
  "farolera": " The creature, the same in all four frames: A tall upright firefly beetle whose long body is a street lantern: a six-sided cage of dark iron bars with panes of warm yellow glass and a small flame inside, a small dark teal head with two feelers ending in lights under a little pointed iron cap, two thin arms, and narrow clear wings folded down its back. Taller than wide in every frame, never a round beetle. From behind we see the lantern glowing through its folded clear wings and the back of its capped head, no face.",
  "anadon": " The creature, the same in all four frames: A big proud mallard drake, round and cartoonish, standing upright: a green head, a yellow bill, a white collar, a chestnut chest, a grey body, orange webbed feet, the top half of a white eggshell on its head like a crown, and both wings hanging from its shoulders to the ground like a long cape, grey outside and blue inside. From behind we see the grey cape of its wings from behind and the eggshell crown on the back of its green head, no face.",
  "avutarca": " The creature, the same in all four frames: An enormous great bustard, broad like a loaf and wider than tall, on two short thick legs, with a thick neck, a small pale grey head and two huge sweeps of pale whiskers like wheat sheaves; its back and folded wings are a patchwork of rectangular fields in stubble gold, brown and dark earth ruled with furrows; a rust chest, a white belly, a short low tail that is never a fan. From behind we see the patchwork of fields across its broad back, its short low tail and the back of its small head with the whiskers showing on both sides, no face.",
  "castanazo": " The creature, the same in all four frames: A big round glossy chestnut-brown roast chestnut with a pale tan patch, big dark eyes and rosy cheeks, sitting in a small round black iron roasting drum on three short iron feet with a row of holes glowing orange, which is its lower half in every frame; a glowing cross-shaped cut on its forehead, two toasted brown husk halves on its shoulders like round shoulder pads, a tilted cone of plain brown paper for a hat, two short stubby arms, one with a small iron scoop, and a wisp of steam. It hops and tilts in its drum and never leaves it: no legs of its own, no green spikes, never a muscular biped. From behind we see its round brown back, the two husk shoulder pads, the paper cone and the iron drum with its glowing holes, no face.",
  "cubitin": " The creature, the same in all four frames: A plain tall straight soda tumbler of clear glass filled with dark brown fizzy cola soda with bubbles, a red and white striped drinking straw leaning out on one side and a round slice of yellow lemon on its rim on the other; at the top, half above the rim, one large pale blue ice cube with rounded corners that carries the face: two big round innocent dark eyes and a tiny smile; two small plain ice cubes float lower in the drink. The glass has no face, arms or legs. The whole glass leans and hops; the drink splashes a little at the rim and nothing spills out of the frame; the cube stays in the glass. A soft drink for children. From behind we see the back of the tall glass of dark brown soda with its bubbles, the striped straw leaning out on one side and the slice of yellow lemon on the rim on the other, and the plain back of the pale blue ice cube above the rim, with no face.",
  "galletin": " The creature, the same in all four frames: A low squat straight-sided glass tumbler, wider than tall, full to the brim of creamy white milk so that it looks solid white; the face is on the milk at the front: two closed happy eyes like upturned arcs, round pink cheeks, a small blissful smile and a milk moustache; out of the top stick three large round thin golden tea biscuits with a ring of tiny dots near the edge and a blank middle, and a fourth lies tilted on top like a beret; two small splashes of milk at the sides of the rim like tiny hands. The whole glass leans and hops; the milk splashes a little and nothing spills out of the frame; when it is hit its biscuit hat jumps up above it and is caught again. No letters on the biscuits. From behind we see the back of the squat white glass of milk with the three round golden dotted biscuits standing out of it and the fourth on top like a beret, and the two small milk splashes at the rim, no face.",
  "mapillo": " The creature, the same in all four frames: A small cheeky raccoon cub with plain soft grey fur, a cream muzzle and belly, the natural dark mask of a raccoon round two big shining eyes, small round ears and a short fluffy tail with two soft dark rings, holding a shiny silver teaspoon in its paws. In these frames it stands on its own with no heap in front of it. No stripes or zigzags on its body, no tongue showing, no spiky fur. To attack it swipes with the teaspoon. From behind we see its plain grey back and the back of its round head with the two small ears, its fluffy ringed tail, and the silver teaspoon held out to one side, no face.",
  "mapachorro": " The creature, the same in all four frames: A big burly raccoon standing upright, with a barrel chest and broad cream belly, plain soft grey fur, the natural dark mask round its eyes, small round ears, a silver teaspoon tucked behind one ear and a thick fluffy tail with soft dark rings, pushing with both paws a big wire shopping trolley heaped with a table lamp with a cream shade, a brown boot and a blue and white checked tile. The trolley is in every frame and nothing falls out of the frame; to attack it rams the trolley forward. No stripes or zigzags on its body, no tongue showing, no spiky fur. From behind we see its broad plain grey back, the back of its head with the two small ears and the teaspoon behind one, its thick ringed tail, and beyond it the wire trolley it pushes with the lamp, the boot and the tile heaped in it, no face.",
  "dudu": " It is the same small rag rabbit in all four frames, a soft toy of cloth: from behind we see the back of its big round warm cream head, the backs of its two short hanging cream ears, its two short cream arms held out at the sides, and the back panel of its blanket body, which is plain slate blue-grey with no dots, and below it the four long knotted tails, one navy and cream striped, one grey, one charcoal, one cream with mustard dots. No face, no nose, no label, no tag.",
  "dudurrey": " It is the same rag rabbit king in all four frames, a soft toy of cloth: from behind we see the back of its big round warm cream head with the two cream ears standing up and the small crooked gold crown between them, the two ends of the navy and cream striped bow showing at the sides of its neck, and the outside of its long cape, plain slate blue-grey, falling from its shoulders to the ground and trailing; only where the cape swings open at its edge does a strip of the deep navy starry lining show. Two knotted feet below, one striped and one charcoal. No face, no nose, no label, no tag.",
  "pelotazo": " The creature, the same in all four frames: a round classic football of ivory-white panels with dark navy pentagons that is head and belly in one, one eyebrow raised, short arms in tan leather gloves, short legs in tan leather boots. From behind we see only the back of the ball, ivory with several whole navy pentagons and pale seams, the two gloves at its sides and the heels of its boots: no face, no eyes, no mouth. It attacks by flying off like a kicked ball. No gold glint.",
  "derrapon": " The creature, the same in all four frames: a wide fat black tyre with one turquoise ring round its side, a pale silver-grey face in the hub, two short black arms with orange gloves, two short black legs with orange shoes. From behind we see the wide black tread of the tyre with a few simple grooves, only a thin edge of its turquoise ring at the left, the back of its orange gloves and shoes: no face. To attack it leans hard over to the left in a skid, shoes braced sideways, with one small solid grey puff touching its rear shoe; no smoke in the other frames.",
  "encajon": " The creature, the same in all four frames: a sturdy fellow of big plain building blocks: a square blue head block, a small red pitched roof on it, a cream house-front chest, one green arm and one orange arm ending in plain mittens, one blue leg and one yellow leg, and one loose yellow block. No round studs anywhere, no claw hands. From behind we see the plain back of the blue head block, the other slope of the red roof, a plain cream back with one small square window and a tongue-and-groove seam, the backs of its arms and legs; the green arm is on the left and holds the yellow block. No face, no door.",
  "tumbon": " The creature, the same in all four frames: a plump burgundy recliner armchair come alive, its tall padded backrest its head, rolled armrests, padded arms, two short burgundy legs in mustard-yellow slippers resting on its footrest, a small cream cushion beside its head, little wooden feet. From behind we see the tall plain padded burgundy back of the armchair, smooth with one seam and a few buttons, the ends of the rolled armrests at its sides, the little wooden feet, the cream cushion peeping out at the left of the top, and just the mustard tips of its slippers out in front at the left: no face. To attack it snaps upright and its slippers kick up high beyond it at the left.",
  "relaton": " The creature, the same in all four frames: a stand microphone with a big round silver mesh head, violet headphones with a band over the top, a slim slate-blue body on a round flat base with two small feet, two thin slate-blue arms, and one long violet cable from its back as a tail, ending in a silver plug. From behind we see the plain back of the round mesh head with the headphone band over the top and a violet pad at each side, the slim slate-blue body, and the violet cable leaving the middle of its back toward us and curling out to the right with its silver plug: no face, no eyes, no mouth. To attack it leans far forward to the upper left with both arms flung wide.",
  "palosaurio": " The creature, the same in all four frames: a plump moss-green dinosaur with a cream-yellow belly, a crest of pale green buds along the top of its head and brown bark on its shoulders. Its ONE long tail is green skin where it leaves the body and turns halfway into a knotted brown wooden stick with a forked tip and two green leaves; there is never a separate stick and never a second tail. From behind we see its broad green back with a small cloak of rough brown bark over the shoulders, the crest of buds down the back of its head, and nearest to us the root of its one green tail, which curls round to the right, turns into the knotted wooden stick and rises beside it with its fork and two leaves: no face. To attack it swings that same tail round to the left, wooden end first.",
  "algodogo": " The creature, the same in all four frames: a big fluffy cream-white dog made of soft puffs, long hanging pale cream ears, a big round cotton puff of a tail, one blade of green grass in the coat of its chest. No collar, no spikes. From behind we see its broad fluffy white back, the back of its puffy head with the two long pale cream ears hanging at the sides, and nearest to us its big round cotton tail held up: no face, no eyes, no nose, no tongue, no blade of grass.",
  "piruetina": " The creature, the same in all four frames: a wooden spinning top: a round honey-wood head with a coral band round it and a knob on top, slim wooden arms, a wide body with coral, teal and gold painted bands narrowing to ONE metal point, no legs, and one long gold ribbon sweeping round its waist. From behind we see the smooth back of its wooden head with the coral band running round it and the knob on top, its slim arms raised, the painted bands of its body and the gold ribbon round its waist: no face. To attack it leans far to the left spinning, arms stretched out wide.",
}
## Creatures whose back must not stand taller than their front picture: open wings and round bodies seen from behind are
## taller than wide, and scaling by the longer side would blow them up.
NO_TALLER = {"cernillo", "planeon", "mangaviento", "pelotazo", "derrapon"}
## Creatures of one colour with a few small marks of another: their back is cut in their front picture's own colours
## first, or the cut of the palette would lose the marks.
FRONT_COLOURS = {"ballenares", "praderon", "dudu", "dudurrey", "chupetoso", "pelotazo", "derrapon", "encajon", "tumbon", "relaton", "palosaurio", "algodogo", "piruetina"}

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
        if name in FRONT_COLOURS:
            own = [c for _, c in picture.convert("RGB").getcolors(4096) or []][:40]
            extra = image.convert("RGB").quantize(16, method=Image.MEDIANCUT, dither=Image.Dither.NONE).getpalette()[:48]
            both_sets = own + [tuple(extra[i:i + 3]) for i in range(0, 48, 3)]
            palette = Image.new("P", (1, 1))
            palette.putpalette([v for c in both_sets for v in c] + [0] * (768 - 3 * len(both_sets)))
            colours = image.convert("RGB").quantize(palette=palette, dither=Image.Dither.NONE)
            return Image.merge("RGBA", (*colours.convert("RGB").split(), image.getchannel("A")))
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
