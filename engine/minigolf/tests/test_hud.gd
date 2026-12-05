extends GutTest
## The race clock's plate and the HUD round it, at every screen size the game is drawn at.

## Canvases (the stretched viewport) of a small phone upright (540x1170), a store-size phone
## (1080x2424), a tablet upright (1600x2560) and a tablet sideways (2560x1600).
const CANVASES := [Vector2i(720, 1560), Vector2i(720, 1616), Vector2i(720, 1152), Vector2i(1152, 720)]


func test_the_clock_digits_sit_inside_their_plate() -> void:
	for look in MinigolfPalette.NAMES:
		for scale in [1.0, 1.1, 1.3]:
			var plate := MinigolfUi.clock_plate(MinigolfPalette.named(look), scale)
			add_child_autofree(plate)
			for text in ["0,0 s", "8,8 s", "88,8 s", "188.8 s"]:
				await _assert_digits_inside(plate, text, "%s in %s at %.1f" % [text, look, scale])


func test_the_hud_scales_with_the_screen_and_stays_in_the_safe_area() -> void:
	var texts := MinigolfTexts.for_language("es")
	var longest := _longest_hole_labels()
	for canvas in CANVASES:
		var port := SubViewport.new()
		port.size = canvas
		add_child_autofree(port)
		var audio := LilloAudio.new({})
		autofree(audio)
		var ui := MinigolfUi.new(MinigolfPalette.named("day"), texts, audio)
		port.add_child(ui)
		await wait_process_frames(2)
		var scale := MinigolfUi.hud_scale(Vector2(canvas))
		if canvas.x < canvas.y and float(canvas.y) / canvas.x > 2.0:
			assert_gt(scale, 1.2, "a tall phone draws a bigger clock at %s" % canvas)
		var safe := Rect2(Vector2.ZERO, Vector2(canvas)).grow_individual(-ui.root.get_theme_constant("margin_left"),
			-ui.root.get_theme_constant("margin_top"), -ui.root.get_theme_constant("margin_right"),
			-ui.root.get_theme_constant("margin_bottom"))
		for label_text in longest:
			ui.show_hud(label_text, false)
			ui.clock_label.text = "188,8 s"
			await wait_process_frames(2)
			var plate := ui.clock_plate_node
			var at := "%s at %s" % [label_text, canvas]
			assert_true(safe.encloses(plate.get_global_rect()), "plate in the safe area, " + at)
			assert_false(plate.get_global_rect().intersects(ui.hud_back.get_global_rect()), "plate clear of back, " + at)
			await _assert_digits_inside(plate, "188,8 s", at)
			var font := ui.hole_label.get_theme_font("font")
			var width := font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1,
				ui.hole_label.get_theme_font_size("font_size")).x
			assert_lt(width, ui.hud_text_room() + 0.5, "hole name clear of the back button, " + at)
			assert_gt(ui.hole_label.get_theme_font_size("font_size"), 19, "hole name still readable, " + at)


## Asserts that `text` on `plate`'s clock fits inside the plate's border and across its label.
func _assert_digits_inside(plate: PanelContainer, text: String, at: String) -> void:
	var label: Label = plate.get_child(0)
	var style: StyleBoxFlat = plate.get_theme_stylebox("panel")
	label.text = text
	plate.reset_size()
	await wait_process_frames(2)
	var inner := Rect2(plate.get_global_rect().position + Vector2(style.border_width_left, style.border_width_top),
		plate.size - Vector2(style.border_width_left + style.border_width_right,
			style.border_width_top + style.border_width_bottom))
	var text_size := label.get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		label.get_theme_font_size("font_size"))
	assert_true(inner.encloses(label.get_global_rect()), at)
	assert_lt(text_size.x, label.size.x + 0.5, "%s fits across" % at)
	var above := label.get_global_rect().position.y - inner.position.y
	var below := inner.end.y - label.get_global_rect().end.y
	# Luckiest Guy's capitals rise above the label's line box: the plate leaves them room.
	assert_gt(above, below, "%s has room for the capitals" % at)


## The widest hole names the HUD can show in either language: today's round and pass and play
## with a full-length name.
static func _longest_hole_labels() -> Array:
	var labels := []
	for language in ["es", "en"]:
		var texts := MinigolfTexts.for_language(language)
		var widest := ""
		for c in MinigolfCourses.course_count():
			for n in MinigolfCourses.hole_count(c):
				var name := MinigolfCourses.hole(c, n + 1).name_in(language)
				var label := "%s · %s" % [texts.hole_of % [3, 3], name]
				if label.length() > widest.length():
					widest = label
		labels.append(widest)
		labels.append("%s · %s" % [texts.turn % "WWWWWWWWWWWW", texts.hole_of % [3, 3]])
	return labels


func test_the_clock_reads_against_its_plate() -> void:
	for look in MinigolfPalette.NAMES:
		var c := MinigolfPalette.named(look)
		assert_gt(LilloColours.contrast(c.ink, c.panel), 4.5, "clock in %s" % look)
		assert_gt(LilloColours.contrast(c.accent_lip, c.panel), 4.5, "slipping clock in %s" % look)
