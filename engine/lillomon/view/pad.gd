## The touch controls: a direction pad that follows the thumb, an action button, and a switch
## that stays on to run. A touch anywhere else on the screen steers too, towards its side of the
## player: on the right of them the player walks right, above them up.
class_name LillomonPad
extends Control

signal direction_changed(direction: Vector2i)
signal action
signal run_switched(on: bool)

const RADIUS := 150.0
const DEAD := 26.0
## A touch this near the player, measured from them, does not steer.
const PLAYER_DEAD := 36.0
const ACTION_RADIUS := 56.0
const RUN_RADIUS := 34.0

var direction := Vector2i.ZERO
## The run switch: a touch turns it on and the next one off.
var run := false:
	set(on):
		run = on
		queue_redraw()
var _finger := -1
## Where the finger on the screen is measured from: the pad's centre, or the player.
var _from_player := false
## Gives the player's place on the screen, in the viewport's pixels; unset, only the pad steers.
var player_at: Callable
## Buttons over the map that a touch must reach: a touch on one of them does not steer.
var keep_clear: Array[Control] = []
## A container held clear of the phone's cutouts (LilloSafeArea): the pad and its buttons move in
## by whatever it keeps beyond the plain margin. Unset, they sit where a plain screen has them.
var safe: MarginContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(queue_redraw)


## How far a cutout or a system bar on `side` ("left", "right", "bottom") pushes the controls in.
func room(side: String) -> float:
	return 0.0 if safe == null else maxf(0.0, float(safe.get_theme_constant("margin_" + side) - LilloSafeArea.MINIMUM))


func pad_centre() -> Vector2:
	return Vector2(RADIUS + 24.0 + room("left"), size.y - RADIUS - 44.0 - room("bottom"))


func action_centre() -> Vector2:
	return Vector2(size.x - ACTION_RADIUS - 44.0 - room("right"), size.y - ACTION_RADIUS - 84.0 - room("bottom"))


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
			elif _finger != -1:
				pass
			elif at.distance_to(pad_centre()) <= RADIUS * 1.5:
				_finger = event.index
				_from_player = false
				_aim(at)
			elif player_at.is_valid() and not _on_a_button(event.position):
				_finger = event.index
				_from_player = true
				_aim(at)
		elif event.index == _finger:
			_finger = -1
			_point(Vector2i.ZERO)
	elif event is InputEventScreenDrag and event.index == _finger:
		_aim(get_global_transform().affine_inverse() * event.position)


## True when the screen point `at` (viewport pixels) is on a button that keeps its touch.
func _on_a_button(at: Vector2) -> bool:
	for button in keep_clear:
		if is_instance_valid(button) and button.is_visible_in_tree() and button.get_global_rect().has_point(at):
			return true
	return false


## The player's place on the screen, in this control's own coordinates.
func player_centre() -> Vector2:
	return get_global_transform().affine_inverse() * (player_at.call() as Vector2)


func _aim(at: Vector2) -> void:
	var off := at - (player_centre() if _from_player else pad_centre())
	if off.length() < (PLAYER_DEAD if _from_player else DEAD):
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
		var side := Vector2(-v.y, v.x) * RADIUS * 0.22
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
