## The game's name cut out of coloured paper, a letter of each colour and none quite straight. It draws
## the text of the label it is put in, at that label's size, in place of the label's own letters.
class_name SummandosLetters
extends Control

var label: Label
var colours: Array
var edge: Color


static func over(title: Label, crayons: Array, outline: Color) -> void:
	var letters := SummandosLetters.new()
	letters.label = title
	letters.colours = crayons
	letters.edge = outline
	letters.mouse_filter = Control.MOUSE_FILTER_IGNORE
	letters.set_anchors_preset(Control.PRESET_FULL_RECT)
	title.self_modulate.a = 0.0
	title.add_child(letters)
	title.draw.connect(letters.queue_redraw)


func _draw() -> void:
	var font := label.get_theme_font("font")
	var size_now := label.get_theme_font_size("font_size")
	var wide := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_now).x
	var at := (size.x - wide) * 0.5
	var base := size.y * 0.5 + (font.get_ascent(size_now) - font.get_descent(size_now)) * 0.5
	for pass_number in 3:
		var x := at
		for i in label.text.length():
			var letter := label.text[i]
			var step := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size_now).x
			var lean := 0.07 * sin(i * 2.4 + 0.6)
			var lift := size_now * 0.035 * cos(i * 2.0)
			draw_set_transform(Vector2(x + step * 0.5, base + lift + (size_now * 0.06 if pass_number == 0 else 0.0)), lean)
			var from := Vector2(-step * 0.5, 0)
			if pass_number == 0:
				draw_string_outline(font, from, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size_now, int(size_now * 0.3), edge)
			elif pass_number == 1:
				draw_string_outline(font, from, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size_now, int(size_now * 0.22), Color.WHITE)
			else:
				draw_string(font, from, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size_now, colours[i % colours.size()])
			x += step
	draw_set_transform(Vector2.ZERO)
