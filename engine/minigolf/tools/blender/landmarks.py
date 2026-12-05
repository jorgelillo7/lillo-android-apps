"""Putt Dash's landmarks, made from primitives: one glb each in assets/landmarks/.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P landmarks.py -- [--out <dir>] [name ...]

Sizes are metres at scale 1 with the foot at y = 0 and the front towards +z (the game turns it to
the tee and scales the landmark on its own islet by 1.35). Parts the game drives are separate nodes:
the windmill's `sails` (turned about their pivot's z), the lighthouse's `lamp` (turned about y, its
beam along +x), cloth in a `canopy` node (drawn two-sided), the cable car's `pylon` and `cabin`, the
aqueduct's `pier`, `arch` and `deck` (repeated and stretched along a span). Roles and shades:
landmark_lib.py.
"""

import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import landmark_lib as L  # noqa: E402
from landmark_lib import Part, at, rot_x, rot_y, rot_z, scale  # noqa: E402

OUT = os.path.join(L.GAME, "assets", "landmarks")
TAU = math.tau


def tower_radius(y, bottom=0.78, top=0.6, y0=0.18, y1=2.05):
    return bottom + (top - bottom) * (y - y0) / (y1 - y0)


def on_wall(part, angle, y, radius, fn):
    """Calls fn(xf) with xf standing on a round wall at `angle` (0 = the front, +z), facing out."""
    xf = rot_y(angle) @ at(0, y, radius)
    fn(xf)


def windmill():
    body = Part("body")
    body.cylinder(0, -0.1, 0, 0.86, 0.3, 14, "stripe")
    body.cylinder(0, 0.2, 0, 0.82, 0.04, 14, "white", shade=0.92)
    body.lathe([(0.78, 0.18), (0.6, 2.05)], 14, "white")
    body.cylinder(0, 2.0, 0, 0.68, 0.1, 14, "wall")
    body.lathe([(0.78, 2.08), (0.78, 2.18), (0.56, 2.52), (0.3, 2.82), (0.0, 2.98)], 14, "roof",
               shades=[0.8, 1.0, 1.04, 1.08])
    body.ball((0, 3.02, 0), 0.07, "gold")
    # The door: a wooden leaf under a round head, in a cream frame, on a stone step.
    r = tower_radius(0.5) - 0.02
    body.box((0, 0.48, r), (0.5, 0.72, 0.08), "wall", shade=0.95, bevel=0.015)
    body.box((0, 0.44, r + 0.03), (0.34, 0.58, 0.06), "trunk", bevel=0.01)
    body.cylinder(0, 0, 0, 0.17, 0.06, 8, "trunk", xf=at(0, 0.73, r + 0.0) @ rot_x(TAU / 4))
    body.box((0, 0.44, r + 0.065), (0.025, 0.5, 0.01), "trunk", shade=0.75)
    body.box((0, 0.04, r + 0.16), (0.56, 0.08, 0.26), "rock", bevel=0.015)
    # Small square windows with frames in the course's colour.
    for angle, y in ((-0.75, 1.32), (1.0, 0.98), (2.4, 1.6), (-2.2, 0.9)):
        rr = tower_radius(y) - 0.01

        def window(xf):
            body.box((0, 0, 0), (0.28, 0.32, 0.06), "stripe", xf=xf, bevel=0.01)
            body.box((0, 0, 0.012), (0.17, 0.21, 0.06), "sky", shade=0.9, xf=xf)
            body.box((0, -0.18, 0.03), (0.32, 0.04, 0.08), "white", xf=xf)
        on_wall(body, angle, y, rr, window)
    # The cap's axle housing and the tail pole reaching down behind.
    body.box((0, 1.95, 0.6), (0.28, 0.28, 0.34), "trunk", bevel=0.03)
    body.beam((0, 2.25, -0.5), (0, 0.3, -1.15), 0.08, "trunk")
    body.box((0, 0.15, -1.17), (0.16, 0.3, 0.16), "trunk", shade=0.85)

    sails = Part("sails", pivot=(0, 1.95, 0.8), gradient=False)
    axis = at(0, 1.95, 0.8)
    sails.cylinder(0, 0, 0, 0.08, 0.3, 8, "trunk", xf=axis @ at(0, 0, -0.18) @ rot_x(TAU / 4))
    sails.cylinder(0, 0, 0, 0.14, 0.1, 8, "stripe", xf=axis @ at(0, 0, 0.1) @ rot_x(TAU / 4))
    sails.ball((0, 0, 0.22), 0.07, "gold", xf=axis)
    for i in range(4):
        arm = axis @ rot_z(TAU * i / 4)
        # The reach of the old sails (1.3 m): props stand close to the rails.
        sails.box((0.66, 0, 0.12), (1.32, 0.08, 0.07), "trunk", xf=arm)
        sails.box((0.79, 0.36, 0.12), (0.98, 0.045, 0.045), "trunk", xf=arm)
        for x in (0.3, 0.63, 0.96, 1.28):
            sails.box((x, 0.18, 0.12), (0.045, 0.37, 0.045), "trunk", xf=arm)
        sails.box((0.79, 0.18, 0.1), (0.96, 0.33, 0.018), "wall", xf=arm)
    return [body, sails]


def lighthouse():
    body = Part("body")
    body.lathe([(0.8, 0.0), (0.8, 0.14), (0.74, 0.2)], 8, "rock", phase=TAU / 16, shades=[0.92, 1.0])
    bands = 5
    profile = [(0.7 - 0.24 * k / bands, 0.2 + 2.26 * k / bands) for k in range(bands + 1)]
    body.lathe(profile, 16, "white", roles=["white" if k % 2 == 0 else "stripe" for k in range(bands)])
    # The door and slit windows on the white bands.
    r = 0.69
    body.box((0, 0.48, r - 0.02), (0.42, 0.62, 0.1), "stripe", bevel=0.015)
    body.box((0, 0.45, r + 0.01), (0.28, 0.5, 0.08), "trunk", bevel=0.01)
    body.cylinder(0, 0, 0, 0.14, 0.08, 8, "trunk", xf=at(0, 0.7, r - 0.03) @ rot_x(TAU / 4))
    for angle, y in ((0.5, 1.2), (-2.4, 1.15), (2.6, 2.1), (-0.6, 2.05)):
        rr = 0.7 - 0.24 * (y - 0.2) / 2.26

        def window(xf):
            body.box((0, 0, 0), (0.15, 0.24, 0.06), "ink", shade=1.4, xf=xf, bevel=0.01)
            body.box((0, 0, 0.01), (0.09, 0.17, 0.06), "sky", shade=0.8, xf=xf)
        on_wall(body, angle, y, rr - 0.01, window)
    # The gallery: a dark deck on brackets, a railing round the lantern.
    body.cylinder(0, 2.44, 0, 0.66, 0.08, 16, "ink", shade=1.5)
    for i in range(8):
        a = TAU * i / 8
        body.beam((math.sin(a) * 0.42, 2.3, math.cos(a) * 0.42), (math.sin(a) * 0.6, 2.45, math.cos(a) * 0.6), 0.05,
                  "ink", shade=1.5)
    for i in range(12):
        a = TAU * i / 12
        body.box((math.sin(a) * 0.61, 2.63, math.cos(a) * 0.61), (0.03, 0.22, 0.03), "ink", shade=1.5)
    body.ring((0, 2.75, 0), 0.61, 0.025, 16, "ink", tube_sides=4, shade=1.5)
    # The cap over the lantern: a red dome with a vent and a golden ball.
    body.cylinder(0, 2.97, 0, 0.5, 0.07, 16, "roof", shade=0.85)
    body.lathe([(0.47, 3.04), (0.43, 3.16), (0.31, 3.3), (0.14, 3.4), (0.0, 3.43)], 16, "roof",
               shades=[1.0, 1.04, 1.08, 1.1])
    body.cylinder(0, 3.4, 0, 0.04, 0.14, 6, "ink", shade=1.5)
    body.ball((0, 3.6, 0), 0.07, "gold")

    lamp = Part("lamp", pivot=(0, 2.56, 0), gradient=False)
    lamp.cylinder(0, 2.52, 0, 0.36, 0.45, 12, "lamp")
    frame = Part("lamp_frame", pivot=(0, 2.56, 0), gradient=False)
    for i in range(6):
        a = TAU * i / 6 + TAU / 12
        frame.box((math.sin(a) * 0.37, 2.745, math.cos(a) * 0.37), (0.04, 0.45, 0.04), "ink", shade=1.5)
    # The shade behind the light: the beam goes out along +x.
    frame.box((-0.3, 2.77, 0), (0.12, 0.44, 0.5), "ink", shade=1.5, bevel=0.02)
    return [body, lamp, frame]


def fountain():
    body = Part("body")
    phase = TAU / 16
    body.lathe([(1.1, 0.0), (1.1, 0.08), (1.04, 0.1)], 8, "wall", phase=phase, shades=[0.9, 1.0])
    # The basin's outer wall in blue-and-white tiles, three by two on each of its eight sides.
    corners = [(math.cos(phase + TAU * i / 8), -math.sin(phase + TAU * i / 8)) for i in range(8)]
    radius, y0, y1 = 1.0, 0.1, 0.44
    for i in range(8):
        (ax, az), (bx, bz) = corners[i], corners[(i + 1) % 8]
        out = ((ax + bx) / 2, 0, (az + bz) / 2)
        for c in range(3):
            for row in range(2):
                u0, u1 = c / 3, (c + 1) / 3
                v0, v1 = y0 + (y1 - y0) * row / 2, y0 + (y1 - y0) * (row + 1) / 2
                p0 = (radius * (ax + (bx - ax) * u0), v0, radius * (az + (bz - az) * u0))
                p1 = (radius * (ax + (bx - ax) * u1), v0, radius * (az + (bz - az) * u1))
                p2 = (p1[0], v1, p1[2])
                p3 = (p0[0], v1, p0[2])
                role = "stripe" if (c + row + i) % 2 == 0 else "white"
                body.face((p0, p1, p2, p3), role, facing=out)
    body.lathe([(0.84, 0.44), (1.06, 0.44), (1.06, 0.52), (0.84, 0.52), (0.84, 0.44)], 8, "white", phase=phase,
               cap_bottom=False, cap_top=False)
    body.cylinder(0, 0.3, 0, 0.86, 0.1, 8, "water", phase=phase)
    # The column, its tiled collar, the upper bowl, the spout and a bell of falling water.
    body.lathe([(0.24, 0.38), (0.17, 0.5), (0.12, 0.98)], 8, "white", phase=phase)
    body.cylinder(0, 0.62, 0, 0.15, 0.12, 8, "stripe", phase=phase)
    body.lathe([(0.12, 0.96), (0.42, 1.1), (0.48, 1.18), (0.0, 1.18)], 12, "white", shades=[0.9, 1.0, 1.0])
    body.cylinder(0, 1.17, 0, 0.42, 0.03, 12, "water")
    for i in range(6):
        a = TAU * i / 6 + TAU / 12
        d = (math.sin(a), math.cos(a))
        lip = (d[0] * 0.47, 1.15, d[1] * 0.47)
        bend = (d[0] * 0.6, 0.95, d[1] * 0.6)
        foot = (d[0] * 0.68, 0.42, d[1] * 0.68)
        body.beam(lip, bend, 0.07, "water", shade=1.35, depth=0.03)
        body.beam(bend, foot, 0.07, "water", shade=1.35, depth=0.03)
    body.cylinder(0, 1.18, 0, 0.07, 0.2, 8, "white")
    body.ball((0, 1.42, 0), 0.06, "stripe")
    body.ball((0, 1.56, 0), 0.1, "foam", rings=4, sides=8, squash=1.3)
    return [body]


def beach_bar():
    body = Part("body")
    for k in range(7):
        body.box((-0.9 + k * 0.3, 0.05, 0.05), (0.28, 0.1, 1.7), "trunk", shade=1.0 if k % 2 == 0 else 0.9,
                 bevel=0.012)
    # The hut at the back, its counter at the front, posts holding a tent roof.
    body.box((0, 0.6, -0.42), (1.7, 1.0, 0.7), "wall", bevel=0.03)
    body.box((0, 0.2, -0.42), (1.74, 0.14, 0.74), "stripe")
    for x in (-0.45, 0.45):
        body.box((x, 0.78, -0.06), (0.36, 0.3, 0.04), "sky", shade=0.85)
    for k in range(8):
        body.box((-0.74 + k * 0.21, 0.48, 0.62), (0.17, 0.74, 0.06), "trunk", shade=1.06 if k % 2 == 0 else 0.94)
    body.box((0, 0.48, 0.46), (1.7, 0.76, 0.3), "trunk", shade=0.85)
    body.box((0, 0.9, 0.48), (1.86, 0.07, 0.46), "white", bevel=0.02)
    for x in (-0.86, 0.86):
        for z in (-0.74, 0.62):
            body.cylinder(x, 0.1, z, 0.055, 1.45, 6, "trunk")
    body.box((0, 1.5, -0.06), (1.86, 0.06, 1.5), "trunk", shade=0.9)
    body.ball((0, 1.98, -0.06), 0.08, "stripe")
    # Stools, glasses on the counter, a lifebuoy on a post and a surfboard against the side.
    for k, x in enumerate((-0.55, 0.0, 0.55)):
        body.cylinder(x, 0.1, 1.0, 0.035, 0.42, 5, "trunk")
        body.cylinder(x, 0.5, 1.0, 0.15, 0.07, 10, "stripe" if k % 2 == 0 else "white")
    for x in (-0.5, -0.36, 0.42):
        body.cylinder(x, 0.935, 0.5, 0.04, 0.11, 6, "sky", shade=1.15)
    body.ring((0, 0, 0), 0.17, 0.05, 12, "white", xf=at(0.86, 1.08, 0.7) @ rot_x(TAU / 4),
              side_roles=["white", "white", "white", "stripe", "stripe", "stripe"])
    body.ball((0, 0, 0), 0.5, "stripe", rings=4, sides=8,
              xf=at(-1.12, 0.6, 0.25) @ rot_z(-0.22) @ scale(0.28, 1.0, 0.06))

    awning = Part("canopy", gradient=False)
    # A tent roof striped from the ridge down, a scalloped hem round its eaves.
    eaves = [(-1.05, -0.9), (1.05, -0.9), (1.05, 0.78), (-1.05, 0.78)]
    apex = (0.0, 1.95, -0.06)
    for i in range(4):
        (ax, az), (bx, bz) = eaves[i], eaves[(i + 1) % 4]
        out = ((ax + bx) / 2, 0.6, (az + bz) / 2 + 0.06)
        n = 6 if i % 2 == 0 else 5
        for k in range(n):
            t0, t1 = k / n, (k + 1) / n
            p0 = (ax + (bx - ax) * t0, 1.5, az + (bz - az) * t0)
            p1 = (ax + (bx - ax) * t1, 1.5, az + (bz - az) * t1)
            role = "stripe" if k % 2 == 0 else "white"
            awning.face((p0, p1, apex), role, facing=out)
            mid = ((p0[0] + p1[0]) / 2, 1.38, (p0[2] + p1[2]) / 2)
            awning.face((p0, p1, mid), role, shade=0.92, facing=(out[0], 0, out[2]))
    strips = 8
    for k in range(strips):
        x0, x1 = -1.0 + 2.0 * k / strips, -1.0 + 2.0 * (k + 1) / strips
        role = "stripe" if k % 2 == 0 else "white"
        awning.face(((x0, 1.48, 0.62), (x1, 1.48, 0.62), (x1, 1.28, 1.12), (x0, 1.28, 1.12)), role,
                    facing=(0, 1, 0.4))
        awning.face(((x0, 1.28, 1.12), (x1, 1.28, 1.12), ((x0 + x1) / 2, 1.16, 1.14)), role, facing=(0, 0, 1))
    return [body, awning]


def bandstand():
    body = Part("body")
    phase = TAU / 16
    body.lathe([(1.05, 0.0), (1.05, 0.26), (1.0, 0.3)], 8, "wall", phase=phase, shades=[0.9, 1.0])
    body.cylinder(0, 0.2, 0, 1.075, 0.06, 8, "stripe", phase=phase)
    front = 1.05 * math.cos(TAU / 16)
    body.box((0, 0.2, front + 0.13), (0.7, 0.2, 0.26), "wall", bevel=0.015)
    body.box((0, 0.1, front + 0.36), (0.7, 0.2, 0.22), "wall", shade=0.95, bevel=0.015)
    posts = [(math.cos(phase + TAU * i / 8) * 0.88, -math.sin(phase + TAU * i / 8) * 0.88) for i in range(8)]
    for x, z in posts:
        body.box((x, 0.36, z), (0.13, 0.12, 0.13), "wall")
        body.cylinder(x, 0.36, z, 0.045, 1.0, 6, "white")
        body.box((x, 1.32, z), (0.12, 0.08, 0.12), "wall")
    # A balustrade between the columns, open at the front where the steps come up.
    for i in range(8):
        (ax, az), (bx, bz) = posts[i], posts[(i + 1) % 8]
        if (az + bz) / 2 > 0.7:
            continue
        for y in (0.42, 0.66):
            body.beam((ax, y, az), (bx, y, bz), 0.045, "white")
        for k in range(1, 4):
            t = k / 4
            body.box((ax + (bx - ax) * t, 0.54, az + (bz - az) * t), (0.03, 0.22, 0.03), "white", shade=0.95)
    body.lathe([(1.1, 1.34), (1.1, 1.46), (0.9, 1.46)], 8, "white", phase=phase)
    body.cylinder(0, 2.08, 0, 0.03, 0.18, 6, "gold")
    body.ball((0, 2.2, 0), 0.09, "gold")

    canopy = Part("canopy", gradient=False)
    canopy.lathe([(1.22, 1.46), (1.04, 1.58), (0.66, 1.76), (0.32, 1.96), (0.14, 2.06), (0.0, 2.11)], 16, "white",
                 side_roles=["stripe", "white"], cap_bottom=False, cap_top=False)
    for i in range(16):
        a0, a1 = TAU * i / 16, TAU * (i + 1) / 16
        am = (a0 + a1) / 2
        p0 = (math.cos(a0) * 1.12, 1.4, -math.sin(a0) * 1.12)
        p1 = (math.cos(a1) * 1.12, 1.4, -math.sin(a1) * 1.12)
        tip = (math.cos(am) * 1.12, 1.26, -math.sin(am) * 1.12)
        canopy.face((p0, p1, tip), "stripe" if i % 2 == 0 else "white", facing=(math.cos(am), 0, -math.sin(am)))
    return [body, canopy]


def aqueduct():
    """The bridge's pieces, set end to end by the game: a deck a metre long (stretched to the span),
    a pier, and an arch for a one-metre gap (scaled to the gap between piers)."""
    deck = Part("deck", gradient=False)
    deck.box((0, -0.12, 0.5), (0.9, 0.24, 1.0), "wall", top_role="wall", top_shade=1.08)
    deck.box((0, -0.27, 0.5), (1.0, 0.07, 1.0), "wall", shade=0.88)
    for side in (-0.41, 0.41):
        deck.box((side, 0.1, 0.5), (0.1, 0.2, 1.0), "rail")
        deck.box((side, 0.215, 0.5), (0.14, 0.03, 1.0), "stripe")

    pier = Part("pier", gradient=False)
    courses = 7
    for k in range(courses):
        h = 2.8 / courses
        grow = 0.03 * k
        pier.box((0, -h * (k + 0.5), 0), (0.8 + grow, h, 0.34 + grow), "wall", shade=1.0 if k % 2 == 0 else 0.92)
    pier.box((0, -0.62, 0), (0.86, 0.07, 0.42), "wall", shade=0.86)

    arch = Part("arch", gradient=False)
    segments = 8
    radius, spring = 0.5, -0.59
    for x in (-0.4, 0.4):
        for i in range(segments):
            a0, a1 = math.pi * i / segments, math.pi * (i + 1) / segments
            p0 = (x, spring + math.sin(a0) * radius, 0.5 - math.cos(a0) * radius)
            p1 = (x, spring + math.sin(a1) * radius, 0.5 - math.cos(a1) * radius)
            arch.face((p0, p1, (x, 0.0, p1[2]), (x, 0.0, p0[2])), "wall", facing=(x, 0, 0))
            # The voussoirs, a step proud of the wall, the keystone lighter.
            outer = radius + 0.12
            v0 = (x * 1.05, spring + math.sin(a0) * outer, 0.5 - math.cos(a0) * outer)
            v1 = (x * 1.05, spring + math.sin(a1) * outer, 0.5 - math.cos(a1) * outer)
            stone = 1.1 if i in (3, 4) else (0.94 if i % 2 == 0 else 1.0)
            arch.face(((x * 1.05, p0[1], p0[2]), (x * 1.05, p1[1], p1[2]), v1, v0), "wall", shade=stone,
                      facing=(x, 0, 0))
    for i in range(segments):
        a0, a1 = math.pi * i / segments, math.pi * (i + 1) / segments
        u0 = (-0.4, spring + math.sin(a0) * radius, 0.5 - math.cos(a0) * radius)
        u1 = (-0.4, spring + math.sin(a1) * radius, 0.5 - math.cos(a1) * radius)
        centre = (0.0, spring, 0.5)
        mid = ((u0[1] + u1[1]) / 2 - centre[1], (u0[2] + u1[2]) / 2 - centre[2])
        arch.face((u0, u1, (0.4, u1[1], u1[2]), (0.4, u0[1], u0[2])), "wall", shade=0.78,
                  facing=(0, -mid[0], -mid[1]))
    return [deck, pier, arch]


def cable_car():
    """The pylon in its foot's space, +x pointing away from the hole along the cable, and the cabin
    hanging from its grip at the origin; the game runs the cable between them."""
    pylon = Part("pylon")
    pylon.box((0, 0.12, 0), (0.7, 0.24, 1.0), "wall", top_role="wall", top_shade=1.08, bevel=0.03)
    for z in (-0.38, 0.38):
        pylon.beam((0, 0.22, z), (0, 2.62, z * 0.4), 0.17, "steel")
    for y0, y1 in ((0.3, 1.2), (1.2, 2.0)):
        w0 = 0.38 - 0.228 * (y0 - 0.22) / 2.4
        w1 = 0.38 - 0.228 * (y1 - 0.22) / 2.4
        pylon.beam((0, y0, -w0), (0, y1, w1), 0.06, "stripe")
        pylon.beam((0, y0, w0), (0, y1, -w1), 0.06, "stripe")
        pylon.beam((0, y1, -w1), (0, y1, w1), 0.08, "stripe")
    pylon.box((0.3, 2.68, 0), (1.0, 0.2, 0.36), "steel", bevel=0.02)
    pylon.cylinder(0, 0, 0, 0.15, 0.08, 10, "ink", shade=1.6, xf=at(0.6, 2.82, -0.04) @ rot_x(TAU / 4))
    pylon.cylinder(0, 0, 0, 0.05, 0.1, 6, "stripe", xf=at(0.6, 2.82, -0.05) @ rot_x(TAU / 4))
    pylon.ball((-0.1, 2.86, 0), 0.08, "stripe")

    cabin = Part("cabin", gradient=False)
    for x in (-0.12, 0.12):
        cabin.cylinder(0, 0, 0, 0.07, 0.07, 8, "ink", shade=1.6, xf=at(x, 0.02, -0.035) @ rot_x(TAU / 4))
    cabin.box((0, -0.05, 0), (0.34, 0.09, 0.1), "steel", bevel=0.015)
    cabin.beam((0, -0.05, 0), (0, -0.44, 0), 0.06, "steel")
    cabin.box((0, -0.46, 0), (0.86, 0.08, 1.04), "white", bevel=0.03)
    cabin.box((0, -0.43, 0), (0.5, 0.06, 0.6), "white", shade=1.05, bevel=0.02)
    cabin.box((0, -0.68, 0), (0.78, 0.36, 0.98), "sky", shade=0.95)
    for x in (-0.39, 0.39):
        for z in (-0.49, 0.0, 0.49):
            cabin.box((x, -0.68, z), (0.05, 0.36, 0.05), "white")
    cabin.box((0, -0.88, 0), (0.84, 0.05, 1.04), "white")
    cabin.box((0, -1.08, 0), (0.84, 0.36, 1.04), "stripe", bevel=0.04)
    return [pylon, cabin]


MODELS = {
    "windmill": windmill,
    "lighthouse": lighthouse,
    "fountain": fountain,
    "beach_bar": beach_bar,
    "bandstand": bandstand,
    "aqueduct": aqueduct,
    "cable_car": cable_car,
}


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    out = OUT
    if "--out" in argv:
        k = argv.index("--out")
        out = argv[k + 1]
        del argv[k:k + 2]
    names = argv or list(MODELS)
    for name in names:
        L.reset()
        parts = MODELS[name]()
        path = os.path.join(out, f"{name}.glb")
        _, tris = L.export(parts, path)
        print(f"{name}: {tris} triangles, {os.path.getsize(path)} bytes, parts {[p.name for p in parts]}")


main()
