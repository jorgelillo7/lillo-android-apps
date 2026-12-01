"""Builds assets/props/props.glb: the scenery along Summandos' bridge (trees, rocks, flags, a tent,
water plants, hills), picked from KayKit's Medieval Hexagon Pack (Kay Lousberg, CC0), fetched from
its official repository at a pinned commit and checked by SHA-256.

Each prop becomes one top-level object named after it, its parts joined, standing on its base at
the origin, all sharing the pack's one 15 KB colour atlas, so the game can draw each kind as one
MultiMesh.

Usage (repo root):
    /Applications/Blender.app/Contents/MacOS/Blender -b -P engine/summandos/tools/blender/props.py
    ... -- --pins      prints the checksums of the sources instead (when the list changes)
"""

import hashlib
import os
import sys
import tempfile
import urllib.request

import bpy

GAME = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(GAME, "assets", "props", "props.glb")
COMMIT = "84fa4e91af6a88989be7c99e0891cede11f2ca38"
BASE = ("https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-Medieval-Hexagon-Pack-1.0/"
        f"{COMMIT}/addons/kaykit_medieval_hexagon_pack/Assets/gltf/decoration/")
# prop -> folder in the pack.
PROPS = {
    "tree_single_A": "nature",
    "tree_single_B": "nature",
    "trees_A_medium": "nature",
    "trees_B_small": "nature",
    "rock_single_A": "nature",
    "rock_single_C": "nature",
    "rock_single_E": "nature",
    "waterlily_A": "nature",
    "waterplant_B": "nature",
    "hills_A_trees": "nature",
    "flag_red": "props",
    "flag_yellow": "props",
    "tent": "props",
    "barrel": "props",
}
ATLAS = "nature/hexagons_medieval.png"
# file -> SHA-256 of the pinned source.
PINS = {
    "hexagons_medieval.png": "5301a06866ba3be68dcc14cc429bd6d0f69004b72884283715d7e233f2e9782e",
    "tree_single_A.gltf": "ac913af6eaed6f15d26a2b75a877aa8dd10de90f26298f3f953abad86a4b4606",
    "tree_single_A.bin": "437deac68f35338bb309b01e4d346dd4be37557d7a2f033d04765f63e1b88825",
    "tree_single_B.gltf": "1c038591301947c485937e9fdbab182c813ef32df48c02fad3daeb2f1f0421e0",
    "tree_single_B.bin": "c6a7423ce62f61216f7d8c77e1bd1d8665cbbee59718e59e0e42485f9acfca36",
    "trees_A_medium.gltf": "c330d7c775c50b7ccbc6ce7799e699fbdbbeb14a390315e85419dc0dfe5178a6",
    "trees_A_medium.bin": "3cc6f0f007aa2dc0042583741f35d9b0b8e65496e7289b9e312626c3936ff8b2",
    "trees_B_small.gltf": "f9a491097a116f98a11022b1b1adb563946ba28751f9184d689a8019ef4d7e41",
    "trees_B_small.bin": "82879711b21f0135129abdfe8f1d89d93f88cec35b2f7d63922d871fea46fdd7",
    "rock_single_A.gltf": "ddf307987fb18aa8e7594bb399de3943e497b50bc01aae0e7292a38418944915",
    "rock_single_A.bin": "0f038d45b8df2c9efa034e5d3c3635a475a2683e2e741aa9a0cd197c5689e2ce",
    "rock_single_C.gltf": "4cbf4a67fa176d2374b4863348fddf7879b892e612dd455ad14173f17172d45b",
    "rock_single_C.bin": "7d63c76a9f576bda17a63c77d8f7c9f617e11ed57e3459d9c8d5da7ebdf0b8f1",
    "rock_single_E.gltf": "09e77f8cca93237863a1c6bac262bb473eb2706c0781035b01b031d1207e6d29",
    "rock_single_E.bin": "0fa8bf98327c31018642bebc06fbaba3476564c76d8c3a036c49ff58dea0a57b",
    "waterlily_A.gltf": "037a145b2e75f8dc35b0712456469dd99697046b112194843deac454589474b8",
    "waterlily_A.bin": "d5566117df906426f5ccb1f1385b31e931334eb141e8c4b6d1901181423f3b5a",
    "waterplant_B.gltf": "4f1722158c7afae8629fcb8da2efe1c574ca9002b9bc3d76356dd07262acad4d",
    "waterplant_B.bin": "a7f83aa66a4105d079d2e2b8e0d32a99a1a0dc6195f4846c45e3b855530ec85f",
    "hills_A_trees.gltf": "6e7e71bd37856c442dc7cf562a1cc1e9eb172050dc002d2d65c3fb5b90ae1d28",
    "hills_A_trees.bin": "8554d4e0c5e9d049cfc82602bac8db69e3050b7eb6a020039dc7fe6d84ddd272",
    "flag_red.gltf": "c1f76b1ca3d47a30a868500ecbe2844e89b75b4bebc7283f41bd37561aa58c1f",
    "flag_red.bin": "04aea453efb0632960b2395a356fd0ee2fd4c24e16fe726be956b1ee182cf4b5",
    "flag_yellow.gltf": "0e68155151ea610a3a4f37c30127b1275e51c66c2c7afc48803196730b10119a",
    "flag_yellow.bin": "f64d1627cd1222f79c02d0e999528aee9030e4d898b9ea7f633ffd8a12f23cea",
    "tent.gltf": "d8920394ddec09d8afa0cfaa2dad1c75b55fd21819fbd7c31392b3b8dce5dca0",
    "tent.bin": "fce10cd8e153d14b53a4f0fd902124c214ea29fac370707bb3a604ce2a718fc2",
    "barrel.gltf": "24673663eb53ffab6c8db612654856f051c4877bfc02ea25fee89cd95ee4d100",
    "barrel.bin": "ff1b034f1ac95b063a2baa3d72a0ad0b33f25337f776e7a25fbc811d9c77dee8",
}


def fetch(path: str, cache: str, check: bool) -> str:
    """Downloads `path` from the pack into `cache` and checks it against PINS."""
    target = os.path.join(cache, os.path.basename(path))
    if not os.path.exists(target):
        urllib.request.urlretrieve(BASE + path, target)
    digest = hashlib.sha256(open(target, "rb").read()).hexdigest()
    if check and PINS.get(os.path.basename(path)) != digest:
        raise SystemExit(f"checksum mismatch for {path}: {digest}")
    return digest


def main() -> None:
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    pins_only = "--pins" in args
    cache = os.path.join(tempfile.gettempdir(), "summandos-kaykit-hexagon-" + COMMIT[:8])
    os.makedirs(cache, exist_ok=True)
    files = [ATLAS] + [f"{folder}/{name}.{ext}" for name, folder in PROPS.items() for ext in ("gltf", "bin")]
    digests = {os.path.basename(path): fetch(path, cache, not pins_only) for path in files}
    if pins_only:
        for name, digest in digests.items():
            print(f'    "{name}": "{digest}",')
        return

    bpy.ops.wm.read_factory_settings(use_empty=True)
    for name in PROPS:
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=os.path.join(cache, f"{name}.gltf"))
        meshes = [o for o in bpy.data.objects if o not in before and o.type == "MESH"]
        bpy.ops.object.select_all(action="DESELECT")
        for o in meshes:
            o.select_set(True)
        bpy.context.view_layer.objects.active = meshes[0]
        if len(meshes) > 1:
            bpy.ops.object.join()
        prop = bpy.context.view_layer.objects.active
        bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        prop.name = name
        prop.data.name = name
        for o in [o for o in bpy.data.objects if o not in before and o != prop]:
            bpy.data.objects.remove(o)
        # Stand it on its base, centred on the origin.
        xs = [v.co.x for v in prop.data.vertices]
        ys = [v.co.y for v in prop.data.vertices]
        zs = [v.co.z for v in prop.data.vertices]
        shift = ((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, min(zs))
        for v in prop.data.vertices:
            v.co.x -= shift[0]
            v.co.y -= shift[1]
            v.co.z -= shift[2]
        prop.location = (0, 0, 0)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_animations=False,
                              export_cameras=False, export_lights=False, export_apply=True)
    for o in bpy.data.objects:
        print(f"{o.name}: {len(o.data.polygons)} faces")
    print(f"wrote {OUT} ({os.path.getsize(OUT)} bytes)")


main()
