## A fight on screen: the two creatures side by side, their bars, what happens in words, and the
## player's choices.
class_name LillomonBattleView
extends Control

signal finished(won: bool, ran: bool)

## Seconds each line of a fight stays up.
var pause := 0.75

var texts: LillomonTexts
var battle: LillomonBattle
var _sprites := {}
var _bars := {}
var _levels := {}
var _names := {}
var _aliento: ProgressBar
var _aliento_text: Label
var _message: Label
var _buttons: GridContainer
var _busy := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false


## Starts `fight`; `opening` is said first. Await `finished`.
func start(fight: LillomonBattle, opening: String) -> void:
	battle = fight
	for child in get_children():
		child.queue_free()
	visible = true
	add_child(LillomonBackdrop.new())
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	LilloSafeArea.attach(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)
	var arena := HBoxContainer.new()
	arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena.alignment = BoxContainer.ALIGNMENT_CENTER
	arena.add_theme_constant_override("separation", 16)
	column.add_child(arena)
	arena.add_child(_side("mine", battle.mine, true))
	arena.add_child(_side("foe", battle.foe, false))
	var panel := LillomonWidgets.panel(18)
	panel.custom_minimum_size = Vector2(0, 110)
	column.add_child(panel)
	_message = LillomonWidgets.text(opening, 30)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_message)
	_buttons = GridContainer.new()
	_buttons.columns = 4 if _wide() else 2
	_buttons.add_theme_constant_override("h_separation", 12)
	_buttons.add_theme_constant_override("v_separation", 12)
	column.add_child(_buttons)
	_fill_buttons()


func _side(who: String, monster: LillomonMonster, flipped: bool) -> Control:
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	var box := LillomonWidgets.panel(12)
	var inside := VBoxContainer.new()
	box.add_child(inside)
	var top := HBoxContainer.new()
	inside.add_child(top)
	_names[who] = LillomonWidgets.text(monster.name(), 28, LillomonPalette.INK, true)
	_names[who].size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_names[who])
	_levels[who] = LillomonWidgets.text(texts.t("level") % monster.level, 24, LillomonPalette.MUTED)
	top.add_child(_levels[who])
	inside.add_child(LillomonWidgets.element_chip(monster.element(), texts))
	inside.get_child(1).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_bars[who] = LillomonWidgets.bar(LillomonPalette.HP)
	_bars[who].max_value = monster.max_hp()
	_bars[who].value = monster.hp
	inside.add_child(_bars[who])
	if who == "mine":
		_aliento = LillomonWidgets.bar(LillomonPalette.ALIENTO, 10)
		_aliento.max_value = monster.max_aliento()
		_aliento.value = monster.aliento
		inside.add_child(_aliento)
		_aliento_text = LillomonWidgets.text("", 20, LillomonPalette.MUTED)
		inside.add_child(_aliento_text)
		_show_aliento()
	side.add_child(box)
	var room := get_viewport().get_visible_rect().size.y - (490.0 if _wide() else 620.0)
	_sprites[who] = LillomonWidgets.creature(monster.species, clampf(room, 140.0, 300.0), flipped)
	_sprites[who].size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var stand := TextureRect.new()
	stand.texture = preload("res://assets/battle/stand.png")
	stand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stand.stretch_mode = TextureRect.STRETCH_SCALE
	stand.custom_minimum_size = Vector2(room, room * 0.3).clamp(Vector2(140, 42), Vector2(300, 90))
	stand.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var spot := Control.new()
	spot.custom_minimum_size = Vector2(stand.custom_minimum_size.x, stand.custom_minimum_size.y * 0.45)
	spot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stand.position.y = -stand.custom_minimum_size.y * 0.55
	stand.size = stand.custom_minimum_size
	stand.show_behind_parent = true
	side.add_child(_sprites[who])
	spot.add_child(stand)
	side.add_child(spot)
	side.add_theme_constant_override("separation", 0)
	side.move_child(spot, side.get_child_count() - 1)
	_sprites[who].z_index = 1
	return side


## True when the screen is wider than tall: the choices go in one row.
func _wide() -> bool:
	var view := get_viewport().get_visible_rect().size
	return view.x > view.y


func _show_aliento() -> void:
	_aliento.value = battle.mine.aliento
	_aliento_text.text = "%s %d/%d" % [texts.t("aliento"), battle.mine.aliento, battle.mine.max_aliento()]


func _fill_buttons() -> void:
	for child in _buttons.get_children():
		child.queue_free()
	var mine := battle.mine
	for t in mine.techniques():
		var label := "%s · %d" % [LillomonTechniques.label(t, mine.level, texts.language), LillomonTechniques.cost(t, mine.level)]
		var b := LilloTheme.button(label, func() -> void: _choose(t), 30, 84)
		var colour: Color = LillomonPalette.ELEMENT[LillomonTechniques.element(t)]
		b.add_theme_stylebox_override("normal", LilloTheme.box(colour, colour.darkened(0.35)))
		b.add_theme_stylebox_override("hover", LilloTheme.box(colour, colour.darkened(0.35)))
		b.add_theme_stylebox_override("pressed", LilloTheme.box(colour.darkened(0.15), colour.darkened(0.45), true))
		b.disabled = not LillomonBattle.can_use(mine, t)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_buttons.add_child(b)
	var rest := LilloTheme.button(texts.t("rest"), func() -> void: _choose(LillomonTechniques.REST), 30, 84)
	rest.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_buttons.add_child(rest)
	if battle.wild:
		var run := LilloTheme.button(texts.t("run"), func() -> void: _run(), 30, 84)
		run.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_buttons.add_child(run)


func _set_enabled(on: bool) -> void:
	_busy = not on
	_buttons.modulate.a = 1.0 if on else 0.45
	if on:
		_fill_buttons()
	else:
		for b in _buttons.get_children():
			b.disabled = true


func _say(words: String) -> void:
	_message.text = words
	await get_tree().create_timer(pause).timeout


func _run() -> void:
	if _busy:
		return
	_set_enabled(false)
	await _say(texts.t("ran"))
	visible = false
	finished.emit(false, true)


func _choose(technique: String) -> void:
	if _busy:
		return
	_set_enabled(false)
	for e in battle.turn(technique):
		var actor: LillomonMonster = battle.mine if e.who == "mine" else battle.foe
		var other := "foe" if e.who == "mine" else "mine"
		if e.rested:
			await _say(texts.t("rests") % actor.name())
		else:
			_lunge(_sprites[e.who], 1.0 if e.who == "mine" else -1.0)
			await _say(texts.t("used") % [actor.name(), LillomonTechniques.label(e.technique, actor.level, texts.language)])
			_shake(_sprites[other])
			var bar: ProgressBar = _bars[other]
			var left: float = maxf(0.0, bar.value - e.damage)
			bar.get_theme_stylebox("fill").bg_color = LillomonPalette.HP if left > bar.max_value * 0.3 else LillomonPalette.HP_LOW
			create_tween().tween_property(bar, "value", left, 0.3)
			if e.effect > 1.0:
				await _say(texts.t("strong"))
			elif e.effect < 1.0:
				await _say(texts.t("weak"))
			if e.fainted:
				var down: LillomonMonster = battle.foe if e.who == "mine" else battle.mine
				create_tween().tween_property(_sprites[other], "modulate:a", 0.0, 0.4)
				await _say(texts.t("fainted") % down.name())
		if e.who == "mine":
			_show_aliento()
	if not battle.over():
		_message.text = ""
		_set_enabled(true)
		return
	var won := battle.won()
	if won:
		var mine := battle.mine
		var amount := LillomonBattle.reward(battle.foe)
		var was := mine.name()
		var grown := mine.gain(amount)
		await _say(texts.t("won") % [was, amount])
		if grown.levels > 0:
			_levels["mine"].text = texts.t("level") % mine.level
			await _say(texts.t("level_up") % [was, mine.level])
		if grown.evolved_to != "":
			_sprites["mine"].texture = load("res://assets/creatures/%s.png" % mine.species)
			_names["mine"].text = mine.name()
			await _say(texts.t("evolved") % mine.name())
			await get_tree().create_timer(pause).timeout
	else:
		await _say(texts.t("lost") % battle.mine.name())
	visible = false
	finished.emit(won, false)


func _lunge(sprite: Control, direction: float) -> void:
	var home := sprite.position
	var tween := create_tween()
	tween.tween_property(sprite, "position", home + Vector2(36 * direction, 0), 0.1)
	tween.tween_property(sprite, "position", home, 0.12)


func _shake(sprite: Control) -> void:
	var home := sprite.position
	var tween := create_tween()
	tween.tween_interval(0.25)
	for x in [10, -10, 6, -6, 0]:
		tween.tween_property(sprite, "position", home + Vector2(x, 0), 0.04)
