#!/usr/bin/env python3
"""Draws the app's illustrations with Gemini in the shared glossy-cartoon style (scripts/art_lib.py):
the launcher icon's art (a prize wheel) and the pictures on the home's last-decision card, each drawn
with the icon as its style reference.

Usage (repo root):
    .venv/bin/python apps/decision-wheel/tools/art/illustrations.py [id ...] [--raw DIR] [--export-only]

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
        "App icon art: a chunky glossy prize wheel seen from the front, six equal segments in coral red, "
        "orange, sunny yellow, teal, cornflower blue and lilac, a thick shiny golden rim studded with small "
        "glowing light bulbs, a shiny cream hub in the middle and a bold cream and gold arrow pointer at the "
        "top pointing down into the wheel.",
        ref="apps/whos-lying/tools/art/icon.png",
    ),
    "art_decided": Piece(
        "1:1",
        "A glossy dartboard target in raspberry red and cream rings with a shiny golden dart stuck right "
        "in the bullseye, a few small golden sparkles around the hit.",
        size=(192, 192), ref="icon",
    ),
    "art_first_spin": Piece(
        "1:1",
        "Two chunky glossy dice tumbling in mid-air, one raspberry red and one sunny yellow, with white "
        "rounded pips laid out like real dice: each face shows one to six pips in the standard pattern "
        "(the red die's front face five, the yellow die's front face three), no face with more than six. "
        "A few small motion sparkles around them.",
        size=(192, 192), ref="icon",
    ),
}

if __name__ == "__main__":
    sys.exit(run(APP, PIECES, __doc__))
