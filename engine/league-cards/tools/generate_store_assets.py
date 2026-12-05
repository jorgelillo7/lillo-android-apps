"""Builds El Gran Llorón's Google Play listing graphics from its raw store screenshots.

The drawing lives in scripts/store_assets.py (shared with the apps); this file only holds the
game's colours and headlines. Raw screenshots: tools/capture_store_screenshots.sh. Output goes to
play/src/main/play/listings/, where the game's Gradle Play Publisher module reads it.

Usage (repo root): .venv/bin/python engine/league-cards/tools/generate_store_assets.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from store_assets import Style, build  # noqa: E402

# The pitch at night (game/palette.gd), gold, the deck's tear blue and the reporter's lilac.
PITCH_TOP, PITCH = (47, 125, 60), (27, 22, 48)
CREAM, GOLD, TEAR, LILAC = (244, 241, 234), (255, 200, 61), (83, 189, 235), (167, 145, 245)

LOCALES = {
    "es-ES": {
        "title": "¿Quién llora esta jornada?",
        "tagline": "El Gran Llorón · Penaltis con cartas · Sin anuncios",
        "headlines": {
            "01-shoot": ("Apunta, tira y para", "penaltis de verdad"),
            "02-pick": ("Un sobre antes de cada partido", "quédate una carta"),
            "03-bracket": ("Cuartos, semifinal y final", "un cuadro nuevo cada torneo"),
            "04-curtain": ("2 jugadores, un móvil", "pásalo y que no mire"),
            "05-home": ("Tu liga, a penaltis", "elige tu mánager"),
            "06-who": ("Cada mánager, su manía", "y su carta leyenda"),
        },
    },
    "en-US": {
        "title": "¿Quién llora esta jornada?",
        "tagline": "El Gran Llorón · Penalties with cards · No ads",
        "headlines": {
            "01-shoot": ("Aim, shoot and save", "a real shootout"),
            "02-pick": ("A pack before every match", "keep one card"),
            "03-bracket": ("Quarters, semi and final", "a new bracket every cup"),
            "04-curtain": ("2 players, one phone", "pass it, no peeking"),
            "05-home": ("Your league, on penalties", "pick your manager"),
            "06-who": ("Every manager, a habit", "and a legend card"),
        },
    },
}

STYLE = Style(
    top=PITCH_TOP,
    bottom=PITCH,
    headline=CREAM,
    highlight=GOLD,
    tagline=(220, 214, 240),
    accents=[GOLD, TEAR, LILAC, CREAM],
)


if __name__ == "__main__":
    # Different shots for 7" and 10" tablets: Play's web page shows both sets in one carousel.
    build(ROOT, STYLE, LOCALES, ROOT / "play" / "src" / "main" / "play" / "listings")
