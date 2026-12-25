"""Writes a saved game at a point of the demo, for `stage_save.sh` to put on the emulator.

    python3 engine/lillomon/tools/stage_save.py out.cfg <map> <x> <y> <level> [trainer ids beaten...] [--weak] [--money N]
        [--stamps N] [--flags a,b,…] [--party species:level,…] [--bag item:n,…]

The team is a Cangrillo of `level` with three level 8 companions, or the Cangrillo alone with
`--weak`; the opening, the rival and the tips are done. The format is the game's own settings.cfg.
`--stamps` gives the first N stamps with what their leaders hand over (the bike, the lantern, the
rod, the boat) and marks every map seen, `--flags` sets more flags, `--party` replaces the team and
`--bag` the bag: a point late in the story, to be looked at and not a game played that far.
"""

import json
import sys


STAMPS = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
# What the leaders hand over along the way, as the flags the game reads.
KEYS = ["has_bici", "has_linterna", "has_cana", "has_barca", "has_pulsera", "has_tijeras"]


def maps():
    """Every map's id, read from the game's own list."""
    import pathlib
    import re
    return re.findall(r'^\t"(\w+)": \{$', (pathlib.Path(__file__).resolve().parent.parent / "game" / "maps.gd").read_text(), re.M)


def monster(species, level):
    return {"aliento": 99, "chosen": [], "hp": 9999, "level": level, "species": species, "temperament": "madrugador", "xp": 0}


def main():
    out, place, x, y, level = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
    rest = sys.argv[6:]
    money = int(rest[rest.index("--money") + 1]) if "--money" in rest else 80
    def option(name, default=""):
        return rest[rest.index(name) + 1] if name in rest else default

    values = {option(name) for name in ("--money", "--stamps", "--flags", "--party", "--bag")}
    beaten = [r for r in rest if not r.startswith("--") and not r.isdigit() and r not in values]
    party = [monster("cangrillo", level)]
    if "--weak" not in rest:
        party += [monster(s, 8) for s in ("parlotin", "liebarro", "chispin")]
    flags = {"rival": True, "starter": "cangrillo", "rematch": True, "sanfer": True, "tip_breath": True, "tip_rest": True, "tip_arrow": True}
    flags.update({"beat_" + b: True for b in beaten})
    game = {
        "bag": {"bocata": 3, "cantimplora": 2, "pipas": 5}, "box": [], "captures": 3,
        "caught": ["cangrillo", "parlotin", "liebarro", "chispin"], "difficulty": "normal", "fast": True, "flags": flags,
        "hero": "chica", "map": place, "money": money, "party": party, "rest": ["realsitio", 20, 16],
        "seen": ["cangrillo", "parlotin", "liebarro", "chispin", "ciguin", "cardillo"], "stamps": [], "version": 6, "x": x, "y": y,
    }
    stamps = STAMPS[:int(option("--stamps", "0"))]
    if stamps:
        game["stamps"] = stamps
        flags.update({key: True for key in KEYS})
        flags.update({"seen_" + name: True for name in maps()})
    flags.update({flag: True for flag in option("--flags").split(",") if flag})
    if option("--party"):
        game["party"] = [monster(member.split(":")[0], int(member.split(":")[1])) for member in option("--party").split(",")]
        game["caught"] = sorted(set(game["caught"]) | {m["species"] for m in game["party"]})
    if option("--bag"):
        game["bag"] = {pair.split(":")[0]: int(pair.split(":")[1]) for pair in option("--bag").split(",")}
    with open(out, "w") as file:
        file.write("[player]\n\ngame_slot=0\ngame=" + json.dumps(game, indent=0) + "\n")


if __name__ == "__main__":
    main()
