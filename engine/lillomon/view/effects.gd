## What a fight shows when something happens: each element's attack, numbers, flashes and shakes.
class_name LillomonEffects
extends RefCounted

## element -> the colours its particles go through.
const COLOURS := {
	"fuego": [Color("fff2a0"), Color("ffb030"), Color("e2553a"), Color(0.6, 0.1, 0.1, 0.0)],
	"agua": [Color("ffffff"), Color("9fd8ff"), Color("3f8fd8"), Color(0.2, 0.4, 0.8, 0.0)],
	"planta": [Color("d8f08a"), Color("7ed05a"), Color("3f8f4a"), Color(0.2, 0.4, 0.2, 0.0)],
	"viento": [Color("ffffff"), Color("d8f0f8"), Color("9fd0e0"), Color(0.8, 0.9, 1.0, 0.0)],
	"neutral": [Color("ffffff"), Color("ffe9b0"), Color("d8a060"), Color(0.8, 0.6, 0.3, 0.0)],
	"roca": [Color("e8e0d0"), Color("b8a890"), Color("807058"), Color(0.4, 0.35, 0.3, 0.0)],
	"rayo": [Color("ffffff"), Color("fff080"), Color("f0b020"), Color(1.0, 0.8, 0.2, 0.0)],
	"metal": [Color("ffffff"), Color("c8d0e0"), Color("7f8ca3"), Color(0.4, 0.45, 0.55, 0.0)],
	"tierra": [Color("c8a070"), Color("8f6a48"), Color("5f4530"), Color(0.3, 0.2, 0.1, 0.0)],
	"luz": [Color("ffffff"), Color("fff8c0"), Color("f0d060"), Color(1.0, 0.9, 0.5, 0.0)],
	"oscuridad": [Color("c0a8f0"), Color("7a60b8"), Color("3a2a60"), Color(0.2, 0.1, 0.3, 0.0)],
}


static func _ramp(element: String) -> Gradient:
	var gradient := Gradient.new()
	var colours: Array = COLOURS[element]
	gradient.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	gradient.colors = PackedColorArray(colours)
	return gradient


static func _particles(element: String, amount: int, life: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = amount
	p.lifetime = life
	p.color_ramp = _ramp(element)
	p.scale_amount_min = 6.0
	p.scale_amount_max = 14.0
	p.local_coords = false
	p.z_index = 5
	return p


## The attack of `element` flying from `from` to `to` (positions inside `parent`), then bursting
## there. Returns once it lands.
static func attack(parent: Control, element: String, from: Vector2, to: Vector2) -> void:
	var trail := _particles(element, 28, 0.35)
	trail.position = from
	trail.spread = 180.0
	trail.gravity = Vector2.ZERO
	trail.initial_velocity_min = 20.0
	trail.initial_velocity_max = 90.0
	if element == "viento":
		trail.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		trail.emission_rect_extents = Vector2(10, 90)
	parent.add_child(trail)
	var flight := parent.create_tween()
	flight.tween_property(trail, "position", to, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await flight.finished
	trail.emitting = false
	parent.get_tree().create_timer(0.5).timeout.connect(trail.queue_free)
	burst(parent, element, to)


## A burst of `element` at `at`.
static func burst(parent: Control, element: String, at: Vector2, amount := 46) -> void:
	var p := _particles(element, amount, 0.6)
	p.position = at
	p.one_shot = true
	p.explosiveness = 0.9
	p.spread = 180.0
	p.initial_velocity_min = 160.0
	p.initial_velocity_max = 420.0
	p.gravity = Vector2(0, 500)
	p.damping_min = 100.0
	p.damping_max = 300.0
	match element:
		"fuego":
			p.direction = Vector2.UP
			p.spread = 50.0
			p.gravity = Vector2(0, -500)
		"agua":
			p.direction = Vector2.UP
			p.spread = 70.0
			p.gravity = Vector2(0, 1300)
		"planta":
			p.angular_velocity_min = -400.0
			p.angular_velocity_max = 400.0
		"viento":
			p.gravity = Vector2.ZERO
			p.initial_velocity_max = 600.0
	parent.add_child(p)
	p.emitting = true
	parent.get_tree().create_timer(1.2).timeout.connect(p.queue_free)


## A number rising from `at` and fading.
static func number(parent: Control, at: Vector2, words: String, colour: Color) -> void:
	var label := LillomonWidgets.text(words, 54, colour, true)
	label.add_theme_constant_override("outline_size", 12)
	label.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	label.position = at
	label.z_index = 6
	parent.add_child(label)
	var tween := parent.create_tween()
	tween.tween_property(label, "position", at + Vector2(0, -90), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.7).set_delay(0.3)
	tween.tween_callback(label.queue_free)


## Blinks `node` like something that has just been hit.
static func blink(node: CanvasItem, times := 3) -> void:
	var tween := node.create_tween()
	for i in times:
		tween.tween_property(node, "modulate:a", 0.15, 0.05)
		tween.tween_property(node, "modulate:a", 1.0, 0.05)


## Shakes `node` round where it is, `strength` pixels.
static func shake(node: Control, strength := 14.0) -> void:
	var home := node.position
	var tween := node.create_tween()
	for i in 6:
		tween.tween_property(node, "position", home + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength, 0.035)
	tween.tween_property(node, "position", home, 0.035)
