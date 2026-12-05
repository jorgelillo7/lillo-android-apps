"""Renders each landmark glb from three sides (front three-quarter, side, from above as the
overview sees it), each face its role's day colour times its shade, to check shapes off the game.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P preview.py -- <out_dir> <model.glb> ...

Writes <out_dir>/<model>-<view>.png at 480 x 480.
"""

import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import landmark_lib  # noqa: E402

LINEAR = {k: [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in v]
          for k, v in landmark_lib.day_palette().items()}

argv = sys.argv[sys.argv.index("--") + 1:]
out_dir, models = argv[0], argv[1:]
os.makedirs(out_dir, exist_ok=True)

VIEWS = {"front": (25.0, 30.0), "side": (90.0, 15.0), "above": (0.0, 62.0)}


def paint(obj):
    """A corner colour attribute: the material's colour times the exported shade (stored halved)."""
    mesh = obj.data
    shade = mesh.color_attributes.get("Color") or mesh.color_attributes[0]
    preview = mesh.color_attributes.new("preview", "FLOAT_COLOR", "CORNER")
    for poly in mesh.polygons:
        base = LINEAR[mesh.materials[poly.material_index].name.split(".")[0]]
        for li in poly.loop_indices:
            s = shade.data[li].color[0] * 2.0
            preview.data[li].color = (base[0] * s, base[1] * s, base[2] * s, 1.0)
    mesh.color_attributes.active_color = preview
    mesh.color_attributes.render_color_index = mesh.color_attributes.active_color_index


for path in models:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    for o in meshes:
        paint(o)
    hi = Vector((max((o.matrix_world @ Vector(v))[i] for o in meshes for v in o.bound_box) for i in range(3)))
    lo = Vector((min((o.matrix_world @ Vector(v))[i] for o in meshes for v in o.bound_box) for i in range(3)))
    centre = (lo + hi) / 2.0
    size = (hi - lo).length
    bpy.ops.mesh.primitive_plane_add(size=size * 3, location=(centre.x, centre.y, lo.z))
    floor = bpy.context.object
    floor.data.materials.append(bpy.data.materials.new("floor"))
    floor.data.materials[0].diffuse_color = (0.45, 0.75, 0.4, 1)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "VERTEX"
    scene.display.shading.show_object_outline = True
    scene.display.shading.show_shadows = True
    scene.display.shading.show_cavity = True
    scene.render.resolution_x = scene.render.resolution_y = 480
    scene.render.film_transparent = False
    world = bpy.data.worlds.new("w")
    world.color = (0.75, 0.88, 0.95)
    scene.world = world
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    scene.collection.objects.link(cam)
    scene.camera = cam
    cam.data.lens = 50
    name = os.path.splitext(os.path.basename(path))[0]
    for view, (yaw, pitch) in VIEWS.items():
        y, p = math.radians(yaw), math.radians(pitch)
        # The model's front looks down Blender's -y.
        direction = Vector((math.sin(y) * math.cos(p), -math.cos(y) * math.cos(p), math.sin(p)))
        if view == "above":
            direction = Vector((0.0, -math.cos(p), math.sin(p)))
        cam.location = centre + direction * size * 1.9
        cam.rotation_euler = (centre - cam.location).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = os.path.join(out_dir, f"{name}-{view}.png")
        bpy.ops.render.render(write_still=True)
