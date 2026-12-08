extends Node2D
## Lillomon: wires the rules (game/) to the screens (view/), the story of the beta and input.
##
## Options after `--`: `--lang=es|en`, `--hero=chica|chico`, `--at=<map>,<x>,<y>` (start in the
## world with a lillomon), `--screen=heroes|starters|battle|wild|dialog`, `--fresh` (ignore the
## saved game), and LilloCapture's `--shot=<png> --after=<s>`.

## map -> the tune that plays there.
const TUNES := {"granja": "campo", "humedal": "campo", "valleaguado": "barrio", "estacion": "barrio"}
## map -> the picture behind its fights.
const SCENES := {"granja": "campo", "humedal": "humedal", "valleaguado": "barrio", "estacion": "estacion"}
const HOME := ["valleaguado", Vector2i(3, 5)]
const RIVAL_PATH := [Vector2i(11, 12), Vector2i(11, 11), Vector2i(11, 10), Vector2i(11, 9), Vector2i(11, 8),
	Vector2i(11, 7), Vector2i(11, 6), Vector2i(11, 5)]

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
	if not _debug_start(args):
		_show_title()


func _debug_start(args: PackedStringArray) -> bool:
	var screen := LilloArgs.value("--screen", "", args)
	if LilloArgs.has("--at", args) or screen in ["battle", "wild", "dialog"]:
		if not save.started():
			save.party = [LillomonMonster.new(LilloArgs.value("--starter", "ciguin", args), 5)]
		var parts := LilloArgs.value("--at", "granja,11,9", args).split(",")
		save.map = parts[0]
		save.at = Vector2i(int(parts[1]), int(parts[2]))
		save.flags["rival"] = true
		_enter_world()
		if screen == "battle":
			var rival := LillomonMonster.new(LillomonDex.rival_of(save.lead().species), 4)
			_fight(rival, false, "%s: %s" % [texts.t("name_rival"), rival.name()])
		elif screen == "wild":
			_fight(LillomonMonster.new("cangrillo", 4), true, texts.t("wild") % "Cangrillo")
		elif screen == "dialog":
			_talk("rival", "rival", "rival_arrives")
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
	dialog.say(texts.t("name_" + who) if who != "" else "", portrait, texts.lines(key))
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
	save.party = [LillomonMonster.new(chosen, 5)]
	_keep()
	await _say("charo", "charo", "charo_after_pick")
	world.locked = true
	world.add_person("rival", "rival", RIVAL_PATH[0], "up")
	await world.walk_person("rival", RIVAL_PATH.slice(1))
	world.face("down" if world.player_at.y < RIVAL_PATH[-1].y else "left")
	await _say("rival", "rival", "rival_arrives")
	var foe := LillomonMonster.new(LillomonDex.rival_of(chosen), 5 - LillomonBattle.RIVAL_HANDICAP)
	var won: bool = await _fight(foe, false, "%s: %s" % [texts.t("name_rival"), foe.name()])
	await _say("rival", "rival", "rival_lost" if won else "rival_won")
	world.locked = true
	var back: Array = RIVAL_PATH.duplicate()
	back.reverse()
	await world.walk_person("rival", back.slice(1))
	world.remove_person("rival")
	save.heal()
	save.flags["rival"] = true
	_keep()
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
	battle_view.start(LillomonBattle.new(save.lead(), foe, wild), opening)
	if not hurried:
		transition.open()
	var result: Array = await battle_view.finished
	pad.visible = true
	world.locked = false
	_keep()
	if not hurried:
		transition.fade = 1.0
		LillomonSound.music(TUNES.get(world.map, "campo"))
		transition.lighten()
	return result[0]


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
	if save.lead().fainted():
		await _tell(texts.t("tired"))
		return
	var foe := LillomonMonster.new(met.species, met.level)
	var won: bool = await _fight(foe, true, texts.t("wild") % foe.name())
	if not won and save.lead().fainted():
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
