"""The hero's walking sheet with the champion's scarf, drawn by Gemini over the plain sheet.

  .venv/bin/python engine/lillomon/tools/art/hero_scarf.py [--cut] [chica|chico ...]   (from the repo root)
One billed image per hero: the plain sheet, enlarged on magenta, goes to the model with the edit; the
answer is kept in tools/art/source/people/<name>_bufanda.raw.png and --cut reads it without drawing.
Only pixels that changed into the scarf are taken from the answer, so the rest of the sheet, its
shadows included, stays the plain sheet's own.
"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
ACTORS = ROOT / "assets" / "actors"
SOURCE = Path(__file__).parent / "source" / "people"
SCALE = 8
PROMPT = ("Edit this pixel art character sprite sheet on a flat magenta background. Keep every frame exactly as it is, "
  "same pixels, same positions, same size, same poses, same colours, same magenta background, nothing moved. Add one "
  "thing to the character in every frame: a thick knitted champion's scarf wrapped round the neck like a collar, one plain "
  "solid cobalt blue with no stripes and no pattern, with a short gold fringe at the tip of each end and no other gold, "
  "its two short ends hanging over the chest in the front views and one end hanging behind in the side views, seen from "
  "behind in the back views as a plain blue band round the neck. Same chunky pixel size and dark outline as the sprite. "
  "No text, no other changes.")


def padded(plain: Image.Image) -> Image.Image:
    """The plain sheet enlarged on magenta, padded at the right or bottom to 9:16, the model's nearest shape."""
    big = plain.resize((plain.width * SCALE, plain.height * SCALE), Image.NEAREST)
    wide = max(big.width, round(big.height * 9 / 16))
    sheet = Image.new("RGB", (wide, round(wide * 16 / 9)), (255, 0, 255))
    flat = Image.new("RGBA", big.size, (255, 0, 255, 255))
    flat.alpha_composite(big)
    sheet.paste(flat.convert("RGB"), (0, 0))
    return sheet


def merge(plain: Image.Image, answer: Image.Image, size: tuple[int, int]) -> Image.Image:
    """The plain sheet with the answer's scarf pixels, sampled at the centre of each enlarged pixel."""
    new = answer.convert("RGB").resize(size, Image.LANCZOS).load()
    out = plain.copy()
    px, old = out.load(), plain.load()
    for y in range(plain.height):
        for x in range(plain.width):
            n = new[x * SCALE + SCALE // 2, y * SCALE + SCALE // 2]
            o = old[x, y]
            if n[0] > 200 and n[2] > 200 and n[1] < 90:
                continue
            diff = sum(abs(a - b) for a, b in zip(n, o[:3])) if o[3] > 200 else 999
            bluish = n[2] > 140 and n[2] > n[0] + 50 and n[2] > n[1] + 30
            if diff > 120 and (bluish or o[3] > 200):
                px[x, y] = (*n, 255)
    return out


def main(args):
    cut = "--cut" in args
    for name in [a for a in args if a != "--cut"] or ["chica", "chico"]:
        plain = Image.open(ACTORS / f"{name}.png").convert("RGBA")
        sheet = padded(plain)
        raw = SOURCE / f"{name}_bufanda.raw.png"
        if not cut:
            ref = Path(tempfile.gettempdir()) / f"{name}_scarf_ref.png"
            sheet.save(ref)
            subprocess.run([sys.executable, "scripts/gemini_image.py", "--model", "gemini-nano-banana-3", str(raw), PROMPT,
                            "--aspect", "9:16", "--ref", str(ref)], check=True)
        merge(plain, Image.open(raw), sheet.size).save(ACTORS / f"{name}_bufanda.png")
        print("made", name)


if __name__ == "__main__":
    main(sys.argv[1:])
