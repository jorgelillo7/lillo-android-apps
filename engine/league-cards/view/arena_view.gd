extends SubViewportContainer
## A stadium at night: the pitch with goals and LED boards, tiered stands full of fans, four
## floodlights, the royal box with the crying cup and the reporter. `view/penalty_view.gd` extends it
## with the penalty end.

const Palette := preload("res://game/palette.gd")
const Models := preload("res://view/models.gd")
const UI := preload("res://view/ui.gd")
const FAN_HEIGHT := 1.05
## Most triangles each fan keeps: far from the camera, and about 420 of them in the stands.
const FAN_TRIANGLES := 300
const GRASS := "res://assets/art/grass_detail.png"
## The stadium props and the sizes they were built to (tools/blender/stadium_pack.py).
const STADIUM := "res://assets/stadium/"
const STAND_LENGTH := 10.0
const STAND_WALL := 0.25
const STEP_DEPTH := 1.15
const STEP_RISE := 0.75
const FIRST_TREAD := 0.5
const TREADS := 4
## Where on a tread the fans stand: from its front edge, and above it. The back row stands on the
## seats, high enough for its heads to clear the row in front.
const FAN_ROWS := [Vector2(0.3, 0.0), Vector2(0.72, 0.35)]
## Room for each fan along a row: their arms go out when they cheer.
const FAN_SPACING := 1.0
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
## An effect to play ("kick"), at `pitch`; penalties.gd ignores names it has no sound for.
signal sound(name: String, pitch: float)

var world: Node3D
## The shirt colours of [the shooter's side, the keeper's], from penalties.gd's `_kit`.
var kits := [Palette.KITS["guest"]["home"], Palette.KITS["guest"]["away"]]
var kit_materials := {}
var camera: Camera3D
## The fans: one animated crowd per half of the ground, the player's half nearest the camera, in
## its team's kit; their places and the turn that faces each one to the pitch.
var fans: Array[LilloAnimatedCrowd] = []
var fan_points := [PackedVector3Array(), PackedVector3Array()]
var fan_yaws := [PackedFloat32Array(), PackedFloat32Array()]
var ball_material: StandardMaterial3D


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


## Upright the pitch's width fills the screen; sideways its length does.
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


## A goal on the line at `side`: white posts and bar, a see-through net behind.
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
		motto.font = UI.TITLE_FONT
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
			var x: float = -length / 2.0 + 0.45 + row.x * FAN_SPACING / 2.0
			while x < length / 2.0 - 0.3:
				if rng.randf() < 0.85:
					out.append(at + turn * Vector3(x + rng.randf_range(-0.08, 0.08), _tread_top(k) + row.y, -(_tread_front(k) + row.x)))
				x += FAN_SPACING
	return out


## Fans on the treads of a corner stand at `at` turned `yaw`: arcs round its origin.
func _corner_fans(rng: RandomNumberGenerator, at: Vector3, yaw: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	var turn := Basis(Vector3.UP, yaw)
	for k in TREADS:
		for row in FAN_ROWS:
			var radius: float = _tread_front(k) + row.x
			var count := maxi(1, int(radius * PI / 2.0 / FAN_SPACING))
			for i in count:
				var angle := (i + 0.5) / count * PI / 2.0
				if rng.randf() < 0.85:
					out.append(at + turn * Vector3(-sin(angle) * radius, _tread_top(k) + row.y, -cos(angle) * radius))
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
	var frames := LilloPoseBaker.bake_node(world, body, "cheer", 6, FAN_HEIGHT, PackedStringArray(), FAN_TRIANGLES)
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


## The kit of side `side` (0 the shooter's, 1 the keeper's): shirt in the team's colour, darker
## shorts; the keeper wears a tone of it that stands apart from the shooter's shirt. One material
## per side, role and pair of colours.
func _kit(side: int, keeper: bool) -> Material:
	var key := [side, keeper, kits[side], kits[0]]
	if not kit_materials.has(key):
		var wear := _kit_colours(kits[side], keeper, kits[0])
		kit_materials[key] = LilloMaterials.outlined(Models.kit(wear[0], wear[1], wear[0]), Palette.INK, OUTLINE)
	return kit_materials[key]


## [shirt, shorts] for a team whose body colour is `colour`; a keeper's shirt is
## `Palette.keeper_shirt` against the shooter's `against`.
static func _kit_colours(colour: Color, keeper: bool, against := Color.BLACK) -> Array:
	var shirt: Color = Palette.keeper_shirt(colour, against) if keeper else colour
	var shorts: Color = shirt.darkened(0.45) if shirt.get_luminance() > 0.3 else shirt.lightened(0.6)
	return [shirt, shorts]


## Plays `clip` on a footballer: back to idle when it ends, after `seconds` when given, or never
## when `hold`; nothing for a stand-in box.
func _play(node: Node3D, clip: String, seconds := 0.0, hold := false) -> void:
	if not node.has_meta("model"):
		return
	var player: AnimationPlayer = node.get_meta("model").get_meta("player")
	player.play(clip, 0.12)
	if hold:
		player.clear_queue()
		return
	if seconds <= 0.0:
		player.queue("idle")
		return
	# A timer on the player itself, so it goes when the footballer does.
	var back := Timer.new()
	back.one_shot = true
	back.wait_time = seconds
	player.add_child(back)
	back.timeout.connect(func() -> void:
		if player.current_animation == clip:
			player.play("idle", 0.2)
		back.queue_free())
	back.start()

