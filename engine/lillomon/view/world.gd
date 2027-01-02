## The map on screen: its tiles, the people on it and the player walking a tile at a time.
class_name LillomonWorld
extends Node2D

signal stepped(at: Vector2i)
signal interacted(kind: String, id: String)
## The player walked into `at` and could not go on.
signal bumped(at: Vector2i)

## What gypsum does to the ground of a "pale" map: a floor of pale ochre, and faces whiter than it. No colour of
## the ground reaches full white, or its grain is lost.
const GYPSUM := {"sand": Color(0.96, 0.955, 0.88), "talud": Color(1.03, 1.07, 1.18)}
## What turns the grass of a "dry" map to a meadow in summer.
const STRAW := Color(1.3, 0.94, 0.86)
const STRAW_TERRAINS := ["grass", "tall", "risco"]
## Raised ground stays paler than the ground around it.
const STRAW_RAISED := Color(1.42, 1.03, 0.92)
## The same on a slope burnt "gold".
const GOLD := {"grass": Color(1.5, 0.93, 0.8), "tall": Color(2.1, 1.02, 0.68), "risco": Color(1.62, 1.02, 0.88)}
## What turns the sand of a map with "gravel" to pale gravel.
const GRAVEL := Color(0.96, 1.0, 1.1)
const TILE := LillomonTiles.SIZE
const GRAIN := LillomonTiles.GRAIN
const FRAMES := 4
## What a hero's walking sheet with the champion's scarf adds to their name.
const SCARF := "_bufanda"
const ROWS := {"down": 0, "right": 1, "up": 2, "left": 3}
const DIRECTIONS := {"down": Vector2i.DOWN, "left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP}
const STEP_SECONDS := 0.16
## A running step takes this share of a walking one; inside a building the player always walks.
const RUN_PACE := 0.55
## A step on the bike, as a share of the step it would be on foot.
const BIKE_PACE := 0.5
## A tile's side on a screen 720 across, which the zoom keeps as near as whole pixels allow.
const TILE_ON_SCREEN := 64.0
## How far above the foot of their tile somebody's feet are, and how far a mark over a head comes
## down onto it, in pixels of the 16-pixel grain.
const FEET_UP := 2
const MARK_OVER_HEAD := 2
## How solid something huge going by is drawn.
## kind of trainer -> the picture of their fight mark; anybody else carries the plain one.
const MARKS := {"grade": "fight_grade", "leader": "fight_leader", "crown": "fight_crown", "last": "fight_crown_big"}
## Somebody walking a beat takes this many times the player's step, stands this long at each end
## of it, and waits this long when the way is taken.
const BEAT_PACE := 2.0
const BEAT_REST := 1.4
const BEAT_BLOCKED := 0.5
## A dry bramble across a way: thorny canes, the colour of straw.
const BRAMBLE := [
	"................",
	"...#....#.....#.",
	"..#s#..#s#...#s#",
	"...#s##sSs#.#s#.",
	".##.#sSsssS#sS#.",
	"#ss##sssSssSss#.",
	".#sSsSs#sssSsSs#",
	"#sSssSsssSs#sss#",
	"#ssS#ssSsssSsSs#",
	"#SsssSs#sSsssSs#",
	"#sSsSsssSss#sss#",
	"#sssS#sSssSsSsS#",
	"#SsSssSssSsssSs#",
	"#sSsSsSsSsSsSsS#",
	".##############.",
]
const BRAMBLE_INKS := {"#": Color("2b2340"), "s": Color("c9a45c"), "S": Color("8f6a36")}
## kind of obstacle -> its picture drawn here, for those with no picture in assets/objects: rows
## of letters and their inks.
const OBSTACLES := {
	"bidon": [[
		"....########....", "..##bbbbbbbb##..", ".#bBBBBBBBBBBb#.", ".#bbbbbbbbbbbb#.", ".#BbbbbbbbbbbB#.", ".##############.",
		".#BbbwbbbbbbbB#.", ".#BbbwbbbbbbbB#.", ".#BbbbbbbbbbbB#.", ".##############.", ".#BbbbbbbbbbbB#.", ".#BbbwbbbbbbbB#.",
		".#BbbbbbbbbbbB#.", ".#bBBBBBBBBBBb#.", "..############.."],
		{"#": Color("2b2340"), "b": Color("3f7fc8"), "B": Color("2a5a9a"), "w": Color("9cc8f0")}],
	"chatarra": [[
		"................", "......##........", ".....#gg#..##...", "....#gGgg##rr#..", "...#rrgGg#rRr#..", "..#rRr#gg#rrr#..",
		".#grrr#GgggRr##.", "#gGg##gggGg#rrr#", "#ggg#rr#ggg#rRr#", "#Ggg#rRr#Gg#rrr#", "#gggg#rr#gggg#r#", "#gGggg##gGgGgg##",
		"#ggGgggggggggGg#", "#GgggGggGggGggg#", ".##############."],
		{"#": Color("2b2340"), "g": Color("a8a39b"), "G": Color("7f7a74"), "r": Color("c46a3a"), "R": Color("8f4526")}],
	"zanja": [[
		"................", "................", "................", "................", "..e..........e..", ".eeEeeeeeeEeeee.",
		"eE############Ee", "e#dddddddddddd#e", "E#dDddddDdddDd#E", "e#ddddDdddDddd#e", "e#DddddddDdddd#e", "eE############Ee",
		".eeeeEeeeeeEeee.", "..e........e....", "................"],
		{"#": Color("2b2340"), "e": Color("9a6a3c"), "E": Color("7a4f2a"), "d": Color("3a2a30"), "D": Color("2b2028")}],
	"compuerta": [[
		".......#........", "...##.#y#.......", "..#yy##y###.....", "...##.#y#yy#....", ".......#.##.....", ".......#........",
		"################", "#pPpPpPpPpPpPpP#", "#pPpPpPpPpPpPpP#", "################", "#pPpPpPpPpPpPpP#", "#pPpPpPpPpPpPpP#",
		"#pPpPpPpPpPpPpP#", "################", "#..#........#..#"],
		{"#": Color("2b2340"), "p": Color("b98a55"), "P": Color("8f6a36"), "y": Color("e8c860")}],
	"terraplen": [[
		"................", "......####......", "....##eeEe##....", "...#eEeeeeeE#...", "..#eeeeOOeeee#..", ".#eEeeOooOeeEe#.",
		".#eeeeOooOeeee#.", "#eeEeeeOOeeeEee#", "#eeeeeeeeeeeeee#", "#eEeeOOeeeeEeee#", "#eeeOooOeeeeeEe#", "#eeeeOOeeEeeeee#",
		"#EeeeeeeeeeeeeE#", "#eeeEeeeeEeeeee#", ".##############."],
		{"#": Color("2b2340"), "e": Color("9a6a3c"), "E": Color("7a4f2a"), "O": Color("6f6a66"), "o": Color("a8a39b")}],
	"parra": [[
		"....#......#....", "...#y#....#y#...", "..#yYy#..#yYy#..", "...#y####y##....", "....#bBbbBb#....", "...#bb#bb#bb#...",
		"..#bBb#bB#bBb#..", ".#bbb##bb##bbb#.", ".#bB#bbBbbb#Bb#.", ".#bb#bBbbBb#bb#.", ".#Bbb#bbbb#bbB#.", ".#bbBb####bBbb#.",
		".#bbbbBbbBbbbb#.", ".#BbbbbbbbbbbB#.", "..############.."],
		{"#": Color("2b2340"), "b": Color("b08a52"), "B": Color("8a6636"), "y": Color("d9c46a"), "Y": Color("b89a3e")}],
	"caseta": [[
		"......####......", "....##rrrr##....", "..##rrRrrRrr##..", ".#rrRrrrrrrRrr#.", "################", ".#pPpp####ppPp#.",
		".#pppp#DD#pppp#.", ".#pPpp#DD#ppPp#.", ".#pppp#Dw#pppp#.", ".#pPpp#DD#pPpp#.", ".#pppp#DD#pppp#.", ".#ppPp#DD#ppPp#.",
		".#pppp#DD#pppp#.", ".#pPpp#DD#pPpp#.", ".##############."],
		{"#": Color("2b2340"), "r": Color("b5533a"), "R": Color("8f3d2a"), "p": Color("b98a55"), "P": Color("8f6a36"), "D": Color("1c1626"), "w": Color("f8f6ea")}],
	"oscuro": [[
		"..############..", ".#DDDDDDDDDDDD#.", "#DDdDDDDDDDdDDD#", "#DDDDDDDDDDDDDD#", "#DdDDDDDDDDDDdD#", "#DDDDwwDDwwDDDD#",
		"#DDDDw#DDw#DDDD#", "#DDDDDDDDDDDDDD#", "#DDdDDDDDDDDdDD#", "#DDDDDDDDDDDDDD#", "#DdDDDDDDDDDDdD#", "#DDDDDDDDDDDDDD#",
		"#DDDdDDDDDDdDDD#", "#DDDDDDDDDDDDDD#", "################"],
		{"#": Color("2b2340"), "D": Color("1c1626"), "d": Color("2b2340"), "w": Color("f8f6ea")}],
}
## kind of obstacle -> its picture in assets/objects, when it is not called as the kind is.
const OBSTACLE_PICTURES := {"zarza": "bramble"}
## Something lying on the ground to be picked up: a parcel tied with string, catching the light.
const FIND := [
	"..........w.",
	".........www",
	"..#######.w.",
	".#ppppppp#..",
	"#pPprrpPpp#.",
	"#rrrrrrrrr#.",
	"#pPprrpppP#.",
	"#pppprrppp#.",
	"#pPpprrpPp#.",
	"#ppPprrppp#.",
	".#########..",
]
const FIND_INKS := {"#": Color("2b2340"), "p": Color("f0dcae"), "P": Color("d9bd84"), "r": Color("d9482b"), "w": Color("fff6c8")}
## The woods round a map are not one tree stamped in rows: each leans a little and takes a shade.
const WOOD_SHADES := [Color.WHITE, Color.WHITE, Color(0.86, 0.94, 0.86), Color(0.94, 1.0, 0.8), Color(0.78, 0.9, 0.84)]
## One plain grass tile in this many has wild flowers.
const WILD_FLOWER_ONE_IN := 17
## Terrains whose blades rise over the tile behind them, their pictures, and the ground they rise over.
const TIPS := {"tall": "tall_tips", "wheat": "wheat_tips"}
const TIPS_OVER := ["grass", "sand", "dirt", "soil"]
## The rows at the foot of those pictures that lie on the grass's own tile.
const TIPS_ROOTED := 10
## Tiles of woods drawn round every map.
const BORDER := 14

## How far down the tile the boat sits under whoever is in it, in pixels.
const BOAT_LOW := 6
## How solid, and how long in coming and going, a shape seen once is.
const SHAPE_SEEN := 0.85
const SHAPE_SECONDS := 0.7
var ground: Texture2D = preload("res://assets/tiles/ground.png")
var pictures := {}
## Everything standing on the map, drawn from the back of the map to the front.
var standing: Node2D
## The hour of the day the map is lit for, 0 to 23.
var hour := 12
var _tint: CanvasModulate
var _lamps: Array[Sprite2D] = []
var _blades: Sprite2D
var _bumped := Vector2i(-99, -99)
var map := ""
var hero := "chica"
## True once the hero wears the champion's scarf.
## True once the cup is won: it stands where a map has a place for it.
var trophy := false
## The picture that stands there, in place of the map's own, when it is not "".
var trophy_picture := ""
## How far over its tile the cup is drawn: on the wall behind it.
const TROPHY_RAISED := -24.0
var scarf := false
var player: Sprite2D
var player_at := Vector2i.ZERO
var facing := "down"
## The direction asked for by the pad or the keys; ZERO stands still.
var held := Vector2i.ZERO
## True while a dialogue or a screen has the game: the player does not move.
var locked := false
var moving := false
## True while the player runs: the run button held, or the touch switch on.
var running := false
## True once the player has the bike: under the sky every step takes half the time.
var riding := false
## True once the player has the boat: the water of a map that is sailed is gone on.
var afloat := false
var _boat: Sprite2D
## id -> {sprite, at}: the map's people and any added by the story.
var people := {}
## id -> {ends, goal, wait, stepping}: whoever walks between two tiles of the map and back.
var beats := {}
var _walk := 0.0
var _stepping_to := Vector2i.ZERO
## The step under way: where it set out from, how long it takes and how long it has gone.
var _step_from := Vector2.ZERO
var _step_seconds := 0.0
var _step_done := 0.0
static var _figures := {}
## Screen pixels to one unit of the 720 base: the map is laid on whole screen pixels.
var _stretch := 1.0
## Screen units of the 720 base to one art pixel; see zoom_for.
var zoom := TILE_ON_SCREEN / TILE


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fit_zoom()
	get_viewport().size_changed.connect(_fit_zoom)


## Shows `map_id` with the player standing on `at`.
func show_map(map_id: String, at: Vector2i, look := "down") -> void:
	map = map_id
	for child in get_children():
		child.queue_free()
	people.clear()
	beats.clear()
	var water := LillomonWater.new()
	water.ground = ground
	water.quarters = _open_water()
	add_child(water)
	standing = Node2D.new()
	standing.y_sort_enabled = true
	add_child(standing)
	_stand_things()
	_stand_trophy()
	_blades = Sprite2D.new()
	_blades.texture = ground
	_blades.centered = false
	_blades.region_enabled = true
	_blades.region_rect = Rect2(0, LillomonTiles.TERRAINS.find("tall") * TILE + 9 * GRAIN, TILE, 7 * GRAIN)
	_blades.offset = Vector2(0, -7 * GRAIN)
	_blades.visible = false
	standing.add_child(_blades)
	var clouds := LillomonClouds.new()
	var size := Vector2(LillomonMaps.size(map) * TILE)
	clouds.area = Rect2(-size * 0.3, size * 1.6)
	add_child(clouds)
	_light()
	for n in LillomonMaps.MAPS[map].npcs:
		var stands := Vector2i(n.at[0], n.at[1])
		if not n.has("walks"):
			add_person(n.id, n.actor, stands, n.facing)
			continue
		# A game saved on the first tile of a beat finds its walker at the other end.
		var far := Vector2i(n.walks[0], n.walks[1])
		add_person(n.id, n.actor, far if stands == at else stands, n.facing)
		beats[n.id] = {"ends": [stands, far], "goal": 0 if stands == at else 1, "wait": BEAT_REST, "stepping": false}
	_boat = Sprite2D.new()
	_boat.texture = _picture("res://assets/objects/barca.png")
	_boat.centered = false
	_boat.offset = Vector2((TILE - _boat.texture.get_width()) / 2.0, 1 - _boat.texture.get_height() + BOAT_LOW)
	_boat.visible = false
	standing.add_child(_boat)
	player = _sprite(hero_sheet(hero, scarf))
	standing.add_child(player)
	if LillomonMaps.dark(map):
		_shade()
	player_at = at
	facing = look
	moving = false
	_place(player, at, facing, 0)
	_in_grass(false)
	queue_redraw()
	_follow()


## The quarters of water tiles that are open water, which LillomonWater keeps moving.
func _open_water() -> Array:
	var found: Array = []
	var size := LillomonMaps.size(map)
	for y in size.y:
		for x in size.x:
			var at := Vector2i(x, y)
			if LillomonTiles.ground(map, at) != "water":
				continue
			for q in 4:
				var corner := Vector2i(q % 2, q / 2)
				var side := corner * 2 - Vector2i.ONE
				if LillomonTiles.ground(map, at + Vector2i(0, side.y)) == "water" \
						and LillomonTiles.ground(map, at + Vector2i(side.x, 0)) == "water" \
						and LillomonTiles.ground(map, at + side) == "water":
					found.append({"at": at, "corner": corner})
	return found


## Sets the hour, and lights the map on show again when it is another one.
func set_hour(now: int) -> void:
	if now == hour:
		return
	hour = now
	if map == "":
		return
	for old: Node in [_tint] + _lamps:
		old.get_parent().remove_child(old)
		old.queue_free()
	_light()


## The pictures that give light after dark: where the glow sits from the foot of each, in pixels
## to the right and up, and how wide it is.
const LAMPS := {"lamp": [0, 51, 1.1], "farola_sol": [0, 48, 1.3], "farola_fernandina": [0, 80, 1.5], "farola_curva": [11, 93, 1.2], "farola_columna": [0, 58, 1.1]}


## How strong the coloured glow of a map's `lights` is.
const FAIR_LIGHT := 0.42


## Tints the map for the hour and lights the lamps after dark: it is dark while the creatures of
## the night are out, and low light for an hour before and two after.
func _light() -> void:
	_tint = CanvasModulate.new()
	_lamps.clear()
	var dark := LillomonMaps.night_at(map, hour)
	var low := not dark and hour in [LillomonMaps.NIGHT[1], LillomonMaps.NIGHT[1] + 1, LillomonMaps.NIGHT[0] - 1]
	_tint.color = Color(0.74, 0.77, 0.96) if dark else (Color(1.0, 0.86, 0.72) if low else Color.WHITE)
	add_child(_tint)
	if LillomonMaps.dark(map):
		_tint.color = Color.WHITE
		return
	if not (dark or low):
		return
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(1.0, 0.9, 0.5, 0.75), Color(1.0, 0.8, 0.3, 0.0)])
	var glow := GradientTexture2D.new()
	glow.gradient = gradient
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for one: Dictionary in LillomonMaps.MAPS[map].get("lights", []):
		var shine := Sprite2D.new()
		shine.texture = glow
		shine.material = add
		shine.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		shine.modulate = Color(one.tint, FAIR_LIGHT)
		shine.position = Vector2(one.at[0], one.at[1]) * TILE
		shine.scale = Vector2.ONE * one.wide * TILE / glow.width
		add_child(shine)
		_lamps.append(shine)
	var size := LillomonMaps.size(map)
	for y in size.y:
		for x in size.x:
			var tile := LillomonMaps.tile(map, Vector2i(x, y))
			var lamp: Array = LAMPS.get(LillomonMaps.look(map, tile, LillomonTiles.TALL.get(tile, "")), [])
			if not lamp.is_empty():
				var light := Sprite2D.new()
				light.texture = glow
				light.material = add
				light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				light.position = Vector2(x + 0.5, y + 1) * TILE - Vector2(-lamp[0], lamp[1])
				light.scale = Vector2(lamp[2], lamp[2]) * GRAIN
				add_child(light)
				_lamps.append(light)


## How far the lantern lights a dark map, in tiles from the player, and the size of the dark round it.
const LANTERN_REACH := 3.2
## The depth of what is seen over the dark round the lantern.
const OVER_THE_DARK := 60
## How dark `dim` leaves the map.
const DIMMED := 0.62
const SHADE_TILES := 40.0


## Covers a dark map but for the round the lantern lights, which goes with the player.
func _shade() -> void:
	var gradient := Gradient.new()
	var edge := LANTERN_REACH / (SHADE_TILES / 2.0)
	gradient.offsets = PackedFloat32Array([0.0, edge * 0.55, edge, 1.0])
	gradient.colors = PackedColorArray([Color(1.0, 0.85, 0.5, 0.06), Color(0.2, 0.15, 0.1, 0.25), Color(0.03, 0.03, 0.07, 0.97), Color(0.03, 0.03, 0.07, 0.97)])
	var round := GradientTexture2D.new()
	round.gradient = gradient
	round.width = 256
	round.height = 256
	round.fill = GradientTexture2D.FILL_RADIAL
	round.fill_from = Vector2(0.5, 0.5)
	round.fill_to = Vector2(1.0, 0.5)
	var shade := Sprite2D.new()
	shade.name = "Shade"
	shade.texture = round
	shade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shade.scale = Vector2.ONE * SHADE_TILES * TILE / 256.0
	shade.position = Vector2(TILE / 2.0, -TILE / 2.0)
	shade.z_index = 50
	player.add_child(shade)


## The grass covers the player's feet while they stand in it; `stir` throws a few blades up.
func _in_grass(stir: bool) -> void:
	var deep := LillomonTiles.ground(map, player_at) == "tall"
	_blades.visible = deep
	_blades.modulate = _straw("tall")
	_blades.position = Vector2(player_at.x * TILE, (player_at.y + 1) * TILE + 0.5 * GRAIN)
	if not (deep and stir):
		return
	LillomonSound.play("rustle")
	var blades := CPUParticles2D.new()
	blades.amount = 8
	blades.one_shot = true
	blades.explosiveness = 1.0
	blades.lifetime = 0.4
	blades.direction = Vector2.UP
	blades.spread = 60.0
	blades.initial_velocity_min = 25.0 * GRAIN
	blades.initial_velocity_max = 55.0 * GRAIN
	blades.gravity = Vector2(0, 160) * GRAIN
	blades.scale_amount_min = 1.0 * GRAIN
	blades.scale_amount_max = 2.0 * GRAIN
	blades.color = Color("7ed05a")
	blades.position = Vector2(player_at.x + 0.5, player_at.y + 0.8) * TILE
	add_child(blades)
	blades.emitting = true
	get_tree().create_timer(0.8).timeout.connect(blades.queue_free)


## A "!" pops over the player's head. Await it.
func surprise() -> void:
	var mark := Sprite2D.new()
	mark.texture = _picture("res://assets/objects/alert.png")
	mark.position = Vector2(player_at.x + 0.5, player_at.y - 1.2) * TILE
	mark.scale = Vector2.ZERO
	mark.z_index = 10
	add_child(mark)
	var tween := create_tween()
	tween.tween_property(mark, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.45)
	await tween.finished
	mark.queue_free()


func _stand_things() -> void:
	things.clear()
	built.clear()
	var size := LillomonMaps.size(map)
	for y in size.y:
		for x in size.x:
			var tile := LillomonMaps.tile(map, Vector2i(x, y))
			if LillomonTiles.TALL.has(tile):
				things[Vector2i(x, y)] = _stand(_picture("res://assets/objects/%s.png" % LillomonMaps.look(map, tile, LillomonTiles.TALL[tile])), Vector2(x + 0.5, y + 1) * TILE, true)
	for b in LillomonTiles.buildings(map):
		built[b.at] = _stand(_picture(b.picture), Vector2(b.at.x, b.at.y + b.size.y) * TILE, false)
	overhead.clear()
	raised.clear()
	floors.clear()
	for piece: Dictionary in LillomonMaps.MAPS[map].get("over", []):
		if piece.has("floor"):
			_lay(piece)
		elif piece.has("foot"):
			_raise(piece)
		else:
			_hang(piece)


## Hangs over the heads of the walkers what a map lists in `over`: {at (top left tile), picture, tiles
## (how many it covers, its picture repeated to fill them; the picture's own size without it)}. It may
## start past the map's edge.
func _hang(piece: Dictionary) -> void:
	var sprite := _spread(piece, piece.at)
	sprite.z_index = OVER_HEADS
	add_child(sprite)
	overhead.append(sprite)


## Lays on the ground, under everybody and over the ground's own drawing, a piece of `over` that has a
## `floor`, its top left tile; `tiles` as in `_hang`.
func _lay(piece: Dictionary) -> void:
	var sprite := _spread(piece, piece.floor)
	add_child(sprite)
	move_child(sprite, standing.get_index())
	floors.append(sprite)


func _spread(piece: Dictionary, at: Array) -> Sprite2D:
	var art := _picture("res://assets/buildings/%s.png" % piece.picture)
	var covers := Vector2(piece.tiles[0], piece.tiles[1]) * TILE if piece.has("tiles") else art.get_size()
	var sprite := Sprite2D.new()
	sprite.texture = art
	sprite.centered = false
	sprite.region_enabled = true
	sprite.region_rect = Rect2(Vector2.ZERO, covers)
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.position = Vector2(at[0], at[1]) * TILE
	return sprite


## Stands among the walkers a piece of `over` that has a `foot`, its bottom left tile (`centred`: the
## tile it is centred on).
func _raise(piece: Dictionary) -> void:
	var art := _picture("res://assets/buildings/%s.png" % piece.picture)
	var centred: bool = piece.get("centred", false)
	var foot := Vector2(piece.foot[0] + (0.5 if centred else 0.0), piece.foot[1] + 1) * TILE
	raised.append({"sprite": _stand(art, foot, centred), "pixels": art.get_image()})


## True when the solid part of a raised piece covers the player's figure, who is behind it.
func _hides_player(piece: Dictionary) -> bool:
	var sprite: Sprite2D = piece.sprite
	if player.position.y >= sprite.position.y:
		return false
	var corner := Vector2i(player.position - sprite.position - sprite.offset)
	var pixels: Image = piece.pixels
	var solid := 0
	var looked := 0
	for y in range(FIGURE_HIGH, 0, -FIGURE_STEP):
		for x in range(FIGURE_STEP, TILE - 1, FIGURE_STEP):
			var on := corner + Vector2i(x, -y)
			looked += 1
			if on.x >= 0 and on.y >= 0 and on.x < pixels.get_width() and on.y < pixels.get_height() and pixels.get_pixelv(on).a > 0.5:
				solid += 1
	return solid > looked * FIGURE_HIDDEN


## The tall things standing on the map, by tile.
var things := {}
## The buildings standing on the map, by their top left tile.
var built := {}


## Puts a picture on the map with its foot at `foot` (pixels), centred on it or starting at it.
func _stand(picture: Texture2D, foot: Vector2, centred: bool) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = picture
	sprite.centered = false
	sprite.position = foot
	sprite.offset = Vector2(-picture.get_width() / 2.0 if centred else 0.0, -picture.get_height())
	standing.add_child(sprite)
	return sprite


## Shows the tall thing standing on tile `at` as the object `picture` instead.
func reskin(at: Vector2i, picture: String) -> void:
	if things.has(at):
		var drawn := _picture("res://assets/objects/%s.png" % picture)
		things[at].texture = drawn
		things[at].offset = Vector2(-drawn.get_width() / 2.0, -drawn.get_height())


## Shows the building whose top left tile is `at` as `picture`, of the same size, instead.
func rebuild(at: Vector2i, picture: String) -> void:
	if built.has(at):
		built[at].texture = _picture("res://assets/buildings/%s.png" % picture)


func _picture(path: String) -> Texture2D:
	if not pictures.has(path):
		pictures[path] = load(path)
	return pictures[path]


## The walking sheet of `who`: the one with the champion's scarf once it is worn and drawn.
static func hero_sheet(who: String, with_scarf: bool) -> String:
	var worn := who + SCARF
	return worn if with_scarf and ResourceLoader.exists("res://assets/actors/%s.png" % worn) else who


## Puts the champion's scarf on the hero where they stand.
func wear_scarf() -> void:
	scarf = true
	if player == null:
		return
	var dressed := _sprite(hero_sheet(hero, scarf))
	player.texture = dressed.texture
	player.offset = dressed.offset
	dressed.free()
	_place(player, player_at, facing, 0)


func add_person(id: String, actor: String, at: Vector2i, look: String) -> void:
	var sprite := _sprite(actor)
	standing.add_child(sprite)
	_place(sprite, at, look, 0)
	people[id] = {"sprite": sprite, "at": at}
	if LillomonMaps.tile(map, at) == LillomonMaps.WATER:
		_seat_afloat(sprite)


## Seats a person who is on the water in a kayak that hides their legs.
func _seat_afloat(sprite: Sprite2D) -> void:
	sprite.offset.y += KAYAK_SEAT
	var kayak := Sprite2D.new()
	kayak.name = "Kayak"
	kayak.texture = _picture("res://assets/objects/piragua.png")
	kayak.centered = false
	kayak.position = Vector2((TILE - kayak.texture.get_width()) / 2.0, KAYAK_LOW - kayak.texture.get_height())
	sprite.add_child(kayak)


## The path of the drawn picture of an obstacle of `kind`; those with none there are in OBSTACLES.
static func obstacle_picture(kind: String) -> String:
	return "res://assets/objects/%s.png" % OBSTACLE_PICTURES.get(kind, kind)


## Stands an obstacle of `kind` on `at`: it is in the way until the action button facing it opens it.
func add_obstacle(id: String, at: Vector2i, kind: String) -> void:
	var sprite := Sprite2D.new()
	var drawn := obstacle_picture(kind)
	sprite.centered = false
	if ResourceLoader.exists(drawn):
		sprite.texture = load(drawn)
		sprite.offset = Vector2((TILE - sprite.texture.get_width()) / 2.0, -sprite.texture.get_height())
	else:
		var own: Array = OBSTACLES.get(kind, [BRAMBLE, BRAMBLE_INKS])
		sprite.texture = _inked("obstacle_" + kind, own[0], own[1])
		sprite.scale = Vector2.ONE * (float(TILE) / sprite.texture.get_width())
		sprite.offset = Vector2(0, -sprite.texture.get_height())
	standing.add_child(sprite)
	sprite.position = _spot(at)
	people[id] = {"sprite": sprite, "at": at}


## Lays a thing to be found on `at`: it is in the way, and the action button facing it takes it.
## `shown` is its own picture in assets/objects/, "" for the parcel most of them are.
func add_find(id: String, at: Vector2i, shown := "") -> void:
	var sprite := Sprite2D.new()
	var drawn := "res://assets/objects/%s.png" % (shown if shown != "" else "find")
	sprite.texture = load(drawn) if ResourceLoader.exists(drawn) else _inked("find", FIND, FIND_INKS)
	sprite.centered = false
	sprite.offset = Vector2((TILE - sprite.texture.get_width()) / 2.0, -sprite.texture.get_height() - 2.0 * GRAIN)
	standing.add_child(sprite)
	sprite.position = _spot(at)
	people[id] = {"sprite": sprite, "at": at}


## A small picture written as rows of letters, each letter an ink; "." is clear.
func _inked(key: String, rows: Array, inks: Dictionary) -> Texture2D:
	if not pictures.has(key):
		var image := Image.create_empty(str(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)
		for y in rows.size():
			for x in str(rows[y]).length():
				if inks.has(rows[y][x]):
					image.set_pixel(x, y, inks[rows[y][x]])
		pictures[key] = ImageTexture.create_from_image(image)
	return pictures[key]


func remove_person(id: String) -> void:
	if people.has(id):
		people[id].sprite.queue_free()
		people.erase(id)
		beats.erase(id)


## How far under its tile's foot somebody in a kayak sits, and the kayak lies, in art pixels.
const KAYAK_SEAT := 9.0
const KAYAK_LOW := 9.0
## How solid a fight mark is drawn while the hero stands behind it.
const MARK_OVER_HERO := 0.3
## Bridges and gates hang over the people and under the marks on their heads; one thins out this much
## while the player is beneath it.
const OVER_HEADS := 5
const OVER_HERO := 0.4
var overhead: Array[Sprite2D] = []
## The pieces laid on the ground.
var floors: Array[Sprite2D] = []
## The pieces that stand among the people: [{sprite, pixels}].
var raised: Array[Dictionary] = []
## The player's figure as it is looked for behind them: its height, a sample every few pixels, and the
## share of them covered at which it counts as hidden.
const FIGURE_HIGH := 44
const FIGURE_STEP := 6
const FIGURE_HIDDEN := 0.4


## Hangs over person `id` the mark of a fight on offer, or takes it away.
func mark(id: String, on: bool, kind := "") -> void:
	if not people.has(id) or (marked(id) == on and (not on or people[id].get("mark_kind", "") == kind)):
		return
	if on and marked(id):
		mark(id, false)
	if not on:
		people[id].mark.queue_free()
		people[id].erase("mark")
		return
	var bubble := Sprite2D.new()
	bubble.texture = _fight_mark(kind)
	people[id]["mark_kind"] = kind
	var whom: Sprite2D = people[id].sprite
	var head := whom.offset.y + figure_of(whom.texture).position.y
	bubble.position = Vector2(TILE / 2.0, head + MARK_OVER_HEAD * GRAIN - bubble.texture.get_height() / 2.0)
	people[id].sprite.add_child(bubble)
	people[id]["mark"] = bubble
	var bob := bubble.create_tween().set_loops()
	bob.tween_property(bubble, "position:y", bubble.position.y - 2.0 * GRAIN, 0.5).set_trans(Tween.TRANS_SINE)
	bob.tween_property(bubble, "position:y", bubble.position.y, 0.5).set_trans(Tween.TRANS_SINE)


func marked(id: String) -> bool:
	return people.has(id) and people[id].has("mark")


func _fight_mark(kind := "") -> Texture2D:
	return _picture("res://assets/objects/%s.png" % MARKS.get(kind, "fight"))


## Who stands on `at`, or is stepping off it.
## The ids of those the map has a place for and who are not there now: they hold no tile.
func away() -> Array:
	return LillomonMaps.MAPS[map].get("npcs", []).map(func(n: Dictionary) -> String: return n.id).filter(func(id: String) -> bool: return not people.has(id))


func person_at(at: Vector2i) -> String:
	for id in people:
		if people[id].at == at or people[id].get("leaving", at + Vector2i.ONE) == at:
			return id
	return ""


## The tile somebody on a beat would step to now, toward the end they are heading for; their own
## when they are there, or when the player or anybody else has the way.
func beat_step(id: String) -> Vector2i:
	var from: Vector2i = people[id].at
	var goal: Vector2i = beats[id].ends[beats[id].goal]
	var to := from + (goal - from).sign()
	if to == from or not LillomonMaps.walkable(map, to, away()) or person_at(to) != "" or to == player_at or (moving and to == _stepping_to):
		return from
	return to


func _walk_beats(delta: float) -> void:
	for id: String in beats:
		var beat: Dictionary = beats[id]
		if beat.stepping:
			continue
		beat.wait -= delta
		if beat.wait > 0.0:
			continue
		if people[id].at == beat.ends[beat.goal]:
			beat.goal = 1 - beat.goal
			beat.wait = BEAT_REST
			continue
		var to := beat_step(id)
		if to == people[id].at:
			beat.wait = BEAT_BLOCKED
		else:
			_step_on_beat(id, to)


## Takes `to` at once, so nobody else steps onto it, and slides the person there.
func _step_on_beat(id: String, to: Vector2i) -> void:
	var p: Dictionary = people[id]
	var beat: Dictionary = beats[id]
	var look := "down"
	for name in DIRECTIONS:
		if DIRECTIONS[name] == to - p.at:
			look = name
	beat.stepping = true
	p.leaving = p.at
	p.at = to
	_place(p.sprite, p.leaving, look, 1)
	# The sprite's own tween: it dies with the sprite when the map changes mid-step.
	var tween: Tween = p.sprite.create_tween()
	tween.tween_property(p.sprite, "position", _spot(to), STEP_SECONDS * BEAT_PACE)
	tween.finished.connect(func() -> void:
		beat.stepping = false
		p.erase("leaving")
		_place(p.sprite, to, look, 0))


## Walks person `id` along `path` (tiles), one after another; await it.
func walk_person(id: String, path: Array) -> void:
	for at in path:
		var p: Dictionary = people[id]
		var d: Vector2i = at - p.at
		var look := "down"
		for name in DIRECTIONS:
			if DIRECTIONS[name] == d:
				look = name
		_place(p.sprite, p.at, look, 1)
		var tween := create_tween()
		tween.tween_property(p.sprite, "position", _spot(at), STEP_SECONDS)
		await tween.finished
		p.at = at
		_place(p.sprite, at, look, 0)


func face(look: String) -> void:
	facing = look
	_place(player, player_at, facing, 0)


func _sprite(actor: String) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/actors/%s.png" % actor)
	sprite.centered = false
	var frame := frame_of(sprite.texture)
	sprite.offset = Vector2((TILE - frame.x) / 2.0, -figure_of(sprite.texture).end.y - FEET_UP * GRAIN)
	sprite.region_enabled = true
	return sprite


## The pixels of a walking sheet's first frame that are drawn: where the head starts and the feet end.
static func figure_of(sheet: Texture2D) -> Rect2i:
	if not _figures.has(sheet):
		var frame := Vector2i(frame_of(sheet))
		_figures[sheet] = sheet.get_image().get_region(Rect2i(Vector2i.ZERO, frame)).get_used_rect()
	return _figures[sheet]


## The size of one frame of a walking sheet: FRAMES across, a row for each way faced.
static func frame_of(sheet: Texture2D) -> Vector2:
	return Vector2(sheet.get_width() / FRAMES, sheet.get_height() / ROWS.size())


## The world's zoom where `stretch` screen pixels show one unit of the 720 base, for tiles `tile`
## art pixels a side: the one nearest TILE_ON_SCREEN at which an art pixel is a whole number of
## screen pixels.
static func zoom_at(stretch: float, tile := TILE) -> float:
	if stretch <= 0.0:
		return TILE_ON_SCREEN / tile
	return maxi(1, roundi(TILE_ON_SCREEN / tile * stretch)) / stretch


## zoom_at for a window of `window` pixels, which the project's stretch fits a square `base` a side in.
static func zoom_for(window: Vector2, tile := TILE, base := 720.0) -> float:
	return zoom_at(minf(window.x, window.y) / base, tile)


func _fit_zoom() -> void:
	var view := get_viewport()
	var shown := view.get_visible_rect().size
	_stretch = float(view.get("size").x) / shown.x if shown.x > 0.0 else 1.0
	zoom = zoom_at(_stretch)
	scale = Vector2(zoom, zoom)
	if player != null and map != "":
		_follow()


const WATCHED_HEIGHT := 0.36
var watched := Vector2i(-1, -1)


func _spot(at: Vector2i) -> Vector2:
	return Vector2(at.x * TILE, (at.y + 1) * TILE)


func _place(sprite: Sprite2D, at: Vector2i, look: String, frame: int) -> void:
	sprite.position = _spot(at)
	var size := frame_of(sprite.texture)
	sprite.region_rect = Rect2(frame * size.x, ROWS[look] * size.y, size.x, size.y)


func _draw() -> void:
	if map == "":
		return
	var size := LillomonMaps.size(map)
	for y in range(-BORDER, size.y + BORDER):
		for x in range(-BORDER, size.x + BORDER):
			_draw_ground(Vector2i(x, y))
		for x in range(-BORDER, size.x + BORDER):
			var at := Vector2i(x, y)
			var inside := x >= 0 and y >= 0 and x < size.x and y < size.y
			_draw_tips(at)
			if inside:
				_draw_face(at)
			LillomonTown.paint(self, map, at)
			if inside:
				_draw_flat(at)
				if LillomonMaps.tile(map, at) == "." and LillomonTiles.variant(at, WILD_FLOWER_ONE_IN) == 0:
					draw_texture_rect_region(_picture("res://assets/objects/flowers.png"), Rect2(Vector2(at * TILE), Vector2(TILE, TILE)),
						Rect2(LillomonTiles.variant(at + Vector2i.ONE, 2) * TILE, 0, TILE, TILE))
			elif LillomonTown.is_town(map):
				LillomonTown.stand(self, map, at)
			elif LillomonTiles.ground(map, at) == "grass":
				draw_wood(at)
	for b in LillomonTiles.buildings(map):
		if b.picture.get_file().get_basename() in LillomonTown.OPEN_GROUND:
			continue
		LillomonTown.shade(self, Rect2(Vector2(b.at.x, b.at.y + b.size.y) * TILE, Vector2(b.size.x * TILE, 0)))


## What grows on tile `at` past the edge of a map with scrub `around` it, "" for bare ground.
static func scrub(at: Vector2i) -> String:
	return ["", "retama", "", "", "bush", "", "retama_seca", "", "", "", "retama"][LillomonTiles.variant(at + Vector2i(5, 2), 11)]


## One tree of the woods past the edge, on tile `at`: each leans a little and takes a shade.
func draw_wood(at: Vector2i) -> void:
	if LillomonMaps.MAPS[map].get("around", "") == "scrub":
		var bush := scrub(at)
		if bush != "":
			var grown := _picture("res://assets/objects/%s.png" % bush)
			draw_texture(grown, Vector2(at.x * TILE + (TILE - grown.get_width()) / 2.0 + (LillomonTiles.variant(at, 7) - 3) * GRAIN, (at.y + 1) * TILE - grown.get_height()))
		return
	if LillomonMaps.MAPS[map].get("around", "") == "pines":
		if posmod(at.x, 2) == posmod(at.y, 2):
			var pine := _picture("res://assets/objects/%s.png" % LillomonMaps.look(map, "T", "tree"))
			draw_texture(pine, Vector2(at.x * TILE + (TILE - pine.get_width()) / 2.0 + (LillomonTiles.variant(at, 5) - 2) * GRAIN, (at.y + 1) * TILE - pine.get_height()))
		return
	var nudge := Vector2(LillomonTiles.variant(at, 5) - 2 + (at.y % 2) * 6 - 3, LillomonTiles.variant(at + Vector2i(3, 1), 5) - 2) * GRAIN
	var tree := _picture("res://assets/objects/tree.png")
	draw_texture(tree, Vector2(at.x * TILE + (TILE - tree.get_width()) / 2.0, (at.y + 1) * TILE - tree.get_height()) + nudge,
		WOOD_SHADES[LillomonTiles.variant(at + Vector2i(1, 2), WOOD_SHADES.size())])


func picture(path: String) -> Texture2D:
	return _picture(path)


## A map's own "paving" is a pattern this many tiles a side, laid on its squares in place of the brick.
const PAVING_TILES := 4


func _draw_ground(at: Vector2i) -> void:
	var spot := Vector2(at * TILE)
	draw_texture_rect_region(ground, Rect2(spot, Vector2(TILE, TILE)),
		Rect2([0, 0, 0, 1, 1, 2, 2, 3][LillomonTiles.variant(at, 8)] * TILE, 0, TILE, TILE), _straw("grass"))
	var terrain := LillomonTiles.ground(map, at)
	var under := LillomonTiles.under(map, at)
	if under != "" and under != terrain:
		_draw_terrain(at, under)
	if terrain != "grass" and not (terrain == "talud" and _faced()):
		_draw_terrain(at, terrain)


## True when the faces of the map's banks have a picture of their own.
func _faced() -> bool:
	return LillomonMaps.look(map, LillomonTiles.FACE, "") != ""


## Lays the map's own picture of a bank's face on tile `at`; it rises a little over the tile behind.
func _draw_face(at: Vector2i) -> void:
	if LillomonTiles.ground(map, at) != "talud" or not _faced():
		return
	var art := _picture("res://assets/objects/%s.png" % LillomonMaps.look(map, LillomonTiles.FACE, ""))
	var high := art.get_height() / 4
	draw_texture_rect_region(art, Rect2(at.x * TILE, (at.y + 1) * TILE - high, TILE, high),
		Rect2(Vector2(LillomonTiles.face_piece(map, at) * Vector2i(TILE, high)), Vector2(TILE, high)), GYPSUM.talud if LillomonMaps.pale(map) else Color.WHITE)


## The top row of a patch of tall grass lifts its blades over the foot of the tile behind it. They
## are ground: whoever stands on that tile is drawn over them.
func _draw_tips(at: Vector2i) -> void:
	var terrain := LillomonTiles.ground(map, at)
	if not TIPS.has(terrain) or not TIPS_OVER.has(LillomonTiles.ground(map, at + Vector2i.UP)):
		return
	var tips := _picture("res://assets/objects/%s.png" % TIPS[terrain])
	var high := tips.get_height()
	draw_texture_rect_region(tips, Rect2(at.x * TILE, at.y * TILE + TIPS_ROOTED - high, TILE, high),
		Rect2(LillomonTiles.variant(at, tips.get_width() / TILE) * TILE, 0, TILE, high), _straw(terrain))


func _straw(terrain: String) -> Color:
	var dry: Variant = LillomonMaps.MAPS[map].get("dry", false)
	if not dry or terrain not in STRAW_TERRAINS:
		return Color.WHITE
	if dry is String:
		return GOLD[terrain]
	return STRAW_RAISED if terrain == "risco" else STRAW


## Lays `terrain` on tile `at`, each quarter cut to meet the tiles beside it. A terrain that lies
## under others (a bank under its path) carries on beneath them.
func _draw_terrain(at: Vector2i, terrain: String) -> void:
	var spot := Vector2(at * TILE)
	var same := func(to: Vector2i) -> bool:
		return LillomonTiles.ground(map, to) == terrain or LillomonTiles.under(map, to) == terrain \
			or (terrain == "risco" and LillomonTiles.ground(map, to) == "talud" and _faced())
	var row := LillomonTiles.TERRAINS.find(terrain) * TILE
	var shade: Color = GYPSUM[terrain] if GYPSUM.has(terrain) and LillomonMaps.pale(map) else _straw(terrain)
	if terrain == "sand" and LillomonMaps.MAPS[map].get("gravel", false):
		shade = GRAVEL
	var paving: String = LillomonMaps.MAPS[map].get("paving", "")
	if terrain == "plaza" and paving != "":
		draw_texture_rect_region(_picture("res://assets/tiles/%s.png" % paving), Rect2(spot, Vector2(TILE, TILE)),
			Rect2(Vector2(posmod(at.x, PAVING_TILES), posmod(at.y, PAVING_TILES)) * TILE, Vector2(TILE, TILE)))
		return
	for q in 4:
		var corner := Vector2i(q % 2, q / 2)
		var side := corner * 2 - Vector2i.ONE
		var column := LillomonTiles.piece(same.call(at + Vector2i(0, side.y)), same.call(at + Vector2i(side.x, 0)), same.call(at + side))
		if column < 0:
			column = LillomonTiles.variant(at, 4)
		var half := Vector2(corner * LillomonTiles.HALF)
		draw_texture_rect_region(ground, Rect2(spot + half, Vector2(LillomonTiles.HALF, LillomonTiles.HALF)),
			Rect2(Vector2(column * TILE, row) + half, Vector2(LillomonTiles.HALF, LillomonTiles.HALF)), shade)


func _draw_flat(at: Vector2i) -> void:
	var tile := LillomonMaps.tile(map, at)
	var spot := Vector2(at * TILE)
	if tile == "f":
		draw_texture_rect_region(_picture("res://assets/objects/%s.png" % LillomonMaps.look(map, "f", "fence")), Rect2(spot, Vector2(TILE, TILE)),
			Rect2(LillomonTiles.fence(map, at) * TILE, 0, TILE, TILE))
	elif tile == "o":
		draw_texture_rect_region(_picture("res://assets/objects/flowers.png"), Rect2(spot, Vector2(TILE, TILE)),
			Rect2(LillomonTiles.variant(at, 2) * TILE, 0, TILE, TILE))
	elif tile == "r":
		var bushes := _picture("res://assets/objects/bushes.png")
		draw_texture_rect_region(bushes, Rect2(spot, Vector2(TILE, TILE)),
			Rect2(LillomonTiles.variant(at, bushes.get_width() / TILE) * TILE, 0, TILE, TILE))
	elif LillomonTiles.FLAT.has(tile):
		draw_texture(_picture("res://assets/objects/%s.png" % LillomonMaps.look(map, tile, LillomonTiles.FLAT[tile])), spot)


func _process(delta: float) -> void:
	# A mark hangs over the tile north of its person: it thins out while the hero stands there.
	for id: String in people:
		if people[id].has("mark"):
			people[id].mark.modulate.a = MARK_OVER_HERO if player_at == people[id].at + Vector2i.UP else 1.0
	if map == "" or player == null:
		return
	for piece in overhead:
		piece.modulate.a = OVER_HERO if Rect2(piece.position, piece.region_rect.size).has_point(player.position + Vector2(TILE, -TILE) / 2.0) else 1.0
	for piece in raised:
		piece.sprite.modulate.a = OVER_HERO if _hides_player(piece) else 1.0
	if moving:
		_advance(delta)
	elif not locked and held != Vector2i.ZERO:
		_try_step(held)
	if not locked and is_visible_in_tree():
		_walk_beats(delta)
	_float()
	_follow()


## The middle of the player's figure on the screen, in the viewport's pixels.
func player_on_screen() -> Vector2:
	if player == null:
		return get_viewport().get_visible_rect().size / 2.0
	return get_global_transform_with_canvas() * (player.position + Vector2(TILE / 2.0, -TILE / 2.0))


## How long the player's next step takes: inside a building a walking one, whatever the run switch
## says, so a doorway in a small room is easy to hit.
func step_seconds() -> float:
	if LillomonMaps.indoors(map) or on_water():
		return STEP_SECONDS
	return STEP_SECONDS * (RUN_PACE if running else 1.0) * (BIKE_PACE if riding else 1.0)


## True while the player is on water, or rowing onto it.
func on_water() -> bool:
	return LillomonMaps.tile(map, player_at) == LillomonMaps.WATER or (moving and LillomonMaps.tile(map, _stepping_to) == LillomonMaps.WATER)


## Keeps the boat under the player while there is water under both.
func _float() -> void:
	_boat.visible = on_water()
	_boat.position = player.position - Vector2(0, 1)


## Shows on the shelf what `picture` shows ("" for nothing), now.
func dress_shelf(picture: String) -> void:
	trophy = picture != ""
	trophy_picture = picture
	if map != "" and standing != null:
		_stand_trophy()


## Stands the map's `trophy` (an object picture and its tile) where the map has one and it is won.
func _stand_trophy() -> void:
	var old := standing.find_child("Trophy", false, false)
	if old != null:
		standing.remove_child(old)
		old.queue_free()
	var won: Dictionary = LillomonMaps.MAPS[map].get("trophy", {})
	if not trophy or won.is_empty():
		return
	var cup := Sprite2D.new()
	cup.name = "Trophy"
	cup.texture = _picture("res://assets/objects/%s.png" % (trophy_picture if trophy_picture != "" else won.picture))
	cup.centered = false
	cup.position = _spot(Vector2i(won.at[0], won.at[1])) + Vector2((TILE - cup.texture.get_width()) / 2.0, TROPHY_RAISED)
	cup.z_index = 1
	standing.add_child(cup)


## Shows `picture` standing on `at`, coming out of nothing: something seen once and gone.
func show_shape(picture: String, at: Vector2i) -> Sprite2D:
	var shape := Sprite2D.new()
	shape.texture = _picture("res://assets/objects/%s.png" % picture)
	shape.centered = false
	shape.offset = Vector2((TILE - shape.texture.get_width()) / 2.0, -shape.texture.get_height())
	shape.position = _spot(at)
	shape.modulate.a = 0.0
	standing.add_child(shape)
	create_tween().tween_property(shape, "modulate:a", SHAPE_SEEN, SHAPE_SECONDS)
	return shape


## Shakes the whole map for a moment, `strength` pixels.
func quake(strength := 3.0) -> void:
	var home := position
	var shaking := create_tween()
	for i in 14:
		shaking.tween_property(self, "position", home + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength, 0.04)
	shaking.tween_property(self, "position", home, 0.04)
	await shaking.finished


## Walks the creature `species`, `grown` times its size, from the right edge of the map to the
## left one along row `y`, in `seconds` once `wait` have gone by, and takes it away: something
## huge going by. Returns it, gone or not.
func cross(species: String, y: int, seconds: float, grown: int, wait := 0.0) -> Sprite2D:
	var shape := Sprite2D.new()
	shape.texture = _picture("res://assets/creatures/%s.png" % species)
	shape.centered = false
	shape.offset = Vector2(0, -shape.texture.get_height())
	shape.scale = Vector2.ONE * grown
	shape.position = _spot(Vector2i(LillomonMaps.size(map).x, y))
	standing.add_child(shape)
	var going := shape.create_tween()
	going.tween_interval(wait)
	going.tween_property(shape, "position:x", -float(shape.texture.get_width() * grown), seconds)
	going.tween_callback(shape.queue_free)
	return shape


## Stands the creature `species` with its feet at the bottom of tile `at`, `grown` times its
## size, looking left or, `turned`, right, coming out of nothing, drawn over the dark of a map
## without light and over `dim`; `as_object` names an object picture drawn in its place. Returns
## it; whoever shows it takes it away.
func show_creature(species: String, at: Vector2i, grown := 1, turned := false, as_object := "") -> Sprite2D:
	var shape := Sprite2D.new()
	shape.flip_h = turned
	shape.texture = _picture("res://assets/creatures/%s.png" % species if as_object == "" else "res://assets/objects/%s.png" % as_object)
	shape.centered = false
	shape.offset = Vector2(-shape.texture.get_width() / 2.0, -shape.texture.get_height())
	shape.scale = Vector2.ONE * grown
	shape.position = _spot(at) + Vector2(TILE / 2.0, TILE)
	return _over_the_dark(shape, SHAPE_SECONDS)


## Lays the object `picture`, `grown` times its size, with its left end at tile `at`, in the
## middle of that row, as show_creature stands a creature: the long body of one that lies along
## the ground.
func lay(picture: String, at: Vector2i, grown := 1) -> Sprite2D:
	var body := Sprite2D.new()
	body.texture = _picture("res://assets/objects/%s.png" % picture)
	body.centered = false
	body.scale = Vector2.ONE * grown
	body.position = _spot(at) + Vector2(0, (TILE - body.texture.get_height() * grown) / 2.0)
	return _over_the_dark(body, SHAPE_SECONDS)


## Darkens the whole map under what show_creature, lay and light_ember show. Returns the shade;
## whoever asked takes it away.
func dim() -> ColorRect:
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.09, 0.0)
	shade.position = Vector2(-BORDER, -BORDER) * TILE
	shade.size = Vector2(LillomonMaps.size(map) + Vector2i(BORDER, BORDER) * 2) * TILE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.z_index = OVER_THE_DARK - 1
	standing.add_child(shade)
	create_tween().tween_property(shade, "color:a", DIMMED, SHAPE_SECONDS)
	return shade


## Lights a small ember at `at`, in tiles and parts of a tile, seen even where a dark map is not
## lit. Returns it; whoever lights it puts it out.
func light_ember(at: Vector2) -> Sprite2D:
	var glow := Gradient.new()
	glow.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	glow.colors = PackedColorArray([Color(1.0, 0.92, 0.5), Color(1.0, 0.5, 0.12, 0.9), Color(1.0, 0.4, 0.1, 0.0)])
	var round := GradientTexture2D.new()
	round.gradient = glow
	round.width = 16
	round.height = 16
	round.fill = GradientTexture2D.FILL_RADIAL
	round.fill_from = Vector2(0.5, 0.5)
	round.fill_to = Vector2(1.0, 0.5)
	var ember := Sprite2D.new()
	ember.texture = round
	ember.position = at * TILE
	return _over_the_dark(ember, 0.2)


func _over_the_dark(thing: Sprite2D, seconds: float) -> Sprite2D:
	thing.z_index = OVER_THE_DARK
	thing.modulate.a = 0.0
	standing.add_child(thing)
	create_tween().tween_property(thing, "modulate:a", 1.0, seconds)
	return thing


## Lets a shape shown by show_shape go back to nothing.
func fade_shape(shape: Sprite2D) -> void:
	var fading := create_tween()
	fading.tween_property(shape, "modulate:a", 0.0, SHAPE_SECONDS)
	await fading.finished
	if is_instance_valid(shape):
		shape.queue_free()


## `going`: the step follows one just finished with the direction still held, so the walk goes on
## in stride instead of standing still on the tile between them.
func _try_step(direction: Vector2i, going := false) -> void:
	for name in DIRECTIONS:
		if DIRECTIONS[name] == direction:
			facing = name
	var target := player_at + direction
	if not going:
		_place(player, player_at, facing, 0)
	var strides := 1.0
	var blocked := not LillomonMaps.can_step(map, player_at, target, afloat, away()) or person_at(target) != ""
	if not blocked and LillomonMaps.landing(map, target) != target:
		# Down a ledge: one longer stride to the ground under it.
		target = LillomonMaps.landing(map, target)
		strides = 1.6
		blocked = person_at(target) != ""
	if blocked:
		if going:
			_place(player, player_at, facing, 0)
		if _bumped != target:
			_bumped = target
			LillomonSound.play("bump")
			bumped.emit(target)
		return
	_bumped = Vector2i(-99, -99)
	moving = true
	_stepping_to = target
	_blades.visible = false
	_step_from = player.position
	_step_seconds = step_seconds() * strides
	_step_done = 0.0


## Moves the step under way on by `delta` seconds. A step that ends mid-frame hands what is left of
## the frame to the next one, so a held direction moves at one even pace across the tiles.
func _advance(delta: float) -> void:
	_walk += delta
	var frame := int(_walk / (step_seconds() / 2.0)) % FRAMES
	var size := frame_of(player.texture)
	player.region_rect = Rect2(frame * size.x, ROWS[facing] * size.y, size.x, size.y)
	_step_done += delta
	if _step_done < _step_seconds:
		player.position = _step_from.lerp(_spot(_stepping_to), _step_done / _step_seconds)
		return
	var left := _step_done - _step_seconds
	var target := _stepping_to
	var walker := player
	moving = false
	player_at = target
	player.position = _spot(target)
	_in_grass(true)
	stepped.emit(player_at)
	if moving or player != walker or player_at != target:
		return
	if not locked and held != Vector2i.ZERO:
		_try_step(held, true)
	if moving:
		_step_done = minf(left, _step_seconds)
		player.position = _step_from.lerp(_spot(_stepping_to), _step_done / _step_seconds)
	else:
		_place(player, player_at, facing, 0)


## The player presses the action button: talks to whoever, or reads whatever, is in front.
func interact() -> void:
	if locked or moving or map == "":
		return
	var front: Vector2i = player_at + DIRECTIONS[facing]
	var who := person_at(front)
	if who != "":
		interacted.emit("person", who)
	elif LillomonMaps.sign_at(map, front) != "":
		interacted.emit("sign", LillomonMaps.sign_at(map, front))
	elif LillomonMaps.tile(map, front) == "b":
		interacted.emit("bench", "")
	elif LillomonMaps.tile(map, front) == "w":
		interacted.emit("water", "")


## Has the screen frame the player and tile `at` together, above where the words go, until
## watch(Vector2i(-1, -1)): a scene that would fall off a short screen.
func watch(at: Vector2i) -> void:
	watched = at
	_follow()


## The rows from the top of a map with a `lookout` over which the screen climbs to it: whole at the first, none past the last.
const LOOKOUT_ROWS := [3.0, 7.0]
## How much of the screen it may climb.
const LOOKOUT_SHARE := 0.3


## The tiles the screen climbs over the top of `map` for a player on `row`, on a screen `high` tiles tall: a railing with a
## view shows what lies beyond it.
static func lookout(map: String, row: float, high: float) -> float:
	var climbs: float = LillomonMaps.MAPS[map].get("lookout", 0)
	return minf(climbs, high * LOOKOUT_SHARE) * clampf(inverse_lerp(LOOKOUT_ROWS[1], LOOKOUT_ROWS[0], row), 0.0, 1.0)


## How many tiles to the left of the player at column `x` a tall screen looks on `map`: what its "view" gives, coming on
## over the two columns before it.
static func lean(of_map: String, x: float) -> float:
	var over: Array = LillomonMaps.MAPS[of_map].get("view", [])
	return 0.0 if over.is_empty() else float(over[1]) * clampf((over[0] + 2.0 - x) / 2.0, 0.0, 1.0)


## Keeps the player in the middle of the screen, the map's edge never past the screen's; a map
## that fits across or down the screen stays in its middle that way.
func _follow() -> void:
	var view := get_viewport().get_visible_rect().size
	var size := Vector2(LillomonMaps.size(map)) * TILE * zoom
	var centre := (player.position + Vector2(TILE / 2.0, -TILE / 2.0)) * zoom
	var want := view / 2.0 - centre
	if view.x < view.y:
		want.x += lean(map, player.position.x / TILE) * TILE * zoom
	if watched != Vector2i(-1, -1):
		var between := (centre + (_spot(watched) + Vector2(TILE / 2.0, -TILE * 1.5)) * zoom) / 2.0
		want = Vector2(view.x / 2.0, view.y * WATCHED_HEIGHT) - between
	var edge := BORDER * TILE * zoom
	for axis in 2:
		if size[axis] <= view[axis]:
			want[axis] = (view[axis] - size[axis]) / 2.0
		elif size[axis] + edge * 2.0 > view[axis]:
			want[axis] = clampf(want[axis], view[axis] - size[axis] - edge, edge)
	want.y += lookout(map, player.position.y / TILE - 1.0, view.y / (TILE * zoom)) * TILE * zoom
	position = (want * _stretch).round() / _stretch
