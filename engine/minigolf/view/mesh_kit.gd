## Low-poly pieces written into a SurfaceTool with flat faces and vertex colours, so a whole hole
## (track, islet, rails, props) is a handful of meshes and draw calls.
class_name MinigolfMeshKit
extends RefCounted


static func begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


## The mesh in `st` with flat normals, drawn with `material`.
static func finish(st: SurfaceTool, material: Material) -> ArrayMesh:
	st.generate_normals()
	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, material)
	return mesh


## The shared material: vertex colours, matte.
static func material(roughness := 0.85, alpha := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = roughness
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1, 1, 1, alpha)
	return m


static func tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, colour: Color) -> void:
	# Godot's front faces wind clockwise; the pieces here are written counter-clockwise.
	st.set_color(colour)
	st.add_vertex(a)
	st.set_color(colour)
	st.add_vertex(c)
	st.set_color(colour)
	st.add_vertex(b)


## A quad a-b-c-d, counter-clockwise seen from the side it faces.
static func quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color) -> void:
	tri(st, a, c, b, colour)
	tri(st, a, d, c, colour)


## A quad a-b-c-d like `quad`, each corner its own colour (a soft gradient across it).
static func quad4(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ca: Color, cb: Color, cc: Color,
		cd: Color) -> void:
	for v in [[a, ca], [b, cb], [c, cc], [a, ca], [c, cc], [d, cd]]:
		st.set_color(v[1])
		st.add_vertex(v[0])


## A quad facing the side `facing` points to, whichever way its corners were listed.
static func face(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color, facing: Vector3) -> void:
	if (b - a).cross(c - a).dot(facing) > 0.0:
		quad(st, a, d, c, b, colour)
	else:
		quad(st, a, b, c, d, colour)


## A triangle facing the side `facing` points to, whichever way its corners were listed.
static func tri_facing(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, colour: Color, facing: Vector3) -> void:
	if (b - a).cross(c - a).dot(facing) < 0.0:
		tri(st, a, c, b, colour)
	else:
		tri(st, a, b, c, colour)


static func box(st: SurfaceTool, xf: Transform3D, size: Vector3, colour: Color, top_colour := Color(0, 0, 0, 0)) -> void:
	var h := size / 2.0
	var p := func(x: float, y: float, z: float) -> Vector3: return xf * Vector3(x * h.x, y * h.y, z * h.z)
	var top := colour if top_colour.a == 0.0 else top_colour
	quad(st, p.call(-1, 1, -1), p.call(1, 1, -1), p.call(1, 1, 1), p.call(-1, 1, 1), top)
	quad(st, p.call(-1, -1, 1), p.call(1, -1, 1), p.call(1, -1, -1), p.call(-1, -1, -1), colour.darkened(0.2))
	quad(st, p.call(-1, -1, 1), p.call(-1, 1, 1), p.call(1, 1, 1), p.call(1, -1, 1), colour)
	quad(st, p.call(1, -1, -1), p.call(1, 1, -1), p.call(-1, 1, -1), p.call(-1, -1, -1), colour)
	quad(st, p.call(1, -1, 1), p.call(1, 1, 1), p.call(1, 1, -1), p.call(1, -1, -1), colour)
	quad(st, p.call(-1, -1, -1), p.call(-1, 1, -1), p.call(-1, 1, 1), p.call(-1, -1, 1), colour)


## A cylinder or cone along local y from 0 to `height`.
static func cylinder(st: SurfaceTool, xf: Transform3D, bottom: float, top: float, height: float, sides: int,
		colour: Color, cap_colour := Color(0, 0, 0, 0)) -> void:
	var cap := colour if cap_colour.a == 0.0 else cap_colour
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var b0 := xf * (d0 * bottom)
		var b1 := xf * (d1 * bottom)
		var t0 := xf * (d0 * top + Vector3(0, height, 0))
		var t1 := xf * (d1 * top + Vector3(0, height, 0))
		if top > 0.0:
			quad(st, b0, b1, t1, t0, colour)
			tri(st, xf * Vector3(0, height, 0), t1, t0, cap)
		else:
			tri(st, b0, t0, b1, colour)
		tri(st, xf * Vector3.ZERO, b0, b1, colour.darkened(0.25))


## A faceted ball (a low-poly sphere), `squash` flattening it.
static func ball(st: SurfaceTool, xf: Transform3D, radius: float, rings: int, sides: int, colour: Color,
		squash := 1.0, shade := 0.0) -> void:
	for r in rings:
		var v0 := PI * r / rings
		var v1 := PI * (r + 1) / rings
		var c := colour.darkened(shade * float(r) / rings)
		for s in sides:
			var u0 := TAU * s / sides
			var u1 := TAU * (s + 1) / sides
			var p := func(u: float, v: float) -> Vector3:
				return xf * Vector3(sin(v) * cos(u) * radius, cos(v) * radius * squash, sin(v) * sin(u) * radius)
			if r == 0:
				tri(st, p.call(u0, v0), p.call(u1, v1), p.call(u0, v1), c)
			elif r == rings - 1:
				tri(st, p.call(u0, v0), p.call(u1, v0), p.call(u0, v1), c)
			else:
				quad(st, p.call(u0, v0), p.call(u1, v0), p.call(u1, v1), p.call(u0, v1), c)
