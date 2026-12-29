"""Creature sprites drawn by Gemini and snapped to a real 64x64 pixel grid, 96x96 for the legendaries and the Old
Ones of OLD_SCALE, into assets/creatures/.

  .venv/bin/python engine/lillomon/tools/art/creatures.py [--cut] [name...]   (no names: all; from the repo root)
Billed per image; --cut orders nothing and cuts again the raw pictures still in the temp folder. The mascot (REFERENCE) is the style reference of the others.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import plumage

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
## A later form that has left the baby's roundness, of any animal: said at the start of its brief, with nothing put before it.
LONGLEGS = ("A simplified cartoon creature, not a realistic animal: a few big simple shapes, smooth flat areas of colour, "
  "no drawn scale or feather detail. A teenager, halfway between a round baby and a grown-up: clearly longer or taller "
  "than the baby, a head about two fifths of its size, round eyes a little smaller than a baby's under a raised brow, a "
  "body that has stretched, limbs a little too long for it. Cheeky and sure of itself, still friendly. ")
BIG = ("A simplified cartoon creature, not a realistic animal: a few big simple shapes, smooth flat areas of colour, "
  "no drawn scale or feather detail. A grown-up, not a baby: its head is clearly smaller than its body, about a third of "
  "it, its eyes are smaller than a baby's and half lidded under a straight confident brow, a broad chest and thick strong "
  "limbs. Big and impressive, calm and self-assured, the one the small creatures look up to, never angry, never scary. ")
GROWN = ("A simplified cartoon creature, not a realistic animal: a few big simple shapes, smooth flat areas of colour, "
  "no drawn feather detail. A grown-up, not a baby: its head is clearly smaller than its body, about a third of its "
  "height, its eyes are smaller than a baby's and half lidded under a straight confident brow, it has real wings "
  "with long finger feathers, a broad chest and strong legs. It has attitude: cool, self-assured and a little "
  "cocky, the one the small creatures look up to, never angry, never scary. ")
KIN = ("The grown form of the reference parakeet, clearly the same family: bright leaf-green body, a pale grey face "
  "mask and pale grey belly, a bright saturated orange beak and orange feet, never brown, and a tail ending in a "
  "leaf. It has outgrown the reference's round baby shape: do not copy its proportions, its big head or its pose. ")
TEEN = ("A simplified cartoon creature, not a realistic animal: a few big simple shapes, smooth flat areas of colour, "
  "no drawn feather detail. A teenager, halfway between a round baby and a grown-up: taller than it is wide, a head "
  "about two fifths of its height, round eyes a little smaller than a baby's with a raised brow, a body that has "
  "stretched and slimmed, legs a little too long for it. Cheeky and sure of itself, still friendly. ")
## A creature with no body to make round: drawn with this in place of CUTE, cut like the others.
WISP = ("A simplified cartoon creature, not a realistic thing: a few big simple shapes, smooth flat areas of colour, "
  "large glossy eyes. Friendly and charming, a little dreamy. ")
## A quick or long animal with no baby's roundness: said at the start of its brief.
SLIM = ("A simplified cartoon creature, not a realistic animal: a few big simple shapes, smooth flat areas of colour, "
  "no fine feather or fur detail, large expressive eyes. Sure of itself and a little ridiculous, friendly. ")
FALCON = ("A simplified cartoon creature, not a realistic animal: a few big simple shapes, smooth flat areas of colour, "
  "no fine feather detail. A falcon, never an owl: a small flat head, a short hooked beak with a dark tip, a dark teardrop "
  "stripe under each eye, small keen eyes set on the sides of the head, a slim body, long pointed wings and a long narrow "
  "tail. No face disc, no round body, no big forward-facing eyes, no ear tufts, no crest. ")
# A legendary is drawn on a larger grid, so that it is bigger at everyone's pixel size, and with none
# of the roundness of the rest: one outline nobody else has, its element as what it is made of.
LEGEND_STYLE = ("Pixel art sprite of an original legendary creature for a 16-bit handheld monster-collecting RPG, battle front "
  "view, three-quarter pose facing left-front, whole body in frame and centred with empty margin around it. "
  "A majestic, awe-inspiring legendary beast, the rarest creature of the game: one bold idea readable from its "
  "silhouette alone, long flowing lines, a noble bearing with the head held high looking down at the viewer, "
  "narrow calm almond eyes with a small bright iris, a closed mouth and no smile; never cute, never round, never a baby. "
  "Only three colour families: a very dark body, one very bright accent and ONE glowing colour, with strong contrast "
  "of dark against bright. Its element is what its body is made of, not a decoration. Dark one-pixel outline in a "
  "deep navy, flat colours with two or three shading steps, crisp square pixels on a 96 by 96 grid, no "
  "anti-aliasing, no soft gradients, no blur, no glow haze outside the body, no text, no ground shadow, no background scenery, a single creature. "
  "An original design: it must not resemble any character from an existing game, film or series. ")
LEGEND_GRID = 96
# The Old Ones as they were first drawn, on the small grid: what the larger picture is drawn from.
OLD_DRAWN = Path(__file__).parent / "source" / "old_small"
## A legendary first drawn on more pixels than its grid holds, as it came out cut down to the grid: what it is drawn
## again from, at the grid's own pixel, with what the cutting spoilt said to the model.
FIRST_DRAWN = Path(__file__).parent / "source" / "first"
FIRST = {"ballenares": "the throat furrows are long unbroken parallel lines of red clay between cream ridges; the eye is small, dark and "
  "half closed under a curved lid, with one white highlight and a short smile line below it; each of the two straw bales is a round with "
  "a clear spiral on its end; a small spout of golden chaff and loose straws rises from the top of the head up to the red poppy; the "
  "stork is clean and whole: white body, black wing tip, red beak, two red legs."}
LEGENDS = {"travesierpe", "mayriton", "cantanoche", "ballenares"}
## A legendary that is kind and pale: the sentences of LEGEND_STYLE that ask for a dark stern beast, and what it is told in their place.
GENTLE = {"ballenares": (
  ("A majestic, awe-inspiring legendary beast, the rarest creature of the game: one bold idea readable from its "
   "silhouette alone, long flowing lines, a noble bearing with the head held high looking down at the viewer, "
   "narrow calm almond eyes with a small bright iris, a closed mouth and no smile; never cute, never round, never a baby. ",
   "A majestic, gentle legendary giant, the rarest creature of the game: one bold idea readable from its "
   "silhouette alone, long flowing lines, vast, slow and calm, with one small kind sleepy eye and a long closed mouth "
   "line that curves up a little at its end; kindly and enormous, never fierce, never a ball, never a baby. "),
  ("Only three colour families: a very dark body, one very bright accent and ONE glowing colour, with strong contrast "
   "of dark against bright. ",
   "Only three colour families: a warm straw-gold body, a red clay accent and a pale cream, with strong contrast "
   "between the sunlit gold and its deep warm ochre-brown shadows; nothing glows. "),
  ("no background scenery, a single creature. ",
   "no background scenery, a single creature: the wave of wheat it rises from is part of its own sprite, as is the one small bird that stands on it. "))}
ANCIENT = ("A simplified cartoon creature, not a realistic animal: a few big simple shapes, smooth flat areas of colour, "
  "large calm eyes. Enormous, heavy and very old, kind rather than fierce: a piece of the landscape that woke up, "
  "drawn as a giant with a small head for its huge body. No fangs, no claws shown, no flames, no lightning bolts. ")
OLD_ONES = ["cortadon", "teselonte", "alcarrion", "avutarca", "martinebla", "sietelomas"]
# An Old One is drawn on the legendaries' grid: as large as they are at everyone's pixel size, with
# one small ordinary thing on it or beside it that says how big it is.
OLD_STYLE = ("Pixel art sprite of an original colossal creature for a 16-bit handheld monster-collecting RPG, battle front "
  "view, three-quarter pose facing left-front, whole body in frame and centred with a little empty margin around it. "
  "It is as big as a building and it must look it: a small head and small eyes for its huge heavy body, broad "
  "simple masses, and a few very small fine details on it that give its scale. Never the proportions of a baby or a toy. "
  "Dark one-pixel outline in a deep navy (not black), flat colours with two or three shading steps, light from the "
  "upper left, a limited palette of about 20 colours, crisp square pixels on a 96 by 96 grid, no anti-aliasing, no "
  "gradients, no blur, no text, no ground shadow, no background scenery, a single creature. An original design: it "
  "must not resemble any character from an existing game, film or series. ")
# The thing that gives each its scale, said after its brief.
OLD_SCALE = {
  "teselonte": " For scale: its tiles are very small and very many, at least twelve rows of them down its side, and one tiny terracotta amphora, no bigger than its eye, has stayed stuck among the tiles of its back.",
  "alcarrion": " For scale: the olive bush on its back is a whole tiny olive tree no taller than its ear, beside it stands one tiny round stone shepherd's hut with a dark doorway, and a thin pale footpath winds up its flank to the hut.",
  "avutarca": " For scale: on the pale path between the fields of its back stands one tiny red tractor, no bigger than its eye, and one tiny wooden road post stands on the ground by its foot, reaching only to its ankle.",
  "martinebla": " For scale: it is very tall and narrow, and its one leg stands among three tiny village rooftops of red tile, each with a tiny lit yellow window and one with a tiny chimney, that reach only to its ankle, half hidden in the mist. Much of its lower body is mist: it is made of mist as much as of feathers.",
}
SHAPE = {"estelilla": WISP, "cernillo": FALCON} | {name: ANCIENT for name in OLD_ONES}
## Their briefs open with LONGLEGS, BIG or SLIM.
SHAPE |= {name: "" for name in ("pinzarro", "lagarrisco", "chisparron", "acequion", "murallon", "relampardal",
  "trashumon", "carlancon", "granducon", "sisonazo", "abejarrayo")}
## Drawn from a later form of their family, given in FAMILY: the second reference is their grown self.
YOUNGER = {"cernillo"}
## Drawn with GROWN in place of CUTE.
COOL = {"pregonal", "siestal", "verbenal"}
## The mascot's line past the mascot: each has its style paragraph and is cut in the mascot's colours.
LINE = {"parlanchon": TEEN} | {name: GROWN for name in COOL}
## The mascot is the style reference of the others.
REFERENCE = "parlotin"
CREATURES = {
  "parlotin": ("A little parakeet creature shaped like a round green pear with a big head, bright leaf-green with a pale grey face mask and belly, two large round dark eyes with a big white highlight, a tiny bright saturated orange beak open in a cheerful chatter, one single long curled feather on top of its head like a question mark, tiny stubby wings, two small orange feet, and a long tail that ends in a leaf shape and curls upward behind it. It tilts its head as if listening to gossip. No blue anywhere on the creature. Plant element.", "blue"),
  "ciguin":   (BABY + "A baby stork chick that is a round white ball of fluff, an oversized bright orange-red beak, two long thin red legs it has not grown into, a tuft of three feathers on its head, tiny black-tipped wings held out for balance, curious look. Wind element.", "green"),
  "cigona":   (MIDDLE + "A plump young white stork balancing on one leg, long bright red beak, black wing tips, a scarf of twigs round its neck blowing in the wind, proud chest puffed out. Wind element.", "green"),
  "campanaria": (FINAL + "A large round-bodied white stork with broad black-edged wings half open, a bronze church bell hanging from its neck on a rope, clearly a bell with a clapper, a small nest of twigs on its back, long red beak, calm kind look. Wind element.", "green"),
"cangrillo": (BABY + LOW + "A baby river crayfish crouched on the ground on four short walking legs, big in the frame: a very big round head with two very large glossy round dark eyes on very short stalks and a small shy smile, a smooth bright azure-blue shell in two or three plain segments with one lighter blue highlight, a foam-white belly, two short whiskers. Its two chubby round mitten pincers, both the same size, each with a small bright copper-orange tip, are tucked under its chin. Its short segmented tail curls up behind it and ends in one single big teardrop-shaped blade, foam white with a blue edge, standing straight up like a little flag, as tall as its head. Only three colours on it: azure blue, foam white and copper orange. Both pincers are the same size. No water drop on its head, no reed, no leaf, no ball on its tail. The shell is blue: no green, no olive, no red. River element.", "magenta"),
  "pinzarro": (LONGLEGS + "A young river crayfish squaring up: its back half stays on the ground on four walking legs, its front half is lifted, and both pincers are raised high above its head and wide open like a boxer who has just won, the two pincers the same size, each as big as its head, with bright copper-orange tips. A long azure-blue armoured body in three big smooth segments, a foam-white belly showing, two eyes on short stalks with a raised brow and a cocky grin, two long whiskers swept back. Its tail is raised behind it and ends in a fan of exactly three big teardrop-shaped blades, foam white with blue edges, snapped open like a hand fan. Only three colours on it: azure blue, foam white and copper orange. Both pincers are the same size: neither is bigger. No reed, no leaf, no water drop on its head. No green, no olive, no red. River element.", "magenta"),
  "acequion": (BIG + "A big, wide, heavy river crayfish that fills the frame, planted low and strong on four thick walking legs, never upright, with one clear simple silhouette: a long broad azure-blue armoured body in big smooth segments with a foam-white belly. Its head is small, only a quarter of its body, with two calm eyes on stalks, long whiskers swept back and a steady kind smile. Its two round pincers are huge, both the same size, each one bigger than its head, planted on the ground in front of it like gateposts, with bright copper-orange tips. Its tail arches up over its back and its fan has grown into a full waterwheel standing upright above the middle of its back, taller than its head: the waterwheel of an old river mill, seen a little from the side: a thick outer ring of bright copper, a small round copper hub in the middle joined to the ring by four short thick copper arms in a plain cross, and all round the outside of the ring ten broad square foam-white paddle boards with blue edges, set close together like the blades of a paddle steamer's wheel, each wider than it is long, the same white blades its family has on the tail. Bright blue water pours off the paddles on one side in a little waterfall. The ring is thick and the arms are only four and thick: no thin cart spokes, not a ship's wheel with handles, not a cog with teeth, not a spiked ball, and not a flower or a daisy. The wheel is part of its tail. Few big flat shapes, two shading steps, no speckles, no texture, no moss, no wood. Only three colours on it: azure blue, foam white and copper orange. No green, no olive, no red. River and metal elements.", "magenta"),
  "chivasco": (BABY + "A baby goat kid with a big round head, warm tan coat and cream muzzle, a dark navy outline all round, two tiny horn buds that are bright glowing orange embers with a yellow core, a short stubby goat tail held up, with no fire on it, playful hopping pose. The only fire is in the horn buds. Fire element.", "blue"),
  "cabrasa":  (MIDDLE + "A young goat with a charcoal-grey coat and cream legs, short curved horns glowing orange like hot coals at the tips, a small beard that is a flame, hooves leaving two sparks, bold grin. Fire element.", "blue"),
  "hornazo":  (FINAL + "A broad round billy goat built like a brick kiln, a dark navy outline all round it: body of warm red brick, big spiralling horns white-hot at the tips, a fire glowing inside its chest through a small arched kiln door, a puff of smoke from its back. Fire element.", "blue"),
  "cardillo": (BABY + "A baby common hedgehog curled into a round ball on four tiny feet: warm chestnut-brown fur on its face, ears and paws with a lighter tan muzzle and a black button nose, its whole back a cap of short stiff grey-blue spines with silvery tips, like the prickles of a thistle, pointing up and back. Nothing grows on its head or back: no flower, no bud, no leaves, no grass. Shy smile. The face is brown, never cream or white, and the back is grey-blue, never green. Plant element.", "green"),
  "erizal": (MIDDLE + "A round common hedgehog walking on four short legs: warm chestnut-brown fur on its face, ears, belly and paws with a lighter tan muzzle and a black nose, its back a thick coat of long stiff grey-blue spines with silvery tips, and from the middle of its back one big thistle head on a short thorny stalk: a globe of thin spiky bright purple bristles above a spiny grey-green cup. Cheeky look. The face is brown, never cream or white, and the back is grey-blue and spiny, never a green lawn. Plant element.", "green"),
  "cardonal": (FINAL + "A big broad common hedgehog standing firmly on four sturdy legs, never upright: warm chestnut-brown fur on its face, ears, chest and legs with a tan muzzle and a black nose, a great mane of long stiff grey-blue spines with silvery tips swept back over its whole back, and three large thistle heads rising from it on thorny stalks, each a globe of thin spiky bright purple bristles above a spiny grey-green cup, one small bee beside them. Proud friendly smile. Few big shapes. The face is brown, never cream or white, and the back is grey-blue and spiny, never green. Plant element.", "green"),
  "parlanchon": ("The middle stage of the reference parakeet, clearly the same creature a little older: bright leaf-green body, a pale grey face mask and pale grey belly, a bright saturated orange beak and orange feet, never brown. A lanky teenage parakeet standing upright with its chest out and one foot forward. The single feather on its head has straightened: it stands straight up, thick and green, with one small round green dot of feather floating just above its tip, so that together they look like an exclamation mark. Its first real wings: each ends in three short finger feathers, one wing on its hip. It looks at the viewer sideways out of the corner of its eye with one brow raised and a cocky half smile, beak closed. A long tail that ends in a leaf and curls upward behind it. Nothing else on its head: no crest, no quiff, no mohawk, no tuft. No music notes, no hat, no objects. No blue anywhere on the creature. Plant element.", "magenta"),
  "pregonal": (KIN + "The early riser, a town crier at dawn: tall and upright with a long neck and its chest out, slim and fast, head held high. Its head feathers are five long golden-yellow plumes combed straight back like the rays of a rising sun, streaming behind its head, not a fan and not a tuft. Long pointed wings, one folded at its side like a short cape and one raised, each ending in three golden-yellow finger feathers. A small shiny brass crier's horn hangs on a red cord against its pale chest. Beak open in a proud call, one eye fixed on the viewer. A long tail ending in two narrow green leaf streamers, no flame shape. No blue anywhere on the creature. Light and wind elements.", "magenta"),
  "siestal":  (KIN + "The napper, the heavy one of an August siesta: very big, broad and heavy, wider than it is tall, sitting planted on the ground like a doorman who will not move, one thick strong wing folded across its pale belly. One eye shut, the other half open and fixed on the viewer under a heavy brow, an unbothered half smile, one golden wheat straw held in the corner of its bright orange beak. Its other wing holds a half-open beach parasol on a short brown pole, leaning on its shoulder and tilted behind its head like a round sunshade: a wide shallow dome in two alternating greens with five clear ribs and a scalloped edge, plainly an umbrella, never a closed stick, a spear, a leek or a stalk. Its back, shoulders and sides are smooth plain green feathers. One short feather droops forward over its forehead in a soft open curl like a comma: not a ring, not a loop. A thick tail ending in a broad leaf lies curled on the ground beside it. A bird: no shell, no plates, no scales, no segments, nothing like a turtle. No blue anywhere on the creature. Plant element.", "magenta"),
  "verbenal": (KIN + "The night owl, the sharpest dancer of a village fiesta at night: lean and quick, standing with one foot forward and its shoulders back. Its head feathers are deep night violet and shaped like a flat cap pulled down at a tilt over one eye, with a short peak. The tips of its long pointed wings and the last third of its tail shade to the same deep night violet. Narrow glowing amber-yellow eyes and a sly sideways grin. A string of six big round glowing fairground bulbs in yellow, red and orange on a dark cord is wound round its long tail and slung over one shoulder across its chest like a sash, each bulb a clear round ball with a white highlight. One wing on its hip. No lightning-bolt shape and no zigzag anywhere. No blue anywhere on the creature. Electric and shadow elements.", "magenta"),
  "madejo": ("A chubby round silkworm caterpillar sitting inside a ball of pale golden thread like a nest, leaf-green segmented body with a cream belly, a big round head with two tiny feelers, one loose thread held in its mouth like a lasso, a small green mulberry leaf stuck on top of the ball, pleased cheeky look. Plant element.", "blue"),
  "sedalia": (FINAL + "The grown form of a silkworm: a plump round silk moth with a fluffy cream body, a small leaf-green face with two big feathery feelers, four broad rounded wings of pale gold silk with one green leaf-shaped mark on each, a loose thread trailing from its feet like a ribbon, calm proud look. Plant and wind elements.", "blue"),
  "liebarro": ("A round little hare made of smooth wet brown mud with a dark navy outline all round it, two long floppy ears that droop and end in a drip, a pale clay belly, big round back feet, a small twig stuck behind one ear like a pencil, bright curious eyes. Mud element.", "green"),
  "barrizal": (FINAL + "The grown form of a mud hare: a big sturdy hare made of smooth brown mud with a dark navy outline all round it, very long ears swept back that end in drips, a pale clay belly and chest, huge strong back feet caked in dry cracked earth, a tuft of green reeds growing on its back, a twig behind one ear, confident grin. Mud element.", "green"),
  "praderon": ("Third and last stage of the same family, the great hare of the meadow, fully grown: enormous and heavy, far bigger than its earlier form, standing upright like a huge round plush bear. Its body is one big wide pear shape, nearly as wide as it is tall, and its head is small for so large a body, so that it plainly towers over a small child; gentle and sweet, a child would want to hug it. It fills the picture from edge to edge, drawn with pixels as small and as many as the references'. Its mud dried long ago and was brushed away: the coat is clean, dry, thick and fluffy, in exactly the second reference's warm milk-chocolate brown with the same darker brown shading, with a very wide cream belly, a thick fluffy cream ruff round its neck and chest like a scarf of fur, a cream muzzle and a round fluffy cream tail; the fluff shows as soft scalloped edges on the ruff, the cheeks, the hips and the tail. Its face is the second reference's: the same big round glossy dark-brown eyes with one white highlight, the same broad muzzle, here with a gentle closed smile, a small pink nose and rosy cheeks. Two very long thick brown ears with pale pink insides, one standing up and one folded over halfway, smooth and clean, with no drips and no fluff on them. Tucked at the base of the folded ear, a little bunch of meadow flowers: two white daisies with yellow centres, one red poppy and a sprig of small pink flowers with one green leaf. Short thick arms held open as if offering a hug, huge round back feet with clean cream soles. No mud, no drips, no dirt, no cracks, no twig, no reeds, no claws, no teeth showing, no clothes, no bow, no collar. Earth element.", "green"),
"chispin": (BABY + "A baby sparrow that is a round fluffy ball caught in the middle of a hop, both tiny feet off the ground and two stubby wings held out: a warm chestnut-brown cap on the top of its head, storm-charcoal grey back, wings, throat and upper chest, two big round cream cheeks and a cream lower belly, two very large glossy round dark eyes with a big white highlight, a short thick dark beak open in a chirp. Its feathers stand on end with static: five short pointed tufts stick out all round its outline, two on the head and three on the sides, plain charcoal with no colour on them. On the charcoal of its throat, just under its beak, is one single bright lemon-yellow lightning bolt, a clear zigzag as big as its eye, like a baby's bib. That bolt is the only yellow on it. Colours: charcoal grey, chestnut cap, cream and lemon yellow, nothing else. No red anywhere, no orange, no blue. A short plain rounded tail: the tail is not a lightning bolt and is not forked. No mark on its face, no cheek spots, no crest, no sparks on the tail. Feet and beak dark, never orange. Electric element.", "green"),
"lagarroca": (BABY + LOW + "A baby wall lizard lying on its belly in the sun but wide awake: its big round head lifted, one eye winking and the other wide open and bright, a big cheeky smile, a short chubby body close to the ground, four short legs splayed out to the sides with stubby toes, smooth warm stone-grey skin, a warm grey and never a cold or pale one, with a bright brick-red throat and one broad brick-red band along each flank, and a cream belly and chin. Its thick tail curls round to the front and ends in one single big red brick, a plain rectangular block of deep brick red with a thin pale line round its edge, as big as its head, and the lizard hugs the brick with one front paw. The tail runs straight into the brick with no gap: the brick is plainly the end of its tail, part of its body, not an object it lies on. Only three colours on it: warm stone grey, cream and brick red, the red bright. Nothing on its back: no slates, no tiles, no plates, no spikes, no shell, no grass, no moss. Warm grey, never violet, tan, sandy, orange or green. Stone element.", "green"),
  "lagarrisco": (LONGLEGS + "A young wall lizard on all four legs doing a push-up: front legs straight, chest lifted high, head raised on a short neck with one brow up and a cheeky grin, checking who is watching. A long body of smooth warm stone-grey skin, a warm grey and never a cold or pale one, with a bright brick-red throat and one broad brick-red band along each flank, and a cream belly. Its tail stands straight up behind it like a mast, and, joined to it with no gap, the top half of the tail is a stack of exactly three big red bricks, each a plain rectangular block of deep brick red with a thin pale line round its edge, stacked crooked, each one pushed a little to one side of the one below, about to wobble. The bricks are the tallest thing in the picture. Only three colours on it: stone grey, cream and brick red. Nothing on its back or head: no slates, no tiles, no plates, no spikes, no crest, no shell. It never stands on its hind legs. Never tan, sandy, orange or green. Stone element.", "green"),
  "murallon": (BIG + "A big, heavy wall lizard that fills the frame, standing tall and square on four thick straight legs like pillars, never on its hind legs, its broad head held up and level on a thick neck, a soft rounded cartoon face, never a realistic reptile's: two big round glossy dark eyes with a white highlight, wide open and friendly, and the same wide happy smile as the first form of its family. Its smooth warm stone-grey skin, a warm grey and never a cold or pale one, with a bright brick-red throat and one broad brick-red band along each flank, and a cream belly. Its tail is a wall: a thick length of red brick wall, deep brick red with thin pale mortar lines, the bricks of each row offset over the row below. The wall comes off its hips, stands up behind it taller than its back, its end stepped like a staircase of bricks, and then curves round along its side to the front of the picture at the height of its knees. Nothing sits or grows on the wall: no bird, no grass. The top of the wall is stepped and plain: no battlements, no towers, no gate, no arch. Only three colours on the lizard: stone grey, cream and brick red. Nothing on its back: no slates, no tiles, no plates, no spikes, no shell, no dome. Never tan, orange or green. Stone and earth elements.", "green"),
  "chisparron": (LONGLEGS + "A teenage sparrow, taller than it is wide, standing on two thin dark legs a little too long for it with its chest thrown forward and its short tail cocked straight up behind: a warm chestnut-brown cap, storm-charcoal grey back and wings, cream cheeks and a cream belly, round dark eyes under one raised brow, a short thick dark beak shut in a cocky half smile, two static tufts standing up on its head. Round its neck, covering its throat and the top of its chest, is a bright lemon-yellow neckerchief cut in the shape of a lightning bolt: its two ends stick out past its outline, one on each side, as sharp points, and the part that hangs down its chest is not a plain triangle but one big zigzag, a clear lightning bolt twice the size of the small bolt its first form wears. One wing points down and forward as if to say this spot is mine, the other is on its hip. The neckerchief is the only yellow on it. Colours: charcoal grey, chestnut cap, cream and lemon yellow, nothing else. No red anywhere, no orange, no blue. A short plain tail: the tail is not a lightning bolt, not forked, and has no sparks. No mark on its face, no cheek spots, no crown, no crest. Electric element.", "green"),
  "relampardal": (BIG + "A big sparrow landing with both wings raised and spread wide in a V, wider than it is tall, chest pushed out and two strong dark feet held forward: a round head with two big round kind dark eyes, wide open, and a proud happy smile, never a frown, a short thick dark beak. A broad round chest, twice as wide as its head: a plump strong bird, not a thin one. A warm chestnut-brown cap, storm-charcoal grey back and wings, cream cheeks and a cream belly. Broad rounded wings drawn as smooth flat charcoal shapes with no feathers drawn on them, except the tips: the edge of each wing ends in five long finger feathers, and the tip of each is a bright lemon-yellow zigzag. Down the middle of its chest, from its throat to its belly, on a broad charcoal band, runs one single huge lemon-yellow lightning bolt, like the sign on a hero's chest: the bolt is as tall as its head and half as wide as its chest, three times the size of the small bolt its first form wears, and it reaches from the cloud ruff down to its legs. A big fluffy ruff of pale grey storm cloud sits round its shoulders and behind its neck like a thick scarf, wider than its head. Colours: charcoal grey, chestnut cap, cream, pale cloud grey and lemon yellow, nothing else. No red anywhere, no orange, no blue. A short fan tail of plain charcoal: the tail is not a lightning bolt and is not forked. No mark on its face, no cheek spots, no crest, no spikes on its head, no long beak, no pouch at its throat. Electric and wind elements.", "green"),
  "lucerna":  ("A round firefly beetle with a dark navy outline all round it, dark teal shell, a big round belly that is a warm glowing yellow lantern, two short feelers ending in small lights, two tiny clear wings, gentle sleepy smile. Light element.", "blue"),
  "farolera": (FINAL + "The grown form of the reference firefly beetle, taller than it is wide, standing upright on two legs like an old street lamp come alive: a small dark teal head with the same kind face and two long feelers ending in bright lights, wearing a little pointed iron lamp cap. Under the head its whole long body is a street lantern: a tall six-sided cage of dark iron bars with four panes of warm yellow glass, narrower at the bottom than at the top, and a small flame burning inside it. Two thin arms; one holds up a tiny light on a stalk. Four narrow clear wings folded down its back like a cloak. It is twice as tall as the reference and thinner: never the same round beetle again, no round belly. Light and fire elements.", "blue"),
  "nocturcio": ("A round little bat standing upright with its wings wrapped round it like a dark violet cape with a collar, two large pointed ears, big round amber eyes, one tiny fang showing in a shy smile, a wisp of grey mist round its feet. Shadow element.", "green"),
  "trasnochon": (FINAL + "The grown form of a small bat: a large bat standing upright with broad dark violet wings held open like a long cape with a high collar, big pointed ears with pale tufts, large round amber eyes with heavy sleepy lids, two small fangs in a lazy grin, a swirl of grey night mist and three tiny stars round its feet. Shadow and wind elements.", "green"),
  "latacol":  ("A round snail whose shell is a dented old tin can lying on its side, silver-grey metal with a strip of red paint and a ring pull on top, soft pale grey body with a wide smile, two eye stalks with big round eyes, slow stubborn look. Plain can, no text, no logo. Metal element.", "green"),
  "bidoncol": (FINAL + "The grown form of a tin-can snail: a big heavy snail whose shell is a dented steel oil drum standing upright, grey metal with two ridges, a band of red paint and patches of orange rust, a round lid on top with a small chimney pipe, a broad pale grey body with a wide stubborn smile, two thick eye stalks with big round eyes, three small stones stuck to its side. Plain drum, no text, no logo. Metal and rock elements.", "green"),
  "barbillo": (BABY + "A baby river fish drawn as a toy: a smooth round ball of a body in bright olive-gold with a clean pale yellow belly, smooth flat colour with no scale texture at all, two very large glossy round dark eyes with a big white highlight set wide apart, a small happy open smile, two short soft whiskers at each corner of the mouth like a tiny moustache, two stubby front fins it stands on like little feet, a small rounded tail fin held up, one bright red bottle cap worn on its head like a beret. Plain cap, no text, no logo. Cheerful, not grumpy. River water element.", "magenta"),
  "barbazo":  (FINAL + "The grown form of a little round river fish, drawn as a toy: a big, short and squat barrel-shaped fish, almost as wide as it is tall, standing upright on a fan-shaped tail fin that is fully visible at the bottom with empty margin under it, nothing cut off by the frame, bright olive-gold back and a clean pale yellow belly, smooth flat colour with no scale texture at all, two large glossy round dark eyes with a big white highlight, a wide friendly confident smile, two long neat whiskers curling down at each side like a grand moustache, two strong rounded front fins on its hips, a plain black rubber ring worn round its middle like a swimming float, a shiny silver saucepan worn upside down on its head as a helmet with its handle pointing back. Few big simple shapes, clean outlines, nothing murky. Plain objects, no text, no logo. River water and metal elements.", "magenta"),
  "chatarraca": ("A round plump magpie that hoards scrap: glossy black head, back and long straight tail with a teal-blue sheen on the wings, clean white belly and shoulder patches, a short black beak holding one bent silver spoon, a necklace of three rusty nuts on a wire round its neck, a small steel cog stuck in its head feathers like a comb, bright greedy sparkling eyes. Metal and wind elements.", "magenta"),
  "muellin":  ("A small round marsh frog that lives in a rusty coiled bed spring and bounces on it: mud-brown back with an orange-ochre belly, wide mouth in a silly grin, big round eyes on top of its head, short front legs gripping the top ring of the spring, its body sitting in the spring so that three orange-rust coils show below it like a skirt and no hind legs show, one green duckweed leaf stuck on its head. Mud and metal elements.", "magenta"),
  "castasca": ("A roasted chestnut creature drawn as a toy: a smooth round glossy chestnut-brown body with a pale tan cap on top like a little beret, one long split down its front glowing bright orange and yellow like an ember inside, two very large glossy round dark eyes with a big white highlight set wide apart above a tiny happy smile, rosy warm cheeks, two tiny stubby feet, two tiny arms, sitting in the lower half of an open green spiky chestnut husk like a nest, one small wisp of pale steam rising from its cap. No flame on any tail, no tail at all. Fire element.", "magenta"),
  "castanazo": (FINAL + "The reference roast chestnut grown up, and now its own chestnut stall: the same smooth round glossy chestnut-brown body with the same pale tan patch and the same big friendly dark eyes and rosy cheeks, twice as big, a single round ball with no neck, no waist and no legs of its own. It sits snugly in a small round black iron roasting drum, like a little stove on three short iron feet, with a row of round holes that glow orange with the coals inside: the drum is its lower half and it never leaves it. On its forehead the cross-shaped cut that chestnuts are given before roasting, two short crossed slits glowing orange-yellow. The two halves of its old husk sit on its shoulders like small round shoulder pads, toasted dry and brown with short blunt bristles, not green and not long spikes. On its head, tilted, a cone of plain brown wrapping paper worn point up like a hat, with two tiny chestnuts peeping from its open fold. Two short stubby round arms with no fingers; one holds a small iron coal scoop. One wisp of pale steam. A warm proud grin. Round and friendly: never a muscular biped, a knight, an armoured beast or a hedgehog; no green spikes, no claws, no tail, no flame down its belly. No text on the paper. Fire and plant element.", "green"),
  "aceitun": (BABY + "A baby olive creature that is plainly an olive and no other fruit: a small smooth glossy body in true olive green, shaped like an egg lying on its side, wider than tall and the same at both ends, with one bright white shine on its upper left. Two very large glossy round dark eyes set wide apart, a cheeky lopsided grin, rosy cheeks, two tiny stubby feet, two tiny arms. At one end, not on top, a short brown stalk carries one single long narrow silver-green olive leaf swept back over its body like a feather in a hat, of which it is proud. Never a pear, an apple or a lime: no narrow top, no round wide base, no broad leaf, no sprout standing upright, no fruit on its head. Plant element.", "magenta"),
  "olivarro": (FINAL + "An old olive tree come alive, squat and broad: its body is a thick short twisted trunk of pale grey bark with a few deep grooves, a calm wise old face in the bark with heavy half-lidded kind eyes and a thick bark moustache, two stubby branch arms, four short gnarled root feet spread on the ground. On top a big round crown of small silver-green olive leaves with a few glossy black olives in it. One arm holds a flat grey dry-stone wall stone in front of it like a shield. Few big shapes. Plant and rock elements.", "magenta"),
  "patuco": (BABY + "A baby duckling that is a round ball of soft yellow fluff with a warm brown cap on its head and a brown stripe down its back, a short flat orange bill, two very large glossy round dark eyes with a big white highlight, tiny stubby wings held out for balance, two orange webbed feet. On ONE foot only it wears the bottom half of a broken white eggshell with a zigzag rim, like a baby bootie, so it stands lopsided. Its body is fully out of the egg: it does not sit in the shell, nothing on its head, its wings never touch its head. Water and wind elements.", "green"),
  "anadon": (FINAL + "The reference duckling grown into the lord of the lagoon: a big proud mallard drake drawn as a round cartoon, standing upright with its chest out. A glossy deep green head with a short flat yellow bill, a thin white collar, a broad round chestnut chest, a grey body, orange webbed feet. On its head it still wears the top half of its own white eggshell, jagged at the rim, like a small crown. Both wings hang from its shoulders down to the ground behind it like a long cape, grey outside and bright blue edged in white inside, and it holds one edge of the cape out with a wing tip as a king would. One small curled black feather at its tail. A proud, satisfied smile, eyes half closed. Simple round shapes, very few feather lines: a cartoon lord, never a realistic duck. It carries nothing in its bill. Water and wind elements.", "magenta"),
  "urracero": (FINAL + "A large proud magpie standing upright in armour it built from scrap: glossy black head, back and very long straight tail with a teal-blue sheen on the wings, clean white belly and shoulder patches, a short black beak. On its head a dented silver colander worn as a helmet with its holes showing, on its chest a round shiny silver car hubcap worn as a breastplate on a wire, and the tip of each wing ends in three big plain silver spoon and fork shapes like blades. Drawn with a few big flat shapes like the first reference: large areas of one colour, the colander a simple dome with a row of dots, the hubcap a simple round disc, no fine detail, no dithering. Sly proud look with one brow raised. Plain metal, no text, no logo. Metal and wind elements.", "magenta"),
  "somierana": (FINAL + "A big fat marsh frog riding a whole rusty old bed base: the frog sits on top of a flat rectangular frame of rusty metal mesh, the bed base, which stands on four big orange-rust coiled springs as its legs. Mud-brown back with an orange-ochre belly, a very wide mouth in a silly grin, big round eyes on top of its head, short front legs gripping the front edge of the frame, three small round green duckweed leaves on its head. Mud and metal elements.", "magenta"),
  "torrejin": (BABY + "A tiny walking toy tower creature: a short fat round turret, wider than it is tall, of warm sand-coloured stone blocks with a few red bricks, a crooked little crown of four rounded battlements on top with one small tuft of green grass growing between two of them, two round little window eyes with a big white highlight, a small arched wooden door low on its front as its open smiling mouth, two short stubby stone feet. Soft rounded toy shapes, not a chess piece: no base ring, no pedestal, no rook shape. Rock element.", "green"),
  "torreon": (FINAL + "A tall stout tower creature standing on two thick stone feet: a broad round lower half of sand-coloured stone blocks, above it a narrower open iron lattice top in dark slate grey with a small pointed roof, a tiny pennant weathervane on the very top, two short arms that are little iron balconies with railings, two round window eyes with a calm watchful sentry look and an arched wooden door low in front as its mouth. Rock and metal elements.", "green"),
  "vencejin": (BABY + "A baby swift chick: a round ball of sooty dark brown down with a pale cream throat patch, a tiny short black beak, two huge glossy round dark eyes with a big white highlight. It has two wings far too long for it, each a stiff narrow feathered blade shaped like a sickle, clearly a bird's wing with a row of long dark flight feathers: it holds them crossed over its back like a pair of open scissors, their pointed tips sticking out far beyond its body to the right, and it peers out from under them. Two tiny feet. Clumsy and sweet. The wings are stiff feathered blades: never tentacles, flippers, arms or a moustache, never limp, never curled at the tip, never lying on the ground. Never a seal or an otter. Wind element.", "green"),
  "vencejet": (FINAL + "A sleek fast swift creature, slim and streamlined, never plump, not a sparrow: a torpedo-shaped sooty dark brown body leaning forward with a pale cream throat patch, two very long narrow curved scythe-shaped wings, each longer than its whole body, swept back and crossing behind it far past its tail, a short forked tail, tiny feet barely showing, a short black beak, a pair of round brown leather aviator goggles with amber lenses pushed up on its forehead, half-lidded smug eyes and a cocky grin. A small bright lemon-yellow zigzag spark trails from the tip of each wing. Wind and electric elements.", "green"),
  "callejin": (BABY + "An alley kitten: a round charcoal-grey kitten with a big round head, one ear with a small notch torn out of its tip, very large glossy amber eyes with a big white highlight, a small pink nose, short whiskers, one white sock on one front paw, a short thin tail. It peeks out of a dented grey tin bucket tipped on its side, its front paws resting on the rim. Nothing on its head, no coin, no charm, no collar. Dark element.", "green"),
  "tejagato": (FINAL + "The reference cat grown up and moved to the roof: a big sleek charcoal-grey cat standing on all four legs with its back arched, and its back is a roof: from its neck to its tail a ridge of curved terracotta roof tiles, orange-red, overlapping one over the next like scales, six of them, covering its whole back and sides like a little pitched roof. Its tail stands straight up and is a small square brick chimney with a wisp of white smoke. The same round face as the reference, half-lidded glowing amber eyes, a calm sly smile, one white sock on one front paw, one small notch in one ear. Under one front paw it holds down one loose roof tile. Never a plain cat: the tiled back and the chimney tail are what is seen first. No bucket, no collar, no hat. Dark and rock elements.", "green"),
  "tortillin": ("A small creature that is a round thick Spanish potato omelette: a thick round cake shape, golden-yellow with toasted brown patches on its rounded top and sides, one wedge cut out of its front as its wide smiling mouth showing the pale yellow layered potato inside, two big glossy round dark eyes with a big white highlight above it, tiny stubby arms and feet, one small wisp of pale steam rising from its top, sitting on a small plain white plate like a saucer. Earth and fire elements.", "green"),
  "regalin": (BABY + "Kawaii: big sparkling round eyes with two white highlights, pink blushing cheeks, a small cat mouth shaped like a soft w, round soft shapes. A small square gift box creature: a box wrapped in warm cream paper with a bright red ribbon round it and a red bow, standing on two tiny round golden feet as if about to hop. Its lid is lifted a little at one side and from the dark gap two big sparkling eyes peep out, with two small golden star-shaped ears poking up under the lid. No body shown but the box. Light element.", "green"),
  "lazileo": (MIDDLE + "Kawaii: big sparkling round eyes with two white highlights, pink blushing cheeks, a small cat mouth shaped like a soft w, round soft shapes. A sitting lion cub: a big round head, warm cream and golden fur, two golden star-shaped ears, a small fluffy ruff of green and gold tinsel round its neck instead of a mane, soft round paws, a short tail, a red ribbon bow at the back of the ruff. Sweet and huggable. Light element.", "magenta"),
  "navileon": (FINAL + "Kawaii: big sparkling round eyes with two white highlights, pink blushing cheeks, a small cat mouth shaped like a soft w, round soft shapes. A big proud huggable lion standing on four legs: warm cream and golden fur, a huge fluffy mane made of green and gold tinsel, two golden star-shaped ears, a tail of tinsel with one red Christmas bauble at its tip, a string of small coloured fairy lights wound round its legs, two red ribbon bands round its body like the ribbon of a present. Friendly and proud, chest out. Light element.", "magenta"),
  "cernillo": ("First stage, the chick of the falcon in the second reference: a small downy kestrel chick, fluffy rust-brown down with a few dark spots, a little bigger head than the adult's but still a falcon's head, flat on top, with the same short hooked yellow beak with a dark tip and the same dark teardrop stripe under each eye, small round keen eyes on the sides of its head and a worried look. It hangs in the air with its short stubby wings held straight out, two tiny yellow feet dangling, and a short tail in rings of bright orange and white like a windsock just begun. Clearly small and young, but a falcon chick, not an owl chick and not a ball. Wind element.", "green"),
  "planeon": (MIDDLE + "The juvenile of the reference chick, plainly the same little falcon grown a step, and above all a glider, seen in three-quarter view from the front left and a little from below, banking gently so that both wings show whole. A big sturdy body with a broad chest and a big round head, taking up the middle third of the picture. Its two wings are very long, straight, stiff and broad like the wings of a sailplane, held flat and rigid in one straight line from tip to tip that crosses the whole picture from the upper left corner to the lower right, each wing longer than its body, with square tips; the near wing is bigger than the far one. The wings do not bend, flap or fold. A short straight plain grey tail, feet tucked up. Slate blue-grey head, back and wings, a white face and a white belly, a short hooked yellow beak with a dark tip and a dark teardrop stripe under each big calm confident eye. One orange-and-white ring round the tip of each wing and nothing else orange: no windsock, no cone, no striped tail. It fills the frame from edge to edge. Simple shapes, very few feather lines. No rufous, no brown, no crest. Wind element.", "green"),
  "mangaviento": (FINAL + "The adult of the reference juvenile, the same falcon family grown big: a larger kestrel hovering with long wings spread wide and angled up, a slate blue-grey head, back and wings, a white face and a white belly, a short hooked yellow beak with a dark tip, a dark teardrop stripe under each eye and a calm confident look. Two orange-and-white ringed bands across each long wing, a ruff of orange-and-white ringed feathers round its neck like a collar, and a long ringed orange-and-white windsock tail streaming far out to the right that opens wide at its end like the mouth of a real airfield windsock. A big head for its body, simple shapes, very few feather lines, friendly. No rufous and no brown anywhere on it, no crest, no red-and-black coat, no flames. Wind element.", "green"),
  "maletin": (BABY + "A small rounded cabin suitcase creature: a soft navy-blue case standing on two small black wheels as its feet, a short handle on top, a torn blank cream paper label hanging from one side on a string like one floppy ear. The zip across its front is half open into a wide grin, and inside the dark opening two round glowing yellow eyes shine. The label is a plain cream patch with no letters, no numbers, no barcode and no symbols. No brand, no logo, no airline tag, no coins, no treasure. Dark element.", "green"),
  "extravion": (FINAL + "A large hard-shell travel trunk creature standing on four black wheels: deep navy blue, silver metal guards on its corners, its sides covered in many blank stickers of different shapes and soft colours (circles, ovals, rectangles, a star), its telescopic metal handle pulled up high from the top like a crest, a wide zip mouth open in a calm grin with one red-and-white striped sock hanging out of it, and inside the dark mouth two calm half-lidded glowing yellow eyes. Every sticker is a plain flat patch of colour with no letters, no numbers, no flags, no logos and no symbols. No brand, no airline tag, no coins, no treasure. Dark and metal elements.", "green"),
  "antenillo": (BABY + "A small bright green cricket with a big round head, huge glossy dark eyes and a cheeky grin, a lime-green belly, small folded wings, short front legs, and instead of feelers two long thin silver telescopic radio aerials made of segments that get thinner to a small ball tip, one of them bent at an angle halfway up. One big hind leg is raised, tapping as if keeping time. No instrument, no violin, no music notes, no hat. Electric element.", "magenta"),
  "radiogrillo": (FINAL + "A stout dark-green cricket creature standing firmly, armoured with smooth grey metal plates on its back and shoulders, its two feelers ending in small crossed metal radio aerials, a round silver speaker grille with a pattern of holes on its belly, its long hind legs planted wide like the legs of a tripod, big confident eyes and a sly grin, two small yellow zigzag sparks jumping between its feelers. No instrument, no violin, no music notes, no text, no logo. Electric and metal elements.", "magenta"),
  "estelilla": ("A thin streak of white cloud shaped like a comma lying flat, drawn like the long trail of a comet: its front end is a soft oval cloud stretched sideways, much wider than tall, holding a sleepy face with half-closed eyes and a small content smile; from it a long straight band of cloud, almost as thick as the head for most of its length, sweeps back and slightly up and tapers to a point at the far end, its edges a little wavy like a cloud. The whole creature is about three times as wide as it is tall. Its top is bright white, its underside glows soft pink and gold like a cloud at sunset, with a pale gold rim along the lower edge. No body, no limbs, no wings, no hands, no feet. It is a long cloud line, not a puff and not a ball: never a tadpole, a ghost or a worm, no thin whip tail. Drawn in solid pixels to the very tip: no fade, no transparency, no glow halo, no sparkles. Wind and light elements.", "green"),
  "huchin": ("A cheeky little money jar creature drawn as a toy: a round fat clay jar, wider than it is tall, standing on two short stubby clay legs. Warm orange terracotta clay under a cream glaze that is chipped in a few places, showing the orange clay beneath. On top of the jar, a short narrow coin slot sits slanted over one eye like a raised eyebrow. Two very large glossy round dark eyes with a big white highlight painted on the front of the jar and a cheeky lopsided grin; rosy cheeks. A round brown cork stopper pushed into the middle of its belly like a belly button. Two short stubby clay arms. A few coins inside it, unseen. A clay jar, NOT a pig: no snout, no ears, no curly tail, no pink, no hooves. Not a chest and not a cat: no lid, no hinge, no teeth, no gold coins, no coin on its forehead. Earth element.", "green"),
  "cuartillo": (BABY + "A small sheet of cream writing paper folded once down the middle like an open card, standing on its bottom edge, one top corner turned down like a fringe of hair. Its face is on the page: two big round ink-dot eyes with a white highlight and a tiny smile, and under them a few rows of loose grey scribble that are not letters. Two tiny paper corners for feet, the sheet a little curled as if fluttering. No readable text, no symbols. Light element.", "blue"),
  "incunablo": (FINAL + "A thick old book flying wide open, seen from the front, its two brown leather covers spread like beating wings with brass corner pieces and a brass clasp, cream pages glowing with warm yellow light. Its face is on the open pages: two large calm eyes and a wise small smile, with blocks of plain grey lines and one large round ornament around them. A red ribbon bookmark hangs down like a tail. No readable letters, no magic signs. Light and wind element.", "blue"),
  "espartin": (BABY + "A small tuft of dry straw-yellow esparto grass standing upright like a little sheaf, tied round the middle with a loop of the same grass, the blades spraying out at the top. Two big round dark eyes peer out between the blades above the tie, and it walks on its frayed bottom ends like many tiny feet. Shy, curious look. Plant element.", "blue"),
  "alpargaton": (FINAL + "An esparto espadrille that is a creature, seen from the side and a little from above so that the whole shoe reads at once: a long flat shoe lying on its sole, toe to the left. The sole is a thick slab of coiled straw-yellow rope whose spiral rings show clearly along its side. On it a low cream canvas upper, closed at the toe and at the heel and open in the middle. The toe cap is its face: two big round eyes and a wide grin on the canvas. From the heel two long dark blue canvas ribbons rise and wave like arms, one raised high. A small tuft of straw sticks up at the heel like hair. It is a low flat sandal, wider than tall: never a boot, never a sock, no ankle, no leg, no basket, no vines. No brand, no logo. Plant and earth element.", "blue"),
  "chicharrin": (BABY + "A baby cicada nymph the colour of dry pale earth, a round body with a big head, two very big round red eyes with a white highlight, two tiny clear wings on its back, six tiny stubby legs, and a round belly that glows warm orange like an ember. Cheerful and loud, mouth open as if singing. Fire element.", "blue"),
  "achicharron": (MIDDLE + "A grown cicada sitting upright, dry-earth brown body, two big round red eyes, two long wings folded back with veins like cracked dry mud, and a round drum on its belly glowing bright orange. Cocky look, chest out, as if about to sing very loud. No heat lines, no sparks. Fire element.", "blue"),
  "caniculon": (FINAL + "A large proud cicada seen from the front and a little from above, friendly and bright, plainly a cicada and nothing of a cockroach, a beetle, a bee or a wasp. Its head is the widest part of it: a very wide flat blunt head like a hammer head, with two big round shiny red eyes set far apart at its two corners and a small smiling face between them. Behind the head a short stout body in one light warm sand-gold colour with a paler cream belly, no stripes or bands anywhere, and a round yellow-orange sun disc marked on its chest. Its four wings are the biggest thing in the picture: long, clear glass wings held open and out to both sides in a wide V, each much longer than its body, through which the background colour shows, drawn as a net of fine orange veins with a bright orange rim and small white glints where they shimmer. Two short feelers. Six thin legs, the front pair held like arms on its hips. Majestic and sunny. The wings stay open and transparent: never folded flat over the back, never dark, never brown, never a shell. No stripes, no sting, no fuzzy body, no long antennae, no flames. Fire and wind element.", "blue"),
  "juncalin": (BABY + "A single bulrush standing straight up out of a tiny round puddle of water: its head is a fat brown velvet sausage with two calm round eyes and a small straight mouth, on a thin green stalk, with two long green leaf arms held stiffly at its sides like a little soldier standing to attention. Serious and sleepy. Plant element.", "green"),
  "espadanon": (FINAL + "A tall clump of five bulrushes growing together out of a round ball of wet brown mud that it carries along as its base. The thickest brown velvet head in the middle has the face, two sleepy eyes and a calm smile, and is bursting into white fluff at the top like an untidy wig; the smaller heads stand around it; long green leaves like sword blades stick out at both sides like arms. Plant and water element.", "green"),
  "almendrin": (BABY + "An almond in its pale, pitted shell, standing on two tiny feet, with two green leaves on top like untidy hair and a sulky look. No text, no logo, no brand. Plant element.", "magenta"),
  "garrapinon": (FINAL + "The shell cracked open and coated in lumpy dark-amber caramel that shines, with strands of it pulled out as two short arms; a wisp of steam; a pleased grin. No text, no logo, no brand. Plant and fire element.", "green"),
  "legionin": (BABY + "A small round beetle with a terracotta-red shell and a short brush of stiff bristles front to back on its head, like a helmet's crest. It stands very straight. No text, no logo, no brand. Earth element.", "green"),
  "centuron": (MIDDLE + "The beetle upright on its hind legs, crest now turned side to side, one wing case held in front like a curved shield with an earth-brown rim. A stern brow. No text, no logo, no brand. Earth element.", "green"),
  "pretorion": (FINAL + "A massive beetle in bronze-edged plates the colour of fired clay, a tall red-brown crest, both wing cases open and held forward as two tall rectangular shields. No weapon. No text, no logo, no brand. Earth and metal element.", "green"),
  "birretin": ("A floating academic cap with no body under it at all: one square flat black mortarboard seen from slightly below, a short round black crown beneath the board, and from the edge of the crown a fringe of pale blue threads hanging all round like the tentacles of a small jellyfish, waving. One long golden tassel hangs from the middle of the board down one side. In the shadow under the board, between crown and fringe, exactly two round shy glowing eyes side by side, and nothing else: no third dot, no buttons, no mouth. It hovers. It is only a cap: no chick, no bird, no head, no body, no arms, no legs, no feet, nobody wearing it. No text, no logo, no brand. Light element.", "green"),
  "raposin": (BABY + "A fox cub with a tawny coat dusted white as if it had rolled in flour, big ears, a short tail whose tip is one clear crystal shard. It leaves white paw prints. No text, no logo, no brand. Earth element.", "green"),
  "raposal": (FINAL + "The reference fox cub grown up, plainly the same animal: a lean grown fox with the same warm orange coat, the same cream muzzle and chest, the same big pointed ears and the same face. It has rubbed itself against a freshly plastered wall: from its shoulders back its coat is covered in a coat of matt white plaster, cracked here and there so that the orange shows through the cracks like cracks in a wall, and its four paws are white with plaster too. Its head stays orange. Its tail is a fan of five long translucent pale blue-green crystal blades, grown from the single small crystal of the cub. A sly half smile, one front paw lifted. No dark mask, no black legs, no grey: never a raccoon, a badger or a husky. No text, no logo, no brand. Earth and darkness element.", "green"),
  "yesin": (BABY + "A rounded lump of chalk-white gypsum, like a pebble with two sleepy eyes; it leaves a white streak where it drags itself. No arms. No text, no logo, no brand. Rock element.", "green"),
  "cristalejo": (MIDDLE + "The same soft white lump of gypsum as the reference first form, a little bigger, plainly a mineral and nothing of an animal: an upright rounded chalk-white lump with the same sleepy friendly face low on its front, two tiny stub feet, no arms, no tail, no snout, no ears. Out of its back and the top of its head grow five large flat honey-amber crystal plates, clear like panes of glass set on edge, each one a long thin lozenge with a notch at its tip like an arrowhead; the biggest stands straight up behind its head. A small white square of light on two of the plates. White dust at its feet. It is a lump of white rock carrying crystals: never a dinosaur, a lizard, a dragon or any animal, no spikes down a tail, no yellow body. Rock and light element.", "green"),
  "rosayeso": (FINAL + "A \"desert rose\": a low rosette of curved sand-coloured crystal blades arranged like petals round a small calm face. It sits rather than stands. No text, no logo, no brand. Rock and light element.", "green"),
  "miliarin": ("An old roadside milestone that walks: a tall worn cylinder of pale granite like a short column, twice as tall as wide, with a domed top, standing on a wide square flat stone foot under which two small stone feet show. It leans to one side as if tired of standing. On its front, high up, a tablet with three worn carved strokes, too rubbed out to be letters or numbers; under it two small round deep-set eyes, one brow of stone and a crooked crack for a mouth, an old man waiting for a bus. A band of faded red paint round its domed top, a little orange lichen on one side and a tuft of dry grass at its foot. No arms, no moss hair, no leaf, no curl, not a round boulder. No numbers, no letters. No text, no logo, no brand. Rock element.", "magenta"),
  "retrasin": (BABY + "A small round platform clock on two short legs, cream face with dots for hours, the two hands drooping to twenty-five to five like a sad moustache, sleepy eyes above them. No numbers on the face. No text, no logo, no brand. Metal element.", "green"),
  "adelanton": (FINAL + "A sleek clock with a bright yellow rim, hands swept forward to five to, a seconds hand like a small bolt of lightning, long legs caught in mid-stride. No numbers on the face. No text, no logo, no brand. Metal and lightning element.", "green"),
  "paradon": (FINAL + "A fat square clock half sunk in a block of concrete, both hands on twelve, a cobweb in one corner, heavy eyelids. No numbers on the face. No text, no logo, no brand. Metal and earth element.", "green"),
  "retrason": (FINAL + "A tall thin two-faced clock on a post, dark blue, each face showing a different wrong time, a small red lamp lit on top. No words on it. No numbers on the faces. No text, no logo, no brand. Metal and darkness element.", "green"),
  "charquin": ("A plump tadpole with a clay-coloured back cracked like dry mud, asleep in a puddle no bigger than itself, a single blade of reed stuck to its head. No text, no logo, no brand. Water and earth element.", "magenta"),
  "ninfilla": (BABY + "A dragonfly nymph, a water bug and nothing furry: a stubby, flat, armoured little insect in pond green and olive with a paler belly, its body in four clear hard segments like a tiny shrimp, six short thin jointed insect legs, an enormous wide head with two huge round glossy eyes set far apart at its corners, a grumpy little frown, and at the end of its body three flat leaf-shaped gills fanned out like a small tail. A single bubble rises from its nose. Smooth and shiny like a wet pebble. It is an insect: no fur, no whiskers, no ears, no paws, no snout, never an otter, a beaver or a seal. Water element.", "magenta"),
  "libelin": (MIDDLE + "A slim young dragonfly, pale and still damp, its four wings crumpled like wet paper, clinging to a reed; eyes too big for its head. A few tiny yellow-white sparks jump along the edges of its wings, and a first band of electric blue and yellow shows on its body. No text, no logo, no brand. Water and lightning element.", "magenta"),
  "libelulon": (FINAL + "A large dragonfly with a body banded electric blue and yellow like a live cable, four long glassy wings that shimmer pink to green, eyes like two domes of honeycomb. It hovers level, never looping. No text, no logo, no brand. Water and lightning element.", "green"),
  "gravilla": (BABY + "A handful of wet rounded river pebbles in greys and ochres stuck together, the largest carrying two eyes; it rattles when it walks. No text, no logo, no brand. Rock element.", "green"),
  "graveron": (FINAL + "A walking pond: a gravel pit that got up, low and wide like a round table, much wider than it is tall, seen from the front and from above so that we look down into it. Its whole body is a thick ring of loose rounded river cobbles, the same wet pebbles as the reference first form, in greys, ochres, cream and tan, each one a separate smooth stone. Inside the ring, filling the middle of the creature, lies a small lagoon of clear blue-green water with a pale strip of gravel beach on one side, two green reeds standing in it and one tiny white duck floating on it. The face is on the front of the ring itself, low down: two small bright friendly eyes under a brow of two flat stones, and a wide calm mouth that is a gap between cobbles. It walks on four very short stumps of stacked pebbles, one at each corner, barely lifting it off the ground. No arms, no hands, no fists, no neck, no head rising above the ring, no tail, no shell: never a golem, a giant, a boulder with arms, a turtle or a crab. The lagoon seen from above is what is read first. Rock and water element.", "magenta"),
  "alcionin": ("A kingfisher chick shaped like an arrow about to be fired: a big wedge-shaped head and hardly any body, bright cobalt-blue crown and wings with pale turquoise dots, one electric turquoise stripe down its back, a clear orange belly and cheek, a white patch on the neck and a white throat. A huge straight dagger beak, black, longer than its whole head, too heavy for it, so that it tips forward on two tiny red feet with its wings out for balance and its big dark eyes crossed on the tip. A very short stub of a tail. A drop of water shines on the end of the beak. No feather on its head, no crest, no curl, no long tail, no leaf. No text, no logo, no brand. Water and light element.", "green"),
  "cubillo": (BABY + "A child's plastic beach bucket, bright blue, brim-full of water that slops as it hops; two eyes on the side, the handle up like a quiff. No text, no logo, no brand. Water element.", "green"),
  "barrenon": (MIDDLE + "A dented zinc washtub with two handles like ears, a wave always about to go over its rim, a rubber duck riding in it that is not part of the creature and looks worried. No text, no logo, no brand. Water and metal element.", "green"),
  "bocarriega": (FINAL + "A squat street hydrant of red-painted iron and worn brass, cap pushed back like a beret, two brass outlets as fists, water standing in a fan behind it like a peacock's tail of spray. No text, no logo, no brand. Water and metal element.", "green"),
  "garabato": (BABY + "A doodle that came off a wall: a little stick figure scribbled in one go with a can of black spray paint, flat like a drawing standing up, seen face on. It is made only of thick black painted lines with sky showing between them, never a solid body. Its head is one short thick swipe of black paint, as from a wide brush: a flat tilted bar twice as wide as it is tall, with ragged square ends and two drips running from its lower edge, holding two round white eyes with black pupils side by side and nothing else. The head is a bar, with straight top and bottom: never round, never a ball, no spikes, no fur, no hair. Under the head its body is a single line scribbled down in a quick loose zigzag of three sharp turns, like the tail of a signature. Two thin line arms stick out to the sides, each ending in a small arrow tip. It stands on three long thin paint drips of different lengths, each ending in a round drop. A thin fluorescent green edge runs along one side of every line, and a few specks of overspray float beside it. One corner of the zigzag still carries a small chip of grey brick with a white mortar line, torn off the wall. It is thin, open and angular, taller than wide: never a ball, never a tangle of curls or vines, no hair, no shoes, no solid round body. It spells nothing: no letter, no word, no number, no symbol. No brand. Darkness element.", "magenta"),
  "grafiton": (FINAL + "A big rounded bubble-letter shape (no real letter) in black with a fluorescent green and pink outline that glows, arrow tips for hands, a halo of spray dots, drips for feet. The shape spells nothing: no letter, no word, no tag. No text, no logo, no brand. Darkness and light element.", "blue"),
  "atardecin": ("A small round cloud lit from below: rose on top, burning orange underneath, two half-closed contented eyes, a wisp of a tail going violet. No text, no logo, no brand. Fire and light element.", "green"),
  "churrin": (BABY + "A loop of freshly fried ridged dough, golden, tied in a knot like a ribbon, steam rising, two bright eyes on the knot and a dusting of sugar like freckles. No text, no logo, no brand. Fire element.", "green"),
  "porrazo": (FINAL + "A porra: one very thick straight stick of fried dough standing upright, plainly made of the same dough as the reference first form: deep golden brown and darker at its ends, with clear ridges running along its whole length like a thick rope, and a hard dry crust. It is three times as tall as it is wide, the same thickness all the way up, its top end cut off flat and a little slanted like sliced dough, its lower end blunt and rounded, and it leans a little like a club set against a wall. A scowling face half way up, between the ridges. Two short thick arms of the same ridged dough, fists on its hips, and two short stubby legs. A small curl of steam from its top. No paper, no wrapping, no cone, no cloth, no flame hair. Never a potato, a nugget or a loaf: its ridges and its length make it fried dough. Fire and rock element.", "green"),
  "caballitin": (BABY + "A small carousel horse come off its ride: cream paint a little chipped, a red saddle, a golden twisted pole still through its back, which it carries proudly like a lance. No text, no logo, no brand. Metal element.", "green"),
  "tiovivon": (FINAL + "A whole small carousel walking on its base: a striped red and cream canopy for a hat, a ring of warm bulbs (three of them out), four tiny empty horses going round its middle, a sleepy fairground face on the central drum. Its ring of warm bulbs is its pride: bright yellow-white lights with small sparks between them. No text, no logo, no brand. Lightning and light element.", "green"),
  "escobruja": ("A witch's broom flying by itself: a crooked handle with a knot for an eye, bristles of straw blown back like hair, a small purple rag tied on that flutters like a cape. No witch. No text, no logo, no brand. Darkness and wind element.", "green"),
  "altavocin": (BABY + "A small battered portable speaker box come alive: a boxy cream and orange plastic body with rounded corners, one big round dark grille that is its open mouth, two round knobs above it for eyes with a white highlight each, a little carry handle on top, two tiny rubber feet, and a thin black wire tail ending in a jack plug. It trembles as if about to make a noise, cheeky look. No text, no logo, no brand. Lightning element.", "blue"),
  "bafleton": (FINAL + "A tall black stage speaker cabinet come alive, standing on four small castor wheels: two big round grey grilles one above the other like two mouths, two small glowing red lights for eyes at the top under a heavy brow, metal corner guards, and two thick black cables for arms ending in jack plugs, one raised. Big, loud and proud of it. No sound rings, no text, no logo, no brand. Lightning and darkness element.", "blue"),
  "cortadon": ("An enormous vulture that is a living piece of river cliff, perched upright, its two huge wings hanging half open at its sides like two rock walls. It has NO feathers at all: its body and wings are carved sandstone, built of flat horizontal strata, clear straight bands of ochre, cream and grey rock stacked one on another like a cliff face, with a few cracks, a few dark round holes like nest burrows across its chest, and square notches along the lower edge of the wings like broken ledges. A small pale bald head on a short neck, a collar of dry yellow grass round the neck, heavy-lidded sleepy old eyes, a short blunt beak. Stone feet. No bones, no skull. Wind and rock element.", "blue"),
  "teselonte": ("A large broad round fish seen from the side, made wholly of small square stone mosaic tiles in ochre, white, black, terracotta and sea-green laid in neat rows, with a few tiles missing here and there showing pale light through the gaps. A round calm eye made of ringed tiles, a small closed mouth, short fins and a fan tail also of tiles, and a few loose tiles drifting off its tail. It swims in the air: no water, no bubbles, no wall. Light and rock element.", "blue"),
  "alcarrion": ("An enormous wild boar lying down like a rounded hill, legs folded under it: a hairless hide of pale cracked sun-baked clay, with small tufts of thyme and one tiny olive bush growing on its back, a ridge of tall translucent pale gypsum crystal blades down its spine, two short clear crystal tusks, small ears, and one amber eye half open while the other stays shut. No fur, no ice, no fire. Earth and light element.", "blue"),
  "avutarca": ("A great bustard as big as a van, drawn as a bold simple cartoon and never as a realistic bird: an enormous broad body like a loaf, wider than it is tall, on two short thick sturdy legs, filling the frame from side to side; a thick proud neck rising at the left with a small pale grey head held high, a short pale beak, a proud half-closed eye, and on each side of the beak a huge sweep of long pale whiskers like a pair of wheat sheaves, the biggest thing on its head. Its whole back and its folded wings are a patchwork of dry fields seen from the air: big clear rectangles of stubble gold, warm brown and dark earth, each ruled with straight furrow lines, five or six fields in all, with a thin pale path between them. The chest is rust and the belly white. A faint orange ember glow along the lower edge of the wing. The tail is short and held low, NOT a fan. It is a bustard, nothing of a turkey, a partridge or a goose: no wattle, no fan tail. Fire and earth element.", "blue"),
  "martinebla": ("A night heron as tall as a house standing still on one thin leg: hunched and short-necked, a slate-black cap and back, pale grey breast, folded grey wings that fray into soft wisps of white mist at their tips and along the bottom, a thick dark beak pointing down, one large round red eye, and two long thin white plumes hanging from the back of its head and drifting like smoke. It spreads no wings. Water and darkness element.", "green"),
  "sietelomas": ("An immense lizard lying asleep on its belly, long and low: its back is a row of seven rounded grassy green hillocks one after another, with a tiny winding path and one tiny bench on them, dusk-violet flanks and legs, a long tail curled round a small lit street lamp, a few thin pale yellow threads strung from hump to hump like tram wires, a broad calm head resting on the ground with one eye open, round and amber like a street light, the other shut. No wings, no mane, no fangs. Lightning and darkness element.", "blue"),
  "travesierpe": ("A great legendary snake with no legs, reared up in one tall open S-curve that fills the frame from the lower right to the upper left, its head at the top looking down. A soft living snake of smooth midnight blue-black skin with a slightly paler indigo belly: no steel plates, no segments, no rings. Along the whole length of its back runs a railway track drawn in glowing molten gold: two thin parallel bright gold lines joined by short gold rungs, following every curve, the gold brightest at the bends. Behind its head rises a crest of three long thin curved arcs, like overhead wires bent into bows, sweeping back, with small white-yellow electric sparks jumping between them and from their tips. The tail ends in a long thin whip that curls upward. Narrow golden eyes. Colours: midnight blue-black, molten gold, white-gold sparks; nothing else. No windows, no wheels, no chimney, no smoke, no carriages, no hood, no fangs, no forked tongue, no wings, no horns. Metal and lightning element.", "green"),
  "mayriton": ("A great legendary ribbed newt, an amphibian and not a lizard or a dinosaur, standing tall and still on four slender legs with round soft toes, body lifted off the ground, neck stretched up and head held high looking down. Its head is a newt's: very broad and flat like a spade, wider than the neck, with a wide straight closed mouth and two small eyes set far apart on top. Its smooth wet skin is deep dark teal, blue-green like deep water, with a few sharp pale highlights and a slightly paler teal belly. From each flank five long thin pointed flint ribs spread outward and upward like an open fan or a crown, longest in the middle, each rib dark at the root and glowing ember orange to yellow-white at the tip, with a thin line of glowing orange cracks along the flank where they come out and a few tiny sparks rising from the tips. Its long flat tail rises behind it and turns into a broad curling sheet of clear bright pale-blue water, like a wave about to break, with a few drops flying from its edge. Under its feet a thin flat oval of still pale-blue water. Narrow ember-orange eyes. Colours: deep teal, ember orange, clear pale water blue; nothing else. Fire and water at once. No flame on the head, no wings, no horns, no feathery gills, no scales, no dorsal plates, no smile. Water and fire element.", "green"),
  "cantanoche": ("A great legendary toad standing tall on four long legs like a proud beast, chest out, head raised high and tilted slightly down toward the viewer. Its face is plainly a toad's: a very wide flat head, a very wide straight closed mouth from side to side, and two big eyes raised on top of the head like domes, with half-closed lids, pale-gold irises and a flat horizontal dark pupil. Its warty skin is rich deep violet with darker purple shadows. Its throat is one huge perfectly round globe of real night sky hanging under its jaw like a lantern, as big as its head: the globe is the BRIGHTEST thing in the picture, luminous deep blue crowded with large bright white stars and one bright milky band, with a pale glowing rim, and it casts strong pale star-blue light onto its chin, its jaw, its chest and the inside of its front legs. From above each eye rises one very long thin ribbon of star dust that arcs backward over its body like the tail of a comet, far beyond its back, scattering small white stars. Over its back and flanks hangs a wide mantle of darker violet night that flares out to both sides like a spread cape with a hem of long points, each point tipped with a falling white star. Colours: deep violet, bright star white, pale star-blue light, a touch of pale gold; nothing else. No moon, no crown, no horns, no tongue, no feathered wings, no smile. Darkness and light element.", "green"),
  "ballenares": ("A great legendary whale made of a wheat field: a long slender rorqual seen three-quarters from the front left, breaching. Its long head and the front half of its body rise at a slant out of a wave of ripe wheat that runs along the whole bottom edge of the picture, the stalks and ears of wheat parting and curling like surf round it; one long narrow flipper is lifted clear on the near side; further right its broad tail flukes rise out of the wheat, their edge ragged like cut stubble. Its skin is straw: warm straw gold marked with a few fine parallel lines like combed straw, and a paler cream underside. Its throat pleats, running from the chin back to the flipper, are plough furrows: long parallel grooves of red-brown clay between cream ridges. Two round straw bales, each showing its spiral end, ride on its back as barnacles would. From the top of its head rises a small spout that is a puff of golden chaff and loose straws with one single red poppy in it. A long gentle closed mouth line, a small sleepy half-closed dark eye with a white highlight, the kind face of a very old, very patient animal. One small white stork with black wing tips, a red beak and red legs stands calmly on its back beside the bales, tiny beside it, which shows how enormous the whale is. Colours: straw gold, warm ochre shadow, cream, red clay, one poppy-red dot, the stork's white; nothing else. Absolutely no blue, no teal, no grey skin and no water anywhere: every shadow is warm brown or ochre, never bluish. No teeth, no open mouth, no ball-shaped body, no jet of water, no sea, no sky, no sun. Water and plant element.", "green"),
  "cubitin": (FINAL + "A big ice cube living in a glass of fizzy soft drink, seen from the front. The glass is a plain tall straight soda tumbler, much taller than it is wide, with a flat rim and a thick flat base, drawn as clear see-through glass with a pale blue-white edge and one long white shine down its side. It is filled almost to the top with dark brown fizzy cola soda, with small round bubbles rising through it and a thin line of pale fizz at the surface. The creature itself is one large chunky ice cube with softly rounded corners, pale icy blue and white, bobbing at the top so that half of it sticks out above the rim: its whole front face carries two big round innocent dark eyes with white highlights, set wide apart, a tiny open smile and two faint blue blushing cheeks. Two smaller plain ice cubes with no faces float lower down in the drink. One striped drinking straw, red and white, leans out of the glass to one side with a bend near its top, and one round slice of yellow lemon is wedged on the rim on the other side. Tiny drops of water on the outside of the glass. The glass has no face, no arms, no legs and no handle: only the ice cube has a face. A soft drink for children at a summer table. Tall and narrow in outline. No text, no label, no logo, no brand, no bottle, no can. Ice and water element.", "magenta"),
  "galletin": (FINAL + "A short wide glass of milk crammed with biscuits, seen from the front. The glass is a low squat straight-sided drinking tumbler with a flat base, wider than it is tall, with thick walls, never a bowl and never a jar, filled to the brim with creamy white milk so that it looks solid white and opaque, with a pale blue shadow on one side. The face is on the milk, on the front of the glass: two closed happy eyes like little upturned arcs, big round pink cheeks and a small blissful smile with a white milk moustache above it. Out of the top of the glass stick three large round plain tea biscuits, golden tan, standing upright side by side and overlapping, each one turned to face us so that we see its full flat round face like a coin: a perfect circle with a ring of tiny dark dots just inside its edge and a smooth blank middle. They are thin flat discs, never loaves, never bread, never thick. One more of the same round biscuits lies flat and tilted on top of them like a beret. Two small splashes of milk reach over the rim at the sides like two tiny round hands, and one drop of milk runs down the glass. A few crumbs. Short, wide and heavy in outline, never tall. The biscuits are blank: no letters, no writing, no stamp, no picture on them. No text, no logo, no brand, no straw, no spoon, no handle, no leaves, nothing green. Sweet breakfast creature.", "green"),
  "chupetoso": ("A baby's dummy come alive as a tiny, round, sleepy bear cub, seen from the front. Its face is the dummy's round button: a big honey-coloured disc with two tiny round dark dots for eyes, set wide apart, with no eyebrows and no eyelids, calm and sleepy and never frowning, a small white muzzle with a little dark nose and a small contented smile, and a faint pink cheek on each side. On the very top of the head, two tiny honey-coloured bear ears, each no bigger than an eye's width, close to the head. BEHIND the face lies the dummy's shield: one flat butterfly-shaped plate, clearly wider than it is tall, whose two rounded lobes stick out to the left and to the right of the face at the height of the eyes and cheeks, never above the head, like the mouth shield of a baby's dummy. The whole shield is patterned in a neat chequerboard of cream, sand and soft coral squares, each square at least three pixels wide, and each lobe has one small round breathing hole. Below the face hangs the dummy's cream ring, a thick round hoop as wide as the face, which it sits on and rocks on like a rocking chair. Two tiny round honey-coloured paws rest on the ring, with no legs to be seen. One small sleepy bubble at the corner of its mouth. It must read at a glance both as a baby's dummy and as a bear cub, and never as a mouse: nothing large and round stands on top of the head. No letters, no logo, no brand mark, no teat showing, no bottle, no bib, no ribbon. Darkness element, the gentle kind: bedtime.", "blue"),
  "vellocin": ("A newborn lamb on four thin black legs far too long for it, knock-kneed and splayed, one knee giving way. A small lumpy fleece of six or seven big fat curls like a cauliflower, cream white, its lower curls dusty ochre from the road. A long narrow black face, clear of the wool, with a rounded nose, two sleepy half-shut eyes with a white highlight and a tiny yawning mouth, two very long black ears that hang out sideways and droop, and one cream curl on its forehead. A big terracotta clay bell on a cord hangs from its neck, nearly as big as its head. No horns at all, no braids, no perfect round ball of wool, no yellow wool, no blue, no lightning. Earth element. No text, no logo, no brand.", "magenta"),
  "trashumon": (BIG + "A huge wide ewe that has walked the drove road for ever, in full stride, long and heavy like a removal van: a great lumpy fleece of big fat curls like a cauliflower, cream white above and dusty ochre below, on four short sturdy black legs. A long black face with a rounded nose, held low and forward, half-shut patient eyes that look bored and a stalk of dry grass in its mouth, two long black ears hanging out sideways, a big terracotta clay bell at its neck. Out of the wool on its back peep two small black lamb heads, one looking ahead and one asleep. Behind it, in place of a tail, one round rolling cloud of ochre dust joined to its body. No horns at all, no braids, no yellow wool, no blue. Earth and wind elements. No text, no logo, no brand.", "magenta"),
  "mastuelo": ("A mastiff puppy sitting down heavily, wearing a skin three sizes too big: fawn sandy coat in thick soft folds that pile up round its ankles and over its brow, a dark brown muzzle with big hanging jowls, droopy ears, two droopy eyes with a white highlight looking up, thoroughly unimpressed, and huge paws. Round its neck a wide heavy band of dark grey iron with long pale iron spikes sticking outwards, a grown dog's wolf collar, so big that it rests on its shoulders like a hoop and tilts to one side. The collar is the biggest and clearest thing on it. Not eager, no tongue out, no wagging. Metal element. No text, no logo, no brand.", "green"),
  "carlancon": (BIG + "An enormous old shepherd's mastiff standing square on four pillar legs, as wide as a sofa: fawn sandy coat with loose folds at the neck, a dark brown muzzle with great hanging jowls, small droopy ears and two droopy half-shut eyes that have seen everything. Round its thick neck a very wide collar of dark grey iron with seven long pale iron spikes sticking outwards, the clearest thing on it. On top of its broad back a small cream-white lamb with a black face lies fast asleep. Calm, heavy and slow, never snarling, mouth closed, no moustache, no beard, no fangs. Metal element. No text, no logo, no brand.", "green"),
  "duquin": ("An eagle owl chick, tall and narrow like a little tower and never a ball: a body of ragged pale slate-grey down, a rust-brown flat face, a short dark hooked beak, and two huge round glowing orange eyes, the only bright thing on it, staring very seriously. On its head two long feather tufts much too big for it, dark slate, one straight up and one flopped over. Round its neck a ruff of rust feathers like an old duke's collar, askew. Two big feathered feet, one stepping on the other. No leaves, no hood, no clock, no white face disc, no bow tie. Darkness element. No text, no logo, no brand.", "green"),
  "granducon": (BIG + "A great eagle owl, very tall, upright and narrow like a duke in a long cloak: dark slate-blue wings folded round it to the ground like a cape with rust-brown edges, a rust breast with a few dark bars, a wide stiff ruff of pale rust feathers round its neck like an old nobleman's collar, a small stern head with two long ear tufts swept up and outwards, one brow raised, a dark hooked beak held high. Its two round eyes burn bright orange like embers, and small orange embers glow along the hem of its cape. Very dignified, looking down its beak. No leaves, no hood, no bow, no crown, no clock. Darkness and fire elements. No text, no logo, no brand.", "green"),
  "sisillo": ("A little bustard chick, a small sandy ground bird shaped like an upside-down spoon: a low small oval body with brown speckles and stubby wings, on two sturdy yellow legs, and from it a thin straight neck twice as long as its body, stretched up like a periscope, sandy with one loose white stripe, ending in a small round head with two very big round yellow eyes wide open and a short grey beak blowing a raspberry with a tiny pink tongue. Three green wheat blades stick up round its feet, joined to it. No crest, no curl, no long tail. Wind element. No text, no logo, no brand.", "magenta"),
  "sisonazo": (SLIM + "A male little bustard showing off in the wheat, one foot stamping: a plump partridge-shaped body with a sandy brown back and a clean white belly, short rounded wings half open with big white panels, two sturdy yellow legs, and a proud thick neck puffed up like a black velvet scarf with one bold white V across it and a white band under it. A small sandy head thrown back with smug half-shut yellow eyes and a short beak wide open blowing a raspberry with a pink tongue. A bunch of green wheat ears stands up behind it like a peacock's fan it made for itself. No crest, no crown, no long tail. Wind and plant elements. No text, no logo, no brand.", "magenta"),
  "taludin": ("A bee-eater chick that has never left home: it wears its burrow. A rounded lump of ochre sandy earth bank like a boot, with two layers of paler sand and one small stone in it, and out of the round dark hole in its front pokes the chick's round dusty turquoise head with a yellow chin, a black stripe through two big round red-brown eyes, and a very long thin black beak that curves downwards, much longer than its head, with one tiny yellow spark at its tip. Two little grey feet stick out under the lump of earth. No crest, no curl. Electric element. No text, no logo, no brand.", "magenta"),
  "abejarrayo": (SLIM + "A bee-eater, slim and sleek, perched upright on nothing, leaning forward like a racer, wings half open and pointed: a chestnut-red crown and back turning to gold on the shoulders, a bright lemon-yellow throat edged with a black line, a black mask through a bright red eye, a clear turquoise belly, and a very long thin black beak curving down, held up with a striped wasp in its tip. Its turquoise tail is long, with two needle-thin middle feathers far longer than the rest that end in small yellow zigzag sparks. Dusty ochre feet. Very pleased with its own colours. No crest, no flames. Electric and earth elements. No text, no logo, no brand.", "magenta"),
  "mapillo": (BABY + "A small cheeky raccoon cub peeping out from behind a low heap of odds and ends, seen from the front: we see its round head, its two small front paws and the top of its chubby body. Soft grey fur, plain and unstriped, a pale cream muzzle and belly, the natural dark mask of a raccoon round its two big round shining eyes, two small round ears with pale rims, a little dark nose and a sly closed smile with no tongue. In its two small dark paws it holds up one shiny silver teaspoon, proudly, with a sparkle on it. Behind it just the tip of a short fluffy tail with two soft dark rings. No stripes or zigzags anywhere on its body, no spiky fur, no collar, no clothes, no tongue showing. The heap is three plain things only: a blank bottle top, a button and a nut. No text, no letters, no logo, no brand. Darkness element.", "magenta"),
  "mapachorro": (FINAL + "The reference raccoon cub grown up into a big burly raccoon, drawn large so that it fills the picture from top to bottom: a huge barrel chest, a broad round belly, thick heavy arms and a wide short neck, standing upright on two short sturdy back legs, chin up and proud, clearly a heavyweight and far bigger and stronger than the cub. The same soft plain grey fur, cream muzzle and belly, the same natural dark mask round its eyes and the same small round ears as the reference; a thick fluffy tail with soft dark rings held up behind; the cub's silver teaspoon tucked behind one ear. In front of it, pushed with both paws on the handle, a big wire shopping trolley that comes up to its chest and is nearly as wide as the raccoon, on four wheels, heaped well above its rim with exactly three large finds, each drawn big and clear: a table lamp with a cream shade standing tallest, one big brown boot, and one large square wall tile glazed in blue and white checks leaning at the front. A satisfied half-closed smile, no tongue. Its body is plain grey: no stripes, bands or zigzags across the body, no spiky or punk fur, no long tongue, no claws spread, no arms crossed, no collar, no clothes, no sack, no eye patch. No text, no letters, no numbers, no logo, no brand on anything. Darkness and earth element.", "magenta"),
  "dudu": (BABY + "A small rag rabbit that is a child's comfort blanket come alive, an original soft toy with no label, no tag and no ribbon. Its head is one big round ball of soft warm cream plush, a cream and never a pure white. High in the middle of the face sits one BIG round caramel-brown nose, the first thing one sees, as wide as a quarter of the face. Two tiny dark dot eyes set wide apart, and under the nose a thin smile drawn as one dark curved line. Two short soft ears hang down at the sides of the head, cream outside, their inside cream with a few small mustard-yellow dots for stars. Two short stuffed cream arms are held open, asking for a hug. It has no legs: its body is the blanket itself, a soft square of cloth hanging from under the head like a little cloak, its front panel cream with a few small mustard-yellow star dots set well apart, each dot two pixels square, its side and back panels plain slate blue-grey. From the blanket's lower edge hang four long soft tails of cloth, each ending in a round knot and each different: one with broad navy and cream stripes two pixels wide, one plain mid grey, one plain charcoal, one cream with mustard-yellow dots. Tender and a little cheeky, floating just off the ground. Colours: warm cream, caramel brown, mustard yellow, slate blue-grey, navy, grey and charcoal, nothing else: no red, no orange, no terracotta, no pink. Light element.", "green"),
  "dudurrey": (FINAL + "The reference rag rabbit grown into the king of the comfort blankets, standing tall and upright on two short legs that end in round knots of cloth, the same soft toy made of plush and cloth, with no label, no tag and no ribbon. The same big round warm cream plush head with the same BIG round caramel-brown nose high in the middle of the face, two tiny dark eyes set wide and a thin dark curved smile, held high; its two ears now stand straight up, cream outside, their inside cream with small mustard-yellow star dots. On its head, a little to one side, sits a small slightly crooked gold crown with three points. Its blanket has become a very long king's cape tied at the neck with a bow of broad navy and cream stripes, falling from its shoulders to the ground and trailing behind it: plain slate blue-grey on the outside, and on the inside a deep navy night sky with small bright mustard-yellow and pale stars that really shine, the lining shown wide open on one side where a short cream arm holds the cape out with a flourish. A plain cream plush body under the cape, and each foot a round knot of cloth, one striped navy and cream, one charcoal. Noble and funny, pleased with itself, never fierce. Not a hare and not a lion: no brown fur, no mane. Colours: warm cream, caramel brown, slate blue-grey, deep navy, mustard yellow and gold, nothing else: no red, no orange, no terracotta. Light and darkness elements.", "green"),
}
## A grown form drawn with its first form as a second reference, so the two read as one family.
FAMILY = {"castanazo": "castasca", "olivarro": "aceitun", "anadon": "patuco", "urracero": "chatarraca",
  "somierana": "muellin", "torreon": "torrejin", "vencejet": "vencejin", "tejagato": "callejin", "navileon": "lazileo",
  "planeon": "cernillo", "mangaviento": "planeon", "cernillo": "mangaviento", "extravion": "maletin", "radiogrillo": "antenillo",
  "pinzarro": "cangrillo", "acequion": "cangrillo", "lagarrisco": "lagarroca", "murallon": "lagarroca", "chisparron": "chispin", "relampardal": "chispin",
  "cristalejo": "yesin", "alpargaton": "espartin", "caniculon": "achicharron", "porrazo": "churrin", "raposal": "raposin", "farolera": "lucerna",
  "graveron": "gravilla",
  "mapachorro": "mapillo", "trashumon": "vellocin", "carlancon": "mastuelo", "granducon": "duquin", "sisonazo": "sisillo",
  "abejarrayo": "taludin", "praderon": "barrizal", "dudurrey": "dudu"}
## Later forms that leave their family's material behind: what the family reference is told to hand down.
CLEAN = {"praderon": "keep its browns and cream, its long ears, its round cheeks and its face so the two plainly read as one family, but not its "
  "proportions, its pose or its material: this one has no mud at all, it is dry, clean and fluffy, with no drips, no cracks and no twig."}
## Creatures the mascot's body would creep into: another finished one shows them the style.
STYLE_FROM = {"chupetoso": "huchin", "alcionin": "chispin", "miliarin": "lagarroca", "duquin": "lagarroca", "sisillo": "lagarroca", "taludin": "lagarroca"}
## Read one pixel a cell of the grid they were drawn on, when the picture shows one: shrinking blurs
## their eye highlights and cheeks away.
ON_GRID = {"cortadon", "teselonte", "alcarrion", "avutarca", "martinebla", "sietelomas", "castanazo", "aceitun", "olivarro", "patuco", "anadon", "urracero", "somierana", "torrejin",
  "torreon", "vencejin", "vencejet", "callejin", "tejagato", "tortillin", "regalin", "lazileo", "navileon",
  "cernillo", "planeon", "mangaviento", "maletin", "extravion", "antenillo", "radiogrillo", "estelilla", "huchin",
  "cangrillo", "pinzarro", "acequion", "lagarroca", "lagarrisco", "murallon", "chispin", "chisparron", "relampardal",
  "cristalejo", "ninfilla", "birretin", "alpargaton", "caniculon", "porrazo", "raposal", "farolera",
  "garabato", "graveron",
  "cubitin", "galletin", "chupetoso",
  "mapillo", "mapachorro", "alcionin", "miliarin", "vellocin", "trashumon", "mastuelo", "carlancon", "duquin", "granducon", "sisillo", "sisonazo",
  "taludin", "abejarrayo", "praderon", "dudu", "dudurrey"}

## Coiled creatures: the background shows through their loops.
HOLLOW = {"chupetoso", "bafleton", "alcarrion", "avutarca", "teselonte"}
## Drawn with loose marks round them (sparks, notes): only the largest joined shape is kept.
LOOSE = {"altavocin", "sisonazo"}
INK = (0, 0, 66)

def snap(src: Path, dst: Path, grid=64, colours=24, kin: Path | None = None, on_grid=False, fine=False):
    """Crop to the subject, fit it on a grid x grid canvas and cut the palette. With `kin`, a finished
    sprite of the same family, its colours lead the palette; with `kin` or `on_grid`, a picture drawn
    on a pixel grid that fits the canvas is read one pixel a cell, and any other is shrunk (with `kin`,
    its outline drawn again in INK). With `fine`, the grid looked for is a small one, and a picture
    read on it that is a little too large for the canvas loses its most repeated rows and columns."""
    im = Image.open(src).convert("RGBA")
    # A faint haze the model leaves on a transparent background is not part of the subject.
    im.putalpha(im.getchannel("A").point(lambda a: a if a > 128 else 0))
    out = Image.new("RGBA", (grid, grid), (0, 0, 0, 0))
    cells = _cells(im, *((5.0, 11.0) if fine else ())) if kin or on_grid else None
    if fine and cells and grid < max(cells.size) <= grid * 1.4:
        cells = _squeezed(cells, grid - 2)
    if cells and max(cells.size) <= grid:
        if kin:
            cut = _in_family(cells, cells.getchannel("A"), kin, colours * 2 // 3)
        else:
            cut = _merged(cells, colours)
        _ink_rim(cut)
        out.paste(cut, ((grid - cut.width) // 2, grid - cut.height))
        out.save(dst)
        return
    box = im.getbbox() or (0, 0, *im.size)
    im = im.crop(box)
    side = max(im.size)
    sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    sq.paste(im, ((side - im.width) // 2, side - im.height))
    small = sq.resize((grid - 4, grid - 4), Image.LANCZOS)
    alpha = small.getchannel("A").point(lambda a: 255 if a > 110 else 0)
    if kin is None:
        rgb = small.convert("RGB").quantize(colours, method=Image.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
        cut = Image.merge("RGBA", (*rgb.split(), alpha))
    else:
        cut = _in_family(small, alpha, kin, colours * 2 // 3)
        cut = Image.merge("RGBA", (*_inked(cut.convert("RGB"), alpha, sq).split(), alpha))
    out.paste(cut, (2, 4))
    out.save(dst)

def _squeezed(cells, most):
    """`cells` made to fit a square of `most` by taking out, evenly along it, the columns and rows that
    repeat their neighbour most: the lines of a drawing stay one pixel thick, as shrinking would not leave them."""
    scale = most / max(cells.size)
    for turn in range(2):
        length = cells.width
        gone = length - round(length * scale)
        if gone > 0:
            px = cells.load()
            same = [sum(px[x, y] == px[x - 1, y] for y in range(cells.height)) for x in range(1, length)]
            drop = set()
            for part in range(gone):
                first, last = 1 + part * (length - 1) // gone, 1 + (part + 1) * (length - 1) // gone
                drop.add(max(range(first, max(last, first + 1)), key=lambda x: same[x - 1]))
            kept = [x for x in range(length) if x not in drop]
            narrow = Image.new("RGBA", (len(kept), cells.height), (0, 0, 0, 0))
            for to, x in enumerate(kept):
                narrow.paste(cells.crop((x, 0, x + 1, cells.height)), (to, 0))
            cells = narrow
        cells = cells.transpose(Image.TRANSPOSE)
    return cells


def _merged(cells, colours, near=28):
    """`cells` with each colour moved to the most common colour near it, at most `colours` of them:
    a small patch of its own colour (an eye highlight, a cheek) is kept, as a median cut would not."""
    counts = sorted(((n, c[:3]) for n, c in cells.getcolors(1 << 16) if c[3]), reverse=True)
    def gap(a, b): return sum((a[i] - b[i]) ** 2 for i in range(3))
    kept = []
    for _, colour in counts:
        if len(kept) < colours and all(gap(colour, k) > near ** 2 for k in kept):
            kept.append(colour)
    out = cells.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            if px[x, y][3]:
                px[x, y] = (*min(kept, key=lambda k: gap(px[x, y], k)), 255)
    return out

def _pitch(profile, least=7.0, most=26.0):
    """(how sharply, cell size, offset) the peaks of `profile` repeat: the grid a picture's edges sit on."""
    mean = sum(profile) / len(profile) + 1e-9
    best = (0.0, 0.0, 0.0)
    for step in range(round(least * 20), round(most * 20) + 1):
        size = step / 20
        for half in range(int(size * 2)):
            at, hits = half / 2, []
            while at < len(profile) - 1:
                hits.append(profile[round(at)])
                at += size
            best = max(best, (sum(hits) / len(hits) / mean, size, half / 2))
    return best

def _cells(im, least=7.0, most=26.0):
    """The picture read one pixel a cell of the grid it was drawn on, cropped; None when it shows no clear grid."""
    from PIL import ImageChops
    flat = Image.new("RGB", im.size, (0, 0, 0))
    flat.paste(im, mask=im.getchannel("A"))
    across = ImageChops.difference(flat, ImageChops.offset(flat, 1, 0)).convert("L").resize((im.width, 1), Image.BOX)
    down = ImageChops.difference(flat, ImageChops.offset(flat, 0, 1)).convert("L").resize((1, im.height), Image.BOX)
    (sharp_x, wide, left), (sharp_y, tall, top) = _pitch(list(across.get_flattened_data()), least, most), _pitch(list(down.get_flattened_data()), least, most)
    if min(sharp_x, sharp_y) < 4 or abs(wide - tall) > 0.5:
        return None
    columns, rows = int((im.width - left) / wide) + 2, int((im.height - top) / tall) + 2
    out = Image.new("RGBA", (columns, rows), (0, 0, 0, 0))
    for row in range(rows):
        for column in range(columns):
            x, y = left + 1 + (column - 1) * wide, top + 1 + (row - 1) * tall
            core = (round(x + wide * 0.3), round(y + tall * 0.3), round(x + wide * 0.7), round(y + tall * 0.7))
            if core[0] < 0 or core[1] < 0 or core[2] > im.width or core[3] > im.height:
                continue
            r, g, b, a = im.crop(core).resize((1, 1), Image.BOX).getpixel((0, 0))
            if a > 200:
                out.putpixel((column, row), (r, g, b, 255))
    _drop_specks(out)
    return out.crop(out.getbbox()) if out.getbbox() else None

def _drop_specks(im, least=12):
    """Clears the loose bits of `im`: groups of fewer than `least` touching pixels."""
    px, seen = im.load(), set()
    for start in [(x, y) for y in range(im.height) for x in range(im.width)]:
        if start in seen or not px[start][3]:
            continue
        group, stack = [], [start]
        seen.add(start)
        while stack:
            x, y = stack.pop()
            group.append((x, y))
            for near in [(x + dx, y + dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)]:
                if 0 <= near[0] < im.width and 0 <= near[1] < im.height and near not in seen and px[near][3]:
                    seen.add(near)
                    stack.append(near)
        if len(group) < least:
            for at in group:
                px[at] = (0, 0, 0, 0)

def _ink_rim(im, dark=105):
    """Turns the dark pixels on the rim of `im` to INK: an outline the model drew in a dark colour of its own."""
    px = im.load()
    def clear(x, y): return not (0 <= x < im.width and 0 <= y < im.height) or not px[x, y][3]
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a and 0.3 * r + 0.59 * g + 0.11 * b < dark and any(clear(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px[x, y] = (*INK, 255)

def _in_family(small, alpha, kin, colours):
    """`small` in the colours of `kin` plus `colours` more, cut from the pixels no colour of `kin` is near."""
    own = [c for _, c in sorted(Image.open(kin).convert("RGB").getcolors(4096), reverse=True) if c != (0, 0, 0)][:24]
    solid = [p[:3] for p, a in zip(small.get_flattened_data(), alpha.get_flattened_data()) if a]
    far = [p for p in solid if min(sum((p[i] - c[i]) ** 2 for i in range(3)) for c in own) > 36 ** 2] or solid
    strip = Image.new("RGB", (len(far), 1))
    strip.putdata(far)
    extra = strip.quantize(colours, method=Image.MEDIANCUT, dither=Image.Dither.NONE).getpalette()[:colours * 3]
    both = own + [tuple(extra[i:i + 3]) for i in range(0, len(extra), 3)]
    palette = Image.new("P", (1, 1))
    palette.putpalette([v for c in both for v in c] + [0] * (768 - 3 * len(both)))
    rgb = small.convert("RGB").quantize(palette=palette, dither=Image.Dither.NONE).convert("RGB")
    clean = Image.new("RGBA", small.size, (0, 0, 0, 0))
    clean.paste(rgb, mask=alpha)
    return clean

def _inked(rgb, alpha, big):
    """`rgb` with its outline in INK: the rim of every thick shape, and each pixel whose share of the big
    picture is a third dark line or more. A line thinner than a pixel is otherwise blurred away."""
    from PIL import ImageChops
    px, solid = rgb.load(), alpha.load()
    w, h = rgb.size
    def clear(x, y): return not (0 <= x < w and 0 <= y < h) or not solid[x, y]
    rim = {(x, y) for y in range(h) for x in range(w)
        if solid[x, y] and any(clear(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))}
    for x, y in rim:
        if any(not clear(x + dx, y + dy) and (x + dx, y + dy) not in rim for dx in (-1, 0, 1) for dy in (-1, 0, 1)):
            px[x, y] = INK
    dark = ImageChops.multiply(big.convert("L").point(lambda v: 255 if v < 70 else 0), big.getchannel("A").point(lambda a: 255 if a > 128 else 0))
    lines = dark.resize(rgb.size, Image.BOX).load()
    for y in range(h):
        for x in range(w):
            if solid[x, y] and lines[x, y] > 76:
                px[x, y] = INK
    return rgb

def _sheet(picture: Path, dst: Path, cell=8, side=1024) -> Path:
    """`picture` enlarged to `cell` pixels a pixel in the middle of a white sheet, written to `dst`."""
    drawn = Image.open(picture).convert("RGBA")
    drawn = drawn.resize((drawn.width * cell, drawn.height * cell), Image.NEAREST)
    sheet = Image.new("RGB", (side, side), "white")
    sheet.paste(drawn, ((side - drawn.width) // 2, (side - drawn.height) // 2), drawn)
    sheet.save(dst)
    return dst


def key_blue(path: Path, hollow=False):
    """Turns a flat pure-blue background into alpha, flood-filled from the corners so blue inside the subject
    stays; with `hollow`, for a coiled body with no blue of its own, the background seen through it goes too."""
    from PIL import ImageDraw
    im = Image.open(path).convert("RGBA")
    px = im.load()
    def is_bg(p): return p[2] > 150 and p[0] < 110 and p[1] < 130
    mask = Image.new("L", im.size, 0)
    mp = mask.load()
    stack = [(0, 0), (im.width - 1, 0), (0, im.height - 1), (im.width - 1, im.height - 1)]
    if hollow:
        stack = [(x, y) for y in range(im.height) for x in range(im.width) if is_bg(px[x, y])]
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

def whole(path: Path):
    """Leaves in the picture at `path` only its largest joined shape."""
    im = Image.open(path).convert("RGBA")
    px = im.load()
    seen, shapes = set(), []
    for y in range(im.height):
        for x in range(im.width):
            if px[x, y][3] and (x, y) not in seen:
                shape, todo = [], [(x, y)]
                seen.add((x, y))
                while todo:
                    cx, cy = todo.pop()
                    shape.append((cx, cy))
                    for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                        if 0 <= nx < im.width and 0 <= ny < im.height and px[nx, ny][3] and (nx, ny) not in seen:
                            seen.add((nx, ny))
                            todo.append((nx, ny))
                shapes.append(shape)
    for shape in sorted(shapes, key=len)[:-1]:
        for x, y in shape:
            px[x, y] = (0, 0, 0, 0)
    im.save(path)


def main(names, cut=False):
    RAW.mkdir(exist_ok=True)
    for name in names or CREATURES:
        style = STYLE_FROM.get(name, REFERENCE)
        ref = RAW / (f"raw_{style}.png" if style == REFERENCE else f"style_{style}.png")
        if not ref.exists() and (OUT / f"{style}.png").exists():
            # The finished picture, enlarged on white, stands in for a raw one that is gone.
            done = Image.open(OUT / f"{style}.png").convert("RGBA").resize((768, 768), Image.NEAREST)
            sheet = Image.new("RGB", done.size, "white")
            sheet.paste(done, (0, 0), done)
            sheet.save(ref)
        old = name in OLD_SCALE
        trial = name in LEGENDS or old
        text, key = CREATURES[name]
        raw = RAW / f"raw_{name}.png"
        if old:
            text = OLD_STYLE + ANCIENT + text + OLD_SCALE[name]
        else:
            legend = LEGEND_STYLE
            for stern, kind in GENTLE.get(name, ()):
                assert stern in legend
                legend = legend.replace(stern, kind)
            text = legend + text if trial else STYLE + SHAPE.get(name, LINE.get(name, CUTE)) + text
        if key == "blue":
            cmd = [sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(raw), text + " The background is one flat solid pure blue (#0000FF), edge to edge, nothing else on it.", "--aspect", "1:1"]
        else:
            cmd = [sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(raw), text, "--transparent", "--key", key, "--aspect", "1:1"]
        if name != REFERENCE and ref.exists():
            cmd += ["--ref", str(ref)]
            round_too = "" if name in LINE or name in SHAPE or trial else ", roundness"
            if name in FAMILY:
                first = Image.open(OUT / f"{FAMILY[name]}.png").convert("RGBA").resize((768, 768), Image.NEAREST)
                kin = Image.new("RGB", first.size, "white")
                kin.paste(first, (0, 0), first)
                kin.save(RAW / f"family_{FAMILY[name]}.png")
                cmd += ["--ref", str(RAW / f"family_{FAMILY[name]}.png")]
                cmd[5] += (f" Match the first reference image's pixel size, outline colour, shading and palette handling exactly; it shows "
                  "the style only. The second reference image is this creature's own " + ("grown form: draw it younger as described" if name in YOUNGER else "first form") + ": " + CLEAN.get(name, "keep its colours, materials, "
                  "markings and face so the two plainly read as one family, but not its proportions or its pose."))
            elif old and (OLD_DRAWN / f"{name}.png").exists():
                # Both references at 8 pixels a cell on a 1024 sheet: the new picture keeps that pixel and is half as large again.
                cmd[cmd.index("--ref") + 1] = str(_sheet(OUT / f"{REFERENCE}.png", RAW / "fine_reference.png"))
                cmd += ["--ref", str(_sheet(OLD_DRAWN / f"{name}.png", RAW / f"small_{name}.png"))]
                cmd[5] += (" The first reference image shows only how the game's pixels, outline and flat shading look: match that pixel craft "
                  "and that exact size of pixel, but nothing of its shape, roundness, face, colours or size. The second reference image is "
                  "this very creature as it was drawn before, when it was drawn too small and too simple: keep its colours, materials, "
                  "markings and the look of its face so that it is plainly the same character. Draw it again with pixels of exactly the "
                  "same size as in the references, but one and a half times as large in the picture: it now spans three quarters of the "
                  "picture's width, so it is made of many more pixels, with a smaller head for its body, a clean one-pixel outline, "
                  "more of its detail, and the small things that give its scale drawn crisp, each on the same pixel grid as the body.")
            elif name in FIRST and (FIRST_DRAWN / f"{name}.png").exists():
                cmd[cmd.index("--ref") + 1] = str(_sheet(OUT / f"{REFERENCE}.png", RAW / "coarse_reference.png", cell=10))
                cmd += ["--ref", str(_sheet(FIRST_DRAWN / f"{name}.png", RAW / f"first_{name}.png", cell=10))]
                cmd[5] += (" The first reference image shows only how the game's pixels, outline and flat shading look: match that pixel craft "
                  "and that exact size of pixel, but nothing of its shape, roundness, face, colours or size. The second reference image is "
                  "this very creature as first drawn and then cut down to the game's grid, which spoilt some of its lines. Draw it again "
                  "just as it is there: the same pose, shapes, colours and size in the picture, with large square pixels of exactly the size "
                  "of the reference's, no smaller, so that the whole sprite is no more than 94 of them wide. Every line one clean pixel "
                  "thick. Put right what the cutting spoilt: " + FIRST[name])
            elif trial:
                cmd[5] += " The reference image shows only how the game's pixels, outline and flat shading look: match that pixel craft, but nothing of its shape, roundness, face, colours or size; this creature is larger and finer."
            else:
                cmd[5] += f" Match the reference image's pixel size, outline colour, shading{round_too} and palette handling exactly; the reference shows the style only, draw the creature described."
        if not cut:
            subprocess.run(cmd, check=True)
        if key == "blue":
            key_blue(raw, name in HOLLOW)
        if trial:
            snap(raw, OUT / f"{name}.png", grid=LEGEND_GRID, colours=32, on_grid=old or name in FIRST, fine=old or name in FIRST)
            plumage.recolour_file(OUT / f"{name}.png", name, "front")
            print("made", name)
            continue
        if name in LINE:
            snap(raw, OUT / f"{name}.png", colours=36, kin=OUT / f"{REFERENCE}.png")
        else:
            snap(raw, OUT / f"{name}.png", on_grid=name in ON_GRID)
        if name in LOOSE:
            whole(OUT / f"{name}.png")
        plumage.recolour_file(OUT / f"{name}.png", name, "front")
        print("made", name)

if __name__ == "__main__":
    main([a for a in sys.argv[1:] if a != "--cut"], "--cut" in sys.argv)
