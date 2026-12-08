extends GutTest
## Hole data: every hole is sound, the text form reads as described, walls come from the data.


func test_every_hole_is_sound() -> void:
	var holes := MinigolfCourses.all_holes()
	assert_eq(holes.size(), 18, "three courses of six holes")
	for hole in holes:
		assert_eq(hole.problems(), [], hole.id)


func test_broken_hole_data_is_reported() -> void:
	var hole := MinigolfHole.from_data({"rows": ["0g .. 0g", "0E .. .."], "tee": [0.5, 1.5], "cup": [5.5, 0.5],
		"bumpers": [[1.5, 0.5, 0.2]], "medals": [3, 2, 1], "solution": []})

	var found := hole.problems()
	assert_true(found.has("tee is on a ramp"))
	assert_true(found.has("cup is off the track"))
	assert_true(found.has("1 cells cannot be reached from the tee"))
	assert_true(found.has("an obstacle at [1.5, 0.5, 0.2] is off the track"))
	assert_true(found.has("medals must be three rising times"))
	assert_true(found.has("no reference run"))


func test_every_hole_has_a_par_its_reference_run_makes() -> void:
	var total := 0
	for hole in MinigolfCourses.all_holes():
		assert_eq(hole.par, hole.solution.size() + 1, "%s: one more than its reference run" % hole.id)
		total += hole.par
	assert_eq(total, 39, "par of the 18 holes")
	var broken := MinigolfHole.from_data({"rows": ["0g"], "tee": [0.5, 0.5], "cup": [0.5, 0.5],
		"medals": [1, 2, 3], "par": 1, "solution": [[0, 1], [0, 1]]})
	assert_true(broken.problems().has("par must be at least the reference run's shots"))


func test_cells_read_level_surface_ramp_and_boost() -> void:
	assert_eq(MinigolfHole.parse_cell("2s"), {"level": 2, "surface": "sand", "ramp": "", "boost": ""})
	assert_eq(MinigolfHole.parse_cell("0N").ramp, "N")
	assert_eq(MinigolfHole.parse_cell("1>").boost, "E")
	assert_eq(MinigolfHole.parse_cell(".."), {})
	assert_eq(MinigolfHole.parse_cell("0x"), {})


func test_a_ramp_rises_one_level_across_its_cell() -> void:
	var hole := MinigolfHole.from_data({"rows": ["0g 0E 1g"]})
	assert_almost_eq(hole.height_at(2.01, 1.0), 0.0, 0.01)
	assert_almost_eq(hole.height_at(3.0, 1.0), 0.25, 0.001)
	assert_almost_eq(hole.height_at(5.0, 1.0), 0.5, 0.001)
	assert_true(is_nan(hole.height_at(7.0, 1.0)))
	assert_eq(hole.gradient_at(3.0, 1.0), Vector2(0.25, 0))


func test_rails_are_merged_into_long_walls_with_no_joints() -> void:
	var hole := MinigolfHole.from_data({"rows": ["0g 0g 0g 0g"]})
	assert_eq(hole.walls.size(), 4, "one rail per side of a straight lane")
	var hole2 := MinigolfHole.from_data({"rows": ["0g 0g", "0g 0g"], "open": ["0,0,N"]})
	assert_eq(hole2.walls.size(), 4, "the open edge leaves the north rail half as long")
	for w in hole2.walls:
		if w.dir == "N":
			assert_almost_eq(w.a.distance_to(w.b), 2.0, 0.001)


func test_a_higher_neighbour_is_a_cliff_and_a_lower_one_a_drop() -> void:
	var hole := MinigolfHole.from_data({"rows": ["1g", "0g"]})
	var cliffs := hole.walls.filter(func(w: Dictionary) -> bool: return w.kind == "cliff")
	assert_eq(cliffs.size(), 1)
	assert_almost_eq(cliffs[0].top, 0.5, 0.001)
	assert_almost_eq(cliffs[0].a.y, 2.0, 0.001)
