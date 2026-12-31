## The world round the ruler deck: the ruler lies across an open
## notebook. SummandosDeskPlain is the page below with the things lying on it; SummandosNotebook the page
## standing behind, the spiral between them and the drawings that pop up beside the ruler. It travels
## with the camera, so it costs the same few draw calls for the whole run.
class_name SummandosDesk
extends Node3D

const MODELS := "res://assets/desk/desk.glb"

var palette: Dictionary
var plain: SummandosDeskPlain
## Seconds the world has been going: what its shaders move by, so that a paused run stands still.
var clock := 0.0
var notebook: SummandosNotebook


func _init(colours: Dictionary) -> void:
	palette = colours
	var meshes := meshes_of(MODELS)
	plain = SummandosDeskPlain.new(palette, meshes)
	add_child(plain)
	notebook = SummandosNotebook.new(palette)
	add_child(notebook)


func _process(delta: float) -> void:
	clock = fmod(clock + delta, 3600.0)
	RenderingServer.global_shader_parameter_set(&"clock", clock)


## The paint of the things on the desk, for one standing on the ruler.
func paint_things() -> ShaderMaterial:
	return plain.paint()


## Keeps the notebook round the camera at `z`.
func follow(z: float) -> void:
	plain.follow(z)
	notebook.follow(z)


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


## `mesh` inside a dark shell `width` thick seen only round its edge: an outline that costs no draw call,
## for small things that must stand off whatever is behind them.
static func rimmed(mesh: Mesh, width: float, colour: Color) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var faces: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	# Corners of the same point must move together, or the shell opens at every sharp edge.
	var out := {}
	for i in at.size():
		var key := at[i].snappedf(0.001)
		out[key] = out.get(key, Vector3.ZERO) + normals[i]
	var count := at.size()
	var paint := colour.srgb_to_linear()
	for i in count:
		var away := (out[at[i].snappedf(0.001)] as Vector3).normalized()
		at.append(at[i] + away * width)
		normals.append(away)
		colours.append(paint)
		uvs.append(Vector2.ZERO)
	for i in range(0, faces.size(), 3):
		faces.append_array([count + faces[i], count + faces[i + 2], count + faces[i + 1]])
	var shelled := []
	shelled.resize(Mesh.ARRAY_MAX)
	shelled[Mesh.ARRAY_VERTEX] = at
	shelled[Mesh.ARRAY_NORMAL] = normals
	shelled[Mesh.ARRAY_COLOR] = colours
	shelled[Mesh.ARRAY_TEX_UV] = uvs
	shelled[Mesh.ARRAY_INDEX] = faces
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, shelled)
	return result


## The deck's material: the ruler in the palette's wood, or its steel.
static func ruler(palette: Dictionary) -> ShaderMaterial:
	var deck := ShaderMaterial.new()
	deck.shader = preload("res://view/ruler.gdshader")
	deck.set_shader_parameter("wood", palette.ruler)
	deck.set_shader_parameter("grain_dark", palette.ruler_grain)
	deck.set_shader_parameter("steel", 1.0 if palette.get("steel", false) else 0.0)
	deck.set_shader_parameter("ink", palette.ruler_ink)
	deck.set_shader_parameter("rim", palette.ruler_rim)
	deck.set_shader_parameter("grain", preload("res://assets/desk/grain.png"))
	deck.set_shader_parameter("digits", preload("res://assets/desk/digits.png"))
	deck.set_shader_parameter("half_width", SummandosWorld.TRACK_WIDTH * 0.5)
	return deck
