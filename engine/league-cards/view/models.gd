extends RefCounted
## The footballers: Kenney's Animated Characters body (CC0) with the football pack made by
## tools/blender/football_pack.py (Kenney's idle, run and jump, clips retargeted from Quaternius'
## Universal Animation Library, CC0, and clips keyed in the script), all in assets/players/
## football.glb, dressed in a kit drawn by tools/generate_kit.py and coloured per team by
## kit.gdshader. Null without the model, so the arena falls back to LilloFigure.

const DIR := "res://assets/players/"
const MODEL := "football.glb"
## The clips that loop; every other one plays once (fall and dive hold their last frame).
const LOOPS := ["idle", "run", "celebrate", "cry", "cheer"]
const KIT_SHADER := preload("res://view/kit.gdshader")
## How long a kick takes, and when in it the foot meets the ball.
const KICK_SECONDS := 0.7
const KICK_CONTACT := 0.27

static var _height := 0.0
static var _looped := false


static func available() -> bool:
	return ResourceLoader.exists(DIR + MODEL)


## The team's kit on the model's skin: `shirt`, `shorts` and `socks` colours.
static func kit(shirt: Color, shorts: Color, socks: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = KIT_SHADER
	material.set_shader_parameter("skin", load(DIR + "kit.png"))
	material.set_shader_parameter("mask", load(DIR + "kit_mask.png"))
	material.set_shader_parameter("look", load(DIR + "look_mask.png"))
	material.set_shader_parameter("shirt", shirt)
	material.set_shader_parameter("shorts", shorts)
	material.set_shader_parameter("socks", socks)
	return material


## A footballer `height` tall wearing `material` (null keeps the model's own), in its idle loop;
## null without the model. Meta "player": its AnimationPlayer, with every clip of the pack.
static func footballer(height: float, material: Material) -> Node3D:
	if not available():
		return null
	var holder := Node3D.new()
	var body: Node3D = load(DIR + MODEL).instantiate()
	holder.add_child(body)
	if material:
		for part: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			part.material_override = material
	var player: AnimationPlayer = body.find_children("*", "AnimationPlayer", true, false)[0]
	_set_loops(player)
	player.play("idle")
	body.scale = Vector3.ONE * (height / native_height(body))
	holder.set_meta("player", player)
	return holder


## The same kit for a crowd: each member its own skin tone, hair colour and height, and long hair
## on some (bake the body after add_long_hair).
static func crowd_kit(shirt: Color, shorts: Color, socks: Color) -> ShaderMaterial:
	var material := kit(shirt, shorts, socks)
	material.set_shader_parameter("vary", true)
	return material


## Long hair on `holder`'s head (a footballer()): a fall at the back and a lock down each side of
## the head to the shoulders, following the head. Its UVs sit past u = 1.5, which kit.gdshader reads
## as hair: drawn in the member's hair colour on a crowd, folded away everywhere else.
static func add_long_hair(holder: Node3D) -> void:
	var skeleton: Skeleton3D = holder.find_children("*", "Skeleton3D", true, false)[0]
	var head := skeleton.find_bone("Head")
	var attach := BoneAttachment3D.new()
	attach.bone_name = "Head"
	skeleton.add_child(attach)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Boxes in the skeleton's rest space (the head spans x ±0.44, y 2.70-3.77, z -0.53-0.51).
	# Inside the head's outline from the front, so it shows as hair falling below it, not a frame.
	for part in [[Vector3(0.84, 1.05, 0.14), Vector3(0, 2.98, -0.55)],
			[Vector3(0.09, 0.95, 0.72), Vector3(0.46, 2.98, -0.18)],
			[Vector3(0.09, 0.95, 0.72), Vector3(-0.46, 2.98, -0.18)]]:
		var box := BoxMesh.new()
		box.size = part[0]
		var arrays := box.get_mesh_arrays()
		var uv := PackedVector2Array()
		uv.resize((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
		uv.fill(Vector2(1.53, 0.03))
		arrays[Mesh.ARRAY_TEX_UV] = uv
		var piece := ArrayMesh.new()
		piece.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		tool.append_from(piece, 0, skeleton.get_bone_global_rest(head).affine_inverse() * Transform3D(Basis(), part[1]))
	var hair := MeshInstance3D.new()
	hair.name = "LongHair"
	hair.mesh = tool.commit()
	attach.add_child(hair)


## Godot imports every clip of the pack as playing once: the loops are set here, once (the clips
## are shared by every instance of the model).
static func _set_loops(player: AnimationPlayer) -> void:
	if _looped:
		return
	for name in player.get_animation_list():
		player.get_animation(name).loop_mode = Animation.LOOP_LINEAR if LOOPS.has(name) else Animation.LOOP_NONE
	_looped = true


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
