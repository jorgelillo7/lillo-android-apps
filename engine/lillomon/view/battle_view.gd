## A fight on screen: the two creatures side by side, their bars, what happens in words, and the
## player's choices: a technique, a rest, another creature, the bag or running.
class_name LillomonBattleView
extends Control

signal finished(won: bool, ran: bool)

## Seconds each line of a fight stays up when the player does not tap it away.
var pause := NORMAL_PAUSE
## The states a fight says the meaning of the first time a saved game sees each, and the start of
## the flag that says it has.
const NEW_STATES := ["despeinado", "acorralado", "abollado"]
const TOLD_STATE := "told_state_"
## The side of the spark on a technique that reacts with the foe's state.
const SPARK := 26.0
## The size a technique's name is written at on its button, and the width it has there at its
## narrowest: three buttons side by side, between the breath it costs and the mark at the other end.
const TECHNIQUE_FONT := 28
const TECHNIQUE_ROOM := 230.0
## How tall a button of the fight is, upright and sideways: a whole finger.
const ROW := 84
const ROW_WIDE := 72
## Seconds a press is kept on a technique before its card opens.
const HOLD := 0.45
const HELD := &"held"
const PICKED := &"picked"
## Below this width a sideways screen is cramped, such as a handheld's near-square second screen
## (800 across): the boxes share it and a technique's name is written smaller, in less room.
const WIDE_ROOM := 1000.0
const TECHNIQUE_FONT_CRAMPED := 21
const TECHNIQUE_ROOM_CRAMPED := 140.0
## Below this width, with the choices side by side, the ranks take a low row of their own over the
## techniques, and a technique's name keeps clear of its cost.
const RANK_ROW := 800.0
const RANK_LOW := 52
const COST_ROOM := 56
## The least height the upright fight needs, its buttons one over another.
const UPRIGHT_TALL := 1130.0
const NORMAL_PAUSE := 1.1
## How many of the screen's measures one pixel of a creature covers; the backdrop and the attacks
## are drawn in the same grain. SPRITE is a creature picture's side in its own pixels.
const PIXEL := 4
const SPRITE := 64
## A creature's fighting poses, in the order of its strip in assets/creatures/poses/.
enum {REST = -1, WINDUP, STRIKE, HURT}
## How far back, up the screen, the foe stands on an upright screen.
const FOE_BACK := 96.0
## How wide a creature's box is on a sideways screen.
const WIDE_BOX := 470.0
## What half a sideways screen keeps free around a status box.
const CARD_MARGIN := 60.0
## What half a cramped sideways screen keeps free beside a status box.
const CARD_GAP := 24.0
const CARD_PAD := 8
## How far under the status boxes the middle of a flying attack stays, sideways.
const ARC_CLEAR := 70.0
const FAST_PAUSE := 0.6
## Seconds a line is up before a tap may send it on, so one tap does not eat two lines.
const TAP_AFTER := 0.18

var texts: LillomonTexts
var battle: LillomonBattle
var _backdrop: LillomonBackdrop
## The fight from top to bottom: the creatures, the words and the buttons.
var _column: VBoxContainer
## Which picture is behind the fight: "campo", "humedal", "barro" or "estacion".
var scene := "campo"
## True for a fight under a night sky: the backdrop is dimmed to it.
var night := false
const NIGHT_TINT := Color(0.5, 0.56, 0.86)
## True for the dead of night: the backdrop is dimmed further.
var deep_night := false
const DEEP_NIGHT_TINT := Color(0.26, 0.3, 0.58)
## True for a night with stars over the fight: they are drawn on the sky of the backdrop and
## nowhere else.
var starry := false
var _stars: Control
var _heights := {}
const STARS := 90
const STAR_SKY := 0.6
## How much larger than any other a legendary is drawn: a whole number of the screen's measures a pixel.
const LEGEND_SCALE := 1.5
const LEGEND_SCALE_TALL := 1.25
const LEGEND_TALL := 54
## How much a legendary's bright parts breathe, and its entrance: how long it is a shadow coming
## out of the dark, how long it stays one, and how long the light takes.
const LEGEND_GLOW := 0.45
const LEGEND_SHADOW := 0.6
const LEGEND_HELD := 0.5
const LEGEND_LIGHT := 0.45
const LEGEND_DARK := 0.62
const LEGEND_PIVOT := 0.8
## The same for an Old One, whose picture fills its frame from side to side: as near the edge as leaves it whole.
const OLD_PIVOT := 0.6
## The figure (assets/actors) of whoever brings the foes; "" for a wild creature.
var trainer := ""
## How wide a figure of one person is for its height; a wider picture holds more than one.
const ONE_WIDE := 0.6
## How far a picture of two moves aside, up on an upright screen and down on a sideways one.
const PAIR_ASIDE := 18.0
const PAIR_HIGHER := 64.0
const PAIR_LOWER := 20.0
## foe -> the id of whoever calls it out, when the foes are brought by more than one: their
## `_sends` lines are said in turn as each comes out.
var callers := {}
var _called := 0
## Pixels of the screen for each of the walking sheet's, when that stands in for the trainer's figure.
const TRAINER_PIXEL := 6
## How tall a trainer's figure stands.
const TRAINER_TALL := 320.0
## The width round the middle of a trainer, head and chest, that a status box never covers.
const TRAINER_CLEAR := 150.0
## A figure wider than this is two people side by side, with a head near each edge: the foe's box
## on a sideways screen ends before the whole of it.
const TRAINER_PAIR := 290.0
## The space between two things that must not touch, sideways.
const APART := 8.0
const ARENA_GAP := 16
## who ("mine"/"foe") -> {name, level, chips, stages, bar, sprite}
var _sides := {}
var _aliento: ProgressBar
var _aliento_text: Label
var _xp: ProgressBar
var _message: Label
var _menu: VBoxContainer
var _overlay: Control
var _busy := false
## The creature drawn on each side.
var _shown := {}
## True once a long press has opened a card: the release that follows chooses nothing.
var _held := false
## The highest rank the player wants to use this turn.
var _rank_cap := 2
var _tapped := false
## The mark that says a tap sends the line on.
var _more: Label
## Species the player had met before this fight: their element is told on the buttons.
var _foe_aliento: ProgressBar
var _team_count: HBoxContainer
var _built_wide := false
## Where things go across a sideways screen (see wide_seats).
var _seats := {}
## The phone was turned in the middle of a turn: lay out again when it ends.
var _stale := false
var known := {}
## The saved game's flags: the tips already given are marked here.
var told := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	get_viewport().size_changed.connect(_turned)


## A turned phone: the fight is laid out again for the new shape, once the turn in play is over.
func _turned() -> void:
	if not visible or battle == null or _wide() == _built_wide:
		return
	if _busy or battle.over():
		_stale = true
		return
	_stale = false
	var words := _message.text if is_instance_valid(_message) else ""
	_build(words)
	_ground()
	if battle.yielded != null:
		_message.text = texts.t("offer_ask")
	elif battle.must_switch:
		_open_team(true)


## Starts `fight`; `opening` is said first. The creatures come in after `entering` seconds, the
## time a transition takes to uncover the screen. Await `finished`.
func start(fight: LillomonBattle, opening: String, entering := 0.0) -> void:
	battle = fight
	_shown = {}
	_busy = false
	_stale = false
	_build(opening)
	_enter(entering)
	_tip_after(opening)


## Lays the fight out for the screen as it is now, with `words` in its box.
func _build(words: String) -> void:
	_built_wide = _wide()
	_overlay = null
	for child in get_children():
		child.queue_free()
	visible = true
	_backdrop = LillomonBackdrop.new(scene, PIXEL)
	_backdrop.modulate = (DEEP_NIGHT_TINT if deep_night else NIGHT_TINT) if night else Color.WHITE
	add_child(_backdrop)
	_stars = null
	if starry:
		_stars = Control.new()
		_stars.name = "Stars"
		_stars.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stars.draw.connect(_draw_stars.bind(_stars))
		add_child(_stars)
	LillomonEffects.canvas(self, PIXEL)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	LilloSafeArea.attach(margin)
	_seats = wide_seats(get_viewport().get_visible_rect().size.x, margin.get_theme_constant("margin_left"),
		margin.get_theme_constant("margin_right"), _trainer_size().x) if _wide() else {}
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6 if _wide() else 10)
	margin.add_child(column)
	_column = column
	for side: Dictionary in _sides.values():
		if side.has("acting") and side.acting.is_valid():
			side.acting.kill()
	_sides = {}
	var arena := HBoxContainer.new()
	arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena.alignment = BoxContainer.ALIGNMENT_CENTER
	arena.add_theme_constant_override("separation", ARENA_GAP)
	column.add_child(arena)
	arena.add_child(_side("mine"))
	arena.add_child(_side("foe"))
	var panel := LillomonWidgets.panel(8 if _wide() else 18)
	panel.custom_minimum_size = Vector2(0, 56 if _wide() else 100)
	column.add_child(panel)
	var line := HBoxContainer.new()
	panel.add_child(line)
	_message = LillomonWidgets.text(words, 26 if _narrow() else 30)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(_message)
	panel.item_rect_changed.connect(_base)
	panel.minimum_size_changed.connect(_fit_boxes)
	_more = LillomonWidgets.text("▼", 24, LillomonPalette.MUTED)
	_more.size_flags_vertical = Control.SIZE_SHRINK_END
	_more.modulate.a = 0.0
	line.add_child(_more)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 6 if _wide() else 10)
	_menu.minimum_size_changed.connect(_fit_boxes)
	column.add_child(_menu)
	_refresh("mine")
	_refresh("foe")
	_fill_menu()


## Follows a fight's opening line with the tip its first turn calls for, unless the player has moved on.
func _tip_after(opening: String) -> void:
	var fight := battle
	await get_tree().create_timer(maxf(pause, 1.2) + 1.0).timeout
	if battle == fight and not _busy and _message.text == opening and not battle.over():
		var tip := _breathless()
		if tip == "":
			tip = _tip()
		if tip != "":
			_message.text = tip


## The creature on screen on `who`'s side. The fight works a whole turn out before it is told, so
## while a turn is being told this may no longer be the one the fight has there.
func _monster(who: String) -> LillomonMonster:
	return _shown.get(who, battle.mine if who == "mine" else battle.foe)


func _side(who: String) -> Control:
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# A sideways screen is short: the creature's empty top rows may sit under its box.
	side.add_theme_constant_override("separation", -20 if _wide() else 0)
	var box := LillomonWidgets.panel(CARD_PAD if _wide() else 12)
	box.clip_contents = true
	var inside := VBoxContainer.new()
	box.add_child(inside)
	var top := HBoxContainer.new()
	inside.add_child(top)
	var name := LillomonWidgets.text("", 28, LillomonPalette.INK, true)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.clip_text = true
	top.add_child(name)
	var level := LillomonWidgets.text("", 24, LillomonPalette.MUTED)
	top.add_child(level)
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 6)
	chips.add_theme_constant_override("v_separation", 4)
	# Sideways the box is one line and the bars, and no wider than it needs: it stays above the heads.
	if _wide():
		box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		box.z_index = 2
		box.custom_minimum_size.x = _seats[who]
		top.add_child(chips)
		top.move_child(chips, 1)
		top.add_theme_constant_override("separation", 8)
		name.size_flags_horizontal = Control.SIZE_FILL
		name.clip_text = false
	else:
		inside.add_child(chips)
	var stages := HFlowContainer.new()
	stages.add_theme_constant_override("h_separation", 6)
	stages.add_theme_constant_override("v_separation", 4)
	stages.visible = false
	inside.add_child(stages)
	var bar := LillomonWidgets.bar(LillomonPalette.HP)
	inside.add_child(bar)
	if who == "foe":
		_foe_aliento = LillomonWidgets.bar(LillomonPalette.ALIENTO, 6)
		inside.add_child(_foe_aliento)
		_team_count = HBoxContainer.new()
		_team_count.add_theme_constant_override("separation", 5)
		_team_count.visible = trainer != ""
		inside.add_child(_team_count)
	if who == "mine":
		_aliento = LillomonWidgets.bar(LillomonPalette.ALIENTO, 10)
		inside.add_child(_aliento)
		var breath := HBoxContainer.new()
		breath.add_theme_constant_override("separation", 6)
		if _wide():
			top.add_child(breath)
			top.move_child(breath, 2)
		else:
			inside.add_child(breath)
		breath.add_child(LillomonWidgets.breath_mark(LillomonPalette.MUTED, 2))
		_aliento_text = LillomonWidgets.text("", 20, LillomonPalette.MUTED)
		breath.add_child(_aliento_text)
		_xp = LillomonWidgets.bar(LillomonPalette.XP, 6)
		inside.add_child(_xp)
	var seat := Control.new()
	if _wide():
		# The box hangs from its seat, whose height is what the screen can spare (_fit_boxes). The
		# foe's hangs further left than its half of the screen, to leave the trainer in sight.
		seat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seat.z_index = 2
		seat.add_child(box)
		box.position.x = -_seats.pull if who == "foe" else 0.0
		box.minimum_size_changed.connect(_fit_boxes)
		side.add_child(seat)
	else:
		side.add_child(box)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(gap)
	var tall := float(SPRITE * PIXEL)
	var sprite := LillomonWidgets.creature(_monster(who).species, tall, who == "mine")
	sprite.pivot_offset = Vector2(tall / 2.0, tall)
	LillomonEffects.flashing(sprite)
	sprite.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sprite.z_index = 1
	side.add_child(sprite)
	# A container gives its children back their plain size each time it lays them out.
	side.sort_children.connect(func() -> void: sprite.scale = _full(who))
	var pose := TextureRect.new()
	pose.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pose.stretch_mode = TextureRect.STRETCH_SCALE
	pose.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pose.flip_h = who == "mine"
	pose.use_parent_material = true
	pose.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pose.visible = false
	sprite.add_child(pose)
	var shadow := TextureRect.new()
	shadow.texture = preload("res://assets/battle/stand.png")
	shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow.stretch_mode = TextureRect.STRETCH_SCALE
	shadow.size = Vector2(tall, 20.0 * PIXEL)
	shadow.show_behind_parent = true
	var spot := Control.new()
	spot.custom_minimum_size = Vector2(shadow.size.x, shadow.size.y * 0.45)
	spot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	shadow.position.y = -shadow.size.y * 0.55
	spot.add_child(shadow)
	side.add_child(spot)
	if who == "foe" and trainer != "":
		var figure := _trainer_figure(tall)
		spot.add_child(figure)
		if not _wide():
			var resting := figure.position.y
			var clear := func() -> void: _clear_of_box(figure, resting)
			box.item_rect_changed.connect(clear)
			spot.item_rect_changed.connect(clear)
	if who == "foe" and not _wide():
		var back := Control.new()
		back.custom_minimum_size.y = FOE_BACK
		side.add_child(back)
	_sides[who] = {"name": name, "level": level, "chips": chips, "stages": stages, "bar": bar, "sprite": sprite, "pose": pose,
		"top": top, "inside": inside, "box": box, "seat": seat, "spot": spot}
	return side


## Sideways, gives each status box the height the words and the buttons leave free above the
## creatures. A box with more chips than that hangs over its creature's head, and the buttons stay
## whole on the screen.
func _fit_boxes() -> void:
	if not _built_wide or _sides.size() < 2 or not is_instance_valid(_column):
		return
	var margin: MarginContainer = _column.get_parent()
	var free := get_viewport().get_visible_rect().size.y - margin.get_theme_constant("margin_top") - margin.get_theme_constant("margin_bottom")
	for i in range(1, _column.get_child_count()):
		free -= (_column.get_child(i) as Control).get_combined_minimum_size().y + _column.get_theme_constant("separation")
	for who: String in _sides:
		var side: Dictionary = _sides[who]
		var box: PanelContainer = side.box
		box.size = box.get_combined_minimum_size()
		var apart: int = (side.seat.get_parent() as VBoxContainer).get_theme_constant("separation")
		var below: float = side.sprite.get_combined_minimum_size().y + side.spot.get_combined_minimum_size().y + 3.0 * apart
		side.seat.custom_minimum_size = Vector2(box.size.x + box.position.x, clampf(free - below, 0.0, box.size.y))


## The trainer, standing behind their creature: their picture for fights (assets/trainers) when
## one is drawn, else the front frame of their walking sheet.
func _trainer_figure(tall: float) -> TextureRect:
	var figure := TextureRect.new()
	var drawn := "res://assets/trainers/%s.png" % trainer
	if ResourceLoader.exists(drawn):
		figure.texture = load(drawn)
	else:
		var frame := AtlasTexture.new()
		frame.atlas = load("res://assets/actors/%s.png" % trainer)
		frame.region = Rect2(Vector2.ZERO, LillomonWorld.frame_of(frame.atlas))
		figure.texture = frame
	figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	figure.size = _trainer_size()
	figure.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	figure.stretch_mode = TextureRect.STRETCH_SCALE
	# Centred on one spot, so a wide figure's head is as clear of the creature as a narrow one's.
	var left: float = (_seats.trainer if _wide() else tall - 26.0) - figure.size.x / 2.0
	var spare := maxf(0.0, figure.size.x - figure.size.y * ONE_WIDE)
	var lift := 0.0
	if spare > 0.0:
		# A picture of two: upright it keeps clear of the right edge and stands higher, over the
		# creature in front; sideways it stands lower, under the foe's card.
		left -= PAIR_ASIDE if _wide() else spare / 2.0 + PAIR_ASIDE
		lift = -PAIR_LOWER if _wide() else PAIR_HIGHER
	figure.position = Vector2(left, -tall * (0.28 if _wide() else 0.4) - figure.size.y - lift)
	figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return figure


## Upright, moves the trainer's `figure` down from `resting` where it would reach the foe's box (a
## 16:10 screen), so the box is always whole.
func _clear_of_box(figure: TextureRect, resting: float) -> void:
	var foe: Dictionary = _sides.get("foe", {})
	if foe.is_empty() or not is_instance_valid(foe.box) or figure.get_parent() != foe.spot:
		return
	var free: float = foe.box.position.y + foe.box.size.y + APART - foe.spot.position.y
	figure.position.y = maxf(resting, free)


## The size the trainer's figure is drawn at, nothing for a wild fight.
func _trainer_size() -> Vector2:
	if trainer == "":
		return Vector2.ZERO
	var drawn := "res://assets/trainers/%s.png" % trainer
	if ResourceLoader.exists(drawn):
		var art: Vector2 = load(drawn).get_size()
		return art * TRAINER_TALL / art.y
	return Vector2(LillomonWorld.frame_of(load("res://assets/actors/%s.png" % trainer))) * TRAINER_PIXEL / LillomonTiles.GRAIN


## Where things go across a screen `wide` on its side, with `left` and `right` kept clear at its
## ends: the width of each status box ("mine", "foe"), how far left of its half the foe's starts
## ("pull") and the middle of a trainer `figure` wide, from the left of their creature ("trainer").
## The trainer stands whole on the screen, and the foe's box ends before their head and chest, or
## before the whole figure when it is a pair.
static func wide_seats(wide: float, left: float, right: float, figure: float) -> Dictionary:
	var half := wide / 2.0 - CARD_GAP
	var seats := {"mine": minf(WIDE_BOX, half), "foe": minf(WIDE_BOX, half), "pull": 0.0, "trainer": 0.0, "mine_most": wide / 2.0 - CARD_MARGIN, "foe_most": wide / 2.0 - CARD_MARGIN}
	if figure == 0.0:
		return seats
	var side := (wide - left - right - ARENA_GAP) / 2.0
	var foe_side := left + side + ARENA_GAP
	var creature := foe_side + (side - SPRITE * PIXEL) / 2.0
	var middle := minf(creature + SPRITE * PIXEL + 60.0, wide - APART - figure / 2.0)
	seats.trainer = middle - creature
	var end := middle - (figure if figure > TRAINER_PAIR else minf(figure, TRAINER_CLEAR)) / 2.0 - APART
	# Both boxes share what is left of the trainer; the player's has more to tell.
	seats.foe = minf(WIDE_BOX, (end - left - APART) * 0.46)
	seats.pull = foe_side - (end - seats.foe)
	seats.mine_most = end - seats.foe - APART - left
	seats.mine = minf(seats.mine, seats.mine_most)
	seats.foe_most = seats.foe
	return seats


## One square for each of the trainer's creatures, dark while it stands.
func _count_team() -> void:
	for old in _team_count.get_children():
		old.queue_free()
	for m: LillomonMonster in battle.foes:
		var square := ColorRect.new()
		square.custom_minimum_size = Vector2(14, 14)
		square.color = Color(LillomonPalette.MUTED, 0.35) if m.fainted() else LillomonPalette.ACCENT
		_team_count.add_child(square)


## The picture of `species` on `who`'s side, or its strip of poses (`folder` "poses/"): the
## player's creature is seen from behind when its back is drawn (tools/art/backs.py).
func _art(who: String, species: String, folder: String) -> String:
	var back := "res://assets/creatures/back/%s%s.png" % [folder, species]
	if who == "mine" and ResourceLoader.exists("res://assets/creatures/back/%s.png" % species) and ResourceLoader.exists(back):
		return back
	return "res://assets/creatures/%s%s.png" % [folder, species]


## Stars over the backdrop's sky: each falls on a pixel of the picture, and is drawn only where
## that pixel is sky.
func _draw_stars(stars: Control) -> void:
	var image := _backdrop.picture.get_image()
	var where := _backdrop.where(stars.size)
	var grain := where.size.x / image.get_width()
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	for i in STARS:
		var on := Vector2i(dice.randi() % image.get_width(), int(dice.randf() * image.get_height() * STAR_SKY))
		var shine := 0.55 + 0.45 * dice.randf()
		var sky := image.get_pixelv(on)
		if sky.b > sky.r + 0.08 and sky.b >= sky.g:
			stars.draw_rect(Rect2(where.position + Vector2(on) * grain, Vector2(grain, grain)), Color(1.0, 0.97, 0.8, shine))


## The size `who`'s creature is drawn at when it stands still: one that towers is larger than the
## rest, a little less so on a sideways screen when its picture is tall, to stay under its card.
## The player's legendary gives way to one it faces, so the two do not overlap.
func _full(who: String) -> Vector2:
	var species: String = _monster(who).species
	if not LillomonBestiary.towers(species):
		return Vector2.ONE
	if LillomonBestiary.legendary(species):
		# Drawn on a grid half as large again: at this size its pixels are everybody's.
		var crowded: bool = who == "mine" and LillomonBestiary.legendary(_monster("foe").species)
		return Vector2.ONE * (LEGEND_SCALE_TALL if _wide() or crowded else LEGEND_SCALE)
	var tall: bool = _wide() and _tall(species)
	return Vector2.ONE * (LEGEND_SCALE_TALL if tall else LEGEND_SCALE)


func _tall(species: String) -> bool:
	if not _heights.has(species):
		var picture: Texture2D = load("res://assets/creatures/%s.png" % species)
		_heights[species] = picture.get_image().get_used_rect().size.y * SPRITE / float(picture.get_height())
	return _heights[species] > LEGEND_TALL


## Shows `who`'s creature as it is now: its picture, name, level, bars and what ails it.
func _refresh(who: String) -> void:
	_shown[who] = battle.mine if who == "mine" else battle.foe
	var m := _monster(who)
	var side: Dictionary = _sides[who]
	if who == "foe" and trainer != "":
		_count_team()
	side.name.text = m.name()
	side.level.text = texts.t("level") % m.level
	side.sprite.texture = LillomonWidgets.grounded(_art(who, m.species, ""))
	side.sprite.modulate = Color.WHITE
	side.sprite.scale = _full(who)
	# One that towers grows away from the edge of the screen, not past it.
	var away := LEGEND_PIVOT if LillomonBestiary.legendary(m.species) else OLD_PIVOT if LillomonBestiary.towers(m.species) else 0.5
	var from_edge := away if who == "foe" else 1.0 - away
	side.sprite.pivot_offset.x = SPRITE * PIXEL * from_edge
	LillomonEffects.glowing(side.sprite, LEGEND_GLOW if LillomonBestiary.legendary(m.species) else 0.0)
	LillomonEffects.aura(side.sprite, "" if _hurried() else m.species, float(SPRITE * PIXEL), PIXEL / _full(who).x)
	pose(who, REST)
	side.bar.max_value = m.max_hp()
	side.bar.value = m.hp
	_colour_bar(side.bar)
	_breathe(who)
	if _sides.has("mine") and _sides.has("foe"):
		_show_aliento()
	_show_chips(who)
	if who == "mine":
		_xp.max_value = m.xp_to_next()
		_xp.value = m.xp


func _show_chips(who: String) -> void:
	var m := _monster(who)
	var chips: HFlowContainer = _sides[who].chips
	for child in chips.get_children():
		chips.remove_child(child)
		child.queue_free()
	for element: String in m.elements():
		chips.add_child(LillomonWidgets.element_chip(element, texts))
	chips.add_child(LillomonWidgets.temper_chip(m.temperament, texts, m.elements().size() > 1, battle.in_hour == m.temperament))
	var edge := LillomonElements.temper(m.temperament, _monster("foe" if who == "mine" else "mine").temperament)
	if edge != 1.0:
		chips.add_child(LillomonWidgets.arrow(edge > 1.0, LillomonPalette.HP if edge > 1.0 else LillomonPalette.HP_LOW, 22))
	if m.state != "":
		chips.add_child(LillomonWidgets.chip(texts.t("state_" + m.state).capitalize(), LillomonPalette.STATE[m.state]))
	if m.primed:
		chips.add_child(LillomonWidgets.chip(texts.t("primed"), LillomonPalette.BUTTON))
	if battle.last_awake(m):
		chips.add_child(LillomonWidgets.chip(texts.t("last_awake"), LillomonPalette.STATE.asustado))
	if who == "foe" and battle.calls and battle.called != "" and m == battle.foe and not m.fainted():
		var call_chip := LillomonWidgets.chip(texts.t("calls") % called_label(), LillomonPalette.INK)
		call_chip.name = "Called"
		chips.add_child(call_chip)
	if who == "foe" and battle.rush:
		chips.add_child(LillomonWidgets.chip(texts.t("trastienda_subidon"), LillomonPalette.GOLD))
	_place_chips(who)
	var stages: HFlowContainer = _sides[who].stages
	for child in stages.get_children():
		stages.remove_child(child)
		child.queue_free()
	for stat: String in m.stages:
		var by := int(m.stages[stat])
		if by != 0:
			var moved := roundi((LillomonMonster.stage_factor(by) - 1.0) * 100.0)
			stages.add_child(LillomonWidgets.chip("%s %s%d%%" % [texts.t("stat_short_" + stat), "+" if by > 0 else "−", absi(moved)],
				LillomonPalette.BUTTON if by > 0 else LillomonPalette.ACCENT))
	stages.visible = stages.get_child_count() > 0 and m.stages.values().any(func(by: int) -> bool: return by != 0)


## Sideways the chips share the box's first line while they fit in half the screen beside the
## name; past that they take a line of their own and wrap there. Upright they always wrap.
func _place_chips(who: String) -> void:
	if not _built_wide:
		return
	var chips: HFlowContainer = _sides[who].chips
	var top: HBoxContainer = _sides[who].top
	var inside: VBoxContainer = _sides[who].inside
	var across := 0.0
	for chip: Control in chips.get_children():
		across += chip.get_combined_minimum_size().x + 6.0
	chips.custom_minimum_size.x = 0.0
	if chips.get_parent() != null:
		chips.get_parent().remove_child(chips)
	var others := top.get_combined_minimum_size().x + 8.0
	if others + across + 2.0 * CARD_PAD <= _seats[who + "_most"]:
		chips.custom_minimum_size.x = across
		chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(chips)
		top.move_child(chips, 1)
	else:
		chips.size_flags_horizontal = Control.SIZE_FILL
		inside.add_child(chips)
		inside.move_child(chips, 1)


## Keeps `who`'s creature gently swelling and settling on its feet, the two out of step.
func _breathe(who: String) -> void:
	var side: Dictionary = _sides[who]
	if side.get("breath") != null:
		side.breath.kill()
	if _hurried():
		return
	var sprite: Control = side.sprite
	var breath := sprite.create_tween().set_loops()
	breath.tween_interval(0.0 if who == "mine" else 0.4)
	breath.tween_property(sprite, "scale", Vector2(1.02, 0.97) * _full(who), 0.9).set_trans(Tween.TRANS_SINE)
	breath.tween_property(sprite, "scale", _full(who), 0.9).set_trans(Tween.TRANS_SINE)
	side.breath = breath


## Shows `who`'s creature in one of its fighting poses, or back at REST. A creature with no
## poses drawn keeps its picture.
func pose(who: String, frame: int) -> void:
	var side: Dictionary = _sides[who]
	if side.has("acting") and side.acting.is_valid():
		side.acting.kill()
	var path := _art(who, _monster(who).species, "poses/")
	if frame == REST or not ResourceLoader.exists(path):
		side.pose.visible = false
		side.sprite.self_modulate.a = 1.0
		return
	var strip: Texture2D = load(path)
	var cell := Vector2(strip.get_width() / 3.0, strip.get_height())
	var cut := AtlasTexture.new()
	cut.atlas = strip
	cut.region = Rect2(cell.x * frame, 0, cell.x, cell.y)
	side.pose.texture = cut
	# A pose is drawn in its picture's own pixels: a picture on a larger grid has smaller ones.
	var tall := float(SPRITE * PIXEL)
	var still: Texture2D = load(_art(who, _monster(who).species, ""))
	side.pose.size = cell * tall / still.get_width()
	side.pose.position = Vector2((tall - side.pose.size.x) / 2.0, tall - side.pose.size.y)
	side.pose.visible = true
	side.sprite.self_modulate.a = 0.0


## Plays `who`'s poses one after another: `steps` are [pose, seconds] pairs, then it rests. A
## Callable in place of a pose is called at that point.
func _act(who: String, steps: Array, rests := true) -> void:
	pose(who, REST)
	var acting := create_tween()
	_sides[who].acting = acting
	for step in steps:
		if step[0] is Callable:
			acting.tween_callback(step[0])
		else:
			acting.tween_callback(_show_pose.bind(who, step[0]))
		acting.tween_interval(step[1] * (0.5 if _hurried() else 1.0))
	if rests:
		acting.tween_callback(_show_pose.bind(who, REST))


func _show_pose(who: String, frame: int) -> void:
	var acting: Tween = _sides[who].get("acting")
	_sides[who].erase("acting")
	pose(who, frame)
	if acting != null:
		_sides[who].acting = acting


func _colour_bar(bar: ProgressBar) -> void:
	bar.get_theme_stylebox("fill").bg_color = LillomonPalette.HP if bar.value > bar.max_value * 0.3 else LillomonPalette.HP_LOW


## The two creatures come in from the sides.
## Puts the backdrop's ground under the creatures' feet, once they are laid out.
func _ground() -> void:
	await get_tree().process_frame
	var mine: Control = _sides["mine"].sprite
	var foe: Control = _sides["foe"].sprite
	_backdrop.far = foe.global_position.y - global_position.y + foe.size.y
	_backdrop.feet = mine.global_position.y - global_position.y + mine.size.y
	if _stars != null:
		_stars.queue_redraw()
	_base()


## Keeps the backdrop's base under the message box, whose height changes with its words.
func _base() -> void:
	if is_instance_valid(_message) and is_instance_valid(_backdrop):
		_backdrop.base = _message.global_position.y - global_position.y - (14.0 if _wide() else 26.0)


func _enter(after := 0.0) -> void:
	var fight := battle
	var sprites: Array[Control] = []
	for who in _sides:
		sprites.append(_sides[who].sprite)
		if after > 0.0:
			_sides[who].sprite.modulate.a = 0.0
	await _ground()
	if after > 0.0:
		await get_tree().create_timer(after).timeout
	for sprite in sprites:
		if not is_instance_valid(sprite) or battle != fight:
			return
		sprite.modulate.a = 1.0
	for who in _sides:
		if who == "foe" and battle.wild and LillomonBestiary.legendary(battle.foe.species) and not _hurried():
			_dawn(who)
		else:
			_slide_in(who)


## A legendary's entrance: the screen darkens, its shadow comes out of the dark, and the light finds it.
func _dawn(who: String) -> void:
	var sprite: Control = _sides[who].sprite
	var dark := ColorRect.new()
	dark.color = Color(0.02, 0.02, 0.08, 0.0)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dark)
	sprite.modulate = Color(0, 0, 0, 0)
	var dawn := sprite.create_tween()
	dawn.tween_property(dark, "color:a", LEGEND_DARK, 0.3)
	dawn.tween_property(sprite, "modulate", Color(0, 0, 0, 1), LEGEND_SHADOW)
	dawn.tween_interval(LEGEND_HELD)
	dawn.tween_callback(func() -> void:
		LillomonSound.play("strong")
		LillomonEffects.hit_flash(sprite))
	dawn.tween_property(sprite, "modulate", Color.WHITE, LEGEND_LIGHT)
	dawn.parallel().tween_property(dark, "color:a", 0.0, LEGEND_LIGHT)
	dawn.tween_callback(dark.queue_free)


func _slide_in(who: String) -> void:
	var sprite: Control = _sides[who].sprite
	var home := sprite.position
	sprite.position.x += -500.0 if who == "mine" else 500.0
	create_tween().tween_property(sprite, "position", home, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The middle of `who`'s creature, in this screen's coordinates.
func _centre(who: String) -> Vector2:
	var sprite: Control = _sides[who].sprite
	return sprite.global_position - global_position + sprite.size / 2.0


## True when the fight is being played at test speed: effects are not waited for.
## The front picture of `species`, for the wave of its signature.
static func face(species: String) -> Texture2D:
	return load("res://assets/creatures/%s.png" % species)


## The height an attack's arc stays under: sideways, clear of both status boxes; upright, none.
func arc_ceiling() -> float:
	if not _built_wide:
		return -INF
	var under := 0.0
	for who: String in _sides:
		under = maxf(under, (_sides[who].box as Control).get_global_rect().end.y - global_position.y)
	return under + ARC_CLEAR


func _hurried() -> bool:
	return pause < 0.05


## True when the choices go side by side: on a screen wider than tall, or too short for them one over
## another (an unfolded foldable upright).
func _wide() -> bool:
	var view := get_viewport().get_visible_rect().size
	return view.x > view.y or view.y < UPRIGHT_TALL


## True when the choices go side by side with less than WIDE_ROOM across.
func _cramped() -> bool:
	return _wide() and get_viewport().get_visible_rect().size.x < WIDE_ROOM


## True when the choices go side by side on a screen no wider than a phone upright.
func _narrow() -> bool:
	return _wide() and get_viewport().get_visible_rect().size.x < RANK_ROW


func _show_aliento() -> void:
	var mine := _monster("mine")
	_aliento.max_value = mine.max_aliento()
	_aliento.value = mine.aliento
	_aliento_text.text = "%s %d/%d" % [texts.t("aliento"), mine.aliento, mine.max_aliento()]
	_foe_aliento.max_value = _monster("foe").max_aliento()
	_foe_aliento.value = _monster("foe").aliento


func _fill_menu() -> void:
	for child in _menu.get_children():
		child.queue_free()
	if battle.yielded != null:
		_fill_offer()
		return
	var mine := battle.mine
	var narrow := _narrow()
	var ranks := HBoxContainer.new()
	ranks.alignment = BoxContainer.ALIGNMENT_CENTER
	ranks.add_theme_constant_override("separation", 8)
	if mine.rank() > 0:
		if not _wide() or narrow:
			_menu.add_child(ranks)
		var rank_name := LillomonWidgets.text(texts.t("rank"), 22, Color.WHITE, true)
		rank_name.add_theme_constant_override("outline_size", 8)
		rank_name.add_theme_color_override("font_outline_color", LillomonPalette.INK)
		ranks.add_child(rank_name)
		for r in mine.rank() + 1:
			var pick := LillomonWidgets.button(str(r + 1), func() -> void:
				_rank_cap = r
				_fill_menu(), 30, RANK_LOW if narrow else (ROW_WIDE if _wide() else 64))
			pick.custom_minimum_size.x = 84
			if r == mini(_rank_cap, mine.rank()):
				pick.set_meta(PICKED, true)
				for state in ["normal", "hover", "pressed"]:
					pick.add_theme_stylebox_override(state, LillomonWidgets.paper(4))
				for state in ["font_color", "font_hover_color", "font_pressed_color"]:
					pick.add_theme_color_override(state, LillomonPalette.INK)
				pick.add_theme_constant_override("outline_size", 0)
			ranks.add_child(pick)
	var grid := GridContainer.new()
	grid.columns = LillomonTechniques.KNOWN if _wide() else 1
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_menu.add_child(grid)
	for t in mine.techniques():
		var r := LillomonBattle.best_rank(mine, t, _rank_cap)
		var shown := r if r >= 0 else 0
		var b := LillomonWidgets.button(LillomonTechniques.label(t, shown, texts.language), func() -> void:
			if _held:
				_held = false
				return
			_choose(LillomonBattle.at(t, _rank_cap)), TECHNIQUE_FONT_CRAMPED if _cramped() else TECHNIQUE_FONT, ROW_WIDE if _wide() else ROW)
		_opens_its_card_when_held(b, t)
		var cost := LillomonWidgets.breath_cost(LillomonBattle.cost(mine, t, shown))
		cost.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
		cost.position = Vector2(14, -18)
		b.add_child(cost)
		if LillomonTechniques.hits(t):
			var hint: Control
			var effect := float(LillomonElements.reads(LillomonElements.against(LillomonTechniques.element(t), battle.foe.elements()))) + 1.0
			if not known.has(battle.foe.species):
				hint = LillomonWidgets.text("?", 22, Color.WHITE, true)
			elif effect != 1.0:
				hint = LillomonWidgets.arrow(effect > 1.0, LillomonPalette.HP if effect > 1.0 else LillomonPalette.HP_LOW, 24)
			if hint != null:
				hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
				hint.position.x -= 34
				hint.position.y -= 14
				b.add_child(hint)
			if LillomonTechniques.reacts(LillomonTechniques.element(t), battle.foe.state):
				var spark := LillomonEffects.spark_mark(SPARK, LillomonPalette.XP)
				spark.name = "Spark"
				spark.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
				spark.position += Vector2(-SPARK - 4.0, 2.0)
				b.add_child(spark)
		var colour: Color = LillomonPalette.ELEMENT[LillomonTechniques.element(t)]
		b.add_theme_stylebox_override("normal", LilloTheme.box(colour, colour.darkened(0.35), false, LillomonWidgets.CORNER))
		b.add_theme_stylebox_override("hover", LilloTheme.box(colour, colour.darkened(0.35), false, LillomonWidgets.CORNER))
		b.add_theme_stylebox_override("pressed", LilloTheme.box(colour.darkened(0.15), colour.darkened(0.45), true, LillomonWidgets.CORNER))
		if narrow:
			for state in ["normal", "hover", "pressed"]:
				b.get_theme_stylebox(state).content_margin_left = COST_ROOM
		b.disabled = not LillomonBattle.can_use(mine, t)
		b.set_meta(LillomonKeys.LEAD, true)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(b)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_menu.add_child(row)
	if ranks.get_child_count() > 0 and ranks.get_parent() == null:
		row.add_child(ranks)
	var actions := [[texts.t("rest"), func() -> void: _choose(LillomonTechniques.REST), true],
		[texts.t("team"), _open_team_or_say_why, battle.party.size() > 1],
		[texts.t("bag"), _open_bag, not _carried().is_empty()],
		[texts.t("run"), _run, battle.wild], ["?", _open_help, true]]
	for a in actions:
		if a[2]:
			var b := LillomonWidgets.button(a[0], a[1], 20 if _cramped() else 24, ROW_WIDE if _wide() else ROW)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.size_flags_stretch_ratio = 0.4 if a[0] == "?" else 1.0
			row.add_child(b)


## A press kept on technique `t`'s button for HOLD opens its card, and its release chooses nothing.
func _opens_its_card_when_held(button: Button, t: String) -> void:
	button.gui_input.connect(func(event: InputEvent) -> void:
		if not ((event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) or event is InputEventScreenTouch):
			return
		if not event.pressed:
			button.remove_meta(HELD)
			return
		_held = false
		var watch := get_tree().create_timer(HOLD)
		button.set_meta(HELD, watch)
		# A tap frees the button before the timer ends: a captured freed node logs an error.
		var still: WeakRef = weakref(button)
		watch.timeout.connect(func() -> void:
			var held := still.get_ref() as Button
			if held != null and held.has_meta(HELD) and held.get_meta(HELD) == watch and not _busy and _overlay == null:
				_held = true
				_open_help(t)))


## The room a treat's picture takes at the left of its button.
const TREAT_ROOM := 60.0
## What the menu leaves free at the two sides of the screen, with room for a camera.
const OFFER_EDGES := 80.0


## The choices before a beaten wild creature: each treat carried, with how it would fare, or let it go.
## Where the buttons do not fit side by side the treats go without their names: their pictures say them.
func _fill_offer() -> void:
	var row: BoxContainer = HBoxContainer.new() if _wide() else VBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_menu.add_child(row)
	var short := {}
	for treat: String in battle.treats():
		var ease := battle.offer_ease(treat)
		var words: String = "×%d · %s" % [battle.bag[treat], texts.t("ease_" + ease)]
		var offer := LillomonWidgets.button("%s %s" % [texts.t("item_" + treat), words], func() -> void: _choose(LillomonBattle.ITEM + treat), 26, ROW_WIDE if _wide() else ROW)
		var colour: Color = {"hard": LillomonPalette.MUTED, "fair": LillomonPalette.XP, "easy": LillomonPalette.HP}[ease]
		offer.add_theme_stylebox_override("normal", LilloTheme.box(colour, colour.darkened(0.35), false, LillomonWidgets.CORNER))
		offer.add_theme_stylebox_override("hover", LilloTheme.box(colour, colour.darkened(0.35), false, LillomonWidgets.CORNER))
		offer.add_theme_stylebox_override("pressed", LilloTheme.box(colour.darkened(0.15), colour.darkened(0.45), true, LillomonWidgets.CORNER))
		if _wide():
			for state in ["normal", "hover", "pressed"]:
				offer.get_theme_stylebox(state).content_margin_left = TREAT_ROOM
		short[offer] = words
		offer.add_child(_treat_icon(treat))
		offer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(offer)
	if battle.dart_helps():
		var dart := LillomonWidgets.button(texts.t("throw_dart") % roundi(battle.dart * 100.0), func() -> void:
			battle.throw_dart()
			LillomonSound.play("heal")
			_fill_menu(), 24, ROW_WIDE if _wide() else ROW)
		dart.name = "Dart"
		dart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(dart)
	var leave := LillomonWidgets.button(texts.t("let_go"), func() -> void: _choose(LillomonBattle.LEAVE), 24, ROW_WIDE if _wide() else ROW)
	leave.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(leave)
	if _wide() and row.get_combined_minimum_size().x > get_viewport().get_visible_rect().size.x - OFFER_EDGES:
		for offer: Button in short:
			offer.text = short[offer]


func _treat_icon(treat: String) -> Control:
	var icon := LillomonWidgets.object(treat, 40)
	icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	icon.position.x += 14
	icon.position.y -= 20
	return icon


## The items the player has at least one of, in the bag's order.
func _carried() -> Array:
	return LillomonItems.ORDER.filter(func(item: String) -> bool: return int(battle.bag.get(item, 0)) > 0 and not LillomonItems.for_the_road(item))


## What the leader's creature has called for the next turn, in words.
func called_label() -> String:
	match battle.called:
		LillomonTechniques.REST:
			return texts.t("calls_rest")
		LillomonBattle.FOE_SWITCH:
			return texts.t("calls_switch")
		LillomonBattle.FOE_ITEM:
			return texts.t("calls_item")
	return LillomonTechniques.label(battle.called, maxi(0, LillomonBattle.best_rank(battle.foe, battle.called)), texts.language)


func _set_enabled(on: bool) -> void:
	_busy = not on
	_menu.modulate.a = 1.0 if on else 0.45
	if on:
		if battle.calls and not battle.over() and _monster("foe") == battle.foe:
			_show_chips("foe")
		_fill_menu()
	else:
		for b in _menu.find_children("*", "BaseButton", true, false):
			b.disabled = true


func _say(words: String) -> void:
	if _stale:
		_stale = false
		_build(words)
		_ground()
		for who: String in ["mine", "foe"]:
			if _monster(who).fainted():
				_sides[who].sprite.modulate.a = 0.0
	_message.text = words
	await _wait()


## Waits for the line on screen to be read: `pause` seconds, or less with a tap.
func _wait() -> void:
	if _hurried():
		await get_tree().create_timer(pause).timeout
		return
	var waited := 0.0
	_tapped = false
	while waited < pause and not (_tapped and waited >= TAP_AFTER):
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited < TAP_AFTER:
			_tapped = false


func _process(_delta: float) -> void:
	if visible and is_instance_valid(_more):
		_more.modulate.a = (0.4 + 0.6 * absf(sin(Time.get_ticks_msec() / 220.0))) if _busy and _overlay == null else 0.0


func _input(event: InputEvent) -> void:
	if visible and _busy and _overlay == null and (((event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed) \
			or event.is_action_pressed("ui_accept")):
		_tapped = true


func _close_overlay() -> void:
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null


## One step back: closes the list open over the fight, unless a creature has to be sent in.
func back() -> void:
	if not battle.must_switch:
		_close_overlay()


## A list over the fight, with `title` and a way back unless `forced`.
func _open_list(title: String, forced: bool) -> GridContainer:
	_close_overlay()
	_overlay = ColorRect.new()
	_overlay.color = Color(LillomonPalette.INK, 0.6)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.z_index = 8
	add_child(_overlay)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(centre)
	var panel := LillomonWidgets.panel(18)
	# Sideways there is no height for a long list: its rows go two abreast.
	var sideways := size.x > size.y
	panel.custom_minimum_size = Vector2(minf(1040.0 if sideways else 560.0, size.x - 40.0), 0)
	centre.add_child(panel)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 10)
	panel.add_child(list)
	var heading := LillomonWidgets.text(title, 32, LillomonPalette.ACCENT, true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	list.add_child(heading)
	var rows := GridContainer.new()
	rows.columns = 2 if sideways else 1
	rows.add_theme_constant_override("h_separation", 8)
	rows.add_theme_constant_override("v_separation", 8)
	rows.child_entered_tree.connect(func(row: Node) -> void:
		if row is Control:
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL)
	list.add_child(rows)
	if not forced:
		list.add_child(LillomonWidgets.button(texts.t("back"), _close_overlay, 24, 60))
	return rows


## The party, unless the creature that is out is cornered: then a line says why it stays.
func _open_team_or_say_why() -> void:
	if _busy:
		return
	if battle.held_in():
		_message.text = texts.t("held_in") % battle.mine.name()
		return
	_open_team(false)


## The party, to send another creature in. `forced` after one has fallen: there is no way back.
func _open_team(forced: bool) -> void:
	if _busy and not forced:
		return
	var rows := _open_list(texts.t("choose_next") if forced else texts.t("team"), forced)
	for i in battle.party.size():
		var m: LillomonMonster = battle.party[i]
		var row := LillomonWidgets.member(m, texts, m == battle.mine)
		row.disabled = m.fainted() or m == battle.mine
		row.pressed.connect(func() -> void:
			_close_overlay()
			_choose(LillomonBattle.SWITCH + str(i), forced))
		rows.add_child(row)


## What each technique of the creature that is out does.
func _open_help(only := "") -> void:
	if _busy:
		return
	var rows := _open_list(texts.t("help"), false)
	for t in battle.mine.techniques():
		if only == "" or t == only:
			rows.add_child(LillomonWidgets.technique_card(t, battle.mine, texts))
	if only != "":
		return
	rows.add_sibling(LillomonWidgets.button(texts.t("elements"), _open_elements, 24, 60))
	_fit_list(rows)
	var key := HFlowContainer.new()
	key.name = "TemperKey"
	key.alignment = FlowContainer.ALIGNMENT_CENTER
	key.add_theme_constant_override("h_separation", 8)
	key.add_child(LillomonWidgets.text(texts.t("help_temper"), 22, LillomonPalette.MUTED))
	for up: bool in [true, false]:
		var meaning := HBoxContainer.new()
		meaning.add_theme_constant_override("separation", 6)
		meaning.add_child(LillomonWidgets.arrow(up, LillomonPalette.HP if up else LillomonPalette.HP_LOW, 22))
		meaning.add_child(LillomonWidgets.text(texts.t("help_temper_up" if up else "help_temper_down"), 22, LillomonPalette.MUTED))
		key.add_child(meaning)
	rows.add_sibling(key)
	var hold := LillomonWidgets.text(texts.t("help_hold"), 22, LillomonPalette.MUTED)
	hold.name = "HoldKey"
	hold.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hold.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_sibling(hold)


## The whole chart of elements over the fight, made smaller when it is taller than the screen.
func _open_elements() -> void:
	if _busy:
		return
	var rows := _open_list(texts.t("elements"), false)
	rows.columns = 1
	rows.add_child(LillomonWidgets.element_chart(2 if size.x > size.y and size.x >= WIDE_ROOM else 1, texts))
	_fit_list(rows)


## Makes the list that holds `rows` smaller when it is taller or wider than the screen.
func _fit_list(rows: Control) -> void:
	var panel := rows.get_parent().get_parent() as Control
	LilloFit.centre(panel.get_parent() as CenterContainer, panel)


func _open_bag() -> void:
	if _busy:
		return
	var rows := _open_list(texts.t("bag"), false)
	for item in _carried():
		var b := LillomonWidgets.item_row(item, battle.bag[item], texts)
		b.pressed.connect(func() -> void:
			_close_overlay()
			_choose(LillomonBattle.ITEM + item))
		b.disabled = LillomonItems.is_treat(item) or (item == LillomonItems.CHUPETE and not battle.can_collect())
		b.modulate.a = 0.5 if b.disabled else 1.0
		rows.add_child(b)


func _run() -> void:
	if _busy:
		return
	_set_enabled(false)
	LillomonSound.play("run")
	await _say(texts.t("ran"))
	_end(false, true)


func _end(won: bool, ran: bool) -> void:
	battle.finish()
	visible = false
	finished.emit(won, ran)


## Plays the turn the player chose; `forced` is the free change after a creature has fallen.
func _choose(choice: String, forced := false) -> void:
	if _busy and not forced:
		return
	_set_enabled(false)
	var events := battle.turn(choice)
	if events.is_empty():
		await _say(texts.t("no_use"))
	for e in events:
		await call("_on_" + e.type, e)
	if _stale and not battle.over():
		_busy = false
		_turned()
	if battle.over():
		await _finish()
	elif battle.yielded != null:
		_message.text = texts.t("offer_ask")
		_set_enabled(true)
	elif battle.must_switch:
		_open_team(true)
	else:
		var tip := _breathless()
		if tip == "":
			tip = _tip()
		_message.text = tip if tip != "" or battle.turn_limit == 0 else texts.t("trial_turn") % [battle.turns + 1, battle.turn_limit]
		_set_enabled(true)


## What to say when the creature out has no breath for any of its techniques, or "".
func _breathless() -> String:
	var mine := battle.mine
	if mine.techniques().any(func(t: String) -> bool: return LillomonBattle.can_use(mine, t)):
		return ""
	return texts.t("out_of_breath") % mine.name()


## The line that explains what this turn shows for the first time, marked as given; "" when none.
func _tip() -> String:
	var tip := LillomonTips.next(battle, known, told)
	if tip == "":
		return ""
	told[tip] = true
	return texts.t(tip)


func _finish() -> void:
	if battle.won():
		await _reward()
		_end(true, false)
	else:
		LillomonSound.play("defeat")
		await _say(texts.t("trial_time") if battle.out_of_time() and not battle.mine.fainted() else texts.t("lost") % battle.mine.name())
		_end(false, false)


func _on_early(e: Dictionary) -> void:
	await _say(texts.t("early") % _monster(e.who).name())


func _on_rest(e: Dictionary) -> void:
	LillomonSound.play("rest")
	LillomonEffects.burst(self, "viento", _centre(e.who), 14)
	_show_aliento()
	_show_chips(e.who)
	if int(e.get("napped", 0)) > 0:
		LillomonEffects.burst(self, "luz", _centre(e.who), 20)
		create_tween().tween_property(_sides[e.who].bar, "value", _monster(e.who).hp, 0.3)
		_colour_bar(_sides[e.who].bar)
		await _say(texts.t("napped") % _monster(e.who).name())
		return
	await _say(texts.t("rests") % _monster(e.who).name())


func _on_blocked(e: Dictionary) -> void:
	LillomonEffects.blink(_sides[e.who].sprite, 2)
	await _say(texts.t("blocked") % [_monster(e.who).name(), texts.t("state_" + e.state)])
	_show_chips(e.who)


func _on_state(e: Dictionary) -> void:
	LillomonSound.play("down")
	_show_chips(e.who)
	var line: String = texts.t("got_state") % [_monster(e.who).name(), texts.t("state_" + e.state)]
	if NEW_STATES.has(e.state) and not told.get(TOLD_STATE + e.state, false):
		told[TOLD_STATE + e.state] = true
		line += " " + texts.t("state_means") % texts.t("state_does_" + e.state)
	await _say(line)


func _on_rush_over(e: Dictionary) -> void:
	_show_chips(e.who)
	await _say(texts.t("trastienda_sin_subidon"))


func _on_recovered(e: Dictionary) -> void:
	_show_chips(e.who)
	await _say(texts.t("recovered") % [_monster(e.who).name(), texts.t("state_" + e.state)])


func _on_stage(e: Dictionary) -> void:
	_show_chips(e.who)
	LillomonSound.play("up" if e.by > 0 else "down")
	LillomonEffects.arrows(self, _centre(e.who), e.by > 0, LillomonPalette.BUTTON if e.by > 0 else LillomonPalette.ACCENT)
	LillomonEffects.number(self, _centre(e.who) + Vector2(-20, -120), "+" if e.by > 0 else "−",
		LillomonPalette.HP if e.by > 0 else LillomonPalette.ACCENT)
	var key := ("stage_up" if e.by > 0 else "stage_down") + ("_limit" if e.limit else ("_2" if absi(e.by) > 1 else ""))
	await _say(texts.t(key).format({"stat": texts.t("stat_" + e.stat), "who": _monster(e.who).name()}))


func _on_maxed(e: Dictionary) -> void:
	if e.get("held", false):
		await _say(texts.t("held_speed") % _monster(e.who).name())
		return
	await _say(texts.t("maxed_up" if e.by > 0 else "maxed_down").format({"stat": texts.t("stat_" + e.stat), "who": _monster(e.who).name()}))


func _on_tick(e: Dictionary) -> void:
	LillomonSound.play("weak")
	LillomonEffects.blink(_sides[e.who].sprite, 2)
	_drain(e.who, e.left)
	await _say(texts.t("tick") % [_monster(e.who).name(), texts.t("state_" + e.state)])
	if e.fainted:
		await _fall(e.who)


func _on_item(e: Dictionary) -> void:
	var who: String = e.get("who", "mine")
	LillomonSound.play("heal")
	LillomonEffects.burst(self, "luz", _centre(who), 24)
	_show_aliento()
	_show_chips(who)
	create_tween().tween_property(_sides[who].bar, "value", _monster(who).hp, 0.3)
	_colour_bar(_sides[who].bar)
	await _say(texts.t("used_item" if who == "mine" else "foe_item") % [texts.t("item_a_" + e.item), _monster(who).name()])


func _on_drain(e: Dictionary) -> void:
	if int(e.get("amount", 1)) <= 0:
		await _say(texts.t("mask_nothing") % _monster(e.who).name())
		return
	_show_aliento()
	LillomonSound.play("down")
	LillomonEffects.arrows(self, _centre(e.who), false, LillomonPalette.ALIENTO)
	await _say(texts.t("mask_took" if e.get("mask", false) else "drained") % _monster(e.who).name())


func _on_switch(e: Dictionary) -> void:
	if e.who == "foe":
		await _say(texts.t("foe_switch"))
		await _on_next(e)
		return
	var sprite: Control = _sides["mine"].sprite
	if sprite.modulate.a > 0.0 and not _hurried():
		_message.text = texts.t("switch_out") % _sides["mine"].name.text
		var out := create_tween()
		out.tween_property(sprite, "modulate:a", 0.0, 0.2)
		await out.finished
	_refresh("mine")
	_slide_in("mine")
	LillomonSound.play("up")
	await _say(texts.t("switch_in") % battle.mine.name())


func _on_next(e: Dictionary) -> void:
	if e.has("fallen"):
		var shares := battle.rewards(e.fallen)
		battle.paid.append(e.fallen)
		await _pay(shares, "gains")
		_refresh("mine")
	_refresh("foe")
	_slide_in("foe")
	await _say(texts.t("foe_next") % battle.foe.name())
	var caller: String = callers.get(battle.foe, "")
	var calls: Array = texts.lines(caller + "_sends") if caller != "" else []
	if not calls.is_empty():
		await _say(str(calls[_called % calls.size()]) % battle.foe.name())
		_called += 1


## The treat is held out: the creature hops up and joins, or eats it and goes.
func _on_capture(e: Dictionary) -> void:
	_message.text = texts.t("throw") % texts.t("item_a_" + e.item)
	LillomonSound.play("throw")
	var sprite: Control = _sides["foe"].sprite
	var treat := LillomonWidgets.object(e.item, 72)
	treat.size = Vector2(72, 72)
	treat.z_index = 6
	add_child(treat)
	var from := _centre("mine") - treat.size / 2.0
	var to := _centre("foe") - treat.size / 2.0 + Vector2(0, sprite.size.y * 0.3)
	treat.position = from
	if not _hurried():
		var flight := create_tween()
		flight.tween_property(treat, "position:x", to.x, 0.4)
		flight.parallel().tween_property(treat, "position:y", minf(from.y, to.y) - 160.0, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		flight.tween_property(treat, "position:y", to.y, 0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await flight.finished
		LillomonSound.play("wobble")
		var sniff := create_tween()
		sniff.tween_property(sprite, "scale", _full("foe"), 0.2)
		sniff.tween_interval(0.5)
		await sniff.finished
	treat.queue_free()
	if e.caught:
		LillomonSound.play("caught")
		LillomonEffects.burst(self, "luz", _centre("foe"), 40)
		if not _hurried():
			var home := sprite.position.y
			var hop := create_tween()
			for i in 2:
				hop.tween_property(sprite, "position:y", home - 36.0, 0.14).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
				hop.tween_property(sprite, "position:y", home, 0.14).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			await hop.finished
		await _say(texts.t("collected" if battle.collected else "caught") % battle.foe.name())
		await _wait()
	else:
		LillomonEffects.burst(self, "neutral", _centre("foe"), 20)
		create_tween().tween_property(sprite, "modulate:a", 0.0, 0.35)
		await _say(texts.t("escaped") % battle.foe.name())


func _on_yielded(_e: Dictionary) -> void:
	if battle.fed > 0:
		await _say(texts.t("offer_fed"))
	await _say(texts.t("offer_clean" if battle.clean else "offer_fallen"))


func _on_untreated(_e: Dictionary) -> void:
	await _say(texts.t("offer_nothing"))


func _on_left(_e: Dictionary) -> void:
	create_tween().tween_property(_sides["foe"].sprite, "modulate:a", 0.0, 0.35)
	await _say(texts.t("left") % battle.foe.name())


func _on_technique(e: Dictionary) -> void:
	var actor := _monster(e.who)
	var other := "foe" if e.who == "mine" else "mine"
	var family: Dictionary = LillomonTechniques.FAMILIES[e.technique]
	var element := LillomonTechniques.element(e.technique)
	_message.text = texts.t("used") % [actor.name(), LillomonTechniques.label(e.technique, e.rank, texts.language)]
	_show_aliento()
	_show_chips(e.who)
	LillomonSound.play(element)
	if not LillomonTechniques.hits(e.technique):
		_act(e.who, [[WINDUP, 0.5]])
		LillomonEffects.burst(self, element, _centre(e.who if family.get("on", "foe") == "self" else other), 24)
		await _wait()
		return
	if LillomonTechniques.is_signature(e.technique):
		_act(e.who, [[WINDUP, 0.5]])
		if _hurried():
			LillomonEffects.flash(self, LillomonEffects.COLOURS[element][0])
		else:
			await LillomonEffects.sweep(self, element, e.who == "mine", face(_monster(e.who).species))
	_act(e.who, [[WINDUP, 0.14], [_lunge.bind(e.who, 1.0 if e.who == "mine" else -1.0), 0.0], [STRIKE, 0.5]])
	if _hurried():
		LillomonEffects.burst(self, element, _centre(other))
	else:
		await LillomonEffects.attack(self, element, _centre(e.who), _centre(other), _sides[other].sprite.size.y * 0.42, arc_ceiling())
	if e.missed:
		await _say(texts.t("missed"))
		return
	var reads := LillomonElements.reads(e.effect)
	LillomonSound.play("strong" if reads > 0 or e.crit else ("weak" if reads < 0 else "hit"))
	LillomonEffects.hit_flash(_sides[other].sprite)
	LillomonEffects.blink(_sides[other].sprite)
	_shake(_sides[other].sprite)
	_act(other, [[HURT, 0.6]], not e.fainted)
	if reads > 0 or e.crit:
		LillomonEffects.shake(self)
	LillomonEffects.number(self, _centre(other) + Vector2(-30, -120), "-%d" % e.damage,
		LillomonPalette.XP if e.crit else (LillomonPalette.ACCENT if reads > 0 else Color.WHITE))
	_drain(other, e.left)
	if e.has("user_left"):
		_drain(e.who, e.user_left)
	_show_aliento()
	if e.crit:
		_message.text += " " + texts.t("marked_hit" if e.get("marked", false) else "crit")
	if reads != 0:
		_message.text += " " + texts.t("strong" if reads > 0 else "weak")
	if e.has("reacted"):
		_message.text += " " + texts.t("reacted") % texts.t("state_" + e.reacted)
		LillomonEffects.burst(self, element, _centre(other), 30)
		_show_chips(other)
	await _wait()
	if e.fainted:
		await _fall(other)
	if e.get("user_fainted", false):
		await _fall(e.who)


## Brings `who`'s health bar down to `left`.
func _drain(who: String, left: float) -> void:
	var bar: ProgressBar = _sides[who].bar
	bar.get_theme_stylebox("fill").bg_color = LillomonPalette.HP if left > bar.max_value * 0.3 else LillomonPalette.HP_LOW
	var tween := create_tween()
	tween.tween_interval(0.12)
	tween.tween_property(bar, "value", left, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _fall(who: String) -> void:
	var sprite: Control = _sides[who].sprite
	var home := sprite.position.y
	if who == "foe" and battle.yielded != null:
		pose(who, REST)
		LillomonSound.play("faint")
		sprite.pivot_offset = Vector2(sprite.size.x / 2.0, sprite.size.y)
		create_tween().tween_property(sprite, "scale", Vector2(1.08, 0.82) * _full(who), 0.25)
		await _say(texts.t("yielded") % _sides[who].name.text)
		return
	LillomonSound.play("faint")
	var fall := create_tween()
	fall.tween_property(sprite, "position:y", home + 90.0, 0.4)
	fall.parallel().tween_property(sprite, "modulate:a", 0.0, 0.4)
	fall.tween_property(sprite, "position:y", home, 0.0)
	await _say(texts.t("fainted") % _sides[who].name.text)


## Experience for a win, for the foes not paid as they fell.
func _reward() -> void:
	if battle.caught == null:
		LillomonSound.play("victory")
	if not battle.teaches:
		await _say(texts.t("trial_beaten"))
		return
	await _pay(battle.rewards(), "caught_gains" if battle.caught != null else "won")


## Gives out `shares` ([[creature, experience]]) at once: the creature that is out fills its bar
## and may grow or evolve on screen, saying `line`; the rest of the party is told in a line each.
func _pay(shares: Array, line_key: String) -> void:
	for share in shares:
		var m: LillomonMonster = share[0]
		var was := m.name()
		var knew := m.learnt()
		var used := m.techniques()
		var grown := m.gain(share[1])
		if share[1] == 0:
			# It can take no more, from this fight (LillomonBattle.LEVELS_A_FIGHT) or at all: only the win is told.
			if m == battle.mine and line_key == "won":
				await _say(texts.t("won_top" if m.level >= LillomonMonster.MAX_LEVEL else "won_full") % was)
			continue
		if m != battle.mine:
			if line_key == "gains" and grown.levels == 0:
				continue
			var line: String = texts.t("gains") % [was, share[1]]
			if grown.levels > 0:
				line += " " + texts.t("level_up") % [was, m.level]
			await _say(line)
			if grown.evolved_to != "":
				await _say(texts.t("evolved") % m.name())
			await _tell_rank(m, grown.levels)
			await _tell_learnt(m, knew, used)
			continue
		create_tween().tween_property(_xp, "value", _xp.max_value if grown.levels > 0 else m.xp, 0.45)
		await _say(texts.t(line_key) % [was, share[1]])
		if grown.levels > 0:
			LillomonSound.play("levelup")
			LillomonEffects.burst(self, "neutral", _centre("mine"), 30)
			_sides["mine"].level.text = texts.t("level") % m.level
			_xp.max_value = m.xp_to_next()
			_xp.value = 0
			create_tween().tween_property(_xp, "value", m.xp, 0.4)
			_sides["mine"].bar.max_value = m.max_hp()
			_sides["mine"].bar.value = m.hp
			await _say(texts.t("level_up") % [was, m.level])
		if grown.evolved_to != "":
			await _evolve()
		await _tell_rank(m, grown.levels)
		await _tell_learnt(m, knew, used)


## Says what `m`'s hits are called now, when the `levels` it has just risen opened a new rank,
## and that its don has woken when they took it past the level where it does.
func _tell_rank(m: LillomonMonster, levels: int) -> void:
	if levels > 0 and m.awake() and m.level - levels < LillomonMonster.DON_WAKES and m.don() != "":
		await _say(texts.t("don_wakes") % [m.name(), texts.t("don_" + m.don()), texts.t("don_about_" + m.don() + "_awake")])
	if levels <= 0 or LillomonTechniques.rank(m.level - levels) == m.rank():
		return
	var hits: Array = m.techniques().filter(func(t: String) -> bool: return LillomonTechniques.hits(t) and not LillomonTechniques.is_signature(t))
	if not hits.is_empty():
		await _say(texts.t("learns_rank") % [m.name(), ", ".join(hits.map(func(t: String) -> String: return LillomonTechniques.label(t, m.rank(), texts.language)))])


## Says each technique `m` has learnt since it knew `knew`, which of those it `used` it has left for
## it, and where to choose once it knows too many.
func _tell_learnt(m: LillomonMonster, knew: Array, used: Array) -> void:
	var told := false
	for t: String in m.learnt():
		if not knew.has(t):
			await _say(texts.t("learns_signature" if LillomonTechniques.is_signature(t) else "learns") % [m.name(), LillomonTechniques.label(t, m.rank(), texts.language)])
			told = true
	if not told or m.learnt().size() <= LillomonTechniques.KNOWN:
		return
	var left: Array = used.filter(func(t: String) -> bool: return not m.techniques().has(t))
	if left.is_empty():
		await _say(texts.t("learns_more") % [m.name(), LillomonTechniques.KNOWN])
	else:
		await _say(texts.t("learns_leaves") % [m.name(), LillomonTechniques.KNOWN, LillomonTechniques.label(left[0], m.rank(), texts.language)])


## The creature flickers into what it becomes.
func _evolve() -> void:
	var sprite: TextureRect = _sides["mine"].sprite
	pose("mine", REST)
	var old := sprite.texture
	var new: Texture2D = LillomonWidgets.grounded(_art("mine", battle.mine.species, ""))
	LillomonSound.play("evolve")
	if not _hurried():
		var wait := 0.22
		for i in 9:
			sprite.texture = new if i % 2 == 0 else old
			sprite.modulate = Color(3, 3, 3) if i % 2 == 0 else Color.WHITE
			await get_tree().create_timer(wait).timeout
			wait *= 0.8
	sprite.texture = new
	sprite.modulate = Color.WHITE
	LillomonEffects.burst(self, "viento", _centre("mine"), 60)
	LillomonEffects.burst(self, "neutral", _centre("mine"), 40)
	_sides["mine"].name.text = battle.mine.name()
	await _say(texts.t("evolved") % battle.mine.name())
	await _wait()


func _lunge(who: String, direction: float) -> void:
	var sprite: Control = _sides.get(who, {}).get("sprite")
	if not is_instance_valid(sprite):
		return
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
