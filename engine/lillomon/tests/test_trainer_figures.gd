extends GutTest
## The trainers as they are drawn in a fight.


func test_the_two_children_stand_on_the_same_floor_as_everybody_and_shorter() -> void:
	for id: String in ["gabriel", "bruno"]:
		var art: Texture2D = load("res://assets/trainers/%s.png" % id)
		var drawn := art.get_image().get_used_rect()
		assert_eq(drawn.end.y, art.get_height(), "%s: the feet touch the picture's foot, so no gap opens under them" % id)
		assert_between(float(drawn.size.y) / art.get_height(), 0.7, 0.85, "%s is a child beside a grown-up" % id)
		assert_eq(drawn.size.x, art.get_width(), "%s: no empty side moves the figure off its spot" % id)
	for id: String in ["arturo", "adela"]:
		var art: Texture2D = load("res://assets/trainers/%s.png" % id)
		var drawn := art.get_image().get_used_rect()
		assert_eq(drawn.end.y, art.get_height(), "%s: the feet touch the picture's foot" % id)
		assert_between(float(drawn.size.y) / art.get_height(), 0.6, 0.7, "%s is the smallest of them" % id)
		assert_eq(drawn.size.x, art.get_width(), "%s: no empty side moves the figure off its spot" % id)
	var emma: Texture2D = load("res://assets/trainers/emma.png")
	assert_eq(emma.get_image().get_used_rect().size.y, emma.get_height(), "their teenage friend fills hers")


func test_every_trainer_has_a_figure_drawn_whole_or_their_own_from_the_map() -> void:
	for map: String in LillomonMaps.MAPS:
		for who: Dictionary in LillomonMaps.MAPS[map].npcs:
			if who.has("team"):
				var figure: String = who.get("figure", who.actor)
				assert_true(ResourceLoader.exists("res://assets/trainers/%s.png" % figure) or ResourceLoader.exists("res://assets/actors/%s.png" % figure), "%s of %s" % [who.id, map])
