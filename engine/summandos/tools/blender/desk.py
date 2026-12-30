"""Builds assets/desk/desk.glb: what stands on the horizon and floats over it when the bridge is a
school ruler: a stack of books, a pot of pencils and three chunky clouds. Every shape is made here
with soldiers.py's lathes and boxes and painted the same way (vertex colours, no texture), one
object each, standing on the ground at the origin.

Usage (repo root):
    /Applications/Blender.app/Contents/MacOS/Blender -b -P engine/summandos/tools/blender/desk.py
"""

import math
import os
import random
import sys

import bpy
from mathutils import Matrix

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import soldiers as kit  # noqa: E402

OUT = os.path.join(kit.GAME, "assets", "desk", "desk.glb")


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


def main() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for name, model in (("books", books()), ("pot", pot()), ("cloud_a", cloud(3, 5)), ("cloud_b", cloud(8, 4)), ("cloud_c", cloud(12, 7))):
        kit.mesh_of(name, model).vertex_groups.clear()
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_animations=False, export_yup=True,
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False)
    print(f"wrote {OUT} ({os.path.getsize(OUT)} bytes)")


main()
