extends GutTest
## The game's words: both languages say the same things, and every twist and cosmetic has a name.


func _keys(d: Dictionary, prefix := "") -> Array:
	var out := []
	for k in d:
		out.append(prefix + str(k))
		if d[k] is Dictionary:
			out.append_array(_keys(d[k], prefix + str(k) + "."))
	out.sort()
	return out


func test_spanish_and_english_hold_the_same_words() -> void:
	assert_eq(_keys(MinigolfTexts.ES), _keys(MinigolfTexts.EN))


func test_every_twist_and_cosmetic_has_a_name_in_both_languages() -> void:
	for texts in [MinigolfTexts.ES, MinigolfTexts.EN]:
		for name in MinigolfTwist.NAMES.slice(1):
			assert_true(texts.twists.has(name), "%s: twist %s" % [texts.language, name])
			assert_ne(str(texts.twists[name].get("name", "")), "")
		assert_eq(texts.patterns.size(), MinigolfCosmetics.PATTERNS.size(), texts.language)
		assert_eq(texts.trails.size(), MinigolfCosmetics.TRAILS.size(), texts.language)
		assert_eq(texts.flags.size(), MinigolfCosmetics.FLAGS.size(), texts.language)
		for kind in ["pattern", "trail", "flag"]:
			for rule in MinigolfCosmetics.rules_of(kind):
				for key in rule:
					assert_true(texts.rules.has(key), "%s: rule %s" % [texts.language, key])
