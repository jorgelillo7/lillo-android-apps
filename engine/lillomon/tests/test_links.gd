extends GutTest
## Every way between places, at every stage of the story: where it lands, what it opens and when,
## and that whoever walks in can walk back. Steps are LillomonMaps.can_step and landing, people are
## those LillomonMaps.present leaves standing, and a way out is open as Game._stepped opens it.

const DIRS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const NONE := Vector2i(-99, -99)
const STAMPS := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
## The places each stage of the story opens, in order: [name, stamps held, flags added, places].
## A new place is added to the stage that opens it; the test fails until it is.
const STAGES := [
	["a first lillomon", 0, {"rival": true}, ["granja", "casa", "humedal", "puerto", "casco", "luisin", "valleaguado", "elcerro", "estacion"]],
	["the rematch won", 0, {"rematch": true}, ["canada", "realsitio", "trebol"]],
	["the first stamp", 1, {}, ["subterranea", "subterranea_fondo", "guarida", "vega", "lagunas", "mejorada", "olivar", "catedral", "cripta", "taller"]],
	["the second stamp", 2, {}, ["puente", "torrejon", "torrejon_este", "torrejon_oeste", "parque"]],
	["the third stamp", 3, {}, ["avalon", "paracuellos", "control"]],
	["the fourth stamp and the bike", 4, {}, ["cuesta", "berrocales", "garena", "alcala", "palacio", "claustro", "complutum", "isla"]],
	["the fifth stamp and the lantern", 5, {}, ["galerias", "cerros", "villalbilla", "los_hueros", "carcavas", "lossantos", "yeseria", "ermita"]],
	["the sixth stamp and the trains", 6, {}, ["galiana", "apeadero", "llanos", "meco", "tahona", "pan_era", "chalet"]],
	["the seventh stamp and the boat", 7, {}, ["riosur", "velilla", "rivas", "observatorio", "cantiles", "rivas_centro", "covibar"]],
	["the eighth stamp and the shears", 8, {}, ["valdecarros", "villa", "albufera", "bar", "palomeras", "tiopio"]],
	["the ninth stamp", 9, {}, ["ambroz", "vicalvaro", "almodovar", "lago", "feria", "bruja", "rusa", "noria"]],
	["the watchman beaten", 9, {"beat_sereno": true}, ["sol", "sala_1"]],
	["the first of the Stage beaten", 9, {"beat_izan_etapa": true}, ["sala_2"]],
	["the second", 9, {"beat_fermin": true}, ["sala_3"]],
	["the third", 9, {"beat_marga": true}, ["sala_4"]],
	["the fourth", 9, {"beat_elvira": true}, ["despacho"]],
	["the fifth", 9, {"beat_presidente": true}, ["reloj"]],
	["the Way ended", 9, {"beat_luisin_etapa": true, "league_champion": true}, ["tractores", "villanueva", "alovera", "azuqueca", "carrizal", "puente_arabe", "guadalajara", "patio_leones", "calle_mayor", "sanroque"]],
	["the tale heard in the courtyard", 9, {"seen_patio_leones": true}, ["campina", "hita", "casa_museo", "bodego"]],
	["the lists of Hita open", 9, {"read_libro_hita": true, "jousts_open": true}, []],
	["everything after it", 9, {"beat_luisin": true, "beat_antiguos": true, "beat_partidazo": true, "has_trofeo": true, "has_raqueta": true, "has_antifaz": true, "deal_held": true, "deal_freed": true}, []],
]
## Tiles of grass drawn where nobody ever walks: [map, how many].
const NEVER_WALKED := {"elcerro": 12}

var _index := {}
var _names: Array = []


func before_all() -> void:
	_names = LillomonMaps.MAPS.keys()
	for i in _names.size():
		_index[_names[i]] = i


func _id(map: String, t: Vector2i) -> int:
	return int(_index[map]) * 10000 + t.y * 100 + t.x


func _map(id: int) -> String:
	return _names[id / 10000]


func _tile(id: int) -> Vector2i:
	return Vector2i(id % 100, (id / 100) % 100)


## The game of stage `upto` of STAGES: {stamps, flags}. With `open`, every obstacle that a creature or a key held opens is open.
func _game(upto: int, open: bool) -> Dictionary:
	var held: Array = STAMPS.slice(0, STAGES[upto][1])
	var flags := {}
	for i in upto + 1:
		flags.merge(STAGES[i][2])
	for map: String in LillomonMaps.MAPS:
		for n: Dictionary in LillomonMaps.MAPS[map].npcs:
			if n.has("stamp") and held.has(n.stamp):
				flags["beat_" + str(n.id)] = true
				if n.has("key"):
					flags["has_" + str(n.key)] = true
		for f: Dictionary in LillomonMaps.finds(map):
			flags[LillomonMaps.FOUND + str(f.id)] = true
	if open:
		for map: String in LillomonMaps.MAPS:
			for o: Dictionary in LillomonMaps.obstacles(map):
				if not o.has("item") or flags.get("has_" + str(o.item), false):
					flags[LillomonMaps.OPENED + str(o.id)] = true
	return {"stamps": held, "flags": flags}


## Where a walker on `a` pressing `d` ends, as LillomonWorld._try_step has it; NONE when blocked.
func _step(map: String, a: Vector2i, d: Vector2i, game: Dictionary, away: Array, shut: Dictionary) -> Vector2i:
	var t := a + d
	if shut.has(t) or not LillomonMaps.can_step(map, a, t, game.flags.get("has_barca", false), away):
		return NONE
	var l := LillomonMaps.landing(map, t)
	return NONE if shut.has(l) else l


## True when Game._stepped lets a game through `exit` of `map`.
func _opens(exit: Dictionary, game: Dictionary) -> bool:
	if exit.to == load("res://main.gd").RIVAL_GUARDS and not game.flags.get("rematch", false):
		return false
	return LillomonMaps.exit_open(exit, game.stamps, game.flags)


## Everything walked to from home in `game`, trains included: {seen {id: true}, back {id: [ids that step there]}, shut [[map, exit tile]] met}.
func _flood(game: Dictionary) -> Dictionary:
	var away := {}
	var shut := {}
	for map: String in LillomonMaps.MAPS:
		away[map] = LillomonMaps._absent(map, game.flags)
		shut[map] = {}
		for o: Dictionary in LillomonMaps.obstacles(map):
			if not game.flags.get(LillomonMaps.OPENED + str(o.id), false):
				shut[map][Vector2i(o.at[0], o.at[1])] = true
	var start := _id(LillomonMaps.HOME[0], LillomonMaps.HOME[1])
	var seen := {start: true}
	var back := {}
	var closed: Array = []
	var queue: Array = [start]
	var maps := {}
	var i := 0
	while i < queue.size():
		var n: int = queue[i]
		i += 1
		var map := _map(n)
		var a := _tile(n)
		maps[map] = true
		var next: Array = []
		for d: Vector2i in DIRS:
			var l := _step(map, a, d, game, away[map], shut[map])
			if l == NONE:
				continue
			var exit := LillomonMaps.exit_at(map, l)
			if exit.is_empty():
				next.append(_id(map, l))
			elif _opens(exit, game):
				next.append(_id(exit.to, Vector2i(exit.land[0], exit.land[1])))
			else:
				closed.append([map, l])
		for m: int in next:
			if not back.has(m):
				back[m] = []
			back[m].append(n)
			if not seen.has(m):
				seen[m] = true
				queue.append(m)
		# the trains, from beside a panel to every halt walked to
		if i == queue.size() and LillomonMaps.trains_run(game.stamps):
			for from: String in LillomonMaps.STATIONS:
				if not maps.has(from):
					continue
				for sign: Dictionary in LillomonMaps.MAPS[from].signs:
					if sign.text != LillomonMaps.STATIONS[from].sign:
						continue
					for d: Vector2i in DIRS:
						var beside := _id(from, Vector2i(sign.at[0], sign.at[1]) + d)
						if not seen.has(beside):
							continue
						for to: String in LillomonMaps.STATIONS:
							var stop := _id(to, Vector2i(LillomonMaps.STATIONS[to].at[0], LillomonMaps.STATIONS[to].at[1]))
							if to == from or not maps.has(to):
								continue
							if not back.has(stop):
								back[stop] = []
							if not back[stop].has(beside):
								back[stop].append(beside)
	return {"seen": seen, "back": back, "shut": closed, "maps": maps}


func _maps_of(seen: Dictionary) -> Dictionary:
	var maps := {}
	for n: int in seen:
		maps[_map(n)] = int(maps.get(_map(n), 0)) + 1
	return maps


func test_every_place_is_named_in_the_stage_that_opens_it() -> void:
	var named := {}
	for stage: Array in STAGES:
		for map: String in stage[3]:
			assert_false(named.has(map), "%s is named twice" % map)
			named[map] = true
	for map: String in LillomonMaps.MAPS:
		assert_true(named.has(map), "%s is in no stage of STAGES: say what opens it" % map)


func test_each_stage_reaches_what_it_opens_and_nothing_of_a_later_one() -> void:
	var allowed := {}
	for upto in STAGES.size():
		for map: String in STAGES[upto][3]:
			allowed[map] = true
		for open: bool in [false, true]:
			var reached := _maps_of(_flood(_game(upto, open)).seen)
			for map: String in reached:
				assert_true(allowed.has(map), "%s is walked to at '%s', before its stage (obstacles open: %s)" % [map, STAGES[upto][0], open])
			if open:
				for map: String in allowed:
					if LillomonMaps.MAPS.has(map):
						assert_true(reached.has(map), "%s is not walked to at '%s'" % [map, STAGES[upto][0]])


func test_whoever_walks_somewhere_can_walk_home_at_every_stage() -> void:
	for upto in STAGES.size():
		for open: bool in [false, true]:
			var flood := _flood(_game(upto, open))
			var home := {_id(LillomonMaps.HOME[0], LillomonMaps.HOME[1]): true}
			var queue: Array = home.keys()
			var i := 0
			while i < queue.size():
				for m: int in flood.back.get(queue[i], []):
					if not home.has(m):
						home[m] = true
						queue.append(m)
				i += 1
			var lost: Array = flood.seen.keys().filter(func(n: int) -> bool: return not home.has(n))
			assert_eq(lost.size(), 0, "at '%s' (obstacles open: %s) no way home from %s" % [STAGES[upto][0], open, lost.slice(0, 5).map(func(n: int) -> String: return "%s %s" % [_map(n), _tile(n)])])


func test_at_the_end_every_tile_that_can_be_stood_on_is_walked_to() -> void:
	var game := _game(STAGES.size() - 1, true)
	var seen: Dictionary = _flood(game).seen
	for map: String in LillomonMaps.MAPS:
		var never: Array = []
		var size := LillomonMaps.size(map)
		for y in size.y:
			for x in size.x:
				var t := Vector2i(x, y)
				if LillomonMaps.stands(map, t, game.flags) and LillomonMaps.exit_at(map, t).is_empty() and not seen.has(_id(map, t)):
					never.append(t)
		assert_eq(never.size(), int(NEVER_WALKED.get(map, 0)), "%s: nobody ever walks to %s" % [map, never.slice(0, 6)])


func test_a_way_out_lands_on_free_ground_beside_the_way_back() -> void:
	var everybody := {}
	for map: String in LillomonMaps.MAPS:
		for exit: Dictionary in LillomonMaps.MAPS[map].exits:
			var at := Vector2i(exit.at[0], exit.at[1])
			var land := Vector2i(exit.land[0], exit.land[1])
			var id := "%s %s -> %s %s" % [map, at, exit.to, land]
			assert_true(LillomonMaps.MAPS.has(exit.to), id)
			if not LillomonMaps.MAPS.has(exit.to):
				continue
			assert_true(LillomonMaps.walkable(exit.to, land), id + " lands where nobody stands")
			assert_true(LillomonMaps.exit_at(exit.to, land).is_empty(), id + " lands on another way out")
			for n: Dictionary in LillomonMaps.MAPS[exit.to].npcs:
				assert_ne(Vector2i(n.at[0], n.at[1]), land, id + " lands on " + str(n.id))
			for thing: Dictionary in LillomonMaps.obstacles(exit.to) + LillomonMaps.finds(exit.to):
				assert_ne(Vector2i(thing.at[0], thing.at[1]), land, id + " lands on " + str(thing.id))
			var near := 99
			for other: Dictionary in LillomonMaps.MAPS[exit.to].exits:
				if other.to == map:
					near = mini(near, absi(other.at[0] - land.x) + absi(other.at[1] - land.y))
			assert_lt(near, 99, id + ": no way back")
			if not exit.has("after") and not LillomonMaps.MAPS[exit.to].npcs.any(func(n: Dictionary) -> bool: return n.has("stage")):
				assert_lt(near, 3, id + ": the way back is %d tiles from where it lands" % near)
	assert_true(everybody.is_empty())


func test_the_press_that_crosses_a_way_does_not_cross_back() -> void:
	for map: String in LillomonMaps.MAPS:
		for exit: Dictionary in LillomonMaps.MAPS[map].exits:
			var at := Vector2i(exit.at[0], exit.at[1])
			var land := Vector2i(exit.land[0], exit.land[1])
			for d: Vector2i in DIRS:
				if not LillomonMaps.exit_at(map, at - d).is_empty() or not LillomonMaps.walkable(map, at - d, LillomonMaps.MAPS[map].npcs.map(func(n: Dictionary) -> String: return n.id)) or not LillomonMaps.can_step(map, at - d, at):
					continue
				var next := LillomonMaps.exit_at(exit.to, land + d)
				assert_true(next.is_empty() or not LillomonMaps.can_step(exit.to, land, land + d), "%s %s, entered by %s: the same press held goes on to %s" % [map, at, d, next.get("to", "")])


func test_a_shut_way_sends_the_player_back_onto_the_map() -> void:
	var guards: String = load("res://main.gd").RIVAL_GUARDS
	for map: String in LillomonMaps.MAPS:
		var everybody: Array = LillomonMaps.MAPS[map].npcs.map(func(n: Dictionary) -> String: return n.id)
		for exit: Dictionary in LillomonMaps.MAPS[map].exits:
			if exit.to != guards and not exit.has("stamp") and not exit.has("after") and not exit.has("flag"):
				continue
			var at := Vector2i(exit.at[0], exit.at[1])
			var size := LillomonMaps.size(map)
			var entered := 0
			for d: Vector2i in DIRS:
				var back := at - d
				if back.x < 0 or back.y < 0 or back.x >= size.x or back.y >= size.y or not LillomonMaps.can_step(map, back, at):
					continue
				if not LillomonMaps.exit_at(map, back).is_empty() or not LillomonMaps.walkable(map, back, everybody):
					continue
				entered += 1
			assert_gt(entered, 0, "%s %s: a way that can be shut is stepped on from the map, and the step back is onto it" % [map, exit.at])
	var bounce: String = FileAccess.get_file_as_string("res://story/encounters.gd")
	assert_false(bounce.contains("at + Vector2i.LEFT"), "nobody is put back to a fixed side of a way")


func test_a_train_leaves_the_player_on_free_ground_before_the_panel() -> void:
	for map: String in LillomonMaps.STATIONS:
		var halt: Dictionary = LillomonMaps.STATIONS[map]
		var at := Vector2i(halt.at[0], halt.at[1])
		assert_true(LillomonMaps.walkable(map, at), map)
		assert_true(LillomonMaps.exit_at(map, at).is_empty(), map)
		assert_eq(LillomonMaps.sign_at(map, at + LillomonWorld.DIRECTIONS[halt.look]), halt.sign, "%s: the player arrives looking at the panel" % map)


func test_beside_whoever_heals_there_is_ground_at_every_stage() -> void:
	for upto in STAGES.size():
		var game := _game(upto, false)
		for map: String in LillomonMaps.MAPS:
			for n: Dictionary in LillomonMaps.MAPS[map].npcs:
				if n.get("vet", false):
					assert_true(DIRS.any(func(d: Vector2i) -> bool: return LillomonMaps.stands(map, Vector2i(n.at[0], n.at[1]) + d, game.flags)), "%s at '%s'" % [n.id, STAGES[upto][0]])
	var road: GDScript = load("res://main.gd")
	assert_true(LillomonMaps.walkable(road.STAGE_REST[0], road.STAGE_REST[1]), "where a loss on the Last Stage wakes")
	assert_true(LillomonMaps.walkable(road.STAGE_REST[0], road.ENDING_AT), "where the ending stands the player")
	assert_true(LillomonMaps.walkable(road.BIG_MATCH_COURT[0], road.BIG_MATCH_COURT[1]), "where the big match is played")
	assert_true(LillomonMaps.walkable(LillomonMaps.HOME[0], LillomonMaps.HOME[1]), "the doorstep")


func test_the_mark_points_only_at_ways_that_are_open_and_walked_to() -> void:
	for upto in range(1, STAGES.size()):
		var game := _game(upto, true)
		var save := LillomonSave.new()
		save.party = [LillomonMonster.new("cangrillo", 20)]
		save.stamps = game.stamps
		save.flags = game.flags.duplicate()
		var flood := _flood(game)
		for map: String in flood.maps:
			save.flags[LillomonAtlas.SEEN + map] = true
		# A way that asks for a place to have been walked into is open to the game that has.
		game.flags = save.flags
		for map: String in flood.maps:
			var heading: Dictionary = LillomonAtlas.heading(save, map)
			for at: Vector2i in heading.exits:
				assert_true(_opens(LillomonMaps.exit_at(map, at), game), "at '%s' the mark of %s points at %s, which is shut" % [STAGES[upto][0], map, at])
			if not heading.exits.is_empty():
				var walked := false
				for at: Vector2i in heading.exits:
					for d: Vector2i in DIRS:
						walked = walked or flood.seen.has(_id(map, at + d))
				assert_true(walked, "at '%s' nobody walks to what the mark of %s shows" % [STAGES[upto][0], map])


func test_what_is_in_the_way_on_the_road_east_yields_to_creatures_caught_before_it() -> void:
	var east: Array = STAGES.filter(func(stage: Array) -> bool: return stage[3].has("alovera"))[0][3]
	var before: Array = []
	for stage: Array in STAGES:
		if stage[3] == east:
			break
		before.append_array(stage[3])
	var met := 0
	for map: String in east:
		for o: Dictionary in LillomonMaps.obstacles(map):
			if not ["duna_alovera", "varada_azuqueca", "porton_guadalajara"].has(o.id):
				continue
			met += 1
			var able := {}
			for from: String in before:
				var place: Dictionary = LillomonMaps.MAPS[from]
				for species: String in LillomonBestiary.each_once(place.wild + place.night + ([place.rare] if place.rare != "" else [])):
					for level: int in [int(place.levels[0]), int(place.levels[1])]:
						if not LillomonField.openers([LillomonMonster.new(species, level)], o).is_empty():
							able[species] = true
			assert_gte(able.size(), 2, "%s opens for more than one creature caught before the road east, as caught: %s" % [o.id, able.keys()])
	assert_eq(met, 3, "the hut's sand, the ship's bank and the stuck door")

