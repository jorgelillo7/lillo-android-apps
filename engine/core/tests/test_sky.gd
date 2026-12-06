extends GutTest
## LilloSky: the painted sky, ambient light and fog a 3D game's world sits in.


func _environment() -> Environment:
	return LilloSky.environment(Color.BLUE, Color.WHITE, Color.GRAY, Color.RED, 0.5, Color.GREEN)


func test_the_sky_runs_from_the_top_colour_to_the_horizon_and_below() -> void:
	var env := _environment()
	assert_eq(env.background_mode, Environment.BG_SKY)
	var material := env.sky.sky_material as ProceduralSkyMaterial
	assert_eq(material.sky_top_color, Color.BLUE)
	assert_eq(material.sky_horizon_color, Color.WHITE)
	assert_eq(material.ground_horizon_color, Color.WHITE, "no seam at the horizon")
	assert_eq(material.ground_bottom_color, Color.GRAY)


func test_the_sun_disc_and_ground_curve_default_to_godots_and_can_be_changed() -> void:
	var material := _environment().sky.sky_material as ProceduralSkyMaterial
	var godots := ProceduralSkyMaterial.new()
	assert_eq(material.sun_angle_max, godots.sun_angle_max)
	assert_eq(material.ground_curve, godots.ground_curve)
	var custom := LilloSky.environment(Color.BLUE, Color.WHITE, Color.GRAY, Color.RED, 0.5, Color.GREEN, 0.0, 0.06)
	material = custom.sky.sky_material as ProceduralSkyMaterial
	assert_eq(material.sun_angle_max, 0.0)
	assert_almost_eq(material.ground_curve, 0.06, 0.0001)


func test_ambient_light_and_fog_come_in_the_games_colours_without_veiling_the_sky() -> void:
	var env := _environment()
	assert_eq(env.ambient_light_source, Environment.AMBIENT_SOURCE_COLOR)
	assert_eq(env.ambient_light_color, Color.RED)
	assert_eq(env.ambient_light_energy, 0.5)
	assert_true(env.fog_enabled)
	assert_eq(env.fog_light_color, Color.GREEN)
	assert_eq(env.fog_sky_affect, 0.0, "the painted sky stays clear behind the fog")
