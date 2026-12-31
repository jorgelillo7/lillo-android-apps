## The squad's designed soldiers (assets/soldiers): light enough for a crowd, able to run and shoot,
## and standing in a crowd that keeps to its width.
extends GutTest


func test_every_soldier_runs_and_shoots_within_the_crowd_s_triangles() -> void:
	for name: String in SummandosSoldiers.HEIGHTS:
		assert_true(SummandosSoldiers.exists(name), name)
		for clip in [SummandosWorld.RUN, SummandosWorld.SHOOT]:
			var poses := LilloPoseBaker.bake(self, SummandosSoldiers.scene(name), clip, 2, 1.0, ["face", "stapler", "pen"])
			var indices: PackedInt32Array = poses[0].surface_get_arrays(0)[Mesh.ARRAY_INDEX]
			assert_eq(poses[0].get_surface_count(), 1, "%s is one surface" % name)
			assert_lte(indices.size() / 3, SummandosWorld.SQUAD_TRIANGLES, "%s %s" % [name, clip])


func test_the_crowd_stands_behind_its_leader_in_the_ground_it_is_given() -> void:
	for count in [0, 1, 12, 100, 200, 600]:
		var crowd := SummandosSoldiers.crowd(count, 5.5, 5.0, 0.3)
		assert_eq(crowd.points.size(), count, "everyone is drawn")
		for point: Vector3 in crowd.points:
			assert_lt(absf(point.x), 5.0 + 0.3 * point.z + 0.2, "%d inside the narrowing view" % count)
			assert_between(point.z, -5.5 - SummandosSoldiers.BEHIND - 0.1, -0.4)


func test_a_bigger_squad_covers_more_ground_with_smaller_soldiers() -> void:
	var before := 0.0
	var size := INF
	for count in [15, 50, 100, 200, 350, 500, 600]:
		var stand := SummandosSoldiers.stand_off(count)
		var crowd := SummandosSoldiers.crowd(count, 5.0 * stand.y, 4.6 * stand.y, 0.3)
		var box := AABB(crowd.points[0], Vector3.ZERO)
		for point: Vector3 in crowd.points:
			box = box.expand(point)
		assert_gt(box.size.x * box.size.z, before, "%d cover more than fewer do" % count)
		before = box.size.x * box.size.z
		assert_lte(SummandosSoldiers.size_in(count), size)
		size = SummandosSoldiers.size_in(count)


func test_lead_band_and_wood_stand_apart_beside_every_squad() -> void:
	for theme in SummandosPalette.NAMES:
		for squad in SummandosPalette.SQUADS:
			var trim := SummandosSoldiers.trim(SummandosPalette.named(theme, squad))
			assert_gt(LilloColours.worst_difference(trim, SummandosPalette.PENCIL_WOOD), SummandosPalette.MIN_DIFFERENCE,
				"%s squad's band beside its wood by %s" % [squad, theme])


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


## Up to the last one drawn, the whole squad stands above the screen's lower edge, and a bigger squad is seen from further.
func test_a_big_squad_is_whole_on_the_screen() -> void:
	var far := 0.0
	for count in [300, 600, 1200, 1600]:
		var rig := SummandosWorld.RIG_UPRIGHT * SummandosSoldiers.stand_off(count)
		var view := {"height": rig.x, "back": rig.y, "ahead": rig.z, "look_y": 0.0}
		assert_almost_eq(rig.z, SummandosWorld.RIG_UPRIGHT.z, 0.01)
		assert_gt(SummandosSoldiers.reach(SummandosSoldiers.stand_off(count)), far)
		far = SummandosSoldiers.reach(SummandosSoldiers.stand_off(count))
		var half := tan(deg_to_rad(SummandosWorld.FOV_UPRIGHT) * 0.5) / 0.45
		var lowest := minf(1.5, atan2(rig.x, rig.y + rig.z) + atan(half * SummandosWorld.FOOT))
		var crowd := SummandosSoldiers.crowd(count, rig.y - rig.x / tan(lowest) - SummandosSoldiers.BEHIND, 5.0, 0.1)
		assert_eq(crowd.points.size(), count, "everyone is drawn")
		for point: Vector3 in crowd.points:
			assert_lt(SummandosWorld.screen_point(view, point, SummandosWorld.FOV_UPRIGHT, true, 0.45).y, 0.985)
