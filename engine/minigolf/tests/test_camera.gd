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


func test_upright_the_chase_frames_every_hole_at_the_tee_midway_and_by_the_cup() -> void:
	for c in MinigolfCourses.course_count():
		for n in MinigolfCourses.hole_count(c):
			var hole := MinigolfCourses.hole(c, n + 1)
			for place in ["tee", "mid", "putt"]:
				for size in [Vector2i(1080, 2424), Vector2i(540, 1170)]:
					var rig := _rig(size)
					var ball := _ball_at(hole, place)
					if place == "tee":
						rig.chase(hole, ball)
					else:
						# Arrive as in play: chased from a little way back along the track, then followed.
						rig.chase(hole, _ball_at(hole, place, 2.6))
						for i in 90:
							rig.follow(ball, 0.1, false, true)
					var at := "%s %s %s" % [hole.id, place, size]
					var f := frame_of(rig, hole, ball, size)
					assert_between(f.ball, 0.69, 0.87, "(d) the ball in its band, " + at)
					assert_true(f.look_in, "(b) the look point on the island, " + at)
					assert_lt(f.band, RAIL_BAND_TEE if place == "tee" else RAIL_BAND, "(c) the rail behind the ball a thin edge, " + at)
					assert_true(f.left >= 0.02 and f.right <= 0.98, "(e) the track's sides inside the frame, " + at)
					assert_true(f.goal, "(a) the way ahead in the frame below the clock, " + at)
					assert_lt(f.sky, 0.12, "open sky at most a sliver at the top, " + at)


## (c): behind the tee a low curb at most; elsewhere a full rail, at a slant on a bend, at most this.
const RAIL_BAND_TEE := 0.02
const RAIL_BAND := 0.026


## The ball on `hole` at its tee, halfway along the way to the cup, or a short putt from it (`back`
## metres earlier along the way).
static func _ball_at(hole: MinigolfHole, place: String, back := 0.0) -> Vector3:
	var tee := hole.to_world(hole.tee)
	var cup := hole.to_world(hole.cup)
	var p := Vector2(tee.x, tee.z)
	if place != "tee":
		var length := 0.0
		var m := 0.0
		while m < 60.0:
			var q: Vector2 = MinigolfCameraRig.track_point(hole, tee, m)
			if q.distance_to(Vector2(cup.x, cup.z)) < 0.05:
				break
			m += 0.25
		length = m
		var target := maxf(0.0, (length / 2.0 if place == "mid" else length - 0.9) - back)
		p = MinigolfCameraRig.track_point(hole, tee, target)
	# A ball never rests over a jump's gap: it lands on the far side.
	var m2 := 0.0
	while is_nan(hole.height_at(p.x, p.y)) and m2 < 6.0:
		m2 += 0.25
		p += (Vector2(cup.x, cup.z) - p).normalized() * 0.25
	var h := hole.height_at(p.x, p.y)
	return Vector3(p.x, h, p.y) + Vector3(0, MinigolfSim.RADIUS, 0)


## The framing measures (a) to (e) of the chase as it is now, in shares of the screen.
static func frame_of(rig: MinigolfCameraRig, hole: MinigolfHole, ball: Vector3, size: Vector2i) -> Dictionary:
	var h := float(size.y)
	var w := float(size.x)
	var out := {}
	out.ball = rig.unproject_position(ball).y / h
	var forward := Vector2(-sin(rig._yaw), -cos(rig._yaw))
	var right := Vector3(cos(rig._yaw), 0, -sin(rig._yaw))
	var look := Vector2(ball.x, ball.z) + forward * rig._look
	# The islet reaches RIM beyond the track's bounds.
	out.look_in = hole.bounds().grow(MinigolfWorld.RIM).has_point(look)
	# (c) the rail straight behind the ball, if within 2.5 m.
	out.band = 0.0
	var p := Vector2(ball.x, ball.z)
	for i in 50:
		var next := p - forward * 0.05
		if not hole.cells.has(Vector2i(floori(next.x / MinigolfHole.CELL), floori(next.y / MinigolfHole.CELL))):
			var wall: Variant = null
			for candidate in hole.walls:
				if candidate.kind == "rail" \
						and Geometry2D.get_closest_point_to_segment(p, candidate.a, candidate.b).distance_to(p) < 0.35:
					wall = candidate
					break
			if wall == null:
				break
			var curb: bool = hole.is_behind_tee(wall, MinigolfCameraRig.tee_heading(hole))
			var floor_y := ball.y - MinigolfSim.RADIUS
			var inner := p + forward * MinigolfHole.RAIL_HALF * 2.0
			var outer := p if curb else p - forward * 0.3
			var top := MinigolfHole.TEE_CURB_HEIGHT if curb else MinigolfHole.RAIL_HEIGHT
			var ys := []
			for q in [Vector3(inner.x, floor_y + top, inner.y), Vector3(outer.x, floor_y, outer.y)]:
				ys.append(2.0 if rig.is_position_behind(q) else rig.unproject_position(q).y / h)
			out.band = maxf(0.0, minf(1.0, maxf(ys[0], ys[1])) - minf(1.0, minf(ys[0], ys[1])))
			break
		p = next
	# (e) the track's edges level with the ball, when within reach.
	out.left = 1.0
	out.right = 0.0
	for sign in [-1.0, 1.0]:
		var e := 0.0
		while e < MinigolfCameraRig.SIDE_REACH:
			var q: Vector3 = ball + right * sign * (e + 0.1)
			if not hole.cells.has(Vector2i(floori(q.x / MinigolfHole.CELL), floori(q.z / MinigolfHole.CELL))):
				var x: float = rig.unproject_position(q + right * sign * 0.3).x / w
				if sign < 0.0:
					out.left = x
				else:
					out.right = x
				break
			e += 0.1
	if out.left == 1.0:
		out.left = 0.5
	if out.right == 0.0:
		out.right = 0.5
	# (a) the way ahead.
	out.goal = true
	var g: Variant = MinigolfCameraRig.track_point(hole, ball, MinigolfCameraRig.GOAL_AHEAD)
	if g != null:
		var gv: Vector2 = g
		if (gv - Vector2(ball.x, ball.z)).dot(forward) > 0.5:
			var goal := Vector3(gv.x, ball.y, gv.y)
			var at := rig.unproject_position(goal)
			out.goal = not rig.is_position_behind(goal) and at.y >= h * 0.15 and at.x >= 0.0 and at.x <= w
	# The open sky: the horizon straight ahead, at the camera's height.
	var ahead := -rig.global_basis.z
	ahead.y = 0.0
	var horizon := rig.global_position + ahead.normalized() * 1000.0
	out.sky = 0.0 if rig.is_position_behind(horizon) else rig.unproject_position(horizon).y / h
	return out


## Phone upright (small and store size), phone sideways, tablet sideways and upright.
const OVERVIEW_SIZES := [Vector2i(540, 1170), Vector2i(1080, 2424), Vector2i(1170, 540), Vector2i(2560, 1600),
	Vector2i(1600, 2560)]


func test_the_overview_shows_every_hole_landmark_whole_and_clear_of_the_hud() -> void:
	for c in MinigolfCourses.course_count():
		for n in MinigolfCourses.hole_count(c):
			var plain := MinigolfCourses.hole(c, n + 1)
			for hole in [plain, MinigolfCourses.mirrored(plain.id)]:
				_check_landmark_framing(hole, hole != plain)


## The overview of `hole` shows its landmark whole, clear of the HUD, at every size.
func _check_landmark_framing(hole: MinigolfHole, mirrored: bool) -> void:
	var points := MinigolfCameraRig.landmark_points(hole)
	for size in OVERVIEW_SIZES:
		var rig := _rig(size)
		rig.frame(hole)
		var whole := true
		var clear := true
		for p in points:
			var at := rig.unproject_position(p) / Vector2(size)
			whole = whole and not rig.is_position_behind(p) and Rect2(0, 0, 1, 1).has_point(at)
			clear = clear and MinigolfCameraRig.landmark_clear_of_hud(at, size.x < size.y)
		var what := "%s%s at %s" % [hole.id, " mirrored" if mirrored else "", size]
		assert_true(whole, "the landmark whole in the frame, " + what)
		assert_true(clear, "the landmark clear of the HUD, " + what)
		# The track keeps the limits the plain overview gives it: nothing of it above the
		# clock's top edge or under the hint at the bottom, and a little air at the sides.
		var b := hole.bounds()
		for x in [b.position.x, b.end.x]:
			for z in [b.position.y, b.end.y]:
				var q := rig.unproject_position(Vector3(x, hole.lowest_level() * MinigolfHole.LEVEL, z)) / Vector2(size)
				assert_true(q.x >= 0.03 and q.x <= 0.97 and q.y >= 0.12 and q.y <= 0.95,
					"track corner %s, %s" % [q, what])


func test_the_hud_stays_where_the_overview_leaves_it_room() -> void:
	# Canvases (the stretched viewport) of a phone upright, a store-size phone, a tablet upright and
	# sideways, and a phone sideways.
	for canvas in [Vector2i(720, 1560), Vector2i(720, 1616), Vector2i(720, 1152), Vector2i(1152, 720),
			Vector2i(1560, 720)]:
		for language in ["es", "en"]:
			var texts := MinigolfTexts.for_language(language)
			var port := SubViewport.new()
			port.size = canvas
			add_child_autofree(port)
			var ui := MinigolfUi.new(MinigolfPalette.named("day"), texts, autofree(LilloAudio.new({})))
			port.add_child(ui)
			# A phone's status bar above it: 48 px of the canvas, about 32 dp.
			ui.root.add_theme_constant_override("margin_top", 48)
			# The widest hole label the HUD shows: today's round with the longest hole's name, on a
			# night twist. (A pass-and-play turn with a very long player's name may reach wider.)
			var widest := ""
			for c in MinigolfCourses.course_count():
				for n in MinigolfCourses.hole_count(c):
					var label := "%s · %s" % [texts.hole_of % [3, 3], MinigolfCourses.hole(c, n + 1).name_in(language)]
					widest = label if label.length() > widest.length() else widest
			ui.show_hud(widest, false, MinigolfTwist.NIGHT)
			ui.clock_label.text = "188,8 s"
			await wait_process_frames(2)
			var upright: bool = canvas.x < canvas.y
			var parts: Array[Rect2] = [ui.clock_plate_node.get_global_rect()]
			for label: Label in [ui.hole_label, ui.strokes_label]:
				var font := label.get_theme_font("font")
				var width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
					label.get_theme_font_size("font_size")).x + label.get_theme_constant("outline_size")
				var r := label.get_global_rect()
				parts.append(Rect2(r.get_center().x - width / 2.0, r.position.y, width, r.size.y))
			var at := "%s at %s" % [widest, canvas]
			for r in parts:
				var share := Rect2(r.position / Vector2(canvas), r.size / Vector2(canvas))
				if upright:
					assert_lt(share.end.y, MinigolfCameraRig.HUD_BAND_UPRIGHT, "HUD %s above the band, %s" % [share, at])
				else:
					assert_true(MinigolfCameraRig.HUD_SIDEWAYS.encloses(share), "HUD %s in its room, %s" % [share, at])
			var back := ui.hud_back.get_global_rect()
			var back_share := Rect2(back.position / Vector2(canvas), back.size / Vector2(canvas))
			if upright:
				assert_lt(back_share.end.y, MinigolfCameraRig.HUD_BAND_UPRIGHT, "back above the band at %s" % canvas)
			else:
				assert_true(MinigolfCameraRig.BACK_SIDEWAYS.encloses(back_share), "back %s in its room at %s" % [back_share, canvas])
