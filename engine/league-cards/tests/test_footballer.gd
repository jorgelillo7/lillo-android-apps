extends GutTest
## The footballer model and the clips of its football pack.

const Models := preload("res://view/models.gd")


## Where the right foot is, in fractions of the model's height from its hips, `at` seconds into
## `clip` (the model looks down +z).
func _foot(holder: Node3D, clip: String, at: float) -> Vector3:
	var player: AnimationPlayer = holder.get_meta("player")
	var skeleton: Skeleton3D = holder.find_children("*", "Skeleton3D", true, false)[0]
	player.play(clip)
	player.seek(at, true)
	skeleton.force_update_all_bone_transforms()
	var foot := skeleton.get_bone_global_pose(skeleton.find_bone("RightFoot")).origin
	var hips := skeleton.get_bone_global_pose(skeleton.find_bone("Hips")).origin
	var body: Node3D = holder.get_child(0)
	return (foot - hips) * skeleton.global_transform.basis.get_scale().y / (Models.native_height(body) * body.scale.y)


func test_the_footballer_has_its_clips_and_the_right_ones_loop() -> void:
	var holder := Models.footballer(2.0, null)
	add_child_autofree(holder)
	var player: AnimationPlayer = holder.get_meta("player")
	for clip in ["idle", "run", "jump", "kick", "header", "dive", "tackle", "hit", "fall", "celebrate", "cry", "cheer"]:
		assert_true(player.has_animation(clip), clip)
	for clip in Models.LOOPS:
		assert_eq(player.get_animation(clip).loop_mode, Animation.LOOP_LINEAR, clip + " loops")
	for clip in player.get_animation_list():
		if not Models.LOOPS.has(clip):
			assert_eq(player.get_animation(clip).loop_mode, Animation.LOOP_NONE, clip + " plays once")


func test_the_kick_sends_the_right_foot_forward_at_contact_and_brings_it_home() -> void:
	var holder := Models.footballer(2.0, null)
	add_child_autofree(holder)
	var rest := _foot(holder, "kick", 0.0)
	var contact := _foot(holder, "kick", Models.KICK_CONTACT)
	assert_gt(contact.z, rest.z + 0.1, "the foot is well forward, where the model looks, when it meets the ball")
	var home := _foot(holder, "kick", Models.KICK_SECONDS)
	assert_almost_eq(home.z, rest.z, 0.02, "back where it started")


func test_a_footballer_stands_as_tall_as_asked() -> void:
	var player := Models.footballer(2.0, StandardMaterial3D.new())
	add_child_autofree(player)
	var body: Node3D = player.get_child(0)
	assert_almost_eq(Models.native_height(body) * body.scale.y, 2.0, 0.01)
