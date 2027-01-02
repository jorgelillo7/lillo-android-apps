## Technique families. Each has three ranks unlocked by level; a rank costs more aliento, hits
## harder, is likelier to leave its mark and has a name of its own, and the player chooses which to
## use. A line's last form also has a signature: one technique no other species learns.
class_name LillomonTechniques
extends RefCounted

const RANK_LEVELS := [1, 8, 26]
const REST := "rest"
## What a turn of rest gives back, as a share of the full aliento.
const REST_SHARE := 0.5
const ACCURACY := 100
## The most techniques a creature uses: the last ones it learnt.
const KNOWN := 3

## What a state does: `of` the element it belongs to ("" for none), `turns` it lasts, `tick` the share of full health lost at the end of each
## turn, `slow` the share of speed kept, `skip` the chance in 100 of losing the turn. A state
## that always takes the turn ends when it has taken one. Four work on what a fight is made of:
## sofocado gets no breath back at the end of a turn and half of a rest's; asustado cannot reach
## its highest rank; deslumbrado's hits are never strong by element nor critical; fichado takes
## its next hit double, which spends the state; despeinado's gifts do nothing; acorralado cannot be
## changed for another; abollado takes every hit as if it neither rested nor had raised its defence.
const STATES := {
	"quemado": {"of": "fuego", "turns": 3, "tick": 0.1, "slow": 1.0, "skip": 0},
	"empapado": {"of": "agua", "turns": 3, "tick": 0.0, "slow": 0.5, "skip": 0},
	"enredado": {"of": "planta", "turns": 3, "tick": 0.0, "slow": 1.0, "skip": 30},
	"aturdido": {"of": "rayo", "turns": 1, "tick": 0.0, "slow": 1.0, "skip": 100},
	"sofocado": {"of": "tierra", "turns": 3, "tick": 0.0, "slow": 1.0, "skip": 0},
	"asustado": {"of": "oscuridad", "turns": 2, "tick": 0.0, "slow": 1.0, "skip": 0},
	"deslumbrado": {"of": "luz", "turns": 2, "tick": 0.0, "slow": 1.0, "skip": 0},
	"fichado": {"of": "", "turns": 3, "tick": 0.0, "slow": 1.0, "skip": 0},
	"despeinado": {"of": "viento", "turns": 3, "tick": 0.0, "slow": 1.0, "skip": 0},
	"acorralado": {"of": "roca", "turns": 3, "tick": 0.0, "slow": 1.0, "skip": 0},
	"abollado": {"of": "metal", "turns": 3, "tick": 0.0, "slow": 1.0, "skip": 0},
}
## What a hit is multiplied by when its element beats the one its target's state belongs to: the
## state ends with that hit.
const REACTION := 1.5
## What the hit that spends a mark is multiplied by.
const MARKED := 2.0
## The share of a rest's breath a winded creature gets.
const WINDED_REST := 0.5
## Turns a creature cannot be stunned again after a stun has taken its turn.
const STUN_REST := 2
## Aliento every creature gets back at the end of a turn.
const BREATH := 2
## The share of a hit a resting creature takes.
const REST_COVER := 0.5
## What the hit after a rest adds.
const REST_BOOST := 1.5

## What every creature of an element learns, whatever its line, as [id, level]: its first element's
## and its second's. Each element has its own levels, so a creature's two never come at once.
const BY_ELEMENT := {
	"agua": [["goteron", 38]], "fuego": [["parrillada", 39]], "planta": [["pelusilla", 40]], "rayo": [["timbrazo", 41]],
	"tierra": [["bachazo", 42]], "roca": [["bolardazo", 43]], "metal": [["quitamiedos", 44]], "viento": [["portazo", 45]],
	"oscuridad": [["sombrajo", 46]], "luz": [["intermitente", 22], ["relumbron", 47]],
}

## The techniques a creature may know without its game having seen it learn them: a game is told once.
const TOLD_ON_LOADING := ["intermitente", "goteron", "parrillada", "pelusilla", "timbrazo", "bachazo", "bolardazo", "quitamiedos", "portazo", "sombrajo", "relumbron", "tembleque"]

## id -> {es, en (one name, or one per rank for a family that hits), support (optional: a soft hit
##        that always leaves its state, see is_support), of (optional: the one species
##        that knows it, its last form's signature, learnt on growing into it), element, power [per rank; 0 does no damage], cost [per rank], accuracy (optional),
##        state + chance [per rank] (optional: leaves the target in that state),
##        stat + by + on ("self"/"foe") + chance [per rank] (optional: moves a stat a stage),
##        and optional jobs: first (acts before speed is looked at), recoil (share of the damage the user
##        takes), sip (share of the damage the user heals), breath [per rank] (aliento back to the user),
##        drain [per rank] (aliento the target loses), pounce (times the damage on a target with a
##        state), pierce (ignores the target's raised defence and its rest), cleanse (ends the user's state),
##        coins [per rank] (what a hit of the player's puts aside, paid if the fight is won),
##        times [per rank] (the hits its power is dealt in: each has its own roll, its own chance of a
##        direct hit and is covered by a rest on its own; what a hit spends, a mark, a state that
##        reacts or the strength of a rest, the first one spends)}
const FAMILIES := {
	"embestida": {"es": ["Trompazo", "Embestida", "Atropello"], "en": ["Shove", "Barge", "Trample"], "element": "neutral", "power": [40, 60, 85], "cost": [2, 4, 7]},
	"picotazo": {"es": ["Picotada", "Pico certero", "Pico martillo"], "en": ["Beak Jab", "Beak Strike", "Hammer Beak"], "element": "neutral", "power": [40, 55, 80], "cost": [2, 4, 7], "pierce": true},
	"pinza": {"es": ["Pinza", "Alicate", "Cascanueces"], "en": ["Pinch", "Squeeze", "Iron Vice"], "element": "neutral", "power": [45, 65, 90], "cost": [2, 4, 7], "drain": [1, 1, 2]},
	"mordisco": {"es": ["Bocado", "Dentellada", "Colmillazo"], "en": ["Snap", "Chomp", "Savage Bite"], "element": "neutral", "power": [40, 60, 85], "cost": [2, 4, 7], "pounce": 1.25},
	"tembleque": {"es": ["Tembleque", "Traqueteo", "Mercancías"], "en": ["Wobble", "Rattle", "Freight Train"], "element": "neutral", "power": [44, 64, 90], "cost": [2, 4, 7], "times": [2, 2, 3]},
	"guardia": {"es": "Guardia", "en": "Brace", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "defence", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"brio": {"es": "Coraje", "en": "Rally", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "attack", "by": 2, "on": "self", "chance": [100, 100, 100]},
	"amago": {"es": "Farol", "en": "Bluff", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "attack", "by": -2, "on": "foe", "chance": [100, 100, 100]},
	"zancadilla": {"es": "Zancadilla", "en": "Trip", "element": "neutral", "power": [0, 0, 0], "cost": [2, 2, 2],
		"stat": "speed", "by": -1, "on": "foe", "chance": [100, 100, 100], "drain": [3, 3, 3]},
	"ascua": {"es": ["Fogata", "Hoguera", "Incendio"], "en": ["Campfire", "Bonfire", "Wildfire"], "element": "fuego", "power": [50, 75, 105], "cost": [3, 6, 10],
		"state": "quemado", "chance": [10, 25, 40]},
	"chorro": {"es": ["Manguerazo", "Chaparrón", "Tromba"], "en": ["Hose Blast", "Downpour", "Cloudburst"], "element": "agua", "power": [50, 75, 105], "cost": [3, 6, 10],
		"state": "empapado", "chance": [10, 25, 40]},
	"pincho": {"es": ["Pincho", "Zarza", "Zarzal"], "en": ["Prickle", "Bramble", "Thicket"], "element": "planta", "power": [50, 75, 105], "cost": [3, 6, 10],
		"state": "enredado", "chance": [10, 25, 40]},
	"rafaga": {"es": ["Ventolera", "Ventarrón", "Temporal"], "en": ["Stiff Breeze", "High Wind", "Windstorm"], "element": "viento", "power": [50, 75, 105], "cost": [3, 6, 10],
		"stat": "defence", "by": -1, "on": "foe", "chance": [15, 30, 50]},
	"pedrada": {"es": ["Pedrusco", "Adoquinazo", "Rocazo"], "en": ["Pebble Toss", "Rock Hurl", "Boulder Crash"], "element": "roca", "power": [60, 90, 125], "cost": [4, 7, 11], "accuracy": 85},
	"calambre": {"es": ["Calambre", "Chisporroteo", "Truenazo"], "en": ["Zap", "Crackle", "Thundercrack"], "element": "rayo", "power": [45, 70, 95], "cost": [3, 6, 10],
		"state": "aturdido", "chance": [15, 25, 40]},
	"chatarrazo": {"es": ["Chatarrazo", "Hierrazo", "Desguace"], "en": ["Scrap Bash", "Iron Smash", "Car Crusher"], "element": "metal", "power": [55, 85, 120], "cost": [4, 7, 11], "accuracy": 90},
	"lodazo": {"es": ["Lodazo", "Fangazo", "Pantano"], "en": ["Mud Splat", "Mud Pit", "Quicksand"], "element": "tierra", "power": [45, 70, 95], "cost": [3, 6, 10],
		"stat": "speed", "by": -1, "on": "foe", "chance": [30, 45, 60]},
	"destello": {"es": ["Flashazo", "Deslumbrón", "Solazo"], "en": ["Glint", "Dazzle", "Sunblaze"], "element": "luz", "power": [45, 70, 95], "cost": [3, 6, 10],
		"stat": "attack", "by": -1, "on": "foe", "chance": [20, 30, 45]},
	"susto": {"es": ["Susto", "Espanto", "Pánico"], "en": ["Fright", "Dread", "Terror"], "element": "oscuridad", "power": [50, 75, 105], "cost": [3, 6, 10]},
	"fogonazo": {"es": ["Cohete", "Petardazo", "Traca"], "en": ["Sparkler", "Bottle Rocket", "Powder Keg"], "element": "fuego", "power": [65, 95, 130], "cost": [3, 6, 10], "recoil": 0.25},
	"buche": {"es": ["Remojón", "Chapuzón", "Zambullida"], "en": ["Dip", "Plunge", "Splashdown"], "element": "agua", "power": [40, 60, 85], "cost": [3, 5, 8], "breath": [2, 3, 4]},
	"savia": {"es": ["Raíces", "Hiedra", "Carnívora"], "en": ["Root Grab", "Strangle Vine", "Flytrap"], "element": "planta", "power": [40, 60, 85], "cost": [3, 6, 10], "sip": 0.4},
	"soplido": {"es": ["Soplido", "Resoplido", "Huracanazo"], "en": ["Huff", "Whoosh", "Air Punch"], "element": "viento", "power": [35, 50, 70], "cost": [3, 5, 8], "first": true},
	"parapeto": {"es": ["Valla", "Tapia", "Muralla"], "en": ["Barricade", "Stone Wall", "Fortress"], "element": "roca", "power": [40, 60, 85], "cost": [3, 6, 10],
		"stat": "defence", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"descarga": {"es": ["Corrientazo", "Cortocircuito", "Apagón"], "en": ["Live Wire", "Short Circuit", "Blackout"], "element": "rayo", "power": [40, 60, 85], "cost": [3, 6, 10], "pounce": 1.5},
	"limadura": {"es": ["Lija", "Sierra", "Taladro"], "en": ["Sandpaper", "Hacksaw", "Power Drill"], "element": "metal", "power": [40, 60, 85], "cost": [3, 6, 10],
		"stat": "defence", "by": -1, "on": "foe", "chance": [50, 70, 90]},
	"polvareda": {"es": ["Terrón", "Nube de polvo", "Polvareda"], "en": ["Dust Cloud", "Dust Devil", "Dust Storm"], "element": "tierra", "power": [40, 60, 85], "cost": [3, 6, 10], "drain": [2, 3, 4]},
	"clarear": {"es": "Amanecer", "en": "Daybreak", "element": "luz", "power": [0, 0, 0], "cost": [3, 3, 3], "cleanse": true,
		"stat": "speed", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"acecho": {"es": ["Acecho", "Emboscada", "Encerrona"], "en": ["Lurk", "Ambush", "Dead End"], "element": "oscuridad", "power": [45, 70, 95], "cost": [3, 6, 10], "pierce": true},
	"rociada": {"es": "Rociada", "en": "Soaking", "support": true, "element": "agua", "power": [35, 50, 70], "cost": [2, 3, 5], "state": "empapado", "chance": [100, 100, 100]},
	"chamusquina": {"es": "Chamusquina", "en": "Singe", "support": true, "element": "fuego", "power": [35, 50, 70], "cost": [2, 3, 5], "state": "quemado", "chance": [100, 100, 100]},
	"enredo": {"es": "Enredo", "en": "Tangle", "support": true, "element": "planta", "power": [35, 50, 70], "cost": [2, 3, 5], "state": "enredado", "chance": [100, 100, 100]},
	"secarral": {"es": "Secarral", "en": "Dry Waste", "support": true, "element": "tierra", "power": [35, 50, 70], "cost": [2, 3, 5], "state": "sofocado", "chance": [100, 100, 100]},
	"contraluz": {"es": "Contraluz", "en": "Backlight", "support": true, "element": "luz", "power": [35, 50, 70], "cost": [2, 3, 5], "state": "deslumbrado", "chance": [100, 100, 100]},
	"coco": {"es": "El Coco", "en": "Bogeyman", "support": true, "element": "oscuridad", "power": [35, 50, 70], "cost": [2, 3, 5], "state": "asustado", "chance": [100, 100, 100]},
	"despeine": {"es": "Despeine", "en": "Bad Hair Day", "support": true, "element": "viento", "power": [35, 50, 70], "cost": [2, 3, 5], "state": "despeinado", "chance": [100, 100, 100]},
	"corral": {"es": "Corral", "en": "Rock Pen", "support": true, "element": "roca", "power": [35, 50, 70], "cost": [2, 3, 5], "state": "acorralado", "chance": [100, 100, 100]},
	"calambrazo": {"es": "Calambrazo", "en": "Buzzer", "support": true, "element": "rayo", "power": [35, 50, 70], "cost": [2, 3, 5], "state": "aturdido", "chance": [100, 100, 100]},
	"abollon": {"es": "Abollón", "en": "Big Dent", "support": true, "element": "metal", "power": [35, 50, 70], "cost": [2, 3, 5], "state": "abollado", "chance": [100, 100, 100]},
	"fichar": {"es": "Fichar", "en": "Single Out", "support": true, "element": "neutral", "power": [20, 20, 20], "cost": [2, 2, 2], "state": "fichado", "chance": [100, 100, 100], "first": true},
	"intermitente": {"es": ["Intermitente", "Las cortas", "Las largas"], "en": ["Blinker", "Dipped Beam", "Full Beam"], "element": "luz", "power": [50, 75, 105], "cost": [3, 6, 10]},
	"goteron": {"es": ["Gotita", "Goteo", "Goterón"], "en": ["Drip", "Trickle", "Big Drip"], "element": "agua", "power": [45, 65, 95], "cost": [4, 7, 11], "pierce": true},
	"parrillada": {"es": ["Rescoldo", "Barbacoa", "Parrillada"], "en": ["Hot Coals", "Barbecue", "Cookout"], "element": "fuego", "power": [45, 65, 95], "cost": [4, 7, 11], "sip": 0.3},
	"pelusilla": {"es": ["Pelusilla", "Pelusa", "Pelusón"], "en": ["Fluff", "Poplar Fluff", "Fluff Storm"], "element": "planta", "power": [40, 60, 90], "cost": [4, 7, 11], "drain": [3, 4, 5]},
	"timbrazo": {"es": ["Timbre", "Timbrazo", "Despertador"], "en": ["Doorbell", "Long Ring", "Alarm Clock"], "element": "rayo", "power": [35, 55, 80], "cost": [3, 5, 8], "first": true},
	"bachazo": {"es": ["Bache", "Bachazo", "Obras"], "en": ["Pothole", "Deep Pothole", "Roadworks"], "element": "tierra", "power": [45, 65, 95], "cost": [4, 7, 11],
		"stat": "defence", "by": -1, "on": "foe", "chance": [30, 40, 50]},
	"bolardazo": {"es": ["Bordillo", "Bolardo", "Bolardazo"], "en": ["Kerb", "Bollard", "Bollard Bash"], "element": "roca", "power": [45, 70, 100], "cost": [4, 7, 11],
		"state": "aturdido", "chance": [10, 15, 20]},
	"quitamiedos": {"es": ["Barandilla", "Quitamiedos", "Guardarraíl"], "en": ["Handrail", "Guardrail", "Crash Barrier"], "element": "metal", "power": [40, 60, 90], "cost": [4, 7, 11], "cleanse": true},
	"portazo": {"es": ["Corriente", "Portazo", "Portonazo"], "en": ["Draught", "Door Slam", "Gate Slam"], "element": "viento", "power": [40, 60, 85], "cost": [4, 7, 11], "pounce": 1.4},
	"sombrajo": {"es": ["Sombrilla", "Sombrajo", "Umbría"], "en": ["Parasol", "Shady Spot", "Deep Shade"], "element": "oscuridad", "power": [40, 60, 90], "cost": [4, 7, 11], "breath": [2, 3, 4]},
	"relumbron": {"es": ["Vislumbre", "Relumbre", "Relumbrón"], "en": ["Glimmer", "Gleam", "Flare-Up"], "element": "luz", "power": [45, 65, 95], "cost": [4, 7, 11],
		"stat": "attack", "by": 1, "on": "self", "chance": [20, 30, 40]},
	"riada": {"es": "Crecida", "en": "Flash Flood", "of": "acequion", "element": "agua", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "empapado", "chance": [30, 40, 50]},
	"sablazo": {"es": "Sablazo", "en": "Cadge", "of": "huchin", "element": "tierra", "power": [50, 75, 100], "cost": [6, 10, 16], "coins": [2, 4, 6]},
	"chispazogas": {"es": "Chispa de Gas", "en": "Fizz Pop", "of": "cubitin", "element": "agua", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "deslumbrado", "chance": [30, 40, 50]},
	"mojadadoble": {"es": "Mojada Doble", "en": "Double Dunk", "of": "galletin", "element": "tierra", "power": [55, 80, 130], "cost": [6, 10, 16], "sip": 0.4},
	"mangazo": {"es": "Mangazo", "en": "Sticky Paws", "of": "mapachorro", "element": "oscuridad", "power": [55, 80, 130], "cost": [6, 10, 16], "drain": [4, 5, 6], "breath": [4, 5, 6]},
	"trashumancia": {"es": "Trashumancia", "en": "Long Drove", "of": "trashumon", "element": "tierra", "power": [55, 80, 140], "cost": [6, 10, 16], "drain": [4, 5, 6]},
	"carlancazo": {"es": "Carlancazo", "en": "Spiked Collar", "of": "carlancon", "element": "metal", "power": [60, 90, 140], "cost": [6, 10, 16],
		"state": "abollado", "chance": [50, 60, 70]},
	"ojosdebrasa": {"es": "Ojos de brasa", "en": "Ember Stare", "of": "granducon", "element": "fuego", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "asustado", "chance": [50, 60, 70]},
	"pedorreta": {"es": "Pedorreta", "en": "Raspberry", "of": "sisonazo", "element": "viento", "power": [55, 80, 115], "cost": [6, 10, 16],
		"state": "despeinado", "chance": [30, 40, 50], "first": true},
	"avispero": {"es": "Avispero", "en": "Wasp Snack", "of": "abejarrayo", "element": "rayo", "power": [55, 80, 135], "cost": [6, 10, 16], "sip": 0.3},
	"enpunto": {"es": "En punto", "en": "On the Dot", "of": "travesierpe", "element": "metal", "power": [55, 80, 120], "cost": [6, 10, 16], "first": true},
	"pedernal": {"es": "Pedernal", "en": "Flint Spark", "of": "mayriton", "element": "agua", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "quemado", "chance": [50, 60, 70]},
	"nocturno": {"es": "Nocturno", "en": "Nocturne", "of": "cantanoche", "element": "oscuridad", "power": [55, 80, 130], "cost": [6, 10, 16],
		"state": "sofocado", "chance": [50, 60, 70]},
	"chiton": {"es": "Chitón", "en": "Hush", "of": "chupetoso", "element": "oscuridad", "power": [55, 80, 120], "cost": [6, 10, 16], "state": "sofocado", "chance": [60, 70, 80]},
	"abrazo": {"es": "Gran abrazo", "en": "Whale Hug", "of": "ballenares", "element": "agua", "power": [55, 80, 130], "cost": [6, 10, 16],
		"state": "acorralado", "chance": [50, 60, 70]},
	"leccion": {"es": "Lección", "en": "Master Class", "of": "incunablo", "element": "luz", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "deslumbrado", "chance": [60, 70, 80]},
	"alpargatazo": {"es": "Alpargatazo", "en": "Sandal Smack", "of": "alpargaton", "element": "planta", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "aturdido", "chance": [30, 40, 50]},
	"solanera": {"es": "Solanera", "en": "Scorcher", "of": "caniculon", "element": "fuego", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "sofocado", "chance": [60, 70, 80]},
	"espadanazo": {"es": "Espadañazo", "en": "Cattail Whack", "of": "espadanon", "element": "planta", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "empapado", "chance": [60, 70, 80]},
	"enyesado": {"es": "Enyesado", "en": "Plaster Cast", "of": "raposal", "element": "tierra", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "sofocado", "chance": [60, 70, 80]},
	"fritanga": {"es": "Fritanga", "en": "Deep Fry", "of": "porrazo", "element": "fuego", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "quemado", "chance": [50, 60, 70]},
	"firmazo": {"es": "Firmazo", "en": "Big Tag", "of": "grafiton", "element": "oscuridad", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "fichado", "chance": [60, 70, 80]},
	"formacion": {"es": "Formación", "en": "Shield Wall", "of": "pretorion", "element": "tierra", "power": [55, 80, 130], "cost": [6, 10, 16], "pierce": true},
	"espejazo": {"es": "Espejazo", "en": "Mirror Glare", "of": "rosayeso", "element": "luz", "power": [55, 80, 135], "cost": [6, 10, 16], "pierce": true},
	"abordaje": {"es": "Abordaje", "en": "All Aboard", "of": "bocarriega", "element": "agua", "power": [55, 80, 135], "cost": [6, 10, 16], "drain": [5, 6, 7]},
	"tornasol": {"es": "Tornasol", "en": "Shimmer Dart", "of": "libelulon", "element": "rayo", "power": [55, 80, 110], "cost": [6, 10, 16], "first": true,
		"state": "deslumbrado", "chance": [20, 30, 40]},
	"ultimavuelta": {"es": "Última vuelta", "en": "Last Lap", "of": "tiovivon", "element": "rayo", "power": [50, 75, 125], "cost": [6, 10, 16], "pounce": 1.6},
	"caramelazo": {"es": "Caramelazo", "en": "Brittle Crunch", "of": "garrapinon", "element": "fuego", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "enredado", "chance": [50, 60, 70]},
	"cantazo": {"es": "Cantazo", "en": "Cobble Crash", "of": "graveron", "element": "roca", "power": [65, 95, 150], "cost": [6, 10, 16], "recoil": 0.15},
	"antesdehora": {"es": "Antes de hora", "en": "Ahead of Time", "of": "adelanton", "element": "rayo", "power": [50, 75, 125], "cost": [6, 10, 16], "first": true},
	"horamuerta": {"es": "Hora muerta", "en": "Dead Hour", "of": "paradon", "element": "metal", "power": [60, 90, 130], "cost": [6, 10, 16],
		"state": "aturdido", "chance": [40, 50, 60]},
	"retrasoindefinido": {"es": "Gran retraso", "en": "Long Delay", "of": "retrason", "element": "oscuridad", "power": [55, 80, 130], "cost": [6, 10, 16], "drain": [2, 3, 4],
		"stat": "speed", "by": -1, "on": "foe", "chance": [100, 100, 100]},
	"acople": {"es": "Acople", "en": "Feedback Howl", "of": "bafleton", "element": "rayo", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "aturdido", "chance": [40, 50, 60]},
	"despene": {"es": "Despeñe", "en": "Sheer Drop", "of": "cortadon", "element": "roca", "power": [65, 95, 150], "cost": [6, 10, 16],
		"stat": "defence", "by": -1, "on": "foe", "chance": [50, 60, 70]},
	"mosaico": {"es": "Mosaico", "en": "Mosaic Burst", "of": "teselonte", "element": "luz", "power": [60, 90, 145], "cost": [6, 10, 16],
		"state": "deslumbrado", "chance": [40, 50, 60]},
	"cristalazo": {"es": "Cristalazo", "en": "Crystal Gore", "of": "alcarrion", "element": "tierra", "power": [65, 95, 150], "cost": [6, 10, 16], "recoil": 0.2},
	"pavoneo": {"es": "Pavoneo", "en": "Grand Strut", "of": "avutarca", "element": "fuego", "power": [65, 95, 150], "cost": [6, 10, 16],
		"state": "asustado", "chance": [50, 60, 70]},
	"neblinazo": {"es": "Vaharada", "en": "Fog Bank", "of": "martinebla", "element": "agua", "power": [65, 95, 150], "cost": [6, 10, 16],
		"state": "deslumbrado", "chance": [50, 60, 70]},
	"horapunta": {"es": "Hora punta", "en": "Rush Hour", "of": "sietelomas", "element": "rayo", "power": [65, 95, 150], "cost": [6, 10, 16],
		"stat": "speed", "by": -1, "on": "foe", "chance": [100, 100, 100]},
	"derrumbe": {"es": "Derrumbe", "en": "Cave-in", "of": "murallon", "element": "roca", "power": [65, 95, 145], "cost": [6, 10, 16],
		"stat": "defence", "by": 1, "on": "self", "chance": [40, 50, 60]},
	"tormenton": {"es": "Tormentón", "en": "Storm Front", "of": "relampardal", "element": "rayo", "power": [50, 75, 130], "cost": [6, 10, 16],
		"state": "aturdido", "chance": [20, 30, 40], "pounce": 1.5},
	"hornada": {"es": "Hornada", "en": "Furnace Blast", "of": "hornazo", "element": "fuego", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "quemado", "chance": [60, 70, 80]},
	"cardazo": {"es": "Cardazo", "en": "Thistle Lash", "of": "cardonal", "element": "planta", "power": [55, 80, 140], "cost": [6, 10, 16], "pierce": true},
	"campanada": {"es": "Campanada", "en": "Bell Toll", "of": "campanaria", "element": "viento", "power": [55, 80, 130], "cost": [6, 10, 16],
		"state": "aturdido", "chance": [30, 40, 50]},
	"pregon": {"es": "Pregón", "en": "Fanfare", "of": "pregonal", "element": "luz", "power": [55, 80, 140], "cost": [6, 10, 16],
		"stat": "attack", "by": -1, "on": "foe", "chance": [100, 100, 100]},
	"sieston": {"es": "Siestón", "en": "Deep Slumber", "of": "siestal", "element": "planta", "power": [55, 80, 125], "cost": [6, 10, 16], "sip": 0.5},
	"verbenazo": {"es": "Verbenazo", "en": "Street Party", "of": "verbenal", "element": "rayo", "power": [55, 80, 145], "cost": [6, 10, 16], "drain": [3, 4, 5]},
	"atolladero": {"es": "Atasco", "en": "Bog Down", "of": "praderon", "element": "tierra", "power": [55, 80, 140], "cost": [6, 10, 16],
		"stat": "speed", "by": -1, "on": "foe", "chance": [100, 100, 100]},
	"farolazo": {"es": "Farolazo", "en": "Lamp Blaze", "of": "farolera", "element": "luz", "power": [55, 80, 140], "cost": [6, 10, 16],
		"state": "quemado", "chance": [40, 50, 60]},
	"trasnochada": {"es": "Trasnochada", "en": "Dead of Night", "of": "trasnochon", "element": "oscuridad", "power": [55, 80, 115], "cost": [6, 10, 16], "first": true, "drain": [2, 3, 4]},
	"bidonazo": {"es": "Bidonazo", "en": "Barrel Slam", "of": "bidoncol", "element": "metal", "power": [60, 90, 150], "cost": [6, 10, 16], "recoil": 0.25},
	"urdimbre": {"es": "Maraña", "en": "Silk Snare", "of": "sedalia", "element": "planta", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "enredado", "chance": [60, 70, 80]},
	"bigotazo": {"es": "Bigotazo", "en": "Whisker Lash", "of": "barbazo", "element": "agua", "power": [55, 80, 140], "cost": [6, 10, 16], "breath": [4, 5, 6]},
	"magosto": {"es": "Magosto", "en": "Nut Roast", "of": "castanazo", "element": "fuego", "power": [55, 80, 135], "cost": [6, 10, 16], "sip": 0.4},
	"vareo": {"es": "Vareo", "en": "Olive Thrash", "of": "olivarro", "element": "planta", "power": [55, 80, 140], "cost": [6, 10, 16],
		"stat": "defence", "by": -1, "on": "foe", "chance": [100, 100, 100]},
	"chapoteo": {"es": "Aguadilla", "en": "Duck Dive", "of": "anadon", "element": "agua", "power": [55, 80, 135], "cost": [6, 10, 16],
		"stat": "speed", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"rapina": {"es": "Rapiña", "en": "Magpie Raid", "of": "urracero", "element": "metal", "power": [60, 90, 140], "cost": [6, 10, 16], "drain": [4, 5, 6]},
	"somierazo": {"es": "Somierazo", "en": "Spring Slam", "of": "somierana", "element": "tierra", "power": [50, 75, 130], "cost": [6, 10, 16], "pounce": 1.5},
	"almenazo": {"es": "Almenazo", "en": "Rampart Bash", "of": "torreon", "element": "roca", "power": [65, 95, 145], "cost": [6, 10, 16],
		"state": "aturdido", "chance": [20, 30, 40]},
	"rasante": {"es": "Rasante", "en": "Low Pass", "of": "vencejet", "element": "viento", "power": [55, 80, 110], "cost": [6, 10, 16], "first": true, "pounce": 1.3},
	"gatuperio": {"es": "Gatuperio", "en": "Alley Mischief", "of": "tejagato", "element": "oscuridad", "power": [55, 80, 135], "cost": [6, 10, 16],
		"stat": "attack", "by": -1, "on": "foe", "chance": [100, 100, 100]},
	"cernida": {"es": "Cernida", "en": "Hover Dive", "of": "mangaviento", "element": "viento", "power": [55, 80, 125], "cost": [6, 10, 16],
		"stat": "speed", "by": 1, "on": "self", "chance": [100, 100, 100]},
	"facturazo": {"es": "Facturazo", "en": "Lost Luggage", "of": "extravion", "element": "oscuridad", "power": [55, 80, 130], "cost": [6, 10, 16], "drain": [4, 5, 6],
		"stat": "speed", "by": -1, "on": "foe", "chance": [30, 40, 50]},
	"interferencia": {"es": "Interferencia", "en": "Static Burst", "of": "radiogrillo", "element": "rayo", "power": [55, 80, 130], "cost": [6, 10, 16],
		"state": "asustado", "chance": [50, 60, 70]},
	"espumillon": {"es": "Espumillón", "en": "Tinsel Whirl", "of": "navileon", "element": "luz", "power": [55, 80, 135], "cost": [6, 10, 16],
		"state": "deslumbrado", "chance": [40, 50, 60]},
	"capaestelar": {"es": "Capa estelar", "en": "Cape of Stars", "of": "dudurrey", "element": "luz", "power": [55, 80, 125], "cost": [6, 10, 16], "sip": 0.3, "cleanse": true},
	"chilena": {"es": "Chilena", "en": "Overhead Kick", "of": "pelotazo", "element": "viento", "power": [55, 80, 110], "cost": [6, 10, 16], "first": true},
	"aceleron": {"es": "Acelerón", "en": "Burnout", "of": "derrapon", "element": "fuego", "power": [60, 85, 125], "cost": [6, 10, 16], "state": "quemado", "chance": [40, 50, 60]},
	"piezasuelta": {"es": "Pieza suelta", "en": "Loose Brick", "of": "encajon", "element": "roca", "power": [55, 80, 120], "cost": [6, 10, 16], "pierce": true},
	"reposapies": {"es": "Reposapiés", "en": "Footrest", "of": "tumbon", "element": "tierra", "power": [55, 80, 120], "cost": [6, 10, 16], "breath": [4, 5, 6]},
	"golcantado": {"es": "Gol cantado", "en": "Goal Call", "of": "relaton", "element": "rayo", "power": [55, 80, 120], "cost": [6, 10, 16], "state": "aturdido", "chance": [25, 30, 35]},
	"palazo": {"es": "Palazo", "en": "Big Stick", "of": "palosaurio", "element": "planta", "power": [55, 80, 125], "cost": [6, 10, 16], "pounce": 1.3},
	"lameton": {"es": "Lametón", "en": "Big Lick", "of": "algodogo", "element": "luz", "power": [55, 80, 120], "cost": [6, 10, 16], "sip": 0.35},
	"trebolada": {"es": "Trebolada", "en": "Clover Shower", "of": "pattyreina", "element": "planta", "power": [55, 80, 125], "cost": [6, 10, 16],
		"stat": "attack", "by": -1, "on": "foe", "chance": [40, 50, 60]},
	"peonza": {"es": "Peonza", "en": "Spinning Top", "of": "piruetina", "element": "viento", "power": [55, 80, 120], "cost": [6, 10, 16], "state": "despeinado", "chance": [50, 60, 70]},
	"huesodemas": {"es": "Hueso de más", "en": "Spare Bone", "of": "tortugon", "element": "roca", "power": [65, 95, 130], "cost": [6, 10, 16],
		"stat": "defence", "by": 1, "on": "self", "chance": [40, 50, 60]},
	"papeleo": {"es": "Papeleo", "en": "Red Tape", "of": "legajon", "element": "oscuridad", "power": [55, 80, 120], "cost": [6, 10, 16],
		"stat": "speed", "by": -1, "on": "foe", "chance": [50, 60, 70]},
}


## True when a hit of element `kind` reacts with `state`: it beats the element the state belongs to.
static func reacts(kind: String, state: String) -> bool:
	return state != "" and LillomonElements.BEATS.get(kind, []).has(STATES[state].of)


## The highest rank (0 to 2) a creature of `level` has unlocked.
static func rank(level: int) -> int:
	var r := 0
	for i in RANK_LEVELS.size():
		if level >= RANK_LEVELS[i]:
			r = i
	return r


## True for a technique that does damage: only those have ranks worth choosing.
static func hits(id: String) -> bool:
	return FAMILIES[id].power[0] > 0


static func power(id: String, at_rank: int) -> int:
	return FAMILIES[id].power[at_rank]


static func cost(id: String, at_rank: int) -> int:
	return FAMILIES[id].cost[at_rank]


static func element(id: String) -> String:
	return FAMILIES[id].element


## True for a technique that acts before speed is looked at.
static func first(id: String) -> bool:
	return id != REST and FAMILIES[id].get("first", false)


## What a job that grows by rank (`breath`, `drain`, `times`) gives at `at_rank`; 0 without it.
static func by_rank(id: String, job: String, at_rank: int) -> int:
	var values: Array = FAMILIES[id].get(job, [])
	return values[at_rank] if not values.is_empty() else 0


static func accuracy(id: String) -> int:
	return FAMILIES[id].get("accuracy", ACCURACY)


## The chance in 100 that `id` leaves its state or moves its stat at `at_rank`; 0 when it does neither.
static func chance(id: String, at_rank: int) -> int:
	var c: Array = FAMILIES[id].get("chance", [])
	return c[at_rank] if not c.is_empty() else 0


## What `id` is called at `at_rank`: a family that hits has a name for each rank, rising with it;
## the others, and a signature, have one.
static func label(id: String, at_rank: int, language: String) -> String:
	var called: Variant = FAMILIES[id][language]
	return str(called[clampi(at_rank, 0, called.size() - 1)]) if called is Array else str(called)


## True for a technique that sets the fight up more than it hurts: a creature left to itself
## keeps its main hits and uses one of these only in its third place.
static func is_support(id: String) -> bool:
	return id != REST and bool(FAMILIES[id].get("support", false))


## True for a technique only one species knows: its last form's own.
static func is_signature(id: String) -> bool:
	return id != REST and FAMILIES[id].has("of")


## The technique only `species` knows, "" when it has none.
static func signature(species: String) -> String:
	for id: String in FAMILIES:
		if FAMILIES[id].get("of", "") == species:
			return id
	return ""
