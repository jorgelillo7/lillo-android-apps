## The words every game's Settings and About screens share, in Spanish and English. A game merges
## them under its own texts: `LilloTexts.common(language).merged({...})`.
class_name LilloTexts
extends RefCounted

const ES := {
	"settings": "Ajustes", "about": "Acerca de", "close": "Cerrar", "version": "Versión %s",
	"privacy": "Política de privacidad", "help": "Cómo se juega",
	"sound_on": "Sonido: sí", "sound_off": "Sonido: no", "music_on": "Música: sí",
	"music_off": "Música: no", "vibration_on": "Vibración: sí", "vibration_off": "Vibración: no",
}

const EN := {
	"settings": "Settings", "about": "About", "close": "Close", "version": "Version %s",
	"privacy": "Privacy policy", "help": "How to play",
	"sound_on": "Sound: on", "sound_off": "Sound: off", "music_on": "Music: on",
	"music_off": "Music: off", "vibration_on": "Vibration: on", "vibration_off": "Vibration: off",
}


## The shared words in `language` ("es"; anything else gets English), a copy the game may extend.
static func common(language: String) -> Dictionary:
	return (ES if language == "es" else EN).duplicate()
