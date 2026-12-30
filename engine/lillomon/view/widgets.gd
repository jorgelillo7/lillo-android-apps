## Small pieces the screens share: plain text, paper panels, bars.
class_name LillomonWidgets
extends RefCounted


## Text without an outline, in `colour`.
static func text(words: String, size: int, colour := LillomonPalette.INK, title := false) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", roundi(size * LillomonFonts.SCALE))
	label.add_theme_color_override("font_color", colour)
	label.add_theme_constant_override("outline_size", 0)
	label.add_theme_font_override("font", LillomonFonts.title() if title else LillomonFonts.body())
	return label


## The corner every box and button in the game takes.
const CORNER := 4


## The core's button with its words at the size the narrow face needs.
static func button(words: String, action: Callable, font_size := 30, height := 72.0) -> Button:
	return LilloTheme.button(words, action, roundi(font_size * LillomonFonts.BUTTON_SCALE), height)


## The boxes of a button of `colour` by state; `lip` and `pressed_lip` say how much darker its edge is.
static func coloured(colour: Color, lip := 0.35, pressed_lip := 0.45) -> Dictionary:
	return {
		"normal": LilloTheme.box(colour, colour.darkened(lip), false, CORNER),
		"hover": LilloTheme.box(colour, colour.darkened(lip), false, CORNER),
		"pressed": LilloTheme.box(colour.darkened(0.15), colour.darkened(pressed_lip), true, CORNER),
	}


## Takes the roundness and the soft shadow off a theme's buttons, so they sit with the pixel frames.
static func square_buttons(theme: Theme) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := theme.get_stylebox(state, "Button") as StyleBoxFlat
		style.set_corner_radius_all(CORNER)
		style.shadow_size = 0
	var off := theme.get_stylebox("disabled", "Button") as StyleBoxFlat
	off.bg_color = LillomonPalette.MUTED
	off.border_color = LillomonPalette.MUTED.darkened(0.3)
	theme.set_color("font_disabled_color", "Button", LillomonPalette.PAPER)
	theme.set_constant("outline_size", "Button", 8)


static func paper(margin := 16, radius := 2) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = LillomonPalette.PAPER
	style.border_color = LillomonPalette.INK
	style.set_border_width_all(4)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(margin)
	return style


static func panel(margin := 16) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", paper(margin))
	return p


## The sheet a menu is written on: paper with a thick dark edge, square corners and a hard shadow.
static func page(margin: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = LillomonPalette.PAPER
	style.border_color = LillomonPalette.INK
	style.set_border_width_all(4)
	style.set_corner_radius_all(0)
	style.shadow_color = Color(LillomonPalette.INK, 0.55)
	style.shadow_size = 1
	style.shadow_offset = Vector2(8, 8)
	style.set_content_margin_all(margin)
	return style


## What lies under a menu's sheet: a cloth of big square pixels in two near tones.
class Cloth extends Control:
	const SQUARE := 24.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		resized.connect(queue_redraw)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), LillomonPalette.CLOTH)
		for row in ceili(size.y / SQUARE):
			for col in ceili(size.x / SQUARE):
				if (row + col) % 2 == 0:
					draw_rect(Rect2(col * SQUARE, row * SQUARE, SQUARE, SQUARE), LillomonPalette.CLOTH_LIGHT)


static func cloth() -> Control:
	return Cloth.new()


## A ribbon tied to a lance: two bands of cloth side by side under a pin, cut in a swallowtail at the foot, outlined.
class Ribbon extends Control:
	const OUTLINE := Color("4a2f1a")
	const PIN := Color("e2b23a")
	var inks: Array = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		var line := maxf(1.0, roundf(size.y / 22.0))
		var knot := size.x * 0.24
		var top := knot * 0.9
		var left := line * 0.5
		var right := size.x - line * 0.5
		var mid := size.x * 0.5
		var foot := size.y - line * 0.5
		var cut := foot - size.x * 0.34
		var first := Color(str(inks[0])) if inks.size() > 0 else OUTLINE
		var second := Color(str(inks[1])) if inks.size() > 1 else first
		draw_colored_polygon(PackedVector2Array([Vector2(left, top), Vector2(mid, top), Vector2(mid, cut), Vector2(left, foot)]), first)
		draw_colored_polygon(PackedVector2Array([Vector2(mid, top), Vector2(right, top), Vector2(right, foot), Vector2(mid, cut)]), second)
		draw_polyline(PackedVector2Array([Vector2(left, top), Vector2(right, top), Vector2(right, foot), Vector2(mid, cut), Vector2(left, foot), Vector2(left, top)]), OUTLINE, line)
		draw_circle(Vector2(mid, knot), knot, OUTLINE)
		draw_circle(Vector2(mid, knot), maxf(1.0, knot - line), PIN)


## A pennant on its pole, drawn in `ink` with a trim and a star.
class Pennant:
	extends Control
	const OUTLINE := Color("2b2d42")
	const POLE := Color("8a5a36")
	const TRIM := Color("f7f3e8")
	var ink := Color("d4493a")

	func _draw() -> void:
		var line := maxf(1.5, size.y / 22.0)
		var pole := size.x * 0.09
		draw_rect(Rect2(0.0, 0.0, pole, size.y), POLE)
		draw_rect(Rect2(0.0, 0.0, pole, size.y), OUTLINE, false, line)
		var cloth := PackedVector2Array([Vector2(pole, size.y * 0.06), Vector2(size.x, size.y * 0.36), Vector2(pole, size.y * 0.66)])
		draw_colored_polygon(cloth, ink)
		draw_colored_polygon(PackedVector2Array([cloth[0], Vector2(pole + size.x * 0.12, size.y * 0.1), Vector2(pole + size.x * 0.12, size.y * 0.62), cloth[2]]), TRIM)
		draw_polyline(cloth + PackedVector2Array([cloth[0]]), OUTLINE, line)
		var star := PackedVector2Array()
		for i in 10:
			star.append(Vector2(pole + size.x * 0.34, size.y * 0.37) + Vector2.UP.rotated(TAU * i / 10.0) * size.y * (0.13 if i % 2 == 0 else 0.055))
		draw_colored_polygon(star, TRIM)


## A pennant `tall` high, the golden one or the plain one.
static func pennant(tall: float, golden := false) -> Control:
	var one := Pennant.new()
	if golden:
		one.ink = Color("e0a92e")
	one.custom_minimum_size = Vector2(roundf(tall * 1.1), tall)
	one.size = one.custom_minimum_size
	one.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	one.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return one


## A ribbon of those two `inks`, `tall` high.
static func ribbon(inks: Array, tall: float) -> Control:
	var one := Ribbon.new()
	one.inks = inks
	one.custom_minimum_size = Vector2(roundf(tall * 0.6), tall)
	one.size = one.custom_minimum_size
	one.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return one


static func bar(colour: Color, height := 14.0) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(0, height)
	var back := StyleBoxFlat.new()
	back.bg_color = LillomonPalette.MUTED
	back.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = colour
	fill.set_corner_radius_all(6)
	b.add_theme_stylebox_override("background", back)
	b.add_theme_stylebox_override("fill", fill)
	return b


## Gives a wrapping `label` of 22-pixel text the height its words need at `width` pixels, which a
## label inside nested boxes does not always work out for itself.
static func fit(label: Label, width: float) -> void:
	var font := label.get_theme_font("font")
	var measured := font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, width, label.get_theme_font_size("font_size"))
	label.custom_minimum_size.y = ceilf(measured.y) + 4.0
	# The measure can come out a line short of what the label then wraps to: it grows to its real
	# lines, but not while it is still being laid out and is a sliver that wraps at every letter.
	label.resized.connect(func() -> void:
		if label.size.x < width * 0.5:
			return
		var needed := label.get_line_count() * label.get_line_height() + 4.0
		if needed > label.custom_minimum_size.y + 1.0:
			label.custom_minimum_size.y = needed)


## The size of `label`'s words as it draws them, wrapped to `wide` (-1 for no wrapping).
static func written(label: Label, wide := -1.0) -> Vector2:
	var face := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	var said := face.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, wide, font_size)
	# A label's own lines stand further apart than the face's.
	var one := face.get_multiline_string_size("A", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).y
	var lines := maxi(1, roundi(said.y / one))
	return Vector2(said.x, lines * label.get_line_height() + (lines - 1) * label.get_theme_constant("line_spacing"))


## Puts a translucent dark pill behind what `label` says, so it reads over whatever is under it;
## the pill follows the words of a label centred across and written from its top.
static func backed(label: Label) -> void:
	var pill := Panel.new()
	pill.name = "Pill"
	pill.show_behind_parent = true
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(LillomonPalette.INK, 0.6)
	style.set_corner_radius_all(18)
	pill.add_theme_stylebox_override("panel", style)
	label.add_child(pill)
	var seat := func() -> void:
		var said := written(label, label.size.x if label.size.x > 0.0 else -1.0)
		pill.visible = label.text != ""
		pill.size = said + Vector2(40, 10)
		pill.position = Vector2((label.size.x - said.x) / 2.0 - 20.0, -5.0)
	label.resized.connect(seat)
	label.draw.connect(seat)


static var _grounded := {}


## A creature's sprite, pixels kept square.
static func creature(species: String, side: float, flipped := false) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = load("res://assets/creatures/%s.png" % species)
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(side, side)
	rect.flip_h = flipped
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## The picture at `path` standing on the foot of its frame: one drawn with clear rows under its
## feet is moved down by them, so every creature of a fight stands on its shadow.
static func grounded(path: String) -> Texture2D:
	if not _grounded.has(path):
		var picture: Texture2D = load(path)
		var under := picture.get_height() - picture.get_image().get_used_rect().end.y
		if under <= 0:
			_grounded[path] = picture
		else:
			var moved := AtlasTexture.new()
			moved.atlas = picture
			moved.region = Rect2(0, 0, picture.get_width(), picture.get_height() - under)
			moved.margin = Rect2(0, under, 0, under)
			_grounded[path] = moved
	return _grounded[path]


static func element_chip(element: String, texts: LillomonTexts) -> Label:
	return chip(texts.t("element_" + element), LillomonPalette.ELEMENT[element])


## The whole chart: each element with the ones it hits hard and the ones that hit it hard, `columns`
## abreast, then what each temperament does to the next and what a reaction is.
static func element_chart(columns: int, texts: LillomonTexts) -> VBoxContainer:
	var chart := VBoxContainer.new()
	chart.name = "ElementChart"
	chart.add_theme_constant_override("separation", 10)
	var key := HFlowContainer.new()
	key.alignment = FlowContainer.ALIGNMENT_CENTER
	key.add_theme_constant_override("h_separation", 22)
	for up: bool in [true, false]:
		var meaning := HBoxContainer.new()
		meaning.add_theme_constant_override("separation", 6)
		meaning.add_child(_chart_mark(up))
		meaning.add_child(text(texts.t("beats" if up else "loses_to"), 22, LillomonPalette.MUTED))
		key.add_child(meaning)
	chart.add_child(key)
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 26)
	grid.add_theme_constant_override("v_separation", 8)
	chart.add_child(grid)
	for element: String in LillomonElements.BEATS:
		var row := HBoxContainer.new()
		row.name = element
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 6)
		grid.add_child(row)
		var own := element_chip(element, texts)
		own.custom_minimum_size.x = 118
		own.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(own)
		for side: Array in [[true, LillomonElements.beats([element])], [false, LillomonElements.loses_to([element])]]:
			var half := HBoxContainer.new()
			half.name = "Beats" if side[0] else "LosesTo"
			half.custom_minimum_size.x = 196
			half.add_theme_constant_override("separation", 5)
			half.add_child(_chart_mark(side[0]))
			for other: String in side[1]:
				half.add_child(element_chip(other, texts))
			row.add_child(half)
	var tempers := HFlowContainer.new()
	tempers.name = "Tempers"
	tempers.alignment = FlowContainer.ALIGNMENT_CENTER
	tempers.add_theme_constant_override("h_separation", 5)
	var temperament := "madrugador"
	for i in LillomonElements.TEMPERAMENTS.size() + 1:
		if i > 0:
			tempers.add_child(_chart_mark(true))
		# The ring closes on the picture alone of the first, so it stays on one line upright.
		tempers.add_child(temper_chip(temperament, texts, i == LillomonElements.TEMPERAMENTS.size()))
		temperament = LillomonElements.TEMPERAMENTS[temperament]
	chart.add_child(tempers)
	var reaction := HBoxContainer.new()
	reaction.name = "Reaction"
	reaction.add_theme_constant_override("separation", 8)
	var spark := LillomonEffects.spark_mark(24.0, LillomonPalette.XP)
	spark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	reaction.add_child(spark)
	var rule := text(texts.t("state_of"), 20, LillomonPalette.MUTED)
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reaction.add_child(rule)
	chart.add_child(reaction)
	return chart


static func _chart_mark(up: bool) -> Control:
	var mark := arrow(up, LillomonPalette.HP if up else LillomonPalette.HP_LOW, 20)
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return mark


## A small rounded label in `colour`.
static func chip(words: String, colour: Color) -> Label:
	var label := text(words, 20, Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = colour
	style.set_corner_radius_all(10)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	label.add_theme_stylebox_override("normal", style)
	return label


## One square of the box or the party: the creature in it with its level, or an empty hollow.
## `picked` marks the one the player is holding.
static func slot(m: LillomonMonster, side: float, picked: bool, texts: LillomonTexts) -> Button:
	var cell := Button.new()
	cell.custom_minimum_size = Vector2(side, side)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style := paper(2, 10)
		style.border_width_bottom = style.border_width_top
		if m == null:
			style.bg_color = Color(LillomonPalette.INK, 0.06)
			style.border_color = Color(LillomonPalette.INK, 0.2)
		elif picked:
			style.border_color = LillomonPalette.ACCENT
			style.bg_color = Color.WHITE
		else:
			style.border_color = LillomonPalette.ELEMENT[m.element()]
		cell.add_theme_stylebox_override(state, style)
	if m == null:
		return cell
	var picture := creature(m.species, side - 18.0)
	picture.position = Vector2(9, 2)
	picture.modulate.a = 0.4 if m.fainted() else 1.0
	cell.add_child(picture)
	var level := text(texts.t("level") % m.level, 16, LillomonPalette.PAPER, true)
	var tag := PanelContainer.new()
	var tag_box := StyleBoxFlat.new()
	tag_box.bg_color = LillomonPalette.INK
	tag_box.set_corner_radius_all(2)
	tag_box.content_margin_left = 5
	tag_box.content_margin_right = 5
	tag.add_theme_stylebox_override("panel", tag_box)
	tag.position = Vector2(4, side - 26.0)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(level)
	cell.add_child(tag)
	return cell


const BREATH := [
	"..####...",
	".#....#..",
	"......#..",
	"######...",
	".........",
	"########.",
	".......#.",
	".....##..",
]


const HEART := [
	".##...##.",
	"####.####",
	"#########",
	"#########",
	".#######.",
	"..#####..",
	"...###...",
	"....#....",
]


## The mark of breath, a gust in pixels, each `pixel` wide: beside the breath bar and on every cost.
static func breath_mark(colour: Color, pixel: int) -> TextureRect:
	return _mark(BREATH, colour, pixel)


## The mark of health, a heart in pixels: beside every health bar.
static func health_mark(colour: Color, pixel: int) -> TextureRect:
	return _mark(HEART, colour, pixel)


static func _mark(rows: Array, colour: Color, pixel: int) -> TextureRect:
	var image := Image.create_empty(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "#":
				image.set_pixel(x, y, colour)
	var rect := TextureRect.new()
	rect.texture = ImageTexture.create_from_image(image)
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.custom_minimum_size = Vector2(image.get_width(), image.get_height()) * pixel
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## What a technique costs, on its button: the mark of breath and the number.
static func breath_cost(cost: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 4)
	row.add_child(breath_mark(Color.WHITE, 3))
	row.add_child(text(str(cost), 26, Color.WHITE, true))
	return row


## A small triangle, pointing up or down, in `colour`: an edge or a handicap at a glance.
static func arrow(up: bool, colour: Color, side := 18.0) -> Control:
	var box := Control.new()
	box.custom_minimum_size = Vector2(side, side)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for layer in [[LillomonPalette.INK, 0.0], [colour, 3.0]]:
		var shape := Polygon2D.new()
		var inset: float = layer[1]
		var tip := inset * 1.6 if up else side - inset * 1.6
		var base := side - inset if up else inset
		shape.polygon = PackedVector2Array([Vector2(side / 2.0, tip), Vector2(side - inset, base), Vector2(inset, base)])
		shape.color = layer[0]
		box.add_child(shape)
	return box


## A temperament as its picture and name on a rounded label; `lit` when the fight is in its hour,
## with the breath it brings.
static func temper_chip(temperament: String, texts: LillomonTexts, short := false, lit := false) -> Control:
	var back := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = LillomonPalette.IN_HOUR if lit else LillomonPalette.MUTED
	style.set_corner_radius_all(10)
	style.content_margin_left = 6
	style.content_margin_right = 9
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	back.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	back.add_child(row)
	row.add_child(object(temperament, 20))
	if short:
		style.content_margin_right = 6
	else:
		row.add_child(text(texts.t("temper_" + temperament), 20, Color.WHITE))
	if lit:
		row.add_child(text("+%d" % LillomonBattle.HOUR_BREATH, 20, Color.WHITE))
	return back


## A picture from assets/objects at `side` pixels.
static func object(name: String, side: float) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = load("res://assets/objects/%s.png" % name)
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(side, side)
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## An item of the bag as a row to tap: its picture, name, how many and what it does.
static func item_row(item: String, count: int, texts: LillomonTexts, tail := "") -> Button:
	var row := Button.new()
	row.custom_minimum_size = Vector2(0, 116)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		row.add_theme_stylebox_override(state, paper(8))
	var inside := HBoxContainer.new()
	inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inside.offset_left = 12
	inside.offset_right = -14
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_theme_constant_override("separation", 12)
	row.add_child(inside)
	inside.add_child(object(item, 64))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", 0)
	inside.add_child(words)
	words.add_child(text(texts.t("item_" + item), 26, LillomonPalette.INK, true))
	var says := texts.t("item_about_" + item)
	var about := text(says % LillomonItems.HEALS[item] if LillomonItems.HEALS.has(item) else says, 22, LillomonPalette.MUTED)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fit(about, 400.0)
	words.add_child(about)
	if tail == "":
		inside.add_child(text("×%d" % count, 30, LillomonPalette.ACCENT, true))
	else:
		words.add_child(text(tail, 22, LillomonPalette.ACCENT, true))
	# The text is measured again once it has its real width, and may gain a line: the row follows it.
	var around := 56.0 if tail == "" else 84.0
	var grow := func() -> void: row.custom_minimum_size.y = maxf(row.custom_minimum_size.y, around + about.custom_minimum_size.y)
	grow.call()
	about.minimum_size_changed.connect(grow)
	return row


## What a technique does, in the one line its fight button has room for: a hit's element and its
## power at `at_rank`, then what else it brings unless `short`; what a technique that does not hit moves.
static func technique_brief(id: String, at_rank: int, texts: LillomonTexts, short := false) -> String:
	var family: Dictionary = LillomonTechniques.FAMILIES[id]
	var r := clampi(at_rank, 0, LillomonTechniques.RANK_LEVELS.size() - 1)
	if not LillomonTechniques.hits(id):
		if family.has("stat"):
			var key: String = ("brief_up" if family.on == "self" else "brief_down") + ("_2" if absi(family.by) > 1 else "")
			return texts.t(key) % texts.t("stat_low_" + family.stat)
		return texts.t("brief_cleanse") if family.has("cleanse") else texts.t("tech_none")
	var said := "%s · %s" % [texts.t("element_" + family.element), texts.t("tech_power") % LillomonTechniques.power(id, r)]
	if short:
		return said
	if family.has("state"):
		var sure := LillomonTechniques.chance(id, r) >= 100
		return "%s · %s" % [said, texts.t("brief_leaves" if sure else "brief_may") % texts.t("state_" + family.state)]
	if LillomonTechniques.first(id):
		return "%s · %s" % [said, texts.t("brief_first")]
	if family.has("times"):
		return "%s · %s" % [said, texts.t("brief_times") % LillomonTechniques.by_rank(id, "times", r)]
	return said


## What a technique does, in words, for `who`: its ranks unlocked, cost, accuracy and effect; `now`
## tells only what it does at the rank it is used at.
static func technique_about(id: String, who: LillomonMonster, texts: LillomonTexts, now := false) -> String:
	var family: Dictionary = LillomonTechniques.FAMILIES[id]
	var top := who.rank() if LillomonTechniques.hits(id) else 0
	var ranks: Array = [top] if now else range(top + 1)
	var lines: Array = []
	var costs := " / ".join(ranks.map(func(r: int) -> String: return str(LillomonTechniques.cost(id, r))))
	if LillomonTechniques.hits(id):
		var powers := " / ".join(ranks.map(func(r: int) -> String: return str(LillomonTechniques.power(id, r))))
		lines.append("%s · %s" % [texts.t("tech_power") % powers, texts.t("tech_cost") % costs])
		if LillomonTechniques.accuracy(id) < 100:
			lines.append(texts.t("tech_accuracy") % LillomonTechniques.accuracy(id))
		if who.elements().has(family.element) and not now:
			lines.append(texts.t("same_element") % who.name())
	else:
		lines.append("%s %s" % [texts.t("tech_none"), texts.t("tech_cost") % costs])
	var chances := " / ".join(ranks.map(func(r: int) -> String: return "%d %%" % LillomonTechniques.chance(id, r)))
	if family.has("state"):
		if ranks.all(func(r: int) -> bool: return LillomonTechniques.chance(id, r) >= 100):
			lines.append(texts.t("tech_state_sure") % [texts.t("state_" + family.state), texts.t("state_does_" + family.state)])
		else:
			lines.append(texts.t("tech_state") % [texts.t("state_" + family.state), chances, texts.t("state_does_" + family.state)])
	elif family.has("stat"):
		var stat := texts.t("stat_low_" + family.stat)
		var much := "_2" if absi(family.by) > 1 else ""
		if family.on == "self" and LillomonTechniques.hits(id) and ranks.any(func(r: int) -> bool: return LillomonTechniques.chance(id, r) < 100):
			lines.append(texts.t("tech_may_up_self") % [stat, chances])
		elif family.on == "self":
			lines.append(texts.t("tech_up_self" + much) % stat)
		elif LillomonTechniques.hits(id):
			lines.append(texts.t("tech_may_down_foe") % [stat, chances])
		else:
			lines.append(texts.t("tech_down_foe" + much) % stat)
		if not LillomonTechniques.hits(id):
			lines[-1] += " " + texts.t("tech_repeat") % ceili(float(LillomonMonster.STAGES) / absi(family.by))
	for job in ["first", "recoil", "sip", "pounce", "pierce", "cleanse"]:
		if family.has(job):
			lines.append(texts.t("tech_" + job))
	for job in ["times", "breath", "drain", "coins"]:
		if family.has(job):
			lines.append(texts.t("tech_" + job) % " / ".join(ranks.map(func(r: int) -> String:
				return str(LillomonTechniques.by_rank(id, job, r)))))
	if who.taught == id:
		lines.insert(1, texts.t("tech_taught") % texts.t("name_" + LillomonDojos.STYLES[LillomonDojos.style_of(id)].master))
	elif LillomonTechniques.is_signature(id):
		lines.insert(1, texts.t("tech_signature") % LillomonBestiary.SPECIES[family.of].name)
	elif ranks.size() > 1:
		lines.insert(1, texts.t("tech_ranks") % " · ".join(ranks.map(func(r: int) -> String: return LillomonTechniques.label(id, r, texts.language))))
	return "\n".join(lines)


## A technique on a card `width` pixels wide: its name, element and what it does.
static func technique_card(id: String, who: LillomonMonster, texts: LillomonTexts, width := 520.0) -> PanelContainer:
	var card := panel(10)
	var inside := VBoxContainer.new()
	inside.add_theme_constant_override("separation", 2)
	card.add_child(inside)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	inside.add_child(top)
	top.add_child(text(LillomonTechniques.label(id, who.rank(), texts.language), 24, LillomonPalette.INK, true))
	top.add_child(element_chip(LillomonTechniques.element(id), texts))
	if who.taught == id:
		top.add_child(chip(texts.t("dojo_chip"), LillomonPalette.GOLD_INK))
	var about := text(technique_about(id, who, texts), 22, LillomonPalette.MUTED)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fit(about, width - 28.0)
	inside.add_child(about)
	return card


## A creature of the party as a row to tap: picture, name, level, element and health. `first`
## marks the one that is out or leads, `picked` the one the player is holding.
static func member(m: LillomonMonster, texts: LillomonTexts, first: bool, picked := false) -> Button:
	var row := Button.new()
	row.custom_minimum_size = Vector2(0, 92)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style := paper(8)
		if first:
			style.border_color = LillomonPalette.ACCENT
		if picked:
			style.border_color = LillomonPalette.ACCENT
			style.bg_color = LillomonPalette.XP
			style.set_border_width_all(6)
		row.add_theme_stylebox_override(state, style)
	var inside := HBoxContainer.new()
	inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inside.offset_left = 10
	inside.offset_right = -10
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_theme_constant_override("separation", 10)
	row.add_child(inside)
	var picture := creature(m.species, 72)
	picture.modulate.a = 0.4 if m.fainted() else 1.0
	inside.add_child(picture)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_child(words)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 8)
	words.add_child(top)
	var name := text(m.name(), 26, LillomonPalette.INK, true)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name)
	for element: String in m.elements():
		top.add_child(element_chip(element, texts))
	top.add_child(text(texts.t("level") % m.level, 22, LillomonPalette.MUTED))
	var health := bar(LillomonPalette.HP if m.hp > m.max_hp() * 0.3 else LillomonPalette.HP_LOW, 10)
	health.max_value = m.max_hp()
	health.value = m.hp
	health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(health)
	words.add_child(text("%d/%d · %s" % [m.hp, m.max_hp(), texts.t("temper_" + m.temperament)], 22, LillomonPalette.MUTED))
	return row


## The dots of each small picture drawn by code: an element's, and those of a fight's small buttons.
const ICONS := {
	"neutral": [".#########.", ".#########.", ".##.....##.", ".##.....##.", ".##.....##.", ".##.....##.", "..##...##..", "..##...##..", "...##.##...", "....###....", ".....#....."],
	"fuego": [".....#.....", "....##.....", "....###....", "...####.#..", "..#####.##.", "..########.", ".#########.", ".####.####.", ".###...###.", "..##...##..", "...#####..."],
	"agua": [".....#.....", "....###....", "....###....", "...#####...", "..#######..", "..#######..", ".#########.", ".#########.", ".#########.", "..#######..", "...#####..."],
	"planta": ["........###", ".....######", "...########", "..########.", ".#########.", ".########..", ".#######...", "..#####....", ".#.........", "#..........", "..........."],
	"viento": ["...........", "......##...", ".......##..", "#########..", "...........", "###########", "...........", "######.....", ".....##....", "....##.....", "..........."],
	"roca": ["...........", "....####...", "...######..", "..########.", ".##########", ".##########", "###########", "###########", "###########", ".#########.", "..........."],
	"rayo": ["......###..", ".....###...", "....###....", "...###.....", "..#######..", ".....###...", "....###....", "...###.....", "..###......", "..##.......", "..#........"],
	"metal": ["...#####...", "..#######..", ".#########.", ".###...###.", ".##.....##.", ".##.....##.", ".##.....##.", ".###...###.", ".#########.", "..#######..", "...#####..."],
	"tierra": ["...........", "...........", ".....#.....", "....###....", "...#####...", "..#######.#", ".##########", "###########", "###########", "###########", "..........."],
	"luz": [".....#.....", ".#...#...#.", "..#.....#..", "....###....", "...#####...", "##.#####.##", "...#####...", "....###....", "..#.....#..", ".#...#...#.", ".....#....."],
	"oscuridad": ["....####...", "..####.....", ".####......", ".###.......", "####.......", "####.......", "####.......", ".###......#", ".####....##", "..########.", "....####..."],
	"team": ["...........", "...##.##...", "...##.##...", ".##.....##.", ".##.....##.", "....###....", "...#####...", "..#######..", "..#######..", "...##.##...", "..........."],
	"bag": ["...#####...", "..##...##..", ".#########.", ".#########.", ".##.....##.", ".#########.", ".###...###.", ".###...###.", ".#########.", ".#########.", "..#######.."],
	"run": ["...........", ".#....#....", ".##...##...", "..##...##..", "...##...##.", "....##...##", "...##...##.", "..##...##..", ".##...##...", ".#....#....", "..........."],
	"help": ["...........", "...#####...", "..##...##..", "..##...##..", "......##...", ".....##....", "....##.....", "....##.....", "...........", "....##.....", "....##....."],
}


## The small picture called `name` (an element, or "team", "bag", "run", "help"), `pixel` units a dot.
static func icon(name: String, colour: Color, pixel: int) -> TextureRect:
	var drawn := _mark(ICONS[name], colour, pixel)
	drawn.name = "Icon"
	return drawn


const SEAL := 15
const SEAL_ROOM := 19
const PAW := ["..#...#..", "..#...#..", "#.......#", "#..###..#", "..#####..", ".#######.", ".#######.", "..##.##.."]
const SEAL_CRACK := [7, 7, 6, 6, 7, 8, 8, 7, 6, 6, 7, 7, 8, 8, 7]
const SEAL_GREY := Color("9aa0b3")
const SEAL_HURT_PAW := Color("9a6a10")


## One of a team, as a seal of the pass with a paw: whole when `state` is "standing", bitten when
## "hurt", with a dot of `dot` when "ailing", grey and split in two when "fallen". `ring` circles
## the one that is out; transparent for the others.
static func team_token(state: String, ring := Color.TRANSPARENT, dot := LillomonPalette.HP, pixel := 2) -> TextureRect:
	var cells := {}
	for j in SEAL:
		for i in SEAL:
			if Vector2(i - 7, j - 7).length() <= 6.75:
				cells[Vector2i(i, j)] = "w"
	if state == "fallen":
		var halves := {}
		for at: Vector2i in cells:
			if at.x < SEAL_CRACK[at.y]:
				if at.y + 1 < SEAL:
					halves[at + Vector2i.DOWN] = "w"
			elif at.x > SEAL_CRACK[at.y] + 1:
				halves[at] = "w"
		cells = halves
	else:
		for j in PAW.size():
			for i in PAW[j].length():
				if PAW[j][i] == "#":
					cells[Vector2i(3 + i, 3 + j)] = "p"
	if state == "hurt":
		for at: Vector2i in cells.keys():
			if Vector2(at.x - 12.5, at.y - 12.5).length() <= 4.6:
				cells.erase(at)
	for at: Vector2i in cells.keys():
		if cells[at] == "w":
			if not cells.has(at + Vector2i.UP) and at.x < 9:
				cells[at] = "h"
			elif not cells.has(at + Vector2i.DOWN) and state != "fallen":
				cells[at] = "s"
	var wax := LillomonPalette.XP
	var paw := LillomonPalette.GOLD
	if state == "fallen":
		wax = SEAL_GREY
		paw = LillomonPalette.MUTED
	elif state == "hurt":
		wax = LillomonPalette.HP_LOW
		paw = SEAL_HURT_PAW
	var colours := {"w": wax, "p": paw, "h": wax.lightened(0.45), "s": wax.darkened(0.25)}
	var image := Image.create_empty(SEAL_ROOM, SEAL_ROOM, false, Image.FORMAT_RGBA8)
	var off := Vector2i(2, 2)
	if ring.a > 0.0:
		for j in SEAL_ROOM:
			for i in SEAL_ROOM:
				var far := Vector2(i - 9, j - 9).length()
				if far > 8.2 and far <= 9.4:
					image.set_pixel(i, j, ring)
	for at: Vector2i in cells:
		for dj in [-1, 0, 1]:
			for di in [-1, 0, 1]:
				var beside: Vector2i = at + Vector2i(di, dj)
				if not cells.has(beside):
					image.set_pixelv(beside + off, LillomonPalette.INK)
	for at: Vector2i in cells:
		image.set_pixelv(at + off, colours[cells[at]])
	if state == "ailing":
		for j in 5:
			for i in 5:
				var edge: bool = i == 0 or j == 0 or i == 4 or j == 4
				if edge and (i == 0 or i == 4) and (j == 0 or j == 4):
					continue
				image.set_pixel(13 + i, 1 + j, LillomonPalette.INK if edge else dot)
	var token := TextureRect.new()
	token.texture = ImageTexture.create_from_image(image)
	token.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	token.custom_minimum_size = Vector2(SEAL_ROOM, SEAL_ROOM) * pixel
	token.stretch_mode = TextureRect.STRETCH_SCALE
	token.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	token.mouse_filter = Control.MOUSE_FILTER_IGNORE
	token.set_meta(&"state", state)
	return token
