extends GutTest
## LilloAndroid off a phone (on one, tools/smoke_test.sh and the release checks cover it).


func test_off_android_there_is_no_link_and_nothing_is_shared() -> void:
	assert_eq(LilloAndroid.opened_link(), "")
	assert_eq(LilloAndroid.new_link(), "")
	assert_false(LilloAndroid.share_text("hola", "Enviar"))
	assert_false(LilloAndroid.share_image("/tmp/none.png", "hola", "Enviar"))
