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
    """A fat highlighter whose wet tip is a glowing topknot that drips down its shoulders."""
    s = kit.Soldier()
    glow, wet = kit.paint("E4FF2E", kit.PLASTIC), kit.paint("C8F000", kit.LACQUER)
    s.lathe([(0.0, 0.42), (0.6, 0.42), (0.7, 0.5), (0.72, 1.55), (0.66, 1.66), (0.5, 1.76), (0.44, 1.94), (0.4, 1.96), (0.0, 1.98)], 18,
            [DEEP, DEEP, MAIN, MAIN, kit.DARK, kit.DARK, kit.DARK, kit.DARK], "body", squash=(1.05, 0.8))
    frame.slab(s, [(-0.33, 1.9), (0.33, 1.9), (0.33, 2.16), (-0.14, 2.52), (-0.33, 2.5)], -0.22, 0.22, glow, glow, glow, "body", 0.08)
    for x, y, low in ((-0.3, -0.5, 1.66), (0.12, -0.57, 1.72), (0.46, -0.36, 1.5), (-0.62, -0.1, 1.44)):
        s.tube([(x * 0.7, y * 0.62, 1.95), (x, y, 1.78), (x * 1.04, y * 1.06, low)], [(0.1, 0.07), (0.1, 0.07), (0.1, 0.08)], 7, wet, "body")
        s.ball((x * 1.04, y * 1.08, low), (0.12, 0.09, 0.13), wet, "body", 8, 5)
    # The clip, and a paper band with its name's scribble.
    s.box((0.76, -0.1, 1.2), (0.1, 0.24, 0.9), 0.04, kit.DARK, "body")
    s.lathe([(0.735, 0.52), (0.735, 0.7)], 18, wet, "body", squash=(1.05, 0.8))
    eyes(s, -0.55, 1.4, 0.28, 1.0, kit.DARK, cross=10)
    for side in (-1, 1):
        for i, lean in enumerate((20, 45)):
            s.box((0, 0, 0.1), (0.04, 0.05, 0.2), 0.01, kit.DARK, "brow", Matrix.Translation((side * (0.42 + 0.06 * i), -0.62, 1.55 - 0.06 * i)) @ Matrix.Rotation(math.radians(side * lean), 4, "Y"))
    mouth(s, -0.58, 0.94, 0.34, 0.19)
    fists(s, 0.74, 1.05, DEEP, wet, 0.2)
    legs(s, kit.DARK, DEEP, 0.36)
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
    eyes(s, -0.84, 2.22, 0.38, 1.1, DEEP, "jaw", "jaw", 15)
    for side in (-1, 1):
        s.ball((side * 0.2, -1.0, 1.98), (0.07, 0.05, 0.06), kit.DARK, "jaw", 6, 4)
    legs(s, DARK_STEEL, DEEP, 0.55)
    return s


def glue() -> kit.Soldier:
    """A squeezy bottle of white glue with an orange spout, overflowing."""
    s = kit.Soldier()
    goo, cap = kit.paint("FFFFFF", kit.LACQUER), kit.paint("FF9A2E", kit.PLASTIC)
    s.lathe([(0.0, 0.4), (0.72, 0.4), (0.84, 0.52), (0.86, 1.1), (0.78, 1.45), (0.52, 1.74), (0.36, 1.82), (0.0, 1.84)], 18,
            [DEEP, DEEP, MAIN, MAIN, MAIN, MAIN, MAIN], "body", squash=(1.0, 0.76))
    s.lathe([(0.4, 1.8), (0.42, 1.98), (0.34, 2.02), (0.2, 2.36), (0.13, 2.4), (0.0, 2.4)], 12, cap, "body")
    # What runs over: a collar of goo, fat drips and a blob on the spout.
    s.lathe([(0.45, 1.72), (0.56, 1.7), (0.55, 1.82), (0.42, 1.88)], 14, goo, "body", squash=(1.0, 0.8))
    for x, y, low in ((-0.42, -0.36, 1.5), (0.3, -0.45, 1.54), (0.62, -0.12, 1.12), (-0.64, 0.05, 1.3), (0.2, 0.44, 1.2)):
        s.tube([(x * 0.86, y * 0.86, 1.76), (x * 1.1, y * 1.08, 1.6), (x * 1.24, y * 1.24, low)], [(0.12, 0.08), (0.11, 0.08), (0.1, 0.09)], 7, goo, "body")
        s.ball((x * 1.24, y * 1.24, low), (0.13, 0.1, 0.16), goo, "body", 8, 5)
    s.ball((0.05, -0.03, 2.42), (0.19, 0.18, 0.13), goo, "body", 9, 6)
    s.tube([(0.16, -0.1, 2.42), (0.25, -0.18, 2.3), (0.27, -0.2, 2.16)], [(0.07, 0.07), (0.07, 0.07), (0.08, 0.08)], 6, goo, "body")
    s.lathe([(0.872, 0.6), (0.872, 0.76)], 18, PAPER, "body", squash=(1.0, 0.77))
    eyes(s, -0.58, 1.34, 0.31, 1.05, DEEP, cross=-12)
    mouth(s, -0.67, 0.93, 0.42, 0.2, teeth=(-0.3, 0.3))
    # A string of goo between its lips.
    s.tube([(0.02, -0.75, 1.06), (0.03, -0.77, 0.93), (0.02, -0.75, 0.8)], [(0.05, 0.03), (0.025, 0.02), (0.05, 0.03)], 6, goo, "body")
    fists(s, 0.86, 1.02, DEEP, goo, 0.23)
    legs(s, DEEP, cap, 0.4)
    return s


def compass() -> kit.Soldier:
    """A pair of compasses with a protractor for each wing: a needle for one foot, a pencil for the other."""
    s = kit.Soldier()
    s.lathe([(0.0, -0.32), (0.5, -0.32), (0.58, -0.22), (0.58, 0.22), (0.5, 0.32), (0.0, 0.34)], 18, [MAIN] * 5, "body", facing(0, 0, 1.75))
    s.lathe([(0.44, 0.32), (0.42, 0.37), (0.0, 0.38)], 18, SOFT, "body", facing(0, 0, 1.75))
    s.lathe([(0.17, 2.26), (0.2, 2.34), (0.13, 2.42), (0.13, 2.56), (0.19, 2.6), (0.15, 2.72), (0.0, 2.74)], 10, kit.GOLD, "body")
    for side, bone in ((1, "leg.l"), (-1, "leg.r")):
        s.tube([(side * 0.26, 0, 1.42), (side * 0.5, 0, 0.92), (side * 0.66, 0, 0.42)], [(0.17, 0.14), (0.15, 0.13), (0.12, 0.11)], 8, STEEL, bone)
        s.lathe([(0.17, 0.0), (0.19, 0.05), (0.19, 0.16), (0.17, 0.2)], 10, kit.GOLD, bone, Matrix.Translation((side * 0.63, 0, 0.42)))
    s.lathe([(0.0, 0.0), (0.07, 0.03), (0.09, 0.2), (0.11, 0.44)], 8, DARK_STEEL, "leg.l", Matrix.Translation((0.68, 0, 0.0)))
    s.lathe([(0.0, 0.0), (0.05, 0.08), (0.15, 0.24), (0.15, 0.48)], 6, [DEEP, kit.paint("FFE3B4"), MAIN], "leg.r", Matrix.Translation((-0.68, 0, 0.0)))
    # Wings: half a protractor each, toothed where its degrees are.
    for side in (-1, 1):
        arc = [(side * (0.42 + 0.98 * math.sin(a)), 1.42 + 0.98 * math.cos(a) * 0.92) for a in (math.radians(d) for d in range(4, 119, 14))]
        wing = arc + [(side * 0.42, 1.12)]
        frame.slab(s, wing if side < 0 else wing[::-1], 0.2, 0.32, DEEP, SOFT, SOFT, "body", 0.05)
        for k, a in enumerate(math.radians(d) for d in range(12, 112, 16)):
            out = Vector((side * math.sin(a), 0, math.cos(a) * 0.92))
            deep = 0.24 if k % 2 == 0 else 0.15
            s.tube([Vector((side * 0.42, 0.18, 1.42)) + out * (0.9 - deep), Vector((side * 0.42, 0.18, 1.42)) + out * 0.9], [(0.028, 0.02)] * 2, 4, PAPER, "body")
    eyes(s, -0.38, 1.86, 0.23, 0.86, DEEP, cross=18)
    mouth(s, -0.38, 1.5, 0.27, 0.13)
    return s


CAST = {"Eraser": eraser, "Scissors": scissors, "Highlighter": highlighter, "Stapler": stapler, "Glue": glue, "Compass": compass}


def main() -> None:
    asked = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for name in asked or CAST:
        bpy.ops.wm.read_factory_settings(use_empty=True)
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
