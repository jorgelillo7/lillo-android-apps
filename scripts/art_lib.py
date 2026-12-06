"""Shared driver of an app's tools/art/illustrations.py: draws its pieces with Gemini
(scripts/gemini_image.py) in one style, trims each to its subject and writes the app's copy.

An app lists its pieces (`Piece`) and calls `run(app_dir, pieces)`, optionally with a style of its own
in place of `STYLE`. A piece is drawn on a flat chroma
background that is keyed out (`key="magenta"` for green subjects), with an optional style reference
(a repo-relative path or another piece's id, drawn first). Its prompt is kept in
tools/art/prompts/<id>.prompt.txt so it can be redrawn alike; raw images go to --raw.

Outputs: a piece with `size` becomes app/src/main/res/drawable-nodpi/<id>.webp (lossy with alpha,
quality 88); a piece without one stays a PNG in tools/art/<id>.png (icon art, for generate_icon.py).
Billed per image.
"""

from __future__ import annotations

import argparse
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]

STYLE = (
    "Polished glossy 3D cartoon illustration in the style of top casual mobile game art: chunky "
    "rounded shapes, bold saturated colours, smooth soft shading, a crisp glossy highlight, warm "
    "studio lighting, a clean silhouette readable at a small size. Made-up subjects only; no logos, "
    "no brands, no letters, no numbers, no text anywhere. Exactly one subject unless told otherwise, "
    "centered, filling the frame with a small margin all round, nothing cut off. No frame, no circle, "
    "no badge or rounded square behind it, no background scenery."
)
SAME_STYLE = (
    " Match the rendering style, lighting, proportions and finish of the reference image exactly, "
    "but draw the new subject described."
)


@dataclass(frozen=True)
class Piece:
    aspect: str
    description: str
    size: tuple[int, int] | None = None   # None: icon art kept as PNG in tools/art/
    ref: str | None = None                # repo-relative image path or another piece's id
    key: str = "green"
    same_style: str | None = None         # what follows the prompt with a reference; default SAME_STYLE


def _target(app: Path, piece_id: str, piece: Piece) -> Path:
    if piece.size is None:
        return app / "tools/art" / f"{piece_id}.png"
    return app / "app/src/main/res/drawable-nodpi" / f"{piece_id}.webp"


def _draw(app: Path, pieces: dict[str, Piece], piece_id: str, raw: Path, style: str = STYLE) -> None:
    piece = pieces[piece_id]
    prompt = style + " " + piece.description
    command = [sys.executable, str(ROOT / "scripts/gemini_image.py"), str(raw / f"{piece_id}.png"), prompt,
               "--transparent", "--key", piece.key, "--aspect", piece.aspect]
    if piece.ref:
        ref = raw / f"{piece.ref}.png" if piece.ref in pieces else ROOT / piece.ref
        command[3] = prompt + (piece.same_style or SAME_STYLE)
        command += ["--ref", str(ref)]
    subprocess.run(command, check=True, stdout=subprocess.DEVNULL)
    prompts = app / "tools/art/prompts"
    prompts.mkdir(parents=True, exist_ok=True)
    text = (raw / f"{piece_id}.prompt.txt").read_text().replace(str(raw) + "/", "<raw>/").replace(str(ROOT) + "/", "")
    (prompts / f"{piece_id}.prompt.txt").write_text(text)
    _export(app, pieces, piece_id, raw)


def _export(app: Path, pieces: dict[str, Piece], piece_id: str, raw: Path) -> None:
    piece = pieces[piece_id]
    image = Image.open(raw / f"{piece_id}.png").convert("RGBA")
    corners = [image.getpixel((x, y))[3] for x in (0, image.width - 1) for y in (0, image.height - 1)]
    if max(corners) > 0:
        print(f"WARNING {piece_id}: the background was not keyed out; redraw it", flush=True)
    box = image.getchannel("A").point(lambda a: 255 if a > 24 else 0).getbbox()
    if box:
        image = image.crop(box)
    out = _target(app, piece_id, piece)
    out.parent.mkdir(parents=True, exist_ok=True)
    if piece.size is None:
        image.thumbnail((1024, 1024), Image.Resampling.LANCZOS)
        image.save(out, optimize=True)
    else:
        image.thumbnail(piece.size, Image.Resampling.LANCZOS)
        image.save(out, "WEBP", quality=88, method=6)
    print(f"{piece_id}: {image.size}", flush=True)


def run(app: Path, pieces: dict[str, Piece], doc: str | None = None, style: str = STYLE) -> int:
    """Command line: [id ...] [--raw DIR] [--jobs N] [--export-only]. Without ids it draws every
    piece whose output is missing; with ids it redraws those."""
    parser = argparse.ArgumentParser(description=doc, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("ids", nargs="*")
    parser.add_argument("--raw", type=Path, default=Path(tempfile.gettempdir()) / f"{app.name}-art")
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--export-only", action="store_true", help="re-export from the raw images, no drawing")
    args = parser.parse_args()
    args.raw.mkdir(parents=True, exist_ok=True)
    unknown = [piece for piece in args.ids if piece not in pieces]
    if unknown:
        raise SystemExit(f"Unknown pieces: {', '.join(unknown)}")
    todo = args.ids or [p for p in pieces if not _target(app, p, pieces[p]).exists()]
    if args.export_only:
        for piece_id in todo:
            _export(app, pieces, piece_id, args.raw)
        return 0
    # Pieces that serve as another's reference are drawn first (or taken from their committed copy).
    anchors = {pieces[p].ref for p in todo if pieces[p].ref in pieces}
    for anchor in anchors:
        if anchor in todo:
            _draw(app, pieces, anchor, args.raw, style)
        elif not (args.raw / f"{anchor}.png").exists():
            Image.open(_target(app, anchor, pieces[anchor])).save(args.raw / f"{anchor}.png")
    rest = [p for p in todo if p not in anchors]
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        for future in [pool.submit(_draw, app, pieces, p, args.raw, style) for p in rest]:
            future.result()
    return 0
