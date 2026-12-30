extends GutTest
## A test that opens the game itself: its saved games go to a file of the tests' own, erased before and after
## each one. A file that adds its own before_each or after_each calls super().

const NINE := ["pano", "chatarra", "maqueta", "cantil", "claustro", "yeso", "hogaza", "carrizo", "barrio"]

var SAVE := "user://test-settings-%d.cfg" % OS.get_process_id()


func before_each() -> void:
	LilloSettings.redirect = SAVE
	LilloSettings.wipe(SAVE)


func after_each() -> void:
	LilloSettings.wipe(SAVE)
	LilloSettings.redirect = ""


## A screen of `size` for a game to be opened on.
func screen_of(size: Vector2i) -> SubViewport:
	var port := SubViewport.new()
	port.size = size
	add_child_autofree(port)
	return port


## The game at its title, in `language` (it follows the system's otherwise) and with its fights' waits cut
## short, on the test's own screen or on `port`.
func opened(language := "es", port: Node = null) -> Node:
	var it: Node = load("res://main.tscn").instantiate()
	it.texts = LillomonTexts.for_language(language)
	if port == null:
		add_child_autofree(it)
	else:
		port.add_child(it)
	it.battle_view.pause = 0.01
	await get_tree().process_frame
	return it


## The game past its first screen with `kept` in its saved game, by the name of each variable; with a `map`, the
## player is in the world at its `at`. A `team` of [[species, level]] is its party.
func playing(kept := {}, language := "es", port: Node = null) -> Node:
	var it: Node = await opened(language, port)
	it.screens.close()
	for what: String in kept:
		if what == "team":
			it.save.party = kept.team.map(func(one: Array) -> LillomonMonster: return LillomonMonster.new(one[0], one[1]))
		else:
			assert(what in it.save, "a saved game holds no %s" % what)
			it.save.set(what, kept[what].duplicate() if kept[what] is Array or kept[what] is Dictionary else kept[what])
	if kept.has("map"):
		it._enter_world()
	return it
