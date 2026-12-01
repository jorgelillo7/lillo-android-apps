#!/usr/bin/env python3
"""Draws Summandos' 2D art with Gemini (scripts/gemini_image.py), in one toy-cartoon style anchored
on the key art: the key art itself (title screen) and its wide cut (store feature graphic), the
cards' frame, a badge per rank, an icon per How to play section and the launcher icon's subject.

Usage (repo root):
    .venv/bin/python engine/summandos/tools/art/illustrations.py [id ...] [--raw DIR]

Without ids it draws every piece whose game copy is missing; with ids it redraws those. Raw images
and their prompts (OUT.prompt.txt, written by gemini_image.py) go to --raw; the prompts are also
kept in tools/art/prompts/ so a piece can be redrawn alike. The game gets each piece trimmed to its
subject and fitted to its size in assets/art/ (the store-only wide key art, the feature graphic's background, in store/). The anchor (keyart) is drawn first and passed as
the style reference for the rest. Billed per image.
"""

from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

GAME = Path(__file__).resolve().parents[2]
ROOT = GAME.parents[1]
ART = GAME / "assets/art"
# Pieces that only the store listing uses stay out of the game.
STORE = GAME / "store"
STORE_ONLY = {"feature-art", "icon-art"}
PROMPTS = GAME / "tools/art/prompts"

STYLE = (
    "In the polished cartoon style of top casual mobile game ads: chunky toy-like shapes, thick dark "
    "brown outlines, bold flat colours with soft cel shading and glossy highlights, warm sunset light. "
    "Original characters only. No letters, no numbers, no words, no logos anywhere. "
)
CHARACTERS = (
    "The heroes are small chibi crossbowmen with big heads, each in a teal hooded cloak with the hood "
    "up, a friendly round face and a small wooden crossbow; the enemies are cute cartoon skeletons "
    "tinted purple with round skulls and glowing eyes, never scary. "
)
BADGE = (
    STYLE + "A single game UI badge icon, centred and filling the frame, readable at a tiny size, "
    "with a thick dark outline. Exactly one object: no second copy, no background, no circle, frame "
    "or card shape behind it. "
)

# id -> (prompt, aspect, transparent, size it is fitted to)
PIECES = {
    "keyart": (
        STYLE + CHARACTERS + "Key art for a maths crowd-runner game, seen from slightly above in a "
        "three-quarter view: a wooden plank bridge over a sparkling blue river runs from the bottom-left "
        "corner to the top-right. A big crowd of the teal crossbowmen fills the near end of the bridge, "
        "every one of them running away from the viewer towards the top-right, crossbows raised and "
        "aimed at the boss, so we see their backs and the sides of their faces. At the far end, on the "
        "bridge, a giant purple skeleton warrior boss with a big axe faces them. Between them a glossy "
        "gate stands across the bridge: two golden posts and a top bar holding a big blank round sign. "
        "Round green trees, rocks and little flags on both banks, soft hills on the horizon, an "
        "orange-to-peach sunset sky with a few puffy clouds. Glossy, toy-like, lively, full of depth. "
        "Leave the top quarter of the picture as calm sky.",
        "1:1", False, (720, 720),
    ),
    "feature-art": (
        STYLE + CHARACTERS + "The same scene as the reference image, redrawn wide for a store banner, "
        "seen in the same three-quarter view from slightly above: one single unbroken wooden plank "
        "bridge over a sparkling blue river runs from the bottom-centre of the picture to the "
        "top-right. A crowd of the teal crossbowmen fills the near end of the bridge, every one of "
        "them running away from the viewer towards the top-right, crossbows aimed at the boss; at "
        "the far end, on the bridge, the giant purple skeleton warrior boss with its big axe faces "
        "them; a glossy golden gate with a blank round sign stands across the bridge between them. "
        "Trees and little flags on the far bank, an orange-to-peach sunset sky. Keep the whole left "
        "40 percent of the picture calm: only sky, a far bank and open water, no characters, no "
        "bridge. Match the reference's drawing style exactly.",
        "16:9", False, (1024, 576),
    ),
    "frame": (
        STYLE + "An empty rectangular game UI panel seen straight from the front, filling the whole "
        "picture: a thick glossy wooden frame of warm brown planks with rounded corners, small gold "
        "studs and gold corner caps, and inside it a plain flat dark chocolate-brown panel with only "
        "a soft inner shadow along its edges and nothing drawn on it. Perfectly symmetric, no "
        "perspective, no ribbon, no title plate, nothing on the panel.",
        "1:1", True, (512, 512),
    ),
    "badge-recruit": (BADGE + "A rank badge for a recruit: one bronze chevron stripe on a small round wooden shield.", "1:1", True, (160, 160)),
    "badge-soldier": (BADGE + "A rank badge for a soldier: two silver chevron stripes on a teal shield with a silver rim.", "1:1", True, (160, 160)),
    "badge-captain": (BADGE + "A rank badge for a captain: a shiny gold star on a deep blue shield with a gold rim and three small gold chevrons under the star.", "1:1", True, (160, 160)),
    "badge-legend": (BADGE + "A rank badge for a legend: a big glossy golden crown with red and teal gems, sparkling, resting on a purple laurel wreath.", "1:1", True, (160, 160)),
    "badge-endless": (BADGE + "A badge for an endless mode: a glossy golden infinity loop ribbon around a small teal gem, with sparkles.", "1:1", True, (160, 160)),
    "icon-gate": (BADGE + "Two small glossy golden gate frames side by side, each made of two posts with a ball on top and a top bar holding a big blank dark sign; a soft teal glow fills the left gate and a soft purple glow the right one.", "1:1", True, (128, 128)),
    "icon-aim": (BADGE + "A small wooden crossbow shooting a glowing yellow bolt that hits a red and white target, with a burst of sparkles.", "1:1", True, (128, 128)),
    "icon-boss": (BADGE + "The head of a giant cartoon purple skeleton boss with a spiky iron helmet, glowing eyes and a cheeky grin, not scary.", "1:1", True, (128, 128)),
    "icon-stars": (BADGE + "Three glossy golden stars in an arc, the middle one bigger, with sparkles.", "1:1", True, (128, 128)),
    # The launcher icon's foreground (tools/generate_icon.py lays it on the sunset sky).
    "icon-art": (
        STYLE + CHARACTERS + "A launcher icon subject, centred and filling the frame, readable at a "
        "tiny size: exactly one chibi crossbowman, seen from the front from the knees up, cheering "
        "with one fist raised and holding a small wooden crossbow in the other hand, and beside him, "
        "slightly behind his shoulder, one huge glossy golden plus sign with rounded arms, a thick "
        "dark brown outline and a bright highlight, as big as he is. Big friendly head, teal hood up, "
        "a confident grin. Exactly one character and one plus sign: no second figure, no other "
        "symbols, no background, no circle, frame or card shape behind them, no ground shadow.",
        "1:1", True, (768, 768),
    ),
}
ANCHOR = "keyart"
# Pieces drawn on magenta, since green would key out parts of them.
MAGENTA_KEY: set[str] = {"icon-art"}


def draw(piece: str, raw: Path) -> None:
    """Draws `piece` raw into `raw` and its game copy into assets/art/."""
    prompt, aspect, transparent, size = PIECES[piece]
    out = raw / f"{piece}.png"
    command = [sys.executable, str(ROOT / "scripts/gemini_image.py"), str(out), prompt, "--aspect", aspect]
    if transparent:
        command.append("--transparent")
        if piece in MAGENTA_KEY:
            command += ["--key", "magenta"]
    if piece != ANCHOR:
        anchor = raw / f"{ANCHOR}.png"
        command += ["--ref", str(anchor if anchor.exists() else ART / f"{ANCHOR}.png")]
    subprocess.run(command, check=True)
    PROMPTS.mkdir(parents=True, exist_ok=True)
    shutil.copy(raw / f"{piece}.prompt.txt", PROMPTS / f"{piece}.prompt.txt")
    image = Image.open(out).convert("RGBA")
    if transparent:
        box = image.getchannel("A").getbbox()
        if box:
            image = image.crop(box)
        image.thumbnail(size, Image.Resampling.LANCZOS)
    else:
        image = image.resize(size, Image.Resampling.LANCZOS).convert("RGB")
    folder = STORE if piece in STORE_ONLY else ART
    folder.mkdir(parents=True, exist_ok=True)
    image.save(folder / f"{piece}.png", optimize=True)
    print(f"{piece}: {image.size}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("ids", nargs="*")
    parser.add_argument("--raw", type=Path, default=Path(tempfile.gettempdir()) / "summandos-art")
    args = parser.parse_args()
    args.raw.mkdir(parents=True, exist_ok=True)
    unknown = [piece for piece in args.ids if piece not in PIECES]
    if unknown:
        raise SystemExit(f"Unknown pieces: {', '.join(unknown)}")
    todo = args.ids or [
        piece for piece in PIECES if not ((STORE if piece in STORE_ONLY else ART) / f"{piece}.png").exists()
    ]
    if ANCHOR in todo:
        todo.remove(ANCHOR)
        draw(ANCHOR, args.raw)
    for piece in todo:
        draw(piece, args.raw)
    return 0


if __name__ == "__main__":
    sys.exit(main())
