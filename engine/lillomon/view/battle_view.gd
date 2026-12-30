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
## Staged sideways, the stamps and the small signs are this tall, and a sign this wide: the row
## never asks for more than the block of the four cards has.
const ROW_STAGED := 72
const SIGN_STAGED := 64
const HELP_STAGED := 48
## Upright, a sign is this wide: three strengths and the four signs fit the screen's width in either language.
const SIGN_UPRIGHT := 72
const HELP_UPRIGHT := 60
## The share of a figure's width that is clear air at each side of its picture.
const FIGURE_AIR := 0.1
## Room a level takes on a plate's first line, at its widest.
const SEALS_LEVEL := 70.0
## Seconds a press is kept on a technique before its card opens.
const HOLD := 0.45
## A technique's button with a second line under its name: how tall it is upright and sideways, and
## the least screen that has room for it (the height upright, the width sideways).
const CARD := 112
const CARD_WIDE := 92
const CARD_WIDE_ROOM := 1130.0
## The size of that second line and the width it has, upright and sideways.
const BRIEF_FONT := 20
const BRIEF_ROOM := 460.0
const BRIEF_ROOM_WIDE := 230.0
## What a technique's name keeps clear at each end of its button: the cost on one side, the mark of
## its edge on the other, with its word where the button is a whole screen wide.
const COST_END := 80
const EDGE_ROOM := 44
const EDGE_ROOM_WORD := 112
## The mark of a team's square whose creature has fallen.
const FALLEN := &"fallen"
## The width kept after one of the player's bars for what it holds in numbers.
const NUMBER_ROOM := 72.0
## What a hit's edge keeps from the right lip of its button.
const EDGE_LIP := 14.0
## What Rest's word keeps clear at its left for the mark of breath.
const REST_MARK_ROOM := 48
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
const FOE_BACK := 28.0
## A sideways screen takes the staging from this many units across, and this many times as wide as
## tall; the share of it the choices take, and the least and most of them.
const STAGED_ROOM := 1240.0
const STAGED_SHAPE := 1.5
const STAGED_CHOICES := 0.5
const STAGED_CHOICES_LEAST := 600.0
const STAGED_CHOICES_MOST := 760.0
## A plate beside its creature on a sideways screen: how wide, and the post under it.
## Under STAGED_WORDS_ROOM across, the words are written at STAGED_WORDS to keep to two lines.
const STAGED_WORDS := 22
const STAGED_LINES := 3
## Upright, a screen shorter than this has no height to spare for an empty line of words.
const STRIP_KEPT_FROM := 1280.0
const STAGED_WORDS_ROOM := 1500.0
const STAGED_PLATE := {"mine": 300.0, "foe": 320.0}
## Staged, how far to the right of its creature's middle a trainer's is.
const TRAINER_ASIDE_STAGED := 60.0
const STAGED_POST := 24.0
## How far above its creature's feet a trainer's stand, as a share of a creature's frame.
const TRAINER_BACK := 0.4
const TRAINER_BACK_STAGED := -0.08
## Staged, a card of the four is this tall: the far creature and its trainer need the room.
const CARD_STAGED := 100
## The most times a fight's creatures get their sizes back between two changes of who is out.
const RESETS := 6
## Upright a technique's button is half the screen wide: the tile of its element's picture, its font,
## and the colours of the small buttons beside the strengths, taken from the road's signs.
const HALF_TILE := 60.0
const HALF_FONT := 26
const SIGN := {"team": Color("1d4f9f"), "bag": Color("7a4a2a"), "run": Color("1f8a4c"), "help": Color("3a4468")}
const STAMP_OFF := Color("d9d2b8")
## The foe's status plate and its call's warning sign, in the colours of the road's signs.
const PLATE := Color("1d4f9f")
const WARNING := Color("f4c81e")
const POST := Color("8a909c")
## The least of the post between the foe's plate and the head under it, and the stub under the player's.
const POST_HEAD := 26.0
## The most of a post that is drawn under its plate, however far the ground is.
const POST_SEEN := 56.0
const POST_FOOT := 14.0
## Where across its frame a creature drawn larger than it grows from: away from the screen's edge.
const GROWS_FROM := 0.25
## What a shadow keeps beyond the drawn part of its creature, and the least it is wide.
const SHADOW_BEYOND := 1.15
const SHADOW_LEAST := 110.0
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
## How many times its usual time a line stays up when a card of figures goes with it, and the least
## seconds of that: five figures take longer to read than a line, however fast the lines go.
const CARD_LINE := 2.0
const CARD_LEAST := 1.6
## What a creature sways by as it breathes.
const SWAY := 5.0
## What the scene of a second creature that grows in the same payment takes of the first's time.
const NEXT_GROWS := 0.5

var texts: LillomonTexts
var battle: LillomonBattle
var _backdrop: LillomonBackdrop
## The fight from top to bottom: the creatures, the words and the buttons.
var _column: BoxContainer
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
var _used := {}
## picture -> where its drawn part starts, for a trainer's figure.
var _used_from := {}
var _cuts := {}
## A creature's picture -> the part of it that is drawn.
var _parts := {}
## Pixels each side's creature has given up to fit the screen.
var _less := {}
## Where across its frame each side's creature grows from, once it has been moved off an edge.
var _from := {}
var _fit_in := 0
var _tall_was := {}
var _resets := 0
var _nudge: Tween
var _rest := Vector2.ZERO
## A change of size moves the layout, which is looked at again: this many times at most.
var _passes := 0
var _grids := {}
var _deep := 0.0
var _deep_tries := 0
var _between: Control
const FIT_PASSES := 4
## What a creature keeps from the sides of the screen.
const EDGE_CLEAR := 6.0
## What a creature keeps from a plate beside it, and how far the near one may stand over the far.
const PLATE_CLEAR := 2.0
const OVERLAP := 16.0
## The most pixels a creature gives up to fit.
const LEAST_GIVEN := 7
## Upright, the far creature's feet stand this far down the scene, and no further over the near
## one's head than DEPTH_GAP of it: the two face each other, and the rest is sky and ground.
const DEPTH_FEET := 0.45
const DEPTH_GAP := 0.17
const DEPTH_TRIES := 4
## Where the far one stands before the screen is measured: this share of what it is taller than DEPTH_FROM.
const DEPTH_FROM := 1150.0
const DEPTH_SHARE := 0.8
const DEPTH_MOST := 330.0
const STARS := 90
const STAR_SKY := 0.6
## How much a legendary's bright parts breathe, and its entrance: how long it is a shadow coming
## out of the dark, how long it stays one, and how long the light takes.
const LEGEND_GLOW := 0.45
const LEGEND_SHADOW := 0.6
const LEGEND_HELD := 0.5
const LEGEND_LIGHT := 0.45
const LEGEND_DARK := 0.62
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
## The share of a trainer's head and chest that a creature taller than them may cover before they step out.
const HIDDEN_SHARE := 0.3
## The share of its picture left empty over a figure that is short.
const SHORT_FROM := 0.15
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
## The card of what a level or a new form raises, while its line is up, and what it was seated among.
var _card: LillomonRiseCard
var _card_among: Array = []
## The mark that says a tap sends the line on.
var _more: Label
## Species the player had met before this fight: their element is told on the buttons.
var _foe_aliento: ProgressBar
## One square for each creature of the foe's team and of the player's, beside the level.
var _team_count: HBoxContainer
var _party_count: HBoxContainer
var _built_wide := false
var _built_staged := false
## Where things go across a sideways screen (see wide_seats).
var _seats := {}
## The phone was turned in the middle of a turn: lay out again when it ends.
var _stale := false
## The saved game's flags: the tips already given are marked here.
var told := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	get_viewport().size_changed.connect(_turned)


## A turned phone: the fight is laid out again for the new shape, once the turn in play is over.
func _turned() -> void:
	if not visible or battle == null or (_rows() == _built_wide and _staged() == _built_staged):
		return
	if _busy or battle.over():
		_stale = true
		# The card was seated for the shape the screen had.
		_drop_card()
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
	# Where the far one stood on a screen this tall before it was measured; `_settle_depth` corrects it.
	_deep = clampf((get_viewport().get_visible_rect().size.y - DEPTH_FROM) * DEPTH_SHARE, 0.0, DEPTH_MOST)
	_build(opening)
	_enter(entering)
	_tip_after(opening)


## Lays the fight out for the screen as it is now, with `words` in its box.
func _build(words: String) -> void:
	_built_wide = _rows()
	_built_staged = _staged()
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
		margin.get_theme_constant("margin_right"), _trainer_size().x if _figure_shown() else 0.0) if _rows() else {}
	var staged := _staged()
	var column: BoxContainer = HBoxContainer.new() if staged else VBoxContainer.new()
	column.add_theme_constant_override("separation", 6 if _rows() else 10)
	margin.add_child(column)
	_column = column
	for side: Dictionary in _sides.values():
		if side.has("acting") and side.acting.is_valid():
			side.acting.kill()
	_sides = {}
	_tall_was.clear()
	# Staged, the words go under the near creature at the left and the choices under the far one at
	# the right; otherwise both go under the two creatures.
	var words_in: BoxContainer = column
	var choices_in: BoxContainer = column
	if staged:
		words_in = VBoxContainer.new()
		words_in.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words_in.add_theme_constant_override("separation", 8)
		column.add_child(words_in)
		choices_in = VBoxContainer.new()
		choices_in.custom_minimum_size.x = clampf(get_viewport().get_visible_rect().size.x * STAGED_CHOICES, STAGED_CHOICES_LEAST, STAGED_CHOICES_MOST)
		choices_in.add_theme_constant_override("separation", 8)
		column.add_child(choices_in)
		var near := HBoxContainer.new()
		near.size_flags_vertical = Control.SIZE_EXPAND_FILL
		words_in.add_child(near)
		near.add_child(_side("mine"))
		var far := HBoxContainer.new()
		far.size_flags_vertical = Control.SIZE_EXPAND_FILL
		choices_in.add_child(far)
		far.add_child(_side("foe"))
		near.add_child(_beside("mine"))
		far.add_child(_beside("foe"))
		far.move_child(far.get_child(1), 0)
	else:
		var arena := HBoxContainer.new()
		arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
		arena.alignment = BoxContainer.ALIGNMENT_CENTER
		arena.add_theme_constant_override("separation", ARENA_GAP)
		column.add_child(arena)
		arena.add_child(_side("mine"))
		arena.add_child(_side("foe"))
		if not _rows():
			_cross_boxes()
	var panel := LillomonWidgets.panel(8 if _rows() else 18)
	panel.custom_minimum_size = Vector2(0, 56 if _rows() else 100)
	words_in.add_child(panel)
	var line := HBoxContainer.new()
	panel.add_child(line)
	_message = LillomonWidgets.text(words, 26 if _narrow() else (STAGED_WORDS if staged and get_viewport().get_visible_rect().size.x < STAGED_WORDS_ROOM else 30))
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(_message)
	panel.item_rect_changed.connect(_base)
	if staged or (not _rows() and get_viewport().get_visible_rect().size.y >= STRIP_KEPT_FROM):
		# The strip keeps the height of its longest words, so nothing over it moves when they change.
		_message.custom_minimum_size.y = _message.get_line_height() * STAGED_LINES + _message.get_theme_constant("line_spacing") * (STAGED_LINES - 1)
	panel.minimum_size_changed.connect(_fit_boxes)
	_more = LillomonWidgets.text("▼", 24, LillomonPalette.MUTED)
	_more.size_flags_vertical = Control.SIZE_SHRINK_END
	_more.modulate.a = 0.0
	line.add_child(_more)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 6 if _rows() else 10)
	_menu.minimum_size_changed.connect(_fit_boxes)
	choices_in.add_child(_menu)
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
	side.add_theme_constant_override("separation", -20 if _rows() else 0)
	var box := LillomonWidgets.panel(CARD_PAD if _rows() else 12)
	box.add_theme_stylebox_override("panel", _plate(who))
	box.clip_contents = true
	box.resized.connect(_room_changed.bind(box, who, false))
	if who == "foe":
		box.gui_input.connect(_plate_touched)
	side.resized.connect(_room_changed.bind(side, who, true))
	var inside := VBoxContainer.new()
	box.add_child(inside)
	var top := HBoxContainer.new()
	inside.add_child(top)
	var name := LillomonWidgets.text("", 28, LillomonPalette.INK if who == "mine" else Color.WHITE, true)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name)
	# The seals of the team have a slim row of their own over the name, so the name is always whole.
	var count := HBoxContainer.new()
	count.add_theme_constant_override("separation", -2)
	count.alignment = BoxContainer.ALIGNMENT_END
	inside.add_child(count)
	inside.move_child(count, 0)
	if who == "foe":
		_team_count = count
	else:
		_party_count = count
	var level := LillomonWidgets.text("", 24, LillomonPalette.MUTED if who == "mine" else Color(1, 1, 1, 0.85))
	top.add_child(level)
	if who == "foe":
		var ask := LillomonWidgets.chip("?", Color.WHITE)
		ask.name = "Ask"
		ask.add_theme_color_override("font_color", PLATE)
		ask.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(ask)
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 6)
	chips.add_theme_constant_override("v_separation", 4)
	chips.resized.connect(_widen_call.bind(who))
	# Sideways the box is one line and the bars, and no wider than it needs: it stays above the heads.
	# A creature that lunges passes behind a plate, never over what it says.
	box.z_index = 2
	if _rows():
		box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		box.custom_minimum_size.x = _seats[who]
		name.size_flags_horizontal = Control.SIZE_FILL
	inside.add_child(chips)
	var stages := HFlowContainer.new()
	stages.add_theme_constant_override("h_separation", 6)
	stages.add_theme_constant_override("v_separation", 4)
	stages.visible = false
	inside.add_child(stages)
	var bar := LillomonWidgets.bar(LillomonPalette.HP)
	var health := _bar_row(bar, LillomonWidgets.health_mark(LillomonPalette.ACCENT, 2), "Health", who == "mine")
	inside.add_child(health)
	if who == "foe":
		_foe_aliento = LillomonWidgets.bar(LillomonPalette.ALIENTO, 6)
		inside.add_child(_bar_row(_foe_aliento, LillomonWidgets.breath_mark(LillomonPalette.ALIENTO, 2), "Breath", false))
	if who == "mine":
		var number: Label = health.find_child("Number", true, false)
		bar.value_changed.connect(func(value: float) -> void: number.text = "%d/%d" % [roundi(value), roundi(bar.max_value)])
		_aliento = LillomonWidgets.bar(LillomonPalette.ALIENTO, 10)
		var breath := _bar_row(_aliento, LillomonWidgets.breath_mark(LillomonPalette.ALIENTO, 2), "Breath", true)
		inside.add_child(breath)
		_aliento_text = breath.find_child("Number", true, false)
		_xp = LillomonWidgets.bar(LillomonPalette.XP, 6)
		inside.add_child(_xp)
	var seat := Control.new()
	if _rows():
		# The box hangs from its seat, whose height is what the screen can spare (_fit_boxes). The
		# foe's hangs further left than its half of the screen, to leave the trainer in sight.
		seat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seat.z_index = 2
		seat.add_child(box)
		box.position.x = -_seats.pull if who == "foe" else 0.0
		box.minimum_size_changed.connect(_fit_boxes)
		side.add_child(seat)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(gap)
	var tall := float(SPRITE * PIXEL)
	var sprite := LillomonWidgets.creature(_monster(who).species, tall, who == "mine")
	sprite.pivot_offset = Vector2(tall / 2.0, tall)
	# A container sets its children back to their plain size each time it lays them out.
	side.sort_children.connect(func() -> void:
		if battle != null and _sides.get(who, {}).get("sprite") == sprite:
			sprite.scale = _full(who))
	LillomonEffects.flashing(sprite)
	sprite.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sprite.z_index = 1
	side.add_child(sprite)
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
	if who == "foe" and _figure_shown():
		var figure := _trainer_figure(tall)
		spot.add_child(figure)
	if who == "foe" and not _rows():
		var back := Control.new()
		back.custom_minimum_size.y = FOE_BACK
		side.add_child(back)
	_sides[who] = {"name": name, "level": level, "chips": chips, "stages": stages, "bar": bar, "sprite": sprite, "pose": pose,
		"top": top, "inside": inside, "box": box, "seat": seat, "spot": spot, "shadow": shadow}
	return side


## Letting go of the foe's plate opens the chart: on the press, its release would land on the list.
func _plate_touched(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and _overlay == null:
		_open_elements()


## A status box as a plate of the road: the foe's blue with a white edge, the player's own paper.
func _plate(who: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	var mine := who == "mine"
	style.bg_color = LillomonPalette.PAPER if mine else PLATE
	style.border_color = LillomonPalette.INK if mine else Color.WHITE
	style.set_border_width_all(4)
	style.set_corner_radius_all(10)
	style.anti_aliasing = false
	if not mine:
		style.shadow_color = LillomonPalette.INK
		style.shadow_size = 2
	style.set_content_margin_all(CARD_PAD + 4 if _rows() else 14)
	return style


## The post a plate stands on, `tall` at least.
func _post(tall: float) -> Control:
	var room := Control.new()
	room.name = "Post"
	room.custom_minimum_size.y = tall
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var post := ColorRect.new()
	post.color = POST
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post.anchor_left = 0.5
	post.anchor_right = 0.5
	post.offset_left = -5.0
	post.offset_right = 5.0
	post.offset_top = -4.0
	post.offset_bottom = minf(tall, POST_SEEN)
	room.add_child(post)
	return room


## Upright, each plate stands beside its creature: the foe's over the player's creature, which
## is the near one, and the player's own under the foe, which stands further back.
func _cross_boxes() -> void:
	var mine: Dictionary = _sides.mine
	var foe: Dictionary = _sides.foe
	var near: VBoxContainer = mine.sprite.get_parent()
	var far: VBoxContainer = foe.sprite.get_parent()
	var head := _post(POST_HEAD)
	near.add_child(foe.box)
	near.move_child(foe.box, mine.sprite.get_index())
	near.add_child(head)
	near.move_child(head, mine.sprite.get_index())
	mine["head"] = head
	# On a tall screen the ground between the two is under the far one's feet, and the player's
	# plate stays down beside their own creature.
	var ground := Control.new()
	_between = ground
	ground.custom_minimum_size.y = _depth()
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	far.add_child(ground)
	far.add_child(mine.box)
	far.add_child(_post(POST_FOOT))


## Staged, `who`'s plate on its post, to stand beside its creature on the creature's own ground.
func _beside(who: String) -> Control:
	var holder := VBoxContainer.new()
	holder.alignment = BoxContainer.ALIGNMENT_END
	holder.add_theme_constant_override("separation", 0)
	holder.custom_minimum_size.x = STAGED_PLATE[who]
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(_sides[who].box)
	holder.add_child(_post(STAGED_POST))
	return holder


func _depth() -> float:
	return _deep


## Upright, once the screen is laid out, brings the far creature's feet to their place in the
## scene; true when it moved them. What stands there, its plate and its trainer stay on the screen.
func _settle_depth() -> bool:
	if _wide() or not is_instance_valid(_between) or not is_instance_valid(_message) or _deep_tries >= DEPTH_TRIES:
		return false
	var scene := _message.global_position.y - global_position.y
	var feet := _feet(_sides.foe.sprite)
	var top := minf(_standing("foe").position.y, _sides.foe.box.global_position.y) - global_position.y
	var figure: Control = _sides.foe.spot.get_node_or_null("Trainer")
	if figure != null:
		top = minf(top, figure.global_position.y - global_position.y)
	var wanted := maxf(scene * DEPTH_FEET, _standing("mine").position.y - global_position.y - scene * DEPTH_GAP)
	wanted = maxf(wanted, feet - top + EDGE_CLEAR)
	var deep := maxf(0.0, _deep + feet - wanted)
	if absf(deep - _deep) < 2.0:
		return false
	_deep_tries += 1
	_deep = deep
	_between.custom_minimum_size.y = deep
	for who: String in _sides:
		_size_up(who)
	return true


## A bar of a status box with its `mark` in front, so it is told by more than its colour; `numbered`
## leaves room after it for what it holds in numbers, which only the player's own bars say.
func _bar_row(bar: ProgressBar, mark: TextureRect, called: String, numbered: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	mark.name = called
	row.add_child(mark)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(bar)
	if numbered:
		# The number lies over its room and not in it, so the row is no taller than its bar's mark.
		var room := Control.new()
		room.custom_minimum_size = Vector2(NUMBER_ROOM, 20)
		room.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(room)
		var number := LillomonWidgets.text("", 20, LillomonPalette.INK)
		number.name = "Number"
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		number.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		number.offset_top = -8
		number.offset_bottom = 8
		room.add_child(number)
	return row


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
	figure.name = "Trainer"
	figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	figure.size = _trainer_size()
	figure.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	figure.stretch_mode = TextureRect.STRETCH_SCALE
	# Centred on one spot, so a wide figure's head is as clear of the creature as a narrow one's.
	var left: float = (_seats.trainer if _rows() else tall - 26.0) - figure.size.x / 2.0
	if _staged():
		left = SHADOW_LEAST / 2.0 + TRAINER_ASIDE_STAGED - figure.size.x / 2.0
	var spare := maxf(0.0, figure.size.x - figure.size.y * ONE_WIDE)
	var lift := 0.0
	if spare > 0.0:
		# A picture of two: upright it keeps clear of the right edge and stands higher, over the
		# creature in front; sideways it stands lower, under the foe's card.
		left -= PAIR_ASIDE if _rows() else spare / 2.0 + PAIR_ASIDE
		lift = -PAIR_LOWER if _rows() else PAIR_HIGHER
	figure.position = Vector2(left, -tall * (0.28 if _rows() else (TRAINER_BACK_STAGED if _staged() else TRAINER_BACK)) - figure.size.y - lift)
	figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return figure


## The size the trainer's figure is drawn at, nothing for a wild fight.
## A figure that would pass the right edge or the top of the screen steps back in.
func _keep_figure_in() -> void:
	if not _sides.has("foe"):
		return
	var figure: Control = _sides.foe.spot.get_node_or_null("Trainer")
	if figure == null:
		return
	_join_the_pair(figure)
	if _staged():
		# A pair is wider than the room behind their creature: their faces keep clear of its plate.
		var under: float = _sides.foe.box.get_global_rect().end.x - figure.size.x * FIGURE_AIR - figure.global_position.x
		if under > 0.5:
			figure.position.x += under
	if _wide():
		# A short figure, a child's, would stand wholly behind a large creature: it steps out to
		# where its head and chest are seen beside it.
		var seen := _head_and_chest(figure)
		var body := _standing("foe")
		if _short(figure) and body.position.y < seen.position.y and body.intersection(seen).size.x > seen.size.x * HIDDEN_SHARE:
			figure.position.x += body.end.x + APART - seen.position.x
	var over := figure.get_global_rect().end.x - (global_position.x + size.x - EDGE_CLEAR)
	if over > 0.5:
		figure.position.x -= over
	if _wide():
		# With no room beside the creature, the short figure stands in front of it.
		var still := _head_and_chest(figure)
		var body := _standing("foe")
		var hidden: bool = _short(figure) and body.position.y < still.position.y and body.intersection(still).size.x > still.size.x * HIDDEN_SHARE
		figure.z_index = 1 if hidden else 0
	var above := global_position.y + EDGE_CLEAR - figure.global_position.y
	if above > 0.5:
		figure.position.y += above
	if _wide():
		_part_the_pair(figure)


## A picture of two whose second face a large creature covers is cut between them: the first stays
## where they stand and the second, the node "Partner", steps out to the creature's other side, or
## in front of its far end where the screen has no room beside.
func _part_the_pair(figure: TextureRect) -> void:
	var whole := figure.texture
	if figure.size.x <= figure.size.y * ONE_WIDE or whole is AtlasTexture:
		return
	var cut := _between_two(whole)
	var wide := whole.get_size().x
	if cut <= 0.0 or not _covered(_face(figure.global_position + Vector2(figure.size.x * cut / wide, 0.0), figure.size, whole, Rect2(cut, 0.0, wide - cut, whole.get_size().y))):
		return
	var second := Rect2(cut, 0.0, wide - cut, whole.get_size().y)
	var partner := TextureRect.new()
	partner.name = "Partner"
	partner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	partner.stretch_mode = TextureRect.STRETCH_SCALE
	partner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	partner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	partner.texture = _piece(whole, second)
	partner.size = Vector2(figure.size.x * second.size.x / wide, figure.size.y)
	figure.set_meta("whole", whole)
	# The first keeps the picture's width, empty where the second stood, so nothing else moves.
	var first := _piece(whole, Rect2(0.0, 0.0, cut, whole.get_size().y))
	first.margin = Rect2(0.0, 0.0, wide - cut, 0.0)
	figure.texture = first
	figure.add_child(partner)
	var face := _face(Vector2.ZERO, figure.size, whole, second)
	var left := _standing("foe").end.x + APART - face.position.x
	left = minf(left, global_position.x + size.x - EDGE_CLEAR - partner.size.x)
	partner.global_position = Vector2(left, figure.global_position.y)
	face.position += partner.global_position
	partner.z_index = 1 if _covered(face) else 0


## Puts a parted pair back in one picture, so that it is seated again from the start.
func _join_the_pair(figure: TextureRect) -> void:
	if not figure.has_meta("whole"):
		return
	figure.texture = figure.get_meta("whole")
	figure.remove_meta("whole")
	var partner := figure.get_node_or_null("Partner")
	if partner != null:
		figure.remove_child(partner)
		partner.queue_free()


## True when the foe's creature, standing taller than `face`, covers more of it than a face bears.
func _covered(face: Rect2) -> bool:
	var body := _standing("foe")
	return body.position.y < face.position.y and body.intersection(face).size.x > face.size.x * HIDDEN_SHARE


## The face of whoever is drawn in `part` of a picture shown `shown` large with its corner at
## `from`: the top third of what is drawn of them. `from` is where `part` begins on the screen.
func _face(from: Vector2, shown: Vector2, picture: Texture2D, part: Rect2) -> Rect2:
	var drawn := picture.get_image().get_region(Rect2i(part)).get_used_rect()
	var unit := shown / picture.get_size()
	return Rect2(from + Vector2(drawn.position) * unit, Vector2(drawn.size) * unit * Vector2(1.0, 0.34))


## The column of a picture of two where nothing is drawn between them, 0 when they touch.
func _between_two(picture: Texture2D) -> float:
	if _cuts.has(picture):
		return _cuts[picture]
	var image := picture.get_image()
	var found := 0.0
	for x in range(image.get_width() / 3, image.get_width() * 2 / 3):
		var clear := true
		for y in image.get_height():
			if image.get_pixel(x, y).a > 0.1:
				clear = false
				break
		if clear:
			found = float(x)
			break
	_cuts[picture] = found
	return found


func _piece(picture: Texture2D, part: Rect2) -> AtlasTexture:
	var piece := AtlasTexture.new()
	piece.atlas = picture
	piece.region = part
	return piece


## The head and chest of the trainer's `figure` on the screen: the upper half of what is drawn of
## its picture, which for a child starts well under the picture's top.
func _head_and_chest(figure: TextureRect) -> Rect2:
	var texture := figure.texture
	if not _used.has(texture):
		var used := texture.get_image().get_used_rect()
		_used[texture] = Vector2(used.size)
		_used_from[texture] = Vector2(used.position)
	var unit := figure.size / texture.get_size()
	return Rect2(figure.global_position + _used_from.get(texture, Vector2.ZERO) * unit, _used[texture] * unit * Vector2(1.0, 0.5))


## True for a picture of one person who is short, a child: what is drawn starts well under its top.
func _short(figure: TextureRect) -> bool:
	_head_and_chest(figure)
	var one := figure.size.x <= figure.size.y * ONE_WIDE
	return one and _used_from.get(figure.texture, Vector2.ZERO).y > figure.texture.get_size().y * SHORT_FROM


## False for a wild creature, and on a sideways screen too narrow for a figure beside two plates:
## there the plates have the width, and the seals alone say a trainer brings the foes.
func _figure_shown() -> bool:
	return trainer != "" and not (_rows() and _cramped())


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


## One square for each creature of a team with more than one: filled while it stands, hollow once
## it has fallen. A wild creature has no team to count.
func _count_teams() -> void:
	for own: bool in [false, true]:
		var count: HBoxContainer = _party_count if own else _team_count
		var team: Array = battle.party if own else battle.foes
		for old in count.get_children():
			count.remove_child(old)
			old.queue_free()
		count.visible = team.size() > 1 if own else trainer != ""
		if not count.visible:
			continue
		for m: LillomonMonster in team:
			# Only the player's own team tells who is hurt or ailing: the foe's bench keeps that to itself.
			var state := "fallen" if m.fainted() else "standing"
			if own and state == "standing":
				state = "ailing" if m.state != "" else ("hurt" if m.hp * 2 < m.max_hp() else state)
			var out: bool = m == (battle.mine if own else battle.foe) and not m.fainted()
			var ring := (LillomonPalette.BUTTON if own else Color.WHITE) if out else Color.TRANSPARENT
			var token := LillomonWidgets.team_token(state, ring, LillomonPalette.STATE.get(m.state, LillomonPalette.HP))
			if m.fainted():
				token.set_meta(FALLEN, true)
			count.add_child(token)
		_seat_seals("mine" if own else "foe", count)


## On a rows screen the seals share the name's line while name, seals and level fit the plate;
## past that, and on every other screen, they have the row over the name.
func _seat_seals(who: String, count: HBoxContainer) -> void:
	if not _sides.has(who) or not _rows():
		return
	var top: HBoxContainer = _sides[who].top
	var inside: VBoxContainer = _sides[who].inside
	if count.get_parent() != null:
		count.get_parent().remove_child(count)
	# The widest name and level a team can show here, whoever is out when the seals are seated.
	var name: Label = _sides[who].name
	var written := 0.0
	for m: LillomonMonster in (battle.party if who == "mine" else battle.foes):
		written = maxf(written, name.get_theme_font("font").get_string_size(m.name(), HORIZONTAL_ALIGNMENT_LEFT, -1, name.get_theme_font_size("font_size")).x)
	var needed: float = written + SEALS_LEVEL + count.get_combined_minimum_size().x + 16.0
	if needed + 2.0 * CARD_PAD <= _seats[who]:
		top.add_child(count)
		top.move_child(count, _sides[who].name.get_index() + 1)
	else:
		inside.add_child(count)
		inside.move_child(count, 0)
	_place_chips(who)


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


## The size `who`'s creature is drawn at when it stands still: its class's, less what it gave up to fit.
func _full(who: String) -> Vector2:
	return Vector2.ONE * _ladder(who, _less.get(who, 0))


## The one place a creature's size on the screen is decided: its class by its metres, a step
## larger for the near one (the player's) than for the far, in whole screen pixels, `less` of
## them given up. A picture on a larger grid is told by its own width.
func _ladder(who: String, less: int) -> float:
	var species: String = _monster(who).species
	var grid := _grid(species)
	var wanted := maxi(2, LillomonSizes.pixels(species, who == "mine", grid) - less)
	return LillomonSizes.grain(wanted, _unit()) * grid / LillomonSizes.GRID


## Screen pixels a unit of the game takes on this screen.
func _unit() -> float:
	return maxf(0.5, get_viewport().get_final_transform().get_scale().x)


## The side of `species`' picture: asked for every frame a creature breathes, so kept.
func _grid(species: String) -> int:
	if not _grids.has(species):
		_grids[species] = _picture(species).get_width()
	return _grids[species]


func _picture(species: String) -> Texture2D:
	return load("res://assets/creatures/%s.png" % species)


## The drawn part of `who`'s picture as it stands now, in units of the screen: its size.
func _drawn(who: String) -> Vector2:
	var texture: Texture2D = _sides[who].sprite.texture
	if texture == null:
		return Vector2.ONE * SPRITE * PIXEL
	if not _used.has(texture):
		var whole: Texture2D = (texture as AtlasTexture).atlas if texture is AtlasTexture else texture
		_used[texture] = Vector2(whole.get_image().get_used_rect().size)
	var grid := maxf(texture.get_width(), 1.0)
	return _used[texture] * SPRITE * PIXEL / grid * _full(who).x


## Sizes `who`'s creature and what follows it: where it grows from, its shadow, and the post
## over its head.
func _size_up(who: String) -> void:
	var side: Dictionary = _sides[who]
	var frame := float(SPRITE * PIXEL)
	var scale := _full(who).x
	side.sprite.scale = Vector2.ONE * scale
	var from_edge := 0.5
	if scale > 1.0:
		from_edge = 1.0 - GROWS_FROM if who == "foe" else GROWS_FROM
	from_edge = _from.get(who, from_edge)
	side.sprite.pivot_offset.x = frame * from_edge
	var shadow: TextureRect = side.shadow
	shadow.size.x = maxf(SHADOW_LEAST, _drawn(who).x * SHADOW_BEYOND)
	shadow.position.x = (frame - shadow.size.x) / 2.0 + (0.5 - from_edge) * frame * (scale - 1.0)
	if side.has("head"):
		side.head.custom_minimum_size.y = POST_HEAD + _depth() + maxf(0.0, _drawn(who).y - frame - _depth())


## Once the screen is laid out, keeps each creature whole and uncovered: one that reaches under
## its own plate (sideways), off the top, off a side, under a plate beside it or over the other
## creature is moved aside while there is room, and gives up a pixel at a time when there is not.
## A plate that changed its height, with a chip more or less, or a column that did, with a line more
## or less of words, moves what a creature may take: with more room the creatures get their sizes
## back before they are fitted again.
func _room_changed(what: Control, who: String, more_is_room: bool) -> void:
	if _sides.size() < 2 or battle == null or not _sides[who].has("shadow"):
		return
	var tall := what.size.y
	var was: float = _tall_was.get(what, tall)
	if (tall > was) == more_is_room and not is_equal_approx(tall, was) and _resets < RESETS:
		_resets += 1
		for each: String in _sides:
			_less.erase(each)
			_from.erase(each)
			_size_up(each)
	_tall_was[what] = tall
	_passes = 0
	_fit_creatures()


func _fit_creatures() -> void:
	if not is_inside_tree():
		return
	_fit_in = 2
	if not get_tree().process_frame.is_connected(_fit_tick):
		get_tree().process_frame.connect(_fit_tick)


func _fit_tick() -> void:
	_fit_in -= 1
	if _fit_in > 0:
		return
	get_tree().process_frame.disconnect(_fit_tick)
	if battle != null and _sides.size() == 2:
		_fit_now()


func _fit_now() -> void:
	if _settle_depth():
		_fit_creatures()
		return
	_keep_figure_in()
	var wide := get_viewport().get_visible_rect().size.x
	var frame := float(SPRITE * PIXEL)
	var changed := false
	for who: String in ["foe", "mine"]:
		var side: Dictionary = _sides[who]
		if not is_instance_valid(side.sprite) or not is_instance_valid(side.box):
			return
		var ceiling: float = side.box.get_global_rect().end.y if _rows() else global_position.y
		var feet: float = _feet(side.sprite) + global_position.y
		var moved := 0
		for attempt in 20:
			var body := _standing(who)
			var room := Vector2(EDGE_CLEAR, wide - EDGE_CLEAR)
			if who == "mine":
				room.y = minf(room.y, _standing("foe").position.x + OVERLAP)
			for other: String in ["mine", "foe"]:
				var plate: Rect2 = _sides[other].box.get_global_rect()
				if _rows() or plate.end.y <= body.position.y or plate.position.y >= body.end.y:
					continue
				if plate.get_center().x > body.get_center().x:
					room.y = minf(room.y, plate.position.x - PLATE_CLEAR)
				else:
					room.x = maxf(room.x, plate.end.x + PLATE_CLEAR)
			var cut: bool = body.size.x > room.y - room.x or feet - body.size.y < ceiling
			if who == "mine" and not _wide() and (_column.get_parent() as Control).get_combined_minimum_size().y > size.y:
				# The near one stands so tall that the screen no longer holds the foe's plate over it.
				cut = true
			var over := 0.0
			if body.position.x < room.x:
				over = room.x - body.position.x
			elif body.end.x > room.y:
				over = room.y - body.end.x
			var scale: float = side.sprite.scale.x
			if not cut and absf(over) <= 0.5:
				break
			changed = true
			if not cut and moved < 3 and absf(scale - 1.0) > 0.01:
				moved += 1
				_from[who] = clampf(side.sprite.pivot_offset.x / frame + over / (frame * (1.0 - scale)), -1.0, 2.0)
				_size_up(who)
				continue
			if _less.get(who, 0) >= LEAST_GIVEN:
				break
			_less[who] = _less.get(who, 0) + 1
			moved = 0
			_from.erase(who)
			_size_up(who)
	_passes += 1
	if changed and _passes < FIT_PASSES:
		_fit_creatures()


## Where the drawn part of `who`'s creature stands once it has come in.
func _standing(who: String) -> Rect2:
	var side: Dictionary = _sides[who]
	var body := _body(who)
	body.position.x += side.get("home", side.sprite.position).x - side.sprite.position.x
	return body


## Where the drawn part of `who`'s creature is on the screen.
func _body(who: String) -> Rect2:
	var drawn := _drawn(who)
	var at := _centre(who) + global_position
	return Rect2(at - drawn / 2.0, drawn)


## The drawn part of `who`'s creature on the screen, wherever in its picture it is drawn.
func _outline(who: String) -> Rect2:
	var sprite: TextureRect = _sides[who].sprite
	# Asked for every frame a card is up, and reading a picture back is slow.
	if not _parts.has(sprite.texture):
		_parts[sprite.texture] = sprite.texture.get_image().get_used_rect()
	var used: Rect2i = _parts[sprite.texture]
	var wide := float(sprite.texture.get_width())
	var unit := SPRITE * PIXEL / wide * _full(who).x
	var left := wide - used.end.x if sprite.flip_h else float(used.position.x)
	var tall := used.size.y * unit
	return Rect2(sprite.global_position.x + left * unit, sprite.global_position.y + sprite.size.y * sprite.scale.y - tall, used.size.x * unit, tall)


## Shows `who`'s creature as it is now: its picture, name, level, bars and what ails it.
func _refresh(who: String) -> void:
	_shown[who] = battle.mine if who == "mine" else battle.foe
	var m := _monster(who)
	var side: Dictionary = _sides[who]
	_count_teams()
	side.name.text = m.name()
	side.level.text = texts.t("level") % m.level
	side.sprite.texture = LillomonWidgets.grounded(_art(who, m.species, ""))
	side.sprite.modulate = Color.WHITE
	_less.erase(who)
	_from.erase(who)
	_size_up(who)
	_passes = 0
	_resets = 0
	_deep_tries = 0
	_fit_creatures()
	LillomonEffects.glowing(side.sprite, LEGEND_GLOW if LillomonBestiary.legendary(m.species) else 0.0)
	LillomonEffects.aura(side.sprite, "" if _hurried() else m.species, float(SPRITE * PIXEL), PIXEL / _full(who).x)
	pose(who, REST)
	side.bar.max_value = m.max_hp()
	side.bar.value = m.hp
	side.bar.value_changed.emit(side.bar.value)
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
		chips.add_child(_call_chip())
	if who == "foe" and battle.rush:
		chips.add_child(LillomonWidgets.chip(texts.t("trastienda_subidon"), LillomonPalette.GOLD))
	_place_chips(who)
	_widen_call(who)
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


## What the leader's creature has called, as the chip that stands out from the rest: ink with a gold
## edge, larger, and upright on a line of its own.
func _call_chip() -> Label:
	var chip := LillomonWidgets.chip(texts.t("calls") % called_label(), WARNING)
	chip.name = "Called"
	chip.add_theme_font_size_override("font_size", roundi(22 * LillomonFonts.SCALE))
	chip.add_theme_color_override("font_color", LillomonPalette.INK)
	var style: StyleBoxFlat = chip.get_theme_stylebox("normal")
	style.border_color = LillomonPalette.INK
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	return chip


## Upright, the call is as wide as `who`'s row of chips, so no other chip stands beside it.
func _widen_call(who: String) -> void:
	if _built_wide or not _sides.has(who):
		return
	var chips: HFlowContainer = _sides[who].chips
	var called := chips.find_child("Called", false, false) as Label
	if called != null and chips.size.x > 0.0 and called.custom_minimum_size.x != chips.size.x:
		called.custom_minimum_size.x = chips.size.x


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
		inside.move_child(chips, top.get_index() + 1)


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
	# Around the size it has at each moment, which the fit may change while it breathes.
	var swell := func(by: float) -> void:
		if _sides.has(who) and _sides[who].sprite == sprite:
			sprite.scale = Vector2(1.0 + 0.02 * by, 1.0 - 0.03 * by) * _full(who)
	breath.tween_method(swell, 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	breath.tween_method(swell, 1.0, 0.0, 0.9).set_trans(Tween.TRANS_SINE)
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
	_backdrop.far = _feet(foe)
	_backdrop.feet = _feet(mine)
	if _stars != null:
		_stars.queue_redraw()
	_base()


## Keeps the backdrop's base under the message box, whose height changes with its words.
func _base() -> void:
	if is_instance_valid(_message) and is_instance_valid(_backdrop):
		# Staged, the scene reaches the foot of the screen and the words and choices lie over it.
		_backdrop.base = -1.0 if _staged() else _message.global_position.y - global_position.y - (14.0 if _rows() else 26.0)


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
	if not _hurried():
		_arrive()


## The fight arrives: the trainer steps in behind their creature, and the words and the buttons
## come up after the creatures. Nothing waits for it, and a choice can be made at once.
func _arrive() -> void:
	var figure: Control = _sides.foe.spot.get_node_or_null("Trainer")
	if figure != null:
		var home := figure.position
		figure.position.x += 420.0
		figure.create_tween().tween_property(figure, "position", home, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for part: Control in [_message.get_parent().get_parent(), _menu, _sides.mine.box, _sides.foe.box]:
		part.modulate.a = 0.0
		var rise := part.create_tween()
		rise.tween_interval(0.1)
		rise.tween_property(part, "modulate:a", 1.0, 0.18)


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
	_sides[who]["home"] = home
	sprite.position.x += -500.0 if who == "mine" else 500.0
	var slide := sprite.create_tween()
	# Only across: the layout may still move it up or down while it comes in.
	slide.tween_property(sprite, "position:x", home.x, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	slide.tween_callback(func() -> void:
		if _sides.has(who):
			_sides[who].erase("home")
			(_sides[who].sprite.get_parent() as Container).queue_sort())


## The middle of `who`'s creature, in this screen's coordinates.
func _centre(who: String) -> Vector2:
	var sprite: Control = _sides[who].sprite
	var frame := float(SPRITE * PIXEL)
	return Vector2(sprite.global_position.x - global_position.x + frame / 2.0 * sprite.scale.x, _feet(sprite) - _drawn(who).y / 2.0)


## Where the feet of a creature's `sprite` are, down this screen: its frame's lower edge, at
## whatever size it is drawn.
func _feet(sprite: Control) -> float:
	return sprite.global_position.y - global_position.y + sprite.size.y * sprite.scale.y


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


## True on a sideways screen with room for the staging: the scene over the whole of it, the near
## creature at the left over the words, the far one up at the right over the choices.
func _staged() -> bool:
	var view := get_viewport().get_visible_rect().size
	return _wide() and view.x >= STAGED_ROOM and view.x >= view.y * STAGED_SHAPE


## True on a sideways screen too small for the staging: the plates hang over the creatures' heads
## and the choices lie in rows under the words.
func _rows() -> bool:
	return _wide() and not _staged()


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
	_aliento_text.text = "%d/%d" % [mine.aliento, mine.max_aliento()]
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
	var upright := not _rows()
	var ranks := HBoxContainer.new()
	ranks.alignment = BoxContainer.ALIGNMENT_CENTER
	ranks.add_theme_constant_override("separation", 8)
	if upright or (mine.rank() > 0 and narrow):
		_menu.add_child(ranks)
	if mine.rank() > 0:
		var rank_name := LillomonWidgets.text(texts.t("rank"), 22, Color.WHITE, true)
		rank_name.add_theme_constant_override("outline_size", 8)
		rank_name.add_theme_color_override("font_outline_color", LillomonPalette.INK)
		ranks.add_child(rank_name)
		var tall := RANK_LOW if narrow else (ROW_WIDE if _rows() else (ROW_STAGED if _staged() else ROW))
		for r in mine.rank() + 1:
			var pick := LillomonWidgets.button(str(r + 1), func() -> void:
				_rank_cap = r
				_fill_menu(), 30, tall)
			pick.custom_minimum_size.x = tall if upright else 84
			var chosen: bool = r == mini(_rank_cap, mine.rank())
			if chosen:
				pick.set_meta(PICKED, true)
			if chosen or upright:
				# Upright the strengths are stamps of the pass: round, the chosen one inked in gold.
				var face := LillomonWidgets.paper(4)
				face.bg_color = LillomonPalette.XP if chosen else STAMP_OFF
				if upright:
					face.set_corner_radius_all(tall / 2)
					face.border_color = LillomonPalette.GOLD if chosen else LillomonPalette.MUTED
					face.set_border_width_all(4)
				for state in ["normal", "hover", "pressed"]:
					pick.add_theme_stylebox_override(state, face)
				for state in ["font_color", "font_hover_color", "font_pressed_color"]:
					pick.add_theme_color_override(state, LillomonPalette.INK if chosen else LillomonPalette.MUTED)
				pick.add_theme_constant_override("outline_size", 0)
			ranks.add_child(pick)
	var grid := GridContainer.new()
	grid.columns = LillomonTechniques.KNOWN if _rows() else 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_menu.add_child(grid)
	for t in mine.techniques():
		grid.add_child(_technique_button(t))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	if upright:
		row = ranks
		var apart := Control.new()
		apart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		apart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ranks.add_child(apart)
	else:
		_menu.add_child(row)
		if ranks.get_child_count() > 0 and ranks.get_parent() == null:
			row.add_child(ranks)
	var actions := [[texts.t("rest"), func() -> void: _choose(LillomonTechniques.REST), true, "rest"],
		[texts.t("team"), _open_team_or_say_why, battle.party.size() > 1, "team"],
		[texts.t("bag"), _open_bag, not _carried().is_empty(), "bag"],
		[texts.t("run"), _run, battle.wild, "run"], ["?", _open_help, true, "help"]]
	for a in actions:
		if not a[2]:
			continue
		if upright and a[3] == "rest":
			grid.add_child(_rest_card(a[1]))
			continue
		var b := LillomonWidgets.button(a[0], a[1], (18 if upright and a[0] != "?" else 20) if _cramped() or upright else 24, ROW_WIDE if _rows() else (ROW_STAGED if _staged() else ROW))
		if upright:
			_sign(b, a[3])
		else:
			if a[3] in ["team", "bag", "run"]:
				_sign_colour(b, a[3])
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.size_flags_stretch_ratio = 0.4 if a[0] == "?" else 1.0
			if a[3] == "rest":
				_dress_rest(b)
		row.add_child(b)
	if not get_tree().process_frame.is_connected(_wire_focus):
		get_tree().process_frame.connect(_wire_focus, CONNECT_ONE_SHOT)


## Once the choices are laid out, says by hand where the focus goes from each: along its own row to
## the next one, and up or down to the nearest of the row beside. Left to itself the search jumps
## rows where the gaps along one are wider than those between two.
func _wire_focus() -> void:
	if not is_instance_valid(_menu) or battle == null:
		return
	var rows: Array = []
	for b: Button in _menu.find_children("*", "Button", true, false):
		if b.is_queued_for_deletion() or not b.is_visible_in_tree() or b.focus_mode == Control.FOCUS_NONE:
			continue
		var at := b.get_global_rect()
		var found := false
		for row: Array in rows:
			var first: Rect2 = (row[0] as Button).get_global_rect()
			if at.position.y < first.end.y - 4.0 and at.end.y > first.position.y + 4.0:
				row.append(b)
				found = true
				break
		if not found:
			rows.append([b])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0].global_position.y < b[0].global_position.y)
	for i in rows.size():
		var row: Array = rows[i]
		row.sort_custom(func(a: Button, b: Button) -> bool: return a.global_position.x < b.global_position.x)
		for j in row.size():
			var b: Button = row[j]
			b.focus_neighbor_left = b.get_path_to(row[maxi(0, j - 1)])
			b.focus_neighbor_right = b.get_path_to(row[mini(row.size() - 1, j + 1)])
			# Past the first and the last row the search is left alone: a list open over the fight is there.
			b.focus_neighbor_top = b.get_path_to(_nearest(rows[i - 1], b)) if i > 0 else NodePath("")
			b.focus_neighbor_bottom = b.get_path_to(_nearest(rows[i + 1], b)) if i < rows.size() - 1 else NodePath("")


func _nearest(row: Array, to: Button) -> Button:
	var x := to.get_global_rect().get_center().x
	var best: Button = row[0]
	for b: Button in row:
		if absf(b.get_global_rect().get_center().x - x) < absf(best.get_global_rect().get_center().x - x):
			best = b
	return best


## Upright, one of the small buttons beside the strengths: a sign of the road in its colour, with
## its picture over its word.
func _sign(b: Button, what: String) -> void:
	b.custom_minimum_size.x = (HELP_STAGED if _staged() else HELP_UPRIGHT) if what == "help" else (SIGN_STAGED if _staged() else SIGN_UPRIGHT)
	_sign_colour(b, what, 4, 40 if what != "help" else -1)
	if what == "help":
		b.add_theme_font_size_override("font_size", roundi(30 * LillomonFonts.BUTTON_SCALE))
		return
	var drawn := LillomonWidgets.icon(what, Color.WHITE, 3)
	drawn.size = drawn.custom_minimum_size
	drawn.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_KEEP_SIZE)
	drawn.position.y += 8
	b.add_child(drawn)


## Gives `b` the colour of the road's sign for `what`; `side` and `top` are its margins, when given.
func _sign_colour(b: Button, what: String, side := -1, top := -1) -> void:
	var colour: Color = SIGN[what]
	var styles := LillomonWidgets.coloured(colour, 0.4, 0.4)
	styles["disabled"] = styles["normal"].duplicate()
	for state: String in styles:
		var style: StyleBoxFlat = styles[state]
		if side >= 0:
			style.content_margin_left = side
			style.content_margin_right = side
		if top >= 0:
			style.content_margin_top = top
			style.content_margin_bottom = 12
		b.add_theme_stylebox_override(state, style)


## Upright, Rest is the fourth of the four cards: the mark of breath on its tile, and what it gives.
func _rest_card(action: Callable) -> Button:
	var b := LillomonWidgets.button(texts.t("rest"), action, HALF_FONT, CARD_STAGED if _staged() else CARD)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var urged := _breathless() != ""
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style: StyleBoxFlat = LilloTheme.box(LillomonPalette.BUTTON, LillomonPalette.XP if urged and state != "pressed" else LillomonPalette.BUTTON_LIP, state == "pressed", LillomonWidgets.CORNER)
		if state == "disabled":
			style = get_theme_stylebox("disabled", "Button").duplicate()
		style.content_margin_left = HALF_TILE + 10
		style.content_margin_top = 10
		style.content_margin_bottom = 48
		if urged and state in ["normal", "hover"]:
			style.border_color = LillomonPalette.XP
			style.set_border_width_all(4)
		b.add_theme_stylebox_override(state, style)
	b.add_child(_tile("viento", LillomonPalette.BUTTON_LIP, "Breath"))
	var brief := LillomonWidgets.text(texts.t("rest_brief"), BRIEF_FONT, Color.WHITE)
	brief.name = "Brief"
	brief.add_theme_constant_override("outline_size", 6)
	brief.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	brief.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brief.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	brief.offset_left = HALF_TILE + 10
	brief.offset_top = -52
	brief.offset_bottom = -16
	b.add_child(brief)
	if urged:
		b.set_meta(LilloKeys.LEAD, true)
	return b


## The tile at the left of a half-width card, `colour`, with the small picture `drawn` on it.
func _tile(drawn: String, colour: Color, called := "Tile") -> ColorRect:
	var tile := ColorRect.new()
	tile.name = called
	tile.color = colour
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.anchor_bottom = 1.0
	tile.offset_left = 4.0
	tile.offset_top = 4.0
	tile.offset_right = HALF_TILE
	tile.offset_bottom = -12.0
	var picture := LillomonWidgets.icon(drawn, Color.WHITE, 4)
	picture.size = picture.custom_minimum_size
	picture.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	tile.add_child(picture)
	return tile


## Rest wears the mark of breath, which is what it gives back; when the creature can pay for no
## technique it has a gold edge and a controller starts on it.
func _dress_rest(rest: Button) -> void:
	if not _cramped():
		var mark := LillomonWidgets.breath_mark(Color.WHITE, 3)
		mark.name = "Breath"
		mark.size = mark.custom_minimum_size
		mark.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT, Control.PRESET_MODE_KEEP_SIZE)
		mark.position += Vector2(14, -4)
		rest.add_child(mark)
		rest.size_flags_stretch_ratio = 1.3
		for state in ["normal", "hover", "pressed", "disabled"]:
			var roomy: StyleBox = get_theme_stylebox(state, "Button").duplicate()
			roomy.content_margin_left = REST_MARK_ROOM
			rest.add_theme_stylebox_override(state, roomy)
	if _breathless() == "":
		return
	rest.set_meta(LilloKeys.LEAD, true)
	for state in ["normal", "hover"]:
		var edged := LilloTheme.box(LillomonPalette.BUTTON, LillomonPalette.XP, false, LillomonWidgets.CORNER)
		edged.content_margin_left = REST_MARK_ROOM if rest.has_node("Breath") else edged.content_margin_left
		edged.border_width_left = 4
		edged.border_width_right = 4
		edged.border_width_top = 4
		rest.add_theme_stylebox_override(state, edged)


## True when a technique's button has a second line under its name: on a tall upright screen and on
## a sideways one wide enough for three such buttons.
func _two_lines() -> bool:
	var view := get_viewport().get_visible_rect().size
	return view.x >= CARD_WIDE_ROOM if _rows() else true


## True when three techniques side by side leave their names little room: they are written smaller
## and the mark of a hit's edge goes to a corner.
func _tight() -> bool:
	return _rows() and not _two_lines()


## The button of technique `t`: its cost, its name at the strength chosen, what it does in a line
## under it where there is room, and how a hit fares against the foe when its species has been met.
func _technique_button(t: String) -> Button:
	var mine := battle.mine
	var r := LillomonBattle.best_rank(mine, t, _rank_cap)
	var shown := r if r >= 0 else 0
	var lines := _two_lines()
	var tall := (CARD_WIDE if _rows() else (CARD_STAGED if _staged() else CARD)) if lines else (ROW_WIDE if _rows() else ROW)
	var b := LillomonWidgets.button(LillomonTechniques.label(t, shown, texts.language), func() -> void:
		if _held:
			_held = false
			return
		_choose(LillomonBattle.at(t, _rank_cap)), HALF_FONT if not _rows() else (TECHNIQUE_FONT_CRAMPED if _tight() else TECHNIQUE_FONT), tall)
	_opens_its_card_when_held(b, t)
	var payable := LillomonBattle.can_use(mine, t)
	var colour: Color = LillomonPalette.ELEMENT[LillomonTechniques.element(t)]
	var styles := LillomonWidgets.coloured(colour)
	if not payable:
		var spent := LillomonPalette.INK.lightened(0.12)
		styles["disabled"] = LilloTheme.box(spent, spent.darkened(0.3), false, LillomonWidgets.CORNER)
		b.add_theme_color_override("font_disabled_color", Color(LillomonPalette.PAPER, 0.6))
	var cost := LillomonWidgets.breath_cost(LillomonBattle.cost(mine, t, shown))
	var word := not _rows()
	var left := COST_ROOM if _narrow() else mini(COST_END, roundi(cost.get_combined_minimum_size().x) + 26)
	var right := 10 if _tight() else (EDGE_ROOM_WORD if word else EDGE_ROOM)
	var half := not _rows()
	if half:
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		left = roundi(HALF_TILE) + 10
		right = roundi(cost.get_combined_minimum_size().x) + 20
	if not styles.has("disabled"):
		# While a turn is told every button is off: this one keeps its two lines where they are.
		styles["disabled"] = get_theme_stylebox("disabled", "Button").duplicate()
	for state: String in styles:
		var style: StyleBox = styles[state]
		style.content_margin_left = left
		style.content_margin_right = right
		if lines:
			style.content_margin_top = 6 if _rows() else 10
			style.content_margin_bottom = 40 if _rows() else 48
		b.add_theme_stylebox_override(state, style)
	cost.name = "Cost"
	if half:
		cost.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		cost.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		cost.offset_left = -12.0
		cost.offset_right = -12.0
		cost.offset_top = 10.0
		cost.offset_bottom = 10.0
		var spent_tile := LillomonPalette.INK.lightened(0.05)
		b.add_child(_tile(LillomonTechniques.element(t), colour.darkened(0.25) if payable else spent_tile))
	else:
		cost.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
		cost.position = Vector2(14, -18 - 4)
	if not payable:
		cost.modulate = LillomonPalette.HP_LOW
	b.add_child(cost)
	if lines:
		var said := LillomonWidgets.technique_brief(t, shown, texts, true) if payable else texts.t("no_breath")
		if half and payable and LillomonTechniques.hits(t):
			said = "%s · %d" % [texts.t("element_" + LillomonTechniques.element(t)), LillomonTechniques.power(t, shown)]
		var brief := LillomonWidgets.text(said, BRIEF_FONT, Color.WHITE if payable else LillomonPalette.HP_LOW)
		brief.name = "Brief"
		brief.add_theme_constant_override("outline_size", 6)
		brief.add_theme_color_override("font_outline_color", LillomonPalette.INK)
		brief.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		brief.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		brief.mouse_filter = Control.MOUSE_FILTER_IGNORE
		brief.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		brief.offset_left = left
		brief.offset_right = -right
		if half:
			brief.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			brief.offset_right = -8.0
			brief.clip_text = true
		brief.offset_top = -44 if _rows() else -52
		brief.offset_bottom = -12 if _rows() else -16
		b.add_child(brief)
	if LillomonTechniques.hits(t):
		var edge := _edge(t, word) if payable or not half else null
		if edge != null:
			b.add_child(edge)
			if half:
				edge.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
				edge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
				edge.grow_vertical = Control.GROW_DIRECTION_BEGIN
				edge.offset_left = -EDGE_LIP
				edge.offset_right = -EDGE_LIP
				edge.offset_top = -18.0
				edge.offset_bottom = -18.0
				# A double one's words are long: the element, already on the tile, leaves its line to the power.
				var line := b.get_node_or_null("Brief") as Label
				var tag_wide := edge.get_combined_minimum_size().x + EDGE_LIP + 6.0
				if line != null:
					var whole := line.text
					b.resized.connect(func() -> void:
						line.text = whole
						if left + _words_wide(line) + tag_wide > b.size.x:
							line.text = str(LillomonTechniques.power(t, shown)))
			elif _tight():
				edge.position = Vector2(16.0, 0.0)
			else:
				# Anchored by its right end, so it grows away from the lip whatever its word measures.
				edge.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
				edge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
				edge.grow_vertical = Control.GROW_DIRECTION_BOTH
				edge.offset_left = -EDGE_LIP
				edge.offset_right = -EDGE_LIP
				edge.offset_top = -4.0
				edge.offset_bottom = -4.0
		if LillomonTechniques.reacts(LillomonTechniques.element(t), battle.foe.state):
			var spark := LillomonEffects.spark_mark(SPARK, LillomonPalette.XP)
			spark.name = "Spark"
			spark.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			spark.position += Vector2(-SPARK - 4.0 - (cost.get_combined_minimum_size().x + 14.0 if half else 0.0), 2.0)
			b.add_child(spark)
	b.disabled = not payable
	b.set_meta(LilloKeys.LEAD, true)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


## How wide the words of `line` are, whatever it is cut to.
func _words_wide(line: Label) -> float:
	return line.get_theme_font("font").get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.get_theme_font_size("font_size")).x


## How a hit of `t` fares against the foe, for its button: an arrow up or down, with its `word` on a
## tag of its colour where there is room, a strong one's arrow hopping; a word and a
## colour of their own, or two arrows with no word, when both of the foe's elements count the same way; null for a plain hit.
func _edge(t: String, word: bool) -> Control:
	var result := LillomonElements.against(LillomonTechniques.element(t), battle.foe.elements())
	var effect := LillomonElements.reads(result)
	var twice := LillomonElements.twice(result)
	if effect == 0:
		return null
	var edge := HBoxContainer.new()
	edge.name = "Edge"
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.add_theme_constant_override("separation", 6)
	var small := _tight()
	# A strong one's word stands on gold when it is double, so one arrow is enough beside it.
	for i in 2 if twice and not word else 1:
		var colour: Color = LillomonPalette.HP if effect > 0 else (LillomonPalette.ACCENT if twice else LillomonPalette.HP_LOW)
		var mark := LillomonWidgets.arrow(effect > 0, colour, 16.0 if small else 26.0)
		mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		edge.add_child(mark)
		if effect > 0 and not _hurried():
			var drawn: Control = mark.get_node("Arrow")
			var hop := drawn.create_tween().set_loops()
			hop.tween_property(drawn, "position:y", -3.0, 0.35).set_trans(Tween.TRANS_SINE)
			hop.tween_property(drawn, "position:y", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	if not word:
		return edge
	var super_hit := effect > 0 and twice
	var says := ("edge_strong" if effect > 0 else "edge_weak") + ("_twice" if twice else "")
	var said := LillomonWidgets.text(texts.t(says), 20, LillomonPalette.INK if super_hit else Color.WHITE, true)
	edge.add_child(said)
	edge.name = "Row"
	var tag := PanelContainer.new()
	tag.name = "Edge"
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = LillomonPalette.XP if super_hit else (LillomonPalette.RISE if effect > 0 else LillomonPalette.INK)
	style.border_color = Color.WHITE if effect > 0 else (LillomonPalette.ACCENT if twice else LillomonPalette.HP_LOW)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 6
	style.content_margin_right = 7
	style.content_margin_top = 0
	style.content_margin_bottom = 1
	tag.add_theme_stylebox_override("panel", style)
	tag.add_child(edge)
	return tag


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
	var row: BoxContainer = HBoxContainer.new() if _rows() else VBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_menu.add_child(row)
	var short := {}
	for treat: String in battle.treats():
		var ease := battle.offer_ease(treat)
		var words: String = "×%d · %s" % [battle.bag[treat], texts.t("ease_" + ease)]
		var offer := LillomonWidgets.button("%s %s" % [texts.t("item_" + treat), words], func() -> void: _choose(LillomonBattle.ITEM + treat), 26, ROW_WIDE if _rows() else ROW)
		var colour: Color = {"hard": LillomonPalette.MUTED, "fair": LillomonPalette.XP, "easy": LillomonPalette.HP}[ease]
		var styles := LillomonWidgets.coloured(colour)
		for state: String in styles:
			if _rows():
				styles[state].content_margin_left = TREAT_ROOM
			offer.add_theme_stylebox_override(state, styles[state])
		short[offer] = words
		offer.add_child(_treat_icon(treat))
		offer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(offer)
	if battle.dart_helps():
		var dart := LillomonWidgets.button(texts.t("throw_dart") % roundi(battle.dart * 100.0), func() -> void:
			battle.throw_dart()
			LillomonSound.play("heal")
			_fill_menu(), 24, ROW_WIDE if _rows() else ROW)
		dart.name = "Dart"
		dart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(dart)
	var leave := LillomonWidgets.button(texts.t("let_go"), func() -> void: _choose(LillomonBattle.LEAVE), 24, ROW_WIDE if _rows() else ROW)
	leave.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(leave)
	if _rows() and row.get_combined_minimum_size().x > get_viewport().get_visible_rect().size.x - OFFER_EDGES:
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
	_put(words)
	await _wait()


## Puts `words` in the fight's box, laying the fight out again first when the phone was turned.
func _put(words: String) -> void:
	if _stale:
		_stale = false
		var resting := _busy
		_build(words)
		if resting:
			# Laid out again in mid turn, the choices wait as they did.
			_set_enabled(false)
		_ground()
		for who: String in ["mine", "foe"]:
			if _monster(who).fainted():
				_sides[who].sprite.modulate.a = 0.0
	_message.text = words


## Waits for the line on screen to be read: `pause` seconds, longer with a card of figures
## beside it, or less with a tap.
func _wait(with_card := false) -> void:
	if _hurried():
		await get_tree().create_timer(pause).timeout
		return
	var waited := 0.0
	var long := maxf(pause * CARD_LINE, CARD_LEAST) if with_card else pause
	_tapped = false
	while waited < long and not (_tapped and waited >= TAP_AFTER):
		await get_tree().process_frame
		waited += get_process_delta_time()
		if waited < TAP_AFTER:
			_tapped = false


## Says `words` with a card beside the player's creature of how `before` became `after`; the card goes with the line.
func _say_rise(words: String, from: String, to: String, before: Dictionary, after: Dictionary) -> void:
	_put(words)
	_drop_card()
	_card = LillomonRiseCard.made(from, to, before, after, texts, _pace())
	_card.z_index = 3
	if not _wide():
		# Upright it goes over the player's plate, as one more sign on the same post.
		_card.custom_minimum_size.x = clampf(_sides.mine.box.size.x, LillomonRiseCard.WIDTHS.x, LillomonRiseCard.WIDTHS.y)
	add_child(_card)
	_card_among = _card_clear_of()
	_card.enter(_card_seat(), _pace())
	await _wait(true)
	_drop_card()


func _drop_card() -> void:
	if is_instance_valid(_card):
		_card.leave()
	_card = null


## How long the card and the growing scene move for, as a share of their usual time.
func _pace() -> float:
	return 0.0 if _hurried() else clampf(pause / NORMAL_PAUSE, 0.0, 1.0)


## What the card may not cover: the player's creature, the two plates, the foe while it stands and the trainer's head and chest.
func _card_clear_of() -> Array:
	# A creature's box is drawn in a hair at its sides, which sway as it breathes.
	var taken: Array = [_outline("mine").grow_individual(-SWAY, 0.0, -SWAY, 0.0), _sides.mine.box.get_global_rect(), _sides.foe.box.get_global_rect()]
	if not _monster("foe").fainted():
		taken.append(_outline("foe").grow_individual(-SWAY, 0.0, -SWAY, 0.0))
	var figure: TextureRect = _sides.foe.spot.get_node_or_null("Trainer")
	if figure != null:
		taken.append(_head_and_chest(figure))
	return taken.map(func(r: Rect2) -> Rect2: return Rect2(r.position - global_position, r.size))


func _card_seat() -> Vector2:
	var margin: MarginContainer = _column.get_parent()
	var room := Rect2(margin.get_theme_constant("margin_left"), margin.get_theme_constant("margin_top"), 0, 0)
	room.end = Vector2(size.x - margin.get_theme_constant("margin_right"), _message.get_parent().get_parent().global_position.y - global_position.y)
	var taken := _card_among.duplicate()
	if _staged():
		taken.append(Rect2(_menu.global_position - global_position, _menu.size))
	return LillomonRiseCard.seat(_card.get_combined_minimum_size(), room, taken, _card_among[0], _card_among.slice(1, 3))


## Moves the card when what it stands among has moved, as a creature does that has just grown.
func _keep_card_clear() -> void:
	var among := _card_clear_of()
	for i in among.size():
		if i >= _card_among.size() or not (among[i].position - _card_among[i].position).length() < 4.0 or not (among[i].size - _card_among[i].size).length() < 4.0:
			_card_among = among
			_card.position = _card_seat()
			return


func _process(_delta: float) -> void:
	if visible and is_instance_valid(_more):
		_more.modulate.a = (0.4 + 0.6 * absf(sin(Time.get_ticks_msec() / 220.0))) if _busy and _overlay == null else 0.0
	if visible and is_instance_valid(_card) and _sides.size() == 2:
		_keep_card_clear()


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


## The whole chart of elements over the fight, with the foe's marked, made smaller when it is taller
## than the screen. Over it, what hits the foe hard.
func _open_elements() -> void:
	if _busy:
		return
	var rows := _open_list(texts.t("elements"), false)
	rows.columns = 1
	var foe := battle.foe
	var hard := LillomonElements.loses_to(foe.elements())
	if not hard.is_empty():
		var hurts := HFlowContainer.new()
		hurts.name = "HurtsFoe"
		hurts.alignment = FlowContainer.ALIGNMENT_CENTER
		hurts.add_theme_constant_override("h_separation", 6)
		hurts.add_child(LillomonWidgets.text(texts.t("hurts_foe") % foe.name(), 24, LillomonPalette.INK))
		for element: String in hard:
			hurts.add_child(LillomonWidgets.element_chip(element, texts))
		rows.add_child(hurts)
	rows.add_child(LillomonWidgets.element_chart(2 if size.x > size.y and size.x >= WIDE_ROOM else 1, texts, foe.elements(), size.x > size.y))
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
	var tip := LillomonTips.next(battle, told)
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
		LillomonPalette.XP if e.crit else (LillomonPalette.ACCENT if reads > 0 else Color.WHITE), reads * (2 if LillomonElements.twice(e.effect) else 1))
	_drain(other, e.left)
	if e.has("user_left"):
		_drain(e.who, e.user_left)
	_show_aliento()
	if e.has("times"):
		_message.text += " " + texts.t("blows") % e.times
	if e.crit:
		_message.text += " " + texts.t("marked_hit" if e.get("marked", false) else "crit")
	if reads != 0:
		_message.text += " " + texts.t(("strong" if reads > 0 else "weak") + ("_twice" if LillomonElements.twice(e.effect) else ""))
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
	_count_teams()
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
## and may grow or evolve on screen, saying `line`; the rest of the party is told in a line each,
## and one of them that grows has a scene of its own.
func _pay(shares: Array, line_key: String) -> void:
	var scenes := 0
	for share in shares:
		var m: LillomonMonster = share[0]
		var was := m.name()
		var form := m.species
		var from := m.level
		var before := m.figures()
		var knew := m.learnt()
		var used := m.techniques()
		var grown := m.gain(share[1])
		# What the levels alone gave it: a new form comes after them, and is told apart.
		var risen := LillomonMonster.figures_of(form, m.level)
		if share[1] == 0:
			# It can take no more, from this fight (LillomonBattle.LEVELS_A_FIGHT) or at all: only the win is told.
			if m == battle.mine and line_key == "won":
				await _say(texts.t("won_top" if m.level >= LillomonMonster.MAX_LEVEL else "won_full") % was)
			if grown.evolved_to != "":
				if m == battle.mine:
					await _evolve(was, risen)
				else:
					await _grow_aside(m, form, before, scenes)
					scenes += 1
				await _tell_learnt(m, knew, used)
			continue
		if m != battle.mine:
			if line_key == "gains" and grown.levels == 0:
				continue
			var line: String = texts.t("gains") % [was, share[1]]
			if grown.levels > 0:
				line += " " + texts.t("level_up") % [was, m.level]
			await _say(line)
			if grown.evolved_to != "":
				await _grow_aside(m, form, before, scenes)
				scenes += 1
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
			_show_health(m, risen.hp)
			_show_aliento()
			await _say_rise(texts.t("level_up") % [was, m.level], texts.t("level") % from, texts.t("level") % m.level, before, risen)
		if grown.evolved_to != "":
			await _evolve(was, risen)
		await _tell_rank(m, grown.levels)
		await _tell_learnt(m, knew, used)


## Shows `m`'s share of health on the player's plate out of `most`, which is not yet its own while
## a new form is still to be told.
func _show_health(m: LillomonMonster, most: int) -> void:
	var bar: ProgressBar = _sides["mine"].bar
	bar.max_value = most
	bar.value = 0 if m.fainted() else maxi(1, roundi(float(m.hp) / m.max_hp() * most))
	bar.value_changed.emit(bar.value)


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


## The creature that is out turns into what it has become, and a card says what that raised: it was
## called `was` and had the figures `before`.
func _evolve(was: String, before: Dictionary) -> void:
	var sprite: TextureRect = _sides["mine"].sprite
	pose("mine", REST)
	LillomonSound.play("evolve")
	_tapped = false
	await LillomonGrowing.waver(sprite, LillomonWidgets.grounded(_art("mine", battle.mine.species, "")), _pace(), func() -> bool: return _tapped)
	var small := sprite.scale
	_less.erase("mine")
	_from.erase("mine")
	_size_up("mine")
	_passes = 0
	_fit_creatures()
	if not _hurried():
		var grown := sprite.scale
		sprite.scale = small
		create_tween().tween_property(sprite, "scale", grown, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	LillomonEffects.burst(self, "viento", _centre("mine"), 60)
	LillomonEffects.burst(self, "neutral", _centre("mine"), 40)
	_sides["mine"].name.text = battle.mine.name()
	_show_health(battle.mine, battle.mine.max_hp())
	await _say_rise(texts.t("evolved") % battle.mine.name(), was, battle.mine.name(), before, battle.mine.figures())


## A creature of the team that is not out has grown from the form `was`, with the figures `before`:
## its scene, over the fight and under the words. `nth` counts from 0 those of the same payment;
## all but the first go faster.
func _grow_aside(m: LillomonMonster, was: String, before: Dictionary, nth: int) -> void:
	_put(_message.text)
	var words: Control = _message.get_parent().get_parent()
	var pace := _pace() * (NEXT_GROWS if nth > 0 else 1.0)
	var scene := LillomonGrowing.over(self, load("res://assets/creatures/%s.png" % was),
		Rect2(0.0, 0.0, size.x, words.global_position.y - global_position.y))
	scene.z_index = 7
	words.z_index = 8
	LillomonSound.play("evolve")
	await scene.grow(load("res://assets/creatures/%s.png" % m.species), pace)
	_message.text = texts.t("evolved") % m.name()
	scene.tell(LillomonRiseCard.made(str(LillomonBestiary.species(was).name), m.name(), before, m.figures(), texts, _pace()), _pace())
	await _wait(true)
	if is_instance_valid(scene):
		# The words stay over the shade until it has cleared.
		scene.tree_exited.connect(func() -> void:
			if is_instance_valid(words):
				words.z_index = 0)
		scene.leave()


func _lunge(who: String, direction: float) -> void:
	var sprite: Control = _sides.get(who, {}).get("sprite")
	if not is_instance_valid(sprite):
		return
	var home := sprite.position
	var tween := create_tween()
	tween.tween_property(sprite, "position", home + Vector2(36 * direction, 0), 0.1)
	tween.tween_property(sprite, "position", home, 0.12)


func _shake(sprite: Control) -> void:
	if not _hurried():
		# The whole fight gives a little with the hit.
		if _nudge == null or not _nudge.is_running():
			_rest = position
		else:
			_nudge.kill()
			position = _rest
		_nudge = create_tween()
		_nudge.tween_interval(0.25)
		_nudge.tween_property(self, "position", _rest + Vector2(0, 6), 0.04)
		_nudge.tween_property(self, "position", _rest, 0.09)
	var home := sprite.position
	var tween := create_tween()
	tween.tween_interval(0.25)
	for x in [10, -10, 6, -6, 0]:
		tween.tween_property(sprite, "position", home + Vector2(x, 0), 0.04)
