## The screens before the world: the title, who you are, and the choice of a first lillomon.
class_name LillomonScreens
extends Control

signal new_game
signal continued
signal hero_chosen(hero: String)
signal starter_chosen(species: String)
signal team_closed

var texts: LillomonTexts
var _holder: MarginContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false


func _open(colour: Color) -> VBoxContainer:
	for child in get_children():
		child.queue_free()
	visible = true
	var back := ColorRect.new()
	back.color = colour
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	_holder = MarginContainer.new()
	_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_holder)
	LilloSafeArea.attach(_holder)
	var centre := CenterContainer.new()
	_holder.add_child(centre)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	column.custom_minimum_size = Vector2(560, 0)
	centre.add_child(column)
	return column


func close() -> void:
	visible = false
	for child in get_children():
		child.queue_free()


func show_title(can_continue: bool) -> void:
	var column := _open(LillomonPalette.INK)
	var art := TextureRect.new()
	art.texture = load("res://assets/title/title.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(art)
	move_child(art, 1)
	var centre: CenterContainer = column.get_parent()
	centre.remove_child(column)
	centre.queue_free()
	var page := VBoxContainer.new()
	_holder.add_child(page)
	var title := LilloTheme.title(texts.t("title"), 110)
	title.add_theme_font_override("font", LilloTheme.TITLE_FONT)
	title.add_theme_color_override("font_color", LillomonPalette.PAPER)
	title.add_theme_color_override("font_outline_color", LillomonPalette.ACCENT)
	title.add_theme_constant_override("outline_size", 22)
	page.add_child(title)
	var sub := LillomonWidgets.text(texts.t("subtitle"), 34, LillomonPalette.PAPER, true)
	sub.add_theme_constant_override("outline_size", 10)
	sub.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page.add_child(sub)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(gap)
	column.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(column)
	LilloFx.pop_in(title)
	if can_continue:
		column.add_child(LilloTheme.button(texts.t("continue"), func() -> void: continued.emit(), 36, 84))
		column.add_child(LilloTheme.button(texts.t("erase"), func() -> void: new_game.emit(), 28, 64))
	else:
		column.add_child(LilloTheme.button(texts.t("new_game"), func() -> void: new_game.emit(), 36, 84))
	var beta := LillomonWidgets.text(texts.t("beta"), 22, LillomonPalette.PAPER)
	beta.add_theme_constant_override("outline_size", 8)
	beta.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	beta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(beta)


func show_heroes() -> void:
	var column := _open(LillomonPalette.SKY)
	var title := LillomonWidgets.text(texts.t("who"), 56, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	column.add_child(row)
	for hero in ["chica", "chico"]:
		var card := VBoxContainer.new()
		var face := TextureRect.new()
		face.texture = load("res://assets/portraits/%s.png" % hero)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(250, 250)
		card.add_child(face)
		card.add_child(LilloTheme.button(texts.t(hero), func() -> void: hero_chosen.emit(hero), 34, 80))
		row.add_child(card)


func show_starters() -> void:
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 12)
	var title := LillomonWidgets.text(texts.t("choose"), 46, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	column.add_child(grid)
	var about := LillomonWidgets.text(texts.t("choose_hint"), 26, LillomonPalette.MUTED)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	about.custom_minimum_size = Vector2(0, 76)
	var pick := LilloTheme.button(texts.t("pick"), func() -> void: pass, 36, 84)
	pick.disabled = true
	var chosen := {"id": ""}
	pick.pressed.connect(func() -> void:
		if chosen.id != "":
			starter_chosen.emit(chosen.id))
	var cards := {}
	for id in LillomonDex.STARTERS:
		var d := LillomonDex.species(id)
		var card := Button.new()
		card.custom_minimum_size = Vector2(270, 250)
		card.add_theme_stylebox_override("normal", LillomonWidgets.paper(8))
		card.add_theme_stylebox_override("hover", LillomonWidgets.paper(8))
		card.add_theme_stylebox_override("pressed", LillomonWidgets.paper(8))
		var inside := VBoxContainer.new()
		inside.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inside.alignment = BoxContainer.ALIGNMENT_CENTER
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(inside)
		var sprite := LillomonWidgets.creature(id, 150)
		sprite.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		inside.add_child(sprite)
		var name := LillomonWidgets.text(d.name, 30, LillomonPalette.INK, true)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inside.add_child(name)
		var chip := LillomonWidgets.element_chip(d.element, texts)
		chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		inside.add_child(chip)
		cards[id] = card
		card.pressed.connect(func() -> void:
			chosen.id = id
			about.text = texts.t("about_" + id)
			about.add_theme_color_override("font_color", LillomonPalette.INK)
			pick.disabled = false
			for other in cards:
				cards[other].modulate = Color.WHITE if other == id else Color(1, 1, 1, 0.55))
		grid.add_child(card)
	column.add_child(about)
	column.add_child(pick)


## The party, to choose who goes first, and what is in the bag.
func show_team(save: LillomonSave) -> void:
	var column := _open(LillomonPalette.PAPER)
	column.add_theme_constant_override("separation", 10)
	var title := LillomonWidgets.text(texts.t("team"), 46, LillomonPalette.ACCENT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var view := get_viewport().get_visible_rect().size
	var grid := GridContainer.new()
	grid.columns = 2 if view.x > view.y else 1
	column.custom_minimum_size.x = 560.0 * grid.columns
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for i in save.party.size():
		var row := LillomonWidgets.member(save.party[i], texts, i == 0)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.pressed.connect(func() -> void:
			save.lead_with(i)
			show_team(save))
		grid.add_child(row)
	var hint := LillomonWidgets.text(texts.t("team_hint"), 22, LillomonPalette.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(hint)
	var carried: Array = []
	for item in LillomonItems.ORDER:
		if int(save.bag.get(item, 0)) > 0:
			carried.append("%s ×%d" % [texts.t("item_" + item), save.bag[item]])
	var bag := LillomonWidgets.text("%s: %s" % [texts.t("bag"), ", ".join(carried) if not carried.is_empty() else texts.t("empty_bag")], 24)
	bag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bag.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(bag)
	column.add_child(LilloTheme.button(texts.t("back"), func() -> void: team_closed.emit(), 30, 72))
