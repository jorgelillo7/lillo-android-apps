## A ribbon through the last places of something moving (a ball, a ghost): flat on the ground,
## narrowing and fading towards its tail, each point coloured by `colour_at` (0 at the head, 1 at
## the tail; the colour's alpha is multiplied by the fade). Unlit and shadowless.
class_name LilloRibbonTrail
extends MeshInstance3D

## Places kept, and how far the head moves before a new one is kept (metres).
var length := 20
var spacing := 0.06
## The colour along the ribbon: `func(f: float) -> Color`, f from 0 (head) to 1 (tail).
var colour_at: Callable = func(_f: float) -> Color: return Color.WHITE

var _places: Array[Vector3] = []
var _mesh := ImmediateMesh.new()


func _init() -> void:
	mesh = _mesh
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Forgets the places kept (after a jump: a ball brought back to its last shot).
func clear() -> void:
	_places.clear()
	_mesh.clear_surfaces()


## Moves the head to `head` and redraws: `width` (metres each side) and `alpha` at the head, both
## shrinking to nothing at the tail. Nothing is drawn while `alpha` is about 0. Returns the vertices
## drawn.
func draw(head: Vector3, width: float, alpha: float) -> int:
	if _places.is_empty() or _places[0].distance_to(head) > spacing:
		_places.push_front(head)
		if _places.size() > length:
			_places.pop_back()
	_mesh.clear_surfaces()
	if alpha <= 0.01 or _places.size() < 2:
		return 0
	var points: Array[Vector3] = [head]
	points.append_array(_places.slice(1))
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in points.size():
		var next: Vector3 = points[mini(i + 1, points.size() - 1)]
		var back: Vector3 = points[maxi(i - 1, 0)]
		var along := back - next
		along.y = 0.0
		var side := Vector3(-along.z, 0, along.x).normalized() if along.length() > 0.001 else Vector3.RIGHT
		var f := float(i) / (points.size() - 1)
		var fade := 1.0 - f
		var colour: Color = colour_at.call(f)
		colour.a *= alpha * fade
		var half := width * sqrt(fade)
		_mesh.surface_set_color(colour)
		_mesh.surface_add_vertex(points[i] + side * half)
		_mesh.surface_set_color(colour)
		_mesh.surface_add_vertex(points[i] - side * half)
	_mesh.surface_end()
	return points.size() * 2


## A rainbow along the ribbon, moving with `time` (seconds): a ready `colour_at`.
static func rainbow(time_of: Callable, saturation := 0.75, value := 1.0) -> Callable:
	return func(f: float) -> Color: return Color.from_hsv(fposmod(f * 0.9 - float(time_of.call()) * 0.6, 1.0), saturation, value)


## From `head` to `tail` along the ribbon: a ready `colour_at`.
static func blend(head: Color, tail: Color) -> Callable:
	return func(f: float) -> Color: return head.lerp(tail, f)
