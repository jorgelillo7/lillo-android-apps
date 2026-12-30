## The squad's designed soldiers (assets/soldiers, built by tools/blender/soldiers.py), drawn instead
## of the crossbowmen when the game is run with `--soldier=<name>`: their look, the loose round crowd
## they run in and the soft shadow under each.
class_name SummandosSoldiers
extends RefCounted

const DIR := "res://assets/soldiers/"
const SHADER := preload("res://view/toy.gdshader")
const SHADOW := preload("res://view/ground_shadow.gdshader")
## Each soldier's height drawn, in metres: a crest or a point rises over the same body.
const HEIGHTS := {"trooper": 0.79, "plume": 0.91, "pencil": 0.92}
## How much bigger the leader is than his soldiers.
const LEADER_SCALE := 1.5
const OUTLINE_WIDTH := 2.6
## The outline yields to the faces it touches where two parts meet (outline.gdshader's depth_push).
const OUTLINE_PUSH := 0.003
## How far apart the crowd stands, in metres: SPREAD up to a hundred, closing to TIGHT at capacity.
const SPREAD := 0.5
const TIGHT := 0.42
## How much wider than deep the crowd is, so its last soldiers stay on screen.
const OVAL := 1.3
## How much each soldier strays from his place (a share of the spacing), turns (radians) and differs
## in size.
const STRAY := 0.13
const TURN := 0.14
const SIZE := 0.05
const SHADOW_SIZE := 0.68


static func exists(name: String) -> bool:
	return HEIGHTS.has(name) and ResourceLoader.exists(DIR + name + ".glb")


static func scene(name: String) -> PackedScene:
	return load(DIR + name + ".glb")


## The crowd's material in the palette's squad colour, outlined.
static func material(palette: Dictionary) -> ShaderMaterial:
	var toy := ShaderMaterial.new()
	toy.shader = SHADER
	var glow: float = palette.squad_glow
	# A dark palette's light tints the toys only partly, or warm squad colours turn brown.
	var light := Color.WHITE.lerp(palette.sun, 0.6 - glow * 0.5)
	toy.set_shader_parameter("team", palette.squad)
	toy.set_shader_parameter("light_tint", light)
	toy.set_shader_parameter("shade_tint", light * Color(0.62, 0.5, 0.66))
	LilloMaterials.outlined(toy, palette.outline, SummandosModels.outline_width() * OUTLINE_WIDTH / SummandosModels.OUTLINE_WIDTH)
	(toy.next_pass as ShaderMaterial).set_shader_parameter("depth_push", OUTLINE_PUSH)
	return toy


## The soldier `name` playing `clip`, `height` tall, looking down +z.
static func character(name: String, clip: String, height: float, palette: Dictionary) -> Node3D:
	var holder := Node3D.new()
	var body: Node3D = scene(name).instantiate()
	holder.add_child(body)
	for part: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		part.material_override = material(palette)
	var player: AnimationPlayer = body.find_children("*", "AnimationPlayer", true, false)[0]
	for each in player.get_animation_list():
		player.get_animation(each).loop_mode = Animation.LOOP_LINEAR
	player.play(clip)
	body.scale = Vector3.ONE * height / SummandosModels.bounds(body).size.y
	holder.set_meta("player", player)
	return holder


## Soft round shadows for up to `capacity` members.
static func shadows(capacity: int) -> LilloCrowdView:
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE * SHADOW_SIZE
	var material := ShaderMaterial.new()
	material.shader = SHADOW
	return LilloCrowdView.new(quad, material, capacity)


## Where `count` soldiers stand behind their leader (at the origin, looking down +z), in a loose
## oval crowd no wider than `width`, which only grows backwards once it fills it: `points`, and each one's
## `scales` and `yaws`. A soldier's place in the round is his own, so the crowd grows at its edge.
static func crowd(count: int, width: float) -> Dictionary:
	var spacing := lerpf(SPREAD, TIGHT, smoothstep(100.0, 600.0, count))
	# Sunflower seeds spaced like this fill a disc as densely as a hexagonal grid of `spacing`.
	var step := spacing * 0.525
	var radius := step * sqrt(float(count))
	var squeeze := minf(sqrt(OVAL), width * 0.5 / maxf(0.01, radius))
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var points := PackedVector3Array()
	var scales := PackedFloat32Array()
	var yaws := PackedFloat32Array()
	for i in count:
		var r := step * sqrt(i + 0.5)
		var angle := i * PI * (3.0 - sqrt(5.0))
		var stray := Vector3(random.randf_range(-1, 1), 0, random.randf_range(-1, 1)) * STRAY * spacing
		points.append(Vector3(r * cos(angle) * squeeze, 0, r * sin(angle) / squeeze - radius / squeeze - 0.55) + stray)
		scales.append(1.0 + random.randf_range(-SIZE, SIZE))
		yaws.append(PI + random.randf_range(-TURN, TURN))
	return {"points": points, "scales": scales, "yaws": yaws, "half_width": radius * squeeze}
