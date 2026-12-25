"""Single map props drawn by Gemini and read down to the map's grain, into assets/objects/<name>.png.

  .venv/bin/python engine/lillomon/tools/art/props.py [--cut] [name...]   (from the repo root)
One billed image per prop, kept as drawn in tools/art/source/props/; a prop whose picture is there is
not drawn again, and --cut draws nothing. The reference is a row of finished props of the map
(REFERENCES), enlarged: the new one matches their pixel size, palette and outline. A prop is one tile
(32 pixels) square, standing on the tile's bottom edge over the soft shadow the others have.
"""
import subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageEnhance

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import creatures
ROOT = HERE.parents[1]
OBJECTS = ROOT / "assets" / "objects"
SOURCE = HERE / "source" / "props"
TILE = 32
REFERENCES = ("hay", "rock", "reeds", "bush")
INK = (67, 46, 39)
SHADOW = (42, 43, 53, 102)
LIFT = {"bramble": 1.3}
STYLE = ("One pixel art prop for the overworld map of a 16-bit handheld role-playing game, drawn at a very low resolution: "
  "the prop is about 28 pixels wide and 26 pixels tall and fills the picture, shown very enlarged with big chunky pixels, every pixel a hard square of one flat colour, no "
  "anti-aliasing, no blur, no gradients. A soft light palette lit from the top left, three tones a material (light, base, "
  "shade). The outline is one pixel wide in a dark warm brown, never pure black. Seen from the front and slightly from "
  "above, centred, alone: no ground, no cast shadow, no text, no frame. An original design. The reference image shows "
  "four finished props of the same game side by side: match their pixel size, their level of detail, their palette "
  "handling and their outline exactly, and draw only the new prop, as big as one of them. The prop: ")
PROPS = {
  "bramble": ("a dry dead bramble bush blocking a path: a tall rounded dome of tangled bare woody canes, as tall as it is "
    "wide and as tall as the bush in the reference, the canes in grey-brown and pale straw-grey arching high and "
    "crossing over each other with dark gaps between them, thick sharp pale thorns sticking out along the canes and "
    "out of the silhouette, and five or six small curled dead leaves in rust and ochre caught in it. Clearly a thorny "
    "dead plant that stands in the way, chest high: not a flat pile of twigs, not a hay bale, not a nest, not a basket, "
    "not a rock, no green at all."),
  "mini_torre": ("a waist-high model of a lattice iron tower standing on a small square stone plinth: a slim tapering tower of "
    "dark slate-grey iron girders with a crossed lattice pattern, one small platform halfway up and a pointed tip, clearly a "
    "small model on a plinth, taller than it is wide, filling the picture's height."),
  "mini_arco": ("a knee-high model of a triumphal arch: a squat block of pale cream stone with one big round arch through its "
    "middle showing the empty space behind, a plain flat cornice on top and a simple carved band, standing on a low step, no "
    "statues, no letters, no flags."),
  "mini_molino": ("a waist-high model of a white windmill: a small round whitewashed tower with a conical dark brown roof, a "
    "tiny dark door and window, and four wooden sails in a cross on its front, taller than it is wide."),
  "veleta": ("a weathervane on a post: a tall thin dark iron post standing in a small square stone base, near the top a cross "
    "of four short arms ending in small balls, and on the very top a flat black iron rooster silhouette pointing left, taller "
    "than it is wide, no letters on the arms."),
  "bidon": ("a dented blue steel oil drum standing upright: a round barrel of bright cobalt blue steel with two raised ridges "
    "round it, a round lid with a small cap, one big dent in its side, a few scratches showing grey metal, no text, no logo, "
    "no symbol."),
  "palomas": ("three plump grey town pigeons huddled tightly together in one compact group as tall as it is wide, overlapping, "
    "two in front and one behind and higher, each drawn big and simple with few pixels: a round pale blue-grey body, a darker "
    "grey wing with one black bar, a green and purple sheen on the neck, a small dark beak, a white eye dot, coral-pink feet. "
    "Three birds only, no crumbs, nothing else."),
}


def reference():
    """The finished props side by side, eight times their size, on white."""
    row = Image.new("RGB", (len(REFERENCES) * (TILE + 8) * 8, (TILE + 8) * 8), "white")
    for index, name in enumerate(REFERENCES):
        prop = Image.open(OBJECTS / f"{name}.png").convert("RGBA")
        big = prop.resize((prop.width * 8, prop.height * 8), Image.NEAREST)
        row.paste(big, ((index * (TILE + 8) + 4) * 8, 32), big)
    return row


def cut(name):
    """Reads the prop's picture down to one tile: shrunk to fit, few colours, a dark rim, a soft shadow under it."""
    im = Image.open(SOURCE / f"{name}.png").convert("RGBA")
    im.putalpha(im.getchannel("A").point(lambda a: a if a > 128 else 0))
    # Drawn on a grid coarse enough to fit a tile, it is read one pixel a cell; otherwise it is shrunk to fit.
    small = creatures._cells(im, 24.0, 44.0)
    if small is None or small.width > TILE or small.height > TILE - 2:
        im = im.crop(im.getbbox())
        scale = min((TILE - 2) / im.width, (TILE - 3) / im.height)
        small = im.resize((max(1, round(im.width * scale)), max(1, round(im.height * scale))), Image.BOX)
    alpha = small.getchannel("A").point(lambda a: 255 if a > 120 else 0)
    # The map's palette is soft and light: a prop drawn dark is lifted toward it.
    small = ImageEnhance.Brightness(small.convert("RGB")).enhance(LIFT.get(name, 1.0))
    solid = [p[:3] for p, a in zip(small.get_flattened_data(), alpha.get_flattened_data()) if a]
    strip = Image.new("RGB", (len(solid), 1))
    strip.putdata(solid)
    palette = strip.quantize(20, method=Image.MEDIANCUT, dither=Image.Dither.NONE)
    flat = Image.new("RGBA", small.size, (0, 0, 0, 0))
    flat.paste(small.convert("RGB").quantize(palette=palette, dither=Image.Dither.NONE).convert("RGB"), mask=alpha)
    px = flat.load()
    rim = [(x, y) for y in range(flat.height) for x in range(flat.width) if px[x, y][3] and any(
        not (0 <= x + dx < flat.width and 0 <= y + dy < flat.height) or not px[x + dx, y + dy][3] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    for x, y in rim:
        r, g, b, _ = px[x, y]
        if 0.3 * r + 0.59 * g + 0.11 * b < 120:
            px[x, y] = (*INK, 255)
    out = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    d = ImageDraw.Draw(out)
    d.ellipse((2, 24, 30, 31), fill=(*SHADOW[:3], 60))
    d.ellipse((5, 25, 27, 30), fill=SHADOW)
    out.alpha_composite(flat, ((TILE - flat.width) // 2, TILE - 2 - flat.height))
    out.save(OBJECTS / f"{name}.png")
    return flat.size


def main(args):
    names = [a for a in args if not a.startswith("--")] or list(PROPS)
    SOURCE.mkdir(parents=True, exist_ok=True)
    for name in names:
        drawn = SOURCE / f"{name}.png"
        if not drawn.exists() and "--cut" not in args:
            sheet = SOURCE / "_reference.png"
            reference().save(sheet)
            done = subprocess.run([sys.executable, "scripts/gemini_image.py", str(drawn), STYLE + PROPS[name], "--model", "gemini-nano-banana-3",
                "--transparent", "--aspect", "1:1", "--ref", str(sheet)])
            sheet.unlink()
            drawn.with_suffix(".prompt.txt").unlink(missing_ok=True)
            if done.returncode:
                print(name, "not drawn")
                continue
            Image.open(drawn).convert("RGBA").quantize(255, method=Image.Quantize.FASTOCTREE).save(drawn, optimize=True)
        if drawn.exists():
            print("made", name, cut(name))


if __name__ == "__main__":
    main(sys.argv[1:])
