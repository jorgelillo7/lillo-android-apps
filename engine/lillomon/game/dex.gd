## Every creature: its element, base figures, techniques and what it grows into.
class_name LillomonDex
extends RefCounted

const STARTERS := ["ciguin", "cangrillo", "chivasco", "cardillo"]

## id -> {name, element, hp, attack, defence, speed, techniques [[id, level learnt]], catch (how
## easily a basket holds it, 0 to 1), evolves ("" at the end), at (level)}
const SPECIES := {
	"ciguin": {"name": "Cigüín", "element": "cierzo", "hp": 40, "attack": 48, "defence": 38, "speed": 60, "techniques": [["picotazo", 1], ["rafaga", 1], ["brio", 4], ["calambre", 10]], "catch": 0.25, "evolves": "cigona", "at": 16},
	"cigona": {"name": "Cigoña", "element": "cierzo", "hp": 58, "attack": 66, "defence": 52, "speed": 80, "techniques": [["picotazo", 1], ["rafaga", 1], ["brio", 4], ["calambre", 10]], "catch": 0.25, "evolves": "campanaria", "at": 32},
	"campanaria": {"name": "Campanaria", "element": "cierzo", "hp": 78, "attack": 88, "defence": 72, "speed": 98, "techniques": [["picotazo", 1], ["rafaga", 1], ["brio", 4], ["calambre", 10]], "catch": 0.25, "evolves": "", "at": 0},
	"cangrillo": {"name": "Cangrillo", "element": "rio", "hp": 44, "attack": 46, "defence": 56, "speed": 40, "techniques": [["pinza", 1], ["chorro", 1], ["guardia", 4], ["lodazo", 10]], "catch": 0.25, "evolves": "pinzarro", "at": 16},
	"pinzarro": {"name": "Pinzarro", "element": "rio", "hp": 62, "attack": 68, "defence": 74, "speed": 52, "techniques": [["pinza", 1], ["chorro", 1], ["guardia", 4], ["lodazo", 10]], "catch": 0.25, "evolves": "acequion", "at": 32},
	"acequion": {"name": "Acequión", "element": "rio", "hp": 86, "attack": 84, "defence": 100, "speed": 60, "techniques": [["pinza", 1], ["chorro", 1], ["guardia", 4], ["lodazo", 10]], "catch": 0.25, "evolves": "", "at": 0},
	"chivasco": {"name": "Chivasco", "element": "brasa", "hp": 39, "attack": 56, "defence": 40, "speed": 52, "techniques": [["embestida", 1], ["ascua", 1], ["amago", 4], ["pedrada", 10]], "catch": 0.25, "evolves": "cabrasa", "at": 16},
	"cabrasa": {"name": "Cabrasa", "element": "brasa", "hp": 56, "attack": 78, "defence": 54, "speed": 70, "techniques": [["embestida", 1], ["ascua", 1], ["amago", 4], ["pedrada", 10]], "catch": 0.25, "evolves": "hornazo", "at": 32},
	"hornazo": {"name": "Hornazo", "element": "brasa", "hp": 80, "attack": 104, "defence": 74, "speed": 78, "techniques": [["embestida", 1], ["ascua", 1], ["amago", 4], ["pedrada", 10]], "catch": 0.25, "evolves": "", "at": 0},
	"cardillo": {"name": "Cardillo", "element": "monte", "hp": 46, "attack": 44, "defence": 52, "speed": 45, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 4], ["susto", 10]], "catch": 0.25, "evolves": "erizal", "at": 16},
	"erizal": {"name": "Erizal", "element": "monte", "hp": 66, "attack": 62, "defence": 72, "speed": 58, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 4], ["susto", 10]], "catch": 0.25, "evolves": "cardonal", "at": 32},
	"cardonal": {"name": "Cardonal", "element": "monte", "hp": 90, "attack": 82, "defence": 96, "speed": 66, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 4], ["susto", 10]], "catch": 0.25, "evolves": "", "at": 0},
	"liebarro": {"name": "Liebarro", "element": "barro", "hp": 42, "attack": 46, "defence": 40, "speed": 62, "techniques": [["embestida", 1], ["lodazo", 1], ["zancadilla", 5]], "catch": 0.5, "evolves": "", "at": 0},
	"chispin": {"name": "Chispín", "element": "chispa", "hp": 36, "attack": 50, "defence": 36, "speed": 66, "techniques": [["picotazo", 1], ["calambre", 1], ["brio", 6]], "catch": 0.5, "evolves": "", "at": 0},
	"lagarroca": {"name": "Lagarroca", "element": "piedra", "hp": 44, "attack": 44, "defence": 62, "speed": 34, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 5]], "catch": 0.45, "evolves": "", "at": 0},
	"lucerna": {"name": "Lucerna", "element": "luz", "hp": 38, "attack": 48, "defence": 42, "speed": 56, "techniques": [["embestida", 1], ["destello", 1], ["amago", 5]], "catch": 0.45, "evolves": "", "at": 0},
	"nocturcio": {"name": "Nocturcio", "element": "sombra", "hp": 40, "attack": 52, "defence": 38, "speed": 60, "techniques": [["mordisco", 1], ["susto", 1], ["zancadilla", 6]], "catch": 0.4, "evolves": "", "at": 0},
	"latacol": {"name": "Latacol", "element": "hierro", "hp": 48, "attack": 46, "defence": 66, "speed": 28, "techniques": [["embestida", 1], ["chatarrazo", 1], ["guardia", 4]], "catch": 0.45, "evolves": "", "at": 0},
}


static func species(id: String) -> Dictionary:
	return SPECIES[id]


## The starter whose element beats `starter`'s: what a rival picks.
static func rival_of(starter: String) -> String:
	for id in STARTERS:
		if LillomonElements.BEATS[SPECIES[id].element].has(SPECIES[starter].element):
			return id
	return STARTERS[0]
