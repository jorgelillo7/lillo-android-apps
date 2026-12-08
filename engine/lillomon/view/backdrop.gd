## What is behind a fight: sky, a line of woods and a meadow, in the world's pixel size.
class_name LillomonBackdrop
extends Control

const PIXEL := 4.0
## How far down the screen the meadow starts.
const HORIZON := 0.4

var woods: Texture2D = preload("res://assets/battle/woods.png")
var grass: Texture2D = preload("res://assets/battle/grass.png")


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var horizon := roundf(size.y * HORIZON)
	draw_rect(Rect2(0, 0, size.x, horizon), LillomonPalette.SKY)
	draw_rect(Rect2(0, horizon - 60 * PIXEL, size.x, 60 * PIXEL), LillomonPalette.SKY.lightened(0.35))
	var tile := grass.get_size() * PIXEL
	var y := horizon
	while y < size.y:
		var x := 0.0
		while x < size.x:
			draw_texture_rect(grass, Rect2(Vector2(x, y), tile), false)
			x += tile.x
		y += tile.y
	var strip := woods.get_size() * PIXEL
	var x := 0.0
	while x < size.x:
		draw_texture_rect(woods, Rect2(Vector2(x, horizon - strip.y + 6 * PIXEL), strip), false)
		x += strip.x
