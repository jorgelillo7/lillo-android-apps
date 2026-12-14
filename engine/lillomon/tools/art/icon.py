"""The mascot's close-up for the launcher icon, drawn by Gemini and read down to its pixel grid, into
assets/icons/source/parlotin_bust.png (tools/generate_icon.py composes the icon from it).

  .venv/bin/python engine/lillomon/tools/art/icon.py [--cut]   (from the repo root)
One billed image, kept as drawn in tools/art/source/icon/parlotin.png; --cut reads that picture again
and draws nothing. The mascot's sprite is the reference and leads the palette.
"""
import subprocess, sys
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import creatures

ROOT = HERE.parents[1]
MASCOT = ROOT / "assets" / "creatures" / "parlotin.png"
SOURCE = HERE / "source" / "icon" / "parlotin.png"
OUT = ROOT / "assets" / "icons" / "source" / "parlotin_bust.png"
OUTLINE = (5, 17, 83, 255)
PROMPT = ("Pixel art close-up portrait of the creature in the reference image, for the app icon of a 16-bit handheld "
  "monster-collecting RPG: the very same character, same colours, markings, outline and pixel style. Only its head and "
  "the top of its chest and shoulders, cut off straight at the bottom edge of the picture, the head very large and "
  "filling most of the frame, three-quarter view facing left-front. A round bright leaf-green head with the pale grey "
  "face mask, two very large round glossy dark brown eyes each with one big white highlight, the bright saturated "
  "orange beak wide open in a delighted cheerful chatter, the single long curled feather on top of its head like a "
  "question mark, whole and inside the frame, one tiny stubby green wing raised in a wave beside its cheek. Head tilted "
  "a little, joyful and mischievous. Chunky readable shapes, dark one-pixel outline in deep navy (not black), flat "
  "colours with two shading steps, light from the upper left, a limited palette of about 12 colours, crisp square "
  "pixels on a 64 by 64 grid, no anti-aliasing, no gradients, no text, no frame, no circle behind it, no background "
  "scenery, a single creature, no blue anywhere on the creature. An original design: it must not resemble any "
  "character from an existing game, film or series. The background is one flat solid pure blue (#0000FF), edge to "
  "edge, nothing else on it.")


def draw():
    """Asks Gemini for the close-up and keys its blue background out."""
    sprite = Image.open(MASCOT).convert("RGBA").resize((768, 768), Image.NEAREST)
    sheet = Image.new("RGB", sprite.size, "white")
    sheet.paste(sprite, (0, 0), sprite)
    ref = creatures.RAW / "icon_ref.png"
    creatures.RAW.mkdir(exist_ok=True)
    sheet.save(ref)
    SOURCE.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(SOURCE), PROMPT,
        "--aspect", "1:1", "--ref", str(ref)], check=True)
    SOURCE.with_suffix(".prompt.txt").unlink(missing_ok=True)
    creatures.key_blue(SOURCE)


def cut():
    """The picture one pixel a cell, in the mascot's colours, its outline closed where the cut left it bare."""
    im = Image.open(SOURCE).convert("RGBA")
    cells = creatures._cells(im)
    if cells is None:
        sys.exit("the picture shows no clear pixel grid: draw it again")
    small = creatures._in_family(cells, cells.getchannel("A"), MASCOT, 16)
    creatures._ink_rim(small)
    px = small.load()
    def bare(x, y): return not (0 <= x < small.width and y >= 0) or not px[x, y][3]
    # The bottom row is where the body leaves the picture: it stays open.
    for y in range(small.height - 1):
        for x in range(small.width):
            if px[x, y][3] and sum(px[x, y][:3]) > 230 and any(bare(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, -1), (0, 1))):
                px[x, y] = OUTLINE
    OUT.parent.mkdir(parents=True, exist_ok=True)
    small.save(OUT)
    print(OUT, small.size)


if __name__ == "__main__":
    if "--cut" not in sys.argv[1:]:
        draw()
    cut()
