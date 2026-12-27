## The place the player is in, small, in a corner of the screen: its ground, the ways out, the
## player, and the goal or the way out that leads to it.
class_name LillomonMinimap
extends Control

signal pressed

## The most room the map takes, in units of the 720 base, and the frame round it.
const MOST := Vector2(192, 192)
const FRAME := 6.0
## The light line round the frame.
const RIM := 2.0
## A tile is never drawn smaller than this, nor bigger.
const CELL_LEAST := 3.0
const CELL_MOST := 12.0
## How long the marks take to go from bright to dim and back, in seconds.
const BLINK := 0.9
## The player's dot and the goal's diamond, in units of the 720 base whatever the size of a tile.
const DOT := 7.0
const MARK := 8.0

var map := ""
var player := Vector2i.ZERO
## As LillomonAtlas.heading gives it.
var toward := {"map": "", "at": -Vector2i.ONE, "exits": []}
var _time := 0.0
var _ground: Texture2D
var _drawn_for := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## Shows `of_map` with the player on `at`, heading `to` (LillomonAtlas.heading).
func show_place(of_map: String, at: Vector2i, to: Dictionary) -> void:
	if of_map != map:
		map = of_map
		_ground = null
		custom_minimum_size = cell() * Vector2(LillomonMaps.size(map)) + Vector2.ONE * FRAME * 2.0
		size = custom_minimum_size
	player = at
	toward = to
	queue_redraw()


## The side of a tile on the minimap: the biggest whole number that keeps the map inside MOST.
func cell() -> float:
	if map == "":
		return CELL_LEAST
	var tiles := Vector2(LillomonMaps.size(map))
	return clampf(floorf(minf(MOST.x / tiles.x, MOST.y / tiles.y)), CELL_LEAST, CELL_MOST)


## The colour of tile `at` of `of_map`.
static func ink(of_map: String, at: Vector2i) -> Color:
	var tile := LillomonMaps.tile(of_map, at)
	if tile == "T":
		return LillomonPalette.MAP_WOODS
	if tile in LillomonTiles.BUILDING or (tile == "@" and of_map in LillomonTown.SQUARES):
		return LillomonPalette.MAP_BUILDING
	return LillomonPalette.MAP_GROUND.get(LillomonTiles.ground(of_map, at), LillomonPalette.MAP_GROUND.grass)


## The ways out of `of_map`: the tiles that take the player to another place.
static func ways_out(of_map: String) -> Array:
	var out: Array = []
	for exit: Dictionary in LillomonMaps.MAPS[of_map].exits:
		out.append(Vector2i(exit.at[0], exit.at[1]))
	return out


func _painted() -> Texture2D:
	if _ground == null or _drawn_for != map:
		var tiles := LillomonMaps.size(map)
		var image := Image.create_empty(tiles.x, tiles.y, false, Image.FORMAT_RGBA8)
		for y in tiles.y:
			for x in tiles.x:
				image.set_pixel(x, y, ink(map, Vector2i(x, y)))
		_ground = ImageTexture.create_from_image(image)
		_drawn_for = map
	return _ground


func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
		accept_event()
		pressed.emit()


func _draw() -> void:
	if map == "":
		return
	var side := cell()
	var tiles := Vector2(LillomonMaps.size(map))
	draw_style_box(_panel(), Rect2(Vector2.ZERO, tiles * side + Vector2.ONE * FRAME * 2.0))
	var origin := Vector2.ONE * FRAME
	draw_texture_rect(_painted(), Rect2(origin, tiles * side), false)
	var bright := 0.55 + 0.45 * absf(sin(_time * PI / BLINK))
	for at: Vector2i in ways_out(map):
		if not toward.exits.has(at):
			draw_rect(Rect2(origin + Vector2(at) * side, Vector2.ONE * side).grow(1.0), LillomonPalette.MAP_EXIT)
	for at: Vector2i in toward.exits:
		_mark(origin + (Vector2(at) + Vector2.ONE * 0.5) * side, MARK, Color(LillomonPalette.MAP_GOAL, bright))
	if toward.at != -Vector2i.ONE:
		_mark(origin + (Vector2(toward.at) + Vector2.ONE * 0.5) * side, MARK, Color(LillomonPalette.MAP_GOAL, bright))
	var me := origin + (Vector2(player) + Vector2.ONE * 0.5) * side
	draw_circle(me, DOT + 2.0, LillomonPalette.INK)
	draw_circle(me, DOT, LillomonPalette.MAP_PLAYER)
	draw_circle(me, DOT * 0.5, LillomonPalette.ACCENT)


## A diamond with a dark rim: the goal.
func _mark(at: Vector2, reach: float, colour: Color) -> void:
	for pair: Array in [[reach + 2.0, Color(LillomonPalette.INK, colour.a)], [reach, colour]]:
		var r: float = pair[0]
		draw_colored_polygon(PackedVector2Array([at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)]), pair[1])


func _panel() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = LillomonPalette.INK
	style.border_color = LillomonPalette.PAPER
	style.set_border_width_all(int(RIM))
	style.set_corner_radius_all(6)
	return style
