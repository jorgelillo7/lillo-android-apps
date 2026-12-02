## The physics measurement behind docs/decisions.md: rolls a ball over seams, slopes and flat
## ground on the engine named by physics/3d/physics_engine and prints one line per check. Run it
## once per engine with an override.cfg in the project (deleted after):
##   printf '[physics]\n3d/physics_engine="Jolt Physics"\n' > engine/minigolf/override.cfg
##   scripts/godot.sh --headless --path engine/minigolf --script res://tools/physics_spike.gd
## (and "GodotPhysics3D"). SPIKE_SCALE=10 in the environment shows what Engine.time_scale does
## to the physics step and the wall time.
extends SceneTree

const R := 0.12
const TICKS := 60

var _world: Node3D
var _ball: RigidBody3D
var _checks: Array = []
var _check := -1
var _tick := 0
var _max_vy := 0.0
var _started := 0
var _log := []
var _results := {}


func _initialize() -> void:
	var scale := float(OS.get_environment("SPIKE_SCALE")) if OS.get_environment("SPIKE_SCALE") != "" else 1.0
	# Faster than real time with the same step: more ticks a second, scaled back by time_scale.
	Engine.physics_ticks_per_second = int(TICKS * scale)
	Engine.max_physics_steps_per_frame = int(8 * scale)
	Engine.time_scale = scale
	_checks = [
		["seam_split", func() -> void: _floor_split(); _launch(Vector3(-3, R, 0), Vector3(6, 0, 0.3))],
		["seam_merged", func() -> void: _floor_merged(); _launch(Vector3(-3, R, 0), Vector3(6, 0, 0.3))],
		["seam_split_fast", func() -> void: _floor_split(); _launch(Vector3(-3, R, 0), Vector3(12, 0, 0.0))],
		["ramp_join", func() -> void: _floor_merged(); _ramp(); _launch(Vector3(-3, R, 0), Vector3(5, 0, 0))],
		["slope_rolls_back", func() -> void: _floor_merged(); _ramp(); _launch(Vector3(-1, R, 0), Vector3(2.5, 0, 0))],
		["rest_on_flat", func() -> void: _floor_merged(); _launch(Vector3(0, R, 0), Vector3.ZERO)],
		["repeat_a", func() -> void: _floor_merged(); _rails(); _launch(Vector3(-3, R, 0), Vector3(7, 0, 2.3))],
		["repeat_b", func() -> void: _floor_merged(); _rails(); _launch(Vector3(-3, R, 0), Vector3(7, 0, 2.3))],
	]
	_next()


func _next() -> void:
	if _world:
		_world.get_parent().queue_free()
	_check += 1
	if _check >= _checks.size():
		_report()
		quit()
		return
	var view := SubViewport.new()
	view.own_world_3d = true
	view.world_3d = World3D.new()
	root.add_child(view)
	_world = Node3D.new()
	view.add_child(_world)
	_tick = 0
	_max_vy = 0.0
	_log = []
	_started = Time.get_ticks_usec()
	_checks[_check][1].call()


func _physics_process(delta: float) -> bool:
	if _tick == 1:
		print("step delta=", delta)
	if _ball == null or _check >= _checks.size():
		return false
	_tick += 1
	var v := _ball.linear_velocity
	if _tick > 2 and _ball.position.y > 0.05 and absf(_ball.position.x) < 5.5:
		_max_vy = maxf(_max_vy, absf(v.y))
	# Rolling resistance as the game would apply it: a steady deceleration on the ground.
	var flat := Vector3(v.x, 0, v.z)
	if flat.length() > 0.0:
		var drop := minf(flat.length(), 0.9 / TICKS)
		_ball.linear_velocity -= flat.normalized() * drop
	_log.append(_ball.position)
	if _tick >= 6 * TICKS:
		var name: String = _checks[_check][0]
		var p := _ball.position
		_results[name] = {"max_vy": _max_vy, "end": p, "min_x_after": _min_x(),
			"usec": Time.get_ticks_usec() - _started, "y_end": p.y}
		_ball = null
		_next()
	return false


func _min_x() -> float:
	var best := INF
	for p in _log.slice(_log.size() / 2):
		best = minf(best, p.x)
	return best


func _report() -> void:
	var engine: String = ProjectSettings.get_setting("physics/3d/physics_engine")
	print("engine=", engine)
	for name in _results:
		var r: Dictionary = _results[name]
		print("%-18s max_vy=%.4f end=(%.5f, %.5f, %.5f) wall_ms=%d" % [name, r.max_vy, r.end.x, r.end.y,
			r.end.z, r.usec / 1000])
	var a: Vector3 = _results["repeat_a"].end
	var b: Vector3 = _results["repeat_b"].end
	print("repeat_identical=", a == b, " diff=", (a - b).length())
	print("rest_drift=", (_results["rest_on_flat"].end - Vector3(0, R, 0)).length())


func _box(size: Vector3, at: Vector3, turn := Vector3.ZERO) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.position = at
	body.rotation = turn
	body.physics_material_override = _material(0.2, 0.6)
	_world.add_child(body)


func _material(bounce: float, friction: float) -> PhysicsMaterial:
	var m := PhysicsMaterial.new()
	m.bounce = bounce
	m.friction = friction
	return m


func _floor_split() -> void:
	for i in 15:
		_box(Vector3(2, 0.5, 4), Vector3(-6 + i * 2 + 1, -0.25, 0))


func _floor_merged() -> void:
	_box(Vector3(30, 0.5, 4), Vector3(9, -0.25, 0))


func _rails() -> void:
	_box(Vector3(12, 0.4, 0.2), Vector3(1, 0.2, 2.1))
	_box(Vector3(12, 0.4, 0.2), Vector3(1, 0.2, -2.1))
	_box(Vector3(0.2, 0.4, 4), Vector3(7.1, 0.2, 0))


## A 12 degree ramp starting at x = 0, its low edge sunk just under the floor.
func _ramp() -> void:
	var angle := deg_to_rad(12.0)
	var length := 4.0
	var thick := 0.5
	var centre := Vector3(cos(angle) * length / 2.0, sin(angle) * length / 2.0 - thick / 2.0 / cos(angle) - 0.002, 0)
	_box(Vector3(length, thick, 4), centre, Vector3(0, 0, angle))


func _launch(at: Vector3, velocity: Vector3) -> void:
	_ball = RigidBody3D.new()
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = R
	shape.shape = sphere
	_ball.add_child(shape)
	_ball.mass = 0.05
	_ball.continuous_cd = true
	_ball.can_sleep = true
	_ball.physics_material_override = _material(0.55, 0.4)
	_ball.position = at
	_world.add_child(_ball)
	_ball.linear_velocity = velocity
