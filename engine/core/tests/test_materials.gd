extends GutTest


func test_flat_materials_are_plain_see_through_or_glowing() -> void:
	assert_eq(LilloMaterials.flat(Color.RED).albedo_color, Color.RED)
	assert_eq(LilloMaterials.flat(Color.RED, true).transparency, BaseMaterial3D.TRANSPARENCY_ALPHA)
	assert_true(LilloMaterials.flat(Color.RED, false, true).emission_enabled)


func test_shader_materials_carry_their_colours() -> void:
	var bands := LilloMaterials.bands(Color.WHITE, Color.GRAY, 6.0)
	assert_eq(bands.get_shader_parameter("period"), 6.0)
	assert_eq(LilloMaterials.badge(Color.BLUE).get_shader_parameter("colour"), Color.BLUE)


func test_a_team_material_carries_its_texture_and_colour() -> void:
	var texture := ImageTexture.create_from_image(Image.create(2, 2, false, Image.FORMAT_RGB8))
	var material := LilloMaterials.team(texture, Color.ORANGE)
	assert_eq(material.get_shader_parameter("team"), Color.ORANGE)
	assert_eq(material.get_shader_parameter("albedo_texture"), texture)


func test_an_outlined_material_draws_its_rim_as_a_next_pass() -> void:
	var own := StandardMaterial3D.new()
	var out := LilloMaterials.outlined(own, Color.BLACK, 0.05)
	assert_same(out, own, "the same material comes back")
	var rim: ShaderMaterial = own.next_pass
	assert_eq(rim.get_shader_parameter("colour"), Color.BLACK)
	assert_almost_eq(rim.get_shader_parameter("width"), 0.05, 0.0001)
