"""Renders one contact sheet per clip of a glb: frames across the clip, front row and side row.

    Blender -b -P contact_sheet.py -- <model.glb> <out_dir> [clip ...] [--frames N] [--scale S] [--marker x,y,z]

Reads the exported file itself, so the sheet shows what the game gets. The model faces -Y; the
front camera looks at his face, the side camera looks at his right side. A grey sphere at
`--marker` (armature units) shows where a ball would be.
"""

import math
import os
import sys

import bpy
import numpy as np

CELL = 300
SCALE = 8.5


def args():
    global SCALE
    a = sys.argv[sys.argv.index("--") + 1:]
    frames, marker, rest = 8, None, []
    i = 0
    while i < len(a):
        if a[i] == "--frames":
            frames, i = int(a[i + 1]), i + 2
        elif a[i] == "--scale":
            SCALE, i = float(a[i + 1]), i + 2
        elif a[i] == "--marker":
            marker, i = tuple(float(v) for v in a[i + 1].split(",")), i + 2
        else:
            rest.append(a[i])
            i += 1
    return rest[0], rest[1], rest[2:], frames, marker


def stage(marker):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.render.fps = 30
    scene.render.resolution_x = scene.render.resolution_y = CELL
    scene.render.film_transparent = False
    shading = scene.display.shading
    shading.light = "STUDIO"
    shading.color_type = "OBJECT"
    shading.show_shadows = True
    shading.show_cavity = True
    shading.show_object_outline = True
    scene.display.light_direction = (0.3, -0.3, 0.9)
    scene.world = bpy.data.worlds.new("w") if scene.world is None else scene.world
    shading.background_type = "VIEWPORT"
    shading.background_color = (0.92, 0.94, 0.97)

    bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, -0.002))
    bpy.context.object.color = (1, 1, 1, 1)
    bpy.ops.mesh.primitive_grid_add(x_subdivisions=21, y_subdivisions=21, size=40, location=(0, 0, 0))
    grid = bpy.context.object
    mod = grid.modifiers.new("w", "WIREFRAME")
    mod.thickness = 0.02
    grid.color = (0.25, 0.3, 0.25, 1)
    if marker:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.22, location=marker)
        bpy.context.object.color = (0.95, 0.95, 0.95, 1)

    cams = {}
    for name, loc, rot in (
        ("front", (0, -30, 9.2), (78, 0, 0)),
        ("side", (-30, 0, 9.2), (78, 0, -90)),
    ):
        cam = bpy.data.objects.new(name, bpy.data.cameras.new(name))
        scene.collection.objects.link(cam)
        cam.location = loc
        cam.rotation_euler = [math.radians(v) for v in rot]
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = SCALE
        cams[name] = cam
    label = bpy.data.objects.new("label", bpy.data.curves.new("label", "FONT"))
    scene.collection.objects.link(label)
    label.data.size = 0.45
    label.color = (0.1, 0.1, 0.1, 1)
    return cams, label


def render_cell(path):
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(path)
    px = np.array(img.pixels[:], dtype=np.float32).reshape(CELL, CELL, 4)
    bpy.data.images.remove(img)
    os.remove(path)
    return px


def main():
    glb, out_dir, wanted, n_frames, marker = args()
    os.makedirs(out_dir, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = 30
    bpy.ops.import_scene.gltf(filepath=glb)
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for o in bpy.data.objects:
        if o.type == "MESH":
            o.color = (0.95, 0.62, 0.35, 1)
    cams, label = stage(marker)
    scene = bpy.context.scene
    if arm.animation_data is None:
        arm.animation_data_create()
    for action in sorted(bpy.data.actions, key=lambda a: a.name):
        name = action.name
        if wanted and name not in wanted:
            continue
        arm.animation_data.action = action
        if action.slots:
            arm.animation_data.action_slot = action.slots[0]
        start, end = (int(round(v)) for v in action.frame_range)
        loop = name in {"idle", "run", "celebrate", "cry", "cheer"} or name.endswith("_loop")
        span = end - start
        if loop:
            frames = [start + round(span * i / n_frames) for i in range(n_frames)]
        else:
            frames = [start + round(span * i / (n_frames - 1)) for i in range(n_frames)]
        rows = []
        for view in ("front", "side"):
            scene.camera = cams[view]
            cells = []
            for f in frames:
                scene.frame_set(f)
                cam = cams[view]
                if view == "front":
                    label.location = (-3.8, 0, 6.6)
                    label.rotation_euler = (math.radians(90), 0, 0)
                else:
                    label.location = (0, 3.8, 6.6)
                    label.rotation_euler = (math.radians(90), 0, math.radians(-90))
                label.data.body = f"{name} {f}/{end}"
                cells.append(render_cell(os.path.join(out_dir, f"_cell_{view}_{f}.png")))
            rows.append(np.concatenate(cells, axis=1))
        # Blender images are stored bottom row first.
        sheet = np.concatenate(rows[::-1], axis=0)
        h, w = sheet.shape[:2]
        img = bpy.data.images.new(name, w, h, alpha=True)
        img.pixels = sheet.ravel()
        img.filepath_raw = os.path.join(out_dir, f"{name}.png")
        img.file_format = "PNG"
        img.save()
        print("SHEET", img.filepath_raw, len(frames), "frames", start, end)


main()
