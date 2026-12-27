## How the map's characters become pictures: the terrain under each tile, which piece of
## assets/tiles/ground.png each quarter of a tile takes, and the things standing on it.
## tools/generate_tiles.py draws the art in the same order.
class_name LillomonTiles
extends RefCounted

const SIZE := 32
const HALF := SIZE / 2
## Art pixels to one pixel of the 16-pixel grain: a distance written for that grain is multiplied by it.
const GRAIN := SIZE / 16
const TERRAINS := ["grass", "tall", "soil", "dirt", "water", "pavement", "road", "plaza", "platform", "track", "colour", "boards", "sand", "chapa", "muro", "tarima", "pared", "risco", "frente", "talud", "seto", "wheat"]
const GROUND := {".": "grass", ",": "tall", "c": "soil", "~": "dirt", "w": "water", "=": "pavement",
	"-": "road", "x": "plaza", "p": "platform", "t": "track", "q": "colour", "k": "boards",
	"a": "sand", "z": "chapa", "Z": "muro", "n": "tarima", "N": "pared", "i": "risco", ":": "sand", "Y": "frente", "^": "talud", "U": "seto", "$": "wheat", "#": "dirt"}
## Things that stand on whatever ground is to their left; beside a field of wheat, on the grass at its edge.
const ON_NEIGHBOUR := "lbsFSCvMPAjHmuyVKdLg1234567890EGIJQOX@"
## Reeds grow on a bank: never on the bridge to their left.
const REEDS := "j"
## Terrains that wall a place in: past the map's corner they carry on, where another place has grass.
const WALLS := ["muro", "pared"]
## Terrains that carry on past the map's corner to the horizon.
const OPEN := ["muro", "pared", "wheat"]
## A bank's face; a map may give it a picture of its own in `looks`, this many tiles across.
const FACE := "^"
const FACE_ACROSS := 8
## Ground that carries on under such a face.
const BARE := ["sand", "dirt"]
## Small things drawn flat on the ground.
const FLAT := {"o": "flowers", "h": "hay", "s": "sign", "b": "bench", "r": "bush",
	"j": "reeds", "e": "ledge", "m": "junk", "u": "drum", "V": "window", "K": "counter", "g": "rug",
	"Q": "stairs", "O": "rock", "X": "mailbox"}
## Tall things the player can walk behind: name and size in pixels.
const TALL := {"T": "tree", "l": "lamp", "F": "fountain", "S": "statue", "C": "cedar", "v": "olive", "M": "mujer", "P": "playground", "A": "poplar",
	"H": "scrap", "y": "pillar", "d": "bed", "L": "loom",
	"1": "sofa", "2": "mesa", "3": "cocina", "4": "libreria", "5": "tele", "6": "planta", "7": "estante", "8": "nevera",
	"9": "cajas", "0": "camilla", "E": "botiquin", "G": "tapiz", "I": "bobinas", "J": "rollos"}
const BUILDING := "RBWD"
## map -> the look of its buildings, for those the map gives no picture of their own.
const STYLES := {"granja": "farm", "valleaguado": "block", "estacion": "station"}
## Columns of ground.png after the four whole-tile variants.
const OUTER := 4
const ROWS_EDGE := 5
const COLUMNS_EDGE := 6
const INNER := 7


## The terrain at `at`. Past the map's edge the edge tile carries on straight out, so a path that
## leaves the map does not stop at a wall of trees; past the edge of a room there is only its wall,
## so its doorway is one tile deep.
static func ground(map: String, at: Vector2i) -> String:
	var size := LillomonMaps.size(map)
	var inside := at.clamp(Vector2i.ZERO, size - Vector2i.ONE)
	if inside != at:
		var rim: String = GROUND.get(LillomonMaps.tile(map, Vector2i.ZERO), "")
		if rim in WALLS:
			return rim
		var corner := inside.x != at.x and inside.y != at.y
		if LillomonTown.is_town(map):
			return LillomonTown.ground(map, at, "" if corner else ground(map, inside))
		if corner:
			var last := ground(map, inside)
			return last if last in OPEN else "grass"
		return GROUND.get(LillomonMaps.tile(map, inside), "grass")
	var tile := LillomonMaps.tile(map, at)
	if GROUND.has(tile):
		return GROUND[tile]
	if tile in ON_NEIGHBOUR or (tile in BUILDING and (LillomonMaps.pale(map) or LillomonMaps.MAPS[map].get("rides", false))):
		var beside := ground(map, at + Vector2i.LEFT) if at.x > 0 else "plaza" if map in LillomonTown.SQUARES else "grass"
		return "grass" if beside == "wheat" or (tile == REEDS and beside == "boards") else beside
	if tile in BUILDING and LillomonTown.is_town(map):
		return _street(map, at)
	return "grass"


## The ground a town's building on tile `at` stands on: raised ground beside it, else what lies
## on both sides of it, a hedge aside, else grass.
static func _street(map: String, at: Vector2i) -> String:
	var found := ""
	for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
		var to := at + way
		# what stands to the right of a building takes its ground from it
		while LillomonMaps.tile(map, to) in BUILDING or (way == Vector2i.RIGHT and LillomonMaps.tile(map, to) in ON_NEIGHBOUR):
			to += way
		var beside := ground(map, to) if to.x >= 0 and to.x < LillomonMaps.size(map).x else "seto"
		if beside == "seto":
			continue
		if beside == "risco":
			return beside
		if found != "" and beside != found:
			return "grass"
		found = beside
	return found if found != "" else "grass"


## The terrain under the one at `at`: a bank, where a path or a thing lies on top of one; else "".
static func under(map: String, at: Vector2i) -> String:
	var size := LillomonMaps.size(map)
	if at.x < 0 or at.y < 0 or at.x >= size.x or at.y >= size.y:
		return ""
	var tile := LillomonMaps.tile(map, at)
	if LillomonMaps.RAISED.contains(tile):
		return "risco"
	if tile == FACE and LillomonMaps.look(map, FACE, "") != "":
		return _at_foot(map, at)
	return under(map, at + Vector2i.LEFT) if tile in ON_NEIGHBOUR else ""


## The ground that carries on under a face drawn with a picture of its own: what lies at its foot, else what is
## beside it; "" for grass, which is under everything.
static func _at_foot(map: String, at: Vector2i) -> String:
	var foot := at
	while LillomonMaps.tile(map, foot) == FACE and foot.y < LillomonMaps.size(map).y:
		foot += Vector2i.DOWN
	for beside: Vector2i in [foot, at + Vector2i.RIGHT, at + Vector2i.LEFT]:
		var there := ground(map, beside)
		if there in BARE:
			return there
	return ""


## Which piece of a face's own picture tile `at` takes: x is its place along (FACE_ACROSS of them, then the same with
## its left end cut, its right one, and both), y whether it is a face alone, the top of a taller one, its middle or its foot.
static func face_piece(map: String, at: Vector2i) -> Vector2i:
	var joins := func(to: Vector2i) -> bool: return ground(map, at + to) == "talud"
	var ends := (0 if joins.call(Vector2i.LEFT) else 1) + (0 if joins.call(Vector2i.RIGHT) else 2)
	var up: bool = joins.call(Vector2i.UP)
	var down: bool = joins.call(Vector2i.DOWN)
	return Vector2i(ends * FACE_ACROSS + posmod(at.x, FACE_ACROSS), (2 if down else 3) if up else (1 if down else 0))


## The column of ground.png for one quarter of a tile, given whether the tiles beside it
## vertically, horizontally and diagonally are the same terrain; -1 is a whole-tile piece.
static func piece(vertical: bool, horizontal: bool, diagonal: bool) -> int:
	if not vertical and not horizontal:
		return OUTER
	if not vertical:
		return ROWS_EDGE
	if not horizontal:
		return COLUMNS_EDGE
	return -1 if diagonal else INNER


## A number from 0 to `of` - 1 that is always the same for a tile, to vary what is drawn there.
static func variant(at: Vector2i, of: int) -> int:
	return absi(at.x * 7349 + at.y * 9151 + at.x * at.y * 31) % of


## Which of the sixteen fence pieces joins the fences next to `at`.
static func fence(map: String, at: Vector2i) -> int:
	var mask := 0
	var bit := 1
	for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if _inside(map, at + d) and LillomonMaps.tile(map, at + d) == "f":
			mask |= bit
		bit *= 2
	return mask


## True for a sign that hangs on a building's wall, which the building's own picture shows.
static func on_wall(map: String, at: Vector2i) -> bool:
	return LillomonMaps.tile(map, at) == "s" and _inside(map, at + Vector2i.LEFT) \
		and LillomonMaps.tile(map, at + Vector2i.LEFT) in BUILDING


## The map's buildings: [{at (top left tile), size (tiles), picture}].
static func buildings(map: String) -> Array:
	var found: Array = []
	var size := LillomonMaps.size(map)
	for y in size.y:
		for x in size.x:
			var at := Vector2i(x, y)
			if not _built(map, at) or _built(map, at + Vector2i.LEFT) or _built(map, at + Vector2i.UP):
				continue
			var wide := 1
			while _built(map, at + Vector2i(wide, 0)):
				wide += 1
			var deep := 1
			while _built(map, at + Vector2i(0, deep)):
				deep += 1
			var named: String = LillomonMaps.MAPS[map].pictures.get("%d,%d" % [x, y], "")
			var picture := "res://assets/buildings/%s.png" % (named if named != "" else "%s_%d" % [STYLES.get(map, "block"), wide])
			found.append({"at": at, "size": Vector2i(wide, deep), "picture": picture})
	return found


static func _built(map: String, at: Vector2i) -> bool:
	return _inside(map, at) and (LillomonMaps.tile(map, at) in BUILDING or on_wall(map, at))


static func _inside(map: String, at: Vector2i) -> bool:
	var size := LillomonMaps.size(map)
	return at.x >= 0 and at.y >= 0 and at.x < size.x and at.y < size.y
