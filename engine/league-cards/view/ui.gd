extends RefCounted
## Small UI builders shared by the screens: outlined labels, glossy buttons, cards and ribbons,
## avatars and drawn icons.

const Palette := preload("res://game/palette.gd")

const TITLE_FONT := LilloTheme.TITLE_FONT
const BODY_FONT := LilloTheme.BODY_FONT
## The panels behind every menu: a deep navy the glossy panel skin is tinted with.
const PANEL := Color("211c3a")
## Fredoka is a variable font that loads Light by default; buttons and numbers read better heavier.
static var BODY_BOLD: FontVariation = _bold()

## The type scale: four title sizes (Luckiest Guy) and two text sizes (Fredoka), nothing else.
## TEXT_S is the floor for reading text: smaller Fredoka turns to mush on a phone, where a unit
## of the 720 base is about 1.5 px. Card faces are the one exception (DESIGN.md, Type).
## What a card leaves free at each side of the screen.
const CARD_SIDE := 30.0
const TITLE_XL := 64
const TITLE_L := 44
const TITLE_M := 28
const TITLE_S := 20
const TEXT := 24
const TEXT_S := 21
const BUTTON := 20
const BUTTON_MAIN := 30


## The largest title size, up to `largest` and never under 12, at which every word of `text` fits
## `width`, so a card's name wraps between words and shrinks instead of breaking mid-word.
static func fit_size(text: String, largest: int, width: float) -> int:
	var size := largest
	while size > 12 and widest_word(text, size) > width:
		size -= 1
	return size


## The width the widest word of `text` takes in the title face at `size`, margin included.
static func widest_word(text: String, size: int) -> float:
	var widest := 0.0
	for word in shown(text, true).split(" "):
		widest = maxf(widest, TITLE_FONT.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 8)
	return widest


## Text as drawn: the title face writes in capitals, so a name reads the same on every card,
## scoreboard and heading; the body face keeps the stored form (ManuPodcast) in sentences and lists.
static func shown(text: String, title: bool) -> String:
	return text.to_upper() if title else text


static func label(text: String, title: bool, size: int, colour: Color, outline := true, wrap := true) -> Label:
	var l := Label.new()
	l.text = shown(text, title)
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


## A drawn piece of assets/art/ (the icon) as an icon `size` tall, or null.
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
	b.text = shown(text, size >= BUTTON_MAIN)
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


## A dark glossy card hung `top` units down `parent`, with a column to fill; one too tall for the
## screen moves up and shrinks (LilloFit).
static func card(parent: Control, top := 300.0) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", LilloSkin.box("panel", PANEL))
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = CARD_SIDE
	panel.offset_right = -CARD_SIDE
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	LilloFit.hang(parent, panel, top)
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


static func _bold() -> FontVariation:
	var font := FontVariation.new()
	font.base_font = BODY_FONT
	font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 600}
	return font
