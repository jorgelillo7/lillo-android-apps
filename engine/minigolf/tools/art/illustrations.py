#!/usr/bin/env python3
"""Draws Putt Dash's 2D art with Gemini (scripts/gemini_image.py) in one toy-cartoon style: the
launcher icon's subject (store/icon-art.png) and the feature graphic's wide scene
(store/feature-art.png). The 3D game itself is built from code; nothing here ships in the APK.

Usage (repo root):
    .venv/bin/python engine/minigolf/tools/art/illustrations.py [id ...] [--raw DIR]
Without ids it draws what is missing in store/. Prompts are kept in tools/art/prompts/. Billed per
image.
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
STORE = GAME / "store"
PROMPTS = GAME / "tools/art/prompts"

STYLE = (
    "In the polished cartoon style of top casual mobile game ads: chunky rounded toy-like low-poly "
    "shapes, thick dark plum outlines, bold pastel colours with soft shading and glossy highlights, "
    "bright sunny light. Original design only. No letters, no numbers, no words, no logos anywhere. "
)
WORLD = (
    "The world is minigolf on floating rounded pebble-shaped islets: a bright green fairway with mown "
    "stripes on top, a cream chalk band round the edge and a coral-pink rocky underside tapering to a "
    "point, floating over a soft sea of white clouds. The minigolf rails are white and rounded with "
    "one teal stripe. Never hexagons, never terracotta. "
)

# id -> (prompt, aspect, transparent)
PIECES = {
    "icon-art": (
        STYLE + WORLD + "A game icon subject: one small rounded grassy islet seen from slightly above, "
        "with a white golf ball with dimples about to drop into the cup and a red triangular flag on a "
        "white pole beside it, a short speed streak behind the ball. One chunky readable object that "
        "fills the frame, readable at a tiny size.",
        "1:1", True,
    ),
    "feature-art": (
        STYLE + WORLD + "A wide store banner scene seen from above in a three-quarter view: three "
        "floating minigolf islets over the sea of clouds, joined by little arcs of flying golf balls; "
        "on the right islet a whitewashed Spanish windmill with a red cone roof, on the far islet a "
        "red-and-white striped lighthouse, palm trees and a striped beach parasol; a hot-air balloon "
        "in a light blue sky. Several golf balls in different pastel colours racing towards one cup "
        "with a red flag. Keep the left third of the picture calm: mostly sky and soft clouds.",
        "16:9", False,
    ),
}


def draw(piece_id: str, raw: Path) -> None:
    prompt, aspect, transparent = PIECES[piece_id]
    out = raw / f"{piece_id}.png"
    command = [sys.executable, str(ROOT / "scripts/gemini_image.py"), str(out), prompt, "--aspect", aspect]
    if transparent:
        command += ["--transparent", "--key", "magenta"]
    subprocess.run(command, check=True)
    PROMPTS.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(out.with_suffix(".prompt.txt"), PROMPTS / f"{piece_id}.prompt.txt")
    image = Image.open(out).convert("RGBA")
    if transparent:
        image = image.crop(image.getbbox())
    image.save(STORE / f"{piece_id}.png", optimize=True)
    print(piece_id, image.size)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("ids", nargs="*")
    parser.add_argument("--raw", type=Path, default=Path(tempfile.gettempdir()) / "minigolf-art")
    args = parser.parse_args()
    args.raw.mkdir(parents=True, exist_ok=True)
    todo = args.ids or [p for p in PIECES if not (STORE / f"{p}.png").exists()]
    for piece_id in todo:
        draw(piece_id, args.raw)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
