## The shadows of clouds drifting over a map.
class_name LillomonClouds
extends Node2D

const SPEED := 5.0 * LillomonTiles.GRAIN
const SIZE := Vector2(190, 110) * LillomonTiles.GRAIN

## The area the shadows cross, in the map's pixels.
var area := Rect2()
var _shade: GradientTexture2D
var _spots: Array = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(0.05, 0.1, 0.2, 0.22), Color(0.05, 0.1, 0.2, 0.0)])
	_shade = GradientTexture2D.new()
	_shade.gradient = gradient
	_shade.fill = GradientTexture2D.FILL_RADIAL
	_shade.fill_from = Vector2(0.5, 0.5)
	_shade.fill_to = Vector2(1.0, 0.5)
	_shade.width = 64
	_shade.height = 64
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 5:
		_spots.append(Vector2(rng.randf(), rng.randf()))


func _process(delta: float) -> void:
	for i in _spots.size():
		_spots[i].x = fposmod(_spots[i].x + delta * SPEED / maxf(1.0, area.size.x), 1.0)
	queue_redraw()


func _draw() -> void:
	for spot in _spots:
		draw_texture_rect(_shade, Rect2(area.position + spot * area.size - SIZE / 2.0, SIZE), false)
