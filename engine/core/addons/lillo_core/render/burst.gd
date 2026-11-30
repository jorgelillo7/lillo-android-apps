## An impact, cartoon style: a white flash that swells and fades, and a spray of small stars in
## `colour` that jump out and fall, all facing the camera. Frees itself when done.
class_name LilloBurst
extends Node3D

const SECONDS := 0.55


## A burst at `at` in `parent`'s space, `size` times the usual one (about half a metre across).
static func spawn(parent: Node3D, at: Vector3, colour: Color, size := 1.0) -> LilloBurst:
	var burst := LilloBurst.new()
	burst.position = at
	parent.add_child(burst)
	burst._flash(size)
	burst._stars(colour, size)
	burst.get_tree().create_timer(SECONDS).timeout.connect(burst.queue_free)
	return burst


func _flash(size: float) -> void:
	var flash := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 0.55 * size
	flash.mesh = quad
	flash.material_override = _sprite(Color(1, 1, 0.9))
	flash.material_override.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flash.scale = Vector3.ONE * 0.3
	add_child(flash)
	var tw := flash.create_tween().set_parallel()
	tw.tween_property(flash, "scale", Vector3.ONE * 1.2, 0.1).set_ease(Tween.EASE_OUT)
	tw.tween_property(flash, "transparency", 1.0, 0.12).set_delay(0.04)


func _stars(colour: Color, size: float) -> void:
	var stars := CPUParticles3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 0.14 * size
	stars.mesh = quad
	stars.material_override = _sprite(colour)
	stars.amount = 6
	stars.one_shot = true
	stars.explosiveness = 1.0
	stars.lifetime = SECONDS * 0.85
	stars.direction = Vector3.UP
	stars.spread = 70.0
	stars.initial_velocity_min = 2.0 * size
	stars.initial_velocity_max = 3.5 * size
	stars.gravity = Vector3(0, -14.0, 0)
	stars.angular_velocity_min = -360.0
	stars.angular_velocity_max = 360.0
	stars.scale_amount_min = 0.7
	stars.scale_amount_max = 1.3
	stars.emitting = true
	add_child(stars)


## A flat, unlit, camera-facing material of `colour` with a soft round edge.
static func _sprite(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = colour
	material.albedo_texture = _round()
	material.no_depth_test = true
	material.render_priority = 10
	return material


static var _dot: GradientTexture2D


static func _round() -> GradientTexture2D:
	if _dot:
		return _dot
	_dot = GradientTexture2D.new()
	_dot.fill = GradientTexture2D.FILL_RADIAL
	_dot.fill_from = Vector2(0.5, 0.5)
	_dot.fill_to = Vector2(1.0, 0.5)
	var ramp := Gradient.new()
	ramp.set_color(0, Color.WHITE)
	ramp.set_color(1, Color(1, 1, 1, 0))
	ramp.add_point(0.6, Color.WHITE)
	_dot.gradient = ramp
	return _dot
