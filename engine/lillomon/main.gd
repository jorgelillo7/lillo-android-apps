extends "res://story/encounters.gd"
## Lillomon: wires the rules (game/) to the screens (view/), the story of the beta and input.
## staging.gd, which is not in the package, opens it at any place or screen from the command line.

## The most one frame adds to the time played, in seconds: the long frame that follows a pause or
## the app coming back from the background is not time played.
const PLAYED_FRAME_MOST := 1.0

## Pictures of fights under the sky, and the roofed maps that are open to it: a fight under a roof
## shows none of the first anywhere else.
const OPEN_AIR := ["campo", "humedal", "pinar", "vega", "barrio", "estacion", "maqueta", "pista", "playa"]
const COURTYARDS := ["claustro"]

## Closes the game; a test puts its own in its place.
var leave := func() -> void: get_tree().quit()


func _ready() -> void:
	RenderingServer.set_default_clear_color(LillomonPalette.INK)
	_controller_buttons()
	rng.randomize()
	var audio := LilloAudio.new(LilloAudio.load_effects(LillomonSound.EFFECTS))
	add_child(audio)
	LillomonSound.audio = audio
	audio.click_on_buttons("click")
	add_child(world)
	add_child(layer)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.theme = LilloTheme.build(LillomonFonts.title(), LillomonPalette.BUTTON, LillomonPalette.INK)
	LillomonWidgets.square_buttons(ui.theme)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	ui.add_child(pad)
	# Deferred: the world has to lay the map on the new screen first.
	get_viewport().size_changed.connect(_seat_goal, CONNECT_DEFERRED)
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
	banner.blocked = _screen_taken
	banner.player = _player_rect
	banner.kept_clear = _controls
	banner.free_screen = func() -> Rect2: return Rect2(Vector2.ZERO, corner.size).grow_individual(-corner.get_theme_constant("margin_left"), -corner.get_theme_constant("margin_top"), -corner.get_theme_constant("margin_right"), -corner.get_theme_constant("margin_bottom"))
	ui.add_child(banner)
	screens.texts = texts
	battle_view.texts = texts
	ui.add_child(battle_view)
	ui.add_child(screens)
	darts.texts = texts
	ui.add_child(darts)
	padel.texts = texts
	ui.add_child(padel)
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
	_begin()


## With the screens in place, takes up the game last kept, behind the title.
func _begin() -> void:
	save = LillomonSave.load_from(LilloSettings.PATH, LillomonSave.last_slot())
	_set_speed()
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
	save.flags[LillomonSave.TOLD_TECHNIQUES] = true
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
	await _tell_techniques()


## Tells a game, once, that its creatures know techniques it never saw them learn, and that one
## nobody picked techniques for uses another three.
func _tell_techniques() -> void:
	if save.flags.get(LillomonSave.TOLD_TECHNIQUES, false):
		return
	save.flags[LillomonSave.TOLD_TECHNIQUES] = true
	var all: Array = (save.party + save.box).filter(func(m: LillomonMonster) -> bool: return m.taught == "")
	var unseen := func(t: String) -> bool: return LillomonTechniques.TOLD_ON_LOADING.has(t)
	if all.any(func(m: LillomonMonster) -> bool: return m.learnt().any(unseen)):
		var moved := all.any(func(m: LillomonMonster) -> bool:
			return m.chosen.is_empty() and (m.techniques().any(unseen) or (not m.places.is_empty() and m.places.any(func(t: String) -> bool: return not m.techniques().has(t)))))
		await _tell(texts.t("new_techniques") + (" " + texts.t("new_techniques_moved") if moved else ""))
	_keep()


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
	elif padel.visible:
		padel.swing()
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
		_seat_goal.call_deferred()
	if minimap.visible and (minimap.map != world.map or minimap.player != world.player_at or _minimap_goal != goal.text):
		_minimap_goal = goal.text
		var turned := minimap.map != world.map
		minimap.show_place(world.map, world.player_at, LillomonAtlas.heading(save, world.map))
		if turned:
			_seat_goal.call_deferred()


func _process(delta: float) -> void:
	if in_world:
		save.played += minf(delta, PLAYED_FRAME_MOST)
	_wait_for_the_whale(delta)
	_wait_for_the_lost_one(delta)
	_show_minimap()
	goal.modulate.a = 0.0 if banner.visible else 1.0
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
	return in_world and not dialog.visible and not battle_view.visible and not screens.visible and not darts.visible and not padel.visible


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
	if padel.visible:
		padel.skip()
	elif darts.visible:
		darts.skip()
	elif dialog.at_question():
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
