## What is behind a fight: the picture of the place, its pixels square and `pixel` of the screen's
## measures each, larger only on a screen it would not otherwise fill.
class_name LillomonBackdrop
extends Control

var picture: Texture2D
var pixel := 4.0
## Where on the screen the creatures' feet are, from the top; the picture's ground is brought
## there when it can still fill the screen. Under zero: the picture is centred.
var feet := -1.0: set = _set_feet
## From here down the screen belongs to the fight's boxes and buttons: a plain base covers the
## picture, so nothing of the scene shows between them. Under zero: no base.
var base := -1.0: set = _set_base
## How far down the picture the creatures stand, as a share of its height: on its open ground, a
## little under the horizon (HORIZON, about 0.7 in every picture). A sideways screen is short and
## stands them nearer to it, to keep the scenery in view.
const STAND := 0.8
const STAND_WIDE := 0.745
const BASE_EDGE := 4.0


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


func _set_base(value: float) -> void:
	base = value
	queue_redraw()


func _draw() -> void:
	var from := picture.get_size()
	var scale := maxf(pixel, maxf(size.x / from.x, size.y / from.y))
	var shown := from * scale
	var at := (size - shown) / 2.0
	if feet >= 0.0:
		at.y = snappedf(clampf(feet - shown.y * (STAND_WIDE if size.x > size.y else STAND), size.y - shown.y, 0.0), scale)
	draw_texture_rect(picture, Rect2(at, shown), false)
	if base >= 0.0:
		draw_rect(Rect2(0, base, size.x, size.y - base), LillomonPalette.INK)
		draw_rect(Rect2(0, base, size.x, BASE_EDGE), LillomonPalette.CLOTH)
