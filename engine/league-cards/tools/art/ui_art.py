#!/usr/bin/env python3
"""Draws the game's interface art with Gemini (scripts/gemini_image.py), in the style of the
striker's badge beside this script: the four stat icons of the team chart (on a plain transparent background, so
another game can put its own set in the same chart) and the blank title banner of the home screen
(the game sets its title on it). Everything lands in assets/ui/, each image with its prompt.

Usage:
    .venv/bin/python engine/league-cards/tools/art/ui_art.py [id ...] [--raw DIR]

Without ids it draws every piece that is missing; with ids it redraws those. The stat icons are
anchored on potencia: it is drawn first (with the striker's badge as the style reference) and
passed as the reference for the other three. Billed per image.
"""

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[4]
UI = ROOT / "engine/league-cards/assets/ui"
# The style reference for the first piece: a type badge from the 2.x game, kept for that alone.
STYLE_REF = Path(__file__).resolve().parent / "badge-fwd.png"

ICON = (
    "A single game UI stat icon for a mobile football game, in the polished cartoon style of top "
    "casual mobile game ads: chunky, thick dark navy outline, bold flat colours with soft cel shading "
    "and a glossy highlight, readable at a tiny size. Centered, filling the frame. No text, no letters, "
    "no numbers. No circle, disc, badge, frame or background shape behind it: only the object itself. "
    "Every football is round, white with black pentagons, never an American football or a rugby ball. "
    "Match the drawing style, line weight and colouring of the reference image exactly. "
)
PIECES = {
    "stat-potencia": ICON + "POWER: a football blasting forward to the right, squashed by the force of a "
    "kick, with a fiery orange and red explosion burst bursting out behind it and three thick speed streaks.",
    "stat-punteria": ICON + "AIM: a round archery target seen straight from the front, three perfect "
    "concentric rings alternating red and white (no spiral), and a small football sitting exactly in the "
    "middle of the bullseye, covering it, with a little yellow impact spark burst around it.",
    "stat-alcance": ICON + "REACH: one big bright cyan (#35c4f0) goalkeeper glove at full stretch, "
    "fingers spread wide, reaching up and to the right, its fingertips just touching a football; a curved "
    "white stretch-motion arc behind the glove. Exactly one glove with exactly five fingers.",
    "stat-reflejos": ICON + "REFLEXES: a glossy bright yellow lightning bolt, slanted, crackling with "
    "small white sparks, in front of a small round red stopwatch, quick motion lines.",
    "title-banner": "A blank title banner for the home screen of a mobile football game, in the polished "
    "cartoon style of top casual mobile game ads: thick dark navy outlines, bold flat colours with soft "
    "cel shading and glossy highlights. A wide, gently arched ribbon banner in deep orange (#e0662f) with "
    "a bright gold (#ffc83d) rim, its two notched tails folded behind both ends in darker orange, and "
    "under its middle a smaller rounded dark navy (#2b2340) plate with a gold rim. Both the ribbon and "
    "the plate are completely blank and empty: absolutely no text, no letters, no symbols on them. A few "
    "small gold stars and white sparkles around the edges. Seen straight from the front, centered, "
    "filling the width. No background scenery.",
}
ANCHOR = "stat-potencia"
SIZES = {"title-banner": (720, 360)}
ICON_SIZE = (128, 128)
# A cream sticker rim around each icon, so its navy outline still reads on a dark panel.
STICKER_RIM = 0.022
CREAM = (255, 243, 220)


def sticker(image: Image.Image) -> Image.Image:
    """`image` on a cream rim that follows its silhouette, `STICKER_RIM` of its width thick."""
    pad = max(2, round(image.width * STICKER_RIM))
    framed = Image.new("RGBA", (image.width + 4 * pad, image.height + 4 * pad), (0, 0, 0, 0))
    framed.alpha_composite(image, (2 * pad, 2 * pad))
    alpha = framed.getchannel("A").point(lambda v: 255 if v > 96 else 0)
    rim = alpha.filter(ImageFilter.GaussianBlur(pad)).point(lambda v: 255 if v > 8 else 0)
    rim = rim.filter(ImageFilter.GaussianBlur(1.5))
    out = Image.new("RGBA", framed.size, (*CREAM, 0))
    out.putalpha(rim)
    out.alpha_composite(framed)
    return out


def flat_ref(path: Path, raw: Path) -> Path:
    """`path` flattened on white, so its keyed-out pixels do not show the old chroma colour."""
    image = Image.open(path).convert("RGBA")
    flat = Image.new("RGBA", image.size, (255, 255, 255, 255))
    flat.alpha_composite(image)
    out = raw / f"ref-{path.stem}.png"
    flat.convert("RGB").save(out)
    return out


def finish(piece: str, raw: Path) -> None:
    """Trims the raw `piece`, adds its sticker rim and writes the game copy and its prompt to assets/ui/."""
    out = raw / f"{piece}.png"
    image = Image.open(out).convert("RGBA")
    box = image.getchannel("A").getbbox()
    if box:
        image = image.crop(box)
    if piece.startswith("stat-"):
        image = sticker(image)
    image.thumbnail(SIZES.get(piece, ICON_SIZE), Image.Resampling.LANCZOS)
    UI.mkdir(parents=True, exist_ok=True)
    image.save(UI / f"{piece}.png", optimize=True)
    shutil.copy(out.with_suffix(".prompt.txt"), UI / f"{piece}.prompt.txt")
    print(f"{piece}: {image.size}")


def draw(piece: str, raw: Path) -> None:
    """Draws `piece` raw into `raw` and its trimmed, scaled game copy (with its prompt) into assets/ui/."""
    out = raw / f"{piece}.png"
    if piece == ANCHOR or piece == "title-banner":
        ref = flat_ref(STYLE_REF, raw)
    else:
        anchor = raw / f"{ANCHOR}.png"
        ref = flat_ref(anchor if anchor.exists() else UI / f"{ANCHOR}.png", raw)
    aspect = "16:9" if piece == "title-banner" else "1:1"
    command = [sys.executable, str(ROOT / "scripts/gemini_image.py"), str(out), PIECES[piece],
               "--transparent", "--aspect", aspect, "--ref", str(ref)]
    subprocess.run(command, check=True)
    finish(piece, raw)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("ids", nargs="*")
    parser.add_argument("--finish", action="store_true", help="only redo the trimming from the raw images, no drawing")
    parser.add_argument("--raw", type=Path, default=Path(tempfile.gettempdir()) / "league-cards-ui-art")
    args = parser.parse_args()
    args.raw.mkdir(parents=True, exist_ok=True)
    unknown = [piece for piece in args.ids if piece not in PIECES]
    if unknown:
        raise SystemExit(f"Unknown pieces: {', '.join(unknown)}")
    if args.finish:
        for piece in args.ids or PIECES:
            finish(piece, args.raw)
        return 0
    todo = args.ids or [piece for piece in PIECES if not (UI / f"{piece}.png").exists()]
    if ANCHOR in todo:
        todo.remove(ANCHOR)
        draw(ANCHOR, args.raw)
    for piece in todo:
        draw(piece, args.raw)
    return 0


if __name__ == "__main__":
    sys.exit(main())
