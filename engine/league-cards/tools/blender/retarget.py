"""Clips taken from Quaternius' Universal Animation Libraries and retargeted onto Kenney's rig.

Each source bone's rotation away from its own rest (both rigs rest in a T-pose, facing -Y) is
given to the matching Kenney bone; the hips' travel is scaled by the ratio of leg lengths.
"""

import bpy

from clips import smooth
from rig import lerp_pose

# Kenney bone: (UAL1 bone, UAL2 bone)
BONES = {
    "Hips": ("DEF-hips", "pelvis"),
    "Spine": ("DEF-spine.001", "spine_01"),
    "Chest": ("DEF-spine.002", "spine_02"),
    "UpperChest": ("DEF-spine.003", "spine_03"),
    "Neck": ("DEF-neck", "neck_01"),
    "Head": ("DEF-head", "Head"),
}
for side, s1, s2 in (("Left", "L", "l"), ("Right", "R", "r")):
    BONES.update({
        f"{side}Shoulder": (f"DEF-shoulder.{s1}", f"clavicle_{s2}"),
        f"{side}Arm": (f"DEF-upper_arm.{s1}", f"upperarm_{s2}"),
        f"{side}ForeArm": (f"DEF-forearm.{s1}", f"lowerarm_{s2}"),
        f"{side}Hand": (f"DEF-hand.{s1}", f"hand_{s2}"),
        f"{side}UpLeg": (f"DEF-thigh.{s1}", f"thigh_{s2}"),
        f"{side}Leg": (f"DEF-shin.{s1}", f"calf_{s2}"),
        f"{side}Foot": (f"DEF-foot.{s1}", f"foot_{s2}"),
        f"{side}Toes": (f"DEF-toe.{s1}", f"ball_{s2}"),
    })
LIBRARY_COLUMN = {"ual1": 0, "ual2": 1}

# name: the source segments played one after the other, (library, clip, first frame, last frame)
# in the source's frames at 30 fps (None for the clip's own end), the clip's length in seconds,
# how long it takes to blend in from the idle pose, and whether the body is kept above the floor.
CLIPS = {
    "tackle": {
        "segments": [("ual2", "Slide_Start", 4, None), ("ual2", "Slide_Exit", None, 12)],
        "seconds": 0.9, "blend_in": 0.0, "ground": True,
    },
    "fall": {
        "segments": [("ual1", "Death01", 8, 45)],
        "seconds": 1.0, "blend_in": 0.12, "ground": True,
    },
}


class Source:
    """A library's armature, imported once."""

    def __init__(self, path, import_new):
        bpy.context.scene.render.fps = 30
        bpy.context.scene.render.fps_base = 1
        before = set(bpy.data.actions)
        self.objects = import_new(bpy.ops.import_scene.gltf, path)
        self.actions = {a.name: a for a in bpy.data.actions if a not in before}
        self.arm = next(o for o in self.objects if o.type == "ARMATURE")
        self.arm.animation_data_create()
        self.rest = {b.name: b.matrix_local.copy() for b in self.arm.data.bones}


def leg_length(heads, up, foot):
    return (heads[up] - heads[foot]).length


def sample(rig, base, source, column, action, first, last):
    """Every source frame from `first` to `last`, as poses of `rig`."""
    arm = source.arm
    arm.animation_data.action = action
    if action.slots:
        arm.animation_data.action_slot = action.slots[0]
    start, end = action.frame_range
    first = int(start if first is None else first)
    last = int(end if last is None else last)
    src_heads = {n: m.translation for n, m in source.rest.items()}
    hips_src = BONES["Hips"][column]
    thigh, foot = BONES["RightUpLeg"][column], BONES["RightFoot"][column]
    scale = (rig.head["RightUpLeg"] - rig.head["RightFoot"]).length / leg_length(src_heads, thigh, foot)
    poses = []
    for f in range(first, last + 1):
        bpy.context.scene.frame_set(f)
        D = {}
        for target, names in BONES.items():
            pb = arm.pose.bones[names[column]]
            D[target] = pb.matrix.to_quaternion() @ source.rest[names[column]].to_quaternion().inverted()
        pose = base.copy()
        rig.from_world(pose, D)
        pose.t = (arm.pose.bones[hips_src].matrix.translation - src_heads[hips_src]) * scale
        poses.append(pose)
    arm.animation_data.action = None
    return poses


def retime(poses, seconds):
    """`poses` resampled to `seconds` at 30 fps."""
    count = max(1, round(seconds * 30))
    out = []
    for i in range(count + 1):
        x = (len(poses) - 1) * i / count
        j = min(int(x), len(poses) - 2)
        out.append(lerp_pose(poses[j], poses[j + 1], x - j))
    return out


def build(rig, idle, sources, import_new, remove, ground):
    """The retargeted clips, by name."""
    loaded, out = {}, {}
    for name, spec in CLIPS.items():
        poses = []
        for lib, clip, first, last in spec["segments"]:
            if lib not in loaded:
                loaded[lib] = Source(sources[lib], import_new)
            src = loaded[lib]
            part = sample(rig, idle, src, LIBRARY_COLUMN[lib], src.actions[clip], first, last)
            poses.extend(part if not poses else part[1:])
        poses = retime(poses, spec["seconds"])
        blend = spec["blend_in"] * 30
        if blend:
            poses = [lerp_pose(idle, p, smooth(0, blend, i)) for i, p in enumerate(poses)]
        if spec["ground"]:
            ground(poses)
        out[name] = poses
    for source in loaded.values():
        remove(source.objects)
        for action in source.actions.values():
            bpy.data.actions.remove(action)
    return out
