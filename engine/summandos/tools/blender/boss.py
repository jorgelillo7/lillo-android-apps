"""Builds assets/bosses/Dragon.glb: the dragon boss, from Quaternius' Animated Monster Pack (CC0),
fetched from the author's upload on OpenGameArt and checked by SHA-256.

The pack paints the dragon with flat material colours; the game repaints models through their
texture's light and shade (LilloMaterials.team), so each material becomes a grey swatch of a small
atlas, lighter for the belly and darker for wings and claws. The eyes, rigged to their own bone in
the pack, are bound to the head. Normals are smoothed so the cartoon outline never cracks, the
dragon is turned and scaled to face and stand like a KayKit character and only the clips the game plays are kept,
under the names it asks for: flying as Walking_B and Idle_Combat, the rearing bite as
2H_Melee_Attack_Chop. Its eyes glow amber.

Usage (repo root):
    /Applications/Blender.app/Contents/MacOS/Blender -b -P engine/summandos/tools/blender/boss.py
    ... -- --sheet <png>   also renders a contact sheet of the clips, front and side
"""

import hashlib
import math
import os
import sys
import tempfile
import urllib.request
import zipfile

import bpy

GAME = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(GAME, "assets", "bosses", "Dragon.glb")
SOURCE = "https://opengameart.org/sites/default/files/Animated%20Monster%20Pack%20by%20%40Quaternius.zip"
SOURCE_SHA256 = "acab2bddc5939f9b1b92c930507d73e0fd80037a39631cf2049bb6cfcaec1acd"
MEMBER = "Animated Monster Pack by @Quaternius/FBX/Dragon.fbx"
# Native height of a KayKit character (SummandosModels.NATIVE_HEIGHT), in metres.
HEIGHT = 2.4
# Pack clip -> the names the game plays it under.
CLIPS = {
    "Dragon_Flying": ["Walking_B", "Idle_Combat"],
    # The pack's first attack spins the dragon sideways, which reads as a glitch from the chase
    # camera; the second rears up and bites forward, facing the squad.
    "Dragon_Attack2": ["2H_Melee_Attack_Chop"],
}
# Pack material -> its swatch: a grey (the game keeps the light and shade, not the hue) or, for
# the eyes, a glowing amber the game's repaint leaves as it is (SummandosModels.SKINNED keeps such
# warm tones, like the crossbowmen's faces).
SWATCHES = {
    "Main": 0.62,
    "Belly": 0.92,
    "Wings": 0.34,
    "Claws": 0.16,
    "Eyes": (1.0, 0.82, 0.2),
}
SWATCH_PIXELS = 16


def fetch() -> str:
    """The pack's Dragon.fbx, downloaded into a temporary folder and checked."""
    folder = tempfile.mkdtemp(prefix="summandos-boss-")
    archive = os.path.join(folder, "pack.zip")
    request = urllib.request.Request(SOURCE, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(request) as response, open(archive, "wb") as out:
        out.write(response.read())
    with open(archive, "rb") as data:
        got = hashlib.sha256(data.read()).hexdigest()
    if got != SOURCE_SHA256:
        sys.exit(f"checksum mismatch for the pack: expected {SOURCE_SHA256}, got {got}")
    with zipfile.ZipFile(archive) as pack:
        return pack.extract(MEMBER, folder)


def atlas(names: list) -> tuple:
    """An image with one grey swatch per material name, and each name's swatch centre in UV."""
    width = SWATCH_PIXELS * len(names)
    image = bpy.data.images.new("dragon_atlas", width, SWATCH_PIXELS)
    pixels = []
    for _row in range(SWATCH_PIXELS):
        for name in names:
            colour = SWATCHES.get(name, 0.5)
            rgb = list(colour) if isinstance(colour, tuple) else [colour] * 3
            pixels += (rgb + [1.0]) * SWATCH_PIXELS
    image.pixels = pixels
    image.pack()
    centres = {name: ((i + 0.5) / len(names), 0.5) for i, name in enumerate(names)}
    return image, centres


def build() -> bpy.types.Object:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=fetch())
    rig = bpy.data.objects["DragonArmature"]
    body = bpy.data.objects["Dragon"]
    eyes = bpy.data.objects["Eyes"]

    # The eyes follow the head.
    matrix = eyes.matrix_world.copy()
    eyes.parent = None
    eyes.matrix_world = matrix
    eyes.modifiers.clear()
    eyes.vertex_groups["Bone"].name = "Head"
    bpy.data.objects.remove(bpy.data.objects["EyeArmature"])
    bpy.context.view_layer.objects.active = body
    for obj in bpy.context.view_layer.objects:
        obj.select_set(obj in (body, eyes))
    bpy.ops.object.join()

    # One material on a grey atlas, each face on its old material's swatch.
    names = [slot.material.name.split(".")[0] for slot in body.material_slots]
    image, centres = atlas(sorted(set(names)))
    uv = body.data.uv_layers.active or body.data.uv_layers.new()
    for poly in body.data.polygons:
        centre = centres[names[poly.material_index]]
        for loop in poly.loop_indices:
            uv.data[loop].uv = centre
        poly.material_index = 0
        poly.use_smooth = True
    material = bpy.data.materials.new("dragon")
    material.use_nodes = True
    shader = material.node_tree.nodes["Principled BSDF"]
    texture = material.node_tree.nodes.new("ShaderNodeTexImage")
    texture.image = image
    texture.interpolation = "Closest"
    material.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
    body.data.materials.clear()
    body.data.materials.append(material)
    body.name = "Dragon"

    # Only the clips the game plays, under its names.
    keep = []
    for action in list(bpy.data.actions):
        clip = action.name.split("|")[-1]
        if clip not in CLIPS:
            bpy.data.actions.remove(action)
            continue
        for i, name in enumerate(CLIPS[clip]):
            copy = action if i == 0 else action.copy()
            copy.name = name
            copy.use_fake_user = True
            keep.append(copy)
    rig.animation_data.action = None

    # The flying pose, wings and all, as tall as a KayKit character.
    rig.animation_data.action = bpy.data.actions["Walking_B"]
    bpy.context.scene.frame_set(1)
    bpy.context.view_layer.update()
    corners = [body.matrix_world @ v.co for v in body.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.vertices]
    low = min(c.z for c in corners)
    high = max(c.z for c in corners)
    rig.scale = [HEIGHT / (high - low)] * 3
    # The pack's dragon looks the other way from a KayKit character.
    rig.rotation_euler.z = math.pi
    rig.animation_data.action = None
    for action in keep:
        track = rig.animation_data.nla_tracks.new()
        track.name = action.name
        track.strips.new(action.name, 1, action)
    return rig


def export(rig: bpy.types.Object) -> None:
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    for obj in bpy.context.view_layer.objects:
        obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True,
                              export_animation_mode="NLA_TRACKS", export_force_sampling=True,
                              export_apply=False, export_yup=True)
    print(f"wrote {OUT} ({os.path.getsize(OUT)} bytes)")


def sheet(path: str, rig: bpy.types.Object) -> None:
    """Six frames of each clip, front and side, on a floor grid, in Workbench."""
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    scene.display.shading.show_object_outline = True
    scene.render.resolution_x = 320
    scene.render.resolution_y = 320
    bpy.ops.mesh.primitive_grid_add(x_subdivisions=12, y_subdivisions=12, size=6)
    grid = bpy.context.active_object
    grid.display_type = "WIRE"
    camera_data = bpy.data.cameras.new("sheet")
    camera_data.type = "ORTHO"
    camera_data.ortho_scale = 6.5
    camera = bpy.data.objects.new("sheet", camera_data)
    scene.collection.objects.link(camera)
    scene.camera = camera
    frames = []
    for track in rig.animation_data.nla_tracks:
        track.mute = True
    for clip in ("Walking_B", "2H_Melee_Attack_Chop"):
        action = bpy.data.actions[clip]
        rig.animation_data.action = action
        start, end = action.frame_range
        # The pack's clips key the armature object itself, so a playing clip faces -Y in Blender
        # whatever the export's turn.
        for view, rotation, location in (("front", (math.pi / 2, 0, 0), (0, -10, 1.4)),
                                          ("side", (math.pi / 2, 0, math.pi / 2), (10, 0, 1.4))):
            camera.rotation_euler = rotation
            camera.location = location
            for i in range(6):
                scene.frame_set(int(start + (end - start) * i / 6))
                out = os.path.join(tempfile.gettempdir(), f"dragon_{clip}_{view}_{i}.png")
                scene.render.filepath = out
                bpy.ops.render.render(write_still=True)
                frames.append(out)
    rows = len(frames) // 6
    width = 320 * 6
    canvas = bpy.data.images.new("sheet", width, 320 * rows)
    pixels = [0.0] * (width * 320 * rows * 4)
    for n, frame in enumerate(frames):
        image = bpy.data.images.load(frame)
        src = list(image.pixels)
        col, row = n % 6, rows - 1 - n // 6
        for y in range(320):
            start = ((row * 320 + y) * width + col * 320) * 4
            pixels[start:start + 320 * 4] = src[y * 320 * 4:(y + 1) * 320 * 4]
    canvas.pixels = pixels
    canvas.filepath_raw = path
    canvas.file_format = "PNG"
    canvas.save()
    print(f"wrote {path}")


rig = build()
export(rig)
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if "--sheet" in args:
    sheet(args[args.index("--sheet") + 1], rig)
