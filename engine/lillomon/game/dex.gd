## Every creature: its element, base figures, techniques and what it grows into.
class_name LillomonDex
extends RefCounted

const STARTERS := ["cangrillo", "lagarroca", "chispin"]
## Starters of earlier versions, which an older save may still hold as its first.
const FORMER_STARTERS := ["ciguin", "chivasco", "cardillo"]

## id -> {name, element, hp, attack, defence, speed, techniques [[id, level learnt]], catch (how
## easily a basket holds it, 0 to 1), evolves ("" at the end), at (level),
##        branches (optional: temperament -> what it grows into at `at`, in place of evolves)}
const SPECIES := {
	"ciguin": {"name": "Cigüín", "element": "viento", "hp": 40, "attack": 48, "defence": 38, "speed": 60, "techniques": [["picotazo", 1], ["rafaga", 1], ["brio", 4], ["calambre", 10]], "catch": 0.4, "evolves": "cigona", "at": 16},
	"cigona": {"name": "Cigoña", "element": "viento", "hp": 58, "attack": 66, "defence": 52, "speed": 80, "techniques": [["picotazo", 1], ["rafaga", 1], ["brio", 4], ["calambre", 10]], "catch": 0.4, "evolves": "campanaria", "at": 32},
	"campanaria": {"name": "Campanaria", "element": "viento", "hp": 78, "attack": 88, "defence": 72, "speed": 98, "techniques": [["picotazo", 1], ["rafaga", 1], ["brio", 4], ["calambre", 10]], "catch": 0.4, "evolves": "", "at": 0},
	"cangrillo": {"name": "Cangrillo", "element": "agua", "hp": 44, "attack": 46, "defence": 56, "speed": 40, "techniques": [["pinza", 1], ["chorro", 1], ["guardia", 4], ["chatarrazo", 10]], "catch": 0.25, "evolves": "pinzarro", "at": 16},
	"pinzarro": {"name": "Pinzarro", "element": "agua", "hp": 62, "attack": 68, "defence": 74, "speed": 52, "techniques": [["pinza", 1], ["chorro", 1], ["guardia", 4], ["chatarrazo", 10]], "catch": 0.25, "evolves": "acequion", "at": 32},
	"acequion": {"name": "Acequión", "element": "agua", "hp": 86, "attack": 84, "defence": 100, "speed": 60, "techniques": [["pinza", 1], ["chorro", 1], ["guardia", 4], ["chatarrazo", 10]], "catch": 0.25, "evolves": "", "at": 0},
	"chivasco": {"name": "Chivasco", "element": "fuego", "hp": 39, "attack": 56, "defence": 40, "speed": 52, "techniques": [["embestida", 1], ["ascua", 1], ["amago", 4], ["pedrada", 10]], "catch": 0.4, "evolves": "cabrasa", "at": 16},
	"cabrasa": {"name": "Cabrasa", "element": "fuego", "hp": 56, "attack": 78, "defence": 54, "speed": 70, "techniques": [["embestida", 1], ["ascua", 1], ["amago", 4], ["pedrada", 10]], "catch": 0.4, "evolves": "hornazo", "at": 32},
	"hornazo": {"name": "Hornazo", "element": "fuego", "hp": 80, "attack": 104, "defence": 74, "speed": 78, "techniques": [["embestida", 1], ["ascua", 1], ["amago", 4], ["pedrada", 10]], "catch": 0.4, "evolves": "", "at": 0},
	"cardillo": {"name": "Cardillo", "element": "planta", "hp": 46, "attack": 44, "defence": 52, "speed": 45, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 4], ["susto", 10]], "catch": 0.4, "evolves": "erizal", "at": 16},
	"erizal": {"name": "Erizal", "element": "planta", "hp": 66, "attack": 62, "defence": 72, "speed": 58, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 4], ["susto", 10]], "catch": 0.4, "evolves": "cardonal", "at": 32},
	"cardonal": {"name": "Cardonal", "element": "planta", "hp": 90, "attack": 82, "defence": 96, "speed": 66, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 4], ["susto", 10]], "catch": 0.4, "evolves": "", "at": 0},
	"parlotin": {"name": "Parlotín", "element": "planta", "hp": 42, "attack": 48, "defence": 42, "speed": 54, "techniques": [["picotazo", 1], ["pincho", 1], ["amago", 5], ["rafaga", 10]], "catch": 0.25, "evolves": "", "at": 16,
		"branches": {"madrugador": "pregonal", "siestero": "siestal", "trasnochador": "verbenal"}},
	"pregonal": {"name": "Pregonal", "element": "luz", "hp": 62, "attack": 82, "defence": 58, "speed": 88, "techniques": [["picotazo", 1], ["pincho", 1], ["amago", 5], ["rafaga", 10], ["destello", 16]], "catch": 0.25, "evolves": "", "at": 0},
	"siestal": {"name": "Siestal", "element": "planta", "hp": 86, "attack": 64, "defence": 88, "speed": 50, "techniques": [["picotazo", 1], ["pincho", 1], ["amago", 5], ["rafaga", 10], ["guardia", 16]], "catch": 0.25, "evolves": "", "at": 0},
	"verbenal": {"name": "Verbenal", "element": "rayo", "hp": 60, "attack": 86, "defence": 56, "speed": 86, "techniques": [["picotazo", 1], ["pincho", 1], ["amago", 5], ["rafaga", 10], ["calambre", 16]], "catch": 0.25, "evolves": "", "at": 0},
	"madejo": {"name": "Madejo", "element": "planta", "hp": 48, "attack": 48, "defence": 52, "speed": 42, "techniques": [["embestida", 1], ["pincho", 1], ["zancadilla", 5], ["guardia", 9]], "catch": 0.4, "evolves": "", "at": 0},
	"liebarro": {"name": "Liebarro", "element": "tierra", "hp": 48, "attack": 50, "defence": 46, "speed": 62, "techniques": [["embestida", 1], ["lodazo", 1], ["zancadilla", 5]], "catch": 0.5, "evolves": "", "at": 0},
	"chispin": {"name": "Chispín", "element": "rayo", "hp": 42, "attack": 52, "defence": 38, "speed": 60, "techniques": [["picotazo", 1], ["calambre", 1], ["brio", 4], ["rafaga", 10]], "catch": 0.25, "evolves": "chisparron", "at": 16},
	"chisparron": {"name": "Chisparrón", "element": "rayo", "hp": 56, "attack": 72, "defence": 50, "speed": 80, "techniques": [["picotazo", 1], ["calambre", 1], ["brio", 4], ["rafaga", 10]], "catch": 0.25, "evolves": "relampardal", "at": 32},
	"relampardal": {"name": "Relampardal", "element": "rayo", "hp": 76, "attack": 96, "defence": 68, "speed": 96, "techniques": [["picotazo", 1], ["calambre", 1], ["brio", 4], ["rafaga", 10]], "catch": 0.25, "evolves": "", "at": 0},
	"lagarroca": {"name": "Lagarroca", "element": "roca", "hp": 46, "attack": 46, "defence": 58, "speed": 36, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["ascua", 10]], "catch": 0.25, "evolves": "lagarrisco", "at": 16},
	"lagarrisco": {"name": "Lagarrisco", "element": "roca", "hp": 64, "attack": 66, "defence": 78, "speed": 48, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["ascua", 10]], "catch": 0.25, "evolves": "murallon", "at": 32},
	"murallon": {"name": "Murallón", "element": "roca", "hp": 88, "attack": 84, "defence": 104, "speed": 56, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["ascua", 10]], "catch": 0.25, "evolves": "", "at": 0},
	"lucerna": {"name": "Lucerna", "element": "luz", "hp": 44, "attack": 50, "defence": 42, "speed": 56, "techniques": [["embestida", 1], ["destello", 1], ["amago", 5]], "catch": 0.45, "evolves": "", "at": 0},
	"nocturcio": {"name": "Nocturcio", "element": "oscuridad", "hp": 40, "attack": 52, "defence": 38, "speed": 60, "techniques": [["mordisco", 1], ["susto", 1], ["zancadilla", 6]], "catch": 0.4, "evolves": "", "at": 0},
	"latacol": {"name": "Latacol", "element": "metal", "hp": 46, "attack": 44, "defence": 54, "speed": 28, "techniques": [["embestida", 1], ["chatarrazo", 1], ["guardia", 4]], "catch": 0.45, "evolves": "", "at": 0},
}


static func species(id: String) -> Dictionary:
	return SPECIES[id]


## The starter whose element beats `starter`'s: what a rival picks. Against a creature no starter
## beats, one it does not beat either.
static func rival_of(starter: String) -> String:
	var element: String = SPECIES[starter].element
	for id in STARTERS:
		if LillomonElements.BEATS[SPECIES[id].element].has(element):
			return id
	for id in STARTERS:
		if not LillomonElements.BEATS[element].has(SPECIES[id].element):
			return id
	return STARTERS[0]


## What a creature of species `id` and `temperament` grows into, "" at the end of its line.
static func next_of(id: String, temperament: String) -> String:
	var d: Dictionary = SPECIES[id]
	return d.branches.get(temperament, "") if d.has("branches") else d.evolves


## Every species `id` can grow into at its next step.
static func nexts(id: String) -> Array:
	var d: Dictionary = SPECIES[id]
	return d.branches.values() if d.has("branches") else ([d.evolves] if d.evolves != "" else [])


## The first form of `id`'s line.
static func base_of(id: String) -> String:
	for other in SPECIES:
		if nexts(other).has(id):
			return base_of(other)
	return id


## What `base` has grown into by `level`.
static func grown(base: String, level: int) -> String:
	var id := base
	while SPECIES[id].evolves != "" and level >= SPECIES[id].at:
		id = SPECIES[id].evolves
	return id
