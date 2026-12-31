"""Builds assets/soldiers/<name>.glb: the squad's soldiers, designed for the chase camera (behind and
above), where the back and the top of the head are all the player sees.

Every shape is made here, from lathes, tubes and rounded boxes; only the skeleton and its clips come
from KayKit's Rogue_Hooded.glb (Kay Lousberg, CC0), pinned in assets/models/models.txt and fetched by
scripts/engine-assets.sh. One mesh, one material, no texture:
- vertex colour: the part's own colour (or a grey for a part in the squad's colour) with the soft
  shade of its creases and of its lower half baked in;
- UV.x: 1 where the squad's colour goes, 0 elsewhere;
- UV.y: how it shines: 0 cloth, 0.08 bare wood and 0.2 trim (white, the game paints
  both), 0.3 silk, 0.5 plastic or enamel, 0.6 lacquer with one long
  streak, 1 metal (view/toy.gdshader).
Running_A carries the weapon level at the right side instead of trailing it, so it is seen from
behind; the other clips are KayKit's own.

Usage (repo root):
    /Applications/Blender.app/Contents/MacOS/Blender -b -P engine/summandos/tools/blender/soldiers.py
    ... -- trooper      builds only that one
"""

import math
import os
import sys

import bpy
from mathutils import Euler, Matrix, Vector
from mathutils.bvhtree import BVHTree

GAME = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SOURCE = os.path.join(GAME, "assets", "models", "Rogue_Hooded.glb")
OUT = os.path.join(GAME, "assets", "soldiers")
CLIPS = ["Running_A", "2H_Ranged_Shooting", "Cheer"]
# Clips are sampled at this rate: KayKit's lengths are whole numbers of frames at it.
FPS = 30
# How far the carried weapon bobs while running, in degrees.
CARRY_BOB = 5.0
# Bones that move vertices or carry them; the rig's IK helpers stay out of the game.
BONES = ["root", "hips", "spine", "chest", "head"] + [
    f"{bone}.{side}" for side in "lr" for bone in
    ("upperarm", "lowerarm", "wrist", "hand", "handslot", "upperleg", "lowerleg", "foot", "toes")]

CLOTH, BARE, TRIM, SILK, PLASTIC, LACQUER, METAL = 0.0, 0.08, 0.2, 0.3, 0.5, 0.6, 1.0


def paint(code: str, shine: float = CLOTH) -> tuple:
    """A material with its own colour, `code` in sRGB hex."""
    channels = [int(code[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    linear = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in channels]
    return (*linear, 0.0, shine)


def squad(tone: float = 1.0, shine: float = PLASTIC) -> tuple:
    """A material in the squad's colour, `tone` times as light."""
    return (tone, tone, tone, 1.0, shine)


STEEL = paint("A9BAD3", METAL)
DARK_STEEL = paint("6C7A96", METAL)
GOLD = paint("FFB92E", METAL)
CREAM = paint("FFF1D2", PLASTIC)
CANVAS = paint("DDA45C")
CANVAS_DARK = paint("A8693A")
LEATHER = paint("6B3B22", PLASTIC)
DARK = paint("33242B", PLASTIC)
SKIN = paint("F7C59B")
WOOD = paint("B8703A", PLASTIC)
EYE = paint("1B1420", PLASTIC)


class Soldier:
    """The parts of one figure, gathered into a single list of vertices and faces."""

    def __init__(self) -> None:
        self.points, self.weights, self.faces, self.paints = [], [], [], []
        # The object each face ends up in, "" for the body: what comes next goes to `part`.
        self.part, self.parts, self.homes = "", [], []
        # Whether it stands on the ground, which darkens its foot.
        self.grounded = True

    def add(self, points: list, faces: list, paints, bone, place: Matrix = Matrix()) -> None:
        """`paints` is one material or one per face; `bone` a name or a function of a rest position
        that returns {bone: weight}."""
        base = len(self.points)
        placed = [place @ Vector(p) for p in points]
        self.points += placed
        self.weights += [bone(p) if callable(bone) else {bone: 1.0} for p in placed]
        self.homes += [self.part] * len(placed)
        flip = place.determinant() < 0
        for i, face in enumerate(faces):
            face = tuple(base + v for v in face)
            self.faces.append(face[::-1] if flip else face)
            self.parts.append(self.part)
            self.paints.append(paints[i] if isinstance(paints, list) else paints)

    def lathe(self, profile: list, sides: int, paints, bone, place: Matrix = Matrix(), squash=(1.0, 1.0),
              turn: float = 0.0) -> None:
        """`profile` [(radius, z)] from bottom to top turned round z; a radius of 0 closes an end.
        `paints` one, or one per band, each a material or a function of the angle that returns one."""
        points, rings = [], []
        for n, (radius, z) in enumerate(profile):
            if radius <= 0.0:
                rings.append([len(points)])
                points.append((0.0, 0.0, z))
                continue
            rings.append(list(range(len(points), len(points) + sides)))
            for i in range(sides):
                angle = turn + math.tau * i / sides
                points.append((radius * math.cos(angle) * squash[0], radius * math.sin(angle) * squash[1], z))
        faces, colours = [], []
        for n in range(len(rings) - 1):
            low, high = rings[n], rings[n + 1]
            colour = paints[n] if isinstance(paints, list) else paints
            for i in range(sides):
                j = (i + 1) % sides
                if len(low) == 1:
                    faces.append((low[0], high[j], high[i]))
                elif len(high) == 1:
                    faces.append((low[i], low[j], high[0]))
                else:
                    faces.append((low[i], low[j], high[j], high[i]))
                colours.append(colour(turn + math.tau * (i + 0.5) / sides) if callable(colour) else colour)
        self.add(points, faces, colours, bone, place)

    def ball(self, centre, radii, paints, bone, sides: int = 8, rings: int = 5, place: Matrix = Matrix()) -> None:
        profile = [(math.sin(math.pi * i / rings), -math.cos(math.pi * i / rings)) for i in range(rings + 1)]
        profile[0], profile[-1] = (0.0, -1.0), (0.0, 1.0)
        self.lathe(profile, sides, paints, bone,
                   place @ Matrix.Translation(centre) @ Matrix.Diagonal((*radii, 1.0)))

    def box(self, centre, size, bevel: float, paints, bone, place: Matrix = Matrix()) -> None:
        """A box with every edge cut by `bevel`: rounded once its normals are averaged. `paints` is
        one material, or a function of a face's centre in the box's own space (-1 to 1)."""
        half = [s / 2 for s in size]
        points, index = [], {}
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1):
                    sign = (sx, sy, sz)
                    for axis in range(3):
                        index[sign, axis] = len(points)
                        points.append(tuple(sign[a] * (half[a] - (0 if a == axis else bevel)) for a in range(3)))
        faces = []
        for axis in range(3):
            b, c = (axis + 1) % 3, (axis + 2) % 3
            for s in (-1, 1):
                ring = []
                for t, u in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                    sign = [0, 0, 0]
                    sign[axis], sign[b], sign[c] = s, t, u
                    ring.append(index[tuple(sign), axis])
                faces.append(ring if s > 0 else ring[::-1])
            for t in (-1, 1):
                for u in (-1, 1):
                    ends = []
                    for s in (-1, 1):
                        sign = [0, 0, 0]
                        sign[axis], sign[b], sign[c] = s, t, u
                        ends.append(tuple(sign))
                    ring = [index[ends[0], b], index[ends[1], b], index[ends[1], c], index[ends[0], c]]
                    faces.append(ring)
        for sign in {key[0] for key in index}:
            faces.append([index[sign, 0], index[sign, 1], index[sign, 2]])
        # Every face of a box round the origin looks away from it.
        outward = []
        for face in faces:
            a, b, c = (Vector(points[i]) for i in face[:3])
            middle = sum((Vector(points[i]) for i in face), Vector()) / len(face)
            outward.append(face if (b - a).cross(c - a).dot(middle) > 0 else face[::-1])
        if callable(paints):
            paints = [paints(sum((Vector(points[i]) for i in f), Vector()) / len(f)) for f in outward]
        self.add(points, outward, paints, bone, place @ Matrix.Translation(centre))

    def tube(self, path: list, radii: list, sides: int, paints, bone, side=Vector((1, 0, 0)), place: Matrix = Matrix()) -> None:
        """A closed tube along `path`; `radii` a (across, thick) pair per point, across being along
        `side`. `paints` one, or one per stretch (the caps take the end stretches')."""
        path = [Vector(p) for p in path]
        points, faces, colours = [], [], []
        for n, point in enumerate(path):
            along = (path[min(n + 1, len(path) - 1)] - path[max(n - 1, 0)]).normalized()
            across = (side - along * side.dot(along)).normalized()
            out = along.cross(across)
            for i in range(sides):
                angle = math.tau * i / sides
                points.append(point + across * math.cos(angle) * radii[n][0] + out * math.sin(angle) * radii[n][1])
        stretches = paints if isinstance(paints, list) else [paints] * (len(path) - 1)
        for n in range(len(path) - 1):
            for i in range(sides):
                j = (i + 1) % sides
                faces.append((n * sides + i, n * sides + j, (n + 1) * sides + j, (n + 1) * sides + i))
                colours.append(stretches[n])
        faces += [tuple(reversed(range(sides))), tuple(range((len(path) - 1) * sides, len(path) * sides))]
        colours += [stretches[0], stretches[-1]]
        self.add(points, faces, colours, bone, place)

    def sheet(self, rows: list, thickness: float, paints: list, bone) -> None:
        """A closed cloth: `rows` of points from top to bottom, doubled `thickness` towards the body
        (-y), one material per row of faces."""
        columns = len(rows[0])
        points = [Vector(p) for row in rows for p in row]
        points += [p - Vector((0, thickness, 0)) for p in points]
        back = len(rows) * columns
        faces, colours = [], []
        for r in range(len(rows) - 1):
            for c in range(columns - 1):
                a, b = r * columns + c, r * columns + c + 1
                faces += [(b, a, a + columns, b + columns), (back + a, back + b, back + b + columns, back + a + columns)]
                colours += [paints[r]] * 2
            for c, flip in ((0, False), (columns - 1, True)):
                a = r * columns + c
                face = (a, back + a, back + a + columns, a + columns)
                faces.append(face[::-1] if flip else face)
                colours.append(paints[r])
        for r, flip in ((0, True), (len(rows) - 1, False)):
            for c in range(columns - 1):
                a = r * columns + c
                face = (a, back + a, back + a + 1, a + 1)
                faces.append(face[::-1] if flip else face)
                colours.append(paints[min(r, len(rows) - 2)])
        self.add(points, faces, colours, bone)

    def limbs(self, sleeve, glove, trousers, boot, arm=0.135, leg=0.15, hand=0.17) -> None:
        """Arms along x in the rest pose and legs with big boots."""
        for s, side in ((1, "l"), (-1, "r")):
            def bend(p, side=side):
                share = min(1.0, max(0.0, (abs(p.x) - 0.38) / 0.15))
                return {f"upperarm.{side}": 1.0 - share, f"lowerarm.{side}": share}
            self.tube([(s * 0.2, 0, 1.09), (s * 0.45, 0, 1.107), (s * 0.72, 0, 1.107)],
                      [(arm, arm), (arm * 1.02, arm * 1.02), (arm * 0.95, arm * 0.95)], 7, sleeve, bend, Vector((0, 0, 1)))
            self.ball((s * 0.84, 0, 1.09), (hand * 1.1, hand, hand), glove, f"hand.{side}", 7, 4)

            def knee(p, side=side):
                share = min(1.0, max(0.0, (0.36 - p.z) / 0.12))
                return {f"upperleg.{side}": 1.0 - share, f"lowerleg.{side}": share}
            self.tube([(s * 0.18, 0, 0.56), (s * 0.18, 0, 0.3), (s * 0.18, 0.01, 0.14)],
                      [(leg, leg), (leg, leg), (leg * 0.7, leg * 0.7)], 7, trousers, knee)
            self.boot((s * 0.19, -0.07, 0.0), boot, f"foot.{side}")

    def boot(self, centre, colour, bone) -> None:
        """A chunky boot, longer to the front, flat on the ground at `centre`."""
        self.lathe([(0.0, 0.0), (0.9, 0.0), (1.0, 0.07), (0.82, 0.2), (0.0, 0.29)], 8, colour, bone,
                   Matrix.Translation(centre) @ Matrix.Diagonal((0.175, 0.28, 1.0, 1.0)))

    def eyes(self, y: float, z: float, apart: float, size: float, paints=EYE) -> None:
        for s in (-1, 1):
            self.ball((s * apart, y, z), (size, size * 0.45, size * 1.45), paints, "head", 6, 4)
            if paints == EYE:
                # The glint that brings them to life, on the same side of both.
                self.ball((s * apart - size * 0.3, y - size * 0.42, z + size * 0.6), (size * 0.34, size * 0.16, size * 0.42),
                          paint("FFFFFF"), "head", 4, 3)


def torso(p: Vector) -> dict:
    """The body bends smoothly from hips to chest."""
    if p.z < 0.75:
        share = min(1.0, max(0.0, (p.z - 0.5) / 0.25))
        return {"hips": 1.0 - share, "spine": share}
    share = min(1.0, (p.z - 0.75) / 0.25)
    return {"spine": 1.0 - share, "chest": share}


def cape_weight(p: Vector) -> dict:
    share = min(0.6, max(0.0, (1.05 - p.z) * 1.1))
    return {"chest": 1.0 - share, "hips": share}


def in_hand() -> Matrix:
    """From a weapon's own space (x forward, y up, z to the soldier's right) to the right hand's place
    in the rest pose, where the arm points sideways."""
    return Matrix(((-1, 0, 0, -0.883), (0, -1, 0, 0), (0, 0, 1, 1.049), (0, 0, 0, 1)))


def trooper() -> Soldier:
    """A round-helmet toy trooper: glossy dome with a brass comb, a fat canvas pack with a bedroll
    and a shiny mess tin, and a brass-belled pop-gun on the shoulder."""
    s = Soldier()
    s.lathe([(0.0, 0.42), (0.36, 0.44), (0.43, 0.62), (0.43, 0.74), (0.40, 0.98), (0.27, 1.2), (0.0, 1.26)], 10,
            [LEATHER, squad(0.62, CLOTH), LEATHER, squad(0.72, CLOTH), squad(0.72, CLOTH), squad(0.72, CLOTH)], torso, squash=(1, 0.86))
    s.limbs(squad(0.72, CLOTH), CREAM, CANVAS_DARK, LEATHER)
    # Head and helmet, tipped back so the face shows from the front.
    s.ball((0, -0.05, 1.52), (0.52, 0.5, 0.38), SKIN, "head", 12, 4)
    s.eyes(-0.55, 1.47, 0.18, 0.07)
    tip = Matrix.Translation((0, 0, 1.6)) @ Matrix.Rotation(math.radians(-15), 4, "X")
    s.lathe([(0.52, -0.02), (0.7, -0.06), (0.735, 0.03), (0.645, 0.09), (0.64, 0.24), (0.56, 0.48), (0.36, 0.67), (0.0, 0.75)], 16,
            [DARK, STEEL, STEEL, squad(), squad(), squad(), squad()], "head", tip)
    arc = [math.radians(a) for a in range(-12, 212, 22)]
    ridge, width = [], 0.115
    for angle in arc:
        out = Vector((0, -math.cos(angle) * 0.675, 0.09 + math.sin(angle) * 0.7))
        ridge.append(out)
    s.tube(ridge, [(width, 0.075)] * len(ridge), 6, GOLD, "head", place=tip)
    # Goggles pushed up on the front.
    for side in (-1, 1):
        s.lathe([(0.15, 0.0), (0.16, 0.08), (0.11, 0.1), (0.0, 0.08)], 8, [GOLD, GOLD, DARK], "head",
                tip @ Matrix.Translation((side * 0.19, -0.58, 0.27)) @ Matrix.Rotation(math.radians(72), 4, "X"))
    # Pack, bedroll and mess tin.
    s.box((0, 0.56, 0.92), (0.74, 0.46, 0.62), 0.1, CANVAS, "chest")
    s.box((0, 0.6, 1.17), (0.8, 0.52, 0.2), 0.07, CANVAS_DARK, "chest")
    s.tube([(-0.5, 0.72, 1.36), (-0.44, 0.72, 1.36), (0.44, 0.72, 1.36), (0.5, 0.72, 1.36)],
           [(0.1, 0.1), (0.15, 0.15), (0.15, 0.15), (0.1, 0.1)], 9, [LEATHER, paint("E3BE82"), LEATHER], "chest", Vector((0, 0, 1)))
    s.lathe([(0.2, 0.0), (0.21, 0.05), (0.14, 0.09), (0.0, 0.1)], 9, STEEL, "chest",
            Matrix.Translation((0, 0.78, 0.86)) @ Matrix.Rotation(math.radians(-90), 4, "X"))
    # The pop-gun: a fat tube beside the head, its bell to the back.
    gun = in_hand() @ Matrix.Translation((0, 0.36, 0.4)) @ Matrix.Rotation(math.radians(90), 4, "Y")
    s.lathe([(0.0, -0.6), (0.24, -0.8), (0.33, -0.8), (0.19, -0.48), (0.19, 0.42), (0.26, 0.44), (0.26, 0.64), (0.17, 0.64), (0.0, 0.5)], 9,
            [DARK, GOLD, GOLD, DARK_STEEL, GOLD, GOLD, GOLD, DARK], "handslot.r", gun)
    s.box((0.02, 0.1, 0.2), (0.12, 0.4, 0.14), 0.03, LEATHER, "handslot.r", in_hand())
    return s


def plume() -> Soldier:
    """A little knight-archer: mirror-bright helmet, gold trim, a big plume and a short cape in the
    squad's colour, and a wide crossbow."""
    s = Soldier()
    s.lathe([(0.0, 0.42), (0.38, 0.44), (0.44, 0.62), (0.42, 0.72), (0.40, 0.98), (0.28, 1.2), (0.0, 1.26)], 10,
            [DARK_STEEL, squad(0.7, CLOTH), GOLD, STEEL, STEEL, STEEL], torso, squash=(1, 0.86))
    s.limbs(DARK_STEEL, LEATHER, DARK, STEEL)
    def slot(angle: float) -> tuple:
        """The opening he looks out of, across the front of the helmet."""
        return DARK if math.sin(angle) < math.sin(math.radians(-32)) else STEEL
    s.lathe([(0.40, 1.22), (0.60, 1.26), (0.635, 1.39), (0.645, 1.45), (0.645, 1.67), (0.58, 1.92), (0.38, 2.13), (0.0, 2.23)], 16,
            [DARK, GOLD, STEEL, slot, STEEL, STEEL, STEEL], "head", turn=math.radians(11.25))
    s.eyes(-0.645, 1.56, 0.17, 0.07, CREAM)
    s.tube([(0, -0.65, 1.66), (0, -0.57, 1.95), (0, -0.33, 2.17)], [(0.075, 0.05)] * 3, 5, GOLD, "head")
    path = [(0, -0.30, 2.14), (0, -0.26, 2.38), (0, -0.1, 2.57), (0, 0.16, 2.66), (0, 0.44, 2.62), (0, 0.7, 2.46), (0, 0.88, 2.2), (0, 0.94, 1.92)]
    s.tube(path, [(0.08, 0.08), (0.15, 0.15), (0.2, 0.21), (0.235, 0.25), (0.245, 0.25), (0.22, 0.22), (0.15, 0.15), (0.02, 0.02)], 8,
           [GOLD] + [squad(tone, SILK) for tone in (0.95, 1.05, 0.85, 1.1, 0.88, 1.2)], "head")
    for side, name in ((1, "l"), (-1, "r")):
        s.lathe([(0.24, -0.1), (0.28, -0.08), (0.27, 0.0), (0.17, 0.14), (0.0, 0.18)], 9, [GOLD, GOLD, STEEL, STEEL], f"upperarm.{name}",
                Matrix.Translation((side * 0.4, 0, 1.17)) @ Matrix.Rotation(math.radians(side * 24), 4, "Y"))
    rows = []
    for t in (0.0, 0.35, 0.82, 1.0):
        half = 0.33 + 0.27 * t
        row = []
        for c in range(5):
            u = c / 2 - 1
            row.append((-u * half, 0.42 + 0.32 * t - 0.12 * u * u + (0.07 if c % 2 else 0.0) * t, 1.22 - 0.78 * t))
        rows.append(row)
    s.sheet(rows, 0.05, [squad(0.9, CLOTH), squad(0.9, CLOTH), GOLD], cape_weight)
    wide_crossbow(s, WOOD, LEATHER, GOLD)
    return s


def wide_crossbow(s: Soldier, stock, limbs, trim) -> None:
    """A wide toy crossbow held level, its bow well out past the head."""
    hand = in_hand()
    s.box((0.12, 0.07, 0.1), (1.0, 0.15, 0.15), 0.04, stock, "handslot.r", hand)
    s.box((-0.4, 0.04, 0.1), (0.2, 0.26, 0.17), 0.05, stock, "handslot.r", hand)
    s.tube([(0.16, 0.16, -0.5), (0.46, 0.16, -0.26), (0.56, 0.16, 0.15), (0.46, 0.16, 0.56), (0.16, 0.16, 0.84)],
           [(0.07, 0.07), (0.11, 0.09), (0.13, 0.1), (0.11, 0.09), (0.07, 0.07)], 6, limbs, "handslot.r", Vector((1, 0, 0)), hand)
    for z in (-0.52, 0.88):
        s.ball((0.13, 0.16, z), (0.12, 0.12, 0.12), trim, "handslot.r", 6, 4, hand)
    s.tube([(-0.1, 0.19, 0.1), (0.62, 0.19, 0.1), (0.82, 0.19, 0.1)], [(0.035, 0.035), (0.035, 0.035), (0.004, 0.004)], 5,
           [CREAM, trim], "handslot.r", Vector((0, 0, 1)), hand)


def hexagon(radius: float, z: float, cut: float = 0.2) -> list:
    """Twelve points: a hexagon with a flat to the front and back and its corners cut."""
    points = []
    for k in range(6):
        here, before, after = (Vector((math.cos(math.radians(60 * k + d)), math.sin(math.radians(60 * k + d))))
                               for d in (0, -60, 60))
        for other in (before, after):
            p = (here * (1 - cut) + other * cut) * radius
            points.append((p.x, p.y, z))
    return points


def prism(s: Soldier, rings: list, paints: list, bone, place: Matrix = Matrix(), bottom=None, top=None) -> None:
    """Rings of equal length joined from bottom to top, one material per band."""
    sides = len(rings[0])
    points = [p for ring in rings for p in ring]
    faces, colours = [], []
    for n in range(len(rings) - 1):
        for i in range(sides):
            j = (i + 1) % sides
            faces.append((n * sides + i, n * sides + j, (n + 1) * sides + j, (n + 1) * sides + i))
            colours.append(paints[n])
    if bottom:
        faces.append(tuple(reversed(range(sides))))
        colours.append(bottom)
    if top:
        faces.append(tuple(range(len(points) - sides, len(points))))
        colours.append(top)
    s.add(points, faces, colours, bone, place)


def crossbow(s: Soldier, bone: str, place: Matrix) -> None:
    """A ruler across a wooden stock, a sharpened pencil for a bolt."""
    ruler = paint("FFD33D", PLASTIC)
    s.box((0.1, 0.05, 0.14), (0.95, 0.15, 0.2), 0.04, WOOD, bone, place)
    s.box((0.5, 0.18, 0.36), (0.3, 0.08, 1.5), 0.025, ruler, bone, place)
    for k in range(5):
        s.box((0.44 if k % 2 else 0.47, 0.225, 0.36 + (k - 2) * 0.28), (0.12 if k % 2 else 0.18, 0.02, 0.06), 0.008, DARK, bone, place)
    s.tube([(-0.2, 0.25, 0.14), (0.62, 0.25, 0.14), (0.84, 0.25, 0.14)], [(0.07, 0.07), (0.07, 0.07), (0.01, 0.01)], 6,
           [squad(1.0), paint("FFFFFF", BARE)], bone, Vector((0, 0, 1)), place)


def stapler(s: Soldier, bone: str, place: Matrix) -> None:
    """A chunky stapler pointing along x, its jaw a little open."""
    red, dark = paint("F0503C", LACQUER), paint("4A3440", PLASTIC)
    s.box((0.08, -0.12, 0), (1.25, 0.1, 0.34), 0.03, dark, bone, place)
    s.box((0.56, -0.05, 0), (0.24, 0.06, 0.24), 0.02, STEEL, bone, place)
    s.box((-0.42, 0.05, 0), (0.28, 0.34, 0.3), 0.05, dark, bone, place)
    jaw = place @ Matrix.Translation((-0.45, 0.12, 0)) @ Matrix.Rotation(math.radians(9), 4, "Z")
    s.box((0.55, 0.02, 0), (1.12, 0.1, 0.24), 0.02, STEEL, bone, jaw)
    s.box((0.5, 0.15, 0), (1.2, 0.2, 0.36), 0.08, red, bone, jaw)
    s.box((1.1, 0.06, 0), (0.12, 0.22, 0.3), 0.03, STEEL, bone, jaw)


def pen(s: Soldier, bone: str, place: Matrix) -> None:
    """A fat click pen along x, used as a blowpipe: the wide mouth in front, the button behind."""
    navy, white = paint("4257C9", LACQUER), paint("FFF6E6", PLASTIC)
    turn = place @ Matrix.Rotation(math.radians(90), 4, "Y")
    s.lathe([(0.0, -0.78), (0.075, -0.78), (0.075, -0.58), (0.15, -0.56), (0.17, -0.1), (0.17, 0.02), (0.18, 0.5), (0.13, 0.74), (0.17, 0.8), (0.17, 0.9),
             (0.11, 0.9), (0.09, 0.7), (0.0, 0.7)], 9,
            [GOLD, GOLD, GOLD, navy, white, navy, GOLD, GOLD, GOLD, DARK, DARK, DARK], bone, turn)
    s.box((-0.3, 0.2, 0), (0.56, 0.05, 0.09), 0.015, GOLD, bone, place)


# The pencil's build: half its width, where its barrel ends and the height of its tip, whose angle is 55 degrees; how
# far up its cone the paint ends (at a scallop's dip and at its crest) and the lead begins, as shares.
BARREL, NECK = 0.67, 2.2
TIP = NECK + BARREL * 0.93 / math.tan(math.radians(27.5))
DIP, CREST, LEAD = 0.13, 0.3, 0.71
# The rubber and the ferrule, which the game paints over in a big crowd (toy.gdshader).
RUBBER_BAND, METAL_BAND = 0.35, 0.9


def pencil() -> Soldier:
    """A pencil on short legs: a long lacquered barrel with a light facet down its back, scallops where the
    sharpener stopped, a cone of pale wood and a sharp lead; a gold ferrule for a belt and a pink rubber below it. Its
    face and its three weapons are parts of their own: a crowd seen from behind leaves the face out, and each
    soldier carries one weapon. `far` is the whole of it in few triangles, for the ranks of a big crowd."""
    s = Soldier()
    # White here: the game paints them, whatever stands out beside the squad (SummandosSoldiers).
    wood, trim = paint("FFFFFF", BARE), paint("FFFFFF", TRIM)
    rubber, gold, old_gold = paint("FF7F9C", RUBBER_BAND), paint("FFB92E", METAL_BAND), paint("C97F16", METAL_BAND)
    lacquer, light = squad(1.0, LACQUER), squad(1.25, LACQUER)
    prism(s, [hexagon(0.42, 0.2), hexagon(0.55, 0.25), hexagon(0.59, 0.36), hexagon(0.585, 0.44), hexagon(0.64, 0.45), hexagon(0.64, 0.53),
              hexagon(0.6, 0.55), hexagon(0.64, 0.57), hexagon(0.64, 0.66), hexagon(0.6, 0.69), hexagon(0.655, 0.74), hexagon(0.655, 1.16)],
          [rubber, rubber, rubber, gold, gold, old_gold, old_gold, gold, gold, lacquer, lacquer], torso, bottom=rubber)
    s.limbs(squad(0.7), paint("FFFFFF", PLASTIC), DARK, LEATHER, arm=0.12, leg=0.13, hand=0.18)
    barrel = [hexagon(0.65, 1.0), hexagon(BARREL, 1.04), hexagon(BARREL, NECK)]
    sides = len(barrel[0])
    # Facet by facet: the one at the back, with y at its greatest, catches the light.
    back = max(range(sides), key=lambda i: barrel[0][i][1] + barrel[0][(i + 1) % sides][1])
    s.add([p for ring in barrel for p in ring],
          [(n * sides + i, n * sides + (i + 1) % sides, (n + 1) * sides + (i + 1) % sides, (n + 1) * sides + i) for n in range(2) for i in range(sides)],
          [light if i == back else lacquer for n in range(2) for i in range(sides)], "head")

    def around(share: float) -> list:
        """The cone's section `share` of the way up, with a point more in the middle of each facet."""
        low = [Vector(p) for p in hexagon(BARREL * (1 - share) + 0.012, NECK + (TIP - NECK) * share)]
        return [tuple(low[i].lerp(low[(i + 1) % 12], k / 2)) for i in range(12) for k in range(2)]

    # Shallow scallops, a crest on each flat and a dip at each corner, cut in the cone itself.
    crest, dip = around(CREST), around(DIP)
    edge = []
    for i in range(24):
        flat = i // 2 % 2 == 1
        high = (1.0 if i % 2 else 0.55) if flat else 0.0
        edge.append(tuple(Vector(dip[i]).lerp(Vector(crest[i]), high)))
    prism(s, [around(0.0), edge, around(LEAD), [(p[0] * 0.12, p[1] * 0.12, TIP - 0.02) for p in around(0.0)]], [lacquer, wood, trim], "head", top=trim)
    s.part = "far"
    six = lambda radius, z: [(radius * math.cos(math.radians(60 * k)), radius * math.sin(math.radians(60 * k)), z) for k in range(6)]  # noqa: E731
    prism(s, [six(0.5, 0.2), six(0.6, 0.3), six(0.62, 0.45)], [rubber, rubber], torso, bottom=rubber)
    prism(s, [six(0.64, 0.45), six(0.64, 0.68)], [gold], torso)
    ring = [six(BARREL, 0.68), six(BARREL, NECK)]
    s.add([p for r in ring for p in r], [(i, (i + 1) % 6, 6 + (i + 1) % 6, 6 + i) for i in range(6)], [light if i == 1 else lacquer for i in range(6)], "head")
    cone = lambda share, wide=1.0: six(BARREL * (1 - share) * wide, NECK + (TIP - NECK) * share)  # noqa: E731
    prism(s, [cone(0.0), cone(0.22), cone(LEAD), cone(0.985)], [lacquer, wood, trim], "head", top=trim)
    for side, bone in ((1, "l"), (-1, "r")):
        s.box((side * 0.2, -0.05, 0.14), (0.28, 0.42, 0.28), 0.06, LEATHER, f"foot.{bone}")
    s.part = "face"
    s.eyes(-0.6, 1.72, 0.18, 0.085)
    for side in (-1, 1):
        s.ball((side * 0.35, -0.565, 1.56), (0.08, 0.03, 0.055), paint("FF7F9C", SILK), "head", 6, 3)
    s.tube([(-0.12, -0.59, 1.55), (-0.05, -0.6, 1.5), (0.05, -0.6, 1.5), (0.12, -0.59, 1.55)], [(0.02, 0.02), (0.03, 0.03), (0.03, 0.03), (0.02, 0.02)], 5, EYE, "head")
    hand = in_hand()
    s.part = "crossbow"
    crossbow(s, "handslot.r", hand)
    s.part = "stapler"
    stapler(s, "handslot.r", hand @ Matrix.Translation((0.1, 0.16, 0.2)))
    s.part = "pen"
    pen(s, "handslot.r", hand @ Matrix.Translation((0.15, 0.14, 0.2)) @ Matrix.Scale(1.15, 4))
    return s


SOLDIERS = {"trooper": trooper, "plume": plume, "pencil": pencil}


def shades(points: list, normals: list, faces: list) -> list:
    """How open each vertex is to the sky and its surroundings, 0 to 1: the soft shadow of creases."""
    tree = BVHTree.FromPolygons(points, faces)
    directions = sphere(64)
    result = []
    for point, normal in zip(points, normals):
        start = point + normal * 0.02
        seen = total = 0.0
        for direction in directions:
            weight = normal.dot(direction)
            if weight <= 0.05:
                continue
            total += weight
            hit = tree.ray_cast(start, direction, 0.55)
            seen += weight * (1.0 if hit[0] is None else hit[3] / 0.55 * 0.8)
        result.append(seen / total if total else 1.0)
    return result


def cull(soldier: Soldier, points: list) -> None:
    """Drops the faces (corners at `points`) buried inside other parts, which no camera sees: those from which every way
    out first meets the inside of a surface. Limbs keep all of theirs, as they swing out."""
    tree = BVHTree.FromPolygons(points, soldier.faces)
    directions = sphere(48)

    def buried(point: Vector, normal: Vector) -> bool:
        for direction in directions:
            if normal.dot(direction) < 0.05:
                continue
            hit = tree.ray_cast(point + normal * 0.004, direction, 4.0)
            if hit[0] is None or hit[1].dot(direction) < 0:
                return False
        return True

    kept = []
    for face, look, part in zip(soldier.faces, soldier.paints, soldier.parts):
        limb = any(b[-2:] in (".l", ".r") and "handslot" not in b for b in soldier.weights[face[0]])
        corners = [points[i] for i in face]
        middle = sum(corners, Vector()) / len(corners)
        # Over the whole face, as its first corners may stand in line; scaled up, as a tiny face's rounds to nothing.
        spokes = [(c - corners[0]) * 1000 for c in corners[1:]]
        normal = sum((a.cross(b) for a, b in zip(spokes, spokes[1:])), Vector()).normalized()
        if limb or not all(buried(middle.lerp(c, 0.9), normal) for c in corners) or not buried(middle, normal):
            kept.append((face, look, part))
    soldier.faces = [k[0] for k in kept]
    soldier.paints = [k[1] for k in kept]
    soldier.parts = [k[2] for k in kept]


def sphere(count: int) -> list:
    """`count` directions spread evenly all round."""
    result = []
    for i in range(count):
        z = 1 - 2 * (i + 0.5) / count
        angle = i * math.pi * (3 - math.sqrt(5))
        result.append(Vector((math.cos(angle) * math.sqrt(1 - z * z), math.sin(angle) * math.sqrt(1 - z * z), z)))
    return result


def mesh_of(name: str, soldier: Soldier) -> list:
    """One object per part, the body called `name` and the others by their part, sharing one material."""
    normals = [Vector() for _ in soldier.points]
    for face in soldier.faces:
        p = [soldier.points[i] for i in face]
        # Twice the face's area along its normal, so big faces keep flat and bevels turn.
        area = sum(((p[i] - p[0]).cross(p[i + 1] - p[0]) for i in range(1, len(p) - 1)), Vector())
        for i in face:
            normals[i] += area
    normals = [n.normalized() if n.length > 0 else Vector((0, 0, 1)) for n in normals]
    # In the rest pose a weapon runs through the face, so it is weighed on its own, well to one side.
    others = sorted(set(soldier.homes) - {"", "face"})
    apart = [p + Vector((-10 * (2 + others.index(home)) if home in others else -10 if "handslot.r" in w else 0, 0, 0))
             for p, w, home in zip(soldier.points, soldier.weights, soldier.homes)]
    open_to_sky = shades(apart, normals, soldier.faces)
    cull(soldier, apart)
    material = bpy.data.materials.get("toy") or bpy.data.materials.new("toy")
    return [part_of(name, part, soldier, normals, open_to_sky, material) for part in sorted(set(soldier.parts))]


def part_of(name: str, part: str, soldier: Soldier, normals: list, open_to_sky: list, material) -> bpy.types.Object:
    chosen = [(f, look) for f, look, home in zip(soldier.faces, soldier.paints, soldier.parts) if home == part]
    used = sorted({i for face, _ in chosen for i in face})
    at = {old: new for new, old in enumerate(used)}
    label = part or name
    data = bpy.data.meshes.new(label)
    data.from_pydata([soldier.points[i] for i in used], [], [[at[i] for i in face] for face, _ in chosen])
    uv = data.uv_layers.new(name="paint")
    colour = data.color_attributes.new("colour", "FLOAT_COLOR", "CORNER")
    for poly, (_, look) in zip(data.polygons, chosen):
        poly.use_smooth = True
        for loop in poly.loop_indices:
            vertex = used[data.loops[loop].vertex_index]
            z = soldier.points[vertex].z
            shade = 0.38 + 0.62 * open_to_sky[vertex]
            # Arms and weapon rest at one height, whatever part of them is low in the game.
            if soldier.grounded and not any("arm" in b or "hand" in b for b in soldier.weights[vertex]):
                shade *= 0.74 + 0.26 * min(1.0, max(0.0, z / 1.5))
            # Shadows of warm things are warm: red falls slower than green and blue.
            tint = (shade ** 0.85, shade, shade ** 0.95) if look[3] == 0.0 else (shade,) * 3
            colour.data[loop].color = (*(min(1.0, look[c] * tint[c] * (0.8 if look[3] else 1.0)) for c in range(3)), 1.0)
            uv.data[loop].uv = (look[3], 1.0 - look[4])  # glTF turns V over
    data.normals_split_custom_set_from_vertices([normals[i] for i in used])
    data.materials.append(material)
    body = bpy.data.objects.new(label, data)
    bpy.context.scene.collection.objects.link(body)
    for new, old in enumerate(used):
        for bone, weight in soldier.weights[old].items():
            if weight > 0:
                group = body.vertex_groups.get(bone) or body.vertex_groups.new(name=bone)
                group.add([new], weight, "REPLACE")
    print(f"{label}: {sum(len(f) - 2 for f, _ in chosen)} triangles")
    return body


def sampled(rig: bpy.types.Object, clip: str) -> list:
    """Each frame's pose at FPS: {bone: its matrix relative to its rest}."""
    action = bpy.data.actions[clip]
    rig.animation_data.action = action
    rig.animation_data.action_slot = action.slots[0]
    source = 24.0
    frames = round(action.frame_range[1] / source * FPS)
    poses = []
    for frame in range(frames + 1):
        at = frame * source / FPS
        bpy.context.scene.frame_set(int(at), subframe=at - int(at))
        poses.append({bone: rig.pose.bones[bone].matrix_basis.copy() for bone in BONES})
    return poses


def carry(rig: bpy.types.Object, running: list, shooting: list) -> list:
    """The run with the right arm holding the weapon level, as while shooting, bobbing a little."""
    right = [f"{b}.r" for b in ("lowerarm", "wrist", "hand", "handslot")]

    def pose(frame: dict) -> None:
        for bone, matrix in frame.items():
            rig.pose.bones[bone].matrix_basis = matrix
        bpy.context.view_layer.update()

    pose(shooting[0])
    aim = rig.pose.bones["upperarm.r"].matrix.to_3x3()
    result = []
    for n, frame in enumerate(running):
        pose(frame)
        upper = rig.pose.bones["upperarm.r"]
        swing = math.sin(math.tau * 2 * n / (len(running) - 1))
        bob = Euler((math.radians(CARRY_BOB * swing), 0, math.radians(-6)), "XYZ").to_matrix()
        upper.matrix = Matrix.Translation(upper.matrix.translation) @ (bob @ aim).to_4x4()
        bpy.context.view_layer.update()
        held = dict(frame)
        held["upperarm.r"] = upper.matrix_basis.copy()
        for bone in right:
            held[bone] = shooting[0][bone]
        result.append(held)
    return result


def load_rig() -> tuple:
    """KayKit's skeleton without its meshes and helpers, and the clips' poses."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=SOURCE)
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for obj in [o for o in bpy.data.objects if o != rig]:
        bpy.data.objects.remove(obj)
    for track in list(rig.animation_data.nla_tracks):
        rig.animation_data.nla_tracks.remove(track)
    clips = {clip: sampled(rig, clip) for clip in CLIPS}
    rig.animation_data.action = None
    clips["Running_A"] = carry(rig, clips["Running_A"], clips["2H_Ranged_Shooting"])
    for action in list(bpy.data.actions):
        bpy.data.actions.remove(action)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    for bone in [b for b in rig.data.edit_bones if b.name not in BONES]:
        rig.data.edit_bones.remove(bone)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.scene.render.fps = FPS
    for clip, poses in clips.items():
        action = bpy.data.actions.new(clip)
        rig.animation_data.action = action
        for frame, pose in enumerate(poses):
            for name, matrix in pose.items():
                bone = rig.pose.bones[name]
                bone.rotation_mode = "QUATERNION"
                place, turn, _ = matrix.decompose()
                if frame and turn.dot(bone.rotation_quaternion) < 0:
                    turn.negate()
                bone.location, bone.rotation_quaternion = place, turn
                bone.scale = (1, 1, 1)
                bone.keyframe_insert("rotation_quaternion", frame=frame)
                if name in ("root", "hips"):
                    bone.keyframe_insert("location", frame=frame)
        rig.animation_data.action = None
        track = rig.animation_data.nla_tracks.new()
        track.name = clip
        track.strips.new(clip, 0, action)
    return rig


def build(name: str) -> None:
    rig = load_rig()
    for body in mesh_of(name, SOLDIERS[name]()):
        body.parent = rig
        body.modifiers.new("rig", "ARMATURE").object = rig
    os.makedirs(OUT, exist_ok=True)
    out = os.path.join(OUT, f"{name}.glb")
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animation_mode="NLA_TRACKS",
                              export_force_sampling=False, export_yup=True, export_vertex_color="ACTIVE",
                              export_all_vertex_colors=False, export_materials="EXPORT", export_optimize_animation_size=True)
    print(f"wrote {out} ({os.path.getsize(out)} bytes)")


if __name__ == "__main__":
    picked = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for soldier_name in picked or SOLDIERS:
        build(soldier_name)
