## Every word the game shows, in Spanish and English.
class_name LillomonTexts
extends RefCounted

const WORDS := {
	"es": {
		"team": "Equipo", "bag": "Mochila", "back": "Volver", "missed": "¡Falla!", "crit": "¡Golpe crítico!",
		"got_state": "¡%s queda %s!", "blocked": "%s está %s y pierde el turno.", "tick": "%s sufre por estar %s.",
		"recovered": "%s ya no está %s.", "state_quemado": "quemado", "state_empapado": "empapado",
		"state_enredado": "enredado", "state_aturdido": "aturdido",
		"stat_attack": "El ataque", "stat_defence": "La defensa", "stat_speed": "La velocidad",
		"stage_up": "¡%s de %s sube!", "stage_down": "¡%s de %s baja!",
		"switch_out": "¡Vuelve, %s!", "switch_in": "¡Adelante, %s!", "foe_next": "¡Sale %s!",
		"item_cesta": "Cesta", "item_bocata": "Bocata", "item_cantimplora": "Cantimplora",
		"used_item": "Le das %s a %s.", "throw": "¡Lanzas una cesta!", "caught": "¡%s está en la cesta!",
		"escaped": "¡Se ha escapado!", "joined": "%s se une a tu equipo.",
		"boxed": "Tu equipo está lleno: %s va a la caja de la estación.", "choose_next": "Elige quién sale ahora.",
		"no_use": "Ahora no serviría de nada.", "empty_bag": "No llevas nada.", "leads": "Va primero",
		"team_hint": "Toca un lillomon para que vaya primero.",
		"got_items": "Recibes 5 cestas, 3 bocatas y 2 cantimploras.",
		"temper_noble": "Noble", "temper_pillo": "Pillo", "temper_sabio": "Sabio",
		"element_piedra": "Piedra", "element_chispa": "Chispa", "element_hierro": "Hierro",
		"element_barro": "Barro", "element_luz": "Luz", "element_sombra": "Sombra",
		"charo_gift": ["Toma, que no se diga: cestas para atrapar lillomon salvajes y algo de merienda.", "Cánsalos primero y lanza la cesta. En la hierba alta hay de todo."],
		"title": "Lillomon", "subtitle": "Corredor del Henares", "beta": "Beta 0.4 · Coslada",
		"new_game": "Empezar", "continue": "Continuar", "erase": "Partida nueva",
		"who": "¿Quién eres?", "chica": "Chica", "chico": "Chico",
		"choose": "Elige a tu lillomon", "choose_hint": "Toca uno para verlo; este será tu compañero",
		"pick": "¡Te elijo!", "level": "Nv%d", "aliento": "Aliento", "rest": "Descansar", "run": "Huir",
		"used": "¡%s usa %s!", "rests": "%s recupera el aliento.", "strong": "¡Le hace mucho daño!",
		"weak": "Apenas le hace nada…", "fainted": "¡%s no puede más!", "wild": "¡Un %s salvaje!",
		"won": "¡Has ganado! %s gana %d de experiencia.", "lost": "%s no puede seguir…",
		"level_up": "¡%s sube al nivel %d!", "evolved": "¡Anda! ¡Ha evolucionado a %s!",
		"ran": "Te escapas sin problemas.", "no_aliento": "No le queda aliento para eso.",
		"healed": "Tus lillomon están como nuevos.", "wait_charo": "Tía Charo te está esperando en la granja.", "tired": "Tu lillomon está agotado. Vuelve a casa a descansar.",
		"map_granja": "Granja del Humedal", "map_humedal": "Parque del Humedal",
		"map_valleaguado": "Valleaguado", "map_estacion": "Barrio de la Estación",
		"sign_humedal": "PARQUE DEL HUMEDAL. Cuidado con la hierba alta: hay lillomon salvajes.",
		"sign_estacion": "CERCANÍAS · COSLADA. Próximo tren a San Fernando: muy pronto.",
		"name_charo": "Tía Charo", "name_rival": "Izan", "name_madre": "Mamá", "name_abuelo": "Abuelo",
		"name_nina": "Niña", "name_vecino": "Vecino", "name_revisor": "Revisor", "name_carta": "Carta",
		"element_brasa": "Brasa", "element_rio": "Río", "element_monte": "Monte", "element_cierzo": "Cierzo",
		"element_neutral": "Normal",
		"about_ciguin": "Un polluelo de cigüeña que aún no sabe aterrizar. Rápido como el cierzo.",
		"about_cangrillo": "Un cangrejo del Henares, cabezota y bien acorazado.",
		"about_chivasco": "Un chivo con ascuas por cuernos. Pega fuerte y aguanta poco.",
		"about_cardillo": "Un erizo de cardos. Tranquilo hasta que lo pisas.",
		"intro": [
			"«Ven a la Granja del Humedal en cuanto puedas. Han nacido cuatro lillomon y uno es para ti. — Tía Charo»",
			"Llevas toda la vida esperando esta carta.",
		],
		"charo_hello": [
			"¡Por fin! Pensaba que te habías perdido por el Humedal.",
			"Mira qué cuatro. Nacieron esta primavera, aquí mismo, en Coslada.",
			"Uno se viene contigo. Elige con la cabeza… o con el corazón, que también vale.",
		],
		"charo_after_pick": ["¡Buena elección! Cuídalo y él te cuidará a ti."],
		"rival_arrives": [
			"…¿Ya has elegido? Qué lento todo.",
			"Soy Izan. Voy a ser el número uno del Corredor, y luego de Madrid entera.",
			"Me llevo este. Le gana al tuyo. No es casualidad: yo no dejo nada al azar.",
			"Vamos a comprobarlo ahora mismo. No pienso perder ni una vez.",
		],
		"rival_lost": [
			"…Tch. Has tenido suerte. Suerte, ¿me oyes?",
			"Esto no vuelve a pasar. La próxima vez no vas a tocarme.",
		],
		"rival_won": [
			"Lo que yo decía. Ni para empezar.",
			"Entrena o quítate de en medio. No me hagas perder el tiempo.",
		],
		"charo_go": [
			"Ay, este Izan… Tiene talento, pero le sobra prisa.",
			"Anda, date una vuelta por Coslada. En la hierba alta del Humedal hay lillomon salvajes para entrenar.",
			"Y pasa por casa: tu madre te los cura en un momento.",
		],
		"charo_again": ["¿Qué tal tu lillomon? Si lo ves cansado, pásate por casa."],
		"madre": ["¡Pero bueno, qué pinta traéis! Venga, a descansar un rato."],
		"abuelo": ["Yo he visto cigüeñas en esta laguna desde antes de que hicieran el metro.", "Dicen que algo las tiene inquietas últimamente…"],
		"nina": ["¿Ese es tu lillomon? ¡Qué mono! Yo quiero uno de fuego."],
		"vecino": ["Para ganar un sello tendrás que ir a San Fernando. Pero el tren todavía no pasa."],
		"revisor": ["La línea a San Fernando abre muy pronto. De momento, Coslada es toda tuya."],
	},
	"en": {
		"team": "Team", "bag": "Bag", "back": "Back", "missed": "It misses!", "crit": "A critical hit!",
		"got_state": "%s is %s!", "blocked": "%s is %s and loses the turn.", "tick": "%s suffers from being %s.",
		"recovered": "%s is no longer %s.", "state_quemado": "burnt", "state_empapado": "soaked",
		"state_enredado": "tangled", "state_aturdido": "stunned",
		"stat_attack": "The attack", "stat_defence": "The defence", "stat_speed": "The speed",
		"stage_up": "%s of %s rises!", "stage_down": "%s of %s falls!",
		"switch_out": "Come back, %s!", "switch_in": "Go, %s!", "foe_next": "Out comes %s!",
		"item_cesta": "Basket", "item_bocata": "Sandwich", "item_cantimplora": "Canteen",
		"used_item": "You give the %s to %s.", "throw": "You throw a basket!", "caught": "%s is in the basket!",
		"escaped": "It got away!", "joined": "%s joins your team.",
		"boxed": "Your team is full: %s goes to the box at the station.", "choose_next": "Choose who goes out now.",
		"no_use": "That would do nothing now.", "empty_bag": "You carry nothing.", "leads": "Goes first",
		"team_hint": "Tap a lillomon to send it first.",
		"got_items": "You get 5 baskets, 3 sandwiches and 2 canteens.",
		"temper_noble": "Noble", "temper_pillo": "Rascal", "temper_sabio": "Wise",
		"element_piedra": "Stone", "element_chispa": "Spark", "element_hierro": "Iron",
		"element_barro": "Mud", "element_luz": "Light", "element_sombra": "Shadow",
		"charo_gift": ["Here, take these: baskets to catch wild lillomon, and a bite to eat.", "Tire them out first, then throw the basket. The tall grass is full of them."],
		"title": "Lillomon", "subtitle": "Corredor del Henares", "beta": "Beta 0.4 · Coslada",
		"new_game": "Start", "continue": "Continue", "erase": "New game",
		"who": "Who are you?", "chica": "Girl", "chico": "Boy",
		"choose": "Choose your lillomon", "choose_hint": "Tap one to see it; this one will be your partner",
		"pick": "I choose you!", "level": "Lv%d", "aliento": "Breath", "rest": "Rest", "run": "Run",
		"used": "%s uses %s!", "rests": "%s gets its breath back.", "strong": "It hits hard!",
		"weak": "It barely does anything…", "fainted": "%s can't go on!", "wild": "A wild %s!",
		"won": "You won! %s gains %d experience.", "lost": "%s can't go on…",
		"level_up": "%s grows to level %d!", "evolved": "Look! It evolved into %s!",
		"ran": "You get away safely.", "no_aliento": "It has no breath left for that.",
		"healed": "Your lillomon are as good as new.", "wait_charo": "Aunt Charo is waiting for you at the farm.", "tired": "Your lillomon is worn out. Go home to rest.",
		"map_granja": "Humedal Farm", "map_humedal": "Humedal Park",
		"map_valleaguado": "Valleaguado", "map_estacion": "Station Quarter",
		"sign_humedal": "HUMEDAL PARK. Mind the tall grass: wild lillomon live there.",
		"sign_estacion": "CERCANÍAS · COSLADA. Next train to San Fernando: very soon.",
		"name_charo": "Aunt Charo", "name_rival": "Izan", "name_madre": "Mum", "name_abuelo": "Grandad",
		"name_nina": "Girl", "name_vecino": "Neighbour", "name_revisor": "Inspector", "name_carta": "Letter",
		"element_brasa": "Ember", "element_rio": "River", "element_monte": "Wild", "element_cierzo": "Gale",
		"element_neutral": "Plain",
		"about_ciguin": "A stork chick that cannot land yet. Quick as the north wind.",
		"about_cangrillo": "A crayfish of the Henares, stubborn and well armoured.",
		"about_chivasco": "A kid goat with embers for horns. Hits hard, tires fast.",
		"about_cardillo": "A thistle hedgehog. Calm until you step on it.",
		"intro": [
			"\"Come to Humedal Farm as soon as you can. Four lillomon have hatched and one is for you. — Aunt Charo\"",
			"You have waited your whole life for this letter.",
		],
		"charo_hello": [
			"At last! I thought you had got lost in the park.",
			"Look at these four. Born this spring, right here in Coslada.",
			"One goes with you. Choose with your head… or your heart, that works too.",
		],
		"charo_after_pick": ["Good choice! Look after it and it will look after you."],
		"rival_arrives": [
			"…Have you picked yet? So slow.",
			"I'm Izan. I'll be number one in the Corredor, and then in all of Madrid.",
			"I'll take this one. It beats yours. No accident: I leave nothing to chance.",
			"Let's prove it right now. I don't plan to lose, ever.",
		],
		"rival_lost": ["…Tch. You got lucky. Lucky, hear me?", "It won't happen again. Next time you won't touch me."],
		"rival_won": ["Just as I said. Not even a warm-up.", "Train or get out of my way. Don't waste my time."],
		"charo_go": [
			"Oh, that Izan… Talented, but always in a hurry.",
			"Go on, take a walk round Coslada. Wild lillomon live in the tall grass of the park: good training.",
			"And drop by home: your mum will patch them up in no time.",
		],
		"charo_again": ["How is your lillomon? If it looks tired, drop by home."],
		"madre": ["Look at the state of you two! Come on, rest a while."],
		"abuelo": ["I have seen storks on this lagoon since before the metro was built.", "They say something has them restless lately…"],
		"nina": ["Is that your lillomon? So cute! I want a fire one."],
		"vecino": ["To win a badge you must go to San Fernando. But the train doesn't run yet."],
		"revisor": ["The line to San Fernando opens very soon. For now, Coslada is all yours."],
	},
}

var language := "es"


static func for_language(code: String) -> LillomonTexts:
	var t := LillomonTexts.new()
	t.language = "es" if code.begins_with("es") else "en"
	return t


func t(key: String) -> String:
	return str(WORDS[language].get(key, key))


func lines(key: String) -> Array:
	return WORDS[language].get(key, [])
