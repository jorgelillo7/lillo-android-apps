## Turns a gate into a small blackboard on two wooden legs: the same sign, number and colours, drawn in
## chalk. The number keeps its font, size and place.
class_name SummandosBoards
extends RefCounted

const GRAIN := preload("res://assets/desk/grain.png")

static var _legs: ArrayMesh


## Two flat posts with a tray for the chalk between them, under a sign `width` wide centred at `sign_y`.
static func legs(width: float, sign_y: float) -> ArrayMesh:
	if _legs:
		return _legs
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var post := BoxMesh.new()
	post.size = Vector3(0.24, sign_y + 0.45, 0.18)
	var foot := BoxMesh.new()
	foot.size = Vector3(0.34, 0.16, 0.7)
	for side in [-1.0, 1.0]:
		var x: float = side * (width * 0.5 - 0.08)
		tool.append_from(post, 0, Transform3D(Basis.IDENTITY, Vector3(x, post.size.y * 0.5, 0.06)))
		tool.append_from(foot, 0, Transform3D(Basis.IDENTITY, Vector3(x, 0.08, 0.06)))
	_legs = tool.commit()
	return _legs


static func wood(palette: Dictionary) -> StandardMaterial3D:
	var plank := StandardMaterial3D.new()
	plank.albedo_color = palette.board_wood
	plank.albedo_texture = GRAIN
	plank.uv1_scale = Vector3(0.6, 0.6, 1.0)
	plank.roughness = 0.8
	plank.emission_enabled = true
	plank.emission = palette.board_wood
	plank.emission_energy_multiplier = 0.45
	return plank


## The slate for a sign of `size` in `fill`.
static func slate(fill: Color, size: Vector2, palette: Dictionary) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/board.gdshader")
	paint.set_shader_parameter("fill", fill)
	paint.set_shader_parameter("wood", palette.board_wood)
	paint.set_shader_parameter("size", size)
	paint.set_shader_parameter("grain", GRAIN)
	return paint


## The specks over the letters of a sign of `size` in `fill`, in front of them.
static func specks(fill: Color, size: Vector2) -> MeshInstance3D:
	var over := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = size - Vector2(0.4, 0.4)
	over.mesh = quad
	over.rotation.y = PI
	over.position.z = -0.1
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/chalk.gdshader")
	paint.set_shader_parameter("fill", fill)
	paint.set_shader_parameter("size", quad.size)
	paint.render_priority = 2
	over.material_override = paint
	return over


static func floor_chalk(colour: Color, size: Vector2) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/chalk_floor.gdshader")
	paint.set_shader_parameter("colour", colour)
	paint.set_shader_parameter("size", size)
	paint.set_shader_parameter("grain", GRAIN)
	paint.render_priority = -5
	return paint
