"""Builds the Google Play listing graphics of Who's lying? from raw app screenshots.

The drawing lives in scripts/store_assets.py (shared by every app); this file only holds the
app's colours and headlines. Inputs and outputs: see that module.

Usage (repo root): .venv/bin/python apps/whos-lying/tools/generate_store_assets.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from store_assets import Style, build  # noqa: E402

# The app's "Sunset" palette: the warm brand gradient, gold and cream.
SUNSET_TOP, SUNSET = (226, 88, 34), (163, 18, 44)
GOLD, SNOW = (255, 214, 102), (255, 246, 238)
ACCENTS = [(255, 154, 77), (255, 201, 77), (255, 77, 148), (11, 16, 48)]

LOCALES = {
    "en-US": {
        "title": "Who's lying? Impostor game",
        "tagline": "3 modes · Drawing · 21 packs · No ads",
        "headlines": {
            "01-reveal": ("Everyone gets the word…", "except the impostor"),
            "02-modes": ("3 modes:", "Original, Mysterious, Chaos"),
            "03-vote": ("Vote out", "who's lying"),
            "04-result": ("Caught them…", "or got fooled?"),
            "05-drawing": ("Drawing mode:", "no talking allowed"),
            "06-podium": ("Play a match,", "crown the best liar"),
            "07-packs": ("21 packs, 600+ words", "all free"),
            "08-home": ("New to it?", "Try a sample round"),
        },
    },
    "es-ES": {
        "title": "¿Quién miente? Impostor",
        "tagline": "3 modos · Dibujo · 21 paquetes · Sin anuncios",
        "headlines": {
            "01-reveal": ("Todos tienen la palabra…", "menos el impostor"),
            "02-modes": ("3 modos:", "Original, Misterioso, Caos"),
            "03-vote": ("Votad a quién", "creéis que miente"),
            "04-result": ("¿Pilláis al impostor…", "u os la cuela?"),
            "05-drawing": ("Modo dibujo:", "prohibido hablar"),
            "06-podium": ("Jugad una partida", "y coronad al mejor mentiroso"),
            "07-packs": ("21 paquetes, +600 palabras", "todos gratis"),
            "08-home": ("¿Primera vez?", "Prueba una ronda de ejemplo"),
        },
    },
}

STYLE = Style(
    top=SUNSET_TOP,
    bottom=SUNSET,
    headline=SNOW,
    highlight=GOLD,
    tagline=(255, 226, 200),
    accents=ACCENTS,
)


if __name__ == "__main__":
    build(ROOT, STYLE, LOCALES)
