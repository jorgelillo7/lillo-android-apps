## A master's lesson for one creature: the techniques of the style, with why one cannot be taught,
## and the creature's three as they are and as they would be. Touching a technique picks it;
## touching one of the three picks the one it leaves.
class_name LillomonDojoSheet
extends BoxContainer

## The width of what is offered and of the change when they stand side by side, and of both when they do not.
const OFFERED := 650.0
const CHANGED := 450.0
const WHOLE := 620.0
## The least height of a technique offered, for its name over a line, and the height of one of the three.
const OFFER := 78.0
const CARD := 74.0

var texts: LillomonTexts
var _who: LillomonMonster
var _style := ""
var _picked := ""
var _at := 0
var _rows := {}
var _now: Array[Button] = []
var _then: Array[Button] = []
var _note: Label


func _init(who: LillomonMonster, style: String, words: LillomonTexts, wide: bool) -> void:
	texts = words
	_who = who
	_style = style
	vertical = not wide
	add_theme_constant_override("separation", 20 if wide else 12)
	_at = LillomonDojos.place_for(who, _least(who))
	for t: String in LillomonDojos.STYLES[style].teaches:
		if _picked == "" and refusal(who, t, texts) == "":
			_picked = t
	var offered := _offer(OFFERED if wide else WHOLE)
	var change := _change(CHANGED if wide else WHOLE)
	var first := change if wide else offered
	first.add_child(_head())
	first.move_child(first.get_child(-1), 0)
	add_child(offered)
	add_child(change)
	_refresh()


## What is picked now: {who, technique, at}, {} when nothing can be taught.
func lesson() -> Dictionary:
	return {} if _picked == "" else {"who": _who, "technique": _picked, "at": _at}


## Why `t` cannot be taught to `who`, in words; "" when it can.
static func refusal(who: LillomonMonster, t: String, texts: LillomonTexts) -> String:
	if who.taught == t:
		return texts.t("dojo_worn")
	var alone := LillomonDojos.learns_at(who, t)
	if alone == 0:
		return ""
	return texts.t("dojo_knows") if who.learnt().has(t) else texts.t("dojo_will") % alone


## A creature of the team as a row to touch, with the master's technique it has.
static func pupil(m: LillomonMonster, texts: LillomonTexts, width: float) -> Button:
	var row := _card(Vector2(width, 92.0))
	var inside := _inside(row, 12)
	inside.add_child(LillomonWidgets.creature(m.species, 76.0))
	var words := _words(inside)
	words.add_child(LillomonWidgets.text("%s  %s" % [m.name(), texts.t("level") % m.level], 26, LillomonPalette.INK, true))
	words.add_child(LillomonWidgets.text(texts.t("dojo_none") if m.taught == "" else texts.t("dojo_has") % LillomonTechniques.label(m.taught, m.rank(), texts.language),
		22, LillomonPalette.MUTED if m.taught == "" else LillomonPalette.GOLD_INK))
	for element: String in m.elements():
		_chip(inside, element, texts)
	return row


## The place offered to leave first: the last of those in use that is not its form's own technique.
static func _least(who: LillomonMonster) -> int:
	var used := who.techniques()
	for i in range(used.size() - 1, -1, -1):
		if not LillomonTechniques.is_signature(used[i]):
			return i
	return 0


func _head() -> HBoxContainer:
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	head.add_child(LillomonWidgets.creature(_who.species, 84.0))
	var title := LillomonWidgets.text(texts.t("dojo_choose") % _who.name(), 28, LillomonPalette.INK, true)
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(title)
	return head


func _offer(width: float) -> VBoxContainer:
	var column := _half(width)
	for t: String in LillomonDojos.STYLES[_style].teaches:
		var no := refusal(_who, t, texts)
		var row := _card(Vector2(width, OFFER))
		row.name = "Offer_" + t
		var inside := _inside(row, 12)
		var words := _words(inside)
		var lines := Array(LillomonWidgets.technique_about(t, _who, texts, true).split("\n"))
		var top := HBoxContainer.new()
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.modulate.a = 1.0 if no == "" else 0.55
		top.add_theme_constant_override("separation", 14)
		top.add_child(LillomonWidgets.text(LillomonTechniques.label(t, _who.rank(), texts.language), 26, LillomonPalette.INK, true))
		var costs := LillomonWidgets.text(lines.pop_front(), 22, LillomonPalette.MUTED)
		costs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(costs)
		_chip(top, LillomonTechniques.element(t), texts)
		words.add_child(top)
		var about := LillomonWidgets.text(no if no != "" else " ".join(lines), 22, LillomonPalette.INK)
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		LillomonWidgets.fit(about, width - 24.0)
		words.add_child(about)
		var grow := func() -> void: row.custom_minimum_size.y = maxf(OFFER, about.custom_minimum_size.y + 46.0)
		grow.call()
		about.minimum_size_changed.connect(grow)
		if no == "":
			row.pressed.connect(func() -> void:
				_picked = t
				_refresh())
			if t == _picked:
				row.set_meta(LillomonKeys.LEAD, true)
		else:
			row.focus_mode = Control.FOCUS_NONE
			row.disabled = true
		_rows[t] = row
		column.add_child(row)
	return column


func _change(width: float) -> VBoxContainer:
	var column := _half(width)
	var grid := GridContainer.new()
	grid.name = "Change"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var side := (width - 56.0) / 2.0
	for word: String in ["dojo_now", "", "dojo_then"]:
		grid.add_child(LillomonWidgets.text(texts.t(word) if word != "" else "", 24, LillomonPalette.INK, true))
	for i in LillomonTechniques.KNOWN:
		var now := _card(Vector2(side, CARD))
		now.name = "Now_%d" % i
		now.pressed.connect(func() -> void:
			_at = LillomonDojos.place_for(_who, i)
			_refresh())
		var arrow := LillomonWidgets.text("→", 28, LillomonPalette.MUTED, true)
		arrow.custom_minimum_size.x = 40.0
		arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var then := _card(Vector2(side, CARD))
		then.name = "Then_%d" % i
		then.focus_mode = Control.FOCUS_NONE
		then.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_now.append(now)
		_then.append(then)
		for piece: Control in [now, arrow, then]:
			grid.add_child(piece)
	_note = LillomonWidgets.text("", 22, LillomonPalette.MUTED)
	_note.name = "Note"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size = Vector2(width, 62.0)
	column.add_child(grid)
	column.add_child(_note)
	return column


## Draws what is picked: the technique in its element's colour, and the three before and after it.
func _refresh() -> void:
	for t: String in _rows:
		_frame(_rows[t], LillomonPalette.ELEMENT[LillomonTechniques.element(t)] if t == _picked else LillomonPalette.INK, t == _picked)
	var used := _who.techniques()
	var after := used.duplicate()
	if _picked != "":
		if _at < after.size():
			after[_at] = _picked
		else:
			after.append(_picked)
	for i in LillomonTechniques.KNOWN:
		var changes := _picked != "" and i == _at
		_fill(_now[i], used[i] if i < used.size() else "", LillomonPalette.ACCENT if changes and i < used.size() else LillomonPalette.INK, changes)
		_now[i].disabled = i >= used.size()
		_now[i].focus_mode = Control.FOCUS_NONE if i >= used.size() else Control.FOCUS_ALL
		_fill(_then[i], after[i] if i < after.size() else "", LillomonPalette.RISE if changes else LillomonPalette.INK, changes)
	_note.text = _said(used)


func _said(used: Array) -> String:
	if _picked == "":
		return ""
	if _at >= used.size():
		return texts.t("dojo_adds")
	var left: String = used[_at]
	return texts.t("dojo_forgets" if left == _who.taught else "dojo_stays") % LillomonTechniques.label(left, _who.rank(), texts.language)


func _fill(card: Button, t: String, edge: Color, strong: bool) -> void:
	for child in card.get_children():
		card.remove_child(child)
		child.queue_free()
	_frame(card, edge, strong)
	if t == "":
		return
	var words := _words(_inside(card, 10))
	words.add_child(LillomonWidgets.text(LillomonTechniques.label(t, _who.rank(), texts.language), 24, LillomonPalette.INK, true))
	words.add_child(LillomonWidgets.text(LillomonWidgets.technique_brief(t, _who.rank(), texts, true), 20, LillomonPalette.MUTED))


static func _half(width: float) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = width
	column.add_theme_constant_override("separation", 8)
	return column


static func _card(least: Vector2) -> Button:
	var card := Button.new()
	card.custom_minimum_size = least
	_frame(card, LillomonPalette.INK, false)
	return card


static func _frame(card: Button, edge: Color, strong: bool) -> void:
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var box := LillomonWidgets.paper(8)
		box.border_color = edge
		box.set_border_width_all(5 if strong else 2)
		if strong:
			box.bg_color = LillomonPalette.PAPER.lerp(edge, 0.16)
		card.add_theme_stylebox_override(state, box)


static func _inside(card: Button, margin: int) -> HBoxContainer:
	var inside := HBoxContainer.new()
	inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inside.offset_left = margin
	inside.offset_right = -margin
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.add_theme_constant_override("separation", 10)
	card.add_child(inside)
	return inside


static func _words(inside: HBoxContainer) -> VBoxContainer:
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_constant_override("separation", 0)
	inside.add_child(words)
	return words


static func _chip(inside: HBoxContainer, element: String, texts: LillomonTexts) -> void:
	var chip := LillomonWidgets.element_chip(element, texts)
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	inside.add_child(chip)
