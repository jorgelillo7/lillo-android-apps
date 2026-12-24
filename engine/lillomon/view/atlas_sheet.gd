## The Corredor on one sheet: every place under the sky as a box on a grid, joined to the places
## it leads to. A place the game has not been to is a blank box; the player's is ringed, the goal's
## is gold.
class_name LillomonAtlasSheet
extends Control

## A box and the room it stands in, in units of the 720 base, at full size.
const ROOM := Vector2(84, 92)
const BOX := Vector2(56, 42)
const NAME_SIZE := 17

var seen := {}
var here := ""
var goal := ""
var texts: LillomonTexts
## What ROOM is multiplied by, so that the sheet fits the room it is given.
var fit := 1.0
## map -> its picture, kept while the sheet is up.
var _thumbs := {}


func _init(known: Dictionary, at: String, toward: String, words: LillomonTexts, most_wide := 9999.0) -> void:
	seen = known
	here = LillomonAtlas.outdoors(at)
	goal = LillomonAtlas.outdoors(toward) if toward != "" else ""
	texts = words
	fit = minf(1.0, most_wide / (ROOM.x * LillomonAtlas.SHEET.x))
	custom_minimum_size = ROOM * fit * Vector2(LillomonAtlas.SHEET)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## The middle of the box of the place at `spot` of the sheet.
func middle(spot: Vector2i) -> Vector2:
	return (Vector2(spot) + Vector2(0.5, 0.36)) * ROOM * fit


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
	for pair: Array in links():
		var both: bool = seen.has(pair[0]) and seen.has(pair[1])
		draw_line(middle(LillomonAtlas.spot(pair[0])), middle(LillomonAtlas.spot(pair[1])),
			LillomonPalette.INK if both else Color(LillomonPalette.MUTED, 0.5), 6.0 * fit if both else 3.0 * fit)
	var box := BOX * fit
	for map: String in LillomonAtlas.PLACES:
		if LillomonAtlas.PLACES[map].has("in"):
			continue
		var at := middle(LillomonAtlas.spot(map))
		var known: bool = seen.has(map)
		var frame := Rect2(at - box / 2.0, box)
		if map == goal:
			draw_rect(frame.grow(5.0), LillomonPalette.MAP_GOAL)
		draw_rect(frame.grow(2.0), LillomonPalette.INK)
		if known:
			_thumb(map, frame)
		else:
			draw_rect(frame, LillomonPalette.MAP_UNSEEN)
			draw_string(face, at + Vector2(-box.x / 2.0, 9.0), "?", HORIZONTAL_ALIGNMENT_CENTER, box.x, 26, LillomonPalette.PAPER)
		if map == here:
			draw_circle(at, 9.0, LillomonPalette.INK)
			draw_circle(at, 7.0, LillomonPalette.MAP_PLAYER)
			draw_circle(at, 3.5, LillomonPalette.ACCENT)
		if known or map == goal:
			var size := int(round(NAME_SIZE * maxf(fit, 0.9)))
			draw_string(face, Vector2(at.x - ROOM.x * fit / 2.0, frame.end.y + size + 2.0), texts.t("short_" + map),
				HORIZONTAL_ALIGNMENT_CENTER, ROOM.x * fit, size, LillomonPalette.GOLD_INK if map == goal else LillomonPalette.INK)


## The place itself, shrunk into its box.
func _thumb(map: String, frame: Rect2) -> void:
	if not _thumbs.has(map):
		var tiles := LillomonMaps.size(map)
		var image := Image.create(tiles.x, tiles.y, false, Image.FORMAT_RGBA8)
		for y in tiles.y:
			for x in tiles.x:
				image.set_pixel(x, y, LillomonMinimap.ink(map, Vector2i(x, y)))
		_thumbs[map] = ImageTexture.create_from_image(image)
	draw_texture_rect(_thumbs[map], frame, false)
