"""A street map with named places marked on it, to lay a game's maps out as the real town is.

    .venv/bin/python scripts/place_map.py out.png "Humedal=Parque del Humedal, Coslada" "Town hall=Ayuntamiento de Coslada" ...

Each argument is `label=search text`. The places are looked up in OpenStreetMap (Nominatim, one
request a second), the map tiles round them are fetched and joined, and each place is drawn as a
numbered dot. Prints every place's coordinates and its position in the picture, and names those
not found. `--zoom` (default 15) sets the detail; `--cache DIR` keeps the tiles between runs.
Needs Pillow. The map is © OpenStreetMap contributors: a working reference, not for publishing.
"""

import argparse
import json
import math
import tempfile
import time
import urllib.parse
import urllib.request
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

AGENT = {"User-Agent": "map-reference-fetch/1.0"}
FONT = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"


def fetch(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=30) as reply:
        return reply.read()


def find(text):
    """(lat, lon, name) of the first match for `text`, or None."""
    query = urllib.parse.urlencode({"q": text, "format": "json", "limit": 1})
    found = json.loads(fetch("https://nominatim.openstreetmap.org/search?" + query))
    time.sleep(1.1)
    return (float(found[0]["lat"]), float(found[0]["lon"]), found[0]["display_name"]) if found else None


def tile_xy(lat, lon, zoom):
    n = 2 ** zoom
    return (lon + 180) / 360 * n, (1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * n


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("out")
    parser.add_argument("places", nargs="+", metavar="label=search text")
    parser.add_argument("--zoom", type=int, default=15)
    parser.add_argument("--cache", default=str(Path(tempfile.gettempdir()) / "place-map-tiles"))
    args = parser.parse_args()
    cache = Path(args.cache)
    cache.mkdir(parents=True, exist_ok=True)

    spots = []
    for place in args.places:
        label, _, text = place.partition("=")
        hit = find(text or label)
        if hit is None:
            print(f"not found: {label}")
            continue
        spots.append((label, hit, tile_xy(hit[0], hit[1], args.zoom)))
    if not spots:
        raise SystemExit("no place was found")

    x0 = int(min(s[2][0] for s in spots)) - 1
    y0 = int(min(s[2][1] for s in spots)) - 1
    x1 = int(max(s[2][0] for s in spots)) + 1
    y1 = int(max(s[2][1] for s in spots)) + 1
    sheet = Image.new("RGB", ((x1 - x0 + 1) * 256, (y1 - y0 + 1) * 256))
    for tx in range(x0, x1 + 1):
        for ty in range(y0, y1 + 1):
            file = cache / f"{args.zoom}_{tx}_{ty}.png"
            if not file.exists():
                file.write_bytes(fetch(f"https://tile.openstreetmap.org/{args.zoom}/{tx}/{ty}.png"))
                time.sleep(0.3)
            sheet.paste(Image.open(file).convert("RGB"), ((tx - x0) * 256, (ty - y0) * 256))
    sheet = sheet.resize((sheet.width * 2, sheet.height * 2), Image.LANCZOS)
    draw = ImageDraw.Draw(sheet)
    font = ImageFont.truetype(FONT, 30) if Path(FONT).exists() else ImageFont.load_default()
    for number, (label, (lat, lon, name), (x, y)) in enumerate(spots, 1):
        px, py = (x - x0) * 512, (y - y0) * 512
        draw.ellipse((px - 14, py - 14, px + 14, py + 14), fill=(220, 40, 40), outline="white", width=4)
        text = f"{number} {label}"
        box = draw.textbbox((px + 20, py - 18), text, font=font)
        draw.rectangle((box[0] - 5, box[1] - 4, box[2] + 5, box[3] + 4), fill="white")
        draw.text((px + 20, py - 18), text, fill=(20, 20, 60), font=font)
        print(f"{number:2} {label}: {lat:.5f}, {lon:.5f}  at ({px:.0f}, {py:.0f})  {name[:70]}")
    sheet.save(args.out)
    print(args.out, sheet.size)


if __name__ == "__main__":
    main()
