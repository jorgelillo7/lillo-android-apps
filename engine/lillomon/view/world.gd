## The map on screen: its tiles, the people on it and the player walking a tile at a time.
class_name LillomonWorld
extends Node2D

signal stepped(at: Vector2i)
signal interacted(kind: String, id: String)

const TILE := LillomonTiles.SIZE
const FRAME := Vector2(16, 32)
const FRAMES := 4
const ROWS := {"down": 0, "right": 1, "up": 2, "left": 3}
const DIRECTIONS := {"down": Vector2i.DOWN, "left": Vector2i.LEFT, "right": Vector2i.RIGHT, "up": Vector2i.UP}
const STEP_SECONDS := 0.16
const ZOOM := 4.0
## Tiles of woods drawn round every map.
const BORDER := 14

var ground: Texture2D = preload("res://assets/tiles/ground.png")
var pictures := {}
## Everything standing on the map, drawn from the back of the map to the front.
var standing: Node2D
var map := ""
var hero := "chica"
var player: Sprite2D
var player_at := Vector2i.ZERO
var facing := "down"
## The direction asked for by the pad or the keys; ZERO stands still.
var held := Vector2i.ZERO
## True while a dialogue or a screen has the game: the player does not move.
var locked := false
var moving := false
## id -> {sprite, at}: the map's people and any added by the story.
var people := {}
var _walk := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scale = Vector2(ZOOM, ZOOM)


## Shows `map_id` with the player standing on `at`.
func show_map(map_id: String, at: Vector2i, look := "down") -> void:
	map = map_id
	for child in get_children():
		child.queue_free()
	people.clear()
	standing = Node2D.new()
	standing.y_sort_enabled = true
	add_child(standing)
	_stand_things()
	for n in LillomonMaps.MAPS[map].npcs:
		add_person(n.id, n.actor, Vector2i(n.at[0], n.at[1]), n.facing)
	player = _sprite(hero)
	standing.add_child(player)
	player_at = at
	facing = look
	moving = false
	_place(player, at, facing, 0)
	queue_redraw()
	_follow()


func _stand_things() -> void:
	var size := LillomonMaps.size(map)
	for y in size.y:
		for x in size.x:
			var tile := LillomonMaps.tile(map, Vector2i(x, y))
			if LillomonTiles.TALL.has(tile):
				_stand(_picture("res://assets/objects/%s.png" % LillomonTiles.TALL[tile]), Vector2(x + 0.5, y + 1) * TILE, true)
	for b in LillomonTiles.buildings(map):
		_stand(_picture(b.picture), Vector2(b.at.x, b.at.y + b.size.y) * TILE, false)


## Puts a picture on the map with its foot at `foot` (pixels), centred on it or starting at it.
func _stand(picture: Texture2D, foot: Vector2, centred: bool) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = picture
	sprite.centered = false
	sprite.position = foot
	sprite.offset = Vector2(-picture.get_width() / 2.0 if centred else 0.0, -picture.get_height())
	standing.add_child(sprite)


func _picture(path: String) -> Texture2D:
	if not pictures.has(path):
		pictures[path] = load(path)
	return pictures[path]


func add_person(id: String, actor: String, at: Vector2i, look: String) -> void:
	var sprite := _sprite(actor)
	standing.add_child(sprite)
	_place(sprite, at, look, 0)
	people[id] = {"sprite": sprite, "at": at}


func remove_person(id: String) -> void:
	if people.has(id):
		people[id].sprite.queue_free()
		people.erase(id)


func person_at(at: Vector2i) -> String:
	for id in people:
		if people[id].at == at:
			return id
	return ""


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
	sprite.offset = Vector2(0, -FRAME.y + 2)
	sprite.region_enabled = true
	return sprite


func _spot(at: Vector2i) -> Vector2:
	return Vector2(at.x * TILE, (at.y + 1) * TILE)


func _place(sprite: Sprite2D, at: Vector2i, look: String, frame: int) -> void:
	sprite.position = _spot(at)
	sprite.region_rect = Rect2(frame * FRAME.x, ROWS[look] * FRAME.y, FRAME.x, FRAME.y)


func _draw() -> void:
	if map == "":
		return
	var size := LillomonMaps.size(map)
	var tree := _picture("res://assets/objects/tree.png")
	for y in range(-BORDER, size.y + BORDER):
		for x in range(-BORDER, size.x + BORDER):
			_draw_ground(Vector2i(x, y))
		for x in range(-BORDER, size.x + BORDER):
			var at := Vector2i(x, y)
			var inside := x >= 0 and y >= 0 and x < size.x and y < size.y
			if inside:
				_draw_flat(at)
			elif LillomonTiles.ground(map, at) == "grass":
				draw_texture(tree, Vector2(x * TILE - 8 + (y % 2) * 6 - 3, y * TILE - 16))


func _draw_ground(at: Vector2i) -> void:
	var spot := Vector2(at * TILE)
	draw_texture_rect_region(ground, Rect2(spot, Vector2(TILE, TILE)),
		Rect2([0, 0, 0, 1, 1, 2, 2, 3][LillomonTiles.variant(at, 8)] * TILE, 0, TILE, TILE))
	var terrain := LillomonTiles.ground(map, at)
	if terrain == "grass":
		return
	var row := LillomonTiles.TERRAINS.find(terrain) * TILE
	for q in 4:
		var corner := Vector2i(q % 2, q / 2)
		var side := corner * 2 - Vector2i.ONE
		var column := LillomonTiles.piece(
			LillomonTiles.ground(map, at + Vector2i(0, side.y)) == terrain,
			LillomonTiles.ground(map, at + Vector2i(side.x, 0)) == terrain,
			LillomonTiles.ground(map, at + side) == terrain)
		if column < 0:
			column = LillomonTiles.variant(at, 4)
		var half := Vector2(corner * LillomonTiles.HALF)
		draw_texture_rect_region(ground, Rect2(spot + half, Vector2(LillomonTiles.HALF, LillomonTiles.HALF)),
			Rect2(Vector2(column * TILE, row) + half, Vector2(LillomonTiles.HALF, LillomonTiles.HALF)))


func _draw_flat(at: Vector2i) -> void:
	var tile := LillomonMaps.tile(map, at)
	var spot := Vector2(at * TILE)
	if tile == "f":
		draw_texture_rect_region(_picture("res://assets/objects/fence.png"), Rect2(spot, Vector2(TILE, TILE)),
			Rect2(LillomonTiles.fence(map, at) * TILE, 0, TILE, TILE))
	elif tile == "o":
		draw_texture_rect_region(_picture("res://assets/objects/flowers.png"), Rect2(spot, Vector2(TILE, TILE)),
			Rect2(LillomonTiles.variant(at, 2) * TILE, 0, TILE, TILE))
	elif LillomonTiles.FLAT.has(tile) and not LillomonTiles.on_wall(map, at):
		draw_texture(_picture("res://assets/objects/%s.png" % LillomonTiles.FLAT[tile]), spot)


func _process(delta: float) -> void:
	if map == "" or player == null:
		return
	if moving:
		_walk += delta
		var frame := int(_walk / (STEP_SECONDS / 2.0)) % FRAMES
		player.region_rect = Rect2(frame * FRAME.x, ROWS[facing] * FRAME.y, FRAME.x, FRAME.y)
	elif not locked and held != Vector2i.ZERO:
		_try_step(held)
	_follow()


func _try_step(direction: Vector2i) -> void:
	for name in DIRECTIONS:
		if DIRECTIONS[name] == direction:
			facing = name
	var target := player_at + direction
	_place(player, player_at, facing, 0)
	if not LillomonMaps.walkable(map, target) or person_at(target) != "":
		return
	moving = true
	var tween := create_tween()
	tween.tween_property(player, "position", _spot(target), STEP_SECONDS)
	tween.finished.connect(func() -> void:
		moving = false
		player_at = target
		_place(player, player_at, facing, 0)
		stepped.emit(player_at))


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


## Keeps the player in the middle of the screen, the map's edge never past the screen's.
func _follow() -> void:
	var view := get_viewport().get_visible_rect().size
	var size := Vector2(LillomonMaps.size(map)) * TILE * ZOOM
	var centre := (player.position + Vector2(TILE / 2.0, -TILE / 2.0)) * ZOOM
	var want := view / 2.0 - centre
	var edge := BORDER * TILE * ZOOM
	for axis in 2:
		if size[axis] + edge * 2.0 > view[axis]:
			want[axis] = clampf(want[axis], view[axis] - size[axis] - edge, edge)
	position = want.round()
