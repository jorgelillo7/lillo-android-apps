"""Photos of a real place from Wikimedia Commons on one board, to draw a building from.

    .venv/bin/python scripts/commons_refs.py out.png "Biblioteca Coslada" "La Rambla, Coslada" ...

Searches Commons for each text, downloads up to `--each` (default 3) photos of each at 960 px into
`--dir` (a new folder in the temp directory by default) and lays them on one board, each under its
search text. Prints every file's page so its licence can be read. Needs Pillow. The photos are
their authors': a reference to look at, never an asset.
"""

import argparse
import json
import tempfile
import urllib.parse
import urllib.request
from pathlib import Path

from PIL import Image, ImageDraw

AGENT = {"User-Agent": "map-reference-fetch/1.0"}
CELL = (640, 480)


def fetch(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=60) as reply:
        return reply.read()


def search(text, count):
    """[(title, thumbnail url)] of the photos Commons finds for `text`."""
    query = urllib.parse.urlencode({
        "action": "query", "format": "json", "generator": "search", "gsrnamespace": 6, "gsrlimit": count,
        "gsrsearch": text + " filetype:bitmap", "prop": "imageinfo", "iiprop": "url", "iiurlwidth": 960})
    pages = json.loads(fetch("https://commons.wikimedia.org/w/api.php?" + query)).get("query", {}).get("pages", {})
    return [(p["title"], p["imageinfo"][0]["thumburl"]) for p in pages.values() if p.get("imageinfo")]


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("out")
    parser.add_argument("searches", nargs="+")
    parser.add_argument("--each", type=int, default=3)
    parser.add_argument("--dir", default="")
    args = parser.parse_args()
    folder = Path(args.dir or tempfile.mkdtemp(prefix="commons-refs-"))
    folder.mkdir(parents=True, exist_ok=True)

    board = Image.new("RGB", (CELL[0] * args.each, (CELL[1] + 30) * len(args.searches)), "white")
    draw = ImageDraw.Draw(board)
    for row, text in enumerate(args.searches):
        top = row * (CELL[1] + 30)
        draw.text((8, top + 8), text, fill="black")
        for column, (title, url) in enumerate(search(text, args.each)):
            file = folder / f"{row}_{column}.jpg"
            file.write_bytes(fetch(url))
            try:
                photo = Image.open(file).convert("RGB")
            except OSError:
                print(f"unreadable: {title}")
                continue
            photo.thumbnail(CELL)
            board.paste(photo, (column * CELL[0], top + 30))
            print(f"{text} | https://commons.wikimedia.org/wiki/{urllib.parse.quote(title.replace(' ', '_'))}")
    board.save(args.out)
    print(args.out, board.size, "photos in", folder)


if __name__ == "__main__":
    main()
