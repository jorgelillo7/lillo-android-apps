## What a fight shows when something happens: each element's attack, numbers, flashes and shakes.
class_name LillomonEffects
extends RefCounted

## element -> the colours its particles go through.
const COLOURS := {
	"fuego": [Color("fff2a0"), Color("ffb030"), Color("e2553a"), Color(0.6, 0.1, 0.1, 0.0)],
	"agua": [Color("ffffff"), Color("9fd8ff"), Color("3f8fd8"), Color(0.2, 0.4, 0.8, 0.0)],
	"planta": [Color("d8f08a"), Color("7ed05a"), Color("3f8f4a"), Color(0.2, 0.4, 0.2, 0.0)],
	"viento": [Color("ffffff"), Color("d8f0f8"), Color("9fd0e0"), Color(0.8, 0.9, 1.0, 0.0)],
	"neutral": [Color("ffffff"), Color("ffe9b0"), Color("d8a060"), Color(0.8, 0.6, 0.3, 0.0)],
	"roca": [Color("e8e0d0"), Color("b8a890"), Color("807058"), Color(0.4, 0.35, 0.3, 0.0)],
	"rayo": [Color("ffffff"), Color("fff080"), Color("f0b020"), Color(1.0, 0.8, 0.2, 0.0)],
	"metal": [Color("ffffff"), Color("c8d0e0"), Color("7f8ca3"), Color(0.4, 0.45, 0.55, 0.0)],
	"tierra": [Color("c8a070"), Color("8f6a48"), Color("5f4530"), Color(0.3, 0.2, 0.1, 0.0)],
	"luz": [Color("ffffff"), Color("fff8c0"), Color("f0d060"), Color(1.0, 0.9, 0.5, 0.0)],
	"oscuridad": [Color("c0a8f0"), Color("7a60b8"), Color("3a2a60"), Color(0.2, 0.1, 0.3, 0.0)],
}


static func _ramp(element: String) -> Gradient:
	var gradient := Gradient.new()
	var colours: Array = COLOURS[element]
	gradient.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	gradient.colors = PackedColorArray(colours)
	return gradient


static func _particles(element: String, amount: int, life: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.amount = amount
	p.lifetime = life
	p.color_ramp = _ramp(element)
	p.scale_amount_min = 6.0
	p.scale_amount_max = 14.0
	p.local_coords = false
	p.z_index = 5
	return p


## How long an attack takes to reach its target, and how long its mark stays there.
const FLIGHT := 0.42
const MARK := 0.3
## How much larger than drawn an attack shows, so it stands up to the creatures.
const SIZE := 1.9


## One element's attack, drawn by hand as it flies from `from` to `to` and lands: `t` runs 0 to 1
## over the flight and `hit` 0 to 1 over the mark it leaves.
class Strike extends Node2D:
	var element := "neutral"
	var from := Vector2.ZERO
	var to := Vector2.ZERO
	var t := 0.0: set = _set_t
	var hit := 0.0: set = _set_hit
	## How far under its target's middle the ground lies, in its own measures.
	var feet := 86.0
	## The height no arc rises above, in the canvas's measures; none by default.
	var ceiling := -INF
	var _seed := 0

	## Sets where it flies from and to, in the screen's measures; `pixel` is how many of them one
	## pixel of the canvas it is drawn on covers.
	func aim(start: Vector2, end: Vector2, pixel := 1.0) -> void:
		scale = Vector2.ONE * LillomonEffects.SIZE / pixel
		from = start / LillomonEffects.SIZE
		to = end / LillomonEffects.SIZE

	func _set_t(value: float) -> void:
		t = value
		queue_redraw()

	func _set_hit(value: float) -> void:
		hit = value
		queue_redraw()

	func _shade(i: int) -> Color:
		return LillomonEffects.COLOURS[element][i]

	## A point `at` (0 to 1) of the way, lifted `arc` pixels at the middle, or as many as the
	## ceiling leaves.
	func _along(at: float, arc := 0.0) -> Vector2:
		var lift := clampf((from.y + to.y) / 2.0 - ceiling, 0.0, arc)
		return from.lerp(to, at) + Vector2(0, -lift * sin(at * PI))

	func _blob(at: Vector2, radius: float, outer: Color, inner: Color) -> void:
		draw_circle(at, radius + 4.0, LillomonPalette.INK)
		draw_circle(at, radius, outer)
		draw_circle(at + Vector2(-radius, -radius) * 0.2, radius * 0.55, inner)

	func _shard(at: Vector2, size: float, turn: float, colour: Color, points := 4, inner := 0.4) -> void:
		var shape := PackedVector2Array()
		for i in points * 2:
			var reach := size if i % 2 == 0 else size * inner
			shape.append(at + Vector2.from_angle(turn + i * PI / points) * reach)
		var edge := PackedVector2Array()
		for corner in shape:
			edge.append(at + (corner - at) * 1.25)
		draw_colored_polygon(edge, Color(LillomonPalette.INK, colour.a))
		draw_colored_polygon(shape, colour)

	func _bolt(a: Vector2, b: Vector2, salt: int) -> void:
		var points := PackedVector2Array([a])
		var side := (b - a).orthogonal().normalized()
		var steps := 7
		for i in range(1, steps):
			var wobble := (float(hash([_seed, salt, i]) % 100) / 50.0 - 1.0) * 34.0
			points.append(a.lerp(b, float(i) / steps) + side * wobble)
		points.append(b)
		draw_polyline(points, LillomonPalette.INK, 18.0)
		draw_polyline(points, _shade(2), 12.0)
		draw_polyline(points, _shade(0), 5.0)

	func _ring(at: Vector2, radius: float, colour: Color, width: float) -> void:
		draw_arc(at, radius, 0.0, TAU, 28, LillomonPalette.INK, width + 6.0)
		draw_arc(at, radius, 0.0, TAU, 28, colour, width)

	func _draw() -> void:
		var flying := hit <= 0.0
		var fade := 1.0 - hit
		match element:
			"rayo":
				if flying:
					var sky := Vector2(to.x + (from.x - to.x) * 0.25, to.y - 520.0)
					var reach := sky.lerp(to, minf(1.0, t * 2.2))
					_bolt(sky, reach, int(t * 9.0))
					if t > 0.45:
						_bolt(from, to, 50 + int(t * 9.0))
				else:
					for i in 6:
						var ray := Vector2.from_angle(i * TAU / 6.0 + 0.4)
						draw_line(to + ray * 30.0 * hit, to + ray * (60.0 + 90.0 * hit), Color(_shade(1), fade), 9.0)
			"fuego":
				if flying:
					for i in 6:
						var back := maxf(0.0, t - i * 0.05)
						draw_circle(_along(back, 60.0), 26.0 - i * 3.5, Color(_shade(2 if i > 2 else 1), 0.9 - i * 0.12))
					_blob(_along(t, 60.0), 30.0, _shade(1), _shade(0))
				else:
					for i in 7:
						var lick := to + Vector2((i - 3) * 22.0, 40.0 - (90.0 + (i % 3) * 30.0) * hit)
						draw_circle(lick, 20.0 * fade + 4.0, Color(_shade(1 if i % 2 == 0 else 2), fade))
			"agua":
				if flying:
					for i in 14:
						var at := t - i * 0.035
						if at > 0.0:
							var drop := _along(at, 110.0)
							draw_circle(drop, 17.0 - i * 0.7, LillomonPalette.INK)
							draw_circle(drop, 13.0 - i * 0.7, _shade(2 if i % 3 else 1))
					draw_circle(_along(t, 110.0) + Vector2(-4, -4), 6.0, _shade(0))
				else:
					for i in 8:
						var out := Vector2.from_angle(PI + i * PI / 7.0) * (40.0 + 110.0 * hit)
						draw_circle(to + out + Vector2(0, 160.0 * hit * hit), 12.0 * fade + 3.0, Color(_shade(1), fade))
			"planta":
				if flying:
					for i in 5:
						var at := clampf(t * 1.25 - i * 0.06, 0.0, 1.0)
						var leaf := _along(at, 40.0 + i * 26.0) + Vector2(0, (i - 2) * 10.0)
						_shard(leaf, 26.0, t * 14.0 + i, _shade(1 if i % 2 == 0 else 2), 2, 0.38)
				else:
					for i in 5:
						var out := Vector2.from_angle(-PI / 2.0 + (i - 2) * 0.6) * (30.0 + 100.0 * hit)
						_shard(to + out, 22.0 * fade + 4.0, hit * 6.0 + i, Color(_shade(1), fade), 2, 0.38)
			"viento":
				if flying:
					for i in 3:
						var at := clampf(t * 1.2 - i * 0.12, 0.0, 1.0)
						var centre := _along(at) + Vector2(0, (i - 1) * 56.0)
						var facing := (to - from).angle()
						draw_arc(centre, 54.0, facing - 1.1, facing + 1.1, 12, LillomonPalette.INK, 16.0)
						draw_arc(centre, 54.0, facing - 1.1, facing + 1.1, 12, _shade(0), 9.0)
						draw_line(centre - (to - from).normalized() * 70.0, centre - (to - from).normalized() * 150.0, Color(_shade(2), 0.7), 6.0)
				else:
					for i in 3:
						draw_arc(to, 50.0 + i * 34.0 + 60.0 * hit, hit * 5.0 + i * 2.0, hit * 5.0 + i * 2.0 + 2.2, 12, Color(_shade(0), fade), 8.0)
			"roca":
				if flying:
					for i in 3:
						var at := clampf(t * 1.15 - i * 0.07, 0.0, 1.0)
						_shard(_along(at, minf(190.0 + i * 30.0, minf(from.y, to.y) - 40.0)) + Vector2((i - 1) * 30.0, 0), 28.0 - i * 4.0, t * 7.0 + i * 2.0, _shade(1 if i != 1 else 2), 3, 0.78)
				else:
					for i in 6:
						var out := Vector2((i - 2.5) * 34.0 * (0.4 + hit), 50.0 - 70.0 * sin(hit * PI))
						_shard(to + out, 13.0 * fade + 3.0, i + hit * 4.0, Color(_shade(2), fade), 3, 0.78)
			"metal":
				if flying:
					_shard(_along(t, 30.0), 40.0, t * 22.0, _shade(1), 4, 0.36)
					draw_circle(_along(t, 30.0), 8.0, _shade(0))
				else:
					for turn: float in [0.7, -0.7]:
						var slash := Vector2.from_angle(turn) * (40.0 + 110.0 * minf(1.0, hit * 2.0))
						draw_line(to - slash, to + slash, Color(LillomonPalette.INK, fade), 20.0)
						draw_line(to - slash, to + slash, Color(_shade(0), fade), 10.0)
			"tierra":
				var ground := feet
				if flying:
					for i in 7:
						var at := float(i) / 6.0
						if at <= t:
							var rise := 46.0 * sin(clampf((t - at) * 4.0, 0.0, 1.0) * PI)
							var mound := from.lerp(to, at) + Vector2(0, ground)
							draw_colored_polygon(PackedVector2Array([mound + Vector2(-34, 0), mound + Vector2(0, -rise - 8.0), mound + Vector2(34, 0)]), LillomonPalette.INK)
							draw_colored_polygon(PackedVector2Array([mound + Vector2(-26, 0), mound + Vector2(0, -rise), mound + Vector2(26, 0)]), _shade(1 if i % 2 else 0))
				else:
					var up := 220.0 * sin(minf(1.0, hit * 1.4) * PI * 0.5)
					var base := to + Vector2(0, ground)
					draw_colored_polygon(PackedVector2Array([base + Vector2(-70, 0), base + Vector2(-22, -up), base + Vector2(22, -up * 0.85), base + Vector2(70, 0)]), Color(LillomonPalette.INK, fade))
					draw_colored_polygon(PackedVector2Array([base + Vector2(-60, 0), base + Vector2(-18, -up + 8.0), base + Vector2(18, -up * 0.85 + 8.0), base + Vector2(60, 0)]), Color(_shade(1), fade))
			"luz":
				if flying:
					var reach := from.lerp(to, minf(1.0, t * 1.8))
					var width := 46.0 * sin(t * PI) + 8.0
					draw_line(from, reach, Color(_shade(2), 0.8), width + 14.0)
					draw_line(from, reach, _shade(1), width)
					draw_line(from, reach, _shade(0), width * 0.4)
					_shard(reach, 34.0, t * 5.0, _shade(0), 4, 0.3)
				else:
					for i in 5:
						var out := Vector2.from_angle(i * TAU / 5.0 + hit) * (50.0 + 80.0 * hit)
						_shard(to + out, 20.0 * fade + 3.0, hit * 3.0, Color(_shade(0), fade), 4, 0.3)
			"oscuridad":
				if flying:
					var orb := _along(t, 20.0) + Vector2(0, sin(t * 16.0) * 14.0)
					_ring(orb, 44.0 + sin(t * 20.0) * 6.0, Color(_shade(1), 0.8), 6.0)
					_blob(orb, 30.0, _shade(2), _shade(1))
					for i in 3:
						draw_circle(_along(maxf(0.0, t - 0.07 * (i + 1)), 20.0), 16.0 - i * 4.0, Color(_shade(2), 0.5))
				else:
					_ring(to, 150.0 * fade + 10.0, Color(_shade(1), fade), 12.0 * fade + 2.0)
					draw_circle(to, 46.0 * fade, Color(_shade(2), fade))
			_:
				if flying:
					var head := _along(t)
					var way := (to - from).normalized()
					for i in 3:
						var lane := way.orthogonal() * (i - 1) * 34.0
						draw_line(head + lane - way * 120.0, head + lane, Color(_shade(0), 0.85), 10.0 - absi(i - 1) * 3.0)
				else:
					_shard(to, 36.0 + 30.0 * hit, 0.3, Color(_shade(0), fade), 6, 0.45)
					_shard(to, 20.0 + 18.0 * hit, 0.3, Color(_shade(1), fade), 6, 0.45)


## How long a signature's wave takes to cross the fight.
const SWEEP := 0.7


## A signature technique's wave: the fight goes dark and three bands of the element's colours
## cross the whole of it, with streaks ahead of them. `t` runs 0 to 1 over the crossing.
class Sweep extends Node2D:
	var element := "neutral"
	var area := Vector2.ZERO
	var rightward := true
	## The front picture of the creature whose signature it is, shown inside the wave as it passes.
	var portrait: Texture2D
	var t := 0.0: set = _set_t
	var _seed := 0

	func _set_t(value: float) -> void:
		t = value
		queue_redraw()

	func _draw() -> void:
		var shades: Array = LillomonEffects.COLOURS[element]
		var swell := sin(PI * t)
		draw_rect(Rect2(Vector2.ZERO, area), Color((shades[2] as Color).darkened(0.7), 0.6 * swell))
		var lean := area.y * 0.45
		var reach := area.x + lean
		var bands := [[0.0, 0.46, shades[2]], [0.1, 0.26, shades[1]], [0.17, 0.1, shades[0]]]
		for band: Array in bands:
			var front := -lean + (reach + area.x * 0.6) * t - area.x * float(band[0])
			var back := front - area.x * float(band[1])
			var corners := PackedVector2Array([Vector2(back + lean, 0), Vector2(front + lean, 0), Vector2(front, area.y), Vector2(back, area.y)])
			if not rightward:
				for i in corners.size():
					corners[i].x = area.x - corners[i].x
			draw_colored_polygon(corners, Color(band[2] as Color, 0.85 * minf(1.0, swell * 1.6)))
		if portrait != null:
			var tall := portrait.get_height() * maxf(1.0, floorf(minf(area.y, area.x) * 0.8 / portrait.get_height()))
			var wide := tall * portrait.get_width() / portrait.get_height()
			# It rides the middle of the widest band, where that band crosses half the height.
			var middle := -lean / 2.0 + (reach + area.x * 0.6) * t - area.x * 0.23
			if not rightward:
				middle = area.x - middle
			# Front pictures look left: the player's own is turned to look where its wave goes.
			var across := -wide if rightward else wide
			var shown := Color(1, 1, 1, minf(1.0, swell * 2.0))
			# A negative width turns the picture where it stands: the corner is the left one either way.
			var corner := Vector2(middle - wide / 2.0, (area.y - tall) / 2.0)
			draw_texture_rect(portrait, Rect2(corner + Vector2(3, 3), Vector2(across, tall)), false, Color(LillomonPalette.INK, 0.5 * shown.a))
			draw_texture_rect(portrait, Rect2(corner, Vector2(across, tall)), false, shown)
		var rng := RandomNumberGenerator.new()
		rng.seed = _seed
		for i in 18:
			var y := rng.randf() * area.y
			var long := area.x * rng.randf_range(0.08, 0.22)
			var head := -long + (area.x + long * 2.0) * fposmod(t * rng.randf_range(1.3, 2.2) + rng.randf(), 1.0)
			if not rightward:
				head = area.x - head - long
			draw_rect(Rect2(head, y, long, maxf(1.0, area.y * 0.008)), Color(shades[0] as Color, 0.9 * swell))
		if t > 0.8:
			draw_rect(Rect2(Vector2.ZERO, area), Color(1, 1, 1, (t - 0.8) * 3.0))


## A signature's wave of `element` over the whole of `parent`, set at its start and not yet
## moving; it crosses from the left when `rightward`, carrying `portrait` when one is given.
static func sweeping(parent: Control, element: String, rightward: bool, portrait: Texture2D = null) -> Sweep:
	var onto := _onto(parent)
	var wave := Sweep.new()
	wave.name = "Sweep"
	wave.element = element if COLOURS.has(element) else "neutral"
	wave.area = parent.size / float(onto[1])
	wave.rightward = rightward
	wave.portrait = portrait
	wave.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	wave.z_index = 4
	wave._seed = randi()
	onto[0].add_child(wave)
	return wave


## Plays a signature's wave across `parent` and returns once it has crossed.
static func sweep(parent: Control, element: String, rightward: bool, portrait: Texture2D = null) -> void:
	var wave := sweeping(parent, element, rightward, portrait)
	var crossing := wave.create_tween()
	crossing.tween_property(wave, "t", 1.0, SWEEP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await crossing.finished
	wave.queue_free()
	flash(parent, COLOURS[wave.element][0], 0.5)


## A white wash over `parent` that fades: lightning and light.
static func flash(parent: Control, colour: Color, strength := 0.55) -> void:
	var wash := ColorRect.new()
	wash.color = Color(colour, strength)
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wash.z_index = 4
	parent.add_child(wash)
	var tween := wash.create_tween()
	tween.tween_property(wash, "color:a", 0.0, 0.22)
	tween.tween_callback(wash.queue_free)


## Lays a canvas of big square pixels over `parent`, `pixel` of the screen's measures each, for
## attacks and bursts to be drawn on: they come out in the creatures' own grain.
static func canvas(parent: Control, pixel: int) -> void:
	var holder := SubViewportContainer.new()
	holder.stretch = true
	holder.stretch_shrink = pixel
	holder.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.z_index = 5
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var view := SubViewport.new()
	view.transparent_bg = true
	view.disable_3d = true
	holder.add_child(view)
	parent.add_child(holder)
	parent.set_meta("canvas", view)
	parent.set_meta("pixel", float(pixel))


## Where effects over `parent` are drawn and how large its pixels are: [node, pixel].
static func _onto(parent: Control) -> Array:
	if parent.has_meta("canvas") and is_instance_valid(parent.get_meta("canvas")):
		return [parent.get_meta("canvas"), float(parent.get_meta("pixel"))]
	return [parent, 1.0]


## The attack of `element` set between `from` and `to` (positions inside `parent`), not yet moving.
## `feet` is how far under the target's middle its feet stand; `ceiling` the height in `parent` its
## arc stays under.
static func strike(parent: Control, element: String, from: Vector2, to: Vector2, feet := 160.0, ceiling := -INF) -> Strike:
	var onto := _onto(parent)
	var made := Strike.new()
	made.element = element if COLOURS.has(element) else "neutral"
	made.aim(from, to, onto[1])
	made.feet = feet / SIZE
	made.ceiling = ceiling / SIZE
	made.z_index = 5
	made._seed = randi()
	onto[0].add_child(made)
	return made


## The attack of `element` flying from `from` to `to` (positions inside `parent`) in its own shape,
## then landing there with its sound and a burst. Returns once it lands.
static func attack(parent: Control, element: String, from: Vector2, to: Vector2, feet := 160.0, ceiling := -INF) -> void:
	var flying := strike(parent, element, from, to, feet, ceiling)
	var flight := flying.create_tween()
	flight.tween_property(flying, "t", 1.0, FLIGHT).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await flight.finished
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	LillomonSound.play("impact_" + flying.element)
	if flying.element in ["rayo", "luz"]:
		flash(parent, COLOURS[flying.element][0])
	var mark := flying.create_tween()
	mark.tween_property(flying, "hit", 1.0, MARK)
	mark.tween_callback(flying.queue_free)
	burst(parent, flying.element, to, 30)


## Small arrows that rise from `at` (a figure raised, health or breath back) or sink (lowered,
## taken away), in `colour`.
static func arrows(parent: Control, at: Vector2, up: bool, colour: Color) -> void:
	for i in 5:
		var arrow := LillomonWidgets.arrow(up, colour, 34.0)
		arrow.z_index = 6
		arrow.position = at + Vector2((i - 2) * 38.0 - 17.0, 40.0 if up else -110.0)
		arrow.modulate.a = 0.0
		parent.add_child(arrow)
		var tween := arrow.create_tween()
		tween.tween_interval(i * 0.05)
		tween.tween_property(arrow, "modulate:a", 1.0, 0.08)
		tween.parallel().tween_property(arrow, "position:y", arrow.position.y + (-130.0 if up else 130.0), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(arrow, "modulate:a", 0.0, 0.15)
		tween.tween_callback(arrow.queue_free)


## A burst of `element` at `at`.
static func burst(parent: Control, element: String, at: Vector2, amount := 46) -> void:
	var onto := _onto(parent)
	var pixel: float = onto[1]
	var p := _particles(element, amount, 0.6)
	p.position = at / pixel
	p.scale = Vector2.ONE / pixel
	p.one_shot = true
	p.explosiveness = 0.9
	p.spread = 180.0
	p.initial_velocity_min = 160.0
	p.initial_velocity_max = 420.0
	p.gravity = Vector2(0, 500)
	p.damping_min = 100.0
	p.damping_max = 300.0
	match element:
		"fuego":
			p.direction = Vector2.UP
			p.spread = 50.0
			p.gravity = Vector2(0, -500)
		"agua":
			p.direction = Vector2.UP
			p.spread = 70.0
			p.gravity = Vector2(0, 1300)
		"planta":
			p.angular_velocity_min = -400.0
			p.angular_velocity_max = 400.0
		"viento":
			p.gravity = Vector2.ZERO
			p.initial_velocity_max = 600.0
	p.local_coords = true
	onto[0].add_child(p)
	p.emitting = true
	parent.get_tree().create_timer(1.2).timeout.connect(p.queue_free)


## A number rising from `at` and fading. `edge` above 0 is a hit that read as strong: the number is
## larger and an arrow points up beside it; below 0, weak: smaller, the arrow down. Two arrows at 2.
static func number(parent: Control, at: Vector2, words: String, colour: Color, edge := 0) -> void:
	var label := LillomonWidgets.text(words, 54 + 14 * signi(edge), colour, true)
	label.add_theme_constant_override("outline_size", 12)
	label.add_theme_color_override("font_outline_color", LillomonPalette.INK)
	label.position = at
	label.z_index = 6
	parent.add_child(label)
	if edge != 0:
		var side := 34.0 if edge > 0 else 26.0
		for i in absi(edge):
			var mark := LillomonWidgets.arrow(edge > 0, LillomonPalette.HP if edge > 0 else LillomonPalette.HP_LOW, side)
			mark.position = Vector2((-side + 6.0) * (i + 1) - 12.0, (label.get_minimum_size().y - side) / 2.0)
			label.add_child(mark)
	var tween := parent.create_tween()
	tween.tween_property(label, "position", at + Vector2(0, -90), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.7).set_delay(0.3)
	tween.tween_callback(label.queue_free)


## Blinks `node` like something that has just been hit.
static func blink(node: CanvasItem, times := 3) -> void:
	var tween := node.create_tween()
	for i in times:
		tween.tween_property(node, "modulate:a", 0.15, 0.05)
		tween.tween_property(node, "modulate:a", 1.0, 0.05)


## Shakes `node` round where it is, `strength` pixels.
static func shake(node: Control, strength := 14.0) -> void:
	var home := node.position
	var tween := node.create_tween()
	for i in 6:
		tween.tween_property(node, "position", home + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength, 0.035)
	tween.tween_property(node, "position", home, 0.035)


## A shader that washes a sprite white by `flash` (0 to 1), a creature that has just been hit, and
## makes its bright parts breathe by `glow`: a legendary's gold, embers or stars.
const FLASH := "shader_type canvas_item;\nuniform float flash = 0.0;\nuniform float glow = 0.0;\nvoid fragment() {\n\tfloat bright = max(COLOR.r, max(COLOR.g, COLOR.b));\n\tCOLOR.rgb += COLOR.rgb * glow * (0.5 + 0.5 * sin(TIME * 2.4)) * smoothstep(0.5, 0.85, bright);\n\tCOLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);\n}\n"
static var _flash_shader: Shader


## Gives `sprite` the white wash, off until `hit_flash` plays it.
static func flashing(sprite: CanvasItem) -> void:
	if _flash_shader == null:
		_flash_shader = Shader.new()
		_flash_shader.code = FLASH
	var material := ShaderMaterial.new()
	material.shader = _flash_shader
	sprite.material = material


## Makes the bright parts of `sprite` breathe by `amount`; 0 stops it.
static func glowing(sprite: CanvasItem, amount: float) -> void:
	if sprite.material is ShaderMaterial:
		sprite.material.set_shader_parameter("glow", amount)


## What drifts off a legendary: `colours` it starts in, how many, how long each lasts, where it
## heads, how fast and what pulls it.
const AURAS := {
	"travesierpe": {"colours": [Color(1.0, 0.98, 0.86), Color(1.0, 0.8, 0.17)], "amount": 9, "life": 0.45, "towards": Vector2.UP, "spread": 180.0, "speed": [50.0, 130.0], "pull": Vector2.ZERO},
	"mayriton": {"colours": [Color(1.0, 0.55, 0.12), Color(1.0, 0.86, 0.4), Color(0.6, 0.86, 1.0)], "amount": 12, "life": 1.3, "towards": Vector2.UP, "spread": 35.0, "speed": [25.0, 60.0], "pull": Vector2(0, -24)},
	"cantanoche": {"colours": [Color(1.0, 1.0, 1.0), Color(0.72, 0.84, 1.0)], "amount": 10, "life": 2.0, "towards": Vector2.DOWN, "spread": 50.0, "speed": [6.0, 20.0], "pull": Vector2(0, 26)},
}
const AURA := "Aura"


## Takes away what drifted off whoever `sprite` showed and, for a legendary, sets its own drifting
## off a picture `side` wide, in specks `speck` wide.
static func aura(sprite: Control, species: String, side: float, speck: float) -> void:
	var old := sprite.get_node_or_null(AURA)
	if old != null:
		sprite.remove_child(old)
		old.queue_free()
	if not AURAS.has(species):
		return
	var how: Dictionary = AURAS[species]
	var specks := CPUParticles2D.new()
	specks.name = AURA
	specks.amount = how.amount
	specks.lifetime = how.life
	specks.preprocess = how.life
	specks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	specks.emission_rect_extents = Vector2(side * 0.32, side * 0.3)
	specks.position = Vector2(side * 0.5, side * 0.52)
	specks.direction = how.towards
	specks.spread = how.spread
	specks.initial_velocity_min = how.speed[0]
	specks.initial_velocity_max = how.speed[1]
	specks.gravity = how.pull
	specks.scale_amount_min = speck
	specks.scale_amount_max = speck
	var ramp := Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	ramp.offsets = PackedFloat32Array(range(how.colours.size()).map(func(i: int) -> float: return float(i) / how.colours.size()))
	ramp.colors = PackedColorArray(how.colours)
	specks.color_initial_ramp = ramp
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	specks.color_ramp = fade
	specks.use_parent_material = false
	sprite.add_child(specks)


## Washes `sprite` white and lets it fade back.
static func hit_flash(sprite: CanvasItem) -> void:
	if not sprite.material is ShaderMaterial:
		return
	sprite.material.set_shader_parameter("flash", 1.0)
	var tween := sprite.create_tween()
	tween.tween_interval(0.06)
	tween.tween_method(func(by: float) -> void: sprite.material.set_shader_parameter("flash", by), 1.0, 0.0, 0.18)


## A four-pointed spark `side` wide, in `colour` over ink: the mark of a hit that reacts.
static func spark_mark(side: float, colour: Color) -> Control:
	var box := Control.new()
	box.custom_minimum_size = Vector2(side, side)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for layer in [[LillomonPalette.INK, 1.0], [colour, 0.72]]:
		var shape := Polygon2D.new()
		var points := PackedVector2Array()
		for i in 8:
			var reach: float = side / 2.0 * float(layer[1]) * (1.0 if i % 2 == 0 else 0.38)
			points.append(Vector2(side / 2.0, side / 2.0) + Vector2.UP.rotated(i * PI / 4.0) * reach)
		shape.polygon = points
		shape.color = layer[0]
		box.add_child(shape)
	return box
