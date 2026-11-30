"""Builds the stadium props in assets/stadium/: trophy, ball, goal, stands, floodlight, royal box,
LED board and dugout, each a glb with Y up, metres, the front looking down +Z.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P stadium_pack.py -- [--only name,name] [--out <dir>]

Every prop is modelled here from primitives, with no third-party file; they ship under the repo's
licence. Colours come from one palette texture per file (props_lib.py); the materials the game
drives on its own keep their names: `tear` (trophy), `glass` (royal box, dugout roof), `lamps`
(floodlight), `led_face` (LED board, UVs 0..1 over the screen), `net` (goal), `roof` (stands).
"""

import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import props_lib as P  # noqa: E402
from props_lib import box, cylinder, lathe, merge, prism, rot_x, rot_z, transform, tube  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
STADIUM = os.path.normpath(os.path.join(HERE, "..", "..", "assets", "stadium"))

BUILDERS = {}


def prop(name, budget):
    def wrap(fn):
        BUILDERS[name] = (fn, budget)
        return fn
    return wrap


# LED board ------------------------------------------------------------------------------------

def led_default_face():
    """The screen's picture until the game draws its own: a lilac-to-purple glow in LED dots."""
    w, h = 256, 32
    x = np.linspace(0, 1, w)[None, :, None]
    y = np.linspace(0, 1, h)[:, None, None]
    a = np.array(P.rgb("royal_dark"))
    b = np.array(P.rgb("royal_light"))
    col = a + (b - a) * (0.5 + 0.5 * np.sin(x * math.pi * 3.0)) * (0.6 + 0.4 * y)
    gold = np.array(P.rgb("gold"))
    stripe = (np.abs(y - 0.5) < 0.09) & ((np.arange(w)[None, :, None] // 16) % 2 == 0)
    col = np.where(stripe, gold, col)
    dots = ((np.arange(w) % 2)[None, :] == 0) & ((np.arange(h) % 2)[:, None] == 0)
    col = col * np.where(dots[..., None], 1.0, 0.55)
    px = np.concatenate([np.clip(col, 0, 1), np.ones((h, w, 1))], axis=2).astype(np.float32)
    img = bpy.data.images.new("led_face", w, h, alpha=False)
    img.pixels = px.ravel()
    img.file_format = "PNG"
    img.pack()
    return img


@prop("led_board", 200)
def led_board(p):
    L, H, D = 6.0, 0.7, 0.2
    p.add(box((L, D, H), (0, 0, H / 2), bevel=0.04, segments=1), "ink", grad=(0, H))
    p.add(box((L - 0.1, 0.05, 0.05), (0, -0.02, H + 0.005), bevel=0.015), "gold")
    for x in (-L / 2 + 0.6, L / 2 - 0.6):
        p.add(box((0.12, 0.35, 0.08), (x, 0.12, 0.04), bevel=0.02), "steel_dark")
    face = P.bmesh.new()
    sw, sh, inset = L - 0.14, H - 0.16, 0.08
    y = -D / 2 - 0.004
    verts = [face.verts.new(c) for c in ((-sw / 2, y, inset), (sw / 2, y, inset), (sw / 2, y, inset + sh), (-sw / 2, y, inset + sh))]
    face.faces.new(verts)
    p.add_uv(face, P.image_material("led_face", led_default_face()),
             lambda co: ((co.x + sw / 2) / sw, (co.z - inset) / sh))


# Ball -----------------------------------------------------------------------------------------

BALL_RADIUS = 0.17


@prop("ball", 500)
def ball(p):
    """A truncated icosahedron, each panel split in quads round its centre and puffed onto the
    sphere, with the seams pressed in. Origin at the bottom: the centre is 0.17 m up."""
    ico = P.bmesh.new()
    P.bmesh.ops.create_icosphere(ico, subdivisions=1, radius=1.0)
    corners = [v.co.copy() for v in ico.verts]
    faces = [[v.index for v in f.verts] for f in ico.faces]
    ico.free()
    neighbours = {i: set() for i in range(len(corners))}
    for f in faces:
        for a in f:
            neighbours[a].update(b for b in f if b != a)

    def cut(a, b):
        return corners[a] + (corners[b] - corners[a]) / 3

    panels = {"ball_black": [], "white": []}
    for a, ns in neighbours.items():
        n = corners[a].normalized()
        ref = (corners[next(iter(ns))] - corners[a]).normalized()
        side = n.cross(ref)
        ring = sorted(ns, key=lambda b: math.atan2((corners[b] - corners[a]).dot(side), (corners[b] - corners[a]).dot(ref)))
        panels["ball_black"].append([cut(a, b) for b in ring])
    for a, b, c in faces:
        panels["white"].append([cut(a, b), cut(b, a), cut(b, c), cut(c, b), cut(c, a), cut(a, c)])

    centre = Vector((0, 0, BALL_RADIUS))
    for colour, polys in panels.items():
        bm = P.bmesh.new()
        for poly in polys:
            mid = sum(poly, Vector()) / len(poly)
            outward = mid.normalized()
            if (poly[1] - poly[0]).cross(poly[2] - poly[1]).dot(outward) < 0:
                poly = poly[::-1]
            k = len(poly)
            rim = [poly[i] for i in range(k)]
            halves = [(poly[i] + poly[(i + 1) % k]) / 2 for i in range(k)]
            seam = BALL_RADIUS * 0.955
            vr = [bm.verts.new(centre + c.normalized() * seam) for c in rim]
            vh = [bm.verts.new(centre + c.normalized() * (BALL_RADIUS * 0.985)) for c in halves]
            vc = bm.verts.new(centre + outward * BALL_RADIUS * 1.02)
            for i in range(k):
                bm.faces.new((vr[i], vh[i], vc, vh[i - 1]))
        p.add(bm, colour, mat="body", smooth=True)


# Trophy ---------------------------------------------------------------------------------------

def on_bowl(x, z, lift=0.0):
    """The point on the cup's front (-Y) at (x, z), `lift` metres out of its surface."""
    r = bowl_radius(z) + lift
    return Vector((x, -math.sqrt(max(r * r - x * x, 0.0)), z))


BOWL = [(0.13, 0.56), (0.27, 0.6), (0.37, 0.67), (0.43, 0.76), (0.455, 0.86), (0.45, 0.96),
        (0.43, 1.05), (0.41, 1.11)]


def bowl_radius(z):
    for (r0, z0), (r1, z1) in zip(BOWL, BOWL[1:]):
        if z0 <= z <= z1:
            return r0 + (r1 - r0) * (z - z0) / (z1 - z0)
    return BOWL[-1][0]


@prop("trophy", 3000)
def trophy(p):
    """La copa del llanto: a fat gold cup with loop handles on a stepped plinth, a sad face and one
    big tear (material `tear`) down its front. About 1.2 m tall, the face looking down +Z."""
    gold = P.material("body", metallic=0.25, roughness=0.35)
    tear = P.material("tear", metallic=0.0, roughness=0.08, emission=0.35)
    # Plinth: two chamfered octagonal steps.
    plinth = lathe([(0, 0), (0.36, 0), (0.38, 0.02), (0.38, 0.1), (0.36, 0.12), (0.29, 0.12),
                    (0.3, 0.13), (0.3, 0.2), (0.28, 0.22), (0, 0.22)], segments=8)
    transform(plinth, rot_z(22.5))
    p.add(plinth, "gold_dark", mat=gold, grad=(0, 0.3))
    band = lathe([(0, 0.105), (0.385, 0.105), (0.39, 0.115), (0, 0.115)], segments=8)
    transform(band, rot_z(22.5))
    p.add(band, "gold_light", mat=gold)
    # Stem with a knot.
    stem = lathe([(0.2, 0.22), (0.17, 0.25), (0.09, 0.32), (0.07, 0.37), (0.105, 0.41), (0.11, 0.44),
                  (0.075, 0.48), (0.08, 0.52), (0.13, 0.56)], segments=16)
    p.add(stem, "gold", mat=gold, grad=(0.2, 0.6), smooth=True)
    # Bowl outside, rim and inside.
    p.add(lathe([(0, 0.555)] + BOWL, segments=24), "gold", mat=gold, grad=(0.5, 1.12), smooth=True)
    p.add(lathe([(0.41, 1.11), (0.45, 1.13), (0.465, 1.165), (0.45, 1.195), (0.42, 1.2), (0.39, 1.19)],
                segments=24), "gold_light", mat=gold, smooth=True)
    p.add(lathe([(0.39, 1.19), (0.37, 1.1), (0.3, 0.98), (0.16, 0.9), (0, 0.88)], segments=24),
          "gold_dark", mat=gold, smooth=True)
    # Loop handles, one each side.
    for s in (-1, 1):
        pts = []
        for k in range(15):
            a = math.radians(125 - 250 * k / 14)
            pts.append((s * (0.52 + 0.23 * math.cos(a)), 0, 0.89 + 0.21 * math.sin(a)))
        radii = [0.045 + 0.012 * math.sin(math.pi * k / 14) for k in range(15)]
        p.add(tube(pts, radii, sides=10), "gold", mat=gold, grad=(0.6, 1.15), smooth=True)
    # The sad face: closed eyes slanting down at the outer ends, eyebrows raised in the middle.
    for s in (-1, 1):
        eye = [on_bowl(s * (0.07 + 0.13 * t), 0.985 - 0.035 * t - 0.02 * math.sin(math.pi * t), 0.006) for t in np.linspace(0, 1, 7)]
        p.add(tube(eye, 0.022, sides=6), "ink", mat=gold)
        brow = [on_bowl(s * (0.07 + 0.12 * t), 1.075 - 0.04 * t, 0.006) for t in np.linspace(0, 1, 5)]
        p.add(tube(brow, 0.018, sides=6), "gold_dark", mat=gold)
    # The tear: a big drop under the right eye with a glint, hugging the cup's front.
    k = 1.25
    drop = lathe([(0, 0), (0.07 * k, 0.012 * k), (0.105 * k, 0.05 * k), (0.115 * k, 0.1 * k), (0.1 * k, 0.16 * k),
                  (0.07 * k, 0.22 * k), (0.035 * k, 0.27 * k), (0, 0.31 * k)], segments=16)
    for v in drop.verts:
        v.co.y *= 0.6
    bottom, top = 0.6, 0.6 + 0.31 * k
    x = 0.17
    tilt = math.degrees(math.atan2(on_bowl(x, top).y - on_bowl(x, bottom + 0.12).y, top - bottom - 0.12))
    place = Matrix.Translation(on_bowl(x, bottom + 0.12) + Vector((0, -0.01, -0.12))) @ rot_x(-tilt)
    transform(drop, place)
    p.add(drop, "tear", mat=tear, grad=(bottom, top), smooth=True)
    glint = P.bmesh.new()
    P.bmesh.ops.create_icosphere(glint, subdivisions=1, radius=0.03)
    transform(glint, place @ Matrix.Translation((-0.05, -0.115 * k * 0.6 + 0.012, 0.16)) @ Matrix.Diagonal((0.9, 0.45, 1.5, 1)))
    p.add(glint, "tear_light", mat=tear)


# Goal -----------------------------------------------------------------------------------------

def net_patch(corners, cell, width, sag=0.0, sag_dir=None):
    """A net over a four-cornered patch (bilinear between `corners`, in order round it): flat
    ribbons along both directions, `cell` metres apart, bulging `sag` metres along `sag_dir`."""
    a, b, c, d = (Vector(v) for v in corners)
    nu = max(1, round(max((b - a).length, (c - d).length) / cell))
    nv = max(1, round(max((d - a).length, (c - b).length) / cell))

    def at(s, t):
        q = a.lerp(b, s).lerp(d.lerp(c, s), t)
        if sag:
            q = q + Vector(sag_dir) * sag * math.sin(math.pi * s) * math.sin(math.pi * t)
        return q

    def along_u(s, t):
        return at(min(s + 0.01, 1), t) - at(max(s - 0.01, 0), t)

    def along_v(s, t):
        return at(s, min(t + 0.01, 1)) - at(s, max(t - 0.01, 0))

    bm = P.bmesh.new()

    def ribbon(params, across):
        left, right = [], []
        for s, t in params:
            q = at(s, t)
            side = across(s, t).normalized() * width / 2
            left.append(bm.verts.new(q - side))
            right.append(bm.verts.new(q + side))
        for i in range(len(params) - 1):
            bm.faces.new((left[i], right[i], right[i + 1], left[i + 1]))

    for i in range(nu + 1):
        ribbon([(i / nu, j / nv) for j in range(nv + 1)], along_u)
    for j in range(nv + 1):
        ribbon([(i / nu, j / nv) for i in range(nu + 1)], along_v)
    return bm


@prop("goal", 3000)
def goal(p):
    """A goal 6 m wide, 2.2 m high, 1.6 m deep. Origin on the goal line between the posts; the
    net (material `net`, both sides drawn) runs back towards -Z."""
    W, H, D, R = 6.0, 2.2, 1.6, 0.1
    roof = 0.55
    x, top = W / 2 - R, H - R
    frame = []
    for k in range(7):
        a = math.radians(90 * k / 6)
        frame.append((-x + 0.18 - 0.18 * math.cos(a), 0, top - 0.18 + 0.18 * math.sin(a)))
    left = [(-x, 0, 0)] + frame
    right = [(-px, py, pz) for px, py, pz in reversed(frame)] + [(x, 0, 0)]
    p.add(tube(left + right, R, sides=12), "white", grad=(0, H), smooth=True)
    for s in (-1, 1):
        p.add(cylinder(R * 1.25, 0, 0.05, segments=12, centre=(s * x, 0)), "net")
    rail = 0.035
    for s in (-1, 1):
        p.add(tube([(s * x, 0.02, top), (s * x, roof, top), (s * x, D, rail), (s * x, 0.05, rail)], rail, sides=6), "net", grad=(0, H))
    p.add(tube([(-x, roof, top), (x, roof, top)], rail, sides=6), "net")
    p.add(tube([(-x, D, rail), (x, D, rail)], rail, sides=6), "net")
    net = P.material("net", roughness=0.9, double_sided=True)
    cell, width = 0.3, 0.035
    p.add(net_patch([(-x, 0, top), (x, 0, top), (x, roof, top), (-x, roof, top)], cell, width,
                    sag=0.06, sag_dir=(0, 0, -1)), "net", mat=net)
    p.add(net_patch([(-x, roof, top), (x, roof, top), (x, D, rail), (-x, D, rail)], cell, width,
                    sag=0.1, sag_dir=(0, 0.5, 0.2)), "net", mat=net, grad=(0, H))
    for s in (-1, 1):
        p.add(net_patch([(s * x, 0, rail), (s * x, D, rail), (s * x, roof, top), (s * x, 0, top)], cell, width,
                        sag=0.05, sag_dir=(s, 0, 0)), "net", mat=net, grad=(0, H))


# Stands ---------------------------------------------------------------------------------------
# A cross-section in (depth, height) swept along a path: straight for the 10 m module, a quarter
# turn for the corner, so both share one profile and their ends meet face to face.

STAND_LENGTH = 10.0
WALL = 0.25            # the front wall's thickness, before the first tread
WALL_TOP = 0.85
STEP_DEPTH = 1.15
STEP_RISE = 0.75
FIRST_TREAD = 0.5      # the first tread's top
TIERS = 4
SEAT_FROM, SEAT_TO = 0.62, 1.04   # the seats' band on each tread, from its front edge
BACK = WALL + TIERS * STEP_DEPTH  # where the back wall starts
BACK_WALL = 0.3
ROOF_FRONT = WALL + 2 * STEP_DEPTH - 0.35
ROOF_Z = (5.0, 5.55)              # the roof slab's underside, front and back
ROOF_THICK = 0.2


def tread_front(k):
    return WALL + k * STEP_DEPTH


def tread_top(k):
    return FIRST_TREAD + k * STEP_RISE


def section_point(kind, s, depth, z):
    """The point at depth `depth` and height `z` on the path at `s` (0..1)."""
    if kind == "straight":
        return Vector((-STAND_LENGTH / 2 + STAND_LENGTH * s, depth, z))
    a = math.radians(90 * s)
    return Vector((-depth * math.sin(a), depth * math.cos(a), z))


def sweep(kind, section, segments):
    """A closed solid: `section` [(depth, z)...] swept along the path, capped at both ends."""
    bm = P.bmesh.new()
    rings = []
    for i in range(segments + 1):
        s = i / segments
        rings.append([bm.verts.new(section_point(kind, s, d, z)) for d, z in section])
    n = len(section)
    for a, b in zip(rings, rings[1:]):
        for k in range(n):
            m = (k + 1) % n
            bm.faces.new((a[k], a[m], b[m], b[k]))
    bm.faces.new(rings[0])
    bm.faces.new(rings[-1][::-1])
    P.bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-6)
    P.bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return bm


def at_path(kind, s, depth):
    """A matrix placing a local part (x along the path, y into the stand, z up) at `s`, `depth`."""
    if kind == "straight":
        return Matrix.Translation(section_point(kind, s, depth, 0))
    return Matrix.Translation(section_point(kind, s, depth, 0)) @ rot_z(90 * s)


def path_spots(kind, depth, spacing):
    """Evenly spaced spots (s) along the path at `depth`, with half a gap at each end."""
    length = STAND_LENGTH if kind == "straight" else depth * math.pi / 2
    n = max(1, int(length / spacing))
    return [(k + 0.5) / n for k in range(n)], length / n


SEAT_PROFILE = [(-0.06, 0), (0.08, 0), (0.08, 0.19), (0.22, 0.19), (0.25, 0.62), (0.21, 0.67), (0.14, 0.65),
                (0.12, 0.32), (-0.15, 0.32), (-0.19, 0.29), (-0.18, 0.22), (-0.06, 0.2)]
YZ_TO_XYZ = Matrix(((0, 0, 1, 0), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1)))


def seat(width):
    """One chunky seat, pedestal, cushion and back in one profile, its front looking down -Y."""
    return transform(prism(SEAT_PROFILE, -width / 2, width / 2), YZ_TO_XYZ)


def stand_piece(p, kind):
    segs = 1 if kind == "straight" else 8
    roof = P.material("roof", roughness=0.8)
    nose = 0.07
    # The front wall with its gold cap.
    lip = 0.002 if kind == "corner" else 0.0
    p.add(sweep(kind, [(lip, 0), (WALL, 0), (WALL, WALL_TOP), (lip, WALL_TOP)], segs), "stand_dark", grad=(0, WALL_TOP))
    lip = 0.002 if kind == "corner" else -0.035
    p.add(sweep(kind, [(lip, WALL_TOP), (WALL + 0.035, WALL_TOP), (WALL + 0.035, WALL_TOP + 0.06),
                       (WALL, WALL_TOP + 0.09), (lip, WALL_TOP + 0.09)], segs), "gold")
    # The treads: a rounded nosing on each, alternating tones.
    for k in range(TIERS):
        f, top = tread_front(k), tread_top(k)
        back = f + STEP_DEPTH
        sec = [(f, 0), (back, 0), (back, top), (f + nose, top), (f + nose * 0.3, top - nose * 0.3), (f, top - nose)]
        p.add(sweep(kind, sec, segs), "stand" if k % 2 == 0 else "stand_light", grad=(top - STEP_RISE, top))
    # The back wall up to the roof.
    p.add(sweep(kind, [(BACK, 0), (BACK + BACK_WALL, 0), (BACK + BACK_WALL, ROOF_Z[1] + 0.02),
                       (BACK, ROOF_Z[1] + 0.02)], segs), "stand_dark", grad=(0, ROOF_Z[1]))
    # The roof over the back two tiers: a slab, a gold fascia at its front, under the `roof` material.
    rf, rb = ROOF_FRONT, BACK + BACK_WALL + 0.15
    slope = (ROOF_Z[1] - ROOF_Z[0]) / (rb - rf)
    p.add(sweep(kind, [(rf, ROOF_Z[0]), (rb, ROOF_Z[1]), (rb, ROOF_Z[1] + ROOF_THICK),
                       (rf, ROOF_Z[0] + ROOF_THICK)], segs), "steel", mat=roof)
    p.add(sweep(kind, [(rf - 0.08, ROOF_Z[0] - 0.08), (rf + 0.02, ROOF_Z[0] - 0.08),
                       (rf + 0.02, ROOF_Z[0] + ROOF_THICK + 0.04), (rf - 0.08, ROOF_Z[0] + ROOF_THICK + 0.04)], segs),
          "gold", mat=roof)
    # Ribs across the roof's top so it reads as a structure, not a slab.
    rib_depth = (rf + rb) / 2
    rib_spots, _ = path_spots(kind, rib_depth, 1.25)
    top0, top1 = ROOF_Z[0] + ROOF_THICK, ROOF_Z[1] + ROOF_THICK
    rib = [(rf + 0.05, top0 - 0.02), (rb - 0.05, top1 - 0.02), (rb - 0.05, top1 + 0.07), (rf + 0.25, top0 + 0.07 + slope * 0.2),
           (rf + 0.05, top0 + 0.03)]
    for s in rib_spots:
        p.add(transform(prism(rib, -0.07, 0.07), at_path(kind, s, 0) @ YZ_TO_XYZ), "stand_light", mat=roof)
    # Slim pillars at the back of the third tread, in line with the seat backs.
    pillar_depth = tread_front(3) - 0.09
    pillar_spots = [0.25, 0.75] if kind == "straight" else [0.22, 0.78]
    pillar_top = ROOF_Z[0] + slope * (pillar_depth - rf)
    for s in pillar_spots:
        m = at_path(kind, s, pillar_depth)
        pil = cylinder(0.07, tread_top(2) - 0.05, pillar_top + 0.05, segments=8)
        p.add(transform(pil, m), "steel_dark", grad=(tread_top(2), pillar_top))
        strut = tube([(0, 0, pillar_top - 0.7), (0, rf - pillar_depth + 0.25, ROOF_Z[0] + slope * 0.25 - 0.02)], 0.045, sides=6)
        p.add(transform(strut, m), "steel_dark")
    # An aisle up the middle: a half step on each tread, no seats.
    for k in range(TIERS - 1):
        f, top = tread_front(k), tread_top(k)
        m = at_path(kind, 0.5, f + STEP_DEPTH * 0.75)
        p.add(transform(box((0.9, STEP_DEPTH * 0.5, STEP_RISE / 2 + 0.2),
                            (0, 0, top + STEP_RISE / 4 - 0.1), bevel=0.03), m), "stand_light", grad=(top, top + STEP_RISE / 2))
    # A row of seats at the back of every tread.
    for k in range(TIERS):
        f, top = tread_front(k), tread_top(k)
        depth = f + (SEAT_FROM + SEAT_TO) / 2 - 0.02
        spots, gap = path_spots(kind, depth, 0.5)
        for s in spots:
            local = s * (STAND_LENGTH if kind == "straight" else depth * math.pi / 2)
            mid = (STAND_LENGTH if kind == "straight" else depth * math.pi / 2) / 2
            if abs(local - mid) < 0.55:
                continue
            bm = transform(seat(min(0.42, gap - 0.08)), at_path(kind, s, depth) @ Matrix.Translation((0, 0, top)))
            p.add(bm, "seats_top", grad=(top - 0.1, top + 0.67))


@prop("stand", 6000)
def stand(p):
    """A straight stand 10 m long looking down +Z: a front wall (gold cap) and four treads rising
    away from the pitch, seats at the back of each, a roof (`roof`) over the back two. Origin at
    the front wall's foot, in the middle; the stand runs back towards -Z."""
    stand_piece(p, "straight")


@prop("corner_stand", 4000)
def corner_stand(p):
    """The 90-degree corner: the stand's profile turned round its origin through the quadrant
    behind and to the left (x <= 0, z <= 0). It meets a straight stand looking down +Z whose left
    end is at the origin, and one looking down +X whose right end is at the origin."""
    stand_piece(p, "corner")


# Floodlight -----------------------------------------------------------------------------------

@prop("floodlight", 2000)
def floodlight(p):
    """A lattice tower about 10.5 m tall on a plinth, its head tilted down towards +Z with a 3 x 4
    grid of lamps (material `lamps`, emissive). Origin at the plinth's foot."""
    lamps = P.material("lamps", roughness=0.3, emission=1.0)
    p.add(box((1.3, 1.3, 0.45), (0, 0, 0.225), bevel=0.06, segments=2), "stand_dark", grad=(0, 0.45))
    base, top, z0, z1 = 0.48, 0.16, 0.45, 8.9

    def leg(sx, sy, z):
        t = (z - z0) / (z1 - z0)
        h = base + (top - base) * t
        return Vector((sx * h, sy * h, z))

    corners = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
    for sx, sy in corners:
        p.add(tube([leg(sx, sy, z0), leg(sx, sy, z1)], 0.06, sides=6), "steel", grad=(0, z1))
    levels = 8
    zs = [z0 + (z1 - z0) * k / levels for k in range(levels + 1)]
    for k, z in enumerate(zs):
        for i, (sx, sy) in enumerate(corners):
            nx, ny = corners[(i + 1) % 4]
            p.add(tube([leg(sx, sy, z), leg(nx, ny, z)], 0.032, sides=4, cap=False), "steel", grad=(0, z1))
            if k < levels:
                a, b = (leg(sx, sy, z), leg(nx, ny, zs[k + 1])) if k % 2 == 0 else (leg(nx, ny, z), leg(sx, sy, zs[k + 1]))
                p.add(tube([a, b], 0.026, sides=4, cap=False), "steel_dark", grad=(0, z1))
    # The head: a frame on a short neck, tilted 28 degrees down towards the pitch.
    p.add(box((0.5, 0.5, 0.5), (0, 0, z1 + 0.2), bevel=0.05), "steel_dark")
    head = Matrix.Translation((0, -0.15, z1 + 1.15)) @ rot_x(-28)
    W, H, D = 2.9, 2.15, 0.32
    p.add(transform(box((W, D, H), (0, 0.1, 0), bevel=0.07, segments=2), head), "steel_dark", grad=(z1, z1 + 2.2))
    p.add(transform(box((W + 0.12, 0.08, 0.1), (0, -0.08, H / 2 + 0.02), bevel=0.03), head), "gold")
    p.add(transform(box((W + 0.12, 0.08, 0.1), (0, -0.08, -H / 2 - 0.02), bevel=0.03), head), "gold")
    p.add(transform(box((W * 0.9, 0.7, 0.08), (0, -0.25, -H / 2 - 0.15), bevel=0.02), head), "steel")
    cols, rows, cell = 4, 3, 0.62
    for r in range(rows):
        for c in range(cols):
            x = (c - (cols - 1) / 2) * cell
            z = (r - (rows - 1) / 2) * cell
            p.add(transform(box((cell - 0.1, 0.06, cell - 0.1), (x, -0.1, z), bevel=0.025), head), "ink")
            p.add(transform(box((cell - 0.2, 0.06, cell - 0.2), (x, -0.13, z)), head), "lamp", mat=lamps)


# Royal box ------------------------------------------------------------------------------------

ROYAL_W, ROYAL_D, ROYAL_FLOOR = 9.0, 2.8, 1.6
PLINTH_TOP = ROYAL_FLOOR + 0.38
PLINTH_DEPTH = 0.55   # the trophy plinth's centre, behind the facade's face


def crown(width, height, depth):
    """A five-point crown outline, extruded `depth` towards +Y, standing on z = 0."""
    w, h = width / 2, height
    outline = [(-w, 0), (w, 0), (w, h), (w * 0.62, h * 0.62), (w * 0.3, h * 0.95), (0, h * 0.6),
               (-w * 0.3, h * 0.95), (-w * 0.62, h * 0.62), (-w, h)]
    return transform(prism(outline, 0, depth), Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1))))


@prop("royal_box", 4000)
def royal_box(p):
    """The royal box: a raised purple box 9 m wide, glass front (`glass`) with a gold rail, two rows
    of padded seats, a canopy with a pennant and a plinth for the trophy at the front, in the middle.
    Origin at the facade's foot, in the middle; the box runs back towards -Z."""
    glass = P.glass_material("glass", alpha=0.32)
    W, D, F = ROYAL_W, ROYAL_D, ROYAL_FLOOR
    p.add(box((W, D, F), (0, D / 2, F / 2), bevel=0.1, segments=2), "royal", grad=(0, F))
    p.add(box((W + 0.16, 0.24, 0.16), (0, 0.06, F - 0.04), bevel=0.05, segments=2), "gold")
    p.add(box((W + 0.1, 0.2, 0.14), (0, 0.06, 0.07), bevel=0.04), "royal_dark")
    for x in (-W / 2 + 0.6, -1.9, 1.9, W / 2 - 0.6):
        p.add(box((0.22, 0.1, F - 0.3), (x, -0.02, (F - 0.3) / 2 + 0.1), bevel=0.04), "gold_dark", grad=(0, F))
    p.add(transform(crown(1.0, 0.62, 0.12), Matrix.Translation((0, -0.1, 0.42))), "gold", grad=(0.4, 1.1))
    p.add(box((1.25, 0.06, 0.1), (0, -0.06, 0.36), bevel=0.02), "gold_dark")
    # The trophy's plinth at the front, in a gap of the glass.
    plinth = lathe([(0, F), (0.62, F), (0.62, F + 0.16), (0.56, F + 0.2), (0.48, F + 0.2),
                    (0.48, PLINTH_TOP - 0.04), (0.45, PLINTH_TOP), (0, PLINTH_TOP)], segments=8)
    p.add(transform(plinth, Matrix.Translation((0, PLINTH_DEPTH, 0)) @ rot_z(22.5)), "gold", grad=(F, PLINTH_TOP))
    # Glass front in two halves with a gold rail on top.
    gap, gz, gh = 0.85, F, 1.0
    for s in (-1, 1):
        x0, x1 = s * gap, s * (W / 2 - 0.12)
        cx, w = (x0 + x1) / 2, abs(x1 - x0)
        p.add(box((w, 0.05, gh), (cx, 0.2, gz + gh / 2)), "glass", mat=glass)
        p.add(tube([(x0, 0.2, gz + gh + 0.04), (x1, 0.2, gz + gh + 0.04)], 0.06, sides=8), "gold", smooth=True)
        for x in (x0, x1):
            p.add(tube([(x, 0.2, gz), (x, 0.2, gz + gh + 0.04)], 0.05, sides=8), "gold_dark", smooth=True)
    # Two rows of padded seats, the back one raised.
    p.add(box((W - 0.3, 1.0, 0.3), (0, 2.05, F + 0.15), bevel=0.05), "royal_dark", grad=(F, F + 0.3))
    for row, (y, z, n) in enumerate(((1.05, F, 7), (2.05, F + 0.3, 8))):
        for k in range(n):
            x = (k - (n - 1) / 2) * 1.0
            if row == 0 and abs(x) < 0.9:
                continue
            bm = transform(prism(PADDED_SEAT, -0.36, 0.36), Matrix.Translation((x, y, z)) @ YZ_TO_XYZ)
            p.add(bm, "royal_light", grad=(z, z + 0.95))
    # Back wall, canopy with a gold valance, its pillars and the pennant.
    p.add(box((W, 0.25, 2.4), (0, D - 0.12, F + 1.2), bevel=0.06), "royal_dark", grad=(F, F + 2.4))
    cz, cy0, cy1 = F + 2.55, 1.55, D + 0.1
    p.add(box((W + 0.3, cy1 - cy0, 0.22), (0, (cy0 + cy1) / 2, cz), bevel=0.08, segments=2), "royal_dark", grad=(cz - 0.1, cz + 0.1))
    stripes = 9
    for k in range(stripes):
        x = (k + 0.5 - stripes / 2) * (W + 0.1) / stripes
        p.add(box(((W + 0.1) / stripes - 0.06, cy1 - cy0 - 0.1, 0.06), (x, (cy0 + cy1) / 2, cz + 0.12), bevel=0.02),
              "royal_light" if k % 2 == 0 else "royal")
    p.add(box((W + 0.4, 0.14, 0.18), (0, cy0 - 0.02, cz - 0.02), bevel=0.04), "gold")
    n = 18
    for k in range(n):
        x = (k + 0.5 - n / 2) * (W + 0.3) / n
        tri = [(x - 0.24, cz - 0.1), (x + 0.24, cz - 0.1), (x, cz - 0.42)]
        bm = transform(prism([(a, b) for a, b in tri], 0, 0.06), Matrix(((1, 0, 0, 0), (0, 0, 1, cy0 - 0.06), (0, 1, 0, 0), (0, 0, 0, 1))))
        p.add(bm, "gold" if k % 2 == 0 else "gold_dark")
    for x in (-W / 2 + 0.1, W / 2 - 0.1):
        p.add(tube([(x, cy0 + 0.1, F), (x, cy0 + 0.1, cz)], 0.07, sides=8), "gold_dark", smooth=True)
    p.add(tube([(0, 2.2, cz + 0.1), (0, 2.2, cz + 1.4)], 0.04, sides=6), "gold_dark")
    p.add(cylinder(0.08, cz + 1.4, cz + 1.52, segments=8, centre=(0, 2.2)), "gold")
    flag = transform(prism([(0, 0), (0.95, 0.24), (0, 0.48)], -0.02, 0.02),
                     Matrix(((1, 0, 0, 0.03), (0, 0, 1, 2.2), (0, 1, 0, cz + 0.85), (0, 0, 0, 1))))
    p.add(flag, "gold")


PADDED_SEAT = [(-0.3, 0), (0.3, 0), (0.3, 0.9), (0.24, 0.98), (0.1, 0.96), (0.06, 0.5), (-0.26, 0.48),
               (-0.32, 0.42)]


# Dugout ---------------------------------------------------------------------------------------

@prop("bench", 2000)
def bench(p):
    """A dugout 4.4 m wide: a slab, a row of six padded seats on a beam, and a curved clear roof
    (`glass`) on gold ribs, open to the front. Origin at the slab's front edge, in the middle."""
    glass = P.glass_material("glass", alpha=0.3)
    W, D = 4.4, 1.9
    p.add(box((W, D, 0.16), (0, D / 2, 0.08), bevel=0.05), "stand_dark", grad=(0, 0.16))
    cy, cz, ry, rz = 0.75, 0.55, 1.05, 1.35
    arc = [(cy + ry * math.cos(math.radians(a)), cz + rz * math.sin(math.radians(a))) for a in np.linspace(0, 125, 10)]
    arc = [(cy + ry, 0.16)] + arc
    half = W / 2 - 0.05
    shell = P.bmesh.new()
    left = [shell.verts.new((-half, y, z)) for y, z in arc]
    right = [shell.verts.new((half, y, z)) for y, z in arc]
    for i in range(len(arc) - 1):
        shell.faces.new((left[i], right[i], right[i + 1], left[i + 1]))
    for side in (left, right):
        shell.faces.new(side + [shell.verts.new((side[0].co.x, arc[-1][0], 0.16))])
    p.add(shell, "glass", mat=glass)
    for x in (-half, 0, half):
        p.add(tube([(x, y, z) for y, z in arc], 0.05, sides=6), "gold_dark", grad=(0, 2), smooth=True)
    p.add(tube([(-half, arc[-1][0], arc[-1][1]), (half, arc[-1][0], arc[-1][1])], 0.06, sides=8), "gold", smooth=True)
    for x in (-half, half):
        p.add(tube([(x, arc[-1][0], 0.16), (x, arc[-1][0], arc[-1][1])], 0.05, sides=6), "gold_dark", smooth=True)
    p.add(box((W - 0.2, 0.12, 0.55), (0, cy + ry - 0.08, 0.16 + 0.275), bevel=0.04), "royal_dark", grad=(0, 0.7))
    p.add(box((W - 0.4, 0.35, 0.12), (0, 1.15, 0.36), bevel=0.03), "steel_dark")
    for k in range(6):
        x = (k - 2.5) * 0.66
        bm = transform(prism(PADDED_SEAT, -0.27, 0.27), Matrix.Translation((x, 1.12, 0.42)) @ Matrix.Diagonal((0.75, 0.75, 0.75, 1)) @ YZ_TO_XYZ)
        p.add(bm, "royal_light", grad=(0.4, 1.1))


def main():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    only, out = None, STADIUM
    i = 0
    while i < len(a):
        if a[i] == "--only":
            only, i = a[i + 1].split(","), i + 2
        elif a[i] == "--out":
            out, i = a[i + 1], i + 2
        else:
            raise SystemExit(f"unknown option {a[i]}")
    for name, (fn, budget) in BUILDERS.items():
        if only and name not in only:
            continue
        p = P.Prop(name)
        fn(p)
        p.finish(os.path.join(out, f"{name}.glb"), budget)


main()
