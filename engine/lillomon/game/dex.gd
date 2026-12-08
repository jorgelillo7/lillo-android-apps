## Every creature: its element, base figures, techniques and what it grows into.
class_name LillomonDex
extends RefCounted

const STARTERS := ["ciguin", "cangrillo", "chivasco", "cardillo"]

## id -> {name, element, hp, attack, defence, speed, techniques, evolves ("" at the end), at (level)}
const SPECIES := {
	"ciguin": {"name": "Cigüín", "element": "cierzo", "hp": 40, "attack": 48, "defence": 38, "speed": 60, "techniques": ["picotazo", "rafaga"], "evolves": "cigona", "at": 16},
	"cigona": {"name": "Cigoña", "element": "cierzo", "hp": 58, "attack": 66, "defence": 52, "speed": 80, "techniques": ["picotazo", "rafaga"], "evolves": "campanaria", "at": 32},
	"campanaria": {"name": "Campanaria", "element": "cierzo", "hp": 78, "attack": 88, "defence": 72, "speed": 98, "techniques": ["picotazo", "rafaga"], "evolves": "", "at": 0},
	"cangrillo": {"name": "Cangrillo", "element": "rio", "hp": 44, "attack": 46, "defence": 56, "speed": 40, "techniques": ["pinza", "chorro"], "evolves": "pinzarro", "at": 16},
	"pinzarro": {"name": "Pinzarro", "element": "rio", "hp": 62, "attack": 68, "defence": 74, "speed": 52, "techniques": ["pinza", "chorro"], "evolves": "acequion", "at": 32},
	"acequion": {"name": "Acequión", "element": "rio", "hp": 86, "attack": 84, "defence": 100, "speed": 60, "techniques": ["pinza", "chorro"], "evolves": "", "at": 0},
	"chivasco": {"name": "Chivasco", "element": "brasa", "hp": 39, "attack": 56, "defence": 40, "speed": 52, "techniques": ["embestida", "ascua"], "evolves": "cabrasa", "at": 16},
	"cabrasa": {"name": "Cabrasa", "element": "brasa", "hp": 56, "attack": 78, "defence": 54, "speed": 70, "techniques": ["embestida", "ascua"], "evolves": "hornazo", "at": 32},
	"hornazo": {"name": "Hornazo", "element": "brasa", "hp": 80, "attack": 104, "defence": 74, "speed": 78, "techniques": ["embestida", "ascua"], "evolves": "", "at": 0},
	"cardillo": {"name": "Cardillo", "element": "monte", "hp": 46, "attack": 44, "defence": 52, "speed": 45, "techniques": ["embestida", "pincho"], "evolves": "erizal", "at": 16},
	"erizal": {"name": "Erizal", "element": "monte", "hp": 66, "attack": 62, "defence": 72, "speed": 58, "techniques": ["embestida", "pincho"], "evolves": "cardonal", "at": 32},
	"cardonal": {"name": "Cardonal", "element": "monte", "hp": 90, "attack": 82, "defence": 96, "speed": 66, "techniques": ["embestida", "pincho"], "evolves": "", "at": 0},
}


static func species(id: String) -> Dictionary:
	return SPECIES[id]


## The starter whose element beats `starter`'s: what a rival picks.
static func rival_of(starter: String) -> String:
	var want := LillomonElements.counter(SPECIES[starter].element)
	for id in STARTERS:
		if SPECIES[id].element == want:
			return id
	return STARTERS[0]
