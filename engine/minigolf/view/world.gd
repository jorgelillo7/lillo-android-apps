## The 3D world of one hole, built from its data: the track on rounded pebble islets over a sea of
## clouds, white rails with the course's stripe, the cup and its flag, bumpers, movers, props and
## Spanish-summer landmarks, the sky and the sun. Draws; never decides.
class_name MinigolfWorld
extends Node3D

const KIT := preload("res://view/mesh_kit.gd")
const RIM := 2.8
## How far a rail's body reaches out past the track's edge, off where the ball can go.
const RAIL_OUT := 0.3
const BEVEL := 0.06
## Tiles per cell side on the track, and the width of the soft darker edge along a rail.
const SUB := 4
const EDGE := 0.55
## How far an icy day frosts the grass towards the ice's sheen.
const FROST := 0.45
const WATER := preload("res://view/water.gdshader")
const FOLIAGE := preload("res://view/foliage.gdshader")
const CLOUD := preload("res://view/cloud.gdshader")
const BEAM := preload("res://view/beam.gdshader")
const ICE := preload("res://view/ice.gdshader")
## Each course's landmarks, one per hole in turn, on an islet of its own beyond the cup.
const LANDMARKS := [["windmill_house", "bandstand", "fountain"], ["lighthouse", "beach_bar", "fountain"],
	["cable_car", "windmill_house"]]
## How far a crown sways, metres.
const SWAY := 0.06

var colours: Dictionary
var hole: MinigolfHole
var stripe: Color
var _material: StandardMaterial3D
var _cuts: Array = []
var _water_st: SurfaceTool
var _falls := 0
var _water_material: ShaderMaterial
var _props: SurfaceTool
var _foliage: SurfaceTool
var _ice_st: SurfaceTool
## Thin cloth (parasols, the bandstand's roof): seen from below, lit through by the sun.
var _canopy_st: SurfaceTool
var _canopies := 0
## Gentle grass mounds on the islet, off the play: [Vector2 centre, radius, height].
var _mounds: Array = []
var _ice_tiles := 0
var _far_ground: SurfaceTool
## The islet outlines of the hole, for what stands on them.
var _shapes: Array = []
## Places already used: [Vector2 centre, radius].
var _taken: Array = []
## Each cable car's pylon and cabin outline in world space, for the overview's framing check.
var cable_cars: Array[PackedVector3Array] = []
## Things that turn by themselves: [node, local axis, radians a second].
var _spin: Array = []
var _content: Node3D
var _movers: Array = []
var _flag: Node3D
var _clouds: Node3D
var _balloon: Node3D
var _time := 0.0
## Holds every motion still (sway, water, sails, clouds), for "Calm camera".
var calm := false:
	set(value):
		calm = value
		if _water_material:
			_water_material.set_shader_parameter("flow", 0.0 if calm else 1.0)
		if _leaves:
			_leaves.set_shader_parameter("sway", 0.0 if calm else SWAY)
			(_leaves.next_pass as ShaderMaterial).set_shader_parameter("sway", 0.0 if calm else SWAY)
var _leaves: ShaderMaterial
var sun: DirectionalLight3D
var environment: WorldEnvironment
var _rules := {}


func _init(palette: Dictionary) -> void:
	colours = palette
	_material = KIT.material()


func _ready() -> void:
	_sky()


## Redraws the sky in `palette`, and the hole too when `rebuild` (otherwise the next `build` does).
func set_palette(palette: Dictionary, rebuild := true) -> void:
	colours = palette
	for child in get_children():
		child.queue_free()
	_content = null
	_sky()
	if hole and rebuild:
		build(hole, _rules)


## Draws `on_hole`, replacing whatever was there. `rules`: {cup_radius (the cup drawn to the
## day's size), flag (MinigolfCosmetics.FLAGS)}.
func build(on_hole: MinigolfHole, rules := {}) -> void:
	hole = on_hole
	_rules = rules
	stripe = MinigolfPalette.stripe(hole.course)
	if _content:
		_content.queue_free()
	_content = Node3D.new()
	add_child(_content)
	_movers.clear()
	_spin.clear()
	_taken = []
	cable_cars.clear()
	var ground := KIT.begin()
	var rails := KIT.begin()
	_props = KIT.begin()
	_foliage = KIT.begin()
	_ice_st = KIT.begin()
	_canopy_st = KIT.begin()
	_canopies = 0
	_ice_tiles = 0
	_water_st = KIT.begin()
	_islands(ground)
	_track(ground)
	if bool(_rules.get("icy", false)):
		_frost(ground)
	_rails(rails)
	_bumpers(_props)
	_cup(_props)
	_tee(ground)
	for p in hole.props:
		_prop(String(p[0]), Vector2(p[1], p[2]) * MinigolfHole.CELL)
	_mound_up(ground)
	_landmark_islet(ground)
	_scatter()
	_far_ground = ground
	_build_clouds()
	_content.add_child(_instance(KIT.finish(ground, _material)))
	_content.add_child(_instance(KIT.finish(rails, _material)))
	if _ice_tiles > 0:
		var ice := ShaderMaterial.new()
		ice.shader = ICE
		ice.set_shader_parameter("sheen", colours.ice_sheen)
		ice.set_shader_parameter("glow", colours.ice_glow)
		_content.add_child(_instance(KIT.finish(_ice_st, ice)))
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
	_content.add_child(_instance(KIT.finish(_props, outlined)))
	if _canopies > 0:
		var cloth := KIT.material()
		cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
		cloth.backlight_enabled = true
		cloth.backlight = Color(0.62, 0.6, 0.58)
		LilloMaterials.outlined(cloth, colours.ink, 2.0)
		_content.add_child(_instance(KIT.finish(_canopy_st, cloth)))
	var leaves := ShaderMaterial.new()
	_leaves = leaves
	leaves.shader = FOLIAGE
	leaves.set_shader_parameter("sway", 0.0 if calm else SWAY)
	LilloMaterials.outlined(leaves, colours.ink, 2.0)
	(leaves.next_pass as ShaderMaterial).set_shader_parameter("sway", 0.0 if calm else SWAY)
	_content.add_child(_instance(KIT.finish(_foliage, leaves)))
	_build_movers()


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
	_shapes = shapes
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
		var pool := p - normals[i] * 0.38
		_taken.append([pool, 0.7])
		for s in 10:
			var a0 := TAU * s / 10
			var a1 := TAU * (s + 1) / 10
			_water_vertex(w, Vector3(pool.x, top + 0.012, pool.y), Vector2(0.5, 0.6))
			_water_vertex(w, Vector3(pool.x + cos(a1) * 0.42, top + 0.012, pool.y + sin(a1) * 0.34), Vector2(0.5, 0.6))
			_water_vertex(w, Vector3(pool.x + cos(a0) * 0.42, top + 0.012, pool.y + sin(a0) * 0.34), Vector2(0.5, 0.6))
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


## Frost glints on an icy day: small four-pointed stars lying on the grass, two per cell, placed
## by the hole so they never move between builds.
func _frost(st: SurfaceTool) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(hole.id + "-frost")
	var c := MinigolfHole.CELL
	for key: Vector2i in hole.cells:
		if hole.cells[key].surface != "grass":
			continue
		for n in 2:
			var at := Vector2(key.x * c + random.randf_range(0.3, c - 0.3), key.y * c + random.randf_range(0.3, c - 0.3))
			var y := hole.height_at(at.x, at.y) + 0.012
			var r := random.randf_range(0.07, 0.12)
			var centre := Vector3(at.x, y, at.y)
			for k in 4:
				var d := Vector2.from_angle(k * PI / 2.0 + 0.4)
				var tip := Vector3(d.x, 0, d.y) * r
				var side := Vector3(-d.y, 0, d.x) * r * 0.22
				KIT.tri(st, centre + side, centre + tip, centre - side, Color.WHITE)


## How far `p` is from side `dir` of the cell at (`x0`, `z0`), `c` wide.
static func _towards_edge(p: Vector2, x0: float, z0: float, c: float, dir: String) -> float:
	match dir:
		"N": return p.y - z0
		"S": return z0 + c - p.y
		"W": return p.x - x0
	return x0 + c - p.x


## The track: each cell in half-metre tiles so the mown bands run a metre wide and the grass
## darkens softly towards a rail; sand and ice, boost strips, cliff faces where a level drops. On
## an icy day the grass is frosted; at night an open edge is lit.
func _track(st: SurfaceTool) -> void:
	var frosty := bool(_rules.get("icy", false))
	var night := colours.has("glow")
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
				if frosty and cell.surface == "grass":
					base = base.lerp(colours.ice_sheen, FROST)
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
					# At night an edge with no rail, where the ball falls, is lit instead of shaded.
					var drop := 1.0
					if night:
						for dir in ["N", "S", "W", "E"]:
							if bordered[dir] and hole.open.has("%d,%d,%s" % [key.x, key.y, dir]):
								drop = minf(drop, _towards_edge(p, x0, z0, c, dir) / EDGE)
					if drop < 1.0:
						tints.append(base.lerp(colours.glow, 0.7 * (1.0 - clampf(drop, 0.0, 1.0))))
						continue
					tints.append(base.lerp(shade, 0.85 * (1.0 - clampf(edge, 0.0, 1.0))))
				if cell.surface == "ice":
					KIT.quad4(_ice_st, points[0], points[1], points[2], points[3], tints[0], tints[1], tints[2], tints[3])
					_ice_tiles += 1
				else:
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
## top; a post caps every end of a rail. Interior walls keep the size the ball meets on both
## sides.
func _rails(st: SurfaceTool) -> void:
	var low := hole.lowest_level() * MinigolfHole.LEVEL - 0.05
	var heading := MinigolfCameraRig.tee_heading(hole)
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
		var curb := hole.is_behind_tee(w, heading)
		if curb:
			outer = half
		var start := a - along * half
		var end := b + along * half
		var top_start: float = w.top
		var top_end: float = w.top
		if curb:
			top_start = w.top - MinigolfHole.RAIL_HEIGHT + MinigolfHole.TEE_CURB_HEIGHT - 0.04
			top_end = top_start
		if w.kind == "rail":
			var inside := -side * 0.01
			var h0 := hole.height_at(a.x + along.x * 0.05 + inside.x, a.y + along.y * 0.05 + inside.y)
			var h1 := hole.height_at(b.x - along.x * 0.05 + inside.x, b.y - along.y * 0.05 + inside.y)
			# Along a ramp the rail follows the slope instead of standing as a stepped block.
			if not is_nan(h0) and not is_nan(h1) and absf(h0 - h1) > 0.01:
				top_start = h0 + MinigolfHole.RAIL_HEIGHT
				top_end = h1 + MinigolfHole.RAIL_HEIGHT
		_beam(st, start, end, side, inner, outer, bottom, top_start + 0.04, top_end + 0.04, body, outer_colour, stripe)
		if w.kind != "rail" or curb:
			continue
		# A post caps each end without reaching past where the rail's end meets the ball.
		var middle := (inner + outer) / 2.0
		var back := (outer - inner) / 2.0 + 0.04
		posts.append([start + side * middle + along * back, along, outer - inner, top_start, bottom, start + side * middle])
		posts.append([end + side * middle - along * back, along, outer - inner, top_end, bottom, start + side * middle])
	var placed := []
	for p in posts:
		var merged := false
		for q in placed:
			if (q[0] as Vector2).distance_to(p[0]) < 0.7:
				# Two rails meeting at a corner: the post stands where their middles cross, so it
				# fills the corner without reaching into the play.
				var cross: Variant = Geometry2D.line_intersects_line(q[5], q[1], p[5], p[1])
				q[0] = cross if cross != null and absf((q[1] as Vector2).cross(p[1])) > 0.5 else (q[0] + p[0]) / 2.0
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


## The cup at the day's size (a white lip, a shaded rim, the hole), the player's flag in it and, at
## night, a lamp over it.
func _cup(st: SurfaceTool) -> void:
	var at := hole.to_world(hole.cup)
	var k := float(_rules.get("cup_radius", MinigolfSim.CUP_RADIUS)) / MinigolfSim.CUP_RADIUS
	KIT.cylinder(st, Transform3D(Basis(), at + Vector3(0, 0.004, 0)), 0.34 * k, 0.34 * k, 0.006, 20, colours.white)
	KIT.cylinder(st, Transform3D(Basis(), at + Vector3(0, 0.008, 0)), 0.27 * k, 0.27 * k, 0.004, 20, colours.cup.lightened(0.18))
	KIT.cylinder(st, Transform3D(Basis(), at + Vector3(0, 0.01, 0)), 0.2 * k, 0.2 * k, 0.004, 20, colours.cup)
	_flag = Node3D.new()
	_flag.position = at + Vector3(0.0, 0.0, 0.0)
	_content.add_child(_flag)
	var flag := KIT.begin()
	var cloth: Array = MinigolfPalette.flag(int(_rules.get("flag", 0)))
	KIT.cylinder(flag, Transform3D(Basis(), Vector3(0, 0, 0)), 0.025, 0.025, 1.5, 6, colours.white)
	for side in [[Vector3(0.55, 1.33, 0.0), Vector3(0, 1.15, 0)], [Vector3(0, 1.15, 0), Vector3(0.55, 1.33, 0.0)]]:
		KIT.tri(flag, Vector3(0, 1.48, 0), side[0], side[1], cloth[0])
	# A band by the pole in the flag's second colour, on both faces.
	var band := [Vector3(0.03, 1.47, 0), Vector3(0.15, 1.44, 0), Vector3(0.15, 1.2, 0), Vector3(0.03, 1.16, 0)]
	for face in [[0.004, [0, 1, 2, 0, 2, 3]], [-0.004, [0, 2, 1, 0, 3, 2]]]:
		var lift := Vector3(0, 0, face[0])
		var order: Array = face[1]
		for t in 2:
			KIT.tri(flag, band[order[t * 3]] + lift, band[order[t * 3 + 1]] + lift, band[order[t * 3 + 2]] + lift, cloth[1])
	var m := KIT.material()
	LilloMaterials.outlined(m, colours.ink, 2.0)
	_flag.add_child(_instance(KIT.finish(flag, m)))
	if colours.has("glow"):
		var lamp := OmniLight3D.new()
		lamp.light_color = colours.glow
		lamp.light_energy = 2.2
		lamp.omni_range = 3.2
		lamp.position = at + Vector3(0, 1.0, 0)
		_content.add_child(lamp)
		var ring := StandardMaterial3D.new()
		ring.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.albedo_color = colours.glow
		var glow := KIT.begin()
		var outer := 0.34 * k + 0.07
		# Under the cup's lip, so only a ring of it shows round the cup.
		KIT.cylinder(glow, Transform3D(Basis(), at + Vector3(0, 0.001, 0)), outer, outer, 0.003, 24, colours.glow)
		_content.add_child(_instance(KIT.finish(glow, ring)))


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
		if is_nan(y) and m.has("to"):
			# A sliding gate starts off the track: it stands at the height of its way's middle.
			var middle := (at + Vector2(m.to[0], m.to[1]) * MinigolfHole.CELL) / 2.0
			y = hole.height_at(middle.x, middle.y)
		if is_nan(y):
			y = hole.lowest_level() * MinigolfHole.LEVEL
		if m.kind == "windmill":
			var length := float(m.get("length", 0.8)) * MinigolfHole.CELL * 2.0
			var count := int(m.get("blades", 2))
			# One bar per blade, at the angles mover_segments gives them, so every bar the ball
			# can hit is drawn.
			for i in count:
				var turn := Basis(Vector3.UP, -PI * float(i) / count)
				var lift := 0.02 * i
				KIT.box(st, Transform3D(turn, Vector3(0, 0.22 + lift, 0)), Vector3(length, 0.16, 0.18), colours.wall)
				KIT.box(st, Transform3D(turn, Vector3(0, 0.32 + lift, 0)), Vector3(length * 0.9, 0.05, 0.2), stripe)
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


## The flag hops and spins when the ball drops.
func celebrate() -> void:
	if _flag == null:
		return
	var base := _flag.position
	var tw := _flag.create_tween()
	tw.tween_property(_flag, "position", base + Vector3(0, 0.45, 0), 0.18).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(_flag, "rotation:y", _flag.rotation.y + TAU, 0.5)
	tw.tween_property(_flag, "position", base, 0.32).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BOUNCE)


## The flag rattles in its cup when the ball lips out.
func rattle() -> void:
	if _flag == null:
		return
	var tw := _flag.create_tween()
	for k in 4:
		tw.tween_property(_flag, "rotation:z", 0.09 * (1.0 if k % 2 == 0 else -1.0) * (1.0 - k * 0.2), 0.05)
	tw.tween_property(_flag, "rotation:z", 0.0, 0.05)


func _process(delta: float) -> void:
	_time += delta
	if _flag and not calm:
		_flag.rotation.y = sin(_time * 1.6) * 0.25
	if _clouds:
		_clouds.position.x = fmod(_time * 0.25, 30.0) - 15.0 if not calm else 0.0
	if _balloon and not calm:
		_balloon.position.y = 6.0 + sin(_time * 0.4) * 0.6
	if not calm:
		for s in _spin:
			(s[0] as Node3D).rotate_object_local(s[1], s[2] * delta)




## The sea of clouds below the islet: a deep layer of puffy clusters drifting, a few nearer ones
## for depth, far islets each with a tree, and a hot-air balloon.
func _build_clouds() -> void:
	var centre := hole.bounds().get_center()
	var low := hole.lowest_level() * MinigolfHole.LEVEL
	_clouds = Node3D.new()
	_content.add_child(_clouds)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var random := RandomNumberGenerator.new()
	random.seed = hash(hole.id)
	for i in 118:
		var angle := random.randf() * TAU
		var near := i >= 110
		var dist := random.randf_range(20.0, 34.0) if near else sqrt(random.randf()) * 50.0 + 8.0
		var at := centre + Vector2(cos(angle), sin(angle)) * dist
		var y := low - (random.randf_range(4.5, 6.0) if near else random.randf_range(9.0, 10.5))
		_cloud(st, Vector3(at.x, y, at.y), random.randf_range(1.2, 2.0), 4 if dist > 34.0 else 6, random)
	var material := ShaderMaterial.new()
	material.shader = CLOUD
	material.set_shader_parameter("top", colours.cloud)
	material.set_shader_parameter("shade", colours.cloud_shade)
	material.set_shader_parameter("rim", colours.cloud_rim)
	var mesh := st.commit()
	mesh.surface_set_material(0, material)
	var node := _instance(mesh)
	# The puffs are spread out by the shader, beyond the corners the mesh's box knows.
	node.extra_cull_margin = 5.0
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_clouds.add_child(node)
	# The blanket the puffs float on, so gaps between them read as cloud, not sky.
	var floor_st := KIT.begin()
	var floor_y := low - 9.6
	for k in 24:
		var a0 := TAU * k / 24.0
		var a1 := TAU * (k + 1) / 24.0
		KIT.tri_facing(floor_st, Vector3(centre.x, floor_y, centre.y),
			Vector3(centre.x + cos(a0) * 90.0, floor_y, centre.y + sin(a0) * 90.0),
			Vector3(centre.x + cos(a1) * 90.0, floor_y, centre.y + sin(a1) * 90.0), colours.cloud_shade, Vector3.UP)
	var blanket := StandardMaterial3D.new()
	blanket.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blanket.albedo_color = colours.cloud_shade.lerp(colours.deep_sky, 0.45)
	var floor_node := _instance(KIT.finish(floor_st, blanket))
	floor_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_clouds.add_child(floor_node)
	for i in 4:
		var angle := TAU * (i + random.randf() * 0.6) / 4.0
		var at := centre + Vector2(cos(angle), sin(angle)) * random.randf_range(30.0, 40.0)
		var top := low - random.randf_range(3.0, 6.0)
		var circle := _rounded(Rect2(at - Vector2.ONE * 0.2, Vector2.ONE * 0.4), random.randf_range(1.3, 2.3))
		_islet(_far_ground, _smooth(circle, 2), top, 2)
		_tree(_foliage, Vector3(at.x, top, at.y), random.randf_range(0.8, 1.1), random.randi() % 3 == 0)
	_balloon = Node3D.new()
	var b := KIT.begin()
	for k in 10:
		var colour: Color = colours.accent if k % 2 == 0 else colours.white
		var a0 := TAU * k / 10.0
		var a1 := TAU * (k + 1) / 10.0
		for r in 6:
			var v0 := PI * r / 6.0
			var v1 := PI * (r + 1) / 6.0
			var p := func(u: float, v: float) -> Vector3:
				return Vector3(sin(v) * cos(u) * 1.1, 1.3 + cos(v) * 1.25 - (0.35 if v > PI * 0.6 else 0.0) * (v - PI * 0.6), sin(v) * sin(u) * 1.1)
			KIT.face(b, p.call(a0, v0), p.call(a1, v0), p.call(a1, v1), p.call(a0, v1), colour,
				Vector3(cos((a0 + a1) / 2.0), 0.3, sin((a0 + a1) / 2.0)))
	KIT.box(b, Transform3D(Basis(), Vector3(0, -0.45, 0)), Vector3(0.5, 0.38, 0.5), colours.trunk)
	var balloon_material := KIT.material()
	LilloMaterials.outlined(balloon_material, colours.ink, 1.5)
	_balloon.add_child(_instance(KIT.finish(b, balloon_material)))
	_balloon.position = Vector3(centre.x + 14.0, 6.0, centre.y - 12.0)
	_content.add_child(_balloon)


## One cloud: a big puff with smaller ones round it, their bottoms near one level so the
## underside reads flat and soft.
func _cloud(st: SurfaceTool, at: Vector3, size: float, lobes: int, random: RandomNumberGenerator) -> void:
	for k in lobes:
		var r := (random.randf_range(1.6, 2.1) if k == 0 else random.randf_range(0.9, 1.5)) * size
		var angle := random.randf() * TAU
		var spread := 0.0 if k == 0 else random.randf_range(1.2, 2.3) * size
		var offset := Vector3(cos(angle) * spread * 1.3, r * 0.55, sin(angle) * spread)
		_puff(st, at + offset, r, 0.85)


## One puff for the cloud shader: a quad whose corners all sit at `centre`, spread by the shader.
static func _puff(st: SurfaceTool, centre: Vector3, radius: float, squash: float) -> void:
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		st.set_uv(corner)
		st.set_uv2(Vector2(radius, squash))
		st.add_vertex(centre)


# --- Props and landmarks ------------------------------------------------------------------------

## Decoration from the hole's data by kind at a point in metres, on whatever ground is there,
## turned to face the track.
func _prop(kind: String, at: Vector2) -> void:
	var y := hole.height_at(at.x, at.y)
	if is_nan(y):
		y = _ground_at(at)
	var base := Vector3(at.x, y, at.y)
	# Decoration on the near side the overview looks over would fill the foreground; the hole's
	# landmarks always stand.
	if kind in ["tree", "pine", "palm", "parasol", "rock", "flowers"] and _in_overview_cone(at) \
			and _distance_to_track(at) > 0.2:
		return
	var towards := _facing_point() - at
	var xf := Transform3D(Basis(Vector3.UP, atan2(towards.x, towards.y)), base)
	_taken.append([at, 1.0])
	match kind:
		"tree": _tree(_foliage, base, 1.0, int(absf(at.x * 7.0 + at.y * 3.0)) % 3 == 0)
		"pine": _pine(_foliage, base, 1.0)
		"palm": _palm(_foliage, base, 1.0)
		"rock": _rock(base, 1.0, hash(at))
		"flowers": _flowers(base, hash(at))
		"parasol": _parasol(xf)
		"buoy":
			KIT.ball(_props, Transform3D(Basis(), base + Vector3(0, 0.3, 0)), 0.32, 4, 8, colours.white)
			KIT.cylinder(_props, Transform3D(Basis(), base + Vector3(0, 0.2, 0)), 0.33, 0.33, 0.16, 8, stripe)
		_: _landmark(kind, xf)


## A landmark by kind, `xf` placing its foot (its front along local +z).
func _landmark(kind: String, xf: Transform3D) -> void:
	match kind:
		"windmill", "windmill_house": _windmill_house(xf)
		"lighthouse": _lighthouse(xf)
		"beach_bar": _beach_bar(xf)
		"bandstand": _bandstand(xf)
		"cable_car": _cable_car(xf)
		"fountain": _fountain(xf)


func _piece(xf: Transform3D, at: Vector3, turn := Basis()) -> Transform3D:
	return xf * Transform3D(turn, at)


func _tree(st: SurfaceTool, base: Vector3, size: float, blossom: bool) -> void:
	var trunk := Color(colours.trunk, 0.0)
	KIT.cylinder(st, Transform3D(Basis(), base), 0.15 * size, 0.1 * size, 0.95 * size, 6, trunk)
	var leaf: Color = colours.blossom if blossom else colours.tree
	var dark: Color = colours.blossom.darkened(0.12) if blossom else colours.tree_dark
	KIT.ball(st, Transform3D(Basis(), base + Vector3(0, 1.35, 0) * size), 0.72 * size, 3, 7, leaf, 0.92, 0.1)
	KIT.ball(st, Transform3D(Basis(Vector3.UP, 0.6), base + Vector3(0.42, 1.05, 0.18) * size), 0.46 * size, 3, 6, dark, 0.9)
	KIT.ball(st, Transform3D(Basis(Vector3.UP, 1.3), base + Vector3(-0.36, 1.12, -0.22) * size), 0.42 * size, 3, 6, dark, 0.9)
	KIT.ball(st, Transform3D(Basis(), base + Vector3(0.05, 1.85, 0.05) * size), 0.36 * size, 3, 6, leaf.lightened(0.08), 0.9)


func _pine(st: SurfaceTool, base: Vector3, size: float) -> void:
	KIT.cylinder(st, Transform3D(Basis(), base), 0.12 * size, 0.09 * size, 0.55 * size, 6, Color(colours.trunk, 0.0))
	for i in 3:
		var at := base + Vector3(0, 0.45 + i * 0.5, 0) * size
		KIT.cylinder(st, Transform3D(Basis(Vector3.UP, i * 0.5), at), (0.78 - i * 0.18) * size, 0.0, 0.9 * size, 7,
			colours.tree_dark if i % 2 == 0 else colours.tree)
	if hole.course == 2:
		KIT.cylinder(st, Transform3D(Basis(), base + Vector3(0, 1.82, 0) * size), 0.22 * size, 0.0, 0.42 * size, 7, colours.white)


func _palm(st: SurfaceTool, base: Vector3, size: float) -> void:
	var top := base + Vector3(0.3, 2.0, 0) * size
	for i in 6:
		var a := base.lerp(top, i / 6.0) + Vector3(sin(i * 0.5) * 0.06, 0, 0) * size
		KIT.cylinder(st, Transform3D(Basis(), a), (0.13 - i * 0.012) * size, (0.12 - i * 0.012) * size, 0.36 * size, 6,
			Color(colours.trunk.lightened(0.12 * (i % 2)), 0.0))
	for i in 7:
		var angle := TAU * i / 7 + 0.3
		var d := Vector3(cos(angle), 0, sin(angle))
		var side := d.cross(Vector3.UP) * 0.22 * size
		var mid := top + d * 0.6 * size + Vector3(0, 0.12, 0) * size
		var tip := top + d * 1.25 * size - Vector3(0, 0.45, 0) * size
		var colour: Color = colours.tree if i % 2 == 0 else colours.tree_dark
		KIT.tri_facing(st, top, mid + side, mid - side, colour, Vector3.UP)
		KIT.tri_facing(st, mid + side, tip, mid - side, colour, Vector3.UP)
		KIT.tri_facing(st, top, mid - side, mid + side, colour.darkened(0.15), Vector3.DOWN)
		KIT.tri_facing(st, mid - side, tip, mid + side, colour.darkened(0.15), Vector3.DOWN)
	KIT.ball(st, Transform3D(Basis(), top - Vector3(0, 0.08, 0)), 0.16 * size, 2, 5, Color(colours.trunk, 0.0))


func _bush(base: Vector3, size: float, seed: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed
	for k in 3:
		var offset := Vector3(random.randf_range(-0.3, 0.3), 0.0, random.randf_range(-0.3, 0.3)) * size
		var colour: Color = colours.tree if k % 2 == 0 else colours.tree_dark
		KIT.ball(_foliage, Transform3D(Basis(Vector3.UP, k), base + offset + Vector3(0, 0.22, 0) * size),
			random.randf_range(0.28, 0.4) * size, 3, 6, Color(colour, 0.35), 0.85, 0.08)


func _rock(base: Vector3, size: float, seed: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed
	for k in random.randi_range(2, 3):
		var r := random.randf_range(0.22, 0.42) * size * (1.4 if k == 0 else 1.0)
		var offset := Vector3(random.randf_range(-0.35, 0.35), 0.0, random.randf_range(-0.35, 0.35)) * size * (0.0 if k == 0 else 1.0)
		var turn := Basis(Vector3.UP, random.randf() * TAU) * Basis(Vector3.RIGHT, random.randf_range(-0.3, 0.3))
		KIT.ball(_props, Transform3D(turn, base + offset + Vector3(0, r * 0.45, 0)), r, 3, 5,
			colours.rock.lerp(colours.rock.darkened(0.15), random.randf()), 0.72, 0.12)


func _flowers(base: Vector3, seed: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed
	var petals := [colours.blossom, colours.white, colours.gold]
	for k in 5:
		var p := base + Vector3(random.randf_range(-0.45, 0.45), 0.0, random.randf_range(-0.45, 0.45))
		KIT.cylinder(_foliage, Transform3D(Basis(), p), 0.05, 0.0, 0.28, 4, Color(colours.grass_light, 0.0))
		KIT.ball(_foliage, Transform3D(Basis(), p + Vector3(0, 0.26, 0)), 0.09, 2, 5,
			Color(petals[k % petals.size()], 0.25))


func _parasol(xf: Transform3D) -> void:
	KIT.cylinder(_props, _piece(xf, Vector3.ZERO), 0.04, 0.04, 1.7, 5, colours.white)
	for i in 8:
		var a0 := TAU * i / 8
		var a1 := TAU * (i + 1) / 8
		var top := xf * Vector3(0, 1.95, 0)
		var b := xf * Vector3(cos(a1) * 1.0, 1.5, sin(a1) * 1.0)
		var c := xf * Vector3(cos(a0) * 1.0, 1.5, sin(a0) * 1.0)
		KIT.tri_facing(_canopy_st, top, b, c, stripe if i % 2 == 0 else colours.white, Vector3.UP)
	_canopies += 1


## The whitewashed windmill: a round tower with a red cap and four sails turning on its front.
func _windmill_house(xf: Transform3D) -> void:
	KIT.cylinder(_props, _piece(xf, Vector3(0, -0.1, 0)), 0.78, 0.6, 2.1, 12, colours.white)
	KIT.cylinder(_props, _piece(xf, Vector3(0, -0.1, 0)), 0.8, 0.79, 0.25, 12, stripe)
	KIT.cylinder(_props, _piece(xf, Vector3(0, 1.95, 0)), 0.72, 0.0, 0.9, 12, colours.roof)
	KIT.box(_props, _piece(xf, Vector3(0, 0.38, 0.66)), Vector3(0.36, 0.62, 0.08), colours.ink)
	KIT.box(_props, _piece(xf, Vector3(0, 1.25, 0.6)), Vector3(0.22, 0.26, 0.06), colours.sky)
	var hub := Node3D.new()
	hub.transform = _piece(xf, Vector3(0, 1.85, 0.72))
	var sails := KIT.begin()
	KIT.cylinder(sails, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO), 0.12, 0.1, 0.16, 8, colours.trunk)
	for i in 4:
		var turn := Basis(Vector3.BACK, TAU * i / 4.0)
		KIT.box(sails, Transform3D(turn, turn * Vector3(0.65, 0, 0.12)), Vector3(1.2, 0.05, 0.04), colours.trunk)
		KIT.box(sails, Transform3D(turn, turn * Vector3(0.78, 0.13, 0.12)), Vector3(0.95, 0.26, 0.025), colours.wall)
	var material := KIT.material()
	LilloMaterials.outlined(material, colours.ink, 2.0)
	hub.add_child(_instance(KIT.finish(sails, material)))
	_content.add_child(hub)
	_spin.append([hub, Vector3.BACK, 0.9])


## The striped lighthouse with a lamp that turns (and shines a beam at dusk).
func _lighthouse(xf: Transform3D) -> void:
	for i in 5:
		KIT.cylinder(_props, _piece(xf, Vector3(0, i * 0.5, 0)), 0.75 - i * 0.07, 0.68 - i * 0.07, 0.5, 12,
			stripe if i % 2 == 1 else colours.white)
	KIT.cylinder(_props, _piece(xf, Vector3(0, 2.5, 0)), 0.5, 0.5, 0.06, 12, colours.ink)
	KIT.cylinder(_props, _piece(xf, Vector3(0, 2.98, 0)), 0.55, 0.0, 0.5, 12, colours.roof)
	var lamp := Node3D.new()
	lamp.transform = _piece(xf, Vector3(0, 2.56, 0))
	var st := KIT.begin()
	KIT.cylinder(st, Transform3D(), 0.4, 0.4, 0.42, 10, colours.lamp)
	KIT.box(st, Transform3D(Basis(), Vector3(-0.3, 0.21, 0)), Vector3(0.22, 0.44, 0.5), colours.ink)
	var glow := KIT.material(0.4)
	glow.emission_enabled = true
	glow.emission = colours.lamp
	glow.emission_energy_multiplier = 0.4 + colours.lamp_energy
	lamp.add_child(_instance(KIT.finish(st, glow)))
	if colours.lamp_energy > 0.0:
		var beam := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.15
		cone.bottom_radius = 1.4
		cone.height = 6.0
		cone.radial_segments = 8
		cone.rings = 6
		cone.cap_top = false
		cone.cap_bottom = false
		beam.mesh = cone
		# Added light that fades away from the lamp: an alpha-blended cone was drawn as a solid
		# wedge over the sky and clouds.
		var light := ShaderMaterial.new()
		light.shader = BEAM
		light.set_shader_parameter("colour", colours.lamp)
		light.set_shader_parameter("half_length", cone.height / 2.0)
		beam.material_override = light
		beam.transform = Transform3D(Basis(Vector3.FORWARD, PI / 2.0), Vector3(3.2, 0.21, 0))
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lamp.add_child(beam)
	_content.add_child(lamp)
	_spin.append([lamp, Vector3.UP, 1.2])


func _beach_bar(xf: Transform3D) -> void:
	KIT.box(_props, _piece(xf, Vector3(0, 0.45, 0)), Vector3(1.6, 0.9, 1.0), colours.wall)
	KIT.box(_props, _piece(xf, Vector3(0, 0.95, 0.52)), Vector3(1.7, 0.08, 0.12), colours.trunk)
	for x in [-0.75, 0.75]:
		for z in [-0.45, 0.6]:
			KIT.cylinder(_props, _piece(xf, Vector3(x, 0.9, z)), 0.05, 0.05, 0.7, 5, colours.trunk)
	for k in 6:
		var x := -0.85 + k * 0.34
		KIT.box(_props, _piece(xf, Vector3(x, 1.68, 0.1), Basis(Vector3.RIGHT, 0.25)), Vector3(0.34, 0.08, 1.5),
			stripe if k % 2 == 0 else colours.white)
	for x in [-0.45, 0.0, 0.45]:
		KIT.cylinder(_props, _piece(xf, Vector3(x, 0.0, 0.85)), 0.06, 0.06, 0.5, 5, colours.trunk)
		KIT.cylinder(_props, _piece(xf, Vector3(x, 0.5, 0.85)), 0.16, 0.16, 0.06, 8, colours.white)


func _bandstand(xf: Transform3D) -> void:
	KIT.cylinder(_props, _piece(xf, Vector3.ZERO), 1.0, 1.0, 0.25, 12, colours.wall)
	for i in 6:
		var a := TAU * i / 6
		KIT.cylinder(_props, _piece(xf, Vector3(cos(a) * 0.82, 0.25, sin(a) * 0.82)), 0.05, 0.05, 1.05, 5, colours.white)
	KIT.cylinder(_props, _piece(xf, Vector3(0, 1.3, 0)), 1.15, 1.1, 0.1, 12, colours.white)
	for i in 12:
		var a0 := TAU * i / 12
		var a1 := TAU * (i + 1) / 12
		KIT.tri_facing(_canopy_st, xf * Vector3(0, 2.0, 0), xf * Vector3(cos(a0) * 1.12, 1.4, sin(a0) * 1.12),
			xf * Vector3(cos(a1) * 1.12, 1.4, sin(a1) * 1.12), stripe if i % 2 == 0 else colours.white,
			xf.basis * Vector3(cos(a0 + 0.26), 0.8, sin(a0 + 0.26)))
	_canopies += 1
	KIT.ball(_props, _piece(xf, Vector3(0, 2.05, 0)), 0.1, 2, 5, colours.gold)


## A tiled fountain: an octagonal basin, blue tiles, a column and a spout.
func _fountain(xf: Transform3D) -> void:
	KIT.cylinder(_props, _piece(xf, Vector3.ZERO), 1.05, 1.0, 0.4, 8, colours.white)
	KIT.cylinder(_props, _piece(xf, Vector3(0, 0.25, 0)), 1.06, 1.06, 0.1, 8, stripe)
	KIT.cylinder(_props, _piece(xf, Vector3(0, 0.36, 0)), 0.88, 0.88, 0.02, 8, colours.water)
	KIT.cylinder(_props, _piece(xf, Vector3(0, 0.3, 0)), 0.16, 0.12, 0.85, 8, colours.white)
	KIT.cylinder(_props, _piece(xf, Vector3(0, 1.15, 0)), 0.42, 0.42, 0.08, 8, colours.white)
	KIT.cylinder(_props, _piece(xf, Vector3(0, 1.23, 0)), 0.36, 0.36, 0.02, 8, colours.water)
	KIT.ball(_props, _piece(xf, Vector3(0, 1.42, 0)), 0.12, 3, 6, colours.foam, 1.6)


## The Sierra's cable car: a short pylon, its cable running straight away from the hole and down
## into the clouds (never across the view of the track), a cabin hanging on it.
func _cable_car(xf: Transform3D) -> void:
	var middle := hole.bounds().get_center()
	var away := Vector2(xf.origin.x, xf.origin.z) - middle
	away = away.normalized() if away.length() > 0.1 else Vector2(1, 0)
	var size := xf.basis.get_scale().x
	var turn := Basis(Vector3.UP, atan2(-away.y, away.x)).scaled(Vector3.ONE * size)
	var foot := Transform3D(turn, xf.origin)
	# Painted steel a shade under the rails' white: it stays part of the scene at dusk instead of a dark slab.
	var steel: Color = colours.white.lerp(colours.ink, 0.22)
	# Chunky legs splayed at the foot, braced, on a concrete plinth, so the pylon reads at a glance.
	KIT.box(_props, _piece(foot, Vector3(0, 0.12, 0)), Vector3(0.7, 0.24, 1.0), colours.wall, colours.wall.lightened(0.1))
	for z in [-0.32, 0.32]:
		KIT.box(_props, _piece(foot, Vector3(0, 1.35, z), Basis(Vector3.RIGHT, z * 0.25)), Vector3(0.24, 2.6, 0.24), steel)
	for y in [0.9, 1.8]:
		KIT.box(_props, _piece(foot, Vector3(0, y, 0)), Vector3(0.16, 0.16, 0.7 - y * 0.12), stripe)
	KIT.box(_props, _piece(foot, Vector3(0.3, 2.68, 0)), Vector3(1.0, 0.22, 0.4), steel)
	KIT.ball(_props, _piece(foot, Vector3(0.6, 2.82, 0)), 0.13, 3, 6, stripe)
	var top := Vector3(0.6, 2.7, 0)
	var end := Vector3(9.0, -2.5, 0)
	var length := top.distance_to(end)
	var tilt := Basis(Vector3.BACK, atan2(end.y - top.y, end.x - top.x) - PI / 2.0)
	KIT.cylinder(_props, _piece(foot, top, tilt), 0.025, 0.025, length, 4, colours.ink)
	var hang := top.lerp(end, 0.24)
	var cabin := _piece(foot, hang - Vector3(0, 0.85, 0))
	KIT.cylinder(_props, cabin * Transform3D(Basis(), Vector3(0, 0.38, 0)), 0.03, 0.03, 0.5, 4, colours.ink)
	KIT.box(_props, cabin, Vector3(0.85, 0.9, 1.05), stripe, colours.white)
	KIT.box(_props, cabin * Transform3D(Basis(), Vector3(0.38, 0.08, 0)), Vector3(0.02, 0.32, 0.75), colours.sky)
	KIT.box(_props, cabin * Transform3D(Basis(), Vector3(-0.38, 0.08, 0)), Vector3(0.02, 0.32, 0.75), colours.sky)
	var outline := PackedVector3Array()
	for x in [-0.35, 0.35]:
		for z in [-0.5, 0.5]:
			outline.append(foot * Vector3(x, 0, z))
	for z in [-0.2, 0.2]:
		outline.append(foot * Vector3(-0.2, 2.8, z))
		outline.append(foot * Vector3(0.8, 2.95, z))
	for x in [-0.43, 0.43]:
		for y in [-0.45, 0.45]:
			for z in [-0.53, 0.53]:
				outline.append(cabin * Vector3(x, y, z))
	cable_cars.append(outline)


## The course's landmark on its own islet beyond the cup, off to one side so the flag stays clear,
## joined by a stone aqueduct when close: the hole's silhouette in a screenshot.
func _landmark_islet(ground: SurfaceTool) -> void:
	var present := {}
	for p in hole.props:
		present[String(p[0])] = true
	var choices: Array = LANDMARKS[clampi(hole.course, 0, LANDMARKS.size() - 1)]
	var kind: String = choices[(hole.number - 1) % choices.size()]
	for k in choices.size():
		if not present.has(kind):
			break
		kind = choices[(hole.number + k) % choices.size()]
	var tee := Vector2(hole.tee) * MinigolfHole.CELL
	var cup := Vector2(hole.cup) * MinigolfHole.CELL
	var dir := (cup - tee).normalized() if cup.distance_to(tee) > 0.5 else Vector2(0, -1)
	var reach := -INF
	for key in hole.cells:
		reach = maxf(reach, ((Vector2(key) + Vector2(0.5, 0.5)) * MinigolfHole.CELL).dot(dir) + MinigolfHole.CELL / 2.0)
	var side := 1.0 if hole.number % 2 == 0 else -1.0
	var at := cup + dir * (reach - cup.dot(dir) + RIM + 3.4) + dir.orthogonal() * side * 2.6
	while _distance_to_track(at) < RIM + 3.0:
		at += dir * 0.5
	var top := hole.lowest_level() * MinigolfHole.LEVEL - 0.03 + 0.3
	var circle := _smooth(_rounded(Rect2(at - Vector2.ONE * 0.3, Vector2.ONE * 0.6), 1.9), 2)
	_falls += _islet(ground, circle, top, _falls)
	var towards := _facing_point() - at
	_landmark(kind, Transform3D(Basis(Vector3.UP, atan2(towards.x, towards.y)).scaled(Vector3.ONE * 1.35), Vector3(at.x, top, at.y)))
	_taken.append([at, 2.2])
	for k in 2:
		var a := TAU * (k * 0.37 + 0.6) * side
		var p := at + Vector2(cos(a), sin(a)) * 1.55
		if k == 0:
			_bush(Vector3(p.x, top, p.y), 1.0, hash(p))
		else:
			_flowers(Vector3(p.x, top, p.y), hash(p))
	_aqueduct(at, top)


## Arches of sandstone from the main islet's rim to the landmark's islet.
func _aqueduct(to: Vector2, top_there: float) -> void:
	var best := Vector2.ZERO
	var nearest := INF
	for shape: PackedVector2Array in _shapes:
		for p in shape:
			var d := p.distance_to(to)
			if d < nearest:
				nearest = d
				best = p
	if nearest > 7.5:
		return
	var dir := (to - best).normalized()
	var start := best - dir * 0.6
	var end := to - dir * 1.4
	var length := start.distance_to(end)
	var top := hole.lowest_level() * MinigolfHole.LEVEL - 0.03
	var spans := maxi(2, int(round(length / 1.5)))
	var xf := Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.y)), Vector3(start.x, 0, start.y))
	var deck_top := maxf(top, top_there) + 0.02
	KIT.box(_props, xf * Transform3D(Basis(), Vector3(0, deck_top - 0.12, length / 2.0)), Vector3(0.9, 0.24, length), colours.wall,
		colours.wall.lightened(0.1))
	for side in [-0.5, 0.5]:
		KIT.box(_props, xf * Transform3D(Basis(), Vector3(side * 0.82, deck_top + 0.1, length / 2.0)), Vector3(0.1, 0.2, length), colours.rail)
	var pier := 0.32
	var span := length / spans
	for k in spans + 1:
		var z := k * span
		KIT.box(_props, xf * Transform3D(Basis(), Vector3(0, deck_top - 1.6, z)), Vector3(0.8, 2.8, pier), colours.wall)
	for k in spans:
		var z0 := k * span + pier / 2.0
		var z1 := (k + 1) * span - pier / 2.0
		var radius := (z1 - z0) / 2.0
		var mid := (z0 + z1) / 2.0
		var spring := deck_top - 0.24 - radius - 0.05
		for i in 8:
			var a0 := PI * i / 8.0
			var a1 := PI * (i + 1) / 8.0
			for x in [-0.4, 0.4]:
				var p0 := xf * Vector3(x, spring + sin(a0) * radius, mid - cos(a0) * radius)
				var p1 := xf * Vector3(x, spring + sin(a1) * radius, mid - cos(a1) * radius)
				var q0 := xf * Vector3(x, deck_top - 0.2, mid - cos(a0) * radius)
				var q1 := xf * Vector3(x, deck_top - 0.2, mid - cos(a1) * radius)
				KIT.face(_props, p0, p1, q1, q0, colours.wall, xf.basis * Vector3(x, 0, 0))
			var u0 := xf * Vector3(-0.4, spring + sin(a0) * radius, mid - cos(a0) * radius)
			var u1 := xf * Vector3(-0.4, spring + sin(a1) * radius, mid - cos(a1) * radius)
			var v0 := xf * Vector3(0.4, spring + sin(a0) * radius, mid - cos(a0) * radius)
			var v1 := xf * Vector3(0.4, spring + sin(a1) * radius, mid - cos(a1) * radius)
			KIT.face(_props, u0, u1, v1, v0, colours.wall.darkened(0.15), Vector3.DOWN)


## Where landmarks turn their fronts: a little behind the tee, where the camera starts.
func _facing_point() -> Vector2:
	var tee := Vector2(hole.tee) * MinigolfHole.CELL
	var cup := Vector2(hole.cup) * MinigolfHole.CELL
	return tee - (cup - tee).normalized() * 6.0 if cup.distance_to(tee) > 0.5 else tee


func _distance_to_track(p: Vector2) -> float:
	var nearest := INF
	for key in hole.cells:
		var r := _cell_rect(key)
		var q := Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y))
		nearest = minf(nearest, p.distance_to(q))
	return nearest


## Trees, bushes, rocks and flowers scattered over the islet's grass from the hole's id, kept clear
## of the track, the props and the pools; trees stand back from the rails so they never hide the
## ball, and each course has its own mix. A fence along a stretch of the rim in the Meadow and the
## Sierra.
func _scatter() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(hole.id + "scatter")
	var placed := 0
	var tee := Vector2(hole.tee) * MinigolfHole.CELL
	var ahead := (Vector2(hole.cup) * MinigolfHole.CELL - tee).normalized()
	for shape: PackedVector2Array in _shapes:
		var low := Vector2(INF, INF)
		var high := -low
		for p in shape:
			low = low.min(p)
			high = high.max(p)
		var top := hole.lowest_level() * MinigolfHole.LEVEL - 0.03
		var z := low.y + 0.6
		while z < high.y and placed < 34:
			var x := low.x + 0.6
			while x < high.x and placed < 34:
				var p := Vector2(x, z) + Vector2(random.randf_range(-0.5, 0.5), random.randf_range(-0.5, 0.5))
				x += 1.5
				if not Geometry2D.is_point_in_polygon(p, shape) or _rim_distance(p, shape) < 0.55:
					continue
				var clear := _distance_to_track(p)
				if clear < 0.75 or _taken.any(func(t: Array) -> bool: return (t[0] as Vector2).distance_to(p) < t[1] + 0.6):
					continue
				if random.randf() < 0.3:
					continue
				var base := Vector3(p.x, _ground_at(p), p.y)
				var roll := random.randf()
				# Behind the tee the camera looks over the grass: only low things there.
				if (p - tee).dot(ahead) < 0.5:
					_flowers(base, random.randi())
					_taken.append([p, 0.4])
					placed += 1
					continue
				var tall := clear > 1.25 and not _in_overview_cone(p)
				match hole.course:
					0:
						if tall and roll < 0.4: _tree(_foliage, base, random.randf_range(0.75, 1.0), random.randf() < 0.35)
						elif roll < 0.6: _bush(base, random.randf_range(0.8, 1.1), random.randi())
						elif roll < 0.85: _flowers(base, random.randi())
						else: _rock(base, 0.7, random.randi())
					1:
						if tall and roll < 0.35: _palm(_foliage, base, random.randf_range(0.8, 1.05))
						elif roll < 0.6: _rock(base, random.randf_range(0.6, 0.9), random.randi())
						elif roll < 0.8: _flowers(base, random.randi())
						else: _bush(base, 0.8, random.randi())
					_:
						if tall and roll < 0.45: _pine(_foliage, base, random.randf_range(0.8, 1.1))
						elif roll < 0.75: _rock(base, random.randf_range(0.7, 1.1), random.randi())
						else: _bush(base, 0.9, random.randi())
				_taken.append([p, 0.4])
				placed += 1
			z += 1.3
	if hole.course != 1 and not _shapes.is_empty():
		_fence(_shapes[0], random)


## Gentle mounds on the islet's grass from the hole's id, each clear of the track, its rails and
## the rim, so the ground rolls a little but never under the play.
func _mound_up(st: SurfaceTool) -> void:
	_mounds = []
	var random := RandomNumberGenerator.new()
	random.seed = hash(hole.id + "mounds")
	var top := hole.lowest_level() * MinigolfHole.LEVEL - 0.03
	for shape: PackedVector2Array in _shapes:
		var low := Vector2(INF, INF)
		var high := -low
		for p in shape:
			low = low.min(p)
			high = high.max(p)
		for attempt in 120:
			if _mounds.size() >= 12:
				break
			var p := Vector2(random.randf_range(low.x, high.x), random.randf_range(low.y, high.y))
			var r := random.randf_range(0.6, 1.5)
			if not Geometry2D.is_point_in_polygon(p, shape) or _rim_distance(p, shape) < r + 0.05:
				continue
			if _distance_to_track(p) < r + 0.45 or _taken.any(func(t: Array) -> bool: return (t[0] as Vector2).distance_to(p) < t[1] + r):
				continue
			var height := random.randf_range(0.3, 0.5) * minf(r, 1.2)
			_mounds.append([p, r, height])
			_mound(st, Vector3(p.x, top - 0.02, p.y), r, height + 0.02, random.randf() * TAU)


## A low faceted dome of grass, lighter on top.
func _mound(st: SurfaceTool, base: Vector3, radius: float, height: float, turn: float) -> void:
	var rings := 3
	var sides := 11
	var point := func(k: int, ring: int) -> Vector3:
		var v := PI / 2.0 * ring / rings
		var u := TAU * k / sides + turn
		return base + Vector3(cos(u) * cos(v) * radius, sin(v) * height, sin(u) * cos(v) * radius)
	for ring in rings:
		var colour: Color = colours.grass.lerp(colours.grass_light, float(ring) / (rings - 1))
		for k in sides:
			var a: Vector3 = point.call(k, ring)
			var b: Vector3 = point.call(k + 1, ring)
			var c: Vector3 = point.call(k + 1, ring + 1)
			var d: Vector3 = point.call(k, ring + 1)
			var out := (a + b) / 2.0 - base
			if ring == rings - 1:
				KIT.tri_facing(st, a, b, c, colour, Vector3.UP)
			else:
				KIT.face(st, a, b, c, d, colour, Vector3(out.x, 0.6, out.z))


## The grass height at a point on the islet, mounds included.
func _ground_at(p: Vector2) -> float:
	var y := hole.lowest_level() * MinigolfHole.LEVEL - 0.03
	var lift := 0.0
	for m in _mounds:
		var d := p.distance_to(m[0]) / float(m[1])
		if d < 1.0:
			lift = maxf(lift, float(m[2]) * sqrt(1.0 - d * d))
	return y + lift


## True on the near side of the islet the overview camera looks over, upright (behind the tee)
## or sideways: tall things there would fill the foreground of the menus and cards.
func _in_overview_cone(p: Vector2) -> bool:
	var middle := hole.bounds().get_center()
	var v := p - middle
	if v.length() < 0.1:
		return false
	var yaw := MinigolfCameraRig.overview_yaw(hole)
	for turn in [0.0, MinigolfCameraRig.sideways_turn(hole)]:
		var eye := Vector2(sin(yaw + turn), cos(yaw + turn))
		if v.normalized().dot(eye) > cos(deg_to_rad(45.0)):
			return true
	return false


func _rim_distance(p: Vector2, shape: PackedVector2Array) -> float:
	var nearest := INF
	for i in shape.size():
		var e := Geometry2D.get_closest_point_to_segment(p, shape[i], shape[(i + 1) % shape.size()])
		nearest = minf(nearest, p.distance_to(e))
	return nearest


## A short fence just inside the rim where it is clear of the track.
func _fence(shape: PackedVector2Array, random: RandomNumberGenerator) -> void:
	var ring := _resample(shape, 0.55)
	var n := ring.size()
	var top := hole.lowest_level() * MinigolfHole.LEVEL - 0.03
	var colour: Color = colours.white if hole.course == 0 else colours.trunk
	var start := random.randi_range(0, n - 1)
	var tee := Vector2(hole.tee) * MinigolfHole.CELL
	var ahead := (Vector2(hole.cup) * MinigolfHole.CELL - tee).normalized()
	var centre := Vector2.ZERO
	for p in ring:
		centre += p
	centre /= n
	for k in n:
		var i := (start + k) % n
		var run := []
		for j in 9:
			var p := ring[(i + j) % n]
			p = p + (centre - p).normalized() * 0.4
			if (p - tee).dot(ahead) < 1.0 or _distance_to_track(p) < 1.3 or _taken.any(func(t: Array) -> bool: return (t[0] as Vector2).distance_to(p) < t[1]):
				break
			run.append(p)
		if run.size() < 9:
			continue
		for j in run.size():
			var p: Vector2 = run[j]
			KIT.box(_props, Transform3D(Basis(), Vector3(p.x, _ground_at(p) + 0.3, p.y)), Vector3(0.09, 0.6, 0.09), colour)
			if j > 0:
				var q: Vector2 = run[j - 1]
				var mid := (p + q) / 2.0
				var turn := Basis(Vector3.UP, -atan2(p.y - q.y, p.x - q.x))
				for h in [0.22, 0.45]:
					KIT.box(_props, Transform3D(turn, Vector3(mid.x, _ground_at(mid) + h, mid.y)), Vector3(p.distance_to(q), 0.06, 0.04), colour)
		return
