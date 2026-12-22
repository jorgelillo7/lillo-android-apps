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
## The circle of the aim is this many times the shot's spread: about six shots in seven fall in it.
const AIM_SPREADS := 2.0
## The circle, in the world's metres: the thinnest it gets, its line, and the four ticks around it that
## show past the finger where it is and how wide.
const AIM_LEAST := 0.06
const AIM_LINE := 0.035
const AIM_TICK := 0.34
const AIM_STEPS := 72
## result -> the sound of the ball getting there, and its pitch.
const LANDS := {"goal": ["fusion", 1.0], "save": ["kick", 0.6], "post": ["clausulazo", 1.4], "miss": ["clausulazo", 0.8]}
## The shooter waits to the left of the ball, as the camera sees it, out of the goal's way.
const SHOOTER_AT := Vector3(0.7, 0, SPOT_Z - 1.0)

var pen_camera: Camera3D
var keeper: Node3D
var shooter: Node3D
var ball: MeshInstance3D
## The circle of the aim and, after a kick, the mark of where the ball went.
var marker: MeshInstance3D
## How far from the aim the circle reaches, on the goal's face.
var aim_radius := 0.0
## Where the last kick's ball crossed the goal's face, once it has; null until then.
var landed_at: Variant = null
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
	marker = MeshInstance3D.new()
	marker.mesh = ImmediateMesh.new()
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.vertex_color_use_as_albedo = true
	glow.vertex_color_is_srgb = true
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	# Over the keeper and the net: what it says matters more than where it hangs.
	glow.no_depth_test = true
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


## The circle where a shot aimed at `at` can fall, for a shooter of `scatter` (a standard deviation on
## the goal's face): gold, red where it leaves the goal, `dim` once the ball is on its way. Hidden with
## null.
func show_aim(at: Variant, scatter := 0.0, dim := false) -> void:
	marker.visible = at != null
	landed_at = null
	if at != null:
		aim_radius = scatter * AIM_SPREADS
		_draw_aim(at, 0.45 if dim else 1.0)


## Draws the circle round `at` and, once the ball has crossed, its mark.
func _draw_aim(at: Vector2, strength: float) -> void:
	var mesh: ImmediateMesh = marker.mesh
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	# A finger under the goal line, where a drag starts on the ball, aims along the ground.
	var centre := goal_point(Vector2(at.x, maxf(at.y, 0.0)), -0.05)
	var reach := Vector2(maxf(aim_radius * GOAL_HALF, AIM_LEAST), maxf(aim_radius * GOAL_TOP, AIM_LEAST))
	var on_ring := func(turn: float, out: float) -> Vector3:
		var way := Vector2.from_angle(turn)
		return centre + Vector3(way.x * (reach.x + out), way.y * (reach.y + out), 0)
	for i in AIM_STEPS:
		var from := TAU * i / AIM_STEPS
		var to := TAU * (i + 1) / AIM_STEPS
		_patch(mesh, [on_ring.call(from, 0.0), on_ring.call(from, AIM_LINE), on_ring.call(to, AIM_LINE), on_ring.call(to, 0.0)], strength)
	for side in 4:
		var way := Vector2.from_angle(side * PI / 2)
		var across := Vector3(-way.y, way.x, 0) * AIM_LINE * 0.4
		for part in 4:
			var from: Vector3 = on_ring.call(side * PI / 2, AIM_LINE + AIM_TICK * part / 4.0)
			var to: Vector3 = on_ring.call(side * PI / 2, AIM_LINE + AIM_TICK * (part + 1) / 4.0)
			_patch(mesh, [from - across, from + across, to + across, to - across], strength * 0.8)
	if landed_at != null:
		_dot(mesh, goal_point(landed_at, -0.06), 0.085, Palette.INK)
		_dot(mesh, goal_point(landed_at, -0.06), 0.06, Color.WHITE)
	mesh.surface_end()


## A four-cornered patch of the circle: gold, or red outside the goal.
func _patch(mesh: ImmediateMesh, corners: Array, strength: float) -> void:
	var middle: Vector3 = (corners[0] + corners[2]) / 2.0
	var colour := Palette.DANGER if absf(middle.x) > GOAL_HALF or middle.y > GOAL_TOP else Palette.GOLD
	for i in [0, 1, 2, 0, 2, 3]:
		mesh.surface_set_color(Color(colour, strength))
		mesh.surface_add_vertex(corners[i])


func _dot(mesh: ImmediateMesh, centre: Vector3, radius: float, colour: Color) -> void:
	for i in 20:
		for corner in [Vector2.ZERO, Vector2.from_angle(TAU * i / 20) * radius, Vector2.from_angle(TAU * (i + 1) / 20) * radius]:
			mesh.surface_set_color(colour)
			mesh.surface_add_vertex(centre + Vector3(corner.x, corner.y, 0))


## The keeper steps a little towards `side` (the pillo trick's tell), or back to the middle with 0.
func lean(side: int) -> void:
	if _lean:
		_lean.kill()
	_lean = create_tween()
	_lean.tween_property(keeper, "position:x", -side * 0.22, 0.35)


## Plays a kick aimed at `aim`: the run-up, the strike, the ball to where it went and the keeper's
## dive to `dive`; emits landed(result) when the ball is in, saved or gone. `kick_of` (dive) gives the
## kick at contact (game/shootout.gd). With a `scatter`, the circle of the aim shows from the strike
## on, or stays on from before it, and the ball leaves its mark.
func play_kick(aim: Vector2, dive: int, kick_of: Callable, scatter := -1.0) -> void:
	if marker.visible:
		show_aim(aim, scatter, true)
	_kick_tweens = _kick_tweens.filter(func(t: Tween) -> bool: return t.is_valid())
	_play(shooter, "run", 0.0, true)
	var tw := _kick_tween()
	tw.tween_property(shooter, "position", Vector3(0.22, 0, SPOT_Z - 0.4), RUN_UP)
	tw.tween_callback(func() -> void: _play(shooter, "kick", 1.0))
	tw.tween_interval(Models.KICK_CONTACT)
	tw.tween_callback(func() -> void: _strike(aim, dive, kick_of, scatter))


func _strike(aim: Vector2, dive: int, kick_of: Callable, scatter: float) -> void:
	sound.emit("kick", 1.0)
	var kick: Dictionary = kick_of.call(dive)
	var ended: String = kick.ended
	var at: Vector2 = kick.at
	if scatter >= 0.0:
		show_aim(aim, scatter, true)
	_dive(dive, at)
	var start := ball.position
	# To the goal's face, where every kick is decided; what comes after is _after's.
	var end := goal_point(at)
	if ended == "post":
		end = goal_point(Vector2(clampf(at.x, -1.0, 1.0), clampf(at.y, 0.0, 1.0)))
	var tw := _kick_tween()
	var lift := 0.25 + at.y * 0.2
	tw.tween_method(func(t: float) -> void:
		ball.position = start.lerp(end, t) + Vector3(0, sin(t * PI) * lift, 0)
		ball.rotation.x += 0.4, 0.0, 1.0, FLIGHT)
	tw.tween_callback(func() -> void:
		if scatter >= 0.0:
			landed_at = at
			_draw_aim(aim, 0.45)
		_after(kick, start, end))


## What the ball does once at the goal's face, at `end`, having come from `start`: into the net, off
## the keeper or the post, or on past the goal, on the side it went out by.
func _after(kick: Dictionary, start: Vector3, end: Vector3) -> void:
	sound.emit(LANDS[kick.ended][0], LANDS[kick.ended][1])
	var tw := _kick_tween()
	match kick.ended:
		"goal":
			tw.tween_property(ball, "position", Vector3(end.x * 0.95, minf(end.y, GOAL_TOP * 0.9), end.z + 0.45), 0.08)
			tw.tween_property(ball, "position", Vector3(end.x * 0.95, 0.11, end.z + 0.5), 0.35) \
				.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		"save":
			tw.tween_property(ball, "position", end + Vector3(end.x * 0.4 + 0.6, -end.y + 0.11, -2.2), 0.55) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		"post":
			tw.tween_property(ball, "position", end + Vector3(-end.x * 0.3, -end.y + 0.11, -2.6), 0.6) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_:
			var on := end + (end - start) * 0.9
			tw.tween_property(ball, "position", on, FLIGHT * 0.9)
			tw.tween_property(ball, "position", Vector3(on.x, 0.11, on.z + 0.5), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void: landed.emit(kick.result))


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
