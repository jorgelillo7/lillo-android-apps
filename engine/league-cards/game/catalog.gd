extends RefCounted
## Every number and every name of the game: unit types, the triangle, the economy, the pool, the
## stars and their abilities, the managers, their habits (TOCs), their lines and the divisions.

const DEF := "DEF"
const FWD := "FWD"
const WNG := "WNG"
const GK := "GK"
const TYPES := [DEF, FWD, WNG, GK]
## Each type hits the one it beats harder and takes less from it.
const BEATS := {DEF: FWD, FWD: WNG, WNG: DEF}
const ADVANTAGE := 1.32
## Rows from the front: melee units hit the nearest row standing.
const ROW := {DEF: 0, FWD: 1, WNG: 2, GK: 3}

const BASE := {
	DEF: {"hp": 26.0, "atk": 2.6},
	FWD: {"hp": 17.0, "atk": 3.8},
	WNG: {"hp": 16.0, "atk": 5.6},
	GK: {"hp": 28.0, "atk": 2.0},
}
const COST := {DEF: 5, FWD: 6, WNG: 6, GK: 8}
## Strength by level: 0 is a canterano, 1 bought, 2 three fused.
const LEVEL_MULT := [0.45, 1.0, 2.6]
const MAX_LEVEL := 2
## Three or more bought units of one type: that type gets this much more toughness (the chant).
const CHANT_COUNT := 3
const CHANT_HP := 0.15
## Mixes that play better together, counted on bought players standing: every player of the squad
## gets `atk` more attack and `hp` more toughness.
const SYNERGIES := [
	{"id": "banda", "name": "Dupla de banda", "need": {WNG: 2, FWD: 1}, "atk": 0.12, "hp": 0.0,
		"rule": "2 extremos y 1 delantero: +12% de pegada"},
	{"id": "bloque", "name": "Bloque", "need": {DEF: 2, FWD: 2}, "atk": 0.0, "hp": 0.12,
		"rule": "2 defensas y 2 delanteros: +12% de aguante"},
	{"id": "once", "name": "Equipo completo", "need": {DEF: 1, FWD: 1, WNG: 1}, "atk": 0.06, "hp": 0.06,
		"rule": "Un defensa, un delantero y un extremo fichados: +6% a todo"},
]
## The rally (¡VAMOS!), once a side per asalto: every player standing gets back RALLY_HEAL of his
## toughness and hits RALLY_ATK harder for RALLY_TICKS turns. A rival calls it the first turn its
## team's share falls below RALLY_SHARE.
const RALLY_HEAL := 0.3
const RALLY_ATK := 1.35
const RALLY_TICKS := 2
const RALLY_SHARE := 0.6
## Rally settings for simulate(): never, or when the share falls (the rivals' habit); a number is
## the turn the player called it.
const RALLY_NEVER := -1
const RALLY_AUTO := -2
## How often each basic type turns up in a shop.
const SHOP_WEIGHT := {DEF: 30, FWD: 27, WNG: 27, GK: 12}

const START_MONEY := 20
const INCOME_BASE := 15
const INCOME_STEP := 3
const INCOME_MAX := 30
const AFTER_LOSS := 8
const INTEREST_EVERY := 10
const INTEREST_MAX := 3
const REROLL := 2
const SHIELD_COST := 5
const SHIELD_RISE := 10
const SELL_SHARE := 0.5
const SHOP_SIZE := 5
const SQUAD_MAX := 7
const STAR_CHANCE := 0.06
## The kinds of basic card in a shop and how often each turns up: one bought player, a pair of one
## type at PAIR_DISCOUNT off, or a promesa, a canterano for PROSPECT_COST who plays as bought from
## his second asalto. Keepers only come single: a squad has one.
const SINGLE := "single"
const PAIR := "pair"
const PROSPECT := "prospect"
const KIND_WEIGHT := {SINGLE: 55, PAIR: 25, PROSPECT: 20}
const PAIR_DISCOUNT := 2
const PROSPECT_COST := 2
const CLAUSE_SHARE := 2.0
const HEARTS := 2
const MAX_ASALTOS := 5
const MAX_TICKS := 40

## Role abilities; each star has its type's.
const ABILITY := {
	DEF: "wall",
	FWD: "ram",
	WNG: "double",
	GK: "saves",
}
const WALL_HITS := 4
const RAM_TARGETS := 3

const STARS := [
	{"name": "El Muro", "type": DEF, "value": 20, "mult": 1.7},
	{"name": "El Candado", "type": DEF, "value": 25, "mult": 1.95},
	{"name": "La Roca", "type": DEF, "value": 30, "mult": 2.2},
	{"name": "El Tanque", "type": FWD, "value": 20, "mult": 1.7},
	{"name": "El Ariete", "type": FWD, "value": 25, "mult": 1.95},
	{"name": "El Bisonte", "type": FWD, "value": 30, "mult": 2.2},
	{"name": "La Flecha", "type": WNG, "value": 20, "mult": 1.7},
	{"name": "El Cohete", "type": WNG, "value": 25, "mult": 1.95},
	{"name": "La Gacela", "type": WNG, "value": 30, "mult": 2.2},
	{"name": "El Pulpo", "type": GK, "value": 19, "mult": 1.6},
	{"name": "La Araña", "type": GK, "value": 24, "mult": 1.85},
	{"name": "El Gato", "type": GK, "value": 29, "mult": 2.1},
]

const YOU := "you"
const GUEST := "guest"
## The seven real managers; the player takes one seat (or comes as the guest, who then sits in).
const MANAGERS := [
	{"id": "manu", "name": "ManuPodcast", "house": "Cebollitas FC", "toc": "farmer"},
	{"id": "fabio", "name": "LlorosFabio", "house": "Rayo Entrebirras", "toc": "hunter"},
	{"id": "lucen", "name": "excelLucen", "house": "La Luceneta", "toc": "speculator"},
	{"id": "pablo", "name": "pabloChanchus", "house": "Los Caídos de la Jornada", "toc": "patient"},
	{"id": "ruben", "name": "rubenTodoONada", "house": "U.D. La Paja en el Ojo", "toc": "last_minute"},
	{"id": "javi", "name": "Nostrajavi", "house": "Kairat FC", "toc": "collector"},
	{"id": "gafe", "name": "lillogafe", "house": "Farolillo AI United", "toc": "arsonist"},
]
const GUEST_INFO := {"id": GUEST, "name": "El Invitado", "house": "Los del Sofá", "toc": ""}
const REPORTER := "reporteroAnticlausulazos"

## How each habit plays. clause: chance to pay a clause when it can; keep: share of money saved;
## star: love of stars; shield: always shields; sells: sells and rebuys every shop.
const TOC := {
	"farmer": {"name": "Granjero", "rule": "Ficha estrellas pronto y las blinda", "clause": 0.2, "keep": 0.0, "star": 2.0, "shield": true},
	"hunter": {"name": "Cazador", "rule": "Va a por la mejor estrella del líder", "clause": 0.9, "keep": 0.15, "star": 0.8},
	"speculator": {"name": "Especulador", "rule": "Vende y recompra cada ronda; nunca blinda", "clause": 0.5, "keep": 0.0, "star": 1.2, "sells": true, "never_shields": true},
	"patient": {"name": "Paciente", "rule": "Blinda todo y nunca clausula", "clause": 0.0, "keep": 0.15, "star": 0.8, "shield": true},
	"last_minute": {"name": "Último minuto", "rule": "Clausula lo que acabas de fichar o blindar", "clause": 0.7, "keep": 0.2, "star": 1.0},
	"collector": {"name": "Coleccionista", "rule": "Paga lo que sea por sus dos favoritas", "clause": 0.3, "keep": 0.1, "star": 1.0, "favourites": ["El Pulpo", "La Gacela"]},
	"arsonist": {"name": "Pirómano", "rule": "Abre la veda de clausulazos", "clause": 0.6, "keep": 0.0, "star": 1.0, "veda": true},
	"": {"name": "Sin manías", "rule": "Juega a lo que hay", "clause": 0.35, "keep": 0.2, "star": 1.0},
}
## After an arsonist's buyout, every manager's clause chance rises by this much for the asalto.
const VEDA_BOOST := 0.4
## The collector's chance to pay a favourite's clause whenever it can.
const FAVOURITE_BUYOUT := 0.35
## A buyout against someone outside your duel is less likely than against your rival.
const LEAGUE_WIDE := 0.35

## Each seat's power: a rule of the game for whoever sits there, the player included, from the
## deck's character. Good side and bad side, shown at "¿Quién eres?", the draw and the plates.
const POWERS := {
	"manu": {"name": "Audio de 9:47", "good": "Su rival pierde tiempo escuchando: 4 cartas en la tienda en vez de 5", "bad": ""},
	"fabio": {"name": "Info de dentro", "good": "Antes de cada asalto, la estrella del rival sale de fiesta (−30%)", "bad": "A veces era un vacile y el de fiesta es el suyo"},
	"lucen": {"name": "Inventa la copa", "good": "Cada asalto inventa una regla: su tipo más numeroso, +20%", "bad": "La regla vale para los dos equipos"},
	"pablo": {"name": "Al límite de lo legal", "good": "+4 M de chanchullo en cada tienda", "bad": "A veces, alineación indebida: un jugador suyo no juega el asalto"},
	"ruben": {"name": "Todo o nada", "good": "Cada duelo tira una moneda. TODO: su equipo +15%", "bad": "NADA: −12%, aunque se guarda 8 M por asalto"},
	"javi": {"name": "Lo ve clarísimo", "good": "Cuando nadie da un duro por él, +15%", "bad": "Cuando lo ve clarísimo, −5%"},
	"gafe": {"name": "Gafe", "good": "Lo que clausula, a veces se viene arriba: +50% el resto del duelo", "bad": "Y si no, se lesiona y se pierde el asalto"},
	"guest": {"name": "Recién llegado", "good": "+1 M en cada tienda", "bad": ""},
}
## Fabio's tip-off: how often it is right, and how much the partying unit loses.
const INFO_RIGHT := 0.7
const PARTY := 0.7
## Lucen's cup: his biggest type each asalto gets this, in both teams.
const CUP := 1.2
## Pablo's chanchullo every shop, and the chance of an alineación indebida each asalto.
const CHANCHULLO := 4
const SANCTION := 0.2
## Ruben's coin each duel: TODO, or NADA with its savings each asalto.
const ALL := 1.15
const NOTHING := 0.88
const NOTHING_SAVINGS := 8
## Javi: the favourite (stronger by AI.strength by this factor) plays worse, the underdog better.
const FAVOURITE_BY := 1.1
const CLEAR := 0.95
const NOBODY := 1.15
## Gafe's buyout: the chance the star gets injured for the coming asalto; otherwise it plays fired
## up for the rest of the duel.
const JINX := 0.5
const FIRED := 1.5
## A star that arrives by buyout plays its first asalto at this form and without its ability; the
## canterano left in the victim's gap plays that asalto at this form, as strong as a bought player.
const DEBUT_FORM := 0.5
const STEP_UP := 2.2
## The guest's bonus every shop.
const NEWCOMER := 1

## The real lines, by moment (deck-selection.md). Each is said at most once a tournament.
const LINES := {
	"manu": {"draw": ["Audio de 9:47"], "buyout": ["Vos hacé puntos, que necesito dinero"], "win": ["Hermosa gestión, chicos"], "lose": ["Y yo me quedé sin ninguno de los 3 que pujé"]},
	"fabio": {"draw": ["Llevo dos semanas sin lágrimas, ¿qué quieres?"], "buyout": ["Movimiento totalmente lícito y de gran manager fantasy", "Me daba tiempo, aún me habías dejado 15 segundos."], "win": ["Llevo dos semanas sin lágrimas, ¿qué quieres?"], "lose": ["Pues otra jornada último"]},
	"lucen": {"draw": ["No se puede ser buena persona en este juego"], "buyout": ["No se puede ser buena persona en este juego"], "win": ["Sin miedo al éxito"], "lose": ["Latigazos habilitados"]},
	"pablo": {"draw": ["Si queréis dejo las posiciones vacías y así ya ganáis"], "buyout": [], "win": ["Yo de momento 2 pujas, 2 victorias"], "lose": ["¡Presidente, dimisión!"]},
	"ruben": {"draw": ["Una retirada a tiempo de valientes"], "buyout": ["Menudo robazo histórico"], "win": ["Menudo robazo histórico"], "lose": ["Qué vergüenza de equipo"]},
	"javi": {"draw": ["Es imposible fichar en este comunio"], "buyout": ["Un trato es un trato"], "win": ["Un trato es un trato"], "lose": ["Madre mía, si soy gafe"]},
	"gafe": {"draw": ["Menos clausular a las 20:59, el resto sin problema"], "buyout": ["He dado gasolina al más pirómano"], "win": ["He dado gasolina al más pirómano"], "lose": ["El lloro más rápido del oeste"]},
	"guest": {"draw": ["Yo solo venía a mirar"], "buyout": ["¿Esto se podía hacer?"], "win": ["Suerte del principiante"], "lose": ["Me vuelvo al sofá"]},
	"reporter": {"buyout": ["#NOALOSCLAUSULAZOS", "Es que yo no quiero clausulazos"], "upset": ["Exijo que se cambie la clasificación"], "chronicle": ["Me vais a hacer subir el nivel en las crónicas"]},
}
const ENDING_TEXT := {
	"champion": "¡Campeón del Gran Llorón! Que lloren ellos.",
	"runner_up": "Subcampeón. Tan cerca y tan llorón.",
	"semi": "Semifinalista. Ni fu ni fa.",
	"saved": "Te salvas en la repesca. Llorón, pero no el más.",
	"escaped": "Te libras del título por los pelos.",
	"gran_lloron": "LlorosFabio te cede oficialmente el título de llorón. Silenciado un año.",
}

## Rival skill (0 random, 1 sharp) by round, at division 1; each division adds LEVEL_STEP.
const SKILL_BY_ROUND := [0.0, 0.05, 0.15]
const LEVEL_STEP := 0.1
const DIVISIONS := ["Tercera", "Segunda B", "Segunda", "Primera", "Champions"]
## From division 4 rivals start richer and pay clauses more; at 5 it is Semana Santa.
const RICH_FROM := 4
const RICH_BONUS := 10
const CLAUSE_RATE_BY_LEVEL := [1.0, 1.0, 1.0, 1.5, 2.0]
## The weekly jornada is the same for everyone: same seed, this division.
const JORNADA_LEVEL := 3
## Each week's jornada has one odd rule for everyone, by week number.
const EVENTS := [
	{"id": "promesas", "name": "Semana de promesas", "rule": "En la tienda salen el doble de promesas."},
	{"id": "sin_porteros", "name": "Semana sin porteros", "rule": "En la tienda no salen porteros: cuida el tuyo."},
	{"id": "estrellas", "name": "Lluvia de estrellas", "rule": "En la tienda salen el triple de estrellas."},
	{"id": "parejas", "name": "Semana de parejas", "rule": "En la tienda salen el doble de parejas."},
]

const ROUND_NAMES := ["CUARTOS DE FINAL", "SEMIFINALES", "LA FINAL"]
const REPESCA_NAMES := ["", "REPESCA DE LOS LLORONES", "LA FINAL DEL LLANTO"]


## What the end screen says for `result`; a Gran Llorón who is LlorosFabio does not cede the title
## to himself.
static func ending_text(result: String, me: String) -> String:
	if result == "gran_lloron" and me == "fabio":
		return "El título vuelve a casa, como cada año. Silenciado un año."
	return ENDING_TEXT[result]


## The help on the home: how a tournament goes, then how to climb to Champions (what the balance
## tools found pays), a heading and a short text each.
const HELP := [
	["EL TORNEO", "Los ocho mánagers de la liga, en eliminatorias. Cada duelo se juega a asaltos: antes de cada uno fichas en la tienda y luego tu equipo choca solo. Pierdes un corazón por asalto perdido; sin corazones, fuera. Quien pierde va a la repesca, y el que pierde dos veces es EL GRAN LLORÓN."],
	["SUBIR A CHAMPIONS", "Cada título te sube una división y quedar Gran Llorón te baja una. De Tercera a Champions hacen falta cuatro títulos más que llorones."],
	["1 · MEZCLA TIPOS", "Un defensa, un delantero y un extremo fichados dan EQUIPO COMPLETO. Luego busca DUPLA DE BANDA (2 extremos y 1 delantero) o BLOQUE (2 defensas y 2 delanteros). Un solo tipo gana la mitad de torneos que un equipo mezclado."],
	["2 · FUSIONA", "Tres iguales se funden en uno de nivel 2, que vale 2,6 fichajes. Las parejas ×2 te dejan a uno de la fusión: compra la carta que pone ¡FUSIÓN!."],
	["3 · PROMESAS AL PRINCIPIO", "Cuestan 2 M y al asalto siguiente juegan como un fichaje. Son lo más rentable con poca caja."],
	["4 · CONTRA, SIN ROMPER LA MEZCLA", "El rival ficha antes que tú y ves su alineación. La carta CONTRA le gana a su tipo principal; cógela si no te deshace la mezcla."],
	["5 · ¡VAMOS! A MITAD DEL ASALTO", "Una vez por asalto: cura y da fuerza dos turnos. Al principio nadie está herido y al final no queda nadie en pie: púlsalo cuando tu equipo haya perdido un tercio de vida."],
	["6 · BLINDA DESDE PRIMERA", "En Primera y Champions los rivales tienen más caja y clausulan el doble. Blinda tus estrellas; en las divisiones bajas, en cambio, clausular la mejor estrella del rival rinde mucho (llega a medio gas su primer asalto)."],
	["7 · GUARDA UN COLCHÓN", "Cada 10 M ahorrados dan 1 M de interés, hasta 3. Si nada de la tienda te da fusión o mezcla, guarda."],
]


## The jornada's odd rule for `week`.
static func event_of(week: int) -> Dictionary:
	return EVENTS[posmod(week, EVENTS.size())]


static func power(id: String) -> Dictionary:
	return POWERS.get(id, POWERS[GUEST])


static func star(name: String) -> Dictionary:
	for s in STARS:
		if s["name"] == name:
			return s
	return {}


static func clause_of(name: String) -> int:
	return int(round(star(name)["value"] * CLAUSE_SHARE))


static func skill(round: int, level: int) -> float:
	return clampf(SKILL_BY_ROUND[round] + LEVEL_STEP * (level - 1), 0.0, 1.0)


static func income(asaltos_played: int) -> int:
	return mini(INCOME_BASE + INCOME_STEP * asaltos_played, INCOME_MAX)


static func interest(money: int) -> int:
	return mini(money / INTEREST_EVERY, INTEREST_MAX)


static func reroll_cost(rerolls_done: int) -> int:
	return REROLL + rerolls_done


## The type that beats `type`.
static func answer_to(type: String) -> String:
	for k in BEATS:
		if BEATS[k] == type:
			return k
	return ""


static func real(id: String) -> Dictionary:
	for m in MANAGERS:
		if m["id"] == id:
			return m
	return GUEST_INFO if id == GUEST else {}
