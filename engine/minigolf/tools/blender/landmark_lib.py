"""Shared pieces for Putt Dash's scripted models: low-poly primitives in the game's axes, palette
roles, a soft shade per corner, and glb export.

Geometry is written in the game's axes (Y up, the model's front towards +Z, its foot at y = 0) and
turned into Blender's (Z up, front towards -Y) on the way out; the glTF exporter turns it back.

Colour is never baked in. Every face carries a palette role, written as its material's name
(`white`, `stripe`, `roof`...: a key of a look in `game/palette.gd`, `stripe` for the course's
colour, `steel` for a mix the game makes), and in its corners' colour (COLOR_0) a shade factor
halved in red (0.5 is the role's colour, below darker, above lighter) and its smoothing region in
green and blue (low and high byte): the game smooths normals only within a region. The game resolves both per look and per
course (`view/landmark_kit.gd`). The materials' own colours are the day look, for previews.
"""

import math
import os
import re

import bmesh
import bpy
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.normpath(os.path.join(HERE, "..", ".."))

# Roles the game derives rather than reads, with their preview colour.
DERIVED = {"stripe": None, "steel": None}

# Game axes to Blender's: x stays, y up becomes z, z towards the front becomes -y.
TO_BLENDER = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))


def _hex(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def day_palette():
    """The day look's colours from game/palette.gd, by name, plus `stripe` (Meadow) and `steel`."""
    text = open(os.path.join(GAME, "game", "palette.gd"), encoding="utf-8").read()
    block = text[text.index('"day": {'):text.index('"dusk": {')]
    out = {k: _hex(v) for k, v in re.findall(r'"(\w+)": Color\("(#[0-9A-Fa-f]{6})"\)', block)}
    stripes = re.search(r"const STRIPES := \[Color\(\"(#[0-9A-Fa-f]{6})\"\)", text)
    out["stripe"] = _hex(stripes.group(1))
    white, ink = out["white"], out["ink"]
    out["steel"] = tuple(w + (i - w) * 0.22 for w, i in zip(white, ink))
    return out


PALETTE = None


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    global PALETTE
    PALETTE = day_palette()


def material(role):
    m = bpy.data.materials.get(role)
    if m:
        return m
    if role not in PALETTE:
        raise KeyError(f"unknown palette role {role}")
    m = bpy.data.materials.new(role)
    m.use_nodes = True
    srgb = PALETTE[role]
    lin = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in srgb]
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*lin, 1.0)
    m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.85
    m.diffuse_color = (*lin, 1.0)
    return m


def g(x, y, z):
    return Vector((x, y, z))


def rot_y(angle):
    """A turn about the game's up axis (y), counter-clockwise seen from above."""
    return Matrix.Rotation(angle, 4, "Y")


def rot_x(angle):
    return Matrix.Rotation(angle, 4, "X")


def rot_z(angle):
    return Matrix.Rotation(angle, 4, "Z")


def at(x, y, z):
    return Matrix.Translation((x, y, z))


def scale(x, y, z):
    return Matrix.Diagonal((x, y, z, 1.0))


SMOOTH_ANGLE = math.radians(35.0)


def smooth_regions(bm):
    """A region number per face: faces meeting at under SMOOTH_ANGLE share one, so the game smooths
    a round tower and keeps a box's edges hard."""
    bm.faces.ensure_lookup_table()
    bm.faces.index_update()
    region = [-1] * len(bm.faces)
    count = 0
    for start in bm.faces:
        if region[start.index] >= 0:
            continue
        region[start.index] = count
        stack = [start]
        while stack:
            f = stack.pop()
            for e in f.edges:
                if not e.is_manifold:
                    continue
                for other in e.link_faces:
                    if region[other.index] < 0 and e.calc_face_angle(math.pi) < SMOOTH_ANGLE:
                        region[other.index] = count
                        stack.append(other)
        count += 1
    if count >= 65536:
        raise ValueError("too many smoothing regions")
    return region


class Part:
    """One named piece of a model (a mesh object in the glb), built in the game's axes."""

    def __init__(self, name, pivot=(0.0, 0.0, 0.0), gradient=True):
        self.name = name
        self.pivot = Vector(pivot)
        self.gradient = gradient
        self.bm = bmesh.new()
        self.shade = self.bm.faces.layers.float.new("face_shade")
        self.uv = None
        self.roles = []

    def _role(self, role):
        if role not in self.roles:
            self.roles.append(role)
        return self.roles.index(role)

    def paint(self, faces, role, shade=1.0):
        index = self._role(role)
        for f in faces:
            f.material_index = index
            f[self.shade] = shade
        return faces

    def verts(self, points, xf):
        return [self.bm.verts.new((xf @ p.to_4d()).to_3d()) for p in points]

    def face(self, points, role, shade=1.0, xf=Matrix.Identity(4), facing=None):
        """One polygon through `points`, facing the side `facing` points to (local to `xf`), or
        counter-clockwise seen from the side it faces."""
        pts = [Vector(p) for p in points]
        if facing is not None:
            normal = (pts[1] - pts[0]).cross(pts[2] - pts[0])
            if normal.dot(Vector(facing)) < 0.0:
                pts.reverse()
        vs = self.verts(pts, xf)
        f = self.bm.faces.new(vs)
        return self.paint([f], role, shade)

    def lathe(self, profile, sides, role, xf=Matrix.Identity(4), shade=1.0, phase=0.0, roles=None,
              cap_bottom=True, cap_top=True, shades=None, side_roles=None, normals=True):
        """A solid of revolution about local y through `profile` [(radius, y), ...] from the bottom
        up; `roles`/`shades` give each band its own (one per profile step), `side_roles` cycle round
        the sides instead. Radius 0 makes a point. `normals` turns the faces outwards (closed
        solids); an open sheet keeps the winding the profile gives it."""
        rings = []
        for r, y in profile:
            if r <= 0.0:
                rings.append([Vector((0.0, y, 0.0))])
            else:
                ring = []
                for i in range(sides):
                    a = phase + math.tau * i / sides
                    ring.append(Vector((math.cos(a) * r, y, -math.sin(a) * r)))
                rings.append(ring)
        vrings = [self.verts(ring, xf) for ring in rings]
        faces = []
        for k in range(len(vrings) - 1):
            lo, hi = vrings[k], vrings[k + 1]
            band = []
            for i in range(sides):
                j = (i + 1) % sides
                if len(lo) == 1 and len(hi) == 1:
                    continue
                if len(lo) == 1:
                    band.append(self.bm.faces.new((lo[0], hi[j], hi[i])))
                elif len(hi) == 1:
                    band.append(self.bm.faces.new((lo[i], lo[j], hi[0])))
                else:
                    band.append(self.bm.faces.new((lo[i], lo[j], hi[j], hi[i])))
            self.paint(band, roles[k] if roles else role, shades[k] if shades else shade)
            if side_roles:
                for i, f in enumerate(band):
                    self.paint([f], side_roles[i % len(side_roles)], shades[k] if shades else shade)
            faces += band
        if cap_bottom and len(vrings[0]) > 1:
            f = self.bm.faces.new(list(reversed(vrings[0])))
            faces += self.paint([f], roles[0] if roles else role, shade * 0.8)
        if cap_top and len(vrings[-1]) > 1:
            f = self.bm.faces.new(vrings[-1])
            faces += self.paint([f], roles[-1] if roles else role, shade)
        if normals:
            bmesh.ops.recalc_face_normals(self.bm, faces=faces)
        return faces

    def ring(self, centre, radius, tube, sides, role, xf=None, tube_sides=6, side_roles=None, shade=1.0):
        """A torus about local y: a lifebuoy, a railing's top ring."""
        profile = [(radius + math.cos(math.tau * k / tube_sides) * tube, math.sin(math.tau * k / tube_sides) * tube)
                   for k in range(tube_sides + 1)]
        profile = [(r, y) for r, y in profile]
        m = (xf or Matrix.Identity(4)) @ at(*centre)
        return self.lathe(profile, sides, role, m, shade, cap_bottom=False, cap_top=False, side_roles=side_roles)

    def cylinder(self, x, y, z, radius, height, sides, role, top_radius=None, shade=1.0, xf=None, phase=0.0,
                 cap_top=True, cap_bottom=True):
        top = radius if top_radius is None else top_radius
        m = (xf or Matrix.Identity(4)) @ at(x, y, z)
        return self.lathe([(radius, 0.0), (top, height)], sides, role, m, shade, phase,
                          cap_top=cap_top, cap_bottom=cap_bottom)

    def box(self, centre, size, role, shade=1.0, xf=None, bevel=0.0, top_role=None, top_shade=None):
        """A box at `centre` (local to `xf`), its edges rounded by `bevel` metres."""
        hx, hy, hz = (s / 2.0 for s in size)
        m = (xf or Matrix.Identity(4)) @ at(*centre)
        corners = [Vector((sx * hx, sy * hy, sz * hz)) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
        v = self.verts(corners, m)
        # Index = 4*sx + 2*sy + sz with 0 for -1, 1 for +1.
        quads = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
        faces = [self.bm.faces.new([v[i] for i in q]) for q in quads]
        bmesh.ops.recalc_face_normals(self.bm, faces=faces)
        self.paint(faces, role, shade)
        if top_role:
            up = (m.to_3x3() @ Vector((0, 1, 0))).normalized()
            self.paint([f for f in faces if f.normal.dot(up) > 0.9], top_role,
                       shade if top_shade is None else top_shade)
        if bevel > 0.0:
            edges = list({e for f in faces for e in f.edges})
            bmesh.ops.bevel(self.bm, geom=edges + v, offset=bevel, segments=1, affect="EDGES", profile=0.5,
                            clamp_overlap=True)
        return faces

    def beam(self, a, b, thickness, role, shade=1.0, depth=None, xf=None):
        """A square beam from point `a` to point `b`."""
        a, b = Vector(a), Vector(b)
        d = b - a
        length = d.length
        up = d.normalized()
        side = up.cross(Vector((0, 0, 1)))
        if side.length < 1e-4:
            side = up.cross(Vector((1, 0, 0)))
        side.normalize()
        front = side.cross(up)
        basis = Matrix((side, up, front)).transposed().to_4x4()
        m = (xf or Matrix.Identity(4)) @ at(*((a + b) / 2.0)) @ basis
        return self.box((0, 0, 0), (thickness, length, depth or thickness), role, shade, xf=m)

    def _uv_face(self, points, uvs, role):
        if self.uv is None:
            self.uv = self.bm.loops.layers.uv.new("UVMap")
        f = self.bm.faces.new(self.verts([Vector(p) for p in points], Matrix.Identity(4)))
        for loop, (u, v) in zip(f.loops, uvs):
            # glTF's v runs down from the top: stored flipped so the game reads v as given.
            loop[self.uv].uv = (u, 1.0 - v)
        return self.paint([f], role)

    def stream(self, path, widths, role, v_per_metre=1.5):
        """Running water along `path` for the game's water shader: two ribbons crossed along it, so
        it reads from any side, u across each ribbon (foam at its edges) and v the distance along
        it (the foam bands slide down v). `widths` gives one width per point."""
        path = [Vector(p) for p in path]
        v = [0.0]
        for a, b in zip(path, path[1:]):
            v.append(v[-1] + (b - a).length * v_per_metre)
        sides = []
        for k, p in enumerate(path):
            t = (path[min(k + 1, len(path) - 1)] - path[max(k - 1, 0)]).normalized()
            across = Vector((-t.z, 0.0, t.x))
            if across.length < 1e-4:
                across = Vector((1.0, 0.0, 0.0))
            across.normalize()
            sides.append((across, t.cross(across).normalized()))
        for ribbon in (0, 1):
            for k in range(len(path) - 1):
                a, b = path[k], path[k + 1]
                da, db = sides[k][ribbon] * widths[k] / 2, sides[k + 1][ribbon] * widths[k + 1] / 2
                self._uv_face((a - da, a + da, b + db, b - db),
                              ((0.0, v[k]), (1.0, v[k]), (1.0, v[k + 1]), (0.0, v[k + 1])), role)

    def ripple(self, centre, radius, role, sides=10, inner=0.0, reach=0.15):
        """A flat disc (or ring from `inner`) of water whose foam rings spread outwards: v grows
        from the middle to `reach` at the rim, u is 0.5 inside and 0 at the rim, a foamy edge."""
        c = Vector(centre)
        for i in range(sides):
            a0, a1 = math.tau * i / sides, math.tau * (i + 1) / sides
            o0 = c + Vector((math.cos(a0), 0.0, -math.sin(a0))) * radius
            o1 = c + Vector((math.cos(a1), 0.0, -math.sin(a1))) * radius
            if inner <= 0.0:
                self._uv_face((c, o0, o1), ((0.5, 0.0), (0.0, reach), (0.0, reach)), role)
            else:
                i0 = c + Vector((math.cos(a0), 0.0, -math.sin(a0))) * inner
                i1 = c + Vector((math.cos(a1), 0.0, -math.sin(a1))) * inner
                self._uv_face((i0, o0, o1, i1), ((0.5, 0.0), (0.0, reach), (0.0, reach), (0.5, 0.0)), role)

    def ball(self, centre, radius, role, rings=3, sides=6, squash=1.0, shade=1.0, xf=None):
        profile = []
        for r in range(rings + 1):
            v = math.pi * r / rings
            profile.append((math.sin(v) * radius, -math.cos(v) * radius * squash))
        m = (xf or Matrix.Identity(4)) @ at(*centre)
        return self.lathe(profile, sides, role, m, shade)

    def build(self, collection):
        """The finished mesh object, its origin at the pivot, shade and region per corner in COLOR_0."""
        bmesh.ops.remove_doubles(self.bm, verts=self.bm.verts, dist=1e-5)
        ys = [v.co.y for v in self.bm.verts]
        lo, hi = min(ys), max(ys)
        colour = self.bm.loops.layers.float_color.new("shade")
        regions = smooth_regions(self.bm)
        for f in self.bm.faces:
            base = f[self.shade]
            region = regions[f.index]
            for loop in f.loops:
                k = 1.0
                if self.gradient and hi - lo > 0.05:
                    # A soft darkening towards the foot, as if the ground shaded it.
                    k = 0.86 + 0.14 * min(1.0, (loop.vert.co.y - lo) / min(hi - lo, 1.6))
                s = min(1.0, base * k / 2.0)
                loop[colour] = (s, (region % 256) / 255.0, (region // 256) / 255.0, 1.0)
        self.bm.faces.layers.float.remove(self.shade)
        for v in self.bm.verts:
            v.co = (TO_BLENDER @ (v.co - self.pivot).to_4d()).to_3d()
        mesh = bpy.data.meshes.new(self.name)
        self.bm.to_mesh(mesh)
        self.bm.free()
        mesh.color_attributes.active_color = mesh.color_attributes["shade"]
        mesh.color_attributes.render_color_index = mesh.color_attributes.active_color_index
        for role in self.roles:
            mesh.materials.append(material(role))
        for poly in mesh.polygons:
            poly.use_smooth = False
        obj = bpy.data.objects.new(self.name, mesh)
        obj.location = (TO_BLENDER @ self.pivot.to_4d()).to_3d()
        collection.objects.link(obj)
        return obj


def export(parts, path):
    """Writes `parts` (Part) as one glb, each a node of its own name."""
    reset_scene = bpy.data.collections.new(os.path.basename(path))
    bpy.context.scene.collection.children.link(reset_scene)
    objs = [p.build(reset_scene) for p in parts]
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_yup=True,
                              export_apply=True, export_texcoords=True, export_normals=False,
                              export_materials="EXPORT", export_vertex_color="ACTIVE")
    tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs)
    return objs, tris
