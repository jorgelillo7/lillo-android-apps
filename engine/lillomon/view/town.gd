## What makes a town read as one: past a town map's edge its streets and blocks of flats instead of
## woods, the lines painted on its roads, its zebra crossings and the shade at a building's foot.
class_name LillomonTown
extends RefCounted

const MAPS := ["puerto", "casco", "valleaguado", "estacion", "realsitio", "mejorada", "villa", "albufera", "palomeras", "tiopio", "alcala", "vicalvaro", "torrejon", "torrejon_este", "torrejon_oeste", "rivas_centro", "covibar"]
## Squares closed by their own fronts: their paving carries on past the edge, and so do the rows of
## houses: the rows of the map their fronts stand on, and the ones above and below it.
const SQUARES := ["sol"]
const FRONTS := [1, 12, 20, 26]
const FRONTS_BEYOND := [-6, 33]
## Ground that carries on past the edge to the horizon: a street, a river, the railway.
const CARRIES := ["road", "water", "track", "platform", "dirt", "boards"]
## Pictures of ground laid out and of bare hills, with no walls to throw a shade.
const OPEN_GROUND := ["tanque_redondo", "barco_juegos_8", "velodromo_8", "olivo_anillo_3", "grada_lago_3", "barranco_5", "cerro_rojo_8", "carcava_grande_8", "pena_bermeja_8", "observatorio_aves_3",
	"loma_4", "loma_5", "loma_6", "loma_b_6", "loma_c_6", "resalto_coche_10", "estanque_5", "lago_isla_5", "obelisco_calado_3", "mirador_acero_3"]
## Towns whose east side is open country: past the Jarama there are no streets.
const OPEN_EAST := ["realsitio", "torrejon_este"]
## Towns whose north side is open country: the fields up to Paracuellos.
const OPEN_NORTH := ["torrejon"]
## Towns whose south side is open country: past the railway there are only fields.
const OPEN_SOUTH := ["vicalvaro"]
## Past the edge: this many tiles of the map's own ground, a pavement, the ring road, a pavement, blocks.
const VERGE := 1
const RING := [4, 5]
const BLOCKS_FROM := 7
## Flats that fill the blocks: picture and width in tiles; all are three tiles deep.
const FLATS := [["block_4", 4], ["brick_4", 4], ["block_6", 6], ["brick_4", 4]]
const LOT := 7
const DEEP := 3
const PAINT := Color(0.93, 0.93, 0.88, 0.9)
const SHADE := Color(0.08, 0.09, 0.2, 0.2)
## A zebra crossing every this many tiles of a street with pavement on both sides.
const CROSSING_EVERY := 9


static func is_town(map: String) -> bool:
	return map in MAPS or map in SQUARES


## How far `at` is past the map's edge, along each axis; zero inside.
static func out(map: String, at: Vector2i) -> Vector2i:
	var size := LillomonMaps.size(map)
	return (at - at.clamp(Vector2i.ZERO, size - Vector2i.ONE)).abs()


## The terrain of `at`, a tile past the edge of a town map; `edge` is the terrain of the map's tile
## straight in from it, "" in a corner.
static func ground(map: String, at: Vector2i, edge: String) -> String:
	if map in SQUARES:
		return "plaza"
	if edge in CARRIES:
		return edge
	if at.x >= LillomonMaps.size(map).x and map in OPEN_EAST:
		return "sand" if edge == "sand" else "grass"
	if at.y >= LillomonMaps.size(map).y and map in OPEN_SOUTH:
		return "sand" if edge == "sand" else "grass"
	if at.y < 0 and map in OPEN_NORTH:
		return "sand" if edge == "sand" else "grass"
	var far := out(map, at)
	var d := maxi(far.x, far.y)
	if d <= VERGE:
		return {"": "grass", "tall": "grass", "soil": "grass", "plaza": "pavement", "colour": "pavement"}.get(edge, edge)
	return "road" if d in RING else "pavement"


## Draws on `canvas` what stands on `at`, a tile past the edge: the woods on a verge, a street
## tree, a block of flats whose near left corner this is.
static func stand(canvas: LillomonWorld, map: String, at: Vector2i) -> void:
	if map in SQUARES:
		_front(canvas, map, at)
		return
	var terrain := LillomonTiles.ground(map, at)
	var far := out(map, at)
	var d := maxi(far.x, far.y)
	if terrain == "grass":
		canvas.draw_wood(at)
		return
	if terrain != "pavement":
		return
	if d == BLOCKS_FROM - 1 and LillomonTiles.variant(at, 4) == 0:
		var tree: Texture2D = canvas.picture("res://assets/objects/poplar.png" if LillomonTiles.variant(at + Vector2i.ONE, 3) else "res://assets/objects/olive.png")
		canvas.draw_texture(tree, Vector2(at.x * LillomonTiles.SIZE + LillomonTiles.HALF - tree.get_width() / 2.0, (at.y + 1) * LillomonTiles.SIZE - tree.get_height()))
		return
	var flat: Array = FLATS[LillomonTiles.variant(at, FLATS.size())]
	if not _lot(map, at, flat[1]):
		return
	var picture: Texture2D = canvas.picture("res://assets/buildings/%s.png" % flat[0])
	var foot := Vector2(at.x, at.y + 1) * LillomonTiles.SIZE
	shade(canvas, Rect2(foot.x, foot.y, flat[1] * LillomonTiles.SIZE, 0))
	canvas.draw_texture(picture, foot - Vector2(0, picture.get_height()))


## One more house of a square's streets, whose near left corner is `at`.
static func _front(canvas: LillomonWorld, map: String, at: Vector2i) -> void:
	var beside := at.x if at.x < 0 else at.x - LillomonMaps.size(map).x - 1
	var picture := ""
	if at.y in FRONTS and (at.x < 0 or beside >= 0) and posmod(beside, 4) == 0:
		picture = "fachada_sol_4"
	elif at.y in FRONTS_BEYOND and posmod(at.x, 8) == 0:
		picture = "fachada_sol_6"
	if picture != "":
		var art := canvas.picture("res://assets/buildings/%s.png" % picture)
		canvas.draw_texture(art, Vector2(at.x, at.y + 1) * LillomonTiles.SIZE - Vector2(0, art.get_height()))


## True when a block `wide` tiles across can stand with its near left corner on `at`.
static func _lot(map: String, at: Vector2i, wide: int) -> bool:
	var size := LillomonMaps.size(map)
	var far := out(map, at)
	if at.y < 0:
		if far.y % LOT != 2:
			return false
	elif at.y >= size.y:
		if far.y % LOT != 5:
			return false
	elif posmod(at.y, LOT) != LOT - 1:
		return false
	if at.x < 0 and far.y == 0:
		if posmod(at.x + BLOCKS_FROM + wide - 1, LOT) != 0:
			return false
	elif at.x >= size.x and far.y == 0:
		if posmod(at.x - size.x + 1 - BLOCKS_FROM, LOT) != 0:
			return false
	elif posmod(at.x, LOT) != 0:
		return false
	for y in range(at.y - DEEP + 1, at.y + 1):
		for x in range(at.x, at.x + wide):
			var spot := Vector2i(x, y)
			var here := out(map, spot)
			if maxi(here.x, here.y) < BLOCKS_FROM or LillomonTiles.ground(map, spot) != "pavement":
				return false
	# Its picture rises some seven tiles: it must not lean over the ring road.
	var top := out(map, at + Vector2i(0, -6))
	return maxi(top.x, top.y) >= BLOCKS_FROM - 1


## The soft shade along the foot of a building: `foot` is its bottom edge, in pixels.
static func shade(canvas: CanvasItem, foot: Rect2) -> void:
	var g := LillomonTiles.GRAIN
	canvas.draw_rect(Rect2(foot.position.x + g, foot.position.y - g, foot.size.x + 3 * g, 5 * g), SHADE)
	canvas.draw_rect(Rect2(foot.position.x + 2 * g, foot.position.y - g, foot.size.x, 3 * g), SHADE)
	canvas.draw_rect(Rect2(foot.end.x, foot.position.y - 12 * g, 3 * g, 12 * g), SHADE)


## Draws the paint on the road tile `at`: the broken line down the middle of a street, or a crossing.
static func paint(canvas: CanvasItem, map: String, at: Vector2i) -> void:
	if LillomonTiles.ground(map, at) != "road":
		return
	for axis in 2:
		var along := Vector2i.RIGHT if axis == 0 else Vector2i.DOWN
		var across := Vector2i.DOWN if axis == 0 else Vector2i.RIGHT
		if not (_road(map, at - along) and _road(map, at + along)):
			continue
		var before := _run(map, at, -across)
		var after := _run(map, at, across)
		var lanes := before + after + 1
		if lanes > 4:
			continue
		var spot := Vector2(at * LillomonTiles.SIZE)
		var place: int = at.x if axis == 0 else at.y
		if lanes <= 3 and posmod(place, CROSSING_EVERY) == 4 and _kerb(map, at - across * (before + 1)) and _kerb(map, at + across * (after + 1)) \
				and _road(map, at - along * 2) and _road(map, at + along * 2):
			var g := LillomonTiles.GRAIN
			for bar in range((1 if before == 0 else 0) * g, LillomonTiles.SIZE - (1 if after == 0 else 0) * g, 4 * g):
				var bar_at := Vector2(2 * g, bar) if axis == 0 else Vector2(bar, 2 * g)
				canvas.draw_rect(Rect2(spot + bar_at, Vector2(12, 2) * g if axis == 0 else Vector2(2, 12) * g), PAINT)
			continue
		if posmod(place, CROSSING_EVERY) == 4 and lanes <= 3:
			continue
		var dash := (Vector2(8, 2) if axis == 0 else Vector2(2, 8)) * LillomonTiles.GRAIN
		var inset := (Vector2(4, 0) if axis == 0 else Vector2(0, 4)) * LillomonTiles.GRAIN
		if lanes % 2 == 0 and before == lanes / 2:
			canvas.draw_rect(Rect2(spot + inset - Vector2(across) * LillomonTiles.GRAIN, dash), PAINT)
		elif lanes % 2 == 1 and before == after and lanes > 1:
			canvas.draw_rect(Rect2(spot + inset + Vector2(across) * 7 * LillomonTiles.GRAIN, dash), PAINT)


static func _road(map: String, at: Vector2i) -> bool:
	return LillomonTiles.ground(map, at) == "road"


static func _kerb(map: String, at: Vector2i) -> bool:
	return LillomonTiles.ground(map, at) in ["pavement", "plaza"]


## How many road tiles follow `at` going `step`, up to four.
static func _run(map: String, at: Vector2i, step: Vector2i) -> int:
	var count := 0
	while count < 4 and _road(map, at + step * (count + 1)):
		count += 1
	return count
