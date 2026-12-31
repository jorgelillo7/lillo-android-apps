## The squad's designed soldiers (assets/soldiers, built by tools/blender/soldiers.py), drawn instead
## of the crossbowmen when the game is run with `--soldier=<name>`: their look, the loose round crowd
## they run in and the soft shadow under each.
class_name SummandosSoldiers
extends RefCounted

const DIR := "res://assets/soldiers/"
const SHADER := preload("res://view/toy.gdshader")
const SHADOW := preload("res://view/ground_shadow.gdshader")
## Each soldier's height drawn, in metres: a crest or a point rises over the same body.
const HEIGHTS := {"trooper": 0.79, "plume": 0.91, "pencil": 1.03}
## How much bigger the leader is than his soldiers.
const LEADER_SCALE := 1.5
## The part of a soldier that is the whole of him in few triangles, for the ranks of a big crowd.
const FAR_PART := "far"
const OUTLINE_WIDTH := 2.6
## The outline yields to the faces it touches where two parts meet (outline.gdshader's depth_push).
const OUTLINE_PUSH := 0.003
## How far apart the crowd stands, in metres, and the most it covers across.
const SPREAD := 0.57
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
## How much higher and further behind the camera looks for a crowd of WHOLE, from none at HUDDLE's first: higher,
## and looking nearer, it shows more of the ground the crowd covers. Past FAR's first it moves away along its
## own line instead: [soldiers, times as far, degrees steeper].
const STAND_OFF := Vector3(0.62, 0.34, 0.0)
const WHOLE := 600
const FAR := [[300, 1.0, 0.0], [600, 1.1, 3.0], [1200, 1.27, 7.5], [1600, 1.42, 10.0]]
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
const STAIN := 0.12
## In a crowd of MANY's first everyone carries his weapon, and past its last only the front row does.
const MANY := [120, 180]
## Between these numbers a crowd loses the bands round its pencils' feet and gets its outline FINE_OUTLINE as thick.
const PLAIN := [260, 380]
const FINE_OUTLINE := 0.6


static func exists(name: String) -> bool:
	return HEIGHTS.has(name) and ResourceLoader.exists(DIR + name + ".glb")


static func has_far_part(name: String) -> bool:
	var body := scene(name).instantiate()
	var has := body.find_child(FAR_PART, true, false) != null
	body.free()
	return has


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
		part.visible = part.name != FAR_PART
	var player: AnimationPlayer = body.find_children("*", "AnimationPlayer", true, false)[0]
	for each in player.get_animation_list():
		player.get_animation(each).loop_mode = Animation.LOOP_LINEAR
	player.play(clip)
	body.scale = Vector3.ONE * height / SummandosModels.bounds(body).size.y
	holder.set_meta("player", player)
	return holder


## The bare wood of a crowd of `count` (STAIN).
static func wood(palette: Dictionary, count: float) -> Color:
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
	return palette.squad_dark if shine > SummandosPalette.BRIGHT_SQUAD else Color(palette.squad).darkened(0.25)


## How the palette's light tints the toys: only partly when it is dark, or warm colours turn brown.
static func light(palette: Dictionary) -> Color:
	return Color.WHITE.lerp(palette.sun, 0.6 - float(palette.squad_glow) * 0.5)


## How plainly a crowd of `count` is painted, 0 to 1 (PLAIN).
static func plainness(count: float) -> float:
	return smoothstep(PLAIN[0], PLAIN[1], count)


## The numbers of those in `crowd` who carry a weapon, at most `most`: the front row, and fewer of the others
## the more they are (MANY).
static func armed(crowd: Dictionary, most: int) -> Dictionary:
	var result := {}
	for who: int in crowd.front:
		result[who] = true
	var count: int = crowd.points.size()
	var share := 1.0 - clampf(float(count - MANY[0]) / (MANY[1] - MANY[0]), 0.0, 1.0)
	for i in count if share > 0.0 else 0:
		if result.size() < most and fposmod(i * 0.618034, 1.0) < share:
			result[i] = true
	return result


## How many times the height, distance and look-ahead of `rig`, the camera's usual ones, it takes for `count`
## soldiers.
static func stand_off(count: int, rig := SummandosWorld.RIG_UPRIGHT) -> Vector3:
	var near := Vector3.ONE + STAND_OFF * smoothstep(HUDDLE[0], WHOLE * 0.85, mini(count, FAR[0][0]))
	if count <= FAR[0][0]:
		return near
	var away := 1.0
	var steeper := 0.0
	for i in FAR.size() - 1:
		var share := clampf(float(count - FAR[i][0]) / (FAR[i + 1][0] - FAR[i][0]), 0.0, 1.0)
		away += share * (FAR[i + 1][1] - FAR[i][1])
		steeper += share * (FAR[i + 1][2] - FAR[i][2])
	# Along its line from the point it looks at, which stays where it is.
	var sight := Vector2(near.y * rig.y + rig.z, near.x * rig.x)
	var far := Vector2.from_angle(sight.angle() + deg_to_rad(steeper)) * sight.length() * away
	return Vector3(far.y / rig.x, (far.x - rig.z) / rig.y, 1.0)


## How many times its usual distance from the point it looks at a camera `stand` (stand_off) of `rig` is.
static func reach(stand: Vector3, rig := SummandosWorld.RIG_UPRIGHT) -> float:
	return Vector2(stand.y * rig.y + stand.z * rig.z, stand.x * rig.x).length() / Vector2(rig.y + rig.z, rig.x).length()


## How big each of `count` soldiers is drawn, a share of his full size.
static func size_in(count: int) -> float:
	if count <= HUDDLE[1]:
		return lerpf(SIZES[0], SIZES[1], clampf(float(count - HUDDLE[0]) / (HUDDLE[1] - HUDDLE[0]), 0.0, 1.0))
	return lerpf(SIZES[1], SIZES[2], minf(1.0, float(count - HUDDLE[1]) / (HUDDLE[2] - HUDDLE[1])))


## Where `count` soldiers stand behind their leader (at the origin, looking down +z), in a loose crowd
## no deeper than `depth`, inside the ground in view: `half_view` wide each way beside the leader and
## `narrowing` less for each metre behind him, never over WIDEST across. A small crowd is an oval; a big
## one squares up until it fills the deck. Returns `points`, each one's `scales` and `yaws`, `front`, the
## numbers of those with nobody before them, and `rim`, {metre of depth: the least and greatest x there}.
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
	_scatter(shown)
	var points := PackedVector3Array()
	var scales := PackedFloat32Array()
	var yaws := PackedFloat32Array()
	points.resize(shown)
	scales.resize(shown)
	yaws.resize(shown)
	var loose := lerpf(STRAY, STRAY_WHOLE, square) * SPREAD * closer
	var inner := 1.0 / maxf(1.0, shown)
	# The outermost each way in each metre of depth, which are all the edge of the deck can touch.
	var rim := {}
	var foremost := {}
	for i in shown:
		var way := _ways[i]
		var r := sqrt((i + 0.5) * inner) / pow(pow(absf(way.x), corners) + pow(absf(way.y), corners), 1.0 / corners)
		var stray := _strays[i]
		var point := Vector3(r * way.x * wide + stray.x * loose, 0, r * way.y * deep - deep - BEHIND + stray.y * loose)
		points[i] = point
		scales[i] = closer * (1.0 + stray.z * SIZE)
		yaws[i] = PI + stray.w * TURN
		var row := roundi(point.z)
		var span: Vector2 = rim.get(row, Vector2(INF, -INF))
		rim[row] = Vector2(minf(span.x, point.x), maxf(span.y, point.x))
		var lane := roundi(point.x / (SPREAD * closer))
		if not foremost.has(lane) or points[foremost[lane]].z < point.z:
			foremost[lane] = i
	return {"points": points, "scales": scales, "yaws": yaws, "front": foremost.values(), "rim": rim}


static var _ways := PackedVector2Array()
static var _strays := PackedVector4Array()
static var _random: RandomNumberGenerator


## Works out once, for the first `count` soldiers, which way from the middle each stands and what is his own:
## how far he strays (x, y), his size (z) and his turn (w), each from -1 to 1.
static func _scatter(count: int) -> void:
	if _random == null:
		_random = RandomNumberGenerator.new()
		_random.seed = 7
	for i in range(_ways.size(), count):
		_ways.append(Vector2.from_angle(i * PI * (3.0 - sqrt(5.0))))
		_strays.append(Vector4(_random.randf_range(-1, 1), _random.randf_range(-1, 1), _random.randf_range(-1, 1), _random.randf_range(-1, 1)))
