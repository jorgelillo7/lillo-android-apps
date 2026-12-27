## The Big Match on its court: the ball comes over the net and bounces where a ring closes, and the
## action button gives it back. It ends by itself when a side has the set, or when it is skipped.
class_name LillomonPadelView
extends Control

## The set is over, or was skipped: "won", "lost" or "skipped".
signal finished(how: String)

const SERVE := 0.7
## Seconds the ball takes back over the net, as a share of the time it took to come.
const BACK := 0.6
const POINT_SHOWN := 1.1
const END_SHOWN := 1.6
## A press this long before the bounce is no stroke: the arm is still going back.
const TOO_SOON := 0.6
## Where the balls bounce on the player's side, across the court, one after another.
const LANES: Array[float] = [0.7, 0.28, 0.5, 0.76, 0.34]
## Down the court: the far bounce, the net and the near bounce.
const FAR := 0.16
const NET := 0.5
const NEAR := 0.8
## The court's width by its length.
const SHAPE := 0.66
const GRASS := Color("4f9a6b")
const GRASS_DARK := Color("458c60")
const FLOOR := Color("2f6fb8")
const FLOOR_EDGE := Color("28609f")
const LINES := Color("f3f1e4")
const GLASS := Color(0.78, 0.92, 0.98, 0.55)
const NET_MESH := Color(0.12, 0.13, 0.22, 0.55)
const BALL := Color("e6f05a")
const BALL_DARK := Color("a9b52e")
const RING := Color("ffe27a")

var texts: LillomonTexts
var set_of := LillomonPadel.new()
var _phase := ""
var _clock := 0.0
var _long := 1.0
var _ball := 0
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _swing := 0.0
var _burst := 0.0
var _people: Array[Texture2D] = []
## Across the court: the player, the partner and the two over the net.
var _spots: Array[float] = [0.7, 0.28, 0.3, 0.7]
var _help: Label
var _score: Label
var _word: Label
var _skip: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false
	_help = _line(30)
	_score = _line(40)
	_word = _line(54)
	_skip = LillomonWidgets.button("", skip, 26, 76)
	add_child(_skip)
	resized.connect(_lay)


func _line(letters: int) -> Label:
	var label := LillomonWidgets.text("", letters, LillomonPalette.PAPER, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# With this the label keeps the size it is given, not the one of its words at its first width.
	label.clip_text = true
	label.add_theme_constant_override("outline_size", 10)
	label.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label


## Opens the court for the player's figure `hero` and `partner`, against `others`: names of the
## walking sheets of assets/actors.
func start(hero: String, partner: String, others: Array) -> void:
	_people.clear()
	for who: String in [hero, partner] + others:
		_people.append(load("res://assets/actors/%s.png" % who))
	set_of = LillomonPadel.new()
	_ball = 0
	_swing = 0.0
	_burst = 0.0
	_help.text = texts.t("padel_help")
	_word.text = ""
	_skip.text = texts.t("padel_skip")
	_write()
	visible = true
	_lay()
	_serve()


## A stroke, if the ball is near enough to be given back.
func swing() -> void:
	if not visible or _phase != "coming" or _clock < _long - TOO_SOON:
		return
	_stroke(LillomonPadel.stroke(_clock - _long))


## Leaves the match as it stands.
func skip() -> void:
	if visible and _phase != "":
		_end("skipped")


func _end(how: String) -> void:
	_phase = ""
	finished.emit(how)


func _serve() -> void:
	_phase = "serve"
	_clock = 0.0
	_from = Vector2(_spots[2 + _ball % 2], FAR)
	_to = _from


func _come() -> void:
	_phase = "coming"
	_clock = 0.0
	_long = set_of.flight()
	_from = Vector2(_spots[2 + _ball % 2], FAR)
	_to = Vector2(LANES[_ball % LANES.size()], NEAR)
	_ball += 1


func _stroke(kind: String) -> void:
	_swing = 1.0
	var point := set_of.play(kind)
	if kind == "miss":
		LillomonSound.play("bump")
	else:
		LillomonSound.play("strong" if point == "mine" else "hit")
		_burst = 1.0 if point == "mine" else 0.4
	if point == "":
		_word.text = ""
		_phase = "going"
		_clock = 0.0
		_long = set_of.flight() * BACK
		_from = _to
		_to = Vector2(_spots[2 + _ball % 2], FAR)
		return
	_word.text = texts.t("padel_clean" if kind == "clean" else "padel_mine") if point == "mine" else texts.t("padel_theirs")
	_from = _to
	_to = Vector2(1.0 - _from.x, -0.02) if point == "mine" else Vector2(_from.x, 1.02)
	_phase = "point"
	_clock = 0.0
	_long = 0.45
	_write()


func _write() -> void:
	_score.text = texts.t("padel_score") % [set_of.mine, set_of.theirs]


func _process(delta: float) -> void:
	if not visible or _phase == "":
		return
	_clock += delta
	_swing = maxf(0.0, _swing - delta * 4.0)
	_burst = maxf(0.0, _burst - delta * 2.5)
	match _phase:
		"serve":
			if _clock >= SERVE:
				_word.text = ""
				_come()
		"coming":
			_spots[0] = move_toward(_spots[0], _to.x + (0.11 if _to.x < 0.5 else -0.11), delta * 1.2)
			_spots[1] = move_toward(_spots[1], 1.0 - _to.x, delta * 0.5)
			if _clock > _long + LillomonPadel.GOOD:
				_stroke("miss")
		"going":
			if _clock >= _long:
				LillomonSound.play("hit")
				_come()
		"point":
			if _clock >= (END_SHOWN if set_of.over() else POINT_SHOWN):
				if set_of.over():
					_end("won" if set_of.won() else "lost")
				else:
					_serve()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
		swing()
		accept_event()


## The court on the screen: as big as fits with the words over and under it, or at its sides.
func court() -> Rect2:
	var room := Vector2(size.x * 0.84, size.y - 480.0) if size.y > size.x else Vector2(size.x * 0.5, size.y - 90.0)
	var high := minf(room.y, room.x / SHAPE)
	var rect := Rect2(Vector2.ZERO, Vector2(high * SHAPE, high).round())
	rect.position = ((size - rect.size) / 2.0).round()
	return rect


func _lay() -> void:
	var on := court()
	var upright := size.y > size.x
	var side := Vector2(on.position.x - 120.0, 220.0)
	_help.size = Vector2(on.size.x, 90) if upright else side
	_score.size = Vector2(on.size.x, 70) if upright else Vector2(side.x, 200)
	_word.size = Vector2(on.size.x, 140)
	_help.position = Vector2(on.position.x, on.position.y - 210.0) if upright else Vector2(80, on.get_center().y - 220.0)
	_score.position = Vector2(on.position.x, on.position.y - 116.0) if upright else Vector2(80, on.get_center().y + 10.0)
	_word.position = Vector2(on.position.x, on.position.y + on.size.y * 0.5 - 70.0)
	_skip.custom_minimum_size.x = 200.0
	_skip.size = Vector2(200, 76)
	_skip.position = Vector2(on.end.x - 200.0, on.end.y + 40.0) if upright else Vector2(on.end.x + 50.0, on.end.y - 90.0)
	queue_redraw()


func _spot(at: Vector2) -> Vector2:
	var on := court()
	return on.position + at * on.size


## Where the ball is, on the ground, and how high over it.
func _flying() -> Array:
	if _phase == "serve":
		return [_from, 0.05 + 0.03 * absf(sin(_clock * 9.0))]
	var share := clampf(_clock / _long, 0.0, 1.25)
	var at := _from.lerp(_to, share)
	if _phase == "coming" and share > 1.0:
		return [at, 0.12 * (share - 1.0)]
	return [at, 0.16 * sin(PI * minf(share, 1.0)) + 0.01]


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), GRASS)
	var check := 60.0
	for y in ceili(size.y / check):
		for x in ceili(size.x / check):
			if (x + y) % 2 == 0:
				draw_rect(Rect2(x * check, y * check, check, check), GRASS_DARK)
	var on := court()
	draw_rect(on.grow(14), LillomonPalette.INK)
	draw_rect(on.grow(9), FLOOR_EDGE)
	draw_rect(on, FLOOR)
	var thick := maxf(3.0, on.size.x * 0.012)
	draw_rect(on, LINES, false, thick)
	for down: float in [0.2, 0.8]:
		draw_line(_spot(Vector2(0, down)), _spot(Vector2(1, down)), LINES, thick)
	draw_line(_spot(Vector2(0.5, 0.2)), _spot(Vector2(0.5, 0.8)), LINES, thick)
	_draw_glass(on, on.position.y - on.size.y * 0.05)
	var ball := _flying()
	if _phase == "coming":
		_draw_ring()
	var pixels := maxf(1.0, floorf(on.size.x / 170.0))
	_draw_person(2, Vector2(_spots[2], FAR), "down", pixels)
	_draw_person(3, Vector2(_spots[3], FAR), "down", pixels)
	var far_ball: bool = ball[0].y < NET
	if far_ball:
		_draw_ball(ball, on)
	_draw_net(on)
	if not far_ball:
		_draw_ball(ball, on)
	_draw_person(1, Vector2(_spots[1], NEAR + 0.03), "up", pixels)
	_draw_person(0, Vector2(_spots[0], NEAR + 0.12), "up", pixels)
	_draw_glass(on, on.end.y - on.size.y * 0.01)


func _draw_glass(on: Rect2, y: float) -> void:
	var pane := Rect2(on.position.x - 9, y, on.size.x + 18, on.size.y * 0.06)
	draw_rect(pane, GLASS)
	for i in 6:
		var x := pane.position.x + (pane.size.x - 4.0) * i / 5.0
		draw_rect(Rect2(x, pane.position.y, 4, pane.size.y), LillomonPalette.INK)
	draw_rect(Rect2(pane.position, Vector2(pane.size.x, 4)), LINES)


func _draw_net(on: Rect2) -> void:
	var high := on.size.y * 0.05
	var y := on.position.y + on.size.y * NET - high
	draw_rect(Rect2(on.position.x - 6, y, on.size.x + 12, high), NET_MESH)
	var step := maxf(8.0, on.size.x / 40.0)
	var x := on.position.x
	while x < on.end.x:
		draw_line(Vector2(x, y), Vector2(x, y + high), Color(1, 1, 1, 0.25), 1.0)
		x += step
	draw_rect(Rect2(on.position.x - 6, y - 4, on.size.x + 12, 8), LINES)
	for post: float in [on.position.x - 12, on.end.x + 4]:
		draw_rect(Rect2(post, y - 8, 8, high + 12), LillomonPalette.INK)


func _draw_ring() -> void:
	var middle := _spot(_to)
	var unit := court().size.x
	var left := clampf((_long - _clock) / _long, 0.0, 1.0)
	draw_circle(middle, unit * 0.05, Color(1, 1, 1, 0.25))
	draw_arc(middle, unit * 0.05, 0.0, TAU, 32, LINES, 4.0)
	draw_arc(middle, unit * (0.05 + 0.22 * left), 0.0, TAU, 40, LillomonPalette.INK, 9.0)
	draw_arc(middle, unit * (0.05 + 0.22 * left), 0.0, TAU, 40, RING, 5.0)


func _draw_ball(ball: Array, on: Rect2) -> void:
	var ground := _spot(ball[0])
	var radius := on.size.x * 0.024
	draw_set_transform(ground, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO)
	var at := ground - Vector2(0, float(ball[1]) * on.size.y + radius)
	draw_circle(at, radius + 3.0, LillomonPalette.INK)
	draw_circle(at, radius, BALL_DARK)
	draw_circle(at - Vector2(radius, radius) * 0.18, radius * 0.75, BALL)
	if _burst > 0.0:
		var from := _spot(_from)
		for i in 8:
			var way := Vector2.from_angle(TAU * i / 8.0)
			var out := on.size.x * 0.12 * (1.0 - _burst)
			draw_line(from + way * (out + 8.0), from + way * (out + 8.0 + on.size.x * 0.05 * _burst), RING, 6.0)


func _draw_person(i: int, at: Vector2, look: String, pixels: float) -> void:
	if i >= _people.size():
		return
	var foot := _spot(at)
	var drawn := LillomonWorld.frame_of(_people[i])
	var full := drawn * pixels
	draw_set_transform(foot, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, full.x * 0.36, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
	var stepping := _phase == "coming" and i == 0 and _clock < _long * 0.6
	var frame := 1 + 2 * (int(_clock * 8.0) % 2) if stepping else 0
	var box := Rect2((foot - Vector2(full.x / 2.0, full.y - 4.0 * pixels)).round(), full)
	var racket := foot + Vector2(full.x * (0.42 if at.x < 0.5 or i > 1 else -0.42), -full.y * 0.3)
	if i == 0:
		racket += Vector2(0, -full.y * 0.22 * _swing)
	if look == "up":
		_draw_racket(racket, pixels)
	draw_texture_rect_region(_people[i], box, Rect2(Vector2(frame, LillomonWorld.ROWS[look]) * drawn, drawn))
	if look == "down":
		_draw_racket(racket, pixels)


func _draw_racket(at: Vector2, pixels: float) -> void:
	draw_rect(Rect2(at + Vector2(-1.5, 3.0) * pixels, Vector2(3, 8) * pixels), LillomonPalette.INK)
	draw_circle(at, 6.0 * pixels, LillomonPalette.INK)
	draw_circle(at, 5.0 * pixels, Color("e2553a"))
	for dot: Vector2 in [Vector2(-2, -1), Vector2(1, -1), Vector2(-0.5, 1.5)]:
		draw_rect(Rect2(at + dot * pixels, Vector2.ONE * pixels), LillomonPalette.INK)
