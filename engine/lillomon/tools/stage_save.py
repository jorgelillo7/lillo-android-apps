"""Writes a saved game at a point of the demo, for `stage_save.sh` to put on the emulator.

    python3 engine/lillomon/tools/stage_save.py out.cfg <map> <x> <y> <level> [trainer ids beaten...] [--weak] [--money N]

The team is a Cangrillo of `level` with three level 8 companions, or the Cangrillo alone with
`--weak`; the opening, the rival and the tips are done. The format is the game's own settings.cfg.
"""

import json
import sys


def monster(species, level):
    return {"aliento": 99, "chosen": [], "hp": 9999, "level": level, "species": species, "temperament": "madrugador", "xp": 0}


def main():
    out, place, x, y, level = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
    rest = sys.argv[6:]
    money = int(rest[rest.index("--money") + 1]) if "--money" in rest else 80
    beaten = [r for r in rest if not r.startswith("--") and not r.isdigit()]
    party = [monster("cangrillo", level)]
    if "--weak" not in rest:
        party += [monster(s, 8) for s in ("parlotin", "liebarro", "chispin")]
    flags = {"rival": True, "starter": "cangrillo", "rematch": True, "sanfer": True, "tip_breath": True, "tip_rest": True, "tip_arrow": True}
    flags.update({"beat_" + b: True for b in beaten})
    game = {
        "bag": {"bocata": 3, "cantimplora": 2, "pipas": 5}, "box": [], "captures": 3,
        "caught": ["cangrillo", "parlotin", "liebarro", "chispin"], "difficulty": "normal", "fast": True, "flags": flags,
        "hero": "chica", "map": place, "money": money, "party": party, "rest": ["realsitio", 20, 16],
        "seen": ["cangrillo", "parlotin", "liebarro", "chispin", "ciguin", "cardillo"], "stamps": [], "version": 5, "x": x, "y": y,
    }
    with open(out, "w") as file:
        file.write("[player]\n\ngame_slot=0\ngame=" + json.dumps(game, indent=0) + "\n")


if __name__ == "__main__":
    main()
