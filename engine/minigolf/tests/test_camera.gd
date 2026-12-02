extends GutTest
## The chase camera: the shot follows the finger's line on screen whatever the camera's pose,
## the chase looks down the track, frames the cup ahead and never turns during a drag.

const SIZES := [Vector2i(540, 1170), Vector2i(1170, 540), Vector2i(2560, 1600)]


func _rig(size: Vector2i) -> MinigolfCameraRig:
	var port := SubViewport.new()
	port.size = size
	port.disable_3d = false
	add_child_autofree(port)
	var rig := MinigolfCameraRig.new()
	port.add_child(rig)
	rig.current = true
	return rig


## The on-screen direction from the ball of the world direction `angle` (degrees).
static func _screen_direction(rig: Camera3D, ball: Vector3, angle: float) -> Vector2:
	var a := deg_to_rad(angle)
	var tip := ball + Vector3(cos(a), 0, sin(a)) * 0.5
	return (rig.unproject_position(tip) - rig.unproject_position(ball)).normalized()


func test_the_shot_follows_the_line_drawn_on_screen() -> void:
	var hole := MinigolfCourses.by_id("meadow-5")
	for size in SIZES:
		var rig := _rig(size)
		var ball := hole.to_world(Vector2(3.6, 2.4)) + Vector3(0, MinigolfSim.RADIUS, 0)
		rig.chase(hole, ball)
		for pull in [0.0, MinigolfCameraRig.AIM_PULL, 1.0]:
			rig.hold_pull(pull)
			for k in 12:
				var drag := Vector2.from_angle(TAU * k / 12.0 + 0.1)
				var shot := MinigolfShot.aim(Vector2(500, 500), Vector2(500, 500) + drag * 200.0, 1000.0)
				var angle := rig.world_angle(shot.direction, ball)
				var on_screen := _screen_direction(rig, ball, angle)
				assert_almost_eq(on_screen.angle_to(shot.direction), 0.0, 0.01,
					"%s pull %.1f drag %d" % [size, pull, k])


func test_dragging_down_shoots_up_the_track_towards_the_cup() -> void:
	# Meadow 3 and Coast 4 are two cells wide, the tee and cup on the line between them.
	for id in ["meadow-1", "meadow-3", "coast-4"]:
		var hole := MinigolfCourses.by_id(id)
		var rig := _rig(Vector2i(540, 1170))
		var ball := hole.to_world(hole.tee) + Vector3(0, MinigolfSim.RADIUS, 0)
		rig.chase(hole, ball)
		var shot := MinigolfShot.aim(Vector2(270, 600), Vector2(270, 900), 540.0)
		var angle := rig.world_angle(shot.direction, ball)
		var cup := hole.to_world(hole.cup)
		var to_cup := rad_to_deg(atan2(cup.z - ball.z, cup.x - ball.x))
		assert_almost_eq(angle_difference(deg_to_rad(angle), deg_to_rad(to_cup)), 0.0, 0.02, id)


func test_the_chase_frames_the_cup_ahead_on_a_short_hole() -> void:
	var hole := MinigolfCourses.by_id("meadow-1")
	var rig := _rig(Vector2i(540, 1170))
	var ball := hole.to_world(hole.tee) + Vector3(0, MinigolfSim.RADIUS, 0)
	rig.chase(hole, ball)
	var cup := rig.unproject_position(hole.to_world(hole.cup))
	var at := rig.unproject_position(ball)
	assert_false(rig.is_position_behind(hole.to_world(hole.cup)))
	assert_between(cup.y, 1170 * 0.13, 1170 * 0.5)
	assert_between(at.y, 1170 * 0.5, 1170 * 0.85)
	assert_lt(at.y, 1170 * 0.85)
	assert_lt(rig.global_position.distance_to(ball), 14.0, "close behind the ball, not the whole-hole view")


func test_on_a_bend_the_chase_looks_down_the_leg_the_ball_is_on() -> void:
	# Meadow 2 runs up from the tee, then left to the cup.
	var hole := MinigolfCourses.by_id("meadow-2")
	var tee := hole.to_world(hole.tee)
	var yaw := MinigolfCameraRig.yaw_towards_track(hole, tee, 0.0)
	var forward := Vector2(-sin(yaw), -cos(yaw))
	assert_lt(forward.y, -0.6, "looks up the first leg")
	var corner := hole.to_world(Vector2(2.5, 0.5))
	yaw = MinigolfCameraRig.yaw_towards_track(hole, corner, 0.0)
	forward = Vector2(-sin(yaw), -cos(yaw))
	assert_lt(forward.x, -0.9, "then left along the second")


func test_the_camera_never_turns_during_a_drag() -> void:
	var hole := MinigolfCourses.by_id("meadow-2")
	var rig := _rig(Vector2i(540, 1170))
	var tee := hole.to_world(hole.tee)
	rig.chase(hole, tee)
	var corner := hole.to_world(Vector2(2.5, 0.5))
	var yaw := rig.global_rotation.y
	for i in 60:
		rig.follow(corner, 1.0 / 60.0, true, true)
	assert_almost_eq(rig.global_rotation.y, yaw, 0.0001)
	for i in 120:
		rig.follow(corner, 1.0 / 60.0, false, true)
	assert_gt(absf(angle_difference(rig.global_rotation.y, yaw)), 0.5, "turns once the drag is over")


func test_the_chase_sees_the_ball_past_the_lighthouse() -> void:
	var hole := MinigolfCourses.by_id("coast-5")
	var rig := _rig(Vector2i(540, 1170))
	var columns := MinigolfCameraRig.tall_columns(hole)
	assert_almost_eq(float(columns[0][2]), MinigolfCameraRig.TALL.lighthouse, 0.001, "the lighthouse stands on the track")
	var tower: Vector2 = columns[0][0]
	# Just beyond the lighthouse, seen from the tee's side.
	var ball := hole.to_world(tower / MinigolfHole.CELL + Vector2(0, -0.75)) + Vector3(0, MinigolfSim.RADIUS, 0)
	rig.chase(hole, ball)
	var eye := rig.global_position
	var steps := 40
	for i in steps + 1:
		var p := eye.lerp(ball, float(i) / steps)
		var flat := Vector2(p.x, p.z)
		if flat.distance_to(tower) < float(columns[0][1]):
			assert_gt(p.y, float(columns[0][2]), "the line of sight passes over the lighthouse")


func test_upright_the_chase_fills_the_frame_with_the_course() -> void:
	# Straight, wide (Drums), a bend, a jump, the lighthouse and ice with a drop.
	for id in ["meadow-1", "meadow-4", "meadow-2", "sierra-3", "coast-5", "sierra-6"]:
		var hole := MinigolfCourses.by_id(id)
		for size in [Vector2i(540, 1170), Vector2i(1080, 2424)]:
			var rig := _rig(size)
			var ball := hole.to_world(hole.tee) + Vector3(0, MinigolfSim.RADIUS, 0)
			rig.chase(hole, ball)
			var at := "%s at %s" % [id, size]
			var y: float = rig.unproject_position(ball).y / size.y
			assert_between(y, 0.78, 0.88, "the ball in the lower third, " + at)
			# The horizon: a point far ahead at the camera's own height.
			var ahead := -rig.global_basis.z
			ahead.y = 0.0
			var horizon := rig.global_position + ahead.normalized() * 1000.0
			var sky: float = 0.0 if rig.is_position_behind(horizon) else rig.unproject_position(horizon).y / size.y
			assert_lt(sky, 0.12, "sky at most a sliver at the top, " + at)
			var band := _rail_band_behind_tee(rig, hole, size)
			assert_lt(band, 0.02, "the rail behind the tee only a thin edge, " + at)


## The share of the screen's height the rail behind the tee takes, from its inner top edge to its
## outer foot, clipped to the frame.
static func _rail_band_behind_tee(rig: Camera3D, hole: MinigolfHole, size: Vector2i) -> float:
	var tee := hole.to_world(hole.tee)
	var cup := hole.to_world(hole.cup)
	var back := Vector2(tee.x - cup.x, tee.z - cup.z).normalized()
	var p := Vector2(tee.x, tee.z)
	while hole.cells.has(Vector2i(floori(p.x / MinigolfHole.CELL), floori(p.y / MinigolfHole.CELL))):
		p += back * 0.02
	var inner := p - back * MinigolfHole.RAIL_HALF * 2.0
	var outer := p + back * 0.3
	var top := Vector3(inner.x, tee.y + MinigolfHole.RAIL_HEIGHT, inner.y)
	var foot := Vector3(outer.x, tee.y, outer.y)
	var ys := []
	for q in [top, foot]:
		ys.append(2.0 if rig.is_position_behind(q) else rig.unproject_position(q).y / size.y)
	return maxf(0.0, minf(1.0, maxf(ys[0], ys[1])) - minf(1.0, minf(ys[0], ys[1])))


func test_upright_a_short_putt_keeps_the_frame() -> void:
	for id in ["meadow-1", "meadow-4"]:
		var hole := MinigolfCourses.by_id(id)
		var cup := hole.to_world(hole.cup)
		var tee := hole.to_world(hole.tee)
		var size := Vector2i(1080, 2424)
		var rig := _rig(size)
		var ball := cup + (tee - cup).normalized() * 0.9 + Vector3(0, MinigolfSim.RADIUS, 0)
		rig.chase(hole, ball)
		var y: float = rig.unproject_position(ball).y / size.y
		assert_between(y, 0.78, 0.88, "the ball stays in the lower third by the cup, " + id)
		assert_gt(rig.global_position.distance_to(ball), 6.0, "the camera does not dive onto a short putt, " + id)
		assert_lt(rig.unproject_position(cup).y, rig.unproject_position(ball).y, "the cup above the ball, " + id)
