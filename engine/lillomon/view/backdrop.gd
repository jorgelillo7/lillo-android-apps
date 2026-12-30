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
## Where on the screen the far creature's feet are, from the top; the picture's floor is brought
## up to start behind them. Under zero: only `feet` places the picture.
var far := -1.0: set = _set_far
## Where each picture's floor starts, as a share of its height from the top: under it there is
## only ground, nothing a creature would seem to stand on.
const FLOORS := {
	"bar": 0.82, "barrio": 0.66, "campo": 0.66, "carcavas": 0.66, "catedral": 0.72, "claustro": 0.77, "control": 0.71,
	"estacion": 0.69, "etapa": 0.7, "feria": 0.7, "galeria": 0.72, "humedal": 0.67, "maqueta": 0.68, "mirador": 0.7, "palenque": 0.72, "pinar": 0.71,
	"pista": 0.64, "playa": 0.7, "plaza": 0.71, "reloj": 0.72, "salon": 0.73, "subterranea": 0.64, "tahona": 0.71, "telar": 0.72, "vega": 0.79, "yeseria": 0.71,
}
## The floor line of a picture without one.
const FLOOR := 0.7
## How far behind the far creature's feet the floor starts, as a share of the picture's height.
const BEHIND := 0.012
var floor_line := FLOOR


func _init(scene := "campo", grain := 4) -> void:
	picture = load("res://assets/battle/%s.png" % scene)
	floor_line = float(FLOORS.get(scene, FLOOR))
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


func _set_far(value: float) -> void:
	far = value
	queue_redraw()


## Where a picture of `from` pixels is drawn on a screen of `screen`, its ground brought to `feet`.
## With `far` (the far creature's feet) its floor, which starts at `floor_at` of its height, starts
## behind them: the picture goes up for it, and grows, keeping its shape, when going up would leave
## the screen bare above `bottom` (what a base covers from there down; under zero, the screen's end).
static func placed(from: Vector2, screen: Vector2, feet: float, pixel: float, far := -1.0, floor_at := FLOOR, bottom := -1.0) -> Rect2:
	var scale := maxf(pixel, maxf(screen.x / from.x, screen.y / from.y))
	var end := screen.y if bottom < 0.0 or far < 0.0 else minf(bottom, screen.y)
	if far >= 0.0 and feet >= 0.0:
		scale = maxf(scale, (end - far) / (from.y * (1.0 - floor_at - BEHIND)))
	var shown := from * scale
	var at := (screen - shown) / 2.0
	if feet >= 0.0:
		at.y = feet - shown.y * (STAND_WIDE if screen.x > screen.y else STAND)
		if far >= 0.0:
			at.y = minf(at.y, far - shown.y * (floor_at + BEHIND))
		at.y = snappedf(clampf(at.y, end - shown.y, 0.0), scale)
	return Rect2(at, shown)


## The part of a picture of `from` pixels that such a screen shows, in the picture's own pixels.
static func seen(from: Vector2, screen: Vector2, feet: float, pixel: float, far := -1.0, floor_at := FLOOR, bottom := -1.0) -> Rect2:
	var where := placed(from, screen, feet, pixel, far, floor_at, bottom)
	var scale := where.size.x / from.x
	return Rect2(-where.position / scale, screen / scale).intersection(Rect2(Vector2.ZERO, from))


## Where the picture is drawn on a screen of `screen`.
func where(screen: Vector2) -> Rect2:
	return placed(picture.get_size(), screen, feet, pixel, far, floor_line, base)


func _draw() -> void:
	draw_texture_rect(picture, where(size), false)
	if base >= 0.0:
		draw_rect(Rect2(0, base, size.x, size.y - base), LillomonPalette.INK)
		draw_rect(Rect2(0, base, size.x, BASE_EDGE), LillomonPalette.CLOTH)
