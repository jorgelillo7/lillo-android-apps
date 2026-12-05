extends GutTest
## LilloRibbonTrail: a ribbon through the last places, fading and narrowing to its tail, coloured
## by the game, gone while still, and short of the places it keeps.


func _trail() -> LilloRibbonTrail:
	var trail := LilloRibbonTrail.new()
	add_child_autofree(trail)
	return trail


func _move(trail: LilloRibbonTrail, steps: int, width := 0.2, alpha := 1.0) -> int:
	var drawn := 0
	for i in steps:
		drawn = trail.draw(Vector3(i * 0.1, 0, 0), width, alpha)
	return drawn


func test_a_moving_head_leaves_a_ribbon_of_its_last_places() -> void:
	var trail := _trail()
	trail.length = 8
	assert_eq(_move(trail, 5), 10, "two vertices a place")
	assert_eq(_move(trail, 30), 16, "never more places than it keeps")


func test_nothing_is_drawn_while_it_is_faded_out() -> void:
	var trail := _trail()
	assert_eq(_move(trail, 6, 0.2, 0.0), 0)
	trail.clear()
	assert_eq(trail.draw(Vector3.ZERO, 0.2, 1.0), 0, "one place is no ribbon")


func test_it_fades_and_narrows_towards_the_tail_in_the_games_colours() -> void:
	var trail := _trail()
	trail.colour_at = LilloRibbonTrail.blend(Color.RED, Color.BLUE)
	_move(trail, 10, 0.3, 0.8)
	var arrays := (trail.mesh as ImmediateMesh).surface_get_arrays(0)
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	assert_almost_eq(colours[0].a, 0.8, 0.001, "the head at full alpha")
	assert_true(colours[0].r > 0.9 and colours[0].b < 0.1, "red at the head")
	var last := colours.size() - 1
	assert_almost_eq(colours[last].a, 0.0, 0.001, "nothing at the tail")
	assert_gt(colours[last - 2].b, colours[last - 2].r, "bluer towards the tail")
	assert_almost_eq(vertices[0].distance_to(vertices[1]), 0.6, 0.001, "full width at the head")
	assert_almost_eq(vertices[last].distance_to(vertices[last - 1]), 0.0, 0.001, "none at the tail")


func test_a_rainbow_runs_through_the_hues() -> void:
	var colour_at := LilloRibbonTrail.rainbow(func() -> float: return 0.0)
	assert_ne(colour_at.call(0.0), colour_at.call(0.33))
	assert_ne(colour_at.call(0.33), colour_at.call(0.66))
