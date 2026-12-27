## The dartboard over the bar: a mark swings across it, the action button throws a dart where the
## mark is, and after the last one the rival's darts are shown beside the player's.
class_name LillomonDartsView
extends Control

## The player's darts are thrown: what each was worth.
signal finished(mine: Array)
## The rival's darts have been looked at.
signal closed

## Seconds a dart just thrown is looked at before the mark moves again.
const PAUSE := 0.7
## Seconds the two totals stay up.
const SHOWN := 1.8
## Where in its swing the mark starts each throw, so that none begins on the middle.
const HEAD_START := 0.9
## The board's radius, as a share of the screen's shorter side.
const BOARD := 0.3
const DIM := Color(0.08, 0.09, 0.16, 0.92)
const RING_COLOURS := [Color("e2553a"), Color("f8f6ea"), Color("2f9e8f"), Color("f8f6ea"), Color("28304e")]
const MINE := Color("f0c040")
const THEIRS := Color("f08a3c")
const MARK := Color("ffffff")

var texts: LillomonTexts
var _seconds := 0.0
var _wait := 0.0
var _landed: Array[Vector2] = []
var _worth: Array = []
var _rival := ""
var _help: Label
var _score: Label
var _closing := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_help = _line(Control.PRESET_CENTER_TOP, 34)
	_score = _line(Control.PRESET_CENTER_BOTTOM, 40)


func _line(preset: int, size: int) -> Label:
	var label := LillomonWidgets.text("", size, LillomonPalette.PAPER, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	label.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, 96)
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	return label


## Opens the board for a game against `rival`, as their name is shown.
func start(rival: String) -> void:
	_rival = rival
	_landed.clear()
	_worth.clear()
	_seconds = HEAD_START
	_wait = 0.0
	_closing = false
	_help.text = texts.t("darts_help")
	_write()
	visible = true
	queue_redraw()


## Throws a dart where the mark is now. Nothing while the last one is looked at.
func throw() -> void:
	if not visible or _wait > 0.0 or _landed.size() >= LillomonDarts.THROWS:
		return
	var at := LillomonDarts.mark(_seconds)
	_landed.append(at)
	_worth.append(LillomonDarts.points(at))
	LillomonSound.play("blip")
	_wait = PAUSE
	_write()
	queue_redraw()


## Shows what `theirs`, the rival's darts, came to beside the player's, for a moment.
func show_rival(theirs: Array) -> void:
	_help.text = ""
	_score.text = "%s: %d · %s: %d" % [texts.t("darts_you"), LillomonDarts.total(_worth), _rival, LillomonDarts.total(theirs)]
	_closing = true
	_wait = SHOWN


## Leaves the board: a game not thrown to its end is not played, and `finished` brings no darts.
func skip() -> void:
	if _closing:
		_closing = false
		closed.emit()
	elif visible and _landed.size() < LillomonDarts.THROWS:
		_landed.clear()
		_worth.clear()
		visible = false
		finished.emit([])


func _write() -> void:
	var thrown := mini(_landed.size() + 1, LillomonDarts.THROWS)
	_score.text = "%s · %s: %d" % [texts.t("darts_throw") % [thrown, LillomonDarts.THROWS], texts.t("darts_you"), LillomonDarts.total(_worth)]


func _process(delta: float) -> void:
	if not visible:
		return
	if _wait > 0.0:
		_wait -= delta
		if _wait > 0.0:
			return
		if _closing:
			_closing = false
			closed.emit()
			return
		if _landed.size() >= LillomonDarts.THROWS:
			finished.emit(_worth.duplicate())
			return
		_seconds = HEAD_START * (_landed.size() + 1)
	elif _landed.size() < LillomonDarts.THROWS:
		_seconds += delta
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
		throw()
		accept_event()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), DIM)
	var middle := size / 2.0
	var radius := minf(size.x, size.y) * BOARD
	draw_circle(middle, radius * 1.08, LillomonPalette.INK)
	for i in range(LillomonDarts.RINGS.size() - 1, -1, -1):
		draw_circle(middle, radius * float(LillomonDarts.RINGS[i][0]), RING_COLOURS[i])
	for at: Vector2 in _landed:
		draw_circle(middle + at * radius, radius * 0.05, LillomonPalette.INK)
		draw_circle(middle + at * radius, radius * 0.035, MINE)
	if _landed.size() < LillomonDarts.THROWS and _wait <= 0.0:
		var at := middle + LillomonDarts.mark(_seconds) * radius
		draw_arc(at, radius * 0.07, 0.0, TAU, 24, LillomonPalette.INK, 6.0)
		draw_arc(at, radius * 0.07, 0.0, TAU, 24, MARK, 3.0)
