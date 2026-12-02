## The ball, its ready ring, the aim line (dots that grow with power, and the first bounce when
## aim help is on), a trail that grows with speed, and the friends' ghosts with their names.
class_name MinigolfBallView
extends Node3D

const DOTS := 14
const AIM_LENGTH := 4.5

var colours: Dictionary
var ball: MeshInstance3D
var ring: MeshInstance3D
var _dots: Array[MeshInstance3D] = []
var _ghosts: Array = []
var _time := 0.0
var _squash := 0.0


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
	var dot_mesh := SphereMesh.new()
	dot_mesh.radius = 0.05
	dot_mesh.height = 0.1
	dot_mesh.radial_segments = 8
	dot_mesh.rings = 4
	var dm := StandardMaterial3D.new()
	dm.albedo_color = colours.aim
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dot_mesh.material = dm
	for i in DOTS:
		var dot := MeshInstance3D.new()
		dot.mesh = dot_mesh
		dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dot.visible = false
		add_child(dot)
		_dots.append(dot)


func set_colour(colour: Color) -> void:
	((ball.mesh as SphereMesh).material as StandardMaterial3D).albedo_color = colour


func show_ball(at: Vector3, ready: bool, delta: float) -> void:
	_time += delta
	ball.position = at
	ring.visible = ready
	ring.position = at - Vector3(0, MinigolfSim.RADIUS - 0.02, 0)
	var pulse := 1.0 + 0.08 * sin(_time * 6.0)
	ring.scale = Vector3(pulse, 1.0, pulse)
	if _squash > 0.0:
		_squash = maxf(0.0, _squash - delta * 4.0)
	ball.scale = Vector3(1.0 + _squash * 0.25, 1.0 - _squash * 0.3, 1.0 + _squash * 0.25)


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
	for entry in list:
		var node := Node3D.new()
		var mesh := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = MinigolfSim.RADIUS
		sphere.height = MinigolfSim.RADIUS * 2.0
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(MinigolfPalette.ball(entry.ball), 0.5)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sphere.material = m
		mesh.mesh = sphere
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(mesh)
		var label := Label3D.new()
		label.text = entry.name
		label.font = font
		label.font_size = 48
		label.pixel_size = 0.006
		label.outline_size = 14
		label.modulate = Color(1, 1, 1, 0.9)
		label.outline_modulate = colours.ink
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.position = Vector3(0, 0.45, 0)
		node.add_child(label)
		add_child(node)
		_ghosts.append({"node": node, "ghost": entry.ghost})


func show_ghosts(tick: float) -> void:
	for g in _ghosts:
		var ghost: MinigolfGhost = g.ghost
		g.node.position = ghost.at(tick)
		g.node.visible = tick < (ghost.points.size() - 1) * MinigolfGhost.EVERY + 120
