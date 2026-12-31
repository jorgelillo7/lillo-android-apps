## Things that fly for a moment, hundreds in one draw call: ink drops, shavings, shots, splats, puffs. Each
## is thrown once with throw(); the shader moves it from then on, so it costs nothing per frame. When all
## `capacity` are in the air the oldest gives its place.
class_name SummandosBits
extends MultiMeshInstance3D

enum Solid { TUMBLE, SHOT, SQUASH }
enum Soft { SPLAT, PUFF, STROKE, STAR }

var clock := 0.0
var thrown := 0
var _paint: ShaderMaterial


## `solid` ones are copies of `mesh`, painted by its vertex colours.
static func solid(mesh: Mesh, flight: Solid, capacity: int, palette: Dictionary) -> SummandosBits:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/bits.gdshader")
	paint.set_shader_parameter("flight", flight)
	var light := SummandosSoldiers.light(palette)
	paint.set_shader_parameter("lit", light)
	paint.set_shader_parameter("shade", light * Color(0.62, 0.5, 0.66))
	return SummandosBits.new(mesh, paint, capacity)


static func soft(look: Soft, capacity: int) -> SummandosBits:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://view/bits_soft.gdshader")
	paint.set_shader_parameter("look", look)
	return SummandosBits.new(QuadMesh.new(), paint, capacity)


func _init(mesh: Mesh, paint: ShaderMaterial, capacity: int) -> void:
	_paint = paint
	material_override = paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = true
	many.use_colors = true
	many.mesh = mesh
	many.instance_count = capacity
	multimesh = many
	# Their transforms are flights, not places: Godot must not judge from them what is in view.
	custom_aabb = AABB(Vector3(-1e4, -1e3, -1e4), Vector3(2e4, 2e3, 2e4))
	clear()


## The dark edge of a streak or a star.
func paint_edge(colour: Color) -> void:
	_paint.set_shader_parameter("edge", colour)


## Takes everything out of the air.
func clear() -> void:
	thrown = 0
	multimesh.visible_instance_count = 0


## Lets `delta` seconds pass.
func pass_time(delta: float) -> void:
	clock += delta
	_paint.set_shader_parameter("clock", clock)


## Throws one from `from` at `speed` (metres a second), `size` big, for `life` seconds, `wait` seconds from
## now. `fall` is its gravity and `spin` its turning; `last` is column 2 of the shader's flight.
func throw(from: Vector3, speed: Vector3, size: float, life: float, colour := Color.WHITE, fall := 0.0, spin := 0.0,
		last := Vector3(0.04, 0, 0), wait := 0.0) -> void:
	var i := thrown % multimesh.instance_count
	thrown += 1
	multimesh.set_instance_transform(i, Transform3D(Basis(speed, Vector3(size, fall, spin), last), from))
	multimesh.set_instance_custom_data(i, Color(clock + wait, life, randf(), 0.0))
	multimesh.set_instance_color(i, colour.srgb_to_linear())
	multimesh.visible_instance_count = mini(thrown, multimesh.instance_count)
