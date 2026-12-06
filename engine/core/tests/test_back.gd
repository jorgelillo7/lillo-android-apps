extends GutTest

var ran: Array[String] = []


func before_each() -> void:
	ran.clear()


func _ladder(paused: bool, on_map: bool) -> LilloBack:
	var back := LilloBack.new() \
		.when(func(): return paused, func(): ran.append("resume")) \
		.when(func(): return on_map, func(): ran.append("menu"))
	back.on_first_screen = func(): ran.append("quit")
	return back


func test_back_runs_the_first_step_that_applies() -> void:
	_ladder(true, true).handle(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_eq(ran, ["resume"] as Array[String])
	ran.clear()
	_ladder(false, true).handle(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_eq(ran, ["menu"] as Array[String])


func test_back_on_the_first_screen_leaves_the_game() -> void:
	_ladder(false, false).handle(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_eq(ran, ["quit"] as Array[String])


func test_other_notifications_are_ignored() -> void:
	assert_false(_ladder(true, true).handle(Node.NOTIFICATION_APPLICATION_PAUSED))
	assert_eq(ran, [] as Array[String])
