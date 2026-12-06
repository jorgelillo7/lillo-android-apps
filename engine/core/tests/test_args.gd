extends GutTest
## LilloArgs: the `--name=value` options a game is started with for screenshots and checks.

var args := PackedStringArray(["--lang=es", "--demo", "--seed=7", "--lang=en", "--url=a=b"])


func test_a_value_is_what_follows_the_equals_sign() -> void:
	assert_eq(LilloArgs.value("--seed", "", args), "7")
	assert_eq(LilloArgs.value("--url", "", args), "a=b", "everything after the first equals sign")


func test_the_last_of_a_repeated_option_wins() -> void:
	assert_eq(LilloArgs.value("--lang", "", args), "en")


func test_a_missing_option_gives_the_fallback() -> void:
	assert_eq(LilloArgs.value("--me", "ruben", args), "ruben")
	assert_eq(LilloArgs.value("--demo", "no", args), "no", "a bare flag carries no value")


func test_has_tells_an_option_with_a_value_from_a_bare_flag() -> void:
	assert_true(LilloArgs.has("--seed", args))
	assert_false(LilloArgs.has("--demo", args), "--demo is a flag, not --demo=...")
	assert_false(LilloArgs.has("--se", args), "a prefix of a name is not the name")
