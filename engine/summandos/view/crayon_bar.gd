## A bar drawn as a crayon lying in a groove: its length is what is left (a boss's health, which wears it
## down) or what is done (the way through a level).
class_name SummandosCrayonBar
extends ProgressBar

var colour: Color:
	set(value):
		colour = value
		queue_redraw()


func _init(size: Vector2, wax: Color) -> void:
	max_value = 1.0
	step = 0.0
	show_percentage = false
	custom_minimum_size = size
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	colour = wax
	for part in ["background", "fill"]:
		add_theme_stylebox_override(part, StyleBoxEmpty.new())


func _draw() -> void:
	var tall := size.y
	var ink := SummandosStationery.INK
	var groove := StyleBoxFlat.new()
	groove.bg_color = Color(ink, 0.16)
	groove.set_corner_radius_all(int(tall * 0.3))
	draw_style_box(groove, Rect2(Vector2.ZERO, size))
	if value <= 0.0:
		return
	var tip := tall * 0.8
	var end := maxf(tip + tall * 0.5, size.x * value)
	var neck := end - tip
	var outline := PackedVector2Array([Vector2(0, 0), Vector2(neck, 0), Vector2(neck, tall * 0.16), Vector2(end, tall * 0.4),
		Vector2(end, tall * 0.6), Vector2(neck, tall * 0.84), Vector2(neck, tall), Vector2(0, tall)])
	draw_colored_polygon(outline, colour)
	draw_rect(Rect2(0, tall * 0.14, neck, tall * 0.2), Color(1, 1, 1, 0.4))
	var band := tall * 0.22
	if neck > tall * 1.6:
		for x in [tall * 0.3, neck - tall * 0.5]:
			draw_rect(Rect2(x, 0, band, tall), Color(ink, 0.75))
	outline.append(outline[0])
	draw_polyline(outline, ink, 3.0, true)
