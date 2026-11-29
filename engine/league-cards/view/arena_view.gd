extends SubViewportContainer
## The arena seen from above, a stadium at night: the pitch with goals and LED boards, tiered stands
## full of fans, four floodlights, the royal box with the crying cup and the reporter, and both
## squads in rows by type. Replays an asalto's event log.

const C := preload("res://game/catalog.gd")
const Palette := preload("res://game/palette.gd")
const Models := preload("res://view/models.gd")
const UI_FONT := preload("res://addons/lillo_core/fonts/LuckiestGuy-Regular.ttf")
## The footballers are chibi (a big head): drawn a little taller than the figures to read as big.
const FOOTBALLER_SCALE := 1.3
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
	var camera := Camera3D.new()
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = 44
	camera.position = Vector3(0, 24, 12.0)
	world.add_child(camera)
	camera.look_at(Vector3(0, 0, 2.6))
	ball_material = _flat(Color.WHITE)
	if ResourceLoader.exists("res://assets/players/ball.png"):
		ball_material.albedo_texture = load("res://assets/players/ball.png")
	_pitch()
	_stands()
	_royal_box()
	squad_root = Node3D.new()
	world.add_child(squad_root)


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


func _disc(radius: float, at: Vector3, colour: Color, parent: Node3D) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.06
	return _mesh(mesh, at, colour, parent)


func _pitch() -> void:
	_box(Vector3(18, 0.2, 28), Vector3(0, -0.12, 0), Palette.PITCH.darkened(0.25))
	_box(Vector3(15, 0.2, 24), Vector3(0, -0.1, 0), Palette.PITCH)
	for i in 6:
		_box(Vector3(15, 0.21, 2), Vector3(0, -0.095, -11 + i * 4 + 1), Palette.PITCH_LIGHT)
	_box(Vector3(14, 0.22, 0.12), Vector3(0, -0.09, 0), Color.WHITE)
	_disc(0.16, Vector3(0, 0.0, 0), Color.WHITE, world)
	for side in [-1.0, 1.0]:
		_box(Vector3(14, 0.22, 0.12), Vector3(0, -0.09, side * 11.5), Color.WHITE)
		_box(Vector3(0.12, 0.22, 23), Vector3(side * 7, -0.09, 0), Color.WHITE)
		_box(Vector3(6, 0.22, 0.12), Vector3(0, -0.09, side * 8.5), Color.WHITE)
		_box(Vector3(0.12, 0.22, 3), Vector3(-3, -0.09, side * 10), Color.WHITE)
		_box(Vector3(0.12, 0.22, 3), Vector3(3, -0.09, side * 10), Color.WHITE)
		_disc(0.12, Vector3(0, 0.0, side * 9.4), Color.WHITE, world)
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
func _goal(side: float) -> void:
	var z := side * 11.5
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
	var colours: Array = Palette.KITS.values().map(func(k): return k["home"]) + [Color("a791f5"), Palette.CREAM]
	var points := {}
	for c in colours:
		points[c] = PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	const TIERS := 4
	for tier in TIERS:
		var lift := 0.5 + tier * 0.75
		var shade: Color = Palette.STONE_DARK.darkened(0.15 * tier) if tier % 2 == 0 else Palette.STONE.darkened(0.25 + 0.1 * tier)
		for side in [-1.0, 1.0]:
			var x: float = side * (8.6 + tier * 1.15)
			_box(Vector3(1.15, lift, 30), Vector3(x, lift / 2.0, 0), shade)
			for k in 27:
				if rng.randf() < 0.88:
					points[colours[rng.randi() % colours.size()]].append(
						Vector3(x + rng.randf_range(-0.15, 0.15), lift, -13.0 + k * 1.0 + rng.randf_range(-0.2, 0.2)))
			var z: float = side * (13.4 + tier * 1.15)
			var width := 17.2 + tier * 2.3
			_box(Vector3(width, lift, 1.15), Vector3(0, lift / 2.0, z), shade)
			for k in int(width):
				var px := -width / 2.0 + 0.5 + k
				if side < 0 and absf(px) < 5.2 and tier < 2:
					continue
				if rng.randf() < 0.88:
					points[colours[rng.randi() % colours.size()]].append(
						Vector3(px + rng.randf_range(-0.2, 0.2), lift, z + rng.randf_range(-0.15, 0.15)))
	for side in [-1.0, 1.0]:
		var rim: float = 8.6 + TIERS * 1.15
		_box(Vector3(0.5, 4.2, 33), Vector3(side * rim, 2.1, 0), Palette.NIGHT.lightened(0.08))
		_box(Vector3(rim * 2 + 0.5, 4.2, 0.5), Vector3(0, 2.1, side * (13.4 + TIERS * 1.15)), Palette.NIGHT.lightened(0.08))
	for c in colours:
		var crowd := LilloCrowdView.new(LilloFigure.build(0.9, c, Palette.SKIN), LilloFigure.material(Palette.INK), 160)
		world.add_child(crowd)
		crowd.show_points(points[c])
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			_floodlight(Vector3(x * 13.6, 0, z * 18.6))


func _floodlight(at: Vector3) -> void:
	var pole := CylinderMesh.new()
	pole.top_radius = 0.18
	pole.bottom_radius = 0.3
	pole.height = 9.0
	_mesh(pole, at + Vector3(0, 4.5, 0), Color("3a3550"), world)
	var head := _box(Vector3(2.4, 1.2, 0.4), at + Vector3(0, 9.2, 0), Color("fff4c8"))
	head.look_at(Vector3(0, 0, 0))
	_glow(head, 2.2)


func _royal_box() -> void:
	_box(Vector3(9, 1.6, 2.4), Vector3(0, 0.8, -14.2), Color("6b3fa0"))
	_box(Vector3(9.4, 0.3, 2.8), Vector3(0, 1.7, -14.2), Palette.GOLD)
	var cup := CylinderMesh.new()
	cup.top_radius = 0.75
	cup.bottom_radius = 0.35
	cup.height = 1.2
	var trophy := _mesh(cup, Vector3(0, 2.7, -14.2), Palette.GOLD, world)
	trophy.material_override.metallic = 0.6
	trophy.material_override.roughness = 0.3
	_box(Vector3(0.9, 0.5, 0.9), Vector3(0, 1.95, -14.2), Palette.GOLD.darkened(0.2))
	var tear := SphereMesh.new()
	tear.radius = 0.28
	tear.height = 0.75
	_mesh(tear, Vector3(0.55, 2.6, -13.55), Color("53bdeb"), world)
	_box(Vector3(1.6, 0.8, 0.8), Vector3(5.8, 1.5, -13.4), Color("4a3a2a"))
	var reporter := MeshInstance3D.new()
	reporter.mesh = LilloFigure.build(1.0, Color("a791f5"), Palette.SKIN, Palette.NIGHT)
	reporter.material_override = LilloFigure.material(Palette.INK)
	reporter.position = Vector3(5.8, 1.85, -14.1)
	reporter.rotation.y = PI
	world.add_child(reporter)


## Both squads in rows by type, nearest the centre first: forwards, wingers, defenders, keeper;
## the injured lie on the touchline. `squads` is [the player's, the rival's]; `kits_` their body
## colours (Palette.kits()), or the last ones.
func show_squads(squads: Array, kits_ := []) -> void:
	if not kits_.is_empty():
		kits = kits_
	for child in squad_root.get_children():
		child.queue_free()
	nodes = [[], []]
	shares = [[], []]
	for view_side in 2:
		var sign := 1.0 if view_side == 0 else -1.0
		var squad: Array = squads[view_side]
		var placed := {}
		var depth := 2.2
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
				depth = maxf(depth, 9.2)
			if idx.is_empty():
				continue
			for k in idx.size():
				var x := (k - (idx.size() - 1) / 2.0) * 2.8
				placed[idx[k]] = _unit(squad[idx[k]], Vector3(x * sign, 0, depth * sign), view_side)
			depth += 2.3
		for i in squad.size():
			nodes[view_side].append(placed[i])
			shares[view_side].append(0.0 if squad[i].get("injured", false) else 1.0)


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
	bar.position = Vector3(0, height + 0.35, 0)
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
		var colour: Color = kits[side]
		var light := colour.get_luminance() > 0.45
		var shirt: Color = (colour.darkened(0.55) if light else colour.lightened(0.55)) if keeper else colour
		var shorts: Color = shirt.darkened(0.45) if shirt.get_luminance() > 0.3 else shirt.lightened(0.6)
		kit_materials[key] = Models.kit(shirt, shorts, shirt)
	return kit_materials[key]


## The type's short name over the unit's health bar, always facing the camera and never hidden,
## so type never rests on colour alone and reads on its own unit.
func _type_tag(type: String, node: Node3D) -> void:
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
	tag.position = Vector3(0, node.get_meta("height") + 0.85, 0)
	node.add_child(tag)


## A star's gold crown, floating over its head.
func _crown(height: float, node: Node3D) -> void:
	var crown := CylinderMesh.new()
	crown.top_radius = 0.32
	crown.bottom_radius = 0.24
	crown.height = 0.28
	var mesh := _mesh(crown, Vector3(0, height + 0.05, 0), Palette.GOLD, node)
	_glow(mesh, 0.5)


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
func _play(node: Node3D, clip: String, seconds := 0.0) -> void:
	if not node.has_meta("model"):
		return
	var player: AnimationPlayer = node.get_meta("model").get_meta("player")
	player.speed_scale = speed
	player.play(clip, 0.12)
	if seconds <= 0.0:
		player.queue("idle")
		return
	get_tree().create_timer(seconds / speed).timeout.connect(func() -> void:
		if is_instance_valid(player) and player.current_animation == clip:
			player.play("idle", 0.2))


## Every standing unit of view side `side` cheers.
func cheer(side: int) -> void:
	for node in nodes[side]:
		if not node.get_meta("down", false):
			_play(node, "jump")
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
	for tick in result["ticks"]:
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
					if e[5]:
						_fall(hit, not skipping)
					elif e[6]:
						_get_up(hit)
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
	await get_tree().create_timer(0.4 + (0.0 if skipping else BALL_SECONDS / speed)).timeout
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
	var ball := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.17
	sphere.height = 0.34
	ball.mesh = sphere
	ball.material_override = ball_material
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(ball)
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


func _fall(node: Node3D, animated: bool) -> void:
	if node.get_meta("down", false):
		return
	node.get_node("Bar").visible = false
	if animated:
		sound.emit("fall", randf_range(0.9, 1.1))
	node.set_meta("down", true)
	if animated:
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
	node.get_node("Bar").visible = true
	node.rotation.z = 0
	node.position.y = 0
	node.scale = Vector3.ONE
	node.get_node("Bar").visible = true
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		mesh.transparency = 0.0
