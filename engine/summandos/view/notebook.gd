## The notebook's standing page: what a child drew on it in crayon, with a sun (or moon) and clouds cut out
## of paper and hung in front, the spiral where it meets the page below, and the drawings that pop up on
## both sides of the ruler as the squad comes near. All of it but the pages is two MultiMeshes and one sheet of
## drawings (assets/desk, tools/art/doodles.py).
class_name SummandosNotebook
extends Node3D

## The drawings in cutouts.png, in its order, COLUMNS to a row.
const CARDS := ["tree", "flower", "house", "cat", "rocket", "star", "snail", "boat", "cloud_a", "cloud_b", "sun", "moon"]
const COLUMNS := 4
const ROWS := 3
const DISTANCE := 172.0
## The standing page, in metres; its drawing repeats every DRAWING_WIDE of them.
const PAGE := Vector2(560, 150)
const DRAWING_WIDE := 250.0
const COILS := 45
const COIL_EVERY := 9.0
## What hangs before the page: its card (sky means sun or moon), x to the screen's left, height and size.
const HUNG := [["sky", -29, 42, 27.0], ["cloud_a", 34, 45, 25.0], ["cloud_b", 1, 60, 17.0], ["cloud_b", 58, 64, 26.0], ["cloud_a", -57, 62, 25.0],
	["cloud_a", 100, 44, 28.0], ["cloud_b", -98, 42, 28.0], ["cloud_b", 150, 60, 28.0], ["cloud_a", -146, 58, 30.0], ["cloud_a", -12, 88, 24.0], ["cloud_b", 40, 92, 24.0]]
## The drawings that pop up beside the ruler: one on each side every CARD_EVERY metres, in tiles.
const CARD_EVERY := 11.0
const PER_TILE := 8
const TILES := 3
const NEAR := 10.5
const FAR := 19.0

var popups: MultiMeshInstance3D
var ahead := Node3D.new()
## Where each of `popups` stands, in its own tiles.
var stands: Array[Transform3D] = []


func _init(palette: Dictionary, coil: Mesh) -> void:
	add_child(ahead)
	var page := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = PAGE
	page.mesh = quad
	page.position = Vector3(0, PAGE.y * 0.5 - SummandosDeskPlain.DROP, DISTANCE + 6.0)
	page.rotation.y = PI
	var drawn := ShaderMaterial.new()
	drawn.shader = preload("res://view/notebook_page.gdshader")
	drawn.set_shader_parameter("drawing", preload("res://assets/desk/drawing.png"))
	drawn.set_shader_parameter("paper", palette.paper)
	drawn.set_shader_parameter("line", palette.paper_line)
	drawn.set_shader_parameter("wax", palette.wax)
	drawn.set_shader_parameter("size", PAGE)
	drawn.set_shader_parameter("wide", DRAWING_WIDE)
	page.material_override = drawn
	_quiet(page)
	ahead.add_child(page)
	var rings: Array[Transform3D] = []
	for i in COILS:
		rings.append(Transform3D(Basis.from_scale(Vector3(9, 8, 8)), Vector3((i - (COILS - 1) * 0.5) * COIL_EVERY, -SummandosDeskPlain.DROP - 0.6, DISTANCE + 3.0)))
	var metal := StandardMaterial3D.new()
	metal.vertex_color_use_as_albedo = true
	metal.vertex_color_is_srgb = false
	metal.albedo_color = palette.coil
	metal.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	metal.disable_fog = true
	ahead.add_child(_many(coil, rings, [], metal))
	ahead.add_child(_hung(palette))
	popups = _popups(palette)
	add_child(popups)


func follow(z: float) -> void:
	ahead.position.z = z
	var tile := PER_TILE * CARD_EVERY
	popups.position.z = floorf(z / tile) * tile


func _hung(palette: Dictionary) -> MultiMeshInstance3D:
	var places: Array[Transform3D] = []
	var looks: Array[Color] = []
	for shadow in [true, false]:
		for i in HUNG.size():
			var what: Array = HUNG[i]
			var name: String = palette.sky_card if what[0] == "sky" else what[0]
			var at := Vector3(what[1], what[2], DISTANCE)
			if shadow:
				at += Vector3(-1.6, -2.2, 3.0)
			places.append(Transform3D(Basis.from_scale(Vector3.ONE * float(what[3])), at))
			looks.append(Color(CARDS.find(name), 1.0 if shadow else 0.5 if what[0] == "sky" else 0.0, i * 0.37, 0.0))
	return _many(_card(), places, looks, _paint(palette))


func _popups(palette: Dictionary) -> MultiMeshInstance3D:
	var random := RandomNumberGenerator.new()
	random.seed = 8
	var places: Array[Transform3D] = []
	var looks: Array[Color] = []
	var standing := CARDS.find("cloud_a")
	for t in TILES:
		random.seed = 8
		for i in PER_TILE:
			for side in [-1.0, 1.0]:
				var card: int = (i * 3 + (0 if side < 0.0 else 4) + random.randi_range(0, 1)) % standing
				var size := random.randf_range(4.6, 6.4)
				var at := Vector3(side * lerpf(NEAR, FAR, random.randf()), -SummandosDeskPlain.DROP, (t * PER_TILE + i + random.randf_range(0.1, 0.8)) * CARD_EVERY)
				places.append(Transform3D(Basis(Vector3.UP, side * random.randf_range(0.0, 0.35)).scaled(Vector3.ONE * size), at))
				looks.append(Color(card, 0.0, random.randf(), 1.0))
	stands = places
	return _many(_card(), places, looks, _paint(palette))


func _paint(palette: Dictionary) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/cutout.gdshader")
	paint.set_shader_parameter("drawings", preload("res://assets/desk/cutouts.png"))
	paint.set_shader_parameter("cells", Vector2(COLUMNS, ROWS))
	paint.set_shader_parameter("card", palette.card)
	paint.set_shader_parameter("paper", palette.paper)
	paint.set_shader_parameter("shadow", Color(palette.paper).darkened(0.16))
	return paint


## A card 1 across standing on its lower edge, its drawing the right way round for the camera.
func _card() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0.5, 0, 0), Vector3(-0.5, 0, 0), Vector3(-0.5, 1, 0), Vector3(0.5, 1, 0)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _many(mesh: Mesh, places: Array[Transform3D], looks: Array[Color], paint: Material) -> MultiMeshInstance3D:
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.mesh = mesh
	many.instance_count = places.size()
	for i in places.size():
		many.set_instance_transform(i, places[i])
		many.set_instance_custom_data(i, looks[i] if i < looks.size() else Color.WHITE)
	var node := MultiMeshInstance3D.new()
	node.multimesh = many
	node.material_override = paint
	_quiet(node)
	return node


func _quiet(node: GeometryInstance3D) -> void:
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
