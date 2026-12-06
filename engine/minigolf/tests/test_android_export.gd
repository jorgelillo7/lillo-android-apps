extends GutTest
## The manifest entries the Android export plugin adds: each link answered by one component.

const PLUGIN_PATH := "res://addons/minigolf_android/android_export.gd"


func _own_methods() -> Array[String]:
	var script: Script = load(PLUGIN_PATH)
	var names: Array[String] = []
	for method in script.get_script_method_list():
		names.append(method["name"])
	return names


func test_links_go_on_one_alias_and_never_through_the_activity_hook() -> void:
	assert_false(_own_methods().has("_get_android_manifest_activity_element_contents"),
		"Godot copies activity contents onto GodotApp and GodotAppLauncher: two targets, a chooser")
	var contents: String = load(PLUGIN_PATH).link_alias()
	assert_eq(contents.count("<activity-alias"), 1)
	assert_string_contains(contents, 'android:targetActivity="com.godot.game.GodotApp"')
	assert_string_contains(contents, 'android:exported="true"')
	assert_eq(contents.count('android:scheme="puttdash" android:host="g"'), 1)
	assert_eq(contents.count('android:host="jorgelillo7.github.io" android:pathPrefix="/g/"'), 1)
	assert_eq(contents.count('android:autoVerify="true"'), 1)
	var xml := XMLParser.new()
	assert_eq(xml.open_buffer(contents.to_utf8_buffer()), OK)
	var depth := 0
	while xml.read() == OK:
		match xml.get_node_type():
			XMLParser.NODE_ELEMENT:
				if not xml.is_empty():
					depth += 1
			XMLParser.NODE_ELEMENT_END:
				depth -= 1
	assert_eq(depth, 0, "the snippet's tags are balanced")
