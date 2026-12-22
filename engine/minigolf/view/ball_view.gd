## The ball in the player's colour and pattern with its outline, rolling as it moves, and a soft
## shadow under it, its ready ring, the aim line (dots that grow and warm from white through yellow
## to red with power, and the first bounce when aim help is on), a trail in the player's style that
## grows with speed, a glow and a light of its own at night, dust puffs and confetti, and the
## friends' ghosts in their colours, patterns and trails, with their names.
class_name MinigolfBallView
extends Node3D

const DOTS := 14
const AIM_LENGTH := 4.5
const TRAIL := 20
## Speed (m/s) at which the trail is at its fullest.
const TRAIL_FULL := 4.5
const BALL := preload("res://view/ball.gdshader")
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
var _roll := Basis()
var hole: MinigolfHole
var _blob: MeshInstance3D
var _ball_material: ShaderMaterial
var _trail: LilloRibbonTrail
var _last := Vector3.ZERO
var _speed := 0.0
var _light: OmniLight3D
var _ghost_trails: MeshInstance3D
var _ghost_trail_mesh := ImmediateMesh.new()
## The aim drawn now (show_aim's arguments); empty when none is.
var _aim_shown := []
## Dust emitters used in turn, enough for the puffs in the air at once.
const PUFFS := 4
var _puffs: Array[CPUParticles3D] = []
var _next_puff := 0


func _init(palette: Dictionary) -> void:
	colours = palette
	ball = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = MinigolfSim.RADIUS
	sphere.height = MinigolfSim.RADIUS * 2.0
	sphere.radial_segments = 16
	sphere.rings = 8
	_ball_material = ShaderMaterial.new()
	_ball_material.shader = BALL
	LilloMaterials.outlined(_ball_material, colours.ink, 3.0)
	sphere.material = _ball_material
	ball.mesh = sphere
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
	_trail = LilloRibbonTrail.new()
	_trail.length = TRAIL
	add_child(_trail)
	wear(0, 0)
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


## An earned trail is drawn wider and stronger than the plain one, to be seen at phone size.
var _bold_trail := false


## Dresses the ball: `ball_id` its colour and pattern (MinigolfCosmetics), `trail` its trail.
func wear(ball_id: int, trail: int) -> void:
	var colour := MinigolfPalette.ball_colour(ball_id)
	_ball_material.set_shader_parameter("base", colour)
	_ball_material.set_shader_parameter("trim", MinigolfPalette.ball_trim(ball_id))
	_ball_material.set_shader_parameter("pattern", MinigolfCosmetics.pattern_of(ball_id))
	_trail.colour_at = MinigolfPalette.trail_colours(trail, colour, func() -> float: return _time)
	_bold_trail = trail != 0


## At night the ball glows and lights the ground round it.
func set_night(on: bool) -> void:
	_ball_material.set_shader_parameter("glow", 0.45 if on else 0.0)
	if on and _light == null:
		_light = OmniLight3D.new()
		_light.light_color = colours.get("glow", Color("#FFE7A3"))
		_light.light_energy = 1.6
		_light.omni_range = 2.6
		_light.shadow_enabled = false
		add_child(_light)
	if _light:
		_light.visible = on


func show_ball(at: Vector3, ready: bool, delta: float) -> void:
	_time += delta
	if delta > 0.0:
		var moved := at.distance_to(_last)
		_speed = lerpf(_speed, moved / delta if moved < 2.0 else 0.0, clampf(delta * 12.0, 0.0, 1.0))
		if moved > 2.0:
			_trail.clear()
		elif moved > 0.0001:
			# Rolling without slipping: the ball turns about the axis across its way.
			var way := Vector3(at.x - _last.x, 0, at.z - _last.z)
			if way.length() > 0.0001:
				_roll = Basis(Vector3.UP.cross(way).normalized(), way.length() / MinigolfSim.RADIUS) * _roll
				_roll = _roll.orthonormalized()
	_last = at
	_show_trail(at)
	if _light:
		_light.position = at + Vector3(0, 0.35, 0)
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
	var squash := Basis.from_scale(Vector3(1.0 + _squash * 0.25, 1.0 - _squash * 0.3, 1.0 + _squash * 0.25))
	ball.transform = Transform3D(squash * _roll, at)


## The trail behind a moving ball: wider and stronger with speed, gone while the ball is slow.
func _show_trail(at: Vector3) -> void:
	var strength := clampf((_speed - 0.5) / TRAIL_FULL, 0.0, 1.0)
	var width := MinigolfSim.RADIUS * ((0.9 + 1.4 * strength) if _bold_trail else (0.6 + 0.9 * strength))
	var alpha := (0.6 + 0.4 * strength) if _bold_trail else (0.35 + 0.6 * strength)
	_trail.draw(at, width, alpha if strength > 0.01 else 0.0)


## A puff of dust at `at` (a rail hit, a landing), `strength` 0 to 1.
func puff(at: Vector3, colour: Color, strength: float) -> void:
	if _puffs.size() < PUFFS:
		_puffs.append(_dust())
		add_child(_puffs.back())
	var dust := _puffs[_next_puff]
	_next_puff = (_next_puff + 1) % PUFFS
	(dust.material_override as StandardMaterial3D).albedo_color = colour
	dust.amount = 7 + int(strength * 7.0)
	dust.initial_velocity_max = 1.2 + strength * 1.2
	dust.position = at
	dust.restart()


func _dust() -> CPUParticles3D:
	var dust := CPUParticles3D.new()
	dust.emitting = false
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 0.42
	dust.mesh = quad
	dust.material_override = _sprite(Color.WHITE)
	dust.one_shot = true
	dust.explosiveness = 1.0
	dust.lifetime = 0.7
	dust.direction = Vector3.UP
	dust.spread = 80.0
	dust.initial_velocity_min = 0.6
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
	return dust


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
	var wanted := [hole, from, angle_deg, power, help]
	if wanted == _aim_shown:
		return
	_aim_shown = wanted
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
	_aim_shown = []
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


## Friends' ghosts on this hole: [{name, ball (MinigolfCosmetics id), trail, ghost (MinigolfGhost)}].
func set_ghosts(list: Array, font: Font) -> void:
	for g in _ghosts:
		g.node.queue_free()
	_ghosts.clear()
	if _ghost_trails == null:
		_ghost_trails = MeshInstance3D.new()
		_ghost_trails.mesh = _ghost_trail_mesh
		_ghost_trails.material_override = _trail.material_override
		_ghost_trails.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_ghost_trails)
	_ghost_trail_mesh.clear_surfaces()
	for entry in list:
		var ball_id := int(entry.ball)
		var tint := MinigolfPalette.ball_colour(ball_id)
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
		m.set_shader_parameter("trim", MinigolfPalette.ball_trim(ball_id))
		m.set_shader_parameter("pattern", MinigolfCosmetics.pattern_of(ball_id))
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
		_ghosts.append({"node": node, "ghost": entry.ghost, "label": label, "half_width": half_width,
			"colour_at": MinigolfPalette.trail_colours(int(entry.get("trail", 0)), tint, func() -> float: return _time)})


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
			_ghost_trail(ghost, tick, g.colour_at)


## A short ribbon in the ghost's trail colours (`colour_at`, as the friend's own trail) through
## its last places, only while it moves, a darker edge on each side so it reads on light and dark
## grass alike.
func _ghost_trail(ghost: MinigolfGhost, tick: float, colour_at: Callable) -> void:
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
			var tint: Color = colour_at.call(1.0 - fade)
			_ghost_trail_mesh.surface_set_color(Color(tint, alpha))
			_ghost_trail_mesh.surface_add_vertex(points[i] + lift)
			_ghost_trail_mesh.surface_set_color(Color(tint.darkened(0.35), alpha))
			_ghost_trail_mesh.surface_add_vertex(points[i] + lift + side * width * half)
		_ghost_trail_mesh.surface_end()
