## Small pieces the screens share: plain text, paper panels, bars.
class_name LillomonWidgets
extends RefCounted


## Text without an outline, in `colour`.
static func text(words: String, size: int, colour := LillomonPalette.INK, title := false) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_constant_override("outline_size", 0)
	label.add_theme_font_override("font", LilloTheme.TITLE_FONT if title else LilloTheme.BODY_FONT)
	return label


static func paper(margin := 16, radius := 14) -> StyleBoxFlat:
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


static func element_chip(element: String, texts: LillomonTexts) -> Label:
	return chip(texts.t("element_" + element), LillomonPalette.ELEMENT[element])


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


## A creature of the party as a row to tap: picture, name, level, element and health. `first`
## marks the one that is out or leads.
static func member(m: LillomonMonster, texts: LillomonTexts, first: bool) -> Button:
	var row := Button.new()
	row.custom_minimum_size = Vector2(0, 92)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style := paper(8, 12)
		if first:
			style.border_color = LillomonPalette.ACCENT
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
	top.add_child(element_chip(m.element(), texts))
	top.add_child(text(texts.t("level") % m.level, 22, LillomonPalette.MUTED))
	var health := bar(LillomonPalette.HP if m.hp > m.max_hp() * 0.3 else LillomonPalette.HP_LOW, 10)
	health.max_value = m.max_hp()
	health.value = m.hp
	health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(health)
	words.add_child(text("%d/%d · %s" % [m.hp, m.max_hp(), texts.t("temper_" + m.temperament)], 18, LillomonPalette.MUTED))
	return row
