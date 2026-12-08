## The map's open water, redrawn a few times a second so it ripples.
class_name LillomonWater
extends Node2D

const SECONDS := 0.45

var ground: Texture2D
## [{at: Vector2i, corner: Vector2i}]: the quarters of water tiles with water all round them.
var quarters: Array = []
var _frame := 0
var _since := 0.0


func _process(delta: float) -> void:
	_since += delta
	if _since >= SECONDS and not quarters.is_empty():
		_since = 0.0
		_frame += 1
		queue_redraw()


func _draw() -> void:
	var row := LillomonTiles.TERRAINS.find("water") * LillomonTiles.SIZE
	var side := Vector2(LillomonTiles.HALF, LillomonTiles.HALF)
	for q in quarters:
		var half := Vector2(q.corner * LillomonTiles.HALF)
		var column := (LillomonTiles.variant(q.at, 4) + _frame) % 4
		draw_texture_rect_region(ground, Rect2(Vector2(q.at * LillomonTiles.SIZE) + half, side),
			Rect2(Vector2(column * LillomonTiles.SIZE, row) + half, side))
