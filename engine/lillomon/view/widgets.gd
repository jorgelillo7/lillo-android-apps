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
	var chip := text(texts.t("element_" + element), 22, Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = LillomonPalette.ELEMENT[element]
	style.set_corner_radius_all(10)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	chip.add_theme_stylebox_override("normal", style)
	return chip
