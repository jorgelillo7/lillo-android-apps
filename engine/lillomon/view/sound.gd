## The game's sounds and music, reachable from any screen. Silent until main.gd sets `audio`.
class_name LillomonSound
extends RefCounted

const EFFECTS := ["click", "blip", "bump", "rustle", "door", "encounter", "hit", "strong", "weak", "faint",
	"neutral", "fuego", "agua", "planta", "viento", "roca", "rayo", "metal", "tierra", "luz", "oscuridad",
	"impact_neutral", "impact_fuego", "impact_agua", "impact_planta", "impact_viento", "impact_roca", "impact_rayo",
	"impact_metal", "impact_tierra", "impact_luz", "impact_oscuridad",
	"throw", "wobble", "caught", "up", "down", "rest", "run", "heal", "levelup", "evolve", "victory", "defeat"]

static var audio: LilloAudio
static var _tunes := {}


static func play(name: String, pitch := 1.0) -> void:
	if audio != null:
		audio.play(name, pitch)


## Loops the tune `name` ("title", "campo", "barrio", "combate", "rival").
static func music(name: String) -> void:
	if audio == null:
		return
	if not _tunes.has(name):
		_tunes[name] = LilloAudio.looping(load("res://assets/sounds/music_%s.wav" % name))
	audio.music(_tunes[name])
