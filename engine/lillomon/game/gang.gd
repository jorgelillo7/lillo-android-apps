## The special trainers as they come back once the Lillostela is won: teams of six, each star in
## its last form with its own technique, and two plans for it, of which each fight brings one.
class_name LillomonGang
extends RefCounted

## id -> the team as written, weakest first and the star last: [species, level, first plan, second plan].
const BACK := {
	"gabriel": [["anadon", 44], ["barbazo", 45], ["charquin", 45], ["libelulon", 46, ["descarga", "chorro", "amago"], ["buche", "calambre", "rociada"]],
		["bocarriega", 47, ["buche", "chatarrazo", "rociada"], ["chorro", "limadura", "zancadilla"]],
		["acequion", 48, ["riada", "rociada", "guardia"], ["riada", "chatarrazo", "brio"]]],
	"adela": [["raposal", 44], ["espadanon", 45], ["trashumon", 45], ["sisonazo", 46, ["pedorreta", "pincho", "despeine"], ["rafaga", "savia", "amago"]],
		["atardecin", 47, ["fogonazo", "contraluz", "amago"], ["chamusquina", "clarear", "destello"]],
		["pattyreina", 48, ["trebolada", "contraluz", "amago"], ["trebolada", "clarear", "enredo"]]],
	"bruno": [["somierana", 44], ["trasnochon", 45], ["miliarin", 45], ["graveron", 46, ["pedrada", "chorro", "guardia"], ["parapeto", "buche", "polvareda"]],
		["rosayeso", 47, ["pedrada", "destello", "guardia"], ["parapeto", "contraluz", "brio"]],
		["murallon", 48, ["derrumbe", "fichar", "guardia"], ["derrumbe", "polvareda", "brio"]]],
	"emma": [["tiovivon", 44], ["farolera", 45], ["urracero", 45], ["abejarrayo", 46, ["avispero", "lodazo", "zancadilla"], ["descarga", "polvareda", "amago"]],
		["bafleton", 47, ["descarga", "susto", "brio"], ["coco", "calambre", "amago"]],
		["relampardal", 48, ["tormenton", "calambre", "fichar"], ["tormenton", "soplido", "brio"]]],
	"amaya": [["tejagato", 44], ["vencejet", 45], ["incunablo", 45], ["estelilla", 46, ["contraluz", "rafaga", "amago"], ["clarear", "despeine", "soplido"]],
		["navileon", 47, ["contraluz", "destello", "guardia"], ["clarear", "mordisco", "brio"]],
		["campanaria", 48, ["campanada", "calambre", "zancadilla"], ["campanada", "destello", "brio"]]],
	"ruben": [["tortillin", 44], ["castanazo", 45], ["granducon", 45], ["porrazo", 46, ["fogonazo", "zancadilla", "parapeto"], ["chamusquina", "pedrada", "brio"]],
		["caniculon", 47, ["fogonazo", "amago", "soplido"], ["chamusquina", "rafaga", "brio"]],
		["hornazo", 48, ["hornada", "amago", "parapeto"], ["hornada", "pedrada", "brio"]]],
	"arturo": [["torreon", 44], ["carlancon", 45], ["alpargaton", 46, ["savia", "lodazo", "zancadilla"], ["enredo", "polvareda", "pincho"]],
		["escobruja", 47, ["acecho", "rafaga", "amago"], ["coco", "soplido", "susto"]], ["cardonal", 47, ["cardazo", "susto", "guardia"], ["cardazo", "savia", "polvareda"]],
		["dudurrey", 48, ["capaestelar", "contraluz", "amago"], ["capaestelar", "clarear", "susto"]]],
}
## The friends who ask for a friendly once the Lillostela is won, by the actor who plays them: four of
## their own and their star last, which for those not in STARS is the creature of their errand, [species, level, plan (optional)], fought as written or raised to
## the player's height.
const FRIENDS := {
	"manu": [["sedalia", 44, ["urdimbre", "polvareda", "guardia"]], ["radiogrillo", 45, ["interferencia", "quitamiedos", "amago"]], ["verbenal", 45, ["verbenazo", "coco", "amago"]],
		["pregonal", 46, ["pregon", "portazo", "clarear"]], ["relaton", 48, ["golcantado", "calambrazo", "soplido"]]],
	"alberto": [["paradon", 44, ["horamuerta", "bachazo", "guardia"]], ["retrason", 45, ["retrasoindefinido", "quitamiedos", "guardia"]], ["adelanton", 45, ["antesdehora", "quitamiedos", "amago"]],
		["bidoncol", 46, ["bidonazo", "bolardazo", "guardia"]], ["derrapon", 48, ["aceleron", "limadura", "amago"]]],
	"pablo": [["birretin", 44, ["intermitente", "contraluz", "guardia"]], ["alcionin", 45, ["goteron", "intermitente", "amago"]], ["olivarro", 45, ["vareo", "bolardazo", "guardia"]],
		["pretorion", 46, ["formacion", "quitamiedos", "brio"]], ["encajon", 48, ["piezasuelta", "contraluz", "guardia"]]],
	"diego": [["huchin", 44, ["sablazo", "tembleque", "guardia"]], ["mapachorro", 45, ["mangazo", "bachazo", "amago"]], ["garrapinon", 45, ["caramelazo", "pelusilla", "guardia"]],
		["extravion", 46, ["facturazo", "quitamiedos", "guardia"]], ["pelotazo", 48, ["chilena", "polvareda", "zancadilla"]]],
	"ruth": [["praderon", 44, ["atolladero", "polvareda", "zancadilla"]], ["miliarin", 45, ["pedrada", "polvareda", "guardia"]], ["alpargaton", 45, ["alpargatazo", "lodazo", "zancadilla"]],
		["graveron", 46, ["cantazo", "chorro", "guardia"]], ["tortugon", 48, ["huesodemas", "polvareda", "guardia"]]],
	"archivero": [["mangaviento", 44, ["cernida", "pedrada", "fichar"]], ["grafiton", 45, ["firmazo", "contraluz", "amago"]], ["siestal", 45, ["sieston", "polvareda", "guardia"]],
		["incunablo", 46, ["leccion", "rafaga", "amago"]], ["legajon", 48, ["papeleo", "contraluz", "guardia"]]],
}
## The one each of these hands over, once, to whoever has beaten them where it says in `star_due`: a
## creature of one form at STAR_LEVEL, or the first form of a line at its level of STAR_FIRST, under
## the one it grows at. One more is one more row.
const STARS := {"gabriel": "palosaurio", "bruno": "algodogo", "emma": "piruetina", "manu": "relaton", "alberto": "derrapon",
	"pablo": "encajon", "diego": "pelotazo", "javi": "tumbon", "adela": "patty"}
const STAR_LEVEL := 40
const STAR_FIRST := {"patty": 30}
## The flag that keeps a star handed over, before its giver.
const STAR_GIVEN := "star_"
## The flags a friendly leaves, before the friend's actor: the day of the last one won, and one won ever.
const FRIEND_DAY := "friend_day_"
const FRIEND_WON := "friend_won_"
## The flag a comeback won leaves, before the trainer's id: the polished pin.
const WON := "back_"
## How far under the player's best the star stands.
const UNDER := 1
## How far over the player's best a friend's five stand in a friendly.
const FRIEND_OVER := 2


## True when `id` comes back, for a player who has won the Lillostela.
static func back(id: String, save: LillomonSave) -> bool:
	return BACK.has(id) and save.won_league()


static func won(save: LillomonSave, id: String) -> bool:
	return bool(save.flags.get(WON + id, false))


## The ids of those beaten since they came back, in the order of BACK.
static func polished(save: LillomonSave) -> Array:
	return BACK.keys().filter(func(id: String) -> bool: return won(save, id))


## The team `id` brings back against a player whose best stands at `best`: [[species, level, plan]],
## moved as a rematch moves a team and never under what is written, with the `second` plan or the
## first. `only` keeps that many of its last, the star among them (0: all six); `under` is how far
## under `best` the star stands.
static func team(id: String, best: int, second := false, only := 0, under := UNDER) -> Array:
	var written: Array = BACK[id]
	var moved: Array = LillomonMaps.rematch_team(written, best, under)
	var out: Array = []
	for i in moved.size():
		var plans: Array = written[i].slice(2)
		out.append([moved[i][0], moved[i][1], [] if plans.is_empty() else plans[mini(int(second), plans.size() - 1)]])
	return out.slice(-only) if only > 0 else out


## Those `id` brings to a friendly against a player whose best stands at `best`: [[species, level, plan]],
## the species written, every one FRIEND_OVER over `best`, nobody under
## what is written nor past the highest level.
static func friend_team(id: String, best: int) -> Array:
	var written: Array = FRIENDS[id]
	return written.map(func(member: Array) -> Array:
		return [member[0], clampi(best + FRIEND_OVER, int(member[1]), LillomonMonster.MAX_LEVEL), member[2] if member.size() > 2 else []])


## The level the star of `giver` is handed over at.
static func star_level(giver: String) -> int:
	return int(STAR_FIRST.get(STARS[giver], STAR_LEVEL))


## True when `giver` has a star to hand over to this game: beaten after the Lillostela (a child's
## comeback, a friend's friendly) or, for the captain of the Big Match, with the match won.
static func star_due(giver: String, save: LillomonSave) -> bool:
	if not STARS.has(giver) or save.flags.get(STAR_GIVEN + giver, false):
		return false
	if giver == "javi":
		return bool(save.flags.get(LillomonSave.BIG_MATCH_WON, false))
	return won(save, giver) if BACK.has(giver) else bool(save.flags.get(FRIEND_WON + giver, false))
