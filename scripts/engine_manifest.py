#!/usr/bin/env python3
"""Declares, in a game's Android build template, the changes of device its activity takes itself.

Usage: scripts/engine_manifest.py <AndroidManifest.xml>   (engine-export.sh runs it on android/build/)

Android recreates an activity on a change it does not declare, and Godot cannot start again inside a
living process, so the game in play is lost. Godot's template leaves out the ones below: folding a
phone whose screens differ in colour gamut or HDR is a colorMode change, a text size a fontScale one.
"""
import re
import sys
from pathlib import Path

NEEDED = ("colorMode", "fontScale", "fontWeightAdjustment", "touchscreen", "mcc", "mnc")
CONFIG_CHANGES = re.compile(r'android:configChanges="([^"]*)"')


def declare(manifest: str) -> str:
    """The manifest with every needed change declared; the ones already there stay."""
    found = CONFIG_CHANGES.findall(manifest)
    if len(found) != 1:
        sys.exit(f"engine_manifest: {len(found)} activities with android:configChanges, expected Godot's one")
    declared = found[0].split("|")
    declared += [change for change in NEEDED if change not in declared]
    return CONFIG_CHANGES.sub(f'android:configChanges="{"|".join(declared)}"', manifest)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    path = Path(sys.argv[1])
    path.write_text(declare(path.read_text()))
