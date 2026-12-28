"""Battle backdrops and the title picture drawn by Gemini, into assets/battle/ and assets/title/.

  .venv/bin/python engine/lillomon/tools/art/scenes.py [name...]   (no names: all; from the repo root)
Billed per image; `--recut` cuts the backdrops again from tools/art/source/scenes/, and the title
from tools/art/source/title.png, with no new image. Backdrops are cut to a GRID pixel grid (wide,
tall) and 56 colours: at four screen measures a pixel, the creatures' own grain, that fills a phone
held either way, with a sky of clouds behind the boxes of an upright one. HORIZON in
view/backdrop.gd is where their open ground begins. The title keeps its size. Nothing in them is drawn from a real brand, sign or person.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

ASSETS = Path(__file__).resolve().parents[2] / "assets"
RAW = Path(tempfile.gettempdir()) / "lillomon-art"
GRID = (420, 560)
## The backdrops as drawn, kept out of the game.
SCENES_SOURCE = Path(__file__).resolve().parent / "source" / "scenes"
## The title picture as drawn, kept out of the game.
SOURCE = Path(__file__).resolve().parent / "source" / "title.png"
BACKDROP = ("Pixel art background for a turn-based creature battle in a 16-bit handheld role-playing game. Seen from "
  "eye level, bright daylight, cheerful saturated colours, crisp square pixels, no anti-aliasing, dark navy "
  "outlines, two or three shading steps per colour. A tall upright picture in three bands. The bottom two fifths "
  "are open, flat, empty ground where two creatures will stand: plain, evenly coloured, with no tufts, stones, "
  "flowers, puddles or objects on it. The middle fifth is the scenery, standing on a level horizon. The top two "
  "fifths are sky only, and never flat: big layered cumulus clouds in three tones piled above the horizon, smaller "
  "ones higher up, the blue deepening toward the top. No characters, no creatures, no animals, no text, no letters, no logos, no interface, no "
  "frame. ")
## The same for a fight under a roof: no sky, the scenery up to the top.
INDOORS = BACKDROP.split("The middle fifth")[0] + ("The upper three fifths are the inside of the building, seen "
  "straight on, standing on a level line where the floor meets the back wall, and filling the picture to its top "
  "edge with detail in several tones: no empty or plain area anywhere above the floor. No characters, no creatures, "
  "no animals, no text, no letters, no logos, no interface, no frame. ")
INSIDE = {"catedral", "telar", "etapa", "reloj", "salon", "control", "yeseria", "tahona", "bar", "mirador", "subterranea"}
## Where a picture's ground begins, as a share of its height, when the model put it higher than the
## fight wants it (LINE): the picture is cut to bring it there.
GROUND_AT = {"catedral": 0.55, "vega": 0.62, "telar": 0.57, "etapa": 0.52, "reloj": 0.63, "salon": 0.62,
  "feria": 0.62, "control": 0.63, "yeseria": 0.63, "tahona": 0.56, "bar": 0.52, "mirador": 0.66, "subterranea": 0.6}
LINE = 0.7
SCENES = {
  "campo": "The ground is short meadow grass. Scenery: golden cereal fields of central Spain, a row of tall poplars, a small whitewashed farmhouse with a terracotta roof far away, low hills on the horizon.",
  "humedal": "The ground is damp grass at the edge of a lagoon. Scenery: a calm blue wetland lagoon with reed beds and bulrushes, a wooden birdwatching hide, willows, low hills far away.",
  "pinar": "Late afternoon: low, warm, golden light from one side and long soft shadows among the trees. The ground is dry, pale, sandy earth thinly covered with short straw-coloured grass, the same from edge to edge. Scenery: an open wood of Aleppo pines in a park of central Spain: bare, dark, slightly leaning trunks standing well apart, and wide, flat, irregular dusty-green crowns high up on them with the sky showing between; reddish fallen needles at their feet; a pale gravel path winding away between the trunks; far behind them, small, a glimpse of a still pond with a rim of reeds. No people, no buildings, no benches, no fences, no signs, no cypresses, no fir trees.",
  "barrio": "The ground is a paved town square of warm stone slabs. Scenery: a row of five-storey red-brick blocks of flats with green striped awnings on the windows, plane trees, a street lamp, a bench.",
  "vega": "The ground is pale river sand and fine gravel, a beach on a river bank. Scenery: two calm rivers of central Spain joining into one wide blue-green river, the far bank lined with tall poplars and tamarisk bushes, reed beds at the water's edge, a small moored rowing boat, an old stone weir far away, low ochre hills on the horizon.",
  "catedral": "The ground is a floor of salvaged ceramic tiles in warm greys with a few odd coloured ones. Scenery: the nave of an invented cathedral hand-built from scrap metal, seen from inside: two rows of pillars made of stacked oil drums in teal and rust, walls of mismatched corrugated sheets and old car doors welded together, three tall pointed windows glazed with the round ends of green, amber and blue bottles letting in coloured light, a big round window made from a bicycle wheel, chains and a lamp made of tin cans hanging from the roof beams. No crosses, no religious symbols, no statues, no people.",
  "telar": "The ground is a floor of polished honey-coloured wooden boards. Scenery: the great hall of a town's cloth guild, seen from inside: a back wall of cream plaster with dark wooden beams, three tall arched windows with small panes letting in warm light, long hangings of deep purple cloth with golden borders and geometric golden diamonds between the windows, two big upright wooden looms with half-woven golden cloth standing against the wall, racks of thread spools in purple, gold, crimson and teal, baskets of cloth rolls. No people, no letters, no symbols of any real institution.",
  "etapa": "The ground is a floor of honey-coloured parquet laid in a herringbone pattern. Scenery: the waiting hall of an old-fashioned public office, seen from inside: a back wall of pale pistachio-green plaster above a dark wooden dado, a long wooden counter with four service windows, each with its blind pulled right down in green and cream stripes, grey-green steel filing cabinets with a drawer pulled out, leaning stacks of paper and manila folders, brass queue posts joined by a red velvet rope, a round wall clock with tick marks and no numerals stopped at five to twelve, potted rubber plants, a tall window with its blind half down letting in warm light. No people, no letters, no numbers, no flags, no emblems, no symbols of any real institution.",
  "reloj": "The ground is a floor of worn wide wooden planks. Scenery: the room at the top of a clock tower, seen from inside: the back of a huge round clock face of frosted glass fills the middle of the back wall, glowing with warm daylight shining through it, its tick marks seen from behind and two black hands at five to twelve, no numerals; around it brass and iron cogwheels of many sizes meshed together, long chains with heavy iron weights hanging down, a bronze bell in a wooden frame, wooden roof beams and a ladder, dust motes floating in the light. No people, no letters, no numbers, no symbols of any real institution.",
  "salon": "The ground is a floor of warm light wooden boards with the edge of a big plain woven rug. Scenery: the cosy living room of an invented cartoon chalet, seen from inside: a soft sofa with cushions against the back wall, a big window onto a green garden with a hedge, curtains, a shelf with toys and a small toy sailing boat, a floor lamp, a pot plant, framed pictures of landscapes with no people. Warm afternoon light. No people, no photographs of people, no writing, no brand names, no television.",
  "estacion": "The ground is a grey paved railway platform with a yellow safety line. Scenery: railway tracks with overhead wires, a small modern commuter station building with a clock, a platform canopy, brick flats far away.",
  "plaza": "The ground is a village square paved with worn pale stone slabs and cobbles. Scenery: the square of an old village of central Spain: a row of low two-storey houses, whitewashed above a band of bare stone, with terracotta tile roofs, wooden balconies with geraniums and green shutters; a covered arcade of thick wooden posts along one side; a stone fountain with a round basin; behind the roofs a square stone bell tower with a tiled cap and a stork's nest of sticks on top; two acacia trees. No tall buildings, no blocks of flats. No people, no signs, no letters, no crosses, no religious symbols.",
  "claustro": "The ground is a courtyard floor of large pale limestone flagstones. Scenery: the cloister of an invented old university, seen from inside the courtyard: two storeys of round stone arches on slender columns in warm golden limestone running the whole width, deep shade behind them, a low balustrade along the upper gallery, a round stone well with an iron arch in the middle distance, four clipped box hedges and two cypress trees, swallows' nests under the eaves, a tiled roof edge against the sky. No people, no statues, no coats of arms, no letters, no crosses, no religious symbols, no emblem of any real institution.",
  "carcavas": "The ground is dry pale clay, cracked and bare, cream and light ochre. Scenery: badlands of central Spain: a wall of white and pale grey gypsum cliffs cut by rain into deep gullies, sharp ridges and fluted pillars, bands of ochre and rust clay through them, small glints where crystals catch the sun, tufts of esparto grass and a few dark green juniper bushes on the ledges, one lone almond tree. No people, no buildings, no signs.",
  "feria": "It is night, not daylight: the sky is deep blue-violet with a few small stars and thin clouds lit from below in warm pink, and everything is lit by coloured bulbs. The ground is trodden pale sand of a fairground, evenly lit and warm. Scenery: a fairground at night: a big wheel with coloured cabins outlined in bulbs, the striped red and cream roof of a merry-go-round, three stalls with striped awnings and strings of yellow, red and green bulbs between tall poles, paper lanterns, pennants. No people, no figures, no prizes shaped like characters, no writing, no letters, no numbers, no brand names, no logos.",
  "control": "The ground is a floor of grey-blue carpet tiles. Scenery: the retired control room of a small airfield, seen from inside: a long curved desk against the back wall with two round green radar screens showing a sweeping line and a few dots, rows of chunky switches, dials and small coloured lamps, a desk lamp, a swivel chair, a mug, a headset hanging on a hook, a pinboard of plain coloured cards, a pot plant; above the desk a wide window in a slanted frame showing a runway with striped markings, a windsock on a pole and blue sky with clouds. No aeroplanes with markings, no people, no letters, no numbers, no flags, no logos, no emblem of any real institution.",
  "yeseria": "The ground is a floor of worn terracotta tiles dusted white. Scenery: a village plasterer's workshop, seen from inside: whitewashed rough walls with patches of fresh plaster, a long wooden workbench with wooden moulds, round plaster ceiling roses and lengths of moulded cornice drying on racks, stacked plain cloth sacks dusted white, buckets, trowels and floats hanging in a row, a wooden ladder, a heap of white gypsum rock with a few clear crystals, a small deep window letting in a shaft of sunlight full of white dust. No people, no statues, no busts, no figures, no letters, no writing on the sacks, no brand names.",
  "tahona": "The ground is a floor of warm red clay tiles dusted with flour. Scenery: an old village bakery, seen from inside: a big domed brick bread oven in the back wall with its iron door open and a warm orange glow inside, long wooden peels leaning beside it, a wooden kneading trough, shelves of round loaves and long loaves, wicker baskets of bread, sacks of flour with no writing, a hanging brass scale, a small window with a checked curtain. No people, no letters, no prices, no brand names.",
  "subterranea": "The ground is a clear wide floor of smooth pale grey concrete swept clean. Scenery: a wide underground hall being tiled, seen from inside: a long low vaulted ceiling, a back wall half finished, each stretch of it covered in a different pattern of glazed ceramic tiles (one in blue and white checks, one in green diamonds, one in ochre and cream stripes, one in terracotta hexagons), with a stretch of bare smooth grey render waiting between them; neat stacks of plain cardboard tile boxes with blank sides, a wooden stepladder, a bucket and a trowel, loose tiles laid out in a row, and warm work lamps on tripods and hanging from a cable casting pools of golden light. Tidy and newly built. No tracks, no rails, no trains, no platforms, no tunnels with trains, no signs, no arrows, no maps, no cracks, no damp, no water stains, no puddles, no people, no letters, no numbers, no writing on the boxes, no brand names, no logos.",
  "bar": "The ground is a floor of small cream and terracotta checked tiles. Scenery: the back room of a neighbourhood social club, seen from inside: a wall with a wooden dado and cream plaster above, a round dartboard in a wooden cabinet with its doors open, a blackboard with only chalk tally strokes, three small square tables with wooden chairs, a table football, a shelf of board game boxes with plain coloured lids, pennants in plain colours on a string, a wall clock with tick marks, a window with a net curtain. No bottles, no glasses, no drinks, no taps, no barrels, no smoking, no slot machines, no playing cards, no people, no letters, no numbers, no brand names, no logos.",
  "mirador": "The ground is a floor of pale wooden planks. Scenery: the inside of a wooden birdwatching hide at a lagoon, seen from inside: a back wall of rough upright planks with one long low viewing slit across its whole width, its wooden shutters propped open; through the slit a bright blue lagoon with reed beds, a small island and distant pale cliffs; under the slit a narrow shelf with a pair of binoculars, a notebook and a thermos; a wooden bench, a chart of bird silhouettes drawn as plain shapes with no writing, coats on pegs, roof beams above. No people, no letters, no numbers, no brand names.",
  "maqueta": "It is dusk, not daylight: the sky glows warm orange and pink just above the horizon and deepens to violet at the top, the clouds lit orange and pink from below, the first warm lamps lit. The ground is a neat lawn of short grass. Scenery, seen from low down as if we were small: a park of miniature monuments on lawns, each only knee high, none a copy of a real one: a slim straight-sided red and white iron radio mast with a small light on top, a little brick gateway with one pointed arch and two small turrets, a tiny arched stone bridge over a narrow blue channel of water, a little white windmill, a small domed temple, a row of toy-sized cypress trees, low box hedges and tiny lamp posts along gravel paths between them, the real park's tall trees dark against the sky behind. No people, no figures, no flags with emblems, no signs.",
  "palenque": "The ground is pale raked sand, the floor of a jousting ground. Scenery: the lists of a small medieval hill town of central Spain on a festival morning. Across the whole width, at the far edge of the sand, a low barrier of oxblood-red planks between black posts. Behind it a few rows of grey-honey stone steps for the public, empty. Above the steps a long old town wall of rough rubble stone with capped merlons, with plain cloth pennants on poles along its top and plain banners hanging down its face, each of one flat colour with nothing drawn on it: red, yellow, green, blue and white. Behind the wall, rising into the sky, one big hill shaped like a cone with straight sides and a flat-cut top crowned by a small pale crag: its upper half bare straw-coloured grass, a broken band of red clay across its middle, and on its lower skirt a cluster of small ochre and cream houses with terracotta roofs and one square pale church tower. No people, no horses, no statues, no shields, no coats of arms, no emblems, no crosses or stripes on the banners, no letters, no numbers.",
}
TITLE = ("Detailed pixel art key art for the title screen of a 16-bit monster-collecting role-playing game, tall vertical poster, in the "
  "polished style of the best box art of 1990s handheld role-playing games redrawn as pixel art. True pixel art on a grid about 240 pixels "
  "wide: crisp square pixels, no anti-aliasing, no blur, no smooth gradients, dark navy outlines, three or four flat shading steps per "
  "colour, a rich bright saturated palette. Golden hour on a grassy hill above a Spanish town of red-brick flats and a church tower in a "
  "wide river valley with poplars, the sky warm pink and orange with pixel clouds. The girl and the boy of the first two reference images "
  "(the same hair, faces and clothes: a girl with a long dark ponytail and a yellow zip jacket, a boy with messy brown hair and a teal "
  "hoodie) sit side by side on the grass, seen from the front, large in the picture, with carefully drawn expressive pixel-art faces: big "
  "bright eyes with highlights, eyebrows, noses and wide happy smiles. With them are the four small round creatures of the last reference "
  "image, same shapes and colours, all four whole and clearly visible: the round green parakeet with a curled head feather on the girl's "
  "head; the small azure-blue crayfish with copper pincer tips and one white blade standing on its tail, crouched on four legs on her lap; the "
  "small warm-grey lizard with a brick-red throat and flank band, whose tail ends in one red brick, lying across the boy's knees; the small round sparrow with a chestnut cap, charcoal wings, cream cheeks and one yellow lightning bolt on its dark bib on the boy's shoulder. No "
  "other creatures or animals. The group fits inside the middle half of the picture's width and sits in the lower middle; the left and "
  "right quarters hold only grass, flowers and scenery. The upper third is open sky with clouds and nothing else, left empty for a logo; "
  "the bottom sixth is plain grass. No text, no letters, no logos, no frame, no interface. Original characters: they must not resemble any "
  "character from an existing game, film or series.")
## The cover for a phone held sideways: the upright one's own scene, redrawn wide with room for the name.
TITLE_WIDE = ("Redraw the reference image, a pixel art title picture for a 16-bit monster-collecting role-playing game, as a wide "
  "panoramic picture, keeping exactly its characters, creatures, style, pixel size, outlines and palette: true pixel art with crisp "
  "square pixels, no anti-aliasing, no blur, dark navy outlines, flat shading steps. The same girl with the long dark ponytail and "
  "yellow zip jacket and the same boy with messy brown hair and teal hoodie sit side by side on the grassy hill with the same four "
  "small creatures (the green parakeet on her head, the azure-blue crayfish with a white tail blade on her lap, the warm-grey lizard whose tail ends in a red brick "
  "across his knees, the sparrow with a chestnut cap and a yellow bolt on its dark bib on his shoulder), all whole and clearly visible, in the left "
  "third of the picture, large. The right two thirds open onto the wide river valley at golden hour: the Spanish town of red-brick "
  "flats and a church tower small and low in the distance, poplars along the river, and above it a big calm pink and orange sky "
  "with soft pixel clouds, left empty for a logo. No other characters or creatures. No text, no letters, no logos, no frame, no "
  "interface. Original characters: they must not resemble any character from an existing game, film or series.")
SOURCE_WIDE = SOURCE.parent / "title_wide.png"
## The creatures on the cover, shown to the model on one sheet.
COVER = ["parlotin", "cangrillo", "lagarroca", "chispin"]


## Rows of the grid between which white takes the sky's haze, from nothing at the first to its full
## share 140 rows down, and the haze's colour.
HAZE_ROWS = (110, 335)
HAZE = (170, 204, 232)


def haze(im):
    """Tints the white of the clouds toward the horizon, in place: an upright fight shows only the
    middle of the picture, where a bank of plain white reads as a blank band."""
    px = im.load()
    top, bottom = HAZE_ROWS
    for y in range(top, bottom):
        share = 0.75 * min(1.0, (y - top) / 140)
        for x in range(im.width):
            c = px[x, y]
            if min(c) > 205:
                px[x, y] = tuple(round(v + (h - v) * share) for v, h in zip(c, HAZE))


## name -> where the model drew the step between two blues of the sky as a few striped rows, which read as a thin line
## across it: the first and last of those rows of the grid, and the row the lower blue begins at.
STRIPED = {"palenque": (62, 68, 65)}


def one_step(im, first, last, lower):
    """Makes the striped rows `first` to `last` of the sky one clean step, in place: the blue of the row above them
    down to `lower`, the blue of the row below them from there on. Clouds keep their colours."""
    px = im.load()
    most = lambda y: max(im.crop((0, y, im.width, y + 1)).getcolors(im.width))[1]
    above, below = most(first - 1), most(last + 1)
    for x in range(im.width):
        for y in range(first, last + 1):
            if any(sum(abs(a - b) for a, b in zip(px[x, y], blue)) < 40 for blue in (above, below)):
                px[x, y] = above if y < lower else below


def main(names):
    recut = "--recut" in names
    names = [n for n in names if n != "--recut"]
    if recut:
        names = names or [*SCENES, "title", "title_wide"]
    RAW.mkdir(exist_ok=True)
    for name in names or [*SCENES, "title", "title_wide"]:
        raw = RAW / f"scene_{name}.png"
        if name == "title_wide":
            if not (recut and SOURCE_WIDE.exists()):
                subprocess.run([sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(raw), TITLE_WIDE, "--aspect", "21:9", "--ref", str(SOURCE)], check=True)
                im = Image.open(raw).convert("RGB")
                im.resize((1280, round(1280 * im.height / im.width)), Image.LANCZOS).save(SOURCE_WIDE)
            # 256 colours: a third of the weight, and pixel art has no more to lose.
            wide = Image.open(SOURCE_WIDE).convert("RGB").quantize(256, method=Image.MEDIANCUT, dither=Image.Dither.NONE, kmeans=1)
            wide.save(ASSETS / "title" / "title_wide.png", optimize=True)
        elif name == "title":
            cmd = [sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(raw), TITLE, "--aspect", "9:16"]
            for ref in ("chica", "chico"):
                cmd += ["--ref", str(SOURCE.parent / "portraits" / f"{ref}.png")]
            sheet = Image.new("RGB", (256 * len(COVER), 256), "white")
            for i, creature in enumerate(COVER):
                sprite = Image.open(ASSETS / "creatures" / f"{creature}.png").convert("RGBA").resize((256, 256), Image.NEAREST)
                sheet.paste(sprite, (256 * i, 0), sprite)
            sheet.save(RAW / "cover_creatures.png")
            cmd += ["--ref", str(RAW / "cover_creatures.png")]
            if not (recut and SOURCE.exists()):
                subprocess.run(cmd, check=True)
                im = Image.open(raw).convert("RGB")
                im.resize((768, round(768 * im.height / im.width)), Image.LANCZOS).save(SOURCE)
            (ASSETS / "title").mkdir(exist_ok=True)
            Image.open(SOURCE).convert("RGB").save(ASSETS / "title" / "title.png")
        else:
            source = SCENES_SOURCE / f"{name}.png"
            if not (recut and source.exists()):
                subprocess.run([sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(raw), (INDOORS if name in INSIDE else BACKDROP) + SCENES[name], "--aspect", "3:4"], check=True)
                SCENES_SOURCE.mkdir(parents=True, exist_ok=True)
                Image.open(raw).convert("RGB").resize((GRID[0] * 2, GRID[1] * 2), Image.LANCZOS).save(source, optimize=True)
            im = Image.open(source).convert("RGB")
            if name in GROUND_AT:
                tall = round(im.height * GROUND_AT[name] / LINE)
                wide = round(tall * GRID[0] / GRID[1])
                im = im.crop(((im.width - wide) // 2, 0, (im.width + wide) // 2, tall))
            im = im.resize(GRID, Image.BOX)
            if name not in INSIDE:
                haze(im)
            im = im.quantize(56, method=Image.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
            if name in STRIPED:
                one_step(im, *STRIPED[name])
            im.save(ASSETS / "battle" / f"{name}.png")
        print("made", name)


if __name__ == "__main__":
    main(sys.argv[1:])
