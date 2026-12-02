## The automatic camera: frames the whole hole from behind the tee, the hole's length up the
## screen when upright and across it when sideways, and drifts a little towards the ball. It never
## turns during a drag. With `calm` it holds still.
class_name MinigolfCameraRig
extends Camera3D

const PITCH := 52.0
const FOLLOW := 0.25
const MARGIN := 0.86

var hole: MinigolfHole
var calm := false
var _yaw := 0.0
var _centre := Vector3.ZERO
var _distance := 20.0
var _focus := Vector3.ZERO
var _fitted_for := Vector2.ZERO


func _ready() -> void:
	fov = 50.0
	near = 0.3
	far = 300.0


## Aims at `on_hole`: the yaw that puts the cup at the far end, then the distance that fits it.
func frame(on_hole: MinigolfHole) -> void:
	hole = on_hole
	_fitted_for = Vector2.ZERO
	var tee := hole.to_world(hole.tee)
	var cup := hole.to_world(hole.cup)
	var along := Vector2(cup.x - tee.x, cup.z - tee.z)
	var bounds := hole.bounds()
	if along.length() < 0.5:
		along = Vector2(0, -1)
	# Upright the hole runs up the screen; along its longer side when the tee and cup are close.
	if absf(along.x) > absf(along.y) * 1.2 and bounds.size.x > bounds.size.y:
		along = Vector2(signf(along.x), 0)
	elif absf(along.y) >= absf(along.x) or bounds.size.y >= bounds.size.x:
		along = Vector2(0, signf(along.y) if along.y != 0.0 else -1.0)
	_yaw = atan2(-along.x, -along.y)
	var middle := bounds.get_center()
	var height := (hole.lowest_level() + hole.highest_level()) * MinigolfHole.LEVEL / 2.0
	_centre = Vector3(middle.x, height, middle.y)
	_focus = _centre
	_fit()


func _fit() -> void:
	var size := get_viewport().get_visible_rect().size
	_fitted_for = size
	var sideways := size.x > size.y
	var yaw := _yaw + (PI / 2.0 if sideways else 0.0)
	rotation = Vector3(deg_to_rad(-PITCH), yaw, 0)
	var corners := []
	var b := hole.bounds()
	for x in [b.position.x, b.end.x]:
		for z in [b.position.y, b.end.y]:
			for y in [hole.lowest_level() * MinigolfHole.LEVEL, hole.highest_level() * MinigolfHole.LEVEL + 0.4]:
				corners.append(Vector3(x, y, z))
	var low := 4.0
	var high := 120.0
	for i in 18:
		var mid := (low + high) / 2.0
		_place(_centre, mid)
		var inside := true
		for c in corners:
			if is_position_behind(c):
				inside = false
				break
			var p := unproject_position(c)
			var top_room := size.y * 0.13
			if p.x < size.x * (1.0 - MARGIN) / 2.0 or p.x > size.x * (1.0 + MARGIN) / 2.0 or p.y < top_room or p.y > size.y * 0.94:
				inside = false
				break
		if inside:
			high = mid
		else:
			low = mid
	_distance = high
	_place(_focus, _distance)


func _place(target: Vector3, distance: float) -> void:
	position = target + global_basis.z * distance


## Drifts towards `ball` unless calm or a drag is aiming.
func follow(ball: Vector3, delta: float, aiming: bool) -> void:
	if hole == null:
		return
	if get_viewport().get_visible_rect().size != _fitted_for:
		_fit()
	if aiming:
		return
	var goal := _centre if calm else _centre.lerp(Vector3(ball.x, _centre.y, ball.z), FOLLOW)
	_focus = _focus.lerp(goal, clampf(delta * 2.0, 0.0, 1.0))
	_place(_focus, _distance)


## The world angle (degrees, 0 along +x, 90 along +z) a direction on screen points to.
func world_angle(screen_direction: Vector2) -> float:
	var right := global_basis.x
	var forward := -global_basis.z
	right.y = 0.0
	forward.y = 0.0
	var d := right.normalized() * screen_direction.x + forward.normalized() * -screen_direction.y
	return rad_to_deg(atan2(d.z, d.x))
