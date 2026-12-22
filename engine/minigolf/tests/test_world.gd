extends GutTest
## The world round a hole as the overview frames it.

## Phone upright (small and store size), tablet upright and tablet sideways.
const SIZES := [Vector2i(540, 1170), Vector2i(1080, 2424), Vector2i(1600, 2560), Vector2i(2560, 1600)]


func test_the_overview_never_cuts_a_cable_car_at_the_frame_edge() -> void:
	for n in MinigolfCourses.hole_count(2):
		var plain := MinigolfCourses.hole(2, n + 1)
		for hole in [plain, MinigolfCourses.mirrored(plain.id)]:
			_check_cable_cars(hole, hole != plain)


## Each cable car of `hole` is all inside the overview's frame or all outside it, at every size.
func _check_cable_cars(hole: MinigolfHole, mirrored: bool) -> void:
	for size in SIZES:
		var port := SubViewport.new()
		port.size = size
		add_child_autofree(port)
		var world := MinigolfWorld.new(MinigolfPalette.named("day"))
		port.add_child(world)
		world.build(hole)
		var rig := MinigolfCameraRig.new()
		port.add_child(rig)
		rig.current = true
		rig.frame(hole)
		# A whole pylon keeps a little air from the edge; a cut one has points beyond it.
		var frame := Rect2(Vector2.ZERO, Vector2(size)).grow(-0.01 * size.x)
		for outline in world.cable_cars:
			var inside := 0
			for p in outline:
				if not rig.is_position_behind(p) and frame.has_point(rig.unproject_position(p)):
					inside += 1
			gut.p("%s%s %s: %d of %d points in frame" % [hole.id, " mirrored" if mirrored else "", size, inside, outline.size()])
			assert_true(inside == 0 or inside == outline.size(), "%s%s at %s" % [hole.id, " mirrored" if mirrored else "", size])


func test_the_same_hole_again_is_put_back_and_not_built_again() -> void:
	var world := MinigolfWorld.new(MinigolfPalette.named("day"))
	add_child_autofree(world)
	var hole := MinigolfCourses.hole(0, 1)
	world.build(hole, {"flag": 0})
	var built := world._content
	world.celebrate()
	world.rattle()
	world._flag.position.y += 1.0
	world.build(hole, {"flag": 0})
	assert_same(world._content, built)
	assert_eq(world._flag.position, hole.to_world(hole.cup), "the flag is back in its cup")
	assert_true(world._flag_tweens.is_empty())
	world.build(hole, {"flag": 1})
	assert_not_same(world._content, built, "another flag is drawn")
	built = world._content
	world.set_palette(MinigolfPalette.night(), false)
	world.build(hole, {"flag": 1})
	assert_not_same(world._content, built, "and another palette")


func test_a_windmill_draws_every_blade_the_ball_can_hit() -> void:
	for course in MinigolfCourses.COURSES.size():
		for n in MinigolfCourses.hole_count(course):
			var hole := MinigolfCourses.hole(course, n + 1)
			for m in hole.movers:
				if m.kind != "windmill":
					continue
				var world := MinigolfWorld.new(MinigolfPalette.named("day"))
				add_child_autofree(world)
				world.build(hole)
				var node: MeshInstance3D = world._movers.filter(func(pair): return pair[0] == m)[0][1]
				var box := node.mesh.get_aabb()
				var reach: float = float(m.length) * MinigolfHole.CELL * 2.0
				# Two blades cross: the drawing reaches as far along z as along x.
				var want_z: float = reach if int(m.get("blades", 2)) > 1 else 0.2
				assert_almost_eq(box.size.x, reach, 0.05, hole.id)
				assert_true(box.size.z >= want_z - 0.05, "%s: %.2f across" % [hole.id, box.size.z])
