## The desk world round the ruler deck, drawn with the designed soldiers: the paper it stands over
## (SummandosDeskPlain), a low sun (or moon), chunky clouds in two depths, and books, a pot of pencils
## and a mug on the horizon, all from
## assets/desk (tools/blender/desk.py). It travels with the camera, so it costs the same few draw calls
## for the whole run, and keeps clear of the HUD above and of the far gate signs in the middle.
class_name SummandosDesk
extends Node3D

const MODELS := "res://assets/desk/desk.glb"
const DISTANCE := 170.0
## Each landmark: where it stands (x to the screen's left, z ahead), its size and how far it turns.
const LANDMARKS := {"books": [Vector3(62, -2, 150), 15.0, 0.35], "pot": [Vector3(-58, -2, 145), 16.5, 0.2], "mug": [Vector3(-128, -2, 160), 19.0, 2.6]}
## Clouds as [model, x, height, size], the far and the near ones, and how fast each lot drifts, in metres a second.
const FAR_CLOUDS := [["cloud_c", 30, 38, 8.0], ["cloud_a", -34, 43, 7.0], ["cloud_b", 92, 47, 9.0], ["cloud_c", -96, 36, 9.0], ["cloud_c", 150, 34, 11.0], ["cloud_a", -160, 50, 11.0]]
const NEAR_CLOUDS := [["cloud_a", 64, 66, 14.0], ["cloud_c", -72, 58, 11.0], ["cloud_b", 4, 73, 9.0], ["cloud_c", 40, 108, 13.0], ["cloud_a", -38, 118, 15.0], ["cloud_a", 170, 62, 15.0], ["cloud_c", -180, 74, 14.0]]
const DRIFT := Vector2(0.5, 1.1)
const SUN_AT := Vector3(-26, 62, 200)
const SUN_SIZE := 92.0

var palette: Dictionary
var far: Node3D
var near: Node3D
var plain: SummandosDeskPlain


func _init(colours: Dictionary) -> void:
	palette = colours


func _ready() -> void:
	var meshes := meshes_of(MODELS)
	plain = SummandosDeskPlain.new(palette, meshes)
	plain.top_level = true
	add_child(plain)
	var disc := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * SUN_SIZE
	disc.mesh = quad
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://view/glow_disc.gdshader")
	glow.set_shader_parameter("disc", palette.sun_disc)
	glow.set_shader_parameter("halo", palette.sun_halo)
	# Behind everything else that is see-through.
	glow.render_priority = -10
	disc.material_override = glow
	disc.position = SUN_AT
	add_child(disc)
	far = _clouds(meshes, FAR_CLOUDS, DISTANCE + 12.0, 0.45)
	near = _clouds(meshes, NEAR_CLOUDS, DISTANCE, 0.05)
	for name: String in LANDMARKS:
		var what: Array = LANDMARKS[name]
		var piece := MeshInstance3D.new()
		piece.mesh = meshes[name]
		piece.material_override = _paint(Color.WHITE.lerp(palette.sun, 0.5), palette.desk_shade, palette.desk_haze)
		piece.position = what[0]
		piece.scale = Vector3.ONE * float(what[1])
		piece.rotation.y = PI + float(what[2])
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(piece)


func _process(delta: float) -> void:
	for lot: Array in [[far, DRIFT.x], [near, DRIFT.y]]:
		for cloud: Node3D in (lot[0] as Node3D).get_children():
			cloud.position.x = wrapf(cloud.position.x + float(lot[1]) * delta, -200.0, 200.0)


## The paint of the things on the desk, for one standing on the ruler.
func paint_things() -> ShaderMaterial:
	return plain.paint()


## Keeps the desk world ahead of the camera at `z`.
func follow(z: float) -> void:
	position.z = z
	plain.follow(z)


func _clouds(meshes: Dictionary, list: Array, away: float, haze: float) -> Node3D:
	var lot := Node3D.new()
	var paint := _paint(palette.cloud_lit, palette.cloud_shade, haze)
	for each: Array in list:
		var cloud := MeshInstance3D.new()
		cloud.mesh = meshes[each[0]]
		cloud.material_override = paint
		cloud.position = Vector3(each[1], each[2], away)
		cloud.scale = Vector3.ONE * float(each[3])
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lot.add_child(cloud)
	add_child(lot)
	return lot


func _paint(lit: Color, shade: Color, haze: float) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/desk_prop.gdshader")
	paint.set_shader_parameter("lit", lit)
	paint.set_shader_parameter("shade", shade)
	paint.set_shader_parameter("sky", palette.sky)
	paint.set_shader_parameter("haze", haze)
	return paint


## Every mesh in the model file at `path`, by name.
static func meshes_of(path: String) -> Dictionary:
	var meshes := {}
	var root: Node = (load(path) as PackedScene).instantiate()
	for part: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		meshes[String(part.name)] = part.mesh
	root.free()
	return meshes


## A copy of `mesh` with `colour` painted where the squad's goes (UV.x), for shaders that only read
## vertex colours.
static func painted(mesh: Mesh, colour: Color) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var paint := colour.srgb_to_linear()
	for i in colours.size():
		if uvs[i].x > 0.5:
			colours[i] = Color(colours[i].r * paint.r, colours[i].g * paint.g, colours[i].b * paint.b)
			uvs[i].x = 0.0
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result


## The deck's material: the ruler in the palette's wood.
static func ruler(palette: Dictionary) -> ShaderMaterial:
	var deck := ShaderMaterial.new()
	deck.shader = preload("res://view/ruler.gdshader")
	deck.set_shader_parameter("wood", palette.ruler)
	deck.set_shader_parameter("grain_dark", palette.ruler_grain)
	deck.set_shader_parameter("ink", palette.ruler_ink)
	deck.set_shader_parameter("rim", palette.ruler_rim)
	deck.set_shader_parameter("grain", preload("res://assets/desk/grain.png"))
	deck.set_shader_parameter("digits", preload("res://assets/desk/digits.png"))
	deck.set_shader_parameter("half_width", SummandosWorld.TRACK_WIDTH * 0.5)
	return deck
