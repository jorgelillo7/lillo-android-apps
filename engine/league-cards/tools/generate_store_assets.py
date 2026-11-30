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
        "tagline": "El Gran Llorón · Tu liga, en un torneo · Sin anuncios",
        "headlines": {
            "01-shop": ("Cartas, parejas y promesas", "ficha, fusiona y clausula"),
            "02-clash": ("Choque en el campo", "defensa › delantero › extremo"),
            "03-draw": ("Repesca y final del llanto:", "el que más pierde, llora"),
            "04-who": ("Tu liga, con su cara", "cada mánager con su poder"),
            "05-home": ("De Tercera a Champions", "la dificultad se adapta sola"),
            "06-clash": ("Cada equipo, sus colores", "y cada mánager, su poder"),
        },
    },
    "en-US": {
        "title": "¿Quién llora esta jornada?",
        "tagline": "El Gran Llorón · Your league, one tournament · No ads",
        "headlines": {
            "01-shop": ("Cards, pairs and prospects", "sign, fuse and buy out"),
            "02-clash": ("Clash on the pitch", "defender › forward › winger"),
            "03-draw": ("A repechage and a crying final:", "whoever loses most, weeps"),
            "04-who": ("Your league, with faces", "each manager with a power"),
            "05-home": ("From Tercera to Champions", "it gets harder as you win"),
            "06-clash": ("Every team in its colours", "every manager with a power"),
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
