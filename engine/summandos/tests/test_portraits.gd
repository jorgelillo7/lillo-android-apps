extends GutTest
## A boss portrait is rendered a frame after it is asked for; the screen that asked may be gone by then.


func test_a_portrait_whose_host_is_freed_before_it_renders_is_dropped() -> void:
	var look := SummandosLevel.boss_look(SummandosLevel.Mode.NORMAL, 5)
	var key := SummandosPortraits.boss_key(look)
	SummandosPortraits._done.erase(key)
	# Headless, a picture asked for by an earlier test waits for a frame that is never drawn.
	SummandosPortraits._waiting.erase(key)
	var host := Node.new()
	add_child(host)
	var picture := SummandosPortraits.boss(look, host, SummandosPalette.named("sunset"))
	autofree(picture)
	assert_true(SummandosPortraits._waiting.has(key), "the picture waits for its render")
	host.free()
	await wait_process_frames(2)
	assert_false(SummandosPortraits._waiting.has(key), "a dropped render is not left waiting for good")
	assert_null(picture.texture)
