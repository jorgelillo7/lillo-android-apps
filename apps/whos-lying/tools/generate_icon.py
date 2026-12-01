"""Generates the launcher and store icons of Who's lying? from the drawn icon art (tools/art/icon.png,
made by tools/art/illustrations.py): the masked impostor with a speech bubble, on the sunset gradient.

Outputs (apps/whos-lying/):
  app/src/main/res/drawable-v26/ic_launcher_background.xml        sunset gradient (adaptive background)
  app/src/main/res/drawable-nodpi/ic_launcher_{foreground,monochrome}.png  adaptive layers, 432 px
  app/src/main/res/mipmap-anydpi-v26/ic_launcher{,_round}.xml     adaptive icon
  app/src/main/res/mipmap-*/ic_launcher{,_round}.png              legacy icons
  store/play-icon-512.png                                         Play Store icon

The art sits inside the adaptive safe zone (a circle of radius 33 in the 108 viewport). The
monochrome layer is the art's silhouette with its dark parts (mask, hat band, eyes) cut out, so the
system's tint still shows a face.

Usage (repo root): .venv/bin/python apps/whos-lying/tools/generate_icon.py
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from icon_lib import ADAPTIVE, DENSITIES, LEGACY_CROP, STORE_CROP, background  # noqa: E402

ART = ROOT / "tools/art/icon.png"
RES = ROOT / "app/src/main/res"
TOP, BOTTOM = "#E8571E", "#A3122C"
LAYER = 432
# Box the art fits in, in the 108 viewport: centred, a little lower so the hat clears the top.
ART_BOX, ART_CENTRE = 70.0, (54.0, 55.0)


def art_layer(size: int) -> Image.Image:
    """The art fitted into ART_BOX on a transparent size×size canvas (the 108 viewport)."""
    k = size / 108
    art = Image.open(ART).convert("RGBA")
    art.thumbnail((int(ART_BOX * k), int(ART_BOX * k)), Image.LANCZOS)
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    x = int(ART_CENTRE[0] * k - art.width / 2)
    y = int(ART_CENTRE[1] * k - art.height / 2)
    layer.alpha_composite(art, (x, y))
    return layer


def foreground() -> Image.Image:
    """The art with a soft dark shadow under it, so it lifts off the gradient."""
    art = art_layer(LAYER)
    shadow = Image.new("RGBA", art.size, (40, 6, 20, 0))
    shadow.putalpha(art.getchannel("A").point(lambda a: int(a * 0.45)).filter(ImageFilter.GaussianBlur(LAYER / 60)))
    out = Image.new("RGBA", art.size, (0, 0, 0, 0))
    out.alpha_composite(shadow, (0, int(LAYER / 90)))
    out.alpha_composite(art)
    return out


def monochrome() -> Image.Image:
    """White silhouette of the art with its dark parts cut out."""
    art = art_layer(LAYER)
    alpha = art.getchannel("A")
    light = art.convert("L").point(lambda v: 255 if v > 70 else 0)
    mask = Image.composite(light, Image.new("L", art.size, 0), alpha.point(lambda a: 255 if a > 128 else 0))
    out = Image.new("RGBA", art.size, (255, 255, 255, 0))
    out.putalpha(mask.filter(ImageFilter.MedianFilter(5)))
    return out


def gradient(size: int, crop: tuple[int, int]) -> Image.Image:
    """The diagonal sunset gradient, as the part `crop` of the 108 viewport shows it."""
    lo, hi = crop
    top, bottom = Image.new("RGB", (size, size), TOP), Image.new("RGB", (size, size), BOTTOM)
    k = size / (hi - lo)
    ramp = Image.new("L", (size, size))
    ramp.putdata([int(255 * ((x + y) / k + 2 * lo) / 216) for y in range(size) for x in range(size)])
    return Image.composite(bottom, top, ramp)


def full(size: int, crop: tuple[int, int], layer: Image.Image) -> Image.Image:
    """Background and foreground together, as the launcher shows the part `crop` of the viewport."""
    lo, hi = crop
    k = LAYER / 108
    part = layer.crop((int(lo * k), int(lo * k), int(hi * k), int(hi * k))).resize((size, size), Image.LANCZOS)
    img = gradient(size, crop).convert("RGBA")
    img.alpha_composite(part)
    return img


def main() -> None:
    nodpi, v26, anydpi = RES / "drawable-nodpi", RES / "drawable-v26", RES / "mipmap-anydpi-v26"
    for folder in (nodpi, v26, anydpi):
        folder.mkdir(parents=True, exist_ok=True)
    for old in ("ic_launcher_foreground.xml", "ic_launcher_monochrome.xml"):
        (RES / "drawable" / old).unlink(missing_ok=True)
    (v26 / "ic_launcher_background.xml").write_text(background(TOP, BOTTOM, diagonal=True))
    layer = foreground()
    layer.save(nodpi / "ic_launcher_foreground.png", optimize=True)
    monochrome().save(nodpi / "ic_launcher_monochrome.png", optimize=True)
    (anydpi / "ic_launcher.xml").write_text(ADAPTIVE)
    (anydpi / "ic_launcher_round.xml").write_text(ADAPTIVE)
    for name, px in DENSITIES.items():
        icon = full(px * 4, LEGACY_CROP, layer).resize((px, px), Image.LANCZOS)
        for shape, filename in (("square", "ic_launcher.png"), ("circle", "ic_launcher_round.png")):
            mask = Image.new("L", (px * 4, px * 4), 0)
            draw = ImageDraw.Draw(mask)
            if shape == "square":
                draw.rounded_rectangle([0, 0, px * 4 - 1, px * 4 - 1], radius=px * 4 * 0.2, fill=255)
            else:
                draw.ellipse([0, 0, px * 4 - 1, px * 4 - 1], fill=255)
            out = icon.copy()
            out.putalpha(mask.resize((px, px), Image.LANCZOS))
            out.save(RES / f"mipmap-{name}" / filename, optimize=True)
    (ROOT / "store").mkdir(exist_ok=True)
    full(512, STORE_CROP, layer).convert("RGB").save(ROOT / "store/play-icon-512.png", optimize=True)
    print("Icons generated.")


if __name__ == "__main__":
    main()
