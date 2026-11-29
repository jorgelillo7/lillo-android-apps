extends RefCounted
## The footballers: Kenney's Animated Characters (CC0, assets/players, committed whole), one model
## with idle, run and jump clips, plus a kick built here from the idle, dressed in a kit drawn by tools/generate_kit.py and coloured per
## team by kit.gdshader. Null without the model, so the arena falls back to LilloFigure.

const DIR := "res://assets/players/"
const MODEL := "characterMedium.fbx"
## The clip in each animation file, as Godot names it, and the name the game plays it by.
const CLIPS := {"idle": "Root|Idle", "run": "Root|Run", "jump": "Root|Jump"}
const KIT_SHADER := preload("res://view/kit.gdshader")
## How long a kick takes, and when in it the foot meets the ball.
const KICK_SECONDS := 0.4
const KICK_CONTACT := 0.24

static var _library: AnimationLibrary
static var _height := 0.0


static func available() -> bool:
	return ResourceLoader.exists(DIR + MODEL)


## The three clips from their own files, once, as one library.
static func library() -> AnimationLibrary:
	if _library:
		return _library
	_library = AnimationLibrary.new()
	for name in CLIPS:
		var scene: Node = load(DIR + name + ".fbx").instantiate()
		var player: AnimationPlayer = scene.find_children("*", "AnimationPlayer", true, false)[0]
		var clip: Animation = player.get_animation(CLIPS[name]).duplicate()
		clip.loop_mode = Animation.LOOP_NONE if name == "jump" else Animation.LOOP_LINEAR
		_library.add_animation(name, clip)
		scene.free()
	_library.add_animation("kick", _kick(_library.get_animation("idle")))
	return _library


## A right-foot kick on top of the idle pose: the thigh swings back with the knee bent, then
## through and up with the leg straight, then home. The swing axis is the one that sends the
## foot forward (+z, where the model looks), measured on the model's own skeleton.
static func _kick(idle: Animation) -> Animation:
	var kick: Animation = idle.duplicate(true)
	kick.length = KICK_SECONDS
	kick.loop_mode = Animation.LOOP_NONE
	var body: Node3D = load(DIR + MODEL).instantiate()
	var skeleton: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var to_body: Transform3D = (skeleton.get_parent() as Node3D).transform * skeleton.transform
	var thigh_bone := skeleton.find_bone("RightUpLeg")
	var foot_bone := skeleton.find_bone("RightFoot")
	var thigh_path := NodePath("Root/Skeleton3D:RightUpLeg")
	var knee_path := NodePath("Root/Skeleton3D:RightLeg")
	var thigh_track := kick.find_track(thigh_path, Animation.TYPE_ROTATION_3D)
	var knee_track := kick.find_track(knee_path, Animation.TYPE_ROTATION_3D)
	var thigh: Quaternion = kick.rotation_track_interpolate(thigh_track, 0.0)
	var knee: Quaternion = kick.rotation_track_interpolate(knee_track, 0.0)
	skeleton.set_bone_pose_rotation(thigh_bone, thigh)
	var rest_z := (to_body * posed(skeleton, foot_bone)).origin.z
	var axis := Vector3.RIGHT
	skeleton.set_bone_pose_rotation(thigh_bone, thigh * Quaternion(axis, 0.8))
	if (to_body * posed(skeleton, foot_bone)).origin.z < rest_z:
		axis = -axis
	body.free()
	for track in [thigh_track, knee_track]:
		while kick.track_get_key_count(track) > 0:
			kick.track_remove_key(track, 0)
	var t := KICK_SECONDS
	kick.rotation_track_insert_key(thigh_track, 0.0, thigh)
	kick.rotation_track_insert_key(thigh_track, t * 0.35, thigh * Quaternion(axis, -0.55))
	kick.rotation_track_insert_key(thigh_track, t * 0.6, thigh * Quaternion(axis, 1.1))
	kick.rotation_track_insert_key(thigh_track, t, thigh)
	kick.rotation_track_insert_key(knee_track, 0.0, knee)
	kick.rotation_track_insert_key(knee_track, t * 0.35, knee * Quaternion(axis, -0.9))
	kick.rotation_track_insert_key(knee_track, t * 0.6, knee)
	kick.rotation_track_insert_key(knee_track, t, knee)
	return kick


## The team's kit on the model's skin: `shirt`, `shorts` and `socks` colours.
static func kit(shirt: Color, shorts: Color, socks: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = KIT_SHADER
	material.set_shader_parameter("skin", load(DIR + "kit.png"))
	material.set_shader_parameter("mask", load(DIR + "kit_mask.png"))
	material.set_shader_parameter("shirt", shirt)
	material.set_shader_parameter("shorts", shorts)
	material.set_shader_parameter("socks", socks)
	return material


## A footballer `height` tall wearing `material`, in its idle loop; null without the model.
## Meta "player": its AnimationPlayer, playing "idle", "run" and "jump".
static func footballer(height: float, material: Material) -> Node3D:
	if not available():
		return null
	var holder := Node3D.new()
	var body: Node3D = load(DIR + MODEL).instantiate()
	holder.add_child(body)
	for part: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		part.material_override = material
	var player := AnimationPlayer.new()
	body.add_child(player)
	player.root_node = NodePath("..")
	player.add_animation_library("", library())
	player.play("idle")
	body.scale = Vector3.ONE * (height / native_height(body))
	holder.set_meta("player", player)
	return holder


## Where `bone` is in the skeleton's space with its current pose, from its chain of local poses
## (a skeleton outside the scene tree does not update its global poses).
static func posed(skeleton: Skeleton3D, bone: int) -> Transform3D:
	var out := Transform3D.IDENTITY
	while bone >= 0:
		out = skeleton.get_bone_pose(bone) * out
		bone = skeleton.get_bone_parent(bone)
	return out


## The model's height in its own units, measured once from its bones' rest pose.
static func native_height(body: Node3D) -> float:
	if _height > 0.0:
		return _height
	var skeleton: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var to_body: Transform3D = (skeleton.get_parent() as Node3D).transform * skeleton.transform
	var top := -INF
	var bottom := INF
	for bone in skeleton.get_bone_count():
		var y := (to_body * skeleton.get_bone_global_rest(bone)).origin.y
		top = maxf(top, y)
		bottom = minf(bottom, y)
	_height = top - bottom
	return _height
