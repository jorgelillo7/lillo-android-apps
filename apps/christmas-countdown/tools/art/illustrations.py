#!/usr/bin/env python3
"""Draws the app's illustrations with Gemini in the shared glossy-cartoon style (scripts/art_lib.py):
the launcher icon's art (a red Christmas bauble with a clock face) and the pictures on the countdown,
the sleeps count and the advent calendar, each drawn with the icon as its style reference.

Usage (repo root):
    .venv/bin/python apps/christmas-countdown/tools/art/illustrations.py [id ...] [--raw DIR] [--export-only]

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
        "App icon art: a glossy red Christmas bauble ornament with a shiny gold cap and loop on top, its "
        "front a round cream clock face with two gold hands and small gold dots instead of numbers, a "
        "sprig of green holly with red berries tucked at the cap.",
        ref="apps/whos-lying/tools/art/icon.png",
    ),
    "art_tree": Piece(
        "1:1",
        "A cute plump Christmas tree with a shining golden star on top, round red and gold baubles, a "
        "few soft snow touches on its branches, and three wrapped gifts at its foot (red with a gold bow, "
        "cream with a red ribbon, green with a gold ribbon).",
        size=(480, 480), ref="icon", key="magenta",
    ),
    "art_sleeps": Piece(
        "1:1",
        "A cute smiling crescent moon fast asleep, eyes closed, wearing a red and white Santa nightcap, "
        "resting on a small soft cloud, with three little golden stars around it.",
        size=(400, 400), ref="icon",
    ),
    "art_advent": Piece(
        "1:1",
        "A small glossy wrapped gift box, red with a shiny gold ribbon and a big gold bow, its lid "
        "lifted a little with a warm golden glow and a few sparkles coming out.",
        size=(192, 192), ref="icon",
    ),
}

if __name__ == "__main__":
    sys.exit(run(APP, PIECES, __doc__))
