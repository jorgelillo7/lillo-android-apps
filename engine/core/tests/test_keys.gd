extends GutTest

var keys: LilloKeys
var under: VBoxContainer
var over: VBoxContainer


func before_each() -> void:
	under = _screen(["one", "two"])
	over = _screen(["three", "four"])
	over.hide()
	keys = LilloKeys.new()
	keys.roots = [over, under]
	add_child_autofree(keys)


func _screen(names: Array) -> VBoxContainer:
	var box := VBoxContainer.new()
	for name: String in names:
		var button := Button.new()
		button.name = name
		button.text = name
		box.add_child(button)
	add_child_autofree(box)
	return box


func _held() -> String:
	var held := get_viewport().gui_get_focus_owner()
	return str(held.name) if held != null else ""


func _stick(value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis_value = value
	return event


func test_a_controller_or_a_keyboard_wakes_the_focus_and_a_touch_puts_it_away() -> void:
	assert_false(keys.heed(_stick(0.2)), "a stick barely moved is not used")
	assert_false(keys.active)
	for event: InputEvent in [InputEventJoypadButton.new(), InputEventKey.new(), _stick(-0.9)]:
		assert_true(keys.heed(event))
		await wait_process_frames(2)
		assert_eq(_held(), "one", "the first button takes the focus")
		assert_false(keys.heed(InputEventScreenTouch.new()))
		assert_eq(_held(), "", "and a touch lets go of it")


func test_the_screen_on_top_takes_the_focus() -> void:
	keys.active = true
	await wait_process_frames(2)
	over.show()
	await wait_process_frames(2)
	assert_eq(_held(), "three", "a screen opened over another")
	over.hide()
	await wait_process_frames(2)
	assert_eq(_held(), "one", "and back once it closes")


func test_the_button_marked_to_lead_goes_first_and_one_switched_off_never() -> void:
	under.get_node("two").set_meta(LilloKeys.LEAD, true)
	keys.active = true
	await wait_process_frames(2)
	assert_eq(_held(), "two")
	under.get_node("two").disabled = true
	await wait_process_frames(2)
	assert_eq(_held(), "one")


func test_a_talk_with_nothing_to_press_keeps_the_focus_off_what_is_under_it() -> void:
	var talk := _screen([])
	keys.roots = [talk, under]
	keys.talk = talk
	keys.active = true
	await wait_process_frames(2)
	assert_eq(_held(), "")
	talk.hide()
	await wait_process_frames(2)
	assert_eq(_held(), "one")


func test_a_controller_s_buttons_accept_and_cancel_once_each() -> void:
	LilloKeys.controller_buttons()
	LilloKeys.controller_buttons()
	for pair: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var tied := InputMap.action_get_events(pair[0]).filter(func(e: InputEvent) -> bool:
			return e is InputEventJoypadButton and e.button_index == pair[1])
		assert_eq(tied.size(), 1, pair[0])
