extends RefCounted
## The footballers: Kenney's Animated Characters (CC0, assets/players, committed whole), one model
## with idle, run and jump clips, dressed in a kit drawn by tools/generate_kit.py and coloured per
## team by kit.gdshader. Null without the model, so the arena falls back to LilloFigure.

const DIR := "res://assets/players/"
const MODEL := "characterMedium.fbx"
## The clip in each animation file, as Godot names it, and the name the game plays it by.
const CLIPS := {"idle": "Root|Idle", "run": "Root|Run", "jump": "Root|Jump"}
const KIT_SHADER := preload("res://view/kit.gdshader")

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
	return _library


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
