extends RefCounted
## Small UI builders shared by the screens: outlined labels, buttons, cards, hearts, the triangle.

const C := preload("res://game/catalog.gd")
const Palette := preload("res://game/palette.gd")

const TITLE_FONT := preload("res://addons/lillo_core/fonts/LuckiestGuy-Regular.ttf")
const BODY_FONT := preload("res://addons/lillo_core/fonts/Fredoka.ttf")
## The panels behind every menu: a deep navy the glossy panel skin is tinted with.
const PANEL := Color("211c3a")
## Fredoka is a variable font that loads Light by default; buttons and numbers read better heavier.
static var BODY_BOLD: FontVariation = _bold()

## The type scale: four title sizes (Luckiest Guy) and two text sizes (Fredoka), nothing else.
## TEXT_S is the floor for reading text: smaller Fredoka turns to mush on a phone, where a unit
## of the 720 base is about 1.5 px.
const TITLE_XL := 64
const TITLE_L := 44
const TITLE_M := 28
const TITLE_S := 20
const TEXT := 24
const TEXT_S := 21
const BUTTON := 20
const CARD_OPACITY := 0.94
const BUTTON_MAIN := 30

const TYPE_NAME := {C.DEF: "DEFENSA", C.FWD: "DELANTERO", C.WNG: "EXTREMO", C.GK: "PORTERO"}
const TYPE_SHORT := {C.DEF: "DEF", C.FWD: "DEL", C.WNG: "EXT", C.GK: "POR"}
const TYPE_PLURAL := {C.DEF: "defensas", C.FWD: "delanteros", C.WNG: "extremos", C.GK: "porteros"}
const TYPE_ROLE := {C.DEF: "frena\na los DEL", C.FWD: "arrolla\na los EXT", C.WNG: "desborda\na los DEF", C.GK: "se levanta\nuna vez"}
## The same for a shop card: two short lines at most.
const CARD_ROLE := {C.DEF: "frena a DEL", C.FWD: "arrolla a EXT", C.WNG: "desborda a DEF", C.GK: "se levanta 1 vez"}
const ABILITY_NAME := {C.DEF: "aguanta 4 golpes", C.FWD: "arrolla a 3", C.WNG: "tira dos veces", C.GK: "se levanta 2 veces"}


static func label(text: String, title: bool, size: int, colour: Color, outline := true, wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	l.add_theme_font_override("font", TITLE_FONT if title else BODY_BOLD)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_color_override("font_outline_color", Palette.INK)
	# A thick outline makes titles pop over the pitch, but blurs small reading text: thin there.
	l.add_theme_constant_override("outline_size", (10 if title else 4) if outline else 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## A type's drawn badge (assets/art/badge-<type>.png: shield, flaming boot, winged boot, glove), or
## null when it has not been drawn.
static func badge(type: String) -> Texture2D:
	var path := "res://assets/art/badge-%s.png" % type.to_lower()
	return load(path) if ResourceLoader.exists(path) else null


## A type's badge as a small icon `size` tall, or null.
static func badge_icon(type: String, size: float) -> Control:
	return _icon(badge(type), size)


## A drawn piece of assets/art/ (coin, heart…) as an icon `size` tall, or null.
static func art_icon(name: String, size: float) -> Control:
	var path := "res://assets/art/%s.png" % name
	return _icon(load(path) if ResourceLoader.exists(path) else null, size)


static func _icon(texture: Texture2D, size: float) -> Control:
	if texture == null:
		return null
	var icon := TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(size, size)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


## A manager's drawn face (assets/avatars/<id>.png) in a round frame `size` across; null when it
## has not been drawn.
static func avatar(id: String, size: float) -> Control:
	var path := "res://assets/avatars/%s.png" % id
	if not ResourceLoader.exists(path):
		return null
	var frame := Panel.new()
	frame.custom_minimum_size = Vector2(size, size)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ring := StyleBoxFlat.new()
	ring.bg_color = Palette.CREAM
	ring.border_color = Palette.INK
	ring.set_border_width_all(3)
	ring.set_corner_radius_all(int(size / 2.0))
	frame.add_theme_stylebox_override("panel", ring)
	frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var face := TextureRect.new()
	face.texture = load(path)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(face)
	return frame


static func button(text: String, fill: Color, action: Callable, size := BUTTON, height := 72.0, enabled := true) -> Button:
	var b := Button.new()
	b.text = text
	# Big buttons speak in the title face; small ones in Fredoka at a readable weight.
	b.add_theme_font_override("font", TITLE_FONT if size >= BUTTON_MAIN else BODY_BOLD)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_outline_color", Palette.INK)
	# The theme's thick outline suits big labels; on small ones it blurs the letters.
	b.add_theme_constant_override("outline_size", 10 if size >= BUTTON_MAIN else 5)
	# Still readable when it cannot be pressed: the dimmer box says it is off, the text must not.
	b.add_theme_color_override("font_disabled_color", Palette.MUTED)
	LilloSkin.dress(b, fill)
	b.custom_minimum_size = Vector2(0, height)
	b.disabled = not enabled
	b.pressed.connect(action)
	return b


## A dark glossy card centred near the top of `parent`, with a column to fill.
static func card(parent: Control, top := 300.0) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", LilloSkin.box("panel", PANEL))
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = 30
	panel.offset_right = -30
	panel.offset_top = top
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	parent.add_child(panel)
	LilloFx.pop_in(panel)
	return column


## A heading on a glossy ribbon in `colour`, for the top of a card.
static func ribbon(text: String, colour: Color, size := TITLE_M) -> Control:
	var band := PanelContainer.new()
	band.add_theme_stylebox_override("panel", LilloSkin.box("ribbon", colour))
	band.custom_minimum_size = Vector2(0, 84)
	band.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var words := label(text, true, size, Color.WHITE, true, false)
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	band.add_child(words)
	return band


static func triangle() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	for t in [C.DEF, C.FWD, C.WNG, C.DEF]:
		if row.get_child_count() > 0:
			row.add_child(label("›", true, TITLE_S, Color.WHITE, true, false))
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", LilloTheme.box(Palette.TYPE[t], Palette.TYPE[t].darkened(0.4), false, 10))
		var inside := HBoxContainer.new()
		inside.add_theme_constant_override("separation", 2)
		var icon := badge_icon(t, 26)
		if icon:
			inside.add_child(icon)
		inside.add_child(label("%s " % TYPE_SHORT[t] if icon else " %s " % TYPE_SHORT[t], true, TITLE_S, Color.WHITE, true, false))
		chip.add_child(inside)
		row.add_child(chip)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return row


class Heart extends Control:
	var full := true

	func _draw() -> void:
		var c := Palette.DANGER if full else Color(0.2, 0.18, 0.28)
		var w := size.x
		var h := size.y
		draw_circle(Vector2(w * 0.3, h * 0.35), w * 0.24, c)
		draw_circle(Vector2(w * 0.7, h * 0.35), w * 0.24, c)
		draw_colored_polygon(PackedVector2Array([Vector2(w * 0.08, h * 0.45), Vector2(w * 0.92, h * 0.45), Vector2(w * 0.5, h * 0.98)]), c)


static func _bold() -> FontVariation:
	var font := FontVariation.new()
	font.base_font = BODY_FONT
	font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 600}
	return font
