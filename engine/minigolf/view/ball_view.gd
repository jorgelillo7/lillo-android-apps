## The ball with its outline and a soft shadow under it, its ready ring, the aim line (dots that
## grow and warm from white through yellow to red with power, and the first bounce when aim help is on), a trail that grows with speed, dust
## puffs and confetti, and the friends' ghosts with their names.
class_name MinigolfBallView
extends Node3D

const DOTS := 14
const AIM_LENGTH := 4.5
const TRAIL := 20
## Speed (m/s) at which the trail is at its fullest.
const TRAIL_FULL := 4.5
const GHOST := preload("res://view/ghost.gdshader")
const SOFT_DOT := "shader_type spatial;\nrender_mode unshaded, shadows_disabled, depth_draw_never;\nuniform vec4 colour : source_color;\nvoid fragment() {\n\tfloat d = length(UV - vec2(0.5));\n\tALBEDO = colour.rgb;\n\tALPHA = colour.a * smoothstep(0.5, 0.15, d);\n}\n"

var colours: Dictionary
var ball: MeshInstance3D
var ring: MeshInstance3D
var _dots: Array[MeshInstance3D] = []
var _dot_material: StandardMaterial3D
var _ghosts: Array = []
var _time := 0.0
var _squash := 0.0
var hole: MinigolfHole
var _blob: MeshInstance3D
var _trail: MeshInstance3D
var _trail_mesh := ImmediateMesh.new()
var _trail_material: StandardMaterial3D
var _history: Array[Vector3] = []
var _last := Vector3.ZERO
var _speed := 0.0
var _trail_colour := Color.WHITE
var _ghost_trails: MeshInstance3D
var _ghost_trail_mesh := ImmediateMesh.new()


func _init(palette: Dictionary, ball_colour: Color) -> void:
	colours = palette
	ball = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = MinigolfSim.RADIUS
	sphere.height = MinigolfSim.RADIUS * 2.0
	sphere.radial_segments = 16
	sphere.rings = 8
	var m := StandardMaterial3D.new()
	m.albedo_color = ball_colour
	m.roughness = 0.35
	LilloMaterials.outlined(m, colours.ink, 3.0)
	sphere.material = m
	ball.mesh = sphere
	_trail_colour = ball_colour
	add_child(ball)
	ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.26
	torus.outer_radius = 0.33
	torus.rings = 20
	torus.ring_segments = 6
	var rm := StandardMaterial3D.new()
	rm.albedo_color = colours.ready
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	torus.material = rm
	ring.mesh = torus
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	_blob = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * MinigolfSim.RADIUS * 3.2
	quad.orientation = PlaneMesh.FACE_Y
	_blob.mesh = quad
	var soft := Shader.new()
	soft.code = SOFT_DOT
	var blob_material := ShaderMaterial.new()
	blob_material.shader = soft
	blob_material.set_shader_parameter("colour", Color(colours.shadow, 0.45))
	_blob.material_override = blob_material
	_blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_blob)
	_trail = MeshInstance3D.new()
	_trail.mesh = _trail_mesh
	_trail_material = StandardMaterial3D.new()
	_trail_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_trail_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_trail_material.vertex_color_use_as_albedo = true
	_trail_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_trail.material_override = _trail_material
	_trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_trail)
	var dot_mesh := SphereMesh.new()
	dot_mesh.radius = 0.05
	dot_mesh.height = 0.1
	dot_mesh.radial_segments = 8
	dot_mesh.rings = 4
	var dm := StandardMaterial3D.new()
	dm.albedo_color = colours.aim
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dot_mesh.material = dm
	_dot_material = dm
	for i in DOTS:
		var dot := MeshInstance3D.new()
		dot.mesh = dot_mesh
		dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dot.visible = false
		add_child(dot)
		_dots.append(dot)


func set_colour(colour: Color) -> void:
	_trail_colour = colour
	((ball.mesh as SphereMesh).material as StandardMaterial3D).albedo_color = colour


func show_ball(at: Vector3, ready: bool, delta: float) -> void:
	_time += delta
	if delta > 0.0:
		var moved := at.distance_to(_last)
		_speed = lerpf(_speed, moved / delta if moved < 2.0 else 0.0, clampf(delta * 12.0, 0.0, 1.0))
		if moved > 2.0:
			_history.clear()
	_last = at
	_show_trail(at)
	var ground := NAN if hole == null else hole.height_at(at.x, at.z)
	_blob.visible = not is_nan(ground) and at.y - ground < 1.5
	if _blob.visible:
		_blob.position = Vector3(at.x, ground + 0.015, at.z)
		var lift := clampf((at.y - MinigolfSim.RADIUS - ground) / 1.0, 0.0, 1.0)
		_blob.scale = Vector3.ONE * (1.0 + lift * 0.6)
	ball.position = at
	ring.visible = ready
	ring.position = at - Vector3(0, MinigolfSim.RADIUS - 0.02, 0)
	var pulse := 1.0 + 0.08 * sin(_time * 6.0)
	ring.scale = Vector3(pulse, 1.0, pulse)
	if _squash > 0.0:
		_squash = maxf(0.0, _squash - delta * 4.0)
	ball.scale = Vector3(1.0 + _squash * 0.25, 1.0 - _squash * 0.3, 1.0 + _squash * 0.25)


## The trail behind a moving ball: a ribbon through its last places, wider and stronger with speed,
## fading towards its tail.
func _show_trail(at: Vector3) -> void:
	if _history.is_empty() or _history[0].distance_to(at) > 0.06:
		_history.push_front(at)
		if _history.size() > TRAIL:
			_history.pop_back()
	_trail_mesh.clear_surfaces()
	var strength := clampf((_speed - 0.5) / TRAIL_FULL, 0.0, 1.0)
	if strength <= 0.01 or _history.size() < 2:
		return
	var points: Array[Vector3] = [at]
	points.append_array(_history.slice(1))
	_trail_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in points.size():
		var p: Vector3 = points[i]
		var next: Vector3 = points[mini(i + 1, points.size() - 1)]
		var back: Vector3 = points[maxi(i - 1, 0)]
		var along := (back - next)
		along.y = 0.0
		var side := Vector3(-along.z, 0, along.x).normalized() if along.length() > 0.001 else Vector3.RIGHT
		var fade := 1.0 - float(i) / (points.size() - 1)
		var width := MinigolfSim.RADIUS * (0.6 + 0.9 * strength) * sqrt(fade)
		var colour := Color(_trail_colour, (0.35 + 0.6 * strength) * fade)
		_trail_mesh.surface_set_color(colour)
		_trail_mesh.surface_add_vertex(p + side * width)
		_trail_mesh.surface_set_color(colour)
		_trail_mesh.surface_add_vertex(p - side * width)
	_trail_mesh.surface_end()


## A puff of dust at `at` (a rail hit, a landing), `strength` 0 to 1.
func puff(at: Vector3, colour: Color, strength: float) -> void:
	var dust := CPUParticles3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 0.42
	dust.mesh = quad
	dust.material_override = _sprite(colour)
	dust.amount = 7 + int(strength * 7.0)
	dust.one_shot = true
	dust.explosiveness = 1.0
	dust.lifetime = 0.7
	dust.direction = Vector3.UP
	dust.spread = 80.0
	dust.initial_velocity_min = 0.6
	dust.initial_velocity_max = 1.2 + strength * 1.2
	dust.gravity = Vector3(0, -1.5, 0)
	dust.damping_min = 2.0
	dust.damping_max = 3.0
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.5))
	grow.add_point(Vector2(1, 1.6))
	dust.scale_amount_curve = grow
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1.0))
	fade.add_point(0.5, Color(1, 1, 1, 0.85))
	fade.set_color(1, Color(1, 1, 1, 0.0))
	dust.color_ramp = fade
	dust.position = at
	dust.emitting = true
	add_child(dust)
	get_tree().create_timer(0.6).timeout.connect(dust.queue_free)


## Confetti bursting up from `at` in `palette`'s colours.
func confetti(at: Vector3, palette: Array) -> void:
	for k in palette.size():
		var bits := CPUParticles3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.09, 0.14)
		bits.mesh = quad
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.albedo_color = palette[k]
		bits.material_override = material
		bits.amount = 14
		bits.one_shot = true
		bits.explosiveness = 0.9
		bits.lifetime = 1.6
		bits.direction = Vector3.UP
		bits.spread = 35.0
		bits.initial_velocity_min = 3.5
		bits.initial_velocity_max = 5.5
		bits.gravity = Vector3(0, -6.0, 0)
		bits.damping_min = 1.0
		bits.damping_max = 2.0
		bits.angular_velocity_min = -540.0
		bits.angular_velocity_max = 540.0
		bits.particle_flag_rotate_y = true
		bits.position = at
		bits.emitting = true
		add_child(bits)
		get_tree().create_timer(1.8).timeout.connect(bits.queue_free)


## A soft round dot facing the camera, tinted by the particle's colour ramp.
func _sprite(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	material.albedo_color = colour
	material.albedo_texture = _dot()
	return material


static var _soft_dot: GradientTexture2D


static func _dot() -> GradientTexture2D:
	if _soft_dot == null:
		_soft_dot = GradientTexture2D.new()
		_soft_dot.fill = GradientTexture2D.FILL_RADIAL
		_soft_dot.fill_from = Vector2(0.5, 0.5)
		_soft_dot.fill_to = Vector2(1.0, 0.5)
		var ramp := Gradient.new()
		ramp.set_color(0, Color.WHITE)
		ramp.set_color(1, Color(1, 1, 1, 0))
		_soft_dot.gradient = ramp
	return _soft_dot


## A short squash, for a landing or a hard rail.
func squash(amount := 1.0) -> void:
	_squash = clampf(amount, 0.0, 1.0)


## Dots from the ball along `angle_deg` for `power`, bending at the first rail when `help`.
func show_aim(hole: MinigolfHole, from: Vector3, angle_deg: float, power: float, help: bool) -> void:
	var a := deg_to_rad(angle_deg)
	var d := Vector2(cos(a), sin(a))
	var length := AIM_LENGTH * (0.25 + power)
	var start := Vector2(from.x, from.z)
	var path := [start]
	var bounce := _first_hit(hole, start, d, length) if help else {}
	if bounce.is_empty():
		path.append(start + d * length)
	else:
		path.append(bounce.at)
		var rest := length - start.distance_to(bounce.at)
		path.append(bounce.at + bounce.out * maxf(rest, 0.3))
	_dot_material.albedo_color = power_colour(colours, power)
	var total := 0.0
	for i in path.size() - 1:
		total += path[i].distance_to(path[i + 1])
	for i in DOTS:
		var t := (i + 1.0) / DOTS * total
		var p := _along(path, t)
		var dot := _dots[i]
		dot.visible = true
		var h := hole.height_at(p.x, p.y)
		dot.position = Vector3(p.x, (from.y - MinigolfSim.RADIUS if is_nan(h) else h) + 0.06, p.y)
		var s := (0.6 + power * 1.4) * (1.0 - 0.4 * float(i) / DOTS)
		dot.scale = Vector3.ONE * s


## The aim dots' colour for `power` (0..1): the palette's aim colour, then yellow, then red.
static func power_colour(palette: Dictionary, power: float) -> Color:
	var p := clampf(power, 0.0, 1.0)
	if p < 0.5:
		return (palette.aim as Color).lerp(palette.boost, p / 0.5)
	return (palette.boost as Color).lerp(palette.flag, (p - 0.5) / 0.5)


func hide_aim() -> void:
	for dot in _dots:
		dot.visible = false


static func _along(path: Array, t: float) -> Vector2:
	for i in path.size() - 1:
		var seg: float = path[i].distance_to(path[i + 1])
		if t <= seg:
			return path[i].lerp(path[i + 1], t / maxf(seg, 0.0001))
		t -= seg
	return path[path.size() - 1]


static func _first_hit(hole: MinigolfHole, start: Vector2, d: Vector2, length: float) -> Dictionary:
	var best := {}
	var nearest := INF
	var end := start + d * length
	for w in hole.walls:
		if w.kind == "cliff":
			continue
		var n: Vector2 = (w.b - w.a).orthogonal().normalized()
		var reach: float = MinigolfSim.RADIUS + w.half
		for side in [-1.0, 1.0]:
			var a: Vector2 = w.a + n * reach * side
			var b: Vector2 = w.b + n * reach * side
			var hit: Variant = Geometry2D.segment_intersects_segment(start, end, a, b)
			if hit != null:
				var dist := start.distance_to(hit)
				if dist < nearest and dist > 0.05:
					nearest = dist
					var normal: Vector2 = n * side
					best = {"at": hit, "out": d - normal * 2.0 * d.dot(normal)}
	return best


## Friends' ghosts on this hole: [{name, ball (colour index), ghost (MinigolfGhost)}].
func set_ghosts(list: Array, font: Font) -> void:
	for g in _ghosts:
		g.node.queue_free()
	_ghosts.clear()
	if _ghost_trails == null:
		_ghost_trails = MeshInstance3D.new()
		_ghost_trails.mesh = _ghost_trail_mesh
		_ghost_trails.material_override = _trail_material
		_ghost_trails.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_ghost_trails)
	_ghost_trail_mesh.clear_surfaces()
	for entry in list:
		var tint := MinigolfPalette.ball(entry.ball)
		var node := Node3D.new()
		var mesh := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = MinigolfSim.RADIUS * 1.15
		sphere.height = MinigolfSim.RADIUS * 2.3
		sphere.radial_segments = 16
		sphere.rings = 8
		var m := ShaderMaterial.new()
		m.shader = GHOST
		m.set_shader_parameter("colour", tint)
		m.set_shader_parameter("rim", tint.lerp(Color.WHITE, 0.75))
		sphere.material = m
		mesh.mesh = sphere
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mesh)
		var label := Label3D.new()
		label.text = entry.name
		label.font = font
		label.font_size = 50
		label.pixel_size = 0.006
		label.outline_size = 16
		# The name in the ghost's own colour, lifted towards white so it reads on the grass.
		label.modulate = tint.lerp(Color.WHITE, 0.35)
		label.outline_modulate = colours.ink
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.position = Vector3(0, 0.5, 0)
		node.add_child(label)
		add_child(node)
		var half_width := font.get_string_size(entry.name, HORIZONTAL_ALIGNMENT_LEFT, -1, label.font_size).x / 2.0
		_ghosts.append({"node": node, "ghost": entry.ghost, "label": label, "tint": tint, "half_width": half_width})


## How far down the canvas the HUD's clock, hole name and strokes reach, at most.
const HUD_DEPTH := 205.0
## A ghost's trail: how many of its recorded places it spans, in ticks between them.
const GHOST_TRAIL := 9
const GHOST_TRAIL_STEP := 2.0


func show_ghosts(tick: float) -> void:
	var eye := get_viewport().get_camera_3d()
	var canvas := get_viewport().get_visible_rect().size
	_ghost_trail_mesh.clear_surfaces()
	for g in _ghosts:
		var ghost: MinigolfGhost = g.ghost
		g.node.position = ghost.at(tick)
		g.node.visible = tick < (ghost.points.size() - 1) * MinigolfGhost.EVERY + 120
		var label: Label3D = g.label
		if eye:
			var top := label.global_position
			var on_screen := eye.unproject_position(top)
			# A name drawn under the clock and the hole's name would garble both: it hides up there, and
			# with its ghost off the screen.
			label.visible = not eye.is_position_behind(top) and on_screen.y > HUD_DEPTH \
				and on_screen.x >= 0.0 and on_screen.x <= canvas.x
			# By a screen edge the name runs inwards from its ghost instead of off the screen.
			var half: float = g.half_width
			label.offset.x = half if on_screen.x < canvas.x * 0.25 else (-half if on_screen.x > canvas.x * 0.75 else 0.0)
		if g.node.visible:
			_ghost_trail(ghost, tick, g.tint)


## A short ribbon in the ghost's own saturated colour through its last places, only while it
## moves, a darker edge on each side so it reads on light and dark grass alike.
func _ghost_trail(ghost: MinigolfGhost, tick: float, tint: Color) -> void:
	var points: Array[Vector3] = []
	for k in GHOST_TRAIL:
		points.append(ghost.at(maxf(0.0, tick - k * GHOST_TRAIL_STEP)))
	var speed := points[0].distance_to(points[points.size() - 1])
	if speed < 0.15:
		return
	var strength := clampf(speed / 1.5, 0.4, 1.0)
	var lift := Vector3(0, 0.01, 0)
	for half in [1.0, -1.0]:
		_ghost_trail_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in points.size():
			var next: Vector3 = points[mini(i + 1, points.size() - 1)]
			var back: Vector3 = points[maxi(i - 1, 0)]
			var along := back - next
			along.y = 0.0
			var side := Vector3(-along.z, 0, along.x).normalized() if along.length() > 0.001 else Vector3.RIGHT
			var fade := 1.0 - float(i) / (points.size() - 1)
			var width := MinigolfSim.RADIUS * 0.85 * sqrt(fade)
			var alpha := (0.55 + 0.4 * strength) * sqrt(fade)
			_ghost_trail_mesh.surface_set_color(Color(tint, alpha))
			_ghost_trail_mesh.surface_add_vertex(points[i] + lift)
			_ghost_trail_mesh.surface_set_color(Color(tint.darkened(0.35), alpha))
			_ghost_trail_mesh.surface_add_vertex(points[i] + lift + side * width * half)
		_ghost_trail_mesh.surface_end()
