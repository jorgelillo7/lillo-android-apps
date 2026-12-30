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


func test_the_crowd_stands_behind_its_leader_within_its_width() -> void:
	for count in [0, 1, 12, 100, 600]:
		var crowd := SummandosSoldiers.crowd(count, 9.0)
		assert_eq(crowd.points.size(), count)
		assert_lte(crowd.half_width, 4.5)
		for point: Vector3 in crowd.points:
			assert_between(point.x, -4.8, 4.8)
			assert_lt(point.z, -0.2)
