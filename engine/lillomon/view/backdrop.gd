## What is behind a fight: the picture of the place, its pixels square and `pixel` of the screen's
## measures each, larger only on a screen it would not otherwise fill.
class_name LillomonBackdrop
extends Control

var picture: Texture2D
var pixel := 4.0
## Where on the screen the creatures' feet are, from the top; the picture's ground is brought
## there when it can still fill the screen. Under zero: the picture is centred.
var feet := -1.0: set = _set_feet
## How far down the picture its open ground begins, as a share of its height.
const GROUND := 0.66


func _init(scene := "campo", grain := 4) -> void:
	picture = load("res://assets/battle/%s.png" % scene)
	pixel = grain


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _set_feet(value: float) -> void:
	feet = value
	queue_redraw()


func _draw() -> void:
	var from := picture.get_size()
	var scale := maxf(pixel, maxf(size.x / from.x, size.y / from.y))
	var shown := from * scale
	var at := (size - shown) / 2.0
	if feet >= 0.0:
		at.y = snappedf(clampf(feet - shown.y * GROUND, size.y - shown.y, 0.0), scale)
	draw_texture_rect(picture, Rect2(at, shown), false)
