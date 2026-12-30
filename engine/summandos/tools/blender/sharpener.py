"""Builds assets/bosses/Sharpener.glb: the desk world's boss, a pencil sharpener on two short legs. The
pencil hole is its mouth and the blade over it, screwed on, its row of teeth; wood shavings curl
out of its head. Painted like soldiers.py's figures: UV.x is 1 where the boss's own colour goes.

It has its own small rig and three clips, named like the other bosses' so the game plays them the
same way: Walking_B (a waddle), 2H_Melee_Attack_Chop (rears back, bites, chews) and Idle_Combat. It
looks towards -y and is 2.4 units tall, KayKit's height.

Usage (repo root):
    /Applications/Blender.app/Contents/MacOS/Blender -b -P engine/summandos/tools/blender/sharpener.py
"""

import math
import os
import sys

import bpy
from mathutils import Euler, Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import soldiers as kit  # noqa: E402

OUT = os.path.join(kit.GAME, "assets", "bosses", "Sharpener.glb")
FPS = 24
# Each bone's joint; all point up.
JOINTS = {"root": (0, 0, 0), "body": (0, 0, 0.45), "jaw": (0, -0.62, 1.3), "brow": (0, -0.7, 1.95),
          "leg.l": (0.42, 0, 0.5), "leg.r": (-0.42, 0, 0.5)}


def slab(s: kit.Soldier, outline: list, y0: float, y1: float, sides, front, back, bone: str, bevel: float = 0.07, place: Matrix = Matrix()) -> None:
    """`outline` [(x, z)] anticlockwise seen from the front, from y0 (front) to y1 with cut edges."""
    middle = Vector((sum(p[0] for p in outline) / len(outline), sum(p[1] for p in outline) / len(outline)))
    small = [middle + (Vector(p) - middle) * (1 - bevel) for p in outline]
    count = len(outline)
    rings = [(small, y0), (outline, y0 + bevel), (outline, y1 - bevel), (small, y1)]
    points = [(p[0], y, p[1]) for ring, y in rings for p in ring]
    faces, paints = [], []
    for n in range(3):
        for i in range(count):
            j = (i + 1) % count
            faces.append((n * count + i, (n + 1) * count + i, (n + 1) * count + j, n * count + j))
            paints.append(sides)
    faces += [tuple(range(count)), tuple(reversed(range(3 * count, 4 * count)))]
    paints += [front, back]
    s.add(points, faces, paints, bone, place)


def sharpener() -> kit.Soldier:
    s = kit.Soldier()
    enamel, deep = kit.squad(1.0, kit.LACQUER), kit.squad(0.72, kit.PLASTIC)
    steel, dark = kit.STEEL, kit.DARK_STEEL
    # The body: a wedge, wide at the foot and the head and pinched where fingers hold it.
    shape = [(-0.86, 0.42), (0.86, 0.42), (0.92, 0.62), (0.74, 0.95), (0.72, 1.35), (0.94, 1.75), (0.94, 2.02), (0.78, 2.12), (-0.78, 2.12),
             (-0.94, 2.02), (-0.94, 1.75), (-0.72, 1.35), (-0.74, 0.95), (-0.92, 0.62)]
    slab(s, shape, -0.55, 0.6, enamel, steel, deep, "body")
    # The steel plate of its face, standing proud, and the ridges of the grip.
    slab(s, [(x * 0.9, 1.27 + (z - 1.27) * 0.9) for x, z in shape], -0.66, -0.5, steel, steel, steel, "body", 0.03)
    for side in (-1, 1):
        for z in (1.0, 1.15, 1.3):
            s.box((side * 0.73, 0.02, z), (0.1, 0.9, 0.075), 0.02, dark, "body")
    # The mouth: a steel ring round a hole, dark and painted as deep, with a tongue.
    mouth = Matrix.Translation((0, -0.62, 0.92)) @ Matrix.Rotation(math.radians(90), 4, "X")
    s.lathe([(0.0, 0.055), (0.34, 0.06), (0.49, 0.065), (0.5, 0.13), (0.58, 0.13), (0.62, 0.0)], 18,
            [kit.paint("2A1424"), kit.paint("57243F"), dark, steel, steel], "body", mouth, squash=(1.12, 0.86))
    s.ball((0, -0.69, 0.68), (0.27, 0.07, 0.1), kit.paint("FF7F9C", kit.PLASTIC), "body", 9, 5)
    # The blade: a bright plate with rounded teeth, held by one big screw.
    tip = Matrix.Translation((0, -0.76, 1.33)) @ Matrix.Rotation(math.radians(-7), 4, "Y")
    teeth, count = [], 5
    for i in range(count):
        x = -0.62 + 1.24 * i / count
        w = 1.24 / count
        teeth += [(x + w * 0.12, -0.12), (x + w * 0.36, -0.27), (x + w * 0.64, -0.27), (x + w * 0.88, -0.12)]
    slab(s, teeth + [(0.7, 0.0), (0.66, 0.2), (-0.66, 0.2), (-0.7, 0.0)], -0.05, 0.05, kit.paint("DCE8F6", kit.METAL), kit.paint("EAF2FB", kit.METAL),
         steel, "jaw", 0.02, tip)
    screw = Matrix.Translation((0, -0.83, 1.4)) @ Matrix.Rotation(math.radians(90), 4, "X")
    s.lathe([(0.15, -0.02), (0.15, 0.04), (0.1, 0.075), (0.0, 0.08)], 10, kit.GOLD, "jaw", screw)
    s.box((0, 0, 0.085), (0.2, 0.04, 0.02), 0.005, kit.LEATHER, "jaw", screw @ Matrix.Rotation(math.radians(35), 4, "Z"))
    # Eyes under heavy brows: grumpy, not cruel.
    for side in (-1, 1):
        s.ball((side * 0.31, -0.66, 1.8), (0.235, 0.13, 0.25), kit.paint("FFFFFF", kit.PLASTIC), "body", 12, 7)
        s.ball((side * 0.26, -0.775, 1.77), (0.11, 0.05, 0.135), kit.EYE, "body", 9, 5)
        s.ball((side * 0.26 - 0.04, -0.82, 1.83), (0.035, 0.02, 0.045), kit.paint("FFFFFF"), "body", 5, 3)
        s.box((0, 0, 0), (0.52, 0.17, 0.12), 0.04, deep, "brow",
              Matrix.Translation((side * 0.32, -0.74, 2.02)) @ Matrix.Rotation(math.radians(side * -13), 4, "Y"))
    # Shavings: coils with a painted edge, for hair, and one stuck to its side.
    for x, y, z, turn, size in ((-0.42, -0.1, 2.16, 15, 0.95), (0.05, 0.05, 2.22, -25, 1.25), (0.46, -0.05, 2.16, 40, 0.9), (0.9, -0.2, 0.75, 80, 0.6)):
        coil(s, Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(turn), 4, "Z") @ Matrix.Scale(size, 4))
    for side, bone in ((1, "leg.l"), (-1, "leg.r")):
        s.tube([(side * 0.42, 0, 0.55), (side * 0.44, 0, 0.16)], [(0.17, 0.17), (0.15, 0.15)], 8, dark, bone)
        s.lathe([(0.0, 0.0), (0.92, 0.0), (1.0, 0.08), (0.84, 0.24), (0.0, 0.33)], 10, enamel, bone,
                Matrix.Translation((side * 0.45, -0.12, 0)) @ Matrix.Diagonal((0.3, 0.42, 1, 1)))
    return s


def coil(s: kit.Soldier, place: Matrix) -> None:
    """A curl of wood standing on its edge, seen from the front."""
    steps, points = 13, []
    for i in range(steps):
        angle = -0.9 + i * 0.62
        radius = 0.3 - 0.017 * i
        centre = Vector((0.0, 0.0, 0.2))
        for y, share in ((-0.16, 1.0), (0.1, 0.94), (0.17 + 0.05 * (i % 2), 0.9)):
            points.append(centre + Vector((radius * share * math.cos(angle), y - 0.02 * i, radius * share * math.sin(angle))))
    for i in range(steps - 1):
        for k, look in ((0, kit.paint("F6CF97")), (1, kit.squad(1.0))):
            a = i * 3 + k
            for face in ((a, a + 1, a + 4, a + 3), (a + 3, a + 4, a + 1, a)):
                s.add([points[v] for v in face], [(0, 1, 2, 3)], look, "body", place)


def pose_at(clip: str, t: float) -> dict:
    """{bone: (move, turn in degrees, scale)} at `t` (0 to 1) through `clip`."""
    turn = math.tau * t
    if clip == "Walking_B":
        step = math.sin(turn)
        bounce = abs(math.cos(turn))
        return {"body": ((0.05 * step, 0, 0.07 * bounce), (2 * math.cos(2 * turn), 7 * step, 4 * step), 1 + 0.02 * (0.5 - bounce)),
                "leg.l": ((0, -0.24 * math.cos(turn), max(0.0, 0.2 * -step)), (-24 * math.cos(turn), 0, 0), 1),
                "leg.r": ((0, 0.24 * math.cos(turn), max(0.0, 0.2 * step)), (24 * math.cos(turn), 0, 0), 1),
                "jaw": ((0, 0, 0.05 + 0.05 * math.sin(2 * turn)), (0, 0, 0), 1), "brow": ((0, 0, 0.02 * math.sin(2 * turn)), (0, 0, 0), 1)}
    if clip == "Idle_Combat":
        return {"body": ((0, 0, 0.02 * math.sin(turn)), (0, 0, 0), 1 + 0.012 * math.sin(turn)), "jaw": ((0, 0, 0.04 + 0.03 * math.sin(turn)), (0, 0, 0), 1)}
    # Rears back with its mouth open, throws itself forward, snaps shut and chews three times.
    keys = [(0.0, 0, 0, 0.0, 0), (0.24, -17, 0.16, 0.2, 0.09), (0.42, 27, -0.34, 0.2, 0.05), (0.5, 24, -0.32, -0.16, -0.05), (0.6, 18, -0.24, 0.12, 0),
            (0.68, 17, -0.22, -0.16, -0.05), (0.76, 12, -0.14, 0.1, 0), (0.84, 9, -0.08, -0.12, -0.03), (1.0, 0, 0, 0.0, 0)]
    for a, b in zip(keys, keys[1:]):
        if t <= b[0]:
            share = (t - a[0]) / (b[0] - a[0])
            share = share * share * (3 - 2 * share)
            lean, reach, bite, brow = (x + (y - x) * share for x, y in zip(a[1:], b[1:]))
            break
    return {"body": ((0, reach, 0), (lean, 0, 0), 1), "jaw": ((0, 0, bite), (0, 0, 0), 1), "brow": ((0, 0, brow), (0, 0, 0), 1)}


def rig() -> bpy.types.Object:
    data = bpy.data.armatures.new("rig")
    result = bpy.data.objects.new("rig", data)
    bpy.context.scene.collection.objects.link(result)
    bpy.context.view_layer.objects.active = result
    bpy.ops.object.mode_set(mode="EDIT")
    for name, joint in JOINTS.items():
        bone = data.edit_bones.new(name)
        bone.head, bone.tail = joint, Vector(joint) + Vector((0, 0, 0.2))
        if name != "root":
            bone.parent = data.edit_bones["body" if name in ("jaw", "brow") else "root"]
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.scene.render.fps = FPS
    result.animation_data_create()
    for clip, seconds in (("Walking_B", 0.9), ("2H_Melee_Attack_Chop", 1.05), ("Idle_Combat", 1.6)):
        action = bpy.data.actions.new(clip)
        result.animation_data.action = action
        frames = round(seconds * FPS)
        for frame in range(frames + 1):
            pose = pose_at(clip, frame / frames)
            for name in JOINTS:
                move, turn, scale = pose.get(name, ((0, 0, 0), (0, 0, 0), 1))
                bone = result.pose.bones[name]
                bone.rotation_mode = "QUATERNION"
                # From the world's axes to the bone's own, whose y points up.
                rest = bone.bone.matrix_local.to_3x3()
                bone.location = rest.inverted() @ Vector(move)
                bone.rotation_quaternion = (rest.inverted() @ Euler([math.radians(a) for a in turn]).to_matrix() @ rest).to_quaternion()
                bone.scale = (scale,) * 3
                for channel in ("location", "rotation_quaternion", "scale"):
                    bone.keyframe_insert(channel, frame=frame)
        result.animation_data.action = None
        track = result.animation_data.nla_tracks.new()
        track.name = clip
        track.strips.new(clip, 0, action)
    return result


def main() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bones = rig()
    for body in kit.mesh_of("sharpener", sharpener()):
        body.parent = bones
        body.modifiers.new("rig", "ARMATURE").object = bones
    bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_animation_mode="NLA_TRACKS", export_force_sampling=False,
                              export_yup=True, export_vertex_color="ACTIVE", export_all_vertex_colors=False)
    print(f"wrote {OUT} ({os.path.getsize(OUT)} bytes)")


if __name__ == "__main__":
    main()
