## Loads Summandos' third-party models (assets/models, fetched by scripts/engine-assets.sh) and
## builds animated characters from them in a team colour. Every call returns null without the
## models, so callers fall back to the game's own figures.
class_name SummandosModels
extends RefCounted

const DIR := "res://assets/models/"
## Native height of a KayKit character, in metres, before scaling.
const NATIVE_HEIGHT := 2.4
## Models from a bought pack, and the free model shown in their place on a machine without it.
const STAND_INS := {"Skeleton_Golem.glb": "Skeleton_Warrior.glb", "Necromancer.glb": "Skeleton_Mage.glb"}
## The bought pack's rigs name their clips differently; each asked-for clip and its stand-in.
const CLIP_STAND_INS := {"Walking_B": "Walking_A", "Idle_Combat": "Idle_A"}
## Models drawn smaller on a menu stage framed for a humanoid of the same height: the dragon's
## head and spread wings reach well past its nominal height.
const STAGE_FIT := {"Dragon.glb": 0.87}
## Models whose native height is not NATIVE_HEIGHT: the Golem is drawn a third bigger than the rest.
## The dragon is drawn smaller than its nominal height: with its head and raised wings it would
## stand two thirds taller than the skeletons.
const NATIVE_HEIGHTS := {"Skeleton_Golem.glb": 3.2, "Dragon.glb": 3.5}
## How far each boss reaches while it walks and strikes, as shares of the height it is drawn at:
## (top, half its width, how far it reaches towards the squad). Measured from their clips
## (test_models checks the table); the world camera keeps the whole boss on screen with it.
const BOSS_EXTENTS := {
	"Skeleton_Minion.glb": Vector3(0.88, 0.27, 0.19), "Skeleton_Rogue.glb": Vector3(0.96, 0.28, 0.24),
	"Skeleton_Warrior.glb": Vector3(1.08, 0.32, 0.29), "Skeleton_Mage.glb": Vector3(1.1, 0.38, 0.37),
	"Skeleton_Golem.glb": Vector3(1.32, 0.6, 0.3), "Necromancer.glb": Vector3(1.0, 0.29, 0.29),
	"Dragon.glb": Vector3(1.14, 0.49, 0.52), "Sharpener.glb": Vector3(1.17, 0.43, 0.45),
	"Eraser.glb": Vector3(1.05, 0.5, 0.4), "Scissors.glb": Vector3(1.0, 0.45, 0.4), "Highlighter.glb": Vector3(1.1, 0.38, 0.4),
	"Stapler.glb": Vector3(1.12, 0.4, 0.6), "Glue.glb": Vector3(1.16, 0.55, 0.4), "Compass.glb": Vector3(1.42, 0.69, 0.4),
}
## Spare kit on the crossbowman model that the squad does not carry.
const ARCHER_SPARES: Array = SummandosLeaders.ALL.crossbow.spares
## Models whose warm tones stay as they are when repainted (the crossbowman's skin, the dragon's
## amber eyes); the skeletons' bones take the colour with the rest.
const SKINNED := ["Rogue_Hooded.glb", "Barbarian.glb", "Knight.glb", "Mage.glb", "Dragon.glb"]


## Models built by our own scripts and committed (tools/blender/boss.py), so always there.
const OWN_DIR := "res://assets/bosses/"


static func scene(file: String) -> PackedScene:
	var path := _path(file)
	return load(path) if path != "" else null


## The model to load for `file`: itself, or its free stand-in when the bought pack is missing.
static func available(file: String) -> String:
	if _path(file) == "" and STAND_INS.has(file):
		return STAND_INS[file]
	return file


static func _path(file: String) -> String:
	for dir in [DIR, OWN_DIR]:
		if present(dir + file):
			return dir + file
	return ""


## Whether the model at `path` can be loaded. ResourceLoader.exists alone says yes for a model whose
## committed .import file is there without the model (a bought one on a machine without the pack),
## and loading it then fails; so the imported copy the .import file points to must be there too.
## An exported build carries that copy, so the check holds there as well.
static func present(path: String) -> bool:
	if not ResourceLoader.exists(path):
		return false
	if not FileAccess.file_exists(path + ".import"):
		return true
	var remap := ConfigFile.new()
	if remap.load(path + ".import") != OK:
		return false
	var imported: String = remap.get_value("remap", "path", "")
	return imported != "" and FileAccess.file_exists(imported)


## How thick the cartoon outline round every character is, in pixels on a 540-wide screen.
const OUTLINE_WIDTH := 2.2
## How much lighter a character's upward-facing surfaces are painted, so hoods seen from the chase
## camera stand apart from the dark gaps between them.
const TOP_LIGHT := 0.9


## A boss's name for `look` (SummandosLevel.boss_look) from `texts`: its model's, or, when a bought
## model is drawn by its stand-in, the stand-in's with "II", so two bosses never share a name.
static func boss_name(look: Dictionary, texts: Dictionary) -> String:
	var model: String = look.get("model", "Skeleton_Warrior.glb")
	var shown := available(model)
	var name: String = texts.boss_names.get(shown, "")
	return name if shown == model else texts.boss_again % name


## The leader called `name` playing `animation`, painted like character(); the crossbowman when its
## model is not there, null without models at all.
static func leader(name: String, animation: String, height: float, colour: Color, outline: Color, glow := 0.0) -> Node3D:
	var look := leader_look(name)
	return character(look.model, animation, height, colour, false, look.spares, outline, glow)


## SummandosLeaders.ALL's entry for `name`, or the crossbowman's when its model is not there.
static func leader_look(name: String) -> Dictionary:
	var look: Dictionary = SummandosLeaders.ALL.get(name, SummandosLeaders.ALL[SummandosLeaders.FIRST])
	return look if _path(look.model) != "" else SummandosLeaders.ALL[SummandosLeaders.FIRST]


## The model's texture repainted in `colour` (LilloMaterials.team); `skin` keeps faces and hands in
## their own tone (not for skeletons, whose bones would stay bone); with an `outline` colour (alpha
## above 0), a dark rim drawn round it.
static func team(mesh: Mesh, colour: Color, outline := Color(0, 0, 0, 0), brightness := 1.0, skin := true) -> Material:
	var own: StandardMaterial3D = mesh.surface_get_material(0)
	var material := LilloMaterials.team(own.albedo_texture, colour, 0.12, skin, brightness, TOP_LIGHT)
	if outline.a > 0.0:
		LilloMaterials.outlined(material, outline, outline_width())
	return material


## OUTLINE_WIDTH scaled to the screen this runs on, so the rim looks the same on every phone.
static func outline_width() -> float:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return OUTLINE_WIDTH
	var size := Vector2(tree.root.size)
	return OUTLINE_WIDTH * clampf(minf(size.x, size.y) / 540.0, 1.0, 3.0)


## One character from `file` playing `animation` in a loop, `height` tall, painted `colour`;
## `facing_us` turns it to look down -z; `outline` draws a dark rim round it; `glow` is how much
## of its colour shines whatever the light. Null when the model is not there.
static func character(file: String, animation: String, height: float, colour: Color, facing_us := false,
		spares: Array = [], outline := Color(0, 0, 0, 0), glow := 0.0) -> Node3D:
	var packed := scene(available(file))
	if packed == null:
		return null
	var holder := Node3D.new()
	var body: Node3D = packed.instantiate()
	holder.add_child(body)
	for name in spares:
		var part := body.find_child(name, true, false)
		if part:
			part.free()
	for part in body.find_children("*", "MeshInstance3D", true, false):
		if part.mesh:
			part.material_override = team(part.mesh, colour, outline, 1.0, SKINNED.has(file))
			(part.material_override as ShaderMaterial).set_shader_parameter("glow", glow)
	var player: AnimationPlayer = body.find_children("*", "AnimationPlayer", true, false)[0]
	for clip in player.get_animation_list():
		player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	if not player.has_animation(animation):
		animation = CLIP_STAND_INS.get(animation, animation)
	if player.has_animation(animation):
		player.play(animation)
	body.scale = Vector3.ONE * (height / NATIVE_HEIGHTS.get(available(file), NATIVE_HEIGHT))
	body.rotation.y = PI if facing_us else 0.0
	holder.set_meta("player", player)
	return holder


## Where the weapons live (Kenney Blaster Kit, CC0, committed: it is free).
const WEAPON_DIR := "res://assets/weapons/"
## The model each weapon multiplier shows: pistols for ×2, a launcher (the bazooka) for ×3.
const WEAPON_MODELS := {2: "blaster-a.glb", 3: "blaster-h.glb"}
## Seconds a shown weapon takes to turn round once.
const WEAPON_TURN := 3.0


## The weapon for `multiplier`, `length` metres long, standing on y = 0 and turning slowly:
## a pair of pistols for ×2, one bazooka for ×3 or more. Null when the model is not there.
static func weapon(multiplier: float, length: float) -> Node3D:
	var file: String = WEAPON_MODELS[2 if multiplier < 3.0 else 3]
	if not ResourceLoader.exists(WEAPON_DIR + file):
		return null
	var packed: PackedScene = load(WEAPON_DIR + file)
	var holder := Node3D.new()
	var copies := 2 if multiplier < 3.0 else 1
	for i in copies:
		var body: Node3D = packed.instantiate()
		var box := bounds(body)
		var fit := length / maxf(box.size.x, box.size.z)
		body.scale = Vector3.ONE * fit
		var centre := box.get_center() * fit
		body.position = Vector3(-centre.x, -box.position.y * fit, -centre.z)
		if copies > 1:
			# Side by side and staggered along the barrel, so both show from any side.
			var along := Vector3(box.size.x, 0, 0) if box.size.x >= box.size.z else Vector3(0, 0, box.size.z)
			var across := Vector3(0, 0, box.size.z) if box.size.x >= box.size.z else Vector3(box.size.x, 0, 0)
			body.position += (across * 1.3 + along * 0.3) * fit * (i - 0.5)
		holder.add_child(body)
	holder.ready.connect(func() -> void:
		var spin := holder.create_tween().set_loops()
		spin.tween_property(holder, "rotation:y", TAU, WEAPON_TURN).as_relative())
	return holder


## The box round every mesh under `root`, in `root`'s own space.
static func bounds(root: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for part: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var to_root := Transform3D.IDENTITY
		var node: Node = part
		while node != root:
			to_root = (node as Node3D).transform * to_root
			node = node.get_parent()
		var piece := to_root * part.get_aabb()
		box = piece if first else box.merge(piece)
		first = false
	return box


## How tall to build `file` to stand on a LilloModelStage framed for `height`.
static func stage_height(file: String, height: float) -> float:
	return height * STAGE_FIT.get(file, 1.0)


## BOSS_EXTENTS for the model `file` is drawn by (its stand-in when a bought one is missing).
static func boss_extent(file: String) -> Vector3:
	return BOSS_EXTENTS.get(available(file), Vector3(1.1, 0.4, 0.4))
