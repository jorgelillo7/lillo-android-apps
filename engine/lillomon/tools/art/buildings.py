"""The map's buildings drawn by Gemini and cut to the tile grid, into assets/buildings/, and the
few standing things too rich to draw by code (THINGS), into assets/objects/.

  .venv/bin/python engine/lillomon/tools/art/buildings.py [--cut] [name...]   (no names: all; from the repo root)
Billed per image; --cut draws nothing and cuts again the pictures already in the temp folder. A thing's picture is kept in tools/art/source/things/ and is not drawn again while it is there. The small block of flats (block_4) is the view and style reference of the wide
block and the station. Each is as wide as its footprint on the map (16 pixels a tile) and 24 colours.
Nothing in them is drawn from a real brand or sign.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "buildings"
RAW = Path(tempfile.gettempdir()) / "lillomon-art"
## A thing's picture as drawn, kept out of the game: --cut reads it from here when it is there.
KEPT = Path(__file__).resolve().parent / "source" / "things"
STYLE = ("Pixel art sprite of a single building for the overworld map of a 16-bit handheld role-playing game. "
  "Top-down three-quarter view as in classic 2D RPG maps: the camera looks down from the front, so the front "
  "wall faces the viewer squarely and the roof is seen from above behind it; no perspective to the sides, "
  "the building is a straight-on rectangle. Bright daylight from the upper left, cheerful saturated colours, "
  "crisp square pixels, no anti-aliasing, dark navy one-pixel outlines, two or three shading steps per colour. "
  "Only the building, centred, filling most of the picture: no ground, no shadow on the ground, no people, no "
  "trees, no text, no letters, no logos. The background is one flat solid pure magenta (#FF00FF), edge to edge. ")
# Drawn by the model that returns its own alpha channel: nothing to key out.
NATIVE = {"factory_8"}
NATIVE_STYLE = STYLE.replace(" The background is one flat solid pure magenta (#FF00FF), edge to edge.", " Zero glow, zero drop shadow.")
## name -> (description, width in tiles)
BUILDINGS = {
  "farm_5": ("A Spanish country farmhouse: whitewashed walls, a terracotta tiled roof seen from above, a green wooden door in the middle, two small windows with wooden shutters, a chimney, a stork's nest of twigs on the roof. One storey, wider than tall.", 5),
  "block_4": ("A small three-storey block of flats of a Spanish working-class neighbourhood: red-brick front, a flat grey roof seen from above with an aerial, two columns of windows with green striped awnings and small balconies, a glass front door in the middle at street level. About as wide as tall.", 4),
  "block_6": ("A three-storey block of flats of a Spanish working-class neighbourhood: red-brick front, a flat grey roof seen from above with two aerials, four columns of windows with green striped awnings and small balconies, a glass front door at street level. Wider than tall.", 6),
  "vet_4": ("A small neighbourhood veterinary clinic: white tiled front with a mint-green band, a big shop window showing a pet bed, a glass door in the middle, a plain green cross sign above the door with a paw print, a flat roof seen from above. One storey, about as wide as tall.", 4),
  "brick_4": ("An eighteenth-century Spanish town house: front of red brick with small pale flint stones set in rows, a wooden door in the middle, two windows with iron balconies above, a long terracotta tiled roof seen from above. Two storeys, about as wide as tall.", 4),
  "factory_8": ("The long front of an eighteenth-century Spanish royal factory that is now a town hall, like four of the reference houses joined in one: red brick with rows of pale flint stones, five large windows with iron balconies on the upper floor, a big arched wooden door in the middle with a plain stone frame and two windows at each side of it, a long terracotta tiled roof seen from above with three small dormer windows. Two storeys, twice as wide as tall, symmetrical.", 8),
  "shop_4": ("A small Spanish neighbourhood corner shop that sells everything: plain plaster front, a wide shop window crammed with goods, crates of fruit and stacked bottles on the pavement by the open door, a striped orange and white awning, a blank signboard above with no letters, a flat roof seen from above. One storey, about as wide as tall.", 4),
  "rambla_7": ("The flat front wall of a modern neighbourhood shopping centre, seen exactly straight on like a drawing of a facade: a wide rectangle of dark charcoal panels above a low base of grey stone, a tall glass entrance in the middle under a flat dark canopy, a row of wide shop windows at street level on both sides of the entrance, a wide blank dark band along the top with no letters, two white cafe parasols with small tables in front of the windows, and above the wall a thin strip of flat grey roof seen from above. No side wall, no corner, no perspective. Two storeys, much wider than tall.", 7),
  "poli_7": ("A municipal sports hall: a long hall with a gently curved roof of pale blue metal sheets seen from above, walls of cream blocks with a band of high windows, wide double doors in the middle in bright blue with a small flat canopy, a blue stripe along the base. One tall storey, much wider than tall.", 7),
  "central_7": ("The flat front of a small modern interchange station entrance, seen exactly straight on like a drawing of a facade: a low glass pavilion with slim dark blue steel frames under a thin flat dark roof that overhangs a little, in the middle a brushed steel portal with a row of four glass doors and a plain white band above it with no letters, the glass on both sides reflecting sky and trees, a wooden bench in front of each side, and above the wall a thin strip of flat roof seen from above. No side wall, no corner, no perspective, no logos, no symbols. One storey, much wider than tall.", 7),
  "hospital_7": ("The flat front of a modern public hospital, seen exactly straight on like a drawing of a facade: a wide clean box of white and pale grey panels with three long horizontal bands of windows with thin sun louvres, a glass entrance in the middle under a wide flat canopy on slim pillars, a small plain square sign above the canopy showing a white cross on blue, and above the wall a thin strip of flat roof seen from above. No side wall, no corner, no perspective, no letters. Three storeys, much wider than tall.", 7),
  "ayuntamiento_6": ("A modern Spanish town hall of the 1990s: a wide round drum of warm red brick, like a low cylinder seen straight from the front, with three rows of small square windows, the top row tiny, tall glass doors in the middle at street level between brick pillars, two plain flagpoles with no flags by the door, a flat roof seen from above. Three storeys, a little wider than tall.", 6),
  "library_6": ("A modern public library: a clean box of three floors, the ground floor of pale grey stone with a glass door in the middle, the two floors above each a long band of tall glass windows separated by narrow upright panels of warm orange wood, thin pale zinc bands between the floors, and a plain white band along the top with no letters; a flat roof seen from above. Much wider than tall.", 6),
  "catedral_7": ("An invented cathedral hand-built by one stubborn person out of scrap metal, small and crooked and proud: a tall front wall patched from mismatched corrugated sheets in rust orange, teal and grey with old car doors and road-sign blanks with nothing on them welded in, a big pointed arched double door of riveted steel plates in the middle at street level, above it a round window made from a bicycle wheel glazed with the round ends of green, amber and blue bottles, two uneven towers at the sides built of stacked oil drums, each topped with a pointed tin cap and a weathervane made of forks and spoons, a pitched roof of corrugated sheets seen from above behind the front. No crosses, no religious symbols, no dome, no brick, no stone, no text. Taller than the houses, wider than tall.", 7),
  "station_7": ("A small modern commuter railway station building: pale concrete and glass front with a teal band along the top, a flat roof seen from above, wide glass doors in the middle, tall windows, a round clock above the doors. One storey, much wider than tall.", 7),
}


## Things that stand on the map, into assets/objects/: name -> (description, width in pixels)
THING = ("Pixel art sprite of a single object for the overworld map of a 16-bit handheld role-playing game, seen from "
  "the front and slightly from above as in classic 2D RPG maps. Bright daylight from the upper left, crisp square "
  "pixels, no anti-aliasing, dark navy one-pixel outlines, two or three shading steps per colour. Only the object, "
  "centred, filling most of the picture: no ground, no shadow on the ground, no people, no text, no letters, no "
  "logos. The background is one flat solid pure magenta (#FF00FF), edge to edge. ")
THINGS = {
  "playground": ("A children's playground set: a small wooden play tower with a little pitched wooden roof, green and red side panels, a red slide coming down to one side and a short ladder on the other, standing on a low pad of soft rubber flooring in patches of pastel yellow, pink and blue.", 44),
  "sofa": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A plump two-seater sofa in warm teal fabric with two mustard cushions and short wooden legs.", 30),
  "mesa": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A small round wooden dining table with a red-and-white checked tablecloth, a fruit bowl on it, and two wooden chairs tucked in at its sides.", 30),
  "cocina": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A length of kitchen units: cream cupboard doors under a pale worktop with a steel sink on the left and a four-ring hob with a red pot on the right, a row of white wall tiles behind.", 32),
  "libreria": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A tall wooden bookcase with four shelves full of books with coloured spines, a small plant pot and a framed photo with no face on one shelf.", 28),
  "tele": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. An old boxy television showing a plain blue screen, standing on a low wooden cabinet with two doors, a games console with one controller on top of the cabinet.", 26),
  "planta": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A leafy green house plant with big rounded leaves in a terracotta pot.", 14),
  "estante": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A shop shelving unit of pale wood, three shelves crammed with tins, jars, bottles and boxes in bright colours with blank labels, a string of garlic hanging at one side.", 32),
  "nevera": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A tall shop drinks fridge with a glass door, white frame, three shelves of bottles and cans in bright colours with blank labels, a pale blue light inside.", 16),
  "cajas": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. Three wooden fruit crates stacked a little crooked, full of oranges, red apples and green peppers.", 20),
  "camilla": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A veterinary examination table: a steel top on white legs with a mint-green pad, a small round pet bed with a paw-print cushion on the floor beside it, a stethoscope lying on the table.", 30),
  "botiquin": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A white medicine cabinet with glass doors standing on the floor, shelves of small bottles and boxes inside, a plain mint-green cross on top.", 16),
  "tapiz": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A large woven tapestry hanging from a wooden rod: deep purple cloth with a golden border and a bold geometric pattern of golden diamonds and a stylised weaving shuttle in the middle, golden tassels along the bottom edge. No letters, no animals, no faces.", 32),
  "bobinas": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A wooden rack holding two rows of big spools of thread in purple, gold, crimson, teal and cream, a pair of scissors hanging at one side.", 30),
  "rollos": ("A piece of furniture for the inside of a room, seen like the other map objects from the front and a little from above. A wide wicker basket standing on the floor, full of upright rolls of cloth in purple, gold, crimson and teal.", 20),
}


## Things cut to a handful of flat tones and outlined, so a smooth statue reads as pixels like the tiles.
FLAT = {}


def key(path: Path):
    """Turns the flat magenta round the building into alpha, flood-filled from the corners."""
    im = Image.open(path).convert("RGBA")
    px = im.load()
    seen = set()
    stack = [(0, 0), (im.width - 1, 0), (0, im.height - 1), (im.width - 1, im.height - 1)]
    while stack:
        x, y = stack.pop()
        if (x, y) in seen or not (0 <= x < im.width and 0 <= y < im.height):
            continue
        r, g, b, _ = px[x, y]
        if not (r > 150 and b > 150 and g < 120):
            continue
        seen.add((x, y))
        px[x, y] = (0, 0, 0, 0)
        stack += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    return im


def main(names):
    RAW.mkdir(exist_ok=True)
    cut_only = "--cut" in names
    names = [n for n in names if n != "--cut"]
    # The map's buildings are drawn by tools/generate_buildings.py; one is drawn here only when named.
    for name in names or [*THINGS]:
        thing = name in THINGS
        text, tiles = THINGS[name] if thing else BUILDINGS[name]
        raw = RAW / f"building_{name}.png"
        if thing:
            raw = KEPT / f"{name}.png"
            KEPT.mkdir(parents=True, exist_ok=True)
        native = name in NATIVE
        cmd = [sys.executable, "scripts/gemini_image.py", str(raw), (THING if thing else NATIVE_STYLE if native else STYLE) + text, "--aspect", "1:1"]
        if native:
            cmd[-1:] = ["16:9", "--model", "gemini-nano-banana-3", "--transparent"]
        ref = RAW / "building_block_4.png"
        if not ref.exists() and (OUT / "block_4.png").exists():
            # The finished block, enlarged on magenta, stands in for its lost raw picture.
            done = Image.open(OUT / "block_4.png").convert("RGBA")
            done = done.resize((done.width * 8, done.height * 8), Image.NEAREST)
            sheet = Image.new("RGB", (max(done.size) + 64,) * 2, (255, 0, 255))
            sheet.paste(done, ((sheet.width - done.width) // 2, (sheet.height - done.height) // 2), done)
            sheet.save(ref)
        if not thing and name != "block_4" and name != "farm_5" and ref.exists():
            cmd += ["--ref", str(ref)]
            cmd[3] += (" Use exactly the same straight-on front view, pixel size, outline and shading as the reference "
                "image: the front wall is a flat rectangle facing the viewer, with no side wall visible and no "
                "diagonal lines; it is not isometric. The reference shows the style and the view only.")
        if not cut_only and not (thing and raw.exists()):
            subprocess.run(cmd, check=True)
            if thing:
                # Kept small: the thing is cut far smaller still.
                drawn = Image.open(raw).convert("RGB")
                drawn.thumbnail((384, 384), Image.NEAREST)
                drawn.save(raw, optimize=True)
                raw.with_suffix(".prompt.txt").unlink(missing_ok=True)
        im = Image.open(raw).convert("RGBA") if native else key(raw)
        if thing:
            # A thing may be open inside: magenta goes wherever it is.
            px = im.load()
            for y in range(im.height):
                for x in range(im.width):
                    r, g, b, _ = px[x, y]
                    if r > 150 and b > 150 and g < 120:
                        px[x, y] = (0, 0, 0, 0)
        im = im.crop(im.getbbox())
        wide = tiles if thing else tiles * 16
        small = im.resize((wide, round(wide * im.height / im.width)), Image.LANCZOS)
        alpha = small.getchannel("A").point(lambda a: 255 if a > 120 else 0)
        rgb = small.convert("RGB").quantize(FLAT.get(name, 24), method=Image.MEDIANCUT, dither=Image.Dither.NONE, kmeans=2).convert("RGB")
        out = Image.merge("RGBA", (*rgb.split(), alpha))
        px = out.load()
        if name in FLAT:
            # Its edge pixels become the outline every other thing on the map has.
            edge = [(x, y) for y in range(out.height) for x in range(out.width) if px[x, y][3] and any(
                not (0 <= x + dx < out.width and 0 <= y + dy < out.height) or not px[x + dx, y + dy][3]
                for dx, dy in ((1, 0), (-1, 0), (0, -1)))]
            for at in edge:
                px[at] = (23, 23, 23, 255)
        for y in range(out.height):
            for x in range(out.width):
                r, g, b, a = px[x, y]
                # What is left of the magenta on thin things such as aerials.
                if a and r > 140 and b > 90 and g < 90 and r - g > 80 and b - g > 40:
                    px[x, y] = (40, 40, 70, 255)
        out.save((OUT.parent / "objects" if thing else OUT) / f"{name}.png")
        print("made", name, small.size)


if __name__ == "__main__":
    main(sys.argv[1:])
