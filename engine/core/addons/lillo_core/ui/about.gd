## An About card: the game's name and version, then one block per credit (what it is in the
## display font, who made it, its licence and a tappable link in a reading font) and a button to
## close it. The credits sit side by side on a wide screen, and the card shrinks when it still
## does not fit the screen. Emits
## `closed`.
class_name LilloAbout
extends Control

signal closed

## Room kept free above and below the card when it has to shrink to fit, in pixels.
const FIT_MARGIN := 24.0


## `credits`: [{"what", "who", "licence", "link"}] ("link" optional, opened in the browser; an empty
## "who" or "licence" takes no line).
## `reading` is the font for names and licences; `accent` colours the headings; `story`, when
## given, is a line under the version (where the name comes from, say). `privacy`, when given, is
## [text, address]: a link to the privacy policy under the note.
func _init(title: String, version: String, credits: Array, note: String, close_text: String,
		outline: Color, accent: Color, reading: Font, story := "", privacy: Array = []) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var card := LilloTheme.card(outline)
	centre.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	var grid := GridContainer.new()
	grid.add_theme_constant_override("h_separation", 28)
	grid.add_theme_constant_override("v_separation", 0)
	var heading := LilloTheme.title(title, 56)
	heading.add_theme_color_override("font_color", accent)
	box.add_child(heading)
	box.add_child(_text(version, reading, 24, Color(LilloTheme.card_ink, 0.7)))
	if story != "":
		box.add_child(_gap(6))
		box.add_child(_text(story, reading, 24, LilloTheme.card_ink))
	box.add_child(grid)
	for credit in credits:
		var block := VBoxContainer.new()
		block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		block.add_theme_constant_override("separation", 2)
		grid.add_child(block)
		block.add_child(_gap(10))
		var what := LilloTheme.title(String(credit.what).to_upper(), 24)
		what.add_theme_color_override("font_color", accent)
		block.add_child(what)
		if String(credit.get("who", "")) != "":
			block.add_child(_text(credit.who, reading, 24, LilloTheme.card_ink))
		if String(credit.get("licence", "")) != "":
			block.add_child(_text(credit.licence, reading, 24, Color(LilloTheme.card_ink, 0.8)))
		if credit.has("link"):
			block.add_child(_link(String(credit.link), reading, accent))
	if note != "":
		box.add_child(_gap(16))
		box.add_child(_text(note, reading, 24, Color(LilloTheme.card_ink, 0.85)))
	if privacy.size() == 2:
		box.add_child(_gap(4))
		box.add_child(_link(String(privacy[1]), reading, accent, String(privacy[0])))
	box.add_child(_gap(16))
	box.add_child(LilloTheme.button(close_text, func() -> void: closed.emit()))
	var lay_out := func() -> void:
		var area := get_viewport_rect().size
		# Three columns sideways, two on a foldable's or tablet's squarer screen, one on a phone.
		var wide := area.x > area.y * 1.2
		var squarish := not wide and area.y < area.x * 1.4
		grid.columns = mini(3 if wide else 2, credits.size()) if wide or squarish else 1
		box.custom_minimum_size.x = minf(area.x - 80.0, 880.0) if wide or squarish else 460.0
		_fit_next_frame.call_deferred(centre, card)
	resized.connect(lay_out)


func _fit_next_frame(centre: Control, card: Control) -> void:
	# Connected to this method, the wait ends with the card; an `await` would resume on a freed one.
	var fit := _fit.bind(centre, card)
	if not get_tree().process_frame.is_connected(fit):
		get_tree().process_frame.connect(fit, CONNECT_ONE_SHOT)


## Too tall or too wide for the screen (many credits, a short landscape phone, a long credit heading
## on one row): shrinks the whole card,
## round its centre once laid out. The container resets its child's scale, so `centre` is scaled.
func _fit(centre: Control, card: Control) -> void:
	var shrink := minf(1.0, minf((size.y - FIT_MARGIN) / card.size.y, (size.x - FIT_MARGIN) / card.size.x))
	centre.scale = Vector2.ONE * shrink
	centre.position = size * 0.5 - (card.position + card.size * 0.5) * shrink


static func _text(text: String, font: Font, size: int, colour: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_constant_override("outline_size", 0)
	return label


## A web address that opens in the browser when tapped, showing `text` or else the address: in the
## accent colour and underlined, so it reads as something to press.
static func _link(address: String, font: Font, accent: Color, text := "") -> Control:
	var link := LinkButton.new()
	link.text = text if text != "" else address
	link.underline = LinkButton.UNDERLINE_MODE_ALWAYS
	link.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	link.add_theme_font_override("font", font)
	link.add_theme_font_size_override("font_size", 24)
	link.add_theme_color_override("font_color", accent)
	link.add_theme_color_override("font_hover_color", accent.lightened(0.3))
	link.add_theme_color_override("font_pressed_color", accent.lightened(0.5))
	link.pressed.connect(OS.shell_open.bind("https://" + address))
	return link


static func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, height)
	return gap
