#!/usr/bin/env python3
"""Draws the shared 9-slice skins in a neutral, tintable form: a chunky glossy button (normal and
pressed), a menu panel frame, a heading ribbon and a bar pill, each with a white shine overlay. Grey bodies with a near-black outline,
so a game colours them with StyleBoxTexture.modulate_color; margins are in README.md.

Usage:
    .venv/bin/python engine/core/addons/lillo_core/ui/skins/make_skins.py [--preview DIR [colour ...]]

Writes the PNGs next to this script, at 1x of a 720-wide layout. --preview also writes, into DIR,
each skin tinted with the given hex colours (default: a few game colours), to judge the tint.
"""

from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
SS = 4  # supersampling, for smooth curves

OUTLINE = (24, 20, 38)

BUTTON_W, BUTTON_H = 96, 72
BUTTON_RADIUS = 12
BUTTON_EDGE = 5  # outline thickness
BUTTON_LIP = 7  # the darker slab under the body; flattened when pressed
PRESS_DROP = 4
BUTTON_MARGINS = {"left": 26, "right": 26, "top": 17, "bottom": 20}

RIBBON_W, RIBBON_H = 200, 84
RIBBON_EDGE = 5
RIBBON_MARGINS = {"left": 52, "right": 52, "top": 14, "bottom": 34}

BAR_W, BAR_H = 40, 22
BAR_EDGE = 3
BAR_MARGINS = {"left": 11, "right": 11, "top": 0, "bottom": 0}

PANEL_W, PANEL_H = 160, 160
PANEL_RADIUS = 30
PANEL_EDGE = 5
PANEL_MARGINS = {"left": 44, "right": 44, "top": 44, "bottom": 44}


def rr(size, box, radius, fill) -> Image.Image:
    """A supersampled layer with one rounded rectangle; box and radius in 1x pixels."""
    layer = Image.new("L", (size[0] * SS, size[1] * SS), 0)
    x0, y0, x1, y1 = (v * SS for v in box)
    ImageDraw.Draw(layer).rounded_rectangle((x0, y0, x1 - 1, y1 - 1), radius * SS, fill=fill)
    return layer


def vgrad(size, top, bottom, y0, y1) -> Image.Image:
    """A supersampled grey ramp from `top` at row y0 to `bottom` at row y1 (1x rows)."""
    w, h = size[0] * SS, size[1] * SS
    column = Image.new("L", (1, h))
    for y in range(h):
        t = min(max((y / SS - y0) / max(y1 - y0, 1), 0.0), 1.0)
        column.putpixel((0, y), round(top + (bottom - top) * t))
    return column.resize((w, h))


def paint(base: Image.Image, mask: Image.Image, colour) -> None:
    """Paints `colour` (an RGB tuple or a grey ramp image) through `mask` onto `base`."""
    if isinstance(colour, Image.Image):
        layer = Image.merge("RGBA", (colour, colour, colour, Image.new("L", base.size, 255)))
    else:
        layer = Image.new("RGBA", base.size, (*colour, 255))
    base.paste(layer, (0, 0), mask)


def shrink(image: Image.Image, size) -> Image.Image:
    return image.resize(size, Image.LANCZOS)


def check_margins() -> None:
    """Every curve of the button must sit inside its slice margins, or stretching bends it."""
    top, bottom = BUTTON_MARGINS["top"], BUTTON_MARGINS["bottom"]
    assert top > PRESS_DROP + BUTTON_RADIUS, "the pressed outline's top corners cross the top slice"
    assert top >= PRESS_DROP + BUTTON_EDGE + 7, "the pressed gloss crosses the top slice"
    assert bottom > BUTTON_LIP + BUTTON_RADIUS, "the body's lower corners cross the bottom slice"
    assert top + bottom <= 41, "the smallest button (41 px high) must still fit both margins"
    assert min(BUTTON_MARGINS["left"], BUTTON_MARGINS["right"]) >= max(BUTTON_RADIUS, BUTTON_EDGE + 15), "the corners or the gloss dot cross a side slice"
    assert RIBBON_MARGINS["bottom"] >= RIBBON_H - 60 + 10, "the ribbon's lower corners cross the bottom slice"


def button(pressed: bool) -> tuple[Image.Image, Image.Image]:
    """The button body (tintable) and its shine overlay (white, untinted)."""
    size = (BUTTON_W, BUTTON_H)
    e, r = BUTTON_EDGE, BUTTON_RADIUS
    top = PRESS_DROP if pressed else 0
    lip = 3 if pressed else BUTTON_LIP
    base = Image.new("RGBA", (size[0] * SS, size[1] * SS), (0, 0, 0, 0))
    # A soft drop shadow, then the outline slab, the lip and the body.
    shadow = rr(size, (2, top + 4, BUTTON_W - 2, BUTTON_H), r, 90).filter(ImageFilter.GaussianBlur(3 * SS))
    paint(base, shadow, (0, 0, 0))
    paint(base, rr(size, (0, top, BUTTON_W, BUTTON_H - 1), r, 255), OUTLINE)
    paint(base, rr(size, (e, top + e, BUTTON_W - e, BUTTON_H - 1 - e), r - e, 255), (150, 150, 150))
    body_bottom = BUTTON_H - 1 - e - lip
    body = rr(size, (e, top + e, BUTTON_W - e, body_bottom), r - e, 255)
    paint(base, body, vgrad(size, 255, 222, top + e, body_bottom))
    # A thin darker crease where the body meets the lip.
    crease = ImageChops.subtract(body, rr(size, (e, top + e, BUTTON_W - e, body_bottom - 2), r - e, 255))
    paint(base, crease, (196, 196, 196))

    # The upper half of the body catches the light; a bright pill and a dot sit on top of it.
    shine = Image.new("RGBA", base.size, (0, 0, 0, 0))
    upper = rr(size, (e + 3, top + e + 3, BUTTON_W - e - 3, (top + e + body_bottom) // 2), r - e - 3, 255)
    paint(shine, upper, (255, 255, 255))
    alpha = upper.point(lambda v: v * 46 // 255)
    gloss = rr(size, (e + 7, top + e + 2, BUTTON_W - e - 7, top + e + 7), 3, 255)
    alpha = ImageChops.lighter(alpha, gloss.point(lambda v: v * 190 // 255))
    paint(shine, gloss, (255, 255, 255))
    shine.putalpha(alpha)
    dot = rr(size, (BUTTON_W - e - 15, top + e + 2, BUTTON_W - e - 9, top + e + 8), 3, 255)
    paint(shine, dot, (255, 255, 255))
    return shrink(base, size), shrink(shine, size)


def panel() -> tuple[Image.Image, Image.Image]:
    """The menu card (tintable): thick outline, a lighter bevel rim, a body that darkens towards the
    bottom; and its shine overlay, a white inner rim that fades from the top edge down."""
    size = (PANEL_W, PANEL_H)
    e, r = PANEL_EDGE, PANEL_RADIUS
    base = Image.new("RGBA", (size[0] * SS, size[1] * SS), (0, 0, 0, 0))
    shadow = rr(size, (3, 8, PANEL_W - 3, PANEL_H), r, 110).filter(ImageFilter.GaussianBlur(4 * SS))
    paint(base, shadow, (0, 0, 0))
    paint(base, rr(size, (0, 0, PANEL_W, PANEL_H - 4), r, 255), OUTLINE)
    paint(base, rr(size, (e, e, PANEL_W - e, PANEL_H - 4 - e), r - e, 255), (255, 255, 255))
    paint(base, rr(size, (e + 4, e + 4, PANEL_W - e - 4, PANEL_H - 4 - e - 6), r - e - 4, 255), (205, 205, 205))
    inner = rr(size, (e + 4, e + 4, PANEL_W - e - 4, PANEL_H - 4 - e - 6), r - e - 4, 255)
    paint(base, inner, vgrad(size, 235, 190, e + 4, PANEL_H - 20))
    shine = Image.new("RGBA", base.size, (0, 0, 0, 0))
    ring = ImageChops.subtract(
        rr(size, (e + 1, e + 1, PANEL_W - e - 1, PANEL_H - 4 - e - 1), r - e - 1, 255),
        rr(size, (e + 4, e + 4, PANEL_W - e - 4, PANEL_H - 4 - e - 4), r - e - 4, 255),
    )
    paint(shine, ring, (255, 255, 255))
    shine.putalpha(ImageChops.multiply(ring, vgrad(size, 120, 10, e, PANEL_H * 0.6)))
    return shrink(base, size), shrink(shine, size)


def poly_mask(size, points) -> Image.Image:
    layer = Image.new("L", (size[0] * SS, size[1] * SS), 0)
    ImageDraw.Draw(layer).polygon([(x * SS, y * SS) for x, y in points], fill=255)
    return layer


def ribbon() -> tuple[Image.Image, Image.Image]:
    """A heading ribbon (tintable): a front band with notched tails folded behind it, and its shine."""
    size = (RIBBON_W, RIBBON_H)
    e = RIBBON_EDGE
    w, h = size
    front = (24, 0, w - 24, 60)
    tail_top, tail_bottom = 18, 78
    base = Image.new("RGBA", (w * SS, h * SS), (0, 0, 0, 0))
    for side in (1, -1):
        def x(v: float) -> float:
            return v if side == 1 else w - v

        tail = [(x(0), tail_top), (x(44), tail_top), (x(44), tail_bottom), (x(0), tail_bottom), (x(14), (tail_top + tail_bottom) / 2)]
        paint(base, poly_mask(size, tail), OUTLINE)
        inner = [(x(e + 3), tail_top + e), (x(44), tail_top + e), (x(44), tail_bottom - e), (x(e + 3), tail_bottom - e), (x(14 + e), (tail_top + tail_bottom) / 2)]
        paint(base, poly_mask(size, inner), (150, 150, 150))
        fold = [(x(24), 60), (x(44), 60), (x(44), tail_bottom)]
        paint(base, poly_mask(size, fold), OUTLINE)
        fold_inner = [(x(24 + e), 60), (x(44), 60), (x(44), tail_bottom - e - 4)]
        paint(base, poly_mask(size, fold_inner), (90, 90, 90))
    paint(base, rr(size, front, 10, 255), OUTLINE)
    body = (front[0] + e, front[1] + e, front[2] - e, front[3] - e)
    paint(base, rr(size, body, 6, 255), vgrad(size, 255, 215, body[1], body[3]))
    shine = Image.new("RGBA", base.size, (0, 0, 0, 0))
    band = rr(size, (body[0] + 6, body[1] + 4, body[2] - 6, body[1] + 10), 3, 255)
    paint(shine, band, (255, 255, 255))
    shine.putalpha(band.point(lambda v: v * 170 // 255))
    return shrink(base, size), shrink(shine, size)


def bar() -> tuple[Image.Image, Image.Image]:
    """A pill for stat bars and progress (tintable): outline, body darker at the foot; its shine is a
    bright streak along the top. Stretch it sideways only."""
    size = (BAR_W, BAR_H)
    e, r = BAR_EDGE, BAR_H // 2
    base = Image.new("RGBA", (size[0] * SS, size[1] * SS), (0, 0, 0, 0))
    paint(base, rr(size, (0, 0, BAR_W, BAR_H), r, 255), OUTLINE)
    body = rr(size, (e, e, BAR_W - e, BAR_H - e), r - e, 255)
    paint(base, body, vgrad(size, 255, 200, e, BAR_H - e))
    shine = Image.new("RGBA", base.size, (0, 0, 0, 0))
    streak = rr(size, (e + 4, e + 2, BAR_W - e - 4, e + 6), 2, 255)
    paint(shine, streak, (255, 255, 255))
    shine.putalpha(streak.point(lambda v: v * 150 // 255))
    return shrink(base, size), shrink(shine, size)


def tint(image: Image.Image, colour: tuple[int, int, int]) -> Image.Image:
    """What Godot's modulate does: multiply every channel by the colour."""
    rgb = ImageChops.multiply(image.convert("RGB"), Image.new("RGB", image.size, colour))
    out = rgb.convert("RGBA")
    out.putalpha(image.getchannel("A"))
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--preview", type=Path)
    parser.add_argument("colours", nargs="*", default=["e0662f", "ffc83d", "3d3756", "2b6fd6", "17a398"])
    args = parser.parse_args()
    check_margins()
    skins = {}
    skins["button"], skins["button_shine"] = button(False)
    skins["button_pressed"], skins["button_pressed_shine"] = button(True)
    skins["panel"], skins["panel_shine"] = panel()
    skins["ribbon"], skins["ribbon_shine"] = ribbon()
    skins["bar"], skins["bar_shine"] = bar()
    for name, image in skins.items():
        image.save(HERE / f"{name}.png")
    if args.preview:
        args.preview.mkdir(parents=True, exist_ok=True)
        for hex_colour in args.colours:
            colour = tuple(int(hex_colour[i : i + 2], 16) for i in (0, 2, 4))
            for name in ("button", "button_pressed", "panel", "ribbon", "bar"):
                tinted = tint(skins[name], colour)
                if f"{name}_shine" in skins:
                    tinted.alpha_composite(skins[f"{name}_shine"])
                tinted.resize((tinted.width * 3, tinted.height * 3), Image.NEAREST).save(
                    args.preview / f"{name}_{hex_colour}.png"
                )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
