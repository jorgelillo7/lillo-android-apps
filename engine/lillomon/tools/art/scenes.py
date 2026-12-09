"""Battle backdrops and the title picture drawn by Gemini, into assets/battle/ and assets/title/.

  .venv/bin/python engine/lillomon/tools/art/scenes.py [name...]   (no names: all; from the repo root)
Billed per image; `--recut` cuts the backdrops again from the pictures kept in the temp folder,
and the title from tools/art/source/title.png, with no new image. Backdrops are cut to a GRID x GRID
pixel grid and 48 colours: at four screen measures a pixel, the creatures' own grain, that fills a
phone held either way. The title is cut to TITLE_GRID pixels across and 96 colours, the same grain. Nothing in them is drawn from a real brand, sign or person.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

ASSETS = Path(__file__).resolve().parents[2] / "assets"
RAW = Path(tempfile.gettempdir()) / "lillomon-art"
GRID = 420
## The title picture as drawn, kept out of the game, and the pixels across it is cut to.
SOURCE = Path(__file__).resolve().parent / "source" / "title.png"
TITLE_GRID = 256
BACKDROP = ("Pixel art background for a turn-based creature battle in a 16-bit handheld role-playing game. Seen from "
  "eye level, bright daylight, cheerful saturated colours, crisp square pixels, no anti-aliasing, dark navy "
  "outlines, two or three shading steps per colour. The lower half of the picture is open, flat, empty ground "
  "where two creatures will stand, with nothing on it. The upper half is the scenery and a clear blue sky with a "
  "few pixel clouds. No characters, no creatures, no animals, no text, no letters, no logos, no interface, no "
  "frame. ")
SCENES = {
  "campo": "The ground is short meadow grass. Scenery: golden cereal fields of central Spain, a row of tall poplars, a small whitewashed farmhouse with a terracotta roof far away, low hills on the horizon.",
  "humedal": "The ground is damp grass at the edge of a lagoon. Scenery: a calm blue wetland lagoon with reed beds and bulrushes, a wooden birdwatching hide, willows, low hills far away.",
  "barrio": "The ground is a paved town square of warm stone slabs. Scenery: a row of five-storey red-brick blocks of flats with green striped awnings on the windows, plane trees, a street lamp, a bench.",
  "estacion": "The ground is a grey paved railway platform with a yellow safety line. Scenery: railway tracks with overhead wires, a small modern commuter station building with a clock, a platform canopy, brick flats far away.",
}
TITLE = ("Anime style key art for the title screen of a 2D monster-collecting role-playing game, tall vertical poster. "
  "Golden hour on a grassy hill above a Spanish town of red-brick flats and a church tower in a wide river "
  "valley with poplars. A 12-year-old girl in a yellow jacket and a 12-year-old boy in a teal hoodie sit side by "
  "side on the grass, seen from the front, smiling, with the town behind them. With them are the four small round "
  "cartoon creatures of the last reference image, drawn in the poster's anime style with the same shapes and "
  "colours, cute and simple, all four whole and clearly visible, huddled close to the children: the round green "
  "parakeet with a curled head feather sits on top of the girl's head; the small orange-red crayfish with a water "
  "drop on its head sits on her lap; the chubby sand-coloured lizard with grey slates on its back lies across the "
  "boy's knees; the small plump dusty-brown sparrow with a black bib, wings folded, and a yellow lightning-bolt "
  "shaped tail perches on the boy's shoulder. No other creatures and no other animals. The whole group fits inside "
  "the middle half of the picture's width and sits in the lower middle of the picture; the left and right "
  "quarters hold only grass and scenery. The upper third of the picture is open sky with soft clouds and nothing "
  "else, left empty for a logo; the bottom sixth is plain grass. Clean line art, cel shading, bright saturated "
  "colours. No text, no letters, no logos, no frame. Original characters: they must not resemble any character "
  "from an existing game, film or series.")
## The creatures on the cover, shown to the model on one sheet.
COVER = ["parlotin", "cangrillo", "lagarroca", "chispin"]


def main(names):
    recut = "--recut" in names
    names = [n for n in names if n != "--recut"]
    if recut:
        names = names or [*SCENES, "title"]
    RAW.mkdir(exist_ok=True)
    for name in names or [*SCENES, "title"]:
        raw = RAW / f"scene_{name}.png"
        if name == "title":
            cmd = [sys.executable, "scripts/gemini_image.py", str(raw), TITLE, "--aspect", "9:16"]
            for ref in ("chica", "chico"):
                cmd += ["--ref", str(ASSETS / "portraits" / f"{ref}.png")]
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
            im = Image.open(SOURCE).convert("RGB")
            im = im.resize((TITLE_GRID, round(TITLE_GRID * im.height / im.width)), Image.BOX)
            im.quantize(96, method=Image.MEDIANCUT, dither=Image.Dither.NONE, kmeans=2).convert("RGB").save(ASSETS / "title" / "title.png")
        else:
            if not (recut and raw.exists()):
                subprocess.run([sys.executable, "scripts/gemini_image.py", str(raw), BACKDROP + SCENES[name], "--aspect", "1:1"], check=True)
            im = Image.open(raw).convert("RGB").resize((GRID, GRID), Image.LANCZOS)
            im.quantize(48, method=Image.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB").save(ASSETS / "battle" / f"{name}.png")
        print("made", name)


if __name__ == "__main__":
    main(sys.argv[1:])
