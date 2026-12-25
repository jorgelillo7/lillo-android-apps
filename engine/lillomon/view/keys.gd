## Lets a controller or a keyboard drive the menus: keeps one button of the screen on top in
## focus while such a device is in use, and draws a ring round it. Touch puts it away.
class_name LillomonKeys
extends Control

## The mark of a button that takes the focus before the ones drawn ahead of it.
const LEAD := "lead"

## The ring: yellow between two lines of ink, which reads over the menus' green as over paper.
const RING_OUT := 7.0
const RING_WIDE := 8.0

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


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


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
	draw_rect(box.grow(RING_OUT), LillomonPalette.INK, false, RING_WIDE + 6.0)
	draw_rect(box.grow(RING_OUT), LillomonPalette.XP, false, RING_WIDE)
