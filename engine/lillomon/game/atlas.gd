## Where every place sits on the map of the Corredor, which places a game has seen, and where its
## goal lies from where the player stands.
class_name LillomonAtlas
extends RefCounted

## The start of the flag a save keeps for each place it has been to.
const SEEN := "seen_"
## map -> {at [column, row] on its sheet of the Corredor, sheet (which one, the first when absent)}
## for a place under the sky, or {in (the place whose building it is)} for a room.
const PLACES := {
	"granja": {"at": [0, 3]}, "humedal": {"at": [1, 3]}, "elcerro": {"at": [2, 3]}, "puerto": {"at": [0, 2]}, "casco": {"at": [1, 2]},
	"valleaguado": {"at": [2, 2]}, "estacion": {"at": [2, 1]}, "canada": {"at": [3, 2]}, "realsitio": {"at": [4, 2]},
	"vega": {"at": [4, 3]}, "lagunas": {"at": [5, 3]}, "mejorada": {"at": [5, 4]}, "olivar": {"at": [6, 4]},
	"puente": {"at": [5, 2]}, "torrejon": {"at": [5, 1]}, "torrejon_este": {"at": [6, 1]}, "torrejon_oeste": {"at": [4, 1]}, "parque": {"at": [6, 2]},
	"berrocales": {"at": [2, 0]}, "cuesta": {"at": [3, 0]}, "paracuellos": {"at": [4, 0]}, "avalon": {"at": [5, 0]}, "trebol": {"at": [3, 1]}, "control": {"in": "paracuellos"},
	"palacio": {"at": [1, 0], "sheet": 1}, "garena": {"at": [0, 1], "sheet": 1}, "alcala": {"at": [1, 1], "sheet": 1}, "isla": {"at": [2, 2], "sheet": 1}, "complutum": {"at": [0, 2], "sheet": 1},
	"claustro": {"in": "alcala"}, "galerias": {"in": "complutum"},
	"cerros": {"at": [1, 1], "sheet": 2}, "villalbilla": {"at": [1, 2], "sheet": 2}, "carcavas": {"at": [2, 2], "sheet": 2}, "los_hueros": {"at": [0, 2], "sheet": 2},
	"lossantos": {"at": [2, 1], "sheet": 2}, "ermita": {"at": [2, 0], "sheet": 2}, "yeseria": {"in": "lossantos"},
	"meco": {"at": [0, 0], "sheet": 3}, "llanos": {"at": [1, 0], "sheet": 3}, "apeadero": {"at": [2, 0], "sheet": 3}, "galiana": {"at": [2, 1], "sheet": 3},
	"riosur": {"at": [1, 1], "sheet": 4}, "velilla": {"at": [2, 1], "sheet": 4}, "rivas": {"at": [1, 2], "sheet": 4}, "cantiles": {"at": [0, 2], "sheet": 4}, "rivas_centro": {"at": [0, 1], "sheet": 4}, "covibar": {"at": [0, 0], "sheet": 4}, "observatorio": {"in": "rivas"},
	"tiopio": {"at": [0, 0], "sheet": 5}, "albufera": {"at": [0, 1], "sheet": 5}, "palomeras": {"at": [0, 2], "sheet": 5}, "villa": {"at": [1, 1], "sheet": 5}, "valdecarros": {"at": [2, 2], "sheet": 5}, "vicalvaro": {"at": [2, 0], "sheet": 5}, "ambroz": {"at": [3, 0], "sheet": 5}, "almodovar": {"at": [2, 1], "sheet": 5}, "bar": {"in": "albufera"},
	"rusa": {"at": [0, 0], "sheet": 6}, "noria": {"at": [1, 0], "sheet": 6}, "feria": {"at": [1, 1], "sheet": 6}, "lago": {"at": [2, 1], "sheet": 6}, "bruja": {"in": "feria"},
	"sol": {"at": [0, 0], "sheet": 7}, "sala_1": {"in": "sol"}, "sala_2": {"in": "sol"}, "sala_3": {"in": "sol"}, "sala_4": {"in": "sol"}, "despacho": {"in": "sol"}, "reloj": {"in": "sol"},
	"villanueva": {"at": [0, 0], "sheet": 8}, "alovera": {"at": [1, 0], "sheet": 8}, "tractores": {"at": [0, 1], "sheet": 8}, "azuqueca": {"at": [1, 1], "sheet": 8}, "carrizal": {"at": [1, 2], "sheet": 8}, "puente_arabe": {"at": [2, 1], "sheet": 8}, "guadalajara": {"at": [3, 1], "sheet": 8}, "patio_leones": {"in": "guadalajara"}, "campina": {"at": [4, 1], "sheet": 8}, "hita": {"at": [4, 0], "sheet": 8}, "casa_museo": {"in": "hita"}, "bodego": {"in": "hita"}, "calle_mayor": {"at": [3, 2], "sheet": 8}, "sanroque": {"at": [4, 2], "sheet": 8},
	"tahona": {"in": "meco"}, "chalet": {"in": "meco"}, "pan_era": {"in": "meco"},
	"casa": {"in": "valleaguado"}, "subterranea": {"in": "realsitio"}, "subterranea_fondo": {"in": "subterranea"}, "guarida": {"in": "subterranea_fondo"}, "luisin": {"in": "casco"}, "catedral": {"in": "mejorada"}, "cripta": {"in": "catedral"}, "taller": {"in": "cripta"},
}
## The size of each sheet, in columns and rows: the Corredor does not fit on one.
const SHEETS: Array[Vector2i] = [Vector2i(7, 5), Vector2i(3, 3), Vector2i(3, 3), Vector2i(3, 2), Vector2i(3, 3), Vector2i(4, 3), Vector2i(3, 2), Vector2i(1, 1), Vector2i(5, 3)]
## goal (as LillomonSave.goal names it) -> [the map it is on, the tile to reach there ([] for the place itself)].
const GOALS := {
	"goal_tere": ["granja", [14, 4]], "goal_catch": ["humedal", []], "goal_rival": ["estacion", [13, 9]],
	"goal_sanfer": ["realsitio", []], "goal_stamp": ["realsitio", [7, 4]],
	"goal_mejorada": ["mejorada", []], "goal_stamp2": ["taller", [6, 2]], "goal_torrejon": ["torrejon", []], "goal_stamp3": ["parque", [5, 30]],
	"goal_paracuellos": ["paracuellos", []], "goal_cantil": ["control", [5, 2]], "goal_viveros": ["berrocales", []],
	"goal_alcala": ["alcala", []], "goal_claustro": ["claustro", [6, 2]], "goal_galerias": ["galerias", []],
	"goal_santos": ["lossantos", []], "goal_yeso": ["yeseria", [5, 2]], "goal_meco": ["meco", []], "goal_pachanga": ["alovera", []], "goal_chupete": ["meco", []], "goal_azuqueca": ["azuqueca", []], "goal_carrizal": ["carrizal", []], "goal_puente_arabe": ["puente_arabe", []], "goal_guadalajara": ["guadalajara", []], "goal_calle_mayor": ["calle_mayor", []], "goal_sanroque": ["sanroque", []], "goal_patio_leones": ["patio_leones", []], "goal_campina": ["campina", []], "goal_hita": ["hita", []], "goal_hogaza": ["tahona", [5, 2]], "goal_rivas": ["rivas", []], "goal_carrizo": ["observatorio", [5, 2]], "goal_vallecas": ["villa", []], "goal_barrio": ["bar", [1, 2]], "goal_feria": ["lago", []], "goal_noria": ["noria", [11, 5]], "goal_sol": ["sol", []], "goal_etapa": ["sol", [14, 4]], "goal_casa_luisin": ["luisin", []], "goal_villanueva": ["villanueva", []], "goal_alovera": ["alovera", []],
}


## The place under the sky that `map` belongs to: itself, or the one its building stands in.
static func outdoors(map: String) -> String:
	var place: Dictionary = PLACES.get(map, {})
	return outdoors(place["in"]) if place.has("in") else map


## The sheet `map` is drawn on.
static func sheet_of(map: String) -> int:
	return int(PLACES[outdoors(map)].get("sheet", 0))


## Where `map` is drawn on its sheet.
static func spot(map: String) -> Vector2i:
	var at: Array = PLACES[outdoors(map)].at
	return Vector2i(at[0], at[1])


## The maps walked through from `from` to `to`, both among them; empty when no way joins them.
## With `stamps` given, only through the exits those stamps and `flags` open; without `late`, by none
## of the shortcuts that open when both their ends have been walked to (see LillomonMaps.MAPS).
static func way(from: String, to: String, stamps: Variant = null, flags: Dictionary = {}, late := true) -> Array:
	var came := {from: ""}
	var queue: Array = [from]
	while not queue.is_empty():
		var here: String = queue.pop_front()
		if here == to:
			var path: Array = []
			while here != "":
				path.push_front(here)
				here = came[here]
			return path
		for exit: Dictionary in LillomonMaps.MAPS[here].exits:
			if exit.get("late", false) and not late:
				continue
			if not came.has(exit.to) and (stamps == null or LillomonMaps.exit_open(exit, stamps, flags)):
				came[exit.to] = here
				queue.append(exit.to)
	return []


## The places `save` has been to: those it kept a flag of and where it stands; and, for a game that
## never kept its home (one from before places were kept), every place on the way from the farm to
## where it stands, where it rests and, with a stamp, the rival's station and the first leader's town.
static func known(save: LillomonSave) -> Dictionary:
	var seen := {}
	for map: String in LillomonMaps.MAPS:
		if save.flags.get(SEEN + map, false):
			seen[map] = true
	var reached: Array = []
	if save.started() and not save.flags.get(SEEN + LillomonMaps.OPENING_MAP, false):
		reached = [save.map, save.rest_map]
		if not save.stamps.is_empty():
			reached.append_array(["estacion", "realsitio"])
	if LillomonMaps.MAPS.has(save.map):
		seen[save.map] = true
	for map: String in reached:
		if LillomonMaps.MAPS.has(map):
			for passed: String in way(LillomonMaps.START_MAP, map, save.stamps, save.flags, false):
				seen[passed] = true
	if save.started():
		seen[LillomonMaps.START_MAP] = true
	return seen


## The goal inside the rooms of the Last Stage: whoever still waits in `map`, or the last room.
static func _next_of_the_stage(save: LillomonSave, map: String) -> Array:
	for npc: Dictionary in LillomonMaps.MAPS[map].npcs:
		if npc.has("team") and not save.flags.get("beat_" + npc.id, false):
			return [map, npc.at]
	for exit: Dictionary in LillomonMaps.MAPS[map].exits:
		if exit.has("after"):
			return [exit.to, []]
	return []


## Where the goal of `save` lies for somebody on `map`: {map (the goal's place, "" for none),
## at (its tile on `map`, or (-1, -1)), exits (the tiles of `map` that lead toward it)}.
static func heading(save: LillomonSave, map: String) -> Dictionary:
	var out := {"map": "", "at": -Vector2i.ONE, "exits": []}
	var aim: String = save.goal()[0]
	var goal: Array = GOALS.get(aim, [])
	if aim == "goal_etapa" and map != goal[0] and outdoors(map) == goal[0]:
		goal = _next_of_the_stage(save, map)
	if goal.is_empty() or not LillomonMaps.MAPS.has(map):
		return out
	out.map = goal[0]
	if goal[0] == map:
		if not goal[1].is_empty():
			out.at = Vector2i(goal[1][0], goal[1][1])
		return out
	var path := way(map, goal[0], save.stamps, save.flags)
	if path.size() < 2:
		return out
	for exit: Dictionary in LillomonMaps.MAPS[map].exits:
		if exit.to == path[1]:
			out.exits.append(Vector2i(exit.at[0], exit.at[1]))
	return out
