"""Generates the launcher icon, the splash and the notification icon of La penúltima from the
page's own drawings: the bottle cap (`capPath`) and the caña (`ART.cana`) of `web/icons.js`, and the
notification mug (`BADGE`) of `scripts/icon.py`, in lillorepo's packages/penultima. No art lives
here: the page is redrawn, this script is run again, and the app follows.

Outputs, besides those of scripts/icon_lib.py (write_icon: adaptive layers as vectors, legacy
mipmaps, store/play-icon-512.png):

  app/src/main/res/drawable/splash.xml           the cap on the page's dark counter: the splash and
                                                 the app's own screens
  app/src/main/res/drawable/ic_notification.xml  the mug, white on nothing, for the status bar

Usage (repo root): .venv/bin/python apps/penultima/tools/generate_icon.py [--page DIR]
  --page: lillorepo's packages/penultima (default: $PENULTIMA_PAGE, else
          ~/Projects/lillorepo/packages/penultima). Needs node, to read the drawings.
"""
import argparse
import json
import math
import os
import re
import subprocess
import sys
from pathlib import Path

from PIL import ImageDraw

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT.parent.parent / "scripts"))
from icon_lib import f, vector, write_icon  # noqa: E402

VERMUT, BARRA = "#C1272D", "#1A1210"
# The cap's centre and scale in the 108 viewport: its teeth reach 32 of the safe zone's 33.
CENTRE, CAP_SCALE = (54.0, 53.0), 0.33
# The caña on the cap, as in the page's icon: 4.7 / 2.18 of the cap's scale, tilted 8 degrees.
GLASS_RATIO, GLASS_TILT, GLASS_PIVOT = 4.7 / 2.18, -8.0, (31.0, 34.0)

NUMBER = r"[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?"
ARITY = {"M": 2, "L": 2, "H": 1, "V": 1, "C": 6, "Q": 4, "A": 7, "Z": 0}


def page_drawings(page: Path) -> dict:
    """`capPath()`, the caña's SVG and the badge's paths, read from the page's sources."""
    icons = (page / "web/icons.js").read_text().replace("export ", "")
    script = f"{icons}\nconsole.log(JSON.stringify({{cap: capPath(), cana: ART.cana[1]}}))"
    drawings = json.loads(subprocess.run(["node", "-"], input=script, capture_output=True, text=True, check=True).stdout)
    badge = re.search(r"^BADGE = \((.*?)^\)", (page / "scripts/icon.py").read_text(), re.S | re.M).group(1)
    drawings["badge"] = re.findall(r'd="([^"]+)"', badge)
    return drawings


def arc(x0, y0, rx, ry, turn, large, sweep, x, y):
    """An SVG arc as cubic curves: `[(c1x, c1y, c2x, c2y, x, y), …]` (the SVG spec's own conversion)."""
    if rx == 0 or ry == 0 or (x0, y0) == (x, y):
        return [(x0, y0, x, y, x, y)]
    phi = math.radians(turn)
    cos, sin = math.cos(phi), math.sin(phi)
    dx, dy = (x0 - x) / 2, (y0 - y) / 2
    x1, y1 = cos * dx + sin * dy, -sin * dx + cos * dy
    rx, ry = abs(rx), abs(ry)
    grow = math.sqrt(max(1.0, x1 * x1 / (rx * rx) + y1 * y1 / (ry * ry)))
    rx, ry = rx * grow, ry * grow
    top = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1
    q = math.sqrt(max(0.0, top / (rx * rx * y1 * y1 + ry * ry * x1 * x1))) * (-1 if large == sweep else 1)
    cx1, cy1 = q * rx * y1 / ry, -q * ry * x1 / rx
    cx, cy = cos * cx1 - sin * cy1 + (x0 + x) / 2, sin * cx1 + cos * cy1 + (y0 + y) / 2
    start = math.atan2((y1 - cy1) / ry, (x1 - cx1) / rx)
    sweep_angle = math.atan2((-y1 - cy1) / ry, (-x1 - cx1) / rx) - start
    if sweep and sweep_angle < 0:
        sweep_angle += 2 * math.pi
    if not sweep and sweep_angle > 0:
        sweep_angle -= 2 * math.pi
    pieces = max(1, math.ceil(abs(sweep_angle) / (math.pi / 2)))
    step = sweep_angle / pieces
    handle = 4 / 3 * math.tan(step / 4)

    def at(angle, reach=0.0):
        px = rx * (math.cos(angle) - reach * math.sin(angle))
        py = ry * (math.sin(angle) + reach * math.cos(angle))
        return cos * px - sin * py + cx, sin * px + cos * py + cy

    return [(*at(start + i * step, handle), *at(start + (i + 1) * step, -handle), *at(start + (i + 1) * step))
            for i in range(pieces)]


def outlines(d: str) -> list:
    """SVG path data as subpaths: `[(start, [cubic, …], closed), …]`, every segment a cubic curve."""
    found = []
    tokens = re.findall(rf"[MmLlHhVvCcQqAaZz]|{NUMBER}", d)
    i, command, here, start, curves = 0, "", (0.0, 0.0), (0.0, 0.0), None

    def line(to):
        curves.append((*here, *to, *to))

    while i < len(tokens):
        if tokens[i].isalpha():
            command, i = tokens[i], i + 1
        kind, relative = command.upper(), command.islower()
        args = [float(t) for t in tokens[i:i + ARITY[kind]]]
        i += ARITY[kind]
        ox, oy = here if relative else (0.0, 0.0)
        if kind == "M":
            if curves is not None:
                found.append((start, curves, False))
            here = start = (args[0] + ox, args[1] + oy)
            curves, command = [], "l" if relative else "L"
        elif kind == "Z":
            found.append((start, curves, True))
            here, curves = start, None
        else:
            if curves is None:
                curves = []
            if kind == "L":
                to = (args[0] + ox, args[1] + oy)
                line(to)
            elif kind == "H":
                to = (args[0] + ox, here[1])
                line(to)
            elif kind == "V":
                to = (here[0], args[0] + oy)
                line(to)
            elif kind == "C":
                to = (args[4] + ox, args[5] + oy)
                curves.append((args[0] + ox, args[1] + oy, args[2] + ox, args[3] + oy, *to))
            elif kind == "Q":
                qx, qy, to = args[0] + ox, args[1] + oy, (args[2] + ox, args[3] + oy)
                curves.append((here[0] + 2 / 3 * (qx - here[0]), here[1] + 2 / 3 * (qy - here[1]),
                               to[0] + 2 / 3 * (qx - to[0]), to[1] + 2 / 3 * (qy - to[1]), *to))
            else:
                to = (args[5] + ox, args[6] + oy)
                curves.extend(arc(*here, args[0], args[1], args[2], args[3] != 0, args[4] != 0, *to))
            here = to
    if curves:
        found.append((start, curves, False))
    return found


class Shape:
    """One drawn path, already moved into the icon's viewport: its outlines and its paint."""

    def __init__(self, d, move, fill=None, stroke=None, width=0.0):
        a, b, c, e, tx, ty = move
        self.scale = math.sqrt(abs(a * e - b * c))

        def moved(x, y):
            return a * x + c * y + tx, b * x + e * y + ty

        self.subpaths = [
            (moved(*start), [(*moved(*k[0:2]), *moved(*k[2:4]), *moved(*k[4:6])) for k in curves], closed)
            for start, curves, closed in outlines(d)
        ]
        self.fill, self.stroke, self.width = fill, stroke, width * self.scale

    def xml(self) -> str:
        """The shape as a VectorDrawable `<path>`."""
        def segments(start, curves):
            here = start
            for k in curves:
                straight = k[0:2] == here and k[2:4] == k[4:6]
                points = (4,) if straight else (0, 2, 4)
                yield ("L" if straight else "C") + " ".join(f"{f(k[n])},{f(k[n + 1])}" for n in points)
                here = k[4:6]

        data = " ".join(
            f"M{f(start[0])},{f(start[1])} " + " ".join(segments(start, curves)) + (" Z" if closed else "")
            for start, curves, closed in self.subpaths
        )
        paint = [f'android:fillColor="{self.fill}"'] if self.fill else []
        if self.stroke:
            paint += [f'android:strokeColor="{self.stroke}"', f'android:strokeWidth="{f(self.width)}"',
                      'android:strokeLineCap="round"', 'android:strokeLineJoin="round"']
        return "    <path\n" + "".join(f"        {line}\n" for line in paint) + f'        android:pathData="{data}" />'

    def paint(self, img, P, k):
        """The same shape with Pillow on icon_lib's canvas."""
        draw = ImageDraw.Draw(img)
        for start, curves, closed in self.subpaths:
            points, here = [P(*start)], start
            for c in curves:
                for n in range(1, 17):
                    t = n / 16
                    u = 1 - t
                    points.append(P(
                        u ** 3 * here[0] + 3 * u * u * t * c[0] + 3 * u * t * t * c[2] + t ** 3 * c[4],
                        u ** 3 * here[1] + 3 * u * u * t * c[1] + 3 * u * t * t * c[3] + t ** 3 * c[5],
                    ))
                here = c[4:6]
            if self.fill:
                draw.polygon(points, fill=self.fill)
            if self.stroke:
                width = max(1, round(self.width * k))
                draw.line(points + points[:2] if closed else points, fill=self.stroke, width=width, joint="curve")
                for x, y in (points[0], points[-1]):
                    draw.ellipse([x - width / 2, y - width / 2, x + width / 2, y + width / 2], fill=self.stroke)


def placed(scale, centre, origin, tilt=0.0):
    """The move that puts a drawing's `origin` at `centre`, scaled and tilted (degrees) round it."""
    cos, sin = math.cos(math.radians(tilt)) * scale, math.sin(math.radians(tilt)) * scale
    return (cos, sin, -sin, cos,
            centre[0] - cos * origin[0] + sin * origin[1], centre[1] - sin * origin[0] - cos * origin[1])


def cap(drawings, centre, scale, edge, drop, ring, shine) -> list:
    """The bottle cap of the page: a darker copy under it as its edge, the inner ring, the highlight."""
    move = placed(scale, centre, (100, 100))
    lower = placed(scale, (centre[0], centre[1] + drop * scale), (100, 100))
    circle = f"M{100 - ring} 100a{ring} {ring} 0 1 0 {2 * ring} 0a{ring} {ring} 0 1 0 {-2 * ring} 0z"
    return [
        Shape(drawings["cap"], lower, fill=edge),
        Shape(drawings["cap"], move, fill="#FF9F1C"),
        Shape(circle, move, stroke="#FFC46B", width=4),
        Shape(shine, move, stroke="#FFF1D6", width=7),
    ]


def glass(drawings, centre, scale, ink=BARRA, only=None, paint=None) -> list:
    """The caña, with the page's thick outline. `only`: which of its paths; `paint`: one colour for all."""
    move = placed(scale, centre, GLASS_PIVOT, GLASS_TILT)
    shapes = []
    for n, tag in enumerate(re.findall(r"<path[^>]*>", drawings["cana"])):
        if only is not None and n not in only:
            continue
        attrs = dict(re.findall(r'([\w-]+)="([^"]*)"', tag))
        fill = attrs.get("fill")
        shapes.append(Shape(attrs["d"], move, fill=paint or (fill if fill != "none" else None),
                            stroke=paint or attrs.get("stroke", ink), width=3))
    return shapes


def icon_art(drawings, centre=CENTRE, scale=CAP_SCALE) -> list:
    """The page's icon: the cap as on the red of the shout, the caña on it."""
    return (cap(drawings, centre, scale, edge="#7C1016", drop=7, ring=75, shine="M38 78a66 66 0 0 1 36-38")
            + glass(drawings, centre, scale * GLASS_RATIO))


def monochrome(drawings) -> list:
    """The themed icon: the cap as a ring, the glass and its foam solid inside it."""
    ring = Shape(drawings["cap"], placed(CAP_SCALE * 0.94, CENTRE, (100, 100)), stroke="#FFFFFF", width=11)
    return [ring] + glass(drawings, CENTRE, CAP_SCALE * GLASS_RATIO * 0.86, only=(0, 3), paint="#FFFFFF")


def sized(shapes, dp, viewport) -> str:
    body = "\n".join(shape.xml() for shape in shapes)
    return ('<?xml version="1.0" encoding="utf-8"?>\n'
            '<!-- Generated by tools/generate_icon.py. Do not edit by hand. -->\n'
            '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
            f'    android:width="{dp}dp"\n    android:height="{dp}dp"\n'
            f'    android:viewportWidth="{viewport}"\n    android:viewportHeight="{viewport}">\n{body}\n</vector>\n')


def main() -> None:
    parser = argparse.ArgumentParser()
    default = os.environ.get("PENULTIMA_PAGE", "~/Projects/lillorepo/packages/penultima")
    parser.add_argument("--page", type=Path, default=Path(default).expanduser(), help="lillorepo's packages/penultima")
    page = parser.parse_args().page
    if not (page / "web/icons.js").is_file():
        sys.exit(f"No page at {page}: pass --page <lillorepo>/packages/penultima")
    drawings = page_drawings(page)

    art = icon_art(drawings)
    write_icon(ROOT, VERMUT, VERMUT, [shape.xml() for shape in art], [shape.xml() for shape in monochrome(drawings)],
               lambda img, P, k: [shape.paint(img, P, k) for shape in art])

    drawable = ROOT / "app/src/main/res/drawable"
    # On the dark counter the cap has the page's own edge and ring (`capArt`), not the icon's on red.
    on_counter = (cap(drawings, (108, 105), 1.0, edge="#D96F00", drop=6, ring=74, shine="M42 78a62 62 0 0 1 36-36")
                  + glass(drawings, (108, 105), GLASS_RATIO))
    (drawable / "splash.xml").write_text(sized(on_counter, 176, 216))
    mug = [Shape(d, placed(1, (0, 0), (0, 0)), fill="#FFFFFF") for d in drawings["badge"]]
    (drawable / "ic_notification.xml").write_text(sized(mug, 24, 64))
    print("Splash and notification icon generated.")


if __name__ == "__main__":
    main()
