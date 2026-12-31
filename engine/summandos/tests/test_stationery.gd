extends GutTest

## The screens of the notebook look (SummandosStationery, SummandosCast).

const Main := preload("res://main.tscn")
## Models of the published game's characters and weapons, none of which has a part in the notebook.
const OLD := ["assets/models", "assets/weapons"]


func after_each() -> void:
	SummandosStationery.undress_cards()


func _game(soldier: String) -> Node:
	var port := SubViewport.new()
	port.size = Vector2i(720, 1560)
	add_child_autofree(port)
	var game := Main.instantiate()
	game.soldier = soldier
	port.add_child(game)
	return game


## The files behind every model in the tree under `node`.
func _files(node: Node) -> Array:
	var files := {}
	for part: Node in node.find_children("*", "", true, false):
		if part.scene_file_path != "":
			files[part.scene_file_path] = true
	return files.keys()


func test_no_old_figure_is_left_on_any_screen() -> void:
	var game := _game("pencil")
	var ui: SummandosUi = game.ui
	var shows := {
		"menu": ui.show_screen.bind("menu"), "leaders": ui.show_leaders, "bosses": ui.show_bosses, "help": ui.show_screen.bind("help"),
		"levels": ui.show_screen.bind("levels"),
		"weapon": ui.show_weapon.bind(3.0, "x"),
		"won": ui.show_result.bind("x", true, 10, 10, 3, true),
		"lost": ui.show_result.bind("x", false, 0, 10, 0, true),
	}
	for name: String in shows:
		shows[name].call()
		await wait_process_frames(4)
		for file: String in _files(game):
			for old: String in OLD:
				assert_false(old in file, "%s: %s" % [name, file])
	assert_false(ui.key_art.visible, "nor the old painting")


func test_the_winner_is_the_player_s_own_pencil() -> void:
	for squad: String in SummandosPalette.swatches("sunset"):
		var palette := SummandosPalette.named("sunset", squad)
		for leader: String in SummandosLeaders.ALL:
			var winner := SummandosCast.leader("pencil", leader, "Cheer", 1.0, palette)
			var body: MeshInstance3D = winner.find_child("pencil", true, false)
			assert_eq((body.material_override as ShaderMaterial).get_shader_parameter("team"), palette.squad, "%s %s" % [squad, leader])
			assert_eq(winner.find_child("hat", true, false) != null, leader != SummandosLeaders.FIRST, leader)
			winner.free()


func test_without_the_option_the_screens_stay_as_they_were() -> void:
	_game("pencil")
	assert_eq(LilloTheme.card_ink, SummandosStationery.INK)
	var game := _game("")
	assert_null(game.ui.desk)
	assert_eq(LilloTheme.card_ink, Color.WHITE)
	assert_null(LilloTheme.card_theme)
	assert_true(game.ui.key_art.visible)
	if SummandosModels.scene("Rogue_Hooded.glb"):
		assert_true(_files(game).any(func(file: String) -> bool: return "assets/models" in file), "the published figures are back")
	assert_eq(game.texts, SummandosTexts.for_language(OS.get_locale_language()))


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
