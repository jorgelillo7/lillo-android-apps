"""Builds the rest of the desk world's bosses beside the sharpener, in assets/bosses/: Eraser, Scissors,
Highlighter, Stapler, Glue and Compass, each a piece of stationery on two short legs with a face. They
share sharpener.py's rig, clips, height (2.4 units) and paint, so the game plays them all alike.

Usage (repo root):
    /Applications/Blender.app/Contents/MacOS/Blender -b -P engine/summandos/tools/blender/stationery_bosses.py
    ... -- Glue      builds only that one
"""

import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sharpener as frame  # noqa: E402
import soldiers as kit  # noqa: E402

OUT = os.path.join(kit.GAME, "assets", "bosses")
MAIN, DEEP, SOFT = kit.squad(1.0, kit.LACQUER), kit.squad(0.7, kit.PLASTIC), kit.squad(1.0, kit.SILK)
WHITE, PAPER = kit.paint("FFFFFF", kit.PLASTIC), kit.paint("FFF6E6")
STEEL, DARK_STEEL = kit.STEEL, kit.DARK_STEEL


def facing(x: float, y: float, z: float) -> Matrix:
    """A place on the front, its z axis coming out towards the squad."""
    return Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(90), 4, "X")


def eyes(s: kit.Soldier, y: float, z: float, apart: float, size: float, brow, bone: str = "body", brows: str = "brow", cross: float = 13) -> None:
    for side in (-1, 1):
        s.ball((side * apart, y, z), (0.235 * size, 0.13 * size, 0.25 * size), WHITE, bone, 12, 7)
        s.ball((side * apart * 0.86, y - 0.115 * size, z - 0.03 * size), (0.11 * size, 0.05 * size, 0.135 * size), kit.EYE, bone, 9, 5)
        s.ball((side * apart * 0.86 - 0.04 * size, y - 0.16 * size, z + 0.03 * size), (0.035 * size, 0.02 * size, 0.045 * size), kit.paint("FFFFFF"), bone, 5, 3)
        s.box((0, 0, 0), (0.52 * size, 0.17 * size, 0.12 * size), 0.04 * size, brow, brows,
              Matrix.Translation((side * apart, y - 0.08 * size, z + 0.25 * size)) @ Matrix.Rotation(math.radians(side * -cross), 4, "Y"))


def mouth(s: kit.Soldier, y: float, z: float, wide: float, tall: float, bone: str = "body", teeth: tuple = (-0.42, 0.42)) -> None:
    """An open mouth with a tongue and a few blunt teeth hanging from its lip, which bite with the jaw."""
    s.lathe([(1.0, 0.0), (0.98, 0.05), (0.86, 0.05), (0.84, 0.02), (0.0, 0.015)], 18, [DEEP, DEEP, kit.paint("57243F"), kit.paint("2A1424")], bone,
            facing(0, y, z) @ Matrix.Diagonal((wide, tall, 1, 1)))
    s.ball((0, y - 0.03, z - tall * 0.5), (wide * 0.5, 0.05, tall * 0.3), kit.paint("FF7F9C", kit.PLASTIC), bone, 9, 5)
    for at in teeth:
        s.box((at * wide, y - 0.08, z + tall * math.sqrt(max(0.0, 1 - at * at)) * 0.62), (wide * 0.36, 0.08, tall * 0.8), 0.03, WHITE, "jaw")


def legs(s: kit.Soldier, shin, shoe, apart: float = 0.42, top: float = 0.55) -> None:
    for side, bone in ((1, "leg.l"), (-1, "leg.r")):
        s.tube([(side * apart, 0, top), (side * (apart + 0.02), 0, 0.16)], [(0.17, 0.17), (0.15, 0.15)], 8, shin, bone)
        s.lathe([(0.0, 0.0), (0.92, 0.0), (1.0, 0.08), (0.84, 0.24), (0.0, 0.33)], 10, shoe, bone,
                Matrix.Translation((side * (apart + 0.03), -0.12, 0)) @ Matrix.Diagonal((0.3, 0.42, 1, 1)))


def fists(s: kit.Soldier, out: float, z: float, arm, hand, size: float = 0.25) -> None:
    """Short arms with a big round hand each, ready for a scuffle."""
    for side in (-1, 1):
        s.tube([(side * (out - 0.16), 0, z + 0.12), (side * (out + 0.1), -0.05, z), (side * (out + 0.16), -0.3, z + 0.05)], [(0.11, 0.11)] * 3, 7, arm, "body")
        s.ball((side * (out + 0.17), -0.42, z + 0.09), (size, size, size), hand, "body", 9, 6)
        s.ball((side * (out + 0.02), -0.52, z + 0.2), (size * 0.36,) * 3, hand, "body", 6, 4)


def eraser() -> kit.Soldier:
    """A rubber on end, its head worn round at one corner, with a paper sleeve to its chest."""
    s = kit.Soldier()
    head = [(-0.8, 0.95), (0.8, 0.95), (0.84, 1.2), (0.84, 1.95), (0.72, 2.2), (0.42, 2.3), (-0.3, 2.3), (-0.62, 2.2), (-0.84, 1.95), (-0.84, 1.2)]
    frame.slab(s, head, -0.48, 0.48, SOFT, SOFT, SOFT, "body", 0.1)
    sleeve = [(-0.86, 0.45), (0.86, 0.45), (0.93, 0.55), (0.93, 1.2), (0.86, 1.26), (-0.86, 1.26), (-0.93, 1.2), (-0.93, 0.55)]
    frame.slab(s, sleeve, -0.56, 0.56, PAPER, PAPER, PAPER, "body", 0.05)
    frame.slab(s, [(x * 1.01, 0.62 + (z - 0.45) * 0.2) for x, z in sleeve], -0.575, 0.575, DEEP, DEEP, DEEP, "body", 0.02)
    mouth(s, -0.56, 1.0, 0.46, 0.2, teeth=(-0.5, 0.0, 0.5))
    eyes(s, -0.5, 1.68, 0.33, 1.15, DEEP, cross=16)
    # The crumbs it sheds.
    for x, y, z, r in ((-0.35, -0.1, 2.34, 0.12), (-0.08, 0.05, 2.4, 0.16), (0.2, -0.08, 2.35, 0.1)):
        s.tube([(x - r, y, z), (x, y - r * 0.5, z + r * 0.7), (x + r, y, z + r * 0.2)], [(0.05, 0.05), (0.075, 0.075), (0.04, 0.04)], 6, DEEP, "body")
    fists(s, 0.92, 1.2, DEEP, SOFT)
    legs(s, DEEP, DEEP)
    return s


def scissors() -> kit.Soldier:
    """School scissors upside down: the finger holes are goggles, the screw a nose, the blunt blades legs."""
    s = kit.Soldier()
    for side in (-1, 1):
        ring = [(side * 0.52 + 0.46 * math.cos(a), 0.05 * side, 1.86 + 0.44 * math.sin(a)) for a in (math.tau * (i / 16 + 0.25 - 0.02) for i in range(18))]
        s.tube(ring, [(0.14, 0.17)] * 18, 8, MAIN, "body", Vector((0, 1, 0)))
        s.lathe([(0.4, 0.0), (0.38, 0.04), (0.0, 0.05)], 14, DARK_STEEL, "body", facing(side * 0.52, 0.02 + 0.05 * side, 1.86))
        s.tube([(side * 0.42, 0.06 * side, 1.46), (side * 0.2, 0.06 * side, 1.18), (-side * 0.05, 0.06 * side, 0.94)], [(0.2, 0.12), (0.21, 0.12), (0.16, 0.1)], 8,
               MAIN, "body", Vector((1, 0, 0)))
        s.box((0, 0, 0), (0.62, 0.17, 0.13), 0.04, DEEP, "brow", Matrix.Translation((side * 0.52, -0.26, 2.2)) @ Matrix.Rotation(math.radians(side * -14), 4, "Y"))
        s.ball((side * 0.5, -0.09 + 0.05 * side, 1.84), (0.3, 0.14, 0.32), WHITE, "body", 12, 7)
        s.ball((side * 0.44, -0.21 + 0.05 * side, 1.81), (0.13, 0.05, 0.16), kit.EYE, "body", 9, 5)
        s.ball((side * 0.44 - 0.05, -0.26 + 0.05 * side, 1.88), (0.04, 0.02, 0.05), kit.paint("FFFFFF"), "body", 5, 3)
        bone = "leg.l" if side > 0 else "leg.r"
        blade = [(side * x, z) for x, z in ((-0.12, 1.02), (0.12, 1.12), (0.68, 0.3), (0.7, 0.14), (0.6, 0.06), (0.46, 0.08), (0.36, 0.2))]
        frame.slab(s, blade if side < 0 else blade[::-1], -0.07 - 0.07 * side, 0.07 - 0.07 * side, STEEL, kit.paint("DCE8F6", kit.METAL), DARK_STEEL, bone, 0.05)
    s.lathe([(0.2, 0.0), (0.2, 0.07), (0.13, 0.12), (0.0, 0.13)], 12, kit.GOLD, "body", facing(0, -0.2, 1.02))
    s.box((0, 0, 0.14), (0.26, 0.05, 0.03), 0.01, kit.LEATHER, "body", facing(0, -0.2, 1.02) @ Matrix.Rotation(math.radians(35), 4, "Z"))
    mouth(s, -0.19, 1.36, 0.23, 0.13, teeth=(0.0,))
    return s


def highlighter() -> kit.Soldier:
    """A tall flat highlighter, felt chisel up, standing in its own cap with the clip up its side."""
    s = kit.Soldier()
    wet = kit.squad(1.0, kit.LACQUER)
    body = [(-0.45, 0.6), (0.45, 0.6), (0.45, 1.8), (0.34, 1.94), (-0.34, 1.94), (-0.45, 1.8)]
    frame.slab(s, body, -0.29, 0.29, MAIN, MAIN, MAIN, "body", 0.09)
    # Its face is a panel of its own: corners inside the cap would shade the whole of it.
    frame.slab(s, [(-0.41, 0.84), (0.41, 0.84), (0.41, 1.78), (0.32, 1.86), (-0.32, 1.86), (-0.41, 1.78)], -0.34, -0.24, MAIN, MAIN, MAIN, "body", 0.03)
    frame.slab(s, [(-0.3, 1.9), (0.3, 1.9), (0.25, 2.12), (-0.25, 2.12)], -0.2, 0.2, kit.DARK, kit.DARK, kit.DARK, "body", 0.04)
    # The felt, cut on a slant, and the ink that ran from it.
    frame.slab(s, [(-0.21, 2.14), (0.21, 2.14), (0.21, 2.34), (-0.21, 2.67)], -0.13, 0.13, wet, wet, wet, "body", 0.04)
    s.tube([(0.17, -0.16, 2.14), (0.25, -0.26, 2.0), (0.3, -0.32, 1.84)], [(0.08, 0.05), (0.08, 0.06), (0.09, 0.07)], 7, wet, "body")
    s.ball((0.3, -0.32, 1.82), (0.11, 0.08, 0.13), wet, "body", 8, 5)
    # The cap it stands in.
    cap = [(-0.44, 0.34), (0.44, 0.34), (0.53, 0.42), (0.53, 0.72), (-0.53, 0.72), (-0.53, 0.42)]
    frame.slab(s, cap, -0.38, 0.38, kit.DARK, kit.DARK, kit.DARK, "body", 0.07)
    s.box((0.6, 0.0, 0.98), (0.09, 0.24, 1.0), 0.04, kit.DARK, "body")
    s.box((0.53, 0.0, 0.56), (0.18, 0.24, 0.18), 0.03, kit.DARK, "body")
    eyes(s, -0.35, 1.54, 0.23, 0.95, kit.DARK, cross=12)
    mouth(s, -0.35, 1.1, 0.26, 0.16)
    fists(s, 0.55, 1.02, kit.DARK, MAIN, 0.2)
    legs(s, kit.DARK, kit.DARK, 0.3, 0.45)
    return s


def stapler() -> kit.Soldier:
    """A stapler gaping like a crocodile, a row of staples for teeth."""
    s = kit.Soldier()
    s.box((0, 0.3, 0.6), (1.5, 2.1, 0.3), 0.09, DEEP, "body")
    s.box((0, 0.15, 0.79), (1.24, 1.7, 0.1), 0.03, STEEL, "body")
    s.box((0, 0.02, 0.86), (0.56, 1.3, 0.09), 0.04, kit.paint("FF7F9C", kit.PLASTIC), "body")
    s.box((0, 1.05, 1.0), (1.3, 0.5, 0.8), 0.12, DEEP, "body")
    lift = Matrix.Translation((0, 1.1, 1.25)) @ Matrix.Rotation(math.radians(-19), 4, "X")
    s.box((0, -0.95, 0.02), (1.22, 1.9, 0.16), 0.04, DARK_STEEL, "jaw", lift)
    s.box((0, -0.92, 0.3), (1.52, 2.05, 0.5), 0.2, MAIN, "jaw", lift)
    s.box((0, -1.96, 0.22), (1.1, 0.1, 0.34), 0.04, STEEL, "jaw", lift)
    for i in range(4):
        x = -0.48 + 0.32 * i
        for side in (-1, 1):
            s.box((x + side * 0.085, -1.88, -0.12), (0.065, 0.08, 0.26), 0.02, WHITE, "jaw", lift)
        s.box((x, -1.88, 0.0), (0.235, 0.08, 0.07), 0.02, WHITE, "jaw", lift)
    for side in (-1, 1):
        for y in (0.95,):
            s.ball((side * 0.77, y, 1.2), (0.09, 0.16, 0.16), kit.GOLD, "body", 8, 5)
        s.ball((side * 0.38, -0.66, 2.2), (0.31, 0.24, 0.34), MAIN, "jaw", 12, 7)
    # The stripe down its back and over its lip, which its near-black paint needs to be told from ink.
    yellow = kit.paint("FFC928", kit.LACQUER)
    s.box((0, -0.92, 0.545), (0.36, 1.86, 0.05), 0.02, yellow, "jaw", lift)
    s.box((0, -1.985, 0.3), (0.36, 0.1, 0.4), 0.03, yellow, "jaw", lift)
    for side in (-1, 1):
        s.box((side * 0.765, -0.92, 0.26), (0.04, 1.7, 0.12), 0.015, yellow, "jaw", lift)
    eyes(s, -0.84, 2.22, 0.38, 1.1, DEEP, "jaw", "jaw", 15)
    for side in (-1, 1):
        s.ball((side * 0.2, -1.0, 1.98), (0.07, 0.05, 0.06), kit.DARK, "jaw", 6, 4)
    legs(s, DARK_STEEL, DEEP, 0.55)
    return s


def glue() -> kit.Soldier:
    """A squeezy bottle of white glue, flat and round-shouldered, with a long nozzle that dribbles and its
    face on the label."""
    s = kit.Soldier()
    goo, cap, flat = kit.paint("FFFFFF", kit.LACQUER), kit.paint("FF8416", kit.LACQUER), (1.0, 0.6)
    s.lathe([(0.0, 0.38), (0.76, 0.38), (0.86, 0.48), (0.86, 0.66), (0.8, 0.72), (0.8, 1.56), (0.86, 1.62), (0.8, 1.78), (0.56, 1.9), (0.3, 1.95), (0.0, 1.95)], 20,
            [WHITE] * 10, "body", squash=flat)
    s.lathe([(0.81, 0.74), (0.83, 0.76), (0.83, 1.52), (0.81, 1.54)], 20, MAIN, "body", squash=flat)
    # The ribbed collar and the nozzle.
    s.lathe([(0.34, 1.9), (0.38, 1.94), (0.38, 2.1), (0.32, 2.14), (0.2, 2.17), (0.09, 2.62), (0.0, 2.63)], 12, cap, "body")
    for i in range(8):
        a = math.tau * i / 8
        s.box((0.38 * math.cos(a), 0.38 * math.sin(a), 2.02), (0.07, 0.07, 0.15), 0.015, cap, "body")
    s.ball((0.0, 0.0, 2.64), (0.13, 0.13, 0.1), goo, "body", 8, 5)
    s.tube([(0.06, -0.06, 2.62), (0.17, -0.14, 2.46), (0.21, -0.17, 2.3)], [(0.06, 0.06), (0.06, 0.06), (0.08, 0.08)], 6, goo, "body")
    s.ball((0.21, -0.17, 2.27), (0.1, 0.1, 0.13), goo, "body", 8, 5)
    eyes(s, -0.47, 1.34, 0.31, 1.0, DEEP, cross=-12)
    mouth(s, -0.52, 0.95, 0.38, 0.16, teeth=(-0.3, 0.3))
    # A string of glue between its lips.
    s.tube([(0.02, -0.6, 1.06), (0.03, -0.62, 0.95), (0.02, -0.6, 0.85)], [(0.05, 0.03), (0.025, 0.02), (0.05, 0.03)], 6, goo, "body")
    fists(s, 0.88, 1.08, WHITE, MAIN, 0.22)
    legs(s, WHITE, MAIN, 0.4)
    return s


def compass() -> kit.Soldier:
    """A pair of compasses striding on long legs, a needle for one foot and a pencil for the other: a small face on the
    hinge, and a see-through protractor (part `glass`) held on one leg for a shield."""
    s = kit.Soldier()
    hinge, spread = 2.3, math.tan(math.radians(25))
    s.lathe([(0.0, -0.34), (0.54, -0.34), (0.62, -0.24), (0.62, 0.24), (0.54, 0.34), (0.0, 0.36)], 18, [MAIN] * 5, "body", facing(0, 0, hinge))
    s.lathe([(0.48, 0.34), (0.46, 0.39), (0.0, 0.4)], 18, SOFT, "body", facing(0, 0, hinge))
    s.lathe([(0.17, 2.86), (0.2, 2.94), (0.13, 3.02), (0.13, 3.16), (0.19, 3.2), (0.15, 3.32), (0.0, 3.34)], 10, kit.GOLD, "body")

    def down(side: int, share: float) -> Matrix:
        """A place on a leg, `share` of the way from the floor to the hinge, its z axis up the leg."""
        z = hinge * share
        return Matrix.Translation((side * (0.12 + (hinge - z) * spread), 0, z)) @ Matrix.Rotation(math.radians(-side * 25), 4, "Y")

    for side, bone in ((1, "leg.l"), (-1, "leg.r")):
        points = [tuple(down(side, share).translation) for share in (0.9, 0.55, 0.2)]
        s.tube(points, [(0.2, 0.17), (0.18, 0.15), (0.14, 0.12)], 8, STEEL, bone)
        s.lathe([(0.24, -0.09), (0.26, -0.05), (0.26, 0.05), (0.24, 0.09)], 10, MAIN, bone, down(side, 0.62))
        s.lathe([(0.17, -0.1), (0.21, -0.06), (0.21, 0.08), (0.17, 0.12)], 10, kit.GOLD, bone, down(side, 0.22))
    s.lathe([(0.0, 0.0), (0.07, 0.03), (0.09, 0.2), (0.12, 0.44)], 8, DARK_STEEL, "leg.l", down(1, 0.0))
    s.lathe([(0.0, 0.0), (0.06, 0.09), (0.18, 0.28), (0.18, 0.5)], 6, [DEEP, kit.paint("FFE3B4"), MAIN], "leg.r", down(-1, 0.0))
    # The shield: a half disc whose flat edge hangs level, with a rim, white degrees and a boss of gold.
    x, y, z, wide = 0.86, -0.36, 0.72, 0.74
    arc = [(x + wide * math.cos(a), z + wide * math.sin(a)) for a in (math.pi * k / 14 for k in range(15))]
    s.tube([(px, y, pz) for px, pz in arc], [(0.045, 0.06)] * 15, 6, MAIN, "leg.l")
    s.tube([(x - wide, y, z), (x + wide, y, z)], [(0.06, 0.06)] * 2, 6, MAIN, "leg.l")
    for k in range(1, 12):
        a = math.pi * k / 12
        out = Vector((math.cos(a), 0, math.sin(a)))
        deep = 0.26 if k % 3 == 0 else 0.16
        s.tube([Vector((x, y - 0.05, z)) + out * (wide - 0.05 - deep), Vector((x, y - 0.05, z)) + out * (wide - 0.05)], [(0.026, 0.02)] * 2, 4, WHITE, "leg.l")
    s.ball((x, y - 0.02, z + 0.1), (0.13, 0.1, 0.13), kit.GOLD, "leg.l", 9, 5)
    s.part = "glass"
    frame.slab(s, arc[::-1], y - 0.02, y + 0.03, SOFT, SOFT, SOFT, "leg.l", 0.02)
    s.part = ""
    eyes(s, -0.4, hinge + 0.1, 0.2, 0.8, DEEP, cross=18)
    mouth(s, -0.4, hinge - 0.25, 0.23, 0.11)
    return s


CAST = {"Eraser": eraser, "Scissors": scissors, "Highlighter": highlighter, "Stapler": stapler, "Glue": glue, "Compass": compass}


# The joints of a figure not built like the sharpener, whose rig they share: the compass turns at its hinge.
JOINTS = {"Compass": {"body": (0, 0, 2.3), "jaw": (0, -0.4, 2.05), "brow": (0, -0.5, 2.6), "leg.l": (0.12, 0, 2.3), "leg.r": (-0.12, 0, 2.3)}}


def main() -> None:
    shared = dict(frame.JOINTS)
    asked = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for name in asked or CAST:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        frame.JOINTS = shared | JOINTS.get(name, {})
        bones = frame.rig()
        for body in kit.mesh_of(name.lower(), CAST[name]()):
            body.parent = bones
            body.modifiers.new("rig", "ARMATURE").object = bones
        out = os.path.join(OUT, f"{name}.glb")
        bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animation_mode="NLA_TRACKS", export_force_sampling=False,
                                  export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
        print(f"wrote {out} ({os.path.getsize(out)} bytes)")


if __name__ == "__main__":
    main()
