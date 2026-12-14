class_name LillomonLogo
extends Control
## The game's name as a block of capitals: a warm face on a deep slab, edged in ink, the letters
## stepping up and down by whole pixels like a row of tiles.

## All as shares of the letter size.
const DEPTH := 0.1
const EDGE := 0.14
const STEP := 0.04
const GAP := 0.03

var words := ""
var letter_size := 110


func _init(text: String, font_size: int) -> void:
	words = text.to_upper()
	letter_size = font_size
	var font: Font = LillomonFonts.logo()
	var wide := 0.0
	for letter in words:
		wide += font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size).x + GAP * letter_size
	custom_minimum_size = Vector2(wide + EDGE * letter_size, letter_size * (1.05 + DEPTH + STEP * 2.0 + EDGE))
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER


func _draw() -> void:
	var font: Font = LillomonFonts.logo()
	var edge := int(letter_size * EDGE)
	var deep := int(letter_size * DEPTH)
	var base := letter_size * (0.9 + STEP) + edge / 2.0
	# Ink first, the slab next and the faces last, so no letter's edge covers its neighbour.
	for layer in ["ink", "slab", "face"]:
		var at := (size.x - custom_minimum_size.x) / 2.0 + edge / 2.0
		for i in words.length():
			var letter := words[i]
			var wide := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size).x
			var spot := Vector2(at, base + (STEP * letter_size if i % 2 == 1 else -STEP * letter_size)).round()
			match layer:
				"ink":
					for down in range(0, deep + 1, 2):
						draw_string_outline(font, spot + Vector2(0, down), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size, edge, LillomonPalette.INK)
				"slab":
					for down in range(deep, 0, -1):
						draw_string(font, spot + Vector2(0, down), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size, LillomonPalette.LOGO_SLAB)
				"face":
					draw_string(font, spot, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size, LillomonPalette.LOGO_SHINE)
					draw_string(font, spot + Vector2(0, maxi(3, edge / 4)), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size, LillomonPalette.LOGO_FACE)
			at += wide + GAP * letter_size
