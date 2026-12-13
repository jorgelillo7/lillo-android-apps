## The touch controls: a direction pad that follows the thumb, an action button, and a switch
## that stays on to run.
class_name LillomonPad
extends Control

signal direction_changed(direction: Vector2i)
signal action
signal run_switched(on: bool)

const RADIUS := 92.0
const DEAD := 18.0
const ACTION_RADIUS := 56.0
const RUN_RADIUS := 34.0

var direction := Vector2i.ZERO
## The run switch: a touch turns it on and the next one off.
var run := false:
	set(on):
		run = on
		queue_redraw()
var _finger := -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(queue_redraw)


func pad_centre() -> Vector2:
	return Vector2(RADIUS + 36.0, size.y - RADIUS - 56.0)


func action_centre() -> Vector2:
	return Vector2(size.x - ACTION_RADIUS - 44.0, size.y - ACTION_RADIUS - 84.0)


func run_centre() -> Vector2:
	return action_centre() + Vector2(-ACTION_RADIUS - RUN_RADIUS - 22.0, 30.0)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var at: Vector2 = get_global_transform().affine_inverse() * event.position
		if event.pressed:
			if at.distance_to(action_centre()) <= ACTION_RADIUS * 1.3:
				action.emit()
			elif at.distance_to(run_centre()) <= RUN_RADIUS * 1.3:
				run = not run
				run_switched.emit(run)
			elif at.distance_to(pad_centre()) <= RADIUS * 1.5 and _finger == -1:
				_finger = event.index
				_aim(at)
		elif event.index == _finger:
			_finger = -1
			_point(Vector2i.ZERO)
	elif event is InputEventScreenDrag and event.index == _finger:
		_aim(get_global_transform().affine_inverse() * event.position)


func _aim(at: Vector2) -> void:
	var off := at - pad_centre()
	if off.length() < DEAD:
		_point(Vector2i.ZERO)
	elif absf(off.x) > absf(off.y):
		_point(Vector2i.RIGHT if off.x > 0 else Vector2i.LEFT)
	else:
		_point(Vector2i.DOWN if off.y > 0 else Vector2i.UP)


func _point(d: Vector2i) -> void:
	if d != direction:
		direction = d
		direction_changed.emit(d)
		queue_redraw()


func release() -> void:
	_finger = -1
	_point(Vector2i.ZERO)


func _draw() -> void:
	var c := pad_centre()
	draw_circle(c, RADIUS, Color(LillomonPalette.INK, 0.35))
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var v := Vector2(d)
		var tip := c + v * RADIUS * 0.78
		var side := Vector2(-v.y, v.x) * 18.0
		var back := c + v * RADIUS * 0.46
		draw_colored_polygon(PackedVector2Array([tip, back + side, back - side]),
			Color(1, 1, 1, 0.95 if d == direction else 0.55))
	var a := action_centre()
	draw_circle(a, ACTION_RADIUS, Color(LillomonPalette.ACCENT, 0.8))
	draw_arc(a, ACTION_RADIUS, 0, TAU, 40, Color(1, 1, 1, 0.8), 4.0)
	var font := LillomonFonts.title()
	draw_string(font, a + Vector2(-13, 15), "A", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color.WHITE)
	var r := run_centre()
	draw_circle(r, RUN_RADIUS, Color(LillomonPalette.ACCENT, 0.85) if run else Color(LillomonPalette.INK, 0.35))
	draw_arc(r, RUN_RADIUS, 0, TAU, 32, Color(1, 1, 1, 0.8 if run else 0.5), 3.0)
	# Two chevrons: faster.
	for shift: float in [-9.0, 5.0]:
		draw_polyline(PackedVector2Array([r + Vector2(shift - 4, -11), r + Vector2(shift + 7, 0), r + Vector2(shift - 4, 11)]),
			Color(1, 1, 1, 0.95 if run else 0.6), 4.0)
