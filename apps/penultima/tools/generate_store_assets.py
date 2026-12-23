"""Builds the Google Play listing graphics of La penúltima from raw app screenshots.

The drawing lives in scripts/store_assets.py (shared by every app); this file only holds the
app's colours and headlines. The page is in Spanish only, so both listings frame the same
screenshots. Inputs and outputs: see that module.

Usage (repo root): .venv/bin/python apps/penultima/tools/generate_store_assets.py
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from store_assets import Style, build  # noqa: E402

# The page's colours (DESIGN.md): the bar's dark wood, cream text, the round button's orange.
TABLA, BARRA = (42, 29, 25), (26, 18, 16)
CREMA, NARANJA, CORCHO = (255, 244, 228), (255, 159, 28), (205, 185, 166)
ACCENTS = [(255, 159, 28), (193, 39, 45), (255, 179, 39), (200, 226, 74)]

LOCALES = {
    "en-US": {
        "raw": "es-ES",
        "title": "La penúltima",
        "tagline": "Bar rounds with friends · In Spanish · No accounts, no ads",
        "headlines": {
            "01-table": ("One tap:", "another round!"),
            "02-order": ("Everybody orders", "on their own phone"),
            "03-bar": ("The whole order,", "ready for the bar"),
            "04-bill": ("Who owes whom,", "to the cent"),
            "05-tables": ("No accounts.", "Just your name"),
        },
    },
    "es-ES": {
        "title": "La penúltima",
        "tagline": "Rondas de bar con amigos · Sin cuentas ni anuncios",
        "headlines": {
            "01-table": ("Un toque:", "¡otra ronda!"),
            "02-order": ("Cada uno pide", "desde su móvil"),
            "03-bar": ("La comanda entera,", "lista para la barra"),
            "04-bill": ("Quién debe a quién,", "al céntimo"),
            "05-tables": ("Sin cuentas.", "Solo tu nombre"),
        },
    },
}

STYLE = Style(
    top=TABLA,
    bottom=BARRA,
    headline=CREMA,
    highlight=NARANJA,
    tagline=CORCHO,
    accents=ACCENTS,
)


if __name__ == "__main__":
    build(ROOT, STYLE, LOCALES)
