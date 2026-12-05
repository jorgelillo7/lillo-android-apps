extends GutTest


## English and Spanish carry the same words: the same keys, lists of the same length and every
## text with the same placeholders, so neither language misses a line or breaks a format.
func test_english_and_spanish_carry_the_same_words() -> void:
	var es := SummandosTexts.for_language("es")
	var en := SummandosTexts.for_language("en")
	_same(es, en, "texts")


## Any language but Spanish gets English.
func test_another_language_gets_english() -> void:
	assert_eq(SummandosTexts.for_language("fr"), SummandosTexts.for_language("en"))
	assert_eq(SummandosTexts.for_language("es").title, "Sumandos")


func _same(es: Variant, en: Variant, where: String) -> void:
	assert_eq(typeof(es), typeof(en), where)
	if es is Dictionary:
		var es_keys: Array = es.keys()
		var en_keys: Array = en.keys()
		es_keys.sort()
		en_keys.sort()
		assert_eq(es_keys, en_keys, where)
		for key in es:
			if en.has(key):
				_same(es[key], en[key], "%s.%s" % [where, key])
	elif es is Array:
		assert_eq(es.size(), en.size(), where)
		for i in mini(es.size(), en.size()):
			_same(es[i], en[i], "%s[%d]" % [where, i])
	elif es is String:
		assert_eq(_placeholders(es), _placeholders(en), "%s: %s / %s" % [where, es, en])


func _placeholders(text: String) -> Array:
	var found := []
	var pattern := RegEx.create_from_string("%[sd]")
	for match in pattern.search_all(text):
		found.append(match.get_string())
	return found
