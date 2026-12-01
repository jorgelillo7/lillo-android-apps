extends GutTest


func test_a_rising_text_draws_over_bursts_and_fades_whole() -> void:
	var world := Node3D.new()
	add_child_autofree(world)
	var label := LilloFx.rising_text(world, Vector3.ZERO, "−7", Color.RED, Color.BLACK)
	assert_gt(label.render_priority, 10, "letters over a burst's flash")
	assert_gt(label.outline_render_priority, 10, "outline over a burst's flash")
	await wait_seconds(0.9)
	assert_lt(label.modulate.a, 0.7, "fading")
	assert_almost_eq(label.outline_modulate.a, label.modulate.a, 0.1, "the outline fades with the letters")
	await wait_seconds(0.5)
	assert_false(is_instance_valid(label), "gone when done")
