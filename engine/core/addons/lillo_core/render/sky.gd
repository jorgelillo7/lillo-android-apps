## The sky, ambient light and fog a 3D game's world sits in. The game sets how the fog thins out
## (`fog_mode`, `fog_density` or `fog_depth_begin` and `fog_depth_end`) and adds its own sun.
class_name LilloSky
extends RefCounted


## An Environment with a painted sky from `top` down to `horizon` (and `ground_bottom` below it),
## flat ambient light, and fog in `fog_colour` that leaves the sky itself clear. `sun_angle_max`
## and `ground_curve` default to Godot's own.
static func environment(top: Color, horizon: Color, ground_bottom: Color, ambient: Color, ambient_energy: float,
		fog_colour: Color, sun_angle_max := 30.0, ground_curve := 0.02) -> Environment:
	var material := ProceduralSkyMaterial.new()
	material.sky_top_color = top
	material.sky_horizon_color = horizon
	material.ground_horizon_color = horizon
	material.ground_bottom_color = ground_bottom
	material.sun_angle_max = sun_angle_max
	material.ground_curve = ground_curve
	var sky := Sky.new()
	sky.sky_material = material
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = ambient
	env.ambient_light_energy = ambient_energy
	env.fog_enabled = true
	env.fog_light_color = fog_colour
	env.fog_sky_affect = 0.0
	return env
