class_name LillomonCover
extends Control
## A picture that fills the control, cropped round a point of it: a tall cover keeps its characters in
## view when the screen is wide.

var texture: Texture2D
## The point of the picture kept in view, as shares of its width and height.
var focus := Vector2(0.5, 0.5)
## On a wide screen: the share of the width, from the left, where the whole picture stands as a poster
## over the picture's own sky. Zero fills the control with the picture.
var poster_share := 0.0

## Behind the poster goes the picture's sky, a little darker so the poster stands out.
const SKY := Vector2(0.5, 0.0)
const BEHIND := Color(0.8, 0.78, 0.86)


func _ready() -> void:
	resized.connect(queue_redraw)


## The part of a picture of `picture` size that fills `area` round `point`.
static func region(picture: Vector2, area: Vector2, point: Vector2) -> Rect2:
	var scale := maxf(area.x / picture.x, area.y / picture.y)
	var shown := area / scale
	var corner := picture * point - shown / 2.0
	return Rect2(corner.clamp(Vector2.ZERO, picture - shown), shown)


func _draw() -> void:
	if texture == null or size.x <= 0.0 or size.y <= 0.0:
		return
	var picture := texture.get_size()
	if poster_share <= 0.0:
		draw_texture_rect_region(texture, Rect2(Vector2.ZERO, size), region(picture, size, focus))
		return
	draw_texture_rect_region(texture, Rect2(Vector2.ZERO, size), region(picture, size, SKY), BEHIND)
	var width := size.y * picture.x / picture.y
	draw_texture_rect(texture, Rect2((size.x * poster_share - width) / 2.0, 0, width, size.y), false)
