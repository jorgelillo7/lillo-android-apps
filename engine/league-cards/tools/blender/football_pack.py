"""Builds assets/players/football.glb: Kenney's characterMedium with the footballers' clips.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P football_pack.py -- [--out <glb>] [--cache <dir>] [--check]

Downloads the CC0 animation libraries below into the cache (default ~/.cache/lillo-3d), checks
their SHA-256, retargets or keys every clip on Kenney's rig at 30 fps in place, and exports one
glb with the mesh, the armature and the clips. Kenney's own idle, run and jump are baked in too,
so every clip shares the glb's bone rests.

Sources (all CC0 1.0, credited in assets/players/License-football.txt):
- Kenney, Animated Characters 1.1: characterMedium.fbx, idle.fbx, run.fbx, jump.fbx (committed).
- Quaternius, Universal Animation Library [Standard]:
  https://opengameart.org/sites/default/files/universal_animation_librarystandard.zip
  sha256 18ff1a7215f4852b320203e8aaf02a1578b5c8eef9027fbaedfcedc7b85a3ac2
- Quaternius, Universal Animation Library 2 [Standard]:
  https://opengameart.org/sites/default/files/universal_animation_library_2standard.zip
  sha256 ec0e40d6d78fe9aaad59e322f40865a8675c22f0745e291622e54520391a9217
"""

import hashlib
import math
import os
import subprocess
import sys
import zipfile

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import clips  # noqa: E402
import retarget  # noqa: E402
from rig import Rig  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
PLAYERS = os.path.normpath(os.path.join(HERE, "..", "..", "assets", "players"))
FPS = 30
USER_AGENT = "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0 Safari/537.36"

LIBRARIES = {
    "ual1": (
        "https://opengameart.org/sites/default/files/universal_animation_librarystandard.zip",
        "18ff1a7215f4852b320203e8aaf02a1578b5c8eef9027fbaedfcedc7b85a3ac2",
        "Animation Library[Standard]/Godot/AnimationLibrary_Godot_Standard.glb",
    ),
    "ual2": (
        "https://opengameart.org/sites/default/files/universal_animation_library_2standard.zip",
        "ec0e40d6d78fe9aaad59e322f40865a8675c22f0745e291622e54520391a9217",
        "Universal Animation Library 2 [Standard]/Unreal-Godot/UAL2_Standard.glb",
    ),
}
KENNEY_CLIPS = {"idle": "idle.fbx", "run": "run.fbx", "jump": "jump.fbx"}
# Clips the game plays looping; the others play once and hold their last frame.
LOOPS = {"idle", "run", "celebrate", "cry", "cheer"}


def options():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = {"out": os.path.join(PLAYERS, "football.glb"), "cache": os.path.expanduser("~/.cache/lillo-3d")}
    i = 0
    while i < len(a):
        if a[i] == "--check":
            out["check"], i = True, i + 1
        else:
            out[a[i].lstrip("-")], i = a[i + 1], i + 2
    return out


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def fetch(cache, key):
    """The library's glb, downloaded and checked once; its zip stays in its own cache folder."""
    url, digest, member = LIBRARIES[key]
    folder = os.path.join(cache, key)
    os.makedirs(folder, exist_ok=True)
    archive = os.path.join(folder, os.path.basename(url))
    if not os.path.exists(archive) or sha256(archive) != digest:
        subprocess.run(["curl", "-fsSL", "-A", USER_AGENT, "-o", archive, url], check=True)
    if sha256(archive) != digest:
        raise SystemExit(f"{key}: checksum mismatch for {archive}")
    target = os.path.join(folder, os.path.basename(member))
    if not os.path.exists(target):
        with zipfile.ZipFile(archive) as z, open(target, "wb") as out:
            out.write(z.read(member))
    return target


def import_new(op, path):
    before = set(bpy.data.objects)
    op(filepath=path)
    return [o for o in bpy.data.objects if o not in before]


def remove(objects):
    for o in objects:
        bpy.data.objects.remove(o, do_unlink=True)


def read_action(arm, rig, action, fps, first=None, last=None):
    """`action` (keyed at `fps`) played on `arm` and sampled at FPS, as poses of `rig`.

    `arm` is the armature the action was made for: its bones' world matrices are what the clip
    shows, whatever its rest pose.

    `first` and `last` trim it, in source frames.
    """
    arm.animation_data.action = action
    if action.slots:
        arm.animation_data.action_slot = action.slots[0]
    start, end = action.frame_range
    start = start if first is None else first
    end = end if last is None else last
    count = max(1, round((end - start) / fps * FPS))
    poses = []
    for i in range(count + 1):
        f = start + (end - start) * i / count
        bpy.context.scene.frame_set(int(f), subframe=f - int(f))
        poses.append(rig.read(arm))
    arm.animation_data.action = None
    return poses


def write_action(arm, rig, name, poses):
    """Bake `poses` (one per frame from 0) into a new action named `name` on `arm`."""
    action = bpy.data.actions.new(name)
    action.use_fake_user = True
    arm.animation_data.action = action
    previous = {}
    for frame, pose in enumerate(poses):
        basis = rig.basis(pose)
        for pb in arm.pose.bones:
            m = basis[pb.name]
            q = m.to_quaternion()
            if pb.name in previous and previous[pb.name].dot(q) < 0:
                q.negate()
            previous[pb.name] = q
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = q
            pb.location = m.translation
            pb.scale = (1, 1, 1)
            pb.keyframe_insert("rotation_quaternion", frame=frame, group=pb.name)
            pb.keyframe_insert("location", frame=frame, group=pb.name)
    action.frame_range = (0, len(poses) - 1)
    arm.animation_data.action = None
    return action


def lowest(arm, mesh, rig, pose):
    """The height of the skin's lowest point in `pose`."""
    import numpy as np

    basis = rig.basis(pose)
    for pb in arm.pose.bones:
        pb.rotation_quaternion = basis[pb.name].to_quaternion()
        pb.location = basis[pb.name].translation
    bpy.context.view_layer.update()
    evaluated = mesh.evaluated_get(bpy.context.evaluated_depsgraph_get())
    data = evaluated.to_mesh()
    co = np.empty(len(data.vertices) * 3, dtype=np.float64)
    data.vertices.foreach_get("co", co)
    evaluated.to_mesh_clear()
    m = np.array(mesh.matrix_world)
    return float((co.reshape(-1, 3) @ m[2, :3] + m[2, 3]).min())


def ground(arm, mesh, rig, poses, settle=None):
    """Lift each pose whose skin dips under the floor so its lowest point rests on it.

    Poses where `settle(index)` holds are also lowered onto the floor when they float.
    """
    for index, pose in enumerate(poses):
        low = lowest(arm, mesh, rig, pose)
        if low < 0 or (settle and settle(index)):
            pose.t.z -= low


def check(arm, mesh, rig, idle, made, loops):
    """Prints per clip: lowest skin point, how far a grounded foot slides, and the seams."""
    height = max(v.z for v in rig.head.values())

    def gap(a, b):
        angle = max(min(d, 2 * math.pi - d) for d in (a.l[n].rotation_difference(b.l[n]).angle for n in a.l))
        return math.degrees(angle), (a.t - b.t).length / height

    for name, poses in made.items():
        lows = [lowest(arm, mesh, rig, p) / height for p in poses]
        low = min(lows)
        slide = {}
        for side in ("Left", "Right"):
            spots = [rig.fk(p)[1][f"{side}Foot"] for p in poses]
            down = [v for v in spots if v.z < rig.head[f"{side}Foot"].z + 0.05]
            slide[side] = max(((a - b).xy.length for a in down for b in down), default=0.0) / height
        line = f"CHECK {name}: lowest {low:+.3f} at frame {lows.index(low)}, grounded foot slide L {slide['Left']:.3f} R {slide['Right']:.3f}"
        if name in loops:
            line += ", loop seam %.2f deg / %.3f" % gap(poses[0], poses[-1])
        else:
            line += ", from idle %.1f deg / %.3f, to idle %.1f deg / %.3f" % (gap(idle, poses[0]) + gap(idle, poses[-1]))
        print(line + " (lengths are fractions of the model's height)")


def main():
    opt = options()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.fps = FPS
    scene.render.fps_base = 1

    model = import_new(bpy.ops.import_scene.fbx, os.path.join(PLAYERS, "characterMedium.fbx"))
    arm = next(o for o in model if o.type == "ARMATURE")
    arm.name = "Root"
    arm.animation_data_create()
    rig = Rig(arm)
    for o in model:
        if o.type == "MESH":
            o.data.materials.clear()
    for action in list(bpy.data.actions):
        bpy.data.actions.remove(action)

    baked = {}
    for name, file in KENNEY_CLIPS.items():
        objs = import_new(bpy.ops.import_scene.fbx, os.path.join(PLAYERS, file))
        action = next(a for a in bpy.data.actions if a.name.endswith("|" + name.capitalize()))
        source = next(o for o in objs if o.type == "ARMATURE")
        source.animation_data_create()
        baked[name] = read_action(source, rig, action, scene.render.fps / scene.render.fps_base)
        remove(objs)
        for a in list(bpy.data.actions):
            bpy.data.actions.remove(a)
    idle = baked["idle"][0]
    scene.render.fps, scene.render.fps_base = FPS, 1

    sources = {key: fetch(opt["cache"], key) for key in LIBRARIES}
    made = dict(baked)
    mesh = next(o for o in model if o.type == "MESH")

    def floor(poses, settle=None):
        ground(arm, mesh, rig, poses, settle)

    made.update(clips.build(rig, idle, floor))
    made.update(retarget.build(rig, idle, sources, import_new, remove, floor))
    scene.render.fps, scene.render.fps_base = FPS, 1

    if "check" in opt:
        check(arm, mesh, rig, idle, made, LOOPS)
    for action in list(bpy.data.actions):
        bpy.data.actions.remove(action)
    for name, poses in made.items():
        write_action(arm, rig, name, poses)

    for o in bpy.data.objects:
        o.select_set(o in model)
    bpy.context.view_layer.objects.active = arm
    scene.frame_set(0)
    for pb in arm.pose.bones:
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
    bpy.ops.export_scene.gltf(
        filepath=opt["out"],
        export_format="GLB",
        use_selection=True,
        export_animations=True,
        export_animation_mode="ACTIONS",
        export_force_sampling=True,
        export_frame_step=1,
        export_anim_slide_to_zero=True,
        export_def_bones=False,
        export_reset_pose_bones=True,
        export_materials="NONE",
        export_morph=False,
        export_yup=True,
    )
    print("EXPORTED", opt["out"], os.path.getsize(opt["out"]), "bytes,", len(made), "clips:", ", ".join(made))


main()
