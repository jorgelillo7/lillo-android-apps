"""The clips keyed by hand on Kenney's rig, as poses on top of the idle pose.

Offsets are Euler degrees in the parent bone's frame, with the rest (T-pose) axes: X bends the
spine and head forward, swings a thigh back and bends a knee; Y leans the spine to his left and
raises the right arm (lowers the left); Z turns the spine to his left and swings the right arm
forward. `both()` mirrors a right-side offset onto the left. Root offsets move HipsCtrl in
armature units (the model is about 4.7 tall, hips at 1.24; -Y is forward, +X his left).
"""

import math

from mathutils import Vector

from rig import LEGS, ARMS, Pose, euler, mirror_name

FPS = 30


def both(name, rx=0.0, ry=0.0, rz=0.0, left=None):
    """Right{name} gets the offset and Left{name} its mirror (or `left`, mirrored too)."""
    lx, ly, lz = left if left is not None else (rx, ry, rz)
    return {"Right" + name: (rx, ry, rz), "Left" + name: (lx, -ly, -lz)}


def key(*parts, root=(0, 0, 0)):
    out = {"root": root}
    for p in parts:
        out.update(p)
    return out


def _hermite(times, values, loop, length):
    """Catmull-Rom through (times, values), flat at the ends unless it loops."""
    n = len(times)

    def tangent(i):
        if loop:
            ip, inx = (i - 1) % n, (i + 1) % n
            tp = times[ip] - (length if i == 0 else 0)
            tn = times[inx] + (length if i == n - 1 else 0)
            return (values[inx] - values[ip]) / (tn - tp)
        if i == 0 or i == n - 1:
            return 0.0
        return (values[i + 1] - values[i - 1]) / (times[i + 1] - times[i - 1])

    def at(t):
        if loop:
            t = t % length
        if t <= times[0]:
            if not loop:
                return values[0]
        for i in range(n):
            t0 = times[i]
            last = i == n - 1
            if last and not loop:
                return values[-1]
            t1 = times[0] + length if last else times[i + 1]
            v1 = values[0] if last else values[i + 1]
            if t0 <= t <= t1:
                h = t1 - t0
                s = (t - t0) / h
                m0, m1 = tangent(i) * h, tangent(0 if last else i + 1) * h
                s2, s3 = s * s, s * s * s
                return ((2 * s3 - 3 * s2 + 1) * values[i] + (s3 - 2 * s2 + s) * m0
                        + (-2 * s3 + 3 * s2) * v1 + (s3 - s2) * m1)
        return values[0]

    return at


def animate(rig, base, length, keys, loop=False, post=None, extra=None):
    """Poses at FPS from `keys` [(seconds, key(...))]; a loop's last frame equals its first.

    `extra(t)` adds offsets (same form as a key) on top of the interpolation; `post(t, pose)`
    fixes the pose afterwards (IK).
    """
    keys = sorted(keys, key=lambda k: k[0])
    if loop and keys[-1][0] >= length - 1e-6:
        keys = keys[:-1]
    times = [k[0] for k in keys]
    channels = set()
    for _, spec in keys:
        channels.update(spec)
    curves = {}
    for ch in channels:
        width = 3
        for i in range(width):
            vals = [float(spec.get(ch, (0, 0, 0))[i]) for _, spec in keys]
            curves[(ch, i)] = _hermite(times, vals, loop, length)
    frames = round(length * FPS)
    poses = []
    for f in range(frames + 1):
        t = f / FPS if not (loop and f == frames) else 0.0
        offs = {ch: [curves[(ch, i)](t) for i in range(3)] for ch in channels}
        if extra:
            for ch, v in extra(t).items():
                cur = offs.setdefault(ch, [0, 0, 0])
                for i in range(3):
                    cur[i] += v[i]
        pose = base.copy()
        for ch, v in offs.items():
            if ch == "root":
                pose.t = base.t + Vector(v)
            else:
                pose.l[ch] = euler(*v) @ base.l[ch]
        if post:
            post(t, pose)
        poses.append(pose)
    return poses


def smooth(a, b, t):
    """0 before a, 1 after b, eased between (a > b runs the other way)."""
    if a > b:
        return 1.0 - smooth(b, a, t)
    if t <= a:
        return 0.0
    if t >= b:
        return 1.0
    s = (t - a) / (b - a)
    return s * s * (3 - 2 * s)


class Feet:
    """Keeps feet on the spots and angles they have in `base`, with a weight per foot over time."""

    def __init__(self, rig, base, weights, offsets=None):
        self.rig = rig
        D, P = rig.fk(base)
        self.spot = {s: P[LEGS[s][2]].copy() for s in LEGS}
        self.angle = {s: D[LEGS[s][2]].copy() for s in LEGS}
        # Where each knee points in the idle pose, in the hips' frame, so IK keeps idle's knees.
        self.pole = {}
        for side, (up, lo, end) in LEGS.items():
            line = (P[end] - P[up]).normalized()
            knee = P[lo] - P[up]
            self.pole[side] = D["Hips"].inverted() @ (knee - line * knee.dot(line)).normalized()
        self.weights = weights
        self.offsets = offsets or {}

    def __call__(self, t, pose):
        rig = self.rig
        for side, weight in self.weights.items():
            w = weight(t)
            if w <= 0:
                continue
            D, P = rig.fk(pose)
            up, lo, end = LEGS[side]
            target = self.spot[side] + Vector(self.offsets.get(side, lambda t: (0, 0, 0))(t))
            target = P[end].lerp(target, w)
            angle = D[end].slerp(self.angle[side], w)
            rig.ik(pose, LEGS[side], target, D["Hips"] @ self.pole[side], end_rot=angle)


KICK_CONTACT_FRAME = round(0.28 * FPS)


def kick(rig, base):
    """Right-foot shot: wind-up, plant, contact at 40 %, follow-through, recover (0.7 s)."""
    length = 0.7
    keys = [
        (0.0, key()),
        (0.10, key(
            {"Hips": (0, 0, -8), "Spine": (4, 0, -4), "LeftArm": (0, -10, 0),
             "RightUpLeg": (10, 0, 0), "RightLeg": (25, 0, 0)},
            root=(0.06, 0.0, -0.08))),
        (0.20, key(
            {"Hips": (0, 0, -16), "Spine": (-6, -4, -10), "Chest": (-4, 0, -6),
             "RightUpLeg": (55, 0, 0), "RightLeg": (115, 0, 0), "RightFoot": (30, 0, 0),
             "LeftArm": (-10, -70, -30), "RightArm": (40, 20, 0), "LeftForeArm": (0, 0, -20)},
            root=(0.12, 0.04, -0.16))),
        (0.28, key(
            {"Hips": (0, 0, 8), "Spine": (-12, -6, 4), "Chest": (-4, 0, 4),
             "RightUpLeg": (-60, 0, -4), "RightLeg": (12, 0, 0), "RightFoot": (40, 0, 0),
             "LeftArm": (0, -80, -10), "RightArm": (-15, 35, 0), "LeftForeArm": (0, 0, -15)},
            root=(0.14, 0.0, -0.13))),
        (0.40, key(
            {"Hips": (0, 0, 18), "Spine": (-22, -6, 10), "Chest": (-6, 0, 6), "Head": (12, 0, 0),
             "RightUpLeg": (-105, 0, -8), "RightLeg": (5, 0, 0), "RightFoot": (35, 0, 0),
             "LeftArm": (10, -60, 0), "RightArm": (-35, 45, 10), "LeftForeArm": (0, 0, -10)},
            root=(0.12, -0.04, -0.12))),
        (0.55, key(
            {"Hips": (0, 0, 6), "Spine": (-4, -2, 4),
             "RightUpLeg": (-25, 0, 0), "RightLeg": (40, 0, 0), "RightFoot": (10, 0, 0),
             "LeftArm": (0, -20, 0), "RightArm": (-5, 10, 0)},
            root=(0.06, -0.02, -0.08))),
        (0.7, key()),
    ]
    feet = Feet(rig, base, {"Left": lambda t: 1.0, "Right": lambda t: smooth(0.17, 0.1, t) + smooth(0.58, 0.68, t)})
    return animate(rig, base, length, keys, post=feet)


FIST = {}
for _side in ("Right", "Left"):
    _sign = 1 if _side == "Right" else -1
    FIST.update({f"{_side}HandIndex1": (0, -60 * _sign, 0), f"{_side}HandIndex2": (0, -80 * _sign, 0),
                 f"{_side}HandIndex3": (0, -60 * _sign, 0), f"{_side}HandThumb1": (0, -20 * _sign, 25 * _sign)})


def planted(start_off, end_on, start_on=None, end_off=None):
    """A foot weight: 1 until it leaves around `start_off`, 0 in the air, 1 again from `end_on`."""
    def w(t):
        if t < start_off[1]:
            return smooth(start_off[1], start_off[0], t)
        return smooth(end_on[0], end_on[1], t)
    return w


def header(rig, base):
    """Jump-header: crouch, take off, arch, snap the head through at the top, land (0.8 s)."""
    keys = [
        (0.0, key()),
        (0.15, key(
            {"Spine": (18, 0, 0), "Chest": (6, 0, 0), "Head": (-8, 0, 0)},
            both("Arm", 45, -10, 0), both("ForeArm", 0, 0, 20),
            root=(0, 0.04, -0.32))),
        (0.28, key(
            {"Spine": (-4, 0, 0), "Head": (-10, 0, 0)},
            both("Arm", -40, 45, 0), both("ForeArm", 0, 0, 30),
            root=(0, 0, 0.12))),
        (0.40, key(
            {"Spine": (-22, 0, 0), "Chest": (-12, 0, 0), "Neck": (-10, 0, 0), "Head": (-18, 0, 0)},
            both("Arm", -20, 80, 0), both("ForeArm", 0, 0, 20),
            both("UpLeg", 25, 0, 0), both("Leg", 80, 0, 0), both("Foot", 20, 0, 0),
            root=(0, 0, 0.78))),
        (0.46, key(
            {"Spine": (22, 0, 0), "Chest": (14, 0, 0), "Neck": (14, 0, 0), "Head": (26, 0, 0)},
            both("Arm", 35, 55, 0), both("ForeArm", 0, 0, 25),
            both("UpLeg", -20, 0, 0), both("Leg", 50, 0, 0),
            root=(0, -0.05, 0.82))),
        (0.52, key(
            {"Spine": (18, 0, 0), "Chest": (10, 0, 0), "Neck": (8, 0, 0), "Head": (14, 0, 0)},
            both("Arm", 25, 40, 0), both("ForeArm", 0, 0, 20),
            both("UpLeg", -25, 0, 0), both("Leg", 40, 0, 0),
            root=(0, -0.05, 0.62))),
        (0.64, key(
            {"Spine": (12, 0, 0), "Chest": (4, 0, 0)},
            both("Arm", 10, 20, 0),
            root=(0, -0.02, -0.22))),
        (0.8, key()),
    ]
    weight = planted((0.27, 0.33), (0.58, 0.63))
    feet = Feet(rig, base, {"Left": weight, "Right": weight})
    return animate(rig, base, 0.8, keys, post=feet)


def dive(rig, base):
    """Keeper's dive to his right (-X): load, launch, fly stretched, land on his side (1.0 s).

    The body travels about 1.9 units to his right; the clip ends lying and holds there.
    """
    keys = [
        (0.0, key()),
        (0.14, key(
            {"Spine": (12, -6, 0), "Head": (-8, 0, 0)},
            both("Arm", 0, 35, 30), both("ForeArm", 0, 0, 30),
            root=(-0.12, 0, -0.35))),
        (0.34, key(
            {"Hips": (0, -55, 0), "Spine": (0, -8, 0), "Head": (0, 10, 0)},
            both("Arm", 0, 150, 10), both("ForeArm", 0, 0, 5),
            {"LeftUpLeg": (0, -10, 0), "RightUpLeg": (-15, 10, 0), "RightLeg": (40, 0, 0)},
            root=(-1.0, 0, 0.35))),
        (0.55, key(
            {"Hips": (0, -82, 0), "Spine": (0, -6, 0), "Head": (0, 14, 0)},
            both("Arm", 0, 160, 8), both("ForeArm", 0, 0, 5),
            {"LeftUpLeg": (0, -12, 0), "RightUpLeg": (-10, 6, 0), "RightLeg": (25, 0, 0)},
            root=(-1.6, 0, 0.0))),
        (0.75, key(
            {"Hips": (0, -88, 0), "Spine": (6, -4, 0), "Head": (0, 22, 0)},
            both("Arm", 0, 150, 18), both("ForeArm", 0, 0, 20),
            {"LeftUpLeg": (-20, -8, 0), "LeftLeg": (35, 0, 0), "RightUpLeg": (-30, 0, 0), "RightLeg": (50, 0, 0)},
            root=(-1.9, 0, -1.2))),
        (1.0, key(
            {"Hips": (0, -88, 0), "Spine": (10, -4, 0), "Head": (0, 25, 0)},
            both("Arm", 0, 135, 30), both("ForeArm", 0, 0, 35),
            {"LeftUpLeg": (-25, -8, 0), "LeftLeg": (45, 0, 0), "RightUpLeg": (-35, 0, 0), "RightLeg": (55, 0, 0)},
            root=(-1.9, 0, -1.2))),
    ]
    feet = Feet(rig, base, {
        "Left": lambda t: smooth(0.3, 0.2, t),
        "Right": lambda t: smooth(0.22, 0.14, t),
    }, offsets={"Right": lambda t: (-0.25 * smooth(0.0, 0.14, t), 0, 0)})
    return animate(rig, base, 1.0, keys, post=feet)


def hit(rig, base):
    """Taking a hit in the chest: snapped back, arms flung, knees give, recover (0.5 s)."""
    keys = [
        (0.0, key()),
        (0.07, key(
            {"Hips": (-6, 0, 0), "Spine": (-20, 0, 6), "Chest": (-12, 0, 0), "Neck": (-10, 0, 0), "Head": (-24, 0, 0)},
            both("Arm", -10, 50, 8), both("ForeArm", 0, 20, 10),
            root=(0, 0.18, -0.06))),
        (0.18, key(
            {"Hips": (-4, 0, 0), "Spine": (-12, 0, 4), "Chest": (-6, 0, 0), "Head": (-10, 0, 0)},
            both("Arm", -5, 35, 8), both("ForeArm", 0, 10, 20),
            root=(0, 0.26, -0.2))),
        (0.32, key(
            {"Spine": (10, 0, 0), "Head": (6, 0, 0)},
            both("Arm", 5, 10, 0),
            root=(0, 0.1, -0.12))),
        (0.5, key()),
    ]
    feet = Feet(rig, base, {"Left": lambda t: 1.0, "Right": lambda t: 1.0})
    return animate(rig, base, 0.5, keys, post=feet)


def celebrate(rig, base):
    """Celebration loop: crouch, jump with both fists up, land (1.2 s)."""
    keys = [
        (0.0, key({"Spine": (10, 0, 0)}, both("Arm", 0, 100, 15), both("ForeArm", 0, 80, 0), FIST,
                  root=(0, 0, -0.26))),
        (0.28, key({"Spine": (-4, 0, 0), "Head": (-10, 0, 0)}, both("Arm", 0, 120, 15), both("ForeArm", 0, 40, 0),
                   FIST, root=(0, 0, 0.1))),
        (0.6, key({"Spine": (-10, 0, 0), "Head": (-16, 0, 0)}, both("Arm", 0, 132, 10), both("ForeArm", 0, 12, 0),
                  both("UpLeg", -25, 0, 0), both("Leg", 60, 0, 0), both("Foot", 25, 0, 0), FIST,
                  root=(0, 0, 0.7))),
        (0.9, key({"Spine": (4, 0, 0)}, both("Arm", 0, 105, 15), both("ForeArm", 0, 70, 0), FIST,
                  root=(0, 0, -0.08))),
        (1.2, key()),
    ]
    weight = planted((0.27, 0.34), (0.8, 0.88))
    feet = Feet(rig, base, {"Left": weight, "Right": weight})
    return animate(rig, base, 1.2, keys, loop=True, post=feet)


class HandsToFace:
    """Puts both hands over the face, following the head, after `inner` has run."""

    def __init__(self, rig, base, inner):
        self.rig, self.base, self.inner = rig, base, inner

    def __call__(self, t, pose):
        self.inner(t, pose)
        rig = self.rig
        for side, sign in (("Right", -1), ("Left", 1)):
            D, P = rig.fk(pose)
            face = P["Head"] + D["Head"] @ Vector((0.2 * sign, -0.5, 0.42))
            pole = D["Chest"] @ Vector((0.9 * sign, 0.3, -1.0))
            rig.ik(pose, ARMS[side], face, pole, rest_pole=Vector((0, 1, 0)))
            pose.l[f"{side}Hand"] = euler(0, 0, -50 * sign * -1) @ self.base.l[f"{side}Hand"]


def cry(rig, base):
    """The loser's loop: head down, hands to the face, shoulders shaking with sobs (1.5 s)."""
    keys = [
        (0.0, key({"Spine": (14, 0, 0), "Chest": (8, 0, 0), "Neck": (18, 0, 0), "Head": (24, 0, 0)},
                  both("Shoulder", 0, 10, 12), root=(0, 0, -0.06))),
        (0.75, key({"Spine": (17, 0, 0), "Chest": (10, 0, 0), "Neck": (20, 0, 0), "Head": (28, 0, 0)},
                   both("Shoulder", 0, 10, 12), root=(0, 0, -0.08))),
        (1.5, key()),
    ]

    def sobs(t):
        wave = math.sin(2 * math.pi * 4 * t / 1.5)
        jolt = max(0.0, wave) ** 2
        return {
            "RightShoulder": (0, 7 * jolt, 0), "LeftShoulder": (0, -7 * jolt, 0),
            "Chest": (-3 * jolt, 0, 0), "Head": (2 * jolt, 0, 0),
            "root": (0, 0, 0.025 * jolt),
        }

    feet = Feet(rig, base, {"Left": lambda t: 1.0, "Right": lambda t: 1.0})
    return animate(rig, base, 1.5, keys, loop=True, extra=sobs, post=HandsToFace(rig, base, feet))


def cheer(rig, base):
    """A fan in the stands: both arms pumping up and down with a small bounce (1.0 s loop)."""
    keys = [
        (0.0, key(both("Arm", 0, 70, 15), both("ForeArm", 0, 75, 0), FIST, root=(0, 0, -0.08))),
        (0.5, key({"Head": (-10, 0, 0)}, both("Arm", 0, 128, 12), both("ForeArm", 0, 10, 0), FIST,
                  root=(0, 0, 0.02))),
        (1.0, key()),
    ]
    feet = Feet(rig, base, {"Left": lambda t: 1.0, "Right": lambda t: 1.0})
    return animate(rig, base, 1.0, keys, loop=True, post=feet)


def build(rig, idle, floor):
    """Every keyed clip, by the name the game plays it by; `floor(poses, settle)` keeps them above ground."""
    out = {
        "kick": kick(rig, idle),
        "header": header(rig, idle),
        "dive": dive(rig, idle),
        "hit": hit(rig, idle),
        "celebrate": celebrate(rig, idle),
        "cry": cry(rig, idle),
        "cheer": cheer(rig, idle),
    }
    floor(out["dive"], settle=lambda i: i >= 0.7 * 30)
    _, P = rig.fk(out["kick"][KICK_CONTACT_FRAME])
    height = max(rig.head.values(), key=lambda v: v.z).z
    toe = P["RightToes"]
    print(f"KICK contact frame {KICK_CONTACT_FRAME}: right toe at x {toe.x / height:.3f} y {toe.y / height:.3f} z {toe.z / height:.3f} of the rest height")
    return out
