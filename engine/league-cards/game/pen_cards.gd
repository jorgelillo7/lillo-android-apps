extends RefCounted
## The penalty cards: shooters and keepers, each with two stats from 1 to 5 and at most one trick.
## The seven managers are the legends, each trick taken from their character in the league.

const SHOOTER := "shooter"
const KEEPER := "keeper"

const COMMON := "comun"
const SILVER := "plata"
const GOLD := "oro"
const LEGEND := "leyenda"
const RARITIES := [COMMON, SILVER, GOLD, LEGEND]
## A repeated card adds a level: +1 to both stats per level, up to this many.
const MAX_LEVEL := 3
## trick -> the stat it makes useless, which no level raises: todo o nada lands where it is aimed,
## and the gafe's shot never meets the keeper.
const FIXED_BY_TRICK := {"todo_o_nada": "pun", "gafe": "pot"}

## Shooter stats: power (pot) and aim (pun). Keeper stats: reach (alc) and reflexes (ref).
## Tricks are read by game/shootout.gd.
const CARDS := [
	# Shooters.
	{"id": "canterano_a", "name": "El Canterano", "role": SHOOTER, "rarity": COMMON, "pot": 2, "pun": 2},
	{"id": "canterano_b", "name": "El Juvenil", "role": SHOOTER, "rarity": COMMON, "pot": 2, "pun": 2},
	{"id": "canterano_c", "name": "El Suplente", "role": SHOOTER, "rarity": COMMON, "pot": 3, "pun": 1},
	{"id": "canterano_d", "name": "El del Filial", "role": SHOOTER, "rarity": COMMON, "pot": 1, "pun": 3},
	{"id": "canterano_e", "name": "El Cedido", "role": SHOOTER, "rarity": COMMON, "pot": 2, "pun": 2},
	{"id": "tanque", "name": "El Tanque", "role": SHOOTER, "rarity": SILVER, "pot": 4, "pun": 2, "trick": "canon"},
	{"id": "flecha", "name": "La Flecha", "role": SHOOTER, "rarity": SILVER, "pot": 2, "pun": 4, "trick": "colocador"},
	{"id": "ariete", "name": "El Ariete", "role": SHOOTER, "rarity": SILVER, "pot": 3, "pun": 3},
	{"id": "cohete", "name": "El Cohete", "role": SHOOTER, "rarity": GOLD, "pot": 5, "pun": 3, "trick": "canon"},
	{"id": "gacela", "name": "La Gacela", "role": SHOOTER, "rarity": GOLD, "pot": 3, "pun": 5, "trick": "colocador"},
	{"id": "bisonte", "name": "El Bisonte", "role": SHOOTER, "rarity": GOLD, "pot": 4, "pun": 4, "trick": "pillo"},
	{"id": "manu", "name": "ManuPodcast", "role": SHOOTER, "rarity": LEGEND, "pot": 3, "pun": 4, "trick": "audio"},
	{"id": "lucen", "name": "ExcelLucen", "role": SHOOTER, "rarity": LEGEND, "pot": 4, "pun": 3, "trick": "reglamento"},
	{"id": "ruben", "name": "RubenTodoONada", "role": SHOOTER, "rarity": LEGEND, "pot": 5, "pun": 5, "trick": "todo_o_nada"},
	{"id": "gafe", "name": "LilloGafe", "role": SHOOTER, "rarity": LEGEND, "pot": 3, "pun": 3, "trick": "gafe"},
	# Keepers.
	{"id": "portero_a", "name": "El Portero Suplente", "role": KEEPER, "rarity": COMMON, "alc": 2, "ref": 2},
	{"id": "portero_b", "name": "El del Banquillo", "role": KEEPER, "rarity": COMMON, "alc": 1, "ref": 3},
	{"id": "muro", "name": "El Muro", "role": KEEPER, "rarity": SILVER, "alc": 3, "ref": 2, "trick": "gigante"},
	{"id": "candado", "name": "El Candado", "role": KEEPER, "rarity": SILVER, "alc": 2, "ref": 4},
	{"id": "pulpo", "name": "El Pulpo", "role": KEEPER, "rarity": GOLD, "alc": 5, "ref": 3, "trick": "muelle"},
	{"id": "gato", "name": "El Gato", "role": KEEPER, "rarity": GOLD, "alc": 4, "ref": 4, "trick": "adivino"},
	{"id": "fabio", "name": "LlorosFabio", "role": KEEPER, "rarity": LEGEND, "alc": 3, "ref": 4, "trick": "info"},
	{"id": "pablo", "name": "PabloChanchus", "role": KEEPER, "rarity": LEGEND, "alc": 4, "ref": 3, "trick": "chanchullo"},
	{"id": "javi", "name": "NostraJavi", "role": KEEPER, "rarity": LEGEND, "alc": 3, "ref": 3, "trick": "clarisimo"},
]

## What each trick does, as the card says it.
const TRICKS := {
	"canon": "Cañonazo: el portero alcanza menos",
	"colocador": "Colocador: el balón va casi donde apuntas",
	"pillo": "Pillo: ves hacia dónde se inclina el portero",
	"audio": "Audio de 9:47: el portero se queda escuchando en el centro",
	"reglamento": "Inventa el reglamento: si falla, se repite (una vez por tanda)",
	"todo_o_nada": "Todo o nada: puntería perfecta, pero a veces la manda a las nubes",
	"gafe": "Gafe: o el portero tropieza o él resbala",
	"gigante": "Gigante: tapa más en el centro",
	"muelle": "Muelle: llega a las escuadras",
	"adivino": "Adivino: intuye el lado del tirador",
	"info": "Info de dentro: sabe siempre a qué lado tiran",
	"chanchullo": "Al límite de lo legal: se adelanta y alcanza más",
	"clarisimo": "Lo ve clarísimo: si vais perdiendo, vuela",
}

## The cards every player starts with: five shooters and a keeper.
const STARTERS := ["canterano_a", "canterano_b", "canterano_c", "canterano_d", "canterano_e", "portero_a"]


## The card's drawn illustration in assets/cards/: a star's own, or the forward or keeper one for
## the youth cards. Legends use the manager's face instead (assets/avatars/).
static func art(card: Dictionary) -> String:
	var own := {"tanque": "el-tanque", "flecha": "la-flecha", "ariete": "el-ariete", "cohete": "el-cohete",
		"gacela": "la-gacela", "bisonte": "el-bisonte", "muro": "el-muro", "candado": "el-candado",
		"pulpo": "el-pulpo", "gato": "el-gato"}
	var name: String = own.get(card.id, "gk" if card.role == KEEPER else "fwd")
	return "res://assets/cards/%s.png" % name


static func by_id(id: String) -> Dictionary:
	for c in CARDS:
		if c.id == id:
			return c
	return {}


static func of_rarity(rarity: String) -> Array:
	return CARDS.filter(func(c: Dictionary) -> bool: return c.rarity == rarity)


## A card's stat at `level`: each level past the first adds 1, capped at 6, but for the one its
## trick makes useless.
static func stat(card: Dictionary, key: String, level := 1) -> int:
	var base: int = card.get(key, 0)
	return base if FIXED_BY_TRICK.get(card.get("trick", ""), "") == key else mini(base + level - 1, 6)


## True when a level more than `level` changes one of the card's numbers.
static func grows(card: Dictionary, level: int) -> bool:
	return strength(card, level + 1) > strength(card, level)


## How good a card is, to sort a lineup: the sum of its two stats at its level.
static func strength(card: Dictionary, level := 1) -> int:
	if card.role == SHOOTER:
		return stat(card, "pot", level) + stat(card, "pun", level)
	return stat(card, "alc", level) + stat(card, "ref", level)
