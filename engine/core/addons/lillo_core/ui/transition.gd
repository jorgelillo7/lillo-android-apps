## Covers the screen between two scenes: white flashes and closing bars for the big moment, a quick
## fade for the rest.
class_name LilloTransition
extends Control

const BARS := 10
## Seconds the bars take to open.
const OPEN_SECONDS := 0.4

var _ink: Color
## 0 open, 1 closed.
var closed := 0.0:
	set(value):
		closed = value
		queue_redraw()
var flash := 0.0:
	set(value):
		flash = value
		queue_redraw()
var fade := 0.0:
	set(value):
		fade = value
		queue_redraw()


## `ink`: the colour of the bars and of the fade.
func _init(ink := Color("28304e")) -> void:
	_ink = ink


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 20


func _draw() -> void:
	if flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, flash))
	if fade > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(_ink, fade))
	if closed > 0.0:
		var tall := size.y / BARS
		for i in BARS:
			var wide := size.x * closed
			var x := 0.0 if i % 2 == 0 else size.x - wide
			draw_rect(Rect2(x, i * tall, wide, tall + 1.0), _ink)


## Three flashes, then the bars close and hold a moment. Await it, change the screen, then call `open`.
func flash_and_close() -> void:
	var tween := create_tween()
	for i in 3:
		tween.tween_property(self, "flash", 0.9, 0.06)
		tween.tween_property(self, "flash", 0.0, 0.1)
	tween.tween_property(self, "closed", 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(0.15)
	await tween.finished


func open() -> void:
	var tween := create_tween()
	tween.tween_property(self, "closed", 0.0, OPEN_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished


func darken() -> void:
	var tween := create_tween()
	tween.tween_property(self, "fade", 1.0, 0.16)
	await tween.finished


func lighten() -> void:
	var tween := create_tween()
	tween.tween_property(self, "fade", 0.0, 0.2)
	await tween.finished
