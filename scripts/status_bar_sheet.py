"""One sheet with the status bar of every raw store screenshot of an app, to check at a glance.

  .venv/bin/python scripts/status_bar_sheet.py <app> [out.png]

Reads apps/<app>/store/raw*/<locale>/*.png (phone and tablet) and writes the right-hand end of
each status bar, labelled, into one image (default build/status-bars-<app>.png). A clean capture
shows one Wi-Fi icon and a full battery in every tile; a second Wi-Fi icon, "3G"/"5G" or signal
bars mean the emulator's demo mode was not on (scripts/emulator.sh demo on).
"""

import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent


def tile(path: Path) -> Image.Image:
    image = Image.open(path).convert("RGB")
    width, height = image.size
    scale = width / 1080 if width < height else 1.6
    crop = image.crop((int(width - 330 * scale), 0, width, int(100 * scale))).resize((198, 60))
    out = Image.new("RGB", (198, 72), "white")
    out.paste(crop, (0, 0))
    device = "tablet" if "raw-tablet" in path.parts[-3] else "phone"
    ImageDraw.Draw(out).text((2, 60), f"{device} {path.parent.name} {path.stem}"[:32], fill="black")
    return out


def main() -> int:
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    app = sys.argv[1]
    files = sorted((ROOT / "apps" / app / "store").glob("raw*/*/*.png"))
    if not files:
        sys.exit(f"No raw screenshots under apps/{app}/store/")
    out = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT / "build" / f"status-bars-{app}.png"
    columns = 8
    rows = (len(files) + columns - 1) // columns
    sheet = Image.new("RGB", (columns * 200, rows * 74), "gray")
    for i, path in enumerate(files):
        sheet.paste(tile(path), ((i % columns) * 200, (i // columns) * 74))
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
