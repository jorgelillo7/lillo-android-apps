"""Builds assets/soldiers/hats.glb: what the pencil leader wears once a player has earned a leader of his
own, one object each, placed as on the pencil's head in its rest pose (soldiers.py's units): a rubber
band with a feather, a hat folded out of newspaper and a cone of card with stars.

Usage (repo root):
    /Applications/Blender.app/Contents/MacOS/Blender -b -P engine/summandos/tools/blender/hats.py
"""

import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import soldiers as kit  # noqa: E402

OUT = os.path.join(kit.GAME, "assets", "soldiers", "hats.glb")


def flat(s: kit.Soldier, corners: list, look) -> None:
    """A sheet seen from both sides, with flat faces."""
    for ring in (corners, corners[::-1]):
        s.add(ring, [tuple(range(len(ring)))], look, "root")


def band() -> kit.Soldier:
    s = kit.Soldier()
    red, deep = kit.paint("FF4F5E", kit.PLASTIC), kit.paint("B9283A", kit.PLASTIC)
    s.lathe([(0.74, 1.46), (0.83, 1.48), (0.83, 1.68), (0.74, 1.7)], 12, [deep, red, red], "root")
    s.ball((0, 0.82, 1.58), (0.15, 0.12, 0.13), red, "root", 8, 5)
    for side in (-1, 1):
        s.tube([(side * 0.05, 0.86, 1.54), (side * 0.2, 1.0, 1.32), (side * 0.24, 1.0, 1.1)], [(0.08, 0.05), (0.1, 0.05), (0.07, 0.04)], 6, red, "root")
    green = kit.paint("5FCB6B", kit.SILK)
    s.tube([(0.5, 0.52, 1.6), (0.56, 0.6, 2.1), (0.56, 0.74, 2.6), (0.5, 0.95, 2.95)], [(0.05, 0.04), (0.2, 0.05), (0.21, 0.05), (0.03, 0.03)], 6, green, "root")
    s.tube([(0.5, 0.45, 1.6), (0.56, 0.53, 2.1), (0.56, 0.66, 2.6)], [(0.03, 0.03)] * 3, 5, kit.paint("FFF6E6"), "root")
    return s


def newspaper() -> kit.Soldier:
    """The paper boat of a hat: a turned-up brim round a peaked crown, with lines of print."""
    s = kit.Soldier()
    paper, shade, print_ = kit.paint("FFF9EC"), kit.paint("E2DCCB"), kit.paint("59607A")
    for side in (-1, 1):
        y = side * 0.5
        crown = [Vector((-0.95, y * 1.55, 1.8)), Vector((0.95, y * 1.55, 1.8)), Vector((0, 0.0, 3.1))]
        flat(s, crown, paper if side > 0 else shade)
        brim = [Vector((-1.16, 0, 1.98)), Vector((-0.86, y * 1.6, 1.72)), Vector((0.86, y * 1.6, 1.72)), Vector((1.16, 0, 1.98)),
                Vector((0.82, y * 1.75, 2.16)), Vector((-0.82, y * 1.75, 2.16))]
        flat(s, brim, paper)
        # The brim's own ends, which close it.
        for z, back in ((1.72, 0.86), (2.16, 0.82)):
            wide = 0.8 if back == 0.86 else 0.875
            flat(s, [Vector((side * 1.16, 0, 1.98)), Vector((side * back, -wide, z)), Vector((side * back, wide, z))], shade)
        for row in range(3):
            z = 1.84 + row * 0.1
            wide = 0.62 - 0.12 * (row % 2)
            flat(s, [Vector((-wide, y * (1.66 + 0.035 * row) + side * 0.03, z - 0.02)), Vector((wide, y * (1.66 + 0.035 * row) + side * 0.03, z - 0.02)),
                     Vector((wide, y * (1.66 + 0.035 * row) + side * 0.03, z + 0.025)), Vector((-wide, y * (1.66 + 0.035 * row) + side * 0.03, z + 0.025))], print_)
    return s


def cone() -> kit.Soldier:
    s = kit.Soldier()
    blue, dark, gold = kit.paint("5B46D6", kit.SILK), kit.paint("3A2B9C", kit.SILK), kit.paint("FFD23F", kit.PLASTIC)
    s.lathe([(0.7, 1.74), (1.02, 1.72), (1.04, 1.8), (0.72, 1.88), (0.42, 2.6), (0.06, 3.3), (0.0, 3.32)], 12, [dark, dark, blue, blue, blue, blue], "root")
    s.lathe([(0.735, 1.86), (0.755, 1.9), (0.69, 2.06), (0.665, 2.05)], 12, gold, "root")
    for turn, z, big in ((90, 2.4, 0.2), (20, 2.3, 0.15), (160, 2.62, 0.13), (270, 2.4, 0.2), (320, 2.62, 0.13), (215, 2.3, 0.14)):
        radius = 0.72 - (z - 1.88) * 0.415 + 0.03
        place = Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Translation((radius, 0, z)) @ Matrix.Rotation(math.radians(-22), 4, "Y")
        points = [place @ Vector((0, big * (1 if k % 2 == 0 else 0.45) * math.sin(k * math.pi / 5), big * (1 if k % 2 == 0 else 0.45) * math.cos(k * math.pi / 5))) for k in range(10)]
        middle = place @ Vector((0.02, 0, 0))
        for k in range(10):
            s.add([middle, points[(k + 1) % 10], points[k]], [(0, 1, 2)], gold, "root")
    s.ball((0, 0, 3.34), (0.12, 0.12, 0.12), gold, "root", 8, 5)
    return s


HATS = {"band": band, "newspaper": newspaper, "cone": cone}


def main() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for name, make in HATS.items():
        hat = make()
        # Drawn round a head as wide as 0.745 that ended at 1.72: put on the pencil's own.
        for point in hat.points:
            point.x, point.y, point.z = point.x * 0.92, point.y * 0.92, kit.NECK - 0.16 + (point.z - 1.72) * (1.22 if point.z > 1.72 else 1.0)
        for body in kit.mesh_of(name, hat):
            body.vertex_groups.clear()
    bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_animations=False, export_yup=True,
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False)
    print(f"wrote {OUT} ({os.path.getsize(OUT)} bytes)")


if __name__ == "__main__":
    main()
