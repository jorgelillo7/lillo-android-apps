extends GutTest


func test_picking_a_squad_colour_changes_only_the_squad() -> void:
	var plain := SummandosPalette.named("night")
	var orange := SummandosPalette.named("night", "orange")
	assert_ne(orange.squad, plain.squad)
	assert_eq(orange.ink, plain.ink)
	assert_eq(orange.ruler, plain.ruler)
	assert_eq(SummandosPalette.named("sunset", "nonsense").squad, SummandosPalette.named("sunset").squad)


func test_both_themes_name_the_same_colours() -> void:
	assert_eq(SummandosPalette.THEMES.sunset.keys(), SummandosPalette.THEMES.night.keys())


## The big crayons under the ruler are never the pink or flesh tone that would make them look like anything else.
func test_the_crayons_are_no_skin_tone() -> void:
	for theme in SummandosPalette.NAMES:
		for wax: Color in SummandosPalette.named(theme).wax_sticks:
			assert_gt(wax.s, 0.65, "%s %s" % [theme, wax.to_html(false)])
