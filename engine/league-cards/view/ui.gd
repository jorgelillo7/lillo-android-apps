extends RefCounted
## Small UI builders shared by the screens: outlined labels, buttons, cards, hearts, the triangle.

const C := preload("res://game/catalog.gd")
const Palette := preload("res://game/palette.gd")

const TITLE_FONT := preload("res://addons/lillo_core/fonts/LuckiestGuy-Regular.ttf")
const BODY_FONT := preload("res://addons/lillo_core/fonts/Fredoka.ttf")

## The type scale: four title sizes (Luckiest Guy) and two text sizes (Fredoka), nothing else.
const TITLE_XL := 64
const TITLE_L := 44
const TITLE_M := 28
const TITLE_S := 20
const TEXT := 24
const TEXT_S := 19
const BUTTON := 20
const CARD_OPACITY := 0.94
const BUTTON_MAIN := 30

const TYPE_NAME := {C.DEF: "DEFENSA", C.FWD: "DELANTERO", C.WNG: "EXTREMO", C.GK: "PORTERO"}
const TYPE_SHORT := {C.DEF: "DEF", C.FWD: "DEL", C.WNG: "EXT", C.GK: "POR"}
const TYPE_PLURAL := {C.DEF: "defensas", C.FWD: "delanteros", C.WNG: "extremos", C.GK: "porteros"}
const TYPE_ROLE := {C.DEF: "frena\na los DEL", C.FWD: "arrolla\na los EXT", C.WNG: "desborda\na los DEF", C.GK: "se levanta\nuna vez"}
const ABILITY_NAME := {C.DEF: "aguanta 4 golpes", C.FWD: "arrolla a 3", C.WNG: "tira dos veces", C.GK: "se levanta 2 veces"}


static func label(text: String, title: bool, size: int, colour: Color, outline := true, wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	l.add_theme_font_override("font", TITLE_FONT if title else BODY_FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_color_override("font_outline_color", Palette.INK)
	# A thick outline makes titles pop over the pitch, but blurs small reading text: thin there.
	l.add_theme_constant_override("outline_size", (10 if title else 4) if outline else 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func button(text: String, fill: Color, action: Callable, size := BUTTON, height := 72.0, enabled := true) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", BODY_FONT)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", Color.WHITE)
	# The theme's thick outline suits big labels; on small ones it blurs the letters.
	b.add_theme_constant_override("outline_size", 10 if size >= BUTTON_MAIN else 5)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.5))
	for state in ["normal", "hover", "focus", "disabled"]:
		b.add_theme_stylebox_override(state, LilloTheme.box(fill, fill.darkened(0.45), false, 16))
	b.add_theme_stylebox_override("pressed", LilloTheme.box(fill, fill.darkened(0.45), true, 16))
	b.custom_minimum_size = Vector2(0, height)
	b.disabled = not enabled
	b.pressed.connect(action)
	return b


## A dark card centred near the top of `parent`, with a column to fill.
static func card(parent: Control, top := 300.0) -> VBoxContainer:
	var panel := LilloTheme.card(Palette.INK)
	# Nearly opaque, so the crowd behind never runs through the text.
	(panel.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color(Palette.INK, CARD_OPACITY)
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


## The triangle as three coloured chips: DEF › DEL › EXT › DEF.
static func triangle() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	for t in [C.DEF, C.FWD, C.WNG, C.DEF]:
		if row.get_child_count() > 0:
			row.add_child(label("›", true, TITLE_S, Color.WHITE, true, false))
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", LilloTheme.box(Palette.TYPE[t], Palette.TYPE[t].darkened(0.4), false, 10))
		chip.add_child(label(" %s " % TYPE_SHORT[t], true, TITLE_S, Color.WHITE, true, false))
		row.add_child(chip)
	row.add_child(label("  ·  3 iguales = fusión", false, TEXT_S, Palette.MUTED, true, false))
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
