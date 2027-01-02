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
  "birretin": " The creature, the same in all four frames: A floating academic cap with no body under it: a square flat black mortarboard, a short round black crown beneath it, a fringe of pale blue threads hanging all round like the tentacles of a small jellyfish, one golden tassel, and exactly two round glowing eyes in the shadow under the board. It hovers in every frame: no chick, no head, no arms, no legs.",
  "raposin": " The creature, the same in all four frames: A fox cub with a tawny coat dusted white as if it had rolled in flour, big ears, a short tail whose tip is one clear crystal shard. It leaves white paw prints.",
  "raposal": " The creature, the same in all four frames: A lean grown fox with an orange head, big pointed ears and a cream muzzle; from the shoulders back its coat is covered in cracked matt white plaster with orange showing through the cracks, its paws are white, and its tail is a fan of five pale blue-green crystal blades. No dark mask, no black legs, no grey.",
  "yesin": " The creature, the same in all four frames: A rounded lump of chalk-white gypsum, like a pebble with two sleepy eyes; it leaves a white streak where it drags itself. No arms.",
  "cristalejo": " The creature, the same in all four frames: An upright rounded chalk-white lump of gypsum with a sleepy face low on its front, two stub feet and no arms, carrying five large flat honey-amber crystal plates on its back and the top of its head. It is a lump of rock: never an animal, no tail, no snout, no ears.",
  "rosayeso": " The creature, the same in all four frames: A \"desert rose\": a low rosette of curved sand-coloured crystal blades arranged like petals round a small calm face. It sits rather than stands.",
  "miliarin": " The creature, the same in all four frames: An old roadside milestone that walks: a tall leaning cylinder of pale granite with a domed top and a red painted band round it, on a wide square stone foot with two small stone feet under it, and a worn tablet with no letters above its two small eyes. No arms, no moss. No numbers, no letters.",
  "retrasin": " The creature, the same in all four frames: A small round platform clock on two short legs, cream face with dots for hours, the two hands drooping to twenty-five to five like a sad moustache, sleepy eyes above them. No numbers on the face.",
  "adelanton": " The creature, the same in all four frames: A sleek clock with a bright yellow rim, hands swept forward to five to, a seconds hand like a small bolt of lightning, long legs caught in mid-stride. No numbers on the face.",
  "paradon": " The creature, the same in all four frames: A fat square clock half sunk in a block of concrete, both hands on twelve, a cobweb in one corner, heavy eyelids. No numbers on the face.",
  "retrason": " The creature, the same in all four frames: A tall thin two-faced clock on a post, dark blue, each face showing a different wrong time, a small red lamp lit on top. No words on it. No numbers on the faces.",
  "charquin": " The creature, the same in all four frames: A plump tadpole with a clay-coloured back cracked like dry mud, asleep in a puddle no bigger than itself, a single blade of reed stuck to its head.",
  "ninfilla": " The creature, the same in all four frames: A dragonfly nymph: a stubby, flat, armoured pond-green water insect in four hard segments, with six thin jointed legs, a very wide head with two huge round eyes at its corners, and three flat leaf-shaped gills fanned out at its end. No fur, no whiskers, never an otter or a seal.",
  "libelin": " The creature, the same in all four frames: A slim young dragonfly, pale and still damp, its four wings crumpled like wet paper, clinging to a reed; eyes too big for its head. A few tiny yellow-white sparks jump along the edges of its wings, and a first band of electric blue and yellow shows on its body.",
  "libelulon": " The creature, the same in all four frames: A large dragonfly with a body banded electric blue and yellow like a live cable, four long glassy wings that shimmer pink to green, eyes like two domes of honeycomb. It hovers level, never looping.",
  "gravilla": " The creature, the same in all four frames: A handful of wet rounded river pebbles in greys and ochres stuck together, the largest carrying two eyes; it rattles when it walks.",
  "graveron": " The creature, the same in all four frames: A walking pond, low and wide like a round table: a thick ring of loose rounded river cobbles in greys, ochres, cream and tan, holding a small lagoon of blue-green water with a strip of gravel beach, two reeds and one tiny white duck, seen a little from above; its face is low on the front of the ring, and it walks on four very short stumps of stacked pebbles. No arms, no hands, no head above the ring in any frame: never a golem or a turtle. To attack it tips forward and splashes; it never stands up on two legs.",
  "alcionin": " The creature, the same in all four frames: A kingfisher chick with a huge black dagger beak longer than its head: cobalt-blue head and wings with pale turquoise dots, orange belly and cheek, white throat, red feet and a very short stub of a tail. No crest, no curl, no long tail.",
  "cubillo": " The creature, the same in all four frames: A child's plastic beach bucket, bright blue, brim-full of water that slops as it hops; two eyes on the side, the handle up like a quiff.",
  "barrenon": " The creature, the same in all four frames: A dented zinc washtub with two handles like ears, a wave always about to go over its rim, a rubber duck riding in it that is not part of the creature and looks worried.",
  "bocarriega": " The creature, the same in all four frames: A squat street hydrant of red-painted iron and worn brass, cap pushed back like a beret, two brass outlets as fists, water standing in a fan behind it like a peacock's tail of spray.",
  "garabato": " The creature, the same in all four frames: A graffiti doodle made only of thick black spray-paint lines with a thin fluorescent green edge: a short thick tilted swipe of black paint for a head, with two round white eyes side by side, joined to a body that is one line scribbled in a loose zigzag, two line arms ending in arrow tips, and three thick paint drips for legs, each ending in a drop; a small chip of grey brick on its zigzag. Flat like a drawing standing up, in every frame: never a ball, never solid, no curls.",
  "grafiton": " The creature, the same in all four frames: A big rounded bubble-letter shape (no real letter) in black with a fluorescent green and pink outline that glows, arrow tips for hands, a halo of spray dots, drips for feet. The shape spells nothing: no letter, no word, no tag.",
  "atardecin": " The creature, the same in all four frames: A small round cloud lit from below: rose on top, burning orange underneath, two half-closed contented eyes, a wisp of a tail going violet.",
  "churrin": " The creature, the same in all four frames: A loop of freshly fried ridged dough, golden, tied in a knot like a ribbon, steam rising, two bright eyes on the knot and a dusting of sugar like freckles.",
  "porrazo": " The creature, the same in all four frames: One very thick straight stick of ridged golden-brown fried dough standing upright, three times as tall as it is wide, with a scowling face half way up, two short thick arms and two stubby legs. No paper, no wrapping, no cone. Its top end is cut off flat and a little slanted in every frame, like a stick of dough sliced with a knife, never rounded. To attack it swings its whole body forward like a club.",
  "caballitin": " The creature, the same in all four frames: A small carousel horse come off its ride: cream paint a little chipped, a red saddle, a golden twisted pole still through its back, which it carries proudly like a lance.",
  "tiovivon": " The creature, the same in all four frames: A whole small carousel walking on its base: a striped red and cream canopy for a hat, a ring of warm bulbs (three of them out), four tiny empty horses going round its middle, a sleepy fairground face on the central drum. Its ring of warm bulbs is its pride: bright yellow-white lights with small sparks between them.",
  "escobruja": " The creature, the same in all four frames: A witch's broom flying by itself: a crooked handle with a knot for an eye, bristles of straw blown back like hair, a small purple rag tied on that flutters like a cape. No witch.",
  "cuartillo": " It is a folded sheet of cream paper with a face on it in all four frames, with no arms and two tiny paper feet; to attack it flaps forward with its mouth open. No letters.",
  "incunablo": " It is an open flying book in all four frames, its leather covers beating like wings, a face on its pages and a red ribbon tail; it has no arms or legs. To attack it swoops forward with its mouth open. No letters.",
  "espartin": " It is a tied tuft of straw-yellow grass with two eyes in all four frames, with no arms; to attack it leans forward and whips its top blades.",
  "alpargaton": " The creature, the same in all four frames: A long flat espadrille lying on its thick sole of coiled straw-yellow rope, with a low cream canvas upper, its face on the toe cap, and two long dark blue ribbons rising from the heel as its arms. Wider than tall in every frame: never a boot, never standing on its heel. To attack it lashes a ribbon forward.",
  "chicharrin": " It is a round pale cicada nymph with big red eyes, tiny clear wings and a glowing orange belly in all four frames.",
  "achicharron": " It is an upright brown cicada with a glowing orange belly and long folded wings in all four frames.",
  "caniculon": " The creature, the same in all four frames: A sunny cicada with a wide flat head and two red eyes far apart, a light sand-gold body with no stripes, a yellow-orange sun disc on its chest, and four long clear wings veined and rimmed in orange, held open to both sides in all four frames, never folded, never dark.",
  "juncalin": " It is one bulrush in all four frames: a brown velvet head with a face on a thin green stalk with two leaf arms, rooted in a tiny puddle; it has no legs. To attack it bends forward like a whip and butts with its head.",
  "espadanon": " It is a brown bulrush head with a white fluffy wig, long green sword leaves and a ball of mud for a base in all four frames; to attack it swings a leaf forward like a sword.",
  "altavocin": " It is a small cream and orange speaker box with a round grille mouth, knob eyes, a carry handle and a wire tail in all four frames; no sparks, no notes, no sound rings. To attack it leans forward with its grille mouth wide.",
  "bafleton": " It is a tall black speaker cabinet on castor wheels with two round grilles, red eyes and two cable arms in all four frames; no sound rings. To attack it leans forward and thrusts a cable arm.",
  "cortadon": " It is made of banded layered rock in all four frames, never of feathers, and keeps its grass collar and pale bald head. It stays perched upright on its two feet; to attack it leans forward and thrusts its head and beak out.",
  "teselonte": " It is a round fish of mosaic tiles floating in the air in all four frames, with no legs and no arms; to attack it darts forward with its mouth open, and the tiles stay in neat rows.",
  "alcarrion": " It is a huge hairless clay boar with a ridge of pale crystal blades on its back and a few small plants in all four frames. At rest it lies down; to attack it heaves up onto its short legs and thrusts its crystal tusks forward. It never loses its crystals.",
  "avutarca": " The creature, the same in all four frames: An enormous great bustard, broad like a loaf and wider than tall, on two short thick legs, with a thick neck, a small pale grey head and two huge sweeps of pale whiskers like wheat sheaves; its back and folded wings are a patchwork of rectangular fields in stubble gold, brown and dark earth ruled with furrows; a rust chest, a white belly, a short low tail that is never a fan.",
  "martinebla": " It is a hunched short-necked heron standing on thin legs with its wings folded in all four frames, with one round red eye, two long white head plumes and wisps of white mist at its wing tips. It never spreads its wings; to attack it shoots its thick beak forward.",
  "sietelomas": " It is an immense lizard lying low on its belly in all four frames, with the row of green grassy hillocks on its back, violet flanks and its long tail curled round a small street lamp. It never stands upright and never loses its hills; to attack it lifts its broad head and lunges with its mouth open.",
  "mayriton": ' It is the same tall teal newt standing on four slender legs in all four frames, with its broad flat head held high; the fan of flint ribs glowing orange on each flank and the tail that turns into a curling sheet of pale-blue water stay in every frame. It attacks by sweeping the water of its tail forward over its back while the ribs flare brighter; when hurt it lowers its head and the ribs fold. It never stands on two legs. No flames on the head, no wings.',
  "cantanoche": " It is the same tall violet toad on four long legs in all four frames, with its wide toad's face and raised eyes; the huge bright globe of starry sky under its jaw, the two long comet ribbons above its eyes and the pointed mantle on its back stay in every frame. It attacks by swelling the globe even bigger and brighter with its head thrown back; when hurt it shrinks behind its mantle. No tongue, no wings.",
  "travesierpe": ' It is the same great legless snake in all four frames, one smooth midnight-blue body with no limbs, reared up with its head high; the golden track along its back and the crest of thin wire arcs with white sparks behind its head stay in every frame. It attacks by lunging its head forward and down, the crest sparking; when hurt it recoils with its head thrown back. No hood, no fangs, no forked tongue.',
  "ballenares": " It is the same great straw-gold whale rising out of the same wave of ripe wheat in all four frames: the wheat along the bottom, the two round straw bales on its back, the red-clay furrows of its throat, the small chaff spout with its poppy and the small white stork stay in every frame, and its mouth stays closed in all four. It winds up by sinking lower into the wheat with both long flippers drawn back. Its attack is a hug: it rises high out of the wheat and swings both long flippers wide open and forward to the left, as if to wrap its arms round someone, its eye closed in a smile. When hurt it tips back to the right, its eye squeezed shut and its flippers limp. No water, nothing blue, no teeth.",
  "praderon": " It is the same huge round fluffy brown hare in all four frames, with its cream ruff and belly, its round cream tail, one ear up and one folded, and the little bunch of meadow flowers at the base of the folded ear in every frame. It stays sweet in every frame: it winds up with puffed cheeks and a small closed smile, never a frown; it attacks by bouncing forward with its arms wide open for a hug and a happy open smile with no teeth; when hurt both ears drop and its eyes are shut, its mouth a small round o. No teeth, no angry brows, no mud, no drips.",
  "chupetoso": (" It is the same tiny dummy that is a bear cub in all four frames: the honey face, the chequered shield behind it with a "
    "lobe at each side and a small hole in each, the two tiny ears on top, the cream ring below with the two paws on it and the "
    "small sleepy bubble stay in every frame, and nothing large ever stands on top of its head. It never leaves its ring: it winds up "
    "by rocking back on it with its eyes shut, strikes by rocking forward with a finger-sized paw to its mouth as if hushing, and when "
    "hit it tips over backwards on the ring, eyes two small crosses, the bubble popped."),
  "huchin": (" It is a round clay jar on two short legs in all four frames: no snout, no ears, no tail, no lid; the coin slot "
    "stays on top and the cork stays in its belly. It sways and hops on its short legs, it never opens."),
  "tortillin": (" It stays sitting on its small white plate in all four frames, the plate under it like a saucer, and the "
    "wisp of steam stays above it; it leans and hops on the plate but never leaves it."),
  "estelilla": (" It is a long flat streak of cloud in all four frames, about three times as wide as it is tall: it never coils, curls up, bunches into a heap or rears up on its tail, and it has no segments. Winding up, it draws back and stretches longer and thinner; attacking, it shoots forward to the left like a gust; hit, it bends into a shallow arc with its tail flicked up."),
  "tejagato": " The creature, the same in all four frames: A big charcoal-grey cat on all four legs whose back is a ridge of overlapping terracotta roof tiles from neck to tail, and whose upright tail is a small square brick chimney with a wisp of white smoke; amber eyes, one white sock. The tiled back and the chimney tail are there in every frame.",
  "aceitun": " The creature, the same in all four frames: A small glossy olive-green olive lying on its side, wider than tall, with two big eyes, tiny arms and feet, and one long narrow silver-green leaf swept back from a short stalk at one end. Never a pear, an apple or a lime.",
  "vencejin": " The creature, the same in all four frames: A round sooty-brown swift chick with a cream throat, a tiny black beak and huge eyes, and two stiff narrow sickle-shaped feathered wings far too long for it, held crossed over its back like open scissors. The wings are stiff feathered blades in every frame: never limp, never tentacles or flippers.",
  "farolera": " The creature, the same in all four frames: A tall upright firefly beetle whose long body is a street lantern: a six-sided cage of dark iron bars with panes of warm yellow glass and a small flame inside, a small dark teal head with two feelers ending in lights under a little pointed iron cap, two thin arms, and narrow clear wings folded down its back. Taller than wide in every frame, never a round beetle.",
  "planeon": " The creature, the same in all four frames: A young slate blue-grey falcon gliding, with a big round head, a white face and belly, a short plain grey tail and two very long straight stiff wings held flat like a sailplane's, one orange-and-white ring near each wing tip. It stays in the air with its wings spread and rigid in all four frames: never folded, never flapping, never standing on the ground. No windsock, no striped tail, no brown.",
  "anadon": " The creature, the same in all four frames: A big proud mallard drake, round and cartoonish, standing upright: a green head, a yellow bill, a white collar, a chestnut chest, a grey body, orange webbed feet, the top half of a white eggshell on its head like a crown, and both wings hanging from its shoulders to the ground like a long cape, grey outside and blue inside.",
  "castanazo": " The creature, the same in all four frames: A big round glossy chestnut-brown roast chestnut with a pale tan patch, big dark eyes and rosy cheeks, sitting in a small round black iron roasting drum on three short iron feet with a row of holes glowing orange, which is its lower half in every frame; a glowing cross-shaped cut on its forehead, two toasted brown husk halves on its shoulders like round shoulder pads, a tilted cone of plain brown paper for a hat, two short stubby arms, one with a small iron scoop, and a wisp of steam. It hops and tilts in its drum and never leaves it: no legs of its own, no green spikes, never a muscular biped.",
  "cubitin": " The creature, the same in all four frames: A plain tall straight soda tumbler of clear glass filled with dark brown fizzy cola soda with bubbles, a red and white striped drinking straw leaning out on one side and a round slice of yellow lemon on its rim on the other; at the top, half above the rim, one large pale blue ice cube with rounded corners that carries the face: two big round innocent dark eyes and a tiny smile; two small plain ice cubes float lower in the drink. The glass has no face, arms or legs. The whole glass leans and hops; the drink splashes a little at the rim and nothing spills out of the frame; the cube stays in the glass. A soft drink for children.",
  "galletin": " The creature, the same in all four frames: A low squat straight-sided glass tumbler, wider than tall, full to the brim of creamy white milk so that it looks solid white; the face is on the milk at the front: two closed happy eyes like upturned arcs, round pink cheeks, a small blissful smile and a milk moustache; out of the top stick three large round thin golden tea biscuits with a ring of tiny dots near the edge and a blank middle, and a fourth lies tilted on top like a beret; two small splashes of milk at the sides of the rim like tiny hands. The whole glass leans and hops; the milk splashes a little and nothing spills out of the frame; when it is hit its biscuit hat jumps up above it and is caught again. No letters on the biscuits.",
  "mapillo": " The creature, the same in all four frames: A small cheeky raccoon cub with plain soft grey fur, a cream muzzle and belly, the natural dark mask of a raccoon round two big shining eyes, small round ears and a short fluffy tail with two soft dark rings, holding a shiny silver teaspoon in its paws. In these frames it stands on its own with no heap in front of it. No stripes or zigzags on its body, no tongue showing, no spiky fur. To attack it swipes with the teaspoon.",
  "mapachorro": " The creature, the same in all four frames: A big burly raccoon standing upright, with a barrel chest and broad cream belly, plain soft grey fur, the natural dark mask round its eyes, small round ears, a silver teaspoon tucked behind one ear and a thick fluffy tail with soft dark rings, pushing with both paws a big wire shopping trolley heaped with a table lamp with a cream shade, a brown boot and a blue and white checked tile. The trolley is in every frame and nothing falls out of the frame; to attack it rams the trolley forward. No stripes or zigzags on its body, no tongue showing, no spiky fur.",
  "dudu": " It is the same small rag rabbit in all four frames, a soft toy of cloth: the big round warm cream head with the big round caramel-brown nose high in the middle of the face, two tiny dark eyes, short hanging cream ears, two short cream arms, the blanket body cream with mustard-yellow dots in front and slate blue-grey at the sides, and the four long knotted tails hanging below, one navy and cream striped, one grey, one charcoal, one cream with dots, there in every frame. Its mouth is one thin dark curved line and never opens: it winds up by hugging its own blanket tight, it attacks by flinging both arms wide and bumping forward nose first, and when hit its ears fly up and its eyes are two small shut lines. No teeth, no open mouth, no angry brows, no label, no tag.",
  "dudurrey": " It is the same rag rabbit king in all four frames, a soft toy of cloth: the big round warm cream head with the big round caramel-brown nose, two tiny dark eyes, two cream ears standing up, the small crooked gold crown, the navy and cream striped bow at its neck, the long slate blue-grey cape with the deep navy night sky and its mustard stars inside, and the two knotted feet, one striped and one charcoal, there in every frame. Its mouth is one thin dark curved line and never opens: it winds up by gathering the cape round itself, it attacks by sweeping the cape wide open forward so the starry lining shows, and when hit the crown tips further and its eyes are two small shut lines. No teeth, no open mouth, no angry brows, no label, no tag.",
  "pelotazo": " The creature, the same in all four frames: a round classic football of ivory-white panels with dark navy pentagons that is head and belly in one, one eyebrow raised, short arms in tan leather gloves, short legs in tan leather boots. It winds up by crouching low like a spring, one boot drawn back and a sly grin; its attack is to shoot itself: it flies to the left like a kicked ball, its whole round body tilted forward and off the ground, arms and boots trailing behind it, a daring open grin; when hit it wobbles back with one side dented in, eyes squeezed shut. Its hands are empty: no gold glint in any frame.",
  "derrapon": " The creature, the same in all four frames: a wide fat black tyre with one turquoise ring round its side, a pale silver-grey face in the hub, two short black arms with orange gloves, two short black legs with orange shoes. It winds up standing back on its heels, fists drawn in; its attack is a skid: the whole tyre leans hard over to the left, almost lying down, both orange shoes braced out in front sideways, fists gripping a wheel that is not there, mouth open in a shout, one small solid puff of pale grey smoke touching its rear shoe as in the reference; when hit it bounces back upright, eyes squeezed shut. The tongue is pink. No loose smoke.",
  "encajon": " The creature, the same in all four frames: a sturdy fellow of big plain building blocks: a square blue head block, a small red pitched roof on it, a cream house-front chest, one green arm and one orange arm ending in plain mittens, one blue leg and one yellow leg, and one loose yellow block. No round studs anywhere, no claw hands. It winds up by lifting the loose yellow block high over its head in the green hand; it attacks by stomping forward to the left and thrusting the yellow block out in front of it, mouth wide open and happy; when hit its roof and its blocks jolt a little out of line, still touching each other, eyes squeezed shut. The door and windows stay on its chest.",
  "tumbon": " The creature, the same in all four frames: a plump burgundy recliner armchair come alive, its tall padded backrest its head, rolled armrests, padded arms, two short burgundy legs in mustard-yellow slippers resting on its footrest, a small cream cushion beside its head, little wooden feet. It winds up by sinking back deeper into itself with its feet drawn in, cheeks puffed; its attack is to snap upright and kick its footrest straight up and out to the left, both mustard slippers flying high in front of it and staying on its feet, mouth open in a big lazy laugh; when hit it tips back to the right on its rear wooden feet, eyes squeezed shut. Nobody sits in it: the face is on the backrest.",
  "relaton": " The creature, the same in all four frames: a stand microphone with a big round silver mesh head, violet headphones with a band over the top, a slim slate-blue body on a round flat base with two small feet, two thin slate-blue arms, and one long violet cable from its back as a tail, ending in a silver plug. It winds up by breathing in, leaning back with its chest out, its mouth shut and its cheeks full; its attack is a shout: it leans far forward to the left with both arms flung wide and its mouth enormously open, dark red with a pink tongue, taking up most of its face; when hit it bends back to the right on its stand, eyes squeezed shut, its headphones slipping. No sound rings, no notes, no letters.",
  "palosaurio": " The creature, the same in all four frames: a plump moss-green dinosaur with a cream-yellow belly, a crest of pale green buds along the top of its head and brown bark on its shoulders. Its ONE long tail is green skin where it leaves the body and turns halfway into a knotted brown wooden stick with a forked tip and two green leaves; there is never a separate stick and never a second tail. At rest it hugs the wooden end of its own tail. It winds up by turning a little and drawing its tail back behind it, wooden end raised; its attack is a swing of its tail: the whole tail sweeps round in front of it to the left like a bat, the green half joined to its body and the wooden end with its two leaves out at the far left, its mouth open in a proud shout without teeth; when hit it flinches back hugging its own tail tight, eyes squeezed shut.",
  "algodogo": " The creature, the same in all four frames: a big fluffy cream-white dog made of soft puffs, long hanging pale cream ears, a big round cotton puff of a tail, one blade of green grass in the coat of its chest. No collar, no spikes. It winds up crouched playfully with its chest down and its tail up; it attacks by bounding forward to the left with both front paws out and a wide happy open mouth, pink tongue out, no teeth, as if to jump on a friend; when hit it sits back with its ears flying and its eyes squeezed shut. Never fierce: no frown, no growl.",
  "piruetina": " The creature, the same in all four frames: a wooden spinning top: a round honey-wood head with a coral band round it and a knob on top, slim wooden arms, a wide body with coral, teal and gold painted bands narrowing to ONE metal point, no legs, and one long gold ribbon sweeping round its waist. It winds up by twisting round itself, leaning back with its arms wrapped round its body and the ribbon wound tight; its attack is a spin: it leans far over to the left whirling on its point, arms stretched out wide to both sides, the gold ribbon flying in one big loop round it, mouth open and laughing; when hit it totters back to the right, tilted on its point, arms up for balance, eyes squeezed shut. The ribbon always touches its body.",
  "patty": " The creature, the same in all four frames: a small plush rabbit with fluffy pale powder-blue fur, a big round head larger than her body, two VERY long broad floppy ears as long as her whole body, pale blue outside and cream inside, and a loose cream dress to her feet with a few small stars in pale blue and warm grey, two round blue paws and two round blue feet. Two round black eyes, a cream oval patch round a tiny stitched y of a nose and mouth. She winds up by gathering both long ears in her arms and leaning back, eyes bright; her attack is a swing of her ears: she leans forward to the left and both long ears sweep round in front of her to the left, stretched out straight like two long soft scarves, still growing from the top of her head, with a small open happy mouth; when hit she tips back to the right, her ears flying up behind her and her eyes squeezed shut. Always sweet: no frown, no angry brows, no teeth.",
  "pattyreina": " The creature, the same in all four frames: a tall pale powder-blue plush rabbit, her two long ears tied up on top of her head in one big bow of two open loops with one small gold star at the knot, the ends of the ears falling at both sides of her head, cream inside, and a full EMERALD GREEN gown with long sleeves, small cream five-point stars and a cream band along the hem, two round blue feet. No crown, no cape, no armour, no shoulder plate, no weapon. Two round black eyes, a cream oval patch round a tiny stitched nose and a small smile. She winds up by drawing back and gathering her skirt in both paws, chin up, with a calm sure look; her attack is one brave step forward to the left, one paw stretched out ahead of her, the starry green skirt swirling out wide behind her to the right in one big curve, a warm open smile; when hit she sways back to the right with one paw to her chest and her eyes squeezed shut, the bow of ears tilting. Brave and kind: no frown, no angry brows, no teeth.",
  "tortugon": " The creature, the same in all four frames: a big heavy giant tortoise of long ago, pale sandy-brown stone skin, a very tall domed shell of large plain plates in warm ochre and brown, each plate edged in cream, four thick column legs, a short thick neck and a wide round head with a blunt beak. It was put together from a fossil: ONE cream-white bone, shaped like a plain dumb-bell, sits on the front of its shell the wrong way round, sticking up crooked where no bone goes. The bone stays in the same place and at the same crooked angle in every frame. It winds up by drawing its head half into its shell and sitting back on its hind legs; its attack is a heavy push: the whole shell thrust forward to the left, front legs braced wide, head out and mouth open; when hit it pulls its head in up to the eyes, shell tilted back to the right. Slow and solid: it never stands upright and never leaves the ground.",
  "legajin": " The creature, the same in all four frames: a small thick bundle of old papers come alive, a squat block of many cream and pale-yellow sheets with wavy uneven edges, one broad bright RED ribbon tied round its middle and knotted in a small bow on top, two short dark-brown legs and two stubby paper arms. The ribbon and its bow are whole in every frame. It winds up by hunching down and bristling, its sheets fanning out a little at the edges; its attack is a hop forward to the left with its paper mouth wide open to nip; when hit its block slips sideways like a pushed pile, one sheet sticking out, eyes squeezed shut. No loose sheets flying, no letters.",
  "legajon": " The creature, the same in all four frames: a big tall bundle of old papers come alive, a broad tower of hundreds of cream and pale-yellow sheets in three thick uneven blocks, one broad bright RED ribbon crossed round it both ways and knotted in a large bow on top, a few sheets sticking out at its sides like a ruff, two thick paper arms made of folded files and two short dark-brown legs. The ribbon and its bow are whole in every frame. It winds up by leaning back with both arms raised, its blocks opening a little so that the pale light shows between them; its attack is to slam both arms down and forward to the left, like stamping a paper with its whole weight, mouth open; when hit its three blocks slip out of line with each other, arms wide, eyes squeezed shut. No loose sheets flying, no letters, no glow.",
}

## Poses drawn too upright: pose (0 to 2) -> how many degrees it is tipped to the left before it is cut, and how many
## pixels it is lifted off the ground.
TILT = {"pelotazo": {1: (24, 7)}, "derrapon": {1: (20, 0)}}
## Creatures whose sheet drew the poses smaller than the one at rest: how much larger they are cut.
LARGER = {"pelotazo": 1.12}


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
    scale = (box[3] - box[1]) / rest.height * LARGER.get(name, 1)
    # The picture is centred on its width, not on its feet: a pose leans as far as it does.
    lean = feet(rest) - rest.width / 2
    small, lifts = [], []
    for index, pose in enumerate(poses):
        tip, lift = TILT.get(name, {}).get(index, (0, 0))
        lifts.append(lift)
        if tip:
            pose = pose.rotate(tip, Image.BICUBIC, expand=True)
            pose = pose.crop(pose.getchannel("A").point(lambda a: 255 if a > 120 else 0).getbbox())
        size = (max(1, round(pose.width * scale)), max(1, round(pose.height * scale)))
        shrunk = pose.resize(size, Image.LANCZOS)
        shrunk.putalpha(shrunk.getchannel("A").point(lambda a: 255 if a > 110 else 0))
        small.append((shrunk, round((feet(pose) - lean) * scale)))
    half = max(max(stand, image.width - stand) for image, stand in small) + 1
    wide, tall = half * 2, max(image.height + lift for (image, _), lift in zip(small, lifts)) + 1
    strip = Image.new("RGBA", (wide * 3, tall), (0, 0, 0, 0))
    for index, (image, stand) in enumerate(small):
        strip.alpha_composite(image, (index * wide + half - stand, tall - image.height - lifts[index]))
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
