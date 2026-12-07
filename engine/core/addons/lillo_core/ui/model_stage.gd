## A little 3D stage for menus: one character (already built and animating) in its own world,
## lit and framed, drawn on a transparent background so it can stand in a corner of a 2D screen.
## It renders at the pixels it covers on the screen (after the window's stretch and its own
## scale) with multisampling, so edges and outlines stay smooth on a big screen.
class_name LilloModelStage
extends Control

var viewport: SubViewport
## The outline's thickness in layout pixels (0 leaves the materials' own width): it then keeps the
## same weight against the 2D screen whatever the stage renders at.
var outline_width := 0.0
var _outlined_at := Vector2i.ZERO


## `character` stands on y = 0 and is about `height` metres tall; `turn` is its yaw in radians
## (0 faces the camera when the model faces +z). `pixels` is its size in the 2D layout.
func _init(character: Node3D, height: float, pixels: Vector2i, turn := 0.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(pixels)
	size = Vector2(pixels)
	viewport = SubViewport.new()
	viewport.size = pixels
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(viewport)
	character.rotation.y = turn
	viewport.add_child(character)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 30, 0)
	viewport.add_child(sun)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.7
	environment.environment = env
	viewport.add_child(environment)
	var camera := Camera3D.new()
	camera.fov = 30.0
	camera.position = Vector3(0, height * 0.55, height * 2.3)
	viewport.add_child(camera)
	camera.look_at.call_deferred(Vector3(0, height * 0.5, 0))


func _process(_delta: float) -> void:
	var on_screen := (get_viewport().get_final_transform() * get_global_transform_with_canvas()).get_scale()
	var wanted := Vector2i((size * on_screen.abs()).round()).clamp(Vector2i.ONE, Vector2i(2048, 2048))
	if wanted != viewport.size:
		viewport.size = wanted
	if outline_width > 0.0 and wanted != _outlined_at:
		_outlined_at = wanted
		_set_outline(outline_width * wanted.x / maxf(1.0, size.x))


func _set_outline(pixels: float) -> void:
	for part: MeshInstance3D in viewport.find_children("*", "MeshInstance3D", true, false):
		var material := part.material_override
		var rim := material.next_pass as ShaderMaterial if material else null
		if rim:
			rim.set_shader_parameter("width", pixels)


func _draw() -> void:
	draw_texture_rect(viewport.get_texture(), Rect2(Vector2.ZERO, size), false)
