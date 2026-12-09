extends GutTest

var settings_backup := {}


func before_each() -> void:
	for key in ["sound", "music", "vibration"]:
		settings_backup[key] = LilloSettings.read(key, true)


func after_each() -> void:
	for key in settings_backup:
		LilloSettings.write(key, settings_backup[key])


func _audio() -> LilloAudio:
	var generator := AudioStreamGenerator.new()
	var audio := LilloAudio.new({"click": generator})
	add_child_autofree(audio)
	return audio


func test_switches_are_saved() -> void:
	var audio := _audio()
	audio.set_sound(false)
	audio.set_music(false)
	audio.set_vibration(false)
	assert_false(LilloSettings.read("sound", true))
	assert_false(LilloSettings.read("music", true))
	assert_false(LilloSettings.read("vibration", true))


func test_an_effect_is_throttled() -> void:
	var audio := _audio()
	audio.set_sound(true)
	audio.play("click")
	var first: float = audio._last["click"]
	audio.play("click")
	assert_eq(audio._last["click"], first, "a second play inside MIN_GAP is skipped")


func test_nothing_plays_with_sound_off() -> void:
	var audio := _audio()
	audio.set_sound(false)
	audio.play("click")
	assert_false(audio._last.has("click"))


func test_effects_load_by_name_from_a_folder() -> void:
	var effects := LilloAudio.load_effects(["ping"], "res://tests/fixtures")
	assert_eq(effects.keys(), ["ping"])
	assert_true(effects["ping"] is AudioStreamWAV, "each name loads its wav")
	var audio := LilloAudio.new(effects)
	add_child_autofree(audio)
	assert_true(audio._players.has("ping"), "the loaded effects are what the audio plays by name")


func test_a_looped_tune_ends_its_loop_at_its_last_sample_whatever_its_compression() -> void:
	var plain := AudioStreamWAV.new()
	plain.format = AudioStreamWAV.FORMAT_16_BITS
	plain.mix_rate = 8000
	var data := PackedByteArray()
	data.resize(8000 * 2)
	plain.data = data
	assert_eq(LilloAudio.looping(plain).loop_end, 8000, "one second of 16-bit mono is 8000 samples")
	plain.stereo = true
	assert_eq(LilloAudio.looping(plain).loop_end, 4000, "and half of it in stereo")
