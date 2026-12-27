extends GutTest
## A fight with full teams on every screen: names whole, plates apart, every control inside the margins.

var SAVE := "user://test-fight-teams-settings-%d.cfg" % OS.get_process_id()
## In units of the game: 1080x2424, 720x1560, 720x1280, 1920x1080 and 1280x720, 2400x1080, a 16:10 tablet, a fold.
const SHAPES := [Vector2i(720, 1616), Vector2i(720, 1560), Vector2i(720, 1280), Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(1152, 720), Vector2i(800, 720)]
const SIZES := [1, 2, 4, 6]

var game: Node
var screen: SubViewport


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)
	game = load("res://main.tscn").instantiate()
	game.texts = LillomonTexts.for_language("es")
	add_child_autofree(game)
	game.battle_view.pause = 0.01
	screen = SubViewport.new()
	add_child_autofree(screen)
	game.reparent(screen)
	await get_tree().process_frame


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


## `count` creatures led by `first`, the longest names of all, each with a state and its figures moved.
func _team(first: String, count: int) -> Array[LillomonMonster]:
	var team: Array[LillomonMonster] = []
	for species: String in [first, "travesierpe", "mangaviento", "radiogrillo", "achicharron", "campanaria"].slice(0, count):
		var m := LillomonMonster.new(species, 45)
		m.state = "deslumbrado"
		m.state_turns = 3
		m.stages = {"attack": 6, "defence": -6, "speed": 6}
		team.append(m)
	return team


func _written(label: Label) -> float:
	return label.get_theme_font("font").get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x


func _check(view: LillomonBattleView, shape: Vector2i, said: String) -> void:
	var margin: MarginContainer = view._column.get_parent()
	var left := float(margin.get_theme_constant("margin_left"))
	var right := shape.x - float(margin.get_theme_constant("margin_right"))
	var foot := shape.y - float(margin.get_theme_constant("margin_bottom"))
	var whole := Rect2(Vector2.ZERO, Vector2(shape)).grow(1.0)
	var plates := {}
	for who: String in ["mine", "foe"]:
		var side: Dictionary = view._sides[who]
		var name: Label = side.name
		assert_gte(name.size.x + 0.5, _written(name), said + ": %s's name is whole (%s)" % [who, name.text])
		assert_true(whole.encloses(name.get_global_rect()), said + ": %s's name is on the screen" % who)
		plates[who] = side.box.get_global_rect()
		assert_true(whole.encloses(plates[who]), said + ": %s's plate is whole, at %s" % [who, plates[who]])
	assert_false(plates.mine.intersects(plates.foe), said + ": no plate is over the other")
	for who: String in ["mine", "foe"]:
		var body: Rect2 = view._body(who)
		var face := Rect2(body.position, Vector2(body.size.x, body.size.y * 0.5)).grow(-2.0)
		for plate: Rect2 in plates.values():
			assert_false(plate.intersects(face), said + ": no plate is over %s's face" % who)
	var figure: Control = view._sides.foe.spot.get_node_or_null("Trainer")
	if figure != null:
		var head := Rect2(figure.global_position, Vector2(figure.size.x, figure.size.y * 0.35)).grow(-2.0)
		for plate: Rect2 in plates.values():
			assert_false(plate.intersects(head), said + ": no plate is over the trainer's face")
	var all: Array = view._menu.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.is_queued_for_deletion())
	for b: Button in all:
		var at := b.get_global_rect()
		assert_gte(at.position.x, left - 1.0, said + ": %s keeps the left margin" % b.text)
		assert_lte(at.end.x, right + 1.0, said + ": %s keeps the right margin" % b.text)
		assert_lte(at.end.y, foot + 1.0, said + ": %s keeps the bottom margin" % b.text)
	var block: Rect2 = view._menu.get_global_rect()
	assert_lte(block.end.x, right + 1.0, said + ": the choices end at the right margin")
	assert_gte(block.position.x, left - 1.0, said + ": the choices start at the left margin")


func _matrix(language: String) -> void:
	game.texts.language = language
	for shape: Vector2i in SHAPES:
		for count: int in SIZES:
			for wild: bool in [true, false]:
				screen.size = shape
				game.save.party = _team("relampardal", count)
				game.save.bag["pipas"] = 3
				var foes := _team("relampardal", 1 if wild else count)
				var view: LillomonBattleView = game.battle_view
				view.texts = game.texts
				view.trainer = "" if wild else "rival"
				view.known = {"relampardal": true}
				view.start(LillomonBattle.new(game.save.party, foes, wild, 0, game.save.bag), "")
				await get_tree().create_timer(0.5).timeout
				var said := "%s at %s, %d against %d, %s" % [language, shape, count, foes.size(), "wild" if wild else "trainer"]
				if wild and count > 1:
					assert_gte(view._menu.find_children("*", "Button", true, false).size(), 11, said + ": three strengths, the cards and every sign")
				_check(view, shape, said)
	game.texts.language = "es"
	game.battle_view.visible = false


func test_full_teams_fit_every_screen_in_spanish() -> void:
	await _matrix("es")


func test_full_teams_fit_every_screen_in_english() -> void:
	await _matrix("en")
