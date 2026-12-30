## What a level or a new form raises, on a small card: each figure with its bar, what it stands at
## and what it gained. It takes no press and holds nothing up.
class_name LillomonRiseCard
extends PanelContainer

## The figures in the order the creature's page has them.
const ORDER := ["hp", "breath", "attack", "defence", "speed"]
const METER := Vector2(96, 14)
## The least and the most a card is wide when it takes the width of what it stands over.
const WIDTHS := Vector2(270, 350)
const NAME_FONT := 21
const VALUE_FONT := 24
## What the card keeps from what it stands beside, and from the top and the foot of its room.
const GAP := 10.0
## What a place in line with neither edge of a plate costs, in units of distance.
const LOOSE := 24.0
## How full the longest bar of the card is, so that there is room to see it grow.
const FULLEST := 0.92
## Seconds the card takes to come in, each bar to grow, each to start after the one over it, and
## the card to go.
const ENTER := 0.12
const GROW := 0.32
const STEP := 0.05
const LEAVE := 0.12


## The bar of one figure: what it had, and on top of it what it gained, up to `shown` (0 to 1).
class Meter extends Control:
	var had := 0.0
	var has := 0.0
	var shown := 1.0:
		set(value):
			shown = value
			queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), LillomonPalette.INK)
		var inside := Rect2(Vector2(2, 2), size - Vector2(4, 4))
		draw_rect(inside, LillomonPalette.PAPER.darkened(0.16))
		var kept := roundf(inside.size.x * minf(had, has))
		draw_rect(Rect2(inside.position, Vector2(kept, inside.size.y)), LillomonPalette.MUTED)
		if has > had:
			# A gain is seen however small it is beside what there was.
			var more := maxf(3.0, roundf(inside.size.x * (has - had))) * shown
			draw_rect(Rect2(inside.position + Vector2(kept, 0), Vector2(more, inside.size.y)), LillomonPalette.HP)


## A card that says how `before` became `after`, two of LillomonMonster.figures, headed `from` and
## `to`. `pace` stretches its movement: 0 shows it still, at its end.
static func made(from: String, to: String, before: Dictionary, after: Dictionary, texts: LillomonTexts, pace: float) -> LillomonRiseCard:
	var card := LillomonRiseCard.new()
	card.name = "Rise"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := LillomonWidgets.paper(14, 10)
	style.anti_aliasing = false
	card.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	card.add_child(column)
	column.add_child(_head(from, to))
	var rows := GridContainer.new()
	rows.columns = 4
	rows.add_theme_constant_override("h_separation", 8)
	rows.add_theme_constant_override("v_separation", -2)
	column.add_child(rows)
	var strongest := 1.0
	for which: String in ["attack", "defence", "speed"]:
		strongest = maxf(strongest, maxf(before[which], after[which]))
	for i in ORDER.size():
		var which: String = ORDER[i]
		# Health and breath are on scales of their own; the other three are read against each other.
		var most := strongest if ["attack", "defence", "speed"].has(which) else maxf(1.0, maxf(before[which], after[which]))
		card._row(rows, which, int(before[which]), int(after[which]), most / FULLEST, texts, pace, i)
	return card


static func _head(from: String, to: String) -> Control:
	var head := HBoxContainer.new()
	head.name = "Head"
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 8)
	head.add_child(LillomonWidgets.text(from, NAME_FONT, LillomonPalette.MUTED, true))
	var way := Polygon2D.new()
	way.polygon = PackedVector2Array([Vector2(0, 0), Vector2(10, 7), Vector2(0, 14)])
	way.color = LillomonPalette.RISE
	var room := Control.new()
	room.custom_minimum_size = Vector2(10, 14)
	room.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	room.add_child(way)
	head.add_child(room)
	head.add_child(LillomonWidgets.text(to, VALUE_FONT, LillomonPalette.INK, true))
	return head


func _row(rows: GridContainer, which: String, was: int, now: int, most: float, texts: LillomonTexts, pace: float, place: int) -> void:
	var moved := now - was
	var name := LillomonWidgets.text(texts.t("stat_name_" + which), NAME_FONT, LillomonPalette.INK if moved != 0 else LillomonPalette.MUTED)
	var meter := Meter.new()
	meter.custom_minimum_size = METER
	meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meter.had = was / most
	meter.has = now / most
	var value := LillomonWidgets.text(str(now), VALUE_FONT, LillomonPalette.INK if moved != 0 else LillomonPalette.MUTED, true)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var gain := LillomonWidgets.text(gained(moved), VALUE_FONT, LillomonPalette.RISE if moved > 0 else LillomonPalette.MUTED, true)
	gain.name = "Gain_" + which
	for piece: Control in [name, meter, value, gain]:
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rows.add_child(piece)
	if pace <= 0.0 or moved == 0:
		return
	# The figure counts up in the room its last one takes, so nothing beside it moves.
	value.custom_minimum_size.x = value.get_combined_minimum_size().x
	value.text = str(was)
	meter.shown = 0.0
	gain.modulate.a = 0.0
	ready.connect(func() -> void:
		var grow := create_tween()
		grow.tween_interval((ENTER + STEP * place) * pace)
		grow.tween_property(gain, "modulate:a", 1.0, 0.08 * pace)
		grow.parallel().tween_property(meter, "shown", 1.0, GROW * pace).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		grow.parallel().tween_method(func(by: float) -> void: value.text = str(roundi(by)), float(was), float(now), GROW * pace))


## What a figure that moved `by` says beside it: nothing when it stayed.
static func gained(by: int) -> String:
	return "" if by == 0 else ("+%d" % by if by > 0 else "−%d" % -by)


## Puts the card at `at`, coming in over `pace` of its usual time.
func enter(at: Vector2, pace: float) -> void:
	size = get_combined_minimum_size()
	position = at
	if pace <= 0.0:
		return
	pivot_offset = size / 2.0
	scale = Vector2.ONE * 0.9
	modulate.a = 0.0
	var come := create_tween().set_parallel()
	come.tween_property(self, "scale", Vector2.ONE, ENTER * pace).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	come.tween_property(self, "modulate:a", 1.0, ENTER * pace)


## Takes the card away. Nothing waits for it.
func leave() -> void:
	name = "Leaving"
	var go := create_tween()
	go.tween_property(self, "modulate:a", 0.0, LEAVE)
	go.tween_callback(queue_free)


## Where a card `card` large goes in `room`: clear of everything in `taken` and as near as it can be
## to `beside`, in line with one of `plates` when that is no further; where it cannot be clear, where
## it covers least.
static func seat(card: Vector2, room: Rect2, taken: Array, beside: Rect2, plates: Array) -> Vector2:
	var across: Array = [room.position.x, room.end.x - card.x]
	var down: Array = [room.position.y + GAP, room.end.y - GAP - card.y, beside.get_center().y - card.y / 2.0, beside.end.y - card.y, beside.position.y]
	for other: Rect2 in taken:
		across.append_array([other.position.x - GAP - card.x, other.end.x + GAP, other.position.x, other.end.x - card.x])
		down.append_array([other.position.y - GAP - card.y, other.end.y + GAP])
	var lines: Array = []
	for plate: Rect2 in plates:
		lines.append_array([plate.position.x, plate.end.x - card.x])
	var best := Vector2(across[0], down[0])
	var least := INF
	for x: float in across:
		for y: float in down:
			var at := Vector2(clampf(x, across[0], maxf(across[0], across[1])), clampf(y, down[0], maxf(down[0], down[1])))
			var here := Rect2(at, card)
			var covers := 0.0
			for other: Rect2 in taken:
				covers += here.intersection(other).get_area()
			var far := here.get_center().distance_to(beside.get_center())
			var cost := covers * 100.0 + far + (0.0 if lines.any(func(line: float) -> bool: return absf(line - at.x) < 0.5) else LOOSE)
			if cost < least - 0.01:
				least = cost
				best = at
	return best.round()
