extends "res://view/arena_view.gd"
## The penalty spot in the night stadium: the camera behind the ball looking at the goal, the
## shooter and the keeper in their teams' kits, the ball's flight and the keeper's dive. Turns the
## goal's face (x -1 left post to 1 right post as the shooter sees it, y 0 ground to 1 bar) into the
## world and back, so a finger on the goal is where the ball goes.

signal landed(result: String)

const GOAL_Z := 11.5
const GOAL_HALF := 1.6
const GOAL_TOP := 1.5
const SPOT_Z := 9.0
const KEEPER_HEIGHT := 1.35
const SHOOTER_HEIGHT := 1.35
const FLIGHT := 0.42
const RUN_UP := 0.85
## The shooter waits to the left of the ball, as the camera sees it, out of the goal's way.
const SHOOTER_AT := Vector3(0.7, 0, SPOT_Z - 1.0)

var pen_camera: Camera3D
var keeper: Node3D
var shooter: Node3D
var ball: MeshInstance3D
var marker: MeshInstance3D
var _actors: Node3D
## The tweens of the kick in flight, so a shootout left half-way can stop it.
var _kick_tweens: Array[Tween] = []
var _lean: Tween


func _ready() -> void:
	super()
	pen_camera = Camera3D.new()
	world.add_child(pen_camera)
	pen_camera.current = true
	_actors = Node3D.new()
	world.add_child(_actors)
	var sphere := SphereMesh.new()
	sphere.radius = 0.11
	sphere.height = 0.22
	ball = MeshInstance3D.new()
	ball.mesh = sphere
	ball.material_override = LilloMaterials.outlined(ball_material, Palette.INK, 2.0)
	world.add_child(ball)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.12
	ring.outer_radius = 0.17
	marker = MeshInstance3D.new()
	marker.mesh = ring
	marker.rotation.x = PI / 2
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Palette.GOLD
	marker.material_override = glow
	marker.visible = false
	world.add_child(marker)
	resized.connect(_place_camera)
	_place_camera()
	reset_ball()


## Upright the goal fills the width; sideways the camera sits a little higher and wider.
func _place_camera() -> void:
	var wide := size.x > size.y
	pen_camera.keep_aspect = Camera3D.KEEP_HEIGHT if wide else Camera3D.KEEP_WIDTH
	pen_camera.fov = 42.0 if wide else 40.0
	pen_camera.position = Vector3(0, 1.55, SPOT_Z - 3.2)
	# Sideways the scoreboard takes more of the height: the goal sits lower in the frame.
	pen_camera.look_at(Vector3(0, 0.78 if wide else 0.62, GOAL_Z))


## A point on the goal's face in the world.
static func goal_point(at: Vector2, depth := 0.0) -> Vector3:
	return Vector3(-at.x * GOAL_HALF, at.y * GOAL_TOP, GOAL_Z + depth)


## Where a screen point falls on the goal's face, or null when it looks away from it.
func screen_to_goal(screen: Vector2) -> Variant:
	var local := screen * (Vector2(pen_camera.get_viewport().size) / size)
	var from := pen_camera.project_ray_origin(local)
	var dir := pen_camera.project_ray_normal(local)
	if dir.z <= 0.001:
		return null
	var t := (GOAL_Z - from.z) / dir.z
	var p := from + dir * t
	return Vector2(-p.x / GOAL_HALF, p.y / GOAL_TOP)


## Where a point of the goal's face is on screen.
func goal_to_screen(at: Vector2) -> Vector2:
	var p := pen_camera.unproject_position(goal_point(at))
	return p * (size / Vector2(pen_camera.get_viewport().size))


## The two players for a kick: the shooter in `shooter_kit` and the keeper in `keeper_kit`.
func set_players(shooter_kit: Color, keeper_kit: Color) -> void:
	for c in _actors.get_children():
		c.queue_free()
	kits = [shooter_kit, keeper_kit]
	shooter = _actor(SHOOTER_HEIGHT, 0, false, SHOOTER_AT, -0.5)
	keeper = _actor(KEEPER_HEIGHT, 1, true, Vector3(0, 0, GOAL_Z - 0.25), PI)
	reset_ball()


func _actor(height: float, side: int, is_keeper: bool, at: Vector3, yaw: float) -> Node3D:
	var node := Node3D.new()
	node.position = at
	_actors.add_child(node)
	var model := Models.footballer(height, _kit(side, is_keeper))
	if model:
		model.rotation.y = yaw
		node.add_child(model)
		node.set_meta("model", model)
	else:
		var body := _box(Vector3(0.5, height, 0.3), Vector3(0, height / 2, 0), kits[side], node)
		body.rotation.y = yaw
	return node


func reset_ball() -> void:
	ball.position = Vector3(0, 0.11, SPOT_Z)
	ball.rotation = Vector3.ZERO
	marker.visible = false
	if _lean:
		_lean.kill()
	if keeper:
		keeper.position = Vector3(0, 0, GOAL_Z - 0.25)
		keeper.rotation = Vector3.ZERO
		keeper.scale = Vector3.ONE
		_play(keeper, "idle", 0.0, true)
	if shooter:
		shooter.position = SHOOTER_AT
		_play(shooter, "idle", 0.0, true)


## The aim ring on the goal while the finger is down; hidden with null.
func show_aim(at: Variant) -> void:
	marker.visible = at != null
	if at != null:
		marker.position = goal_point(at, -0.05)


## The keeper steps a little towards `side` (the pillo trick's tell), or back to the middle with 0.
func lean(side: int) -> void:
	if _lean:
		_lean.kill()
	_lean = create_tween()
	_lean.tween_property(keeper, "position:x", -side * 0.22, 0.35)


## Plays a kick: the run-up, the strike, the ball to `at` and the keeper's dive to `dive`;
## emits landed(result) when the ball is in, saved or gone. `on_strike` runs at contact, the
## last moment a player keeping goal can still choose.
func play_kick(at: Vector2, dive_of: Callable, result_of: Callable, on_strike := Callable()) -> void:
	marker.visible = false
	_kick_tweens = _kick_tweens.filter(func(t: Tween) -> bool: return t.is_valid())
	_play(shooter, "run", 0.0, true)
	var tw := _kick_tween()
	tw.tween_property(shooter, "position", Vector3(0.22, 0, SPOT_Z - 0.4), RUN_UP)
	tw.tween_callback(func() -> void: _play(shooter, "kick", 1.0))
	tw.tween_interval(Models.KICK_CONTACT)
	tw.tween_callback(func() -> void: _strike(at, dive_of.call(), result_of, on_strike))


func _strike(at: Vector2, dive: int, result_of: Callable, on_strike: Callable) -> void:
	if on_strike.is_valid():
		on_strike.call()
	sound.emit("kick", 1.0)
	var result: String = result_of.call(dive)
	_dive(dive, at)
	var start := ball.position
	var target := goal_point(at)
	var end := target
	match result:
		"goal":
			end = goal_point(Vector2(at.x * 0.9, minf(at.y, 0.9)), 0.45)
		"save":
			end = goal_point(at, -0.05)
		"post":
			end = goal_point(Vector2(clampf(at.x, -1.0, 1.0), clampf(at.y, 0.0, 1.0)), 0.0)
		_:
			end = goal_point(at, 2.5)
	var tw := _kick_tween()
	var lift := 0.25 + at.y * 0.2
	tw.tween_method(func(t: float) -> void:
		ball.position = start.lerp(end, t) + Vector3(0, sin(t * PI) * lift, 0)
		ball.rotation.x += 0.4, 0.0, 1.0, FLIGHT)
	tw.tween_callback(func() -> void: _after(result, end))


func _after(result: String, end: Vector3) -> void:
	var tw := _kick_tween()
	match result:
		"goal":
			tw.tween_property(ball, "position", Vector3(end.x * 0.95, 0.11, end.z + 0.1), 0.35) \
				.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		"save":
			tw.tween_property(ball, "position", end + Vector3(end.x * 0.4 + 0.6, -end.y + 0.11, -2.2), 0.55) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		"post":
			sound.emit("clausulazo", 1.4)
			tw.tween_property(ball, "position", end + Vector3(-end.x * 0.3, -end.y + 0.11, -2.6), 0.6) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_:
			tw.tween_property(ball, "position", end + Vector3(0, -end.y + 0.11, 1.5), 0.3)
	tw.tween_callback(func() -> void: landed.emit(result))


func _kick_tween() -> Tween:
	var tw := create_tween()
	_kick_tweens.append(tw)
	return tw


## Stops the kick in flight, if any, and puts the ball back on the spot; `landed` is not emitted.
func stop_kick() -> void:
	for tw in _kick_tweens:
		if tw.is_valid():
			tw.kill()
	_kick_tweens.clear()
	reset_ball()


## The keeper's dive: the dive clip leans to his right, the shooter's left; to the other side it
## plays mirrored. Staying, he crouches and jumps on the spot.
func _dive(dive: int, at: Vector2) -> void:
	if keeper == null:
		return
	if dive == 0:
		_play(keeper, "jump", 1.0)
		return
	var tw := _kick_tween()
	keeper.scale = Vector3(1 if dive < 0 else -1, 1, 1)
	_play(keeper, "dive", 0.0, true)
	var height := clampf(at.y, 0.1, 0.8) * GOAL_TOP * 0.5
	tw.tween_property(keeper, "position", Vector3(-dive * GOAL_HALF * 0.2, height, GOAL_Z - 0.25), 0.32) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(keeper, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## The scorer celebrates and the other one cries, for a moment.
func react(shooter_won: bool) -> void:
	_play(shooter, "celebrate" if shooter_won else "cry", 1.4)
	if not shooter_won:
		_play(keeper, "celebrate", 1.4)
