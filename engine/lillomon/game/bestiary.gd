## Every creature: its element, base figures, techniques and what it grows into.
class_name LillomonBestiary
extends RefCounted

const STARTERS := ["cangrillo", "lagarroca", "chispin"]
## Starters of earlier versions, which an older save may still hold as its first.
const FORMER_STARTERS := ["ciguin", "chivasco", "cardillo"]
## One-form creatures that are given or met once, with a technique of their own as a line's last form has.
const SINGULAR := ["huchin", "cubitin", "galletin", "travesierpe", "mayriton", "cantanoche", "cortadon", "teselonte", "alcarrion", "avutarca", "martinebla", "sietelomas", "ballenares", "chupetoso", "pelotazo", "derrapon", "encajon", "tumbon", "relaton", "palosaurio", "algodogo", "piruetina", "tortugon"]
## The six that slept under the Corredor: nobody catches them and nobody meets them wild.
## The legendaries in the order of their pages, which close the bestiary: the three Wayfarers, then the one of the lists.
const LEGEND_PAGES := ["mayriton", "travesierpe", "cantanoche", "ballenares"]
## The ordinary ones whose pages come after those met in the grass and on the road.
const LATE_PAGES := ["cubitin", "galletin"]
## The first forms whose lines close the ordinary ones, before the Old Ones: found once, wild nowhere.
const ONCE_PAGES := ["dudu", "chupetoso", "pelotazo", "derrapon", "encajon", "tumbon", "relaton", "palosaurio", "algodogo", "piruetina", "patty", "tortugon", "legajin"]
const OLD_ONES := ["cortadon", "teselonte", "alcarrion", "avutarca", "martinebla", "sietelomas"]

## What each don does, in the battle's own terms.
const DONS := {
	"fuelle": "one more aliento at the end of every turn",
	"siesta": "its first rest of a fight fills the whole bar",
	"sacudida": "a state lasts one turn less on it",
	"caracter": "its temperament counts double when it has the edge",
	"arranque": "its first technique of a fight costs nothing",
	"caparazon": "resting, it takes a third of a hit instead of half",
	"tenaz": "it cannot be stunned",
}

static var _learns := {}

## id -> {name, element, second (optional: its other element), don (what its line does differently, see
## DONS), hp, attack, defence, speed, techniques [[id, level learnt]] (see learns for all it learns), catch (how readily it takes a
## treat once beaten, 0 to 1), evolves ("" at the end), at (level),
##        branches (optional: temperament -> what it grows into at `at`, in place of evolves)}
const SPECIES := {
	"ciguin": {"name": "Cigüín", "m": 0.3, "element": "viento", "don": "fuelle", "hp": 40, "attack": 48, "defence": 38, "speed": 60, "techniques": [["picotazo", 1], ["rafaga", 1], ["brio", 4], ["calambre", 10], ["despeine", 14], ["soplido", 18], ["zancadilla", 24], ["destello", 30]], "catch": 0.4, "evolves": "cigona", "at": 10},
	"cigona": {"name": "Cigoña", "m": 1, "element": "viento", "don": "fuelle", "hp": 58, "attack": 66, "defence": 52, "speed": 80, "techniques": [["picotazo", 1], ["rafaga", 1], ["brio", 4], ["calambre", 10], ["despeine", 14], ["soplido", 18], ["zancadilla", 24], ["destello", 30]], "catch": 0.4, "evolves": "campanaria", "at": 31},
	"campanaria": {"name": "Campanaria", "m": 1.4, "element": "viento", "don": "fuelle", "second": "luz", "hp": 78, "attack": 88, "defence": 72, "speed": 98, "techniques": [["picotazo", 1], ["rafaga", 1], ["brio", 4], ["calambre", 10], ["despeine", 14], ["soplido", 18], ["zancadilla", 24], ["destello", 30]], "catch": 0.4, "evolves": "", "at": 0},
	"cangrillo": {"name": "Cangrillo", "m": 0.12, "across": "length", "element": "agua", "don": "caparazon", "hp": 44, "attack": 46, "defence": 56, "speed": 40, "techniques": [["pinza", 1], ["chorro", 1], ["guardia", 4], ["rociada", 6], ["chatarrazo", 7], ["buche", 18], ["limadura", 24], ["brio", 30]], "catch": 0.25, "evolves": "pinzarro", "at": 16},
	"pinzarro": {"name": "Pinzarro", "m": 0.4, "across": "length", "element": "agua", "don": "caparazon", "hp": 62, "attack": 68, "defence": 74, "speed": 52, "techniques": [["pinza", 1], ["chorro", 1], ["guardia", 4], ["rociada", 6], ["chatarrazo", 7], ["buche", 18], ["limadura", 24], ["brio", 30]], "catch": 0.25, "evolves": "acequion", "at": 34},
	"acequion": {"name": "Acequión", "m": 1.2, "across": "length", "element": "agua", "don": "caparazon", "second": "metal", "hp": 86, "attack": 84, "defence": 100, "speed": 60, "techniques": [["pinza", 1], ["chorro", 1], ["guardia", 4], ["rociada", 6], ["chatarrazo", 7], ["buche", 18], ["limadura", 24], ["brio", 30]], "catch": 0.25, "evolves": "", "at": 0},
	"chivasco": {"name": "Chivasco", "m": 0.4, "element": "fuego", "don": "arranque", "hp": 39, "attack": 56, "defence": 40, "speed": 52, "techniques": [["embestida", 1], ["ascua", 1], ["amago", 4], ["pedrada", 10], ["chamusquina", 14], ["fogonazo", 18], ["brio", 24], ["parapeto", 30]], "catch": 0.4, "evolves": "cabrasa", "at": 17},
	"cabrasa": {"name": "Cabrasa", "m": 0.9, "element": "fuego", "don": "arranque", "hp": 56, "attack": 78, "defence": 54, "speed": 70, "techniques": [["embestida", 1], ["ascua", 1], ["amago", 4], ["pedrada", 10], ["chamusquina", 14], ["fogonazo", 18], ["brio", 24], ["parapeto", 30]], "catch": 0.4, "evolves": "hornazo", "at": 33},
	"hornazo": {"name": "Hornazo", "m": 1.3, "element": "fuego", "don": "arranque", "second": "roca", "hp": 80, "attack": 104, "defence": 74, "speed": 78, "techniques": [["embestida", 1], ["ascua", 1], ["amago", 4], ["pedrada", 10], ["chamusquina", 14], ["fogonazo", 18], ["brio", 24], ["parapeto", 30]], "catch": 0.4, "evolves": "", "at": 0},
	"cardillo": {"name": "Cardillo", "m": 0.15, "across": "length", "element": "planta", "don": "sacudida", "hp": 46, "attack": 44, "defence": 52, "speed": 45, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 4], ["susto", 10], ["enredo", 14], ["savia", 18], ["zancadilla", 24], ["polvareda", 30]], "catch": 0.4, "evolves": "erizal", "at": 18},
	"erizal": {"name": "Erizal", "m": 0.3, "across": "length", "element": "planta", "don": "sacudida", "hp": 66, "attack": 62, "defence": 72, "speed": 58, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 4], ["susto", 10], ["enredo", 14], ["savia", 18], ["zancadilla", 24], ["polvareda", 30]], "catch": 0.4, "evolves": "cardonal", "at": 35},
	"cardonal": {"name": "Cardonal", "m": 1.5, "across": "length", "element": "planta", "don": "sacudida", "second": "tierra", "hp": 90, "attack": 82, "defence": 96, "speed": 66, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 4], ["susto", 10], ["enredo", 14], ["savia", 18], ["zancadilla", 24], ["polvareda", 30]], "catch": 0.4, "evolves": "", "at": 0},
	"parlotin": {"name": "Parlotín", "m": 0.2, "element": "planta", "don": "caracter", "hp": 42, "attack": 48, "defence": 42, "speed": 54, "techniques": [["picotazo", 1], ["pincho", 1], ["amago", 5], ["rafaga", 10], ["enredo", 14], ["savia", 20], ["soplido", 26]], "catch": 0.25, "evolves": "parlanchon", "at": 16},
	"parlanchon": {"name": "Parlanchón", "m": 0.35, "element": "planta", "don": "caracter", "hp": 58, "attack": 67, "defence": 56, "speed": 71, "techniques": [["picotazo", 1], ["pincho", 1], ["amago", 5], ["rafaga", 10], ["enredo", 14], ["savia", 20], ["soplido", 26]], "catch": 0.25, "evolves": "", "at": 32,
		"branches": {"madrugador": "pregonal", "siestero": "siestal", "trasnochador": "verbenal"}},
	"pregonal": {"name": "Pregonal", "m": 0.7, "element": "luz", "don": "caracter", "second": "viento", "hp": 70, "attack": 90, "defence": 66, "speed": 94, "techniques": [["picotazo", 1], ["pincho", 1], ["amago", 5], ["rafaga", 10], ["contraluz", 14], ["destello", 16], ["savia", 20], ["soplido", 26], ["clarear", 30]], "catch": 0.25, "evolves": "", "at": 0},
	"siestal": {"name": "Siestal", "m": 0.6, "element": "planta", "don": "caracter", "hp": 94, "attack": 72, "defence": 96, "speed": 58, "techniques": [["picotazo", 1], ["pincho", 1], ["amago", 5], ["rafaga", 10], ["enredo", 14], ["guardia", 16], ["savia", 20], ["soplido", 26], ["polvareda", 30]], "catch": 0.25, "evolves": "", "at": 0},
	"verbenal": {"name": "Chulapal", "m": 0.7, "element": "rayo", "don": "caracter", "second": "oscuridad", "hp": 68, "attack": 94, "defence": 64, "speed": 94, "techniques": [["picotazo", 1], ["pincho", 1], ["amago", 5], ["rafaga", 10], ["coco", 14], ["calambrazo", 14], ["calambre", 16], ["savia", 20], ["soplido", 26], ["descarga", 30]], "catch": 0.25, "evolves": "", "at": 0},
	"madejo": {"name": "Madejo", "m": 0.2, "across": "length", "element": "planta", "don": "siesta", "hp": 48, "attack": 48, "defence": 52, "speed": 42, "techniques": [["embestida", 1], ["pincho", 1], ["zancadilla", 5], ["guardia", 9], ["savia", 14], ["amago", 20], ["polvareda", 28], ["enredo", 36]], "catch": 0.4, "evolves": "sedalia", "at": 20},
	"sedalia": {"name": "Sedalia", "m": 0.5, "across": "wingspan", "element": "planta", "don": "siesta", "second": "viento", "hp": 70, "attack": 72, "defence": 74, "speed": 74, "techniques": [["embestida", 1], ["pincho", 1], ["zancadilla", 5], ["guardia", 9], ["savia", 14], ["amago", 20], ["polvareda", 28], ["enredo", 36]], "catch": 0.4, "evolves": "", "at": 0},
	"liebarro": {"name": "Liebarro", "m": 0.45, "element": "tierra", "don": "arranque", "hp": 48, "attack": 50, "defence": 46, "speed": 62, "techniques": [["embestida", 1], ["lodazo", 1], ["zancadilla", 5], ["polvareda", 12], ["secarral", 14], ["brio", 18], ["soplido", 26]], "catch": 0.5, "evolves": "barrizal", "at": 19},
	"barrizal": {"name": "Barrizal", "m": 0.8, "element": "tierra", "don": "arranque", "hp": 62, "attack": 66, "defence": 58, "speed": 72, "techniques": [["embestida", 1], ["lodazo", 1], ["zancadilla", 5], ["polvareda", 12], ["secarral", 14], ["brio", 18], ["soplido", 26]], "catch": 0.5, "evolves": "praderon", "at": 36},
	"praderon": {"name": "Praderón", "m": 1.3, "element": "tierra", "don": "arranque", "hp": 86, "attack": 84, "defence": 76, "speed": 87, "techniques": [["embestida", 1], ["lodazo", 1], ["zancadilla", 5], ["polvareda", 12], ["secarral", 14], ["brio", 18], ["soplido", 26]], "catch": 0.5, "evolves": "", "at": 0},
	"chispin": {"name": "Chispín", "m": 0.14, "element": "rayo", "don": "fuelle", "hp": 42, "attack": 52, "defence": 38, "speed": 60, "techniques": [["picotazo", 1], ["calambre", 1], ["brio", 4], ["fichar", 6], ["rafaga", 7], ["calambrazo", 14], ["descarga", 18], ["soplido", 24], ["zancadilla", 30]], "catch": 0.25, "evolves": "chisparron", "at": 15},
	"chisparron": {"name": "Chisparrón", "m": 0.3, "element": "rayo", "don": "fuelle", "hp": 56, "attack": 72, "defence": 50, "speed": 80, "techniques": [["picotazo", 1], ["calambre", 1], ["brio", 4], ["fichar", 6], ["rafaga", 7], ["calambrazo", 14], ["descarga", 18], ["soplido", 24], ["zancadilla", 30]], "catch": 0.25, "evolves": "relampardal", "at": 30},
	"relampardal": {"name": "Relampardal", "m": 0.9, "across": "wingspan", "element": "rayo", "don": "fuelle", "second": "viento", "hp": 76, "attack": 96, "defence": 68, "speed": 96, "techniques": [["picotazo", 1], ["calambre", 1], ["brio", 4], ["fichar", 6], ["rafaga", 7], ["calambrazo", 14], ["descarga", 18], ["soplido", 24], ["zancadilla", 30]], "catch": 0.25, "evolves": "", "at": 0},
	"lagarroca": {"name": "Lagarroca", "m": 0.2, "across": "length", "element": "roca", "don": "tenaz", "hp": 46, "attack": 46, "defence": 58, "speed": 36, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["fichar", 6], ["ascua", 7], ["corral", 14], ["parapeto", 18], ["polvareda", 24], ["brio", 30]], "catch": 0.25, "evolves": "lagarrisco", "at": 18},
	"lagarrisco": {"name": "Lagarrisco", "m": 0.6, "across": "length", "element": "roca", "don": "tenaz", "hp": 64, "attack": 66, "defence": 78, "speed": 48, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["fichar", 6], ["ascua", 7], ["corral", 14], ["parapeto", 18], ["polvareda", 24], ["brio", 30]], "catch": 0.25, "evolves": "murallon", "at": 36},
	"murallon": {"name": "Murallón", "m": 2.2, "across": "length", "element": "roca", "don": "tenaz", "second": "tierra", "hp": 88, "attack": 84, "defence": 104, "speed": 56, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["fichar", 6], ["ascua", 7], ["corral", 14], ["parapeto", 18], ["polvareda", 24], ["brio", 30]], "catch": 0.25, "evolves": "", "at": 0},
	"lucerna": {"name": "Lucerna", "m": 0.1, "element": "luz", "don": "sacudida", "hp": 44, "attack": 50, "defence": 42, "speed": 56, "techniques": [["embestida", 1], ["destello", 1], ["amago", 5], ["clarear", 12], ["contraluz", 14], ["soplido", 18], ["descarga", 26]], "catch": 0.45, "evolves": "farolera", "at": 21},
	"farolera": {"name": "Farolera", "m": 0.5, "element": "luz", "don": "sacudida", "second": "fuego", "hp": 66, "attack": 78, "defence": 64, "speed": 82, "techniques": [["embestida", 1], ["destello", 1], ["amago", 5], ["clarear", 12], ["contraluz", 14], ["soplido", 18], ["descarga", 26]], "catch": 0.45, "evolves": "", "at": 0},
	"nocturcio": {"name": "Nocturcio", "m": 0.25, "element": "oscuridad", "don": "siesta", "hp": 40, "attack": 52, "defence": 38, "speed": 60, "techniques": [["mordisco", 1], ["susto", 1], ["zancadilla", 6], ["acecho", 12], ["coco", 14], ["amago", 18], ["soplido", 26]], "catch": 0.4, "evolves": "trasnochon", "at": 22},
	"trasnochon": {"name": "Trasnochón", "m": 0.7, "across": "wingspan", "element": "oscuridad", "don": "siesta", "second": "viento", "hp": 62, "attack": 80, "defence": 58, "speed": 90, "techniques": [["mordisco", 1], ["susto", 1], ["zancadilla", 6], ["acecho", 12], ["coco", 14], ["amago", 18], ["soplido", 26]], "catch": 0.4, "evolves": "", "at": 0},
	"latacol": {"name": "Latacol", "m": 0.12, "element": "metal", "don": "caparazon", "hp": 46, "attack": 44, "defence": 54, "speed": 28, "techniques": [["embestida", 1], ["chatarrazo", 1], ["guardia", 4], ["limadura", 12], ["abollon", 14], ["parapeto", 18], ["zancadilla", 26], ["tembleque", 34]], "catch": 0.45, "evolves": "bidoncol", "at": 20},
	"bidoncol": {"name": "Bidoncol", "m": 0.9, "element": "metal", "don": "caparazon", "second": "roca", "hp": 76, "attack": 70, "defence": 96, "speed": 46, "techniques": [["embestida", 1], ["chatarrazo", 1], ["guardia", 4], ["limadura", 12], ["abollon", 14], ["parapeto", 18], ["zancadilla", 26], ["tembleque", 34]], "catch": 0.45, "evolves": "", "at": 0},
	"barbillo": {"name": "Barbillo", "m": 0.25, "across": "length", "element": "agua", "don": "siesta", "hp": 46, "attack": 44, "defence": 48, "speed": 44, "techniques": [["embestida", 1], ["chorro", 1], ["guardia", 5], ["chatarrazo", 11], ["rociada", 14], ["buche", 18], ["brio", 26]], "catch": 0.5, "evolves": "barbazo", "at": 13},
	"barbazo": {"name": "Barbazo", "m": 0.8, "across": "length", "element": "agua", "don": "siesta", "second": "metal", "hp": 76, "attack": 72, "defence": 82, "speed": 58, "techniques": [["embestida", 1], ["chorro", 1], ["guardia", 5], ["chatarrazo", 11], ["rociada", 14], ["buche", 18], ["brio", 26]], "catch": 0.3, "evolves": "", "at": 0},
	"chatarraca": {"name": "Chatarraca", "m": 0.45, "across": "length", "element": "metal", "don": "arranque", "second": "viento", "hp": 44, "attack": 58, "defence": 40, "speed": 70, "techniques": [["picotazo", 1], ["chatarrazo", 1], ["zancadilla", 6], ["rafaga", 10], ["abollon", 14], ["limadura", 16], ["soplido", 24], ["tembleque", 34]], "catch": 0.35, "evolves": "urracero", "at": 25},
	"muellin": {"name": "Muellín", "m": 0.25, "element": "tierra", "don": "sacudida", "second": "metal", "hp": 50, "attack": 52, "defence": 50, "speed": 56, "techniques": [["embestida", 1], ["lodazo", 1], ["zancadilla", 5], ["chatarrazo", 10], ["secarral", 14], ["brio", 16], ["polvareda", 24], ["tembleque", 34]], "catch": 0.45, "evolves": "somierana", "at": 24},
	"castasca": {"name": "Castasca", "m": 0.1, "element": "fuego", "don": "caparazon", "hp": 46, "attack": 50, "defence": 52, "speed": 38, "techniques": [["embestida", 1], ["ascua", 1], ["guardia", 5], ["chamusquina", 12], ["fogonazo", 18], ["savia", 22], ["brio", 28]], "catch": 0.3, "evolves": "castanazo", "at": 24},
	"castanazo": {"name": "Castañazo", "m": 0.5, "element": "fuego", "second": "planta", "don": "caparazon", "hp": 76, "attack": 78, "defence": 82, "speed": 52, "techniques": [["embestida", 1], ["ascua", 1], ["guardia", 5], ["chamusquina", 12], ["fogonazo", 18], ["savia", 22], ["brio", 28]], "catch": 0.3, "evolves": "", "at": 0},
	"aceitun": {"name": "Aceitún", "m": 0.05, "element": "planta", "don": "sacudida", "hp": 44, "attack": 46, "defence": 50, "speed": 48, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["enredo", 12], ["pedrada", 16], ["savia", 20], ["parapeto", 26]], "catch": 0.4, "evolves": "olivarro", "at": 22},
	"olivarro": {"name": "Olivarro", "m": 1.8, "element": "planta", "second": "roca", "don": "sacudida", "hp": 82, "attack": 72, "defence": 88, "speed": 46, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["enredo", 12], ["pedrada", 16], ["savia", 20], ["parapeto", 26]], "catch": 0.4, "evolves": "", "at": 0},
	"patuco": {"name": "Patuco", "m": 0.15, "element": "agua", "second": "viento", "don": "fuelle", "hp": 42, "attack": 46, "defence": 40, "speed": 58, "techniques": [["picotazo", 1], ["chorro", 1], ["zancadilla", 5], ["rafaga", 9], ["rociada", 13], ["buche", 18], ["soplido", 24]], "catch": 0.4, "evolves": "anadon", "at": 21},
	"anadon": {"name": "Anadón", "m": 0.6, "element": "agua", "second": "viento", "don": "fuelle", "hp": 68, "attack": 74, "defence": 62, "speed": 86, "techniques": [["picotazo", 1], ["chorro", 1], ["zancadilla", 5], ["rafaga", 9], ["rociada", 13], ["buche", 18], ["soplido", 24]], "catch": 0.4, "evolves": "", "at": 0},
	"urracero": {"name": "Urracero", "m": 0.7, "across": "length", "element": "metal", "second": "viento", "don": "arranque", "hp": 64, "attack": 82, "defence": 60, "speed": 90, "techniques": [["picotazo", 1], ["chatarrazo", 1], ["zancadilla", 6], ["rafaga", 10], ["abollon", 14], ["limadura", 16], ["soplido", 24], ["tembleque", 34]], "catch": 0.3, "evolves": "", "at": 0},
	"somierana": {"name": "Somierana", "m": 1.3, "across": "length", "element": "tierra", "second": "metal", "don": "sacudida", "hp": 78, "attack": 76, "defence": 76, "speed": 66, "techniques": [["embestida", 1], ["lodazo", 1], ["zancadilla", 5], ["chatarrazo", 10], ["secarral", 14], ["brio", 16], ["polvareda", 24], ["tembleque", 34]], "catch": 0.3, "evolves": "", "at": 0},
	"torrejin": {"name": "Torrejín", "m": 0.2, "element": "roca", "don": "tenaz", "hp": 48, "attack": 44, "defence": 60, "speed": 32, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["fichar", 8], ["parapeto", 14], ["corral", 14], ["chatarrazo", 18], ["polvareda", 24], ["brio", 30]], "catch": 0.35, "evolves": "torreon", "at": 23},
	"torreon": {"name": "Torreón", "m": 6, "element": "roca", "second": "metal", "don": "tenaz", "hp": 84, "attack": 74, "defence": 100, "speed": 38, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["fichar", 8], ["parapeto", 14], ["corral", 14], ["chatarrazo", 18], ["polvareda", 24], ["brio", 30]], "catch": 0.35, "evolves": "", "at": 0},
	"vencejin": {"name": "Vencejín", "m": 0.15, "element": "viento", "don": "arranque", "hp": 38, "attack": 52, "defence": 36, "speed": 64, "techniques": [["picotazo", 1], ["rafaga", 1], ["zancadilla", 5], ["soplido", 10], ["calambre", 14], ["despeine", 14], ["brio", 18], ["descarga", 24]], "catch": 0.35, "evolves": "vencejet", "at": 22},
	"vencejet": {"name": "Vencejet", "m": 0.45, "across": "wingspan", "element": "viento", "second": "rayo", "don": "arranque", "hp": 58, "attack": 84, "defence": 52, "speed": 100, "techniques": [["picotazo", 1], ["rafaga", 1], ["zancadilla", 5], ["soplido", 10], ["calambre", 14], ["despeine", 14], ["brio", 18], ["descarga", 24]], "catch": 0.35, "evolves": "", "at": 0},
	"callejin": {"name": "Callejín", "m": 0.25, "element": "oscuridad", "don": "siesta", "hp": 42, "attack": 52, "defence": 40, "speed": 58, "techniques": [["mordisco", 1], ["susto", 1], ["amago", 5], ["coco", 11], ["acecho", 15], ["pedrada", 20], ["zancadilla", 26]], "catch": 0.3, "evolves": "tejagato", "at": 23},
	"tejagato": {"name": "Tejagato", "m": 0.6, "across": "length", "element": "oscuridad", "second": "roca", "don": "siesta", "hp": 70, "attack": 84, "defence": 70, "speed": 76, "techniques": [["mordisco", 1], ["susto", 1], ["amago", 5], ["coco", 11], ["acecho", 15], ["pedrada", 20], ["zancadilla", 26]], "catch": 0.3, "evolves": "", "at": 0},
	"tortillin": {"name": "Tortillín", "m": 0.25, "across": "length", "element": "tierra", "second": "fuego", "don": "siesta", "hp": 64, "attack": 58, "defence": 66, "speed": 44, "techniques": [["embestida", 1], ["lodazo", 1], ["guardia", 5], ["ascua", 9], ["secarral", 14], ["fogonazo", 19], ["brio", 25], ["polvareda", 36]], "catch": 0.15, "evolves": "", "at": 0},
	"huchin": {"name": "Huchín", "m": 0.3, "element": "tierra", "don": "tenaz", "hp": 72, "attack": 58, "defence": 70, "speed": 40, "techniques": [["embestida", 1], ["lodazo", 1], ["guardia", 4], ["polvareda", 12], ["fichar", 18], ["brio", 26], ["tembleque", 34], ["secarral", 36]], "catch": 0.3, "evolves": "", "at": 0},
	"travesierpe": {"name": "Travesierpe", "m": 6, "across": "length", "element": "metal", "don": "arranque", "second": "rayo", "hp": 88, "attack": 96, "defence": 84, "speed": 96, "techniques": [["mordisco", 1], ["calambre", 1], ["descarga", 1], ["zancadilla", 1], ["limadura", 1], ["brio", 1], ["abollon", 1]], "catch": 0.4, "evolves": "", "at": 0, "legend": true},
	"mayriton": {"name": "Mayritón", "m": 3.5, "across": "length", "element": "agua", "don": "caparazon", "second": "fuego", "hp": 94, "attack": 92, "defence": 102, "speed": 76, "techniques": [["mordisco", 1], ["chorro", 1], ["ascua", 1], ["buche", 1], ["guardia", 1], ["chamusquina", 1], ["rociada", 1]], "catch": 0.4, "evolves": "", "at": 0, "legend": true},
	"cantanoche": {"name": "Cantanoche", "m": 3, "element": "oscuridad", "don": "fuelle", "second": "luz", "hp": 92, "attack": 94, "defence": 88, "speed": 90, "techniques": [["embestida", 1], ["susto", 1], ["destello", 1], ["acecho", 1], ["clarear", 1], ["coco", 1], ["contraluz", 1]], "catch": 0.4, "evolves": "", "at": 0, "legend": true},
	"ballenares": {"name": "Ballenares", "m": 18, "across": "length", "element": "agua", "don": "caparazon", "second": "planta", "hp": 124, "attack": 84, "defence": 96, "speed": 60, "techniques": [["embestida", 1], ["chorro", 1], ["pincho", 1], ["buche", 1], ["guardia", 1], ["savia", 1], ["rociada", 1]], "catch": 0.4, "evolves": "", "at": 0, "legend": true},
	"regalin": {"name": "Regalín", "m": 0.3, "element": "luz", "don": "caparazon", "hp": 46, "attack": 44, "defence": 50, "speed": 42, "techniques": [["embestida", 1], ["destello", 1], ["guardia", 4], ["clarear", 10], ["mordisco", 14], ["contraluz", 18], ["brio", 26]], "catch": 0.25, "evolves": "lazileo", "at": 16},
	"lazileo": {"name": "Lazadín", "m": 0.6, "element": "luz", "don": "caparazon", "hp": 64, "attack": 64, "defence": 66, "speed": 58, "techniques": [["embestida", 1], ["destello", 1], ["guardia", 4], ["clarear", 10], ["mordisco", 14], ["contraluz", 18], ["brio", 26]], "catch": 0.25, "evolves": "navileon", "at": 34},
	"navileon": {"name": "Navileón", "m": 1.2, "element": "luz", "don": "caparazon", "second": "planta", "hp": 88, "attack": 86, "defence": 84, "speed": 72, "techniques": [["embestida", 1], ["destello", 1], ["guardia", 4], ["clarear", 10], ["mordisco", 14], ["contraluz", 18], ["brio", 26]], "catch": 0.25, "evolves": "", "at": 0},
	"cernillo": {"name": "Cernillo", "m": 0.2, "element": "viento", "don": "tenaz", "hp": 40, "attack": 52, "defence": 38, "speed": 58, "techniques": [["picotazo", 1], ["rafaga", 1], ["fichar", 5], ["pedrada", 11], ["despeine", 14], ["soplido", 16], ["brio", 22], ["parapeto", 28]], "catch": 0.4, "evolves": "planeon", "at": 17},
	"planeon": {"name": "Planeón", "m": 0.7, "across": "wingspan", "element": "viento", "don": "tenaz", "hp": 56, "attack": 72, "defence": 52, "speed": 77, "techniques": [["picotazo", 1], ["rafaga", 1], ["fichar", 5], ["pedrada", 11], ["despeine", 14], ["soplido", 16], ["brio", 22], ["parapeto", 28]], "catch": 0.4, "evolves": "mangaviento", "at": 33},
	"mangaviento": {"name": "Mangaviento", "m": 1.3, "across": "wingspan", "element": "viento", "don": "tenaz", "second": "roca", "hp": 76, "attack": 96, "defence": 72, "speed": 89, "techniques": [["picotazo", 1], ["rafaga", 1], ["fichar", 5], ["pedrada", 11], ["despeine", 14], ["soplido", 16], ["brio", 22], ["parapeto", 28]], "catch": 0.4, "evolves": "", "at": 0},
	"maletin": {"name": "Maletín", "m": 0.55, "element": "oscuridad", "don": "caparazon", "hp": 50, "attack": 44, "defence": 58, "speed": 36, "techniques": [["embestida", 1], ["susto", 1], ["guardia", 5], ["chatarrazo", 12], ["coco", 15], ["acecho", 20], ["limadura", 27], ["tembleque", 34]], "catch": 0.35, "evolves": "extravion", "at": 25},
	"extravion": {"name": "Extravión", "m": 0.8, "element": "oscuridad", "don": "caparazon", "second": "metal", "hp": 80, "attack": 72, "defence": 96, "speed": 46, "techniques": [["embestida", 1], ["susto", 1], ["guardia", 5], ["chatarrazo", 12], ["coco", 15], ["acecho", 20], ["limadura", 27], ["tembleque", 34]], "catch": 0.35, "evolves": "", "at": 0},
	"antenillo": {"name": "Antenillo", "m": 0.1, "element": "rayo", "don": "fuelle", "hp": 38, "attack": 54, "defence": 36, "speed": 60, "techniques": [["mordisco", 1], ["calambre", 1], ["zancadilla", 5], ["chatarrazo", 11], ["calambrazo", 14], ["descarga", 16], ["amago", 21], ["limadura", 28]], "catch": 0.45, "evolves": "radiogrillo", "at": 22},
	"radiogrillo": {"name": "Radiogrillo", "m": 0.4, "element": "rayo", "don": "fuelle", "second": "metal", "hp": 62, "attack": 84, "defence": 64, "speed": 84, "techniques": [["mordisco", 1], ["calambre", 1], ["zancadilla", 5], ["chatarrazo", 11], ["calambrazo", 14], ["descarga", 16], ["amago", 21], ["limadura", 28]], "catch": 0.45, "evolves": "", "at": 0},
	"estelilla": {"name": "Estelilla", "m": 0.5, "across": "length", "element": "viento", "don": "fuelle", "second": "luz", "hp": 48, "attack": 56, "defence": 44, "speed": 64, "techniques": [["rafaga", 1], ["destello", 1], ["amago", 6], ["soplido", 12], ["despeine", 14], ["clarear", 18], ["contraluz", 24], ["zancadilla", 30]], "catch": 0.2, "evolves": "", "at": 0},
	"cuartillo": {"name": "Cuartillo", "m": 0.21, "element": "luz", "don": "sacudida", "hp": 40, "attack": 52, "defence": 38, "speed": 58, "techniques": [["embestida", 1], ["destello", 1], ["amago", 5], ["rafaga", 11], ["contraluz", 15], ["clarear", 20], ["soplido", 26]], "catch": 0.4, "evolves": "incunablo", "at": 27},
	"incunablo": {"name": "Incunablo", "m": 0.7, "across": "wingspan", "element": "luz", "don": "sacudida", "second": "viento", "hp": 66, "attack": 84, "defence": 62, "speed": 82, "techniques": [["embestida", 1], ["destello", 1], ["amago", 5], ["rafaga", 11], ["contraluz", 15], ["clarear", 20], ["soplido", 26]], "catch": 0.4, "evolves": "", "at": 0},
	"espartin": {"name": "Espartín", "m": 0.3, "element": "planta", "don": "sacudida", "hp": 44, "attack": 50, "defence": 46, "speed": 48, "techniques": [["embestida", 1], ["pincho", 1], ["zancadilla", 5], ["lodazo", 11], ["enredo", 15], ["savia", 21], ["polvareda", 27]], "catch": 0.45, "evolves": "alpargaton", "at": 31},
	"alpargaton": {"name": "Alpargatón", "m": 1.6, "across": "length", "element": "planta", "don": "sacudida", "second": "tierra", "hp": 76, "attack": 84, "defence": 78, "speed": 56, "techniques": [["embestida", 1], ["pincho", 1], ["zancadilla", 5], ["lodazo", 11], ["enredo", 15], ["savia", 21], ["polvareda", 27]], "catch": 0.45, "evolves": "", "at": 0},
	"chicharrin": {"name": "Chicharrín", "m": 0.08, "element": "fuego", "don": "fuelle", "hp": 38, "attack": 54, "defence": 36, "speed": 60, "techniques": [["mordisco", 1], ["ascua", 1], ["amago", 5], ["rafaga", 11], ["chamusquina", 16], ["fogonazo", 22], ["soplido", 28], ["brio", 33]], "catch": 0.4, "evolves": "achicharron", "at": 32},
	"achicharron": {"name": "Achicharrón", "m": 0.3, "element": "fuego", "don": "fuelle", "hp": 54, "attack": 74, "defence": 50, "speed": 79, "techniques": [["mordisco", 1], ["ascua", 1], ["amago", 5], ["rafaga", 11], ["chamusquina", 16], ["fogonazo", 22], ["soplido", 28], ["brio", 33]], "catch": 0.4, "evolves": "caniculon", "at": 42},
	"caniculon": {"name": "Caniculón", "m": 1.2, "across": "wingspan", "element": "fuego", "don": "fuelle", "second": "viento", "hp": 74, "attack": 100, "defence": 66, "speed": 93, "techniques": [["mordisco", 1], ["ascua", 1], ["amago", 5], ["rafaga", 11], ["chamusquina", 16], ["fogonazo", 22], ["soplido", 28], ["brio", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"juncalin": {"name": "Juncalín", "m": 0.5, "element": "planta", "don": "siesta", "hp": 46, "attack": 46, "defence": 52, "speed": 44, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["chorro", 10], ["enredo", 15], ["savia", 21], ["buche", 27], ["brio", 33]], "catch": 0.4, "evolves": "espadanon", "at": 36},
	"espadanon": {"name": "Espadañón", "m": 1.5, "element": "planta", "don": "siesta", "second": "agua", "hp": 82, "attack": 78, "defence": 84, "speed": 50, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["chorro", 10], ["enredo", 15], ["savia", 21], ["buche", 27], ["brio", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"altavocin": {"name": "Altavocín", "m": 0.2, "element": "rayo", "don": "fuelle", "hp": 40, "attack": 54, "defence": 38, "speed": 56, "techniques": [["embestida", 1], ["calambre", 1], ["amago", 5], ["susto", 11], ["calambrazo", 14], ["descarga", 17], ["acecho", 23], ["coco", 29], ["brio", 34], ["tembleque", 34]], "catch": 0.4, "evolves": "bafleton", "at": 40},
	"bafleton": {"name": "Bafletón", "m": 1.4, "element": "rayo", "don": "fuelle", "second": "oscuridad", "hp": 78, "attack": 90, "defence": 70, "speed": 56, "techniques": [["embestida", 1], ["calambre", 1], ["amago", 5], ["susto", 11], ["calambrazo", 14], ["descarga", 17], ["acecho", 23], ["coco", 29], ["brio", 34], ["tembleque", 34]], "catch": 0.4, "evolves": "", "at": 0},
	"cortadon": {"name": "Cortadón", "m": 3.5, "element": "viento", "don": "tenaz", "second": "roca", "hp": 96, "attack": 98, "defence": 100, "speed": 78, "techniques": [["picotazo", 1], ["rafaga", 1], ["pedrada", 1], ["parapeto", 1], ["soplido", 1], ["brio", 1], ["fichar", 1], ["despeine", 1]], "catch": 0.0, "evolves": "", "at": 0, "old": true},
	"teselonte": {"name": "Teselonte", "m": 3, "across": "length", "element": "luz", "don": "caparazon", "second": "roca", "hp": 100, "attack": 92, "defence": 104, "speed": 76, "techniques": [["embestida", 1], ["destello", 1], ["pedrada", 1], ["parapeto", 1], ["contraluz", 1], ["clarear", 1], ["guardia", 1]], "catch": 0.0, "evolves": "", "at": 0, "old": true},
	"alcarrion": {"name": "Alcarrión", "m": 4, "across": "length", "element": "tierra", "don": "arranque", "second": "luz", "hp": 104, "attack": 100, "defence": 96, "speed": 72, "techniques": [["embestida", 1], ["lodazo", 1], ["destello", 1], ["polvareda", 1], ["brio", 1], ["secarral", 1], ["contraluz", 1]], "catch": 0.0, "evolves": "", "at": 0, "old": true},
	"avutarca": {"name": "Avutarca", "m": 5, "across": "length", "element": "fuego", "don": "caracter", "second": "tierra", "hp": 100, "attack": 104, "defence": 92, "speed": 76, "techniques": [["picotazo", 1], ["ascua", 1], ["lodazo", 1], ["brio", 1], ["fogonazo", 1], ["polvareda", 1], ["amago", 1], ["chamusquina", 1]], "catch": 0.0, "evolves": "", "at": 0, "old": true},
	"martinebla": {"name": "Martinebla", "m": 6, "element": "agua", "don": "arranque", "second": "oscuridad", "hp": 96, "attack": 98, "defence": 84, "speed": 94, "techniques": [["picotazo", 1], ["chorro", 1], ["susto", 1], ["rociada", 1], ["acecho", 1], ["coco", 1], ["brio", 1], ["buche", 1]], "catch": 0.0, "evolves": "", "at": 0, "old": true},
	"sietelomas": {"name": "Sietelomas", "m": 30, "across": "length", "element": "rayo", "don": "siesta", "second": "oscuridad", "hp": 108, "attack": 96, "defence": 100, "speed": 68, "techniques": [["mordisco", 1], ["calambre", 1], ["susto", 1], ["descarga", 1], ["acecho", 1], ["coco", 1], ["brio", 1], ["calambrazo", 1]], "catch": 0.0, "evolves": "", "at": 0, "old": true},
	"raposin": {"name": "Raposín", "m": 0.3, "element": "tierra", "don": "arranque", "hp": 42, "attack": 52, "defence": 38, "speed": 56, "techniques": [["mordisco", 1], ["lodazo", 1], ["amago", 5], ["susto", 11], ["secarral", 15], ["acecho", 21], ["polvareda", 27]], "catch": 0.35, "evolves": "raposal", "at": 30},
	"raposal": {"name": "Raposal", "m": 0.7, "element": "tierra", "don": "arranque", "second": "oscuridad", "hp": 66, "attack": 86, "defence": 60, "speed": 82, "techniques": [["mordisco", 1], ["lodazo", 1], ["amago", 5], ["susto", 11], ["secarral", 15], ["acecho", 21], ["polvareda", 27]], "catch": 0.35, "evolves": "", "at": 0},
	"churrin": {"name": "Churrín", "m": 0.2, "element": "fuego", "don": "fuelle", "hp": 44, "attack": 52, "defence": 40, "speed": 52, "techniques": [["embestida", 1], ["ascua", 1], ["zancadilla", 5], ["pedrada", 11], ["chamusquina", 16], ["parapeto", 22], ["fogonazo", 28], ["brio", 33]], "catch": 0.4, "evolves": "porrazo", "at": 42},
	"porrazo": {"name": "Porrazo", "m": 0.6, "element": "fuego", "don": "fuelle", "second": "roca", "hp": 80, "attack": 92, "defence": 78, "speed": 44, "techniques": [["embestida", 1], ["ascua", 1], ["zancadilla", 5], ["pedrada", 11], ["chamusquina", 16], ["parapeto", 22], ["fogonazo", 28], ["brio", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"garabato": {"name": "Garabato", "m": 0.4, "element": "oscuridad", "don": "arranque", "hp": 40, "attack": 54, "defence": 38, "speed": 56, "techniques": [["embestida", 1], ["susto", 1], ["amago", 5], ["destello", 11], ["acecho", 16], ["contraluz", 22], ["coco", 28], ["clarear", 33]], "catch": 0.4, "evolves": "grafiton", "at": 39},
	"grafiton": {"name": "Grafitón", "m": 2, "element": "oscuridad", "don": "arranque", "second": "luz", "hp": 70, "attack": 88, "defence": 64, "speed": 72, "techniques": [["embestida", 1], ["susto", 1], ["amago", 5], ["destello", 11], ["acecho", 16], ["contraluz", 22], ["coco", 28], ["clarear", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"legionin": {"name": "Legionín", "m": 0.05, "across": "length", "element": "tierra", "don": "tenaz", "hp": 44, "attack": 50, "defence": 56, "speed": 38, "techniques": [["pinza", 1], ["lodazo", 1], ["guardia", 4], ["chatarrazo", 10], ["polvareda", 16], ["brio", 22], ["limadura", 28], ["secarral", 32]], "catch": 0.35, "evolves": "centuron", "at": 24},
	"centuron": {"name": "Centurón", "m": 0.3, "element": "tierra", "don": "tenaz", "hp": 60, "attack": 68, "defence": 78, "speed": 51, "techniques": [["pinza", 1], ["lodazo", 1], ["guardia", 4], ["chatarrazo", 10], ["polvareda", 16], ["brio", 22], ["limadura", 28], ["secarral", 32]], "catch": 0.35, "evolves": "pretorion", "at": 38},
	"pretorion": {"name": "Pretorión", "m": 1.1, "element": "tierra", "don": "tenaz", "second": "metal", "hp": 84, "attack": 84, "defence": 98, "speed": 53, "techniques": [["pinza", 1], ["lodazo", 1], ["guardia", 4], ["chatarrazo", 10], ["polvareda", 16], ["brio", 22], ["limadura", 28], ["secarral", 32]], "catch": 0.35, "evolves": "", "at": 0},
	"yesin": {"name": "Yesín", "m": 0.2, "element": "roca", "don": "caparazon", "hp": 46, "attack": 44, "defence": 62, "speed": 36, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["destello", 10], ["corral", 14], ["parapeto", 16], ["contraluz", 22], ["clarear", 28], ["brio", 33]], "catch": 0.35, "evolves": "cristalejo", "at": 28},
	"cristalejo": {"name": "Cristalejo", "m": 0.5, "element": "roca", "don": "caparazon", "second": "luz", "hp": 62, "attack": 62, "defence": 84, "speed": 49, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["destello", 10], ["corral", 14], ["parapeto", 16], ["contraluz", 22], ["clarear", 28], ["brio", 33]], "catch": 0.35, "evolves": "rosayeso", "at": 42},
	"rosayeso": {"name": "Rosayeso", "m": 1.2, "across": "length", "element": "roca", "don": "caparazon", "second": "luz", "hp": 84, "attack": 86, "defence": 110, "speed": 53, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["destello", 10], ["corral", 14], ["parapeto", 16], ["contraluz", 22], ["clarear", 28], ["brio", 33]], "catch": 0.35, "evolves": "", "at": 0},
	"cubillo": {"name": "Cubillo", "m": 0.2, "element": "agua", "don": "sacudida", "hp": 42, "attack": 50, "defence": 44, "speed": 52, "techniques": [["embestida", 1], ["chorro", 1], ["zancadilla", 5], ["chatarrazo", 11], ["buche", 16], ["limadura", 22], ["rociada", 28], ["brio", 33]], "catch": 0.4, "evolves": "barrenon", "at": 28},
	"barrenon": {"name": "Barreñón", "m": 0.6, "across": "length", "element": "agua", "don": "sacudida", "second": "metal", "hp": 60, "attack": 68, "defence": 70, "speed": 59, "techniques": [["embestida", 1], ["chorro", 1], ["zancadilla", 5], ["chatarrazo", 11], ["buche", 16], ["limadura", 22], ["rociada", 28], ["brio", 33]], "catch": 0.4, "evolves": "bocarriega", "at": 42},
	"bocarriega": {"name": "Bocarriega", "m": 1.1, "element": "agua", "don": "sacudida", "second": "metal", "hp": 84, "attack": 94, "defence": 96, "speed": 59, "techniques": [["embestida", 1], ["chorro", 1], ["zancadilla", 5], ["chatarrazo", 11], ["buche", 16], ["limadura", 22], ["rociada", 28], ["brio", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"ninfilla": {"name": "Ninfilla", "m": 0.05, "across": "length", "element": "agua", "don": "arranque", "hp": 40, "attack": 48, "defence": 40, "speed": 60, "techniques": [["mordisco", 1], ["chorro", 1], ["amago", 5], ["calambre", 11], ["buche", 16], ["rafaga", 22], ["descarga", 28], ["rociada", 33]], "catch": 0.4, "evolves": "libelin", "at": 26},
	"libelin": {"name": "Libelín", "m": 0.3, "across": "length", "element": "agua", "don": "arranque", "second": "rayo", "hp": 54, "attack": 66, "defence": 54, "speed": 83, "techniques": [["mordisco", 1], ["chorro", 1], ["amago", 5], ["calambre", 11], ["buche", 16], ["rafaga", 22], ["descarga", 28], ["rociada", 33]], "catch": 0.4, "evolves": "libelulon", "at": 40},
	"libelulon": {"name": "Libelulón", "m": 1.2, "across": "wingspan", "element": "agua", "don": "arranque", "second": "rayo", "hp": 72, "attack": 92, "defence": 70, "speed": 99, "techniques": [["mordisco", 1], ["chorro", 1], ["amago", 5], ["calambre", 11], ["buche", 16], ["rafaga", 22], ["descarga", 28], ["rociada", 33]], "catch": 0.4, "evolves": "", "at": 0},
	"caballitin": {"name": "Caballitín", "m": 0.6, "element": "metal", "don": "caracter", "hp": 44, "attack": 50, "defence": 48, "speed": 46, "techniques": [["embestida", 1], ["chatarrazo", 1], ["amago", 5], ["destello", 11], ["abollon", 14], ["limadura", 16], ["contraluz", 22], ["clarear", 28], ["brio", 33], ["tembleque", 34], ["calambre", 36], ["descarga", 37]], "catch": 0.35, "evolves": "tiovivon", "at": 43},
	"tiovivon": {"name": "Tiovivón", "m": 4, "element": "rayo", "don": "caracter", "second": "luz", "hp": 76, "attack": 84, "defence": 80, "speed": 54, "techniques": [["embestida", 1], ["chatarrazo", 1], ["amago", 5], ["destello", 11], ["calambrazo", 14], ["limadura", 16], ["contraluz", 22], ["clarear", 28], ["brio", 33], ["tembleque", 34], ["calambre", 36], ["descarga", 37]], "catch": 0.35, "evolves": "", "at": 0},
	"almendrin": {"name": "Almendrín", "m": 0.06, "element": "planta", "don": "caparazon", "hp": 46, "attack": 44, "defence": 60, "speed": 38, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["ascua", 12], ["enredo", 15], ["chamusquina", 20], ["fogonazo", 27], ["savia", 36]], "catch": 0.4, "evolves": "garrapinon", "at": 26},
	"garrapinon": {"name": "Garrapiñón", "m": 0.4, "element": "planta", "don": "caparazon", "second": "fuego", "hp": 74, "attack": 80, "defence": 92, "speed": 48, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["ascua", 12], ["enredo", 15], ["chamusquina", 20], ["fogonazo", 27], ["savia", 36]], "catch": 0.4, "evolves": "", "at": 0},
	"gravilla": {"name": "Gravilla", "m": 0.15, "element": "roca", "don": "tenaz", "hp": 48, "attack": 50, "defence": 58, "speed": 32, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["chorro", 10], ["corral", 14], ["parapeto", 16], ["lodazo", 22], ["buche", 27], ["polvareda", 32]], "catch": 0.4, "evolves": "graveron", "at": 37},
	"graveron": {"name": "Pedregón", "m": 5, "across": "length", "element": "roca", "don": "tenaz", "second": "agua", "hp": 84, "attack": 82, "defence": 92, "speed": 36, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["chorro", 10], ["corral", 14], ["parapeto", 16], ["lodazo", 22], ["buche", 27], ["polvareda", 32]], "catch": 0.4, "evolves": "", "at": 0},
	"retrasin": {"name": "Retrasín", "m": 0.2, "element": "metal", "don": "siesta", "hp": 46, "attack": 46, "defence": 56, "speed": 40, "techniques": [["embestida", 1], ["chatarrazo", 1], ["zancadilla", 5], ["guardia", 11], ["abollon", 14], ["limadura", 16], ["fichar", 22], ["amago", 28], ["tembleque", 35]], "catch": 0.35, "evolves": "", "at": 34, "branches": {"madrugador": "adelanton", "siestero": "paradon", "trasnochador": "retrason"}},
	"adelanton": {"name": "Adelantón", "m": 0.6, "element": "metal", "don": "siesta", "second": "rayo", "hp": 62, "attack": 82, "defence": 60, "speed": 86, "techniques": [["embestida", 1], ["chatarrazo", 1], ["zancadilla", 5], ["guardia", 11], ["abollon", 14], ["limadura", 16], ["fichar", 22], ["amago", 28], ["calambre", 34], ["tembleque", 35], ["descarga", 36]], "catch": 0.35, "evolves": "", "at": 0},
	"paradon": {"name": "Paradón", "m": 0.9, "element": "metal", "don": "siesta", "second": "tierra", "hp": 90, "attack": 62, "defence": 96, "speed": 42, "techniques": [["embestida", 1], ["chatarrazo", 1], ["zancadilla", 5], ["guardia", 11], ["abollon", 14], ["limadura", 16], ["fichar", 22], ["amago", 28], ["lodazo", 34], ["tembleque", 35], ["polvareda", 36]], "catch": 0.35, "evolves": "", "at": 0},
	"retrason": {"name": "Retrasón", "m": 1.2, "element": "metal", "don": "siesta", "second": "oscuridad", "hp": 72, "attack": 86, "defence": 76, "speed": 56, "techniques": [["embestida", 1], ["chatarrazo", 1], ["zancadilla", 5], ["guardia", 11], ["abollon", 14], ["limadura", 16], ["fichar", 22], ["amago", 28], ["susto", 34], ["tembleque", 35], ["acecho", 36]], "catch": 0.35, "evolves": "", "at": 0},
	"birretin": {"name": "Birretín", "m": 0.35, "element": "luz", "don": "caracter", "hp": 50, "attack": 52, "defence": 50, "speed": 60, "techniques": [["embestida", 1], ["destello", 1], ["guardia", 5], ["contraluz", 12], ["clarear", 18], ["amago", 24], ["zancadilla", 30]], "catch": 0.2, "evolves": "", "at": 0},
	"miliarin": {"name": "Miliarín", "m": 0.8, "element": "roca", "don": "tenaz", "hp": 60, "attack": 50, "defence": 70, "speed": 32, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["fichar", 8], ["corral", 14], ["parapeto", 15], ["polvareda", 22], ["brio", 28]], "catch": 0.2, "evolves": "", "at": 0},
	"charquin": {"name": "Charquín", "m": 0.4, "across": "length", "element": "agua", "don": "siesta", "second": "tierra", "hp": 54, "attack": 50, "defence": 58, "speed": 50, "techniques": [["mordisco", 1], ["chorro", 1], ["lodazo", 1], ["guardia", 6], ["buche", 14], ["polvareda", 20], ["rociada", 26]], "catch": 0.2, "evolves": "", "at": 0},
	"alcionin": {"name": "Alcionín", "m": 0.14, "element": "agua", "don": "arranque", "second": "luz", "hp": 48, "attack": 58, "defence": 40, "speed": 64, "techniques": [["picotazo", 1], ["chorro", 1], ["destello", 1], ["amago", 6], ["buche", 14], ["contraluz", 20], ["rociada", 26]], "catch": 0.2, "evolves": "", "at": 0},
	"atardecin": {"name": "Atardecín", "m": 0.5, "element": "fuego", "don": "caracter", "second": "luz", "hp": 50, "attack": 56, "defence": 44, "speed": 60, "techniques": [["embestida", 1], ["ascua", 1], ["destello", 1], ["amago", 6], ["fogonazo", 14], ["contraluz", 20], ["clarear", 26], ["chamusquina", 36]], "catch": 0.2, "evolves": "", "at": 0},
	"escobruja": {"name": "Escobruja", "m": 1.2, "element": "oscuridad", "don": "arranque", "second": "viento", "hp": 46, "attack": 56, "defence": 42, "speed": 66, "techniques": [["embestida", 1], ["susto", 1], ["rafaga", 1], ["amago", 6], ["acecho", 14], ["soplido", 20], ["coco", 26]], "catch": 0.2, "evolves": "", "at": 0},
	"cubitin": {"name": "Cubitín", "m": 0.15, "element": "oscuridad", "don": "caracter", "second": "agua", "hp": 78, "attack": 94, "defence": 72, "speed": 92, "techniques": [["embestida", 1], ["susto", 1], ["amago", 4], ["chorro", 8], ["acecho", 14], ["rociada", 20], ["coco", 26], ["brio", 32]], "catch": 0.3, "evolves": "", "at": 0},
	"galletin": {"name": "Galletín", "m": 0.12, "element": "luz", "don": "siesta", "second": "tierra", "hp": 96, "attack": 76, "defence": 90, "speed": 60, "techniques": [["embestida", 1], ["destello", 1], ["guardia", 4], ["lodazo", 8], ["clarear", 14], ["polvareda", 20], ["contraluz", 26], ["brio", 32]], "catch": 0.3, "evolves": "", "at": 0},
	"mapillo": {"name": "Mapillo", "m": 0.35, "element": "oscuridad", "don": "sacudida", "hp": 46, "attack": 50, "defence": 44, "speed": 56, "techniques": [["mordisco", 1], ["susto", 1], ["amago", 5], ["lodazo", 9], ["coco", 13], ["acecho", 17], ["polvareda", 22], ["zancadilla", 27]], "catch": 0.3, "evolves": "mapachorro", "at": 24},
	"mapachorro": {"name": "Mapachorro", "m": 0.9, "element": "oscuridad", "second": "tierra", "don": "sacudida", "hp": 84, "attack": 82, "defence": 74, "speed": 74, "techniques": [["mordisco", 1], ["susto", 1], ["amago", 5], ["lodazo", 9], ["coco", 13], ["acecho", 17], ["polvareda", 22], ["zancadilla", 27]], "catch": 0.3, "evolves": "", "at": 0},
	"vellocin": {"name": "Vellocín", "m": 0.6, "element": "tierra", "don": "siesta", "hp": 60, "attack": 40, "defence": 48, "speed": 36, "techniques": [["embestida", 1], ["lodazo", 1], ["guardia", 5], ["polvareda", 12], ["secarral", 14], ["amago", 20], ["soplido", 26], ["rafaga", 32]], "catch": 0.4, "evolves": "trashumon", "at": 33},
	"trashumon": {"name": "Trashumón", "m": 1.1, "element": "tierra", "second": "viento", "don": "siesta", "hp": 104, "attack": 62, "defence": 78, "speed": 52, "techniques": [["embestida", 1], ["lodazo", 1], ["guardia", 5], ["polvareda", 12], ["secarral", 14], ["amago", 20], ["soplido", 26], ["rafaga", 32]], "catch": 0.4, "evolves": "", "at": 0},
	"mastuelo": {"name": "Mastuelo", "m": 0.5, "element": "metal", "don": "caracter", "hp": 54, "attack": 52, "defence": 46, "speed": 34, "techniques": [["mordisco", 1], ["chatarrazo", 1], ["guardia", 5], ["limadura", 12], ["abollon", 14], ["susto", 20], ["brio", 26]], "catch": 0.3, "evolves": "carlancon", "at": 32},
	"carlancon": {"name": "Carlancón", "m": 1.1, "element": "metal", "don": "caracter", "hp": 94, "attack": 90, "defence": 72, "speed": 42, "techniques": [["mordisco", 1], ["chatarrazo", 1], ["guardia", 5], ["limadura", 12], ["abollon", 14], ["susto", 20], ["brio", 26]], "catch": 0.3, "evolves": "", "at": 0},
	"duquin": {"name": "Duquín", "m": 0.3, "element": "oscuridad", "don": "arranque", "hp": 44, "attack": 54, "defence": 44, "speed": 46, "techniques": [["picotazo", 1], ["susto", 1], ["amago", 5], ["acecho", 12], ["coco", 14], ["zancadilla", 18], ["ascua", 24], ["soplido", 30]], "catch": 0.35, "evolves": "granducon", "at": 32},
	"granducon": {"name": "Granducón", "m": 0.75, "element": "oscuridad", "second": "fuego", "don": "arranque", "hp": 78, "attack": 92, "defence": 68, "speed": 62, "techniques": [["picotazo", 1], ["susto", 1], ["amago", 5], ["acecho", 12], ["coco", 14], ["zancadilla", 18], ["ascua", 24], ["soplido", 30]], "catch": 0.35, "evolves": "", "at": 0},
	"sisillo": {"name": "Sisillo", "m": 0.2, "element": "viento", "don": "sacudida", "hp": 44, "attack": 46, "defence": 46, "speed": 56, "techniques": [["picotazo", 1], ["rafaga", 1], ["zancadilla", 5], ["soplido", 10], ["despeine", 14], ["pincho", 18], ["amago", 24], ["savia", 30]], "catch": 0.4, "evolves": "sisonazo", "at": 28},
	"sisonazo": {"name": "Sisonazo", "m": 0.45, "element": "viento", "second": "planta", "don": "sacudida", "hp": 70, "attack": 68, "defence": 66, "speed": 94, "techniques": [["picotazo", 1], ["rafaga", 1], ["zancadilla", 5], ["soplido", 10], ["despeine", 14], ["pincho", 18], ["amago", 24], ["savia", 30]], "catch": 0.4, "evolves": "", "at": 0},
	"taludin": {"name": "Taludín", "m": 0.1, "element": "rayo", "don": "fuelle", "hp": 40, "attack": 54, "defence": 38, "speed": 60, "techniques": [["picotazo", 1], ["calambre", 1], ["zancadilla", 5], ["lodazo", 11], ["calambrazo", 14], ["descarga", 16], ["amago", 21], ["polvareda", 28]], "catch": 0.35, "evolves": "abejarrayo", "at": 30},
	"abejarrayo": {"name": "Abejarrayo", "m": 0.28, "across": "length", "element": "rayo", "second": "tierra", "don": "fuelle", "hp": 64, "attack": 88, "defence": 58, "speed": 90, "techniques": [["picotazo", 1], ["calambre", 1], ["zancadilla", 5], ["lodazo", 11], ["calambrazo", 14], ["descarga", 16], ["amago", 21], ["polvareda", 28]], "catch": 0.35, "evolves": "", "at": 0},
	"dudu": {"name": "Dudú", "m": 0.25, "element": "luz", "don": "siesta", "hp": 52, "attack": 40, "defence": 54, "speed": 44, "techniques": [["embestida", 1], ["destello", 1], ["guardia", 5], ["clarear", 11], ["contraluz", 15], ["amago", 20], ["susto", 27]], "catch": 0.3, "evolves": "dudurrey", "at": 32},
	"dudurrey": {"name": "Dudurrey", "m": 1.1, "element": "luz", "don": "siesta", "second": "oscuridad", "hp": 88, "attack": 74, "defence": 82, "speed": 56, "techniques": [["embestida", 1], ["destello", 1], ["guardia", 5], ["clarear", 11], ["contraluz", 15], ["amago", 20], ["susto", 27]], "catch": 0.3, "evolves": "", "at": 0},
	"chupetoso": {"name": "Chupetoso", "m": 0.1, "element": "oscuridad", "don": "siesta", "hp": 96, "attack": 56, "defence": 92, "speed": 52, "techniques": [["embestida", 1], ["susto", 1], ["guardia", 4], ["amago", 9], ["coco", 14], ["acecho", 20], ["brio", 28]], "catch": 0.3, "evolves": "", "at": 0},
	"pelotazo": {"name": "Pelotazo", "m": 0.22, "element": "tierra", "don": "arranque", "second": "viento", "hp": 78, "attack": 92, "defence": 70, "speed": 92, "techniques": [["embestida", 1], ["lodazo", 1], ["zancadilla", 5], ["rafaga", 10], ["polvareda", 14], ["soplido", 20], ["amago", 26], ["secarral", 32]], "catch": 0.3, "evolves": "", "at": 0},
	"derrapon": {"name": "Derrapón", "m": 0.6, "element": "fuego", "don": "arranque", "second": "metal", "hp": 80, "attack": 96, "defence": 76, "speed": 82, "techniques": [["embestida", 1], ["ascua", 1], ["amago", 5], ["limadura", 12], ["chamusquina", 14], ["fogonazo", 20], ["abollon", 26], ["brio", 32]], "catch": 0.3, "evolves": "", "at": 0},
	"encajon": {"name": "Encajón", "m": 0.3, "element": "roca", "don": "tenaz", "second": "luz", "hp": 88, "attack": 76, "defence": 104, "speed": 56, "techniques": [["embestida", 1], ["destello", 1], ["guardia", 4], ["parapeto", 10], ["corral", 14], ["contraluz", 20], ["brio", 26], ["clarear", 32]], "catch": 0.3, "evolves": "", "at": 0},
	"tumbon": {"name": "Tumbón", "m": 1.0, "element": "tierra", "don": "siesta", "hp": 104, "attack": 70, "defence": 100, "speed": 46, "techniques": [["embestida", 1], ["lodazo", 1], ["guardia", 4], ["brio", 10], ["polvareda", 14], ["secarral", 20], ["amago", 26]], "catch": 0.3, "evolves": "", "at": 0},
	"relaton": {"name": "Relatón", "m": 0.25, "element": "rayo", "don": "fuelle", "second": "viento", "hp": 74, "attack": 94, "defence": 68, "speed": 94, "techniques": [["embestida", 1], ["calambre", 1], ["amago", 5], ["soplido", 10], ["calambrazo", 14], ["descarga", 18], ["despeine", 24], ["rafaga", 30]], "catch": 0.3, "evolves": "", "at": 0},
	"palosaurio": {"name": "Palosaurio", "m": 0.9, "element": "planta", "don": "tenaz", "second": "roca", "hp": 90, "attack": 90, "defence": 92, "speed": 62, "techniques": [["embestida", 1], ["pincho", 1], ["guardia", 5], ["parapeto", 11], ["enredo", 14], ["savia", 20], ["corral", 26], ["brio", 32]], "catch": 0.3, "evolves": "", "at": 0},
	"algodogo": {"name": "Algodogo", "m": 0.4, "element": "luz", "don": "sacudida", "hp": 86, "attack": 78, "defence": 78, "speed": 84, "techniques": [["embestida", 1], ["destello", 1], ["mordisco", 5], ["guardia", 10], ["contraluz", 14], ["clarear", 20], ["amago", 26], ["zancadilla", 32]], "catch": 0.3, "evolves": "", "at": 0},
	"piruetina": {"name": "Piruetina", "m": 0.5, "element": "viento", "don": "caracter", "second": "rayo", "hp": 72, "attack": 86, "defence": 72, "speed": 100, "techniques": [["embestida", 1], ["rafaga", 1], ["amago", 5], ["calambre", 10], ["despeine", 14], ["soplido", 20], ["calambrazo", 26], ["descarga", 32]], "catch": 0.3, "evolves": "", "at": 0},
	"patty": {"name": "Patty", "m": 0.3, "element": "luz", "don": "sacudida", "hp": 48, "attack": 44, "defence": 44, "speed": 54, "techniques": [["embestida", 1], ["destello", 1], ["amago", 5], ["pincho", 9], ["contraluz", 14], ["savia", 18], ["clarear", 24], ["enredo", 30]], "catch": 0.3, "evolves": "pattyreina", "at": 36},
	"pattyreina": {"name": "Pattyreina", "m": 0.9, "element": "luz", "don": "sacudida", "second": "planta", "hp": 74, "attack": 68, "defence": 66, "speed": 92, "techniques": [["embestida", 1], ["destello", 1], ["amago", 5], ["pincho", 9], ["contraluz", 14], ["savia", 18], ["clarear", 24], ["enredo", 30]], "catch": 0.3, "evolves": "", "at": 0},
	"tortugon": {"name": "Tortugón", "m": 2.0, "across": "length", "element": "roca", "don": "caparazon", "second": "tierra", "hp": 102, "attack": 82, "defence": 106, "speed": 36, "techniques": [["embestida", 1], ["pedrada", 1], ["guardia", 4], ["lodazo", 9], ["corral", 14], ["parapeto", 18], ["polvareda", 24], ["brio", 32]], "catch": 0.3, "evolves": "", "at": 0},
	"legajin": {"name": "Legajín", "m": 0.3, "element": "oscuridad", "don": "tenaz", "hp": 50, "attack": 50, "defence": 52, "speed": 38, "techniques": [["mordisco", 1], ["susto", 1], ["guardia", 5], ["enredo", 10], ["coco", 14], ["contraluz", 20], ["acecho", 26], ["clarear", 32]], "catch": 0.3, "evolves": "legajon", "at": 34},
	"legajon": {"name": "Legajón", "m": 1.3, "element": "oscuridad", "don": "tenaz", "second": "luz", "hp": 80, "attack": 76, "defence": 84, "speed": 60, "techniques": [["mordisco", 1], ["susto", 1], ["guardia", 5], ["enredo", 10], ["coco", 14], ["contraluz", 20], ["acecho", 26], ["clarear", 32]], "catch": 0.3, "evolves": "", "at": 0},
}


## True for a creature far larger than the rest: it is drawn so in a fight.
static func towers(id: String) -> bool:
	return legendary(id) or SPECIES[id].get("old", false)


## True for a legendary: one of a kind, drawn on a larger grid, with a glow and an entrance of its own.
static func legendary(id: String) -> bool:
	return SPECIES.has(id) and SPECIES[id].get("legend", false)


## `ids`, each once, in their order.
static func each_once(ids: Array) -> Array:
	var out: Array = []
	for id: String in ids:
		if not out.has(id):
			out.append(id)
	return out


## The elements of species `id`: one, or two.
static func elements(id: String) -> Array:
	var d: Dictionary = SPECIES[id]
	return [d.element, d.second] if d.has("second") else [d.element]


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
## The creatures that grow by something done with them, never by level, and what it is: a swap with
## a friend made and unmade, a night lost at a station, a binding at the library, a cup of hot chocolate,
## a night at the wall left for painting.
const WAYS := {"raposin": "friend", "maletin": "lost", "cuartillo": "bound", "churrin": "cup", "garabato": "wall"}


## How `id` grows when it is not by level, "" when it is.
static func way(id: String) -> String:
	return WAYS.get(id, "")


static func next_of(id: String, temperament: String) -> String:
	var d: Dictionary = SPECIES[id]
	return d.branches.get(temperament, "") if d.has("branches") else d.evolves


## Every species `id` can grow into at its next step.
static func nexts(id: String) -> Array:
	var d: Dictionary = SPECIES[id]
	return d.branches.values() if d.has("branches") else ([d.evolves] if d.evolves != "" else [])


## `id` and everything it grows into, each form before what comes of it.
static func line_of(id: String) -> Array:
	var out: Array = [id]
	for grown: String in nexts(id):
		out.append_array(line_of(grown))
	return out


## Every species in the order of its page: the starters' lines, the other ordinary ones line by
## line, those found once, the Old Ones and the legendaries.
static func pages() -> Array:
	var apart: Array = OLD_ONES + LEGEND_PAGES
	var out: Array = []
	for first: String in STARTERS + SPECIES.keys().filter(func(id: String) -> bool: return not LATE_PAGES.has(id)) + LATE_PAGES:
		if base_of(first) == first and not apart.has(first) and not ONCE_PAGES.has(first) and not out.has(first):
			out.append_array(line_of(first))
	for first: String in ONCE_PAGES:
		out.append_array(line_of(first))
	return out + apart


## The first form of `id`'s line.
static func base_of(id: String) -> String:
	for other: String in SPECIES.keys():
		if nexts(other).has(id):
			return base_of(other)
	return id


## What `base` has grown into by `level`, along its line.
static func grown(base: String, level: int) -> String:
	var id := base
	while SPECIES[id].evolves != "" and level >= SPECIES[id].at:
		id = SPECIES[id].evolves
	return id


## Every technique `species` learns by level, as [id, level] in the order learnt: those written for
## it and the ones every creature of its elements learns (LillomonTechniques.BY_ELEMENT).
static func learns(species: String) -> Array:
	if _learns.has(species):
		return _learns[species]
	var d: Dictionary = SPECIES[species]
	var out: Array = d.techniques.duplicate()
	for kind: String in [d.element, d.get("second", "")]:
		for common: Array in LillomonTechniques.BY_ELEMENT.get(kind, []):
			if out.any(func(written: Array) -> bool: return written[0] == common[0]):
				continue
			var at := out.size()
			for i in out.size():
				if int(out[i][1]) > int(common[1]):
					at = i
					break
			out.insert(at, common)
	_learns[species] = out
	return out
