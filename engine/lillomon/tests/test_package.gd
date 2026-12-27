extends GutTest
## What goes in the package a player installs, and what stays with the project.


func test_the_debug_set_up_stays_out_of_the_package_and_the_game_does_not_lean_on_it() -> void:
	var presets := ConfigFile.new()
	assert_eq(presets.load("res://export_presets.cfg"), OK)
	var out: Array = Array(str(presets.get_value("preset.0", "exclude_filter")).split(",")).map(func(f: String) -> String: return f.strip_edges())
	for left: String in ["staging.gd", "staging.tscn", "tests/*", "tools/*"]:
		assert_true(out.has(left), "%s is left out" % left)
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), "res://main.tscn")
	var script: Script = load("res://main.gd")
	while script != null:
		assert_ne(script.resource_path, "res://staging.gd")
		assert_false(script.source_code.contains("get_cmdline"), "%s takes nothing from the command line" % script.resource_path)
		script = script.get_base_script()


func test_the_debug_set_up_is_the_game_itself_with_a_way_in() -> void:
	var staged: Script = (load("res://staging.tscn") as PackedScene).get_state().get_node_property_value(0, 0)
	assert_eq(staged.get_base_script(), load("res://main.gd"))


func test_nothing_under_tools_is_imported() -> void:
	assert_true(FileAccess.file_exists("res://tools/.gdignore"))
