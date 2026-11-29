extends SubViewportContainer
## The arena seen from above: pitch, tournament wall, a thin band of stands, the royal box with the
## crying cup and the reporter, and both squads in rows by type. Replays an asalto's event log.

const C := preload("res://game/catalog.gd")
const Palette := preload("res://game/palette.gd")

signal momentum(share_you: float, share_rival: float)
signal callout(text: String)

var world: Node3D
var squad_root: Node3D
## nodes[view side][squad index]; view side 0 is the player's (near the camera).
var nodes := [[], []]
var shares := [[], []]
var speed := 1.0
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
	env.environment.ambient_light_energy = 0.35
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-60, 30, 0)
	sun.light_energy = 1.1
	world.add_child(sun)
	var camera := Camera3D.new()
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = 44
	camera.position = Vector3(0, 24, 12.0)
	world.add_child(camera)
	camera.look_at(Vector3(0, 0, 2.6))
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
	_box(Vector3(15, 0.2, 24), Vector3(0, -0.1, 0), Palette.PITCH)
	for i in 6:
		_box(Vector3(15, 0.21, 2), Vector3(0, -0.095, -11 + i * 4 + 1), Palette.PITCH_LIGHT)
	_box(Vector3(14, 0.22, 0.12), Vector3(0, -0.09, 0), Color.WHITE)
	for side in [-1.0, 1.0]:
		_box(Vector3(14, 0.22, 0.12), Vector3(0, -0.09, side * 11.5), Color.WHITE)
		_box(Vector3(0.12, 0.22, 23), Vector3(side * 7, -0.09, 0), Color.WHITE)
		_box(Vector3(6, 0.22, 0.12), Vector3(0, -0.09, side * 8.5), Color.WHITE)
		_box(Vector3(0.12, 0.22, 3), Vector3(-3, -0.09, side * 10), Color.WHITE)
		_box(Vector3(0.12, 0.22, 3), Vector3(3, -0.09, side * 10), Color.WHITE)
	var ring := TorusMesh.new()
	ring.inner_radius = 1.9
	ring.outer_radius = 2.05
	_mesh(ring, Vector3.ZERO, Color.WHITE, world).scale = Vector3(1, 0.05, 1)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.6, 1.0, 25), Vector3(side * 7.8, 0.4, 0), Palette.STONE)
		_box(Vector3(16.2, 1.0, 0.6), Vector3(0, 0.4, side * 12.6), Palette.STONE)
		for k in 13:
			_box(Vector3(0.62, 0.45, 0.9), Vector3(side * 7.8, 1.1, -12 + k * 2), Palette.STONE_DARK)


func _stands() -> void:
	var colours := [Palette.YOU, Palette.RIVAL, Color("e5b33e"), Color("53bdeb"), Color("4cc38a"), Color("a791f5")]
	var points := {}
	for c in colours:
		points[c] = PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for side in [-1.0, 1.0]:
		_box(Vector3(1.2, 0.3, 25), Vector3(side * 8.9, 0.75, 0), Palette.STONE_DARK)
		for k in 22:
			var c = colours[rng.randi() % colours.size()]
			points[c].append(Vector3(side * 8.9 + rng.randf_range(-0.2, 0.2), 0.9, -11.5 + k * 1.1))
	for c in colours:
		var crowd := LilloCrowdView.new(LilloFigure.build(0.9, c, Palette.SKIN), LilloFigure.material(Palette.INK), 64)
		world.add_child(crowd)
		crowd.show_points(points[c])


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


## Both squads in rows by type, nearest the centre first: defenders, forwards, wingers, keeper;
## the injured lie on the touchline. `squads` is [the player's, the rival's].
func show_squads(squads: Array) -> void:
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
		for type in [C.DEF, C.FWD, C.WNG, C.GK]:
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
	var team: Color = Palette.YOU if view_side == 0 else Palette.RIVAL
	var body := team
	var node := MeshInstance3D.new()
	node.mesh = LilloFigure.build(height, body, Palette.SKIN, Palette.GOLD if star else Color(0, 0, 0, 0))
	node.material_override = LilloFigure.material(Palette.INK)
	node.position = at
	node.set_meta("type", u["type"])
	if view_side == 1:
		node.rotation.y = PI
	squad_root.add_child(node)
	var s := height / 2.0
	var type_colour: Color = Palette.TYPE[u["type"]]
	_disc(0.75 + 0.15 * u["level"], Vector3(0, 0.03, 0), type_colour if not star else Palette.GOLD, node)
	match u["type"]:
		C.DEF:
			_box(Vector3(1.0, 1.2, 0.16) * s, Vector3(0, 0.6 * s, -0.42 * s), type_colour.lightened(0.3), node)
		C.FWD:
			var lance := CylinderMesh.new()
			lance.top_radius = 0.03 * s
			lance.bottom_radius = 0.08 * s
			lance.height = 2.4 * s
			_mesh(lance, Vector3(0.45 * s, 0.9 * s, -0.6 * s), type_colour.lightened(0.4), node).rotation.x = -1.1
		C.WNG:
			var bow := TorusMesh.new()
			bow.inner_radius = 0.42 * s
			bow.outer_radius = 0.5 * s
			var b := _mesh(bow, Vector3(0.5 * s, 0.75 * s, -0.1 * s), type_colour.lightened(0.3), node)
			b.rotation.z = PI / 2
			b.scale = Vector3(1, 1, 0.5)
		C.GK:
			var glove := SphereMesh.new()
			glove.radius = 0.2 * s
			glove.height = 0.4 * s
			for side in [-1.0, 1.0]:
				_mesh(glove, Vector3(side * 0.55 * s, 0.75 * s, -0.1 * s), type_colour.lightened(0.3), node)
	var bar := Node3D.new()
	bar.name = "Bar"
	bar.position = Vector3(0, height + 0.35, 0)
	node.add_child(bar)
	_box(Vector3(1.3, 0.08, 0.22), Vector3.ZERO, Palette.INK, bar)
	var fill := _box(Vector3(1.24, 0.1, 0.18), Vector3.ZERO, Color("5fd86b"), bar)
	fill.name = "Fill"
	bar.visible = false
	if u.get("injured", false):
		node.rotation.z = PI / 2
		node.position.y = 0.45
		_box(Vector3(0.9, 0.25, 0.25), Vector3(0, height * 0.5, 0.6), Color("e23b3b"), node)
		_box(Vector3(0.25, 0.9, 0.25), Vector3(0, height * 0.5, 0.6), Color("e23b3b"), node)
	return node


## Plays `result` (Arena.simulate between [player, rival] with the player as `me`).
func replay(result: Dictionary, me: int, names: Dictionary) -> void:
	var view := [nodes[0], nodes[1]] if me == 0 else [nodes[1], nodes[0]]
	var share := [shares[0], shares[1]] if me == 0 else [shares[1], shares[0]]
	for side in 2:
		for node in view[side]:
			if node.rotation.z != 0.0:
				continue
			node.get_node("Bar").visible = true
			create_tween().tween_property(node, "position:z", node.position.z - signf(node.position.z) * 1.6, 0.8 / speed)
	if not skipping:
		await get_tree().create_timer(0.85 / speed).timeout
	var called := {}
	for tick in result["ticks"]:
		for e in tick:
			var attacker: Node3D = view[e[0]][e[1]]
			var target: Node3D = view[e[2]][e[3]]
			share[e[2]][e[3]] = e[7]
			_set_bar(target, e[7])
			if not skipping:
				_hit(attacker, target)
			if e[5]:
				_fall(target, not skipping)
			elif e[6]:
				_get_up(target)
			var ability: String = e[8]
			if ability != "" and not called.has([ability, e[0], e[1]]) and not called.has([ability, e[2], e[3]]):
				var who: Array = [e[2], e[3]] if ability in ["wall", "saves"] else [e[0], e[1]]
				called[[ability, who[0], who[1]]] = true
				var name: String = names.get(who, "")
				if name != "" and not skipping:
					callout.emit(_ability_text(ability, name))
		momentum.emit(_team_share(share[me]), _team_share(share[1 - me]))
		if not skipping:
			await get_tree().create_timer(0.38 / speed).timeout
	await get_tree().create_timer(0.4).timeout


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


func _hit(attacker: Node3D, target: Node3D) -> void:
	if attacker.get_meta("type") == C.WNG:
		var ball := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.24
		sphere.height = 0.48
		ball.mesh = sphere
		ball.material_override = _flat(Color.WHITE)
		world.add_child(ball)
		ball.position = attacker.position + Vector3(0, 1.0, 0)
		var tw := create_tween()
		tw.tween_property(ball, "position", target.position + Vector3(0, 1.0, 0), 0.25 / speed)
		tw.tween_callback(ball.queue_free)
		return
	var from := attacker.position
	var tw := create_tween()
	tw.tween_property(attacker, "position", from.lerp(target.position, 0.35), 0.12 / speed)
	tw.tween_property(attacker, "position", from, 0.14 / speed)


func _fall(node: Node3D, animated: bool) -> void:
	node.get_node("Bar").visible = false
	if animated:
		var tw := create_tween()
		tw.tween_property(node, "rotation:z", PI / 2, 0.25 / speed)
		tw.parallel().tween_property(node, "position:y", 0.3, 0.25 / speed)
		tw.parallel().tween_property(node, "scale", Vector3.ONE * 0.6, 0.25 / speed)
	else:
		node.rotation.z = PI / 2
		node.position.y = 0.3
		node.scale = Vector3.ONE * 0.6
	for mesh in node.find_children("*", "MeshInstance3D", true, false) + [node]:
		mesh.transparency = 0.7


func _get_up(node: Node3D) -> void:
	node.rotation.z = 0
	node.position.y = 0
	node.scale = Vector3.ONE
	node.get_node("Bar").visible = true
	for mesh in node.find_children("*", "MeshInstance3D", true, false) + [node]:
		mesh.transparency = 0.0
