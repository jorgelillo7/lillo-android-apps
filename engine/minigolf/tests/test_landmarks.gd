extends GutTest
## The landmarks made in Blender, as the world reads them.

const PARTS := {
	"windmill": ["body", "sails"], "lighthouse": ["body", "lamp", "lamp_frame"], "fountain": ["body", "water"],
	"beach_bar": ["body", "canopy"], "bandstand": ["body", "canopy"], "aqueduct": ["deck", "pier", "arch"],
	"cable_car": ["pylon", "cabin"],
}


func test_every_landmark_has_the_parts_the_world_draws() -> void:
	for kind in PARTS:
		var parts := MinigolfLandmarkKit.parts(kind)
		for part in PARTS[kind]:
			assert_true(parts.has(part), "%s has %s" % [kind, part])
			if parts.has(part):
				var points: PackedVector3Array = parts[part].points
				assert_gt(points.size(), 0, "%s %s has triangles" % [kind, part])
				assert_eq(points.size() % 3, 0, "%s %s is whole triangles" % [kind, part])


func test_every_face_has_a_colour_in_every_look() -> void:
	for kind in PARTS:
		for part in MinigolfLandmarkKit.parts(kind).values():
			for role in part.roles:
				for look in MinigolfPalette.WORLDS:
					var colours: Dictionary = MinigolfPalette.LOOKS[look]
					assert_true(role in MinigolfLandmarkKit.DERIVED or colours.has(role),
						"%s: role %s in %s" % [kind, role, look])
			var shades: PackedFloat32Array = part.shades
			for s in shades:
				assert_between(s, 0.4, 2.0, "%s shade" % kind)


func test_the_fountain_water_carries_its_flow() -> void:
	# Running water is drawn by the water shader, which reads the flow from the UVs.
	var water: Dictionary = MinigolfLandmarkKit.parts("fountain").water
	assert_eq(water.uvs.size(), water.points.size(), "a UV per corner")
	var along := 0.0
	for uv: Vector2 in water.uvs:
		along = maxf(along, uv.y)
	assert_gt(along, 1.0, "the streams' v runs along them")
	var st := MinigolfMeshKit.begin()
	MinigolfLandmarkKit.draw_water(st, "fountain", "water", Transform3D())
	var arrays := st.commit_to_arrays()
	assert_eq((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), water.points.size())


func test_the_lighthouse_lamp_stays_where_the_beam_starts() -> void:
	var lamp := MinigolfLandmarkKit.pivot("lighthouse", "lamp")
	assert_almost_eq(lamp.origin, Vector3(0, 2.56, 0), Vector3.ONE * 0.001)
	assert_eq(MinigolfLandmarkKit.pivot("lighthouse", "lamp_frame").origin, lamp.origin)


func test_the_coast_lighthouse_stands_inside_the_obstacle_the_ball_meets() -> void:
	# Coast 5's lighthouse is a round bumper of 0.4 cells: its foot must not reach past it.
	var radius := 0.4 * MinigolfHole.CELL
	for p in MinigolfLandmarkKit.parts("lighthouse").body.points:
		if p.y < 1.0:
			assert_true(Vector2(p.x, p.z).length() <= radius + 0.001, "foot at %s" % p)


func test_a_drawn_landmark_wears_the_course_stripe() -> void:
	var st := MinigolfMeshKit.begin()
	var colours := MinigolfPalette.named("day")
	MinigolfLandmarkKit.draw(st, "windmill", "body", Transform3D(), colours, MinigolfPalette.stripe(2))
	var arrays := st.commit_to_arrays()
	var seen: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var stripe := MinigolfPalette.stripe(2)
	var violet := false
	for c in seen:
		# Shaded towards the foot: the stripe's hue, a little darker.
		if absf(c.h - stripe.h) < 0.01 and c.v <= stripe.v + 0.001 and c.v > stripe.v * 0.8:
			violet = true
	assert_true(violet, "the windmill's band wears the Sierra's stripe")


func test_the_camera_knows_how_tall_every_landmark_is() -> void:
	# Prop kinds the camera tilts over, by the model that draws them.
	var models := {"lighthouse": "lighthouse", "windmill_house": "windmill", "windmill": "windmill",
		"bandstand": "bandstand", "beach_bar": "beach_bar", "cable_car": "cable_car", "fountain": "fountain"}
	for kind in models:
		var top := -INF
		for part in MinigolfLandmarkKit.parts(models[kind]).values():
			for p in part.points:
				top = maxf(top, (part.pivot * p).y)
		assert_true(MinigolfCameraRig.TALL.has(kind), "%s is in TALL" % kind)
		assert_gte(float(MinigolfCameraRig.TALL.get(kind, 0.0)), top, "%s: TALL covers its model" % kind)


func test_the_overview_reach_covers_every_landmark_model() -> void:
	for kind in ["windmill_house", "lighthouse", "bandstand", "beach_bar", "fountain", "cable_car"]:
		var model: String = MinigolfCameraRig.MODEL_OF.get(kind, kind)
		var reach := MinigolfCameraRig.landmark_reach(kind)
		var widest := 0.0
		for part_name: String in MinigolfLandmarkKit.parts(model):
			if part_name == "cabin":
				continue
			var part: Dictionary = MinigolfLandmarkKit.parts(model)[part_name]
			# A turning part is checked at every eighth of a turn.
			for k in 8 if part_name in MinigolfCameraRig.TURNING else 1:
				var turn := Transform3D(Basis(Vector3.BACK, TAU * k / 8.0), Vector3.ZERO)
				for p: Vector3 in part.points:
					var at: Vector3 = part.pivot * turn * p * MinigolfWorld.LANDMARK_SCALE
					widest = maxf(widest, Vector2(at.x, at.z).length())
		assert_gte(reach + 0.001, widest, "%s: the overview's reach covers its model" % kind)
