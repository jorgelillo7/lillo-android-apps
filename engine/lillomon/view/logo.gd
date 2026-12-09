class_name LillomonLogo
extends Control
## The game's name in bouncing letters, each in its own colour, with a dark edge and a shadow.

const TILT := 0.07
const BOUNCE := 0.07
const EDGE := 0.2
const SHADOW := Vector2(0.0, 0.09)

var words := ""
var letter_size := 110


func _init(text: String, font_size: int) -> void:
	words = text
	letter_size = font_size
	var font: Font = LilloTheme.TITLE_FONT
	custom_minimum_size = Vector2(font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size).x,
		letter_size * (1.2 + BOUNCE * 2.0))
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER


func _draw() -> void:
	var font: Font = LilloTheme.TITLE_FONT
	var edge := int(letter_size * EDGE)
	var x := (size.x - custom_minimum_size.x) / 2.0
	var base := letter_size * (0.95 + BOUNCE)
	# Edges first and faces after, so no letter's edge covers its neighbour's face.
	for face in [false, true]:
		var at := x
		for i in words.length():
			var letter := words[i]
			var wide := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size).x
			var up := -1.0 if i % 2 == 0 else 1.0
			draw_set_transform(Vector2(at + wide / 2.0, base + up * BOUNCE * letter_size), up * TILT)
			var spot := Vector2(-wide / 2.0, 0)
			if face:
				draw_string(font, spot, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size,
					LillomonPalette.LOGO[i % LillomonPalette.LOGO.size()])
			else:
				draw_string_outline(font, spot + SHADOW * letter_size, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size, edge, LillomonPalette.INK)
				draw_string_outline(font, spot, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size, edge, LillomonPalette.INK)
				draw_string_outline(font, spot, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size, edge / 3, LillomonPalette.PAPER)
			at += wide
	draw_set_transform(Vector2.ZERO)
