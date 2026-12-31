## The teacher's word on a finished level, in red pen: a little crooked, with a stroke under it.
class_name SummandosMark
extends Control

var pen: Color
var text := "":
	set(value):
		text = value
		queue_redraw()


func _init(colour: Color) -> void:
	pen = colour
	custom_minimum_size = Vector2(0, 50)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var font := SummandosWorld.gate_font()
	var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 42).x
	draw_set_transform(size * 0.5, -0.06)
	draw_string(font, Vector2(-wide * 0.5, 10), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 42, pen)
	var stroke := PackedVector2Array()
	for i in 21:
		stroke.append(Vector2(lerpf(-wide * 0.55, wide * 0.55, i / 20.0), 22 + 4.0 * sin(i * 0.55)))
	draw_polyline(stroke, pen, 4.0, true)
	draw_set_transform(Vector2.ZERO)
