"""Generates Putt Dash's icons: a grassy islet with the ball dropping into the cup beside the flag,
on the day look's sky with soft rays.

The subject is the Gemini-drawn store/icon-art.png (tools/art/illustrations.py icon-art);
scripts/icon_lib.py's write_engine_icon lays it out. Outputs (engine/minigolf/):
  assets/icons/main_192.png                       legacy launcher icon (Godot's main_192x192)
  assets/icons/adaptive_{foreground,background,monochrome}_432.png   adaptive icon layers
  store/play-icon-512.png                  Play Store icon

Usage (repo root): .venv/bin/python engine/minigolf/tools/generate_icon.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from icon_lib import write_engine_icon  # noqa: E402

# Colours from game/palette.gd ("day").
BG_TOP, BG_BOTTOM = "#5FC4EE", "#BDE8F8"
RAYS = (255, 255, 255, 60)
ART = ROOT / "store/icon-art.png"
# Where the subject sits in the 108-unit adaptive viewport: its box's centre and largest side. The
# adaptive mask may cut to a circle of radius 33 round the centre; the subject's body stays inside.
CENTRE = (54.0, 56.0)
SIDE = 66.0
# Monochrome: what is darker than this (outlines, eyes) is cut out, so the figure keeps its lines.
MONO_CUT = 0.3


if __name__ == "__main__":
    write_engine_icon(ROOT, ART, BG_TOP, BG_BOTTOM, RAYS, CENTRE, SIDE, MONO_CUT)
