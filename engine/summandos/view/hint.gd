## A hint over the run for the first level: a line of text with, under it, a fingertip sliding
## towards where the squad should go (or pressing in place once it is there) and a chevron in that
## direction.
class_name SummandosHint
extends Control

## How far the fingertip slides, in pixels, and how long one slide takes, in seconds.
const SLIDE := 110.0
const SLIDE_SECONDS := 0.9
const TIP_RADIUS := 26.0

var label: Label
## -1 slide left, 1 right, 0 press in place.
var direction := 0.0
var _finger: Color
var _outline: Color
var _arrow: Color
var _time := 0.0


func _init(finger: Color, outline: Color, arrow: Color) -> void:
	_finger = finger
	_outline = outline
	_arrow = arrow
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	label = LilloTheme.title("", 30)
	label.add_theme_color_override("font_color", arrow)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	visible = false


## Shows `text` with the finger sliding towards `towards` (-1, 0 or 1); an empty text hides it.
func say(text: String, towards: float) -> void:
	visible = text != ""
	if label.text != text:
		_time = 0.0
	label.text = text
	direction = towards


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	label.size = Vector2(size.x, 0)
	label.position = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	var centre := Vector2(size.x * 0.5, label.size.y + TIP_RADIUS + 14.0)
	var phase := fmod(_time, SLIDE_SECONDS) / SLIDE_SECONDS
	var tip := centre
	var press := 1.0
	if direction == 0.0:
		press = 1.0 - 0.2 * sin(phase * PI)
	else:
		tip = centre + Vector2(direction * SLIDE * ease(phase, 0.5) - direction * SLIDE * 0.5, 0)
		var head := centre + Vector2(direction * (SLIDE * 0.5 + 60.0), 0)
		var back := Vector2(-direction * 26.0, 0)
		var chevron := PackedVector2Array([head + back + Vector2(0, -30), head, head + back + Vector2(0, 30)])
		draw_polyline(chevron, _outline, 22.0, true)
		draw_polyline(chevron, _arrow, 12.0, true)
	var fade := 1.0 - smoothstep(0.75, 1.0, phase) if direction != 0.0 else 1.0
	draw_circle(tip, (TIP_RADIUS + 5.0) * press, Color(_outline, fade))
	draw_circle(tip, TIP_RADIUS * press, Color(_finger, fade))
