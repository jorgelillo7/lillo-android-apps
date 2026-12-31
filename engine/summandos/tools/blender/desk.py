"""Builds the desk world round the ruler, in assets/desk/:
- desk.glb: the small things lying on the notebook's pages (rubber, crayon,
  drawing pin, paper clip, paper ball, sticky notes);
- toys.glb: the ink blot, what the three weapons shoot, the two weapons lying on the track and the
  bits that fly (ink drop, wood shaving, chalk).
Every shape is made here with soldiers.py's lathes and boxes and painted the same way (vertex
colours, no texture), one object each, standing on the ground at the origin.

Usage (repo root):
    /Applications/Blender.app/Contents/MacOS/Blender -b -P engine/summandos/tools/blender/desk.py
"""

import math
import os
import random
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import soldiers as kit  # noqa: E402

OUT = os.path.join(kit.GAME, "assets", "desk")


def rubber() -> kit.Soldier:
    """A two-coloured rubber, half of it in a paper sleeve."""
    s = kit.Soldier()
    s.box((-0.1, 0, 0.28), (1.9, 0.95, 0.56), 0.1, lambda p: kit.paint("FF8FA6", kit.SILK), "root")
    s.box((0.42, 0, 0.285), (1.0, 1.02, 0.6), 0.03, kit.paint("5C86D8", kit.PLASTIC), "root")
    s.box((0.42, 0, 0.29), (0.34, 1.05, 0.63), 0.02, kit.paint("FFF6E6"), "root")
    return s


def crayon() -> kit.Soldier:
    """A wax crayon in a paper sleeve: a cone with a blunt point, two stripes and a wavy band near each end."""
    s = kit.Soldier()
    wax, paper, stripe, sides = kit.squad(1.0, kit.SILK), kit.paint("FFF3D6"), kit.squad(1.0), 12
    turn = Matrix.Translation((0, 0, 0.18)) @ Matrix.Rotation(math.radians(90), 4, "Y")
    s.lathe([(0.0, -1.0), (0.165, -1.0), (0.165, -0.86), (0.18, -0.86), (0.18, 0.66), (0.165, 0.66), (0.165, 0.7), (0.15, 0.71), (0.045, 0.98), (0.0, 1.0)], sides,
            [wax, wax, paper, paper, paper, wax, wax, wax, wax], "root", turn)
    for end in (-1, 1):
        middle = -0.1
        for x, wide, look in ((0.7, 0.05, stripe), (0.6, 0.025, kit.DARK)):
            at = middle + end * x
            s.lathe([(0.183, at - wide), (0.183, at + wide)], sides, look, "root", turn)
        points, count = [], 24
        for i in range(count):
            a = math.tau * i / count
            for edge in (-0.035, 0.035):
                points.append((0.184 * math.cos(a), 0.184 * math.sin(a), middle + end * 0.46 + edge + 0.035 * math.cos(6 * a)))
        s.add(points, [(2 * i, 2 * ((i + 1) % count), 2 * ((i + 1) % count) + 1, 2 * i + 1) for i in range(count)], [kit.DARK] * count, "root", turn)
    return s


def pin() -> kit.Soldier:
    """A drawing pin fallen on its side."""
    s = kit.Soldier()
    head = kit.squad(1.0, kit.PLASTIC)
    turn = Matrix.Translation((0, 0, 0.3)) @ Matrix.Rotation(math.radians(72), 4, "Y")
    s.lathe([(0.0, 0.62), (0.27, 0.6), (0.3, 0.5), (0.17, 0.44), (0.14, 0.12), (0.32, 0.04), (0.33, -0.04), (0.04, -0.07), (0.03, -0.55), (0.0, -0.72)], 10,
            [head] * 7 + [kit.STEEL] * 2, "root", turn)
    return s


def clip() -> kit.Soldier:
    """A paper clip lying flat, its wire fat enough to read."""
    s = kit.Soldier()
    def bend(cx, r, start, stop):
        return [(cx + r * math.sin(math.radians(a)), r * math.cos(math.radians(a))) for a in range(start, stop + 1, 45)]
    path = [(-0.3, 0.3)] + bend(0.55, 0.3, 0, 180) + [(-0.6, -0.3)]
    path += [(-0.6 - 0.24 * math.sin(math.radians(a)), -0.06 - 0.24 * math.cos(math.radians(a))) for a in range(45, 181, 45)] + [(0.4, 0.18)]
    path += [(0.4 + 0.15 * math.sin(math.radians(a)), 0.03 + 0.15 * math.cos(math.radians(a))) for a in range(45, 181, 45)] + [(-0.35, -0.12)]
    s.tube([(x, y, 0.07 + 0.012 * i) for i, (x, y) in enumerate(path)], [(0.06, 0.06)] * len(path), 5, kit.squad(1.1, kit.PLASTIC), "root", Vector((0, 0, 1)))
    return s


def paper_ball(sides: int, rings: int) -> kit.Soldier:
    """A crumpled ball, 1 across, its creases made by pushing points in and out."""
    s = kit.Soldier()
    s.ball((0, 0, 0.5), (0.5, 0.5, 0.5), kit.paint("FFFFFF"), "root", sides, rings)
    chance = random.Random(5)
    s.points = [Vector((0, 0, 0.5)) + (p - Vector((0, 0, 0.5))) * chance.choice((0.82, 0.92, 1.0, 1.08)) for p in s.points]
    return s


def dart() -> kit.Soldier:
    """What the pen blows: a sheet of the notebook folded into a paper dart, its nose towards -y. Each
    fold is a thin wedge of its own, so it has an outline from every side; the page's blue lines and red margin run
    along the wings."""
    s = kit.Soldier()
    s.grounded = False
    white, shade, fold = kit.paint("FFFFFF"), kit.paint("E9EDF8"), kit.paint("B9C6E6")
    nose, thick = Vector((0, -0.78, 0.06)), 0.045

    def wedge(corners: list, down: Vector, top, rest) -> None:
        low = [p + down for p in corners]
        s.add(corners + low, [(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], [top, rest, rest, rest, rest], "root")

    for side in (-1, 1):
        inner, tip = Vector((side * 0.05, 0.6, 0.04)), Vector((side * 0.66, 0.66, 0.24))
        root = Vector((side * 0.02, -0.74, 0.05))
        wing = [root, tip, inner] if side > 0 else [root, inner, tip]
        wedge(wing, Vector((0, 0, -thick)), white, shade)
        # The flap folded over the leading edge: the one crease every dart shows.
        up = Vector((0, 0, 0.012))
        flap = [root + up, root.lerp(tip, 0.96) + up, root.lerp(inner, 0.72).lerp(root.lerp(tip, 0.72), 0.45) + up]
        s.add(flap if side > 0 else flap[::-1], [(0, 1, 2)], shade, "root")
        for share, ink, wide in ((0.26, "3E8FE8", 0.045), (0.5, "3E8FE8", 0.045), (0.74, "F2606E" if side > 0 else "3E8FE8", 0.06)):
            a, b = 0.42 + 0.4 * share, 0.985
            line = []
            for along, off in ((a, -wide), (b, -wide), (b, wide), (a, wide)):
                back = inner.lerp(tip, share + off * 0.6 / along)
                line.append(root.lerp(back, along) + up * 1.8)
            turned = (line[1] - line[0]).cross(line[2] - line[0]).z > 0
            s.add(line if turned else line[::-1], [(0, 1, 2, 3)], kit.paint(ink), "root")
    # The keel it is held by.
    keel = [Vector((0.05, -0.7, 0.03)), Vector((0.05, 0.6, 0.04)), Vector((0.05, 0.5, -0.26))]
    wedge(keel, Vector((-0.1, 0, 0)), fold, fold)
    return s


def notes() -> kit.Soldier:
    """A pad of sticky notes: a stack in two shades with its top sheet askew."""
    s = kit.Soldier()
    s.box((0, 0, 0.09), (1.3, 1.3, 0.18), 0.02, kit.squad(0.8), "root")
    s.box((0.02, -0.02, 0.25), (1.26, 1.26, 0.14), 0.02, kit.squad(0.92), "root")
    turn = Matrix.Rotation(0.09, 3, "Z")
    top = [turn @ Vector((x, y, 0.345)) for x, y in ((-0.63, -0.63), (0.63, -0.63), (0.63, 0.63), (-0.63, 0.63))]
    low = [p - Vector((0, 0, 0.03)) for p in top]
    s.add(top + low, [(0, 1, 2, 3)] + [(i, i + 4, (i + 1) % 4 + 4, (i + 1) % 4) for i in range(4)], kit.squad(1.0), "root")
    return s


def blot() -> kit.Soldier:
    """A living blot of ink: a puddle with lobes, a fat drop rising from it to a bent tip, and two big
    eyes. It looks towards y, the squad in the game, which squashes and
    stretches it."""
    s = kit.Soldier()
    ink, wet, foot = kit.squad(1.0, kit.PLASTIC), kit.squad(1.12, kit.PLASTIC), kit.squad(0.7)
    sides = 12
    profile = [(0.56, 0.0), (0.5, 0.07), (0.4, 0.16), (0.43, 0.34), (0.36, 0.55), (0.2, 0.7), (0.08, 0.81)]
    points, faces, paints = [], [], []
    for n, (radius, z) in enumerate(profile):
        for i in range(sides):
            angle = math.tau * i / sides
            lobe = 1 + (0.2 * math.sin(angle * 4 + 0.6) + 0.06 * math.sin(angle * 3)) * max(0.0, 1 - n / 2)
            points.append((radius * lobe * math.cos(angle) + 0.03 * max(0, n - 4) ** 2, radius * lobe * math.sin(angle), z))
    points.append((0.2, 0, 0.87))
    for n in range(len(profile) - 1):
        for i in range(sides):
            j = (i + 1) % sides
            faces.append((n * sides + i, n * sides + j, (n + 1) * sides + j, (n + 1) * sides + i))
            paints.append(foot if n == 0 else wet if n > 3 else ink)
    for i in range(sides):
        faces.append(((len(profile) - 1) * sides + i, (len(profile) - 1) * sides + (i + 1) % sides, len(points) - 1))
        paints.append(wet)
    s.add(points, faces, paints, "root")
    for side, big in ((-1, 1.0), (1, 0.88)):
        s.ball((side * 0.165, -0.36, 0.47), (0.155 * big, 0.09, 0.18 * big), kit.paint("FFFFFF", kit.PLASTIC), "root", 8, 4)
        s.ball((side * 0.145, -0.445, 0.455), (0.07, 0.03, 0.09), kit.EYE, "root", 6, 3)
    s.points = [Vector((-p.x, -p.y, p.z)) for p in s.points]
    return s


def stub() -> kit.Soldier:
    """What the ruler crossbow shoots: a stubby pencil flying along -y, point first."""
    s = kit.Soldier()
    s.grounded = False
    ahead = Matrix.Rotation(math.radians(90), 4, "X")
    s.lathe([(0.0, -0.5), (0.13, -0.5), (0.13, -0.38), (0.14, -0.36), (0.14, 0.14), (0.055, 0.4), (0.0, 0.52)], 6,
            [kit.paint("FF7F9C"), kit.paint("FF7F9C"), kit.GOLD, kit.squad(1.0, kit.PLASTIC), kit.paint("FFEBC8"), kit.squad(0.9)], "root", ahead)
    return s


def staple() -> kit.Soldier:
    """One big staple flying along -y, legs first: flat faces and square corners, so it catches the light."""
    s = kit.Soldier()
    s.grounded = False

    def bar(x0, x1, y0, y1, top):
        corners = [Vector((x, y, z)) for x in (x0, x1) for y in (y0, y1) for z in (-0.09, 0.09)]
        faces = ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3))
        for n, face in enumerate(faces):
            s.add([corners[i] for i in face], [(0, 1, 2, 3)], kit.paint(top if n == 5 else "8FA6CC"), "root")

    bar(-0.36, 0.36, 0.14, 0.34, "FFFFFF")
    for side in (-1, 1):
        bar(side * 0.27 - 0.09, side * 0.27 + 0.09, -0.36, 0.14, "E4EEFF")
    return s


def drop() -> kit.Soldier:
    s = kit.Soldier()
    s.grounded = False
    s.ball((0, 0, 0), (0.5, 0.5, 0.5), kit.squad(1.0, kit.PLASTIC), "root", 6, 4)
    return s


def curl() -> kit.Soldier:
    """A pencil shaving: a coil of pale wood with a painted, scalloped edge."""
    s = kit.Soldier()
    s.grounded = False
    points, faces, paints = [], [], []
    steps = 11
    for i in range(steps):
        angle = i * 0.72
        radius = 0.2 + 0.03 * i
        for y, share in ((-0.22, 1.0), (0.12, 0.8), (0.24 + 0.05 * (i % 2), 0.74)):
            points.append((radius * share * math.cos(angle), y + 0.03 * i, radius * share * math.sin(angle)))
    for i in range(steps - 1):
        for k, look in ((0, kit.paint("F6CF97")), (1, kit.squad(1.0))):
            a = i * 3 + k
            faces += [(a, a + 1, a + 4, a + 3), (a + 3, a + 4, a + 1, a)]
            paints += [look, look]
    # Each side needs corners of its own, or its light would cancel out.
    for face, look in zip(faces, paints):
        s.add([points[v] for v in face], [(0, 1, 2, 3)], look, "root")
    return s


def lying(weapon, lift: float) -> kit.Soldier:
    s = kit.Soldier()
    weapon(s, "root", Matrix.Translation((0, 0, lift)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    return s


PACKS = {
    "desk": {"rubber": rubber, "crayon": crayon, "pin": pin, "clip": clip, "paper": lambda: paper_ball(9, 6), "notes": notes},
    "toys": {"blot": blot, "stub": stub, "staple": staple, "dart": dart, "drop": drop, "curl": curl,
             "stapler": lambda: lying(kit.stapler, 0.17), "pen": lambda: lying(kit.pen, 0.2)},
}


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    for pack, models in PACKS.items():
        bpy.ops.wm.read_factory_settings(use_empty=True)
        for name, make in models.items():
            for body in kit.mesh_of(name, make()):
                body.vertex_groups.clear()
        out = os.path.join(OUT, f"{pack}.glb")
        bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animations=False, export_yup=True,
                                  export_vertex_color="ACTIVE", export_all_vertex_colors=False)
        print(f"wrote {out} ({os.path.getsize(out)} bytes)")


if __name__ == "__main__":
    main()
