## What is behind a fight: the picture of the place, filling the screen with its pixels square.
class_name LillomonBackdrop
extends Control

var picture: Texture2D


func _init(scene := "campo") -> void:
	picture = load("res://assets/battle/%s.png" % scene)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var from := picture.get_size()
	var scale := maxf(size.x / from.x, size.y / from.y)
	var shown := from * scale
	draw_texture_rect(picture, Rect2((size - shown) / 2.0, shown), false)
