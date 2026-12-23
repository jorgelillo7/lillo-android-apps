## Putt Dash's screens over the 3D hole: the menu, the courses and their hole maps, the HUD with
## the clock, hole and round results, Normal's hole and scorecard, Hole in one's results, the day's table, the profile, local play,
## settings, How to play and About. Emits what the player chose; main.gd decides what happens.
class_name MinigolfUi
extends CanvasLayer

signal today_picked
signal courses_picked
signal course_picked(course: int)
signal hole_picked(course: int, number: int)
signal party_picked
signal party_started(names: Array, use_today: bool, strokes_only: bool)
signal normal_picked
signal normal_resumed
signal normal_restarted
signal ace_picked
signal table_picked
signal paste_picked
signal share_picked
signal next_picked
signal challenge_picked
signal challenge_started
signal again_picked
signal map_picked
signal menu_picked
signal profile_saved(name: String, avatar: int, ball: int)
signal profile_closed
signal normal_shared
signal stayed
signal left
signal locker_saved(pattern: int, trail: int, flag: int)
signal unlock_worn(kind: String, index: int)
signal round_started
signal setting_toggled(key: String)
signal turn_started

const FONT := LilloTheme.TITLE_FONT
const CLOCK_SIZE := 50
## HUD sizes at scale 1, scaled together by `hud_scale`.
const HOLE_SIZE := 32
const STROKES_SIZE := 27
const HINT_SIZE := 28
const BACK_SIZE := 60.0
## Room kept between the back button and the HUD's text.
const BACK_GAP := 12.0
## Room for the round card's twist, the longest (name, line and the note on bests) included.
const ROUND_INTRO_TWIST_HEIGHT := 176.0
## The smallest text on a card.
const CARD_SMALLEST := 24
## A locker choice's square: 48 dp or more on a 1080-wide phone.
const LOCKER_SWATCH := 88.0
## Between the menu's corner buttons and its card, when the card stands under them.
const CORNER_GAP := 8.0
## The clock plate's padding above and below its digits, in shares of the font size.
const CLOCK_TOP := 0.3
const CLOCK_BOTTOM := 0.08
const READING := LilloTheme.BODY_FONT
const PRIVACY := "jorgelillo7.github.io/privacy/minigolf/"

var colours: Dictionary
var texts: Dictionary
var audio: LilloAudio
var root: MarginContainer
var screens := {}
var current := ""
var clock_label: Label
var hole_label: Label
var strokes_label: Label
var hint_label: Label
var hud_back: LilloIconButton
var clock_plate_node: PanelContainer
var hud_top: VBoxContainer
## The HUD's current scale (`hud_scale` of the canvas).
var hud_factor := 1.0
## "Calm camera": the slipping clock turns red without beating.
var calm := false
var level_map: LilloLevelMap
var map_course := 0
## (course, number) -> int and -> bool, from main.gd.
var stars_of: Callable
var open_of: Callable
var course_open_of: Callable
## () -> Dictionary: the switches as they are now ({sound, music, vibration, calm, aim, look}).
var settings_of: Callable
var _toast_layer: Control
## Today's twist (MinigolfTwist), named on the menu.
var today_twist := MinigolfTwist.NONE
## True while something unlocked has not been seen in the locker: a dot on the gear.
var locker_news := false
var _unlock_queue: Array = []
var _unlock_colour := 0
var _unlock_back := "menu"
## Said after the strokes on the HUD: the twist the hole is played on, or its par.
var _twist_note := ""


func _init(palette: Dictionary, words: Dictionary, sounds: LilloAudio) -> void:
	colours = palette
	texts = words
	audio = sounds


func _ready() -> void:
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.theme = LilloTheme.build(FONT, colours.button, colours.ink)
	add_child(holder)
	root = MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(root)
	LilloSafeArea.attach(root)
	_toast_layer = Control.new()
	_toast_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_toast_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(_toast_layer)
	_build_hud()
	get_viewport().size_changed.connect(_fit_hud)


## Shows screen `name` (built by `make` the first time or always when `rebuild`), hiding the rest.
func show_screen(name: String) -> void:
	for key in screens:
		screens[key].visible = key == name
	current = name
	if screens.has(name) and screens[name] is Control and name != "hud":
		LilloFx.pop_in(screens[name])


func _set_screen(name: String, node: Control) -> void:
	if screens.has(name):
		screens[name].queue_free()
	screens[name] = node
	node.visible = false
	root.add_child(node)


func toast(text: String) -> void:
	LilloFx.toast(_toast_layer, text, Color.WHITE, colours.ink, 2.6)


func _label(text: String, size: int, colour := Color.WHITE, reading := false) -> Label:
	var label := LilloTheme.title(text, size)
	label.add_theme_color_override("font_color", colour)
	if colour == colours.ink:
		# Ink on a cream card needs no outline; the theme's ink outline only fattens it to a blot.
		label.add_theme_constant_override("outline_size", 0)
	if reading:
		label.add_theme_font_override("font", READING)
		label.add_theme_constant_override("outline_size", 0)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _column(separation := 14) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", separation)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	return column


## `child` centred on the screen, shrunk to fit when it is taller or wider (a phone sideways). A
## plain Control holds it, so the card's size never pushes the screen's layout past its edges. Where
## it would touch `corner`, buttons at the top right (a square foldable), it stands under them.
func _centre(child: Control, corner: Control = null) -> Control:
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(child)
	# The deferred call can outlive the card (a screen rebuilt in the same frame frees it), and a
	# lambda holding a freed node errors before its body runs: it holds ids and looks the nodes up.
	var holder_id := holder.get_instance_id()
	var child_id := child.get_instance_id()
	var corner_id := corner.get_instance_id() if corner else 0
	var fit := func() -> void:
		var box := instance_from_id(holder_id) as Control
		var card := instance_from_id(child_id) as Control
		if box == null or card == null:
			return
		var need := card.get_combined_minimum_size()
		card.size = need
		var k := minf(1.0, minf(box.size.x / maxf(need.x, 1.0), box.size.y / maxf(need.y, 1.0)))
		var top := 0.0
		var buttons := instance_from_id(corner_id) as Control if corner_id != 0 else null
		if buttons:
			var taken := buttons.get_combined_minimum_size() + Vector2.ONE * CORNER_GAP
			var at := (box.size - need * k) / 2.0
			if at.y < taken.y and at.x + need.x * k > box.size.x - taken.x:
				top = taken.y
				k = minf(k, (box.size.y - top) / maxf(need.y, 1.0))
		card.scale = Vector2(k, k)
		card.position = Vector2((box.size.x - need.x * k) / 2.0, top + (box.size.y - top - need.y * k) / 2.0)
	holder.resized.connect(func() -> void: fit.call_deferred())
	child.minimum_size_changed.connect(func() -> void: fit.call_deferred())
	fit.call_deferred()
	return holder


func _button(text: String, action: Callable, fill := Color(0, 0, 0, 0), size := 30) -> Button:
	var b := LilloTheme.button(text, action, size, 76.0)
	b.custom_minimum_size.x = 420
	if fill.a > 0.0:
		b.add_theme_stylebox_override("normal", LilloTheme.box(fill, fill.darkened(0.35)))
		b.add_theme_stylebox_override("hover", LilloTheme.box(fill.lightened(0.1), fill.darkened(0.35)))
	return b


func _panel(outline := true) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(colours.panel, 0.96)
	style.set_corner_radius_all(28)
	style.set_content_margin_all(26)
	if outline:
		style.border_color = colours.ink
		style.set_border_width_all(4)
	style.shadow_color = Color(0, 0, 0, 0.25)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 5)
	panel.add_theme_stylebox_override("panel", style)
	return panel


# --- Menu -----------------------------------------------------------------------------------

## The menu: title, today's round (with today's time once played), the three modes (Normal with
## the hole it is on, Hole in one with its best run), local play, the day's table; settings,
## How to play and sound in the corner. `streak` days in a row of today's round show from two on.
func show_menu(today_ticks: int, table_rows: int, sound_on: bool, normal_on := 0, ace_best := 0, streak := 0) -> void:
	var screen := Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column := _column(12)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var card := _panel(false)
	(card.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color(colours.panel, 0.82)
	card.add_child(column)
	var corner := HBoxContainer.new()
	var holder := _centre(card, corner)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(holder)
	var title := _label(texts.title, 60, Color.WHITE)
	title.add_theme_constant_override("outline_size", 18)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size.x = 560
	column.add_child(title)
	var sub := _label(texts.subtitle, 26, colours.ink, true)
	sub.add_theme_font_size_override("font_size", 26)
	column.add_child(sub)
	column.add_child(_gap(10))
	var today := _button(texts.today, func() -> void: today_picked.emit(), colours.accent, 36)
	today.custom_minimum_size.y = 96
	column.add_child(_centre_row(today))
	if today_ticks > 0:
		var done: String = texts.today_done % MinigolfScore.time(today_ticks, texts.language)
		column.add_child(_chip(done + ("  ·  " + texts.streak % streak if streak > 1 else "")))
	elif today_twist != MinigolfTwist.NONE:
		column.add_child(_twist_tag(today_twist, 28, texts.today_twist % twist_name(today_twist)))
		if streak > 1:
			column.add_child(_chip(texts.streak_keep % streak))
	else:
		column.add_child(_chip(texts.streak_keep % streak if streak > 1 else texts.today_hint))
	var normal_text: String = texts.normal_on % normal_on if normal_on > 0 else texts.normal
	column.add_child(_centre_row(_button(normal_text, func() -> void: normal_picked.emit())))
	column.add_child(_centre_row(_button(texts.courses, func() -> void: courses_picked.emit())))
	var ace_text: String = texts.ace_on % ace_best if ace_best > 0 else texts.ace
	column.add_child(_centre_row(_button(ace_text, func() -> void: ace_picked.emit())))
	column.add_child(_centre_row(_button(texts.party, func() -> void: party_picked.emit())))
	var table_text: String = texts.table + ("  (%d)" % table_rows if table_rows > 0 else "")
	column.add_child(_centre_row(_button(table_text, func() -> void: table_picked.emit(), colours.ink.lightened(0.25))))
	corner.name = "Corner"
	corner.add_theme_constant_override("separation", 10)
	corner.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	corner.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var gear := LilloIconButton.new("gear", colours.ink, Color.WHITE, 64.0)
	gear.pressed.connect(func() -> void: show_settings())
	if locker_news:
		gear.add_child(_news_dot())
	var info := LilloIconButton.new("info", colours.ink, Color.WHITE, 64.0)
	info.pressed.connect(func() -> void: show_help())
	var mute := LilloIconButton.new("sound" if sound_on else "muted", colours.ink, Color.WHITE, 64.0)
	mute.pressed.connect(func() -> void:
		setting_toggled.emit("sound")
		mute.set_kind("sound" if audio.sound_on else "muted"))
	for b in [mute, info, gear]:
		corner.add_child(b)
	screen.add_child(corner)
	_set_screen("menu", screen)
	show_screen("menu")


## A red dot at the top right of its parent: something new inside.
func _news_dot() -> Control:
	var dot := Control.new()
	dot.name = "NewsDot"
	dot.set_anchors_preset(Control.PRESET_FULL_RECT)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill: Color = colours.accent
	var ring := Color.WHITE
	dot.draw.connect(func() -> void:
		var at := Vector2(dot.size.x * 0.86, dot.size.y * 0.14)
		dot.draw_circle(at, 12.0, ring)
		dot.draw_circle(at, 9.0, fill))
	return dot


func _chip(text: String) -> Control:
	var label := _label(text, 22, colours.ink, true)
	label.add_theme_font_size_override("font_size", 26)
	return label


func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, height)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap


func _centre_row(child: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(child)
	return row


# --- Courses and the hole map ---------------------------------------------------------------

func show_courses() -> void:
	var column := _column(18)
	column.add_child(_label(texts.courses, 52))
	for c in MinigolfCourses.course_count():
		var name := MinigolfCourses.course_name(c, texts.language)
		var open: bool = course_open_of.call(c)
		var earned := 0
		for n in MinigolfCourses.hole_count(c):
			earned += stars_of.call(c, n + 1)
		var label := "%s   %d/%d ★" % [name, earned, MinigolfCourses.hole_count(c) * 3]
		var b := _button(label if open else name, func() -> void:
			if open:
				course_picked.emit(c)
			else:
				toast(texts.locked % MinigolfCourses.course_name(c - 1, texts.language)),
			MinigolfPalette.stripe(c) if open else Color(0.55, 0.55, 0.6), 32)
		b.custom_minimum_size = Vector2(480, 96)
		column.add_child(_centre_row(b))
	column.add_child(_gap(6))
	column.add_child(_centre_row(_button(texts.back, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))))
	_set_screen("courses", _centre(column))
	show_screen("courses")


func show_map(course: int) -> void:
	map_course = course
	var stripe := MinigolfPalette.stripe(course)
	level_map = LilloLevelMap.new(MinigolfCourses.hole_count(course),
		func(n: int) -> int: return stars_of.call(map_course, n),
		func(n: int) -> bool: return open_of.call(map_course, n),
		{"tile": stripe, "tile_lip": stripe.darkened(0.35), "tab": Color(colours.ink, 0.75),
			"star": colours.gold, "arrow": colours.ink.lightened(0.2), "arrow_lip": colours.ink}, 6)
	level_map.picked.connect(func(n: int) -> void: hole_picked.emit(map_course, n))
	level_map.back_pressed.connect(func() -> void: courses_picked.emit())
	_set_screen("map", level_map)
	show_screen("map")
	level_map.open(MinigolfCourses.course_name(course, texts.language))


# --- HUD ------------------------------------------------------------------------------------

func _build_hud() -> void:
	var hud := Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_top = VBoxContainer.new()
	hud_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hud_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hud_top)
	clock_plate_node = clock_plate(colours)
	clock_label = clock_plate_node.get_child(0)
	# A plain holder, not a container, so the plate's heartbeat scale is not reset on every tick.
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	holder.add_child(clock_plate_node)
	clock_plate_node.resized.connect(func() -> void: holder.custom_minimum_size = clock_plate_node.size)
	hud_top.add_child(holder)
	hole_label = _label("", HOLE_SIZE, Color.WHITE)
	hud_top.add_child(hole_label)
	strokes_label = _label("", STROKES_SIZE, Color.WHITE)
	hud_top.add_child(strokes_label)
	hud_back = LilloIconButton.new("back", colours.ink, Color.WHITE, BACK_SIZE)
	hud_back.pressed.connect(func() -> void: menu_picked.emit())
	hud.add_child(hud_back)
	hint_label = _label("", HINT_SIZE, Color.WHITE)
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hud.add_child(hint_label)
	_set_screen("hud", hud)
	_fit_hud()


## How much bigger than its base size the HUD is drawn on a canvas of `canvas` (the stretched
## viewport, 720 on its short side): a tall phone has room above the hole for a bigger clock, a
## tablet upright a little, a screen held sideways none.
static func hud_scale(canvas: Vector2) -> float:
	if canvas.x >= canvas.y:
		return 1.0
	return clampf(1.0 + (canvas.y / canvas.x - 1.4) * 0.5, 1.0, 1.3)


## Sizes the HUD for the canvas as it is now: the clock's plate, the hole's name (smaller still
## when a long one would reach the back button), the strokes and the hint.
func _fit_hud() -> void:
	var canvas := get_viewport().get_visible_rect().size
	hud_factor = hud_scale(canvas)
	var f := hud_factor
	_size_plate(clock_plate_node, f)
	hud_top.add_theme_constant_override("separation", roundi(4 * f))
	hole_label.add_theme_font_size_override("font_size", roundi(HOLE_SIZE * f))
	hole_label.add_theme_constant_override("outline_size", roundi(14 * f))
	strokes_label.add_theme_font_size_override("font_size", roundi(STROKES_SIZE * f))
	strokes_label.add_theme_constant_override("outline_size", roundi(12 * f))
	hint_label.add_theme_font_size_override("font_size", roundi(HINT_SIZE * f))
	hint_label.add_theme_constant_override("outline_size", roundi(10 * f))
	hint_label.offset_top = -120 * f
	_fit_hole_label()


## The width the HUD's centred text may take without reaching the back button.
func hud_text_room() -> float:
	var canvas := get_viewport().get_visible_rect().size
	var side := root.get_theme_constant("margin_left") + BACK_SIZE + BACK_GAP
	return canvas.x - 2.0 * side


func _fit_hole_label() -> void:
	var size := roundi(HOLE_SIZE * hud_factor)
	var font := hole_label.get_theme_font("font")
	var room := hud_text_room()
	while size > 16 and font.get_string_size(hole_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x \
			+ hole_label.get_theme_constant("outline_size") > room:
		size -= 1
	hole_label.add_theme_font_size_override("font_size", size)


## The HUD for a hole: its name, the clock unless `clockless`, the strokes followed by the twist's
## name or `note` (Normal's par, Hole in one's single putt).
func show_hud(hole_text: String, clockless: bool, twist := MinigolfTwist.NONE, note := "") -> void:
	hole_label.text = hole_text
	_twist_note = "" if twist == MinigolfTwist.NONE else " · " + twist_name(twist)
	if note != "":
		_twist_note += " · " + note
	_fit_hole_label()
	clock_plate_node.get_parent().visible = not clockless
	clock_plate_node.scale = Vector2.ONE
	strokes_label.text = texts.strokes % 0 + _twist_note
	hint_label.text = ""
	show_screen("hud")


## The clock and strokes; `slipping` turns the clock red as a medal is about to be lost.
func set_clock(ticks: int, strokes: int, slipping := false) -> void:
	clock_label.text = MinigolfScore.time(ticks, texts.language)
	clock_label.add_theme_color_override("font_color", colours.accent_lip if slipping else colours.ink)
	# A heartbeat on the plate while the medal slips, twice a second.
	var plate := clock_plate_node
	plate.pivot_offset = plate.size / 2.0
	var beat := pow(maxf(0.0, sin(Time.get_ticks_msec() / 1000.0 * TAU * 2.0)), 6.0) if slipping and not calm else 0.0
	plate.scale = Vector2.ONE * (1.0 + 0.07 * beat)
	strokes_label.text = texts.strokes % strokes + _twist_note


## The flag-shaped plate the race clock sits on, its label its only child. Luckiest Guy draws its
## capitals above the line box Godot gives it, so the plate pads the top more than the bottom to
## keep the digits inside and centred.
static func clock_plate(palette: Dictionary, scale := 1.0) -> PanelContainer:
	var plate := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = palette.panel
	style.border_color = palette.ink
	plate.add_theme_stylebox_override("panel", style)
	plate.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := LilloTheme.title("0,0 s", CLOCK_SIZE)
	label.add_theme_font_override("font", FONT)
	label.add_theme_color_override("font_color", palette.ink)
	label.add_theme_constant_override("outline_size", 0)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plate.add_child(label)
	_size_plate(plate, scale)
	return plate


## Sets the plate and its digits to `scale` times their base size.
static func _size_plate(plate: PanelContainer, scale: float) -> void:
	var style: StyleBoxFlat = plate.get_theme_stylebox("panel")
	var size := roundi(CLOCK_SIZE * scale)
	style.set_border_width_all(maxi(3, roundi(4 * scale)))
	style.corner_radius_top_left = roundi(14 * scale)
	style.corner_radius_bottom_left = roundi(26 * scale)
	style.corner_radius_top_right = roundi(36 * scale)
	style.corner_radius_bottom_right = roundi(36 * scale)
	style.content_margin_left = 28 * scale
	style.content_margin_right = 34 * scale
	style.content_margin_top = size * CLOCK_TOP
	style.content_margin_bottom = size * CLOCK_BOTTOM
	var label: Label = plate.get_child(0)
	label.add_theme_font_size_override("font_size", size)
	label.custom_minimum_size.x = size * 3.6
	plate.reset_size()


## Settles the clock's plate at its own size, as the ball drops.
func still_clock() -> void:
	clock_plate_node.scale = Vector2.ONE


func set_hint(text: String) -> void:
	hint_label.text = text


# --- Results --------------------------------------------------------------------------------

## A finished hole: time, strokes, medal and the medal times, how far the next medal up was, and by how
## much it beat `before` (the best time until now, 0 when none); buttons to go on, Again first when the
## medal was under a second away.
func show_hole_result(ticks: int, strokes: int, medals: Array, best: bool, has_next: bool, can_challenge := false, before := 0) -> void:
	var panel := _panel()
	var column := _column(10)
	panel.add_child(column)
	var medal := MinigolfScore.medal(ticks, medals)
	var heading: String = texts.hole_in_one if strokes == 1 else texts.holed
	column.add_child(_label(heading, 54, colours.accent))
	column.add_child(_label(MinigolfScore.time(ticks, texts.language), 64, colours.ink))
	column.add_child(_medal_row(medal))
	column.add_child(_label(texts.medal_times % [MinigolfScore.time(medals[0], texts.language), MinigolfScore.time(medals[1], texts.language),
		MinigolfScore.time(medals[2], texts.language)], CARD_SMALLEST, colours.ink, true))
	var gap := MinigolfScore.to_next_medal(ticks, medals)
	if not gap.is_empty():
		column.add_child(_label(texts.medal_gaps[gap.medal] % MinigolfScore.time(gap.ticks, texts.language), 30, colours.accent))
	if best:
		column.add_child(_label(texts.new_best, 30, colours.button))
		if before > ticks:
			column.add_child(_label(texts.faster % MinigolfScore.time(ceili((before - ticks) / 6.0) * 6, texts.language), 26, colours.ink, true))
	var close: bool = not gap.is_empty() and gap.ticks < MinigolfSim.TICKS
	var again := _centre_row(_button(texts.again, func() -> void: again_picked.emit(), colours.accent if close else Color(0, 0, 0, 0)))
	if close:
		column.add_child(again)
	if has_next:
		column.add_child(_centre_row(_button(texts.next, func() -> void: next_picked.emit(), Color(0, 0, 0, 0) if close else colours.accent)))
	if can_challenge:
		column.add_child(_centre_row(_button(texts.challenge, func() -> void: challenge_picked.emit(), colours.button)))
	if not close:
		column.add_child(again)
	column.add_child(_centre_row(_button(texts.map, func() -> void: map_picked.emit(), colours.ink.lightened(0.25))))
	_set_screen("hole_result", _centre(panel))
	show_screen("hole_result")


## A hole of Normal: its strokes against its par, the round's total against par so far, and on to
## the next hole (or the scorecard after the last).
func show_normal_hole(hole: MinigolfHole, strokes: int, holed: bool, played: MinigolfNormalRound) -> void:
	var panel := _panel()
	var column := _column(10)
	panel.add_child(column)
	var heading: String = texts.hole_in_one if holed and strokes == 1 else (texts.holed if holed else texts.out_of_strokes)
	column.add_child(_label(heading, 54 if holed else 40, colours.accent))
	var score := MinigolfNormalRound.score(strokes, holed)
	column.add_child(_label(texts.one_stroke if score == 1 else texts.stroke_count % score, 44, colours.ink))
	column.add_child(_label("%s · %s" % [texts.par % hole.par, MinigolfNormalRound.to_par_text(score - hole.par, texts.language)], 30, colours.ink))
	column.add_child(_label(texts.par_total % [played.total(), MinigolfNormalRound.to_par_text(played.to_par(), texts.language)]
		+ "  ·  " + texts.hole_of % [played.index(), MinigolfNormalRound.hole_ids().size()], CARD_SMALLEST, colours.ink, true))
	column.add_child(_centre_row(_button(texts.next, func() -> void: next_picked.emit(), colours.accent)))
	column.add_child(_centre_row(_button(texts.menu, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))))
	_set_screen("normal_hole", _centre(panel))
	show_screen("normal_hole")


## Normal with a round under way: carry on from hole `on_hole`, or start a new round.
func show_normal_start(on_hole: int) -> void:
	var panel := _panel()
	var column := _column(12)
	panel.add_child(column)
	column.add_child(_label(texts.normal, 52, colours.accent))
	column.add_child(_label(texts.normal_hint, 26, colours.ink, true))
	column.add_child(_centre_row(_button(texts.normal_carry_on % on_hole, func() -> void: normal_resumed.emit(), colours.accent, 32)))
	column.add_child(_centre_row(_button(texts.normal_new, func() -> void: normal_restarted.emit())))
	column.add_child(_centre_row(_button(texts.back, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))))
	_set_screen("normal_start", _centre(panel))
	show_screen("normal_start")


## Normal's scorecard: each hole's par and strokes in two halves of nine, the total against par and
## the best round; it can be sent to the group.
func show_normal_card(played: MinigolfNormalRound, best: int, new_best: bool) -> void:
	var panel := _panel()
	var column := _column(8)
	panel.add_child(column)
	column.add_child(_label(texts.scorecard, 44, colours.accent))
	var ids := MinigolfNormalRound.hole_ids()
	for half in 2:
		var grid := GridContainer.new()
		grid.columns = 10
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 2)
		grid.add_child(_cell("", true, true))
		for i in range(half * 9, half * 9 + 9):
			grid.add_child(_cell(str(i + 1), true))
		grid.add_child(_cell("Par", false, true))
		for i in range(half * 9, half * 9 + 9):
			grid.add_child(_cell(str(MinigolfCourses.by_id(ids[i]).par)))
		grid.add_child(_cell(texts.you.capitalize(), true, true))
		for i in range(half * 9, half * 9 + 9):
			var text := str(played.scores[i]) if i < played.scores.size() else "·"
			var cell := _cell(text, true)
			if i < played.scores.size():
				var over: int = int(played.scores[i]) - MinigolfCourses.by_id(ids[i]).par
				if over < 0:
					cell.add_theme_color_override("font_color", colours.button)
			grid.add_child(cell)
		column.add_child(_centre_row(grid))
	column.add_child(_label(texts.par_total % [played.total(), MinigolfNormalRound.to_par_text(played.to_par(), texts.language)], 40, colours.ink))
	if new_best:
		column.add_child(_label(texts.new_best, 30, colours.button))
	elif best > 0:
		column.add_child(_label(texts.best_round % best, CARD_SMALLEST, colours.ink, true))
	column.add_child(_centre_row(_button(texts.share, func() -> void: normal_shared.emit(), colours.accent)))
	var again := _button(texts.again, func() -> void: again_picked.emit())
	var menu := _button(texts.menu, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))
	var row := _centre_row(again)
	row.add_theme_constant_override("separation", 10)
	row.add_child(menu)
	for b: Button in [again, menu]:
		b.custom_minimum_size.x = 205
	column.add_child(row)
	_set_screen("normal_card", _centre(panel))
	show_screen("normal_card")


## Hole in one after a putt: made (on up the ladder), missed (the run's end, with the best run) or
## the whole ladder made.
func show_ace_result(run: MinigolfAceRun, best: int, new_best: bool) -> void:
	var panel := _panel()
	var column := _column(10)
	panel.add_child(column)
	var total := MinigolfAceRun.length()
	if run.perfect():
		column.add_child(_label(texts.ace_perfect % total, 46, colours.accent))
	elif run.over:
		column.add_child(_label(texts.ace_missed, 54, colours.accent))
		column.add_child(_label(texts.ace_run % run.holed, 44, colours.ink))
	else:
		column.add_child(_label(texts.hole_in_one, 54, colours.accent))
		column.add_child(_label(texts.hole_of % [run.holed, total], 36, colours.ink))
	if run.finished():
		if new_best:
			column.add_child(_label(texts.new_best, 30, colours.button))
		else:
			column.add_child(_label(texts.ace_record % [best, total], 28, colours.ink, true))
		column.add_child(_centre_row(_button(texts.again, func() -> void: again_picked.emit(), colours.accent)))
	else:
		column.add_child(_centre_row(_button(texts.next, func() -> void: next_picked.emit(), colours.accent)))
	column.add_child(_centre_row(_button(texts.menu, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))))
	_set_screen("ace_result", _centre(panel))
	show_screen("ace_result")


func _medal_row(medal: MinigolfScore.Medal, named := true) -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	var disc := Control.new()
	disc.custom_minimum_size = Vector2(56, 56)
	var colour := MinigolfPalette.medal_colour(colours, medal)
	disc.draw.connect(func() -> void:
		disc.draw_circle(Vector2(28, 28), 27, colours.ink)
		disc.draw_circle(Vector2(28, 28), 23, colour)
		disc.draw_colored_polygon(LilloStars.shape(Vector2(28, 29), 13), Color(1, 1, 1, 0.85)))
	row.add_child(disc)
	if named and medal != MinigolfScore.Medal.NONE:
		row.add_child(_label(texts.medals[int(medal)], 36, colours.ink))
	return row


## A friend's challenge before it starts: who, the time to beat, where, and how to shoot.
func show_challenge_intro(friend: String, avatar: int, ticks: int, where: String) -> void:
	var panel := _panel()
	var column := _column(12)
	panel.add_child(column)
	var face := Control.new()
	face.custom_minimum_size = Vector2(96, 96)
	face.add_child(MinigolfAvatar.new(avatar, 96.0))
	column.add_child(_centre_row(face))
	column.add_child(_label(texts.challenge_intro % friend, 46, colours.accent))
	column.add_child(_label(MinigolfScore.time(ticks, texts.language), 72, colours.ink))
	column.add_child(_label(texts.challenge_target % where, 26, colours.ink, true))
	column.add_child(_label(texts.hints.pull, CARD_SMALLEST, colours.ink, true))
	column.add_child(_centre_row(_button(texts.challenge_go, func() -> void: challenge_started.emit(), colours.accent, 34)))
	column.add_child(_centre_row(_button(texts.menu, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))))
	_set_screen("challenge_intro", _centre(panel))
	show_screen("challenge_intro")


## The end of a friend's challenge: who won, both times, and sending one's own time back.
func show_challenge_result(mine: int, theirs: int, friend: String) -> void:
	var panel := _panel()
	var column := _column(10)
	panel.add_child(column)
	var heading: String = texts.challenge_win if mine < theirs else (texts.challenge_tie if mine == theirs else texts.challenge_lose)
	column.add_child(_label(heading % friend, 46, colours.accent))
	column.add_child(_label(MinigolfScore.time(mine, texts.language), 64, colours.ink))
	column.add_child(_label(texts.challenge_vs % [MinigolfScore.time(mine, texts.language), friend,
		MinigolfScore.time(theirs, texts.language)], 24, colours.ink, true))
	if mine > theirs:
		column.add_child(_label(texts.challenge_gap % MinigolfScore.time(mine - theirs, texts.language), 26, colours.button))
	# Reply sends one's own time: worth it after a win or a tie; after a loss, Again leads.
	if mine <= theirs:
		column.add_child(_centre_row(_button(texts.reply, func() -> void: challenge_picked.emit(), colours.accent, 32)))
		column.add_child(_centre_row(_button(texts.again, func() -> void: again_picked.emit())))
	else:
		column.add_child(_centre_row(_button(texts.again, func() -> void: again_picked.emit(), colours.accent, 32)))
	column.add_child(_centre_row(_button(texts.menu, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))))
	_set_screen("challenge_result", _centre(panel))
	show_screen("challenge_result")


## The end of today's round: total, each hole, whether it is the official time; send it to the
## group, the table, the menu.
## The round's end: its time, each hole's time with its medal, or the twist's tag instead of
## medals on a day whose times do not count for them.
func show_round_result(total: int, holes: Array, official: bool, twist := MinigolfTwist.NONE) -> void:
	var panel := _panel()
	var column := _column(10)
	panel.add_child(column)
	column.add_child(_label(texts.round_over, 46, colours.accent))
	column.add_child(_label(MinigolfScore.time(total, texts.language), 72, colours.ink))
	var medals := MinigolfTwist.counts_for_bests(twist)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	for h in holes:
		var cell := _column(2)
		var hole := MinigolfCourses.by_id(h.hole)
		if medals:
			cell.add_child(_medal_row(MinigolfScore.medal(h.ticks, hole.medals), false))
		cell.add_child(_label(MinigolfScore.time(h.ticks, texts.language), 28, colours.ink))
		row.add_child(cell)
	column.add_child(row)
	if twist != MinigolfTwist.NONE:
		column.add_child(_twist_tag(twist, 30))
		if not medals:
			column.add_child(_label(texts.twist_best, 26, colours.ink, true))
	column.add_child(_label(texts.official if official else texts.practice, CARD_SMALLEST, colours.ink, true))
	column.add_child(_centre_row(_button(texts.share, func() -> void: share_picked.emit(), colours.accent, 32)))
	column.add_child(_centre_row(_button(texts.table, func() -> void: table_picked.emit())))
	column.add_child(_centre_row(_button(texts.menu, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))))
	_set_screen("round_result", _centre(panel))
	show_screen("round_result")


## Today's round before it starts: its three holes and the day's twist, what it does and whether
## its times count as course bests.
func show_round_intro(hole_ids: Array, twist: int) -> void:
	var panel := _panel()
	var column := _column(10)
	column.custom_minimum_size.x = 520
	panel.add_child(column)
	column.add_child(_label(texts.today, 46, colours.accent))
	for i in hole_ids.size():
		var hole := MinigolfCourses.by_id(hole_ids[i])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var stripe := ColorRect.new()
		stripe.color = MinigolfPalette.stripe(hole.course)
		stripe.custom_minimum_size = Vector2(10, 44)
		row.add_child(stripe)
		var name := _label("%d · %s" % [i + 1, hole.name_in(texts.language)], 30, colours.ink)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name)
		var where := _label("%s %d" % [MinigolfCourses.course_name(hole.course, texts.language), hole.number],
			CARD_SMALLEST, colours.ink, true)
		where.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(where)
		column.add_child(row)
	column.add_child(_gap(4))
	# The twist's block keeps one height on every day, so Play sits at the same place on every card.
	var about := VBoxContainer.new()
	about.add_theme_constant_override("separation", 8)
	about.alignment = BoxContainer.ALIGNMENT_CENTER
	about.custom_minimum_size.y = ROUND_INTRO_TWIST_HEIGHT
	column.add_child(about)
	if twist == MinigolfTwist.NONE:
		about.add_child(_label(texts.round_plain, 26, colours.ink, true))
	else:
		about.add_child(_twist_tag(twist, 34, texts.today_twist % twist_name(twist)))
		about.add_child(_label(texts.twists[MinigolfTwist.NAMES[twist]].line, 28, colours.ink, true))
		if not MinigolfTwist.counts_for_bests(twist):
			about.add_child(_label(texts.twist_best, 28, colours.accent_lip, true))
	column.add_child(_centre_row(_button(texts.round_go, func() -> void: round_started.emit(), colours.accent, 34)))
	column.add_child(_centre_row(_button(texts.menu, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))))
	_set_screen("round_intro", _centre(panel))
	show_screen("round_intro")


## The twist's tag: its icon and `text` (its name by default) in gold on ink.
func _twist_tag(twist: int, size: int, text := "") -> Control:
	var tag := PanelContainer.new()
	# Flat, with no button's lip or shadow: a tag is read, never tapped.
	var flat := StyleBoxFlat.new()
	flat.bg_color = colours.ink
	flat.set_corner_radius_all(18)
	flat.set_content_margin_all(10)
	tag.add_theme_stylebox_override("panel", flat)
	tag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(line)
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(size, size)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gold: Color = colours.gold
	icon.draw.connect(func() -> void: draw_twist_icon(icon, Vector2(size, size) / 2.0, size * 0.42, twist, gold))
	line.add_child(icon)
	line.add_child(_label(text if text != "" else twist_name(twist), size, colours.gold))
	return tag


## Twist `twist`'s icon: two mirrored flags, a snowflake, a target, a moon.
static func draw_twist_icon(canvas: Control, centre: Vector2, r: float, twist: int, colour: Color) -> void:
	var w := maxf(2.0, r * 0.18)
	match MinigolfTwist.NAMES[clampi(twist, 0, MinigolfTwist.count() - 1)]:
		"mirrored":
			canvas.draw_line(centre + Vector2(0, -r), centre + Vector2(0, r), colour, w * 0.6)
			canvas.draw_colored_polygon(PackedVector2Array([centre + Vector2(-r * 0.15, -r * 0.7),
				centre + Vector2(-r, -r * 0.1), centre + Vector2(-r * 0.15, r * 0.5)]), colour)
			canvas.draw_polyline(PackedVector2Array([centre + Vector2(r * 0.15, -r * 0.7), centre + Vector2(r, -r * 0.1),
				centre + Vector2(r * 0.15, r * 0.5), centre + Vector2(r * 0.15, -r * 0.7)]), colour, w * 0.6, true)
		"icy":
			for k in 3:
				var d := Vector2.from_angle(PI / 2.0 + k * PI / 3.0) * r
				canvas.draw_line(centre - d, centre + d, colour, w, true)
				for end in [d, -d]:
					var side: Vector2 = end.normalized().orthogonal() * r * 0.25
					canvas.draw_line(centre + end * 0.6, centre + end * 0.85 + side, colour, w * 0.7, true)
					canvas.draw_line(centre + end * 0.6, centre + end * 0.85 - side, colour, w * 0.7, true)
		"small_cup":
			canvas.draw_arc(centre, r, 0.0, TAU, 28, colour, w, true)
			canvas.draw_arc(centre, r * 0.55, 0.0, TAU, 20, colour, w, true)
			canvas.draw_circle(centre, r * 0.2, colour)
		"night":
			var moon := PackedVector2Array()
			for k in 17:
				moon.append(centre + Vector2.from_angle(lerpf(PI * 0.35, PI * 1.65, k / 16.0)) * r)
			for k in 17:
				moon.append(centre + Vector2(r * 0.35, 0) + Vector2.from_angle(lerpf(PI * 1.45, PI * 0.55, k / 16.0)) * r * 0.78)
			canvas.draw_colored_polygon(moon, colour)


## A twist's name in the player's language.
func twist_name(twist: int) -> String:
	return texts.twists[MinigolfTwist.NAMES[clampi(twist, 0, MinigolfTwist.count() - 1)]].name


# --- The day's table ------------------------------------------------------------------------

## Today's times of everyone whose code was pasted, the player's own included; yesterday's below.
func show_table(rows: Array, yesterday: Array, played := true) -> void:
	var panel := _panel()
	var column := _column(8)
	column.custom_minimum_size.x = 540
	panel.add_child(column)
	column.add_child(_label(texts.table, 46, colours.accent))
	if rows.is_empty():
		column.add_child(_label(texts.table_empty, 24, colours.ink, true))
	for i in rows.size():
		column.add_child(_table_row(i + 1, rows[i]))
	if not yesterday.is_empty():
		column.add_child(_label(texts.yesterday, 30, colours.ink))
		for i in mini(yesterday.size(), 4):
			column.add_child(_table_row(i + 1, yesterday[i]))
	column.add_child(_gap(4))
	if not played:
		if rows.size() == 1:
			column.add_child(_label(texts.beat_one % rows[0].name, 24, colours.ink, true))
		elif rows.size() > 1:
			column.add_child(_label(texts.beat_them, 24, colours.ink, true))
		column.add_child(_centre_row(_button(texts.round_today, func() -> void: today_picked.emit(), colours.accent, 32)))
		column.add_child(_centre_row(_button(texts.paste, func() -> void: paste_picked.emit())))
	else:
		column.add_child(_centre_row(_button(texts.paste, func() -> void: paste_picked.emit(), colours.accent)))
	column.add_child(_centre_row(_button(texts.back, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	var centre := CenterContainer.new()
	centre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centre.size_flags_vertical = Control.SIZE_EXPAND_FILL
	centre.add_child(panel)
	scroll.add_child(centre)
	_set_screen("table", scroll)
	show_screen("table")


func _table_row(place: int, row: Dictionary) -> Control:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	line.add_child(_label("%d" % place, 30, colours.ink))
	line.add_child(MinigolfAvatar.new(int(row.avatar), 52.0))
	var ball := Control.new()
	ball.custom_minimum_size = Vector2(30, 52)
	ball.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ink: Color = colours.ink
	var ball_id := int(row.get("ball", 0))
	ball.draw.connect(func() -> void: draw_ball(ball, Vector2(15, 26), 11.0, ball_id, ink))
	line.add_child(ball)
	var name := _label(row.name + ("  (%s)" % texts.you if row.get("me", false) else ""), 28, colours.ink if not row.get("me", false) else colours.accent)
	name.add_theme_constant_override("outline_size", 0)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(name)
	if place == 1:
		# The day's leader plants their flag.
		var flag := Control.new()
		flag.custom_minimum_size = Vector2(44, 52)
		flag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var flag_id := int(row.get("flag", 0))
		flag.draw.connect(func() -> void: draw_flag(flag, 48.0, flag_id, ink))
		line.add_child(flag)
	var time := _label(MinigolfScore.time(int(row.total), texts.language), 30, colours.ink)
	time.add_theme_constant_override("outline_size", 0)
	line.add_child(time)
	return line


# --- Profile --------------------------------------------------------------------------------

## Name, face and ball colour; asked the first time something is shared. Back leaves without saving.
func show_profile(name: String, avatar: int, ball: int) -> void:
	var chosen := {"avatar": avatar, "ball": ball}
	var panel := _panel()
	var column := _column(10)
	panel.add_child(column)
	column.add_child(_label(texts.profile, 40, colours.accent))
	var field := LineEdit.new()
	field.text = name
	field.placeholder_text = texts.your_name
	field.max_length = MinigolfShareCode.NAME_CHARS
	field.add_theme_font_size_override("font_size", 32)
	field.add_theme_font_override("font", READING)
	field.custom_minimum_size = Vector2(420, 64)
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_centre_row(field))
	column.add_child(_label(texts.name_note, CARD_SMALLEST, colours.ink, true))
	column.add_child(_label(texts.pick_avatar, 26, colours.ink, true))
	var faces := GridContainer.new()
	faces.columns = 6
	faces.add_theme_constant_override("h_separation", 8)
	faces.add_theme_constant_override("v_separation", 8)
	var face_buttons := []
	for i in MinigolfAvatar.KINDS.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(76, 76)
		b.flat = true
		b.add_child(MinigolfAvatar.new(i, 72.0))
		b.pressed.connect(func() -> void:
			chosen.avatar = i
			for j in face_buttons.size():
				face_buttons[j].modulate = Color.WHITE if j == i else Color(1, 1, 1, 0.45))
		b.modulate = Color.WHITE if i == avatar else Color(1, 1, 1, 0.45)
		face_buttons.append(b)
		faces.add_child(b)
	column.add_child(_centre_row(faces))
	column.add_child(_label(texts.ball_colour, 26, colours.ink, true))
	var balls := HBoxContainer.new()
	balls.alignment = BoxContainer.ALIGNMENT_CENTER
	balls.add_theme_constant_override("separation", 10)
	var ball_buttons := []
	for i in MinigolfPalette.BALLS.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(64, 64)
		b.flat = true
		var colour: Color = MinigolfPalette.BALLS[i]
		b.draw.connect(func() -> void:
			b.draw_circle(Vector2(32, 32), 28, colours.ink)
			b.draw_circle(Vector2(32, 32), 24 if chosen.ball == i else 18, colour))
		b.pressed.connect(func() -> void:
			chosen.ball = i
			for other in ball_buttons:
				other.queue_redraw())
		ball_buttons.append(b)
		balls.add_child(b)
	column.add_child(balls)
	var save := _button(texts.save, func() -> void:
		profile_saved.emit(field.text.strip_edges(), chosen.avatar, chosen.ball), colours.accent)
	# Friends see this name on every result and challenge: no saving without one.
	var dim: Color = colours.accent.lerp(Color(0.62, 0.62, 0.62), 0.65)
	save.add_theme_stylebox_override("disabled", LilloTheme.box(dim, dim.darkened(0.3)))
	save.disabled = name.strip_edges() == ""
	field.text_changed.connect(func(t: String) -> void: save.disabled = t.strip_edges() == "")
	var back := _button(texts.back, func() -> void: profile_closed.emit(), colours.ink.lightened(0.25))
	# Sideways the two buttons share a row: one under the other they would shrink the whole card.
	var buttons := BoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	buttons.add_child(save)
	buttons.add_child(back)
	column.add_child(_centre_row(buttons))
	var holder := _centre(panel)
	var lay_out := func() -> void:
		var area := get_viewport().get_visible_rect().size
		buttons.vertical = area.y >= area.x
		for b: Button in [save, back]:
			b.custom_minimum_size.x = 420.0 if buttons.vertical else 260.0
	holder.resized.connect(lay_out)
	lay_out.call()
	_set_screen("profile", holder)
	show_screen("profile")


## The ball's pattern, its trail and the flag: what is earned is put on as it is tapped
## (`locker_saved`); tapping a padlock tells how to earn it and how far the player is.
## `me` is MinigolfProgress.profile(), `stats` MinigolfProgress.stats().
func show_locker(me: Dictionary, stats: Dictionary) -> void:
	var chosen := {"pattern": int(me.pattern), "trail": int(me.trail), "flag": int(me.flag)}
	var colour := int(me.colour)
	var panel := _panel()
	var column := _column(8)
	column.custom_minimum_size.x = 600
	panel.add_child(column)
	column.add_child(_label(texts.locker, 40, colours.accent))
	var rule := _label(texts.unlock_hint, 26, colours.ink, true)
	var rows := {}
	var draws := {
		"pattern": func(canvas: Control, i: int, size: float) -> void:
			draw_ball(canvas, Vector2(size, size) / 2.0, size * 0.36, MinigolfCosmetics.ball_id(colour, i), colours.ink),
		"trail": func(canvas: Control, i: int, size: float) -> void:
			draw_trail(canvas, size, i, MinigolfPalette.ball(colour), colours.ink),
		"flag": func(canvas: Control, i: int, size: float) -> void:
			draw_flag(canvas, size, i, colours.ink),
	}
	var names := {"pattern": texts.patterns, "trail": texts.trails, "flag": texts.flags}
	for kind in ["pattern", "trail", "flag"]:
		var heading := _label("%s: %s" % [texts[kind], names[kind][chosen[kind]]], 28, colours.ink, true)
		column.add_child(heading)
		var locked := []
		for i in MinigolfCosmetics.rules_of(kind).size():
			locked.append(not MinigolfCosmetics.unlocked(kind, i, stats))
		var row := LilloUnlockRow.new(locked, chosen[kind], draws[kind], colours.accent, LOCKER_SWATCH)
		row.picked.connect(func(i: int) -> void:
			chosen[kind] = i
			heading.text = "%s: %s" % [texts[kind], names[kind][i]]
			rule.text = texts.unlock_hint
			locker_saved.emit(chosen.pattern, chosen.trail, chosen.flag))
		row.locked_picked.connect(func(i: int) -> void:
			var rule_of: Dictionary = MinigolfCosmetics.rules_of(kind)[i]
			var done := MinigolfCosmetics.progress(rule_of, stats)
			rule.text = "%s: %s (%d/%d)" % [names[kind][i], rule_text(rule_of), done[0], done[1]])
		rows[kind] = row
		column.add_child(row)
	column.add_child(_gap(2))
	column.add_child(rule)
	column.add_child(_centre_row(_button(texts.back, func() -> void: show_settings(), colours.accent)))
	_set_screen("locker", _centre(panel))
	show_screen("locker")


## Everything one result earned (`found`: [[kind, index]]), one card after another, then screen `back`.
func show_unlocks(found: Array, colour: int, back: String) -> void:
	_unlock_queue = found.duplicate()
	_unlock_colour = colour
	_unlock_back = back
	next_unlock()


## The next card of `show_unlocks`, or screen `back` once there is none.
func next_unlock() -> void:
	if _unlock_queue.is_empty():
		show_screen(_unlock_back)
		return
	var item: Array = _unlock_queue.pop_front()
	show_unlocked(item[0], item[1], _unlock_colour, _unlock_back)


## Something just earned: the item drawn big, its name, "Wear it" (`unlock_worn`) and "Later",
## which goes on to the next card, or back to screen `back` after the last.
func show_unlocked(kind: String, index: int, colour: int, back: String) -> void:
	_unlock_back = back
	var panel := _panel()
	var column := _column(12)
	column.custom_minimum_size.x = 460
	panel.add_child(column)
	column.add_child(_label(texts.new_item, 52, colours.accent))
	var size := 180.0
	var item := Control.new()
	item.custom_minimum_size = Vector2(size, size)
	item.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var ink: Color = colours.ink
	item.draw.connect(func() -> void:
		if kind == "pattern":
			draw_ball(item, Vector2(size, size) / 2.0, size * 0.38, MinigolfCosmetics.ball_id(colour, index), ink)
		elif kind == "trail":
			draw_trail(item, size, index, MinigolfPalette.ball(colour), ink)
		else:
			draw_flag(item, size, index, ink))
	column.add_child(item)
	var names := {"pattern": texts.patterns, "trail": texts.trails, "flag": texts.flags}
	column.add_child(_label("%s: %s" % [texts[kind], names[kind][index]], 32, colours.ink))
	column.add_child(_centre_row(_button(texts.wear_it, func() -> void: unlock_worn.emit(kind, index), colours.accent, 32)))
	column.add_child(_centre_row(_button(texts.later, next_unlock, colours.ink.lightened(0.25))))
	_set_screen("unlocked", _centre(panel))
	show_screen("unlocked")
	LilloFx.confetti(root, [colours.gold, colours.accent, colours.button, Color.WHITE])


## How to earn something, in words (a MinigolfCosmetics rule).
func rule_text(rule: Dictionary) -> String:
	for key in rule:
		if key == "cup":
			return texts.rules.cup % MinigolfCourses.course_name(int(rule.cup), texts.language)
		if key == "gold_course":
			return texts.rules.gold_course
		return texts.rules[key] % int(rule[key])
	return ""


## A ball of `ball_id` (colour and pattern) drawn flat, as in the locker and on the table.
static func draw_ball(canvas: Control, centre: Vector2, radius: float, ball_id: int, ink: Color) -> void:
	var base := MinigolfPalette.ball_colour(ball_id)
	var trim := MinigolfPalette.ball_trim(ball_id)
	canvas.draw_circle(centre, radius + 3.0, ink)
	canvas.draw_circle(centre, radius, base)
	match MinigolfCosmetics.pattern_of(ball_id):
		1:
			# The circle's points within 29 % of the radius of the middle: an arc on each side.
			var reach := asin(0.29)
			var band := PackedVector2Array()
			for side in [0.0, PI]:
				for k in 13:
					var a: float = side + lerpf(-reach, reach, k / 12.0)
					band.append(centre + Vector2(cos(a), sin(a)) * radius)
			canvas.draw_colored_polygon(band, trim)
		2:
			for spot in [Vector2(0, 0), Vector2(-0.55, -0.45), Vector2(0.55, -0.45), Vector2(-0.55, 0.5), Vector2(0.55, 0.5)]:
				canvas.draw_circle(centre + spot * radius, radius * 0.22, trim)
		3:
			var half := PackedVector2Array()
			for k in 17:
				var a := lerpf(-PI / 2.0, PI / 2.0, k / 16.0)
				half.append(centre + Vector2(cos(a), sin(a)) * radius)
			canvas.draw_colored_polygon(half, trim)
	canvas.draw_circle(centre + Vector2(-0.35, -0.4) * radius, radius * 0.16, Color(1, 1, 1, 0.55))


## Trail `trail` of a ball of `colour` drawn as a short curved ribbon with the ball at its head.
static func draw_trail(canvas: Control, size: float, trail: int, colour: Color, ink: Color) -> void:
	var colour_at := MinigolfPalette.trail_colours(trail, colour, func() -> float: return 0.3)
	var head := Vector2(size * 0.78, size * 0.5)
	match trail:
		1:
			# Sparkle: separate glints, each a small star.
			for k in 5:
				var f := (k + 1) / 6.0
				var at := head + Vector2(-size * 0.66 * f, size * 0.14 * sin(f * PI * 2.0))
				var r := size * 0.08 * (1.0 - f * 0.5)
				var c: Color = colour_at.call(f)
				canvas.draw_line(at - Vector2(r, 0), at + Vector2(r, 0), c, maxf(2.0, size * 0.035))
				canvas.draw_line(at - Vector2(0, r), at + Vector2(0, r), c, maxf(2.0, size * 0.035))
		3:
			# Comet: one wide flame, cream at the ball and red at its tip.
			var flame := PackedVector2Array([head + Vector2(0, -size * 0.17), head + Vector2(-size * 0.7, -size * 0.02),
				head + Vector2(-size * 0.7, size * 0.02), head + Vector2(0, size * 0.17)])
			canvas.draw_polygon(flame, PackedColorArray([colour_at.call(0.0), Color(colour_at.call(1.0), 0.3),
				Color(colour_at.call(1.0), 0.3), colour_at.call(0.0)]))
		_:
			# Classic and rainbow: a ribbon of dots that thins out, in the trail's colours.
			for k in 10:
				var f := k / 10.0
				var at := head + Vector2(-size * 0.6 * f, size * 0.12 * sin(f * PI * 1.6))
				var c: Color = colour_at.call(f)
				c.a = 1.0 - f * 0.8
				canvas.draw_circle(at, size * 0.13 * (1.0 - f * 0.7), c)
	canvas.draw_circle(head, size * 0.15, ink)
	canvas.draw_circle(head, size * 0.12, colour)


## Flag `flag` on its pole.
static func draw_flag(canvas: Control, size: float, flag: int, ink: Color) -> void:
	var cloth: Array = MinigolfPalette.flag(flag)
	var foot := Vector2(size * 0.32, size * 0.88)
	var top := Vector2(size * 0.32, size * 0.14)
	canvas.draw_line(foot, top, ink, maxf(3.0, size * 0.06))
	var tip := Vector2(size * 0.86, size * 0.3)
	var low := Vector2(size * 0.34, size * 0.5)
	var shape := PackedVector2Array([top + Vector2(size * 0.02, 0), tip, low])
	canvas.draw_colored_polygon(shape, cloth[0])
	var band := PackedVector2Array([top + Vector2(size * 0.02, 0), top + Vector2(size * 0.14, size * 0.04),
		low + Vector2(size * 0.12, -size * 0.04), low])
	canvas.draw_colored_polygon(band, cloth[1])
	canvas.draw_polyline(PackedVector2Array([top + Vector2(size * 0.02, 0), tip, low, top + Vector2(size * 0.02, 0)]), ink,
		maxf(2.0, size * 0.03), true)


# --- Local play ------------------------------------------------------------------------------

func show_party_setup(names: Array, counting_strokes := false) -> void:
	# In a dictionary: lambdas capture locals by value, and the switch and the start buttons share it.
	var choice := {"strokes_only": counting_strokes}
	var panel := _panel()
	var column := _column(10)
	panel.add_child(column)
	column.add_child(_label(texts.party, 46, colours.accent))
	column.add_child(_label(texts.party_hint, 24, colours.ink, true))
	var fields := []
	for i in MinigolfParty.MAX_PLAYERS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.add_child(MinigolfAvatar.new(i * 3 % MinigolfAvatar.KINDS.size(), 56.0))
		var field := LineEdit.new()
		field.text = names[i] if i < names.size() else ""
		field.placeholder_text = texts.player % (i + 1)
		field.max_length = MinigolfShareCode.NAME_CHARS
		field.add_theme_font_size_override("font_size", 28)
		field.add_theme_font_override("font", READING)
		field.custom_minimum_size = Vector2(360, 58)
		row.add_child(field)
		fields.append(field)
		column.add_child(_centre_row(row))
	var clock_toggle := _button(texts.party_clock_off if choice.strokes_only else texts.party_clock_on, func() -> void: pass)
	clock_toggle.name = "ClockSwitch"
	clock_toggle.pressed.connect(func() -> void:
		choice.strokes_only = not choice.strokes_only
		clock_toggle.text = texts.party_clock_off if choice.strokes_only else texts.party_clock_on)
	column.add_child(_centre_row(clock_toggle))
	var start := func(use_today: bool) -> void:
		var chosen := []
		for i in fields.size():
			var text: String = fields[i].text.strip_edges()
			if text != "" or i < MinigolfParty.MIN_PLAYERS:
				chosen.append(MinigolfShareCode.clean_name(text if text != "" else texts.player % (i + 1)))
		party_started.emit(chosen, use_today, choice.strokes_only)
	column.add_child(_centre_row(_button(texts.round_today, start.bind(true), colours.accent)))
	if today_twist != MinigolfTwist.NONE:
		column.add_child(_label(texts.party_plain % twist_name(today_twist).to_lower(), CARD_SMALLEST, colours.ink, true))
	column.add_child(_centre_row(_button(texts.course_round % MinigolfCourses.course_name(0, texts.language), start.bind(false))))
	column.add_child(_centre_row(_button(texts.back, func() -> void: menu_picked.emit(), colours.ink.lightened(0.25))))
	_set_screen("party", _centre(panel))
	show_screen("party")


## Asks before a game that is not kept is thrown away: `what` is "party" (local play's scorecard),
## "round" (today's) or "ace" (Hole in one's run). It answers with the scene tree paused.
func show_leave(what: String) -> void:
	var panel := _panel()
	var column := _column(14)
	panel.add_child(column)
	column.add_child(_label(texts["leave_" + what], 46, colours.accent))
	column.add_child(_label(texts["leave_%s_note" % what], 26, colours.ink, true))
	column.add_child(_centre_row(_button(texts.keep_playing, func() -> void: stayed.emit(), colours.accent, 32)))
	column.add_child(_centre_row(_button(texts.leave, func() -> void: left.emit(), colours.ink.lightened(0.25))))
	var screen := _centre(panel)
	screen.process_mode = Node.PROCESS_MODE_ALWAYS
	_set_screen("leave", screen)
	show_screen("leave")


## Between turns: the scorecard so far and whose turn it is.
func show_party_turn(party: MinigolfParty) -> void:
	var panel := _panel()
	var column := _column(10)
	panel.add_child(column)
	if party.finished():
		var names: Array = party.winners().map(func(p: int) -> String: return party.players[p])
		if names.size() == 1:
			column.add_child(_label(texts.winner % names[0], 50, colours.accent))
		else:
			var listed: String = ", ".join(names.slice(0, -1)) + texts.and_last + names[-1]
			column.add_child(_label(texts.tie % listed, 44, colours.accent))
	else:
		column.add_child(_label(texts.pass_to % party.players[party.current_player()], 36, colours.accent))
	var grid := GridContainer.new()
	grid.columns = party.holes.size() + 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_child(_label("", 24, colours.ink))
	for i in party.holes.size():
		grid.add_child(_cell(str(i + 1), true))
	grid.add_child(_cell("Σ", true))
	for p in party.standings():
		grid.add_child(_cell(party.players[p], false, true))
		for h in party.holes.size():
			var r: Array = party.results[p]
			var text := "·"
			if h < r.size():
				text = str(r[h].strokes) if party.strokes_only else MinigolfScore.seconds(r[h].ticks, texts.language)
			grid.add_child(_cell(text))
		grid.add_child(_cell(str(party.total(p)) if party.strokes_only else MinigolfScore.seconds(party.total(p), texts.language), true))
	column.add_child(_centre_row(grid))
	if party.finished():
		column.add_child(_centre_row(_button(texts.menu, func() -> void: menu_picked.emit(), colours.accent)))
	else:
		column.add_child(_centre_row(_button(texts.start, func() -> void: turn_started.emit(), colours.accent)))
	_set_screen("party_turn", _centre(panel))
	show_screen("party_turn")


func _cell(text: String, strong := false, left := false) -> Label:
	var label := _label(text, 30 if strong else 26, colours.accent if strong else colours.ink, true)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	if left:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return label


# --- Settings, help, about ------------------------------------------------------------------

## The switches as they are now, each a button that flips it.
func show_settings() -> void:
	var s: Dictionary = settings_of.call()
	var panel := _panel()
	var column := _column(10)
	panel.add_child(column)
	column.add_child(_label(texts.settings, 46, colours.accent))
	for key in ["sound", "music", "vibration", "calm", "aim"]:
		var on: bool = s.get(key, true)
		column.add_child(_centre_row(_button(texts["%s_%s" % [key, "on" if on else "off"]], func() -> void:
			setting_toggled.emit(key)
			show_settings(), Color(0, 0, 0, 0), 28)))
	var look: String = s.get("look", "day")
	column.add_child(_centre_row(_button(texts["look_" + look], func() -> void:
		setting_toggled.emit("look")
		show_settings(), Color(0, 0, 0, 0), 28)))
	column.add_child(_centre_row(_button(texts.profile, func() -> void: setting_toggled.emit("profile"), Color(0, 0, 0, 0), 28)))
	var locker := _button(texts.locker, func() -> void: setting_toggled.emit("locker"), Color(0, 0, 0, 0), 28)
	if locker_news:
		locker.add_child(_news_dot())
	column.add_child(_centre_row(locker))
	column.add_child(_centre_row(_button(texts.about, func() -> void: show_about(), colours.ink.lightened(0.25), 28)))
	column.add_child(_centre_row(_button(texts.close, func() -> void: menu_picked.emit(), colours.accent, 28)))
	_set_screen("settings", _centre(panel))
	show_screen("settings")


func show_help() -> void:
	var help := LilloInfoCard.new(texts.help, texts.help_sections, texts.close, colours.ink, colours.gold, READING)
	# Opaque: the hole's light sand behind a see-through card muddied the white text.
	var solid := (help.card.get_theme_stylebox("panel") as StyleBox).duplicate()
	if solid is StyleBoxFlat:
		(solid as StyleBoxFlat).bg_color = Color(colours.ink, 0.97)
	help.card.add_theme_stylebox_override("panel", solid)
	help.closed.connect(func() -> void: menu_picked.emit())
	_set_screen("help", help)
	show_screen("help")


func show_about() -> void:
	var credits := [
		{"what": texts.credits_game, "who": "", "licence": ""},
		{"what": texts.credits_fonts, "who": "", "licence": ""},
		{"what": texts.credits_sound, "who": "", "licence": ""},
	]
	var about := LilloAbout.new(texts.title, texts.version % ProjectSettings.get_setting("application/config/version"),
		credits, texts.about_note, texts.close, colours.ink, colours.gold, READING, "", [texts.privacy, PRIVACY])
	about.closed.connect(func() -> void: show_settings())
	_set_screen("about", about)
	show_screen("about")
