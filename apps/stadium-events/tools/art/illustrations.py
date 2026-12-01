#!/usr/bin/env python3
"""Draws the app's illustrations with Gemini in the shared glossy-cartoon style (scripts/art_lib.py):
the launcher icon's art (a ringing bell with a stadium floodlight) and the pictures on the answer
cards and the offline card, each drawn with the icon as its style reference. No club colours, crests
or the stadium's own shapes: a generic stadium only.

Usage (repo root):
    .venv/bin/python apps/stadium-events/tools/art/illustrations.py [id ...] [--raw DIR] [--export-only]

Without ids it draws every piece whose output is missing; with ids it redraws those. Billed per image.
"""
import sys
from pathlib import Path

APP = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(APP.parents[1] / "scripts"))
from art_lib import Piece, run  # noqa: E402

PIECES = {
    "icon": Piece(
        "1:1",
        "App icon art: a chunky glossy amber-yellow alarm bell ringing, little motion marks beside it, "
        "with a small cartoon stadium floodlight tower (a grid of glowing white lamps on a grey pole) "
        "standing behind the bell to its right. No club colours, no crest.",
        ref="apps/whos-lying/tools/art/icon.png",
    ),
    "art_busy": Piece(
        "1:1",
        "A glossy orange and white striped traffic cone standing beside a small cute cartoon car in "
        "sky blue, a couple of little motion puffs behind the car.",
        size=(256, 256), ref="icon",
    ),
    "art_max": Piece(
        "1:1",
        "A chunky glossy megaphone in white and sky blue shouting out a burst of colourful confetti, "
        "small stars and two music notes.",
        size=(256, 256), ref="icon",
    ),
    "art_calm": Piece(
        "1:1",
        "A peaceful little scene: a wooden park bench under a small round leafy tree, a ginger cat "
        "curled up asleep on the bench.",
        size=(256, 256), ref="icon", key="magenta",
    ),
    "art_offline": Piece(
        "1:1",
        "A cute soft white cloud with a sleepy face, a small unplugged power cable dangling from it.",
        size=(256, 256), ref="icon",
    ),
}

if __name__ == "__main__":
    sys.exit(run(APP, PIECES, __doc__))
