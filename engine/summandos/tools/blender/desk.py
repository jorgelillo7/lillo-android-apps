"""Builds the desk world round the ruler, in assets/desk/:
- desk.glb: what stands on the horizon (books, a pot of pencils, a mug), the clouds, and the small
  things lying on the squared paper (rubber, crayon, drawing pin, paper clip, paper ball, sticky notes);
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


def books() -> kit.Soldier:
    """Five thick books stacked askew, spines to the front."""
    s = kit.Soldier()
    pages = kit.paint("FFF3DA")
    z = 0.0
    for cover, width, depth, height, turn in (("2F8F9D", 2.1, 1.5, 0.46, 4), ("E9A23B", 1.9, 1.4, 0.36, -9), ("D65A5A", 2.0, 1.45, 0.5, 7),
                                              ("6C6FC4", 1.6, 1.25, 0.32, -14), ("5FA85A", 1.45, 1.15, 0.4, 10)):
        paint = kit.paint(cover, kit.PLASTIC)
        place = Matrix.Translation((0.1 * math.sin(turn), 0, z)) @ Matrix.Rotation(math.radians(turn), 4, "Z")
        for level in (0.045, height - 0.045):
            s.box((0, 0, level), (width, depth, 0.09), 0.03, paint, "root", place)
        s.box((0, 0.04, height / 2), (width - 0.14, depth - 0.12, height - 0.12), 0.02, pages, "root", place)
        s.box((0, -depth / 2 + 0.03, height / 2), (width, 0.12, height), 0.05, paint, "root", place)
        for side in (-1, 1):
            s.box((side * width * 0.32, -depth / 2 - 0.035, height / 2), (0.1, 0.03, height * 0.9), 0.01, kit.CREAM, "root", place)
        z += height
    return s


def pot() -> kit.Soldier:
    """A round pot with a band, full of fat pencils."""
    s = kit.Soldier()
    body, band = kit.paint("4E7FC2", kit.PLASTIC), kit.paint("FFF1D2", kit.PLASTIC)
    s.lathe([(0.0, 0.0), (0.7, 0.0), (0.76, 0.08), (0.79, 0.5), (0.81, 0.85), (0.84, 1.3), (0.9, 1.33), (0.9, 1.45), (0.76, 1.45), (0.74, 1.0), (0.0, 1.0)], 16,
            [body, body, body, band, body, body, body, body, kit.DARK, kit.DARK], "root")
    wood = kit.paint("FFEBC8")
    for colour, x, y, lean, turn, tall in (("E8503A", -0.36, 0.1, 13, 0, 2.7), ("FFC83D", 0.1, 0.25, -3, 0, 3.05),
                                           ("3FAE6A", 0.4, -0.05, -15, 0, 2.55), ("9A5FD0", -0.05, -0.3, 5, 0, 2.35)):
        paint = kit.paint(colour, kit.PLASTIC)
        place = Matrix.Translation((x, y, 0)) @ Matrix.Rotation(math.radians(-lean), 4, "Y")
        s.lathe([(0.0, 0.9), (0.2, 0.9), (0.2, tall - 0.42), (0.085, tall - 0.12), (0.0, tall)], 6, [paint, paint, wood, paint], "root", place)
    return s


def cloud(seed: int, puffs: int) -> kit.Soldier:
    """A flat-bottomed heap of round puffs, the biggest in the middle."""
    s = kit.Soldier()
    chance = random.Random(seed)
    for i in range(puffs):
        across = (i + 0.5) / puffs * 2 - 1
        size = (1 - abs(across) ** 1.7 * 0.62) * chance.uniform(0.62, 0.8)
        s.ball((across * puffs * 0.33, chance.uniform(-0.2, 0.2), size * 0.62), (size, size * 0.8, size * 0.92), kit.paint("FFFFFF"), "root", 12, 7)
    s.points = [p if p.z > 0 else type(p)((p.x, p.y, p.z * 0.25)) for p in s.points]
    return s


def mug() -> kit.Soldier:
    """A big round mug with a stripe and a handle."""
    s = kit.Soldier()
    body, band = kit.paint("F2A33C", kit.PLASTIC), kit.paint("FFF6E6", kit.PLASTIC)
    s.lathe([(0.0, 0.0), (0.72, 0.0), (0.8, 0.1), (0.82, 0.55), (0.82, 0.95), (0.82, 1.5), (0.78, 1.55), (0.72, 1.5), (0.7, 1.25), (0.0, 1.25)], 18,
            [body, body, body, band, body, band, band, kit.DARK, kit.LEATHER], "root")
    arc = [(0.78 + 0.5 * math.sin(a), 0, 0.8 + 0.46 * math.cos(a)) for a in (math.radians(d) for d in range(10, 180, 32))]
    s.tube(arc, [(0.13, 0.1)] * len(arc), 7, body, "root", Vector((0, 1, 0)))
    return s


def rubber() -> kit.Soldier:
    """A two-coloured rubber, half of it in a paper sleeve."""
    s = kit.Soldier()
    s.box((-0.1, 0, 0.28), (1.9, 0.95, 0.56), 0.1, lambda p: kit.paint("FF8FA6", kit.SILK), "root")
    s.box((0.42, 0, 0.285), (1.0, 1.02, 0.6), 0.03, kit.paint("5C86D8", kit.PLASTIC), "root")
    s.box((0.42, 0, 0.29), (0.34, 1.05, 0.63), 0.02, kit.paint("FFF6E6"), "root")
    return s


def crayon() -> kit.Soldier:
    s = kit.Soldier()
    wax, sleeve = kit.squad(0.95, kit.SILK), kit.squad(1.15)
    turn = Matrix.Translation((0, 0, 0.17)) @ Matrix.Rotation(math.radians(90), 4, "Y")
    s.lathe([(0.0, -1.0), (0.17, -1.0), (0.17, -0.82), (0.18, -0.8), (0.18, 0.5), (0.17, 0.52), (0.165, 0.68), (0.075, 0.98), (0.0, 1.0)], 9,
            [wax, wax, wax, sleeve, wax, wax, wax, wax], "root", turn)
    for x in (-0.66, 0.36):
        s.lathe([(0.184, x - 0.04), (0.184, x + 0.04)], 9, kit.DARK, "root", turn)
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


def notes() -> kit.Soldier:
    """A pad of sticky notes, the top one curling."""
    s = kit.Soldier()
    pad = kit.squad(1.0)
    s.box((0, 0, 0.14), (1.3, 1.3, 0.28), 0.02, kit.squad(0.85), "root")
    rows = [(-0.64, 0.3), (0.1, 0.3), (0.45, 0.34), (0.66, 0.42)]
    sheet = [(x, y, z) for y, z in rows for x in (-0.65, 0.65)]
    s.add(sheet, [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(3)], pad, "root")
    s.add([(x, y, z - 0.01) for x, y, z in sheet], [(2 * i + 2, 2 * i + 3, 2 * i + 1, 2 * i) for i in range(3)], pad, "root")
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
    """One big staple flying along -y, legs first."""
    s = kit.Soldier()
    s.grounded = False
    s.box((0, 0.2, 0), (0.5, 0.09, 0.12), 0.02, kit.STEEL, "root")
    for side in (-1, 1):
        s.box((side * 0.21, -0.05, 0), (0.085, 0.5, 0.12), 0.02, kit.STEEL, "root")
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
    "desk": {"books": books, "pot": pot, "mug": mug, "cloud_a": lambda: cloud(3, 5), "cloud_b": lambda: cloud(8, 4), "cloud_c": lambda: cloud(12, 7),
             "rubber": rubber, "crayon": crayon, "pin": pin, "clip": clip, "paper": lambda: paper_ball(9, 6), "notes": notes},
    "toys": {"blot": blot, "stub": stub, "staple": staple, "ball": lambda: paper_ball(8, 5), "drop": drop, "curl": curl,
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
