## Builds the bosses from their models (assets/bosses, tools/blender/), and what every model here shares: its
## size and the width of its outline.
class_name SummandosModels
extends RefCounted

const DIR := "res://assets/bosses/"
## How tall every boss is modelled, in metres.
const NATIVE_HEIGHT := 2.4
## How far each boss reaches while it walks and strikes, as shares of the height it is drawn at:
## (top, half its width, how far it reaches towards the squad). Measured from their clips
## (test_boss_camera checks the table); the world's camera keeps the whole boss on screen with it.
const BOSS_EXTENTS := {
	"Eraser.glb": Vector3(1.05, 0.5, 0.4), "Scissors.glb": Vector3(1.0, 0.45, 0.4),
	"Sharpener.glb": Vector3(1.17, 0.43, 0.45), "Highlighter.glb": Vector3(1.1, 0.38, 0.4),
	"Stapler.glb": Vector3(1.12, 0.4, 0.6), "Glue.glb": Vector3(1.16, 0.55, 0.4),
	"Compass.glb": Vector3(1.42, 0.69, 0.4),
}
## Seconds a weapon on show takes to turn round once.
const WEAPON_TURN := 3.0


## How much thicker than on a 540-wide screen an outline is drawn, so it looks the same on every phone.
static func outline_scale() -> float:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return 1.0
	var size := Vector2(tree.root.size)
	return clampf(minf(size.x, size.y) / 540.0, 1.0, 3.0)


## The boss in `file` playing `animation` in a loop, `height` tall, unpainted; `facing_us` turns it to look
## down -z.
static func character(file: String, animation: String, height: float, facing_us := false) -> Node3D:
	var holder := Node3D.new()
	var body: Node3D = (load(DIR + file) as PackedScene).instantiate()
	holder.add_child(body)
	var player: AnimationPlayer = body.find_children("*", "AnimationPlayer", true, false)[0]
	for clip in player.get_animation_list():
		player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	player.play(animation)
	body.scale = Vector3.ONE * (height / NATIVE_HEIGHT)
	body.rotation.y = PI if facing_us else 0.0
	holder.set_meta("player", player)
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
