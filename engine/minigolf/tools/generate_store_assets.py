"""Builds Putt Dash's Google Play listing graphics from its raw store screenshots.

The drawing lives in scripts/store_assets.py (shared with the apps); this file only holds the
game's colours and headlines. Raw screenshots: tools/capture_store_screenshots.sh. Output goes to
play/src/main/play/listings/.

Usage (repo root): .venv/bin/python engine/minigolf/tools/generate_store_assets.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from store_assets import Style, build  # noqa: E402

# The day look (game/palette.gd).
SKY_TOP, SKY = (60, 170, 225), (143, 211, 244)
CREAM, GOLD, CORAL, TEAL = (255, 253, 247), (255, 200, 61), (255, 111, 89), (34, 184, 167)

LOCALES = {
    "es-ES": {
        "title": "¿Hoyo en uno?",
        "tagline": "Minigolf contrarreloj con tu grupo · Sin anuncios",
        "headlines": {
            "01-aim": ("Tira hacia atrás", "y suelta"),
            "02-ghosts": ("Tus amigos juegan contigo", "como fantasmas"),
            "03-table": ("La ronda del día:", "¿quién llega antes al hoyo?"),
            "04-lighthouse": ("18 hoyos", "sobre islas flotantes"),
            "05-party": ("Por turnos:", "de 2 a 4 en un móvil"),
            "06-night": ("Molinos, faros", "y rondas de noche"),
            "07-map": ("Bronce, plata y oro", "en cada hoyo"),
            "08-result": ("Envía tu tiempo", "al grupo"),
        },
    },
    "en-US": {
        "title": "Putt Dash",
        "tagline": "Minigolf against the clock with your group · No ads",
        "headlines": {
            "01-aim": ("Pull back", "and let go"),
            "02-ghosts": ("Your friends play along", "as ghosts"),
            "03-table": ("Today's round:", "who holes it first?"),
            "04-lighthouse": ("18 holes", "on floating islands"),
            "05-party": ("Pass and play:", "2 to 4 on one phone"),
            "06-night": ("Windmills, lighthouses", "and night rounds"),
            "07-map": ("Bronze, silver and gold", "on every hole"),
            "08-result": ("Send your time", "to the group"),
        },
    },
}

STYLE = Style(
    top=SKY_TOP,
    bottom=SKY,
    headline=CREAM,
    highlight=GOLD,
    tagline=(240, 250, 255),
    accents=[GOLD, CORAL, TEAL, CREAM],
)

if __name__ == "__main__":
    build(ROOT, STYLE, LOCALES, ROOT / "play" / "src" / "main" / "play" / "listings")
