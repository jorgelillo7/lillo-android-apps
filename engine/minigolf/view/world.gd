## The 3D world of one hole, built from its data: the track on rounded pebble islets over a sea of
## clouds, white rails with the course's stripe, the cup and its flag, bumpers, movers, props and
## Spanish-summer landmarks, the sky and the sun. Draws; never decides.
class_name MinigolfWorld
extends Node3D

const KIT := preload("res://view/mesh_kit.gd")
const RIM := 1.3
const ISLAND_DROP := 3.6

var colours: Dictionary
var hole: MinigolfHole
var stripe: Color
var _material: StandardMaterial3D
var _content: Node3D
var _movers: Array = []
var _flag: Node3D
var _clouds: Node3D
var _balloon: Node3D
var _time := 0.0
var calm := false
var sun: DirectionalLight3D
var environment: WorldEnvironment


func _init(palette: Dictionary) -> void:
	colours = palette
	_material = KIT.material()


func _ready() -> void:
	_sky()


func set_palette(palette: Dictionary) -> void:
	colours = palette
	for child in get_children():
		child.queue_free()
	_content = null
	_sky()
	if hole:
		build(hole)


## Draws `on_hole`, replacing whatever was there.
func build(on_hole: MinigolfHole) -> void:
	hole = on_hole
	stripe = MinigolfPalette.stripe(hole.course)
	if _content:
		_content.queue_free()
	_content = Node3D.new()
	add_child(_content)
	_movers.clear()
	var ground := KIT.begin()
	var rails := KIT.begin()
	var props := KIT.begin()
	_islands(ground)
	_track(ground)
	_rails(rails)
	_bumpers(props)
	_cup(props)
	_tee(ground)
	for p in hole.props:
		_prop(props, String(p[0]), Vector2(p[1], p[2]) * MinigolfHole.CELL)
	_content.add_child(_instance(KIT.finish(ground, _material)))
	_content.add_child(_instance(KIT.finish(rails, _material)))
	var outlined := KIT.material()
	LilloMaterials.outlined(outlined, colours.ink, 2.0)
	_content.add_child(_instance(KIT.finish(props, outlined)))
	_build_movers()
	_build_clouds()


func _instance(mesh: Mesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	return node


func _sky() -> void:
	environment = WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var material := ProceduralSkyMaterial.new()
	material.sky_top_color = colours.sky_top
	material.sky_horizon_color = colours.sky
	material.ground_horizon_color = colours.sky
	material.ground_bottom_color = colours.deep_sky
	material.ground_curve = 0.06
	material.sun_angle_max = 30.0
	sky.sky_material = material
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = colours.ambient
	env.ambient_light_energy = 0.45
	env.fog_enabled = true
	env.fog_light_color = colours.deep_sky
	env.fog_density = 0.006
	env.fog_sky_affect = 0.0
	environment.environment = env
	add_child(environment)
	sun = DirectionalLight3D.new()
	sun.light_color = colours.sun
	sun.light_energy = colours.sun_energy
	sun.rotation_degrees = Vector3(-55, 35, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_blur = 1.5
	add_child(sun)


## The islets: the track's footprint grown and rounded, split where the track is open to the
## sea, each a grass top, a chalk band and a coral underside tapering to a point.
func _islands(st: SurfaceTool) -> void:
	var top := hole.lowest_level() * MinigolfHole.LEVEL - 0.03
	var shapes := []
	for key in hole.cells:
		shapes = _union(shapes, _rounded(Rect2(Vector2(key) * MinigolfHole.CELL, Vector2.ONE * MinigolfHole.CELL), RIM))
	for p in hole.props:
		var at := Vector2(p[1], p[2]) * MinigolfHole.CELL
		if not shapes.any(func(s: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(at, s)):
			shapes = _union(shapes, _rounded(Rect2(at - Vector2.ONE * 0.4, Vector2.ONE * 0.8), 1.0))
	for edge in hole.open:
		var parts: PackedStringArray = String(edge).split(",")
		var key: Vector2i = Vector2i(int(parts[0]), int(parts[1])) + MinigolfHole.DIRS[parts[2]]
		if hole.cells.has(key):
			continue
		var cut := _rounded(Rect2(Vector2(key) * MinigolfHole.CELL + Vector2.ONE * 0.15, Vector2.ONE * (MinigolfHole.CELL - 0.3)), RIM - 0.1)
		var kept := []
		for s in shapes:
			for piece in Geometry2D.clip_polygons(s, cut):
				if not Geometry2D.is_polygon_clockwise(piece):
					kept.append(piece)
		shapes = kept
	for shape in shapes:
		_islet(st, shape, top)


static func _rounded(rect: Rect2, by: float) -> PackedVector2Array:
	var square := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
		Vector2(rect.position.x, rect.end.y)])
	return Geometry2D.offset_polygon(square, by, Geometry2D.JOIN_ROUND)[0]


static func _union(shapes: Array, shape: PackedVector2Array) -> Array:
	var merged := shape
	var rest := []
	for other in shapes:
		var result := Geometry2D.merge_polygons(merged, other)
		var outer := result.filter(func(p: PackedVector2Array) -> bool: return not Geometry2D.is_polygon_clockwise(p))
		if outer.size() == 1:
			merged = outer[0]
		else:
			rest.append(other)
	rest.append(merged)
	return rest


func _islet(st: SurfaceTool, outline: PackedVector2Array, top: float) -> void:
	var ring := _resample(outline, 0.35)
	var centre := Vector2.ZERO
	for p in ring:
		centre += p
	centre /= ring.size()
	var triangles := Geometry2D.triangulate_polygon(ring)
	for i in range(0, triangles.size(), 3):
		var a := ring[triangles[i]]
		var b := ring[triangles[i + 1]]
		var c := ring[triangles[i + 2]]
		KIT.tri(st, Vector3(a.x, top, a.y), Vector3(c.x, top, c.y), Vector3(b.x, top, b.y), colours.grass)
	var layers := [[0.0, 1.0, colours.chalk], [0.45, 1.0, colours.chalk], [0.6, 0.97, colours.underside],
		[1.3, 0.8, colours.underside], [2.2, 0.55, colours.underside_dark], [ISLAND_DROP, 0.22, colours.underside_dark]]
	var size := 0.0
	for p in ring:
		size = maxf(size, p.distance_to(centre))
	for l in layers.size() - 1:
		var upper: Array = layers[l]
		var lower: Array = layers[l + 1]
		for i in ring.size():
			var j := (i + 1) % ring.size()
			var a := _layer_point(ring[i], centre, upper, top, size, i)
			var b := _layer_point(ring[j], centre, upper, top, size, j)
			var c := _layer_point(ring[j], centre, lower, top, size, j)
			var d := _layer_point(ring[i], centre, lower, top, size, i)
			KIT.quad(st, a, b, c, d, upper[2])
	var tip := Vector3(centre.x, top - ISLAND_DROP - minf(size, 8.0) * 0.35, centre.y)
	var last: Array = layers[layers.size() - 1]
	for i in ring.size():
		var j := (i + 1) % ring.size()
		KIT.tri(st, _layer_point(ring[i], centre, last, top, size, i), _layer_point(ring[j], centre, last, top, size, j), tip, last[2])


## A ring point of a layer: pulled towards the centre and wobbled a little, so the underside
## reads as rock rather than a cone.
func _layer_point(p: Vector2, centre: Vector2, layer: Array, top: float, size: float, i: int) -> Vector3:
	var depth: float = layer[0] * (1.0 + minf(size, 8.0) * 0.06)
	var wobble := 1.0 + (0.06 * sin(i * 1.7) + 0.04 * sin(i * 3.1)) * minf(depth, 1.0)
	var q := centre + (p - centre) * float(layer[1]) * wobble
	return Vector3(q.x, top - depth, q.y)


static func _resample(outline: PackedVector2Array, spacing: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var steps := maxi(1, int(a.distance_to(b) / spacing))
		for s in steps:
			out.append(a.lerp(b, float(s) / steps))
	return out


func _track(st: SurfaceTool) -> void:
	var c := MinigolfHole.CELL
	var low := hole.lowest_level() * MinigolfHole.LEVEL - 0.03
	for key: Vector2i in hole.cells:
		var cell: Dictionary = hole.cells[key]
		var x0 := key.x * c
		var z0 := key.y * c
		var corners := [Vector2(x0, z0), Vector2(x0 + c, z0), Vector2(x0 + c, z0 + c), Vector2(x0, z0 + c)]
		var inner := []
		for p in corners:
			var q: Vector2 = p.lerp(Vector2(x0 + c / 2, z0 + c / 2), 0.0001)
			inner.append(Vector3(p.x, hole.height_at(q.x, q.y), p.y))
		var colour: Color = colours.fairway if key.y % 2 == 0 else colours.fairway_stripe
		match cell.surface:
			"sand": colour = colours.sand
			"ice": colour = colours.ice
		if cell.boost != "":
			colour = colours.fairway
		KIT.quad(st, inner[0], inner[1], inner[2], inner[3], colour)
		if cell.boost != "":
			_chevrons(st, key, cell.boost)
		for dir in MinigolfHole.DIRS:
			var other: Vector2i = key + MinigolfHole.DIRS[dir]
			var ends := _edge(inner, dir)
			var a: Vector3 = ends[0]
			var b: Vector3 = ends[1]
			var floor_a := low
			var floor_b := low
			if hole.cells.has(other):
				var mid := (Vector2(a.x, a.z) + Vector2(b.x, b.z)) / 2.0 + Vector2(MinigolfHole.DIRS[dir]) * 0.01
				floor_a = hole.height_at(mid.x, mid.y)
				floor_b = floor_a
				if floor_a >= minf(a.y, b.y) - 0.01:
					continue
			KIT.quad(st, a, b, Vector3(b.x, floor_b, b.z), Vector3(a.x, floor_a, a.z), colours.cliff)


static func _edge(corners: Array, dir: String) -> Array:
	match dir:
		"N": return [corners[1], corners[0]]
		"E": return [corners[2], corners[1]]
		"S": return [corners[3], corners[2]]
		_: return [corners[0], corners[3]]


func _chevrons(st: SurfaceTool, key: Vector2i, dir: String) -> void:
	var d := Vector2(MinigolfHole.DIRS[dir])
	var side := d.orthogonal()
	var centre := (Vector2(key) + Vector2(0.5, 0.5)) * MinigolfHole.CELL
	for k in 2:
		var tip := centre + d * (0.15 + k * 0.6 - 0.3)
		var back := tip - d * 0.4
		var y := hole.height_at(centre.x, centre.y) + 0.012
		var p := func(v: Vector2) -> Vector3: return Vector3(v.x, y, v.y)
		KIT.tri(st, p.call(tip), p.call(back + side * 0.45), p.call(back - side * 0.45), colours.boost)
		KIT.tri(st, p.call(tip - d * 0.18), p.call(back - side * 0.3 - d * 0.0), p.call(back + side * 0.3), colours.fairway)


func _rails(st: SurfaceTool) -> void:
	for w in hole.walls:
		if w.kind == "cliff":
			continue
		var a: Vector2 = w.a
		var b: Vector2 = w.b
		var length: float = a.distance_to(b) + w.half * 2.0
		var mid := (a + b) / 2.0
		var height: float = w.top - w.bottom + 0.05
		var angle := -atan2(b.y - a.y, b.x - a.x)
		var basis := Basis(Vector3.UP, angle)
		var body: Color = colours.rail if w.kind == "rail" else colours.wall
		var thick: float = w.half * 2.0
		var xf := Transform3D(basis, Vector3(mid.x, w.bottom - 0.05 + height / 2.0, mid.y))
		KIT.box(st, xf, Vector3(length, height, thick), body)
		var band := Transform3D(basis, Vector3(mid.x, w.top - 0.09, mid.y))
		KIT.box(st, band, Vector3(length + 0.004, 0.07, thick + 0.02), stripe)
		var cap := Transform3D(basis * Basis(Vector3.FORWARD, PI / 2.0), Vector3(mid.x, w.top, mid.y))
		KIT.cylinder(st, cap * Transform3D(Basis(), Vector3(0, -length / 2.0, 0)), thick / 2.0, thick / 2.0, length, 6, body)


func _bumpers(st: SurfaceTool) -> void:
	for b in hole.bumpers:
		var at := Vector2(b[0], b[1]) * MinigolfHole.CELL
		var r: float = b[2] * MinigolfHole.CELL
		# A big round obstacle is a landmark (the lighthouse) drawn by its prop.
		if b[2] >= 0.35:
			continue
		var y := hole.height_at(at.x, at.y)
		for band in 4:
			var colour: Color = stripe if band % 2 == 0 else colours.white
			KIT.cylinder(st, Transform3D(Basis(), Vector3(at.x, y + band * 0.1, at.y)), r, r, 0.1, 14, colour)
		KIT.cylinder(st, Transform3D(Basis(), Vector3(at.x, y + 0.4, at.y)), r * 0.9, r * 0.5, 0.08, 14, colours.white)


func _cup(st: SurfaceTool) -> void:
	var at := hole.to_world(hole.cup)
	KIT.cylinder(st, Transform3D(Basis(), at + Vector3(0, 0.004, 0)), 0.3, 0.3, 0.004, 18, colours.white)
	KIT.cylinder(st, Transform3D(Basis(), at + Vector3(0, 0.006, 0)), 0.24, 0.24, 0.004, 18, colours.cup)
	_flag = Node3D.new()
	_flag.position = at + Vector3(0.0, 0.0, 0.0)
	_content.add_child(_flag)
	var flag := KIT.begin()
	KIT.cylinder(flag, Transform3D(Basis(), Vector3(0, 0, 0)), 0.025, 0.025, 1.5, 6, colours.white)
	KIT.tri(flag, Vector3(0, 1.48, 0), Vector3(0.55, 1.33, 0.0), Vector3(0, 1.15, 0), colours.flag)
	KIT.tri(flag, Vector3(0, 1.48, 0), Vector3(0, 1.15, 0), Vector3(0.55, 1.33, 0.0), colours.flag)
	var m := KIT.material()
	LilloMaterials.outlined(m, colours.ink, 2.0)
	_flag.add_child(_instance(KIT.finish(flag, m)))


func _tee(st: SurfaceTool) -> void:
	var at := hole.to_world(hole.tee)
	KIT.box(st, Transform3D(Basis(), at + Vector3(0, 0.006, 0)), Vector3(0.7, 0.012, 0.7), colours.grass)


func _build_movers() -> void:
	for m in hole.movers:
		var node := MeshInstance3D.new()
		var st := KIT.begin()
		var at := Vector2(m.at[0], m.at[1]) * MinigolfHole.CELL
		var y := hole.height_at(at.x, at.y)
		if m.kind == "windmill":
			var length := float(m.get("length", 0.8)) * MinigolfHole.CELL * 2.0
			KIT.box(st, Transform3D(Basis(), Vector3(0, 0.22, 0)), Vector3(length, 0.16, 0.18), colours.wall)
			KIT.box(st, Transform3D(Basis(), Vector3(0, 0.32, 0)), Vector3(length * 0.9, 0.05, 0.2), stripe)
			KIT.cylinder(st, Transform3D(Basis(), Vector3(0, 0.0, 0)), 0.16, 0.16, 0.42, 10, colours.white)
		else:
			var width := float(m.get("width", 0.4)) * MinigolfHole.CELL * 2.0
			KIT.box(st, Transform3D(Basis(), Vector3(0, 0.2, 0)), Vector3(0.22, 0.4, width), colours.wall, stripe)
		var material := KIT.material()
		LilloMaterials.outlined(material, colours.ink, 2.0)
		node.mesh = KIT.finish(st, material)
		node.position = Vector3(at.x, y, at.y)
		_content.add_child(node)
		_movers.append([m, node])


## Puts the movers where they stand `tick` ticks after "go".
func show_tick(tick: float) -> void:
	for pair in _movers:
		var m: Dictionary = pair[0]
		var node: MeshInstance3D = pair[1]
		var segments := MinigolfSim.mover_segments(m, tick)
		var seg: Array = segments[0]
		var mid: Vector2 = (seg[0] + seg[1]) / 2.0
		var along: Vector2 = seg[1] - seg[0]
		node.position = Vector3(mid.x, node.position.y, mid.y)
		node.rotation.y = -atan2(along.y, along.x) if m.kind == "windmill" else -atan2(along.y, along.x) + PI / 2.0


func _process(delta: float) -> void:
	_time += delta
	if _flag and not calm:
		_flag.rotation.y = sin(_time * 1.6) * 0.25
	if _clouds:
		_clouds.position.x = fmod(_time * 0.25, 30.0) - 15.0 if not calm else 0.0
	if _balloon:
		_balloon.position.y = 6.0 + sin(_time * 0.4) * 0.6


## A sea of clouds below the islet, a few far islets and a balloon.
func _build_clouds() -> void:
	var bounds := hole.bounds()
	var centre := bounds.get_center()
	var low := hole.lowest_level() * MinigolfHole.LEVEL
	_clouds = Node3D.new()
	_content.add_child(_clouds)
	var st := KIT.begin()
	var random := RandomNumberGenerator.new()
	random.seed = hash(hole.id)
	for i in 170:
		var angle := random.randf() * TAU
		var dist := sqrt(random.randf()) * 48.0 + 3.0
		var at := centre + Vector2(cos(angle), sin(angle)) * dist
		var r := random.randf_range(1.5, 3.8)
		var colour: Color = colours.cloud.lerp(colours.cloud_shade, random.randf() * 0.6)
		KIT.ball(st, Transform3D(Basis().scaled(Vector3(1.4, 0.5, 1.0)), Vector3(at.x, low - 7.5 + random.randf() * 1.2, at.y)), r, 4, 8, colour, 1.0, 0.15)
	var cloud_material := KIT.material(1.0)
	var node := _instance(KIT.finish(st, cloud_material))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_clouds.add_child(node)
	var far := KIT.begin()
	for i in 4:
		var angle := random.randf() * TAU
		var at := centre + Vector2(cos(angle), sin(angle)) * random.randf_range(22.0, 34.0)
		var y := low - random.randf_range(1.0, 4.0)
		var r := random.randf_range(1.2, 2.4)
		KIT.cylinder(far, Transform3D(Basis(), Vector3(at.x, y - 0.4, at.y)), r, r * 1.05, 0.4, 10, colours.chalk, colours.grass)
		KIT.cylinder(far, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(at.x, y - 0.4, at.y)), r * 1.05, 0.0, r * 1.6, 10, colours.underside)
		_tree(far, Vector2(at.x, at.y), y, 0.9)
	_content.add_child(_instance(KIT.finish(far, _material)))
	_balloon = Node3D.new()
	var b := KIT.begin()
	KIT.ball(b, Transform3D(Basis(), Vector3(0, 1.2, 0)), 1.1, 6, 10, colours.accent, 1.15)
	KIT.ball(b, Transform3D(Basis(), Vector3(0, 1.25, 0)), 1.12, 6, 10, colours.white, 0.35)
	KIT.box(b, Transform3D(Basis(), Vector3(0, -0.4, 0)), Vector3(0.45, 0.35, 0.45), colours.trunk)
	_balloon.add_child(_instance(KIT.finish(b, _material)))
	_balloon.position = Vector3(centre.x + 14.0, 6.0, centre.y - 10.0)
	_content.add_child(_balloon)


## Decoration by kind at a point in metres, on whatever ground is there.
func _prop(st: SurfaceTool, kind: String, at: Vector2) -> void:
	var y := hole.height_at(at.x, at.y)
	if is_nan(y):
		y = hole.lowest_level() * MinigolfHole.LEVEL - 0.03
	var base := Vector3(at.x, y, at.y)
	match kind:
		"tree": _tree(st, at, y, 1.0)
		"pine": _pine(st, base)
		"palm": _palm(st, base)
		"rock": KIT.ball(st, Transform3D(Basis().scaled(Vector3(1.2, 0.7, 1.0)), base + Vector3(0, 0.15, 0)), 0.45, 3, 6, colours.rock)
		"flowers":
			for i in 5:
				var p := base + Vector3(sin(i * 2.4) * 0.35, 0.08, cos(i * 2.4) * 0.35)
				KIT.ball(st, Transform3D(Basis(), p), 0.1, 2, 5, colours.blossom if i % 2 == 0 else colours.white)
		"windmill_house": _windmill_house(st, base)
		"lighthouse": _lighthouse(st, base)
		"parasol":
			KIT.cylinder(st, Transform3D(Basis(), base), 0.04, 0.04, 1.6, 5, colours.white)
			for i in 8:
				var a0 := TAU * i / 8
				var a1 := TAU * (i + 1) / 8
				KIT.tri(st, base + Vector3(0, 1.85, 0), base + Vector3(cos(a1) * 0.9, 1.45, sin(a1) * 0.9),
					base + Vector3(cos(a0) * 0.9, 1.45, sin(a0) * 0.9), stripe if i % 2 == 0 else colours.white)
		"buoy":
			KIT.ball(st, Transform3D(Basis(), base + Vector3(0, 0.3, 0)), 0.32, 4, 8, colours.white)
			KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, 0.2, 0)), 0.33, 0.33, 0.16, 8, stripe)
		"beach_bar":
			KIT.box(st, Transform3D(Basis(), base + Vector3(0, 0.45, 0)), Vector3(1.4, 0.9, 0.9), colours.wall)
			KIT.box(st, Transform3D(Basis(), base + Vector3(0, 0.95, 0)), Vector3(1.7, 0.1, 1.2), stripe)
			KIT.box(st, Transform3D(Basis(), base + Vector3(0, 0.6, 0.47)), Vector3(1.2, 0.15, 0.06), colours.white)
		"bandstand":
			KIT.cylinder(st, Transform3D(Basis(), base), 0.9, 0.9, 0.2, 10, colours.wall)
			for i in 6:
				var a := TAU * i / 6
				KIT.cylinder(st, Transform3D(Basis(), base + Vector3(cos(a) * 0.75, 0.2, sin(a) * 0.75)), 0.05, 0.05, 1.0, 5, colours.white)
			KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, 1.2, 0)), 1.05, 0.0, 0.6, 10, stripe)
		"cable_car":
			KIT.box(st, Transform3D(Basis(), base + Vector3(0, 2.4, 0)), Vector3(0.9, 0.75, 0.7), stripe, colours.white)
			KIT.box(st, Transform3D(Basis(), base + Vector3(0, 2.4, 0.36)), Vector3(0.7, 0.3, 0.02), colours.sky)
			KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, 2.75, 0)), 0.03, 0.03, 0.8, 4, colours.ink)
			KIT.cylinder(st, Transform3D(Basis(Vector3.FORWARD, PI / 2.0), base + Vector3(6, 3.55, 0)), 0.02, 0.02, 12.0, 4, colours.ink)


func _tree(st: SurfaceTool, at: Vector2, y: float, size: float) -> void:
	var base := Vector3(at.x, y, at.y)
	var blossom := int(absf(at.x * 7.0 + at.y * 3.0)) % 3 == 0
	KIT.cylinder(st, Transform3D(Basis(), base), 0.12 * size, 0.09 * size, 0.8 * size, 6, colours.trunk)
	KIT.ball(st, Transform3D(Basis(), base + Vector3(0, 1.15 * size, 0)), 0.6 * size, 3, 7,
		colours.blossom if blossom else colours.tree, 0.9, 0.08)


func _pine(st: SurfaceTool, base: Vector3) -> void:
	KIT.cylinder(st, Transform3D(Basis(), base), 0.1, 0.08, 0.5, 6, colours.trunk)
	for i in 3:
		KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, 0.4 + i * 0.42, 0)), 0.62 - i * 0.15, 0.0, 0.75, 7,
			colours.tree_dark if i % 2 == 0 else colours.tree)
	KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, 1.55, 0)), 0.18, 0.0, 0.3, 7, colours.white)


func _palm(st: SurfaceTool, base: Vector3) -> void:
	var top := base + Vector3(0.25, 1.7, 0)
	for i in 5:
		var a := base.lerp(top, i / 5.0) + Vector3(sin(i * 0.5) * 0.08, 0, 0)
		KIT.cylinder(st, Transform3D(Basis(), a), 0.11 - i * 0.01, 0.1 - i * 0.01, 0.36, 6, colours.trunk.lightened(0.1 * (i % 2)))
	for i in 6:
		var angle := TAU * i / 6
		var d := Vector3(cos(angle), 0, sin(angle))
		var side := d.cross(Vector3.UP) * 0.18
		KIT.tri(st, top, top + d * 1.0 - Vector3(0, 0.35, 0) + side, top + d * 1.0 - Vector3(0, 0.35, 0) - side, colours.tree)
		KIT.tri(st, top, top + d * 1.0 - Vector3(0, 0.35, 0) - side, top + d * 1.0 - Vector3(0, 0.35, 0) + side, colours.tree)
	KIT.ball(st, Transform3D(Basis(), top - Vector3(0, 0.08, 0)), 0.13, 2, 5, colours.trunk)


func _windmill_house(st: SurfaceTool, base: Vector3) -> void:
	# The turning blades on the lane are the hole's mover; the whitewashed house stands beside it.
	KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, -0.1, 0)), 0.7, 0.55, 1.9, 10, colours.white)
	KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, 1.8, 0)), 0.68, 0.0, 0.8, 10, colours.roof)
	KIT.box(st, Transform3D(Basis(), base + Vector3(0, 0.4, 0.62)), Vector3(0.34, 0.6, 0.06), colours.ink)
	for i in 4:
		var a := TAU * i / 4 + 0.4
		var tip := base + Vector3(cos(a) * 1.1, 1.7 + sin(a) * 1.1, 0.75)
		KIT.box(st, Transform3D(Basis(Vector3.FORWARD, -a), (base + Vector3(0, 1.7, 0.75) + tip) / 2.0), Vector3(1.1, 0.22, 0.03), colours.wall)


func _lighthouse(st: SurfaceTool, base: Vector3) -> void:
	for i in 5:
		KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, i * 0.5, 0)), 0.75 - i * 0.07, 0.68 - i * 0.07, 0.5, 12,
			stripe if i % 2 == 1 else colours.white)
	KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, 2.5, 0)), 0.42, 0.42, 0.4, 10, colours.lamp)
	KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, 2.9, 0)), 0.5, 0.0, 0.5, 10, colours.roof)
