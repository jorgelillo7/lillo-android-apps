extends RefCounted
## A shop card in the trading-card style: a cream frame, a striped face in the type's colour (a
## foil sweep on stars), the footballer big, the name on a plate, the price on a coin in one top
## corner, the kind on a badge in the other, and a ribbon across the picture for news (a fusion,
## a counter). `info`: fill, title, subtitle, cost, badge, ribbons, foil, enabled, wide.

const Palette := preload("res://game/palette.gd")
const UI := preload("res://view/ui.gd")
const FACE := preload("res://view/card_face.gdshader")
const EDGE := 5.0
const LIP := 8.0
const CARDS := "res://assets/cards/"


static func build(info: Dictionary, picture: Control) -> Button:
	var wide: bool = info["wide"]
	var fill: Color = info["fill"]
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 168 if wide else 256)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for state in ["normal", "hover", "focus", "disabled"]:
		button.add_theme_stylebox_override(state, LilloTheme.box(Palette.CARD_EDGE, Palette.CARD_EDGE.darkened(0.35), false, 18))
	button.add_theme_stylebox_override("pressed", LilloTheme.box(Palette.CARD_EDGE, Palette.CARD_EDGE.darkened(0.35), true, 18))
	button.disabled = not info["enabled"]
	if not info["enabled"]:
		button.modulate = Color(0.55, 0.55, 0.6)
	var face := ColorRect.new()
	face.material = ShaderMaterial.new()
	face.material.shader = FACE
	face.material.set_shader_parameter("fill", fill)
	face.material.set_shader_parameter("foil", 1.0 if info.get("foil", false) else 0.0)
	_inset(face, EDGE, EDGE, -EDGE, -LIP)
	button.add_child(face)
	var plate_h := 50.0 if wide else 74.0
	picture.set_anchors_preset(Control.PRESET_FULL_RECT)
	_inset(picture, EDGE, EDGE + (2.0 if wide else 14.0), -EDGE, -LIP - plate_h)
	button.add_child(picture)
	var plate := PanelContainer.new()
	var plate_box := StyleBoxFlat.new()
	plate_box.bg_color = fill.darkened(0.45)
	plate_box.set_corner_radius_all(10)
	plate_box.content_margin_top = 2
	plate.add_theme_stylebox_override("panel", plate_box)
	plate.anchor_left = 0
	plate.anchor_right = 1
	plate.anchor_top = 1
	plate.anchor_bottom = 1
	plate.offset_left = EDGE + 3
	plate.offset_right = -EDGE - 3
	plate.offset_top = -LIP - plate_h
	plate.offset_bottom = -LIP - 3
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", -4)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(UI.label(info["title"], true, UI.TITLE_S if wide else UI.TITLE_M - 4, Color.WHITE, true, false))
	words.add_child(UI.label(info["subtitle"], false, UI.TEXT_S - 3, Color.WHITE, true, true))
	plate.add_child(words)
	button.add_child(plate)
	button.add_child(_coin("%d M" % info["cost"]))
	if info["badge"] != "":
		button.add_child(_badge(info["badge"], fill))
	var ribbons: Array = info["ribbons"]
	for k in ribbons.size():
		button.add_child(_ribbon(ribbons[k][0], ribbons[k][1], plate_h + 10.0 + k * 30.0))
	return button


## The card's illustration for a star's name or a basic type (assets/cards/), `count` side by side,
## smaller for a promesa; null when it has not been drawn.
static func drawn(who: String, count: int, prospect: bool) -> Control:
	var path := "%s%s.png" % [CARDS, _slug(who)]
	if not ResourceLoader.exists(path):
		return null
	var texture: Texture2D = load(path)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", -26 if count > 1 else 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in count:
		var figure := TextureRect.new()
		figure.texture = texture
		figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		figure.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if prospect:
			figure.size_flags_vertical = Control.SIZE_SHRINK_END
			figure.custom_minimum_size = Vector2(0, 110)
			figure.size_flags_stretch_ratio = 0.85
		row.add_child(figure)
	return row


## "La Araña" -> "la-arana"; a type (C.DEF…) -> its own name in lower case.
static func _slug(who: String) -> String:
	var plain := who.to_lower()
	for pair in [["á", "a"], ["é", "e"], ["í", "i"], ["ó", "o"], ["ú", "u"], ["ñ", "n"]]:
		plain = plain.replace(pair[0], pair[1])
	return plain.replace(" ", "-")


static func _inset(node: Control, left: float, top: float, right: float, bottom: float) -> void:
	node.set_anchors_preset(Control.PRESET_FULL_RECT)
	node.offset_left = left
	node.offset_top = top
	node.offset_right = right
	node.offset_bottom = bottom
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE


## The price, ink on a gold coin, over the top-left corner.
static func _coin(text: String) -> Control:
	var coin := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Palette.GOLD
	style.border_color = Palette.INK
	style.set_border_width_all(3)
	style.set_corner_radius_all(20)
	style.content_margin_left = 7
	style.content_margin_right = 7
	coin.add_theme_stylebox_override("panel", style)
	coin.position = Vector2(EDGE + 2, EDGE + 2)
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin.add_child(UI.label(text, true, UI.TITLE_S, Palette.INK, false, false))
	return coin


## The kind (×2, PROMESA, ★★★), white on the type's dark tone, over the top-right corner.
static func _badge(text: String, fill: Color) -> Control:
	var badge := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = fill.darkened(0.5)
	style.border_color = Palette.CARD_EDGE
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.content_margin_left = 6
	style.content_margin_right = 6
	badge.add_theme_stylebox_override("panel", style)
	badge.anchor_left = 1
	badge.anchor_right = 1
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.offset_right = -EDGE - 2
	# A long word (PROMESA) would run over the price: it sits a row lower.
	badge.offset_top = EDGE + (40.0 if text.length() > 3 else 2.0)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(UI.label(text, true, UI.TITLE_S + 4 if text.length() <= 2 else UI.TITLE_S - 4, Palette.GOLD, true, false))
	return badge


## A ribbon across the card `up` pixels above its bottom, `colour` with white words.
static func _ribbon(text: String, colour: Color, up: float) -> Control:
	var ribbon := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = colour
	style.border_color = Palette.INK
	style.border_width_top = 2
	style.border_width_bottom = 2
	ribbon.add_theme_stylebox_override("panel", style)
	ribbon.anchor_left = 0
	ribbon.anchor_right = 1
	ribbon.anchor_top = 1
	ribbon.anchor_bottom = 1
	ribbon.offset_left = 0
	ribbon.offset_right = 0
	ribbon.offset_top = -LIP - up - 26
	ribbon.offset_bottom = -LIP - up
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var words := UI.label(text, true, UI.TITLE_S - 4, Color.WHITE if colour != Palette.GOLD else Palette.INK, colour != Palette.GOLD, false)
	ribbon.add_child(words)
	return ribbon
