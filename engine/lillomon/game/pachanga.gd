## The Pachanga on the sand of Alovera's beach: the eight friends come one after another, each with one
## creature of theirs, against the same team of the player's. A round is one fight with each, with no
## rest between; after it the team rests and another begins, harder. It ends when the team falls or the
## player stops after a round. Only the record and the most rounds finished in a run are kept.
class_name LillomonPachanga
extends RefCounted

const MAP := "alovera"
const REFEREE := "peajero_playa"
## The picture behind its fights.
const SCENE := "playa"
## The start of the ids of the friends while they stand on the sand.
const PERSON := "pachanga_"
## Where the eight stand, in the order of FRIENDS, and the tile the screen looks at while it is played.
const STANDS := [Vector2i(30, 27), Vector2i(31, 27), Vector2i(32, 27), Vector2i(27, 28), Vector2i(28, 28), Vector2i(30, 28), Vector2i(32, 28), Vector2i(27, 29)]

## friend -> {name (the text name_<name>), actor, face (their portrait), figure (who stands behind the
## creature in a fight), team and, for one, old: [species, temperament, the three techniques]}. One of
## the three may be a master's (LillomonDojos). `old` are brought from the round whose rule says so.
const FRIENDS := {
	"javi": {"name": "javi", "actor": "javi", "face": "javi", "figure": "javi", "team": [
		["tumbon", "siestero", ["reposapies", "savia", "guardia"]],
		["mangaviento", "madrugador", ["cernida", "bolardazo", "buche"]],
		["vencejet", "madrugador", ["rasante", "calambre", "buche"]],
		["campanaria", "madrugador", ["campanada", "intermitente", "calambre"]]]},
	"ruben": {"name": "primo_ruben", "actor": "primo_ruben", "face": "primo_ruben", "figure": "primos", "team": [
		["relampardal", "madrugador", ["tormenton", "rafaga", "pinza"]],
		["galletin", "siestero", ["mojadadoble", "intermitente", "savia"]],
		["bafleton", "siestero", ["acople", "susto", "polvareda"]]]},
	"fabio": {"name": "primo_fabio", "actor": "primo_fabio", "face": "primo_fabio", "figure": "primos", "team": [
		["urracero", "madrugador", ["rapina", "rafaga", "timbrazo"]],
		["cubitin", "madrugador", ["chispazogas", "susto", "savia"]],
		["bafleton", "siestero", ["acople", "susto", "soplido"]]]},
	"luisin": {"name": "luisin", "actor": "luisin", "face": "luisin", "figure": "luisin", "team": [
		["acequion", "siestero", ["riada", "chatarrazo", "savia"]],
		["hornazo", "madrugador", ["hornada", "bolardazo", "savia"]],
		["cardonal", "siestero", ["cardazo", "bachazo", "buche"]]],
		"old": [
		["cortadon", "siestero", ["despene", "rafaga", "brio"]],
		["teselonte", "siestero", ["mosaico", "bolardazo", "guardia"]],
		["alcarrion", "madrugador", ["cristalazo", "intermitente", "brio"]],
		["avutarca", "madrugador", ["pavoneo", "bachazo", "brio"]],
		["martinebla", "madrugador", ["neblinazo", "susto", "brio"]],
		["sietelomas", "siestero", ["horapunta", "susto", "brio"]]]},
	"diego": {"name": "negociante", "actor": "diego", "face": "diego", "figure": "diego", "team": [
		["pelotazo", "madrugador", ["chilena", "bachazo", "timbrazo"]],
		["garrapinon", "siestero", ["caramelazo", "pelusilla", "polvareda"]],
		["mapachorro", "siestero", ["mangazo", "bachazo", "savia"]],
		["extravion", "siestero", ["facturazo", "quitamiedos", "savia"]]]},
	"manu": {"name": "manu", "actor": "manu", "face": "manu", "figure": "manu", "team": [
		["relaton", "madrugador", ["golcantado", "rafaga", "pinza"]],
		["pregonal", "madrugador", ["pregon", "rafaga", "buche"]],
		["verbenal", "trasnochador", ["verbenazo", "rafaga", "pinza"]],
		["sedalia", "siestero", ["urdimbre", "portazo", "polvareda"]],
		["radiogrillo", "madrugador", ["interferencia", "quitamiedos", "soplido"]]]},
	"alberto": {"name": "alberto", "actor": "alberto", "face": "alberto", "figure": "alberto", "team": [
		["derrapon", "madrugador", ["aceleron", "quitamiedos", "savia"]],
		["bidoncol", "siestero", ["bidonazo", "bolardazo", "savia"]],
		["retrason", "siestero", ["retrasoindefinido", "quitamiedos", "buche"]],
		["paradon", "siestero", ["horamuerta", "bachazo", "savia"]],
		["adelanton", "madrugador", ["antesdehora", "quitamiedos", "soplido"]]]},
	"pablo": {"name": "pablo", "actor": "pablo", "face": "pablo", "figure": "pablo", "team": [
		["encajon", "siestero", ["piezasuelta", "intermitente", "savia"]],
		["pretorion", "siestero", ["formacion", "quitamiedos", "savia"]],
		["olivarro", "siestero", ["vareo", "bolardazo", "buche"]]]},
}
const ROUND := 8

## What each round is played by, the last one holding for every round after it: `fits` whether each
## friend picks the creature best matched against those of the player's still standing, `smart` whether
## they play as a leader does, `raised` the figures theirs starts with raised and by how many stages,
## `old` whether one of the Old Ones may come.
const ROUNDS := [
	{"fits": false, "smart": false, "raised": {}, "old": false},
	{"fits": true, "smart": true, "raised": {}, "old": false},
	{"fits": true, "smart": true, "raised": {"attack": 1}, "old": true},
	{"fits": true, "smart": true, "raised": {"attack": 1, "defence": 1}, "old": true},
]

## The flags kept: the most fights won in a run, and the most rounds finished in one.
const RECORD := "pachanga_record"
const FINISHED := "pachanga_rounds"
## The rounds finished in one run that the pennant and the photo are for.
const PENNANT_AT := 1
const PHOTO_AT := 3


## The rule of round `n`, counted from 1.
static func rule(n: int) -> Dictionary:
	return ROUNDS[clampi(n, 1, ROUNDS.size()) - 1]


## The friends in the order they come this round.
static func order(rng: RandomNumberGenerator) -> Array:
	var left: Array = FRIENDS.keys()
	var out: Array = []
	while not left.is_empty():
		out.append(left.pop_at(rng.randi() % left.size()))
	return out


## What `friend` brings to round `n` against `team`, one of FRIENDS' rows: none of those in `out`, brought
## by others this round, and another than those they `spent` in this run while they have one. An Old One
## comes only to a player who has `seen` it.
static func brings(friend: String, n: int, spent: Array, out: Array, team: Array, seen: Array, rng: RandomNumberGenerator) -> Array:
	var by := rule(n)
	var free := func(m: Array) -> bool: return not out.has(m[0])
	var fresh := func(m: Array) -> bool: return not spent.has(m[0])
	var own: Array = FRIENDS[friend].team.filter(free)
	var can: Array = own.filter(fresh)
	if by.old:
		var old: Array = FRIENDS[friend].get("old", []).filter(func(m: Array) -> bool: return seen.has(m[0]) and fresh.call(m))
		can = old if not old.is_empty() else can
	if can.is_empty():
		can = own
	if not by.fits:
		return can[rng.randi() % can.size()]
	var up: Array = team.filter(func(m: LillomonMonster) -> bool: return not m.fainted())
	var best: Array = can[0]
	var most := -999
	for member: Array in can:
		var it := made(member)
		var score := 0
		for m: LillomonMonster in up:
			score += LillomonBattle.matched(it, m)
		if score > most:
			most = score
			best = member
	return best


## The creature a row of FRIENDS writes, at the highest level, taught what it would not learn.
static func made(member: Array) -> LillomonMonster:
	var m := LillomonMonster.new(member[0], LillomonMonster.MAX_LEVEL)
	m.temperament = member[1]
	for t: String in member[2]:
		if LillomonDojos.can_learn(m, t):
			m.taught = t
	m.choose(member[2])
	return m


static func record(save: LillomonSave) -> int:
	return int(save.flags.get(RECORD, 0))


static func rounds(save: LillomonSave) -> int:
	return int(save.flags.get(FINISHED, 0))


static func pennant(save: LillomonSave) -> bool:
	return rounds(save) >= PENNANT_AT


## True once the photo is earned, and the pennant is the golden one.
static func golden(save: LillomonSave) -> bool:
	return rounds(save) >= PHOTO_AT


## Notes `streak` fights won in a run. True when with it a round is finished that never had been.
static func note(save: LillomonSave, streak: int) -> bool:
	save.flags[RECORD] = maxi(record(save), streak)
	var done := streak / ROUND
	if done <= rounds(save):
		return false
	save.flags[FINISHED] = done
	return true
