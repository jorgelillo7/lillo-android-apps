"""Renders a contact sheet of a prop glb: three-quarter, front and top, on a floor grid.

    /Applications/Blender.app/Contents/MacOS/Blender -b -P prop_sheet.py -- <prop.glb> <out.png> [--cell 420] [--engine eevee|workbench]

Reads the exported file itself, so the sheet shows what the game gets. A 1 m grid lies on the floor.
"""

import math
import os
import sys

import bpy
import numpy as np
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import props_lib as P  # noqa: E402


def args():
    a = sys.argv[sys.argv.index("--") + 1:]
    opts = {"cell": 420, "engine": "eevee"}
    rest = []
    i = 0
    while i < len(a):
        if a[i] == "--cell":
            opts["cell"], i = int(a[i + 1]), i + 2
        elif a[i] == "--engine":
            opts["engine"], i = a[i + 1], i + 2
        else:
            rest.append(a[i])
            i += 1
    return rest[0], rest[1], opts


def setup_render(cell_w, cell_h, engine, background="night"):
    scene = bpy.context.scene
    scene.render.resolution_x = cell_w
    scene.render.resolution_y = cell_h
    scene.view_settings.view_transform = "Standard"
    world = bpy.data.worlds.new("w")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = (*[c ** 2.2 for c in P.rgb(background)], 1)
    bg.inputs["Strength"].default_value = 1.0
    if engine == "workbench":
        scene.render.engine = "BLENDER_WORKBENCH"
        sh = scene.display.shading
        sh.light = "STUDIO"
        sh.color_type = "TEXTURE"
        sh.show_shadows = True
        sh.show_cavity = True
        sh.show_object_outline = True
        sh.background_type = "WORLD"
    else:
        scene.render.engine = "BLENDER_EEVEE"
        scene.eevee.taa_render_samples = 16
        try:
            scene.eevee.use_shadows = True
        except AttributeError:
            pass
    return scene


def add_lights(strength=3.2, ambient=0.9):
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy = strength
    sun.data.angle = math.radians(8)
    sun.rotation_euler = (math.radians(50), 0, math.radians(30))
    bpy.context.scene.collection.objects.link(sun)
    fill = bpy.data.objects.new("fill", bpy.data.lights.new("fill", "SUN"))
    fill.data.energy = 0.9
    fill.rotation_euler = (math.radians(70), 0, math.radians(200))
    bpy.context.scene.collection.objects.link(fill)
    bpy.context.scene.world.node_tree.nodes["Background"].inputs["Strength"].default_value = ambient


def floor(size, colour="stand_dark"):
    bpy.ops.mesh.primitive_plane_add(size=size, location=(0, 0, -0.003))
    plane = bpy.context.object
    mat = bpy.data.materials.new("floor")
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*[c ** 2.2 for c in P.rgb(colour)], 1)
    plane.data.materials.append(mat)
    n = int(size)
    bpy.ops.mesh.primitive_grid_add(x_subdivisions=n, y_subdivisions=n, size=size, location=(0, 0, -0.001))
    grid = bpy.context.object
    mod = grid.modifiers.new("w", "WIREFRAME")
    mod.thickness = 0.012
    gm = bpy.data.materials.new("grid")
    gm.use_nodes = True
    gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.08, 0.07, 0.12, 1)
    grid.data.materials.append(gm)


def camera(name, location, target, ortho=None, lens=50):
    cam = bpy.data.objects.new(name, bpy.data.cameras.new(name))
    bpy.context.scene.collection.objects.link(cam)
    cam.location = location
    direction = Vector(target) - Vector(location)
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    if ortho:
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = ortho
    else:
        cam.data.lens = lens
    cam.data.clip_end = 500
    return cam


def render_to_array(path, w, h):
    scene = bpy.context.scene
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    img = bpy.data.images.load(path)
    px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    bpy.data.images.remove(img)
    os.remove(path)
    return px


def save_array(px, path):
    h, w = px.shape[:2]
    img = bpy.data.images.new(os.path.basename(path), w, h, alpha=True)
    img.pixels = px.ravel()
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()


def main():
    glb, out, opts = args()
    P.reset()
    bpy.ops.import_scene.gltf(filepath=glb)
    meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    lo = Vector([min((o.matrix_world @ Vector(c))[i] for o in meshes for c in o.bound_box) for i in range(3)])
    hi = Vector([max((o.matrix_world @ Vector(c))[i] for o in meshes for c in o.bound_box) for i in range(3)])
    centre = (lo + hi) / 2
    extent = max((hi - lo).length, 0.3)
    cell = opts["cell"]
    setup_render(cell, cell, opts["engine"])
    add_lights()
    floor(max(4, math.ceil(extent * 2.2)))
    d = extent * 3
    views = [
        camera("three_quarter", centre + Vector((0.62, -0.78, 0.55)).normalized() * d, centre, ortho=extent * 1.08),
        camera("front", centre + Vector((0, -d, 0)), centre, ortho=extent * 1.0),
        camera("top", centre + Vector((0, -0.001, d)), centre, ortho=extent * 1.0),
    ]
    cells = []
    for cam in views:
        bpy.context.scene.camera = cam
        cells.append(render_to_array(os.path.join(os.path.dirname(out), f"_cell_{cam.name}.png"), cell, cell))
    save_array(np.concatenate(cells, axis=1), out)
    print("SHEET", out)


if __name__ == "__main__":
    main()
