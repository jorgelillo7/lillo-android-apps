## A creature that is not on the fight's ground grows into its next form: the screen dims, its shape
## turns white, wavers between the old one and the new, and the new one comes out of it.
class_name LillomonGrowing
extends ColorRect

const SIDE := 320.0
const DIM := 0.62
## Seconds the shape takes to turn white and to come back, the first of its wavers, what each next
## one keeps of the one before, and how many there are.
const BLEACH := 0.2
const FIRST := 0.2
const SHORTER := 0.8
const WAVERS := 8
## The least of it that a press cannot cut short, in seconds.
const LEAST := 0.4
const BESIDE := 20.0

var picture: TextureRect
## The part of the screen left to the scene, over the words.
var room := Rect2()
var _pressed := false


## The scene over `parent`, with `old` in the middle of `free`. It is added as the last child.
static func over(parent: Control, old: Texture2D, free: Rect2) -> LillomonGrowing:
	var scene := LillomonGrowing.new()
	scene.name = "Growing"
	scene.color = Color(0, 0, 0, DIM)
	scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene.room = free
	parent.add_child(scene)
	scene.size = parent.get_viewport().get_visible_rect().size
	scene.picture = TextureRect.new()
	scene.picture.texture = old
	scene.picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scene.picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scene.picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	scene.picture.size = Vector2(SIDE, SIDE)
	scene.picture.pivot_offset = scene.picture.size / 2.0
	scene.picture.position = (free.get_center() - scene.picture.size / 2.0).round()
	LillomonEffects.flashing(scene.picture)
	scene.add_child(scene.picture)
	return scene


func _input(event: InputEvent) -> void:
	if ((event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed) or event.is_action_pressed("ui_accept"):
		_pressed = true


## Turns the picture into `new`; `pace` as in `waver`.
func grow(new: Texture2D, pace: float) -> void:
	_pressed = false
	if pace > 0.0:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.15 * pace)
	await waver(picture, new, pace, func() -> bool: return _pressed)
	LillomonEffects.burst(self, "viento", picture.get_rect().get_center(), 40)
	if pace > 0.0:
		picture.scale = Vector2.ONE * 0.8
		create_tween().tween_property(picture, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Shows `card` beside the picture, or under it on a screen taller than wide; the picture makes room for it.
func tell(card: LillomonRiseCard, pace: float) -> void:
	add_child(card)
	var large := card.get_combined_minimum_size()
	var upright := size.y > size.x
	var whole := Vector2(maxf(SIDE, large.x), SIDE + BESIDE + large.y) if upright else Vector2(SIDE + BESIDE + large.x, SIDE)
	var from := room.get_center() - whole / 2.0
	var to := Vector2(room.get_center().x - SIDE / 2.0, from.y) if upright else from
	card.enter((Vector2(room.get_center().x - large.x / 2.0, from.y + SIDE + BESIDE) if upright else Vector2(from.x + SIDE + BESIDE, room.get_center().y - large.y / 2.0)).round(), pace)
	if pace > 0.0:
		create_tween().tween_property(picture, "position", to.round(), 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		picture.position = to.round()


## Clears the scene. Nothing waits for it.
func leave() -> void:
	name = "Leaving"
	var go := create_tween()
	go.tween_property(self, "modulate:a", 0.0, 0.12)
	go.tween_callback(queue_free)


## `sprite`, which carries LillomonEffects.flashing, turns white, wavers between its shape and
## `new`'s and stays `new`. `pace` stretches it, 0 for at once; once `cut` says true, past LEAST, it ends.
static func waver(sprite: TextureRect, new: Texture2D, pace: float, cut: Callable) -> void:
	var old := sprite.texture
	if pace > 0.0:
		var began := Time.get_ticks_msec()
		var paint := func(by: float) -> void: (sprite.material as ShaderMaterial).set_shader_parameter("flash", by)
		var whiten := sprite.create_tween()
		whiten.tween_method(paint, 0.0, 1.0, BLEACH * pace)
		await whiten.finished
		var wait := FIRST * pace
		for i in WAVERS:
			if cut.call() and Time.get_ticks_msec() - began >= LEAST * 1000.0:
				break
			sprite.texture = new if i % 2 == 0 else old
			await sprite.get_tree().create_timer(wait).timeout
			wait *= SHORTER
		sprite.create_tween().tween_method(paint, 1.0, 0.0, BLEACH)
	sprite.texture = new
