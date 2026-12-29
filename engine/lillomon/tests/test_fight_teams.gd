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
		# A figure's picture has clear air at its sides: the faces are in its middle.
		var head := Rect2(figure.global_position + Vector2(figure.size.x * 0.1, 0.0), Vector2(figure.size.x * 0.8, figure.size.y * 0.35))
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


func _start(shape: Vector2i) -> LillomonBattleView:
	screen.size = shape
	game.save.party = _team("relampardal", 3)
	game.save.bag["pipas"] = 3
	var view: LillomonBattleView = game.battle_view
	view.texts = game.texts
	view.trainer = ""
	view.start(LillomonBattle.new(game.save.party, _team("relampardal", 1), true, 0, game.save.bag), "")
	await get_tree().create_timer(0.4).timeout
	return view


func test_a_controller_walks_to_every_choice_by_the_neighbours_set() -> void:
	for shape: Vector2i in [Vector2i(800, 720), Vector2i(1152, 720), Vector2i(1280, 720), Vector2i(720, 1560)]:
		var view := await _start(shape)
		var all: Array = view._menu.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.is_queued_for_deletion())
		assert_eq(all.size(), 11, "three strengths, three techniques, Rest and four signs at %s" % shape)
		var reached := {all[0]: true}
		var walk: Array = [all[0]]
		while not walk.is_empty():
			var at: Button = walk.pop_back()
			for path: NodePath in [at.focus_neighbor_left, at.focus_neighbor_right, at.focus_neighbor_top, at.focus_neighbor_bottom]:
				if path.is_empty():
					continue
				var to := at.get_node(path) as Button
				if not reached.has(to):
					reached[to] = true
					walk.append(to)
		for b: Button in all:
			assert_true(reached.has(b), "%s is reached at %s" % [b.text, shape])
		var third: Button = all.filter(func(b: Button) -> bool: return b.text == "3")[0]
		var after := third.get_node(third.focus_neighbor_right) as Button
		assert_almost_eq(after.get_global_rect().get_center().y, third.get_global_rect().get_center().y, 20.0, "right of the last strength stays on its row at %s, at %s" % [shape, after.text])
		assert_ne(after, third, "and goes on to the next choice at %s" % shape)
	game.battle_view.visible = false


func test_laid_out_again_in_mid_turn_the_choices_stay_resting() -> void:
	var view := await _start(Vector2i(720, 1560))
	view._set_enabled(false)
	screen.size = Vector2i(1560, 720)
	await get_tree().process_frame
	view._stale = true
	view._say("...")
	await get_tree().process_frame
	await get_tree().process_frame
	var all: Array = view._menu.find_children("*", "BaseButton", true, false).filter(func(b: BaseButton) -> bool: return not b.is_queued_for_deletion())
	assert_gt(all.size(), 6)
	for b: BaseButton in all:
		assert_true(b.disabled, "%s rests while the turn is told" % (b as Button).text)
	game.battle_view.visible = false


func test_a_pair_and_a_trainer_from_the_walking_sheet_stand_whole_with_full_teams() -> void:
	for who: String in ["primos", "diego"]:
		for shape: Vector2i in [Vector2i(1152, 720), Vector2i(1280, 720), Vector2i(720, 1616), Vector2i(720, 1280)]:
			screen.size = shape
			game.save.party = _team("relampardal", 6)
			var view: LillomonBattleView = game.battle_view
			view.texts = game.texts
			view.trainer = who
			view.start(LillomonBattle.new(game.save.party, _team("relampardal", 6), false, 0, game.save.bag), "")
			await get_tree().create_timer(1.2).timeout
			var said := "%s at %s" % [who, shape]
			var figure: Control = view._sides.foe.spot.get_node("Trainer")
			assert_true(Rect2(Vector2.ZERO, Vector2(shape)).grow(1.0).encloses(figure.get_global_rect()), said + ": the figure is whole on the screen, at %s" % figure.get_global_rect())
			_check(view, shape, said)
	game.battle_view.visible = false


func test_a_child_is_seen_head_and_chest_beside_a_creature_taller_than_them_on_a_sideways_screen() -> void:
	for who: String in ["adela", "arturo", "gabriel", "diego"]:
		for shape: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(1600, 720)]:
			screen.size = shape
			game.save.party = _team("cangrillo", 1)
			var view: LillomonBattleView = game.battle_view
			view.texts = game.texts
			view.trainer = who
			view.start(LillomonBattle.new(game.save.party, _team("acequion", 2), false, 0, game.save.bag), "")
			await get_tree().create_timer(1.2).timeout
			var said := "%s at %s" % [who, shape]
			var figure: TextureRect = view._sides.foe.spot.get_node("Trainer")
			var seen := view._head_and_chest(figure)
			var body := view._standing("foe")
			assert_true(Rect2(Vector2.ZERO, Vector2(shape)).grow(1.0).encloses(figure.get_global_rect()), said + ": the figure is whole on the screen")
			var covered := body.intersection(seen).size.x if body.position.y < seen.position.y else 0.0
			if who == "diego":
				assert_eq(figure.z_index, 0, said + ": a grown trainer stays behind their creature, head over it")
			else:
				assert_true(covered <= seen.size.x * view.HIDDEN_SHARE or figure.z_index > 0, said + ": head and chest are beside the creature or in front of it, %s behind %s" % [seen, body])
			_check(view, shape, said)
	game.battle_view.visible = false



func test_both_faces_of_a_pair_are_seen_beside_a_creature_taller_than_them_on_a_sideways_screen() -> void:
	for who: String in ["primos", "diego"]:
		for shape: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720), Vector2i(1600, 720), Vector2i(720, 1280)]:
			screen.size = shape
			game.save.party = _team("cangrillo", 1)
			var view: LillomonBattleView = game.battle_view
			view.texts = game.texts
			view.trainer = who
			view.start(LillomonBattle.new(game.save.party, _team("acequion", 2), false, 0, game.save.bag), "")
			await get_tree().create_timer(1.2).timeout
			var said := "%s at %s" % [who, shape]
			var figure: TextureRect = view._sides.foe.spot.get_node("Trainer")
			var partner: TextureRect = figure.get_node_or_null("Partner")
			var screen_rect := Rect2(Vector2.ZERO, Vector2(shape)).grow(1.0)
			assert_true(screen_rect.encloses(figure.get_global_rect()), said + ": the figure is whole on the screen")
			if who == "diego" or shape.x < shape.y:
				assert_null(partner, said + ": one picture, as it was")
			else:
				assert_not_null(partner, said + ": the second of the pair steps out")
				if partner != null:
					assert_true(screen_rect.encloses(partner.get_global_rect()), said + ": the second is whole on the screen, at %s" % partner.get_global_rect())
					assert_eq(partner.size.y, figure.size.y, said + ": both are drawn as tall")
					assert_almost_eq(partner.global_position.y, figure.global_position.y, 0.5, said + ": and stand on one line")
					var face := view._face(partner.global_position, Vector2(partner.size.x * partner.texture.atlas.get_size().x / partner.texture.region.size.x, partner.size.y), partner.texture.atlas, partner.texture.region)
					assert_true(not view._covered(face) or partner.z_index > 0, said + ": the second face is beside the creature or in front of it")
			_check(view, shape, said)
	game.battle_view.visible = false


func test_the_pair_parts_and_joins_again_as_the_creature_before_them_changes() -> void:
	for order: Array in [["cangrillo", "acequion"], ["acequion", "cangrillo"]]:
		for shape: Vector2i in [Vector2i(1920, 1080), Vector2i(1280, 720)]:
			screen.size = shape
			game.save.party = _team("cangrillo", 1)
			var foes: Array[LillomonMonster] = [LillomonMonster.new(order[0], 45), LillomonMonster.new(order[1], 45)]
			var view: LillomonBattleView = game.battle_view
			view.texts = game.texts
			view.trainer = "primos"
			view.start(LillomonBattle.new(game.save.party, foes, false, 0, game.save.bag), "")
			await get_tree().create_timer(1.2).timeout
			var figure: TextureRect = view._sides.foe.spot.get_node("Trainer")
			var large_first: bool = order[0] == "acequion"
			var said := "%s then %s at %s" % [order[0], order[1], shape]
			assert_eq(figure.get_node_or_null("Partner") != null, large_first, said + ": parted only before the large one")
			view.battle.foe = foes[1]
			view._refresh("foe")
			await get_tree().create_timer(0.6).timeout
			var partner: TextureRect = figure.get_node_or_null("Partner")
			assert_eq(partner != null, not large_first, said + ": and the other way once the next one is out")
			assert_true(Rect2(Vector2.ZERO, Vector2(shape)).grow(1.0).encloses(figure.get_global_rect()), said + ": the figure is whole on the screen")
			if partner == null:
				assert_false(figure.texture is AtlasTexture, said + ": the two are one picture again")
			_check(view, shape, said)
	game.battle_view.visible = false
