extends SceneTree
## Prints, for every hole, the ball's place at the tee, halfway and a short putt from the cup (and
## where the camera arrives from), as `id place x,z from_x,from_z`, for screenshots of the chase.


func _init() -> void:
	var script: GDScript = load("res://tests/test_camera.gd")
	for c in MinigolfCourses.course_count():
		for n in MinigolfCourses.hole_count(c):
			var hole := MinigolfCourses.hole(c, n + 1)
			for place in ["tee", "mid", "putt"]:
				var at: Vector3 = script._ball_at(hole, place)
				var from: Vector3 = at if place == "tee" else script._ball_at(hole, place, 2.6)
				print("%s %s %.3f,%.3f %.3f,%.3f" % [hole.id, place, at.x, at.z, from.x, from.z])
	quit()
