#!/usr/bin/env python3
"""The cast of the world: who each person is, and a first drawing of each, pixel by pixel, in code.

  .venv/bin/python engine/lillomon/tools/generate_actors.py --sheet out.png

A person is a build (short, slight, adult, tall, heavy, elder), a hairstyle, an outfit and extras;
CAST lists them all. tools/art/people.py draws the walking sheets the game loads from these
entries. `--sheet` writes the code drawings side by side: four 16x32 frames across and four rows
down, facing down, right, up, left.
"""
import sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
W, H = 16, 32
FEET = 24
INK = (23, 23, 23, 255)
SHADOW = (42, 43, 53, 102)
DOWN, RIGHT, UP, LEFT = range(4)
SKINS = {"fair": ((232, 212, 178), (191, 167, 135)), "tan": ((222, 180, 136), (176, 132, 98)),
    "brown": ((176, 124, 88), (134, 90, 64)), "pale": ((244, 226, 204), (208, 180, 158))}
WHITE = (244, 244, 240)

## build -> head (width, height), torso half-width, arm width, torso rows, trouser rows, leg width
BUILDS = {
    "short": {"head": (10, 9), "half": 3, "arm": 1, "torso": 4, "leg": 1, "legw": 2},
    "slight": {"head": (12, 10), "half": 3, "arm": 2, "torso": 5, "leg": 2, "legw": 2},
    "adult": {"head": (12, 10), "half": 3, "arm": 2, "torso": 6, "leg": 3, "legw": 2},
    "tall": {"head": (12, 10), "half": 3, "arm": 2, "torso": 6, "leg": 4, "legw": 2},
    "heavy": {"head": (12, 10), "half": 4, "arm": 2, "torso": 6, "leg": 3, "legw": 3},
    "elder": {"head": (12, 10), "half": 3, "arm": 2, "torso": 6, "leg": 2, "legw": 2},
}


def shade(colour, by):
    return tuple(max(0, min(255, int(c * by))) for c in colour[:3])


class Figure:
    """One frame being drawn: colours by pixel, inked round the edge at the end."""

    def __init__(self):
        self.px = {}

    def put(self, x, y, colour):
        if 0 <= x < W and 0 <= y < H:
            self.px[(x, y)] = tuple(colour[:3])

    def box(self, x0, y0, x1, y1, colour):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.put(x, y, colour)

    def has(self, x, y):
        return (x, y) in self.px

    def mirrored(self):
        other = Figure()
        other.px = {(W - 1 - x, y): c for (x, y), c in self.px.items()}
        return other

    def image(self):
        im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        for y, half in ((FEET, 5), (FEET + 1, 6), (FEET + 2, 5), (FEET + 3, 3)):
            for x in range(8 - half, 8 + half):
                im.putpixel((x, y), SHADOW)
        for (x, y), c in self.px.items():
            im.putpixel((x, y), c + (255,))
        for (x, y) in list(self.px):
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                at = (x + dx, y + dy)
                if 0 <= at[0] < W and 0 <= at[1] < H and at not in self.px:
                    im.putpixel(at, INK)
        return im


def head_rows(width, height):
    """The head's rows, top first: how many pixels each is cut at both ends."""
    cuts = [2, 1] + [0] * (height - 4) + [1, 2]
    return cuts


def draw_head(f, spec, facing, top, lean):
    """The head with its face and hair; `top` is its first row, `lean` moves it sideways."""
    width, height = BUILDS[spec["build"]]["head"]
    skin, skin_dark = SKINS[spec.get("skin", "fair")]
    hair = spec["hair"]
    hair_dark = shade(hair, 0.68)
    style = spec.get("style", "short")
    x0 = 8 - width // 2 + lean
    x1 = x0 + width - 1
    cuts = head_rows(width, height)
    bald = style in ("bald", "boina_bald")
    hairline = 2 if bald else 3
    for row, cut in enumerate(cuts):
        y = top + row
        for x in range(x0 + cut, x1 - cut + 1):
            edge = x in (x0 + cut, x1 - cut) or row == height - 1
            if facing == UP:
                colour = hair_dark if edge or row >= height - 3 else hair
                if row >= height - 2:
                    colour = skin_dark if edge else skin
                if bald and row < height - 5:
                    colour = skin_dark if edge else skin
                if style in ("long", "ponytail", "bob", "curly", "bun") and row >= height - 2:
                    colour = hair_dark
                f.put(x, y, colour)
                continue
            f.put(x, y, skin_dark if edge else skin)
            if facing == DOWN:
                side = min(x - x0, x1 - x)
                if row < hairline or (row == hairline and (side < 2 or (x + row) % 3 == 0 and not bald)) \
                        or (row in (hairline + 1, hairline + 2) and side < 1):
                    if not (bald and row < hairline and side >= 2 and row > 0) and not (bald and row == 0):
                        f.put(x, y, hair_dark if row == 0 or side == 0 else hair)
            else:
                back = x - x0
                reach = {0: width, 1: width, 2: width - 1, 3: width - 5, 4: width - 7}.get(row, width - 8)
                if bald:
                    reach = 0 if row < 3 else min(reach, 4)
                if back < reach and row < height - 1:
                    f.put(x, y, hair_dark if row == 0 or back == 0 else hair)
    if not bald and "hat" not in spec:
        for x in range(x0 + 3, x0 + 6):
            f.put(x, top + 1, shade(hair, 1.22))
    eye_row = top + height - 4
    if facing == DOWN:
        for x in (x0 + 3, x1 - 3):
            f.put(x, eye_row, INK)
            f.put(x, eye_row + 1, INK)
        if "glasses" in spec.get("extras", ()):
            for x in (x0 + 2, x0 + 4, x1 - 4, x1 - 2):
                f.put(x, eye_row, (206, 226, 244))
                f.put(x, eye_row + 1, (206, 226, 244))
            f.box(x0 + 5, eye_row, x1 - 5, eye_row, (90, 100, 130))
        if "moustache" in spec.get("extras", ()):
            f.box(x0 + 4, eye_row + 2, x1 - 4, eye_row + 2, hair_dark)
        if "beard" in spec.get("extras", ()):
            f.box(x0 + 2, eye_row + 2, x1 - 2, eye_row + 2, hair)
            f.box(x0 + 3, eye_row + 3, x1 - 3, eye_row + 3, hair_dark)
            f.box(x0 + 5, eye_row + 2, x1 - 5, eye_row + 2, skin)
    elif facing == RIGHT:
        f.put(x1 - 2, eye_row, INK)
        f.put(x1 - 2, eye_row + 1, INK)
        f.put(x0 + width - 7, eye_row, skin_dark)
        if "glasses" in spec.get("extras", ()):
            f.put(x1 - 1, eye_row, (206, 226, 244))
            f.put(x1 - 3, eye_row, (206, 226, 244))
            f.box(x1 - 6, eye_row, x1 - 4, eye_row, (90, 100, 130))
        if "moustache" in spec.get("extras", ()):
            f.box(x1 - 2, eye_row + 2, x1, eye_row + 2, hair_dark)
        if "beard" in spec.get("extras", ()):
            f.box(x1 - 4, eye_row + 2, x1 - 1, eye_row + 3, hair)
    draw_hair(f, spec, facing, top, x0, x1, hair, hair_dark)
    return x0, x1


def draw_hair(f, spec, facing, top, x0, x1, hair, hair_dark):
    """What a hairstyle or a hat adds outside the head's own shape."""
    style = spec.get("style", "short")
    width, height = BUILDS[spec["build"]]["head"]
    back = x0 if facing == RIGHT else None
    if style == "short":
        if facing != UP:
            f.put(x0 + width // 2 + (1 if facing == DOWN else -1), top - 1, hair_dark)
            f.put(x0 + width // 2 + (2 if facing == DOWN else 0), top - 1, hair)
    elif style == "spiky":
        for i, x in enumerate(range(x0 + 2, x1 - 1, 2)):
            f.put(x, top - 1, hair)
            f.put(x + 1, top - 1, hair_dark)
            if i % 2 == 0:
                f.put(x, top - 2, hair_dark)
    elif style == "curly":
        for x in range(x0 + 1, x1):
            f.put(x, top - 1, hair if (x - x0) % 3 else hair_dark)
        for row in range(1, 5):
            if facing in (DOWN, UP):
                f.put(x0 - 1, top + row, hair if row % 2 else hair_dark)
                f.put(x1 + 1, top + row, hair if row % 2 else hair_dark)
            else:
                f.put(x0 - 1, top + row, hair if row % 2 else hair_dark)
    elif style in ("long", "bob"):
        low = top + height + (4 if style == "long" else 0)
        for y in range(top + 3, low):
            tone = hair_dark if y == low - 1 else hair
            if facing == DOWN:
                for x in (x0, x1):
                    f.put(x, y, hair_dark)
                f.put(x0 + 1, y, tone) if y >= top + height - 2 else None
                f.put(x1 - 1, y, tone) if y >= top + height - 2 else None
            elif facing == UP:
                f.box(x0 + (1 if y >= top + height else 0), y, x1 - (1 if y >= top + height else 0), y, tone)
                f.put(x0 + (1 if y >= top + height else 0), y, hair_dark)
                f.put(x1 - (1 if y >= top + height else 0), y, hair_dark)
            else:
                f.box(x0, y, x0 + 3, y, tone)
                f.put(x0, y, hair_dark)
    elif style == "ponytail":
        if facing == DOWN:
            for y in range(top + 2, top + height + 1):
                f.put(x1 + 1, y, hair if y % 2 else hair_dark)
        elif facing == UP:
            f.box(7, top + 2, 8, top + height + 2, hair)
            f.box(7, top + height + 3, 8, top + height + 3, hair_dark)
            f.put(7, top + 1, (226, 85, 58))
            f.put(8, top + 1, (226, 85, 58))
        else:
            f.box(x0 - 2, top + 2, x0 - 1, top + 3, hair)
            f.box(x0 - 2, top + 4, x0 - 2, top + height, hair)
            f.put(x0 - 1, top + 4, hair_dark)
            f.put(x0 - 2, top + height + 1, hair_dark)
            f.put(x0, top + 2, (226, 85, 58))
    elif style == "pigtails":
        sides = (x0 - 1, x1 + 1) if facing in (DOWN, UP) else (x0 - 1,)
        for x in sides:
            for y in range(top + 3, top + 8):
                f.put(x, y, hair if y < top + 7 else hair_dark)
            f.put(x + (1 if x < 8 else -1), top + 3, (240, 120, 170))
        if facing == RIGHT:
            f.put(x0 - 2, top + 5, hair)
            f.put(x0 - 2, top + 6, hair_dark)
    elif style == "bun":
        if facing == RIGHT:
            f.box(x0 + 1, top - 2, x0 + 4, top - 1, hair)
            f.put(x0 + 1, top - 2, hair_dark)
            f.put(x0 + 4, top - 2, hair_dark)
        else:
            f.box(6, top - 2, 9, top - 1, hair)
            f.put(6, top - 2, hair_dark)
            f.put(9, top - 2, hair_dark)
    hat = spec.get("hat")
    if hat is None:
        return
    kind, colour = hat
    dark = shade(colour, 0.7)
    if kind == "cap":
        f.box(x0 + 1, top - 1, x1 - 1, top + 1, colour)
        f.box(x0, top + 1, x1, top + 2, colour)
        f.box(x0, top + 2, x1, top + 2, dark)
        if facing == DOWN:
            f.box(x0 + 1, top + 3, x1 - 1, top + 3, dark)
            f.box(7, top, 8, top, WHITE if "badge" in spec.get("extras", ()) else colour)
        elif facing == RIGHT:
            f.box(x1 - 2, top + 3, x1 + 1, top + 3, dark)
    elif kind == "boina":
        f.box(x0 + 1, top - 1, x1 - 1, top, colour)
        f.box(x0 - (0 if facing == RIGHT else 0), top + 1, x1, top + 1, dark)
        f.box(x0, top, x1 - (2 if facing == RIGHT else 0), top + 1, colour)
        f.box(x0, top + 1, x1, top + 1, dark)
        f.put(8, top - 2, dark)
    elif kind == "straw":
        f.box(x0 + 2, top - 2, x1 - 2, top, colour)
        f.box(x0 + 2, top, x1 - 2, top, (190, 70, 60))
        f.box(x0 - 1, top + 1, x1 + 1, top + 1, colour)
        f.box(x0 - 1, top + 2, x1 + 1, top + 2, dark)
    elif kind == "bucket":
        f.box(x0 + 1, top - 1, x1 - 1, top + 1, colour)
        f.box(x0 - 1, top + 2, x1 + 1, top + 2, dark)
        f.box(x0, top + 1, x1, top + 1, colour)
    elif kind == "helmet":
        f.box(x0 + 1, top - 1, x1 - 1, top - 1, colour)
        f.box(x0, top, x1, top + 2, colour)
        f.box(x0 + 2, top, x1 - 2, top, shade(colour, 1.25))
        for x in range(x0 + 2, x1 - 1, 3):
            f.put(x, top + 1, dark)
        f.box(x0, top + 3, x1, top + 3, dark) if facing != UP else None
    elif kind == "headband":
        f.box(x0, top + 2, x1, top + 2, colour)
    elif kind == "hood":
        f.box(x0 + 1, top - 1, x1 - 1, top + 1, colour)
        f.box(x0, top + 1, x1, top + 2, colour)
        for y in range(top + 2, top + height):
            f.put(x0, y, dark)
            if facing != RIGHT:
                f.put(x1, y, dark)
            if facing == UP:
                f.box(x0 + 1, y, x1 - 1, y, colour)
            elif facing == RIGHT:
                f.box(x0, y, x0 + 3, y, colour)
                f.put(x0, y, dark)
    elif kind == "kerchief":
        f.box(x0 + 1, top - 1, x1 - 1, top + 1, colour)
        f.box(x0, top + 1, x1, top + 2, colour)
        for x in range(x0 + 1, x1, 3):
            f.put(x, top, shade(colour, 1.3))
        if facing == UP:
            f.box(x0 + 1, top + 2, x1 - 1, top + height - 3, colour)
            f.box(6, top + height - 2, 9, top + height - 1, dark)
        elif facing == RIGHT:
            f.box(x0, top + 2, x0 + 2, top + height - 3, colour)
            f.put(x0 - 1, top + height - 3, dark)


def draw_body(f, spec, facing, frame, top, bob):
    """Torso, arms and legs from row `top` down to the feet. `frame` is the walk frame, 0 to 3."""
    build = BUILDS[spec["build"]]
    skin, skin_dark = SKINS[spec.get("skin", "fair")]
    outfit = spec.get("outfit", "tshirt")
    colour = spec["top"]
    dark, light = shade(colour, 0.72), shade(colour, 1.18)
    legs = spec["legs"]
    legs_dark = shade(legs, 0.75)
    shoes = spec.get("shoes", (106, 72, 52))
    half, arm, rows, leg = build["half"], build["arm"], build["torso"], build["leg"]
    step = frame in (1, 3)
    lead = frame == 1
    skirt = outfit in ("dress", "skirt", "coat", "apron_dress", "robe")
    long_sleeves = outfit in ("jacket", "hoodie", "coat", "uniform", "tracksuit", "suit", "robe", "shawl", "cardigan", "greatcoat")
    hem = FEET - leg - 1
    if facing in (DOWN, UP):
        left, right = 8 - half, 7 + half
        # Legs: in a step one foot comes down a row and the other lifts.
        for side, x0 in ((0, 8 - 1 - build["legw"]), (1, 9)):
            x1 = x0 + build["legw"] - 1
            if half == 4:
                x0, x1 = (4, 6) if side == 0 else (9, 11)
            forward = step and (side == 0) == lead
            lifted = step and not forward
            bottom = FEET + (1 if forward else 0) - (1 if lifted else 0)
            for y in range(hem + 1 + bob, bottom):
                bare = skirt or outfit == "shorts"
                f.box(x0, y, x1, y, skin if bare and y > hem + 1 + bob else legs)
                if not bare:
                    f.put(x0 if side == 0 else x1, y, legs_dark)
                elif y > hem + 1 + bob:
                    f.put(x0 if side == 0 else x1, y, skin_dark)
            f.box(x0, bottom, x1, bottom, shoes)
        f.box(left, hem + 1 + bob, right, hem + 1 + bob, legs_dark if not skirt else dark)
        # Torso.
        for row in range(rows):
            y = top + row + bob
            f.box(left, y, right, y, colour)
            f.put(left, y, dark)
            if row == rows - 1:
                f.box(left, y, right, y, dark)
        if skirt:
            low = hem + 1 + bob + (1 if leg >= 2 else 0) + (1 if outfit in ("coat", "robe", "greatcoat") and leg >= 3 else 0)
            for y in range(top + rows + bob, low + 1):
                f.box(left - 1, y, right + 1, y, colour if outfit != "skirt" else legs)
                f.put(left - 1, y, dark if outfit != "skirt" else legs_dark)
            f.box(left - 1, low, right + 1, low, dark if outfit != "skirt" else legs_dark)
        # Shoulders and arms: the hands swing a row with the step.
        f.box(left - arm, top + bob, right + arm, top + bob, colour)
        f.put(left - arm, top + bob, dark)
        for side, xs in ((0, range(left - arm - (1 if half < 4 and arm > 1 else 0), left - (1 if half < 4 and arm > 1 else 0))),
                (1, range(right + 1 + (1 if half < 4 and arm > 1 else 0), right + arm + 1 + (1 if half < 4 and arm > 1 else 0)))):
            xs = [x for x in xs]
            if arm == 1:
                xs = [left - 1] if side == 0 else [right + 1]
            swing = (1 if (side == 0) != lead else -1) if step else 0
            hand = top + bob + min(rows - 2, 3) + swing
            for y in range(top + bob, hand + 1):
                sleeve = long_sleeves or y <= top + bob + 1
                for x in xs:
                    f.put(x, y, (dark if x == xs[0] and side == 0 else colour) if sleeve else skin)
            for x in xs:
                f.put(x, hand, skin_dark if x == xs[0] else skin)
            if arm > 1 and half < 4:
                # The gap between arm and body, under the shoulder.
                gap = left - 1 if side == 0 else right + 1
                f.put(gap, top + bob, colour)
                f.put(gap, top + bob + 1, dark)
        if facing == DOWN:
            f.box(6, top + bob, 9, top + bob, skin_dark)
            f.box(7, top + bob, 8, top + bob, skin)
        dress_front(f, spec, facing, top + bob, left, right, rows, hem + bob)
    else:
        left, right = 6, 10 + (1 if half == 4 else 0)
        # Legs seen from the side: together when standing, apart in a step.
        if not step:
            for y in range(hem + 1, FEET):
                f.box(7, y, 9, y, skin if (skirt or outfit == "shorts") and y > hem + 1 else legs)
                f.put(7, y, skin_dark if (skirt or outfit == "shorts") and y > hem + 1 else legs_dark)
            f.box(7, FEET, 10, FEET, shoes)
        else:
            near, far = ((9, 10), (5, 6)) if lead else ((5, 6), (9, 10))
            for (x0, x1), raised, tone in ((far, True, legs_dark), (near, False, legs)):
                bare = skirt or outfit == "shorts"
                for y in range(hem + 1 + bob, FEET - (1 if raised and x0 < 8 else 0)):
                    slant = 0 if y > hem + 1 + bob or leg < 2 else (-1 if x0 > 8 else 1)
                    f.box(x0 + slant, y, x1 + slant, y, (skin_dark if raised else skin) if bare and y > hem + 1 + bob else tone)
                foot = FEET - (1 if raised and x0 < 8 else 0)
                f.box(x0, foot, x1 + 1, foot, shade(shoes, 0.8) if raised else shoes)
            f.box(7, hem + 1 + bob, 9, hem + 1 + bob, legs_dark if not skirt else dark)
        for row in range(rows):
            y = top + row + bob
            belly = 1 if half == 4 and 1 <= row <= rows - 2 else 0
            f.box(left, y, right + belly, y, colour)
            f.put(left, y, dark)
            if row == rows - 1:
                f.box(left, y, right + belly, y, dark)
        if skirt:
            low = hem + 1 + bob + (1 if leg >= 2 else 0) + (1 if outfit in ("coat", "robe") and leg >= 3 else 0)
            for y in range(top + rows + bob, low + 1):
                f.box(left, y, right + 1, y, colour if outfit != "skirt" else legs)
                f.put(left, y, dark if outfit != "skirt" else legs_dark)
            f.box(left, low, right + 1, low, dark if outfit != "skirt" else legs_dark)
        f.box(7, top + bob, 9, top + bob, skin_dark) if False else None
        # The near arm swings forward and back.
        swing = (2 if lead else -2) if step else 0
        hand = top + bob + min(rows - 2, 3)
        swing //= 2
        for i, y in enumerate(range(top + bob + 1, hand + 1)):
            x = 7 + (swing if y >= hand - 1 else 0)
            sleeve = long_sleeves or i < 1
            f.box(x, y, x + 1, y, colour if sleeve else skin)
            f.put(x, y, dark if sleeve else skin_dark)
            f.put(x + 2, y, dark)
        x = 7 + swing
        f.box(x, hand, x + 1, hand, skin)
        f.put(x, hand, skin_dark)
        f.box(x, hand + 1, x + 1, hand + 1, dark)
        dress_side(f, spec, top + bob, left, right, rows, hem + bob)


def dress_front(f, spec, facing, top, left, right, rows, hem):
    """The details of an outfit seen from the front or the back."""
    outfit = spec.get("outfit", "tshirt")
    colour = spec["top"]
    dark = shade(colour, 0.72)
    detail = spec.get("detail", WHITE)
    front = facing == DOWN
    if outfit in ("jacket", "cardigan") and front:
        f.box(7, top + 1, 8, top + rows - 2, detail)
        f.put(6, top + 1, dark)
        f.put(9, top + 1, dark)
    elif outfit == "hoodie":
        if front:
            f.put(6, top + 1, WHITE)
            f.put(9, top + 1, WHITE)
            f.box(6, top + rows - 2, 9, top + rows - 2, dark)
        else:
            f.box(6, top, 9, top + 1, dark)
    elif outfit == "tracksuit":
        for x in (left - 2 if left > 2 else left - 1, right + 2 if right < 13 else right + 1):
            f.put(x, top, detail)
            f.put(x, top + 1, detail)
        if front:
            f.box(7, top + 1, 7, top + rows - 2, shade(colour, 0.55))
    elif outfit in ("coat",) and front:
        f.box(7, top + 1, 8, top + 2, detail)
        f.box(7, top + 3, 7, hem + 2, dark)
        f.put(right - 1, top + 3, detail)
    elif outfit == "robe" and front:
        f.box(7, top + 1, 7, hem + 2, dark)
        f.box(left, top + rows - 2, right, top + rows - 2, detail)
    elif outfit == "apron" or outfit == "apron_dress":
        if front:
            f.box(left + 1, top + 2, right - 1, hem + 1, detail)
            f.box(left + 1, hem + 1, right - 1, hem + 1, shade(detail, 0.8))
            f.put(left + 1, top + 1, detail)
            f.put(right - 1, top + 1, detail)
            f.box(7, top + 4, 8, top + 4, shade(detail, 0.8))
        else:
            f.box(left, top + rows - 2, right, top + rows - 2, detail)
            f.put(7, top + rows - 1, detail)
    elif outfit == "overalls":
        f.box(left + 1, top + 2, right - 1, top + rows - 1, spec["legs"])
        f.put(left + 1, top + 1, spec["legs"])
        f.put(right - 1, top + 1, spec["legs"])
        if front:
            f.put(left + 1, top + 2, (236, 200, 96))
            f.put(right - 1, top + 2, (236, 200, 96))
        for y in range(top, top + 2):
            for x in range(left - 2, right + 3):
                if f.has(x, y) and (x + y) % 2 == 0 and f.px[(x, y)] == colour:
                    f.put(x, y, shade(colour, 0.8))
    elif outfit == "uniform":
        f.box(left, top + rows - 2, right, top + rows - 2, (40, 40, 48))
        if front:
            f.put(8, top + rows - 2, (236, 200, 96))
            f.put(left + 1, top + 1, (236, 200, 96))
            f.box(7, top + 1, 8, top + 1, detail)
    elif outfit == "suit" and front:
        f.box(7, top + 1, 8, top + 2, WHITE)
        f.put(7, top + 1, detail)
        f.put(7, top + 2, detail)
        f.put(7, top + 3, detail)
        f.put(6, top + 2, dark)
        f.put(9, top + 2, dark)
    elif outfit == "vest":
        if front:
            f.box(7, top + 1, 8, top + rows - 2, detail)
        for x in (left, right):
            f.put(x, top + 2, shade(colour, 0.6))
    elif outfit == "kit":
        f.box(left, top + 2, right, top + 2, detail)
        if not front:
            f.box(7, top + 3, 8, top + 4, detail)
    elif outfit == "shawl":
        tone = detail
        for row in range(3):
            f.box(left - 1 + row, top + row, right + 1 - row, top + row, tone if row < 2 else shade(tone, 0.75))
        if front:
            f.box(7, top, 8, top, SKINS[spec.get("skin", "fair")][0])
            f.put(7, top + 3, shade(tone, 0.75))
            f.put(8, top + 4, shade(tone, 0.75))
    if "scarf" in spec.get("extras", ()):
        scarf = spec.get("scarf", (226, 85, 58))
        f.box(5, top, 10, top, scarf)
        if front:
            f.box(9, top + 1, 9, top + 3, shade(scarf, 0.8))
    if "pack" in spec.get("extras", ()):
        pack = spec.get("pack", (214, 64, 58))
        if front:
            for x in (left + 1, right - 1):
                f.box(x, top + 1, x, top + rows - 3, pack)
        else:
            f.box(left + 1, top + 1, right - 1, top + rows - 2, pack)
            f.box(left + 1, top + rows - 2, right - 1, top + rows - 2, shade(pack, 0.65))
            f.box(left + 2, top + 2, right - 2, top + 2, shade(pack, 1.25))
    if "binoculars" in spec.get("extras", ()) and front:
        f.box(7, top + 2, 8, top + 2, (50, 52, 64))
    if "bag" in spec.get("extras", ()):
        bag = spec.get("bag", (150, 104, 60))
        x = right + 2 if front else left - 2
        f.box(x - 1, top + rows - 1, x, top + rows, bag)
        f.put(x - 1, top + rows, shade(bag, 0.7))
        for i in range(rows - 1):
            if front and left + 1 + i <= right:
                f.put(right - i if i < 3 else right - 3, top + i, shade(bag, 0.7)) if i < 3 else None


def dress_side(f, spec, top, left, right, rows, hem):
    """The details of an outfit seen from the side; the figure faces right."""
    outfit = spec.get("outfit", "tshirt")
    colour = spec["top"]
    detail = spec.get("detail", WHITE)
    if outfit in ("apron", "apron_dress"):
        f.box(right - 1, top + 2, right, hem + 1, detail)
    elif outfit == "overalls":
        f.box(left + 1, top + 2, right, top + rows - 1, spec["legs"])
    elif outfit == "uniform":
        f.box(left, top + rows - 2, right, top + rows - 2, (40, 40, 48))
    elif outfit == "tracksuit":
        f.put(7, top + 1, detail)
        f.put(8, top + 1, detail)
    elif outfit == "kit":
        f.box(left, top + 2, right, top + 2, detail)
    elif outfit == "shawl":
        f.box(left, top, right, top + 1, detail)
        f.box(left + 1, top + 2, right - 1, top + 2, shade(detail, 0.75))
    elif outfit in ("jacket", "suit", "coat", "cardigan", "vest"):
        f.put(right, top + 1, detail)
        f.put(right, top + 2, detail)
    if "scarf" in spec.get("extras", ()):
        scarf = spec.get("scarf", (226, 85, 58))
        f.box(left, top, right, top, scarf)
        f.box(left - 1, top + 1, left - 1, top + 3, shade(scarf, 0.8))
    if "pack" in spec.get("extras", ()):
        pack = spec.get("pack", (214, 64, 58))
        f.box(left - 2, top + 1, left - 1, top + rows - 2, pack)
        f.box(left - 2, top + rows - 2, left - 1, top + rows - 2, shade(pack, 0.65))
        f.put(left - 2, top + 1, shade(pack, 1.25))
    if "bag" in spec.get("extras", ()):
        bag = spec.get("bag", (150, 104, 60))
        f.box(left, top + rows - 1, left + 2, top + rows, bag)
        f.box(left, top + rows, left + 2, top + rows, shade(bag, 0.7))


def draw_extras(f, spec, facing, frame, top):
    """What a person carries: a cane, a staff, a crook."""
    extras = spec.get("extras", ())
    wood = (124, 92, 70)
    for name, height in (("cane", 8), ("staff", 15), ("crook", 15)):
        if name not in extras:
            continue
        x = {DOWN: 14, UP: 1, RIGHT: 12}[facing] if facing != LEFT else 12
        if BUILDS[spec["build"]]["half"] == 4 and facing in (DOWN, UP):
            x = 15 if facing == DOWN else 0
        for y in range(FEET - height, FEET + 1):
            f.put(x, y, wood)
        if name == "cane":
            f.put(x - 1 if facing != UP else x + 1, FEET - height, wood)
        elif name == "crook":
            f.put(x - 1 if facing != UP else x + 1, FEET - height, wood)
            f.put(x - 2 if facing != UP else x + 2, FEET - height + 1, wood)
        else:
            f.put(x, FEET - height, (236, 200, 96))


def frame_of(spec, facing, frame):
    build = BUILDS[spec["build"]]
    height = build["head"][1]
    bob = 1 if frame in (1, 3) else 0
    body_top = FEET - build["leg"] - build["torso"]
    stoop = 1 if spec["build"] == "elder" else 0
    head_top = body_top - height + stoop
    side = RIGHT if facing == LEFT else facing
    f = Figure()
    draw_body(f, spec, side, frame, body_top, bob)
    lean = (1 if side == RIGHT else 0) + (1 if stoop and side == RIGHT else 0)
    draw_head(f, spec, side, head_top + bob, lean)
    draw_extras(f, spec, side, frame, body_top)
    return (f.mirrored() if facing == LEFT else f).image()


def sheet_of(spec):
    sheet = Image.new("RGBA", (4 * W, 4 * H), (0, 0, 0, 0))
    for facing in range(4):
        for frame in range(4):
            sheet.paste(frame_of(spec, facing, frame), (frame * W, facing * H))
    return sheet


BROWN, DARK, BLACK, GREY, WHITE_HAIR, BLONDE, RED, CHESTNUT = (
    (122, 78, 52), (84, 52, 40), (44, 40, 48), (176, 176, 184), (224, 224, 230), (232, 180, 80), (176, 84, 50), (150, 84, 50))
JEANS, NAVY, KHAKI, CHARCOAL = (60, 96, 170), (48, 60, 110), (150, 132, 96), (62, 62, 76)

## id -> the person. The first block keeps the ids the maps already use as `actor`; the second are
## people of their own, each the `actor` of one npc or a few.
CAST = {
    "chico": {"build": "slight", "hair": BROWN, "style": "spiky", "top": (30, 176, 164), "outfit": "hoodie", "legs": JEANS, "extras": ["pack"], "pack": (214, 64, 58), "shoes": (236, 236, 240)},
    "chica": {"build": "slight", "hair": DARK, "style": "ponytail", "top": (255, 206, 40), "outfit": "jacket", "legs": JEANS, "extras": ["pack"], "pack": (36, 150, 150), "shoes": (226, 85, 58)},
    "rival": {"build": "slight", "skin": "tan", "hair": BLACK, "style": "curly", "top": (104, 62, 160), "outfit": "tracksuit", "legs": (40, 40, 54), "shoes": WHITE},
    "tere": {"build": "heavy", "skin": "tan", "hair": GREY, "style": "bun", "hat": ("straw", (240, 206, 110)), "top": (204, 90, 80), "outfit": "overalls", "legs": (80, 130, 90), "shoes": (96, 68, 54)},
    "madre": {"build": "adult", "hair": CHESTNUT, "style": "long", "top": (232, 130, 150), "outfit": "cardigan", "legs": (110, 90, 150)},
    "abuelo": {"build": "elder", "hair": WHITE_HAIR, "style": "bald", "hat": ("boina", (70, 62, 66)), "top": (130, 150, 110), "outfit": "vest", "detail": (232, 228, 214), "legs": (110, 96, 80), "extras": ["cane", "moustache"]},
    "nina": {"build": "short", "hair": BLONDE, "style": "pigtails", "top": (240, 120, 170), "outfit": "dress", "legs": (150, 110, 200), "shoes": (226, 85, 58)},
    "vecino": {"build": "adult", "hair": BLACK, "style": "short", "top": (240, 150, 60), "legs": (70, 80, 110)},
    "guardia": {"build": "tall", "hair": DARK, "style": "short", "hat": ("cap", (40, 70, 52)), "top": (74, 110, 70), "outfit": "uniform", "legs": (58, 84, 56), "shoes": (36, 36, 44), "extras": ["badge"]},
    "vet": {"build": "adult", "hair": RED, "style": "ponytail", "top": WHITE, "outfit": "coat", "detail": (70, 170, 160), "legs": (70, 150, 150), "shoes": WHITE, "extras": ["glasses"]},
    "lider": {"build": "tall", "hair": (150, 60, 110), "style": "bun", "top": (120, 70, 150), "outfit": "robe", "detail": (240, 196, 80), "legs": (60, 50, 90), "extras": ["scarf"], "scarf": (240, 196, 80), "shoes": (60, 50, 90)},
    "tendero": {"build": "heavy", "hair": DARK, "style": "bald", "top": (90, 150, 200), "outfit": "apron", "detail": (240, 236, 220), "legs": (90, 84, 78), "extras": ["moustache"]},
    "revisor": {"build": "adult", "hair": BROWN, "style": "short", "hat": ("cap", (40, 58, 116)), "top": (48, 70, 130), "outfit": "uniform", "detail": (226, 85, 58), "legs": (40, 52, 96), "shoes": (36, 36, 44), "extras": ["badge"]},

    "nino": {"build": "short", "hair": BROWN, "style": "short", "top": (226, 85, 58), "legs": NAVY, "outfit": "shorts", "shoes": WHITE},
    "abuela": {"build": "elder", "hair": WHITE_HAIR, "style": "bun", "top": (110, 96, 140), "outfit": "shawl", "detail": (60, 60, 76), "legs": (70, 66, 80), "extras": ["glasses"]},
    "vecina": {"build": "heavy", "skin": "tan", "hair": BLACK, "style": "bob", "top": (60, 160, 120), "outfit": "dress", "legs": (60, 160, 120), "extras": ["bag"]},
    "joven": {"build": "tall", "hair": BLONDE, "style": "long", "top": (230, 236, 244), "legs": (196, 84, 110), "outfit": "skirt", "extras": ["bag"], "bag": (60, 96, 170)},
    "celadora": {"build": "adult", "skin": "brown", "hair": BLACK, "style": "bun", "top": (90, 170, 210), "legs": (90, 170, 210), "shoes": WHITE},
    "pescador": {"build": "heavy", "skin": "tan", "hair": GREY, "style": "short", "hat": ("bucket", (150, 140, 96)), "top": (96, 120, 84), "outfit": "vest", "detail": (220, 200, 150), "legs": (84, 96, 110), "extras": ["beard", "staff"], "shoes": (60, 90, 70)},
    "patinadora": {"build": "slight", "hair": RED, "style": "ponytail", "hat": ("helmet", (60, 170, 220)), "top": (250, 220, 70), "legs": (60, 60, 80), "outfit": "shorts", "shoes": (226, 85, 58)},
    "viajero": {"build": "tall", "skin": "brown", "hair": BLACK, "style": "short", "top": (196, 84, 60), "outfit": "jacket", "detail": (236, 226, 196), "legs": KHAKI, "extras": ["pack", "beard"], "pack": (70, 110, 90)},
    "luisin": {"build": "heavy", "skin": "tan", "hair": DARK, "style": "short", "top": (244, 244, 240), "detail": (250, 206, 70), "legs": (44, 56, 90), "shoes": (40, 36, 40), "extras": ["beard", "scarf"], "scarf": (40, 84, 200)},
    "corredor": {"build": "tall", "hair": BLONDE, "style": "short", "hat": ("headband", (226, 85, 58)), "top": (240, 240, 244), "outfit": "shorts", "legs": (36, 40, 60), "shoes": (140, 220, 80)},
    "corredora": {"build": "adult", "skin": "tan", "hair": DARK, "style": "ponytail", "hat": ("headband", (255, 206, 40)), "top": (240, 110, 150), "outfit": "shorts", "legs": (50, 50, 70), "shoes": (60, 200, 200)},
    "pastor": {"build": "adult", "skin": "tan", "hair": DARK, "style": "short", "hat": ("boina", (50, 50, 60)), "top": (232, 224, 200), "outfit": "vest", "detail": (120, 90, 64), "legs": (104, 84, 66), "extras": ["crook", "beard"]},
    "pajarera": {"build": "slight", "hair": CHESTNUT, "style": "bob", "hat": ("bucket", (120, 150, 100)), "top": (190, 200, 150), "outfit": "vest", "detail": (232, 228, 214), "legs": KHAKI, "extras": ["binoculars"]},
    "funcionario": {"build": "adult", "hair": GREY, "style": "bald", "top": (70, 76, 100), "outfit": "suit", "detail": (196, 60, 60), "legs": (56, 60, 80), "extras": ["glasses"], "shoes": (36, 36, 44)},
    "peregrino": {"build": "adult", "skin": "tan", "hair": BROWN, "style": "short", "hat": ("bucket", (196, 170, 120)), "top": (140, 110, 80), "outfit": "robe", "detail": (226, 85, 58), "legs": (110, 84, 60), "extras": ["staff", "beard", "pack"], "pack": (90, 110, 80)},
    "suplente": {"build": "slight", "skin": "brown", "hair": BLACK, "style": "short", "top": (240, 130, 40), "outfit": "kit", "detail": (36, 40, 60), "legs": (36, 40, 60), "shoes": (36, 36, 44)},
    "jubilado": {"build": "heavy", "hair": WHITE_HAIR, "style": "bald", "hat": ("cap", (120, 104, 84)), "top": (170, 80, 70), "outfit": "cardigan", "detail": (232, 228, 214), "legs": (96, 100, 110), "extras": ["glasses", "cane"]},
    "jubilada": {"build": "elder", "skin": "pale", "hair": (200, 190, 210), "style": "curly", "top": (90, 150, 170), "outfit": "cardigan", "detail": (240, 236, 220), "legs": (120, 100, 120), "extras": ["bag", "cane"]},
    "ciclista": {"build": "slight", "hair": BROWN, "style": "short", "hat": ("helmet", (226, 85, 58)), "top": (60, 110, 190), "outfit": "kit", "detail": (250, 220, 70), "legs": (36, 40, 60), "shoes": WHITE},
    "exploradora": {"build": "slight", "skin": "tan", "hair": BLACK, "style": "long", "hat": ("bucket", (214, 190, 130)), "top": (140, 180, 100), "outfit": "vest", "detail": (236, 226, 196), "legs": KHAKI, "extras": ["pack"], "pack": (176, 104, 60)},
    "aprendiz": {"build": "slight", "hair": BLONDE, "style": "short", "top": (150, 110, 180), "outfit": "apron", "detail": (240, 216, 150), "legs": (60, 50, 90), "extras": ["scarf"], "scarf": (240, 196, 80)},
    "aprendiza": {"build": "slight", "skin": "brown", "hair": BLACK, "style": "curly", "top": (150, 110, 180), "outfit": "apron_dress", "detail": (240, 216, 150), "legs": (150, 110, 180), "extras": ["scarf"], "scarf": (240, 196, 80)},
    "tendera": {"build": "adult", "hair": RED, "style": "bob", "hat": ("kerchief", (240, 236, 220)), "top": (70, 150, 130), "outfit": "apron_dress", "detail": (240, 236, 220), "legs": (70, 150, 130)},
    "tendero2": {"build": "tall", "skin": "tan", "hair": BLACK, "style": "short", "top": (110, 170, 90), "outfit": "apron", "detail": (240, 236, 220), "legs": (84, 80, 96), "extras": ["glasses"]},
    "veterinaria": {"build": "tall", "skin": "brown", "hair": BLACK, "style": "bun", "top": WHITE, "outfit": "coat", "detail": (70, 170, 160), "legs": (70, 150, 150), "shoes": WHITE},
    "obrero": {"build": "heavy", "skin": "tan", "hair": DARK, "style": "short", "hat": ("helmet", (250, 210, 60)), "top": (240, 130, 40), "outfit": "vest", "detail": (250, 240, 120), "legs": (70, 80, 110), "extras": ["beard"]},
    "senora": {"build": "heavy", "skin": "pale", "hair": (140, 70, 60), "style": "curly", "top": (160, 90, 150), "outfit": "dress", "legs": (160, 90, 150), "extras": ["bag"], "bag": (60, 60, 76)},
    "piraguista": {"build": "slight", "skin": "tan", "hair": BLONDE, "style": "short", "hat": ("headband", (240, 240, 244)), "top": (240, 130, 40), "outfit": "vest", "detail": (48, 60, 110), "legs": NAVY, "shoes": (90, 100, 120)},
    "chatarrero": {"build": "heavy", "skin": "tan", "hair": GREY, "style": "bald", "top": (240, 130, 40), "outfit": "vest", "detail": (250, 240, 120), "legs": (96, 120, 84), "extras": ["beard"], "shoes": (84, 60, 46)},
    "remero": {"build": "tall", "skin": "tan", "hair": DARK, "style": "short", "hat": ("headband", (240, 240, 244)), "top": (110, 180, 230), "outfit": "kit", "detail": (240, 240, 244), "legs": NAVY, "shoes": WHITE},
    "hortelana": {"build": "elder", "skin": "tan", "hair": GREY, "style": "bun", "hat": ("straw", (240, 206, 110)), "top": (90, 130, 200), "outfit": "apron_dress", "detail": (60, 120, 80), "legs": (70, 80, 110), "shoes": (60, 120, 80)},
    "soldadora": {"build": "adult", "skin": "brown", "hair": DARK, "style": "bun", "hat": ("headband", (70, 72, 86)), "top": (222, 176, 60), "outfit": "apron", "detail": (132, 86, 56), "legs": CHARCOAL, "shoes": (60, 50, 46)},
    "chaval": {"build": "short", "skin": "brown", "hair": BLACK, "style": "curly", "top": (90, 190, 120), "legs": JEANS, "extras": ["pack"], "pack": (240, 196, 80)},
    "chavala": {"build": "short", "skin": "tan", "hair": DARK, "style": "bob", "top": (250, 160, 60), "outfit": "skirt", "legs": (90, 110, 190)},
    "maquetista": {"build": "adult", "hair": GREY, "style": "short", "top": (96, 124, 72), "outfit": "jacket", "legs": (120, 84, 56), "shoes": (96, 68, 54), "extras": ["glasses", "beard"]},
    "amaya": {"build": "slight", "hair": (176, 124, 78), "style": "long", "top": (232, 140, 170), "legs": (96, 150, 96), "shoes": (110, 84, 62)},
    "ruben": {"build": "slight", "hair": (176, 124, 78), "style": "spiky", "top": (214, 52, 48), "legs": (140, 180, 220), "shoes": (40, 110, 220)},
    "bruno": {"build": "short", "hair": BROWN, "style": "short", "top": (150, 195, 232), "legs": (214, 196, 160), "shoes": (50, 50, 60)},
    "emma": {"build": "slight", "hair": (176, 124, 78), "style": "bob", "top": (52, 52, 62), "legs": (52, 52, 62), "shoes": (240, 110, 160)},
    "gabriel": {"build": "short", "hair": (176, 124, 78), "style": "short", "top": (150, 195, 232), "legs": (214, 196, 160), "shoes": (50, 50, 60)},
    "amparo": {"build": "adult", "hair": GREY, "style": "bob", "top": (44, 62, 110), "legs": (130, 130, 140), "shoes": (60, 50, 50)},
    "fulgencio": {"build": "adult", "hair": WHITE_HAIR, "style": "bald", "top": (170, 80, 70), "outfit": "jacket", "legs": CHARCOAL, "shoes": (30, 30, 36), "extras": ["glasses", "moustache"]},
    "casimiro": {"build": "heavy", "skin": "tan", "hair": GREY, "style": "short", "hat": ("cap", (110, 84, 62)), "top": (236, 226, 196), "outfit": "overalls", "legs": (80, 110, 170), "shoes": (176, 160, 116)},
    "arturo": {"build": "short", "hair": (122, 78, 52), "style": "short", "top": (40, 52, 100), "legs": (130, 130, 140), "shoes": (244, 244, 240)},
    "reme": {"build": "adult", "skin": "tan", "hair": GREY, "style": "bob", "hat": ("bucket", (110, 130, 84)), "top": (176, 160, 116), "outfit": "vest", "detail": (236, 226, 196), "legs": (60, 100, 66), "shoes": (60, 120, 80), "extras": ["binoculars"]},
    "primo_ruben": {"build": "adult", "hair": BLACK, "style": "bun", "top": (236, 226, 196), "legs": JEANS, "shoes": (110, 84, 62), "extras": ["beard"]},
    "primo_fabio": {"build": "adult", "skin": "tan", "hair": BLACK, "style": "curly", "top": (30, 30, 36), "outfit": "hoodie", "legs": CHARCOAL, "shoes": WHITE},
    "sereno": {"build": "tall", "hair": GREY, "style": "short", "hat": ("cap", (40, 44, 60)), "top": (40, 52, 100), "outfit": "greatcoat", "legs": (40, 40, 54), "shoes": (30, 30, 36), "extras": ["moustache"]},
    "fermin": {"build": "heavy", "hair": DARK, "style": "short", "hat": ("helmet", WHITE), "top": CHARCOAL, "outfit": "suit", "detail": (196, 60, 60), "legs": CHARCOAL, "shoes": (30, 30, 36)},
    "marga": {"build": "adult", "skin": "pale", "hair": BROWN, "style": "bun", "top": (150, 60, 110), "outfit": "cardigan", "legs": (130, 130, 140), "shoes": (30, 30, 36), "extras": ["glasses"]},
    "elvira": {"build": "adult", "skin": "tan", "hair": CHESTNUT, "style": "ponytail", "top": (60, 100, 66), "outfit": "vest", "detail": (236, 226, 196), "legs": (176, 160, 116), "shoes": (110, 84, 62)},
    "presidente": {"build": "adult", "hair": WHITE_HAIR, "style": "short", "top": (40, 40, 54), "outfit": "suit", "detail": (150, 60, 110), "legs": (40, 40, 54), "shoes": (30, 30, 36), "extras": ["moustache"]},
    "javi": {"build": "adult", "skin": "tan", "hair": BLACK, "style": "short", "top": (236, 110, 96), "outfit": "shorts", "legs": NAVY, "shoes": WHITE, "extras": ["moustache"]},
    "diego": {"build": "tall", "hair": DARK, "style": "short", "top": NAVY, "outfit": "shorts", "legs": (236, 226, 196), "shoes": WHITE, "extras": ["beard"]},
    "manu": {"build": "adult", "hair": BROWN, "style": "bob", "top": (200, 200, 208), "outfit": "shorts", "legs": (30, 30, 36), "shoes": (236, 226, 196), "extras": ["beard"]},
    "candela": {"build": "heavy", "hair": CHESTNUT, "style": "bun", "hat": ("kerchief", WHITE), "top": (176, 76, 66), "outfit": "apron", "detail": WHITE, "legs": (110, 84, 62), "shoes": (96, 68, 54)},
}


def main(args):
    out = ROOT / "assets" / "actors"
    sheets = {name: sheet_of(spec) for name, spec in CAST.items()}
    if "--sheet" in args:
        # Everyone facing the four ways, standing and in a step, on grass green, four times the size.
        names = list(sheets)
        across = 5
        cell = (W * 6 + 6, H + 2)
        board = Image.new("RGBA", (across * cell[0], -(-len(names) // across) * cell[1]), (104, 168, 88, 255))
        for i, name in enumerate(names):
            ox, oy = (i % across) * cell[0], (i // across) * cell[1]
            for j, (facing, frame) in enumerate(((DOWN, 0), (DOWN, 1), (RIGHT, 0), (RIGHT, 1), (UP, 0), (LEFT, 3))):
                piece = sheets[name].crop((frame * W, facing * H, frame * W + W, facing * H + H))
                board.alpha_composite(piece, (ox + j * W + 3, oy + 1))
        board.resize((board.width * 4, board.height * 4), Image.NEAREST).save(args[args.index("--sheet") + 1])
    print(out, len(sheets))


if __name__ == "__main__":
    main(sys.argv[1:])
