## The 3D world of one hole, built from its data: the track on rounded pebble islets over a sea of
## clouds, white rails with the course's stripe, the cup and its flag, bumpers, movers, props and
## Spanish-summer landmarks, the sky and the sun. Draws; never decides.
class_name MinigolfWorld
extends Node3D

const KIT := preload("res://view/mesh_kit.gd")
const RIM := 2.3
## How far a rail's body reaches out past the track's edge, off where the ball can go.
const RAIL_OUT := 0.3
const BEVEL := 0.06
## Tiles per cell side on the track, and the width of the soft darker edge along a rail.
const SUB := 4
const EDGE := 0.55
const WATER := preload("res://view/water.gdshader")

var colours: Dictionary
var hole: MinigolfHole
var stripe: Color
var _material: StandardMaterial3D
var _cuts: Array = []
var _water_st: SurfaceTool
var _falls := 0
var _water_material: ShaderMaterial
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
	_water_st = KIT.begin()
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
	_water_material = ShaderMaterial.new()
	_water_material.shader = WATER
	_water_material.set_shader_parameter("water", colours.water)
	_water_material.set_shader_parameter("foam", colours.foam)
	_water_material.set_shader_parameter("flow", 0.0 if calm else 1.0)
	if _falls > 0:
		var water := _water_st.commit()
		water.surface_set_material(0, _water_material)
		var falls := _instance(water)
		falls.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_content.add_child(falls)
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
	env.ambient_light_energy = 0.32
	env.fog_enabled = true
	env.fog_light_color = colours.deep_sky
	env.fog_density = 0.006
	env.fog_sky_affect = 0.0
	environment.environment = env
	add_child(environment)
	sun = DirectionalLight3D.new()
	sun.light_color = colours.sun
	sun.light_energy = colours.sun_energy * 1.15
	sun.rotation_degrees = Vector3(-42, 35, 0)
	sun.shadow_enabled = true
	# The chase camera sees about twenty metres: a short shadow range keeps them crisp.
	sun.directional_shadow_max_distance = 32.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1 = 0.3
	sun.shadow_blur = 1.2
	sun.shadow_opacity = 0.85
	add_child(sun)


## The islets: the track's footprint grown and rounded with a wobbly pebble rim, cut where the
## track is open to the sea (a boardwalk, a jump) yet always solid under every cell; each a grass
## top with a rounded lip, a chalk band and a coral underside in strata tapering to a point, with
## a waterfall or two off the rim.
func _islands(st: SurfaceTool) -> void:
	var top := hole.lowest_level() * MinigolfHole.LEVEL - 0.03
	var shapes := []
	for key in hole.cells:
		shapes = _union(shapes, _rounded(_cell_rect(key), RIM))
	for p in hole.props:
		var at := Vector2(p[1], p[2]) * MinigolfHole.CELL
		if not shapes.any(func(s: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(at, s)):
			shapes = _union(shapes, _rounded(Rect2(at - Vector2.ONE * 0.4, Vector2.ONE * 0.8), 1.0))
	for k in shapes.size():
		shapes[k] = _smooth(shapes[k], 3)
	_cuts = []
	for edge in hole.open:
		var parts: PackedStringArray = String(edge).split(",")
		var key := Vector2i(int(parts[0]), int(parts[1]))
		var d := Vector2(MinigolfHole.DIRS[parts[2]])
		if hole.cells.has(key + MinigolfHole.DIRS[parts[2]]):
			continue
		var centre := (Vector2(key) + Vector2(0.5, 0.5) + d * 0.5) * MinigolfHole.CELL
		var along := d.orthogonal() * (MinigolfHole.CELL / 2.0 + RIM)
		var reach := d * (RIM + 1.0)
		var near := d * 0.02
		_cuts.append(PackedVector2Array([centre + near - along, centre + near + along, centre + reach + along,
			centre + reach - along]))
	for cut in _cuts:
		var kept := []
		for s in shapes:
			for piece in Geometry2D.clip_polygons(s, cut):
				if not Geometry2D.is_polygon_clockwise(piece):
					kept.append(piece)
		shapes = kept
	# Ground under every cell and its rails, whatever was cut, but none past an open edge.
	for key in hole.cells:
		var rect := _cell_rect(key)
		var grow := {}
		for dir in MinigolfHole.DIRS:
			grow[dir] = 0.0 if hole.open.has("%d,%d,%s" % [key.x, key.y, dir]) else 0.45
		var pad := Rect2(rect.position - Vector2(grow.W, grow.N), rect.size + Vector2(grow.W + grow.E, grow.N + grow.S))
		shapes = _union(shapes, PackedVector2Array([pad.position, Vector2(pad.end.x, pad.position.y), pad.end,
			Vector2(pad.position.x, pad.end.y)]))
	_falls = 0
	for shape in shapes:
		_falls += _islet(st, shape, top, _falls)


func _cell_rect(key: Vector2i) -> Rect2:
	return Rect2(Vector2(key) * MinigolfHole.CELL, Vector2.ONE * MinigolfHole.CELL)


static func _rounded(rect: Rect2, by: float) -> PackedVector2Array:
	var square := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
		Vector2(rect.position.x, rect.end.y)])
	return Geometry2D.offset_polygon(square, by, Geometry2D.JOIN_ROUND)[0]


## Chaikin's corner cutting, `times` over: round corners stay round, straight sides straight.
static func _smooth(outline: PackedVector2Array, times: int) -> PackedVector2Array:
	var out := outline
	for t in times:
		var next := PackedVector2Array()
		for i in out.size():
			var a := out[i]
			var b := out[(i + 1) % out.size()]
			next.append(a.lerp(b, 0.25))
			next.append(a.lerp(b, 0.75))
		out = next
	return out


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


## True when `p` is on or close to the track, or by an open edge: the rim must not bulge there.
func _near_track(p: Vector2, margin: float) -> bool:
	for dx in [-margin, 0.0, margin]:
		for dz in [-margin, 0.0, margin]:
			if not is_nan(hole.height_at(p.x + dx, p.y + dz)):
				return true
	for cut in _cuts:
		if Geometry2D.is_point_in_polygon(p, Geometry2D.offset_polygon(cut, margin)[0]):
			return true
	return false


## One islet under `outline`; returns how many waterfalls it got.
func _islet(st: SurfaceTool, outline: PackedVector2Array, top: float, falls_before: int) -> int:
	var ring := _resample(outline, 0.4)
	var n := ring.size()
	var centre := Vector2.ZERO
	for p in ring:
		centre += p
	centre /= n
	var normals := PackedVector2Array()
	for i in n:
		var t := ring[(i + 1) % n] - ring[(i - 1 + n) % n]
		var out := t.orthogonal().normalized()
		if Geometry2D.is_point_in_polygon(ring[i] + out * 0.05, ring):
			out = -out
		normals.append(out)
	# A pebble's rim: pushed out by a slow wobble, never towards the track.
	var random := RandomNumberGenerator.new()
	random.seed = hash(hole.id) + falls_before
	var phase := random.randf() * TAU
	var size := 0.0
	for i in n:
		var p := ring[i]
		if is_nan(hole.height_at(p.x, p.y)) and not _near_track(p, 0.6):
			var push := 0.45 * (0.5 + 0.5 * sin(i * 0.45 + phase)) * (0.6 + 0.4 * sin(i * 0.17 + phase * 2.0))
			ring[i] = p + normals[i] * push
		size = maxf(size, ring[i].distance_to(centre))
	var triangles := Geometry2D.triangulate_polygon(ring)
	for i in range(0, triangles.size(), 3):
		var a := ring[triangles[i]]
		var b := ring[triangles[i + 1]]
		var c := ring[triangles[i + 2]]
		KIT.tri_facing(st, Vector3(a.x, top, a.y), Vector3(b.x, top, b.y), Vector3(c.x, top, c.y), colours.grass, Vector3.UP)
	# [depth, outward offset, colour of the face below it]: a rounded grass lip, then the chalk band.
	var bands := [[0.0, 0.0, colours.grass_light], [0.1, 0.07, colours.grass], [0.24, 0.0, colours.chalk],
		[0.78, -0.04, colours.chalk], [0.98, -0.22, colours.underside]]
	var rings := []
	for band in bands:
		var r := []
		for i in n:
			var q := ring[i] + normals[i] * float(band[1])
			r.append(Vector3(q.x, top - float(band[0]), q.y))
		rings.append(r)
	for l in rings.size() - 1:
		var upper: Array = rings[l]
		var lower: Array = rings[l + 1]
		for i in n:
			var j := (i + 1) % n
			var out := normals[i] + normals[j]
			KIT.face(st, upper[i], upper[j], lower[j], lower[i], bands[l][2], Vector3(out.x, 0.0, out.y))
	var floor_ring := PackedVector2Array()
	for p: Vector3 in rings[rings.size() - 1]:
		floor_ring.append(Vector2(p.x, p.z))
	var floor_y := top - 0.98
	var under := Geometry2D.triangulate_polygon(floor_ring)
	for i in range(0, under.size(), 3):
		var a := floor_ring[under[i]]
		var b := floor_ring[under[i + 1]]
		var c := floor_ring[under[i + 2]]
		KIT.tri_facing(st, Vector3(a.x, floor_y, a.y), Vector3(b.x, floor_y, b.y), Vector3(c.x, floor_y, c.y),
			colours.underside, Vector3.DOWN)
	_underside(st, floor_ring, floor_y, random)
	return _waterfalls(ring, normals, rings, top, falls_before)


## The rock under an islet: faceted cones hanging from its floor on a loose grid, short at the rim
## and long in the middle, in coral strata, so any outline gets a pebble's underside tapering down.
func _underside(st: SurfaceTool, floor_ring: PackedVector2Array, floor_y: float, random: RandomNumberGenerator) -> void:
	var low := Vector2(INF, INF)
	var high := -low
	for p in floor_ring:
		low = low.min(p)
		high = high.max(p)
	var spots := []
	var deepest := 0.0
	var step := 2.2
	var z := low.y + step * 0.5
	var row := 0
	while z < high.y:
		var x := low.x + step * (0.5 if row % 2 == 0 else 1.0)
		while x < high.x:
			var p := Vector2(x, z) + Vector2(random.randf_range(-0.4, 0.4), random.randf_range(-0.4, 0.4))
			if Geometry2D.is_point_in_polygon(p, floor_ring):
				var edge := INF
				for i in floor_ring.size():
					var e := Geometry2D.get_closest_point_to_segment(p, floor_ring[i], floor_ring[(i + 1) % floor_ring.size()])
					edge = minf(edge, p.distance_to(e))
				spots.append([p, edge])
				deepest = maxf(deepest, edge)
			x += step
		z += step * 0.86
		row += 1
	for spot in spots:
		var p: Vector2 = spot[0]
		var inward: float = spot[1] / maxf(deepest, 0.5)
		var radius := clampf(spot[1] + 0.9, 1.0, 2.1)
		var length := 1.2 + inward * (3.2 + deepest * 0.25) + random.randf() * 0.8
		var sides := 7
		var turn := Basis(Vector3.UP, random.randf() * TAU)
		var at := Vector3(p.x, floor_y + 0.02, p.y)
		var flip := Basis(Vector3.RIGHT, PI)
		# Upper frustum, then the point; drawn downwards.
		KIT.cylinder(st, Transform3D(turn * flip, at), radius, radius * 0.62, length * 0.4, sides, colours.underside)
		KIT.cylinder(st, Transform3D(turn * flip, at - Vector3(0, length * 0.4, 0)), radius * 0.62, 0.0, length * 0.6,
			sides, colours.underside_dark)


## Up to two waterfalls on an islet, where the rim is clear of the track: a little pool on the
## grass and a sheet of water falling down the islet's side and on into the clouds.
func _waterfalls(ring: PackedVector2Array, normals: PackedVector2Array, rings: Array, top: float, before: int) -> int:
	var n := ring.size()
	var wanted := 2 if n > 90 else 1
	var made := 0
	var random := RandomNumberGenerator.new()
	random.seed = hash(hole.id + "falls") + before
	var start := random.randi_range(0, n - 1)
	for k in n:
		if made >= wanted or before + made >= 2:
			break
		var i := (start + k * 7) % n
		var p := ring[i]
		if _near_track(p - normals[i] * 0.9, 0.5) or _near_track(p, 0.9):
			continue
		var j := (i + 1) % n
		var side := (ring[j] - ring[i]).normalized() * 0.32
		var w := _water_st
		var pool := p - normals[i] * 0.45
		for s in 10:
			var a0 := TAU * s / 10
			var a1 := TAU * (s + 1) / 10
			_water_vertex(w, Vector3(pool.x, top + 0.012, pool.y), Vector2(0.5, 0.6))
			_water_vertex(w, Vector3(pool.x + cos(a1) * 0.55, top + 0.012, pool.y + sin(a1) * 0.45), Vector2(0.5, 0.6))
			_water_vertex(w, Vector3(pool.x + cos(a0) * 0.55, top + 0.012, pool.y + sin(a0) * 0.45), Vector2(0.5, 0.6))
		var path := []
		for r in rings.size():
			var q: Vector3 = rings[r][i]
			if r < 5:
				path.append(q + Vector3(normals[i].x, 0, normals[i].y) * 0.06)
		var lip: Vector3 = path[path.size() - 1]
		path.append(lip + Vector3(normals[i].x * 0.4, -2.5, normals[i].y * 0.4))
		path.append(lip + Vector3(normals[i].x * 0.6, -7.0, normals[i].y * 0.6))
		var length := 0.0
		for r in path.size() - 1:
			var a: Vector3 = path[r]
			var b: Vector3 = path[r + 1]
			var v0 := length / 3.0
			length += a.distance_to(b)
			var v1 := length / 3.0
			var s3 := Vector3(side.x, 0, side.y)
			_water_quad(w, a - s3, a + s3, b + s3, b - s3, v0, v1)
		made += 1
	return made


func _water_vertex(w: SurfaceTool, at: Vector3, uv: Vector2) -> void:
	w.set_uv(uv)
	w.add_vertex(at)


func _water_quad(w: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, v0: float, v1: float) -> void:
	for v in [[a, Vector2(0, v0)], [b, Vector2(1, v0)], [c, Vector2(1, v1)], [a, Vector2(0, v0)], [c, Vector2(1, v1)],
			[d, Vector2(0, v1)]]:
		_water_vertex(w, v[0], v[1])


static func _resample(outline: PackedVector2Array, spacing: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var steps := maxi(1, int(a.distance_to(b) / spacing))
		for s in steps:
			out.append(a.lerp(b, float(s) / steps))
	return out


## The track: each cell in half-metre tiles so the mown bands run a metre wide and the grass
## darkens softly towards a rail; sand and ice, boost strips, cliff faces where a level drops.
func _track(st: SurfaceTool) -> void:
	var c := MinigolfHole.CELL
	var tile := c / SUB
	var low := hole.lowest_level() * MinigolfHole.LEVEL - 0.03
	for key: Vector2i in hole.cells:
		var cell: Dictionary = hole.cells[key]
		var x0 := key.x * c
		var z0 := key.y * c
		var centre := Vector2(x0 + c / 2, z0 + c / 2)
		var bordered := {}
		for dir in MinigolfHole.DIRS:
			bordered[dir] = not hole.cells.has(key + MinigolfHole.DIRS[dir])
		for i in SUB:
			for j in SUB:
				var band := (key.y * SUB + j) / 2
				var base: Color = colours.fairway if band % 2 == 0 else colours.fairway_stripe
				match cell.surface:
					"sand": base = colours.sand
					"ice": base = colours.ice
				if cell.boost != "":
					base = colours.fairway
				var corners := [Vector2(x0 + i * tile, z0 + j * tile), Vector2(x0 + (i + 1) * tile, z0 + j * tile),
					Vector2(x0 + (i + 1) * tile, z0 + (j + 1) * tile), Vector2(x0 + i * tile, z0 + (j + 1) * tile)]
				var points := []
				var tints := []
				for p: Vector2 in corners:
					var q := p.lerp(centre, 0.0001)
					points.append(Vector3(p.x, hole.height_at(q.x, q.y), p.y))
					var edge := 1.0
					if bordered.N: edge = minf(edge, (p.y - z0) / EDGE)
					if bordered.S: edge = minf(edge, (z0 + c - p.y) / EDGE)
					if bordered.W: edge = minf(edge, (p.x - x0) / EDGE)
					if bordered.E: edge = minf(edge, (x0 + c - p.x) / EDGE)
					var shade: Color = colours.fairway_edge if cell.surface == "grass" else base.darkened(0.12)
					tints.append(base.lerp(shade, 0.85 * (1.0 - clampf(edge, 0.0, 1.0))))
				KIT.quad4(st, points[0], points[1], points[2], points[3], tints[0], tints[1], tints[2], tints[3])
		if cell.boost != "":
			_chevrons(st, key, cell.boost)
		var inner := []
		for p in [Vector2(x0, z0), Vector2(x0 + c, z0), Vector2(x0 + c, z0 + c), Vector2(x0, z0 + c)]:
			var q: Vector2 = p.lerp(centre, 0.0001)
			inner.append(Vector3(p.x, hole.height_at(q.x, q.y), p.y))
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


## Rails as chunky bevelled beams: the face towards the play is where the ball bounces, the body
## grows outwards off the track (darker on its outer side) and the course's stripe runs along the
## top; a post caps every end. Interior walls keep the size the ball meets on both sides.
func _rails(st: SurfaceTool) -> void:
	var low := hole.lowest_level() * MinigolfHole.LEVEL - 0.05
	var posts := []
	for w in hole.walls:
		if w.kind == "cliff":
			continue
		var a: Vector2 = w.a
		var b: Vector2 = w.b
		var along := (b - a).normalized()
		var side := along.orthogonal()
		var half: float = w.half
		var inner := -half
		var outer := half
		var body: Color = colours.rail
		var outer_colour: Color = colours.rail_side
		var bottom: float = w.bottom - 0.05
		if w.kind == "rail":
			side = Vector2(MinigolfHole.DIRS[w.dir])
			var beyond := (a + b) / 2.0 + side * (half + 0.3)
			if is_nan(hole.height_at(beyond.x, beyond.y)):
				outer = half + RAIL_OUT
				bottom = low
		else:
			body = colours.wall
			outer_colour = colours.wall
		var start := a - along * half
		var end := b + along * half
		var top_start: float = w.top
		var top_end: float = w.top
		if w.kind == "rail":
			var inside := -side * 0.01
			var h0 := hole.height_at(a.x + along.x * 0.05 + inside.x, a.y + along.y * 0.05 + inside.y)
			var h1 := hole.height_at(b.x - along.x * 0.05 + inside.x, b.y - along.y * 0.05 + inside.y)
			# Along a ramp the rail follows the slope instead of standing as a stepped block.
			if not is_nan(h0) and not is_nan(h1) and absf(h0 - h1) > 0.01:
				top_start = h0 + MinigolfHole.RAIL_HEIGHT
				top_end = h1 + MinigolfHole.RAIL_HEIGHT
		_beam(st, start, end, side, inner, outer, bottom, top_start + 0.04, top_end + 0.04, body, outer_colour, stripe)
		var middle := (inner + outer) / 2.0
		posts.append([start + side * middle, along, outer - inner, top_start, bottom])
		posts.append([end + side * middle, along, outer - inner, top_end, bottom])
	var placed := []
	for p in posts:
		var merged := false
		for q in placed:
			if (q[0] as Vector2).distance_to(p[0]) < 0.4:
				q[0] = (q[0] + p[0]) / 2.0
				q[2] = maxf(q[2], p[2])
				q[3] = maxf(q[3], p[3])
				q[4] = minf(q[4], p[4])
				merged = true
				break
		if not merged:
			placed.append(p.duplicate())
	for q in placed:
		var at: Vector2 = q[0]
		var dir: Vector2 = q[1]
		var half: float = q[2] / 2.0 + 0.04
		_beam(st, at - dir * half, at + dir * half, dir.orthogonal(), -half, half, q[4], q[3] + 0.11, q[3] + 0.11,
			colours.rail, colours.rail_side, stripe, 1.0)


## A bevelled beam from `start` to `end` (ground points), its cross-section from `inner` to
## `outer` along `side`, `bottom` up to a top that may slope from `top_start` to `top_end`; the top
## carries a band of `band` (`band_share` of its width).
func _beam(st: SurfaceTool, start: Vector2, end: Vector2, side: Vector2, inner: float, outer: float, bottom: float,
		top_start: float, top_end: float, body: Color, outer_colour: Color, band: Color, band_share := 0.42) -> void:
	var bevel := minf(BEVEL, (outer - inner) * 0.3)
	var middle := (inner + outer) / 2.0
	var band_half := (outer - inner - 2.0 * bevel) * band_share / 2.0
	# Cross-section: [offset along side, drop below the top (or -1 for the bottom)].
	var section := [[inner, -1.0], [inner, bevel], [inner + bevel, 0.0], [middle - band_half, 0.0],
		[middle + band_half, 0.0], [outer - bevel, 0.0], [outer, bevel], [outer, -1.0]]
	var face_colours := [body, body, body, band, body, body, outer_colour]
	var up := Vector3.UP
	var s3 := Vector3(side.x, 0, side.y)
	var facings := [-s3, (up - s3).normalized(), up, up, up, (up + s3).normalized(), s3]
	var point := func(at: Vector2, top: float, k: int) -> Vector3:
		var off: float = section[k][0]
		var drop: float = section[k][1]
		var q := at + side * off
		return Vector3(q.x, bottom if drop < 0.0 else top - drop, q.y)
	for k in section.size() - 1:
		KIT.face(st, point.call(start, top_start, k), point.call(end, top_end, k), point.call(end, top_end, k + 1),
			point.call(start, top_start, k + 1), face_colours[k], facings[k])
	var along := Vector3(end.x - start.x, 0, end.y - start.y).normalized()
	for cap in [[start, top_start, -along], [end, top_end, along]]:
		for k in range(1, section.size() - 1):
			var a: Vector3 = point.call(cap[0], cap[1], 0)
			var b: Vector3 = point.call(cap[0], cap[1], k)
			var c: Vector3 = point.call(cap[0], cap[1], k + 1)
			KIT.tri_facing(st, a, b, c, body, cap[2])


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
	KIT.cylinder(st, Transform3D(Basis(), at + Vector3(0, 0.004, 0)), 0.34, 0.34, 0.006, 20, colours.white)
	KIT.cylinder(st, Transform3D(Basis(), at + Vector3(0, 0.008, 0)), 0.27, 0.27, 0.004, 20, colours.cup.lightened(0.18))
	KIT.cylinder(st, Transform3D(Basis(), at + Vector3(0, 0.01, 0)), 0.2, 0.2, 0.004, 20, colours.cup)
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
	KIT.cylinder(st, Transform3D(Basis(), at + Vector3(0, 0.004, 0)), 0.42, 0.42, 0.006, 20, colours.white)
	KIT.cylinder(st, Transform3D(Basis(), at + Vector3(0, 0.008, 0)), 0.36, 0.36, 0.004, 20, stripe)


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
