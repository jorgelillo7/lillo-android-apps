extends GutTest
## The tinted 9-slice skins and the two-side stat chart.


func test_a_skin_is_tinted_baked_once_and_cached() -> void:
	var a := LilloSkin.texture("button", Color("ff7a3d"))
	assert_same(LilloSkin.texture("button", Color("ff7a3d")), a, "the same colour is baked once")
	assert_not_same(LilloSkin.texture("button", Color("ffc83d")), a)
	var image := a.get_image()
	var middle := image.get_pixel(image.get_width() / 2, image.get_height() / 2)
	assert_gt(middle.r, middle.b, "an orange body is warmer than it is blue")


func test_a_skin_box_keeps_the_slice_margins() -> void:
	var style := LilloSkin.box("panel", Color("211c3a"))
	assert_eq(style.texture_margin_left, 44.0)
	assert_eq(style.content_margin_top, 28.0)


func test_dress_gives_every_button_state_a_skin() -> void:
	var b := Button.new()
	LilloSkin.dress(b, Color("ff7a3d"))
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		assert_true(b.get_theme_stylebox(state) is StyleBoxTexture, state)
	b.free()


func test_the_chart_draws_both_sides_on_the_scale_and_a_preview_as_a_gain() -> void:
	var rows := [
		{"label": "POTENCIA", "icon": null, "mine": 3.0, "rival": 1.5, "preview": 4.5},
		{"label": "REFLEJOS", "icon": null, "mine": 6.0, "rival": 9.0},
	]
	var sides := [{"name": "Tú", "colour": Color.GOLD}, {"name": "Rival", "colour": Color.RED}]
	var chart := LilloStatChart.build(rows, sides)
	assert_almost_eq(chart.drawn[0].mine, 0.5, 0.001)
	assert_almost_eq(chart.drawn[0].gain, 0.75, 0.001)
	assert_almost_eq(chart.drawn[0].rival, 0.25, 0.001)
	assert_eq(chart.drawn[1].gain, 0.0, "no preview, no gain")
	assert_eq(chart.drawn[1].rival, 1.0, "a value past the scale stops at the end")
	chart.free()
