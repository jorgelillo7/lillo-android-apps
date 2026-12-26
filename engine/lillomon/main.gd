extends "res://staging.gd"
## Lillomon: wires the rules (game/) to the screens (view/), the story of the beta and input.
##
## Options after `--`: `--lang=es|en`, `--hero=chica|chico`, `--champion=1` (Luisín is beaten at home), `--record=<seconds>` (beaten then, with the team in hand; with `--at` or `--screen`), `--league=1` (the Last Stage is won), `--rematch=<trainer>` (with `--at` or `--screen`: the stamp held and that trainer beaten, so they ask for today's rematch), `--at=<map>,<x>,<y>` (start in the
## world with a lillomon), `--screen=heroes|starters|battle|wild|dialog|elements|swap` (the chart; the question after a capture with the team full), `--screen=leader --scene=<picture>` (a leader's fight in front of that picture of assets/battle), `--screen=names` (the names for the Lillostela), `--screen=team --team=<species,…> --picked=<n>` (the team being put in order, that place in hand), `--screen=halts` (the tickets of the train), `--called=<name>` (the player is called that), `--screen=trials` (the board of trials), `--screen=trial --trial=<id>` (that trial's fight), `--face=up|down|left|right` (with `--at`: turn that way and press the action), `--breath=<n>` (the party has that much breath), `--hour=<0-23>` (the clock says that hour), `--temper=<temperament>` (every creature a fight brings has it), `--fresh` (ignore the
## saved game), and LilloCapture's `--shot=<png> --after=<s>`.

## The most one frame adds to the time played, in seconds: the long frame that follows a pause or
## the app coming back from the background is not time played.
const PLAYED_FRAME_MOST := 1.0

## Pictures of fights under the sky, and the roofed maps that are open to it: a fight under a roof
## shows none of the first anywhere else.
const OPEN_AIR := ["campo", "humedal", "vega", "barrio", "estacion", "maqueta", "pista"]
const COURTYARDS := ["claustro"]

## Closes the game; a test puts its own in its place.
var leave := func() -> void: get_tree().quit()


func _ready() -> void:
	if LilloCapture.rehost(self):
		return
	var args := OS.get_cmdline_user_args()
	if LilloArgs.has("--lang", args):
		texts = LillomonTexts.for_language(LilloArgs.value("--lang", "es", args))
	RenderingServer.set_default_clear_color(LillomonPalette.INK)
	_controller_buttons()
	add_child(LilloCapture.new())
	rng.randomize()
	var audio := LilloAudio.new(LilloAudio.load_effects(LillomonSound.EFFECTS))
	add_child(audio)
	LillomonSound.audio = audio
	audio.click_on_buttons("click")
	if LilloArgs.has("--hour", args):
		var fixed := int(LilloArgs.value("--hour", "12", args))
		clock = func() -> int: return fixed
	add_child(world)
	add_child(layer)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.theme = LilloTheme.build(LillomonFonts.title(), LillomonPalette.BUTTON, LillomonPalette.INK)
	LillomonWidgets.square_buttons(ui.theme)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	ui.add_child(pad)
	place = LillomonWidgets.text("", 30, Color.WHITE, true)
	place.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	place.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Deferred: the world has to lay the map on the new screen first.
	get_viewport().size_changed.connect(_seat_place, CONNECT_DEFERRED)
	place.add_theme_constant_override("outline_size", 10)
	place.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	place.modulate.a = 0.0
	LillomonWidgets.backed(place)
	ui.add_child(place)
	var top := MarginContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(top)
	LilloSafeArea.attach(top)
	goal = LillomonWidgets.text("", 24, Color.WHITE, true)
	goal.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal.add_theme_constant_override("outline_size", 8)
	goal.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	goal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	goal.visible = false
	LillomonWidgets.backed(goal)
	goal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var along := HBoxContainer.new()
	along.mouse_filter = Control.MOUSE_FILTER_IGNORE
	along.add_theme_constant_override("separation", 0)
	top.add_child(along)
	along.add_child(goal)
	_minimap_room = Control.new()
	_minimap_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	along.add_child(_minimap_room)
	team_button = LillomonWidgets.button(texts.t("team"), _open_team, 26, 84)
	team_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	team_button.visible = false
	ui.add_child(team_button)
	var corner := MarginContainer.new()
	corner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(corner)
	LilloSafeArea.attach(corner)
	pad.safe = corner
	_place_team_button()
	get_viewport().size_changed.connect(_place_team_button)
	minimap.size_flags_horizontal = Control.SIZE_SHRINK_END
	minimap.visible = false
	minimap.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	minimap.pressed.connect(_open_atlas)
	corner.add_child(minimap)
	screens.texts = texts
	battle_view.texts = texts
	ui.add_child(battle_view)
	ui.add_child(screens)
	darts.texts = texts
	ui.add_child(darts)
	ui.add_child(dialog)
	keys.roots = [dialog, battle_view, screens]
	keys.talk = dialog
	ui.add_child(keys)
	ui.add_child(transition)
	pad.direction_changed.connect(func(d: Vector2i) -> void: world.held = d)
	pad.action.connect(_action)
	pad.player_at = world.player_on_screen
	pad.keep_clear = [team_button, minimap]
	pad.run = LilloSettings.read("run", true)
	world.running = pad.run
	pad.run_switched.connect(func(on: bool) -> void:
		LilloSettings.write("run", on)
		world.running = on or _run_held)
	world.stepped.connect(_stepped)
	world.interacted.connect(_interacted)
	dialog.visibility_changed.connect(_pad_gives_way)
	world.bumped.connect(func(at: Vector2i) -> void:
		if LillomonMaps.closed_way(world.map, at) and not world.locked:
			_tell(texts.t("way_closed")))
	screens.play_pressed.connect(_show_slots)
	screens.slot_chosen.connect(_open_slot)
	screens.slot_erased.connect(func(slot: int) -> void:
		LillomonSave.erase(LilloSettings.PATH, slot)
		_show_slots(texts.t("slot_gone") % (slot + 1)))
	screens.slots_closed.connect(_show_title)
	screens.speed_changed.connect(_set_speed)
	if not (LilloArgs.has("--fresh", args) or "--fresh" in args):
		save = LillomonSave.load_from(LilloSettings.PATH, LillomonSave.last_slot())
	if LilloArgs.has("--hero", args):
		save.hero = LilloArgs.value("--hero", "chica", args)
	if LilloArgs.has("--champion", args):
		save.flags[LillomonSave.CHAMPION_BEATEN] = true
	for flag: String in LilloArgs.value("--flags", "", args).split(",", false):
		save.flags[flag] = true
	if LilloArgs.has("--money", args):
		save.money = int(LilloArgs.value("--money", "0", args))
	if LilloArgs.has("--league", args):
		save.flags[LillomonSave.LEAGUE_WON] = true
	if LilloArgs.has("--party", args):
		save.party.clear()
		for id in LilloArgs.value("--party", "", args).split(","):
			save.keep(_wild(id, int(LilloArgs.value("--level", "6", args))))
		save.give(LillomonItems.FIRST_BAG)
	_set_speed()
	if not _debug_start(args):
		_show_title()


func _set_speed() -> void:
	if not battle_view._hurried():
		battle_view.pause = LillomonBattleView.FAST_PAUSE if save.fast else LillomonBattleView.NORMAL_PAUSE


func _show_title() -> void:
	in_world = false
	at_title = true
	_starting += 1
	pad.release()
	pad.visible = false
	world.held = Vector2i.ZERO
	world.locked = true
	team_button.visible = false
	goal.visible = false
	LillomonSound.music("title")
	screens.show_title()


## Goes on with the game kept in `slot`, or starts one there.
func _open_slot(slot: int) -> void:
	LillomonSave.remember_slot(slot)
	save = LillomonSave.load_from(LilloSettings.PATH, slot)
	if save.started():
		_set_speed()
		_continue()
	else:
		_new_game(slot)


func _new_game(slot := 0) -> void:
	at_title = false
	_starting += 1
	var mine := _starting
	save = LillomonSave.new()
	save.slot = slot
	_set_speed()
	screens.show_heroes()
	var hero: String = await screens.hero_chosen
	if mine != _starting:
		return
	save.hero = hero
	screens.show_difficulty()
	var difficulty: String = await screens.difficulty_chosen
	if mine != _starting:
		return
	save.difficulty = difficulty
	screens.close()
	save.map = LillomonMaps.OPENING_MAP
	save.at = LillomonMaps.OPENING
	_enter_world()
	world.face("left")
	await _say("madre", "madre", "mum_letter")
	await _say("carta", "", "intro")
	await _tell(texts.t("controls"))


## Goes on with the game in hand, put right first if it was left half-way through a scene.
func _continue() -> void:
	screens.close()
	var mended := save.mend()
	_enter_world()
	if mended:
		_keep()
	if save.flags.get(LillomonSave.ENDING_OWED, false):
		await _end_the_way()


## The pad and the Team button are not drawn over a line of dialogue or a question, and come back
## with the world.
func _pad_gives_way() -> void:
	if dialog.visible and pad.visible:
		_pad_gave_way = true
		_team_gave_way = team_button.visible
		pad.visible = false
		team_button.visible = false
	elif not dialog.visible and _pad_gave_way:
		_pad_gave_way = false
		pad.visible = not battle_view.visible
		team_button.visible = _team_gave_way and pad.visible


func _action() -> void:
	if darts.visible:
		darts.throw()
	elif dialog.visible:
		dialog.advance()
	elif in_world and not battle_view.visible and not screens.visible:
		world.interact()


## Sets the Team button over the action button, clear of the phone's cutouts as the pad is.
func _place_team_button() -> void:
	var in_from_right := pad.room("right")
	var up_from_bottom := pad.room("bottom")
	team_button.offset_left = -178 - in_from_right
	team_button.offset_right = -22 - in_from_right
	team_button.offset_top = -320 - up_from_bottom
	team_button.offset_bottom = -236 - up_from_bottom
	pad.queue_redraw()


## The minimap is up with the goal's line, and follows the player.
func _show_minimap() -> void:
	minimap.visible = goal.visible and in_world and not dialog.visible and world.map != ""
	var room := minimap.size.x + MINIMAP_GAP if minimap.visible else 0.0
	if _minimap_room.custom_minimum_size.x != room:
		_minimap_room.custom_minimum_size.x = room
		_seat_place.call_deferred()
	if minimap.visible and (minimap.map != world.map or minimap.player != world.player_at or _minimap_goal != goal.text):
		_minimap_goal = goal.text
		var turned := minimap.map != world.map
		minimap.show_place(world.map, world.player_at, LillomonAtlas.heading(save, world.map))
		if turned:
			_seat_place.call_deferred()


func _process(delta: float) -> void:
	if in_world:
		save.played += minf(delta, PLAYED_FRAME_MOST)
	_show_minimap()
	if not in_world:
		world.held = Vector2i.ZERO
	elif pad.direction == Vector2i.ZERO:
		var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		var d := Vector2i.ZERO
		if absf(v.x) > absf(v.y) and absf(v.x) > 0.4:
			d = Vector2i.RIGHT if v.x > 0 else Vector2i.LEFT
		elif absf(v.y) > 0.4:
			d = Vector2i.DOWN if v.y > 0 else Vector2i.UP
		world.held = d


## Puts a controller's A and B on "accept" and "cancel": the engine ties only keys to them.
static func _controller_buttons() -> void:
	for pair: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var press := InputEventJoypadButton.new()
		press.button_index = pair[1]
		press.device = -1
		if not InputMap.action_has_event(pair[0], press):
			InputMap.action_add_event(pair[0], press)


## A controller's or a keyboard's buttons: they wake the focus, B or Escape goes back (over a text
## already read, on to the next), and Start, X, Y, E or Tab opens the team from the map. A touch puts the focus away.
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		keys.active = false
		return
	if not (event is InputEventJoypadButton or event is InputEventKey \
			or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.5)):
		return
	keys.active = true
	if _is_run(event):
		# On the map B is for running, held; the way back to the title is Escape or the phone's own.
		if not event.pressed or _on_free_map():
			_run_held = event.pressed
			world.running = _run_held or pad.run
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("ui_cancel"):
		_back("button")
		get_viewport().set_input_as_handled()
	elif _is_team(event) and team_button.visible and not dialog.visible and not battle_view.visible and not screens.visible and not world.locked:
		_open_team()
		get_viewport().set_input_as_handled()


static func _is_team(event: InputEvent) -> bool:
	return (event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_START, JOY_BUTTON_X, JOY_BUTTON_Y]) \
			or (event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_E, KEY_TAB])


static func _is_run(event: InputEvent) -> bool:
	return (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B) \
			or (event is InputEventKey and event.keycode == KEY_SHIFT)


func _on_free_map() -> bool:
	return in_world and not dialog.visible and not battle_view.visible and not screens.visible


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_action()


## One step back: from a list over a fight to the fight, from a screen to the one before it. The map
## asks before the title and the title before closing, and back is the no to both: pressed on and on
## it leaves nothing. A phone may send its own request after a controller's button `by` which this
## one came: the two count as one.
func _back(by := "system") -> void:
	var now := Time.get_ticks_msec()
	if by != _backed_by and now - _backed_at < 250:
		return
	_backed_at = now
	_backed_by = by
	if dialog.at_question():
		if by != "button" or dialog.answers_ready():
			dialog.refuse()
	elif dialog.visible and by == "button" and not darts.visible:
		dialog.advance()
	elif battle_view.visible:
		battle_view.back()
	elif in_world and not dialog.visible and not battle_view.visible and not screens.visible:
		# A fade or somebody walking in: the story would go on over the title.
		if world.locked:
			return
		if not await _asks("", "", [texts.t("leave_map" if save.started() else "leave_map_new")]):
			return
		if save.started():
			_keep()
		_show_title()
	elif in_world and screens.visible and not dialog.visible and not battle_view.visible:
		screens.back()
	elif not in_world and at_title:
		dialog.ask("", "", [texts.t("leave_game")], [texts.t("yes"), texts.t("not_now")], 1)
		if await dialog.answered == 0:
			leave.call()
	elif not in_world:
		_show_title()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and in_world and save.started():
		_keep()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		world.set_hour(clock.call())
		_look_at_the_day()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()
