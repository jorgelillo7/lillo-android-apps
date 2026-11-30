"""Pose maths on Kenney's characterMedium rig, in armature space (model faces -Y, his left is +X, up is +Z).

A pose is a `Pose`: for every bone a rotation `l` relative to its parent, expressed in the
parent's rest-aligned axes (so `D_bone = D_parent @ l_bone`, where `D` is the bone's rotation away
from its rest in armature space), plus `t`, the offset of HipsCtrl from its rest head.
"""

import math

from mathutils import Euler, Matrix, Quaternion, Vector

DEFORM_ROOT = "HipsCtrl"
LEGS = {side: (f"{side}UpLeg", f"{side}Leg", f"{side}Foot") for side in ("Left", "Right")}
ARMS = {side: (f"{side}Arm", f"{side}ForeArm", f"{side}Hand") for side in ("Left", "Right")}


def euler(rx=0.0, ry=0.0, rz=0.0):
    """A rotation from XYZ Euler angles in degrees."""
    return Euler((math.radians(rx), math.radians(ry), math.radians(rz)), "XYZ").to_quaternion()


def mirror_name(name):
    if name.startswith("Left"):
        return "Right" + name[4:]
    if name.startswith("Right"):
        return "Left" + name[5:]
    return name


class Pose:
    def __init__(self, l=None, t=None):
        self.l = dict(l or {})
        self.t = Vector(t) if t is not None else Vector((0, 0, 0))

    def copy(self):
        return Pose({k: q.copy() for k, q in self.l.items()}, self.t.copy())


class Rig:
    """The armature's rest data and forward kinematics."""

    def __init__(self, obj):
        self.obj = obj
        bones = obj.data.bones
        self.rest = {b.name: b.matrix_local.copy() for b in bones}
        self.rest_rot = {n: m.to_quaternion() for n, m in self.rest.items()}
        self.head = {n: m.translation.copy() for n, m in self.rest.items()}
        self.parent = {b.name: (b.parent.name if b.parent else None) for b in bones}
        depth = {}
        for b in bones:
            d, p = 0, b.parent
            while p:
                d, p = d + 1, p.parent
            depth[b.name] = d
        self.order = sorted(self.rest, key=lambda n: depth[n])

    def length(self, a, b):
        return (self.head[b] - self.head[a]).length

    def fk(self, pose):
        """World rotation deltas D and head positions P of every bone."""
        D, P = {}, {}
        for n in self.order:
            p = self.parent[n]
            l = pose.l.get(n, Quaternion())
            if p is None:
                D[n] = l.copy()
                P[n] = self.head[n] + (pose.t if n == DEFORM_ROOT else Vector())
            else:
                D[n] = D[p] @ l
                P[n] = P[p] + D[p] @ (self.head[n] - self.head[p])
        return D, P

    def from_world(self, pose, D):
        """Set pose.l so the bones in D get those world deltas; the others keep their local l."""
        cur = {}
        for n in self.order:
            p = self.parent[n]
            parent_d = Quaternion() if p is None else cur[p]
            if n in D:
                pose.l[n] = parent_d.inverted() @ D[n]
                cur[n] = D[n].copy()
            else:
                cur[n] = parent_d @ pose.l.get(n, Quaternion())

    def basis(self, pose):
        """Each bone's local basis matrix, as Blender's pose bones take it."""
        D, P = self.fk(pose)
        out, M = {}, {}
        for n in self.order:
            M[n] = Matrix.Translation(P[n]) @ (D[n] @ self.rest_rot[n]).to_matrix().to_4x4()
            p = self.parent[n]
            if p is None:
                out[n] = self.rest[n].inverted() @ M[n]
            else:
                out[n] = (self.rest[p].inverted() @ self.rest[n]).inverted() @ M[p].inverted() @ M[n]
        return out

    def read(self, obj):
        """The pose an armature with the same bone names and joint frames shows now (after frame_set).

        Its world bone matrices are taken as they are, so its own rest pose does not matter.
        """
        to_rig = self.obj.matrix_world.inverted() @ obj.matrix_world
        D, P = {}, {}
        for n in self.order:
            pb = obj.pose.bones.get(n)
            m = to_rig @ pb.matrix if pb else self.rest[n]
            D[n] = m.to_quaternion() @ self.rest_rot[n].inverted()
            P[n] = m.translation.copy()
        pose = Pose(t=P[DEFORM_ROOT] - self.head[DEFORM_ROOT])
        for n in self.order:
            p = self.parent[n]
            pose.l[n] = D[n].copy() if p is None else D[p].inverted() @ D[n]
            pose.l[n].normalize()
        return pose

    def ik(self, pose, chain, target, pole, end_rot=None, rest_pole=None):
        """Two-bone IK: bend `chain` (upper, lower, end) so the end's head reaches `target`.

        `pole` is the armature-space direction the middle joint should point to; `rest_pole` the
        direction it points to at rest (measured from the rest pose when omitted). `end_rot` is the
        end bone's world delta (kept as it was when omitted).
        """
        up, lo, end = chain
        D, P = self.fk(pose)
        if end_rot is None:
            end_rot = D[end]
        a = self.length(up, lo)
        b = self.length(lo, end)
        h = P[up]
        to = target - h
        d = max(abs(a - b) + 1e-4, min(a + b - 1e-4, to.length))
        u = to.normalized()
        x = (a * a - b * b + d * d) / (2 * d)
        y = math.sqrt(max(a * a - x * x, 0.0))
        pv = pole - u * pole.dot(u)
        pv.normalize()
        knee = h + u * x + pv * y
        foot = h + u * d
        r_h, r_k, r_f = self.head[up], self.head[lo], self.head[end]
        if rest_pole is None:
            ru = (r_f - r_h).normalized()
            rest_pole = (r_k - r_h) - ru * (r_k - r_h).dot(ru)
        rest_pole = rest_pole.normalized()

        def frame(direction, pv_):
            yv = direction.normalized()
            zv = yv.cross(pv_).normalized()
            xv = zv.cross(yv)
            return Matrix((xv, yv, zv)).transposed()

        d_up = (frame(knee - h, pv) @ frame(r_k - r_h, rest_pole).inverted()).to_quaternion()
        d_lo = (frame(foot - knee, pv) @ frame(r_f - r_k, rest_pole).inverted()).to_quaternion()
        self.from_world(pose, {up: d_up, lo: d_lo, end: end_rot})
        return pose


def lerp_pose(a, b, w):
    out = Pose(t=a.t.lerp(b.t, w))
    for n in a.l:
        qa, qb = a.l[n], b.l.get(n, a.l[n])
        out.l[n] = qa.slerp(qb, w)
    return out
