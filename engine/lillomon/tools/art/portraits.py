"""Dialogue portraits drawn by Gemini, into assets/portraits/<id>.png (GRID x GRID, transparent).

  .venv/bin/python engine/lillomon/tools/art/portraits.py [id...]   (no ids: all; from the repo root)
Billed per image; `--recut` cuts them again from tools/art/source/portraits/, with no new image:
each is cut to a GRID pixel grid and COLOURS colours. The first portrait (chica) is the style
reference of the others. Every
character is invented: none is drawn from a real person or an existing character.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "portraits"
RAW = Path(tempfile.gettempdir()) / "lillomon-art"
## The portraits as drawn, kept out of the game, and the grid and colours they are cut to.
SOURCE = Path(__file__).resolve().parent / "source" / "portraits"
GRID = 96
COLOURS = 40
STYLE = ("Anime style character portrait for a dialogue box in a 2D role-playing game: head and shoulders bust, "
  "facing the viewer slightly turned, clean confident line art, cel shading with two tones, bright saturated "
  "colours, large expressive anime eyes, simple readable shapes. A single character, centred, nothing else in "
  "the picture: no text, no frame, no background scenery. An original character: it must not resemble any "
  "character from an existing game, film or series. ")
PEOPLE = {
  "chica": "A cheerful 12-year-old girl from a Spanish town, long dark brown hair in a loose ponytail with a fringe, brown eyes, a yellow zip jacket over a white t-shirt, a small teal backpack strap, determined bright smile.",
  "chico": "A cheerful 12-year-old boy from a Spanish town, messy short brown hair, brown eyes, a teal hoodie with white drawstrings, a small red backpack strap, eager confident grin.",
  "rival": "A 13-year-old boy from a Spanish commuter town, the neighbourhood show-off: short dark curly hair shaved short at the sides, thick eyebrows, warm brown eyes, light brown skin, a zipped-up sports tracksuit jacket in deep purple with black sleeves and a plain white stripe on the shoulder, white earbuds hanging round his neck, chin up, arms crossed, cocky lopsided grin, competitive but likeable.",
  "charo": "A warm sturdy woman farmer in her sixties, grey hair in a short braid under a straw hat, sun-tanned face with laugh lines, green work overalls over a checked shirt, kind amused smile.",
}

def pixels(im):
    """`im` cut to GRID pixels a side and COLOURS colours, with a hard edge: the creatures' grain."""
    small = im.resize((GRID, GRID), Image.BOX)
    alpha = small.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    flat = small.convert("RGB").quantize(COLOURS, method=Image.MEDIANCUT, dither=Image.Dither.NONE, kmeans=2).convert("RGB")
    flat.putalpha(alpha)
    return flat


def main(names):
    recut = "--recut" in names
    names = [n for n in names if n != "--recut"]
    RAW.mkdir(exist_ok=True)
    ref = RAW / "portrait_chica.png"
    for name in names or PEOPLE:
        raw = RAW / f"portrait_{name}.png"
        cmd = [sys.executable, "scripts/gemini_image.py", str(raw), STYLE + PEOPLE[name], "--transparent", "--key", "magenta" if name == "charo" else "green", "--aspect", "1:1"]
        if name != "chica" and ref.exists():
            cmd += ["--ref", str(ref)]
            cmd[3] += " Match the reference image's drawing style, line weight and shading exactly; the reference shows the style only, draw the character described."
        source = SOURCE / f"{name}.png"
        if not (recut and source.exists()):
            subprocess.run(cmd, check=True)
            im = Image.open(raw).convert("RGBA")
            im = im.crop(im.getbbox())
            side = max(im.size)
            sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
            sq.paste(im, ((side - im.width) // 2, side - im.height))
            SOURCE.mkdir(parents=True, exist_ok=True)
            sq.resize((256, 256), Image.LANCZOS).save(source)
        OUT.mkdir(parents=True, exist_ok=True)
        pixels(Image.open(source).convert("RGBA")).save(OUT / f"{name}.png")
        print("made", name)

if __name__ == "__main__":
    main(sys.argv[1:])
