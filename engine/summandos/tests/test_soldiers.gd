## The squad's designed soldiers (assets/soldiers): light enough for a crowd, able to run and shoot,
## and standing in a crowd that keeps to its width.
extends GutTest


func test_every_soldier_runs_and_shoots_within_the_crowd_s_triangles() -> void:
	for name: String in SummandosSoldiers.HEIGHTS:
		assert_true(SummandosSoldiers.exists(name), name)
		for clip in [SummandosWorld.RUN, SummandosWorld.SHOOT]:
			var poses := LilloPoseBaker.bake(self, SummandosSoldiers.scene(name), clip, 2, 1.0)
			var indices: PackedInt32Array = poses[0].surface_get_arrays(0)[Mesh.ARRAY_INDEX]
			assert_eq(poses[0].get_surface_count(), 1, "%s is one surface" % name)
			assert_lte(indices.size() / 3, SummandosWorld.SQUAD_TRIANGLES, "%s %s" % [name, clip])


func test_the_crowd_stands_behind_its_leader_in_the_ground_it_is_given() -> void:
	for count in [0, 1, 12, 100, 200, 600]:
		var crowd := SummandosSoldiers.crowd(count, 4.0, 5.0, 0.4)
		assert_eq(crowd.points.size(), SummandosSoldiers.drawn(count))
		for point: Vector3 in crowd.points:
			assert_lt(absf(point.x), 5.0 + 0.4 * point.z + 0.15, "inside the narrowing view")
			assert_between(point.z, -4.0 - SummandosSoldiers.BEHIND - 0.1, -0.4)


func test_every_soldier_is_drawn_up_to_two_hundred_and_more_always_draw_more() -> void:
	assert_eq(SummandosSoldiers.drawn(200), 200)
	assert_gt(SummandosSoldiers.drawn(500), SummandosSoldiers.drawn(300))
	assert_lte(SummandosSoldiers.drawn(SummandosWorld.SOLDIER_CAPACITY), SummandosWorld.SOLDIER_CAPACITY)


func test_the_wood_stands_out_from_every_squad_for_everyone() -> void:
	for theme in SummandosPalette.NAMES:
		for squad in SummandosPalette.SQUADS:
			var colour: Color = SummandosPalette.named(theme, squad).squad
			assert_gt(LilloColours.worst_difference(colour, SummandosSoldiers.wood(colour)), SummandosPalette.MIN_DIFFERENCE,
				"%s squad beside its wood by %s" % [squad, theme])


func test_the_ruler_stays_apart_from_every_squad_and_boss_for_everyone() -> void:
	for theme in SummandosPalette.NAMES:
		for deck in ["ruler", "ruler_grain"]:
			for squad in SummandosPalette.SQUADS:
				var colours := SummandosPalette.named(theme, squad)
				assert_gt(LilloColours.worst_difference(colours.squad, colours[deck]), SummandosPalette.MIN_DIFFERENCE,
					"%s squad on the %s %s" % [squad, theme, deck])
			for boss in SummandosPalette.BOSS_COLOURS:
				assert_gt(LilloColours.worst_difference(boss, SummandosPalette.named(theme)[deck]), SummandosPalette.MIN_DIFFERENCE,
					"boss %s on the %s %s" % [boss.to_html(false), theme, deck])
