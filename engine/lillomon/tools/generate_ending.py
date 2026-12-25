"""The six old ones of the ending, drawn by code: huge dark creatures seen from the side, walking left,
silhouettes only, each with a lighter rim along its top and front and one small pale eye.

  .venv/bin/python engine/lillomon/tools/generate_ending.py   (from anywhere)

1 a griffon vulture, 2 a barbel swimming through the air, 3 a wild boar, 4 a great bustard, 5 a heron,
6 a long lizard with seven humps. Each shape is drawn four times over on a hard mask and brought down to
128 x 128, so its edge is clean at the game's grain; they are told apart by outline alone. Nothing is
read from outside the repo and nothing is random, so a run makes the same files.
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "assets" / "ending"
SIZE, OVER = 128, 4
BODY = (30, 24, 52, 255)
RIM = (74, 62, 120, 255)
EYE = (226, 232, 255, 255)
GROUND = 124


class Shape:
    """A hard mask drawn at OVER times the final size, with coordinates given on the 128 grid."""

    def __init__(self):
        self.mask = Image.new("L", (SIZE * OVER, SIZE * OVER), 0)
        self.d = ImageDraw.Draw(self.mask)

    def ellipse(self, box, fill=255):
        self.d.ellipse([v * OVER for v in box], fill=fill)

    def polygon(self, points, fill=255):
        self.d.polygon([(x * OVER, y * OVER) for x, y in points], fill=fill)

    def stroke(self, points, width, fill=255):
        """A line through `points`, `width` thick on the 128 grid, with round joints and ends."""
        pts = [(x * OVER, y * OVER) for x, y in points]
        self.d.line(pts, fill=fill, width=round(width * OVER))
        r = width * OVER / 2
        for x, y in pts:
            self.d.ellipse((x - r, y - r, x + r, y + r), fill=fill)

    def curve(self, p0, p1, p2, w0, w1, steps=40, fill=255):
        """A quadratic curve from `p0` bending towards `p1` to `p2`, its width going from `w0` to `w1`."""
        for i in range(steps + 1):
            t = i / steps
            x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0]
            y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]
            r = (w0 + (w1 - w0) * t) / 2
            self.ellipse((x - r, y - r, x + r, y + r), fill)

    def picture(self, eyes):
        """The shape at 128 x 128: the body colour, a rim on the pixels open to the top or the front (left),
        and the pale `eyes`, each an (x, y) of a 2 x 2 eye with a lighter glint."""
        small = self.mask.resize((SIZE, SIZE), Image.BOX).point(lambda v: 255 if v >= 128 else 0)
        art = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
        m, px = small.load(), art.load()

        def solid(x, y):
            return 0 <= x < SIZE and 0 <= y < SIZE and m[x, y] == 255

        for y in range(SIZE):
            for x in range(SIZE):
                if not solid(x, y):
                    continue
                open_top = not solid(x, y - 1) or not solid(x, y - 2)
                open_front = not solid(x - 1, y)
                px[x, y] = RIM if open_top or open_front else BODY
        for x, y in eyes:
            for dx in range(2):
                for dy in range(2):
                    px[x + dx, y + dy] = EYE
            px[x, y] = (255, 255, 255, 255)
            px[x + 1, y + 1] = (170, 178, 220, 255)
        return art


def stride(s, hips, width, toe):
    """Two bird legs mid-stride from `hips`, one reaching forward and one pushing back, each bent at the
    hock, `width` thick, with three toes `toe` long splayed on the ground."""
    (fx, fy), (bx, by) = hips
    for (hx, hy), reach in (((fx, fy), -10), ((bx, by), 8)):
        hock = (hx + reach * 0.2 + 3, (hy + GROUND) / 2)
        foot = (hx + reach, GROUND - 2)
        s.stroke([(hx, hy), hock, foot], width)
        s.stroke([(foot[0] - toe, GROUND - 1), (foot[0] + toe * 0.6, GROUND - 1)], 2.2)
        s.stroke([foot, (foot[0] + toe * 0.3, GROUND - 1)], 2)


def vulture():
    """A griffon vulture walking: a long heavy body, the near wing half open and raised back over it with
    its long primaries spread like fingers, a fluffy ruff at the shoulders, a long bare neck reaching
    forward to a small hooked head, short thick legs mid-stride."""
    s = Shape()
    s.ellipse((42, 56, 104, 94))                                      # the body
    s.polygon([(96, 82), (114, 88), (110, 94), (94, 90)])             # the short tail, under the wing
    # the near wing: a broad leading edge rising back from the shoulder to the wrist, the trailing edge
    # falling back down to the body in a row of shallow scallops
    s.polygon([(54, 62), (62, 42), (78, 26), (98, 18), (112, 20), (118, 32), (110, 50), (96, 70),
               (76, 80), (58, 78)])
    for k in range(5):
        cx, cy = 112 - k * 9, 36 + k * 9
        s.ellipse((cx - 6, cy - 5, cx + 6, cy + 5))
    # five primaries at the wing's end, each a long tapered feather spread back like fingers
    for bx, by, tx, ty in ((100, 20, 112, 4), (106, 22, 121, 10), (111, 26, 127, 19), (114, 32, 127, 30),
                           (114, 38, 126, 41)):
        s.curve((bx, by), ((bx + tx) / 2, (by + ty) / 2 - 1), (tx, ty), 6, 1.6)
    for cx, cy in ((48, 58), (44, 63), (51, 66), (43, 56), (53, 55)):  # the ruff, in tufts
        s.ellipse((cx - 7, cy - 6, cx + 7, cy + 6))
    s.curve((44, 58), (32, 56), (26, 40), 7, 4)                       # the bare neck
    s.ellipse((14, 30, 30, 42))                                       # the small head
    s.polygon([(16, 33), (6, 36), (4, 41), (8, 40), (16, 40)])        # the hooked bill
    stride(s, ((68, 90), (80, 90)), 6, 7)                            # short thick legs, striding
    return s.picture([(20, 34)])


def barbel():
    """A great barbel swimming through the air: a long low body with a sloping snout, four whiskers
    trailing down from under it, a low swept-back dorsal fin, paired fins beneath and a deeply forked tail."""
    s = Shape()
    s.polygon([(8, 66), (16, 56), (34, 48), (60, 46), (84, 50), (102, 58), (106, 64), (102, 70),
               (84, 78), (60, 82), (34, 80), (18, 76), (10, 72)])     # the body
    s.polygon([(50, 48), (58, 36), (66, 35), (86, 51)])               # the low dorsal fin, swept back
    s.polygon([(100, 62), (124, 40), (127, 44), (114, 64), (127, 84), (124, 88)])  # the forked tail
    s.polygon([(36, 78), (30, 96), (42, 92), (46, 80)])               # the pectoral fin
    s.polygon([(64, 80), (62, 94), (72, 90), (74, 80)])               # the pelvic fin
    s.polygon([(84, 74), (86, 88), (94, 84), (94, 72)])               # the anal fin
    for p0, p1, p2 in (((10, 72), (6, 82), (2, 92)), ((16, 76), (14, 86), (12, 98)),
                       ((22, 78), (24, 88), (22, 100)), ((14, 70), (4, 74), (0, 82))):
        s.curve(p0, p1, p2, 2.2, 1.2)                                 # the whiskers
    return s.picture([(20, 60)])


def boar():
    """A wild boar trotting: massive shoulders under a ragged crest of bristles, a long wedge of a head
    held low, a tusk curling up past its snout, a small pointed ear, slim legs on small hooves, a thin
    tail with a tuft."""
    s = Shape()
    s.polygon([(34, 44), (52, 32), (80, 36), (104, 46), (112, 60), (110, 80), (96, 90), (54, 92),
               (36, 84), (30, 66)])                                   # the body, high at the shoulders
    # the crest: ragged bristles standing along the back line, longest over the shoulders
    back = [(34, 44), (52, 32), (80, 36), (104, 46)]
    lengths = [3, 6, 4, 8, 5, 9, 6, 8, 4, 7, 5, 6, 3, 5, 3, 4, 2]
    for k, length in enumerate(lengths):
        u = k / (len(lengths) - 1) * 3
        i = min(2, int(u))
        f = u - i
        (x0, y0), (x1, y1) = back[i], back[i + 1]
        x, y = x0 + (x1 - x0) * f, y0 + (y1 - y0) * f
        s.polygon([(x - 2.5, y + 3), (x + 1 + length * 0.3, y - length), (x + 2.5, y + 3)])
    s.polygon([(38, 46), (24, 58), (10, 72), (6, 80), (14, 84), (32, 80), (40, 72)])  # the long head
    s.polygon([(28, 48), (32, 36), (38, 46)])                         # the ear
    s.curve((20, 82), (6, 90), (4, 72), 3.4, 1.6)                     # the tusk curling up past the snout
    for x, reach in ((44, -10), (58, 6), (88, -8), (100, 8)):       # four slim legs, trotting
        knee = (x + 4 + reach * 0.4, 104)
        hoof = (x + 4 + reach, GROUND - 3)
        s.stroke([(x + 4, 86), knee, hoof], 6 if x in (44, 88) else 5)
        s.polygon([(hoof[0] - 3, GROUND), (hoof[0] - 2, GROUND - 4), (hoof[0] + 3, GROUND - 4), (hoof[0] + 4, GROUND)])
    s.curve((110, 58), (118, 62), (116, 76), 2.2, 1.4)                # the thin tail
    s.polygon([(114, 74), (120, 74), (118, 84), (116, 84)])           # and its tuft
    return s.picture([(18, 64)])


def bustard():
    """A great bustard striding: a long heavy body carried level, a thick neck held upright with long
    whisker plumes hanging back from the chin, a small head with a short bill, the tail fanned and raised
    behind, stout legs longer than a fowl's, mid-stride."""
    s = Shape()
    s.polygon([(34, 66), (46, 52), (76, 48), (102, 54), (110, 66), (104, 82), (82, 92), (52, 92),
               (36, 82)])                                             # the heavy level body
    s.ellipse((30, 50, 56, 82))                                       # the deep chest
    s.polygon([(34, 58), (32, 34), (36, 22), (46, 22), (50, 38), (56, 56)])  # the thick neck
    s.ellipse((30, 12, 46, 26))                                       # the small head
    s.polygon([(32, 17), (22, 19), (32, 22)])                         # the short bill
    for p1, p2 in (((50, 22), (60, 26)), ((50, 26), (58, 34))):      # whisker plumes swept back
        s.curve((40, 22), p1, p2, 2.6, 1.2)
    # the tail: a fan of broad feathers raised behind, opening from the rump
    for a in range(-70, 1, 14):
        t_ = math.radians(a)
        tip = (100 + 24 * math.cos(t_), 66 + 24 * math.sin(t_))
        s.curve((100, 66), ((100 + tip[0]) / 2, (66 + tip[1]) / 2), tip, 4, 7)
    stride(s, ((62, 86), (76, 86)), 6, 7)                            # stout legs, striding
    return s.picture([(36, 16)])


def heron():
    """A grey heron wading: a slim body tilted forward, the neck folded in an S onto the shoulders, a long
    dagger bill, plumes hanging from the breast, a drooping tail and very long thin legs, one lifted."""
    s = Shape()
    s.polygon([(56, 50), (72, 42), (96, 46), (116, 62), (112, 68), (94, 72), (66, 72), (54, 62)])  # body
    s.polygon([(56, 62), (50, 78), (60, 74), (64, 66)])               # the breast plumes
    s.curve((62, 52), (82, 34), (64, 24), 9, 6)                       # the neck folding back
    s.curve((64, 24), (52, 16), (44, 18), 6, 6)                       # and forward to the head
    s.ellipse((36, 12, 50, 24))                                       # the head
    s.polygon([(38, 15), (4, 18), (38, 21)])                          # the dagger bill
    s.stroke([(48, 15), (58, 10), (66, 10)], 1.5)                     # the nape plume
    s.stroke([(80, 70), (78, 96), (82, GROUND - 1)], 2.5)             # the standing leg
    s.polygon([(74, GROUND), (82, GROUND - 2), (92, GROUND)])
    s.stroke([(88, 70), (92, 90), (84, 100)], 2.5)                    # the lifted leg, bent back
    s.polygon([(84, 100), (78, 106), (82, 99)])
    return s.picture([(42, 16)])


def lizard():
    """A long old lizard crawling: a low body with seven humps along its back, the first highest and each
    one smaller to the tail, a long flat head, four sprawled legs with splayed toes and a tail tapering
    far behind."""
    s = Shape()
    s.polygon([(4, 101), (12, 94), (28, 91), (38, 93), (40, 107), (26, 109), (8, 107)])  # the long flat head
    s.polygon([(36, 93), (60, 91), (100, 95), (110, 101), (100, 111), (60, 113), (38, 109)])  # the body
    s.curve((106, 99), (120, 105), (127, 115), 10, 2)                 # the tail tapering away
    base = 96
    for k in range(7):                                               # seven humps, falling away to the tail
        cx, r, high = 38 + k * 10.5, 6 - k * 0.25, 26 - k * 2
        s.d.pieslice([v * OVER for v in (cx - r, base - high, cx + r, base + high)], 180, 360, fill=255)
    for x, front in ((44, True), (60, False), (88, True), (100, False)):  # sprawled legs and toes
        foot = x - 8 if front else x + 6
        s.polygon([(x - 4, 106), (x + 4, 106), (foot + 4, GROUND - 2), (foot - 2, GROUND - 2)])
        for dx in (-5, 0, 5):
            s.stroke([(foot + 1, GROUND - 2), (foot + 1 + dx, GROUND)], 1.6)
    return s.picture([(18, 96)])


ANCIENTS = [vulture, barbel, boar, bustard, heron, lizard]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for k, draw in enumerate(ANCIENTS, 1):
        picture = draw()
        picture.save(OUT / f"antiguo_{k}.png", optimize=True)
        print("made", f"ending/antiguo_{k}.png", picture.size)


if __name__ == "__main__":
    main()
