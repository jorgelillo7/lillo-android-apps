extends GutTest
## The footballer model, its clips and the kick built on it.

const Models := preload("res://view/models.gd")


func _foot(clip: Animation, at: float) -> Vector3:
	var body: Node3D = load(Models.DIR + Models.MODEL).instantiate()
	var skeleton: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var to_body: Transform3D = (skeleton.get_parent() as Node3D).transform * skeleton.transform
	for bone in ["RightUpLeg", "RightLeg"]:
		var track := clip.find_track(NodePath("Root/Skeleton3D:" + bone), Animation.TYPE_ROTATION_3D)
		skeleton.set_bone_pose_rotation(skeleton.find_bone(bone), clip.rotation_track_interpolate(track, at))
	var foot := (to_body * Models.posed(skeleton, skeleton.find_bone("RightFoot"))).origin
	body.free()
	return foot


func test_the_footballer_has_its_clips() -> void:
	var library := Models.library()
	for clip in ["idle", "run", "jump", "kick"]:
		assert_true(library.has_animation(clip), clip)


func test_the_kick_swings_back_then_sends_the_right_foot_forward_and_up() -> void:
	var kick := Models.library().get_animation("kick")
	var rest := _foot(kick, 0.0)
	var back := _foot(kick, Models.KICK_SECONDS * 0.35)
	assert_lt(back.z, rest.z, "the swing starts backwards")
	var contact := _foot(kick, Models.KICK_SECONDS * 0.6)
	assert_gt(contact.z, rest.z + 0.3, "forward, where the model looks")
	assert_gt(contact.y, rest.y + 0.2, "and up")
	var home := _foot(kick, Models.KICK_SECONDS)
	assert_almost_eq(home.z, rest.z, 0.01, "back where it started")


func test_a_footballer_stands_as_tall_as_asked() -> void:
	var player := Models.footballer(2.0, StandardMaterial3D.new())
	add_child_autofree(player)
	var body: Node3D = player.get_child(0)
	assert_almost_eq(Models.native_height(body) * body.scale.y, 2.0, 0.01)
