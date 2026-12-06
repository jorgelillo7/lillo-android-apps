## The Android back button (and gesture) as a ladder of steps: the first step whose condition holds
## runs, and when none does the game quits, as back on an app's first screen leaves it. The game's
## project.godot needs `application/config/quit_on_go_back=false`; its root node forwards every
## notification:
##
##   var back := LilloBack.new().when(func(): return paused, _resume).when(func(): return ui.current != "menu", _show_menu)
##   func _notification(what: int) -> void: back.handle(what)
class_name LilloBack
extends RefCounted

var _steps: Array[Array] = []
## What back does when no step applies; quits the game by default.
var on_first_screen: Callable = func() -> void: (Engine.get_main_loop() as SceneTree).quit()


## Adds a step after the ones already added: `action` runs when `condition` returns true.
func when(condition: Callable, action: Callable) -> LilloBack:
	_steps.append([condition, action])
	return self


## Acts on a back request and says so; any other notification is ignored.
func handle(what: int) -> bool:
	if what != Node.NOTIFICATION_WM_GO_BACK_REQUEST:
		return false
	go_back()
	return true


## Runs the first step that applies, or `on_first_screen`.
func go_back() -> void:
	for step in _steps:
		if step[0].call():
			step[1].call()
			return
	on_first_screen.call()
