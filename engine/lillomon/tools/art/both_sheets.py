"""A creature's two sheets of poses, from the front and from behind, drawn in one billed image in place of two, and
cut into assets/creatures/{poses,back,back/poses}/ by poses.py and backs.py.

  .venv/bin/python engine/lillomon/tools/art/both_sheets.py name...   (from the repo root)
The image is two rows of four frames; each row is kept as the sheet poses.py or backs.py would have drawn, in
source/sheets/ and source/backs/, so their --cut works on them. A row whose cut looks wrong is drawn again alone by
deleting its sheet and running that script.
"""
import subprocess, sys
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import backs
import poses

PROMPT = ("Pixel art sprite sheet of the same creature as in the reference image, the very same character in every frame: "
  "same colours, proportions, markings, everything it wears or carries, pixel size and dark navy one-pixel outline, flat "
  "colours with two shading steps, crisp square pixels, no anti-aliasing, zero glow, zero drop shadow, no ground, no text, "
  "no frame borders, no lines between frames. Only the creature: no sparks, no stars, no motion lines, no dust puffs, no "
  "sweat drops, no effect marks of any kind that the reference does not have. Exactly eight frames in two rows of four, all "
  "the same size, evenly spaced with a wide empty gap between them and a wide empty band between the rows. Top row, seen "
  "from the front and facing left as in the reference, left to right: standing at rest exactly as in the reference; winding "
  "up to attack, leaning back; attacking, lunging forward to the left with its mouth open; recoiling after being hit, "
  "flinching back to the right with its eyes squeezed shut. Bottom row, the same creature turned round and seen from "
  "behind, facing away from the viewer toward the upper left, its back and the back of its head and no face at all, left to "
  "right: standing at rest; winding up to attack, crouching back toward the viewer; attacking, lunging away toward the "
  "upper left; recoiling after being hit, flinching back toward the viewer.")
## What the model gets wrong about one creature, said to it.
NOTES = {
  "nutriola": (" It is a lazy otter and never stands up: in all eight frames it is lying flat on its back on its thin ripple of pale "
    "water, much wider than tall, head at the left and long tail trailing at the right, exactly as big in every frame. At rest: paws behind "
    "its head. Winding up: it curls a little, both paws drawn back. Attacking: still on its back, it flings both front paws "
    "to the left in a big splash of its own ripple. Hit: eyes squeezed shut, all four feet in the air. In the bottom row we "
    "look at the same lying otter from its other side: we see the plain brown crown and back of its round head at the left "
    "with two small ears, the long brown side of its body and the tail at the right, and no face."),
}


def split(sheet):
    """The two rows of `sheet`, cut where the least of it crosses near its middle."""
    solid = sheet.getchannel("A").point(lambda a: 255 if a > 120 else 0).resize((1, sheet.height), Image.BOX).load()
    middle, reach = sheet.height // 2, sheet.height // 8
    at = min(range(middle - reach, middle + reach), key=lambda y: (solid[0, y], abs(y - middle)))
    return sheet.crop((0, 0, sheet.width, at)), sheet.crop((0, at, sheet.width, sheet.height))


def main(names):
    for name in names:
        big, both = poses.SHEETS / f"_{name}_reference.png", poses.SHEETS / f"_{name}_both.png"
        picture = Image.open(poses.PICTURES / f"{name}.png").convert("RGBA")
        picture.resize((picture.width * 8, picture.height * 8), Image.NEAREST).save(big)
        subprocess.run([sys.executable, "scripts/gemini_image.py", str(both), PROMPT + NOTES.get(name, ""), "--model",
            "gemini-nano-banana-3", "--transparent", "--aspect", "16:9", "--ref", str(big)], check=True)
        big.unlink()
        both.with_suffix(".prompt.txt").unlink(missing_ok=True)
        rows = split(Image.open(both).convert("RGBA"))
        both.unlink()
        for row, folder in zip(rows, (poses.SHEETS, backs.SHEETS)):
            row.quantize(255, method=Image.Quantize.FASTOCTREE).save(folder / f"{name}.png", optimize=True)
        print("made", name, poses.cut(name), backs.cut(name))


if __name__ == "__main__":
    main(sys.argv[1:])
