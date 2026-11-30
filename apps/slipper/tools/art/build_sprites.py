"""Puts the snapped sprites into app/src/main/assets/sprites.txt, each group on one shared palette.

Usage:
    .venv/bin/python apps/slipper/tools/art/build_sprites.py [--colors 24] [--check]

Reads every PNG listed in GROUPS (1x sprites from snap_sprite.py), applies the hand fixes in
PATCHES, maps the slipper onto the colour keys its skins repaint (ui/game/PixelArt.kt) and the
window's sky onto the key each look repaints, reduces the colours of each group (characters,
scenery) to at most --colors (merging the closest pair; near-black
becomes the outline and the protected colours never merge), and rewrites the named sprite blocks and the palette lines they need.
Writes a strip of each group at 8x next to the sprites (<group>.8x.png). --check leaves sprites.txt alone.
"""

from __future__ import annotations

import argparse
import re
import string
from collections import Counter
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
APP = HERE.parents[1]
SPRITES_TXT = APP / "app/src/main/assets/sprites.txt"
ART = APP.parents[1] / "docs/plans/slipper-art/sprites"

# group -> sprite name in sprites.txt -> snapped PNG under ART
CHARACTERS = [
    "kid_run_1", "kid_run_2", "kid_run_3", "kid_run_4", "kid_jump", "kid_fall", "kid_land", "kid_stumble",
    "kid_caught", "grandma_run_1", "grandma_run_2", "grandma_throw", "grandma_catch", "grandma_face", "slipper",
]
SCENERY = [
    "chair", "stool", "table", "sofa", "window", "frame", "clock", "shelf", "plant", "cabinet", "lamp",
    "croqueta",
]
PRIZES = ["tupper", "remote", "tv", "croqueta_gold"]
GROUPS = {
    "characters": {name: f"{name}.png" for name in CHARACTERS},
    "scenery": {name: f"{name}.png" for name in SCENERY},
    "prizes": {name: f"{name}.png" for name in PRIZES},
}

ART_TAG = "# art pass"
ICON_ROWS = 34
OUTLINE = (0x2B, 0x1D, 0x1D)
# The slipper's colour keys, repainted per skin in PixelArt.kt; SHINE is the fourth one.
RED, RED_SHADOW, STRAP, SHINE = (0xE5, 0x46, 0x5A), (0xB0, 0x2E, 0x44), (0xF7, 0xBE, 0x3C), (0xF5, 0x9A, 0xA6)
CROQUETA, CROQUETA_SHADOW = (0xD6, 0x8C, 0x32), (0xA8, 0x64, 0x1E)
# The window's sky, repainted per look (PixelArt.kt).
SKY = (0x9F, 0xD3, 0xF0)
PROTECTED = {OUTLINE, RED, RED_SHADOW, STRAP, SHINE, CROQUETA, CROQUETA_SHADOW, SKY, (0xD8, 0x3A, 0x48), (0xF4, 0xEF, 0xE6)}
WHITE = (0xFC, 0xFC, 0xFC)

# Hand fixes after snapping: sprite name -> [(x, y, colour or None)]
LENS, SKIN = (0xD0, 0xD4, 0xDC), (0xEB, 0xC6, 0x85)
GLASS = [" ### ", "#ooo#", "#o#o#", "#ooo#", " ### "]


def glasses(left: int, top: int) -> list[tuple[int, int, tuple]]:
    """Two round 5x5 lenses with a pupil each and a bridge: crisp at any run frame."""
    out = []
    for lens in (left, left + 6):
        for dy, row in enumerate(GLASS):
            for dx, ch in enumerate(row):
                out.append((lens + dx, top + dy, {"#": OUTLINE, "o": LENS, " ": SKIN}[ch]))
    skin_around = [(x, y, SKIN) for y in (top - 1, top + 5) for x in range(left, left + 11)]
    return skin_around + out + [(left + 5, top + 1, SKIN), (left + 5, top + 3, SKIN), (left + 5, top + 2, OUTLINE)]


PATCHES: dict[str, list[tuple[int, int, tuple | None]]] = {
    "grandma_run_1": glasses(23, 13),
    "grandma_run_2": glasses(23, 13),
}


def luminance(c) -> float:
    return 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]


def slipper_key(c):
    """Every slipper colour onto the five its skins understand."""
    r, g, b = c
    if r > 150 and g > 120 and b < 140:
        return STRAP
    lum = luminance(c)
    if lum < 45:
        return OUTLINE
    if lum < 75:
        return RED_SHADOW
    return SHINE if lum > 140 else RED


def dist2(a, b) -> int:
    return sum((x - y) ** 2 for x, y in zip(a, b))


def sky_key(c):
    """Light blues in the window's panes become the sky key."""
    r, g, b = c
    return SKY if b > 180 and b > r + 30 and g > 150 else c


CLOTH_RED, CLOTH_WHITE, CLOTH_SHADE = (0xD8, 0x3A, 0x48), (0xF4, 0xEF, 0xE6), (0xE0, 0xC8, 0xC0)


def checked_cloth(grid):
    """The tablecloth as clean 3-pixel checks (the snapped draft is noise at this size): every
    inner pixel of the rows that are mostly cloth, the lowest of them a shaded hem; legs untouched."""

    def is_cloth(c):
        return c is not None and luminance(c) >= 70 and ((c[0] > 150 and c[1] < 140) or min(c) > 190)

    cloth_rows = [
        y for y, row in enumerate(grid)
        if sum(map(is_cloth, row)) * 10 >= 4 * max(1, sum(c is not None for c in row))
    ]
    bottom = max(cloth_rows)
    out = [row[:] for row in grid]
    for y in range(min(cloth_rows), bottom + 1):
        for x, c in enumerate(grid[y]):
            if c is None or c == OUTLINE or luminance(c) < 45:
                continue
            hem = y == bottom
            out[y][x] = CLOTH_SHADE if hem and (x // 3) % 2 else CLOTH_RED if (x // 3 + y // 3) % 2 else CLOTH_WHITE
    return out


def load_frames(files: dict[str, str]) -> dict[str, list[list[tuple | None]]]:
    frames = {}
    for name, file in files.items():
        path = ART / file
        if not path.exists():
            continue
        im = Image.open(path).convert("RGBA")
        px = im.load()
        grid = [[px[x, y][:3] if px[x, y][3] >= 128 else None for x in range(im.width)] for y in range(im.height)]
        for x, y, c in PATCHES.get(name, []):
            grid[y][x] = c
        if name == "slipper":
            grid = [[None if c is None else slipper_key(c) for c in row] for row in grid]
        if name == "table":
            grid = checked_cloth(grid)
        if name == "window":
            grid = [[None if c is None else sky_key(c) for c in row] for row in grid]
        frames[name] = grid
    return frames


def reduce(frames, colors: int) -> dict[tuple, tuple]:
    """A mapping of every colour onto at most [colors], merging the closest pair each time."""
    counts = Counter(c for g in frames.values() for row in g for c in row if c is not None)
    centres = dict(counts)
    for c in counts:
        if c in PROTECTED:
            continue
        near = min(PROTECTED, key=lambda p: dist2(p, c))
        if luminance(c) < 30:  # near-black line work is the outline
            near = OUTLINE
        elif dist2(near, c) > 32 * 32:
            continue
        centres[near] = centres.get(near, 0) + centres.pop(c)
    mapping = {c: c for c in counts}
    for c in counts:
        if c not in centres:
            mapping[c] = OUTLINE if luminance(c) < 30 else min(PROTECTED, key=lambda p: dist2(p, c))
    while len(centres) > colors:
        best = None
        keys = list(centres)
        for i, a in enumerate(keys):
            for b in keys[i + 1 :]:
                if a in PROTECTED or b in PROTECTED:
                    continue
                cost = dist2(a, b) * min(centres[a], centres[b])
                if best is None or cost < best[0]:
                    best = (cost, a, b)
        _, a, b = best
        keep, drop = (b, a) if centres[b] > centres[a] else (a, b)
        centres[keep] += centres.pop(drop)
        for k, v in mapping.items():
            if v == drop:
                mapping[k] = keep
    return mapping


def read_palette(text: str) -> dict[tuple, str]:
    block = text.split("palette", 1)[1].split("\nend", 1)[0]
    out = {}
    for line in block.splitlines():
        line = line.split("#", 1)[0].strip()
        if line:
            key, hexa = line.split()[:2]
            out.setdefault(tuple(int(hexa[i : i + 2], 16) for i in (0, 2, 4)), key)
    return out


def write(frames, mapping) -> None:
    text = SPRITES_TXT.read_text(encoding="utf-8")
    palette = read_palette(text)
    used = set(palette.values()) | {"."}
    keys = string.digits + string.ascii_letters + "@$%&*+=?!<>^~;:,_-|/()[]{}"
    pool = iter(c for c in keys if c not in used)
    new_lines = []
    for colour in sorted(set(mapping.values())):
        if colour not in palette:
            key = next(pool)
            palette[colour] = key
            new_lines.append(f"{key} {'%02X%02X%02X' % colour}   {ART_TAG}")
    if new_lines:
        head, rest = text.split("\nend", 1)
        text = head + "\n" + "\n".join(new_lines) + "\nend" + rest
    for name, grid in frames.items():
        rows = "\n".join("".join("." if c is None else palette[mapping[c]] for c in row) for row in grid)
        block = f"sprite {name}\n{rows}\nend"
        pattern = re.compile(rf"^sprite {re.escape(name)}\n.*?^end$", re.S | re.M)
        text = pattern.sub(lambda _: block, text, count=1) if pattern.search(text) else text + f"\n{block}\n"
    SPRITES_TXT.write_text(drop_unused(text), encoding="utf-8")


def drop_unused(text: str) -> str:
    """Removes palette lines this script added that no sprite uses any more."""
    head, body = text.split("\nend", 1)
    used = {ch for block in re.findall(r"^sprite .*?\n(.*?)^end$", body, re.S | re.M) for ch in block}
    kept = [
        line for line in head.split("\n")
        if not (line.endswith(ART_TAG) or line.endswith("# characters")) or line.split()[0] in used
    ]
    return "\n".join(kept) + "\nend" + body


def strip(frames, mapping, scale: int = 8) -> Image.Image:
    height = max(len(g) for g in frames.values())
    width = sum(len(g[0]) + 4 for g in frames.values())
    im = Image.new("RGBA", (width * scale, (height + 4) * scale), (255, 246, 230, 255))
    left = 2
    for grid in frames.values():
        top = 2 + height - len(grid)
        for y, row in enumerate(grid):
            for x, c in enumerate(row):
                if c is not None:
                    box = ((left + x) * scale, (top + y) * scale, (left + x + 1) * scale, (top + y + 1) * scale)
                    im.paste((*mapping[c], 255), box)
        left += len(grid[0]) + 4
    return im


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--colors", type=int, default=24)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    for group, files in GROUPS.items():
        frames = load_frames(files)
        mapping = reduce(frames, args.colors)
        print(f"{group}: {len(frames)} sprites, {len(set(mapping.values()))} shared colours")
        if group == "characters":
            # The launcher icon: grandma mid-throw from the waist up.
            frames["icon_grandma"] = frames["grandma_throw"][:ICON_ROWS]
        strip(frames, mapping).save(ART / f"{group}.8x.png")
        if not args.check:
            write(frames, mapping)


if __name__ == "__main__":
    main()
