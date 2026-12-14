#!/usr/bin/env python3
"""Check game names against Pokémon move names and Golden Sun ability names.

Usage:
  scripts/check_names.py NAME [NAME ...]
  scripts/check_names.py --from-gd engine/lillomon/game/techniques.gd

Every name is compared, ignoring case, accents, spaces and hyphens, with:
- PokeAPI's move names in Spanish (Spain and Latin America) and English, downloaded
  once from the PokeAPI repository into ~/.cache/lillo/move_names.csv;
- scripts/data/golden_sun_names.txt (Psynergy, Djinn, summons and abilities in
  English and Spanish, from the Golden Sun Universe wiki).

`--from-gd` reads every "es"/"en" string (or list of strings) in a GDScript file.
Prints one line per hit and exits 1 when there is any.
"""

import argparse
import csv
import re
import sys
import unicodedata
import urllib.request
from pathlib import Path

MOVES_URL = "https://raw.githubusercontent.com/PokeAPI/pokeapi/master/data/v2/csv/move_names.csv"
MOVES_CACHE = Path.home() / ".cache" / "lillo" / "move_names.csv"
GOLDEN_SUN = Path(__file__).resolve().parent / "data" / "golden_sun_names.txt"
LANGUAGES = {"7": "es", "14": "es-419", "9": "en"}


def norm(name: str) -> str:
    decomposed = unicodedata.normalize("NFD", name.lower())
    bare = "".join(c for c in decomposed if unicodedata.category(c) != "Mn")
    return re.sub(r"[\s\-'’.·!?¡¿]+", "", bare)


def pokemon_moves() -> dict:
    if not MOVES_CACHE.exists():
        MOVES_CACHE.parent.mkdir(parents=True, exist_ok=True)
        urllib.request.urlretrieve(MOVES_URL, MOVES_CACHE)
    found = {}
    with MOVES_CACHE.open(encoding="utf-8") as moves:
        for row in csv.DictReader(moves):
            language = LANGUAGES.get(row["local_language_id"])
            if language:
                found.setdefault(norm(row["name"]), []).append(f"Pokémon {language}: {row['name']}")
    return found


def golden_sun() -> dict:
    found = {}
    for line in GOLDEN_SUN.read_text(encoding="utf-8").splitlines():
        if line.strip() and not line.startswith("#"):
            found.setdefault(norm(line), []).append(f"Golden Sun: {line.strip()}")
    return found


def names_in_gd(path: Path) -> list:
    text = path.read_text(encoding="utf-8")
    names = []
    for value in re.findall(r'"(?:es|en)":\s*(\[[^\]]*\]|"[^"]*")', text):
        names += re.findall(r'"([^"]+)"', value)
    return sorted(set(names))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("names", nargs="*")
    parser.add_argument("--from-gd", type=Path, help="read every es/en name from a GDScript file")
    args = parser.parse_args()
    names = list(args.names) + (names_in_gd(args.from_gd) if args.from_gd else [])
    if not names:
        parser.error("give names or --from-gd")
    taken = pokemon_moves()
    for key, where in golden_sun().items():
        taken.setdefault(key, []).extend(where)
    hits = 0
    for name in names:
        for where in taken.get(norm(name), []):
            print(f"{name}: {where}")
            hits += 1
    print(f"{len(names)} names checked, {hits} hits")
    return 1 if hits else 0


if __name__ == "__main__":
    sys.exit(main())
