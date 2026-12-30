## The dialogue box: a speaker's name and portrait, text that types itself out, a tap for more,
## and a question whose answers are buttons.
class_name LillomonDialog
extends Control

signal done
## The answer chosen to a question, as its place among the answers.
signal answered(index: int)

const LETTERS_PER_SECOND := 45.0
## Seconds the answers wait before they take a press, so a tap meant for the text chooses nothing.
const ANSWER_AFTER := 0.3
## The share of the screen's height a list of answers may take before it scrolls.
const ANSWERS_ROOM := 0.5
## The answers a sideways screen shows one under another before it pairs them.
const SIDEWAYS_ROWS := 3
const ANSWER_SPRITE := 60.0
## What the sides of the screen and the gap take from a row of answers, and the smallest letters one is written in.
const ROW_ROOM := 40.0
const SMALLEST_ANSWER := 18
## A picture narrower than this is a drawing in pixels, kept hard-edged; a face is drawn smooth.
const SMOOTH_FROM := 256

var _lines: Array = []
var _index := 0
var _name: Label
var _text: Label
var _portrait: TextureRect
var _more: Label
var _answers: BoxContainer
## Holds the answers: a list longer than the room over the text scrolls in it.
var _scroll: ScrollContainer
var _refusal := -1
var _answers_for := 0.0
var _box: MarginContainer
var _panel: Control
## Seconds the box takes to rise into place when it opens.
const OPEN_SECONDS := 0.18
## How far below its place it starts.
const OPEN_FROM := 48.0
## True while the last line is a question that waits for one of its answers.
var asking := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	LilloSafeArea.attach(margin)
	_box = margin
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_END
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(column)
	_portrait = TextureRect.new()
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.custom_minimum_size = Vector2(220, 220)
	_portrait.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_portrait)
	_answers = BoxContainer.new()
	# In the middle, clear of the thumbs: the pad's side and the action button's side are where a
	# player hurrying the lines along is already pressing.
	_answers.alignment = BoxContainer.ALIGNMENT_CENTER
	_answers.add_theme_constant_override("separation", 14)
	_answers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_answers.visible = false
	_answers.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll.visible = false
	_scroll.add_child(_answers)
	column.add_child(_scroll)
	var panel := LillomonWidgets.panel(20)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size = Vector2(0, 190)
	column.add_child(panel)
	_panel = panel
	var inside := VBoxContainer.new()
	inside.add_theme_constant_override("separation", 6)
	panel.add_child(inside)
	_name = LillomonWidgets.text("", 28, LillomonPalette.ACCENT, true)
	inside.add_child(_name)
	_text = LillomonWidgets.text("", 30)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inside.add_child(_text)
	_more = LillomonWidgets.text("▼", 22, LillomonPalette.MUTED)
	_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	inside.add_child(_more)


## Shows `lines` one at a time, spoken by `speaker` (with a portrait when `portrait` names one).
## Await `done`.
func say(speaker: String, portrait: String, lines: Array) -> void:
	asking = false
	_answers.visible = false
	_scroll.visible = false
	_lines = lines
	_index = 0
	_name.text = speaker
	_name.visible = speaker != ""
	var path := "res://assets/portraits/%s.png" % portrait
	_portrait.texture = load(path) if portrait != "" and ResourceLoader.exists(path) else null
	_portrait.visible = _portrait.texture != null
	if _portrait.visible:
		var smooth := _portrait.texture.get_width() >= SMOOTH_FROM
		_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if smooth else CanvasItem.TEXTURE_FILTER_NEAREST
	if not visible:
		_rise()
	visible = true
	_show_line()


## How far down the screen the box starts, at rest.
func box_top() -> float:
	return _panel.global_position.y - _box.position.y


## The box comes up from below and out of the clear, rather than appearing at once.
func _rise() -> void:
	_box.position.y = OPEN_FROM
	_box.modulate.a = 0.0
	var tween := _box.create_tween().set_parallel()
	tween.tween_property(_box, "position:y", 0.0, OPEN_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_box, "modulate:a", 1.0, OPEN_SECONDS * 0.7)


## Shows `lines` as `say` does, and under the last one a button for each of `answers`: the one at
## `refusal` holds the focus and is what going back chooses. `stacked` lays them one under another,
## for answers a line long; `species` puts a creature's sprite at the left of the answer in its place
## ("" for none). Await `answered`.
func ask(speaker: String, portrait: String, lines: Array, answers: Array, refusal: int, stacked := false, species: Array = []) -> void:
	say(speaker, portrait, lines)
	asking = true
	_refusal = refusal
	_answers.vertical = stacked
	for old in _answers.get_children():
		_answers.remove_child(old)
		old.queue_free()
	var area := get_viewport_rect().size
	# Sideways there is little height: a long list goes two to a line, so the way out stays in sight.
	var across := 2 if stacked and area.x > area.y and answers.size() > SIDEWAYS_ROWS else 1
	var line: Container = _answers
	for i in answers.size():
		var button := LillomonWidgets.button(str(answers[i]), answer.bind(i), 28, 72)
		button.custom_minimum_size.x = 170
		if stacked:
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if i < species.size() and species[i] != "":
			var sprite := LillomonWidgets.creature(species[i], ANSWER_SPRITE)
			sprite.name = "Sprite"
			sprite.position = Vector2(14, (72 - ANSWER_SPRITE) / 2.0)
			sprite.size = Vector2(ANSWER_SPRITE, ANSWER_SPRITE)
			button.add_child(sprite)
		if i == refusal:
			button.set_meta(LillomonKeys.LEAD, true)
		if across > 1 and i % across == 0:
			line = HBoxContainer.new()
			line.add_theme_constant_override("separation", 14)
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_answers.add_child(line)
		line.add_child(button)
		if button.has_node("Sprite"):
			_clear_of_sprite(button, area.x * (1.0 if across == 1 else 0.5) - ROW_ROOM)
	var rows := ceili(answers.size() / float(across)) if stacked else 1
	var tall: float = _answers.get_child(0).get_combined_minimum_size().y if not answers.is_empty() else 0.0
	_scroll.custom_minimum_size.y = minf(rows * tall + (rows - 1) * 14.0, area.y * ANSWERS_ROOM)


## Keeps the words of `button` off the sprite at its left, in smaller letters when they would not fit in `wide`.
## It copies the look the button has by then, so it goes after the button is in the tree.
func _clear_of_sprite(button: Button, wide: float) -> void:
	var left := 14.0 + ANSWER_SPRITE + 8.0
	for state: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		var box := button.get_theme_stylebox(state, "Button").duplicate() as StyleBox
		box.content_margin_left = left
		button.add_theme_stylebox_override(state, box)
	var font := button.get_theme_font("font", "Button")
	var size_now := button.get_theme_font_size("font_size")
	while size_now > SMALLEST_ANSWER and font.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_now).x > wide - left - 14.0:
		size_now -= 1
	button.add_theme_font_size_override("font_size", size_now)


## Chooses the answer at `index`.
func answer(index: int) -> void:
	if not asking or (_answers.visible and _answers_for < ANSWER_AFTER and index != _refusal):
		return
	asking = false
	_answers.visible = false
	_scroll.visible = false
	visible = false
	answered.emit(index)


## True once the talk has reached its question: the lines before it are still only read.
func at_question() -> bool:
	return asking and _index == _lines.size() - 1


## True once the answers have been on screen long enough to be meant.
func answers_ready() -> bool:
	return _answers.visible and _answers_for >= ANSWER_AFTER


## Going back from a question is its refusal.
func refuse() -> void:
	answer(_refusal)


func _show_line() -> void:
	_text.text = str(_lines[_index])
	_text.visible_ratio = 0.0


func _process(delta: float) -> void:
	if visible and _text.visible_ratio < 1.0:
		var before := int(_text.visible_ratio * _text.text.length()) / 3
		_text.visible_ratio = minf(1.0, _text.visible_ratio + delta * LETTERS_PER_SECOND / maxf(1.0, _text.text.length()))
		if int(_text.visible_ratio * _text.text.length()) / 3 != before:
			LillomonSound.play("blip")
	var waits := asking and _index == _lines.size() - 1 and _text.visible_ratio >= 1.0
	_answers_for = _answers_for + delta if waits and _answers.visible else 0.0
	_answers.visible = visible and waits
	_scroll.visible = _answers.visible
	_more.modulate.a = 0.0 if waits else (0.4 + 0.6 * absf(sin(Time.get_ticks_msec() / 220.0))) if _text.visible_ratio >= 1.0 else 0.0


## A tap or the action button: finishes the line being typed, then moves on.
func advance() -> void:
	if not visible:
		return
	if _text.visible_ratio < 1.0:
		_text.visible_ratio = 1.0
		return
	if asking and _index == _lines.size() - 1:
		return
	_index += 1
	if _index >= _lines.size():
		visible = false
		done.emit()
	else:
		_show_line()


func _gui_input(event: InputEvent) -> void:
	# A finger also arrives as an emulated mouse, first: taken too, it would close the box in time
	# for the touch itself to land on the pad underneath.
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed:
		advance()
		accept_event()
