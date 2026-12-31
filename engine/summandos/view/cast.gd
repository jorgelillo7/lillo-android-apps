## Who plays each part in the desk world: every boss of the game as a piece of stationery, and every leader
## as the squad's own pencil in a hat of his own. The game's ids (SummandosLevel.BOSS_MODELS,
## SummandosLeaders.ALL) and what is saved with them stay as they are; only the picture changes.
class_name SummandosCast
extends RefCounted

## The model (assets/bosses) in the place of each boss.
const BOSSES := {
	"Skeleton_Minion.glb": "Eraser.glb", "Skeleton_Rogue.glb": "Scissors.glb", "Skeleton_Warrior.glb": "Sharpener.glb",
	"Skeleton_Mage.glb": "Highlighter.glb", "Skeleton_Golem.glb": "Stapler.glb", "Necromancer.glb": "Glue.glb", "Dragon.glb": "Compass.glb",
}
## The colour of each boss: its paint, its bar and its frame. One hue each, none of them the purple of the
## blots and of the gates that take away.
const COLOURS := {
	"Skeleton_Minion.glb": Color("#1F6399"), "Skeleton_Rogue.glb": Color("#E32D4E"), "Skeleton_Warrior.glb": Color("#0A5512"),
	"Skeleton_Mage.glb": Color("#FFF500"), "Skeleton_Golem.glb": Color("#331F1F"), "Necromancer.glb": Color("#E2430C"), "Dragon.glb": Color("#B3369E"),
}
## The boss in fluorescent yellow, which a blue shade would turn olive, and the shade it takes instead.
const HIGHLIGHTER := "Skeleton_Mage.glb"
const AMBER := Color(1.0, 0.8, 0.5)
## The hat (assets/soldiers/hats.glb) of each leader but the first, who shows his lead.
const HATS := {"barbarian": "band", "knight": "newspaper", "mage": "cone"}
const HATS_FILE := "res://assets/soldiers/hats.glb"
## The part of a boss one can see through.
const GLASS_PART := "glass"
## How tall a boss is drawn on a stage framed for a humanoid, a share of it.
const STAGE := 0.82
## The portraits' framing (SummandosPortraits.FRAMING): the whole figure, for its shape is its name.
const FRAMING := Vector2(0.52, 2.35)


## The model file `boss` (one of BOSSES) is drawn by.
static func boss_file(boss: String) -> String:
	return BOSSES.get(boss, "Sharpener.glb")


## The colour of the boss of `look` (SummandosLevel.boss_look); the game's own when not `desk`.
static func colour(look: Dictionary, desk := true) -> Color:
	return COLOURS.get(look.model, COLOURS["Skeleton_Warrior.glb"]) if desk else SummandosPalette.BOSS_COLOURS[look.colour]


## The boss of `look` (SummandosLevel.boss_look) playing `clip`, `height` tall, in its colour; `facing_us`
## turns it to look down -z.
static func boss(look: Dictionary, clip: String, height: float, palette: Dictionary, facing_us := false) -> Node3D:
	var model := SummandosModels.character(boss_file(look.model), clip, height, Color.WHITE, facing_us)
	if model == null:
		return null
	var colours := palette.duplicate()
	colours.squad = colour(look)
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if part.name == GLASS_PART:
			part.material_override = ShaderMaterial.new()
			part.material_override.shader = preload("res://view/glass.gdshader")
			continue
		part.material_override = SummandosSoldiers.material(colours, 1.1)
		if look.model == HIGHLIGHTER:
			part.material_override.set_shader_parameter("shade_tint", SummandosSoldiers.light(palette) * AMBER)
	if not facing_us:
		_light_front(model)
	return model


## The squad's soldier dressed as the leader called `name`, playing `clip`, `height` tall and looking down +z.
static func leader(soldier: String, name: String, clip: String, height: float, palette: Dictionary) -> Node3D:
	var model := SummandosSoldiers.character(soldier, clip, height, palette)
	# Empty-handed: what he carries hides his face from the front.
	SummandosToys.arm(model, -1)
	put_hat(model, name, palette)
	_light_front(model)
	return model


## Turns the key light, which comes from behind the run's camera, to a stage's camera, on the other side.
static func _light_front(model: Node3D) -> void:
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		(part.material_override as ShaderMaterial).set_shader_parameter("key", Vector3(-0.45, 0.75, 0.6))


## Puts the hat of the leader called `name` on `model`, a soldier of SummandosSoldiers.character.
static func put_hat(model: Node3D, name: String, palette: Dictionary) -> void:
	if not HATS.has(name):
		return
	var skeleton: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	var bone := skeleton.find_bone("head")
	var hook := BoneAttachment3D.new()
	hook.bone_name = "head"
	skeleton.add_child(hook)
	var hat := MeshInstance3D.new()
	hat.name = "hat"
	hat.mesh = SummandosDesk.meshes_of(HATS_FILE)[HATS[name]]
	hat.material_override = SummandosSoldiers.material(palette)
	# Its corners are where they would be on the soldier at rest.
	hat.transform = skeleton.get_bone_global_rest(bone).affine_inverse()
	hook.add_child(hat)


## Whoever `look` asks for (SummandosPortraits.portrait), ready to have his picture taken.
static func sitter(look: Dictionary, height: float, soldier: String, palette: Dictionary) -> Node3D:
	if not look.has("tint"):
		var figure := boss(look, "Idle_Combat", height, palette)
		# The stapler's shape is in its side.
		if figure and look.model == "Skeleton_Golem.glb":
			figure.rotation.y = 0.75
		return figure
	for name: String in SummandosLeaders.ALL:
		if SummandosLeaders.ALL[name].model == look.model:
			return leader(soldier, name, look.clip, height * 0.92, palette)
	return leader(soldier, SummandosLeaders.FIRST, look.clip, height, palette)
