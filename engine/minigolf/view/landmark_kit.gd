## The landmarks made in Blender (`tools/blender/landmarks.py`, one glb each in assets/landmarks/):
## named parts whose faces carry a palette role (the material's name) and, in the corners' colour,
## a shade (red, halved) and a smoothing region (green and blue): normals are smoothed within a
## region only, so a tower is round and a box keeps its edges. A part is written into a SurfaceTool
## in the look's colours, so it recolours with the look and the course like everything drawn in
## code, and shares its draw call.
class_name MinigolfLandmarkKit
extends RefCounted

const MODELS := {
	"windmill": preload("res://assets/landmarks/windmill.glb"),
	"lighthouse": preload("res://assets/landmarks/lighthouse.glb"),
	"fountain": preload("res://assets/landmarks/fountain.glb"),
	"beach_bar": preload("res://assets/landmarks/beach_bar.glb"),
	"bandstand": preload("res://assets/landmarks/bandstand.glb"),
	"aqueduct": preload("res://assets/landmarks/aqueduct.glb"),
	"cable_car": preload("res://assets/landmarks/cable_car.glb"),
}
## Roles that are not a key of a look: the course's stripe and painted steel.
const DERIVED := ["stripe", "steel"]
const SMOOTH_BASE := 1

## kind -> {part: {"pivot": Transform3D, "roles": PackedStringArray, "points": PackedVector3Array,
## "shades": PackedFloat32Array, "role_of": PackedInt32Array, "groups": PackedInt32Array,
## "uvs": PackedVector2Array}}, one entry per triangle corner (`uvs` only for a part that has them:
## running water).
static var _cache := {}


static func has(kind: String) -> bool:
	return MODELS.has(kind)


## The parts of `kind`, read from its glb once.
static func parts(kind: String) -> Dictionary:
	if _cache.has(kind):
		return _cache[kind]
	var out := {}
	var root: Node = (MODELS[kind] as PackedScene).instantiate()
	for child in root.find_children("*", "MeshInstance3D", true, false):
		var node := child as MeshInstance3D
		var roles := PackedStringArray()
		var points := PackedVector3Array()
		var shades := PackedFloat32Array()
		var role_of := PackedInt32Array()
		var groups := PackedInt32Array()
		var uvs := PackedVector2Array()
		for s in node.mesh.get_surface_count():
			var role := String(node.mesh.surface_get_material(s).resource_name).get_slice(".", 0)
			roles.append(role)
			var arrays := node.mesh.surface_get_arrays(s)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var corner_colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			var surface_uvs: Variant = arrays[Mesh.ARRAY_TEX_UV]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			if indices.is_empty():
				indices = PackedInt32Array(range(vertices.size()))
			for i in indices:
				points.append(vertices[i])
				var c: Color = corner_colours[i] if corner_colours.size() > i else Color(0.5, 0, 0)
				shades.append(c.r * 2.0)
				groups.append(roundi(c.g * 255.0) + 256 * roundi(c.b * 255.0))
				role_of.append(roles.size() - 1)
				if surface_uvs is PackedVector2Array and (surface_uvs as PackedVector2Array).size() > i:
					uvs.append(surface_uvs[i])
		out[String(node.name)] = {"pivot": _local(node, root), "roles": roles, "points": points,
			"shades": shades, "role_of": role_of, "groups": groups, "uvs": uvs}
	root.free()
	_cache[kind] = out
	return out


## Where part `part` of `kind` turns about, in the model's space.
static func pivot(kind: String, part: String) -> Transform3D:
	return parts(kind)[part].pivot


## The colour of `role` in `colours`; `stripe` is the course's.
static func role_colour(role: String, colours: Dictionary, stripe: Color) -> Color:
	match role:
		"stripe": return stripe
		"steel": return (colours.white as Color).lerp(colours.ink, 0.22)
	return colours[role]


## Writes `part` of `kind` into `st`: `xf` places the model's foot, and the part sits at its own
## pivot unless `at_pivot` is false (for a part drawn under a node that stands at the pivot).
static func draw(st: SurfaceTool, kind: String, part: String, xf: Transform3D, colours: Dictionary, stripe: Color,
		at_pivot := true) -> void:
	var p: Dictionary = parts(kind)[part]
	var place: Transform3D = xf * p.pivot if at_pivot else xf
	var resolved: Array[Color] = []
	for role in p.roles:
		resolved.append(role_colour(role, colours, stripe))
	var points: PackedVector3Array = p.points
	var shades: PackedFloat32Array = p.shades
	var role_of: PackedInt32Array = p.role_of
	var groups: PackedInt32Array = p.groups
	for i in points.size():
		st.set_color(shaded(resolved[role_of[i]], shades[i]))
		# Group 0 is everything drawn in code; a model's regions start above it.
		st.set_smooth_group(SMOOTH_BASE + groups[i])
		st.add_vertex(place * points[i])
	st.set_smooth_group(0)


## Writes `part` of `kind`, running water, into `st` for the water shader: its corners and their UVs
## only (the shader colours it), `xf` placing the model's foot.
static func draw_water(st: SurfaceTool, kind: String, part: String, xf: Transform3D) -> void:
	var p: Dictionary = parts(kind)[part]
	var place: Transform3D = xf * p.pivot
	var points: PackedVector3Array = p.points
	var uvs: PackedVector2Array = p.uvs
	for i in points.size():
		st.set_uv(uvs[i])
		st.add_vertex(place * points[i])


## `colour` darkened below a shade of 1 and lightened above it.
static func shaded(colour: Color, shade: float) -> Color:
	if shade >= 1.0:
		return colour.lerp(Color(1, 1, 1, colour.a), clampf(shade - 1.0, 0.0, 1.0))
	return Color(colour.r * shade, colour.g * shade, colour.b * shade, colour.a)


static func _local(node: Node3D, root: Node) -> Transform3D:
	var xf := node.transform
	var up := node.get_parent()
	while up and up != root:
		if up is Node3D:
			xf = (up as Node3D).transform * xf
		up = up.get_parent()
	return xf
