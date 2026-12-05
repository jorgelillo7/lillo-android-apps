## Two sides compared stat by stat: one row per stat with its icon, its name, the numbers and two
## glossy bars (the player's side over the rival's) on a common scale, ticked at every whole
## point. A row can carry a preview: what the player's value would become, drawn as a gain in
## `gain_colour` behind the player's bar and written "now → then".
class_name LilloStatChart
extends VBoxContainer

const TRACK := Color("0e0b1c")
const BAR_HEIGHT := 14.0

var scale_max := 6.0
var gain_colour := Color("5fd86b")
## Per row, the bars as drawn: {mine, gain, rival} fractions of the scale, for tests and callers.
var drawn: Array = []
## The face of the names and numbers; the theme's when null.
var title_font: Font


## `rows`: [{label, icon (Texture2D or null), mine, rival, preview (optional)}]. `sides`: two
## {name, colour, face (Texture2D or null)}, the player's first. `title_font` sets the stat names.
static func build(rows: Array, sides: Array, scale := 6.0, title_font: Font = null, gain := Color("5fd86b")) -> LilloStatChart:
	var chart := LilloStatChart.new()
	chart.scale_max = scale
	chart.gain_colour = gain
	chart.add_theme_constant_override("separation", 8)
	chart.title_font = title_font
	chart._legend(sides)
	for row in rows:
		chart._row(row, sides, title_font)
	return chart


func _legend(sides: Array) -> void:
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 12)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in sides:
		var pill := PanelContainer.new()
		pill.add_theme_stylebox_override("panel", LilloSkin.box("bar", side.colour))
		pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var inner := HBoxContainer.new()
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.add_theme_constant_override("separation", 6)
		pill.add_child(inner)
		if side.get("face") is Texture2D:
			inner.add_child(_picture(side.face, 30))
		var name := _number(side.name, Color.WHITE, 18)
		inner.add_child(name)
		line.add_child(pill)
	add_child(line)


func _row(row: Dictionary, sides: Array, title_font: Font) -> void:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if row.get("icon") is Texture2D:
		line.add_child(_picture(row.icon, 50))
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 3)
	line.add_child(column)
	var head := HBoxContainer.new()
	var name := Label.new()
	name.text = row.label
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.add_theme_font_size_override("font_size", 20)
	name.add_theme_constant_override("outline_size", 6)
	if title_font:
		name.add_theme_font_override("font", title_font)
	head.add_child(name)
	var mine: float = row.mine
	var rival: float = row.rival
	var then: float = row.get("preview", mine)
	var gains := then > mine + 0.05
	head.add_child(_number("%.1f" % mine, sides[0].colour))
	if gains:
		head.add_child(_number(" → %.1f" % then, gain_colour))
	head.add_child(_number("  vs  ", Color(1, 1, 1, 0.6), 15))
	head.add_child(_number("%.1f" % rival, sides[1].colour.lightened(0.25)))
	column.add_child(head)
	var fractions := {"mine": _fraction(mine), "gain": _fraction(then) if gains else 0.0, "rival": _fraction(rival)}
	column.add_child(_bar(fractions.mine, fractions.gain, sides[0].colour))
	column.add_child(_bar(fractions.rival, 0.0, sides[1].colour))
	drawn.append(fractions)
	add_child(line)


func _fraction(value: float) -> float:
	return clampf(value / scale_max, 0.0, 1.0)


func _number(text: String, colour: Color, size := 22) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_color_override("font_outline_color", Color("1b1630"))
	if title_font:
		label.add_theme_font_override("font", title_font)
	return label


## A track the full width with ticks at each whole point, the fill to `fill`, and behind it the
## gain up to `gain` (0 for none).
func _bar(fill: float, gain: float, colour: Color) -> Control:
	var track := Panel.new()
	track.custom_minimum_size = Vector2(0, BAR_HEIGHT)
	track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_theme_stylebox_override("panel", LilloSkin.box("bar", TRACK))
	for i in range(1, int(scale_max)):
		var tick := ColorRect.new()
		tick.color = Color(1, 1, 1, 0.18)
		tick.anchor_left = i / scale_max
		tick.anchor_right = i / scale_max
		tick.anchor_bottom = 1.0
		tick.offset_right = 2
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		track.add_child(tick)
	if gain > 0.0:
		track.add_child(_fill(gain, gain_colour, "Gain"))
	if fill > 0.0:
		track.add_child(_fill(fill, colour, "Fill"))
	return track


func _fill(fraction: float, colour: Color, name: String) -> Panel:
	var fill := Panel.new()
	fill.name = name
	fill.add_theme_stylebox_override("panel", LilloSkin.box("bar", colour))
	fill.anchor_right = fraction
	fill.anchor_bottom = 1.0
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return fill


static func _picture(texture: Texture2D, size: float) -> TextureRect:
	var pic := TextureRect.new()
	pic.texture = texture
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size = Vector2(size, size)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pic
