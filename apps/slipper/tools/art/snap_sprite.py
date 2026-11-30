"""Snaps a transparent pixel-art draft (from scripts/gemini_image.py) to a clean game sprite.

Usage:
    .venv/bin/python apps/slipper/tools/art/snap_sprite.py DRAFT.png OUT.png --height 44
        [--merge 28] [--snap 40] [--no-outline] [--flip] [--min-island 3] [--preview-scale 8]

Writes OUT.png at 1x (one pixel per sprite pixel, transparent background) and OUT.8x.png, a
preview scaled with nearest neighbour on a light checker. Steps:

1. crop to the opaque figure;
2. split it into square cells, so the figure is --height cells tall or each cell is --scale draft
   pixels (--frame N first takes the Nth frame of a sheet, split on empty columns); each cell takes the most
   common colour of its centre (or its dark line colour when at least --dark-share percent of
   the centre is line work) and is opaque when most of its centre is;
3. merge colours closer than --merge (RGB distance), then move every colour within --snap (RGB distance) of a colour
   in app/src/main/assets/sprites.txt onto that colour, so skins and shared tones keep exact keys;
4. clean: drop opaque islands smaller than --min-island, fill one-pixel holes, replace a light pixel
   that matches none of its eight neighbours with their most common colour;
5. outline: every opaque pixel touching transparency becomes the outline colour (K), so the
   outline is continuous and one pixel wide.
"""

from __future__ import annotations

import argparse
import sys
from collections import Counter
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from sprites import load_palette  # noqa: E402

SPRITES_TXT = HERE.parents[1] / "app/src/main/assets/sprites.txt"
OUTLINE = (0x2B, 0x1D, 0x1D)
DARK = 200  # r + g + b below this counts as line work


def crop_to_figure(im: Image.Image, alpha_min: int = 128) -> Image.Image:
    mask = im.getchannel("A").point(lambda a: 255 if a >= alpha_min else 0)
    return im.crop(mask.getbbox())


def split_frames(im: Image.Image, gap: int = 16) -> list[Image.Image]:
    """A sheet's frames, left to right, split on empty columns at least [gap] wide; a sliver
    narrower than a third of the widest frame joins its left neighbour (a flying croqueta)."""
    alpha = im.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    cols = [alpha.crop((x, 0, x + 1, im.height)).getbbox() is not None for x in range(im.width)]
    spans, start, empty = [], None, 0
    for x, filled in enumerate(cols + [False] * gap):
        if filled:
            if start is None:
                start = x
            empty = 0
        elif start is not None:
            empty += 1
            if empty >= gap:
                spans.append([start, x - empty + 1])
                start, empty = None, 0
    widest = max(b - a for a, b in spans)
    merged = []
    for a, b in spans:
        if merged and b - a < widest / 3:
            merged[-1][1] = b
        else:
            merged.append([a, b])
    return [im.crop((a, 0, b, im.height)) for a, b in merged]


def sample_cells(im: Image.Image, cell: float, dark_share: int) -> list[list[tuple | None]]:
    """One colour (or None for transparent) per cell, from the central half of each cell."""
    height = max(1, round(im.height / cell))
    width = max(1, round(im.width / cell))
    px = im.load()
    grid = []
    for gy in range(height):
        row = []
        for gx in range(width):
            x0, x1 = int((gx + 0.25) * cell), max(int((gx + 0.75) * cell), int((gx + 0.25) * cell) + 1)
            y0, y1 = int((gy + 0.25) * cell), max(int((gy + 0.75) * cell), int((gy + 0.25) * cell) + 1)
            colours, opaque, total = Counter(), 0, 0
            for y in range(y0, min(y1, im.height)):
                for x in range(x0, min(x1, im.width)):
                    r, g, b, a = px[x, y]
                    total += 1
                    if a >= 128:
                        opaque += 1
                        colours[(r >> 2 << 2, g >> 2 << 2, b >> 2 << 2)] += 1
            if not total or opaque * 2 <= total:
                row.append(None)
                continue
            dark = [c for c in colours.elements() if sum(c) < DARK]
            # Lines (outline, eyes, glasses) are thin: a cell with enough of one keeps it.
            pick = Counter(dark) if len(dark) * 100 >= opaque * dark_share else colours
            row.append(pick.most_common(1)[0][0])
        grid.append(row)
    return grid


def dist2(a, b) -> int:
    return sum((x - y) ** 2 for x, y in zip(a, b))


def quantize(grid, merge: int, palette: list[tuple], snap: int):
    """Greedy clustering, most common colour first: small but distinct hues (a red slipper next
    to brown shoes) survive, unlike median cut."""
    counts = Counter(c for row in grid for c in row if c is not None)
    centres: list[tuple] = []
    for c, _ in counts.most_common():
        near = min(centres, key=lambda p: dist2(p, c), default=None)
        if near is None or dist2(near, c) > merge * merge:
            centres.append(c)
    mapping = {}
    for c in counts:
        centre = min(centres, key=lambda p: dist2(p, c))
        game = min(palette, key=lambda p: dist2(p, centre)) if palette else centre
        mapping[c] = game if dist2(game, centre) <= snap * snap else centre
    return [[None if c is None else mapping[c] for c in row] for row in grid]


def neighbours(grid, x, y, diagonal=True):
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if (dx or dy) and (diagonal or not (dx and dy)):
                nx, ny = x + dx, y + dy
                inside = 0 <= ny < len(grid) and 0 <= nx < len(grid[0])
                yield grid[ny][nx] if inside else None


def clean(grid, min_island: int):
    h, w = len(grid), len(grid[0])
    seen = set()
    for y in range(h):
        for x in range(w):
            if grid[y][x] is None or (x, y) in seen:
                continue
            stack, island = [(x, y)], []
            seen.add((x, y))
            while stack:
                cx, cy = stack.pop()
                island.append((cx, cy))
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = cx + dx, cy + dy
                    if 0 <= nx < w and 0 <= ny < h and grid[ny][nx] is not None and (nx, ny) not in seen:
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            if len(island) < min_island:
                for cx, cy in island:
                    grid[cy][cx] = None
    out = [row[:] for row in grid]
    for y in range(h):
        for x in range(w):
            around = list(neighbours(grid, x, y, diagonal=False))
            if grid[y][x] is None:
                if all(c is not None for c in around):
                    out[y][x] = Counter(around).most_common(1)[0][0]
                continue
            ring = [c for c in neighbours(grid, x, y) if c is not None]
            if ring and grid[y][x] not in ring and sum(grid[y][x]) >= DARK:
                out[y][x] = Counter(ring).most_common(1)[0][0]
    return out


def outline(grid):
    return [
        [
            None if c is None else OUTLINE if any(n is None for n in neighbours(grid, x, y, diagonal=False)) else c
            for x, c in enumerate(row)
        ]
        for y, row in enumerate(grid)
    ]


def to_image(grid) -> Image.Image:
    im = Image.new("RGBA", (len(grid[0]), len(grid)))
    im.putdata([(0, 0, 0, 0) if c is None else (*c, 255) for row in grid for c in row])
    return im


def preview(sprite: Image.Image, scale: int) -> Image.Image:
    big = sprite.resize((sprite.width * scale, sprite.height * scale), Image.Resampling.NEAREST)
    pad = scale * 2
    bg = Image.new("RGBA", (big.width + 2 * pad, big.height + 2 * pad), (255, 246, 230, 255))
    tile = scale * 2
    px = bg.load()
    for y in range(bg.height):
        for x in range(bg.width):
            if (x // tile + y // tile) % 2:
                px[x, y] = (243, 230, 210, 255)
    bg.alpha_composite(big, (pad, pad))
    return bg


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("draft", type=Path)
    ap.add_argument("out", type=Path)
    size = ap.add_mutually_exclusive_group(required=True)
    size.add_argument("--height", type=int, help="sprite height in pixels")
    size.add_argument("--scale", type=float, help="draft pixels per sprite pixel (keeps a sheet's frames at one scale)")
    ap.add_argument("--columns", help="X0,X1: keep only these draft columns (frames that touch)")
    ap.add_argument("--rows", help="Y0,Y1: keep only these draft rows (a sheet drawn on two rows)")
    ap.add_argument("--frame", type=int, help="take frame N (from 1, left to right) of a sprite sheet")
    ap.add_argument("--merge", type=int, default=28, help="RGB distance under which two colours merge")
    ap.add_argument("--snap", type=int, default=24, help="RGB distance to pull a colour onto sprites.txt")
    ap.add_argument("--dark-share", type=int, default=30, help="percent of dark pixels that makes a cell a line")
    ap.add_argument("--min-island", type=int, default=3)
    ap.add_argument("--no-outline", action="store_true")
    ap.add_argument("--flip", action="store_true", help="mirror left to right")
    ap.add_argument("--preview-scale", type=int, default=8)
    args = ap.parse_args()

    palette = load_palette(SPRITES_TXT)
    draft = Image.open(args.draft).convert("RGBA")
    if args.flip:
        draft = draft.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    if args.columns:
        x0, x1 = (int(v) for v in args.columns.split(","))
        draft = draft.crop((x0, 0, x1, draft.height))
    if args.rows:
        y0, y1 = (int(v) for v in args.rows.split(","))
        draft = draft.crop((0, y0, draft.width, y1))
    if args.frame:
        draft = split_frames(draft)[args.frame - 1]
    figure = crop_to_figure(draft)
    cell = args.scale or figure.height / args.height
    print(f"scale {cell:.2f} draft px per pixel")
    grid = sample_cells(figure, cell, args.dark_share)
    grid = quantize(grid, args.merge, palette, args.snap)
    grid = clean(grid, args.min_island)
    if not args.no_outline:
        grid = outline(grid)
    sprite = to_image(grid)
    sprite.save(args.out)
    preview(sprite, args.preview_scale).save(args.out.with_suffix(f".{args.preview_scale}x.png"))
    used = len({c for row in grid for c in row if c is not None})
    print(f"{args.out}: {sprite.width}x{sprite.height}, {used} colours")


if __name__ == "__main__":
    main()
