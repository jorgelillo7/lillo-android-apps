"""Renders the stadium props assembled into a whole bowl, from the game's camera and from a high
three-quarter view, to check that the pieces close and read at the distance the game shows them.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P bowl_board.py -- <out_dir> [--stadium <dir>]

Layout, in the game's axes (Y up, the near end towards +Z): a 15 x 24 m pitch; three straight
stands a side with their fronts at x = +-10, two an end at z = +-15, a corner at each corner of
that rectangle; the royal box behind the far goal, sunk into the far stand's first two treads;
goals on the lines at z = +-12; LED boards round the pitch; two dugouts on the left; a floodlight
behind each corner.
"""

import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import prop_sheet as S  # noqa: E402
import props_lib as P  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
STADIUM = os.path.normpath(os.path.join(HERE, "..", "..", "assets", "stadium"))


def game(x, y, z):
    """A game-space point in Blender's axes."""
    return Vector((x, -z, y))


def load(name, folder):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(folder, f"{name}.glb"))
    objs = [o for o in bpy.data.objects if o not in before and o.type == "MESH"]
    for o in objs:
        bpy.context.scene.collection.objects.unlink(o) if o.name in bpy.context.scene.collection.objects else None
        for c in o.users_collection:
            c.objects.unlink(o)
    return objs


def place(templates, at, yaw=0.0, scale=1.0):
    for t in templates:
        o = t.copy()
        bpy.context.scene.collection.objects.link(o)
        o.location = game(*at)
        o.rotation_euler = (0, 0, math.radians(yaw))
        o.scale = (scale, scale, scale)


def flat(name, colour, size, at, height=0.02):
    bpy.ops.mesh.primitive_cube_add(size=1, location=game(at[0], at[1] - height / 2, at[2]))
    o = bpy.context.object
    o.scale = (size[0], size[1], height)
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*[c ** 2.2 for c in P.rgb(colour)], 1)
    mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.9
    o.data.materials.append(mat)


def pitch():
    flat("surround", "pitch", (20, 30), (0, -0.01, 0))
    flat("pitch", "pitch", (15, 24), (0, 0, 0))
    for k in range(6):
        flat(f"stripe{k}", "pitch_light", (15, 2), (0, 0.004, -11 + 4 * k + 1))
    for size, at in (((14, 0.12), (0, 0.008, 0)), ((14, 0.12), (0, 0.008, 11.5)), ((14, 0.12), (0, 0.008, -11.5)),
                     ((0.12, 23), (7, 0.008, 0)), ((0.12, 23), (-7, 0.008, 0)),
                     ((6, 0.12), (0, 0.008, 8.5)), ((6, 0.12), (0, 0.008, -8.5))):
        flat("line", "white", size, at)


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    out_dir = a[0]
    folder = a[a.index("--stadium") + 1] if "--stadium" in a else STADIUM
    os.makedirs(out_dir, exist_ok=True)
    P.reset()
    t = {n: load(n, folder) for n in ("stand", "corner_stand", "royal_box", "floodlight", "goal", "led_board",
                                         "bench", "trophy", "ball")}
    pitch()
    for z in (-10, 0, 10):
        place(t["stand"], (-10, 0, z), 90)
        place(t["stand"], (10, 0, z), -90)
    for x in (-5, 5):
        place(t["stand"], (x, 0, -15), 0)
        place(t["stand"], (x, 0, 15), 180)
    for (x, z), yaw in (((-10, -15), 0), ((10, -15), -90), ((10, 15), 180), ((-10, 15), 90)):
        place(t["corner_stand"], (x, 0, z), yaw)
    place(t["royal_box"], (0, 0, -13.85), 0)
    place(t["trophy"], (0, 1.98, -13.85 - 0.55), 0)
    place(t["goal"], (0, 0, -12), 0)
    place(t["goal"], (0, 0, 12), 180)
    place(t["ball"], (0.6, 0, 1.2), 0)
    for z in (-9, -3, 3, 9):
        place(t["led_board"], (8.6, 0, z), -90)
    for z in (-9, 9):
        place(t["led_board"], (-8.6, 0, z), 90)
    for x in (-6.6, 6.6):
        place(t["led_board"], (x, 0, -13.2), 0)
        place(t["led_board"], (x, 0, 13.2), 180)
    for z in (-2.6, 2.6):
        place(t["bench"], (-8.0, 0, z), 90)
    for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        at = (x * 14.8, 0, z * 19.8)
        yaw = math.degrees(math.atan2(-at[0], -at[2]))
        place(t["floodlight"], at, yaw)

    W, H = 540, 1170
    S.setup_render(W, H, "eevee")
    S.add_lights(strength=2.6, ambient=0.7)
    scene = bpy.context.scene
    scene.camera = S.camera("game", game(0, 24, 12), game(0, 0, 2.6))
    scene.camera.data.sensor_fit = "HORIZONTAL"
    scene.camera.data.angle = math.radians(44)
    scene.render.filepath = os.path.join(out_dir, "bowl_game_camera.png")
    bpy.ops.render.render(write_still=True)
    scene.render.resolution_x, scene.render.resolution_y = 1600, 1000
    scene.camera = S.camera("three_quarter", game(26, 30, 34), game(0, 0, -1), lens=30)
    scene.render.filepath = os.path.join(out_dir, "bowl_three_quarter.png")
    bpy.ops.render.render(write_still=True)
    scene.render.resolution_x, scene.render.resolution_y = 1200, 800
    scene.camera = S.camera("seam", game(-4, 9, -4), game(-10, 2, -14), lens=30)
    scene.render.filepath = os.path.join(out_dir, "bowl_corner_seam.png")
    bpy.ops.render.render(write_still=True)
    print("BOARD", out_dir)


main()
