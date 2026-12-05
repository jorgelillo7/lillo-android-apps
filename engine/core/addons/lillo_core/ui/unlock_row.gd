## A row of round choices (a ball's pattern, a trail, a flag), each drawn by the game, the chosen
## one ringed; one not yet earned is dimmed under a padlock and tapping it emits `locked_picked`
## instead of choosing it, so the game can say how to earn it.
class_name LilloUnlockRow
extends HBoxContainer

signal picked(index: int)
signal locked_picked(index: int)

var selected := 0
var buttons: Array[Button] = []
var _locked: Array = []


## `locked`: per choice, true while it is not earned. `draw_item`: `func(canvas: Control, index:
## int, size: float)` draws choice `index` in a square of `size`. `ring`: the chosen one's ring;
## `lock`: the padlock's colour, dark to read on a light card.
func _init(locked: Array, chosen: int, draw_item: Callable, ring: Color, size := 64.0,
		lock := Color(0.17, 0.15, 0.25, 0.9)) -> void:
	_locked = locked
	selected = chosen
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", int(size * 0.16))
	for i in locked.size():
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(size, size)
		b.draw.connect(func() -> void:
			if i == selected:
				b.draw_arc(Vector2(size, size) / 2.0, size * 0.47, 0.0, TAU, 32, ring, maxf(3.0, size * 0.07), true)
			draw_item.call(b, i, size))
		if locked[i]:
			# Only the choice fades; the padlock over it stays solid.
			b.self_modulate = Color(1, 1, 1, 0.35)
			b.add_child(padlock(lock))
		b.pressed.connect(func() -> void: press(i))
		buttons.append(b)
		add_child(b)


## What a tap on choice `index` does.
func press(index: int) -> void:
	if index < 0 or index >= _locked.size():
		return
	if _locked[index]:
		locked_picked.emit(index)
		return
	selected = index
	for b in buttons:
		b.queue_redraw()
	picked.emit(index)


## A padlock drawn over the whole of its parent, for anything not open yet.
static func padlock(colour := Color(1, 1, 1, 0.85)) -> Control:
	var lock := Control.new()
	lock.set_anchors_preset(Control.PRESET_FULL_RECT)
	lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lock.draw.connect(func() -> void:
		var k := lock.size.x / 96.0
		var c := lock.size * 0.5 + Vector2(0, 6) * k
		lock.draw_arc(c + Vector2(0, -12) * k, 10.0 * k, PI, TAU, 16, colour, 5.0 * k, true)
		lock.draw_rect(Rect2(c + Vector2(-16, -12) * k, Vector2(32, 26) * k), colour)
		lock.draw_circle(c, 3.5 * k, Color(0.35, 0.35, 0.4)))
	return lock
