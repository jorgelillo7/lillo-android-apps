extends GutTest
## LilloSafeArea keeps a container clear of cutouts on every resize, and lets go of it once freed.


func _listeners() -> int:
	return get_viewport().size_changed.get_connections().size()


func test_an_attached_container_gets_margins_and_follows_resizes() -> void:
	var root := MarginContainer.new()
	add_child_autofree(root)
	var before := _listeners()
	LilloSafeArea.attach(root)
	assert_eq(_listeners(), before + 1, "it listens to the window")
	assert_gte(root.get_theme_constant("margin_top"), LilloSafeArea.MINIMUM)


func test_a_freed_container_is_never_refitted() -> void:
	var before := _listeners()
	for i in 3:
		var root := MarginContainer.new()
		add_child(root)
		LilloSafeArea.attach(root)
		root.free()
	assert_eq(_listeners(), before, "no listener is left behind")
	get_viewport().size_changed.emit()
