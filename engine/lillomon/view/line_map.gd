## The line of the Lejanías drawn as a track with its halts in order: the one the player is at,
## those a ticket is sold to, as buttons, those walked with no train to take there, and those still shut. It runs down an upright screen and
## across a sideways one, where it folds into rows when the halts would stand too close.
class_name LillomonLineMap
extends Control

## The least a halt takes across before the line folds, and the least and most a row takes down.
const CELL := 88.0
const ROW := 56.0
const ROW_MOST := 72.0
## What a row takes across the screen: a strip for the mark of where the player is, the halt, its name.
const HEAD := 26.0
const STOP_ROOM := 40.0
const NAME_ROOM := 78.0
const ROW_GAP := 10.0
## Where the track runs from the left of an upright line.
const TRACK_AT := 30.0
const STOP := 11.0
const TIE := 12.0

signal picked(map: String)

var _plan := {}
var _states: Array = []


## Where `count` halts stand in `room`: {size, across, rows, stops (their middles), boxes (what a
## finger reaches), names (where each is written), above (the names written over the track)}.
## Nothing is placed outside `size`, and no two boxes or names overlap.
static func layout(count: int, room: Vector2, across: bool) -> Dictionary:
	var stops: Array = []
	var boxes: Array = []
	var names: Array = []
	var above: Array = []
	if not across:
		var high := clampf(room.y / maxf(count, 1.0), ROW, ROW_MOST)
		for i in count:
			stops.append(Vector2(TRACK_AT, high * (i + 0.5)))
			boxes.append(Rect2(0, high * i, room.x, high))
			names.append(Rect2(TRACK_AT * 2.0, high * i, room.x - TRACK_AT * 2.0, high))
			above.append(false)
		return {"size": Vector2(room.x, high * count), "across": false, "rows": count, "stops": stops, "boxes": boxes, "names": names, "above": above}
	var rows := 1 if room.x / (count + 1.0) >= CELL else maxi(2, ceili(count * CELL / room.x))
	var per := ceili(count / float(rows))
	var cell := room.x / per
	if rows == 1:
		# Half a halt of margin at each end: a name is twice as wide as its halt and stands centred on it.
		cell = room.x / (count + 1.0)
		var band := (NAME_ROOM + HEAD) * 2.0 + STOP_ROOM
		for i in count:
			var middle := cell * (i + 1.0)
			stops.append(Vector2(middle, band / 2.0))
			# A halt's ground is its stop and the strip its own name stands in: the strip on the other
			# side is under its neighbours' names.
			var reach := band / 2.0 + STOP_ROOM / 2.0
			boxes.append(Rect2(middle - cell / 2.0, 0.0 if i % 2 == 0 else band - reach, cell, reach))
			above.append(i % 2 == 0)
			names.append(Rect2(middle - cell + 4.0, 0.0 if i % 2 == 0 else band - NAME_ROOM, cell * 2.0 - 8.0, NAME_ROOM))
		return {"size": Vector2(room.x, band), "across": true, "rows": 1, "stops": stops, "boxes": boxes, "names": names, "above": above}
	var band := HEAD + STOP_ROOM + NAME_ROOM
	for i in count:
		var row := i / per
		var column := i % per if row % 2 == 0 else per - 1 - i % per
		var top := (band + ROW_GAP) * row
		stops.append(Vector2(cell * (column + 0.5), top + HEAD + STOP_ROOM / 2.0))
		boxes.append(Rect2(cell * column, top, cell, band))
		names.append(Rect2(cell * column + 4.0, top + HEAD + STOP_ROOM, cell - 8.0, NAME_ROOM))
		above.append(false)
	return {"size": Vector2(room.x, (band + ROW_GAP) * rows - ROW_GAP), "across": true, "rows": rows, "stops": stops, "boxes": boxes, "names": names, "above": above}


## Lays the line out in `room`. Each of `halts`, in the order of the line, is {map, name ("" when
## the game has not told it), state: "here", "open" (a ticket is sold to it), "walked" (known, with
## no train to take there) or "shut"}; `here_words`
## is written by the halt the player is at.
func show_line(halts: Array, room: Vector2, across: bool, here_words: String) -> void:
	for child in get_children():
		child.queue_free()
	_plan = layout(halts.size(), room, across)
	_states = halts.map(func(halt: Dictionary) -> String: return halt.state)
	custom_minimum_size = _plan.size
	for i in halts.size():
		var halt: Dictionary = halts[i]
		var where: Rect2 = _plan.names[i]
		var colour: Color = {"here": LillomonPalette.ACCENT, "open": LillomonPalette.INK, "walked": LillomonPalette.INK, "shut": LillomonPalette.MUTED}[halt.state]
		var words := LillomonWidgets.text(str(halt.name) if halt.name != "" else "?", 18 if across else 22, colour, halt.state != "shut")
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if across else HORIZONTAL_ALIGNMENT_LEFT
		words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if not across else VERTICAL_ALIGNMENT_BOTTOM if _plan.above[i] else VERTICAL_ALIGNMENT_TOP
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.position = where.position
		words.size = where.size
		words.clip_text = false
		if halt.state == "open":
			var go := Button.new()
			go.name = "Halt_" + str(halt.map)
			go.flat = true
			go.focus_mode = Control.FOCUS_ALL
			for state in ["normal", "disabled", "focus"]:
				go.add_theme_stylebox_override(state, StyleBoxEmpty.new())
			for state in ["hover", "pressed"]:
				var lit := StyleBoxFlat.new()
				lit.bg_color = Color(LillomonPalette.BUTTON, 0.18 if state == "hover" else 0.32)
				lit.set_corner_radius_all(LillomonWidgets.CORNER)
				go.add_theme_stylebox_override(state, lit)
			go.position = (_plan.boxes[i] as Rect2).position
			go.size = (_plan.boxes[i] as Rect2).size
			go.pressed.connect(func() -> void: picked.emit(str(halt.map)))
			add_child(go)
			words.name = "Name"
			words.position -= go.position
			go.add_child(words)
			if not (_plan.boxes[i] as Rect2).encloses(where):
				# The name is wider than its halt: a finger on any of it picks the halt too.
				var over := Button.new()
				over.name = "NameTap"
				over.flat = true
				over.focus_mode = Control.FOCUS_NONE
				for state in ["normal", "hover", "pressed", "disabled", "focus"]:
					over.add_theme_stylebox_override(state, StyleBoxEmpty.new())
				over.position = where.position - go.position
				over.size = where.size
				over.pressed.connect(func() -> void: picked.emit(str(halt.map)))
				go.add_child(over)
		else:
			words.name = "Here" if halt.state == "here" else "Off_%d" % i
			add_child(words)
		if halt.state == "here":
			var mark := LillomonWidgets.chip(here_words, LillomonPalette.ACCENT)
			mark.name = "HereMark"
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(mark)
			var stop: Vector2 = _plan.stops[i]
			var box: Rect2 = _plan.boxes[i]
			mark.reset_size()
			var wide := mark.get_combined_minimum_size()
			if not across:
				mark.position = Vector2(box.end.x - wide.x - 4.0, stop.y - wide.y / 2.0)
				words.size.x -= wide.x + 12.0
			elif int(_plan.rows) == 1:
				var strip := stop.y - STOP_ROOM / 2.0 - HEAD if _plan.above[i] else stop.y + STOP_ROOM / 2.0
				mark.position = Vector2(clampf(stop.x - wide.x / 2.0, 0.0, room.x - wide.x), strip + (HEAD - wide.y) / 2.0)
			else:
				mark.position = Vector2(clampf(stop.x - wide.x / 2.0, 0.0, room.x - wide.x), box.position.y)
	queue_redraw()


## The buttons of the halts a ticket is sold to, in the order of the line.
func open_halts() -> Array:
	return get_children().filter(func(child: Node) -> bool: return child is Button)


## Ties the focus of the halts to be picked and of `stay` under them: an arrow moves to the next or
## the one before along the line, on the side of the screen where it stands; down, where the line
## does not go on, is `stay`, and nothing else is reached from a halt.
func tie_focus(stay: Control) -> void:
	var halts := open_halts()
	var at: Array = []
	for i in _states.size():
		if _states[i] == "open":
			at.append(_plan.stops[i])
	for i in halts.size():
		var b: Control = halts[i]
		var sides := {"left": b, "right": b, "top": b, "bottom": stay}
		var taken := ""
		for other: int in [i - 1, i + 1]:
			if other < 0 or other >= halts.size():
				continue
			var toward: Vector2 = at[other] - at[i]
			var side := ("right" if toward.x > 0.0 else "left") if absf(toward.x) > absf(toward.y) else ("bottom" if toward.y > 0.0 else "top")
			if side == taken:
				# Both neighbours lie to one side of a fold: the one in the other row is up or down.
				side = "bottom" if toward.y > 0.0 else "top"
			taken = side
			sides[side] = halts[other]
		for side: String in sides:
			b.set("focus_neighbor_" + side, b.get_path_to(sides[side]))
		b.focus_previous = b.get_path_to(halts[i - 1] if i > 0 else stay)
		b.focus_next = b.get_path_to(halts[i + 1] if i + 1 < halts.size() else stay)
	var above: Control = stay if halts.is_empty() else halts[0] if _plan.across else halts[-1]
	for side: String in ["left", "right", "bottom"]:
		stay.set("focus_neighbor_" + side, stay.get_path_to(stay))
	stay.focus_neighbor_top = stay.get_path_to(above)
	stay.focus_previous = stay.get_path_to(stay if halts.is_empty() else halts[-1])
	stay.focus_next = stay.get_path_to(stay if halts.is_empty() else halts[0])


func _draw() -> void:
	if _plan.is_empty():
		return
	var stops: Array = _plan.stops
	for i in range(1, stops.size()):
		var from: Vector2 = stops[i - 1]
		var to: Vector2 = stops[i]
		var along := (to - from).normalized()
		var side := Vector2(-along.y, along.x)
		var ties := maxi(1, int(from.distance_to(to) / TIE))
		for t in ties:
			var at := from.lerp(to, (t + 0.5) / ties)
			draw_line(at - side * 8.0, at + side * 8.0, LillomonPalette.GOLD, 3.0)
		for rail: float in [-4.0, 4.0]:
			draw_line(from + side * rail, to + side * rail, LillomonPalette.INK, 3.0)
	for i in stops.size():
		var at: Vector2 = stops[i]
		var state: String = _states[i]
		var half := STOP + (4.0 if state == "here" else 0.0)
		draw_rect(Rect2(at - Vector2.ONE * (half + 3.0), Vector2.ONE * (half + 3.0) * 2.0), LillomonPalette.INK)
		draw_rect(Rect2(at - Vector2.ONE * half, Vector2.ONE * half * 2.0),
			{"here": LillomonPalette.ACCENT, "open": LillomonPalette.BUTTON, "walked": LillomonPalette.PAPER, "shut": LillomonPalette.MAP_UNSEEN}[state])
		if state == "here":
			draw_rect(Rect2(at - Vector2.ONE * 5.0, Vector2.ONE * 10.0), LillomonPalette.PAPER)
		elif state == "shut":
			draw_line(at - Vector2.ONE * 6.0, at + Vector2.ONE * 6.0, LillomonPalette.INK, 3.0)
			draw_line(at + Vector2(-6.0, 6.0), at + Vector2(6.0, -6.0), LillomonPalette.INK, 3.0)
