## The Corredor on one sheet: every place under the sky as a box on a grid, joined to the places
## it leads to. A place the game has not been to is a blank box; the player's is ringed, the goal's
## is gold.
class_name LillomonAtlasSheet
extends Control

## The most room a place takes on the sheet, in units of the 720 base, and the share of it its box fills.
const ROOM_MOST := Vector2(128, 124)
const BOX_SHARE := Vector2(0.7, 0.52)
const NAME_SIZE := 20
## The room kept over the first row, as a share of a place's, for the ways that run on upward.
const OVER_TOP := 0.16
## place -> {place on another sheet: the side it lies on}, where the way between them is a door or a
## stair, which no rim of the map tells.
const SIDES := {"albufera": {"lago": Vector2i.LEFT}, "lago": {"albufera": Vector2i.RIGHT}}

var seen := {}
var here := ""
var goal := ""
var texts: LillomonTexts
## The room each place has, so that the sheet fits the `most` it is given.
var room := ROOM_MOST
## Which sheet of the Corredor this is.
var page := 0
## map -> its picture, kept while the sheet is up.
var _thumbs := {}


func _init(known: Dictionary, at: String, toward: String, words: LillomonTexts, most := Vector2(9999, 9999), of_page := -1) -> void:
	seen = known
	here = LillomonAtlas.outdoors(at)
	goal = LillomonAtlas.outdoors(toward) if toward != "" else ""
	texts = words
	page = of_page if of_page >= 0 else LillomonAtlas.sheet_of(here)
	# Half a place more on each side, for the ways that run on to another sheet.
	var grid := Vector2(LillomonAtlas.SHEETS[page]) + Vector2(1.0 if LillomonAtlas.SHEETS.size() > 1 else 0.0, OVER_TOP)
	room = (most / grid).min(ROOM_MOST).floor()
	custom_minimum_size = room * grid
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## The middle of the box of the place at `spot` of the sheet.
func middle(spot: Vector2i) -> Vector2:
	return (Vector2(spot) + Vector2(1.0 if LillomonAtlas.SHEETS.size() > 1 else 0.5, 0.36 + OVER_TOP)) * room


## The side of `mine` on which the way to `other`, a place of another sheet, leaves it: the rim its exit
## lies on; without one, right for a later sheet and left for an earlier.
static func side(mine: String, other: String) -> Vector2i:
	if SIDES.get(mine, {}).has(other):
		return SIDES[mine][other]
	var last := LillomonMaps.size(mine) - Vector2i.ONE
	for exit: Dictionary in LillomonMaps.MAPS[mine].exits:
		if LillomonAtlas.outdoors(exit.to) != other:
			continue
		if exit.at[1] == 0:
			return Vector2i.UP
		if exit.at[1] == last.y:
			return Vector2i.DOWN
		if exit.at[0] == 0:
			return Vector2i.LEFT
		if exit.at[0] == last.x:
			return Vector2i.RIGHT
	return Vector2i.RIGHT if LillomonAtlas.sheet_of(other) > LillomonAtlas.sheet_of(mine) else Vector2i.LEFT


## Every pair of places under the sky that a way joins, each once: [[a, b]].
static func links() -> Array:
	var out: Array = []
	for map: String in LillomonMaps.MAPS:
		for exit: Dictionary in LillomonMaps.MAPS[map].exits:
			var pair := [LillomonAtlas.outdoors(map), LillomonAtlas.outdoors(exit.to)]
			pair.sort()
			if pair[0] != pair[1] and not out.has(pair):
				out.append(pair)
	return out


func _draw() -> void:
	var face := LillomonFonts.title()
	var box := (room * BOX_SHARE).floor()
	for pair: Array in links():
		var both: bool = seen.has(pair[0]) and seen.has(pair[1])
		var sheets := [LillomonAtlas.sheet_of(pair[0]), LillomonAtlas.sheet_of(pair[1])]
		if sheets[0] != page and sheets[1] != page:
			continue
		if sheets[0] != sheets[1]:
			# A way that runs on to another sheet: a stub toward the side that sheet lies on.
			var mine: String = pair[0] if sheets[0] == page else pair[1]
			var toward := Vector2(side(mine, pair[1] if mine == pair[0] else pair[0]))
			var from := middle(LillomonAtlas.spot(mine))
			var to := Vector2(size.x - 6.0 if toward.x > 0.0 else 6.0, from.y)
			if toward.x != 0.0 and _neighbour(mine, int(toward.x)):
				to.x = from.x + toward.x * (box.x / 2.0 + 10.0)
			if toward.y < 0.0:
				to = Vector2(from.x, from.y - box.y / 2.0 - 10.0)
			elif toward.y > 0.0:
				to = Vector2(from.x, from.y + box.y / 2.0 + NAME_SIZE + 12.0)
			var ink := LillomonPalette.INK if both else LillomonPalette.MUTED
			var across := Vector2(toward.y, toward.x) * 10.0
			draw_line(from, to, ink if both else Color(ink, 0.5), 6.0 if both else 3.0)
			draw_colored_polygon(PackedVector2Array([to - across, to + across, to + toward * 12.0]), ink)
			continue
		draw_line(middle(LillomonAtlas.spot(pair[0])), middle(LillomonAtlas.spot(pair[1])),
			LillomonPalette.INK if both else Color(LillomonPalette.MUTED, 0.5), 6.0 if both else 3.0)
	for map: String in LillomonAtlas.PLACES:
		if LillomonAtlas.PLACES[map].has("in") or LillomonAtlas.sheet_of(map) != page:
			continue
		var at := middle(LillomonAtlas.spot(map))
		var known: bool = seen.has(map)
		var frame := Rect2(at - box / 2.0, box)
		if map == goal:
			draw_rect(frame.grow(6.0), LillomonPalette.MAP_GOAL)
		draw_rect(frame.grow(2.0), LillomonPalette.INK)
		if known:
			_thumb(map, frame)
		else:
			draw_rect(frame, LillomonPalette.MAP_UNSEEN)
			draw_string(face, Vector2(frame.position.x, at.y + 11.0), "?", HORIZONTAL_ALIGNMENT_CENTER, box.x, 32, LillomonPalette.PAPER)
		if map == here:
			draw_circle(at, 11.0, LillomonPalette.INK)
			draw_circle(at, 9.0, LillomonPalette.MAP_PLAYER)
			draw_circle(at, 4.5, LillomonPalette.ACCENT)
		if known or map == goal:
			# The name sits on a strip of paper, so a way that runs down to the next place passes behind it.
			var name := texts.t("short_" + map)
			var letters := name_size(name, room.x)
			var wide := minf(face.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x, room.x)
			var line := frame.end.y + 6.0
			draw_rect(Rect2(at.x - wide / 2.0 - 3.0, line, wide + 6.0, NAME_SIZE + 2.0), LillomonPalette.PAPER)
			draw_string(face, Vector2(at.x - room.x / 2.0, line + NAME_SIZE - 3.0), name,
				HORIZONTAL_ALIGNMENT_CENTER, room.x, letters, LillomonPalette.GOLD_INK if map == goal else LillomonPalette.INK)


## The size of letter at which `name` fits whole in the `wide` room of its place.
static func name_size(name: String, wide: float) -> int:
	var letters := NAME_SIZE
	while letters > 10 and LillomonFonts.title().get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x > wide:
		letters -= 1
	return letters


## Whether another place of the sheet stands on the row of `map`, on the side the way runs to.
func _neighbour(map: String, toward: int) -> bool:
	var mine := LillomonAtlas.spot(map)
	for other: String in LillomonAtlas.PLACES:
		if LillomonAtlas.PLACES[other].has("in") or LillomonAtlas.sheet_of(other) != page:
			continue
		var spot := LillomonAtlas.spot(other)
		if spot.y == mine.y and signi(spot.x - mine.x) == toward:
			return true
	return false


## The place itself, shrunk into its box.
func _thumb(map: String, frame: Rect2) -> void:
	if not _thumbs.has(map):
		var tiles := LillomonMaps.size(map)
		var image := Image.create_empty(tiles.x, tiles.y, false, Image.FORMAT_RGBA8)
		for y in tiles.y:
			for x in tiles.x:
				image.set_pixel(x, y, LillomonMinimap.ink(map, Vector2i(x, y)))
		_thumbs[map] = ImageTexture.create_from_image(image)
	draw_texture_rect(_thumbs[map], frame, false)
