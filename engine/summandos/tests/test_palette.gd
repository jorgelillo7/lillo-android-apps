extends GutTest


func test_every_squad_colour_stays_apart_from_enemies_and_track_for_everyone() -> void:
	for theme in SummandosPalette.NAMES:
		for squad in SummandosPalette.SQUADS:
			var colours := SummandosPalette.named(theme, squad)
			for other in ["enemy", "boss", "track"]:
				var worst := LilloColours.worst_difference(colours.squad, colours[other])
				assert_gt(worst, SummandosPalette.MIN_DIFFERENCE, "%s squad in %s against %s: ΔE %.1f" % [
					squad, theme, other, worst])


func test_picking_a_squad_colour_changes_only_the_squad() -> void:
	var plain := SummandosPalette.named("sunset")
	var orange := SummandosPalette.named("sunset", "orange")
	assert_ne(orange.squad, plain.squad)
	assert_eq(orange.enemy, plain.enemy)
	assert_eq(SummandosPalette.named("sunset", "nonsense").squad, plain.squad)


func test_boss_colours_stay_apart_from_every_squad_and_track() -> void:
	for theme in SummandosPalette.NAMES:
		for squad in SummandosPalette.SQUADS:
			var colours := SummandosPalette.named(theme, squad)
			for boss in SummandosPalette.BOSS_COLOURS:
				for other in [colours.squad, colours.track]:
					var worst := LilloColours.worst_difference(boss, other)
					assert_gt(worst, SummandosPalette.MIN_DIFFERENCE, "boss %s against %s in %s: ΔE %.1f" % [
						boss.to_html(false), other.to_html(false), theme, worst])


func test_no_two_bosses_in_a_mode_look_alike_and_each_is_bigger() -> void:
	for mode in SummandosLevel.Mode.values():
		var seen := {}
		var last_height := 0.0
		for number in range(5, SummandosLevel.level_count(mode) + 1, 5):
			var look := SummandosLevel.boss_look(mode, number)
			var key := "%s/%d" % [look.model, look.colour]
			assert_false(seen.has(key), "mode %d level %d repeats %s" % [mode, number, key])
			seen[key] = true
			assert_gt(look.height, last_height)
			last_height = look.height
			assert_eq(SummandosLevel.generate(mode, number).boss, look, "the level carries its boss")


## The endless run's bosses grow up to the ninth's size (level 45) and stay there, and none of the
## first 36 (to level 180) repeats another's model and colour.
func test_endless_bosses_grow_to_a_cap_and_do_not_repeat_for_36_bosses() -> void:
	var seen := {}
	var last_height := 0.0
	for number in range(5, 185, 5):
		var look := SummandosLevel.boss_look(SummandosLevel.Mode.ADULT, number, true)
		var key := "%s/%d" % [look.model, look.colour]
		assert_false(seen.has(key), "endless level %d repeats %s" % [number, key])
		seen[key] = true
		if number <= 45:
			assert_gt(look.height, last_height, "endless level %d is bigger" % number)
		else:
			assert_eq(look.height, last_height, "endless level %d keeps the cap" % number)
		last_height = look.height
	assert_eq(last_height, 9.0)


## The skeletons are painted ENEMY_BRIGHTNESS times the enemy colour and the squad up to
## 1 + squad_glow times its colour, its hoods up to 1 + TOP_LIGHT times more and its bodies
## SQUAD_BODY_SHADE darker: those painted colours stay apart for everyone too.
func test_painted_squad_and_enemies_stay_apart_for_everyone() -> void:
	for theme in SummandosPalette.NAMES:
		for squad in SummandosPalette.SQUADS:
			var colours := SummandosPalette.named(theme, squad)
			var enemy := _lit(colours.enemy, SummandosWorld.ENEMY_BRIGHTNESS)
			var light: float = 1.0 + colours.squad_glow
			var body := light * (1.0 - SummandosWorld.SQUAD_BODY_SHADE)
			for hood in [_lit(colours.squad, light), _lit(colours.squad, light * (1.0 + SummandosModels.TOP_LIGHT)),
					_lit(colours.squad, body)]:
				var worst := LilloColours.worst_difference(hood, enemy)
				assert_gt(worst, SummandosPalette.MIN_DIFFERENCE, "%s squad in %s, lit %s against painted enemies: ΔE %.1f" % [
					squad, theme, (hood as Color).to_html(false), worst])


func _lit(colour: Color, times: float) -> Color:
	return Color(minf(colour.r * times, 1.0), minf(colour.g * times, 1.0), minf(colour.b * times, 1.0))
