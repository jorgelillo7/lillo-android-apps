## The squad's designed soldiers (assets/soldiers, built by tools/blender/soldiers.py), drawn instead
## of the crossbowmen when the game is run with `--soldier=<name>`: their look, the loose round crowd
## they run in and the soft shadow under each.
class_name SummandosSoldiers
extends RefCounted

const DIR := "res://assets/soldiers/"
const SHADER := preload("res://view/toy.gdshader")
const SHADOW := preload("res://view/ground_shadow.gdshader")
## Each soldier's height drawn, in metres: a crest or a point rises over the same body.
const HEIGHTS := {"trooper": 0.79, "plume": 0.91, "pencil": 0.78}
## How much bigger the leader is than his soldiers.
const LEADER_SCALE := 1.5
const OUTLINE_WIDTH := 2.6
## The outline yields to the faces it touches where two parts meet (outline.gdshader's depth_push).
const OUTLINE_PUSH := 0.003
## How far apart the crowd stands, in metres, and the most it covers across. A crowd too big for the
## ground in view at that spacing stands closer, each soldier smaller by the same share.
const SPREAD := 0.53
const WIDEST := 9.0
## Every soldier is drawn up to DRAWN_ALL; of those beyond only this share, since no more fit in view
## without turning into a texture. The number over the squad always tells the true count.
const DRAWN_ALL := 200
const DRAWN_BEYOND := 0.17
## The smallest a soldier is drawn to fit the ground in view, a share of his size: past it fewer are
## drawn. Only a big squad on a short sideways screen gets there.
const SMALLEST := 0.6
## The camera sideways (height, behind, ahead), further back than the game's own, whose squad runs
## below the screen's edge.
const RIG_SIDEWAYS := Vector3(8.5, 11.0, 11.0)
## How much further the camera stands behind a crowd of FULL_VIEW or more, from none at DRAWN_ALL / 2.
const STAND_OFF := 0.2
const FULL_VIEW := 400
## How far behind the leader the first soldier runs.
const BEHIND := 0.55
## How much each soldier strays from his place (a share of the spacing), turns (radians) and differs
## in size.
const STRAY := 0.12
const TURN := 0.16
const SIZE := 0.06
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
	toy.set_shader_parameter("wood", wood(palette.squad))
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


## The bare wood that shows beside `squad`'s colour.
static func wood(squad: Color) -> Color:
	return SummandosPalette.PENCIL_CEDAR if squad.get_luminance() > SummandosPalette.PALE_SQUAD else SummandosPalette.PENCIL_WOOD


## How many of `count` soldiers are drawn.
static func drawn(count: int) -> int:
	return mini(count, DRAWN_ALL) + int(maxi(0, count - DRAWN_ALL) * DRAWN_BEYOND)


## How many times further than usual the camera stands for `count` soldiers.
static func stand_off(count: int) -> float:
	return 1.0 + STAND_OFF * smoothstep(DRAWN_ALL * 0.5, FULL_VIEW, count)


## Where `count` soldiers stand behind their leader (at the origin, looking down +z), in a loose
## oval crowd no deeper than `depth`, inside the ground in view: `half_view` wide each way beside
## the leader and `narrowing` less for each metre behind him, never over WIDEST across. Returns
## `points`, and each one's `scales` and `yaws`.
static func crowd(count: int, depth: float, half_view: float, narrowing: float) -> Dictionary:
	var shown := drawn(count)
	# An oval with room for each on a hexagonal grid SPREAD apart, squeezed to fit the ground in view.
	var needed := shown * 0.866 * SPREAD * SPREAD / PI
	var deep := minf(depth * 0.5, sqrt(needed / 1.25))
	var wide := 0.0
	for i in 4:
		# The widest oval this deep whose every point keeps to the narrowing view.
		var middle := half_view - narrowing * (BEHIND + deep)
		wide = clampf(sqrt(maxf(0.0, middle * middle - pow(narrowing * deep, 2.0))), 0.5, WIDEST * 0.5)
		wide = minf(wide, needed / maxf(0.01, deep))
		deep = minf(depth * 0.5, needed / maxf(0.01, wide))
	var closer := minf(1.0, sqrt(wide * deep / maxf(0.01, needed)))
	if shown > 0 and closer < SMALLEST:
		shown = maxi(1, int(shown * pow(closer / SMALLEST, 2.0)))
		closer = SMALLEST
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var points := PackedVector3Array()
	var scales := PackedFloat32Array()
	var yaws := PackedFloat32Array()
	for i in shown:
		var r := sqrt((i + 0.5) / shown)
		var angle := i * PI * (3.0 - sqrt(5.0))
		var stray := Vector3(random.randf_range(-1, 1), 0, random.randf_range(-1, 1)) * STRAY * SPREAD * closer
		points.append(Vector3(r * cos(angle) * wide, 0, r * sin(angle) * deep - deep - BEHIND) + stray)
		scales.append(closer * (1.0 + random.randf_range(-SIZE, SIZE)))
		yaws.append(PI + random.randf_range(-TURN, TURN))
	return {"points": points, "scales": scales, "yaws": yaws}
