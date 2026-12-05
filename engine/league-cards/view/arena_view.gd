extends SubViewportContainer
## The arena seen from above, a stadium at night: the pitch with goals and LED boards, tiered stands
## full of fans, four floodlights, the royal box with the crying cup and the reporter, and both
## squads in rows by type. Replays an asalto's event log.

const C := preload("res://game/catalog.gd")
const Palette := preload("res://game/palette.gd")
const Models := preload("res://view/models.gd")
const UI := preload("res://view/ui.gd")
const UI_FONT := preload("res://addons/lillo_core/fonts/LuckiestGuy-Regular.ttf")
## The footballers are chibi (a big head): drawn a little taller than the figures to read as big.
const FOOTBALLER_SCALE := 1.6
const FAN_HEIGHT := 1.05
## How far out the wingers stand, near the touchlines (at ±7).
const WING_X := 5.4
## Hits this hard or harder show their number (smaller ones would bury the pitch in numbers).
const BIG_HIT := 6.0
const GRASS := "res://assets/art/grass_detail.png"
## The stadium props and the sizes they were built to (tools/blender/stadium_pack.py).
const STADIUM := "res://assets/stadium/"
const STAND_LENGTH := 10.0
const STAND_WALL := 0.25
const STEP_DEPTH := 1.15
const STEP_RISE := 0.75
const FIRST_TREAD := 0.5
const TREADS := 4
## Where on a tread the fans stand, from its front edge: in front of the seats, and on them.
const FAN_ROWS := [0.3, 0.72]
const ROYAL_HALF := 4.5
const ROYAL_FLOOR := 1.6
const ROYAL_PLINTH_TOP := 1.98
const ROYAL_PLINTH_DEPTH := 0.55
## The stands' front walls round the pitch: the sides at x = ±SIDE_FRONT, the ends at z = ±END_FRONT.
const SIDE_FRONT := 8.6
const END_FRONT := 13.4
## The props are full size; the game's pitch is a small one.
const GOAL_SCALE := 0.55
## The cartoon outline round every footballer, in screen pixels.
const OUTLINE := 3.0
## The replay's pace: a tick's length, the most between two kicks in it, a lobbed ball's flight.
const TICK_SECONDS := 0.45
const KICK_GAP := 0.09
const BALL_SECONDS := 0.28
const UI_SHORT := {C.DEF: "DEF", C.FWD: "DEL", C.WNG: "EXT", C.GK: "POR"}

signal momentum(share_you: float, share_rival: float)
signal callout(text: String)
## An effect to play ("kick"), at `pitch`; main.gd ignores names it has no sound for.
signal sound(name: String, pitch: float)

var world: Node3D
var squad_root: Node3D
## nodes[view side][squad index]; view side 0 is the player's (near the camera).
var nodes := [[], []]
var shares := [[], []]
var speed := 1.0
## The body colours of [the player's side, the rival's], from Palette.kits().
var kits := [Palette.KITS["guest"]["home"], Palette.KITS["guest"]["away"]]
var kit_materials := {}
## The asalto being replayed, which main.gd may swap for a replayed one (the player's rally), and
## the turn on screen.
var live := {}
var tick_now := 0
var camera: Camera3D
## The fans: one animated crowd per half of the ground, the player's half nearest the camera, in
## its team's kit; their places and the turn that faces each one to the pitch.
var fans: Array[LilloAnimatedCrowd] = []
var fan_points := [PackedVector3Array(), PackedVector3Array()]
var fan_yaws := [PackedFloat32Array(), PackedFloat32Array()]
var ball_material: StandardMaterial3D
var skipping := false


func _ready() -> void:
	stretch = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var port := SubViewport.new()
	port.msaa_3d = Viewport.MSAA_4X
	add_child(port)
	world = Node3D.new()
	port.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Palette.NIGHT
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.4
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment.glow_enabled = true
	env.environment.glow_intensity = 0.6
	env.environment.glow_hdr_threshold = 1.2
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-62, 28, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.shadow_opacity = 0.55
	sun.directional_shadow_max_distance = 60.0
	world.add_child(sun)
	camera = Camera3D.new()
	# Close in on the two squads, ad style: the units big, the stands framing them.
	camera.position = Vector3(0, 19.5, 9.0)
	world.add_child(camera)
	camera.look_at(Vector3(0, 0, 0.6))
	resized.connect(_frame)
	_frame()
	ball_material = _flat(Color.WHITE)
	if ResourceLoader.exists("res://assets/players/ball.png"):
		ball_material.albedo_texture = load("res://assets/players/ball.png")
	_pitch()
	_stands()
	_royal_box()
	squad_root = Node3D.new()
	world.add_child(squad_root)


## Upright the pitch's width fills the screen; sideways its length does, so both squads stay in.
func _frame() -> void:
	var wide := size.x > size.y
	camera.keep_aspect = Camera3D.KEEP_HEIGHT if wide else Camera3D.KEEP_WIDTH
	camera.fov = 58.0 if wide else 42.0


func _flat(colour: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	return mat


func _mesh(mesh: Mesh, at: Vector3, colour: Color, parent: Node3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.material_override = _flat(colour)
	parent.add_child(node)
	return node


func _box(size: Vector3, at: Vector3, colour: Color, parent: Node3D = null) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _mesh(mesh, at, colour, parent if parent else world)


func _disc(radius: float, at: Vector3, colour: Color, parent: Node3D, height := 0.06) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	return _mesh(mesh, at, colour, parent)


func _pitch() -> void:
	_grass(_box(Vector3(18, 0.2, 28), Vector3(0, -0.12, 0), Palette.PITCH.darkened(0.25)))
	_grass(_box(Vector3(15, 0.2, 24), Vector3(0, -0.1, 0), Palette.PITCH))
	for i in 6:
		_grass(_box(Vector3(15, 0.21, 2), Vector3(0, -0.095, -11 + i * 4 + 1), Palette.PITCH_LIGHT))
	_box(Vector3(14, 0.22, 0.12), Vector3(0, -0.09, 0), Color.WHITE)
	_disc(0.16, Vector3(0, 0.0, 0), Color.WHITE, world, 0.02)
	for side in [-1.0, 1.0]:
		_box(Vector3(14, 0.22, 0.12), Vector3(0, -0.09, side * 11.5), Color.WHITE)
		_box(Vector3(0.12, 0.22, 23), Vector3(side * 7, -0.09, 0), Color.WHITE)
		_box(Vector3(6, 0.22, 0.12), Vector3(0, -0.09, side * 8.5), Color.WHITE)
		_box(Vector3(0.12, 0.22, 3), Vector3(-3, -0.09, side * 10), Color.WHITE)
		_box(Vector3(0.12, 0.22, 3), Vector3(3, -0.09, side * 10), Color.WHITE)
		# Where the penalty view sets the ball down (PenaltyView.SPOT_Z).
		_disc(0.1, Vector3(0, 0.0, side * 9.0), Color.WHITE, world, 0.02)
		var arc := TorusMesh.new()
		arc.inner_radius = 1.25
		arc.outer_radius = 1.37
		var d := _mesh(arc, Vector3(0, -0.02, side * 8.5), Color.WHITE, world)
		d.scale = Vector3(1, 0.05, 0.45)
		_goal(side)
		for x in [-1.0, 1.0]:
			_corner_flag(Vector3(x * 7, 0, side * 11.5))
	var ring := TorusMesh.new()
	ring.inner_radius = 1.9
	ring.outer_radius = 2.05
	_mesh(ring, Vector3.ZERO, Color.WHITE, world).scale = Vector3(1, 0.05, 1)
	_boards()


## A goal on the line at `side`: white posts and bar, a see-through net behind.
## Painted grass tufts over a pitch piece, tiled in world space so the stripes line up.
func _grass(piece: MeshInstance3D) -> void:
	if not ResourceLoader.exists(GRASS):
		return
	var material: StandardMaterial3D = piece.material_override.duplicate()
	material.albedo_texture = load(GRASS)
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * 0.22
	piece.material_override = material


func _goal(side: float) -> void:
	var z := side * 11.5
	var goal := _prop("goal", Vector3(0, 0, z), 0.0 if side < 0 else PI, GOAL_SCALE)
	if goal:
		return
	for x in [-1.6, 1.6]:
		var post := CylinderMesh.new()
		post.top_radius = 0.09
		post.bottom_radius = 0.09
		post.height = 1.5
		_mesh(post, Vector3(x, 0.75, z), Color.WHITE, world)
	_box(Vector3(3.38, 0.16, 0.16), Vector3(0, 1.5, z), Color.WHITE)
	var net := _box(Vector3(3.2, 1.45, 0.9), Vector3(0, 0.72, z + side * 0.5), Color(1, 1, 1, 0.28))
	net.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _corner_flag(at: Vector3) -> void:
	var pole := CylinderMesh.new()
	pole.top_radius = 0.03
	pole.bottom_radius = 0.03
	pole.height = 1.1
	_mesh(pole, at + Vector3(0, 0.55, 0), Color.WHITE, world)
	_box(Vector3(0.04, 0.3, 0.42), at + Vector3(0, 0.95, 0.21 * signf(-at.z)), Palette.GOLD)


## LED boards around the pitch: the eight teams' colours, and the reporter's motto behind the far goal.
func _boards() -> void:
	var colours: Array = Palette.KITS.values().map(func(k): return k["home"])
	for side in [-1.0, 1.0]:
		for k in 8:
			var board := _box(Vector3(0.25, 0.6, 3.0), Vector3(side * 7.7, 0.3, -10.5 + k * 3.0), colours[(k + (2 if side > 0 else 0)) % colours.size()])
			_glow(board, 0.6)
	for side in [-1.0, 1.0]:
		var back := _box(Vector3(16, 0.6, 0.25), Vector3(0, 0.3, side * 12.3), Palette.INK)
		back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for half in [["#NOALOS", -4.7], ["CLAUSULAZOS", 4.7]]:
		var motto := Label3D.new()
		motto.text = half[0]
		motto.font = UI_FONT
		motto.font_size = 110
		motto.pixel_size = 0.006
		motto.modulate = Color("a791f5")
		motto.outline_size = 0
		motto.position = Vector3(half[1], 0.32, -12.16)
		world.add_child(motto)


static func _glow(node: MeshInstance3D, energy: float) -> void:
	var mat: StandardMaterial3D = node.material_override
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = energy


## Tiered stands all round, full of fans in the eight teams' colours, and a floodlight per corner.
func _stands() -> void:
	if ResourceLoader.exists(STADIUM + "stand.glb"):
		_bowl()
		return
	var colours: Array = Palette.KITS.values().map(func(k): return k["home"]) + [Color("a791f5"), Palette.CREAM]
	var points := {}
	for c in colours:
		points[c] = PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	const TIERS := 4
	for tier in TIERS:
		var lift := 0.5 + tier * 0.75
		var shade: Color = Palette.STAND.lightened(0.06 * tier) if tier % 2 == 0 else Palette.STAND.darkened(0.12)
		for side in [-1.0, 1.0]:
			var x: float = side * (8.6 + tier * 1.15)
			_box(Vector3(1.15, lift, 30), Vector3(x, lift / 2.0, 0), shade)
			_box(Vector3(1.17, 0.06, 30), Vector3(x, lift + 0.03, 0), Palette.SEATS)
			for row in 2:
				for k in 34:
					if rng.randf() < 0.85:
						points[colours[rng.randi() % colours.size()]].append(Vector3(
							x + side * (row * 0.42 - 0.21) + rng.randf_range(-0.06, 0.06), lift,
							-13.4 + k * 0.8 + row * 0.4 + rng.randf_range(-0.1, 0.1)))
			var z: float = side * (13.4 + tier * 1.15)
			var width := 17.2 + tier * 2.3
			_box(Vector3(width, lift, 1.15), Vector3(0, lift / 2.0, z), shade)
			_box(Vector3(width, 0.06, 1.17), Vector3(0, lift + 0.03, z), Palette.SEATS)
			for row in 2:
				for k in int(width / 0.8):
					var px := -width / 2.0 + 0.4 + k * 0.8 + row * 0.4
					if side < 0 and absf(px) < 5.2 and tier < 2:
						continue
					if rng.randf() < 0.85:
						points[colours[rng.randi() % colours.size()]].append(Vector3(
							px + rng.randf_range(-0.1, 0.1), lift, z + side * (row * 0.42 - 0.21)))
	for side in [-1.0, 1.0]:
		var rim: float = 8.6 + TIERS * 1.15
		_box(Vector3(0.5, 4.2, 33), Vector3(side * rim, 2.1, 0), Palette.NIGHT.lightened(0.08))
		_box(Vector3(rim * 2 + 0.5, 4.2, 0.5), Vector3(0, 2.1, side * (13.4 + TIERS * 1.15)), Palette.NIGHT.lightened(0.08))
	if Models.available():
		_fill_with_fans(points)
	else:
		for c in colours:
			var crowd := LilloCrowdView.new(LilloFigure.build(0.9, c, Palette.SKIN), LilloFigure.material(Palette.INK), 160)
			world.add_child(crowd)
			crowd.show_points(points[c])
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_floodlight(Vector3(x * 13.6, 0, z * 18.6))


## A stadium prop from assets/stadium/ (made by tools/blender/stadium_pack.py) at `at`, turned
## `yaw` from looking down +z and scaled; null when the prop is not there.
func _prop(name: String, at: Vector3, yaw: float, scale := 1.0) -> Node3D:
	var path := STADIUM + name + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var node: Node3D = load(path).instantiate()
	node.position = at
	node.rotation.y = yaw
	node.scale = Vector3.ONE * scale
	world.add_child(node)
	return node


## Makes every surface of `node` using the material `name` glow (the trophy's tear, the lamps).
func _glow_named(node: Node3D, name: String, energy: float) -> void:
	if node == null:
		return
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var material := mesh.mesh.surface_get_material(i)
			if material and material.resource_name == name and material is BaseMaterial3D:
				var lit: BaseMaterial3D = material.duplicate()
				lit.emission_enabled = true
				lit.emission = lit.albedo_color
				lit.emission_energy_multiplier = energy
				mesh.set_surface_override_material(i, lit)


## The bowl from the stand props: a straight stand along each side, the ends split round the royal
## box, a curved corner between them, floodlights outside the corners, benches on one touchline,
## and fans on every tread (the half nearer the camera in the player's kit).
func _bowl() -> void:
	var points := {Color.WHITE: PackedVector3Array()}
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var sides := [
		# [front centre, yaw, length]: the stand looks down +z before its turn.
		[Vector3(-SIDE_FRONT, 0, 0), PI / 2, END_FRONT * 2.0],
		[Vector3(SIDE_FRONT, 0, 0), -PI / 2, END_FRONT * 2.0],
		[Vector3(0, 0, END_FRONT), PI, SIDE_FRONT * 2.0],
	]
	var piece := SIDE_FRONT - ROYAL_HALF
	for x in [-1.0, 1.0]:
		sides.append([Vector3(x * (ROYAL_HALF + piece / 2.0), 0, -END_FRONT), 0.0, piece])
	for side in sides:
		var stand := _prop("stand", side[0], side[1])
		stand.scale = Vector3(side[2] / STAND_LENGTH, 1, 1)
		points[Color.WHITE].append_array(_tread_fans(rng, side[0], side[1], side[2]))
	for corner in [[Vector3(-SIDE_FRONT, 0, -END_FRONT), 0.0], [Vector3(SIDE_FRONT, 0, -END_FRONT), -PI / 2],
			[Vector3(SIDE_FRONT, 0, END_FRONT), PI], [Vector3(-SIDE_FRONT, 0, END_FRONT), PI / 2]]:
		_prop("corner_stand", corner[0], corner[1])
		points[Color.WHITE].append_array(_corner_fans(rng, corner[0], corner[1]))
	for z in [-3.2, 3.2]:
		_prop("bench", Vector3(-7.75, 0, z), PI / 2, 0.8)
	if Models.available():
		_fill_with_fans(points)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_floodlight(Vector3(x * 13.6, 0, z * 18.6))


## Fans on the treads of a straight stand `length` long, its front centre at `at`, turned `yaw`.
func _tread_fans(rng: RandomNumberGenerator, at: Vector3, yaw: float, length: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	var turn := Basis(Vector3.UP, yaw)
	for k in TREADS:
		for row in FAN_ROWS:
			var x: float = -length / 2.0 + 0.45 + row * 0.4
			while x < length / 2.0 - 0.3:
				if rng.randf() < 0.85:
					out.append(at + turn * Vector3(x + rng.randf_range(-0.08, 0.08), _tread_top(k), -(_tread_front(k) + row)))
				x += 0.8
	return out


## Fans on the treads of a corner stand at `at` turned `yaw`: arcs round its origin.
func _corner_fans(rng: RandomNumberGenerator, at: Vector3, yaw: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	var turn := Basis(Vector3.UP, yaw)
	for k in TREADS:
		for row in FAN_ROWS:
			var radius: float = _tread_front(k) + row
			var count := maxi(1, int(radius * PI / 2.0 / 0.8))
			for i in count:
				var angle := (i + 0.5) / count * PI / 2.0
				if rng.randf() < 0.85:
					out.append(at + turn * Vector3(-sin(angle) * radius, _tread_top(k), -cos(angle) * radius))
	return out


static func _tread_front(k: int) -> float:
	return STAND_WALL + k * STEP_DEPTH


static func _tread_top(k: int) -> float:
	return FIRST_TREAD + k * STEP_RISE


## Footballer fans on every stand place in `points` (colour -> places): the half nearer the camera
## wears the player's kit, the other the rival's; each turns to face the centre spot and cheers.
func _fill_with_fans(points: Dictionary) -> void:
	for places: PackedVector3Array in points.values():
		for at in places:
			var half := 0 if at.z > 0.0 else 1
			fan_points[half].append(at)
			fan_yaws[half].append(atan2(at.x, at.z))
	var body := Models.footballer(1.0, null)
	Models.add_long_hair(body)
	var frames := LilloPoseBaker.bake_node(world, body, "cheer", 6, FAN_HEIGHT)
	for half in 2:
		var crowd := LilloAnimatedCrowd.new(frames, fan_points[half].size(), 6.0, Models.crowd_kit(Color.WHITE, Color.WHITE, Color.WHITE))
		world.add_child(crowd)
		fans.append(crowd)
	_dress_fans()


func _dress_fans() -> void:
	for half in fans.size():
		var wear := _kit_colours(kits[half], false)
		var material: ShaderMaterial = fans[half].clips["default"][0].material_override
		material.set_shader_parameter("shirt", wear[0])
		material.set_shader_parameter("shorts", wear[1])
		material.set_shader_parameter("socks", wear[0])


func _process(_delta: float) -> void:
	for half in fans.size():
		fans[half].show_points(fan_points[half], PackedFloat32Array(), fan_yaws[half])


func _floodlight(at: Vector3) -> void:
	if _prop("floodlight", at, atan2(-at.x, -at.z)):
		return
	var pole := CylinderMesh.new()
	pole.top_radius = 0.18
	pole.bottom_radius = 0.3
	pole.height = 9.0
	_mesh(pole, at + Vector3(0, 4.5, 0), Color("3a3550"), world)
	var head := _box(Vector3(2.4, 1.2, 0.4), at + Vector3(0, 9.2, 0), Color("fff4c8"))
	head.look_at(Vector3(0, 0, 0))
	_glow(head, 2.2)


func _royal_box() -> void:
	if ResourceLoader.exists(STADIUM + "royal_box.glb"):
		_prop("royal_box", Vector3(0, 0, END_FRONT * -1.0), 0.0)
		var cup := _prop("trophy", Vector3(0, ROYAL_PLINTH_TOP, -END_FRONT - ROYAL_PLINTH_DEPTH), 0.0, 1.1)
		_glow_named(cup, "tear", 0.8)
		_reporter(Vector3(5.6, ROYAL_FLOOR, -END_FRONT - 1.2))
		return
	# The box: dark walls, a glass front with a gold rail, purple seats behind it.
	_box(Vector3(9, 1.5, 2.4), Vector3(0, 0.75, -14.2), Palette.STAND.darkened(0.25))
	var glass := _box(Vector3(9, 0.7, 0.08), Vector3(0, 1.85, -13.02), Palette.GLASS)
	glass.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_box(Vector3(9.2, 0.1, 0.16), Vector3(0, 2.22, -13.02), Palette.GOLD)
	for k in 7:
		_box(Vector3(0.8, 0.5, 0.5), Vector3(-3.6 + k * 1.2, 1.75, -14.9), Palette.ROYAL)
	# The crying cup: a plinth, a stem, a bowl with two handles.
	_box(Vector3(1.1, 0.5, 1.1), Vector3(0, 1.75, -14.0), Palette.INK)
	var stem := CylinderMesh.new()
	stem.top_radius = 0.12
	stem.bottom_radius = 0.3
	stem.height = 0.45
	_trophy_part(_mesh(stem, Vector3(0, 2.22, -14.0), Palette.GOLD, world))
	var cup := CylinderMesh.new()
	cup.top_radius = 0.62
	cup.bottom_radius = 0.2
	cup.height = 0.85
	_trophy_part(_mesh(cup, Vector3(0, 2.86, -14.0), Palette.GOLD, world))
	for side in [-1.0, 1.0]:
		var handle := TorusMesh.new()
		handle.inner_radius = 0.17
		handle.outer_radius = 0.26
		var ring := _mesh(handle, Vector3(side * 0.62, 2.95, -14.0), Palette.GOLD, world)
		ring.rotation.x = PI / 2
		_trophy_part(ring)
	var tear := SphereMesh.new()
	tear.radius = 0.28
	tear.height = 0.75
	_glow(_mesh(tear, Vector3(0.42, 2.55, -13.45), Color("53bdeb"), world), 0.4)
	_box(Vector3(1.6, 0.8, 0.8), Vector3(5.8, 1.5, -13.4), Palette.ROYAL.darkened(0.3))
	_reporter(Vector3(5.8, 1.85, -14.1))


## The league's reporter watching from the royal box.
func _reporter(at: Vector3) -> void:
	var reporter := MeshInstance3D.new()
	reporter.mesh = LilloFigure.build(1.0, Color("a791f5"), Palette.SKIN, Palette.NIGHT)
	reporter.material_override = LilloFigure.material(Palette.INK)
	reporter.position = at
	reporter.rotation.y = PI
	world.add_child(reporter)


func _trophy_part(part: MeshInstance3D) -> void:
	part.material_override.metallic = 0.7
	part.material_override.roughness = 0.25
	_glow(part, 0.25)


## Both squads in rows by type, nearest the centre first: forwards, wingers, defenders, keeper;
## the injured lie on the touchline. `squads` is [the player's, the rival's]; `kits_` their body
## colours (Palette.kits()), or the last ones; `arrived`, indices of the player's squad that drop in.
func show_squads(squads: Array, kits_ := [], arrived := []) -> void:
	if not kits_.is_empty():
		kits = kits_
		_dress_fans()
	for child in squad_root.get_children():
		child.queue_free()
	nodes = [[], []]
	shares = [[], []]
	for view_side in 2:
		var sign := 1.0 if view_side == 0 else -1.0
		var squad: Array = squads[view_side]
		var placed := {}
		var depth := 2.0
		var injured := 0
		# As a football team: forwards nearest the halfway line, wingers, defenders, the keeper in goal.
		for type in [C.FWD, C.WNG, C.DEF, C.GK]:
			var idx := []
			for i in squad.size():
				if squad[i]["type"] == type:
					if squad[i].get("injured", false):
						placed[i] = _unit(squad[i], Vector3(6.3 * sign, 0, (4.0 + injured * 2.0) * sign), view_side)
						injured += 1
					else:
						idx.append(i)
			if type == C.GK:
				depth = maxf(depth, 8.6)
			if idx.is_empty():
				continue
			for k in idx.size():
				var x := _row_x(type, k, idx.size())
				# A slight stagger so a row reads as players, not a queue.
				var z := depth + (0.35 if k % 2 == 1 else 0.0)
				placed[idx[k]] = _unit(squad[idx[k]], Vector3(x * sign, 0, z * sign), view_side)
			depth += 2.2
		for i in squad.size():
			nodes[view_side].append(placed[i])
			shares[view_side].append(0.0 if squad[i].get("injured", false) else 1.0)
	for k in arrived.size():
		_drop_in(nodes[0][arrived[k]], k)


## Where the `k`-th of `n` players of `type` stands across the pitch, as a football team: wingers
## out on the touchlines, forwards through the middle, defenders spread across.
static func _row_x(type: String, k: int, n: int) -> float:
	if type == C.WNG:
		if n == 1:
			return WING_X
		return lerpf(-WING_X, WING_X, float(k) / float(n - 1))
	var spacing: float = 3.0 if type == C.FWD else 3.6
	return (k - (n - 1) / 2.0) * spacing


## A newcomer falls onto his spot and settles with a small bounce.
func _drop_in(node: Node3D, order: int) -> void:
	var rest := node.position
	node.position = rest + Vector3(0, 6.0, 0)
	node.scale = Vector3.ONE * 0.6
	var tween := node.create_tween().set_parallel()
	tween.tween_property(node, "position", rest, 0.45).set_delay(order * 0.05) \
		.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", Vector3.ONE, 0.3).set_delay(order * 0.05)


func _unit(u: Dictionary, at: Vector3, view_side: int) -> Node3D:
	var star: bool = u["star"] != ""
	var height: float = 3.3 if star else [1.8, 2.4, 3.1][u["level"]]
	var kit: Color = kits[view_side]
	var node := Node3D.new()
	node.position = at
	node.set_meta("type", u["type"])
	node.set_meta("height", height)
	squad_root.add_child(node)
	var model := Models.footballer(height * FOOTBALLER_SCALE, _kit(view_side, u["type"] == C.GK))
	if model:
		# The model looks down +z: the player's side turns to face the rival.
		model.rotation.y = PI if view_side == 0 else 0.0
		node.add_child(model)
		node.set_meta("model", model)
		var player: AnimationPlayer = model.get_meta("player")
		player.seek(randf() * player.current_animation_length)
	else:
		node.add_child(_figure(u, height, kit, view_side))
	var type_colour: Color = Palette.TYPE[u["type"]]
	var radius: float = (0.75 + 0.15 * u["level"]) * (0.8 if model else 1.0)
	_disc(radius, Vector3(0, 0.03, 0), type_colour if not star else Palette.GOLD, node)
	_type_tag(u["type"], node)
	if star:
		_crown(height, node)
	var bar := Node3D.new()
	bar.name = "Bar"
	bar.position = Vector3(0, _head_top(height) + 0.15, 0)
	node.add_child(bar)
	_box(Vector3(1.3, 0.08, 0.22), Vector3.ZERO, Palette.INK, bar)
	var fill := _box(Vector3(1.24, 0.1, 0.18), Vector3.ZERO, Color("5fd86b"), bar)
	fill.name = "Fill"
	bar.visible = false
	if u.get("injured", false):
		node.set_meta("down", true)
		node.rotation.z = PI / 2
		node.position.y = 0.45
		_box(Vector3(0.9, 0.25, 0.25), Vector3(0, 0.9, 0.6), Color("e23b3b"), node)
		_box(Vector3(0.25, 0.9, 0.25), Vector3(0, 0.9, 0.6), Color("e23b3b"), node)
	return node


## The kit of view side `side`: shirt in the team's colour, darker shorts; the keeper wears the
## team's other tone, as keepers do. One material per side and role, reused by every unit.
func _kit(side: int, keeper: bool) -> Material:
	var key := [side, keeper, kits[side]]
	if not kit_materials.has(key):
		var wear := _kit_colours(kits[side], keeper)
		kit_materials[key] = LilloMaterials.outlined(Models.kit(wear[0], wear[1], wear[0]), Palette.INK, OUTLINE)
	return kit_materials[key]


## [shirt, shorts] for a team whose body colour is `colour`: the keeper wears its other tone.
static func _kit_colours(colour: Color, keeper: bool) -> Array:
	var light := colour.get_luminance() > 0.45
	var shirt: Color = (colour.darkened(0.55) if light else colour.lightened(0.55)) if keeper else colour
	var shorts: Color = shirt.darkened(0.45) if shirt.get_luminance() > 0.3 else shirt.lightened(0.6)
	return [shirt, shorts]


## The type's short name over the unit's health bar, always facing the camera and never hidden,
## so type never rests on colour alone and reads on its own unit.
## Where the top of a unit `height` tall is: its footballer is drawn FOOTBALLER_SCALE taller.
static func _head_top(height: float) -> float:
	return height * FOOTBALLER_SCALE


## The unit's type over its head: its drawn badge (shield, flaming boot, winged boot, glove), or its
## short name when the badge has not been drawn.
func _type_tag(type: String, node: Node3D) -> void:
	var at := Vector3(0, _head_top(node.get_meta("height")) + 0.75, 0)
	var texture := UI.badge(type)
	if texture:
		var badge := Sprite3D.new()
		badge.texture = texture
		badge.pixel_size = 0.005
		badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		badge.no_depth_test = true
		badge.render_priority = 5
		badge.position = at
		node.add_child(badge)
		return
	var tag := Label3D.new()
	tag.text = UI_SHORT[type]
	tag.font = UI_FONT
	tag.pixel_size = 0.007
	tag.outline_size = 18
	tag.outline_modulate = Palette.INK
	tag.modulate = Palette.TYPE[type].lightened(0.35)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.font_size = 56
	tag.position = at
	node.add_child(tag)


## A star's gold crown, floating over its head.
## A gold crown resting on the head at `height`: a band, five points with a ball on each, and a
## red jewel at the front.
func _crown(height: float, node: Node3D) -> void:
	var crown := Node3D.new()
	crown.position = Vector3(0, height - 0.14, 0)
	node.add_child(crown)
	var band := CylinderMesh.new()
	band.top_radius = 0.27
	band.bottom_radius = 0.25
	band.height = 0.12
	_glow(_mesh(band, Vector3.ZERO, Palette.GOLD, crown), 0.35)
	for k in 5:
		var angle := TAU * k / 5.0
		var point := PrismMesh.new()
		point.size = Vector3(0.13, 0.2, 0.05)
		var spike := _mesh(point, Vector3(sin(angle) * 0.24, 0.16, cos(angle) * 0.24), Palette.GOLD, crown)
		spike.rotation.y = angle
		_glow(spike, 0.35)
		var ball := SphereMesh.new()
		ball.radius = 0.035
		ball.height = 0.07
		_mesh(ball, Vector3(sin(angle) * 0.24, 0.27, cos(angle) * 0.24), Palette.CARD_EDGE, crown)
	var jewel := SphereMesh.new()
	jewel.radius = 0.045
	jewel.height = 0.09
	_glow(_mesh(jewel, Vector3(0, 0.0, 0.26), Palette.COUNTER, crown), 0.6)


## The cartoon figure with its type's prop, when the models are not there.
func _figure(u: Dictionary, height: float, kit: Color, view_side: int) -> MeshInstance3D:
	var star: bool = u["star"] != ""
	var figure := MeshInstance3D.new()
	# Seen from above the cap is what shows most: the team's colour, a star's gold.
	figure.mesh = LilloFigure.build(height, kit, Palette.SKIN, Palette.star_cap(kit) if star else kit)
	figure.material_override = LilloFigure.material(Palette.INK)
	if view_side == 1:
		figure.rotation.y = PI
	var s := height / 2.0
	var type_colour: Color = Palette.TYPE[u["type"]]
	match u["type"]:
		C.DEF:
			_box(Vector3(1.0, 1.2, 0.16) * s, Vector3(0, 0.6 * s, -0.42 * s), type_colour.lightened(0.3), figure)
		C.FWD:
			var lance := CylinderMesh.new()
			lance.top_radius = 0.03 * s
			lance.bottom_radius = 0.08 * s
			lance.height = 2.4 * s
			_mesh(lance, Vector3(0.45 * s, 0.9 * s, -0.6 * s), type_colour.lightened(0.4), figure).rotation.x = -1.1
		C.WNG:
			var bow := TorusMesh.new()
			bow.inner_radius = 0.42 * s
			bow.outer_radius = 0.5 * s
			var b := _mesh(bow, Vector3(0.5 * s, 0.75 * s, -0.1 * s), type_colour.lightened(0.3), figure)
			b.rotation.z = PI / 2
			b.scale = Vector3(1, 1, 0.5)
		C.GK:
			var glove := SphereMesh.new()
			glove.radius = 0.2 * s
			glove.height = 0.4 * s
			for side in [-1.0, 1.0]:
				_mesh(glove, Vector3(side * 0.55 * s, 0.75 * s, -0.1 * s), type_colour.lightened(0.3), figure)
	return figure


## Plays `clip` ("idle", "run", "jump") on a footballer for `seconds` (0: once through), then back to
## idle; nothing for a figure.
## Plays `clip` on a unit's footballer: back to idle when it ends, after `seconds` when given, or
## never when `hold` (a fall stays down).
func _play(node: Node3D, clip: String, seconds := 0.0, hold := false) -> void:
	if not node.has_meta("model"):
		return
	var player: AnimationPlayer = node.get_meta("model").get_meta("player")
	player.speed_scale = speed
	player.play(clip, 0.12)
	if hold:
		player.clear_queue()
		return
	if seconds <= 0.0:
		player.queue("idle")
		return
	# A timer on the player itself, so it goes when the unit does (the squads are rebuilt often).
	var back := Timer.new()
	back.one_shot = true
	back.wait_time = seconds / speed
	player.add_child(back)
	back.timeout.connect(func() -> void:
		if player.current_animation == clip:
			player.play("idle", 0.2)
		back.queue_free())
	back.start()


## Every standing unit of view side `side` celebrates; the other side's cry.
func cheer(side: int) -> void:
	for view_side in 2:
		for node in nodes[view_side]:
			if not node.get_meta("down", false):
				_play(node, "celebrate" if view_side == side else "cry", 3.0)
	sound.emit("cheer", 1.0)


## Plays `result` (Arena.simulate between [player, rival] with the player as `me`).
func replay(result: Dictionary, me: int, names: Dictionary) -> void:
	var view := [nodes[0], nodes[1]] if me == 0 else [nodes[1], nodes[0]]
	var share := [shares[0], shares[1]] if me == 0 else [shares[1], shares[0]]
	for side in 2:
		for node in view[side]:
			if node.get_meta("down", false):
				continue
			node.get_node("Bar").visible = true
			create_tween().tween_property(node, "position:z", node.position.z - signf(node.position.z) * 1.6, 0.8 / speed)
			_play(node, "run", 0.8)
	if not skipping:
		await get_tree().create_timer(0.85 / speed).timeout
	var called := {}
	live = result
	tick_now = 0
	while tick_now < live["ticks"].size():
		var tick: Array = live["ticks"][tick_now]
		for side in 2:
			if live["rallied"][side] == tick_now:
				_rally(view, share, side, me)
		# One kick per attacker (a ram or a double hits several times with one ball), one after
		# another, each landing its hits when its ball arrives.
		var kicks := {}
		for e in tick:
			var key := [e[0], e[1]]
			if not kicks.has(key):
				kicks[key] = []
			kicks[key].append(e)
		var gap := minf(KICK_GAP, TICK_SECONDS / maxf(kicks.size(), 1.0)) / speed
		for key in kicks:
			var events: Array = kicks[key]
			var land := func() -> void:
				for e in events:
					share[e[2]][e[3]] = e[7]
					var hit: Node3D = view[e[2]][e[3]]
					_set_bar(hit, e[7])
					if not skipping:
						var chest := Vector3(0, hit.get_meta("height") * FOOTBALLER_SCALE * 0.55, 0)
						LilloBurst.spawn(world, hit.position + chest, Palette.GOLD, 1.5 if e[5] else 1.0)
						if e[5] or e[4] >= BIG_HIT:
							_damage_number(hit, e[4], e[2] == me)
					if e[5]:
						_fall(hit, not skipping)
						if not skipping:
							var last: bool = share[e[2]].all(func(v): return v <= 0.0)
							_shake(0.45 if last else 0.2)
							if last:
								_slow_motion()
					elif e[6]:
						_get_up(hit)
					elif not skipping and not hit.get_meta("down", false):
						_play(hit, "hit")
				momentum.emit(_team_share(share[me]), _team_share(share[1 - me]))
			var first: Array = events[0]
			if skipping:
				land.call()
			else:
				_hit(view[first[0]][first[1]], view[first[2]][first[3]], land)
				await get_tree().create_timer(gap).timeout
		for e in tick:
			var ability: String = e[8]
			if ability != "" and not called.has([ability, e[0], e[1]]) and not called.has([ability, e[2], e[3]]):
				var who: Array = [e[2], e[3]] if ability in ["wall", "saves"] else [e[0], e[1]]
				called[[ability, who[0], who[1]]] = true
				var name: String = names.get(who, "")
				if name != "" and not skipping:
					callout.emit(_ability_text(ability, name))
		if not skipping:
			await get_tree().create_timer(maxf(TICK_SECONDS / speed - gap * kicks.size(), 0.05)).timeout
		tick_now += 1
	await get_tree().create_timer(0.4 + (0.0 if skipping else BALL_SECONDS / speed)).timeout
	momentum.emit(_team_share(share[me]), _team_share(share[1 - me]))


## A small number rising from a hit unit: red when it is the player's, white when the rival's.
func _damage_number(node: Node3D, amount: float, mine: bool) -> void:
	var label := Label3D.new()
	label.text = "-%d" % maxi(1, roundi(amount))
	label.font = UI_FONT
	label.font_size = 64
	label.outline_size = 18
	label.pixel_size = 0.0065
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.modulate = Palette.DANGER if mine else Color.WHITE
	label.outline_modulate = Palette.INK
	var at := node.position + Vector3(0.5, _head_top(node.get_meta("height")) + 0.2, 0)
	label.position = at
	world.add_child(label)
	var tw := label.create_tween().set_parallel()
	tw.tween_property(label, "position", at + Vector3(0, 0.9, 0), 0.7).set_ease(Tween.EASE_OUT)
	tw.tween_property(label, "modulate:a", 0.0, 0.5).set_delay(0.3)
	tw.chain().tween_callback(label.queue_free)


## The camera shakes by `amount` metres and settles.
func _shake(amount: float) -> void:
	var rest := camera.position
	var tw := create_tween()
	for k in 5:
		var off := Vector3(randf_range(-1, 1), randf_range(-0.5, 0.5), randf_range(-1, 1)) * amount * (1.0 - k / 5.0)
		tw.tween_property(camera, "position", rest + off, 0.04)
	tw.tween_property(camera, "position", rest, 0.05)


## The decisive fall plays slow for a moment, as on television.
func _slow_motion() -> void:
	Engine.time_scale = 0.3
	get_tree().create_timer(0.7, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)


## Simulation side `side`'s rally on screen (`me` is the player's side): its standing players heal,
## glow gold and jump, and the callout says whose it was.
func _rally(view: Array, share: Array, side: int, me: int) -> void:
	for i in view[side].size():
		var node: Node3D = view[side][i]
		if node.get_meta("down", false):
			continue
		share[side][i] = minf(1.0, share[side][i] + C.RALLY_HEAL)
		_set_bar(node, share[side][i])
		if not skipping:
			LilloBurst.spawn(world, node.position + Vector3(0, 0.4, 0), Palette.GOLD, 1.4)
			_play(node, "celebrate", 0.6)
	if not skipping:
		callout.emit("¡VAMOS!" if side == me else "¡EL RIVAL APRIETA!")
		sound.emit("cheer", 1.2)
	momentum.emit(_team_share(share[me]), _team_share(share[1 - me]))


static func _ability_text(ability: String, name: String) -> String:
	match ability:
		"wall":
			return "¡%s AGUANTA!" % name.to_upper()
		"ram":
			return "¡%s ARROLLA!" % name.to_upper()
		"double":
			return "¡DOBLETE DE %s!" % name.to_upper()
		"saves":
			return "¡%s SE LEVANTA!" % name.to_upper()
	return ""


static func _team_share(list: Array) -> float:
	if list.is_empty():
		return 0.0
	var total := 0.0
	for s in list:
		total += s
	return total / list.size()


func _set_bar(node: Node3D, share: float) -> void:
	var fill: Node3D = node.get_node("Bar/Fill")
	fill.scale.x = maxf(share, 0.01)
	fill.position.x = -0.62 * (1.0 - share)
	fill.material_override.albedo_color = Color("5fd86b") if share > 0.4 else Color("f2b134") if share > 0.2 else Color("e23b3b")


## The attacker kicks a ball at the target, and `land` runs when it arrives: defenders and
## forwards step in and drive it low, wingers and keepers lob it from where they stand.
func _hit(attacker: Node3D, target: Node3D, land: Callable) -> void:
	var close: bool = attacker.get_meta("type") in [C.DEF, C.FWD]
	var from := attacker.position
	var tw := create_tween()
	if close:
		tw.tween_property(attacker, "position", from.lerp(target.position, 0.3), 0.1 / speed)
	tw.tween_callback(func() -> void: _play(attacker, "kick"))
	tw.tween_interval(Models.KICK_CONTACT / speed)
	tw.tween_callback(func() -> void:
		sound.emit("kick", randf_range(0.85, 1.15))
		_shoot(attacker, target, not close, land))
	if close:
		tw.tween_property(attacker, "position", from, 0.14 / speed)


## A football from the attacker's feet to the target, low or lobbed, with its shadow on the
## grass so its height reads from above; `land` runs when it arrives.
func _shoot(attacker: Node3D, target: Node3D, lob: bool, land: Callable) -> void:
	if not is_instance_valid(attacker) or not is_instance_valid(target):
		land.call()
		return
	var ball: Node3D = _prop("ball", Vector3.ZERO, 0.0, 1.3)
	if ball == null:
		var sphere := SphereMesh.new()
		sphere.radius = 0.17
		sphere.height = 0.34
		var plain := MeshInstance3D.new()
		plain.mesh = sphere
		plain.material_override = ball_material
		plain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(plain)
		ball = plain
	var shadow := _disc(0.16, Vector3.ZERO, Color(0, 0, 0, 0.35), world)
	shadow.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var facing := signf(target.position.z - attacker.position.z)
	var start := attacker.position + Vector3(0, 0.17, 0.5 * facing)
	var end := target.position + Vector3(0, 0.5, -0.4 * facing)
	var height := 1.6 if lob else 0.25
	var seconds := (BALL_SECONDS if lob else BALL_SECONDS * 0.6) / speed
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		ball.position = start.lerp(end, t) + Vector3(0, height * 4.0 * t * (1.0 - t), 0)
		ball.rotation.x = -t * 10.0 * facing
		shadow.position = Vector3(ball.position.x, 0.04, ball.position.z), 0.0, 1.0, seconds)
	tw.tween_callback(func() -> void:
		ball.queue_free()
		shadow.queue_free()
		land.call())


## A unit goes down: its footballer falls and stays lying, faded; the stand-in figure tips over.
func _fall(node: Node3D, animated: bool) -> void:
	if node.get_meta("down", false):
		return
	node.get_node("Bar").visible = false
	if animated:
		sound.emit("fall", randf_range(0.9, 1.1))
	node.set_meta("down", true)
	if node.has_meta("model"):
		_play(node, "fall", 0.0, true)
		if not animated:
			var player: AnimationPlayer = node.get_meta("model").get_meta("player")
			player.seek(player.current_animation_length, true)
	elif animated:
		var tw := create_tween()
		tw.tween_property(node, "rotation:z", PI / 2, 0.25 / speed)
		tw.parallel().tween_property(node, "position:y", 0.3, 0.25 / speed)
		tw.parallel().tween_property(node, "scale", Vector3.ONE * 0.6, 0.25 / speed)
	else:
		node.rotation.z = PI / 2
		node.position.y = 0.3
		node.scale = Vector3.ONE * 0.6
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		mesh.transparency = 0.7


func _get_up(node: Node3D) -> void:
	node.set_meta("down", false)
	_play(node, "idle")
	node.get_node("Bar").visible = true
	node.rotation.z = 0
	node.position.y = 0
	node.scale = Vector3.ONE
	node.get_node("Bar").visible = true
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		mesh.transparency = 0.0


## A shop card's picture: `count` of the player's footballers of `type` (a star crowned, a promesa
## smaller), in the player's kit, drawn once into a small transparent viewport.
func portrait(type: String, star: bool, count: int, prospect: bool, size: Vector2i) -> SubViewportContainer:
	var box := SubViewportContainer.new()
	box.stretch = true
	box.custom_minimum_size = Vector2(size)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view := SubViewport.new()
	view.size = size
	view.own_world_3d = true
	view.transparent_bg = true
	box.add_child(view)
	# Drawn live until the idle pose has settled, then held: again whenever its card resizes it.
	var settle := func() -> void:
		if not box.is_inside_tree():
			return
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var hold := Timer.new()
		hold.one_shot = true
		hold.wait_time = 0.4
		box.add_child(hold)
		hold.timeout.connect(func() -> void:
			view.render_target_update_mode = SubViewport.UPDATE_ONCE
			hold.queue_free())
		hold.start()
	box.tree_entered.connect(settle)
	box.resized.connect(settle)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.75, 0.8)
	view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 25, 0)
	view.add_child(sun)
	var height := 3.0 if star else (2.0 if prospect else 2.6)
	for k in count:
		var tall := height * FOOTBALLER_SCALE * 0.55
		var model := Models.footballer(tall, _kit(0, type == C.GK))
		if model == null:
			continue
		model.position = Vector3((k - (count - 1) / 2.0) * 0.9, 0, -0.25 * k)
		model.rotation.y = 0.35 * (1 if k == 0 else -1) if count > 1 else 0.25
		view.add_child(model)
		if star:
			_crown(tall, model)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var top := 3.0 * FOOTBALLER_SCALE * 0.55 + 0.6
	camera.size = top * 1.04
	camera.position = Vector3(0, top / 2.0, 4)
	camera.rotation_degrees.x = -4
	view.add_child(camera)
	return box
