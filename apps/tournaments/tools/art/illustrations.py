#!/usr/bin/env python3
"""Draws the app's illustrations with Gemini in the shared glossy-cartoon style (scripts/art_lib.py):
the launcher icon's art (a golden trophy) and the pictures of the home (and its empty state) and the
champion banner, each drawn with the icon as its style reference.

Usage (repo root):
    .venv/bin/python apps/tournaments/tools/art/illustrations.py [id ...] [--raw DIR] [--export-only]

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
        "App icon art: a gleaming golden trophy cup with two big curved handles and a bold five-pointed "
        "star embossed on its front, standing on a short dark navy blue base, a couple of tiny sparkles "
        "near its rim.",
        ref="apps/whos-lying/tools/art/icon.png",
    ),
    "art_trophy": Piece(
        "1:1",
        "A gleaming golden trophy cup with two curved handles and a small star on its front, on a short "
        "golden base, a few tiny sparkles near its rim.",
        size=(256, 256), ref="icon",
    ),
    "art_swords": Piece(
        "1:1",
        "Two chunky glossy cartoon swords crossed in an X, shiny silver blades, royal blue grips and "
        "golden cross-guards, a small spark where the blades cross.",
        size=(256, 256), ref="icon",
    ),
    "art_knight": Piece(
        "1:1",
        "A chunky glossy chess knight piece in royal blue with a soft highlight, standing upright, "
        "seen from the side.",
        size=(192, 192), ref="icon",
    ),
    "art_podium": Piece(
        "1:1",
        "An empty glossy winners' podium of three separate blocks side by side: the middle one tallest, "
        "the left one medium, the right one lowest; cream white tops and royal blue sides with rounded "
        "edges, the tall middle "
        "step waiting for a champion, a few golden sparkles and soft confetti above it, nothing standing "
        "on it.",
        size=(480, 480), ref="icon",
    ),
}

if __name__ == "__main__":
    sys.exit(run(APP, PIECES, __doc__))
