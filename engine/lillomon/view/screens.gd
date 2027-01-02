## The screens before the world: the title, who you are, and the choice of a first lillomon.
class_name LillomonScreens
extends Control

signal play_pressed
signal slot_chosen(slot: int)
signal slot_erased(slot: int)
signal slots_closed
signal back_room_picked(group: Array)
## What a master is to teach: {who, technique, at}, {} when the player walks away.
signal lesson_picked(lesson: Dictionary)
signal hero_chosen(hero: String)
signal difficulty_chosen(difficulty: String)
signal starter_chosen(species: String)
signal team_closed
signal shop_closed
signal demo_closed
signal lillostela_closed
## The name picked for the Lillostela; "" for none.
signal name_chosen(called: String)
## A trial picked on the board; "" when the board is closed.
signal trial_picked(id: String)
## The knight picked on the board of the jousts, "" to leave it.
signal joust_picked(id: String)
## The creatures picked to ride, [] when the player walks away.
signal riders_picked(group: Array)
## A halt chosen at a station's panel; "" for none.
signal halt_picked(map: String)
signal speed_changed

## The side of a creature in the record of the first win over the champion: its picture, one to one.
## The creature that is a dummy: offered one out of a fight, it says so.
const WEARS_ITS_OWN := "chupetoso"
const RECORD_CREATURE := 64.0
## The Lillostela's sheet and where things go on it, in its own pixels: the title's band, the
## band of who, the place of how long, the first ring's corner, the step between rings and a ring's side.
const LILLOSTELA := Vector2(360, 480)
const LILLOSTELA_TITLE := Rect2(48, 39, 264, 39)
## The hero's height in metres, the ruler of the bestiary's height row; the row's height and the
## most its two silhouettes may take across.
const HERO_METRES := 1.35
const HEIGHT_ROW := 96.0
const HEIGHT_WIDEST := 260.0
const LILLOSTELA_NAME := Rect2(48, 92, 264, 28)
const LILLOSTELA_TIME := Rect2(48, 412, 220, 30)
## Where the mention of the three legendaries goes, under who.
const LILLOSTELA_MENTION := Rect2(48, 121, 264, 24)
const LILLOSTELA_FIRST := Vector2(48, 150)
const LILLOSTELA_STEP := Vector2(96, 90)
const LILLOSTELA_SLOT := 72.0

var texts: LillomonTexts
## Whose rematch the goal line tells of, "" for none.
var rematch := ""
var _holder: MarginContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false


var _sheet: Control
## Where the phone's back button goes from a screen opened inside another; none closes them all.
var _up := Callable()
## What lays the map of the line out again when the screen turns.
var _line_turned := Callable()


## True when a sheet is laid out sideways. A screen wider than tall but narrower than the fight's
## WIDE_ROOM, a handheld's near-square one, takes the upright sheet at its full size: the sideways
## one would be made smaller to fit, and hard to read.
func _wide() -> bool:
	var view := get_viewport().get_visible_rect().size
	return view.x > view.y and view.x >= LillomonBattleView.WIDE_ROOM


func _open(colour: Color) -> VBoxContainer:
	for child in get_children():
		child.queue_free()
	visible = true
	var view := get_viewport().get_visible_rect().size
	var sheet := colour == LillomonPalette.PAPER
	var back: Control = LillomonWidgets.cloth() if sheet else ColorRect.new()
	if not sheet:
		back.color = colour
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	_holder = MarginContainer.new()
	_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_holder)
	LilloSafeArea.attach(_holder)
	var centre := CenterContainer.new()
	_holder.add_child(centre)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	column.custom_minimum_size = Vector2(560, 0)
	if sheet:
		var page := PanelContainer.new()
		page.add_theme_stylebox_override("panel", LillomonWidgets.page(12 if _wide() else 20))
		page.modulate.a = 0.0 if _wide() else 1.0
		if _wide():
			column.add_theme_constant_override("separation", 8)
		centre.add_child(page)
		page.add_child(column)
		if not resized.is_connected(_refit):
			resized.connect(_refit)
		_sheet = page
		_shrink_to_fit(page)
	else:
		centre.add_child(column)
	return column


## A turned phone: the sheet that is open goes back to its own size and is fitted again.
func _refit() -> void:
	if is_instance_valid(_sheet) and visible:
		_sheet.scale = Vector2.ONE
		_sheet.modulate.a = 0.0
		if _sheet.has_meta(SCROLLED):
			var scroll: ScrollContainer = _sheet.get_meta(SCROLLED)
			scroll.custom_minimum_size.y = scroll.get_child(0).get_combined_minimum_size().y
		(_sheet.get_parent() as Container).queue_sort()
		_shrink_to_fit(_sheet)


## Fits a sheet whose contents have come out bigger than the screen: one that is too tall scrolls,
## all but its last row, which stays in reach under the list; only one too wide is made smaller.
func _shrink_to_fit(page: Control) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(page):
		return
	page.modulate.a = 1.0
	var screen := Rect2(global_position, size).grow(-12.0)
	var reach := _reach(page, Rect2(page.global_position, page.size))
	if screen.encloses(reach):
		return
	if reach.size.y > screen.size.y:
		var scroll := _scrolled(page)
		scroll.custom_minimum_size.y = maxf(SCROLL_LEAST, scroll.size.y - (reach.size.y - screen.size.y))
		await get_tree().process_frame
		await get_tree().process_frame
		if not is_instance_valid(page):
			return
		scroll.scroll_vertical = page.get_meta(SCROLL_TO, 0)
		reach = _reach(page, Rect2(page.global_position, page.size))
		if screen.encloses(reach):
			return
	var by := minf(1.0, minf(screen.size.x / reach.size.x, screen.size.y / reach.size.y))
	page.pivot_offset = Vector2.ZERO
	page.scale = Vector2(by, by)
	page.global_position = screen.position + (screen.size - reach.size * by) / 2.0 - (reach.position - page.global_position) * by


## The list of `page` that scrolls: its column, all but the last row, moved into one the first
## time it is asked for.
func _scrolled(page: Control) -> ScrollContainer:
	if page.has_meta(SCROLLED):
		return page.get_meta(SCROLLED)
	var column: VBoxContainer = page.get_child(0)
	var foot: Control = column.get_child(column.get_child_count() - 1)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", column.get_theme_constant("separation"))
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for child in column.get_children():
		if child != foot:
			column.remove_child(child)
			list.add_child(child)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.custom_minimum_size.y = list.get_combined_minimum_size().y
	scroll.add_child(list)
	column.add_child(scroll)
	column.move_child(scroll, 0)
	page.set_meta(SCROLLED, scroll)
	return scroll


## How far down the list of the sheet that is open has been scrolled.
func _scrolled_by() -> int:
	if not visible or not is_instance_valid(_sheet) or not _sheet.has_meta(SCROLLED):
		return 0
	return (_sheet.get_meta(SCROLLED) as ScrollContainer).scroll_vertical


## The rectangle `node` and everything shown inside it reach, starting from `so_far`. What a
## scrolling list holds is not counted: it is cut to the list.
func _reach(node: Control, so_far: Rect2) -> Rect2:
	for child in node.get_children():
		if child is Control and child.visible:
			so_far = so_far.merge(Rect2(child.global_position, child.size))
			if not child is ScrollContainer:
				so_far = _reach(child, so_far)
	return so_far


## The phone's back button on a screen opened from the world: whichever it is, it closes.
func back() -> void:
	if _up.is_valid():
		var up := _up
		_up = Callable()
		up.call()
		return
	team_closed.emit()
	shop_closed.emit()
	demo_closed.emit()
	lillostela_closed.emit()


func close() -> void:
	visible = false
	_up = Callable()
	for child in get_children():
		child.queue_free()


## Where the children and their lillomon stand on the cover.
const COVER_FOCUS := Vector2(0.5, 0.66)
## On a wide screen the cover stands whole in this share of the width and the title takes the rest.
const COVER_POSTER_SHARE := 0.4
## How dark the cover goes behind the screens that open a game.
const COVER_DIM := 0.6
## The grey sentence under a technique's name on the page that picks them: 12 dp, no smaller.
const ABOUT_FONT := 24
## A whole finger across, for the arrows that turn the box's pages.
const PAGE_ARROW := 96.0
const SCROLLED := &"scrolled"
## The game's page on Google Play, which opens in the store's own app.
const STORE := "https://play.google.com/store/apps/details?id=com.jorgelillo.lillomon"
## Where a sheet's list starts when it is drawn again after a tap in it.
const SCROLL_TO := &"scroll_to"
## The least height a list that scrolls keeps.
const SCROLL_LEAST := 160.0


func show_title() -> void:
	var column := _open(LillomonPalette.INK)
	var art := LillomonCover.new()
	art.texture = load("res://assets/title/title.png")
	art.focus = COVER_FOCUS
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(art)
	# Under the holder; a screen being closed may still hold the first places this frame.
	move_child(art, _holder.get_index())
	var centre: CenterContainer = column.get_parent()
	centre.remove_child(column)
	centre.queue_free()
	var page := VBoxContainer.new()
	var view := get_viewport_rect().size
	if view.x > view.y:
		# Sideways the cover is its own wide picture: the heroes on the left, the sky open for the name.
		art.texture = load("res://assets/title/title_wide.png")
		art.focus = Vector2(0.3, 0.5)
		var row := HBoxContainer.new()
		var poster := Control.new()
		poster.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		poster.size_flags_stretch_ratio = COVER_POSTER_SHARE
		row.add_child(poster)
		page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		page.size_flags_stretch_ratio = 1.0 - COVER_POSTER_SHARE
		row.add_child(page)
		_holder.add_child(row)
	else:
		_holder.add_child(page)
	var title := LillomonLogo.new(texts.t("title"), 140)
	page.add_child(title)
	var sub := LillomonWidgets.text(texts.t("subtitle"), 34, LillomonPalette.PAPER, true)
	sub.add_theme_constant_override("outline_size", 10)
	sub.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page.add_child(sub)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(gap)
	column.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(column)
	LilloFx.pop_in(title)
	# The game has no way to know of a new version: its page on the store does, and offers it.
	var newer := LillomonWidgets.button(texts.t("look_for_update"), func() -> void: OS.shell_open(STORE), 22, 60)
	newer.name = "Update"
	newer.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(newer)
	var play := LillomonWidgets.button(texts.t("play"), func() -> void: play_pressed.emit(), 36, 84)
	play.set_meta(LilloKeys.LEAD, true)
	column.add_child(play)
	var beta := LillomonWidgets.text(texts.t("beta") % str(ProjectSettings.get_setting("application/config/version")), 22, LillomonPalette.PAPER)
	beta.add_theme_constant_override("outline_size", 8)
	beta.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	beta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(beta)


## The games kept, one row each: a tap goes on with one or starts one in an empty place. A game
## that exists can be erased from its row, after asking.
## The cover, dimmed, behind a screen that comes before the game has a world to show.
func _cover_behind() -> void:
	var art := LillomonCover.new()
	art.texture = load("res://assets/title/title.png")
	art.focus = COVER_FOCUS
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(art)
	var dim := ColorRect.new()
	dim.color = Color(LillomonPalette.INK, COVER_DIM)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	move_child(art, _holder.get_index())
	move_child(dim, _holder.get_index())


func show_slots(games: Array, note := "") -> void:
	var column := _open(LillomonPalette.PAPER)
	_cover_behind()
	var title := LillomonWidgets.text(texts.t("slots_title"), 44, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	if note != "":
		var said := LillomonWidgets.text(note, 22, LillomonPalette.ACCENT)
		said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(said)
	for slot in games.size():
		var game: LillomonSave = games[slot]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		column.add_child(row)
		var open := Button.new()
		open.custom_minimum_size = Vector2(0, 148 if game.started() else 116)
		open.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for state in ["normal", "hover", "pressed", "focus"]:
			open.add_theme_stylebox_override(state, LillomonWidgets.paper(8))
		open.pressed.connect(func() -> void: slot_chosen.emit(slot))
		row.add_child(open)
		var inside := HBoxContainer.new()
		inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inside.offset_left = 12
		inside.offset_right = -12
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_theme_constant_override("separation", 12)
		open.add_child(inside)
		var face: Control = LillomonWidgets.creature(game.lead().species, 84) if game.started() else Control.new()
		face.custom_minimum_size = Vector2(84, 84)
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_child(face)
		var words := VBoxContainer.new()
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_theme_constant_override("separation", 0)
		inside.add_child(words)
		words.add_child(LillomonWidgets.text(texts.t("slot_name") % (slot + 1), 28, LillomonPalette.INK, true))
		if game.started():
			words.add_child(LillomonWidgets.text(texts.t("slot_line") % [game.lead().name(), game.lead().level, game.stamps.size()], 22, LillomonPalette.INK))
			words.add_child(LillomonWidgets.text(texts.t("map_" + game.map), 20, LillomonPalette.INK))
			words.add_child(LillomonWidgets.text(texts.t("slot_time") % [texts.played(int(game.played)), texts.t("difficulty_" + game.difficulty)], 20, LillomonPalette.MUTED))
			var erase := LillomonWidgets.button("×", func() -> void: _confirm_erase(slot), 30, 148)
			erase.custom_minimum_size.x = 72
			erase.add_theme_stylebox_override("normal", LilloTheme.box(LillomonPalette.MUTED, LillomonPalette.MUTED.darkened(0.3), false, LillomonWidgets.CORNER))
			row.add_child(erase)
		else:
			words.add_child(LillomonWidgets.text(texts.t("slot_empty"), 22, LillomonPalette.MUTED))
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: slots_closed.emit(), 28, 64))


## Asks before the game in `slot` is thrown away.
func _confirm_erase(slot: int) -> void:
	var column := _open(LillomonPalette.PAPER)
	var ask := LillomonWidgets.text(texts.t("erase_sure") % (slot + 1), 34, LillomonPalette.INK, true)
	ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ask.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(ask)
	column.add_child(LillomonWidgets.button(texts.t("no"), func() -> void: play_pressed.emit(), 36, 84))
	column.add_child(LillomonWidgets.button(texts.t("yes_erase"), func() -> void: slot_erased.emit(slot), 28, 64))


func show_heroes() -> void:
	var column := _open(LillomonPalette.PAPER)
	_cover_behind()
	var title := LillomonWidgets.text(texts.t("who"), 56, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	column.add_child(row)
	var view := get_viewport().get_visible_rect().size
	var side := 275.0 if view.x > view.y else 330.0
	for hero in ["chica", "chico"]:
		var card := VBoxContainer.new()
		var face := TextureRect.new()
		face.texture = load("res://assets/portraits/%s.png" % hero)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(side, side)
		face.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		card.add_child(face)
		card.add_child(LillomonWidgets.button(texts.t(hero), func() -> void: hero_chosen.emit(hero), 36, 88))
		row.add_child(card)


## Normal or tough, each with what it means, before the game starts.
func show_difficulty() -> void:
	var column := _open(LillomonPalette.PAPER)
	_cover_behind()
	var view := get_viewport().get_visible_rect().size
	var wide := _wide()
	column.custom_minimum_size.x = 1040.0 if wide else 620.0
	# A near-square screen is short for the upright sheet: both answers stay in sight.
	var short := not wide and view.x > view.y
	if short:
		column.add_theme_constant_override("separation", 8)
	var title := LillomonWidgets.text(texts.t("how_hard"), 44 if short else 54, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var row: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	column.add_child(row)
	for difficulty in [LillomonBattle.NORMAL, "hard"]:
		var card := LillomonWidgets.panel(14)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var inside := VBoxContainer.new()
		inside.add_theme_constant_override("separation", 8)
		card.add_child(inside)
		for line: String in texts.lines("about_" + difficulty):
			inside.add_child(LillomonWidgets.text("· " + line, 26 if wide or short else 30, LillomonPalette.INK))
		inside.add_child(LillomonWidgets.button(texts.t("play_" + difficulty), func() -> void: difficulty_chosen.emit(difficulty), 32, 64 if short else 76))
		row.add_child(card)
	var note := LillomonWidgets.text(texts.t("how_hard_note"), 26, LillomonPalette.MUTED)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(note)


func show_starters() -> void:
	var column := _open(LillomonPalette.PAPER)
	_cover_behind()
	column.add_theme_constant_override("separation", 12)
	var title := LillomonWidgets.text(texts.t("choose"), 46, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var grid := HFlowContainer.new()
	grid.alignment = FlowContainer.ALIGNMENT_CENTER
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	column.add_child(grid)
	var about := LillomonWidgets.text(texts.t("choose_hint"), 26, LillomonPalette.MUTED)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	about.custom_minimum_size = Vector2(0, 76)
	var pick := LillomonWidgets.button(texts.t("pick"), func() -> void: pass, 36, 84)
	pick.disabled = true
	var chosen := {"id": ""}
	pick.pressed.connect(func() -> void:
		if chosen.id != "":
			starter_chosen.emit(chosen.id))
	var cards := {}
	var view := get_viewport().get_visible_rect().size
	var upright := view.y > view.x
	if upright:
		column.custom_minimum_size.x = 652
	for id in LillomonBestiary.STARTERS:
		var d := LillomonBestiary.species(id)
		var card := Button.new()
		card.custom_minimum_size = Vector2(208, 300) if upright else Vector2(178, 240)
		card.add_theme_stylebox_override("normal", LillomonWidgets.paper(8))
		card.add_theme_stylebox_override("hover", LillomonWidgets.paper(8))
		card.add_theme_stylebox_override("pressed", LillomonWidgets.paper(8))
		var inside := VBoxContainer.new()
		inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inside.alignment = BoxContainer.ALIGNMENT_CENTER
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(inside)
		var sprite := LillomonWidgets.creature(id, 192 if upright else 128)
		sprite.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		inside.add_child(sprite)
		var name := LillomonWidgets.text(d.name, 30 if upright else 26, LillomonPalette.INK, true)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inside.add_child(name)
		var chip := LillomonWidgets.element_chip(d.element, texts)
		chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		inside.add_child(chip)
		cards[id] = card
		card.pressed.connect(func() -> void:
			chosen.id = id
			about.text = texts.t("tere_says_" + id) + "\n" + texts.t("about_" + id)
			about.add_theme_color_override("font_color", LillomonPalette.INK)
			pick.disabled = false
			for other in cards:
				cards[other].modulate = Color.WHITE if other == id else Color(1, 1, 1, 0.55))
		grid.add_child(card)
	column.add_child(about)
	column.add_child(pick)


## Milliseconds the team screen is open before its two sound switches take a press: the map's Team button
## lies over it sideways, and its second tap would silence the game.
const TAP_AFTER := 400
## The width of the button that puts the team in order, the same with either of its words.
const SORT_WIDE := 250.0
var _opened_at := 0


## The party and what is in the bag. A tap on a creature opens its page; while `sorting` it picks
## the creature up instead, and a second tap changes its place with the one tapped. `picked` is the
## place of the one in hand, -1 for none; `at` the place a controller starts on.
func show_team(save: LillomonSave, sorting := false, picked := -1, at := 0) -> void:
	_up = (func() -> void: show_team(save)) if sorting else Callable()
	if not visible:
		_opened_at = Time.get_ticks_msec()
	var scrolled := _scrolled_by() if sorting else 0
	var column := _open(LillomonPalette.PAPER)
	_sheet.set_meta(SCROLL_TO, scrolled)
	column.add_theme_constant_override("separation", 10)
	var title := LillomonWidgets.text(texts.t("team"), 46, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var aim := LillomonWidgets.text("▸ " + goal_line(save), 24, LillomonPalette.INK, true)
	aim.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aim.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(aim)
	var view := get_viewport().get_visible_rect().size
	# A near-square screen is short: its buttons go three abreast, on a sheet a little wider.
	var short := view.x > view.y and not _wide()
	var grid := GridContainer.new()
	grid.columns = 2 if _wide() else 1
	column.custom_minimum_size.x = 660.0 if short else 560.0 * grid.columns
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	# Over the list: on a near-square screen what comes under it is out of sight.
	var over := HBoxContainer.new()
	over.add_theme_constant_override("separation", 10)
	column.add_child(over)
	var says := "summary_hint"
	if sorting:
		says = "sort_hint" if picked < 0 else "sort_where"
	var hint := LillomonWidgets.text(texts.t(says), 24, LillomonPalette.ACCENT if sorting else LillomonPalette.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	over.add_child(hint)
	if save.party.size() > 1:
		var sort := LillomonWidgets.button(texts.t("sort_done" if sorting else "sort"), func() -> void: show_team(save, not sorting), 26, 68)
		sort.custom_minimum_size.x = SORT_WIDE
		over.add_child(sort)
	column.add_child(grid)
	for i in save.party.size():
		var row := LillomonWidgets.member(save.party[i], texts, i == 0, i == picked)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.pressed.connect(func() -> void:
			if not sorting:
				show_summary(save, i)
			elif picked < 0:
				show_team(save, true, i, i)
			else:
				save.reorder(picked, i)
				show_team(save, true, -1, i))
		if i == at:
			row.set_meta(LilloKeys.LEAD, true)
		grid.add_child(row)
	var buttons := GridContainer.new()
	buttons.columns = 4 if _wide() else (3 if short else 2)
	buttons.add_theme_constant_override("h_separation", 10)
	buttons.add_theme_constant_override("v_separation", 10)
	column.add_child(buttons)
	for b in [LillomonWidgets.button(texts.t("bag"), func() -> void: show_bag(save), 26, 68),
			LillomonWidgets.button(texts.t("box_count") % save.box.size(), func() -> void: show_box(save), 26, 68),
			LillomonWidgets.button(texts.t("bestiary"), func() -> void: show_bestiary(save), 26, 68),
			LillomonWidgets.button(texts.t("elements"), func() -> void: show_elements(save), 26, 68),
			LillomonWidgets.button(texts.t("pass"), func() -> void: show_pass(save), 26, 68),
			LillomonWidgets.button(texts.t("speed_fast" if save.fast else "speed_normal"), func() -> void:
				save.fast = not save.fast
				speed_changed.emit()
				show_team(save), 26, 68),
			_sound_switch(save, "effects"), _sound_switch(save, "music")]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(b)
	var kept := LillomonWidgets.text(texts.t("saves_itself"), 22, LillomonPalette.MUTED)
	kept.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(kept)
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: team_closed.emit(), 26, 68))


## The button that turns `what` ("effects" or "music") on and off, and says which way it is.
func _sound_switch(save: LillomonSave, what: String) -> Button:
	return LillomonWidgets.button(texts.t(what + ("_on" if LillomonSound.on(what) else "_off")), func() -> void:
		if Time.get_ticks_msec() - _opened_at < TAP_AFTER:
			return
		LillomonSound.switch(what, not LillomonSound.on(what))
		show_team(save), 26, 68)


## Every element with what it hits hard and what hits it hard, and the temperaments.
func show_elements(save: LillomonSave) -> void:
	_up = func() -> void: show_team(save)
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 10)
	var title := LillomonWidgets.text(texts.t("elements"), 40, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	column.add_child(LillomonWidgets.element_chart(2 if _wide() else 1, texts))
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: show_team(save), 28, 64))


## The pass with a place for each stamp, the ones won pressed on it.
func show_pass(save: LillomonSave, places := 9) -> void:
	_up = func() -> void: show_team(save)
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 10)
	var title := LillomonWidgets.text(texts.t("pass_title"), 40, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var count := LillomonWidgets.text(texts.t("pass_count") % [save.stamps.size(), places], 26, LillomonPalette.INK)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(count)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for i in places:
		var won: String = save.stamps[i] if i < save.stamps.size() else ""
		var cell := VBoxContainer.new()
		cell.custom_minimum_size = Vector2(168, 0)
		var mark := TextureRect.new()
		mark.texture = load("res://assets/stamps/%s.png" % (won if won != "" else "empty"))
		mark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mark.custom_minimum_size = Vector2(96, 96)
		mark.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cell.add_child(mark)
		var name := LillomonWidgets.text(texts.t("stamp_" + won) if won != "" else texts.t("pass_empty"), 20,
			LillomonPalette.INK if won != "" else LillomonPalette.MUTED)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(name)
		grid.add_child(cell)
	if save.won_league():
		var apart := HBoxContainer.new()
		apart.name = "ChampionStamp"
		apart.alignment = BoxContainer.ALIGNMENT_CENTER
		apart.add_theme_constant_override("separation", 12)
		var gold := TextureRect.new()
		gold.texture = load("res://assets/stamps/%s.png" % LillomonSave.CHAMPION_STAMP)
		gold.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		gold.custom_minimum_size = Vector2(96, 96)
		gold.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		apart.add_child(gold)
		var named := LillomonWidgets.text(texts.t("stamp_" + LillomonSave.CHAMPION_STAMP), 26, LillomonPalette.GOLD_INK, true)
		named.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		apart.add_child(named)
		column.add_child(apart)
		if save.flags.has("stage_seconds"):
			var when := LillomonWidgets.text(texts.t("stage_record") % texts.played(int(save.flags.stage_seconds)), 20, LillomonPalette.GOLD_INK)
			when.name = "StageRecord"
			when.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			column.add_child(when)
	if not save.champion_record.is_empty():
		column.add_child(_champion_record(save.champion_record))
	if save.beat_old_ones():
		var cup := HBoxContainer.new()
		cup.name = "OldOnesRecord"
		cup.alignment = BoxContainer.ALIGNMENT_CENTER
		cup.add_theme_constant_override("separation", 10)
		cup.add_child(LillomonWidgets.object("copa", 40))
		var beaten := LillomonWidgets.text(texts.t("antiguos_record") % texts.played(int(save.flags.get(LillomonSave.OLD_ONES_SECONDS, 0))), 22, LillomonPalette.GOLD_INK, true)
		beaten.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cup.add_child(beaten)
		column.add_child(cup)
	var joined: Array = save.wayfarers()
	if not joined.is_empty():
		var way := HBoxContainer.new()
		way.name = "WayStamps"
		way.alignment = BoxContainer.ALIGNMENT_CENTER
		way.add_theme_constant_override("separation", 10)
		var whole: bool = joined.size() == LillomonMaps.legends().size()
		var said := LillomonWidgets.text(texts.t("pass_andariegos") + (" · " + texts.t("lillostela_mention") if whole else ""), 22, LillomonPalette.INK, true)
		said.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		way.add_child(said)
		for species: String in joined:
			var mark := TextureRect.new()
			mark.texture = load("res://assets/stamps/paso_%s.png" % species)
			mark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			mark.custom_minimum_size = Vector2(48, 48)
			mark.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			way.add_child(mark)
		column.add_child(way)
	var tied: Array = LillomonJousts.ribbons(save)
	if not tied.is_empty():
		var lance := HBoxContainer.new()
		lance.name = "Ribbons"
		lance.alignment = BoxContainer.ALIGNMENT_CENTER
		lance.add_theme_constant_override("separation", 10)
		var said := LillomonWidgets.text(texts.t("pass_ribbons"), 22, LillomonPalette.INK, true)
		said.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lance.add_child(said)
		for id: String in tied:
			lance.add_child(ribbon(LillomonJousts.knight(id), 40.0))
		column.add_child(lance)
	if LillomonPachanga.pennant(save):
		var beach := HBoxContainer.new()
		beach.name = "Pachanga"
		beach.alignment = BoxContainer.ALIGNMENT_CENTER
		beach.add_theme_constant_override("separation", 12)
		beach.add_child(LillomonWidgets.pennant(44.0, LillomonPachanga.golden(save)))
		var streak := LillomonWidgets.text(texts.t("pass_pachanga") % LillomonPachanga.record(save), 22, LillomonPalette.INK, true)
		streak.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		beach.add_child(streak)
		if LillomonPachanga.golden(save):
			var photo := LillomonWidgets.button(texts.t("pass_photo"), func() -> void: show_photo(save, true), 22, 48)
			photo.name = "SeePhoto"
			beach.add_child(photo)
		column.add_child(beach)
	if save.won_league():
		var sheets := HBoxContainer.new()
		sheets.alignment = BoxContainer.ALIGNMENT_CENTER
		sheets.add_theme_constant_override("separation", 10)
		var again := LillomonWidgets.button(texts.t("pass_lillostela"), func() -> void: show_lillostela(save, true), 24, 56)
		again.name = "SeeLillostela"
		again.custom_minimum_size.x = 320.0 if not save.flags.get(LillomonJousts.WON, false) else 250.0
		sheets.add_child(again)
		if save.flags.get(LillomonJousts.WON, false):
			var other := LillomonWidgets.button(texts.t("pass_rural"), func() -> void: show_lillostela(save, true, true), 24, 56)
			other.name = "SeeRural"
			other.custom_minimum_size.x = 250.0
			sheets.add_child(other)
		column.add_child(sheets)
		var named := LillomonWidgets.button(texts.t("pass_name") % save.called if save.called != "" else texts.t("pass_no_name"), func() -> void: show_names(save, true), 24, 56)
		named.name = "PickName"
		named.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		named.custom_minimum_size.x = 320.0
		column.add_child(named)
	if save.flags.get(LillomonAlbum.DIPLOMA, false):
		var signed := HBoxContainer.new()
		signed.name = "AlbumDiploma"
		signed.alignment = BoxContainer.ALIGNMENT_CENTER
		signed.add_theme_constant_override("separation", 10)
		var seal := TextureRect.new()
		seal.texture = load("res://assets/stamps/diploma.png")
		seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		seal.custom_minimum_size = Vector2(48, 48)
		seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		signed.add_child(seal)
		var words := LillomonWidgets.text(texts.t("pass_album"), 22, LillomonPalette.INK, true)
		words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		signed.add_child(words)
		column.add_child(signed)
	var diplomas: Array = LillomonTrials.diplomas(save)
	if not diplomas.is_empty():
		var row := HBoxContainer.new()
		row.name = "Diplomas"
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 10)
		var seal := TextureRect.new()
		seal.texture = load("res://assets/stamps/diploma.png")
		seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		seal.custom_minimum_size = Vector2(48, 48)
		seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		row.add_child(seal)
		var won := LillomonWidgets.text(texts.t("pass_diplomas") % [diplomas.size(), LillomonTrials.TRIALS.size()], 22, LillomonPalette.INK, true)
		won.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(won)
		column.add_child(row)
	var gang: Array = LillomonMaps.graded()
	var beaten: Array = gang.filter(func(id: String) -> bool: return save.flags.get("beat_" + id, false))
	if not beaten.is_empty():
		var pins := LillomonWidgets.text(texts.t("pass_pins") % [beaten.size(), gang.size(),
			", ".join(beaten.map(func(id: String) -> String: return texts.t("name_" + id)))], 22, LillomonPalette.INK)
		pins.name = "Pins"
		pins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pins.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		LillomonWidgets.fit(pins, 540.0)
		column.add_child(pins)
	var polished: Array = LillomonGang.polished(save)
	if not polished.is_empty():
		var shine := LillomonWidgets.text(texts.t("pass_polished") % [polished.size(), gang.size()], 22, LillomonPalette.GOLD_INK, true)
		shine.name = "Polished"
		shine.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(shine)
	var hint := LillomonWidgets.text(texts.t("pass_hint"), 22, LillomonPalette.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(hint, 540.0)
	column.add_child(hint)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	for b in [LillomonWidgets.button(texts.t("atlas"), func() -> void: show_atlas(save), 28, 64),
			LillomonWidgets.button(texts.t("back"), func() -> void: show_team(save), 28, 64)]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		foot.add_child(b)
	column.add_child(foot)


## The map of the Corredor: the places seen, where the player is and where the goal lies. Opened
## from the pass, or `from_world`, by the minimap: back then closes it.
func show_atlas(save: LillomonSave, from_world := false, page := -1) -> void:
	_up = Callable() if from_world else func() -> void: show_pass(save)
	if page < 0:
		page = LillomonAtlas.sheet_of(save.map)
	if not visible:
		_opened_at = Time.get_ticks_msec()
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 10)
	var title := LillomonWidgets.text(texts.t("atlas_title"), 40, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var aim := LillomonWidgets.text("▸ " + goal_line(save), 22, LillomonPalette.INK, true)
	aim.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aim.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(aim)
	var view := get_viewport().get_visible_rect().size
	# What the title, the goal, the hint and the button leave of the screen.
	var known := LillomonAtlas.known(save)
	var toward: String = LillomonAtlas.heading(save, save.map).map
	# Another sheet is offered once the game has been to a place on it, or is sent to one.
	var pages: Array = []
	for other in LillomonAtlas.SHEETS.size():
		if other == page or (toward != "" and LillomonAtlas.sheet_of(toward) == other) \
				or known.keys().any(func(map: String) -> bool: return LillomonAtlas.sheet_of(map) == other):
			pages.append(other)
	if pages.size() > 1:
		var turn: Container = HBoxContainer.new() if _wide() else HFlowContainer.new()
		turn.name = "Sheets"
		turn.alignment = BoxContainer.ALIGNMENT_CENTER
		for gap: String in ["separation", "h_separation", "v_separation"]:
			turn.add_theme_constant_override(gap, 10)
		for other: int in pages:
			var tab := LillomonWidgets.button(texts.t("atlas_sheet_%d" % other), func() -> void: show_atlas(save, from_world, other), 20, 44)
			tab.disabled = other == page
			turn.add_child(tab)
		column.add_child(turn)
	var sheet := LillomonAtlasSheet.new(known, save.map, toward, texts,
		Vector2(view.x - 96.0, view.y - (386.0 if pages.size() > 1 else 330.0)), page)
	sheet.name = "Sheet"
	sheet.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.custom_minimum_size.x = maxf(560.0, sheet.custom_minimum_size.x)
	column.add_child(sheet)
	var hint := LillomonWidgets.text(texts.t("atlas_hint"), 20, LillomonPalette.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(hint, 540.0)
	column.add_child(hint)
	column.add_child(LillomonWidgets.button(texts.t("back"), back, 28, 64))


## The first win over the champion: when, and the team that did it, each creature small over its level.
func _champion_record(record: Dictionary) -> Control:
	var section := VBoxContainer.new()
	section.name = "ChampionRecord"
	section.add_theme_constant_override("separation", 2)
	var heading := LillomonWidgets.text(texts.champion_record(record), 24, LillomonPalette.GOLD_INK, true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	section.add_child(heading)
	var team := HBoxContainer.new()
	team.alignment = BoxContainer.ALIGNMENT_CENTER
	team.add_theme_constant_override("separation", 10)
	section.add_child(team)
	for member: Array in record.team:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		cell.add_child(LillomonWidgets.creature(member[0], RECORD_CREATURE))
		var level := LillomonWidgets.text(texts.t("level") % int(member[1]), 18, LillomonPalette.INK)
		level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(level)
		team.add_child(cell)
	return section


## What the player is after now, in words.
func goal_line(save: LillomonSave) -> String:
	var goal := save.goal()
	var line := texts.t(goal[0]) % [goal[1], goal[2]] if goal[2] > 0 else texts.t(goal[0])
	if rematch != "":
		var where: String = LillomonMaps.trainers()[rematch]
		var who := LillomonMaps.npc(where, rematch)
		line += "\n▸ " + texts.t("goal_rematch") % [texts.t("name_" + who.get("name", rematch)), texts.t("map_" + where)]
	if save.dealers_held():
		line += "\n▸ " + texts.t("deal_goal")
	var match := save.big_match()
	if match >= LillomonSave.PARTNERS:
		line += "\n▸ " + texts.t("partido_goal_ready")
	elif match >= 0:
		line += "\n▸ " + texts.t("partido_goal") % match
	if save.won_league() and save.wayfarers().size() < LillomonMaps.legends().size():
		line += "\n▸ " + texts.t("andariegos_goal") % save.wayfarers().size()
	if LillomonJousts.sought(save.flags):
		line += "\n▸ " + texts.t("dudu_goal")
	if save.fossil() == "ready":
		line += "\n▸ " + texts.t("fossil_goal_ready")
	elif save.fossil() == "asked":
		var left: Array = ON_ERRAND.filter(func(thing: String) -> bool: return not save.flags.get("has_" + thing, false))
		line += "\n▸ " + texts.t("fossil_goal") % ", ".join(left.map(func(thing: String) -> String: return texts.t("falta_" + thing)))
	return line


## One creature of the party in full: its figures, temperament, techniques and how far its
## next level is.
func show_summary(save: LillomonSave, index: int) -> void:
	_up = func() -> void: show_team(save)
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 8)
	var view := get_viewport().get_visible_rect().size
	var wide := _wide()
	column.custom_minimum_size.x = 1120.0 if wide else 560.0
	var m: LillomonMonster = save.party[index]
	var page: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	page.add_theme_constant_override("separation", 12)
	column.add_child(page)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(left)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	left.add_child(head)
	head.add_child(LillomonWidgets.creature(m.species, 150.0 if wide else 170.0))
	var who := VBoxContainer.new()
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(who)
	who.add_child(LillomonWidgets.text("%s  %s" % [m.name(), texts.t("level") % m.level], 34, LillomonPalette.INK, true))
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 6)
	for element: String in m.elements():
		chips.add_child(LillomonWidgets.element_chip(element, texts))
	chips.add_child(LillomonWidgets.temper_chip(m.temperament, texts))
	who.add_child(chips)
	if m.don() != "":
		var don := LillomonWidgets.text(texts.t("don_line") % [texts.t("don_" + m.don()), texts.t("don_about_" + m.don() + ("_awake" if m.awake() else ""))] + ("" if m.awake() else " " + texts.t("don_sleeps") % LillomonMonster.DON_WAKES), 22, LillomonPalette.INK)
		don.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		LillomonWidgets.fit(don, 330.0)
		who.add_child(don)
	var temper := LillomonWidgets.text(texts.t("temper_about_" + m.temperament) + " " + texts.t("temper_hour_" + m.temperament), 22, LillomonPalette.MUTED)
	temper.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(temper, 330.0)
	who.add_child(temper)
	var figures := GridContainer.new()
	figures.columns = 5
	figures.add_theme_constant_override("h_separation", 6)
	left.add_child(figures)
	for figure in [["hp", "%d/%d" % [m.hp, m.max_hp()]], ["breath", "%d/%d" % [m.aliento, m.max_aliento()]],
			["attack", str(m.stat("attack"))], ["defence", str(m.stat("defence"))], ["speed", str(m.stat("speed"))]]:
		var cell := LillomonWidgets.panel(8)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var inside := VBoxContainer.new()
		inside.add_theme_constant_override("separation", 0)
		cell.add_child(inside)
		for piece in [LillomonWidgets.text(texts.t("stat_name_" + figure[0]), 20, LillomonPalette.MUTED),
				LillomonWidgets.text(figure[1], 26, LillomonPalette.INK, true)]:
			piece.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			inside.add_child(piece)
		figures.add_child(cell)
	var xp := LillomonWidgets.bar(LillomonPalette.XP, 10)
	xp.max_value = m.xp_to_next()
	xp.value = m.xp
	left.add_child(xp)
	var left_to_go := LillomonWidgets.text(texts.t("max_level") if m.level >= LillomonMonster.MAX_LEVEL
		else texts.t("xp_left") % [maxi(1, m.xp_to_next() - m.xp), m.level + 1], 22, LillomonPalette.MUTED)
	left_to_go.custom_minimum_size.y = 30
	left.add_child(left_to_go)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 6)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if wide:
		var scroll := ScrollContainer.new()
		scroll.follow_focus = true
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.custom_minimum_size.y = view.y - 150.0
		scroll.add_child(right)
		page.add_child(scroll)
	else:
		page.add_child(right)
	for t in m.techniques():
		right.add_child(LillomonWidgets.technique_card(t, m, texts, 540.0))
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	column.add_child(buttons)
	var first: Control = LillomonWidgets.button(texts.t("make_lead"), func() -> void:
		save.lead_with(index)
		show_team(save), 26, 64)
	if index == 0:
		# Nothing to press: a mark that says so, not a button that looks broken.
		first = CenterContainer.new()
		first.add_child(LillomonWidgets.chip(texts.t("leads"), LillomonPalette.BUTTON_LIP))
	var pick := LillomonWidgets.button(texts.t("pick_techniques"), func() -> void: show_techniques(save, index), 26, 64)
	for b in [first, pick, LillomonWidgets.button(texts.t("back"), func() -> void: show_team(save), 26, 64)]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(b)


## Every technique the creature has learnt, to tick the ones it uses: up to LillomonTechniques.KNOWN.
func show_techniques(save: LillomonSave, index: int, picked: Array = []) -> void:
	_up = func() -> void: show_summary(save, index)
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 8)
	var view := get_viewport().get_visible_rect().size
	var wide := _wide()
	var m: LillomonMonster = save.party[index]
	var now: Array = picked if not picked.is_empty() else m.techniques()
	var title := LillomonWidgets.text(texts.t("pick_title") % [m.name(), now.size(), LillomonTechniques.KNOWN], 30, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var hint := LillomonWidgets.text(texts.t("pick_hint") % LillomonTechniques.KNOWN, 20, LillomonPalette.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(hint)
	var grid := GridContainer.new()
	grid.columns = 2 if wide else 1
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	column.add_child(grid)
	var rows: Array[Button] = []
	# Every row as tall as the tallest, so the list reads as a table.
	var even := func() -> void:
		var tall := 0.0
		for row: Button in rows:
			tall = maxf(tall, row.custom_minimum_size.y)
		for row: Button in rows:
			row.custom_minimum_size.y = tall
	for t: String in m.learnt():
		var on := now.has(t)
		var row := Button.new()
		row.toggle_mode = false
		row.custom_minimum_size = Vector2(540 if wide else 620, 74 if wide else 92)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			var box := LillomonWidgets.paper(8)
			box.border_color = LillomonPalette.ELEMENT[LillomonTechniques.element(t)] if on else LillomonPalette.INK
			box.set_border_width_all(4 if on else 2)
			row.add_theme_stylebox_override(state, box)
		var inside := HBoxContainer.new()
		inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inside.offset_left = 14
		inside.offset_right = -14
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_theme_constant_override("separation", 10)
		row.add_child(inside)
		var tick := PanelContainer.new()
		var tick_box := LillomonWidgets.paper(0)
		tick_box.bg_color = LillomonPalette.BUTTON if on else LillomonPalette.PAPER
		tick_box.border_color = LillomonPalette.BUTTON_LIP if on else LillomonPalette.MUTED
		tick.add_theme_stylebox_override("panel", tick_box)
		tick.custom_minimum_size = Vector2(34, 34)
		tick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mark := LillomonWidgets.text("✓" if on else "", 24, LillomonPalette.PAPER)
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tick.add_child(mark)
		inside.add_child(tick)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_theme_constant_override("separation", 0)
		inside.add_child(words)
		words.add_child(LillomonWidgets.text(LillomonTechniques.label(t, m.rank(), texts.language), 24 if wide else 28, LillomonPalette.INK, true))
		var lines: PackedStringArray = LillomonWidgets.technique_about(t, m, texts).split("\n")
		var about := LillomonWidgets.text(lines[0] if lines.size() == 1 else "%s · %s" % [lines[0], lines[lines.size() - 1]], ABOUT_FONT, LillomonPalette.MUTED)
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		about.custom_minimum_size.x = 360 if wide else 430
		LillomonWidgets.fit(about, 360.0 if wide else 430.0)
		row.custom_minimum_size.y = maxf(row.custom_minimum_size.y, 56.0 + about.custom_minimum_size.y)
		rows.append(row)
		about.minimum_size_changed.connect(func() -> void:
			row.custom_minimum_size.y = maxf(row.custom_minimum_size.y, 56.0 + about.custom_minimum_size.y)
			even.call())
		words.add_child(about)
		var chips := VBoxContainer.new()
		chips.alignment = BoxContainer.ALIGNMENT_CENTER
		chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chips.add_theme_constant_override("separation", 4)
		inside.add_child(chips)
		chips.add_child(LillomonWidgets.element_chip(LillomonTechniques.element(t), texts))
		if m.taught == t:
			chips.add_child(LillomonWidgets.chip(texts.t("dojo_chip"), LillomonPalette.GOLD_INK))
		row.pressed.connect(func() -> void:
			var next: Array = now.duplicate()
			if on:
				next.erase(t)
			elif next.size() < LillomonTechniques.KNOWN:
				next.append(t)
			if not next.is_empty():
				show_techniques(save, index, next))
		grid.add_child(row)
	even.call()
	var done := LillomonWidgets.button(texts.t("pick_done"), func() -> void:
		if m.choose(now):
			show_summary(save, index)
		else:
			show_techniques(save, index, now), 26, 64)
	done.disabled = not now.any(func(t: String) -> bool: return LillomonTechniques.hits(t))
	column.add_child(done)


## The end of the demo: thanks, how the game went, and a button that shares it with questions to answer.
## Who the Lillostela is made out to: the name picked and what they are, or only what they are.
func lillostela_line(save: LillomonSave) -> String:
	var what := texts.t("lillostela_of_" + save.hero)
	return what if save.called == "" else texts.t("lillostela_named") % [save.called, what]


## The names to pick from for the Lillostela, none, and a way out that leaves the name as it was.
## Says `name_chosen`; `from_pass` writes the name in the save and goes back to the pass.
func show_names(save: LillomonSave, from_pass := false) -> void:
	var done := func(called: String) -> void:
		if from_pass:
			save.called = called
			show_pass(save)
		name_chosen.emit(called)
	var shut := func() -> void: done.call(save.called)
	_up = shut
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 10)
	var title := LillomonWidgets.text(texts.t("name_title"), 36, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var asks := LillomonWidgets.text(texts.t("name_ask"), 22, LillomonPalette.INK)
	asks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	asks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(asks, 540.0)
	column.add_child(asks)
	var grid := GridContainer.new()
	grid.name = "Names"
	grid.columns = 5 if _wide() else 4
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for called: String in LillomonSave.NAMES:
		var pick := LillomonWidgets.button(called, func() -> void: done.call(called), 26, 60 if _wide() else 68)
		pick.name = "Name_" + called
		pick.custom_minimum_size.x = 128.0
		if called == save.called:
			pick.set_meta(&"picked", true)
			for state in ["normal", "hover", "pressed"]:
				pick.add_theme_stylebox_override(state, LillomonWidgets.paper(4))
			for state in ["font_color", "font_hover_color", "font_pressed_color"]:
				pick.add_theme_color_override(state, LillomonPalette.INK)
		grid.add_child(pick)
	var none := LillomonWidgets.button(texts.t("name_none"), func() -> void: done.call(""), 26, 64)
	none.name = "NoName"
	var close := LillomonWidgets.button(texts.t("name_close"), shut, 26, 64)
	close.name = "CloseNames"
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	for way: Button in [none, close]:
		way.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		foot.add_child(way)
	column.add_child(foot)


## The map of the line: its halts in the order the train meets them, the one of `here` marked, those
## `walked` to be picked as a ticket when the trains are `running`, and the rest shut, named only
## when `told` has them. It waits for a halt, or for "" from Stay and from Back.
func show_halts(walked: Array, here := "", told := {}, running := true, line: Array = LillomonMaps.STATIONS.keys()) -> void:
	_up = func() -> void: halt_picked.emit("")
	var again := func() -> void:
		if visible and find_child("Halts", true, false) != null:
			show_halts(walked, here, told, running, line)
	if _line_turned.is_valid() and resized.is_connected(_line_turned):
		resized.disconnect(_line_turned)
	var column := _open(LillomonPalette.PAPER)
	var across := _wide()
	var view := get_viewport().get_visible_rect().size
	var room := Vector2(minf(view.x - 160.0, 1400.0), 0.0) if across else Vector2(560.0, view.y - 420.0)
	column.custom_minimum_size.x = room.x
	column.add_theme_constant_override("separation", 10)
	var title := LillomonWidgets.text(texts.t("train_title"), 40, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var asks := LillomonWidgets.text(texts.t("train_stopped" if not running else "train_nowhere" if walked.is_empty() else "train_ask"), 22, LillomonPalette.INK)
	asks.name = "Says"
	asks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	asks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(asks, minf(room.x, 900.0))
	column.add_child(asks)
	var halts: Array = line.map(func(map: String) -> Dictionary:
		return {"map": map, "name": texts.halt(map) if map == here or walked.has(map) or told.has(map) else "",
			"state": "here" if map == here else "shut" if not walked.has(map) else "open" if running else "walked"})
	var drawn := LillomonLineMap.new()
	drawn.name = "Halts"
	drawn.picked.connect(func(map: String) -> void: halt_picked.emit(map))
	column.add_child(drawn)
	drawn.show_line(halts, room, across, texts.t("train_here"))
	var stay := LillomonWidgets.button(texts.t("train_stay"), func() -> void: halt_picked.emit(""), 26, 64)
	stay.name = "NoHalt"
	if across:
		stay.custom_minimum_size.x = 420.0
		stay.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(stay)
	drawn.tie_focus(stay)
	_line_turned = again
	resized.connect(_line_turned, CONNECT_DEFERRED)


## The Lillostela over the whole screen: the sheet, the nine stamps in its rings, who walked the
## Way and for how long. It waits for the button, then says `lillostela_closed`.
func show_lillostela(save: LillomonSave, from_pass := false, rural := false) -> void:
	for child in get_children():
		child.queue_free()
	visible = true
	if from_pass:
		_up = func() -> void: show_pass(save)
	if rural:
		_show_rural(save, from_pass)
		return
	var back := ColorRect.new()
	back.color = LillomonPalette.INK.darkened(0.45)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var view := get_viewport().get_visible_rect().size
	var scale := maxf(1.0, floorf(minf(view.x * 0.94 / LILLOSTELA.x, (view.y - 120.0) / LILLOSTELA.y) * 4.0) / 4.0)
	var sheet := TextureRect.new()
	sheet.name = "Lillostela"
	sheet.texture = load("res://assets/ui/lillostela.png")
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sheet.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(sheet)
	sheet.size = LILLOSTELA * scale
	sheet.position = Vector2((view.x - sheet.size.x) / 2.0, maxf(12.0, (view.y - 100.0 - sheet.size.y) / 2.0))
	for band: Array in [[LILLOSTELA_TITLE, texts.t("stamp_" + LillomonSave.CHAMPION_STAMP), 26, LillomonPalette.GOLD_INK, true],
			[LILLOSTELA_NAME, lillostela_line(save), 15, LillomonPalette.INK, true],
			[LILLOSTELA_TIME, texts.played(int(save.flags.get("stage_seconds", save.played))), 15, LillomonPalette.GOLD_INK, true]]:
		var words := LillomonWidgets.text(band[1], int(band[2] * scale), band[3], band[4])
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		words.clip_text = true
		var size_now := int(band[2] * scale)
		while size_now > int(10 * scale) and LillomonWidgets.written(words).x > band[0].size.x * scale:
			size_now -= 1
			words.add_theme_font_size_override("font_size", size_now)
		sheet.add_child(words)
		words.position = band[0].position * scale
		words.size = band[0].size * scale
	var slot := 0
	for stamp: String in save.stamps.slice(0, 9):
		var mark := TextureRect.new()
		mark.texture = load("res://assets/stamps/%s.png" % stamp)
		mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mark.stretch_mode = TextureRect.STRETCH_SCALE
		mark.name = "LillostelaStamp%d" % slot
		add_child(mark)
		mark.size = Vector2.ONE * LILLOSTELA_SLOT * scale
		mark.position = sheet.position + (LILLOSTELA_FIRST + Vector2(slot % 3, slot / 3) * LILLOSTELA_STEP) * scale
		slot += 1
	if save.wayfarers().size() == LillomonMaps.legends().size():
		var mention := LillomonWidgets.text(texts.t("lillostela_mention"), int(13 * scale), LillomonPalette.GOLD_INK, true)
		mention.name = "Mention"
		mention.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mention.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sheet.add_child(mention)
		mention.position = LILLOSTELA_MENTION.position * scale
		mention.size = LILLOSTELA_MENTION.size * scale
	var on := LillomonWidgets.button(texts.t("back" if from_pass else "demo_go_on"), func() -> void:
		if from_pass:
			show_pass(save)
		else:
			lillostela_closed.emit(), 28, 68)
	on.name = "LillostelaOn"
	on.custom_minimum_size.x = 320.0
	on.size = Vector2(320.0, 68.0)
	on.position = Vector2((view.x - 320.0) / 2.0, minf(view.y - 92.0, sheet.position.y + sheet.size.y + 14.0))
	add_child(on)
	on.grab_focus()


func show_demo_end(save: LillomonSave, version: String) -> void:
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 12)
	var view := get_viewport().get_visible_rect().size
	var wide := _wide()
	column.custom_minimum_size.x = 900.0 if wide else 560.0
	var title := LillomonWidgets.text(texts.t("demo_title"), 44, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var team := HBoxContainer.new()
	team.alignment = BoxContainer.ALIGNMENT_CENTER
	team.add_theme_constant_override("separation", 4)
	for m: LillomonMonster in save.party:
		team.add_child(LillomonWidgets.creature(m.species, 84.0 if wide or save.party.size() > 4 else 104.0))
	column.add_child(team)
	for words in [[texts.t("demo_thanks"), LillomonPalette.INK], [texts.t("demo_ask"), LillomonPalette.INK]]:
		var label := LillomonWidgets.text(words[0], 24, words[1])
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		LillomonWidgets.fit(label, column.custom_minimum_size.x * 0.82)
		column.add_child(label)
	var card := LillomonWidgets.panel(12)
	var inside := VBoxContainer.new()
	inside.add_theme_constant_override("separation", 5)
	card.add_child(inside)
	for line: String in LillomonFeedback.summary(save, texts, version):
		var label := LillomonWidgets.text(line, 22, LillomonPalette.MUTED)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inside.add_child(label)
	column.add_child(card)
	var buttons: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	column.add_child(buttons)
	var made: Array[Button] = []
	made.append(LillomonWidgets.button(texts.t("demo_send"), func() -> void:
		var message := LillomonFeedback.message(save, texts, version)
		if not LilloAndroid.share_text(message, texts.t("feedback_title")):
			DisplayServer.clipboard_set(message)
			made[0].text = texts.t("demo_copied"), 28, 68))
	for b in [made[0], LillomonWidgets.button(texts.t("demo_go_on"), func() -> void: demo_closed.emit(), 28, 68)]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(b)
	var credits := LillomonWidgets.text(texts.t("demo_credits"), 16, LillomonPalette.MUTED)
	credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	credits.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(credits, column.custom_minimum_size.x)
	column.add_child(credits)


## The things that are not used up and the bag shows under what is carried: the ones kept for good, and those carried
## for somebody until they are handed in.
const KEPT := ["antifaz"]
const ON_ERRAND := LillomonSave.FOSSIL_PIECES + [LillomonSave.FOSSIL_FILE]


## The bag: every item carried, with what it does, then the things kept for good and those on an errand. A tap on one that helps a creature asks
## which. `note` is said under the title.
func show_bag(save: LillomonSave, note := "") -> void:
	_up = func() -> void: show_team(save)
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 10)
	var title := LillomonWidgets.text(texts.t("bag"), 44, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var purse := LillomonWidgets.text(texts.t("money") % save.money, 26, LillomonPalette.INK)
	purse.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(purse)
	var carried: Array = LillomonItems.ORDER.filter(func(item: String) -> bool: return int(save.bag.get(item, 0)) > 0)
	var keeps := (KEPT + ON_ERRAND).any(func(kept: String) -> bool: return save.flags.get("has_" + kept, false))
	var said := LillomonWidgets.text(note if note != "" else (texts.t("empty_bag") if carried.is_empty() and not keeps else ""), 22,
		LillomonPalette.ACCENT if note != "" else LillomonPalette.MUTED)
	said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(said)
	for item in carried:
		var row := LillomonWidgets.item_row(item, save.bag[item], texts)
		if LillomonItems.for_wild(item):
			row.pressed.connect(func() -> void: show_bag(save, texts.t("only_wild" if LillomonItems.is_treat(item) else ("chupete_propio" if not save.party.is_empty() and save.party[0].species == WEARS_ITS_OWN else "only_wild_chupete"))))
		else:
			row.pressed.connect(func() -> void: _choose_for(save, item))
		column.add_child(row)
	for kept: String in KEPT + ON_ERRAND:
		if save.flags.get("has_" + kept, false):
			var row := LillomonWidgets.item_row(kept, 0, texts, texts.t("on_errand" if kept in ON_ERRAND else "kept"))
			row.pressed.connect(func() -> void: show_bag(save, texts.t("on_errand_note" if kept in ON_ERRAND else "kept_note")))
			column.add_child(row)
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: show_team(save), 28, 64))


## A shop's counter: what it sells, each at its price, and the coins left.
func show_shop(save: LillomonSave, stock: Array, note := "") -> void:
	_up = Callable()
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 10)
	var title := LillomonWidgets.text(texts.t("shop_title"), 44, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var purse := LillomonWidgets.text(texts.t("money") % save.money, 26, LillomonPalette.INK)
	purse.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(purse)
	var said := LillomonWidgets.text(note, 22, LillomonPalette.ACCENT)
	said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	said.visible = note != ""
	column.add_child(said)
	var view := get_viewport_rect().size
	var shelf := GridContainer.new()
	shelf.columns = 2 if _wide() else 1
	shelf.add_theme_constant_override("h_separation", 10)
	shelf.add_theme_constant_override("v_separation", 10)
	column.add_child(shelf)
	for item: String in stock:
		var price: int = LillomonItems.PRICES[item]
		var row := LillomonWidgets.item_row(item, 0, texts, texts.t("price") % [price, int(save.bag.get(item, 0))])
		row.modulate.a = 1.0 if save.money >= price else 0.55
		row.pressed.connect(func() -> void:
			if save.buy(item):
				LillomonSound.play("heal")
				show_shop(save, stock, texts.t("bought") % texts.t("item_a_" + item))
			else:
				show_shop(save, stock, texts.t("too_dear")))
		row.custom_minimum_size.x = 500
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		shelf.add_child(row)
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: shop_closed.emit(), 28, 64))


## The board of trials: each with who is fought, what it asks, which of the player's creatures
## would come and its prize, or the diploma once won. A trial nobody can come to cannot be picked.
func show_trials(save: LillomonSave) -> void:
	_up = func() -> void: trial_picked.emit("")
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 8)
	var wide := _wide()
	column.custom_minimum_size.x = 1120.0 if wide else 560.0
	var title := LillomonWidgets.text(texts.t("trial_title"), 40, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var count := LillomonWidgets.text(texts.t("trial_count") % [LillomonTrials.diplomas(save).size(), LillomonTrials.TRIALS.size()], 24, LillomonPalette.INK)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(count)
	var terms := LillomonWidgets.text(texts.t("trial_terms"), 20, LillomonPalette.MUTED)
	terms.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	terms.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(terms, 1080.0 if wide else 540.0)
	column.add_child(terms)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, get_viewport().get_visible_rect().size.y - (330.0 if wide else 430.0))
	column.add_child(scroll)
	var rows := GridContainer.new()
	rows.name = "Trials"
	rows.columns = 2 if wide else 1
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("h_separation", 8)
	rows.add_theme_constant_override("v_separation", 8)
	scroll.add_child(rows)
	for t: Dictionary in LillomonTrials.TRIALS:
		var coming: Array = LillomonTrials.comers(save.party, t.rule)
		var done := LillomonTrials.won(save, t.id)
		var row := Button.new()
		row.name = "Trial_" + str(t.id)
		# A row nobody can go to stays a button, so that the focus of a controller passes over it.
		if coming.is_empty():
			row.set_meta(CLOSED, true)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			row.add_theme_stylebox_override(state, LillomonWidgets.paper(10))
		var inside := VBoxContainer.new()
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_theme_constant_override("separation", 2)
		inside.modulate.a = 0.55 if coming.is_empty() else 1.0
		var who := LillomonWidgets.text(trial_name(t) + ("  ✓" if done else ""), 26, LillomonPalette.GOLD_INK if done else LillomonPalette.INK, true)
		var asks := LillomonWidgets.text(trial_rule(t.rule), 21, LillomonPalette.INK)
		var comes := LillomonWidgets.text(texts.t("trial_none") if coming.is_empty() else texts.t("trial_comes") % ", ".join(coming.map(func(m: LillomonMonster) -> String: return m.name())), 20, LillomonPalette.ACCENT if coming.is_empty() else LillomonPalette.MUTED)
		var prize := LillomonWidgets.text(texts.t("trial_diploma") if done else texts.t("trial_prize") % trial_prize(t), 20, LillomonPalette.GOLD_INK if done else LillomonPalette.MUTED)
		for line: Label in [who, asks, comes, prize]:
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			inside.add_child(line)
		var holder := MarginContainer.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for edge: String in ["left", "right"]:
			holder.add_theme_constant_override("margin_" + edge, 14)
		for edge: String in ["top", "bottom"]:
			holder.add_theme_constant_override("margin_" + edge, 10)
		holder.add_child(inside)
		row.add_child(holder)
		row.custom_minimum_size = Vector2(528.0, 4 * 30.0 + 26.0)
		# A row is as tall as its lines come out at the width it is given, which is only known once
		# it has been laid out.
		var settle := func() -> void:
			if inside.size.x < 200.0:
				return
			var needed := 20.0 + 2.0 * (inside.get_child_count() - 1)
			for line: Label in inside.get_children():
				var tall := line.get_line_count() * line.get_line_height() + 4.0
				line.custom_minimum_size.y = tall
				needed += tall
			row.custom_minimum_size.y = ceilf(needed)
		inside.resized.connect(settle)
		row.pressed.connect(func() -> void:
			if not row.has_meta(CLOSED):
				trial_picked.emit(str(t.id)))
		rows.add_child(row)
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: trial_picked.emit(""), 28, 64))


## The back room's choice. With nothing `lent`, every creature of the team and the box with what it
## counts for, those that cannot go dimmed under their reason: one that goes alone is picked at a
## touch, and a common one is marked until three are, the first marked being the one that fights.
## `lent`, a creature whose fight stands inside the band is picked to fight and none is put up. Emits back_room_picked with the
## group, [] when the player walks away.
func show_back_room(save: LillomonSave, lent: bool) -> void:
	_up = func() -> void: back_room_picked.emit([])
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 8)
	var wide := _wide()
	column.custom_minimum_size.x = 1120.0 if wide else 560.0
	var title := LillomonWidgets.text(texts.t("trastienda_titulo"), 40, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var terms := LillomonWidgets.text(texts.t(("trastienda_normas_vuelta" if LillomonBackRoom.kept(save).size() == 1 else "trastienda_normas_vuelta_varios") if lent else "trastienda_normas"), 22, LillomonPalette.INK)
	terms.name = "Terms"
	terms.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	terms.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(terms, 1080.0 if wide else 540.0)
	terms.custom_minimum_size.y = 64.0
	column.add_child(terms)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, get_viewport().get_visible_rect().size.y - (330.0 if wide else 430.0))
	column.add_child(scroll)
	var rows := GridContainer.new()
	rows.name = "BackRoom"
	rows.columns = 2 if wide else 1
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("h_separation", 8)
	rows.add_theme_constant_override("v_separation", 8)
	scroll.add_child(rows)
	var listed: Array = LillomonBackRoom.lend_rows(save) if lent else LillomonBackRoom.rows(save)
	var marked: Array = []
	var notes := {}
	var show_marks := func() -> void:
		for m: LillomonMonster in notes:
			var at := marked.find(m)
			notes[m].text = texts.t("trastienda_common") if at < 0 else texts.t("trastienda_pelea" if at == 0 else "trastienda_va")
			notes[m].add_theme_color_override("font_color", LillomonPalette.MUTED if at < 0 else LillomonPalette.GOLD_INK)
		if not marked.is_empty():
			terms.text = texts.t("trastienda_faltan") % (LillomonBackRoom.TOGETHER[LillomonBackRoom.COMMON] - marked.size())
	for entry: Dictionary in listed:
		var m: LillomonMonster = entry.who
		var why: String = str(entry.why)
		var row := Button.new()
		row.name = "Row_%d" % rows.get_child_count()
		# A row that cannot go stays a button, so that the focus of a controller passes over it.
		if why != "":
			row.set_meta(CLOSED, true)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.custom_minimum_size = Vector2(528.0, 96.0)
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			row.add_theme_stylebox_override(state, LillomonWidgets.paper(10))
		var inside := HBoxContainer.new()
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_theme_constant_override("separation", 12)
		inside.modulate.a = 0.55 if why != "" else 1.0
		var picture := LillomonWidgets.creature(m.species, 72)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_child(picture)
		var words := VBoxContainer.new()
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.add_theme_constant_override("separation", 0)
		var who := LillomonWidgets.text(texts.t("trastienda_uno") % [m.name(), m.level], 26, LillomonPalette.INK, true)
		var said := texts.t(why) if why != "" else texts.t("trastienda_presta" if lent else "trastienda_" + LillomonBackRoom.rarity(m.species))
		var note := LillomonWidgets.text(said, 20, LillomonPalette.MUTED)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		for line: Label in [who, note]:
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			words.add_child(line)
		inside.add_child(words)
		if not lent and why == "" and int(entry.together) > 1:
			notes[m] = note
		var holder := MarginContainer.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for edge: String in ["left", "right"]:
			holder.add_theme_constant_override("margin_" + edge, 14)
		for edge: String in ["top", "bottom"]:
			holder.add_theme_constant_override("margin_" + edge, 8)
		holder.add_child(inside)
		row.add_child(holder)
		row.pressed.connect(func() -> void:
			if row.has_meta(CLOSED):
				return
			if lent or (int(entry.together) == 1 and marked.is_empty()):
				back_room_picked.emit([m])
				return
			if int(entry.together) == 1:
				return
			if marked.has(m):
				marked.erase(m)
			else:
				marked.append(m)
			if marked.size() >= int(entry.together):
				var stops := LillomonBackRoom.group_blocked(save, marked)
				if stops == "":
					back_room_picked.emit(marked.duplicate())
					return
				marked.erase(m)
				show_marks.call()
				terms.text = texts.t(stops)
				return
			show_marks.call()
			if marked.is_empty():
				terms.text = texts.t("trastienda_normas"))
		rows.add_child(row)
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: back_room_picked.emit([]), 28, 64))


## The master of `style`: what they teach, and the team to pick who learns, each with the master's
## technique it has.
func show_dojo(save: LillomonSave, style: String) -> void:
	_up = func() -> void: lesson_picked.emit({})
	var column := _dojo_page(style)
	var wide := _wide()
	var offered := HFlowContainer.new()
	offered.alignment = FlowContainer.ALIGNMENT_CENTER
	offered.add_theme_constant_override("h_separation", 8)
	offered.add_theme_constant_override("v_separation", 6)
	column.add_child(offered)
	for t: String in LillomonDojos.STYLES[style].teaches:
		offered.add_child(LillomonWidgets.chip(LillomonTechniques.label(t, save.lead().rank(), texts.language), LillomonPalette.ELEMENT[LillomonTechniques.element(t)].darkened(0.25)))
	var rule := LillomonWidgets.text(texts.t("dojo_rule"), 22, LillomonPalette.MUTED)
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(rule, 1080.0 if wide else 600.0)
	column.add_child(rule)
	var ask := LillomonWidgets.text(texts.t("dojo_who"), 28, LillomonPalette.INK, true)
	column.add_child(ask)
	var rows := GridContainer.new()
	rows.name = "Pupils"
	rows.columns = 2 if wide else 1
	rows.add_theme_constant_override("h_separation", 10)
	rows.add_theme_constant_override("v_separation", 8)
	column.add_child(rows)
	for i in save.party.size():
		var row := LillomonDojoSheet.pupil(save.party[i], texts, 550.0 if wide else 620.0)
		row.pressed.connect(func() -> void: show_lesson(save, style, i))
		rows.add_child(row)
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: lesson_picked.emit({}), 28, 64))


## What the master of `style` can teach the creature at `index` of the team, and its three
## techniques before and after.
func show_lesson(save: LillomonSave, style: String, index: int) -> void:
	_up = func() -> void: show_dojo(save, style)
	var column := _dojo_page(style)
	var sheet := LillomonDojoSheet.new(save.party[index], style, texts, _wide())
	column.add_child(sheet)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	column.add_child(foot)
	var teach := LillomonWidgets.button(texts.t("dojo_teach"), func() -> void: lesson_picked.emit(sheet.lesson()), 28, 68)
	teach.name = "Teach"
	teach.disabled = sheet.lesson().is_empty()
	for b: Button in [LillomonWidgets.button(texts.t("back"), func() -> void: show_dojo(save, style), 28, 68), teach]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		foot.add_child(b)


## The sheet of a master's screens, with their name, their style and what it is about.
func _dojo_page(style: String) -> VBoxContainer:
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 10)
	column.custom_minimum_size.x = 1120.0 if _wide() else 620.0
	var title := LillomonWidgets.text(texts.t("dojo_title") % [texts.t("name_" + LillomonDojos.STYLES[style].master), texts.t("dojo_" + style)], 38, LillomonPalette.ACCENT, true)
	var about := LillomonWidgets.text(texts.t("dojo_about_" + style), 24, LillomonPalette.INK)
	for line: Label in [title, about]:
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(line)
	return column


## Who trial `t` is fought against, as the board names it.
func trial_name(t: Dictionary) -> String:
	if t.has("name"):
		return texts.t(str(t.name))
	var who := LillomonTrials.person(t.foes[0])
	return texts.t("name_" + str(who.get("name", who.id)))


## What a trial's `rule` asks, in a line.
func trial_rule(rule: Dictionary) -> String:
	if not rule.get("bag", true):
		return texts.t("trial_rule_bag")
	if rule.has("team"):
		return texts.t("trial_rule_team") % int(rule.team)
	if rule.get("first", false):
		return texts.t("trial_rule_first")
	if rule.has("without"):
		return texts.t("trial_rule_without") % texts.t("element_" + str(rule.without))
	if rule.has("turns"):
		return texts.t("trial_rule_turns") % int(rule.turns)
	return texts.t("trial_rule_row")


## The prize of trial `t` in words: the coins and whatever comes with them.
func trial_prize(t: Dictionary) -> String:
	var parts: Array = [texts.t("trial_coins") % int(t.get("coins", 0))]
	for item: String in t.get("items", {}):
		parts.append("%s ×%d" % [texts.t("item_" + item), int(t.items[item])])
	return ", ".join(parts)


## Asks which creature of the party gets `item`, and gives it.
func _choose_for(save: LillomonSave, item: String) -> void:
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 10)
	var title := LillomonWidgets.text(texts.t("use_on") % texts.t("item_a_" + item), 30, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title)
	for m in save.party:
		var row := LillomonWidgets.member(m, texts, false)
		row.pressed.connect(func() -> void:
			var before: String = m.species
			if LillomonItems.use(item, m):
				save.bag[item] -= 1
				save.note_owned()
				LillomonSound.play("heal" if m.species == before else "evolve")
				show_bag(save, texts.t("used_out" if m.species == before else "evolved") % m.name())
			else:
				show_bag(save, texts.t("no_use")))
		column.add_child(row)
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: show_bag(save), 28, 64))


## The box: pages of slots with the creatures kept, and the party beside them. A tap picks a
## creature up, and a second tap puts it in that slot or swaps it with whoever is there.
## `picked` is [] or ["team"/"box", index]; `note` is said in place of the hint.
## `leave` is where the way back goes, the team screen when it is not given.
func show_box(save: LillomonSave, page := 0, picked: Array = [], note := "", leave := Callable()) -> void:
	var straight := leave.is_valid()
	if not straight:
		leave = func() -> void: show_team(save)
	_up = leave
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 8)
	var view := get_viewport().get_visible_rect().size
	# Box and team side by side fit a near-square screen too, in smaller slots.
	var wide := view.x > view.y
	var slot := 100.0
	if wide:
		slot = 84.0 if _wide() else 66.0
	column.custom_minimum_size.x = 0.0
	page = clampi(page, 0, save.box_pages() - 1)
	var again := func(to_page: int, to_picked: Array, to_note: String) -> void: show_box(save, to_page, to_picked, to_note, leave)
	var tap := func(place: String, index: int) -> void:
		if picked.is_empty():
			var there: bool = index < (save.party.size() if place == "team" else save.box.size())
			again.call(page, [place, index] if there else [], "")
		elif picked == [place, index]:
			again.call(page, [], "")
		else:
			again.call(page, [], _move(save, picked, [place, index]))

	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 14)
	column.add_child(top)
	var before := LillomonWidgets.button("<", func() -> void: again.call(page - 1, picked, ""), 32, 84)
	before.disabled = page == 0
	var after := LillomonWidgets.button(">", func() -> void: again.call(page + 1, picked, ""), 32, 84)
	after.disabled = page >= save.box_pages() - 1
	var title := LillomonWidgets.text(texts.t("box_page") % (page + 1), 36, LillomonPalette.ACCENT, true)
	title.custom_minimum_size.x = 220
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for arrow: Button in [before, after]:
		arrow.custom_minimum_size.x = PAGE_ARROW
	for piece in [before, title, after]:
		top.add_child(piece)

	var halves: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	halves.add_theme_constant_override("separation", 14)
	column.add_child(halves)
	var crate := LillomonWidgets.panel(10)
	crate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	halves.add_child(crate)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	crate.add_child(grid)
	for i in LillomonSave.BOX_PAGE:
		var index := page * LillomonSave.BOX_PAGE + i
		var kept: LillomonMonster = save.box[index] if index < save.box.size() else null
		var cell := LillomonWidgets.slot(kept, slot, picked == ["box", index], texts)
		cell.pressed.connect(func() -> void: tap.call("box", index))
		grid.add_child(cell)

	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 6)
	side.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	halves.add_child(side)
	side.add_child(LillomonWidgets.text(texts.t("team"), 24, LillomonPalette.INK, true))
	var team: BoxContainer = HBoxContainer.new()
	team.add_theme_constant_override("separation", 6)
	side.add_child(team)
	for i in LillomonSave.PARTY_MAX:
		var with: LillomonMonster = save.party[i] if i < save.party.size() else null
		var cell := LillomonWidgets.slot(with, slot, picked == ["team", i], texts)
		cell.pressed.connect(func() -> void: tap.call("team", i))
		if i == 0 and straight and not picked.is_empty():
			# With a newcomer in hand, a controller starts on the team, not on another place of the box.
			cell.set_meta(LilloKeys.LEAD, true)
		team.add_child(cell)
	var chosen: LillomonMonster = null
	if not picked.is_empty():
		chosen = (save.party if picked[0] == "team" else save.box)[picked[1]]
	var card := LillomonWidgets.panel(10)
	card.custom_minimum_size = Vector2(slot * 5 + 24, 96)
	side.add_child(card)
	if chosen != null:
		var about := HBoxContainer.new()
		about.add_theme_constant_override("separation", 10)
		card.add_child(about)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		about.add_child(words)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 8)
		words.add_child(line)
		line.add_child(LillomonWidgets.text(chosen.name(), 26, LillomonPalette.INK, true))
		line.add_child(LillomonWidgets.text(texts.t("level") % chosen.level, 22, LillomonPalette.MUTED))
		line.add_child(LillomonWidgets.element_chip(chosen.element(), texts))
		words.add_child(LillomonWidgets.text("%d/%d · %s · %s" % [chosen.hp, chosen.max_hp(), texts.t("temper_" + chosen.temperament),
			", ".join(chosen.techniques().map(func(t: String) -> String: return LillomonTechniques.label(t, chosen.rank(), texts.language)))],
			20, LillomonPalette.MUTED))
	else:
		var hint := LillomonWidgets.text(note if note != "" else texts.t("box_hint"), 22,
			LillomonPalette.ACCENT if note != "" else LillomonPalette.MUTED)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(hint)
	side.add_child(LillomonWidgets.button(texts.t("back"), leave, 28, 60))


## The box straight from the world with the creature at `index` picked up, for a tap to say who it
## takes the place of. The way back closes it.
func show_newcomer(save: LillomonSave, index: int) -> void:
	show_box(save, index / LillomonSave.BOX_PAGE, ["box", index], "", func() -> void: team_closed.emit())


## Moves the creature at `from` to `to` (each ["team"/"box", index]), swapping when `to` is
## taken. Returns what to tell the player when it cannot be done, "" when it was.
func _move(save: LillomonSave, from: Array, to: Array) -> String:
	var to_taken: bool = to[1] < (save.party.size() if to[0] == "team" else save.box.size())
	if from[0] == "team" and to[0] == "team":
		if to_taken:
			save.reorder(from[1], to[1])
		return ""
	if from[0] == "box" and to[0] == "box":
		if to_taken:
			var held: LillomonMonster = save.box[from[1]]
			save.box[from[1]] = save.box[to[1]]
			save.box[to[1]] = held
		return ""
	var mine: int = from[1] if from[0] == "team" else to[1]
	var boxed: int = from[1] if from[0] == "box" else to[1]
	if to_taken:
		return "" if save.exchange(mine, boxed) else texts.t("box_last")
	if from[0] == "team":
		return "" if save.store_away(mine) else texts.t("box_last")
	return "" if save.take_out(boxed) else texts.t("box_full")


## The mark of a row of the board that cannot be picked.
const CLOSED := "closed"


## The number of every species' page, from `LillomonBestiary.pages`.
static func page_numbers() -> Dictionary:
	var numbers := {}
	for id: String in LillomonBestiary.pages():
		numbers[id] = numbers.size() + 1
	return numbers


## The bestiary: every species in order, a shape for those only met, a blank for the rest.
func show_bestiary(save: LillomonSave) -> void:
	_up = func() -> void: show_team(save)
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 8)
	var view := get_viewport().get_visible_rect().size
	var wide := _wide()
	column.custom_minimum_size.x = 1120.0 if wide else 560.0
	var title := LillomonWidgets.text(texts.t("bestiary"), 40, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var legends: Array = LillomonMaps.legends()
	var old: Array = LillomonBestiary.OLD_ONES
	var ordinary := func(id: String) -> bool: return not legends.has(id) and not old.has(id)
	var count := LillomonWidgets.text(texts.t("bestiary_count") % [save.seen.keys().filter(ordinary).size(), save.caught.keys().filter(ordinary).size(), LillomonMaps.locals().size()], 24, LillomonPalette.MUTED)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(count)
	var lacking: int = LillomonAlbum.missing(save).size()
	var left := LillomonWidgets.text(texts.t("bestiary_missing") % lacking if lacking > 1 else texts.t("bestiary_missing_one" if lacking == 1 else "bestiary_signed" if save.flags.get(LillomonAlbum.DIPLOMA, false) else "bestiary_whole"), 22, LillomonPalette.ACCENT if lacking == 0 else LillomonPalette.MUTED)
	left.name = "Missing"
	left.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(left)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, view.y - (334.0 if wide else 414.0))
	column.add_child(scroll)
	var pages := VBoxContainer.new()
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages.add_theme_constant_override("separation", 10)
	scroll.add_child(pages)
	var grids: Array = []
	for group in 3:
		var cards := GridContainer.new()
		cards.columns = 6 if wide else 3
		cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cards.add_theme_constant_override("h_separation", 8)
		cards.add_theme_constant_override("v_separation", 8)
		grids.append(cards)
	pages.add_child(grids[0])
	var met: int = old.filter(func(id: String) -> bool: return save.seen.has(id)).size()
	if met > 0:
		var older := LillomonWidgets.text(texts.t("bestiary_antiguos") % met, 26, LillomonPalette.ACCENT, true)
		older.name = "OldOnes"
		older.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pages.add_child(older)
		pages.add_child(grids[2])
	var apart := LillomonWidgets.text(texts.t("bestiary_andariegos") % save.wayfarers().size(), 26, LillomonPalette.ACCENT, true)
	apart.name = "Wayfarers"
	apart.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pages.add_child(apart)
	pages.add_child(grids[1])
	var numbers := page_numbers()
	for id: String in LillomonBestiary.pages().filter(func(id: String) -> bool: return met > 0 or not old.has(id)):
		var grid: GridContainer = grids[2 if old.has(id) else 1 if legends.has(id) else 0]
		var number: int = numbers[id]
		var known: bool = save.seen.has(id)
		var card := Button.new()
		card.custom_minimum_size = Vector2(0, 168)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			var style := LillomonWidgets.paper(8)
			if save.caught.has(id):
				style.border_color = LillomonPalette.ELEMENT[LillomonBestiary.SPECIES[id].element]
			card.add_theme_stylebox_override(state, style)
		var inside := VBoxContainer.new()
		inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inside.alignment = BoxContainer.ALIGNMENT_CENTER
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(inside)
		var label := LillomonWidgets.text("%03d" % number, 18, LillomonPalette.MUTED)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inside.add_child(label)
		if known:
			var picture := LillomonWidgets.creature(id, 88)
			picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			if not save.caught.has(id):
				picture.modulate = Color(0.16, 0.18, 0.3)
			inside.add_child(picture)
		elif ordinary.call(id) and not LillomonJousts.GIVES.has(id):
			var shape := LillomonWidgets.creature(id, 88)
			shape.name = "Shape"
			shape.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			shape.material = _silhouette(Color(LillomonPalette.MUTED, 0.55))
			inside.add_child(shape)
		else:
			var blank := LillomonWidgets.text("?", 60, Color(LillomonPalette.MUTED, 0.5), true)
			blank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			blank.custom_minimum_size = Vector2(0, 88)
			inside.add_child(blank)
		var name := LillomonWidgets.text(LillomonBestiary.SPECIES[id].name if known else texts.t("unknown"), 20, LillomonPalette.INK, true)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inside.add_child(name)
		card.pressed.connect(func() -> void: show_entry(save, id, number))
		grid.add_child(card)
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: show_team(save), 28, 64))


## The metres of a creature a player has had: the hero and the creature as flat ink silhouettes
## standing on one line, to one scale so the larger fills the row, and the figure beside them.
func _height_row(id: String, hero: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Height"
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var sheet: Texture2D = load("res://assets/actors/%s.png" % LillomonWorld.hero_sheet(hero, false))
	var figure := Rect2i(LillomonWorld.figure_of(sheet))
	var art: Texture2D = load("res://assets/creatures/%s.png" % id)
	var drawn := art.get_image().get_used_rect()
	var across: String = LillomonBestiary.SPECIES[id].get("across", "height")
	var metres: float = LillomonBestiary.SPECIES[id].m
	var measured := float(drawn.size.x if across != "height" else drawn.size.y)
	var hero_scale := 1.0 / figure.size.y * HERO_METRES
	var creature_scale := metres / measured
	var tallest := maxf(figure.size.y * hero_scale, drawn.size.y * creature_scale)
	var widest := maxf(figure.size.x * hero_scale, drawn.size.x * creature_scale)
	var unit := minf(HEIGHT_ROW / tallest, HEIGHT_WIDEST / widest)
	row.custom_minimum_size.y = HEIGHT_ROW
	for who: Array in [[sheet, figure, hero_scale], [art, drawn, creature_scale]]:
		var shape := TextureRect.new()
		var cut := AtlasTexture.new()
		cut.atlas = who[0]
		cut.region = Rect2(who[1])
		shape.texture = cut
		shape.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		shape.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shape.stretch_mode = TextureRect.STRETCH_SCALE
		shape.custom_minimum_size = Vector2(who[1].size) * who[2] * unit
		shape.size_flags_vertical = Control.SIZE_SHRINK_END
		shape.material = _silhouette()
		row.add_child(shape)
	var line := LillomonWidgets.text(LillomonSizes.measure_words(id, texts), 22, LillomonPalette.INK)
	line.name = "Words"
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(line)
	return row


func _silhouette(ink := LillomonPalette.INK) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = "shader_type canvas_item;\nuniform vec4 ink : source_color;\nvoid fragment() { COLOR = vec4(ink.rgb, texture(TEXTURE, UV).a * ink.a); }"
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("ink", ink)
	return material


## The page of a species never met: its number, its shape in flat ink where it is not one kept a
## mystery, and one line that says where to look. Never its name, its element or its figures.
func _show_clue(save: LillomonSave, id: String, number: int) -> void:
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 14)
	column.custom_minimum_size.x = 560.0
	var title := LillomonWidgets.text("%03d  %s" % [number, texts.t("unknown")], 34, LillomonPalette.INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var clue: Dictionary = LillomonAlbum.clue(save, id)
	if ["clue_wayfarer", "clue_whale", "clue_old"].has(clue.key):
		var blank := LillomonWidgets.text("?", 160, Color(LillomonPalette.MUTED, 0.5), true)
		blank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		blank.custom_minimum_size = Vector2(0, 240)
		column.add_child(blank)
	else:
		var shape := LillomonWidgets.creature(id, 240.0)
		shape.name = "Shape"
		shape.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		shape.material = _silhouette()
		column.add_child(shape)
	var line := LillomonWidgets.text(texts.clue_line(clue), 24, LillomonPalette.INK)
	line.name = "Clue"
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(line)
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: show_bestiary(save), 28, 64))


## One page of the bestiary: the whole of it for a species the player has had, its shape, its element
## and where it lives for one only met, and a clue for one never met.
func show_entry(save: LillomonSave, id: String, number: int) -> void:
	_up = func() -> void: show_bestiary(save)
	if not save.seen.has(id):
		_show_clue(save, id, number)
		return
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 10)
	var view := get_viewport().get_visible_rect().size
	var wide := _wide()
	column.custom_minimum_size.x = 900.0 if wide else 560.0
	var d: Dictionary = LillomonBestiary.SPECIES[id]
	var owned: bool = save.caught.has(id)
	var page: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	page.add_theme_constant_override("separation", 14)
	column.add_child(page)
	var picture := LillomonWidgets.creature(id, 220.0 if wide else 280.0)
	picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if not owned:
		picture.modulate = Color(0.16, 0.18, 0.3)
	page.add_child(picture)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 8)
	page.add_child(words)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	words.add_child(top)
	var name := LillomonWidgets.text("%03d  %s" % [number, d.name], 34, LillomonPalette.INK, true)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name)
	for element: String in LillomonBestiary.elements(id):
		top.add_child(LillomonWidgets.element_chip(element, texts))
	if owned:
		words.add_child(_height_row(id, save.hero))
	var about := LillomonWidgets.text(texts.t("page_" + id) if owned else texts.t("only_seen"), 24)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(about)
	var home := LillomonWidgets.text(texts.home_line(id), 22, LillomonPalette.INK)
	home.name = "Home"
	home.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(home, 520.0)
	words.add_child(home)
	if owned:
		var elements := LillomonBestiary.elements(id)
		for line in [["beats", LillomonElements.beats(elements)], ["loses_to", LillomonElements.loses_to(elements)]]:
			if line[1].is_empty():
				continue
			var row := HFlowContainer.new()
			row.name = line[0]
			row.add_theme_constant_override("h_separation", 6)
			row.add_child(LillomonWidgets.text(texts.t(line[0]), 22, LillomonPalette.MUTED))
			for e in line[1]:
				row.add_child(LillomonWidgets.element_chip(e, texts))
			words.add_child(row)
		if d.has("branches"):
			words.add_child(LillomonWidgets.text(texts.t("becomes_by") % d.at, 22, LillomonPalette.MUTED))
		elif LillomonBestiary.way(id) != "":
			var hint := LillomonWidgets.text(texts.t("becomes_" + LillomonBestiary.way(id)), 22, LillomonPalette.MUTED)
			hint.name = "Way"
			hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			words.add_child(hint)
		elif d.evolves != "":
			var next: String = LillomonBestiary.SPECIES[d.evolves].name if save.seen.has(d.evolves) else texts.t("unknown")
			words.add_child(LillomonWidgets.text(texts.t("becomes") % [next, d.at], 22, LillomonPalette.MUTED))
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: show_bestiary(save), 28, 64))


## The cloth a knight's device is drawn on.
const DEVICE_CLOTH := Color("efe6d0")


## The device of knight `k`, `side` across: its dots in its two inks on the cloth.
static func device(k: Dictionary, side: float) -> TextureRect:
	var rows: Array = k.device
	var inks := {"#": Color(str(k.inks[0])), "o": Color(str(k.inks[1]))}
	var image := Image.create_empty(rows.size(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows.size():
			image.set_pixel(x, y, inks.get(str(rows[y])[x], DEVICE_CLOTH))
	var shown := TextureRect.new()
	shown.texture = ImageTexture.create_from_image(image)
	shown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shown.stretch_mode = TextureRect.STRETCH_SCALE
	shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shown.custom_minimum_size = Vector2(side, side)
	shown.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	shown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return shown


## The ribbon of knight `k`, `tall` high, in its two inks.
static func ribbon(k: Dictionary, tall: float) -> Control:
	var one := LillomonWidgets.ribbon(k.inks, tall)
	one.name = "Ribbon_" + str(k.id)
	return one


## What the board says under knight `k` for `save` on `day`.
func joust_note(save: LillomonSave, k: Dictionary, day: int) -> String:
	if not LillomonJousts.offered(save, k):
		return texts.t("joust_shut")
	if not LillomonJousts.tied(save, k.id):
		return texts.t("joust_last" if k.get("last", false) else "joust_open")
	return texts.t("joust_again" if LillomonJousts.due(save, k, day) else "joust_today")


## The board of the jousts: a row a knight with the device, the title, who rides it, the elements of
## the mount and the ribbon once won. A knight with no bout to give stays a row that cannot be picked.
## Emits joust_picked with the knight's id, "" when the player leaves.
func show_jousts(save: LillomonSave, day: int) -> void:
	_up = func() -> void: joust_picked.emit("")
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 8)
	var wide := _wide()
	column.custom_minimum_size.x = 1120.0 if wide else 560.0
	var title := LillomonWidgets.text(texts.t("joust_board"), 40, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var terms := LillomonWidgets.text(texts.t("joust_terms"), 20, LillomonPalette.MUTED)
	terms.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	terms.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(terms, 1080.0 if wide else 540.0)
	column.add_child(terms)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, get_viewport().get_visible_rect().size.y - (300.0 if wide else 400.0))
	column.add_child(scroll)
	var rows := GridContainer.new()
	rows.name = "Jousts"
	rows.columns = 2 if wide else 1
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("h_separation", 8)
	rows.add_theme_constant_override("v_separation", 6)
	scroll.add_child(rows)
	for k: Dictionary in LillomonJousts.KNIGHTS:
		var open := LillomonJousts.offered(save, k) and LillomonJousts.due(save, k, day)
		var row := Button.new()
		row.name = "Joust_" + str(k.id)
		if not open:
			row.set_meta(CLOSED, true)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.custom_minimum_size = Vector2(528.0, 116.0)
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			row.add_theme_stylebox_override(state, LillomonWidgets.paper(10))
		var inside := HBoxContainer.new()
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_theme_constant_override("separation", 12)
		inside.modulate.a = 1.0 if open or LillomonJousts.tied(save, k.id) else 0.55
		inside.add_child(device(k, 66.0))
		var words := VBoxContainer.new()
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.add_theme_constant_override("separation", 0)
		var called := LillomonWidgets.text(texts.t("joust_title_" + str(k.id)), 23, LillomonPalette.INK, true)
		called.name = "Title"
		called.clip_text = true
		words.add_child(called)
		var rides := HBoxContainer.new()
		rides.name = "Mount"
		rides.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rides.add_theme_constant_override("separation", 6)
		var mount: String = k.team[-1][0]
		rides.add_child(LillomonWidgets.text(LillomonBestiary.SPECIES[mount].name, 19, LillomonPalette.MUTED))
		for element: String in LillomonBestiary.elements(mount):
			rides.add_child(LillomonWidgets.element_chip(element, texts))
		words.add_child(rides)
		var note := LillomonWidgets.text(joust_note(save, k, day), 18, LillomonPalette.GOLD_INK if LillomonJousts.tied(save, k.id) else LillomonPalette.MUTED)
		note.name = "Note"
		note.clip_text = true
		words.add_child(note)
		for line: Control in words.get_children():
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_child(words)
		if LillomonJousts.tied(save, k.id):
			inside.add_child(ribbon(k, 56.0))
		var holder := MarginContainer.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for edge: String in ["left", "right"]:
			holder.add_theme_constant_override("margin_" + edge, 14)
		for edge: String in ["top", "bottom"]:
			holder.add_theme_constant_override("margin_" + edge, 6)
		holder.add_child(inside)
		row.add_child(holder)
		row.pressed.connect(func() -> void:
			if not row.has_meta(CLOSED):
				joust_picked.emit(str(k.id)))
		rows.add_child(row)
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: joust_picked.emit(""), 28, 64))


## Who rides: the team with pictures, marked at a touch until `size` are, those of `resting` dimmed
## and never marked, and a line that says who rests or that nobody has to. The button to ride shows
## once `size` are marked. Emits riders_picked with them in the order marked, [] when the player
## walks away.
func show_riders(save: LillomonSave, size: int, resting: Array) -> void:
	_up = func() -> void: riders_picked.emit([])
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 8)
	var wide := _wide()
	column.custom_minimum_size.x = 1120.0 if wide else 560.0
	var title := LillomonWidgets.text(texts.t("riders_title") % size, 40, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var rode: bool = save.party.any(func(m: LillomonMonster) -> bool: return m.rode)
	var terms := LillomonWidgets.text(texts.t("riders_rest" if not resting.is_empty() else "riders_nobody_rests" if rode else "riders_first"), 22, LillomonPalette.INK)
	terms.name = "Terms"
	terms.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	terms.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	LillomonWidgets.fit(terms, 1080.0 if wide else 540.0)
	terms.custom_minimum_size.y = 64.0
	column.add_child(terms)
	var rows := GridContainer.new()
	rows.name = "Riders"
	rows.columns = 2 if wide else 1
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("h_separation", 8)
	rows.add_theme_constant_override("v_separation", 6)
	column.add_child(rows)
	var marked: Array = []
	var notes := {}
	var go := LillomonWidgets.button(texts.t("riders_go"), func() -> void: riders_picked.emit(marked.duplicate()), 30, 72)
	go.name = "Ride"
	var show_marks := func() -> void:
		for m: LillomonMonster in notes:
			var at := marked.find(m)
			notes[m].text = texts.t("riders_free" if at < 0 else "riders_marked")
			notes[m].add_theme_color_override("font_color", LillomonPalette.MUTED if at < 0 else LillomonPalette.GOLD_INK)
		go.visible = marked.size() == size
	for m: LillomonMonster in save.party:
		var rests := resting.has(m)
		var row := Button.new()
		row.name = "Rider_%d" % rows.get_child_count()
		if rests:
			row.set_meta(CLOSED, true)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.custom_minimum_size = Vector2(528.0, 116.0)
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			row.add_theme_stylebox_override(state, LillomonWidgets.paper(10))
		var inside := HBoxContainer.new()
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_theme_constant_override("separation", 12)
		inside.modulate.a = 0.5 if rests else 1.0
		var picture := LillomonWidgets.creature(m.species, 72)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_child(picture)
		var words := VBoxContainer.new()
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.add_theme_constant_override("separation", 0)
		var who := HBoxContainer.new()
		who.mouse_filter = Control.MOUSE_FILTER_IGNORE
		who.add_theme_constant_override("separation", 6)
		who.add_child(LillomonWidgets.text(texts.t("trastienda_uno") % [m.name(), m.level], 24, LillomonPalette.INK, true))
		for element: String in m.elements():
			who.add_child(LillomonWidgets.element_chip(element, texts))
		var note := LillomonWidgets.text(texts.t("riders_resting" if rests else "riders_free"), 20, LillomonPalette.ACCENT if rests else LillomonPalette.MUTED)
		note.name = "Note"
		for line: Control in who.get_children() + [who, note]:
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_child(who)
		words.add_child(note)
		inside.add_child(words)
		if not rests:
			notes[m] = note
		var holder := MarginContainer.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for edge: String in ["left", "right"]:
			holder.add_theme_constant_override("margin_" + edge, 14)
		for edge: String in ["top", "bottom"]:
			holder.add_theme_constant_override("margin_" + edge, 6)
		holder.add_child(inside)
		row.add_child(holder)
		row.pressed.connect(func() -> void:
			if row.has_meta(CLOSED):
				return
			if marked.has(m):
				marked.erase(m)
			elif marked.size() < size:
				marked.append(m)
			show_marks.call())
		rows.add_child(row)
	column.add_child(go)
	show_marks.call()
	column.add_child(LillomonWidgets.button(texts.t("back"), func() -> void: riders_picked.emit([]), 28, 64))


## Where things go on the Rural Lillostela's sheet, in its own pixels: the title's band, the words
## written by hand under it, who, the paper the ribbons hang on, the note of the whale and who signs.
const RURAL_TITLE := Rect2(98, 36, 212, 36)
const RURAL_DRY := Rect2(98, 74, 212, 22)
const RURAL_NAME := Rect2(60, 102, 240, 26)
const RURAL_RIBBONS := Rect2(48, 140, 264, 214)
const RURAL_WHALE := Rect2(48, 360, 264, 24)
const RURAL_SIGNED := Rect2(46, 392, 200, 52)
const RURAL_INK := Color("5a3a1c")


## How many ribbons a row of the Rural Lillostela holds, for a list of `knights`.
static func rural_columns(knights: int) -> int:
	return maxi(1, ceili(sqrt(float(knights))))


## The photo of the Pachanga, in its own pixels: the picture of the beach it is taken before, from where, and the paper round it.
const PHOTO := Rect2(0, 150, 420, 300)
const PHOTO_EDGE := 12.0
const PHOTO_FOOT := 44.0
## How large the figures are in it, the feet of each of its two rows and how far apart they stand.
const PHOTO_FIGURE := 1.5
const PHOTO_ROWS := [236.0, 288.0]
const PHOTO_STEP := 76.0


## The photo of the eight friends round the player on the sand, the referee just in time at the end of the back
## row, over the whole screen. Emits lillostela_closed when left, or goes back to the pass it was opened from.
func show_photo(save: LillomonSave, from_pass := false) -> void:
	for child in get_children():
		child.queue_free()
	visible = true
	if from_pass:
		_up = func() -> void: show_pass(save)
	var back := ColorRect.new()
	back.color = LillomonPalette.INK.darkened(0.45)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var view := get_viewport().get_visible_rect().size
	var whole := PHOTO.size + Vector2(PHOTO_EDGE * 2.0, PHOTO_EDGE + PHOTO_FOOT)
	var scale := maxf(1.0, floorf(minf(view.x * 0.96 / whole.x, (view.y - 120.0) / whole.y) * 4.0) / 4.0)
	var paper := ColorRect.new()
	paper.name = "Photo"
	paper.color = Color("f7f3e8")
	paper.size = whole * scale
	paper.position = Vector2((view.x - paper.size.x) / 2.0, maxf(12.0, (view.y - 100.0 - paper.size.y) / 2.0))
	add_child(paper)
	var beach := AtlasTexture.new()
	beach.atlas = load("res://assets/battle/%s.png" % LillomonPachanga.SCENE)
	beach.region = PHOTO
	_in_photo(paper, beach, Rect2(Vector2.ONE * PHOTO_EDGE, PHOTO.size), scale)
	var friends: Array = LillomonPachanga.FRIENDS.values().map(func(f: Dictionary) -> String: return f.actor)
	var hero := LillomonWorld.hero_sheet(save.hero, save.won_league())
	var back_row: Array = friends.slice(0, 4) + [LillomonMaps.npc(LillomonPachanga.MAP, LillomonPachanga.REFEREE).actor]
	var rows := [back_row, friends.slice(4, 6) + [hero] + friends.slice(6)]
	for r in rows.size():
		for i in rows[r].size():
			var sheet: Texture2D = load("res://assets/actors/%s.png" % rows[r][i])
			var figure := AtlasTexture.new()
			figure.atlas = sheet
			figure.region = Rect2(LillomonWorld.figure_of(sheet))
			var large := figure.region.size * PHOTO_FIGURE
			var foot := Vector2(PHOTO_EDGE + PHOTO.size.x / 2.0 + (i - 2) * PHOTO_STEP + (PHOTO_STEP * 0.25 if r == 0 else 0.0), PHOTO_EDGE + PHOTO_ROWS[r])
			_in_photo(paper, figure, Rect2(foot - Vector2(large.x / 2.0, large.y), large), scale).name = "Of_%d_%d" % [r, i]
	var flag := LillomonWidgets.pennant(64.0 * scale, true)
	paper.add_child(flag)
	flag.position = Vector2(PHOTO_EDGE + 14.0, PHOTO_EDGE + 14.0) * scale
	var words := LillomonWidgets.text(texts.t("photo_caption"), int(20 * scale), LillomonPalette.INK, true)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	paper.add_child(words)
	words.position = Vector2(0.0, (PHOTO_EDGE + PHOTO.size.y) * scale)
	words.size = Vector2(whole.x, PHOTO_FOOT) * scale
	var on := LillomonWidgets.button(texts.t("back" if from_pass else "demo_go_on"), func() -> void:
		if from_pass:
			show_pass(save)
		else:
			lillostela_closed.emit(), 28, 68)
	on.name = "PhotoOn"
	on.size = Vector2(320.0, 68.0)
	on.position = Vector2((view.x - 320.0) / 2.0, minf(view.y - 92.0, paper.position.y + paper.size.y + 14.0))
	add_child(on)
	on.grab_focus()


## Lays `picture` on `paper` over `room`, both in the photo's own pixels.
func _in_photo(paper: Control, picture: Texture2D, room: Rect2, scale: float) -> TextureRect:
	var one := TextureRect.new()
	one.texture = picture
	one.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	one.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	one.stretch_mode = TextureRect.STRETCH_SCALE
	one.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_child(one)
	one.position = room.position * scale
	one.size = room.size * scale
	return one


## Where the ribbon of the knight at `place` of a list of `knights` hangs, in cells from the paper's corner to its
## middle: row after row, the last row centred when it is not full.
static func rural_slot(place: int, knights: int) -> Vector2:
	var columns := rural_columns(knights)
	var row := place / columns
	var held := knights - row * columns if row == (knights - 1) / columns else columns
	return Vector2(place % columns + 0.5 + (columns - held) * 0.5, row + 0.5)


## The Rural Lillostela over the whole screen: the title, "dryland" by hand, who, the ribbons `save`
## holds each in the place its knight has on the list, the whale noted and who signs.
func _show_rural(save: LillomonSave, from_pass: bool) -> void:
	var back := ColorRect.new()
	back.color = LillomonPalette.INK.darkened(0.45)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var view := get_viewport().get_visible_rect().size
	var scale := maxf(1.0, floorf(minf(view.x * 0.94 / LILLOSTELA.x, (view.y - 120.0) / LILLOSTELA.y) * 4.0) / 4.0)
	var sheet := TextureRect.new()
	sheet.name = "Rural"
	sheet.texture = load("res://assets/ui/lillostela_rural.png")
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sheet.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(sheet)
	sheet.size = LILLOSTELA * scale
	sheet.position = Vector2((view.x - sheet.size.x) / 2.0, maxf(12.0, (view.y - 100.0 - sheet.size.y) / 2.0))
	for band: Array in [["RuralTitle", RURAL_TITLE, texts.t("rural_title"), 24, LillomonPalette.GOLD_INK, true],
			["RuralDry", RURAL_DRY, texts.t("rural_dry"), 15, RURAL_INK, false],
			["RuralName", RURAL_NAME, lillostela_line(save), 15, LillomonPalette.INK, true],
			["RuralWhale", RURAL_WHALE, texts.t("rural_whale") % LillomonBestiary.SPECIES[LillomonJousts.GIVES[0]].name, 14, LillomonPalette.GOLD_INK, true],
			["RuralSigned", RURAL_SIGNED, texts.t("rural_signed"), 11, RURAL_INK, false]]:
		var words := LillomonWidgets.text(band[2], int(band[3] * scale), band[4], band[5])
		words.name = band[0]
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if band[0] == "RuralSigned":
			words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			words.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		else:
			words.clip_text = true
			var size_now := int(band[3] * scale)
			while size_now > int(9 * scale) and LillomonWidgets.written(words).x > band[1].size.x * scale:
				size_now -= 1
				words.add_theme_font_size_override("font_size", size_now)
		if band[0] == "RuralDry":
			words.rotation = -0.05
		if band[0] == "RuralSigned":
			words.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			words.custom_minimum_size = band[1].size * scale
		sheet.add_child(words)
		words.position = band[1].position * scale
		words.size = band[1].size * scale
	var hung := Control.new()
	hung.name = "RuralRibbons"
	sheet.add_child(hung)
	var columns := rural_columns(LillomonJousts.KNIGHTS.size())
	var lines := ceili(float(LillomonJousts.KNIGHTS.size()) / columns)
	var cell := Vector2(RURAL_RIBBONS.size.x / columns, RURAL_RIBBONS.size.y / lines)
	var tall := minf(cell.y * 0.8, cell.x * 0.9)
	for i in LillomonJousts.KNIGHTS.size():
		var k: Dictionary = LillomonJousts.KNIGHTS[i]
		if not LillomonJousts.tied(save, k.id):
			continue
		var one := ribbon(k, tall * scale)
		hung.add_child(one)
		one.position = (RURAL_RIBBONS.position + rural_slot(i, LillomonJousts.KNIGHTS.size()) * cell - Vector2(tall * 0.3, tall * 0.5)) * scale
	var on := LillomonWidgets.button(texts.t("back" if from_pass else "demo_go_on"), func() -> void:
		if from_pass:
			show_pass(save)
		else:
			lillostela_closed.emit(), 28, 68)
	on.name = "LillostelaOn"
	on.custom_minimum_size.x = 320.0
	on.size = Vector2(320.0, 68.0)
	on.position = Vector2((view.x - 320.0) / 2.0, minf(view.y - 92.0, sheet.position.y + sheet.size.y + 14.0))
	add_child(on)
	on.grab_focus()
