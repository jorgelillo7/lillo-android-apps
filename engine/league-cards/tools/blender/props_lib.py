"""Shared pieces for the stadium props: palette texture, primitives, painting, join and glb export.

Blender's axes while modelling: Z up, the prop's front looks down -Y. The glTF exporter turns that
into Y up with the front down +Z, which is what the game expects.

Colour comes from one small palette texture (8 x 8 swatches of 32 px, each a light vertical
gradient): every face's UVs sit inside its colour's swatch, placed by height, so a whole prop is
one material and one draw call, plus a few named materials the game drives on its own.
"""

import math
import os

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

CELL = 32
GRID = 8
TEXTURE_SIZE = CELL * GRID

# sRGB hex. The game's palette (game/palette.gd) plus the tones the props need around it.
COLOURS = {
    "night": "2b2340",
    "stand": "3b3658",
    "stand_light": "4d4772",
    "stand_dark": "2f2a49",
    "seats": "272244",
    "seats_top": "3a3366",
    "gold": "ffc83d",
    "gold_dark": "c98f22",
    "gold_light": "ffe28a",
    "ink": "1b1630",
    "royal": "6b3fa0",
    "royal_light": "8d63c6",
    "royal_dark": "4b2a75",
    "cream": "f4f1ea",
    "white": "ffffff",
    "pitch": "2f7d3c",
    "pitch_light": "38893f",
    "net": "d6d8e2",
    "steel": "5a5578",
    "steel_dark": "3a3550",
    "lamp": "fff4c8",
    "tear": "53bdeb",
    "tear_light": "d4f3ff",
    "tear_dark": "2f86c4",
    "ball_black": "1e1b26",
    "glass": "a8dcf5",
    "screen": "16112a",
    "red": "d9443b",
}
NAMES = list(COLOURS)
# A swatch is darker at its foot and lighter at its top; FLAT is the height where it is the colour itself.
GRADIENT_LOW = 0.80
GRADIENT_HIGH = 1.10
FLAT = (1.0 - GRADIENT_LOW) / (GRADIENT_HIGH - GRADIENT_LOW)
MARGIN = 4 / CELL


def rgb(name):
    h = COLOURS[name]
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def palette_image():
    """The palette texture, built once per file and packed into it."""
    img = bpy.data.images.get("palette")
    if img:
        return img
    px = np.zeros((TEXTURE_SIZE, TEXTURE_SIZE, 4), dtype=np.float32)
    px[..., 3] = 1.0
    ramp = GRADIENT_LOW + (GRADIENT_HIGH - GRADIENT_LOW) * (np.arange(CELL) + 0.5) / CELL
    for k, name in enumerate(NAMES):
        col, row = k % GRID, k // GRID
        base = np.array(rgb(name))
        cell = np.clip(base[None, :] * ramp[:, None], 0, 1)
        px[row * CELL:(row + 1) * CELL, col * CELL:(col + 1) * CELL, :3] = cell[:, None, :]
    img = bpy.data.images.new("palette", TEXTURE_SIZE, TEXTURE_SIZE, alpha=False)
    img.pixels = px.ravel()
    img.file_format = "PNG"
    img.pack()
    return img


def _principled(name):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    return mat, bsdf


def material(name, metallic=0.0, roughness=0.75, emission=0.0, double_sided=False):
    """A material reading the palette texture; `emission` > 0 also lights it with the texture."""
    mat = bpy.data.materials.get(name)
    if mat:
        return mat
    mat, bsdf = _principled(name)
    tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = palette_image()
    tex.interpolation = "Linear"
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emission:
        mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = emission
    mat.use_backface_culling = not double_sided
    return mat


def glass_material(name="glass", colour="glass", alpha=0.35):
    """See-through, exported with alphaMode BLEND and both sides drawn."""
    mat = bpy.data.materials.get(name)
    if mat:
        return mat
    mat, bsdf = _principled(name)
    bsdf.inputs["Base Color"].default_value = (*[c ** 2.2 for c in rgb(colour)], 1)
    bsdf.inputs["Alpha"].default_value = alpha
    bsdf.inputs["Roughness"].default_value = 0.1
    mat.surface_render_method = "BLENDED"
    mat.use_backface_culling = False
    return mat


def image_material(name, img, emission=1.0):
    """A material showing `img` across UVs 0..1, lit by it too."""
    mat, bsdf = _principled(name)
    tex = mat.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = img
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
    bsdf.inputs["Emission Strength"].default_value = emission
    bsdf.inputs["Roughness"].default_value = 0.4
    return mat


# Primitives: each returns a fresh bmesh in final position.

def box(size, centre=(0, 0, 0), bevel=0.0, segments=1):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    sx, sy, sz = size
    for v in bm.verts:
        v.co = Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz)) + Vector(centre)
    if bevel:
        bevel_edges(bm, bm.edges[:], bevel, segments)
    return bm


def bevel_edges(bm, edges, offset, segments=1):
    bmesh.ops.bevel(bm, geom=list(edges) + list({v for e in edges for v in e.verts}), offset=offset,
                    segments=segments, profile=0.5, affect="EDGES", clamp_overlap=True)


def prism(outline, z0, z1, bevel=0.0, segments=1):
    """An extruded polygon (outline: list of (x, y), counter-clockwise) from z0 to z1."""
    bm = bmesh.new()
    verts = [bm.verts.new((x, y, z0)) for x, y in outline]
    face = bm.faces.new(verts)
    face.normal_update()
    if face.normal.z > 0:
        face.normal_flip()
    ext = bmesh.ops.extrude_face_region(bm, geom=[face])
    for v in ext["geom"]:
        if isinstance(v, bmesh.types.BMVert):
            v.co.z = z1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    if bevel:
        bevel_edges(bm, bm.edges[:], bevel, segments)
    return bm


def cylinder(radius, z0, z1, segments=12, centre=(0, 0), radius_top=None, bevel=0.0, bevel_segments=1):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=segments, radius1=radius,
                          radius2=radius if radius_top is None else radius_top, depth=z1 - z0)
    for v in bm.verts:
        v.co += Vector((centre[0], centre[1], (z0 + z1) / 2))
    if bevel:
        ring_edges = [e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-6
                      and len(e.link_faces) == 2 and any(len(f.verts) > 4 for f in e.link_faces)]
        bevel_edges(bm, ring_edges, bevel, bevel_segments)
    return bm


def lathe(profile, segments=24, axis_centre=(0, 0)):
    """Spins a (radius, z) profile round the Z axis; a radius of 0 closes the end. Faces look to the
    right of the profile's direction: walked bottom to top on the outside, they face out."""
    bm = bmesh.new()
    rings = []
    for r, z in profile:
        if r < 1e-6:
            rings.append([bm.verts.new((axis_centre[0], axis_centre[1], z))])
        else:
            rings.append([bm.verts.new((axis_centre[0] + r * math.cos(2 * math.pi * i / segments),
                                        axis_centre[1] + r * math.sin(2 * math.pi * i / segments), z))
                          for i in range(segments)])
    for a, b in zip(rings, rings[1:]):
        for i in range(segments):
            j = (i + 1) % segments
            if len(a) == 1 and len(b) == 1:
                continue
            if len(a) == 1:
                bm.faces.new((a[0], b[j], b[i]))
            elif len(b) == 1:
                bm.faces.new((a[i], a[j], b[0]))
            else:
                bm.faces.new((a[i], a[j], b[j], b[i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-6)
    return bm


def tube(points, radius, sides=8, closed=False, cap=True):
    """A round tube along a polyline; `radius` is a number or one per point."""
    pts = [Vector(p) for p in points]
    radii = radius if isinstance(radius, (list, tuple)) else [radius] * len(pts)
    n = len(pts)
    tangents = []
    for i in range(n):
        if closed:
            t = pts[(i + 1) % n] - pts[i - 1]
        else:
            t = pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]
        tangents.append(t.normalized())
    ref = Vector((0, 0, 1)) if abs(tangents[0].z) < 0.9 else Vector((1, 0, 0))
    normal = tangents[0].cross(ref).normalized()
    bm = bmesh.new()
    rings = []
    for i in range(n):
        t = tangents[i]
        normal = (normal - t * normal.dot(t)).normalized()
        binormal = t.cross(normal)
        rings.append([bm.verts.new(pts[i] + radii[i] * (math.cos(a) * normal + math.sin(a) * binormal))
                      for a in (2 * math.pi * k / sides for k in range(sides))])
    pairs = list(zip(rings, rings[1:])) + ([(rings[-1], rings[0])] if closed else [])
    for a, b in pairs:
        for k in range(sides):
            m = (k + 1) % sides
            bm.faces.new((a[k], a[m], b[m], b[k]))
    if cap and not closed:
        bm.faces.new(rings[0][::-1])
        bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return bm


def transform(bm, matrix):
    """Moves `bm` by `matrix`; a mirroring matrix turns the faces round so they still face out."""
    bmesh.ops.transform(bm, matrix=matrix, verts=bm.verts[:])
    if matrix.to_3x3().determinant() < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    return bm


def rot_z(deg):
    return Matrix.Rotation(math.radians(deg), 4, "Z")


def rot_x(deg):
    return Matrix.Rotation(math.radians(deg), 4, "X")


def merge(*bms):
    """One bmesh holding all of `bms` (which are freed)."""
    out = bmesh.new()
    me = bpy.data.meshes.new("_merge")
    for bm in bms:
        bm.to_mesh(me)
        out.from_mesh(me)
        bm.free()
    bpy.data.meshes.remove(me)
    return out


class Prop:
    """Collects painted parts, then joins, triangulates and exports them as one glb mesh."""

    def __init__(self, name):
        reset()
        self.name = name
        self.parts = []

    def add(self, bm, colour, mat="body", grad=None, smooth=False):
        """Adds `bm` in `colour`. `grad` (z_low, z_high) spreads the swatch's gradient over that
        height range; without it the part is the flat colour. `mat` is a material or its name."""
        me = bpy.data.meshes.new(f"{self.name}_{len(self.parts)}")
        bm.normal_update()
        bm.to_mesh(me)
        bm.free()
        obj = bpy.data.objects.new(me.name, me)
        bpy.context.scene.collection.objects.link(obj)
        if isinstance(mat, str):
            mat = material(mat)
        me.materials.append(mat)
        uv = me.uv_layers.new(name="UVMap")
        k = NAMES.index(colour)
        col, row = k % GRID, k // GRID
        u = (col + 0.5) / GRID
        for loop in me.loops:
            z = me.vertices[loop.vertex_index].co.z
            if grad:
                t = min(1.0, max(0.0, (z - grad[0]) / max(1e-6, grad[1] - grad[0])))
            else:
                t = FLAT
            v = (row + MARGIN + t * (1 - 2 * MARGIN)) / GRID
            uv.data[loop.index].uv = (u, v)
        for p in me.polygons:
            p.use_smooth = smooth
        self.parts.append(obj)
        return obj

    def add_uv(self, bm, mat, uv_fn):
        """Adds `bm` with UVs from `uv_fn(co) -> (u, v)` (a screen face, a picture)."""
        me = bpy.data.meshes.new(f"{self.name}_{len(self.parts)}")
        bm.normal_update()
        bm.to_mesh(me)
        bm.free()
        obj = bpy.data.objects.new(me.name, me)
        bpy.context.scene.collection.objects.link(obj)
        me.materials.append(mat)
        uv = me.uv_layers.new(name="UVMap")
        for loop in me.loops:
            uv.data[loop.index].uv = uv_fn(me.vertices[loop.vertex_index].co)
        for p in me.polygons:
            p.use_smooth = False
        self.parts.append(obj)
        return obj

    def finish(self, out_path, max_tris, smooth_angle=35.0):
        """Joins the parts, triangulates, exports a glb and returns its stats."""
        for o in bpy.context.scene.objects:
            o.select_set(o in self.parts)
        bpy.context.view_layer.objects.active = self.parts[0]
        bpy.ops.object.join()
        obj = bpy.context.view_layer.objects.active
        obj.name = self.name
        obj.data.name = self.name
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-5)
        bmesh.ops.triangulate(bm, faces=bm.faces[:], quad_method="BEAUTY", ngon_method="BEAUTY")
        bm.to_mesh(obj.data)
        bm.free()
        smooth_faces = [p.use_smooth for p in obj.data.polygons]
        obj.data.set_sharp_from_angle(angle=math.radians(smooth_angle))
        for p, s in zip(obj.data.polygons, smooth_faces):
            p.use_smooth = s
        tris = len(obj.data.polygons)
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        bpy.ops.export_scene.gltf(
            filepath=out_path, export_format="GLB", use_selection=True, export_yup=True,
            export_apply=True, export_texcoords=True, export_normals=True, export_materials="EXPORT",
            export_vertex_color="NONE", export_cameras=False, export_lights=False,
            export_animations=False, export_image_format="AUTO")
        lo = [min(v.co[i] for v in obj.data.vertices) for i in range(3)]
        hi = [max(v.co[i] for v in obj.data.vertices) for i in range(3)]
        stats = {
            "name": self.name, "tris": tris, "bytes": os.path.getsize(out_path),
            "materials": [m.name for m in obj.data.materials],
            # Reported in glTF axes: x, y up, z towards the front.
            "size_m": (round(hi[0] - lo[0], 3), round(hi[2] - lo[2], 3), round(hi[1] - lo[1], 3)),
            "min_xyz": (round(lo[0], 3), round(lo[2], 3), round(-hi[1], 3)),
            "max_xyz": (round(hi[0], 3), round(hi[2], 3), round(-lo[1], 3)),
        }
        print("PROP", stats)
        if tris > max_tris:
            raise SystemExit(f"{self.name}: {tris} triangles, over the budget of {max_tris}")
        return stats
