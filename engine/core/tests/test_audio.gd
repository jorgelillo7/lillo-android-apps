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


func test_the_music_stops_until_a_track_is_asked_for_again() -> void:
	var audio := _audio()
	audio.set_music(true)
	var track := AudioStreamGenerator.new()
	audio.music(track)
	assert_true(audio._music.playing)
	audio.stop_music()
	assert_false(audio._music.playing, "silence")
	audio.music(track)
	assert_true(audio._music.playing, "the same track asked for again plays")


func test_effects_load_by_name_from_a_folder() -> void:
	var effects := LilloAudio.load_effects(["ping"], "res://tests/fixtures")
	assert_eq(effects.keys(), ["ping"])
	assert_true(effects["ping"] is AudioStreamWAV, "each name loads its wav")
	var audio := LilloAudio.new(effects)
	add_child_autofree(audio)
	assert_true(audio._players.has("ping"), "the loaded effects are what the audio plays by name")


func test_a_tune_plays_by_name_and_goes_on_when_asked_for_again() -> void:
	var audio := _audio()
	audio.set_music(true)
	audio.tune("ping", "res://tests/fixtures")
	assert_true(audio._music.playing)
	var track := audio._track as AudioStreamWAV
	assert_eq(track.loop_mode, AudioStreamWAV.LOOP_FORWARD, "it loops")
	audio.tune("ping", "res://tests/fixtures")
	assert_eq(audio._track, track, "the same tune is not made again, so it does not start over")
	assert_true(LilloAudio.has_tune("ping", "res://tests/fixtures"))
	assert_false(LilloAudio.has_tune("pong", "res://tests/fixtures"), "a tune with no file")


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
	var packed := AudioStreamWAV.load_from_buffer(_wav_file(8000, 8000), {"compress/mode": 2})
	assert_eq(packed.format, AudioStreamWAV.FORMAT_QOA, "a tune imported compressed, as the games ship theirs")
	assert_lt(packed.data.size(), 8000 * 2, "whose bytes no longer count its samples")
	assert_eq(LilloAudio.looping(packed).loop_end, 8000, "still loops at its last sample")


## The bytes of a 16-bit mono WAV file of `samples` samples of a ramp at `rate`.
func _wav_file(samples: int, rate: int) -> PackedByteArray:
	var file := StreamPeerBuffer.new()
	file.put_data("RIFF".to_ascii_buffer())
	file.put_u32(36 + samples * 2)
	file.put_data("WAVEfmt ".to_ascii_buffer())
	file.put_u32(16)
	file.put_u16(1)
	file.put_u16(1)
	file.put_u32(rate)
	file.put_u32(rate * 2)
	file.put_u16(2)
	file.put_u16(16)
	file.put_data("data".to_ascii_buffer())
	file.put_u32(samples * 2)
	for i in samples:
		file.put_16((i % 200) * 100 - 10000)
	return file.data_array
