#!/usr/bin/env python3
"""Draws the launcher icon into assets/icons/, Parlotín, the mascot, on a sunset disc, and the Play Store
icon into store/play-icon-512.png.

  .venv/bin/python engine/lillomon/tools/generate_icon.py
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "icons"
SKY, GRASS = (246, 178, 152, 255), (240, 206, 122, 255)


def creature(side):
    im = Image.open(ROOT / "assets" / "creatures" / "parlotin.png").convert("RGBA")
    im = im.crop(im.getbbox())
    scale = side // max(im.size)
    return im.resize((im.width * scale, im.height * scale), Image.NEAREST)


def background(side):
    im = Image.new("RGBA", (side, side), SKY)
    ImageDraw.Draw(im).rectangle((0, int(side * 0.66), side, side), fill=GRASS)
    return im


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    back = background(432)
    back.save(OUT / "adaptive_background_432.png")
    # The adaptive safe zone is the middle 66%: the creature stays inside it.
    front = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    c = creature(262)
    front.paste(c, ((432 - c.width) // 2, (432 - c.height) // 2 + 6), c)
    front.save(OUT / "adaptive_foreground_432.png")
    mono = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    alpha = front.getchannel("A")
    mono.paste(Image.new("RGBA", (432, 432), (255, 255, 255, 255)), (0, 0), alpha)
    mono.save(OUT / "adaptive_monochrome_432.png")
    whole = Image.alpha_composite(back, front)
    mask = Image.new("L", (432, 432), 0)
    ImageDraw.Draw(mask).ellipse((36, 36, 396, 396), fill=255)
    round_icon = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    round_icon.paste(whole, (0, 0), mask)
    round_icon.crop((36, 36, 396, 396)).resize((192, 192), Image.LANCZOS).save(OUT / "main_192.png")
    store = ROOT / "store"
    store.mkdir(exist_ok=True)
    # Play rounds the corners itself, and cuts no circle: the square whole, the creature larger.
    play = background(512)
    c = creature(330)
    play.paste(c, ((512 - c.width) // 2, int(512 * 0.66) + 36 - c.height), c)
    play.convert("RGB").save(store / "play-icon-512.png")
    print(OUT)


if __name__ == "__main__":
    main()
