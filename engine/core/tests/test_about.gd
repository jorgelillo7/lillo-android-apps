extends GutTest


func _about(privacy: Array) -> LilloAbout:
	var credits := [{"what": "Engine", "who": "Godot", "licence": "MIT", "link": "godotengine.org"}]
	var about := LilloAbout.new("Game", "Version 1", credits, "No data", "Close", Color.BLACK, Color.YELLOW,
		SystemFont.new(), "", privacy)
	add_child_autofree(about)
	return about


func _links(about: LilloAbout) -> Array[String]:
	var texts: Array[String] = []
	for node in about.find_children("*", "LinkButton", true, false):
		texts.append((node as LinkButton).text)
	return texts


func test_the_privacy_policy_link_shows_its_name() -> void:
	assert_eq(_links(_about(["Privacy policy", "example.com/privacy/"])), ["godotengine.org", "Privacy policy"] as Array[String])


func test_without_a_privacy_policy_only_the_credits_link() -> void:
	assert_eq(_links(_about([])), ["godotengine.org"] as Array[String])


func test_an_empty_who_or_licence_takes_no_line() -> void:
	var about := LilloAbout.new("Game", "Version 1", [{"what": "Fonts", "who": "", "licence": ""}], "", "Close",
		Color.BLACK, Color.YELLOW, SystemFont.new())
	add_child_autofree(about)
	var texts := about.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_false(texts.has(""), "no blank label: %s" % [texts])


func _smallest_text(card: Control) -> int:
	var smallest := 1000
	for node in card.find_children("*", "Control", true, false):
		if node is Label or node is LinkButton:
			smallest = mini(smallest, (node as Control).get_theme_font_size("font_size"))
	return smallest


func test_no_text_on_the_about_or_help_card_is_under_24_px() -> void:
	var about := LilloAbout.new("Game", "Version 1", [{"what": "Engine", "who": "Godot", "licence": "MIT",
		"link": "godotengine.org"}], "No data", "Close", Color.BLACK, Color.YELLOW, SystemFont.new(), "A story",
		["Privacy policy", "example.com/privacy/"])
	add_child_autofree(about)
	assert_gte(_smallest_text(about), 24)
	var help := LilloInfoCard.new("How to play", [{"heading": "Aim", "body": "Drag back."}], "Close",
		Color.BLACK, Color.YELLOW, SystemFont.new())
	add_child_autofree(help)
	assert_gte(_smallest_text(help), 24)


func test_an_about_card_freed_while_it_waits_to_fit_leaves_no_error() -> void:
	var about := _about([])
	about.resized.emit()
	await get_tree().process_frame
	about.free()
	await wait_process_frames(3)
	assert_true(true, "the fit that was waiting a frame did not resume on the freed card")
