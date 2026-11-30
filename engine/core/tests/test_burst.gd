extends GutTest


func test_a_burst_flashes_sprays_stars_and_frees_itself() -> void:
	var world := Node3D.new()
	add_child_autofree(world)
	var burst := LilloBurst.spawn(world, Vector3(1, 2, 3), Color.YELLOW)
	assert_eq(burst.position, Vector3(1, 2, 3))
	assert_eq(burst.find_children("*", "MeshInstance3D", false, false).size(), 1, "one flash")
	var stars: CPUParticles3D = burst.find_children("*", "CPUParticles3D", false, false)[0]
	assert_true(stars.emitting and stars.one_shot, "stars sprayed once")
	await wait_seconds(LilloBurst.SECONDS + 0.2)
	assert_false(is_instance_valid(burst), "gone when done")
