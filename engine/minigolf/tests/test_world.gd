extends GutTest
## The world round a hole as the overview frames it.

## Phone upright (small and store size), tablet upright and tablet sideways.
const SIZES := [Vector2i(540, 1170), Vector2i(1080, 2424), Vector2i(1600, 2560), Vector2i(2560, 1600)]


func test_the_overview_never_cuts_a_cable_car_at_the_frame_edge() -> void:
	for n in MinigolfCourses.hole_count(2):
		var hole := MinigolfCourses.hole(2, n + 1)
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
				gut.p("%s %s: %d of %d points in frame" % [hole.id, size, inside, outline.size()])
				assert_true(inside == 0 or inside == outline.size(), "%s at %s" % [hole.id, size])
