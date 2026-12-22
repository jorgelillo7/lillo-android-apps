extends RefCounted
## Every word of the penalties, in Spanish (the league's language): screens, results and the
## lines of Lloriquín, the league's reporter, who mocks whoever is losing.

const RESULT := {"goal": "¡GOOOL!", "save": "¡PARADÓN!", "post": "¡AL PALO!", "miss": "¡FUERA!", "retake": "¡SE REPITE!"}
const WHY := {
	"todo_o_nada": "Todo o nada… y fue nada: a las nubes",
	"gafe_bien": "¡El portero tropieza solo! Cosas del gafe",
	"gafe_mal": "Resbala en el punto de penalti. Gafe de manual",
	"reglamento": "ExcelLucen saca el reglamento: se repite",
}

const RARITY_NAME := {"comun": "CANTERA", "plata": "PLATA", "oro": "ORO", "leyenda": "LEYENDA"}
const ROLE_NAME := {"shooter": "TIRADOR", "keeper": "PORTERO"}

## A trick as a card shows it: two or three words.
const TRICKS_SHORT := {
	"canon": "Cañonazo", "colocador": "Colocador", "pillo": "Ve al portero", "audio": "Audio de 9:47",
	"reglamento": "Se repite si falla", "todo_o_nada": "Todo o nada", "gafe": "Gafe",
	"gigante": "Gigante", "muelle": "Muelle", "adivino": "Adivino", "info": "Info de dentro",
	"chanchullo": "Chanchullo", "clarisimo": "Lo ve clarísimo",
}

## The About card's credits (LilloAbout).
const LEFT_MIDWAY := "La tanda que dejaste a medias cuenta como derrota: la repites con otra tanda."

const CREDITS := [
	{"what": "Futbolistas", "who": "Animated Characters de Kenney", "licence": "CC0", "link": "kenney.nl"},
	{"what": "Animaciones", "who": "Universal Animation Library de Quaternius", "licence": "CC0", "link": "quaternius.com"},
	{"what": "Letras", "who": "Luckiest Guy (Astigmatic) y Fredoka", "licence": "Apache 2.0 y OFL", "link": "fonts.google.com"},
	{"what": "Motor", "who": "Godot Engine", "licence": "Licencia MIT", "link": "godotengine.org"},
]

## Tricks that read the AI keeper: with two players they do nothing, and the shooter is told so.
const AGAINST_THE_AI := ["pillo", "audio"]
const AGAINST_THE_AI_NOTE := "«%s» solo funciona contra la máquina"

## What the pillo sees, by where the rival's keeper will go: left, centre, right.
const TELL := ["%s le ha pillado: se va a la izquierda", "%s le ha pillado: se queda en el centro",
	"%s le ha pillado: se va a la derecha"]

const SHOOT_HELP := "Arrastra el dedo a la portería y suelta para chutar"
## With two players, over the shot.
const SHOOTS := "Chuta %s"
const KEEP_HELP := "Toca izquierda, centro o derecha para tirarte"

## Lloriquín on each rival's habits, whole on the bracket. Sides as the screen shows them (the camera
## is always behind the ball), matching shootout.gd HABITS.
const HABIT_TIP := {
	"manu": "ManuPodcast se queda mucho en el centro: está escuchando un audio de 9:47",
	"fabio": "LlorosFabio se tira casi siempre a la derecha, y chuta a la izquierda",
	"lucen": "ExcelLucen nunca se queda quieto: se tira a un lado sí o sí",
	"pablo": "PabloChanchus chuta casi siempre a la derecha. Al límite de lo legal",
	"ruben": "RubenTodoONada se tira siempre, y a veces la pica por el centro",
	"javi": "NostraJavi lo ve clarísimo: se tira a la izquierda. Casi siempre",
	"gafe": "LilloGafe: ni él sabe adónde va. Que no te mire",
	"guest": "El Invitado va donde puede",
}
## The half of a tip about where they shoot, for whoever keeps, and what is left of it for whoever
## shoots. A rival not here has no side of their own to shoot to, and their whole tip is about the dive.
const SHOTS_TIP := {
	"fabio": "LlorosFabio chuta casi siempre a la izquierda",
	"pablo": "PabloChanchus chuta casi siempre a la derecha. Al límite de lo legal",
	"ruben": "RubenTodoONada a veces la pica por el centro",
}
const DIVES_TIP := {
	"fabio": "LlorosFabio se tira casi siempre a la derecha",
	"pablo": "",
	"ruben": "RubenTodoONada se tira siempre",
}

## Lloriquín after a kick, by what happened and to whom.
const AFTER := {
	"you_scored": ["Golazo. Que alguien le pase un pañuelo al portero", "Ni la vio. Ni la olió",
		"A la red. Así se tira un penalti, señores"],
	"you_missed": ["Sin palabras. Bueno, con muchas, pero no publicables", "Esa la paraba hasta mi abuela",
		"Directa a la grada. Recuerdo para un aficionado"],
	"you_saved": ["¡Paradón! Ese portero merece cláusula", "Adivinó el lado. O se lo chivaron",
		"Manos de seda. Eso no se compra en el mercado"],
	"they_scored": ["Gol del rival. Empieza a oler a lágrima", "Imparable. O eso dirá en el grupo",
		"Te la ha colado por donde no mirabas"],
}

const LOSE_LINES := ["Tanda perdida. Ve sacando los pañuelos", "Derrota. Mañana dirás que el césped estaba alto",
	"Pierdes. Ya tienes excusa: la culpa es del árbitro"]


static func pick(lines: Array, salt: int) -> String:
	return lines[absi(salt) % lines.size()]


## Training in a tournament pack.
const BOOSTS := {
	"entreno_tiro": {"name": "Sesión de tiro", "what": "+1 nivel a tus 5 tiradores", "done": "¡Tus tiradores suben de nivel!"},
	"entreno_portero": {"name": "Guantes nuevos", "what": "+1 nivel a tu portero", "done": "¡Tu portero sube de nivel!"},
}

const CHAMPION_LINES := ["Campeón. Hoy lloran los otros siete", "Campeón. Ya tienes tema para todo el año en el grupo",
	"Torneo ganado. Lloriquín se queda sin crónica de lágrimas"]


## Lloriquín on the loser of a two-player shootout.
static func duo_line(loser: String, salt: int) -> String:
	var lines := ["%s llora. Que alguien le pase un pañuelo", "%s pide revancha antes de secarse las lágrimas",
		"%s dirá que el césped estaba alto"]
	return lines[absi(salt) % lines.size()] % loser
