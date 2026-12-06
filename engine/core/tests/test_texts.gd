extends GutTest
## LilloTexts: the words every game's Settings and About screens share.


func test_both_languages_carry_the_same_keys() -> void:
	var es := LilloTexts.common("es")
	var en := LilloTexts.common("en")
	var es_keys := es.keys()
	es_keys.sort()
	var en_keys := en.keys()
	en_keys.sort()
	assert_eq(es_keys, en_keys)
	for key in es:
		assert_eq(str(es[key]).count("%s"), str(en[key]).count("%s"), "%s keeps its placeholder" % key)


func test_spanish_is_asked_for_and_anything_else_gets_english() -> void:
	assert_eq(LilloTexts.common("es").settings, "Ajustes")
	assert_eq(LilloTexts.common("en").settings, "Settings")
	assert_eq(LilloTexts.common("fr"), LilloTexts.common("en"))


func test_a_switch_says_its_state() -> void:
	var en := LilloTexts.common("en")
	assert_eq([en.sound_on, en.sound_off], ["Sound: on", "Sound: off"])
	assert_eq([en.music_on, en.music_off], ["Music: on", "Music: off"])
	assert_eq([en.vibration_on, en.vibration_off], ["Vibration: on", "Vibration: off"])
	assert_eq(LilloTexts.common("es").version % "1.2", "Versión 1.2")
