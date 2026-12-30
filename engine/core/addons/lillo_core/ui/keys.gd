## Lets a controller or a keyboard drive the menus: keeps one button of the screen on top in
## focus while such a device is in use, and draws a ring round it. Touch puts it away. Hand it the
## events of `_input` through `heed`, and call `controller_buttons` once.
class_name LilloKeys
extends Control

## The mark of a button that takes the focus before the ones drawn ahead of it.
const LEAD := "lead"
## How far a stick is pushed before it counts.
const STICK := 0.5

## The ring: a bright line between two dark ones, which reads over a light screen as over a dark one.
const RING_OUT := 7.0
const RING_WIDE := 8.0

var _bright: Color
var _dark: Color
## The screens that take the focus, the one on top first.
var roots: Array = []
## A screen that, while it shows no button of its own, keeps the focus off the ones under it.
var talk: Control
var active := false:
	set(value):
		if active != value:
			active = value
			if not active:
				var held := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
				if held != null:
					held.release_focus()
			queue_redraw()


## `bright` and `dark`: the two colours of the ring.
func _init(bright := Color("f0c040"), dark := Color("28304e")) -> void:
	_bright = bright
	_dark = dark


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Puts a controller's A and B on "accept" and "cancel": the engine ties only keys to them.
static func controller_buttons() -> void:
	for pair: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var press := InputEventJoypadButton.new()
		press.button_index = pair[1]
		press.device = -1
		if not InputMap.action_has_event(pair[0], press):
			InputMap.action_add_event(pair[0], press)


## Wakes the focus when `event` comes from a controller or a keyboard, and puts it away on a touch or
## a click. True when it woke it, or kept it awake.
func heed(event: InputEvent) -> bool:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		active = false
		return false
	if not (event is InputEventJoypadButton or event is InputEventKey \
			or (event is InputEventJoypadMotion and absf(event.axis_value) > STICK)):
		return false
	active = true
	return true


## The buttons of the screen on top that can take the focus, in the order they are drawn.
func choices() -> Array:
	for root: Control in roots:
		if not root.is_visible_in_tree():
			continue
		var found := _buttons(root)
		if not found.is_empty() or root == talk:
			return found
	return []


func _buttons(node: Node) -> Array:
	var found := []
	for child in node.get_children():
		if child is BaseButton and child.is_visible_in_tree() and not child.disabled and child.focus_mode != Control.FOCUS_NONE:
			found.append(child)
		found.append_array(_buttons(child))
	return found


func _process(_delta: float) -> void:
	if not active:
		return
	var held := get_viewport().gui_get_focus_owner()
	var can := choices()
	if can.is_empty():
		if held != null:
			held.release_focus()
	elif held == null or not can.has(held):
		var leads := can.filter(func(b: BaseButton) -> bool: return b.has_meta(LEAD))
		(leads[0] if not leads.is_empty() else can[0]).grab_focus()
	queue_redraw()


func _draw() -> void:
	var held := get_viewport().gui_get_focus_owner() if active else null
	if held == null:
		return
	var box := get_global_transform().affine_inverse() * held.get_global_rect()
	draw_rect(box.grow(RING_OUT), _dark, false, RING_WIDE + 6.0)
	draw_rect(box.grow(RING_OUT), _bright, false, RING_WIDE)
