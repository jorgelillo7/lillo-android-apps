"""Builds Lillomon's Google Play listing graphics from its raw store screenshots.

The drawing lives in scripts/store_assets.py (shared with the apps); this file only holds the
game's colours and headlines. Raw screenshots: tools/capture_store_screenshots.sh; the icon:
tools/generate_icon.py. Output goes to play/src/main/play/listings/.

Usage (repo root): .venv/bin/python engine/lillomon/tools/generate_store_assets.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from store_assets import Style, build  # noqa: E402

# The cloth behind the game's sheets, its paper and its marks (game/palette.gd).
CLOTH_DEEP, CLOTH = (31, 111, 102), (47, 143, 132)
PAPER, XP, ACCENT, SKY = (248, 246, 234), (240, 192, 64), (226, 85, 58), (191, 227, 245)

LOCALES = {
    "es-ES": {
        "title": "Lillomon",
        "tagline": "Beta · Criaturas del Corredor del Henares · Sin anuncios",
        "headlines": {
            "01-title": ("Una aventura de criaturas", "por el Corredor del Henares"),
            "02-starters": ("Elige a tu compañero:", "agua, roca o rayo"),
            "03-map": ("Recorre Coslada", "y San Fernando"),
            "04-fight": ("Combates por turnos", "contra otros entrenadores"),
            "05-wild": ("Atrapa lillomon", "en la hierba alta"),
            "06-bestiary": ("Completa", "tu bestiario"),
            "07-park": ("Monumentos de media Europa", "sin salir de Torrejón"),
            "08-alcala": ("Nueve pueblos,", "nueve sellos"),
        },
    },
    "en-US": {
        "title": "Lillomon",
        "tagline": "Beta · Creatures of the Henares Corridor · No ads",
        "headlines": {
            "01-title": ("A creature adventure", "along the Henares Corridor"),
            "02-starters": ("Choose your partner:", "water, rock or lightning"),
            "03-map": ("Walk through Coslada", "and San Fernando"),
            "04-fight": ("Turn-based fights", "against other trainers"),
            "05-wild": ("Catch lillomon", "in the tall grass"),
            "06-bestiary": ("Fill in", "your bestiary"),
            "07-park": ("Half of Europe's monuments", "without leaving Torrejón"),
            "08-alcala": ("Nine towns,", "nine stamps"),
        },
    },
}

STYLE = Style(
    top=CLOTH_DEEP,
    bottom=CLOTH,
    headline=PAPER,
    highlight=XP,
    tagline=(226, 244, 240),
    accents=[XP, ACCENT, SKY, PAPER],
)

if __name__ == "__main__":
    build(ROOT, STYLE, LOCALES, ROOT / "play" / "src" / "main" / "play" / "listings")
