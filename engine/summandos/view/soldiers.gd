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
## How far apart the crowd stands, in metres, and the most it covers across.
const SPREAD := 0.53
const WIDEST := 9.3
## A bigger squad always covers more ground, with everyone drawn: each soldier is drawn at his full size
## in a crowd of HUDDLE[0] and shrinks, with the space he takes, towards the last of SIZES at HUDDLE's last.
const HUDDLE := [60, 200, 600]
const SIZES := [1.0, 0.76, 0.62]
## The smallest a soldier is drawn, a share of his size: past it fewer are drawn. Only a big squad on a
## short sideways screen gets there.
const SMALLEST := 0.42
## The camera sideways (height, behind, ahead), further back than the game's own, whose squad runs
## below the screen's edge.
const RIG_SIDEWAYS := Vector3(8.5, 11.0, 11.0)
## How much higher, further behind and further ahead the camera looks for a crowd of WHOLE, from none at
## HUDDLE's first: higher, and looking nearer, it shows more of the ground the crowd covers.
const STAND_OFF := Vector3(0.62, 0.34, 0.0)
const WHOLE := 600
## How far behind the leader the first soldier runs.
const BEHIND := 0.55
## How much each soldier strays from his place (a share of the spacing), turns (radians) and differs
## in size.
const STRAY := 0.12
## The same in a crowd of WHOLE, where a neat pattern would show.
const STRAY_WHOLE := 0.24
const TURN := 0.16
const SIZE := 0.06
const SHADOW_SIZE := 0.68
## How much of the squad's colour the bare wood takes in a crowd of WHOLE, where each soldier is a few
## pixels and the wood would wash the squad's colour out.
const STAIN := 0.42


static func exists(name: String) -> bool:
	return HEIGHTS.has(name) and ResourceLoader.exists(DIR + name + ".glb")


static func scene(name: String) -> PackedScene:
	return load(DIR + name + ".glb")


## The crowd's material in the palette's squad colour, outlined, the outline `rim` times as thick.
static func material(palette: Dictionary, rim := 1.0) -> ShaderMaterial:
	var toy := ShaderMaterial.new()
	toy.shader = SHADER
	var tint := light(palette)
	# White paint in the shade turns blue, not brown.
	var pale: bool = Color(palette.squad).get_luminance() > SummandosPalette.PALE_SQUAD
	toy.set_shader_parameter("team", palette.squad)
	toy.set_shader_parameter("light_tint", tint)
	toy.set_shader_parameter("shade_tint", tint * (Color(0.58, 0.64, 0.86) if pale else Color(0.62, 0.5, 0.66)))
	toy.set_shader_parameter("wood", SummandosPalette.PENCIL_WOOD)
	toy.set_shader_parameter("trim", trim(palette))
	LilloMaterials.outlined(toy, palette.outline, SummandosModels.outline_width() * OUTLINE_WIDTH / SummandosModels.OUTLINE_WIDTH * rim)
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


## The bare wood of a crowd of `count` (STAIN).
static func wood(palette: Dictionary, count: int) -> Color:
	return SummandosPalette.PENCIL_WOOD.lerp(palette.squad, STAIN * smoothstep(HUDDLE[0], WHOLE * 0.85, count))


## Soft round shadows for up to `capacity` members.
static func shadows(capacity: int) -> LilloCrowdView:
	var quad := PlaneMesh.new()
	quad.size = Vector2.ONE * SHADOW_SIZE
	var material := ShaderMaterial.new()
	material.shader = SHADOW
	return LilloCrowdView.new(quad, material, capacity)


## The colour of a pencil's lead and of the band where its paint ends, beside `palette`'s squad.
static func trim(palette: Dictionary) -> Color:
	var shine: float = Color(palette.squad).get_luminance()
	if shine > SummandosPalette.PALE_SQUAD:
		return SummandosPalette.PENCIL_SLATE
	return palette.squad_dark if shine > SummandosPalette.BRIGHT_SQUAD else Color(palette.squad).darkened(0.12)


## How the palette's light tints the toys: only partly when it is dark, or warm colours turn brown.
static func light(palette: Dictionary) -> Color:
	return Color.WHITE.lerp(palette.sun, 0.6 - float(palette.squad_glow) * 0.5)


## How many times the camera's usual height, distance and look-ahead it takes for `count` soldiers.
static func stand_off(count: int) -> Vector3:
	return Vector3.ONE + STAND_OFF * smoothstep(HUDDLE[0], WHOLE * 0.85, count)


## How big each of `count` soldiers is drawn, a share of his full size.
static func size_in(count: int) -> float:
	if count <= HUDDLE[1]:
		return lerpf(SIZES[0], SIZES[1], clampf(float(count - HUDDLE[0]) / (HUDDLE[1] - HUDDLE[0]), 0.0, 1.0))
	return lerpf(SIZES[1], SIZES[2], minf(1.0, float(count - HUDDLE[1]) / (HUDDLE[2] - HUDDLE[1])))


## Where `count` soldiers stand behind their leader (at the origin, looking down +z), in a loose crowd
## no deeper than `depth`, inside the ground in view: `half_view` wide each way beside the leader and
## `narrowing` less for each metre behind him, never over WIDEST across. A small crowd is an oval; a big
## one squares up until it fills the deck. Returns `points`, each one's `scales` and `yaws`, and `front`, the
## numbers of those with nobody before them.
static func crowd(count: int, depth: float, half_view: float, narrowing: float) -> Dictionary:
	var shown := count
	var size := size_in(count)
	var square := smoothstep(HUDDLE[1] * 0.75, WHOLE * 0.8, count)
	var corners := lerpf(2.0, 5.0, square)
	# Room for each on a hexagonal grid, over the share of its box such a shape fills.
	var needed := shown * 0.866 * pow(SPREAD * size, 2.0) / lerpf(PI, 3.75, square)
	var deep := minf(depth * 0.5, sqrt(needed / 1.25))
	var wide := 0.0
	for i in 4:
		# The widest shape this deep that keeps to the narrowing view: an oval, and a box.
		var middle := half_view - narrowing * (BEHIND + deep)
		var oval := sqrt(maxf(0.0, middle * middle - pow(narrowing * deep, 2.0)))
		wide = clampf(lerpf(oval, middle - narrowing * deep * 0.8, square), 0.5, WIDEST * 0.5)
		wide = minf(wide, needed / maxf(0.01, deep))
		deep = minf(depth * 0.5, needed / maxf(0.01, wide))
	var closer := size * minf(1.0, sqrt(wide * deep / maxf(0.01, needed)))
	if shown > 0 and closer < SMALLEST:
		shown = maxi(1, int(shown * pow(closer / SMALLEST, 2.0)))
		closer = SMALLEST
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var points := PackedVector3Array()
	var scales := PackedFloat32Array()
	var yaws := PackedFloat32Array()
	for i in shown:
		var angle := i * PI * (3.0 - sqrt(5.0))
		var way := Vector2(cos(angle), sin(angle))
		var r := sqrt((i + 0.5) / shown) / pow(pow(absf(way.x), corners) + pow(absf(way.y), corners), 1.0 / corners)
		var stray := Vector3(random.randf_range(-1, 1), 0, random.randf_range(-1, 1)) * lerpf(STRAY, STRAY_WHOLE, square) * SPREAD * closer
		points.append(Vector3(r * way.x * wide, 0, r * way.y * deep - deep - BEHIND) + stray)
		scales.append(closer * (1.0 + random.randf_range(-SIZE, SIZE)))
		yaws.append(PI + random.randf_range(-TURN, TURN))
	var foremost := {}
	for i in shown:
		var lane := roundi(points[i].x / (SPREAD * closer))
		if not foremost.has(lane) or points[foremost[lane]].z < points[i].z:
			foremost[lane] = i
	return {"points": points, "scales": scales, "yaws": yaws, "front": foremost.values()}
