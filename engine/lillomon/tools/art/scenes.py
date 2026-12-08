"""Battle backdrops and the title picture drawn by Gemini, into assets/battle/ and assets/title/.

  .venv/bin/python engine/lillomon/tools/art/scenes.py [name...]   (no names: all; from the repo root)
Billed per image. Backdrops are cut to a 240x240 pixel grid and 32 colours; the title keeps its
size. Nothing in them is drawn from a real brand, sign or person.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

ASSETS = Path(__file__).resolve().parents[2] / "assets"
RAW = Path(tempfile.gettempdir()) / "lillomon-art"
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
TITLE = ("Anime style key art for the title screen of a 2D monster-collecting role-playing game, vertical poster. "
  "A 12-year-old girl in a yellow jacket and a 12-year-old boy in a teal hoodie stand on a grassy hill seen from "
  "behind at three-quarter view, at golden hour, looking over a Spanish town of red-brick flats and a church tower "
  "in a wide river valley with poplars. A small round white stork chick creature with an oversized orange beak "
  "stands beside the girl; a small tan goat kid with glowing ember horn buds jumps beside the boy. White storks "
  "fly across a warm sky. The upper third of the picture is open sky with soft clouds and nothing else, left "
  "empty for a logo. Clean line art, cel shading, bright saturated colours. No text, no letters, no logos, no "
  "frame. Original characters: they must not resemble any character from an existing game, film or series.")


def main(names):
    RAW.mkdir(exist_ok=True)
    for name in names or [*SCENES, "title"]:
        raw = RAW / f"scene_{name}.png"
        if name == "title":
            cmd = [sys.executable, "scripts/gemini_image.py", str(raw), TITLE, "--aspect", "3:4"]
            for ref in ("chica", "chico"):
                cmd += ["--ref", str(ASSETS / "portraits" / f"{ref}.png")]
            subprocess.run(cmd, check=True)
            (ASSETS / "title").mkdir(exist_ok=True)
            im = Image.open(raw).convert("RGB")
            im.resize((768, round(768 * im.height / im.width)), Image.LANCZOS).save(ASSETS / "title" / "title.png")
        else:
            subprocess.run([sys.executable, "scripts/gemini_image.py", str(raw), BACKDROP + SCENES[name], "--aspect", "1:1"], check=True)
            im = Image.open(raw).convert("RGB").resize((240, 240), Image.LANCZOS)
            im.quantize(32, method=Image.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB").save(ASSETS / "battle" / f"{name}.png")
        print("made", name)


if __name__ == "__main__":
    main(sys.argv[1:])
