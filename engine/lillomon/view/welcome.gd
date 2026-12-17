## Aunt Tere's introduction: her over the farm's fields and the mascot hopping beside her, behind
## the dialogue box that carries her words.
class_name LillomonWelcome
extends Control

const MASCOT := "parlotin"
const HOP := 26.0
const HOP_SECONDS := 0.22
## How much of the room over the box, and of the screen's width, she takes at most.
const TALL := 0.72
const WIDE := 0.62

var _backdrop := LillomonBackdrop.new("campo", LillomonBattleView.PIXEL)
var _tere := TextureRect.new()
var _friend: TextureRect
var _shadow := TextureRect.new()
var _friend_at := Vector2.ZERO
## Where the dialogue box starts, from the top: she stands on its edge.
var box_top := 0.0:
	set(value):
		box_top = value
		_place()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_backdrop)
	_shadow.texture = preload("res://assets/battle/stand.png")
	_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(_shadow)
	_friend = LillomonWidgets.creature(MASCOT, 0.0)
	add_child(_friend)
	_tere.texture = load("res://assets/portraits/fine/tere.png")
	_tere.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_tere.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tere.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tere)
	resized.connect(_place)
	_place()
	_hop()


func _place() -> void:
	if _friend == null or box_top <= 0.0:
		return
	var side := minf(box_top * TALL, size.x * WIDE)
	var grain := float(LillomonBattleView.PIXEL if size.x - side > 260.0 else LillomonBattleView.PIXEL - 1)
	var friend := LillomonBattleView.SPRITE * grain
	var left := (size.x - side - friend) / 2.0
	_tere.size = Vector2(side, side)
	_tere.position = Vector2(left, box_top - side)
	_friend_at = Vector2(left + side, box_top - friend - 10.0 * grain)
	_backdrop.feet = _friend_at.y + friend
	_friend.size = Vector2(friend, friend)
	_friend.position = _friend_at
	_shadow.size = Vector2(friend, 20.0 * grain)
	_shadow.position = Vector2(_friend_at.x, _friend_at.y + friend - 11.0 * grain)


func _hop() -> void:
	var tween := create_tween().set_loops()
	for i in 2:
		tween.tween_method(_lift, 0.0, HOP, HOP_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_method(_lift, HOP, 0.0, HOP_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(1.1)


func _lift(up: float) -> void:
	_friend.position.y = _friend_at.y - up
