extends SceneTree
## Plays the demo's route under the real rules, without the map: the first fight, wild fights and
## captures, the rival's rematch, the trainers, the apprentices and the leader. Three bots play it:
## "naive" always uses its hardest hit; "thinker" changes creature on a bad matchup, spends only the
## strength a knock-out needs, works on the figures while fresh and eats when hurt; "rester" is a
## thinker that rests before every hit, to check that resting is never the whole answer. "builder", in
## the duels, is a thinker that picks the support technique its creature has learnt and uses it
## when its state pays for the turn. Each heals
## at the vet when anybody is down and trains three more wild fights each time it loses. Prints
## fights, coins and levels at each gate: the gap between the bots is what thinking is worth.
##
##   scripts/godot.sh --headless --path engine/lillomon --script tools/playthrough.gd [-- easy|normal|hard|naive|thinker|<games> …]
##   … -- opening [careless] …       the same route stopped at the first stamp; "careless" is a naive bot that never
##                                   goes to the vet or the shop and uses a technique picked at random one turn in three
##   … -- second [few] …            the same route stopped at the second stamp, with how often its leader is beaten at each try;
##                                   "few" walks past whoever stands off that road (`beside`)
##   … -- under …                    the same route, then La Subterránea straight after the first stamp: its wild creatures and its three trainers
##   … mask                          added to any mode: every fight of the player's is fought with the den's mask
##   … -- backroom [fights] [teams]  the back room of the stall: one of the player's against the rare one the dealer puts up for it, which fights on a rush, by level and difficulty
##   … -- duel                       each bot against each trainer with the same team
##   … -- keepers [fights] [picked] [level] [id …]  every Stampkeeper and everybody on the road east, against a team that uses its usual three, or its strongest when "picked";
##                                   "level" brings the team's first a level under the strongest of whoever it meets; with ids, only those
##   … -- dojos [fights] [picks | id …]  every Stampkeeper from the third, the Last Stage, the champion at home and the Jousts, for three teams that use their usual three and
##                                   for the same with the master's technique that hurts those foes most in each creature; "picks" counts instead what each creature would take
##   … -- rematch [levels under]     two bots against every beaten trainer's team in the daily rematch, by level and difficulty
##   … -- champion [fights]          each bot, and "cheese", with teams of five against the champion as the game sets him up
##   … -- marks [fights]            the cheese team carrying its support techniques against the champion
##   … -- antiguos [fights] [level …]  the same teams, and each with the three legendaries in it, against the six he keeps at home after the Last Stage; with levels, a player at 50 against the six at each of them
##   … -- antiguos rests [visits] [level …]  the six at each level with the team healed after every one, two or three of them
##   … -- back [fights] [friends]    each of the gang come back and each friend's friendly, by difficulty, team and level
##   … -- partidazo [fights]         ordinary teams of five, as they arrive and at 38 to 44, against the Big Match's six, by difficulty and bot
##   … -- andariegos [fights] [level]  the same teams as the story leaves them against each legendary, at its level or the one given
##   … -- justas [bouts] [knight …]  the Frying Pan Jousts (with knights' ids, only their bouts and nothing after them): ordinary teams as the story leaves them against each knight with every group that can ride, a sitting beside a day of a beaten list, and the whale in a team beside each Wayfarer in its place
##   … -- trials [fights] [id | id=key:value …]  ordinary teams, as the story leaves them and at the highest level, at each trial of the board, the gang come back and the Old Ones beside them; with ids only those trials, on normal, and `id=key:value` tries one under another condition
##   … -- pachanga [runs] [rounds] [difficulty …] [at=level …]  whole runs of the Pachanga, as the story leaves them and at the highest level: how many of 100
##                                   finish each round, on every difficulty, and the fights won in a row (least, median, most)
##   … -- rank [times] [at=level] [species …]   every grown creature a player can own against every other at the highest level (or `level`), one against one, each pair `times` times each way on normal; with species, only their lines
##   … -- teams [how many] [visits] [at=level]   that many random teams of five of them against the six Old Ones on hard: "team <visits won of 100> <species …>"
##   … -- climb [visits] [at=level] species …   from the first five species, swaps one at a time for another of the list while the team wins more visits on hard, under the game's rules (one starter's line, one form of the mascot)
##   … -- visit [visits] species …   that team at the highest level against the six Old Ones as the game rests it, on normal and on hard
##   … -- search [fights]            looks for the team of five the cheese bot does best with
##   … -- audit [difficulty] [id …]  each starter against each trainer, the coins a game earns, who has something to say

const RUNS := 40
const Game := preload("res://main.gd")
const GRASS := ["humedal", "canada"]
## Everybody who fights before the leader, in the order the map gives them.
const TRAINERS := ["pescador", "pinera", "cometa", "corredor_puerto", "petanca", "ciclista_puerto", "revisor", "musico", "repartidor_casco", "patinadora", "patos", "cinefila", "nadador_cerro", "pinonera", "viajero", "mozo_nave", "jardinera_estacion", "entrenador_1", "entrenadora_2", "trashumante_novato", "corredor_urgencias", "aprendiz_1", "aprendiza_2"]

## Whoever fights in the square before the Last Stage.
const SQUARE := ["estatua_humana", "guitarrista_sol", "opositora_sol"]
## How many of TRAINERS are met before the rival's second fight.
const REMATCH_AFTER := 17
const POLICIES := ["naive", "thinker", "rester"]
## The bots that keep a support technique among their three and use it.
const MARKERS := ["builder", "cheese"]
## For `duel` and `audit`: the team that meets each trainer, as the map gives it by then: the
## level of the starter, who walks with it (wild captures first, the mascot from Valleaguado on)
## and, optionally, how many levels under the starter they are (one when absent).
const WITH_TWO := ["liebarro", "ciguin"]
const WITH_THREE := ["liebarro", "ciguin", "parlotin"]
const MEETS := {"pescador": [5, ["liebarro"]], "pinera": [5, ["liebarro"]], "cometa": [5, ["liebarro"]], "corredor_puerto": [6, WITH_TWO], "petanca": [6, WITH_TWO], "ciclista_puerto": [6, WITH_TWO],
	"revisor": [6, WITH_TWO], "musico": [7, WITH_TWO], "repartidor_casco": [7, WITH_TWO], "patinadora": [7, WITH_THREE], "patos": [7, WITH_THREE], "cinefila": [8, WITH_THREE], "nadador_cerro": [8, WITH_THREE], "pinonera": [8, WITH_THREE], "viajero": [8, WITH_THREE], "mozo_nave": [8, WITH_THREE], "jardinera_estacion": [8, WITH_THREE], "rematch": [9, WITH_THREE, 3],
	"entrenador_1": [9, WITH_THREE], "entrenadora_2": [9, WITH_THREE], "trashumante_novato": [9, WITH_THREE], "corredor_urgencias": [9, WITH_THREE],
	"aprendiz_1": [9, WITH_THREE], "aprendiza_2": [10, WITH_THREE],
	"hilaria": [10, WITH_THREE], "hortelana_huerta": [12, WITH_THREE], "patinadora_libertad": [12, WITH_THREE], "remero": [12, WITH_THREE], "hortelana": [13, WITH_THREE], "chatarrero": [14, WITH_THREE]}
## The leader met by a player who caught the fire creature of La Cañada on the way: `duel` adds it.
const WITH_FIRE := {"hilaria+chivasco": [10, ["liebarro", "ciguin", "chivasco"]]}
## Who is fought past the first stamp, where the route played here ends: only `duel` meets them.
const BEYOND := ["hortelana_huerta", "patinadora_libertad", "remero", "hortelana", "chatarrero"]

## The road past the first stamp, a stamp at a time: the grass walked, how many wild fights the walk
## through it brings at the least, who fights on the way in the order the map gives them, and the
## leader with the stamp won.
const ROAD := [
	{"gate": "stamp 2", "grass": ["vega", "lagunas", "olivar"], "walk": 8, "leader": "sole", "stamp": "chatarra",
		"trainers": ["hortelana_huerta", "patinadora_libertad", "remero", "hortelana", "peona_vega", "ciclista_vega", "pescador_vega", "piraguista", "excursionista_lagunas", "fotografa_lagunas", "pescador_lagunas", "corredor_mejorada", "conductor_mejorada", "jardinera_mejorada", "vareador", "senderista", "almazarera_olivar", "albanil_mejorada", "chatarrero", "remachador", "chispera"],
		"beside": ["hortelana_huerta", "patinadora_libertad", "peona_vega", "ciclista_vega", "pescador_vega", "excursionista_lagunas", "fotografa_lagunas", "conductor_mejorada", "jardinera_mejorada", "vareador", "senderista", "almazarera_olivar", "albanil_mejorada"]},
	{"gate": "stamp 3", "grass": ["puente", "parque"], "walk": 8, "leader": "maximo", "stamp": "maqueta",
		"trainers": ["ciclista_puente", "izan_puente", "exploradora_puente", "pescador_puente", "pintora_puente", "patinadora_torrejon", "campanero_torrejon", "cartero_torrejon", "hostelero_torrejon",
			"jardinera", "guarda_parque", "patinadora_parque", "remero_parque", "corredor_parque", "guia_parque", "fotografo_parque"]},
	{"gate": "stamp 4", "grass": ["avalon"], "walk": 8, "leader": "amparo", "stamp": "cantil",
		"trainers": ["hortelana_avalon", "ciclista_avalon", "spotter", "radarista", "deposito_paracuellos", "mirona", "patinadora_paracuellos", "becario", "senalera"],
		"beside": ["hortelana_avalon", "radarista", "deposito_paracuellos", "patinadora_paracuellos"]},
	{"gate": "stamp 5", "grass": ["cuesta", "berrocales", "garena"], "walk": 8, "leader": "fulgencio", "stamp": "claustro",
		"trainers": ["corredora_cuesta", "izan_cuesta", "ciclista_cuesta", "parapente_cuesta", "arqueologa_cuesta", "repartidor_berrocales", "corredor_berrocales", "pescador_jarama", "ornitologo_torote", "ciclista_garena_1", "viajero_garena", "ciclista_garena_2", "mozo_almacen", "corredora_laredo", "izan_alcala", "restauradora", "estudiante", "tuno", "contadora_nidos", "hortelano_palacio", "opositor", "doctoranda"],
		"beside": ["parapente_cuesta", "arqueologa_cuesta", "repartidor_berrocales", "corredor_berrocales", "ornitologo_torote", "mozo_almacen", "corredora_laredo", "restauradora", "tuno", "contadora_nidos", "hortelano_palacio"]},
	{"gate": "stamp 6", "grass": ["complutum", "galerias", "cerros", "carcavas"], "walk": 8, "leader": "casimiro", "stamp": "yeso",
		"trainers": ["estudiante_isla", "monitora_castillo", "restaurador_mosaico", "excavador", "guia", "vecina_ruinas", "espeleologo", "becaria_galerias", "perdido", "senderista_cerros", "pajarera_cerros", "cabrero", "ciclista_cerros", "olivarero", "lavandera", "patinadora_villalbilla",
			"geologo", "fosiles_carcavas", "ciclista_carcavas", "pintora_carcavas", "antenista", "chaval_santos", "actriz_santos", "parapente_santos", "peon", "enlucidora"],
		"beside": ["estudiante_isla", "monitora_castillo", "restaurador_mosaico", "vecina_ruinas"]},
	{"gate": "stamp 7", "grass": ["ermita", "galiana", "apeadero", "llanos"], "walk": 8, "leader": "candela", "stamp": "hogaza",
		"trainers": ["corredor_ermita", "pastora_ermita", "pescador_humosa", "pastor_galiana", "segadora", "tractorista", "trashumante", "colmenera", "ferroviario", "viajera_apeadero", "izan_apeadero", "carretillera", "corredor_llanos", "cosechadora", "ornitologa", "acampado", "ciclista_llanos", "alondrera", "repartidora", "silera", "jugador_padel", "pelotari", "amasador", "hornera"]},
	{"gate": "stamp 8", "grass": ["riosur", "cantiles"], "walk": 8, "leader": "reme", "stamp": "carrizo",
		"trainers": ["piraguista_sur", "pescadora_sur", "hortelana_piul", "remera", "trenero_puente", "pescador_raso", "patinadora_velilla", "maquinista_campillo", "pajarera_campillo", "fotografo", "ciclista_campillo", "pajarera_cantiles", "geologa_cantiles", "pastor_cantiles", "ciclista_cantiles", "escaladora", "anillador", "censista"],
		"beside": ["pescador_raso", "patinadora_velilla"]},
	{"gate": "stamp 9", "grass": ["valdecarros", "palomeras", "tiopio"], "walk": 9, "leader": "primo_ruben", "stamp": "barrio",
		"trainers": ["gruista_valdecarros", "visitante_valdecarros", "aparejador", "grafitera", "chatarrero_valdecarros", "izan_villa", "frutera_villa", "muralista_villa", "botanica_villa", "repartidor_villa", "mensajero_albufera", "quiosquero_albufera", "patinadora_albufera", "senora_carro", "chaval_cubo", "chavala_manguera", "vecino_balcon", "pescador_palomeras", "remero_palomeras", "padelista_tiopio", "cometa_tiopio", "corredor_cerro", "guitarrista", "montador", "tecnica_luces", "pareja_atardecer", "paqui", "apuntadora", "camarero_bar"],
		"beside": ["gruista_valdecarros", "visitante_valdecarros", "frutera_villa", "muralista_villa", "botanica_villa", "mensajero_albufera", "quiosquero_albufera", "pescador_palomeras", "remero_palomeras", "padelista_tiopio", "cometa_tiopio"]},
	{"gate": "fair", "grass": ["lago", "feria", "bruja"], "walk": 8, "leader": "sereno", "stamp": "",
		"trainers": ["opositor_vicalvaro", "portera_vicalvaro", "panadera_vicalvaro", "pescador_ambroz", "pajarera_ambroz", "maquinista_ambroz", "geologa_almodovar", "ciclista_almodovar", "aeromodelista", "remero_lago", "pescador_lago", "piraguista_lago", "limpiadora", "feriante", "montador_feria", "nino_escondido", "mecanico_guardia", "maquinista_rusa", "novios", "feriante_tombola"],
		"beside": ["opositor_vicalvaro", "portera_vicalvaro", "panadera_vicalvaro", "pescador_ambroz", "pajarera_ambroz", "maquinista_ambroz", "geologa_almodovar", "ciclista_almodovar", "aeromodelista"]},
]

## For `champion`: the teams of five that challenge him. Each is a list of [species, techniques
## chosen for it (none: its strongest, as LillomonMonster.train picks them), temperament (optional)].
## "cheese" is the best `search` has found for the cheese bot against his present team.
## Grass and trainers the road names that no map holds: a road is not walked with one.
static func unknown_places() -> Array:
	var known := {}
	for map: String in LillomonMaps.MAPS:
		for who: Dictionary in LillomonMaps.MAPS[map].npcs:
			known[who.id] = true
	var missing: Array = []
	for grass: String in GRASS:
		if not LillomonMaps.MAPS.has(grass):
			missing.append(grass)
	for stage: Dictionary in ROAD:
		for grass: String in stage.grass:
			if not LillomonMaps.MAPS.has(grass):
				missing.append(grass)
		for who: String in stage.trainers + [stage.leader]:
			if who != "" and not known.has(who):
				missing.append(who)
	return missing


const CHALLENGERS := {
	"water": [["acequion"], ["murallon"], ["relampardal"], ["pregonal"], ["praderon"]],
	"rock": [["murallon"], ["cardonal"], ["campanaria"], ["siestal"], ["bidoncol"]],
	"lightning": [["relampardal"], ["hornazo"], ["acequion"], ["verbenal"], ["sedalia"]],
	"cheese": [["murallon", [], "trasnochador"], ["acequion", [], "trasnochador"], ["relampardal", ["tormenton", "picotazo", "soplido"], "trasnochador"],
		["hornazo", ["hornada", "parapeto", "amago"], "trasnochador"], ["praderon", ["atolladero", "soplido", "brio"], "trasnochador"]],
}
## The levels those teams come at: the highest a player's creature reaches, and his own.
const CHALLENGER_LEVELS := [50, 60]
## What a challenger carries, and what the cheese bot is also tried with.
const CHALLENGER_BAG := {LillomonItems.TORTILLA: 5, LillomonItems.BOCATA: 5}
const CHEESE_BAG := {LillomonItems.TORTILLA: 20, LillomonItems.BOCATA: 5}
## The temperament a form of the mascot always has.
const BORN := {"pregonal": "madrugador", "siestal": "siestero", "verbenal": "trasnochador"}

var rng := RandomNumberGenerator.new()
var policy := "naive"
## The creatures _with_support chose the techniques of, by instance.
var _built := {}
var turns := 0
var fights := 0
var spent_vet := 0
var spent_shop := 0
## What the turns of the fights played were made of: "who event" -> how many.
var made_of := {}
## What the next fights are fought under: the most turns (0: no limit) and whether they teach.
var limit := 0
var lessons := true
## The turns of the last fight played.
var last_turns := 0
## The experience every fight has taught, in all.
var learnt := 0
## The level the modes that compare grown creatures play at.
var top_level := LillomonMonster.MAX_LEVEL
## A player who walks on without the vet or the shop and does not think about the technique.
const CARELESS := "careless"
var careless := false
var opening := false
## "second": the route to the second stamp; "few": without the trainers of its road who stand beside it.
var second := false
## `to=<stamps>`: the route ends after the leader met with that many stamps.
var stop_at := 99
var few := false
## "under": the route to the first stamp, then La Subterránea straight after it.
var under := false
const UNDER_MAP := "subterranea_fondo"
const UNDER_TRAINERS := ["heredero", "peon_subterranea_1", "peon_subterranea_2"]
## Wild fights before each of its trainers.
const UNDER_WALK := 2
## The back room: true when the foe fights on a rush.
var rushed := false
const BACK_ROOM_LEVELS := [12, 25, 40]
## "mask": every fight of the player's is fought with the den's mask.
var masked := false
## For the Pachanga: the team keeps its breath and states after each fight, and the foe starts raised.
var carries := false
var raised := {}


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	masked = args.has("mask")
	var unknown := unknown_places()
	if not unknown.is_empty():
		push_error("playthrough: the road names what the maps do not hold: %s" % ", ".join(unknown))
		quit(1)
		return
	if args.has("audit"):
		_audit(args.filter(func(a: String) -> bool: return a != "audit"))
		quit()
		return
	if args.has("visit"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		var team: Array = args.filter(func(a: String) -> bool: return LillomonBestiary.SPECIES.has(a))
		for difficulty: String in ["normal", "hard"]:
			var result := _visit("thinker", team.map(func(id: String) -> Array: return [id]), LillomonMonster.MAX_LEVEL, LillomonMaps.CHAMPION_LEVEL, difficulty, LillomonMaps.OLD_ONES_REST, int(asked[0]) if not asked.is_empty() else 150, "visit")
			print("visit %s %s %.1f" % [difficulty, " ".join(team), result[0] * 100.0 / (int(asked[0]) if not asked.is_empty() else 150)])
		quit()
		return
	for a: String in args:
		if a.begins_with("at="):
			top_level = clampi(int(a.get_slice("=", 1)), 1, LillomonMonster.MAX_LEVEL)
		if a.begins_with("to="):
			stop_at = int(a.get_slice("=", 1))
	if args.has("backroom"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_back_room(int(asked[0]) if not asked.is_empty() else 8, int(asked[1]) if asked.size() > 1 else 24)
		quit()
		return
	if args.has("rank"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_rank(int(asked[0]) if not asked.is_empty() else 4, args.filter(func(a: String) -> bool: return LillomonBestiary.SPECIES.has(a)))
		quit()
		return
	if args.has("teams"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_teams(int(asked[0]) if not asked.is_empty() else 200, int(asked[1]) if asked.size() > 1 else 20)
		quit()
		return
	if args.has("climb"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_climb(int(asked[0]) if not asked.is_empty() else 40, args.filter(func(a: String) -> bool: return LillomonBestiary.SPECIES.has(a)))
		quit()
		return
	if args.has("trials"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_trials(int(asked[0]) if not asked.is_empty() else 100, args.filter(func(a: String) -> bool: return not a.is_valid_int() and a != "trials"))
		quit()
		return
	if args.has("pachanga"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_pachanga(int(asked[0]) if not asked.is_empty() else 200, int(asked[1]) if asked.size() > 1 else 4,
			args.filter(func(a: String) -> bool: return LillomonBattle.DIFFICULTY.has(a)), args.filter(func(a: String) -> bool: return a.begins_with("at=")).map(func(a: String) -> int: return int(a.trim_prefix("at="))))
		quit()
		return
	if args.has("back"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_back(int(asked[0]) if not asked.is_empty() else 100, args.has("friends"))
		quit()
		return
	if args.has("keepers"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_keepers(int(asked[0]) if not asked.is_empty() else 300, args.has("picked"), args.has("level"), args.filter(func(a: String) -> bool: return a.contains("_") or LillomonMaps.graded().has(a)))
		quit()
		return
	if args.has("dojos"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		if args.has("picks"):
			_dojo_picks()
		else:
			_dojos(int(asked[0]) if not asked.is_empty() else 100, args.filter(func(a: String) -> bool: return not a.is_valid_int() and a != "dojos"))
		quit()
		return
	if args.has("grade"):
		_grades(args.filter(func(a: String) -> bool: return LillomonMaps.graded().has(a)))
		quit()
		return
	if args.has("duel"):
		_duels(args.filter(func(a: String) -> bool: return (POLICIES + ["builder"]).has(a)))
		quit()
		return
	if args.has("rematch"):
		_rematches(args.filter(func(a: String) -> bool: return a.is_valid_int()))
		quit()
		return
	if args.has("marks"):
		var fights: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_champion_marks(int(fights[0]) if not fights.is_empty() else 1000)
		quit()
		return
	if args.has("partidazo"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_big_match(int(asked[0]) if not asked.is_empty() else 200)
		quit()
		return
	if args.has("justas"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_jousts(int(asked[0]) if not asked.is_empty() else 40, args.filter(func(a: String) -> bool: return not LillomonJousts.knight(a).is_empty()))
		quit()
		return
	if args.has("andariegos"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		_wayfarers(int(asked[0]) if not asked.is_empty() else 200, int(asked[1]) if asked.size() > 1 else LillomonMaps.LEGEND_LEVEL)
		quit()
		return
	if args.has("antiguos"):
		var asked: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		if args.has("rests"):
			_old_ones_rested(int(asked[0]) if not asked.is_empty() else 200, asked.slice(1).map(func(a: String) -> int: return int(a)))
			quit()
			return
		_old_ones(int(asked[0]) if not asked.is_empty() else 400, asked.slice(1).map(func(a: String) -> int: return int(a)))
		quit()
		return
	if args.has("champion") or args.has("search"):
		var count: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
		if args.has("search"):
			_search(int(count[0]) if not count.is_empty() else 150)
		else:
			_champion(int(count[0]) if not count.is_empty() else 1000)
		quit()
		return
	var policies: Array = args.filter(func(a: String) -> bool: return POLICIES.has(a) or a == CARELESS)
	opening = args.has("opening")
	second = args.has("second")
	few = args.has("few")
	under = args.has("under")
	var difficulties: Array = args.filter(func(a: String) -> bool: return LillomonBattle.DIFFICULTY.has(a))
	var counted: Array = args.filter(func(a: String) -> bool: return a.is_valid_int())
	var games: int = int(counted[0]) if not counted.is_empty() else RUNS
	for difficulty: String in (difficulties if not difficulties.is_empty() else ["easy", "normal", "hard"]):
		for starter: String in LillomonBestiary.STARTERS:
			for bot: String in (policies if not policies.is_empty() else POLICIES):
				policy = "naive" if bot == CARELESS else bot
				careless = bot == CARELESS
				turns = 0
				fights = 0
				var totals := {}
				var lost_to := {}
				var met := {}
				for run in games:
					rng.seed = hash([difficulty, starter, run])
					spent_vet = 0
					spent_shop = 0
					var gates := _play(starter, difficulty)
					for who: String in gates.leader.to:
						lost_to[who] = int(lost_to.get(who, 0)) + int(gates.leader.to[who])
					for who: String in gates.leader.met:
						var so_far: Array = met.get(who, [0, 0])
						met[who] = [so_far[0] + gates.leader.met[who][0], so_far[1] + gates.leader.met[who][1]]
					for gate: String in gates:
						var sum: Dictionary = totals.get(gate, {"wild": 0, "lost": 0, "money": 0, "earned": 0, "vet": 0, "shop": 0, "lead": 0, "rest": 0.0, "team": 0})
						for key: String in sum:
							sum[key] += gates[gate][key]
						totals[gate] = sum
				print("== %s, %s, %s (mean of %d games, %.1f turns a fight)" % [starter, difficulty, bot, games, float(turns) / maxi(1, fights)])
				for gate: String in totals:
					var sum: Dictionary = totals[gate]
					print("   %-12s wild %5.1f  lost %4.1f  coins held %5.1f  earned %5.1f  vet %5.1f  shop %5.1f  team %.1f  lead lv %4.1f  others lv %4.1f" % [gate,
						float(sum.wild) / games, float(sum.lost) / games, float(sum.money) / games, float(sum.earned) / games, float(sum.vet) / games, float(sum.shop) / games, float(sum.team) / games,
						float(sum.lead) / games, sum.rest / games])
				var where := ""
				for who: String in lost_to:
					where += "  %s %.1f" % [who, float(lost_to[who]) / games]
				print("   lost to:" + where)
				if second:
					var leader: String = ROAD[0].leader
					print("   %s beaten in %.0f of 100 tries" % [leader, 100.0 * games / (games + int(lost_to.get(leader, 0)))])
				var at := ""
				for who: String in met:
					at += "  %s lv %.1f of %.1f" % [who, float(met[who][0]) / games, float(met[who][1]) / games]
				print("   met with a lead at:" + at)
	quit()


## The back room: teams of five ordinary creatures at each level, against what the dealer puts up
## for the one chosen, a rested creature with the bag shut. Fights won of 100 by the bot that puts
## up the first it can and only hits, by the careful one (it looks at what he puts up against each
## of its five and takes the fight that stands best) and by the careful one when its creature has
## the better element; in the teams where somebody can lower what the rush raised, by one that
## lowers until the rush is gone, by one that lowers once, and the same fights with no lowering; how many creatures of 100 he has nothing for; and the worst fight taken.
func _back_room(runs: int, teams: int) -> void:
	var stock := LillomonBackRoom.stock(LillomonMaps.MAPS.keys())
	var mine_from: Array = LillomonBackRoom.commonness().keys().filter(func(id: String) -> bool: return not LillomonBackRoom.never(id))
	mine_from.sort()
	print("== the back room, rush %s and attack %d at the top, standing %d to %d: fights won of 100, %d teams of five, %d fights each; %d rare lines of %d" % [LillomonBattle.RUSH, LillomonBattle.RUSH_AT_TOP, LillomonBackRoom.HARDEST, LillomonBackRoom.EASIEST, teams, runs, stock.size(), mine_from.size()])
	for level: int in BACK_ROOM_LEVELS:
		for difficulty: String in ["easy", "normal", "hard"]:
			var sums := {"naive": [0, 0], "careful": [0, 0], "better": [0, 0], "back_first": [0, 0], "back_best": [0, 0], "lowers": [0, 0], "once": [0, 0], "same": [0, 0]}
			var worst := [101.0, ""]
			var none := 0
			var asked := 0
			for team_n in teams:
				rng.seed = hash([level, team_n])
				var team: Array = []
				var picks: Array = []
				while team.size() < 5:
					var m := LillomonMonster.new(LillomonBestiary.grown(mine_from[rng.randi() % mine_from.size()], level), level)
					var his := LillomonBackRoom.rival(stock, m, team_n)
					asked += 1
					if his == "":
						none += 1
					team.append(m)
					picks.append(his)
				var first := -1
				var best := -1
				for n in team.size():
					if picks[n] == "":
						continue
					if first < 0:
						first = n
					if best < 0 or LillomonBackRoom.standing(team[n], LillomonBackRoom.fighter(picks[n], team[n])) > LillomonBackRoom.standing(team[best], LillomonBackRoom.fighter(picks[best], team[best])):
						best = n
				if first < 0:
					continue
				for bot: String in ["naive", "careful"]:
					var n := first if bot == "naive" else best
					var species: String = team[n].species
					var his_form := LillomonBackRoom.form(picks[n], species)
					policy = "naive" if bot == "naive" else "thinker"
					rushed = true
					var here := 0
					for run in runs:
						rng.seed = hash([level, difficulty, species, his_form, run])
						var save := LillomonSave.new()
						save.difficulty = difficulty
						save.stamps = ["pano"]
						var mine := LillomonMonster.new(species, level)
						save.party = [mine]
						if _fight(save, [LillomonBackRoom.fighter(picks[n], mine)], false, false):
							here += 1
					sums[bot][0] += here
					sums[bot][1] += runs
					if bot == "careful" and LillomonBackRoom.danger(LillomonBestiary.elements(species), his_form) > 0:
						sums.better[0] += here
						sums.better[1] += runs
					if here * 100.0 / runs < worst[0]:
						worst = [here * 100.0 / runs, "%s %s v %s" % ["first" if bot == "naive" else bot, species, his_form]]
				var lowerer := -1
				for n in team.size():
					var his_rushed := LillomonMonster.new(picks[n] if picks[n] != "" else team[n].species, level)
					his_rushed.stages = LillomonBattle.RUSH.duplicate()
					if picks[n] == "" or _lowers(team[n], his_rushed) == "":
						continue
					if lowerer < 0 or LillomonBackRoom.standing(team[n], LillomonBackRoom.fighter(picks[n], team[n])) > LillomonBackRoom.standing(team[lowerer], LillomonBackRoom.fighter(picks[lowerer], team[lowerer])):
						lowerer = n
				for way: Array in [["lowerer", "lowers"], ["lowers_once", "once"], ["thinker", "same"]] if lowerer >= 0 else []:
					policy = way[0]
					rushed = true
					for run in runs:
						rng.seed = hash([level, difficulty, team[lowerer].species, picks[lowerer], run, "lowers"])
						var save := LillomonSave.new()
						save.difficulty = difficulty
						save.stamps = ["pano"]
						var mine := LillomonMonster.new(team[lowerer].species, level)
						save.party = [mine]
						sums[way[1]][0] += int(_fight(save, [LillomonBackRoom.fighter(picks[lowerer], mine)], false, false))
						sums[way[1]][1] += 1
				# The fight to have them back, for what the first way lost: whoever of the five he lets fight it.
				var kept_form := LillomonBackRoom.form(picks[first], team[first].species)
				var holder := LillomonSave.new()
				holder.party = team
				LillomonBackRoom.put_up(holder, [], kept_form)
				var open_rows: Array = LillomonBackRoom.lend_rows(holder).filter(func(row: Dictionary) -> bool: return row.why == "")
				var first_in: int = team.find(open_rows[0].who)
				var strongest := first_in
				for row: Dictionary in open_rows:
					var n: int = team.find(row.who)
					if LillomonBackRoom.standing(team[n], LillomonMonster.new(kept_form, level)) > LillomonBackRoom.standing(team[strongest], LillomonMonster.new(kept_form, level)):
						strongest = n
				for back: Array in [["back_first", first_in], ["back_best", strongest]]:
					policy = "naive" if back[0] == "back_first" else "thinker"
					rushed = true
					for run in runs:
						rng.seed = hash([level, difficulty, team[back[1]].species, kept_form, run, "back"])
						var save := LillomonSave.new()
						save.difficulty = difficulty
						save.stamps = ["pano"]
						save.party = [LillomonMonster.new(team[back[1]].species, level)]
						sums[back[0]][0] += int(_fight(save, [LillomonMonster.new(kept_form, level)], false, false))
						sums[back[0]][1] += 1
			print("   lv %d %-6s  first %3.0f  careful %3.0f  with the better element %3.0f (%d fights)  to have them back: first %3.0f  best of five %3.0f  lowering until the rush is gone %3.0f, once %3.0f, the same fights without lowering %3.0f (%d fights)  nothing for %d of 100  worst %s %.0f" % [level, difficulty,
				sums.naive[0] * 100.0 / maxi(1, sums.naive[1]), sums.careful[0] * 100.0 / maxi(1, sums.careful[1]), sums.better[0] * 100.0 / maxi(1, sums.better[1]), sums.better[1], sums.back_first[0] * 100.0 / maxi(1, sums.back_first[1]), sums.back_best[0] * 100.0 / maxi(1, sums.back_best[1]), sums.lowers[0] * 100.0 / maxi(1, sums.lowers[1]), sums.once[0] * 100.0 / maxi(1, sums.once[1]), sums.same[0] * 100.0 / maxi(1, sums.same[1]), sums.lowers[1], none * 100 / maxi(1, asked), worst[1], worst[0]])
	rushed = false


## The share of fights each bot wins against each trainer with the same team at the same levels,
## whole and fed before each: what the choices in a fight are worth, apart from training.
## The first leader and each trainer of a leader's grade against the same teams: the one a game has
## when it reaches the first leader (GRADE_AT[0]), with one stamp the one it has on the Vega, and
## with six the one it brings to Meco.
const GRADE_RUNS := 150
const GRADE_AT := [[10, WITH_THREE, 0], [14, WITH_THREE, 1], [34, WITH_THREE, 6]]
## The leader each of those teams is on its way to, to compare with.
const GRADE_LEADER := {0: "hilaria", 1: "sole", 6: "candela"}


func _grades(only: Array = []) -> void:
	for difficulty: String in ["normal", "hard"]:
		for at: Array in GRADE_AT:
			print("== grade, %s, lead at %d with %d stamp(s): fights won of 100, by bot" % [difficulty, at[0], at[2]])
			for id: String in [GRADE_LEADER[at[2]]] + (only if not only.is_empty() else LillomonMaps.graded()):
				var line := "   %-10s" % id
				for bot: String in ["naive", "thinker", "builder"]:
					policy = bot
					var won := 0
					for run in GRADE_RUNS:
						rng.seed = hash([id, run])
						var save := LillomonSave.new()
						save.difficulty = difficulty
						for i in int(at[2]):
							save.stamps.append(Game.STAMPS[i])
						var starter: String = LillomonBestiary.STARTERS[run % LillomonBestiary.STARTERS.size()]
						save.party = [LillomonMonster.new(LillomonBestiary.grown(starter, at[0]), at[0])]
						for other: String in at[1]:
							save.party.append(LillomonMonster.new(LillomonBestiary.grown(other, int(at[0]) - 1), int(at[0]) - 1))
						save.give({LillomonItems.BOCATA: 1 + int(at[2])})
						if _fight(save, _team(id, save, true), false, true):
							won += 1
					line += "  %s %3d" % [bot, roundi(won * 100.0 / GRADE_RUNS)]
				print(line)


## Who walks with the starter in `keepers`, in the order they join.
const COMPANY := ["liebarro", "ciguin", "parlotin", "lucerna"]
## How far from a keeper's strongest the team that meets her stands, so no fight is all won or all lost.
const KEEPER_OVER := {"maximo": 3, "amparo": 3, "casimiro": -3, "candela": -4, "reme": -4, "primo_ruben": -4}
## The level a team walks the road east at.
const EAST_AT := 44
## The maps of the road east.
const EAST := ["tractores", "villanueva", "alovera", "azuqueca", "carrizal", "puente_arabe", "guadalajara", "calle_mayor", "sanroque", "campina", "hita"]


## A team nobody has picked techniques for: a starter's line at `level` and `others` of COMPANY a level under.
func _plain_team(starter: String, level: int, others: int, picked := false) -> Array:
	var party: Array = [LillomonMonster.new(LillomonBestiary.grown(starter, level), level)]
	for other: String in COMPANY.slice(0, others):
		party.append(LillomonMonster.new(LillomonBestiary.grown(other, level - 1), level - 1))
	if picked:
		for m: LillomonMonster in party:
			m.train()
	return party


## Every Stampkeeper who fights, met by a team at her strongest's level that uses what it knows by
## default, and everybody who fights on the road east, met by such a team as the story leaves it:
## fights won of 100, by difficulty and bot.
func _keepers(runs: int, picked := false, level := false, only: Array = []) -> void:
	var keepers: Array = []
	var east: Array = []
	for map: String in LillomonMaps.MAPS:
		for person: Dictionary in LillomonMaps.MAPS[map].get("npcs", []):
			if (not person.has("team") and not person.has("teams")) or not (only.is_empty() or only.has(person.id)):
				continue
			if person.has("stamp"):
				keepers.append(person)
			elif EAST.has(map):
				east.append(person)
	keepers.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Game.STAMPS.find(a.stamp) < Game.STAMPS.find(b.stamp))
	for difficulty: String in ["normal", "hard"]:
		print("== keepers and the road east%s, %s: fights won of 100, %d fights each, by bot%s" % [", the team's first a level under each one's strongest" if level else "", difficulty, runs, ", its strongest techniques picked" if picked else ""])
		for person: Dictionary in keepers + east:
			var keeper: bool = person.has("stamp")
			var stamps: int = Game.STAMPS.find(person.stamp) if keeper else Game.STAMPS.size()
			var line := "   %-22s" % person.id
			for bot: String in ["naive", "thinker"]:
				policy = bot
				var won := 0
				for run in runs:
					rng.seed = hash([person.id, run])
					var save := LillomonSave.new()
					save.difficulty = difficulty
					for i in stamps:
						save.stamps.append(Game.STAMPS[i])
					var starter: String = LillomonBestiary.STARTERS[run % LillomonBestiary.STARTERS.size()]
					var top := EAST_AT
					if keeper or level:
						top = 1
						for member: Array in Game.team_of(person, starter):
							top = maxi(top, int(member[1]))
						top += -1 if level else int(KEEPER_OVER.get(person.id, 0))
					save.party = _plain_team(starter, top, (3 if stamps < 3 else 4) if level else mini(COMPANY.size(), 2 + stamps / 2), picked)
					save.give({LillomonItems.BOCATA: 1 + stamps / 3})
					if _fight(save, _team(person.id, save, keeper), false, keeper):
						won += 1
				line += "  %s %5.1f" % [bot, won * 100.0 / runs]
			print(line)


## The techniques of the masters met with so many `stamps`.
static func _lessons(stamps: int, won := false) -> Array:
	var out: Array = []
	for style: String in LillomonDojos.STYLES:
		if int(LillomonDojos.STYLES[style].after) <= stamps and (won or LillomonDojos.STYLES[style].master != "nela"):
			out.append_array(LillomonDojos.STYLES[style].teaches)
	return out


## What the hits of `m` do to each of `foes`, as shares of their health added up: the best one against each.
static func _hurts(m: LillomonMonster, foes: Array) -> float:
	var sum := 0.0
	for foe: LillomonMonster in foes:
		var most := 0.0
		for t: String in m.techniques():
			if LillomonTechniques.hits(t):
				most = maxf(most, minf(1.0, LillomonBattle.damage(m, foe, t, 0.92, m.rank()) * LillomonTechniques.accuracy(t) / 100.0 / foe.max_hp()))
		sum += most
	return sum


## The best lesson of `offered` for `m` against `foes`: [technique, place], [] when none does better than what it has.
static func _best_lesson(m: LillomonMonster, foes: Array, offered: Array) -> Array:
	var best: Array = []
	var most := _hurts(m, foes) + 0.01
	for t: String in offered:
		if not LillomonDojos.can_learn(m, t):
			continue
		for place in LillomonTechniques.KNOWN:
			var other := LillomonMonster.from_dict(m.to_dict())
			other.teach(t, place)
			var does := _hurts(other, foes)
			if does > most:
				most = does
				best = [t, place]
	return best


## The fights a lesson is tried in before it is kept.
const TRIES := 40


## Fights won of 100 without a lesson and with the best one for each creature: `team` gives the party, `foes` those to
## learn for and `play` a fight with a save, true when it is won. Each creature's hardest-hitting lesson is kept only
## when the team wins more of TRIES other fights with it.
func _with_and_without(key: String, runs: int, team: Callable, offered: Array, foes: Callable, play: Callable) -> String:
	var share := func(kind: String, fights: int, taken: Array) -> float:
		var won := 0
		for run in fights:
			rng.seed = hash([key, kind, run])
			var save := LillomonSave.new()
			save.party = team.call()
			for i in mini(taken.size(), save.party.size()):
				if not taken[i].is_empty():
					save.party[i].teach(taken[i][0], taken[i][1])
			rng.seed = hash([key, kind, run])
			won += int(play.call(save))
		return won * 100.0 / fights
	rng.seed = hash(key)
	var first := LillomonSave.new()
	first.party = team.call()
	var against: Array = foes.call(first)
	var taken: Array = first.party.map(func(_m: LillomonMonster) -> Array: return [])
	var best: float = share.call("try", TRIES, taken)
	for i in taken.size():
		var with: Array = taken.duplicate()
		with[i] = _best_lesson(first.party[i], against, offered)
		if with[i].is_empty():
			continue
		var wins: float = share.call("try", TRIES, with)
		if wins > best:
			best = wins
			taken = with
	return "%3.0f > %3.0f (%s)" % [share.call("play", runs, []), share.call("play", runs, taken),
		" ".join(taken.map(func(t: Array) -> String: return "-" if t.is_empty() else str(t[0])))]


func _dojos(runs: int, only: Array) -> void:
	policy = "thinker"
	var keepers: Array = []
	for map: String in LillomonMaps.MAPS:
		for person: Dictionary in LillomonMaps.MAPS[map].npcs:
			if person.has("stamp") and Game.STAMPS.find(person.stamp) >= 2:
				keepers.append(person)
	keepers.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Game.STAMPS.find(a.stamp) < Game.STAMPS.find(b.stamp))
	for difficulty: String in ["normal", "hard"]:
		print("== without a master's technique > with the best one for each creature, %s: fights won of 100, %d fights each" % [difficulty, runs])
		for person: Dictionary in keepers:
			if not only.is_empty() and not only.has(person.id):
				continue
			var stamps: int = Game.STAMPS.find(person.stamp)
			var line := "   %-14s" % person.id
			for starter: String in LillomonBestiary.STARTERS:
				var top := 1
				for member: Array in Game.team_of(person, starter):
					top = maxi(top, int(member[1]))
				top += int(KEEPER_OVER.get(person.id, 0))
				var ready := func(save: LillomonSave) -> LillomonSave:
					save.difficulty = difficulty
					save.stamps = Array(Game.STAMPS.slice(0, stamps))
					save.give({LillomonItems.BOCATA: 1 + stamps / 3})
					return save
				line += "  %s %s" % [starter, _with_and_without(person.id + starter, runs,
					func() -> Array: return _plain_team(starter, top, mini(COMPANY.size(), 2 + stamps / 2)), _lessons(stamps),
					func(save: LillomonSave) -> Array: return _team(person.id, ready.call(save), true),
					func(save: LillomonSave) -> bool: return _fight(ready.call(save), _team(person.id, save, true), false, true))]
			print(line)
		for level: int in ([42, 44, 46] if only.is_empty() or only.has("stage") else []):
			var line := "   the Last Stage in a row at %d" % level
			for team: String in ["water", "rock", "lightning"]:
				var ready := func(save: LillomonSave) -> LillomonSave:
					save.difficulty = difficulty
					save.stamps = Array(Game.STAMPS)
					save.bag = {LillomonItems.TORTILLA: 3, LillomonItems.BOCATA: 3}
					return save
				line += "  %s %s" % [team, _with_and_without("stage%s%d" % [team, level], runs,
					func() -> Array: return _challengers(CHALLENGERS[team], level), _lessons(9),
					func(save: LillomonSave) -> Array:
						return LillomonMaps.stage_fighters().reduce(func(all: Array, id: String) -> Array: return all + _team(id, ready.call(save), true), []),
					func(save: LillomonSave) -> bool:
						ready.call(save)
						return LillomonMaps.stage_fighters().all(func(id: String) -> bool:
							var through := _fight(save, _team(id, save, true), false, true)
							save.heal()
							return through))]
			print(line)
		for k: Dictionary in LillomonJousts.KNIGHTS:
			if not only.is_empty() and not only.has("jousts"):
				continue
			var line := "   joust %-9s" % k.id
			for team: String in ["water", "rock", "lightning"]:
				line += "  %s %s" % [team, _with_and_without("joust" + str(k.id) + team, runs,
					func() -> Array: return _jouster(team, difficulty).party, _lessons(9, true),
					func(_save: LillomonSave) -> Array:
						return k.team.map(func(member: Array) -> LillomonMonster: return Game.with_plan(_foe(member[0], member[1]), member[2])),
					func(save: LillomonSave) -> bool:
						save.difficulty = difficulty
						save.stamps = Array(Game.STAMPS)
						var places: Array = groups(5, LillomonJousts.riders(k))
						return _bout(save, k, places[rng.randi() % places.size()], 0.0))]
			print(line)
	if only.is_empty() or only.has("champion"):
		var line := "== the champion at home, at 60 with a full bag:"
		for team: String in ["water", "rock", "lightning"]:
			line += "  %s %s" % [team, _with_and_without("home" + team, runs,
				func() -> Array: return _challengers(CHALLENGERS[team], LillomonMonster.MAX_LEVEL), _lessons(9, true),
				func(_save: LillomonSave) -> Array: return LillomonMaps.champion_team(_champion_npc()),
				func(save: LillomonSave) -> bool:
					save.give(CHALLENGER_BAG)
					return _fight(save, LillomonMaps.champion_team(_champion_npc()), false, false, false, true))]
		print(line)


## How many of the creatures a game can hold would take each technique, by master: at the level of the road
## when that master is met, against every creature a trainer brings within five levels of it.
func _dojo_picks() -> void:
	for style: String in LillomonDojos.STYLES:
		var home: Dictionary = {}
		for map: String in LillomonMaps.MAPS:
			var found := LillomonMaps.npc(map, LillomonDojos.STYLES[style].master)
			home = found if not found.is_empty() else home
		var level: int = home.team[-1][1]
		var foes: Array = []
		for map: String in LillomonMaps.MAPS:
			for person: Dictionary in LillomonMaps.MAPS[map].npcs:
				for member: Array in person.get("team", []):
					if member[1] >= level - 5 and member[1] <= level + 5:
						foes.append(LillomonMonster.new(member[0], member[1]))
		var taken := {}
		var gains := {}
		for id: String in LillomonBestiary.SPECIES:
			if LillomonBestiary.OLD_ONES.has(id) or LillomonBestiary.grown(LillomonBestiary.base_of(id), level) != id and not LillomonBestiary.WAYS.has(LillomonBestiary.base_of(id)):
				continue
			var m := LillomonMonster.new(id, level)
			m.train()
			var pick := _best_lesson(m, foes, LillomonDojos.STYLES[style].teaches)
			var name: String = "-" if pick.is_empty() else pick[0]
			var was := _hurts(m, foes)
			if not pick.is_empty():
				m.teach(pick[0], pick[1])
			taken[name] = int(taken.get(name, 0)) + 1
			gains[name] = float(gains.get(name, 0.0)) + (_hurts(m, foes) / was - 1.0) * 100.0
		var said: Array = []
		for t: String in taken:
			said.append("%s %d (+%.0f %%)" % [t, taken[t], gains[t] / taken[t]])
		print("%s at %d against %d creatures: %s" % [style, level, foes.size(), ", ".join(said)])


func _duels(only: Array = []) -> void:
	for difficulty: String in ["normal", "hard"]:
		print("== duels, %s: fights won of 100, by bot" % difficulty)
		for met: String in TRAINERS + ["hilaria"] + WITH_FIRE.keys() + BEYOND:
			var id: String = met.get_slice("+", 0)
			var line := "   %-16s" % met
			for bot: String in (only if not only.is_empty() else POLICIES + ["builder"]):
				policy = bot
				var won := 0
				for run in 300:
					rng.seed = hash([id, run])
					var save := LillomonSave.new()
					save.difficulty = difficulty
					var starter: String = LillomonBestiary.STARTERS[run % LillomonBestiary.STARTERS.size()]
					save.party = _meets(starter, met)
					save.give({LillomonItems.BOCATA: 1})
					if _fight(save, _team(id, save, id == "hilaria"), false, id == "hilaria"):
						won += 1
				line += "  %s %3d" % [bot, roundi(won / 3.0)]
			print(line)


## The share of daily rematches won, all trainers together, by a team of four led by a starter at each
## level, with their strongest so many levels under it.
func _rematches(under: Array) -> void:
	var trainers := LillomonMaps.trainers()
	for below: int in (under.map(func(a: String) -> int: return int(a)) if not under.is_empty() else [1]):
		for difficulty: String in LillomonBattle.DIFFICULTY:
			for bot: String in ["naive", "thinker"]:
				policy = bot
				var line := "   %d under, %-6s %-8s" % [below, difficulty, bot]
				for level: int in [10, 12, 15, 20, 26, 34, 42, 50]:
					var won := 0
					var runs := 0
					for id: String in trainers:
						for run in 24:
							rng.seed = hash([id, level, run])
							var save := LillomonSave.new()
							save.difficulty = difficulty
							save.stamps = ["pano"]
							save.party = [LillomonMonster.new(LillomonBestiary.grown(LillomonBestiary.STARTERS[run % 3], level), level)]
							for other: String in WITH_THREE:
								save.party.append(LillomonMonster.new(LillomonBestiary.grown(other, level - 1), level - 1))
							save.give({LillomonItems.BOCATA: 1})
							var foes: Array = LillomonMaps.rematch_team(LillomonMaps.npc(trainers[id], id).team, save.best_level(), below) \
								.map(func(member: Array) -> LillomonMonster: return _foe(member[0], member[1]))
							won += int(_fight(save, foes, false, false))
							runs += 1
					line += "  lv%d %3d" % [level, roundi(100.0 * won / runs)]
				print(line)


func _champion_npc() -> Dictionary:
	for map: String in LillomonMaps.MAPS:
		for person: Dictionary in LillomonMaps.MAPS[map].get("npcs", []):
			if person.has("champion"):
				return person
	return {}


## The creatures of `team` (as CHALLENGERS lists them) at `level`.
func _challengers(team: Array, level: int) -> Array:
	var party: Array = []
	for member: Array in team:
		var m := LillomonMonster.new(member[0], level)
		m.temperament = BORN.get(member[0], member[2] if member.size() > 2 else m.temperament)
		if member.size() > 1 and not member[1].is_empty():
			m.choose(member[1])
		else:
			m.train()
		party.append(m)
	return party


## How many of `runs` fights `bot` wins against the champion with `team` at `level` and `bag`,
## and how many of his creatures fall in all; `after` brings the six he keeps after the Last Stage,
## and `foes_at` puts his team at another level than his own.
func _challenge(bot: String, team: Array, level: int, bag: Dictionary, runs: int, key: String, marks := "", after := false, foes_at := 0) -> Array:
	var champion := _champion_npc()
	policy = bot
	var won := 0
	var fallen := 0
	for run in runs:
		rng.seed = hash([key, level, run])
		var save := LillomonSave.new()
		save.party = _challengers(team, level)
		if marks != "":
			for m: LillomonMonster in save.party:
				_carry_mark(m, marks == "figures")
		save.give(bag)
		var foes := LillomonMaps.champion_team(champion, after)
		if foes_at > 0:
			foes = foes.map(func(foe: LillomonMonster) -> LillomonMonster:
				var other := LillomonMonster.new(foe.species, foes_at)
				other.train()
				return other)
		if _fight(save, foes, false, false, false, true):
			won += 1
		fallen += foes.filter(func(foe: LillomonMonster) -> bool: return foe.fainted()).size()
	return [won, fallen]


## Gives `m` the newest support technique it has learnt, when it has one: in the place of the
## technique it uses on the figures, or of its weakest hit that is not its own.
func _carry_mark(m: LillomonMonster, for_figures: bool) -> void:
	var marks: Array = m.learnt().filter(LillomonTechniques.is_support)
	if marks.is_empty():
		return
	var kit: Array = m.techniques()
	var out: Array = kit.filter(func(t: String) -> bool: return LillomonTechniques.hits(t) != for_figures and not LillomonTechniques.is_signature(t))
	if out.is_empty():
		return
	out.sort_custom(func(a: String, b: String) -> bool: return LillomonTechniques.power(a, m.rank()) < LillomonTechniques.power(b, m.rank()))
	kit[kit.find(out[0])] = marks[-1]
	m.choose(m.learnt().filter(func(t: String) -> bool: return kit.has(t)))


## The cheese team with its support techniques against the champion: what the marks add to the
## strongest play there is.
func _champion_marks(runs: int) -> void:
	print("== champion, the cheese team carrying its marks: fights won of 100 and how many of his six fall (%d fights each)" % runs)
	for level: int in CHALLENGER_LEVELS:
		for marks: String in ["figures", "hit"]:
			var line := "   level %d mark for a %-8s" % [level, marks]
			for bot: String in ["builder", "cheese"]:
				var result := _challenge(bot, CHALLENGERS.cheese, level, CHALLENGER_BAG, runs, "cheese", marks)
				line += "  %s %5.1f (%.1f)" % [bot, result[0] * 100.0 / runs, float(result[1]) / runs]
			print(line)


## How many of `runs` visits `bot` wins against the six the champion keeps after the Last Stage,
## at `level` against them at `foes_at`, in a game of `difficulty`, the team healed after every
## `rest` of them (6: never), and how many of the six fall in all.
func _visit(bot: String, team: Array, level: int, foes_at: int, difficulty: String, rest: int, runs: int, key: String) -> Array:
	var champion := _champion_npc()
	policy = bot
	var won := 0
	var fallen := 0
	for run in runs:
		rng.seed = hash([key, level, foes_at, run])
		var save := LillomonSave.new()
		save.difficulty = difficulty
		save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
		save.party = _challengers(team, level)
		save.give(CHALLENGER_BAG)
		var six: Array = LillomonMaps.champion_team(champion, true).map(func(foe: LillomonMonster) -> LillomonMonster:
			var other := LillomonMonster.new(foe.species, foes_at)
			other.train()
			return other)
		var standing := true
		for first in range(0, six.size(), rest):
			if first > 0:
				save.heal()
			var group: Array = six.slice(first, first + rest)
			standing = _fight(save, group, false, true)
			fallen += group.filter(func(foe: LillomonMonster) -> bool: return foe.fainted()).size()
			if not standing:
				break
		won += int(standing)
	return [won, fallen]


## The creatures of one form that somebody hands over.
static func given() -> Array:
	var out: Array = [Game.DEAL_BRINGS]
	for map: String in LillomonMaps.MAPS:
		for person: Dictionary in LillomonMaps.MAPS[map].npcs:
			out.append_array(person.get("offers", []))
	return out


## The creatures a finished game can field: every last form that grew from another, the
## legendaries that can be caught, the one the lists bring and those of one form that are handed over.
static func fielded() -> Array:
	var out: Array = []
	for id: String in LillomonBestiary.SPECIES:
		if LillomonBestiary.nexts(id).is_empty() and (LillomonBestiary.base_of(id) != id or LillomonMaps.legends().has(id) or LillomonJousts.GIVES.has(id) or given().has(id)):
			out.append(id)
	return out


## One against one at the highest level, the bot that thinks against the game's own foe on normal:
## each pair `times` times each way. A line per creature, "duel <id> <fights won of 100> <fights>",
## counting those it wins as the player's and as the foe; strongest first.
func _rank(times: int, only: Array = []) -> void:
	var all := fielded()
	var won := {}
	var fought := {}
	policy = "thinker"
	for mine: String in all:
		for foe: String in all:
			if mine == foe or not (only.is_empty() or only.has(mine) or only.has(foe)):
				continue
			for run in times:
				rng.seed = hash(["rank", mine, foe, run])
				var save := LillomonSave.new()
				save.party = _challengers([[mine]], top_level)
				var winner := mine if _fight(save, [_foe(foe, top_level)], false, false) else foe
				won[winner] = int(won.get(winner, 0)) + 1
				for id: String in [mine, foe]:
					fought[id] = int(fought.get(id, 0)) + 1
	var listed: Array = all.filter(func(id: String) -> bool: return only.is_empty() or only.has(id))
	listed.sort_custom(func(a: String, b: String) -> bool: return int(won.get(a, 0)) * int(fought[b]) > int(won.get(b, 0)) * int(fought[a]))
	for id: String in listed:
		print("duel %s %.1f %d" % [id, int(won.get(id, 0)) * 100.0 / int(fought[id]), fought[id]])


## Visits won of 100 by `team` (species) against the six Old Ones on hard, rested as the game rests.
func _worth_of(team: Array, visits: int) -> float:
	return _visit("thinker", team.map(func(id: String) -> Array: return [id]), top_level, LillomonMaps.CHAMPION_LEVEL, "hard", LillomonMaps.OLD_ONES_REST, visits, "worth")[0] * 100.0 / visits


## Random teams of five of fielded() against the Old Ones, a line each.
func _teams(how_many: int, visits: int) -> void:
	var all := fielded()
	var pick := RandomNumberGenerator.new()
	pick.seed = hash(["teams", how_many])
	for n in how_many:
		var team: Array = []
		while team.size() < 5:
			var id: String = all[pick.randi() % all.size()]
			if not team.has(id):
				team.append(id)
		print("team %.1f %s" % [_worth_of(team, visits), " ".join(team)])


## True when a game can hold `team`: no creature twice, one of the starters' lines and one form of
## the mascot at most.
static func allowed_team(team: Array) -> bool:
	var starters := 0
	var mascots := 0
	for i in team.size():
		if team.find(team[i]) != i:
			return false
		starters += int(LillomonBestiary.STARTERS.has(LillomonBestiary.base_of(team[i])))
		mascots += int(BORN.has(team[i]))
	return starters <= 1 and mascots <= 1


## Climbs from the first five of `pool` that make a team a game can hold: at each round the one swap
## that wins most is kept, until none wins more. A line per step, and "best <won> <species …>".
func _climb(visits: int, pool: Array) -> void:
	var team: Array = []
	for id: String in pool:
		if team.size() < 5 and allowed_team(team + [id]):
			team.append(id)
	var won := _worth_of(team, visits)
	print("step %.1f %s" % [won, " ".join(team)])
	while true:
		var better: Array = []
		var most := won
		for slot in team.size():
			for id: String in pool:
				var tried: Array = team.duplicate()
				tried[slot] = id
				if team.has(id) or not allowed_team(tried):
					continue
				var worth := _worth_of(tried, visits)
				if worth > most:
					most = worth
					better = tried
		if better.is_empty():
			break
		team = better
		won = most
		print("step %.1f %s" % [won, " ".join(team)])
	print("best %.1f %s" % [won, " ".join(team)])


## Five first forms a save can hold up to level 25, for a trial of first forms played at the level
## its leader is written at: three that grow late and two that grow by a deed.
const YOUNG := [["yesin"], ["cubillo"], ["ninfilla"], ["churrin"], ["garabato"]]
## Five that grow by a deed and have not: what a player brings to a trial for first forms only.
const FIRST_FORMS := [["raposin"], ["maletin"], ["cuartillo"], ["churrin"], ["garabato"]]


## Each trial of the board played as the game plays it (rested copies, a bag of its own, the foes
## one under the best that comes, a leader's fight), by ordinary teams as the story leaves them and
## at the highest level: fights won of 100 and, where turns are counted, how many the wins took.
## Then each of the gang come back with either plan, and the six Old Ones for the same teams.
func _trials(runs: int, only: Array = []) -> void:
	var levels: Array = [ENDS[0], LillomonMonster.MAX_LEVEL]
	var tried: Array = []
	for asked: String in only:
		var t: Dictionary = LillomonTrials.trial(asked.get_slice("=", 0)).duplicate(true)
		if asked.contains("="):
			var change := asked.get_slice("=", 1)
			var key := change.get_slice(":", 0)
			var value: Variant = change.get_slice(":", 1)
			value = int(value) if str(value).is_valid_int() else (value == "true" if ["true", "false"].has(value) else value)
			if key == "each" or key == "under":
				t[key] = value
			else:
				t.rule = {key: value}
		tried.append(t)
	for difficulty: String in ["normal", "hard"] if only.is_empty() else ["normal"]:
		print("== trials, %s: fights won of 100 by the bot that thinks, %d fights each (a team as the story leaves it | at %d)" % [difficulty, runs, LillomonMonster.MAX_LEVEL])
		for t: Dictionary in LillomonTrials.TRIALS if only.is_empty() else tried:
			var line := "   %-13s %-22s" % [t.id, str(t.rule) + (" each %d" % t.each if t.has("each") else "")]
			if t.rule.get("first", false):
				var top := 1
				for member: Array in LillomonTrials.person(t.foes[0]).team:
					top = maxi(top, int(member[1]))
				for at: int in [top, top + 2]:
					var held: bool = YOUNG.all(func(member: Array) -> bool: return LillomonBestiary.way(member[0]) != "" or at < int(LillomonBestiary.SPECIES[member[0]].at))
					line += "  young at %d %s" % [at, "%3.0f" % (_trial(t, YOUNG, at, difficulty, runs, "young", true)[0] * 100.0 / runs) if held else "(grown by then)"]
				for level: int in levels:
					line += "  deeds at %d %3.0f" % [level, _trial(t, FIRST_FORMS, level, difficulty, runs, "deeds")[0] * 100.0 / runs]
				print(line)
				continue
			for team: String in ["water", "rock", "lightning"]:
				for level: int in levels:
					var result := _trial(t, CHALLENGERS[team], level, difficulty, runs, team)
					line += "  %s%d %3.0f" % [team[0], level, result[0] * 100.0 / runs]
					if t.rule.has("turns"):
						line += " (%s)" % result[1]
			print(line)
		if not only.is_empty():
			return
		print("== the gang come back, %s: fights won of 100, first plan / second plan" % difficulty)
		for id: String in LillomonGang.BACK:
			var line := "   %-10s" % id
			for team: String in ["water", "rock", "lightning"]:
				for level: int in levels:
					var both: Array = []
					for second: bool in [false, true]:
						policy = "thinker"
						var won := 0
						for run in runs:
							rng.seed = hash([id, team, level, second, run])
							var save := _arrived(CHALLENGERS[team], level, difficulty)
							save.give(CHALLENGER_BAG)
							var foes: Array = LillomonGang.team(id, save.best_level(), second).map(func(member: Array) -> LillomonMonster:
								return Game.with_plan(_foe(member[0], member[1]), member[2]))
							won += int(_fight(save, foes, false, true))
						both.append("%3.0f" % (won * 100.0 / runs))
					line += "  %s%d %s" % [team[0], level, "/".join(both)]
			print(line)
		var old := "   the Old Ones "
		for team: String in ["water", "rock", "lightning"]:
			for level: int in levels:
				var visit := _visit("thinker", CHALLENGERS[team], level, LillomonMaps.CHAMPION_LEVEL, difficulty, LillomonMaps.OLD_ONES_REST, runs, team)
				old += "  %s%d %3.0f" % [team[0], level, visit[0] * 100.0 / runs]
		print(old)


## Whole runs of the Pachanga by the bot that thinks, who sends in whoever stands best before each foe: how many
## of 100 finish each round, no further than round `most`, and the fights won in a row.
func _pachanga(runs: int, most: int, on: Array, levels: Array) -> void:
	policy = "thinker"
	lessons = false
	carries = true
	for difficulty: String in ["easy", "normal", "hard"] if on.is_empty() else on:
		print("== the Pachanga, %s: runs of 100 that finish each round, %d runs each" % [difficulty, runs])
		for level: int in [ENDS[0], 55, LillomonMonster.MAX_LEVEL] if levels.is_empty() else levels:
			for team: String in ["water", "rock", "lightning"]:
				var done: Array = []
				done.resize(most)
				done.fill(0)
				var streaks: Array = []
				for run in runs:
					rng.seed = hash(["pachanga", team, level, run])
					var save := _arrived(CHALLENGERS[team], level, difficulty)
					var whole: Array = LillomonTrials.team(save.party, {})
					var spent := {}
					var streak := 0
					var won := true
					for n in range(1, most + 1):
						raised = LillomonPachanga.raised(n, difficulty)
						var out: Array = []
						for id: String in LillomonPachanga.order(rng):
							var brought := LillomonPachanga.brings(id, n, spent.get(id, []), out, whole, LillomonBestiary.OLD_ONES, rng)
							out.append(brought[0])
							spent[id] = spent.get(id, []) + [brought[0]]
							var foe := LillomonPachanga.made(brought)
							save.party = whole
							var opens := _answer(LillomonBattle.new(whole, foe), save, null)
							save.party = [opens] + whole.filter(func(m: LillomonMonster) -> bool: return m != opens)
							won = _fight(save, [foe], false, false)
							if not won:
								break
							streak += 1
						if not won:
							break
						done[n - 1] += 1
						for m: LillomonMonster in whole:
							m.restore()
					streaks.append(streak)
				streaks.sort()
				print("   %d %-10s %s   in a row %d-%d-%d" % [level, team, "  ".join(done.map(func(n: int) -> String: return "%5.1f" % (n * 100.0 / runs))), streaks[0], streaks[runs / 2], streaks[-1]])
	raised = {}
	carries = false
	lessons = true


## Each of the gang come back with either plan, and each friend's friendly, against ordinary teams as
## the story leaves them and at the highest level: fights won of 100 by the bot that thinks.
func _back(runs: int, friends_only := false) -> void:
	var levels: Array = [ENDS[0], LillomonMonster.MAX_LEVEL]
	var friends: Dictionary = (LillomonGang as Script).get_script_constant_map().get("FRIENDS", {})
	for difficulty: String in ["normal", "hard"]:
		print("== the gang come back, %s: fights won of 100, first plan / second plan" % difficulty)
		for id: String in ([] if friends_only else LillomonGang.BACK.keys()):
			var line := "   %-10s" % id
			for team: String in ["water", "rock", "lightning"]:
				for level: int in levels:
					var both: Array = []
					for second: bool in [false, true]:
						both.append("%3.0f" % _back_won(id, team, level, difficulty, runs, second, false))
					line += "  %s%d %s" % [team[0], level, "/".join(both)]
			print(line)
		print("== the friendlies, %s: fights won of 100, thinker / naive" % difficulty)
		for id: String in friends:
			var line := "   %-10s" % id
			for team: String in ["water", "rock", "lightning"]:
				for level: int in levels:
					var both: Array = []
					for bot: String in ["thinker", "naive"]:
						both.append("%3.0f" % _back_won(id, team, level, difficulty, runs, false, true, bot))
					line += "  %s%d %s" % [team[0], level, "/".join(both)]
			print(line)


func _back_won(id: String, team: String, level: int, difficulty: String, runs: int, second: bool, friendly: bool, bot := "thinker") -> float:
	policy = bot
	var won := 0
	for run in runs:
		rng.seed = hash([id, team, level, second, run])
		var save := _arrived(CHALLENGERS[team], level, difficulty)
		save.give(CHALLENGER_BAG)
		var written: Array = (LillomonGang as Script).call("friend_team", id, save.best_level()) if friendly else LillomonGang.team(id, save.best_level(), second)
		var foes: Array = written.map(func(member: Array) -> LillomonMonster:
			return Game.with_plan(_foe(member[0], member[1]), member[2]))
		if friendly and run == 0 and bot == "thinker" and level == ENDS[0] and team == "water" and difficulty == "normal":
			print("   (%s against a best of %d: %s)" % [id, save.best_level(), ", ".join(foes.map(func(m: LillomonMonster) -> String: return "%s %d %s" % [m.species, m.level, m.chosen]))])
		won += int(_fight(save, foes, false, true))
	return won * 100.0 / runs


## A save with nine stamps and `team`: its first at `level` and the rest as the story leaves them,
## or all of them at the highest level when that is `level`. Past the end of the story the rest stand as far under.
func _arrived(team: Array, level: int, difficulty: String) -> LillomonSave:
	var save := LillomonSave.new()
	save.difficulty = difficulty
	save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	save.party = _challengers(team, level)
	if level < LillomonMonster.MAX_LEVEL:
		for i in range(1, save.party.size()):
			var lower := LillomonMonster.new(save.party[i].species, maxi(ENDS[1], level - ENDS[0] + ENDS[1]))
			lower.temperament = save.party[i].temperament
			lower.train()
			save.party[i] = lower
	return save


## How many of `runs` plays of trial `t` a team wins, and the turns its wins took (least-median-most).
func _trial(t: Dictionary, team: Array, level: int, difficulty: String, runs: int, key: String, level_all := false) -> Array:
	policy = "thinker"
	var won := 0
	var took: Array = []
	for run in runs:
		rng.seed = hash([t.id, key, level, run])
		var owner := _arrived(team, LillomonMonster.MAX_LEVEL if level_all else level, difficulty)
		if level_all:
			owner.party = _challengers(team, level)
		var save := LillomonSave.new()
		save.difficulty = difficulty
		save.stamps = owner.stamps
		save.party = LillomonTrials.team(owner.party, t.rule)
		save.bag = LillomonTrials.bag(CHALLENGER_BAG, t.rule)
		var best := 1
		for m: LillomonMonster in save.party:
			best = maxi(best, m.level)
		limit = int(t.rule.get("turns", 0))
		lessons = false
		var standing := true
		for written: Array in LillomonTrials.teams(t, best):
			var foes: Array = written.map(func(member: Array) -> LillomonMonster:
				return Game.with_plan(_foe(member[0], member[1]), member[2]))
			standing = _fight(save, foes, false, true)
			if not standing:
				break
		limit = 0
		lessons = true
		won += int(standing)
		if standing:
			took.append(last_turns)
	took.sort()
	return [won, "-" if took.is_empty() else "%d-%d-%d" % [took[0], took[took.size() / 2], took[-1]]]


## The Big Match as the game sets it up with nine stamps, against ordinary teams of five at the
## levels a player has by then, each carrying two tortillas and two bocatas.
## The levels a team holds when the story ends: the first of it, and the rest.
const ENDS := [50, 48]


## Each legendary as it is met after the ending, fought at `level` by ordinary teams of five at the
## levels the story leaves them: fights won of 100, by difficulty, team and bot.
func _wayfarers(runs: int, level: int) -> void:
	print("== the Wayfarers at %d against a team at %d, the rest %d: fights won of 100, %d fights each" % [level, ENDS[0], ENDS[1], runs])
	for difficulty: String in ["easy", "normal", "hard"]:
		for species: String in LillomonMaps.legends():
			var line := "   %-6s %-12s" % [difficulty, species]
			for team: String in ["water", "rock", "lightning"]:
				for bot: String in ["naive", "thinker"]:
					policy = bot
					var won := 0
					for run in runs:
						rng.seed = hash([species, team, run])
						var save := LillomonSave.new()
						save.difficulty = difficulty
						save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
						save.party = _challengers(CHALLENGERS[team], ENDS[1])
						save.party[0] = _challengers([CHALLENGERS[team][0]], ENDS[0])[0]
						save.give({LillomonItems.TORTILLA: 2, LillomonItems.BOCATA: 2})
						won += int(_fight(save, [_foe(species, level)], true, false))
					line += "  %s/%s %3.0f" % [team, bot, won * 100.0 / runs]
			print(line)


## The places of every group of `size` out of a team of `of`.
static func groups(of: int, size: int) -> Array:
	var out: Array = [[]]
	for step in size:
		var longer: Array = []
		for group: Array in out:
			for place in range(group[-1] + 1 if not group.is_empty() else 0, of):
				longer.append(group + [place])
		out = longer
	return out


## A team of five as the story leaves it, on `difficulty`, with nothing in the bag.
func _jouster(team: String, difficulty: String) -> LillomonSave:
	var save := LillomonSave.new()
	save.difficulty = difficulty
	save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
	save.party = _challengers(CHALLENGERS[team], ENDS[1])
	save.party[0] = _challengers([CHALLENGERS[team][0]], ENDS[0])[0]
	return save


## A bout of the lists as the game plays it: the creatures of `save` at `places` against the team of
## `k`, which teaches `share`, everybody healed before and after, the bag shut. True when won.
func _bout(save: LillomonSave, k: Dictionary, places: Array, share: float) -> bool:
	save.heal()
	var seat := LillomonSave.new()
	seat.difficulty = save.difficulty
	seat.stamps = save.stamps
	seat.party = places.map(func(place: int) -> LillomonMonster: return save.party[place])
	var foes: Array = LillomonJousts.team(k, save.best_level()).map(func(member: Array) -> LillomonMonster:
		var m: LillomonMonster = Game.with_plan(_foe(member[0], member[1]), member[2])
		m.pays = share
		return m)
	var won := _fight(seat, foes, false, false)
	LillomonJousts.ride(save, seat.party)
	save.heal()
	return won


## The places of whoever rides next for `save`: the first `size` of the team that do not rest.
func _next_riders(save: LillomonSave, size: int) -> Array:
	var resting: Array = LillomonJousts.resting(save.party, size)
	var places: Array = []
	for place in save.party.size():
		if places.size() < size and not resting.has(save.party[place]):
			places.append(place)
	return places


## The Frying Pan Jousts. Each knight against ordinary teams of five as the story leaves them, with
## every group a player can pick: bouts won of 100 by the worst group, by all of them and by the
## best. Then what a sitting leaves (every knight ridden at until beaten, whoever rode resting the
## next bout) beside a day of the seven bouts a beaten list gives, and what a bout lost teaches. Then
## the whale in a team of five against the same team with each Wayfarer in its place.
func _jousts(runs: int, only: Array = []) -> void:
	print("== the Frying Pan Jousts: a team at %d, the rest %d; bouts won of 100, worst group / every group / best group, %d bouts a group" % [ENDS[0], ENDS[1], runs])
	var lost_taught := 0
	var lost := 0
	for difficulty: String in ["easy", "normal", "hard"]:
		for bot: String in ["naive", "thinker"]:
			if bot == "naive" and difficulty != "normal":
				continue
			for k: Dictionary in LillomonJousts.KNIGHTS:
				if not only.is_empty() and not only.has(k.id):
					continue
				var line := "   %-6s %-7s %-8s" % [difficulty, bot, k.id]
				for team: String in ["water", "rock", "lightning"]:
					var rates: Array = []
					for group: Array in groups(5, LillomonJousts.riders(k)):
						policy = bot
						var won := 0
						for run in runs:
							rng.seed = hash([k.id, team, group, run])
							var save := _jouster(team, difficulty)
							var before := learnt
							if _bout(save, k, group, 1.0):
								won += 1
							else:
								lost += 1
								lost_taught += learnt - before
						rates.append(won * 100.0 / runs)
					line += "  %s %3.0f /%3.0f /%3.0f" % [team, rates.min(), rates.reduce(func(sum: float, rate: float) -> float: return sum + rate, 0.0) / rates.size(), rates.max()]
				print(line)
	print("   a bout lost teaches %.0f experience on average (%d bouts lost)" % [lost_taught / maxf(1.0, lost), lost])
	if not only.is_empty():
		return
	print("== a sitting (every knight until beaten, the first riders that do not rest) and a day of a beaten list, on normal, thinker: experience of the whole team, coins, bouts")
	policy = "thinker"
	for team: String in ["water", "rock", "lightning"]:
		var sums := {"first": [0, 0, 0], "day": [0, 0, 0], "wild": [0, 0, 0]}
		for run in runs:
			rng.seed = hash(["sitting", team, run])
			var save := _jouster(team, "normal")
			for round: String in ["first", "day"]:
				var before := learnt
				LillomonJousts.rise(save)
				for k: Dictionary in LillomonJousts.KNIGHTS:
					for attempt in (30 if round == "first" else 1):
						sums[round][2] += 1
						var share := LillomonJousts.teaches(save, k)
						var coins := LillomonJousts.prize(save, k)
						if _bout(save, k, _next_riders(save, LillomonJousts.riders(k)), share):
							LillomonJousts.win(save, k, 0)
							sums[round][1] += coins
							break
				sums[round][0] += learnt - before
			var fresh := _jouster(team, "normal")
			var before_wild := learnt
			for fight in LillomonJousts.KNIGHTS.size():
				fresh.heal()
				_fight(fresh, [_foe("trashumon", 51)], true, false)
				sums.wild[2] += 1
			sums.wild[0] += learnt - before_wild
		print("   %-9s sitting: %6.0f exp %4.0f coins %4.1f bouts   a day after: %6.0f exp %3.0f coins %4.1f bouts   seven wild fights on the road at 51: %6.0f exp" % [team,
			float(sums.first[0]) / runs, float(sums.first[1]) / runs, float(sums.first[2]) / runs, float(sums.day[0]) / runs, float(sums.day[1]) / runs, float(sums.day[2]) / runs, float(sums.wild[0]) / runs])
	print("== the whale in a team of five and each Wayfarer in its place, at %d against the six Old Ones as the game rests the team, thinker on normal: visits won of 100 (how many of the six fall)" % LillomonMonster.MAX_LEVEL)
	for team: String in ["water", "rock", "lightning"]:
		var line := "   %-9s" % team
		for guest: String in [""] + LillomonJousts.GIVES + LillomonMaps.legends():
			var five: Array = CHALLENGERS[team].duplicate()
			if guest != "":
				five[-1] = [guest]
			var result := _visit("thinker", five, LillomonMonster.MAX_LEVEL, LillomonMaps.CHAMPION_LEVEL, "normal", LillomonMaps.OLD_ONES_REST, runs, "whale " + team)
			line += "  %s %3.0f (%.1f)" % [guest if guest != "" else "as it is", result[0] * 100.0 / runs, float(result[1]) / runs]
		print(line)


## The levels a careful player holds with nine stamps: the first of the team, and the rest.
const ARRIVES := [41, 37]


func _big_match(runs: int) -> void:
	print("== the Big Match: fights won of 100 by team and bot, %d fights each" % runs)
	for difficulty: String in ["easy", "normal", "hard"]:
		for level: int in [0, 38, 40, 42, 44]:
			var line := "   %-6s player at %s:" % [difficulty, str(level) if level > 0 else "arrival (%d, the rest %d)" % ARRIVES]
			for team: String in ["water", "rock", "lightning"]:
				for bot: String in ["naive", "thinker"]:
					policy = bot
					var won := 0
					for run in runs:
						rng.seed = hash([team, level, run])
						var save := LillomonSave.new()
						save.difficulty = difficulty
						save.stamps = ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]
						save.party = _challengers(CHALLENGERS[team], level if level > 0 else ARRIVES[1])
						if level == 0:
							save.party[0] = _challengers([CHALLENGERS[team][0]], ARRIVES[0])[0]
						save.give({LillomonItems.TORTILLA: 2, LillomonItems.BOCATA: 2})
						var foes: Array = Game.challenge_team(Game.BIG_MATCH, "pinzarro", save.stamps.size(), difficulty).map(
							func(member: Array) -> LillomonMonster: return Game.with_plan(_foe(member[0], member[1]), member[2]))
						won += int(_fight(save, foes, false, true))
					line += "  %s/%s %3.0f" % [team, bot, won * 100.0 / runs]
			print(line)


## The six at each of `levels` with a rest after every one, two and three of them, on normal and
## on easy: an ordinary team as it is and with the three legendaries, and the best team there is.
func _old_ones_rested(runs: int, levels: Array) -> void:
	print("== the six Old Ones with rests: visits won of 100 (how many of the six fall), a player at %d, %d visits each" % [LillomonMonster.MAX_LEVEL, runs])
	var legends: Array = LillomonMaps.legends().map(func(species: String) -> Array: return [species])
	for at: int in levels:
		for difficulty: String in ["normal", "easy", "hard"]:
			for rest: int in ([1, 2, 3, 6] if levels.size() < 2 else [LillomonMaps.OLD_ONES_REST]):
				var line := "   six at %d %-6s rest after %d:" % [at, difficulty, rest]
				for team: String in ["water", "rock", "lightning"]:
					for joined: bool in [false, true]:
						var party: Array = CHALLENGERS[team].slice(0, 2) + legends if joined else CHALLENGERS[team]
						var result := _visit("thinker", party, LillomonMonster.MAX_LEVEL, at, difficulty, rest, runs, team + str(joined))
						line += "  %s%s %3.0f" % [team, "+3" if joined else "", result[0] * 100.0 / runs]
				var best := _visit("cheese", CHALLENGERS.cheese, LillomonMonster.MAX_LEVEL, at, difficulty, rest, runs, "cheese")
				line += "  best %3.0f (%.1f)" % [best[0] * 100.0 / runs, float(best[1]) / runs]
				print(line)


## Each of CHALLENGERS, as it is and with the three legendaries in the place of its last three,
## against the six the champion keeps at home after the Last Stage.
func _old_ones(runs: int, tried: Array) -> void:
	print("== the six Old Ones: fights won of 100 and how many of the six fall, by bot (%d fights each)" % runs)
	var legends: Array = LillomonMaps.legends().map(func(species: String) -> Array: return [species])
	for at: int in tried:
		for team: String in CHALLENGERS:
			for joined: bool in [false, true]:
				var party: Array = CHALLENGERS[team].slice(0, 2) + legends if joined else CHALLENGERS[team]
				var line := "   the six at %d, level %d %-10s %-16s" % [at, LillomonMonster.MAX_LEVEL, team, "with the three" if joined else "as it is"]
				for bot: String in ["naive", "thinker", "cheese"]:
					var result := _challenge(bot, party, LillomonMonster.MAX_LEVEL, CHALLENGER_BAG, runs, team + str(joined), "", true, at)
					line += "  %s %5.1f (%.1f)" % [bot, result[0] * 100.0 / runs, float(result[1]) / runs]
				print(line)
	if not tried.is_empty():
		return
	for level: int in CHALLENGER_LEVELS:
		for team: String in CHALLENGERS:
			for joined: bool in [false, true]:
				var party: Array = CHALLENGERS[team].slice(0, 2) + legends if joined else CHALLENGERS[team]
				var line := "   level %d %-10s %-16s" % [level, team, "with the three" if joined else "as it is"]
				for bot: String in ["naive", "thinker", "cheese"]:
					var result := _challenge(bot, party, level, CHALLENGER_BAG, runs, team + str(joined), "", true)
					line += "  %s %5.1f (%.1f)" % [bot, result[0] * 100.0 / runs, float(result[1]) / runs]
				print(line)


## Each bot with each of CHALLENGERS against the champion's team, which is built and set up as
## the game does it: he has one way of fighting, whatever the difficulty of the game.
func _champion(runs: int) -> void:
	print("== champion: fights won of 100 and how many of his six fall, by bot (%d fights each)" % runs)
	for level: int in CHALLENGER_LEVELS:
		for team: String in CHALLENGERS:
			var line := "   level %d %-10s" % [level, team]
			for bot: String in POLICIES + ["cheese"]:
				var result := _challenge(bot, CHALLENGERS[team], level, CHALLENGER_BAG, runs, team)
				line += "  %s %5.1f (%.1f)" % [bot, result[0] * 100.0 / runs, float(result[1]) / runs]
			print(line)
		for bag: Array in [["an empty bag", {}], ["20 tortillas", CHEESE_BAG]]:
			var other := _challenge("cheese", CHALLENGERS.cheese, level, bag[1], runs, "cheese")
			print("   level %d cheese with %s  cheese %5.1f (%.1f)" % [level, bag[0], other[0] * 100.0 / runs, float(other[1]) / runs])


## The technique choices worth trying for `species` at `level`: its strongest, its usual, and its
## signature with each other hit and each technique that does no damage.
func _builds(species: String, level: int) -> Array:
	var m := LillomonMonster.new(species, level)
	var builds: Array = [[]]
	var own := LillomonTechniques.signature(species)
	var hits: Array = m.learnt().filter(func(t: String) -> bool: return LillomonTechniques.hits(t) and t != own)
	var others: Array = m.learnt().filter(func(t: String) -> bool: return not LillomonTechniques.hits(t))
	for a: String in hits:
		for b: String in others + hits:
			if a != b and own != "":
				builds.append([own, a, b])
			elif a < b:
				for c: String in others:
					builds.append([a, b, c])
	return builds


## Looks for the cheese bot's best team of five at the highest level, changing one creature or one
## choice of techniques at a time while that wins more, and prints it as CHALLENGERS writes it.
func _search(runs: int) -> void:
	var level: int = CHALLENGER_LEVELS[0]
	var team: Array = CHALLENGERS.cheese.duplicate(true)
	var best := _worth(_challenge("cheese", team, level, CHALLENGER_BAG, runs, "search"))
	var species: Array = LillomonBestiary.SPECIES.keys().filter(func(id: String) -> bool: return LillomonTechniques.signature(id) != "")
	var temperaments: Array = LillomonElements.TEMPERAMENTS.keys()
	for turn in 4:
		var better := false
		for slot in team.size():
			var tries: Array = []
			for id: String in species:
				if not team.any(func(member: Array) -> bool: return member[0] == id):
					tries.append([id, [], team[slot][2] if team[slot].size() > 2 else temperaments[0]])
			for build: Array in _builds(team[slot][0], level):
				tries.append([team[slot][0], build, team[slot][2] if team[slot].size() > 2 else temperaments[0]])
			for temper: String in temperaments:
				tries.append([team[slot][0], team[slot][1] if team[slot].size() > 1 else [], temper])
			for other in slot:
				tries.append(other)
			for tried: Variant in tries:
				var next := team.duplicate(true)
				if tried is int:
					next[slot] = team[tried]
					next[tried] = team[slot]
				else:
					next[slot] = tried
				var result := _challenge("cheese", next, level, CHALLENGER_BAG, runs, "search")
				if _worth(result) > best:
					best = _worth(result)
					team = next
					better = true
					print("   %d of %d, %d of his fallen: %s" % [result[0], runs, result[1], team])
		if not better:
			break
	print("== best found: %s" % [team])


## What a `_challenge` is worth to `_search`: fights won, then how many of his creatures fell.
func _worth(result: Array) -> int:
	return int(result[0]) * 10000 + int(result[1])


## The team that meets trainer `id` in a game begun with `starter`.
func _meets(starter: String, id: String) -> Array:
	var with: Array = WITH_FIRE.get(id, MEETS.get(id, []))
	var team: Array = [LillomonMonster.new(starter, with[0])]
	var behind: int = int(with[0]) - (int(with[2]) if with.size() > 2 else 1)
	for other: String in with[1]:
		team.append(LillomonMonster.new(LillomonBestiary.grown(other, behind), behind))
	return team


func _play(starter: String, difficulty: String) -> Dictionary:
	var save := LillomonSave.new()
	save.difficulty = difficulty
	save.party = [LillomonMonster.new(starter, 5)]
	var state := {"wild": 0, "lost": 0, "to": {}, "met": {}, "earned": Game.POCKET_MONEY, "vet": 0, "shop": 0}
	var gates := {}
	var first := [_foe(LillomonBestiary.rival_of(starter), 5 - LillomonBattle.RIVAL_HANDICAP)]
	if _fight(save, first, false, false):
		save.money += Game.prize_of(first)
		state.earned += Game.prize_of(first)
	save.heal()
	save.give(LillomonItems.FIRST_BAG)
	save.money += Game.POCKET_MONEY
	while save.captures < 1 and state.wild < 400:
		_wild(save, state, true)
	_gate(save, state, func() -> Array: return _team(TRAINERS[0], save, false), false, TRAINERS[0])
	while save.captures < LillomonSave.CAPTURES_FOR_RIVAL and state.wild < 400:
		_wild(save, state, true)
	save.keep(LillomonMonster.new(Game.MASCOT, Game.MASCOT_LEVEL))
	for id: String in TRAINERS.slice(1, REMATCH_AFTER):
		_gate(save, state, func() -> Array: return _team(id, save, false), false, id)
	gates["captures"] = _mark(save, state)
	_gate(save, state, func() -> Array: return _rival(starter, save), false, "rematch")
	gates["rematch"] = _mark(save, state)
	save.flags["sanfer"] = true
	for id: String in TRAINERS.slice(REMATCH_AFTER):
		_gate(save, state, func() -> Array: return _team(id, save, false), false, id)
	gates["apprentices"] = _mark(save, state)
	_gate(save, state, func() -> Array: return _team("hilaria", save, true), true, "hilaria")
	gates["leader"] = _mark(save, state)
	if under:
		save.stamps.append("pano")
		state["grass"] = [UNDER_MAP]
		for id: String in UNDER_TRAINERS:
			for i in UNDER_WALK:
				_wild(save, state, save.party.size() < 4)
			_gate(save, state, func() -> Array: return _team(id, save, false), false, id)
		save.flags["has_antifaz"] = true
		gates["under"] = _mark(save, state)
	if opening or under:
		gates["leader"]["to"] = state.to
		gates["leader"]["met"] = state.met
		return gates
	for stage: Dictionary in ROAD:
		save.stamps.append("pano" if save.stamps.is_empty() else str(ROAD[save.stamps.size() - 1].stamp))
		state["grass"] = stage.grass
		for i in int(stage.walk):
			_wild(save, state, save.party.size() < 4)
		for id: String in stage.trainers:
			if few and stage.get("beside", []).has(id):
				continue
			_gate(save, state, func() -> Array: return _team(id, save, false), false, id)
		_gate(save, state, func() -> Array: return _team(stage.leader, save, true), true, stage.leader)
		gates[stage.gate] = _mark(save, state)
		if second or save.stamps.size() >= stop_at:
			gates["leader"]["to"] = state.to
			gates["leader"]["met"] = state.met
			return gates
	for id: String in SQUARE:
		_gate(save, state, func() -> Array: return _team(id, save, false), false, id)
	_stage(save, state)
	gates["last stage"] = _mark(save, state)
	gates["leader"]["to"] = state.to
	gates["leader"]["met"] = state.met
	return gates


## The Last Stage: its fighters in a row with no vet between them, the team healed only by the one
## who heals. A loss counts against whoever won it and starts the row again, after three wild fights.
func _stage(save: LillomonSave, state: Dictionary) -> void:
	var row: Array = LillomonMaps.stage_fighters()
	var heals := {}
	for map: String in LillomonMaps.MAPS:
		for person: Dictionary in LillomonMaps.MAPS[map].npcs:
			if person.get("heals", false):
				heals[person.id] = true
	for attempt in 60:
		save.heal()
		var through := true
		for id: String in row:
			if not state.met.has(id):
				state.met[id] = [save.party[0].level, save.party.size()]
			var team := _team(id, save, true)
			if not _fight(save, team, false, true):
				state.lost += 1
				state.to[id] = int(state.to.get(id, 0)) + 1
				through = false
				break
			var prize: int = Game.prize_of(team)
			save.money += prize
			state.earned += prize
			if heals.has(id):
				save.heal()
		if through:
			return
		save.heal()
		for i in 3:
			_wild(save, state, false)


func _rival(starter: String, save: LillomonSave) -> Array:
	return Game.rival_second(starter, save.best_level()).map(func(member: Array) -> LillomonMonster: return _foe(member[0], member[1]))


func _mark(save: LillomonSave, state: Dictionary) -> Dictionary:
	state.vet = spent_vet
	state.shop = spent_shop
	var rest := 0.0
	for i in range(1, save.party.size()):
		rest += save.party[i].level
	return {"wild": state.wild, "lost": state.lost, "money": save.money, "earned": state.earned, "vet": spent_vet, "shop": spent_shop, "lead": save.party[0].level,
		"rest": rest / maxf(1.0, save.party.size() - 1.0), "team": save.party.size()}


func _team(id: String, save: LillomonSave, leader: bool) -> Array:
	var team: Array = []
	var pays := 1.0
	for map: String in LillomonMaps.MAPS:
		for person: Dictionary in LillomonMaps.MAPS[map].get("npcs", []):
			if person.id == id:
				pays = person.get("pays", 1.0)
				team = Game.challenge_team(person, LillomonBestiary.base_of(save.party[0].species), save.stamps.size(), save.difficulty)
	return team.map(func(member: Array) -> LillomonMonster:
		var foe: LillomonMonster = Game.with_plan(_foe(member[0], member[1]), member[2])
		foe.pays = pays
		return foe)


## Fights the team `foes` builds until it is beaten, with the vet and three wild fights after each loss.
func _gate(save: LillomonSave, state: Dictionary, foes: Callable, leader: bool, who: String) -> void:
	state.met[who] = [save.party[0].level, save.party.size()]
	for attempt in 60:
		_rest(save)
		var team: Array = foes.call()
		if _fight(save, team, false, leader):
			var prize: int = Game.prize_of(team)
			save.money += prize
			state.earned += prize
			return
		state.lost += 1
		state.to[who] = int(state.to.get(who, 0)) + 1
		save.heal()
		for i in 3:
			_wild(save, state, false)


func _wild(save: LillomonSave, state: Dictionary, catching: bool) -> void:
	_rest(save)
	var grass: Array = state.get("grass", GRASS)
	var map: String = grass[rng.randi() % grass.size()]
	var around: Array = LillomonMaps.pool(map, 12)
	var levels: Array = LillomonMaps.MAPS[map].levels
	var level := clampi(rng.randi_range(levels[0], levels[1]), 2, maxi(2, save.best_level() - 1))
	state.wild += 1
	_fight(save, [_foe(around[rng.randi() % around.size()], level)], true, false, catching)


func _rest(save: LillomonSave) -> void:
	if careless:
		return
	if save.party.any(func(m: LillomonMonster) -> bool: return m.hp < m.max_hp() / 2):
		spent_vet += save.pay(Game.VET_FEE)
		save.heal()
	if save.money >= 60 and int(save.bag.get(LillomonItems.PIPAS, 0)) < 2:
		if save.buy(LillomonItems.PIPAS):
			spent_shop += LillomonItems.PRICES[LillomonItems.PIPAS]
	if policy != "naive" and save.flags.get("sanfer", false) and int(save.bag.get(LillomonItems.TORTILLA, 0)) < 2:
		if save.buy(LillomonItems.TORTILLA):
			spent_shop += LillomonItems.PRICES[LillomonItems.TORTILLA]


func _foe(species: String, level: int) -> LillomonMonster:
	var m := LillomonMonster.new(species, level)
	m.temperament = LillomonElements.TEMPERAMENTS.keys()[rng.randi() % LillomonElements.TEMPERAMENTS.size()]
	return m


## Gives `m` the newest support technique it has learnt, and keeps doing so as it grows: a mark for
## a double hit beside its two main hits, any other in the place of its second hit, beside the
## technique it uses on the figures; one whose techniques were chosen for it is left alone.
func _with_support(m: LillomonMonster) -> void:
	if _built.has(m.get_instance_id()):
		m.chosen = []
	var known := m.learnt()
	var marks: Array = known.filter(LillomonTechniques.is_support)
	if not m.chosen.is_empty() or marks.is_empty() or m.techniques().any(LillomonTechniques.is_support):
		return
	var mains: Array = m.techniques().filter(LillomonMonster._main_hit)
	# The one that doubles a hit, else the mark one of its own hits reacts with, else the newest.
	var carried: String = marks[-1]
	for mark: String in marks:
		if mains.any(func(t: String) -> bool: return LillomonTechniques.reacts(LillomonTechniques.element(t), LillomonTechniques.FAMILIES[mark].state)):
			carried = mark
	if marks.has("fichar"):
		carried = "fichar"
	var kit: Array = [carried]
	if LillomonTechniques.FAMILIES[carried].state == "fichado":
		kit += mains.slice(0, LillomonTechniques.KNOWN - 1)
	else:
		var own: Array = mains.filter(func(t: String) -> bool: return m.elements().has(LillomonTechniques.element(t)))
		for t: String in mains:
			if kit.size() < 2 and LillomonTechniques.reacts(LillomonTechniques.element(t), LillomonTechniques.FAMILIES[carried].state):
				kit.append(t)
		if not kit.has(own[-1] if not own.is_empty() else mains[-1]):
			kit.append(own[-1] if not own.is_empty() else mains[-1])
		for t: String in m.techniques().filter(func(t: String) -> bool: return not LillomonTechniques.hits(t)) + mains:
			if kit.size() < LillomonTechniques.KNOWN and not kit.has(t):
				kit.append(t)
	m.choose(known.filter(func(t: String) -> bool: return kit.has(t)))
	_built[m.get_instance_id()] = true


func _fight(save: LillomonSave, foes: Array, wild: bool, leader: bool, catching := false, champion := false) -> bool:
	if policy == "builder":
		for m: LillomonMonster in save.party:
			_with_support(m)
	var battle := LillomonBattle.new(save.party, foes, wild, rng.randi(), save.bag)
	battle.mask = masked or save.flags.get("has_antifaz", false)
	battle.in_hour = LillomonElements.TEMPERAMENTS.keys()[rng.randi() % LillomonElements.TEMPERAMENTS.size()]
	battle.turn_limit = limit
	battle.teaches = lessons
	if wild:
		battle.fed = save.fed(foes[0].species)
	if champion:
		battle.set_up("hard", true)
	else:
		battle.set_up(save.difficulty, leader, save.stamps.size())
	if rushed:
		battle.start_rush()
	battle.carries = carries
	battle.raise_foe(raised)
	fights += 1
	for turn in 400:
		if battle.over():
			break
		turns += 1
		if battle.yielded != null:
			var treat := catching and save.party.size() < LillomonSave.PARTY_MAX and int(save.bag.get(LillomonItems.PIPAS, 0)) > 0
			battle.turn(LillomonBattle.ITEM + LillomonItems.PIPAS if treat else LillomonBattle.LEAVE)
		elif battle.must_switch:
			battle.turn(LillomonBattle.SWITCH + str(save.party.find(_next_up(battle, save))))
		else:
			for e: Dictionary in battle.turn(_choice(battle, save)):
				var what := "%s %s" % [e.get("who", ""), e.type if e.type != "technique" else ("hit" if LillomonTechniques.hits(e.technique) else "figures")]
				made_of[what] = int(made_of.get(what, 0)) + 1
				if e.type == "next" and e.has("fallen"):
					for share: Array in battle.rewards(e.fallen):
						share[0].gain(share[1])
						learnt += int(share[1])
					battle.paid.append(e.fallen)
	var won := battle.won()
	last_turns = battle.turns
	if won:
		for share: Array in battle.rewards():
			share[0].gain(share[1])
			learnt += int(share[1])
	if battle.refused:
		save.feed(foes[0].species)
	if battle.caught != null:
		save.captures += 1
		if not save.caught.has(battle.caught.species):
			save.give({LillomonItems.BOCATA: 1})
		save.keep(battle.caught)
		save.note_owned()
	elif wild and won and rng.randi() % Game.BASKET_ONE_IN == 0:
		save.give({LillomonItems.PIPAS: 1})
	battle.finish()
	if save.worn_out() and not carries:
		save.heal()
	return won


func _next_up(battle: LillomonBattle, save: LillomonSave) -> LillomonMonster:
	if policy == "naive":
		return LillomonBattle._first_up(save.party)
	return _answer(battle, save, null)


## The standing creature of the party that stands best before the foe, leaving out `but`: the one
## it endangers least, then the one that hurts it most.
func _answer(battle: LillomonBattle, save: LillomonSave, but: LillomonMonster) -> LillomonMonster:
	var best: LillomonMonster = null
	var most := -9999.0
	for m: LillomonMonster in save.party:
		if m == but or m.fainted():
			continue
		var hit := LillomonBattle.best_choice(m, battle.foe)
		var hurts := 0.0 if hit == LillomonTechniques.REST else float(LillomonBattle.damage(m, battle.foe, hit, 1.0, LillomonBattle.best_rank(m, hit))) / battle.foe.max_hp()
		var score := hurts - LillomonBattle._danger(battle.foe, m) + float(m.hp) / m.max_hp()
		if score > most:
			most = score
			best = m
	return best


## A technique `mine` can use now that lowers what a rush raised of `foe` and is still raised, the
## speed before the attack. "" when it has none.
func _lowers(mine: LillomonMonster, foe: LillomonMonster) -> String:
	for stat: String in ["speed", "attack"]:
		if int(foe.stages.get(stat, 0)) <= 0:
			continue
		for t: String in mine.techniques():
			var family: Dictionary = LillomonTechniques.FAMILIES.get(t, {})
			if family.get("stat", "") == stat and int(family.get("by", 0)) < 0 and family.get("on", "") == "foe" and LillomonBattle.can_use(mine, t):
				return t
	return ""


## What the bot takes the foe to be about to do: what a leader has called (a rest when it is no
## technique), else its hardest hit.
func _their_move(battle: LillomonBattle) -> String:
	if battle.calls and battle.called != "":
		return battle.called if LillomonTechniques.FAMILIES.has(battle.called) and LillomonBattle.can_use(battle.foe, battle.called) else LillomonTechniques.REST
	return LillomonBattle.best_choice(battle.foe, battle.mine)


func _choice(battle: LillomonBattle, save: LillomonSave) -> String:
	var mine := battle.mine
	var foe := battle.foe
	if careless and rng.randi() % 3 == 0:
		var usable: Array = mine.techniques().filter(func(t: String) -> bool: return LillomonBattle.can_use(mine, t))
		if not usable.is_empty():
			return usable[rng.randi() % usable.size()]
	if policy == "naive":
		return LillomonBattle.best_choice(mine, foe)
	if policy == "lowerer" or policy == "lowers_once":
		var lowering := _lowers(mine, foe) if battle.rush and (policy == "lowerer" or battle.turns == 0) else ""
		if lowering != "":
			return lowering
		var mine_is := policy
		policy = "thinker"
		var thought := _choice(battle, save)
		policy = mine_is
		return thought
	if policy == "cheese":
		return _cheese(battle, save)
	var theirs := _their_move(battle)
	var coming := 0 if theirs == LillomonTechniques.REST else LillomonBattle.damage(foe, mine, theirs, 1.0, LillomonBattle.best_rank(foe, theirs))
	# The cheapest strength that finishes the foe, when one does.
	for t: String in mine.techniques():
		if not LillomonTechniques.hits(t) or LillomonTechniques.accuracy(t) < 100:
			continue
		for r in LillomonBattle.best_rank(mine, t) + 1:
			if LillomonBattle.damage(mine, foe, t, 0.85, r) >= foe.hp:
				return LillomonBattle.at(t, r)
	var mark := _sure_mark(battle, coming)
	if policy == "rester" and not mine.primed:
		return LillomonTechniques.REST
	# A leader that has called a turn with no hit in it gives a rest for nothing.
	if battle.calls and coming == 0 and not mine.primed and mine.aliento * 2 < mine.max_aliento():
		return LillomonTechniques.REST
	if LillomonBattle._danger(foe, mine) > 0 and mine.stages.is_empty() and not battle.held_in():
		var other := _answer(battle, save, mine)
		if other != null and LillomonBattle._danger(foe, other) <= 0 and other.hp > other.max_hp() / 2:
			return LillomonBattle.SWITCH + str(save.party.find(other))
	if mine.hp <= mine.max_hp() * 0.35:
		for item: String in [LillomonItems.TORTILLA, LillomonItems.BOCATA]:
			if coming < mine.hp + LillomonItems.heals(item, mine) and int(save.bag.get(item, 0)) > 0:
				return LillomonBattle.ITEM + item
	if mine.hp > mine.max_hp() * 0.6 and coming * 3 < mine.hp:
		for t: String in mine.techniques():
			var family: Dictionary = LillomonTechniques.FAMILIES[t]
			if LillomonTechniques.hits(t) or not family.has("stat") or not LillomonBattle.can_use(mine, t):
				continue
			var on_self: bool = family.get("on", "foe") == "self"
			var now := int((mine if on_self else foe).stages.get(family.stat, 0))
			if (on_self and now < 1) or (not on_self and now > -1):
				return t
	if mark != "":
		return mark
	var hit := LillomonBattle.best_choice(mine, foe)
	if hit == LillomonTechniques.REST:
		return hit
	# The strength that takes the fewest turns to finish the foe, and the cheapest of those.
	var top := LillomonBattle.best_rank(mine, hit)
	var pick := top
	var needed := ceili(float(foe.hp) / maxi(1, LillomonBattle.damage(mine, foe, hit, 0.9, top)))
	for r in range(top - 1, -1, -1):
		if ceili(float(foe.hp) / maxi(1, LillomonBattle.damage(mine, foe, hit, 0.9, r))) <= needed:
			pick = r
	return LillomonBattle.at(hit, pick)


## The support technique worth a turn now, "" for none: the foe has not been marked in this
## fight, its hit would not fell `mine`, no rest's boost would go on a soft hit, and the state
## pays for the turn it costs: a mark for a double hit, whenever one hit would not fell the foe and there is breath for both.
func _sure_mark(battle: LillomonBattle, coming: int) -> String:
	var mine := battle.mine
	var foe := battle.foe
	if not MARKERS.has(policy) or mine.primed or coming >= mine.hp:
		return ""
	var hit := LillomonBattle.best_choice(mine, foe)
	var blow := 0 if hit == LillomonTechniques.REST else LillomonBattle.damage(mine, foe, hit, 0.9, LillomonBattle.best_rank(mine, hit))
	var turns := 9 if blow <= 0 else ceili(float(foe.hp) / blow)
	var theirs := LillomonBattle.best_choice(foe, mine)
	for t: String in mine.techniques():
		if not LillomonBattle.marks(mine, t, foe):
			continue
		var pays := false
		match str(LillomonTechniques.FAMILIES[t].state):
			"quemado", "enredado":
				pays = turns >= 3
			"empapado":
				pays = turns >= 2 and foe.fighting("speed") > mine.fighting("speed")
			"sofocado":
				pays = turns >= 3 and theirs != LillomonTechniques.REST and foe.aliento < 2 * LillomonBattle.cost(foe, theirs, LillomonBattle.best_rank(foe, theirs))
			"asustado":
				pays = turns >= 2 and theirs != LillomonTechniques.REST and LillomonBattle.best_rank(foe, theirs) == foe.rank()
			"deslumbrado":
				pays = turns >= 2 and LillomonBattle._danger(foe, mine) > 0
			"despeinado":
				pays = turns >= 3 and ["fuelle", "caparazon", "caracter"].has(foe.don())
			"acorralado":
				pays = turns >= 2 and battle.smart and LillomonBattle._danger(mine, foe) > 0 and battle.foes.filter(func(m: LillomonMonster) -> bool: return not m.fainted()).size() > 1
			"abollado":
				pays = turns >= 2 and (int(foe.stages.get("defence", 0)) > 0 or theirs == LillomonTechniques.REST)
			"aturdido":
				pays = turns >= 2 and coming * foe.max_hp() > blow * mine.max_hp()
			"fichado":
				pays = blow > 0 and turns >= 2 and mine.aliento >= LillomonBattle.cost(mine, t, 0) + LillomonBattle.cost(mine, hit, 0)
		# Any mark pays when the hit that follows it reacts with the state it leaves.
		var state: String = LillomonTechniques.FAMILIES[t].state
		if turns >= 3 and hit != LillomonTechniques.REST and LillomonTechniques.reacts(LillomonTechniques.element(hit), state):
			pays = true
		if pays:
			return t
	return ""


## The strongest play the rules allow, for the champion: the creature that answers his, whatever
## it costs to bring it out; food before a hit that would fell it; his figures lowered and its own
## raised while it is safe; a rest for the boost when his hit is light or its breath is short; and
## then its hardest hit.
func _cheese(battle: LillomonBattle, save: LillomonSave) -> String:
	var mine := battle.mine
	var foe := battle.foe
	var theirs := _their_move(battle)
	var coming := 0 if theirs == LillomonTechniques.REST else LillomonBattle.damage(foe, mine, theirs, 1.0, LillomonBattle.best_rank(foe, theirs))
	var boost := LillomonTechniques.REST_BOOST if mine.primed else 1.0
	for t: String in mine.techniques():
		if not LillomonTechniques.hits(t) or LillomonTechniques.accuracy(t) < 100:
			continue
		for r in LillomonBattle.best_rank(mine, t) + 1:
			if LillomonBattle.damage(mine, foe, t, 0.85, r) * boost >= foe.hp:
				return LillomonBattle.at(t, r)
	var other := _answer(battle, save, mine)
	if other != null and not mine.primed and not battle.held_in() and LillomonBattle._danger(foe, mine) > LillomonBattle._danger(foe, other) and other.hp > other.max_hp() / 2:
		return LillomonBattle.SWITCH + str(save.party.find(other))
	if coming >= mine.hp:
		for item: String in [LillomonItems.TORTILLA, LillomonItems.BOCATA]:
			if int(save.bag.get(item, 0)) > 0 and coming < mine.hp + LillomonItems.heals(item, mine):
				return LillomonBattle.ITEM + item
	var mark := _sure_mark(battle, coming)
	if mark != "":
		return mark
	if coming * 3 < mine.hp:
		for t: String in mine.techniques():
			var family: Dictionary = LillomonTechniques.FAMILIES[t]
			if LillomonTechniques.hits(t) or not family.has("stat") or not LillomonBattle.can_use(mine, t):
				continue
			var on_self: bool = family.get("on", "foe") == "self"
			var now := int((mine if on_self else foe).stages.get(family.stat, 0))
			if (on_self and now < 2) or (not on_self and now > -2):
				return t
	var hit := LillomonBattle.best_choice(mine, foe)
	if hit == LillomonTechniques.REST:
		return hit
	if not mine.primed and coming * LillomonTechniques.REST_COVER * 4 < mine.hp \
			and LillomonBattle.best_rank(mine, hit) < mine.rank():
		return LillomonTechniques.REST
	return hit


## Audit: each starter against each trainer, the rematch and the leader at the team a player has there, on every difficulty.
func _audit(only: Array) -> void:
	var order: Array = TRAINERS.slice(0, REMATCH_AFTER) + ["rematch"] + TRAINERS.slice(REMATCH_AFTER) + ["hilaria"] + WITH_FIRE.keys()
	for difficulty: String in ["easy", "normal", "hard"].filter(func(d: String) -> bool: return only.is_empty() or only.has(d) or not only.any(func(a: String) -> bool: return LillomonBattle.DIFFICULTY.has(a))):
		print("== audit duels, %s: by starter, naive then thinker: fights won of 100 (mean turns)" % difficulty)
		for id: String in order.filter(func(i: String) -> bool: return not only.any(func(a: String) -> bool: return order.has(a)) or only.has(i)):
			var line := "   %-16s" % id
			for starter: String in LillomonBestiary.STARTERS:
				line += "  %s" % starter
				for bot: String in ["naive", "thinker"]:
					policy = bot
					var won := 0
					turns = 0
					fights = 0
					for run in 200:
						rng.seed = hash([id, run, difficulty])
						var save := LillomonSave.new()
						save.difficulty = difficulty
						save.party = _meets(starter, id)
						save.give({LillomonItems.BOCATA: 1})
						var team: Array
						if id == "rematch":
							team = _rival(starter, save)
						else:
							team = _team(id.get_slice("+", 0), save, id.begins_with("hilaria"))
						if _fight(save, team, false, id.begins_with("hilaria")):
							won += 1
					line += " %3d (%.1ft)" % [roundi(won / 2.0), float(turns) / fights]
					if only.has("turns"):
						var parts := ""
						for what: String in made_of:
							parts += "  %s %.1f" % [what, float(made_of[what]) / fights]
						print("      %s %s %s, a fight:%s" % [id, starter, bot, parts])
						made_of.clear()
			print(line)
	print("== leader team by difficulty")
	for difficulty: String in ["easy", "normal", "hard"]:
		print("   %s %s" % [difficulty, str(LillomonMaps.leader_team(LillomonMaps.npc("realsitio", "hilaria").team, 0, LillomonBattle.DIFFICULTY[difficulty].leader))])
	print("== level curve: xp to leave each level, and wild fights of the same level that takes (fought alone)")
	var line := "  "
	for level in range(3, 21):
		var m := LillomonMonster.new("cangrillo", level)
		var need := m.xp_to_next()
		line += " L%d:%d(%.1f)" % [level, need, float(need) / LillomonBattle.reward(m)]
	print(line)
	print("== gross coins a game can earn")
	var total: int = Game.POCKET_MONEY
	print("   pocket money %d" % Game.POCKET_MONEY)
	for fight: Array in [["the rival, first", [[LillomonBestiary.STARTERS[0], 5 - LillomonBattle.RIVAL_HANDICAP]]], ["the rival, second (at most)", Game.rival_second(LillomonBestiary.STARTERS[0], 99)]]:
		var pays: int = Game.PRIZE_PER_LEVEL * int(fight[1][-1][1])
		total += pays
		print("   %-27s pays %3d  running %3d" % [fight[0], pays, total])
	for id: String in TRAINERS + ["hilaria"]:
		var top := 0
		for map: String in LillomonMaps.MAPS:
			for person: Dictionary in LillomonMaps.MAPS[map].npcs:
				if person.id == id:
					var team: Array = person.team if id != "hilaria" else LillomonMaps.leader_team(person.team, 0, 0)
					for member: Array in team:
						top = maxi(top, int(member[1]))
		total += Game.PRIZE_PER_LEVEL * top
		print("   %-14s top lv %2d  pays %3d  running %3d" % [id, top, Game.PRIZE_PER_LEVEL * top, total])
	print("   prices %s  vet %d" % [str(LillomonItems.PRICES), Game.VET_FEE])
	print("== people: who has something to say (sayings x lines, es)")
	var texts := LillomonTexts.for_language("es")
	for map: String in LillomonMaps.MAPS:
		for person: Dictionary in LillomonMaps.MAPS[map].npcs:
			var key: String = person.get("says", person.id)
			var count := 0
			var all := 0
			if not texts.lines(key).is_empty():
				count = 1
				all = texts.lines(key).size()
				while not texts.lines("%s_%d" % [key, count + 1]).is_empty():
					count += 1
					all += texts.lines("%s_%d" % [key, count]).size()
			var role := "trainer" if person.has("team") else ("vet" if person.get("vet", false) else ("shop" if person.has("shop") else "talk"))
			print("   %-11s %-18s actor %-8s %-7s sayings %d lines %d  after:%d lost:%d" % [map, person.id, person.actor, role, count, all,
				texts.lines(person.id + "_after").size(), texts.lines(person.id + "_lost").size()])
