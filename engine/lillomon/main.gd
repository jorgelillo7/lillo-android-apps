extends Node2D
## Lillomon: wires the rules (game/) to the screens (view/), the story of the beta and input.
##
## Options after `--`: `--lang=es|en`, `--hero=chica|chico`, `--at=<map>,<x>,<y>` (start in the
## world with a lillomon), `--screen=heroes|starters|battle|wild|dialog`, `--fresh` (ignore the
## saved game), and LilloCapture's `--shot=<png> --after=<s>`.

## A beaten wild creature leaves a basket behind one time in this many.
const BASKET_ONE_IN := 4
## map -> the tune that plays there.
const TUNES := {"granja": "campo", "humedal": "campo", "valleaguado": "barrio", "estacion": "barrio"}
## map -> the picture behind its fights.
const SCENES := {"granja": "campo", "humedal": "humedal", "valleaguado": "barrio", "estacion": "estacion"}
const HOME := ["valleaguado", Vector2i(3, 5)]
const RIVAL_PATH := [Vector2i(11, 12), Vector2i(11, 11), Vector2i(11, 10), Vector2i(11, 9), Vector2i(11, 8),
	Vector2i(11, 7), Vector2i(11, 6), Vector2i(11, 5)]

## key of a saying -> how many times it has been said, so people do not repeat themselves.
var _spoken := {}
var texts := LillomonTexts.for_language(OS.get_locale_language())
var save := LillomonSave.new()
var world := LillomonWorld.new()
var layer := CanvasLayer.new()
var ui := Control.new()
var pad := LillomonPad.new()
var dialog := LillomonDialog.new()
var screens := LillomonScreens.new()
var battle_view := LillomonBattleView.new()
var transition := LillomonTransition.new()
var place: Label
var team_button: Button
var rng := RandomNumberGenerator.new()
var in_world := false


func _ready() -> void:
	if LilloCapture.rehost(self):
		return
	var args := OS.get_cmdline_user_args()
	if LilloArgs.has("--lang", args):
		texts = LillomonTexts.for_language(LilloArgs.value("--lang", "es", args))
	RenderingServer.set_default_clear_color(LillomonPalette.INK)
	add_child(LilloCapture.new())
	rng.randomize()
	var audio := LilloAudio.new(LilloAudio.load_effects(LillomonSound.EFFECTS))
	add_child(audio)
	LillomonSound.audio = audio
	audio.click_on_buttons("click")
	world.hour = int(LilloArgs.value("--hour", str(Time.get_time_dict_from_system().hour), args))
	add_child(world)
	add_child(layer)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.theme = LilloTheme.build(LilloTheme.TITLE_FONT, LillomonPalette.BUTTON, LillomonPalette.INK)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	ui.add_child(pad)
	place = LillomonWidgets.text("", 30, Color.WHITE, true)
	place.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	place.grow_horizontal = Control.GROW_DIRECTION_BOTH
	place.position.y = 70
	place.add_theme_constant_override("outline_size", 10)
	place.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	place.modulate.a = 0.0
	ui.add_child(place)
	team_button = LilloTheme.button(texts.t("team"), _open_team, 24, 60)
	team_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	team_button.offset_left = -176
	team_button.offset_right = -20
	team_button.offset_top = 96
	team_button.offset_bottom = 156
	team_button.visible = false
	ui.add_child(team_button)
	screens.texts = texts
	battle_view.texts = texts
	ui.add_child(battle_view)
	ui.add_child(screens)
	ui.add_child(dialog)
	ui.add_child(transition)
	pad.direction_changed.connect(func(d: Vector2i) -> void: world.held = d)
	pad.action.connect(_action)
	world.stepped.connect(_stepped)
	world.interacted.connect(_interacted)
	screens.new_game.connect(_new_game)
	screens.continued.connect(_continue)
	if not LilloArgs.has("--fresh", args):
		save = LillomonSave.load_from()
	if LilloArgs.has("--hero", args):
		save.hero = LilloArgs.value("--hero", "chica", args)
	if LilloArgs.has("--party", args):
		save.party.clear()
		for id in LilloArgs.value("--party", "", args).split(","):
			save.keep(_wild(id, int(LilloArgs.value("--level", "6", args))))
		save.give(LillomonItems.FIRST_BAG)
	if not _debug_start(args):
		_show_title()


func _debug_start(args: PackedStringArray) -> bool:
	var screen := LilloArgs.value("--screen", "", args)
	if LilloArgs.has("--at", args) or screen in ["battle", "wild", "dialog", "team", "box", "bag", "bestiary", "entry"]:
		if not save.started():
			save.party = [LillomonMonster.new(LilloArgs.value("--starter", "ciguin", args), 5)]
			save.give(LillomonItems.FIRST_BAG)
		var parts := LilloArgs.value("--at", "granja,11,9", args).split(",")
		save.map = parts[0]
		save.at = Vector2i(int(parts[1]), int(parts[2]))
		save.flags["rival"] = true
		_enter_world()
		if screen == "battle":
			var rival := LillomonMonster.new(LillomonDex.rival_of(save.lead().species), 4)
			_fight(rival, false, "%s: %s" % [texts.t("name_rival"), rival.name()])
		elif screen == "wild":
			var met := _wild(LilloArgs.value("--foe", "liebarro", args), 4)
			if LilloArgs.has("--known", args):
				save.meet(met.species)
			_fight(met, true, texts.t("wild") % met.name())
			_debug_open(LilloArgs.value("--open", "", args))
		elif screen == "dialog":
			_talk("rival", "rival", "rival_arrives")
		elif screen == "team":
			_open_team()
		elif screen == "bestiary" or screen == "entry":
			save.note_owned()
			for id in ["nocturcio", "ciguin", "cangrillo"]:
				save.meet(id)
			_open_team()
			if screen == "entry":
				screens.show_entry(save, LilloArgs.value("--entry", "chivasco", args), 7)
			else:
				screens.show_bestiary(save)
		elif screen == "bag":
			_open_team()
			screens.show_bag(save)
		elif screen == "box":
			for id in LilloArgs.value("--box", "lucerna,nocturcio,chispin,liebarro,latacol,chispin,lagarroca", args).split(","):
				save.box.append(_wild(id, 4))
			_open_team()
			screens.show_box(save, 0, ["box", 1] if LilloArgs.has("--pick", args) else [])
		return true
	if screen == "heroes":
		screens.show_heroes()
		return true
	if screen == "starters":
		screens.show_starters()
		return true
	return false


func _show_title() -> void:
	in_world = false
	pad.visible = false
	team_button.visible = false
	LillomonSound.music("title")
	screens.show_title(save.started())


func _new_game() -> void:
	save = LillomonSave.new()
	screens.show_heroes()
	save.hero = await screens.hero_chosen
	screens.close()
	_enter_world()
	await _say("carta", "", "intro")


func _continue() -> void:
	screens.close()
	_enter_world()


func _enter_world() -> void:
	in_world = true
	pad.visible = true
	team_button.visible = save.started()
	world.hero = save.hero
	world.show_map(save.map, save.at)
	_announce()


func _announce() -> void:
	LillomonSound.music(TUNES.get(world.map, "campo"))
	place.text = texts.t("map_" + world.map)
	place.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(1.6)
	tween.tween_property(place, "modulate:a", 0.0, 0.6)


## A person speaks `key`'s lines; the player cannot move until they end.
func _say(who: String, portrait: String, key: String) -> void:
	world.locked = true
	pad.release()
	dialog.say(texts.t("name_" + who) if who != "" else "", portrait, texts.saying(key, _spoken.get(key, 0)))
	_spoken[key] = int(_spoken.get(key, 0)) + 1
	await dialog.done
	world.locked = false


func _talk(who: String, portrait: String, key: String) -> void:
	await _say(who, portrait, key)


func _tell(words: String) -> void:
	world.locked = true
	pad.release()
	dialog.say("", "", [words])
	await dialog.done
	world.locked = false


func _action() -> void:
	if dialog.visible:
		dialog.advance()
	elif in_world and not battle_view.visible and not screens.visible:
		world.interact()


func _interacted(kind: String, id: String) -> void:
	if kind == "sign":
		await _tell(texts.t(id))
		return
	match id:
		"charo":
			if save.started():
				await _say("charo", "charo", "charo_again")
			else:
				await _first_lillomon()
		"madre":
			await _say("madre", "", "madre")
			save.heal()
			_keep()
			LillomonSound.play("heal")
			await _tell(texts.t("healed"))
		_:
			await _say(id, "", id)


## Aunt Charo's four lillomon, the choice, the rival and the first fight.
func _first_lillomon() -> void:
	await _say("charo", "charo", "charo_hello")
	world.locked = true
	screens.show_starters()
	var chosen: String = await screens.starter_chosen
	screens.close()
	save.party = [_wild(chosen, 5)]
	team_button.visible = true
	save.note_owned()
	_keep()
	await _say("charo", "charo", "charo_after_pick")
	world.locked = true
	world.add_person("rival", "rival", RIVAL_PATH[0], "up")
	await world.walk_person("rival", RIVAL_PATH.slice(1))
	world.face("down" if world.player_at.y < RIVAL_PATH[-1].y else "left")
	await _say("rival", "rival", "rival_arrives")
	var foe := _wild(LillomonDex.rival_of(chosen), 5 - LillomonBattle.RIVAL_HANDICAP)
	var won: bool = await _fight(foe, false, "%s: %s" % [texts.t("name_rival"), foe.name()])
	await _say("rival", "rival", "rival_lost" if won else "rival_won")
	world.locked = true
	var back: Array = RIVAL_PATH.duplicate()
	back.reverse()
	await world.walk_person("rival", back.slice(1))
	world.remove_person("rival")
	save.heal()
	save.flags["rival"] = true
	save.give(LillomonItems.FIRST_BAG)
	_keep()
	await _say("charo", "charo", "charo_gift")
	LillomonSound.play("heal")
	await _tell(texts.t("got_items"))
	await _say("charo", "charo", "charo_go")


## Plays a fight against `foe`. Returns true when won; a lost wild fight sends the player home.
func _fight(foe: LillomonMonster, wild: bool, opening: String) -> bool:
	world.locked = true
	pad.release()
	var hurried := battle_view._hurried()
	if not hurried:
		LillomonSound.play("encounter")
		LillomonSound.music("combate" if wild else "rival")
		if wild:
			await world.surprise()
		await transition.into_fight()
	pad.visible = false
	battle_view.scene = SCENES.get(world.map, "campo")
	team_button.visible = false
	battle_view.known = save.seen.duplicate()
	save.meet(foe.species)
	var battle := LillomonBattle.new(save.party, foe, wild, 0, save.bag)
	battle_view.start(battle, opening)
	if not hurried:
		transition.open()
	var result: Array = await battle_view.finished
	pad.visible = true
	team_button.visible = true
	world.locked = false
	var joined := battle.caught != null and save.keep(battle.caught)
	save.note_owned()
	_keep()
	if not hurried:
		transition.fade = 1.0
		LillomonSound.music(TUNES.get(world.map, "campo"))
		transition.lighten()
	if battle.caught != null:
		await _tell(texts.t("joined" if joined else "boxed") % battle.caught.name())
	elif wild and result[0] and rng.randi() % BASKET_ONE_IN == 0:
		save.give({LillomonItems.CESTA: 1})
		_keep()
		await _tell(texts.t("found_basket") % foe.name())
	return result[0]


## Opens the fight's "bag" or "team" list once the fight is on screen, for screenshots.
func _debug_open(list: String) -> void:
	if list == "":
		return
	while not battle_view.visible:
		await get_tree().process_frame
	if list == "bag":
		battle_view._open_bag()
	elif list == "help":
		battle_view._open_help()
	elif list == "turn":
		battle_view.battle.foe.state = "enredado"
		battle_view.battle.foe.state_turns = 3
		battle_view._refresh("foe")
		battle_view._choose("amago")
	elif list == "forced":
		battle_view.battle.must_switch = true
		battle_view._open_team(true)
	else:
		battle_view._open_team(false)


## A creature of `species` at `level` with a temperament of its own.
func _wild(species: String, level: int) -> LillomonMonster:
	var m := LillomonMonster.new(species, level)
	m.temperament = LillomonElements.TEMPERAMENTS.keys()[rng.randi() % 3]
	return m


## The team screen, from the world: who goes first, and the bag.
func _open_team() -> void:
	if not in_world or world.locked or battle_view.visible or dialog.visible or screens.visible:
		return
	world.locked = true
	pad.release()
	pad.visible = false
	team_button.visible = false
	screens.show_team(save)
	await screens.team_closed
	screens.close()
	pad.visible = true
	team_button.visible = true
	world.locked = false
	_keep()


## Moves to another map through a short fade.
func _travel(map: String, at: Vector2i, look: String) -> void:
	save.map = map
	save.at = at
	if battle_view._hurried():
		world.show_map(map, at, look)
	else:
		world.locked = true
		LillomonSound.play("door")
		await transition.darken()
		world.show_map(map, at, look)
		world.locked = false
		transition.lighten()
	_keep()
	_announce()


func _stepped(at: Vector2i) -> void:
	save.at = at
	var exit := LillomonMaps.exit_at(world.map, at)
	if not exit.is_empty():
		if not save.started():
			world.locked = true
			await _tell(texts.t("wait_charo"))
			world.show_map(world.map, at + Vector2i.UP, "up")
			save.at = world.player_at
			return
		await _travel(exit.to, Vector2i(exit.land[0], exit.land[1]), world.facing)
		return
	if not save.started():
		return
	var met := LillomonMaps.encounter(world.map, at, rng.randf(), rng.randf())
	if met.is_empty():
		return
	if save.worn_out():
		await _tell(texts.t("tired"))
		return
	var foe := _wild(met.species, met.level)
	var won: bool = await _fight(foe, true, texts.t("wild") % foe.name())
	if not won and save.worn_out():
		save.heal()
		await _travel(HOME[0], HOME[1], "up")
		await _say("madre", "", "madre")


func _keep() -> void:
	save.at = world.player_at if in_world and save.map == world.map else save.at
	save.store()


func _process(_delta: float) -> void:
	if pad.direction == Vector2i.ZERO:
		var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		var d := Vector2i.ZERO
		if absf(v.x) > absf(v.y) and absf(v.x) > 0.4:
			d = Vector2i.RIGHT if v.x > 0 else Vector2i.LEFT
		elif absf(v.y) > 0.4:
			d = Vector2i.DOWN if v.y > 0 else Vector2i.UP
		world.held = d


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_action()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and in_world and save.started():
		_keep()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if in_world and not dialog.visible and not battle_view.visible and not screens.visible:
			if save.started():
				_keep()
			world.locked = false
			_show_title()
		elif not in_world:
			get_tree().quit()
