extends GutTest
## The race clock's plate: its digits stay inside it, whatever the time and the look.


func test_the_clock_digits_sit_inside_their_plate() -> void:
	for look in MinigolfPalette.NAMES:
		var plate := MinigolfUi.clock_plate(MinigolfPalette.named(look))
		add_child_autofree(plate)
		var label: Label = plate.get_child(0)
		var style: StyleBoxFlat = plate.get_theme_stylebox("panel")
		for text in ["0,0 s", "8,8 s", "88,8 s", "188.8 s"]:
			label.text = text
			plate.reset_size()
			await wait_frames(2)
			var inner := Rect2(plate.get_global_rect().position + Vector2(style.border_width_left, style.border_width_top),
				plate.size - Vector2(style.border_width_left + style.border_width_right,
					style.border_width_top + style.border_width_bottom))
			var text_size := label.get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1,
				label.get_theme_font_size("font_size"))
			assert_true(inner.encloses(label.get_global_rect()), "%s in %s" % [text, look])
			assert_lt(text_size.x, label.size.x + 0.5, "%s fits across" % text)
			var above := label.get_global_rect().position.y - inner.position.y
			var below := inner.end.y - label.get_global_rect().end.y
			# Luckiest Guy's capitals rise above the label's line box: the plate leaves them room.
			assert_gt(above, below, "%s has room for the capitals" % text)


func test_the_clock_reads_against_its_plate() -> void:
	for look in MinigolfPalette.NAMES:
		var c := MinigolfPalette.named(look)
		assert_gt(LilloColours.contrast(c.ink, c.panel), 4.5, "clock in %s" % look)
		assert_gt(LilloColours.contrast(c.accent_lip, c.panel), 4.5, "slipping clock in %s" % look)
