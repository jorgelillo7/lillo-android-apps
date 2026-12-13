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


## Where a picture of `from` pixels is drawn on a screen of `screen`, its ground brought to `feet`.
static func placed(from: Vector2, screen: Vector2, feet: float, pixel: float) -> Rect2:
	var scale := maxf(pixel, maxf(screen.x / from.x, screen.y / from.y))
	var shown := from * scale
	var at := (screen - shown) / 2.0
	if feet >= 0.0:
		at.y = snappedf(clampf(feet - shown.y * (STAND_WIDE if screen.x > screen.y else STAND), screen.y - shown.y, 0.0), scale)
	return Rect2(at, shown)


## The part of a picture of `from` pixels that such a screen shows, in the picture's own pixels.
static func seen(from: Vector2, screen: Vector2, feet: float, pixel: float) -> Rect2:
	var where := placed(from, screen, feet, pixel)
	var scale := where.size.x / from.x
	return Rect2(-where.position / scale, screen / scale).intersection(Rect2(Vector2.ZERO, from))


func _draw() -> void:
	draw_texture_rect(picture, placed(picture.get_size(), size, feet, pixel), false)
	if base >= 0.0:
		draw_rect(Rect2(0, base, size.x, size.y - base), LillomonPalette.INK)
		draw_rect(Rect2(0, base, size.x, BASE_EDGE), LillomonPalette.CLOTH)
