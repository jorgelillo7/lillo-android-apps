extends GutTest

## The screens' look (SummandosStationery, SummandosCast).

const Main := preload("res://main.tscn")


func _game() -> Node:
	var port := SubViewport.new()
	port.size = Vector2i(720, 1560)
	add_child_autofree(port)
	var game := Main.instantiate()
	port.add_child(game)
	return game


func test_the_winner_is_the_player_s_own_pencil() -> void:
	for squad: String in SummandosPalette.swatches("sunset"):
		var palette := SummandosPalette.named("sunset", squad)
		for leader: String in SummandosLeaders.ALL:
			var winner := SummandosCast.leader(leader, "Cheer", 1.0, palette)
			var body: MeshInstance3D = winner.find_child("pencil", true, false)
			assert_eq((body.material_override as ShaderMaterial).get_shader_parameter("team"), palette.squad, "%s %s" % [squad, leader])
			assert_eq(winner.find_child("hat", true, false) != null, leader != SummandosLeaders.FIRST, leader)
			winner.free()


## Beside a boss's bar the weapon stands over its name; without one it takes one short line, no taller than the
## words, so the card has no empty band.
func test_the_hud_card_closes_up_round_the_weapon() -> void:
	var ui: SummandosUi = _game().ui
	ui.show_screen("run")
	ui.update_hud("x", "x", 0.0, -1.0, false, 0.5)
	await wait_process_frames(2)
	var bare := ui.hud_plate.get_combined_minimum_size()
	ui.show_weapon(2.0, ui.texts.weapons[2] + " ×2")
	await wait_process_frames(2)
	var armed := ui.hud_plate.get_combined_minimum_size()
	assert_lt(armed.y - bare.y, 40.0)
	assert_lt(armed.x, 500.0, "clear of the pause button")
	ui.update_hud("x", "x", 0.0, 0.5, false, 0.5)
	await wait_process_frames(2)
	assert_true(ui.weapon_badge.vertical)
	assert_eq(ui.progress_bar.custom_minimum_size.x, SummandosUi.PROGRESS_WIDTH)


func _light(colour: Color) -> float:
	var c := colour.srgb_to_linear()
	return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b


func test_ink_reads_on_paper_by_day_and_by_night() -> void:
	for theme in ["sunset", "night"]:
		var paper := SummandosStationery.new(SummandosPalette.named(theme)).paper
		for ink: Color in [SummandosStationery.INK, SummandosStationery.BLUE, SummandosStationery.RED]:
			var contrast := (_light(paper) + 0.05) / (_light(ink) + 0.05)
			# The headings, the only words not in INK, are large.
			assert_gte(contrast, 4.5 if ink == SummandosStationery.INK else 3.0, "%s %s %.1f" % [theme, ink.to_html(false), contrast])
