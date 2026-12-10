"""Several screenshots of an engine game on one board, upright, sideways or both.

    .venv/bin/python scripts/engine_board.py engine/lillomon out.png --common="--lang=es --fresh=1" \\
        --shot="--at=casco,9,17" --shot="--at=valleaguado,6,9"

Each `--shot` is one picture: the options the game takes after `--`, with `--common` added to
every one (written with `=`, since the values start with dashes). Runs `scripts/engine-shot.sh` for each, one at a time (the Mac fits one Godot),
phone size upright (`--store`) and, with `--both`, sideways too (`--landscape` for sideways only).
A shot that fails is named and left blank. `--seconds` (default 3) is how long each runs. Needs Pillow.
"""

import argparse
import shlex
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
HIGH = 1000


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("game")
    parser.add_argument("out")
    parser.add_argument("--shot", dest="shots", action="append", required=True)
    parser.add_argument("--common", default="")
    parser.add_argument("--seconds", default="3")
    ways = parser.add_mutually_exclusive_group()
    ways.add_argument("--both", action="store_true")
    ways.add_argument("--landscape", action="store_true")
    args = parser.parse_args()
    flags = ["--store", "--landscape"] if args.both else ["--landscape"] if args.landscape else ["--store"]

    work = Path(tempfile.mkdtemp(prefix="engine-board-"))
    rows = []
    for flag in flags:
        row = []
        for number, shot in enumerate(args.shots):
            file = work / f"{flag.strip('-')}_{number}.png"
            run = subprocess.run(
                [str(ROOT / "scripts" / "engine-shot.sh"), flag, args.game, str(file), args.seconds, "--",
                 *shlex.split(args.common), *shlex.split(shot)],
                cwd=ROOT, capture_output=True, text=True, timeout=180)
            if run.returncode or not file.exists():
                print(f"failed: {flag} {shot}\n{run.stderr[-400:]}")
                row.append(None)
                continue
            picture = Image.open(file).convert("RGB")
            row.append(picture.resize((round(picture.width * HIGH / picture.height), HIGH)))
        rows.append(row)

    board = Image.new("RGB", (max(sum(p.width if p else HIGH // 2 for p in row) for row in rows), HIGH * len(rows)), "white")
    for y, row in enumerate(rows):
        x = 0
        for picture in row:
            if picture:
                board.paste(picture, (x, y * HIGH))
            x += picture.width if picture else HIGH // 2
    board.save(args.out)
    print(args.out, board.size)


if __name__ == "__main__":
    main()
