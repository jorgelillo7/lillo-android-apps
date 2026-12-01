extends GutTest


## After a gate the squad's count runs from the old number to the new one, never past it, fast
## first; a gain and a loss flash in different colours in both themes.
func test_the_count_runs_up_to_the_new_number_and_flashes_gain_or_loss() -> void:
	assert_eq(SummandosWorld.counted(8, 27, 0.0), 8)
	assert_eq(SummandosWorld.counted(8, 27, 1.0), 27)
	assert_eq(SummandosWorld.counted(8, 27, 2.0), 27, "never past the new number")
	assert_gt(SummandosWorld.counted(8, 27, 0.3), 8 + (27 - 8) / 2, "fast first")
	var last := 54
	for i in 11:
		var shown := SummandosWorld.counted(54, 27, i / 10.0)
		assert_lte(shown, last, "a loss only counts down")
		last = shown
	for theme in SummandosPalette.NAMES:
		var palette := SummandosPalette.named(theme)
		assert_ne(palette.gain, palette.hurt, theme)
		assert_ne(palette.gain, palette.weapon, theme)
