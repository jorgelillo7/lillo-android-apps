extends GutTest

var opened := 7
var colours := {"tile": Color.TEAL, "tile_lip": Color.DARK_SLATE_GRAY, "tab": Color.BLACK,
	"star": Color.GOLD, "arrow": Color.TEAL, "arrow_lip": Color.DARK_SLATE_GRAY}


func before_each() -> void:
	opened = 7


func _map() -> LilloLevelMap:
	var map := LilloLevelMap.new(30, func(n: int) -> int: return 3 if n < opened else 0,
		func(n: int) -> bool: return n <= opened, colours)
	add_child_autofree(map)
	return map


func test_the_next_level_to_play_is_the_last_open_one() -> void:
	assert_eq(_map().next_to_play(), 7)


func test_it_opens_on_the_page_of_the_next_level() -> void:
	opened = 18
	var map := _map()
	map.open("Easy")
	assert_eq(map.page, 1)


func test_pages_stay_in_range() -> void:
	var map := _map()
	map.turn(-1)
	assert_eq(map.page, 0)
	map.turn(5)
	assert_eq(map.page, map.pages() - 1)


func test_the_whole_map_stays_on_every_screen() -> void:
	# Phones both ways round and a foldable's screens, with the room a camera takes at the top.
	for screen in [Vector2(720, 1560), Vector2(1560, 720), Vector2(720, 720), Vector2(800, 720), Vector2(960, 720),
			Vector2(720, 960), Vector2(1152, 720), Vector2(720, 1152)]:
		var room := Control.new()
		add_child_autofree(room)
		room.size = screen - Vector2(32, 64)
		var map := LilloLevelMap.new(30, func(_n: int) -> int: return 3, func(_n: int) -> bool: return true, colours)
		room.add_child(map)
		map.open("Easy")
		await wait_process_frames(3)
		var column: Control = map.get_child(0)
		assert_lte(column.size.y, room.size.y + 0.5, "%s: back and the dots under the levels" % screen)
		assert_lte(column.size.x, room.size.x + 0.5, "%s: the arrows beside them" % screen)


func test_a_tile_emits_its_number() -> void:
	var map := _map()
	watch_signals(map)
	map.open("Easy")
	await wait_process_frames(1)
	var grid: GridContainer = map.find_children("*", "GridContainer", true, false)[0]
	var first: Button = grid.get_child(0).get_child(0)
	first.pressed.emit()
	assert_signal_emitted_with_parameters(map, "picked", [1])
	var locked: Button = grid.get_child(10).get_child(0)
	assert_true(locked.disabled, "level 11 is locked while only 7 are open")
