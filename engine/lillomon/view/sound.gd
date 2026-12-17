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


## True while the game's effects and music are heard.
static func on() -> bool:
	return audio == null or audio.sound_on or audio.music_on


## Turns every effect and the music on or off, and keeps the choice.
static func switch(heard: bool) -> void:
	if audio != null:
		audio.set_sound(heard)
		audio.set_music(heard)


static func play(name: String, pitch := 1.0) -> void:
	if audio != null:
		audio.play(name, pitch)


## True when the tune `name` has its file in assets/sounds.
static func has_tune(name: String) -> bool:
	return ResourceLoader.exists("res://assets/sounds/music_%s.wav" % name)


## The first of `names` that has its file: a tune not composed yet gives way to the next.
static func first_tune(names: Array) -> String:
	for name: String in names:
		if has_tune(name):
			return name
	return ""


## Loops the tune `name` ("title", "campo", "barrio", "combate", "rival", and "lider" and
## "victoria" where they exist).
static func music(name: String) -> void:
	if audio == null:
		return
	if not _tunes.has(name):
		_tunes[name] = LilloAudio.looping(load("res://assets/sounds/music_%s.wav" % name))
	audio.music(_tunes[name])
