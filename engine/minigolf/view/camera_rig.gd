## The automatic camera, in two modes. The overview (`frame`) shows the whole hole from behind the
## tee, its length up the screen when upright and across it sideways: the menus, cards and "Calm
## camera" use it. The chase (`chase`) sits close behind and above the ball, looking along the
## track towards the cup: it follows the ball, turns only while the ball rests and never during a
## drag, frames the cup when it can, and pulls out towards the overview while the finger is down.
class_name MinigolfCameraRig
extends Camera3D

const OVERVIEW_PITCH := 52.0
const CHASE_PITCH := 42.0
## Upright the screen is tall, so a lens as wide as the overview's would see sky above and the
## ground under the camera below: the chase narrows the lens and looks down more steeply, so the
## track fills the frame from a thin edge behind the ball to the cup and a sliver of sky.
const CHASE_PITCH_UPRIGHT := 54.0
const CHASE_FOV_UPRIGHT := 44.0
const OVERVIEW_FOV_UPRIGHT := 64.0
const FOV_SIDEWAYS := 50.0
## Chase distance from its look point, metres: closest and farthest.
const CHASE_NEAR := 7.5
const CHASE_FAR := 13.0
const CHASE_NEAR_UPRIGHT := 8.5
## Upright, the closest the chase comes, while it drops a rail just behind the ball out of frame.
const CHASE_CLOSEST_UPRIGHT := 4.5
## How far behind the ball a rail counts as "just behind", metres.
const RAIL_BEHIND := 2.5
## Upright, where the resting ball sits down the screen (a share of its height): low enough that the
## rail behind a tee is only a thin edge at the bottom, clear of the hint line.
const BALL_Y_UPRIGHT := 0.84
const CHASE_FAR_UPRIGHT := 24.0
## How far along the track ahead of the ball the camera looks, metres.
const LOOK_AHEAD := 6.0
## Near the cup the chase stops turning, so it never flips as the ball rolls past.
const HOLD_NEAR_CUP := 2.5
## Share of the screen's width the overview gives the track: less sideways, where the near rim's
## props would otherwise crowd the foreground.
const MARGIN := 0.86
const MARGIN_SIDEWAYS := 0.6
## How far towards the overview a drag pulls out; holding still pulls out all the way.
const AIM_PULL := 0.4
const LOOK_PULL := 1.0
const TURN_RATE := 3.0
const FOLLOW_RATE := 5.0
const PULL_RATE := 4.0
## Props tall enough to hide the ball, and how high the chase may tilt to see past them.
const TALL := {"lighthouse": 3.5, "windmill_house": 2.9, "windmill": 2.9, "bandstand": 2.1, "beach_bar": 1.9,
	"cable_car": 2.8, "palm": 2.2, "pine": 2.1, "tree": 2.1, "parasol": 2.0}
const STEEPEST := 72.0

var hole: MinigolfHole
var calm := false
var chasing := false
var _overview_yaw := 0.0
var _yaw := 0.0
var _goal_yaw := 0.0
var _centre := Vector3.ZERO
var _overview_distance := 20.0
var _focus := Vector3.ZERO
var _chase_distance := CHASE_NEAR
var _pull := 0.0
var _pull_goal := 0.0
var _held_pull := 0.0
var _fitted_for := Vector2.ZERO
var _pitch := CHASE_PITCH
var _chase_fov := CHASE_FOV_UPRIGHT
var _wide_fov := OVERVIEW_FOV_UPRIGHT
var _upright := true
## Upright, how far ahead of the ball the chase looks, fitted with its distance.
var _look := 3.0
var _overview_pitch := OVERVIEW_PITCH
## [Vector2 centre, radius, height] of what could stand between the camera and the ball.
var _columns: Array = []


func _ready() -> void:
	near = 0.3
	far = 300.0
	_lens(Vector2(540, 1170))


## Upright the lens is set by its width (a phone held upright needs a wide view across the
## track); sideways by its height.
func _lens(size: Vector2) -> void:
	_upright = size.x < size.y
	if _upright:
		keep_aspect = Camera3D.KEEP_WIDTH
		_wide_fov = OVERVIEW_FOV_UPRIGHT
		_chase_fov = CHASE_FOV_UPRIGHT
	else:
		keep_aspect = Camera3D.KEEP_HEIGHT
		_wide_fov = FOV_SIDEWAYS
		_chase_fov = FOV_SIDEWAYS
	fov = _chase_fov if chasing else _wide_fov


## The chase's resting tilt for the screen's shape.
func _base_pitch() -> float:
	return CHASE_PITCH_UPRIGHT if _upright else CHASE_PITCH


## The chase distances for the screen's shape: the narrower upright lens may stand farther back.
func _chase_range() -> Vector2:
	return Vector2(CHASE_NEAR_UPRIGHT, CHASE_FAR_UPRIGHT) if _upright else Vector2(CHASE_NEAR, CHASE_FAR)


## The overview of `on_hole`: the yaw that puts the cup at the far end, then the distance that
## fits it. Stops chasing.
func frame(on_hole: MinigolfHole) -> void:
	hole = on_hole
	chasing = false
	_pull = 0.0
	_pull_goal = 0.0
	_held_pull = 0.0
	_overview_yaw = overview_yaw(hole)
	var bounds := hole.bounds()
	var middle := bounds.get_center()
	var height := (hole.lowest_level() + hole.highest_level()) * MinigolfHole.LEVEL / 2.0
	_centre = Vector3(middle.x, height, middle.y)
	_columns = tall_columns(hole)
	_focus = _centre
	_fitted_for = Vector2.ZERO
	_refit()
	_pitch = _base_pitch()
	fov = _wide_fov
	_apply(_overview_pose(_overview_yaw + _sideways_turn(), _overview_distance))


## The overview's yaw for `on_hole` when upright (a quarter turn more sideways): the cup at the
## far end, the hole up the screen along its longer side.
static func overview_yaw(on_hole: MinigolfHole) -> float:
	var tee := on_hole.to_world(on_hole.tee)
	var cup := on_hole.to_world(on_hole.cup)
	var along := Vector2(cup.x - tee.x, cup.z - tee.z)
	var bounds := on_hole.bounds()
	if along.length() < 0.5:
		along = Vector2(0, -1)
	if absf(along.x) > absf(along.y) * 1.2 and bounds.size.x > bounds.size.y:
		along = Vector2(signf(along.x), 0)
	elif absf(along.y) >= absf(along.x) or bounds.size.y >= bounds.size.x:
		along = Vector2(0, signf(along.y) if along.y != 0.0 else -1.0)
	return atan2(-along.x, -along.y)


## A turned phone or a resized window: the lens and the overview are fitted again.
func _process(_delta: float) -> void:
	if hole and get_viewport().get_visible_rect().size != _fitted_for:
		_refit()
		if not chasing:
			_apply(_overview_pose(_overview_yaw + _sideways_turn(), _overview_distance))


## Starts chasing the ball at `ball` on `on_hole`, already in place (no easing in).
func chase(on_hole: MinigolfHole, ball: Vector3) -> void:
	frame(on_hole)
	if calm:
		return
	chasing = true
	_focus = _ground_focus(ball, ball)
	_goal_yaw = _unblocked_yaw(_focus, yaw_towards_track(hole, ball, _overview_yaw))
	_yaw = _goal_yaw
	_pitch = _clear_pitch(_focus, _yaw, _chase_range().x)
	var fit := _fit_chase(_focus, _yaw)
	_chase_distance = fit.x
	_look = fit.y
	_apply(_pose())


## Holds the pull-out at `amount` (0 close, 1 the overview), for still shots of an aim.
func hold_pull(amount: float) -> void:
	_held_pull = amount
	_pull_goal = amount
	_pull = amount
	if chasing:
		_apply(_pose())


func _sideways_turn() -> float:
	var size := get_viewport().get_visible_rect().size
	return sideways_turn(hole) if size.x > size.y else 0.0


## The quarter turn the overview makes sideways: towards the side of the hole with fewer tall
## props, so they stand beyond the track rather than in the foreground.
static func sideways_turn(on_hole: MinigolfHole) -> float:
	var yaw := overview_yaw(on_hole)
	var middle := on_hole.bounds().get_center()
	var eye := Vector2(sin(yaw + PI / 2.0), cos(yaw + PI / 2.0))
	var score := 0.0
	for p in on_hole.props:
		var kind := String(p[0])
		if TALL.has(kind):
			var weight := 3.0 if kind in ["cable_car", "windmill_house", "windmill", "bandstand", "beach_bar"] else 1.0
			score += weight * signf((Vector2(p[1], p[2]) * MinigolfHole.CELL - middle).dot(eye))
	return -PI / 2.0 if score > 0.0 else PI / 2.0


func _refit() -> void:
	var size := get_viewport().get_visible_rect().size
	_fitted_for = size
	_lens(size)
	var yaw := _overview_yaw + _sideways_turn()
	# Tilt up past anything tall standing between the overview and the track.
	_overview_pitch = OVERVIEW_PITCH
	while true:
		_overview_distance = _fit_overview(yaw)
		if _overview_pitch >= STEEPEST or not _overview_blocked(_overview_pose(yaw, _overview_distance).origin):
			break
		_overview_pitch += 4.0


## True when a tall prop stands between the overview's eye and the track's middle or near edge.
func _overview_blocked(eye: Vector3) -> bool:
	var b := hole.bounds()
	var ground := hole.lowest_level() * MinigolfHole.LEVEL + MinigolfSim.RADIUS
	var near := Vector2(clampf(eye.x, b.position.x, b.end.x), clampf(eye.z, b.position.y, b.end.y))
	for target in [b.get_center(), near, (b.get_center() + near) / 2.0]:
		if _blocked(eye, Vector3(target.x, ground, target.y)):
			return true
	return false


func _fit_overview(yaw: float) -> float:
	var size := get_viewport().get_visible_rect().size
	var corners := []
	var b := hole.bounds()
	for x in [b.position.x, b.end.x]:
		for z in [b.position.y, b.end.y]:
			for y in [hole.lowest_level() * MinigolfHole.LEVEL, hole.highest_level() * MinigolfHole.LEVEL + 0.4]:
				corners.append(Vector3(x, y, z))
	var margin := MARGIN if size.x < size.y else MARGIN_SIDEWAYS
	var low := 4.0
	var high := 120.0
	var keep := transform
	var keep_fov := fov
	fov = _wide_fov
	for i in 18:
		var mid := (low + high) / 2.0
		_apply(_overview_pose(yaw, mid))
		var inside := true
		for c in corners:
			if is_position_behind(c):
				inside = false
				break
			var p := unproject_position(c)
			if p.x < size.x * (1.0 - margin) / 2.0 or p.x > size.x * (1.0 + margin) / 2.0 or p.y < size.y * 0.13 or p.y > size.y * 0.94:
				inside = false
				break
		if inside:
			high = mid
		else:
			low = mid
	transform = keep
	fov = keep_fov
	return high


func _overview_pose(yaw: float, distance: float) -> Transform3D:
	var basis := Basis.from_euler(Vector3(deg_to_rad(-_overview_pitch), yaw, 0))
	return Transform3D(basis, _centre + basis.z * distance)


## The chase looks at a point ahead of the ball along `yaw`, from `distance` behind it.
func _chase_pose(focus: Vector3, yaw: float, distance: float) -> Transform3D:
	return _chase_pose_at(focus, yaw, distance, _pitch)


func _chase_pose_at(focus: Vector3, yaw: float, distance: float, pitch: float) -> Transform3D:
	var basis := Basis.from_euler(Vector3(deg_to_rad(-pitch), yaw, 0))
	var forward := Vector3(-sin(yaw), 0, -cos(yaw))
	var target := focus + forward * (_look if _upright else _ahead(focus, yaw))
	return Transform3D(basis, target + basis.z * distance)


## The lowest tilt from the chase's resting tilt up at which nothing tall stands between the camera and the
## ball.
func _clear_pitch(focus: Vector3, yaw: float, distance: float) -> float:
	var pitch := _base_pitch()
	while pitch < STEEPEST:
		var eye := _chase_pose_at(focus, yaw, distance, pitch).origin
		if not _blocked(eye, focus):
			return pitch
		pitch += 4.0
	return STEEPEST


## `yaw`, or the nearest turn from it from which a modest tilt sees the ball past anything tall.
func _unblocked_yaw(focus: Vector3, yaw: float) -> float:
	if _columns.is_empty():
		return yaw
	for degrees in [0.0, 20.0, -20.0, 40.0, -40.0, 60.0, -60.0, 90.0, -90.0]:
		var turned := yaw + deg_to_rad(degrees)
		if _clear_pitch(focus, turned, _chase_range().x) <= _base_pitch() + 16.0:
			return turned
	return yaw


func _blocked(eye: Vector3, ball: Vector3) -> bool:
	for c in _columns:
		var centre: Vector2 = c[0]
		var reach: float = float(c[1]) + 0.25
		var top: float = float(c[2]) + ball.y - MinigolfSim.RADIUS
		for i in 25:
			var p := eye.lerp(ball, i / 24.0)
			if Vector2(p.x, p.z).distance_to(centre) < reach and p.y < top:
				return true
	return false


## The tall things on or near the track: big round obstacles (the lighthouse) and props that
## stand within a couple of metres of a cell.
static func tall_columns(on_hole: MinigolfHole) -> Array:
	var out := []
	for b in on_hole.bumpers:
		if float(b[2]) >= 0.35:
			out.append([Vector2(b[0], b[1]) * MinigolfHole.CELL, float(b[2]) * MinigolfHole.CELL, TALL.lighthouse])
	for p in on_hole.props:
		var kind := String(p[0])
		if not TALL.has(kind):
			continue
		var at := Vector2(p[1], p[2]) * MinigolfHole.CELL
		var near := false
		for key in on_hole.cells:
			var r := Rect2(Vector2(key) * MinigolfHole.CELL, Vector2.ONE * MinigolfHole.CELL).grow(2.0)
			if r.has_point(at):
				near = true
				break
		if near:
			out.append([at, 0.8, float(TALL[kind])])
	return out


## How far ahead of the ball the camera looks: half the way to the cup along the view, within
## limits, so the cup comes into frame as the ball nears it.
func _ahead(focus: Vector3, yaw: float) -> float:
	var forward := Vector2(-sin(yaw), -cos(yaw))
	var cup := hole.to_world(hole.cup)
	var along := Vector2(cup.x - focus.x, cup.z - focus.z).dot(forward)
	# Sideways the screen is short: a shorter look ahead keeps the ball above the hint line.
	var size := get_viewport().get_visible_rect().size
	return clampf(along * 0.55, 1.0, 5.0 if size.x < size.y else 2.0)


## The chase's distance and, upright, its look ahead: the closest distance that keeps the ball in
## the lower part of the screen and the cup, if ahead and near enough, below the clock. Upright the
## look ahead is fitted at each distance so the ball always sits at BALL_Y_UPRIGHT, however short
## the putt left; sideways it is `_ahead`.
func _fit_chase(focus: Vector3, yaw: float) -> Vector2:
	if _upright:
		return _fit_upright(focus, yaw)
	var size := get_viewport().get_visible_rect().size
	var cup := hole.to_world(hole.cup)
	var forward := Vector2(-sin(yaw), -cos(yaw))
	var cup_ahead := Vector2(cup.x - focus.x, cup.z - focus.z).dot(forward) > 0.5
	var keep := transform
	var keep_fov := fov
	fov = _chase_fov
	var low := CHASE_NEAR
	var high := CHASE_FAR
	for i in 12:
		var mid := (low + high) / 2.0
		transform = _chase_pose(focus, yaw, mid)
		var ok := true
		var ball := unproject_position(focus)
		# Sideways the hint line sits closer to the ball's place.
		if ball.y > size.y * 0.7:
			ok = false
		elif cup_ahead and (is_position_behind(cup) or unproject_position(cup).y < size.y * 0.2):
			ok = false
		if ok:
			high = mid
		else:
			low = mid
	transform = keep
	fov = keep_fov
	return Vector2(high, _look)


## Upright: the ball pinned at BALL_Y_UPRIGHT; the distance the comfortable one, farther if the cup
## ahead needs it to clear the clock, but closer while a rail stands just behind the ball (at the
## tee) so the rail drops past the bottom edge instead of lying across it as a band.
func _fit_upright(focus: Vector3, yaw: float) -> Vector2:
	var size := get_viewport().get_visible_rect().size
	var cup := hole.to_world(hole.cup)
	var forward := Vector2(-sin(yaw), -cos(yaw))
	var cup_ahead := Vector2(cup.x - focus.x, cup.z - focus.z).dot(forward) > 0.5
	var keep := transform
	var keep_fov := fov
	var keep_look := _look
	fov = _chase_fov
	var ball_y := size.y * BALL_Y_UPRIGHT
	var fits := func(distance: float, test: Callable) -> bool:
		_look = _look_for(focus, yaw, distance, ball_y)
		transform = _chase_pose(focus, yaw, distance)
		return test.call()
	var cup_clear := func() -> bool:
		return not cup_ahead or (not is_position_behind(cup) and unproject_position(cup).y >= size.y * 0.17)
	var low := CHASE_CLOSEST_UPRIGHT
	var high := CHASE_FAR_UPRIGHT
	for i in 12:
		var mid := (low + high) / 2.0
		if fits.call(mid, cup_clear):
			high = mid
		else:
			low = mid
	var distance := maxf(high, CHASE_NEAR_UPRIGHT)
	var rail: Variant = _rail_behind(focus, forward)
	if rail != null:
		var edge: Vector3 = rail
		var rail_out := func() -> bool:
			return is_position_behind(edge) or unproject_position(edge).y >= size.y * 0.975
		# Here the rail wins over the cup: the path ahead fills the top of the frame instead.
		low = CHASE_CLOSEST_UPRIGHT
		high = CHASE_NEAR_UPRIGHT
		if fits.call(low, rail_out):
			for i in 12:
				var mid := (low + high) / 2.0
				if fits.call(mid, rail_out):
					low = mid
				else:
					high = mid
			distance = low
	var look := _look_for(focus, yaw, distance, ball_y)
	transform = keep
	fov = keep_fov
	_look = keep_look
	return Vector2(distance, look)


## The top of the inner face of the rail straight behind `focus` (against `forward`), if it is
## within RAIL_BEHIND metres; else null.
func _rail_behind(focus: Vector3, forward: Vector2) -> Variant:
	var p := Vector2(focus.x, focus.z)
	var step := 0.05
	var walked := 0.0
	while walked < RAIL_BEHIND:
		var next := p - forward * step
		if not hole.cells.has(Vector2i(floori(next.x / MinigolfHole.CELL), floori(next.y / MinigolfHole.CELL))):
			# The rail's inner face stands two half-widths in from the track's edge.
			var face := p + forward * MinigolfHole.RAIL_HALF * 2.0
			return Vector3(face.x, focus.y + MinigolfHole.RAIL_HEIGHT, face.y)
		p = next
		walked += step
	return null


## Upright, the look ahead at `distance` that puts the ball at screen height `y`.
func _look_for(focus: Vector3, yaw: float, distance: float, y: float) -> float:
	var low := -2.0
	var high := 14.0
	for i in 14:
		_look = (low + high) / 2.0
		transform = _chase_pose(focus, yaw, distance)
		if unproject_position(focus).y < y:
			low = _look
		else:
			high = _look
	return (low + high) / 2.0


func _pose() -> Transform3D:
	var chase_pose := _chase_pose(_focus, _yaw, _chase_distance)
	if _pull <= 0.001:
		fov = _chase_fov
		return chase_pose
	var out := _overview_pose(_yaw, _fit_overview(_yaw))
	var t := _pull * _pull * (3.0 - 2.0 * _pull)
	fov = lerpf(_chase_fov, _wide_fov, t)
	return Transform3D(chase_pose.basis.slerp(out.basis, t), chase_pose.origin.lerp(out.origin, t))


func _apply(xf: Transform3D) -> void:
	transform = xf


## The ball's point to follow: its x and z, at the track's height under it (so a ball falling off
## the islet or flying off a lip does not drag the camera down or up).
func _ground_focus(ball: Vector3, previous: Vector3) -> Vector3:
	var h := hole.height_at(ball.x, ball.z)
	return Vector3(ball.x, previous.y if is_nan(h) else h, ball.z)


## Follows `ball`: `resting` when it can be shot (the only time the chase turns), `aiming` while a
## drag is on (never turns, pulls out a little), `looking` while the finger is held still (pulls
## out all the way). Calm holds the overview.
func follow(ball: Vector3, delta: float, aiming := false, resting := false, looking := false) -> void:
	if hole == null or not chasing:
		return
	_pull_goal = maxf(_held_pull, LOOK_PULL if looking else (AIM_PULL if aiming else 0.0))
	_pull = move_toward(_pull, _pull_goal, delta * PULL_RATE)
	var goal := _ground_focus(ball, _focus)
	_focus = _focus.lerp(goal, clampf(delta * FOLLOW_RATE, 0.0, 1.0))
	if resting and not aiming and not looking:
		_goal_yaw = _unblocked_yaw(goal, yaw_towards_track(hole, ball, _goal_yaw))
	if not aiming and not looking:
		_yaw = lerp_angle(_yaw, _goal_yaw, clampf(delta * TURN_RATE, 0.0, 1.0))
	_pitch = lerpf(_pitch, _clear_pitch(_focus, _yaw, _chase_distance), clampf(delta * 3.0, 0.0, 1.0))
	var fit := _fit_chase(_focus, _yaw)
	_chase_distance = lerpf(_chase_distance, fit.x, clampf(delta * 2.0, 0.0, 1.0))
	_look = lerpf(_look, fit.y, clampf(delta * 2.0, 0.0, 1.0))
	_apply(_pose())


## The camera's yaw that looks from `ball` along the track towards the cup: straight at it when
## the track runs there in a line, else at the point LOOK_AHEAD metres along the shortest way
## through the cells, so on a bend it looks down the leg the ball is on. Off the track or close to
## the cup it keeps `current`.
static func yaw_towards_track(on_hole: MinigolfHole, ball: Vector3, current: float) -> float:
	var cup := on_hole.to_world(on_hole.cup)
	var here := Vector2(ball.x, ball.z)
	if here.distance_to(Vector2(cup.x, cup.z)) < HOLD_NEAR_CUP:
		return current
	var start := Vector2i(floori(ball.x / MinigolfHole.CELL), floori(ball.z / MinigolfHole.CELL))
	var goal := Vector2i(floori(on_hole.cup.x), floori(on_hole.cup.y))
	if not on_hole.cells.has(start):
		return current
	# A cup in plain sight along the track: look straight at it.
	var cup_at := Vector2(cup.x, cup.z)
	var straight := true
	var steps := int(here.distance_to(cup_at) / 0.25) + 1
	var last := start
	for i in steps + 1:
		var p := here.lerp(cup_at, float(i) / steps)
		var key := Vector2i(floori(p.x / MinigolfHole.CELL), floori(p.y / MinigolfHole.CELL))
		if on_hole.cells.has(key):
			last = key
			continue
		# Off the cells the line may only cross a jump: a gap left by an open edge.
		var out := Vector2i(signi(key.x - last.x), signi(key.y - last.y))
		var dir := ""
		for d in MinigolfHole.DIRS:
			if MinigolfHole.DIRS[d] == out:
				dir = d
		if dir == "" or not on_hole.open.has("%d,%d,%s" % [last.x, last.y, dir]):
			straight = false
			break
	if straight:
		var to_cup := cup_at - here
		return atan2(-to_cup.x, -to_cup.y)
	var came := {start: start}
	var queue := [start]
	while not queue.is_empty() and not came.has(goal):
		var at: Vector2i = queue.pop_front()
		for dir in MinigolfHole.DIRS:
			for next in on_hole._neighbours(at, dir):
				if not came.has(next):
					came[next] = at
					queue.append(next)
	if not came.has(goal):
		return current
	var cells := [goal]
	while cells[0] != start:
		cells.push_front(came[cells[0]])
	var points := [here]
	for i in range(1, cells.size() - 1):
		points.append((Vector2(cells[i]) + Vector2(0.5, 0.5)) * MinigolfHole.CELL)
	points.append(Vector2(cup.x, cup.z))
	var left := LOOK_AHEAD
	var aim: Vector2 = points[points.size() - 1]
	for i in points.size() - 1:
		var seg: float = points[i].distance_to(points[i + 1])
		if seg >= left:
			aim = points[i].lerp(points[i + 1], left / seg)
			break
		left -= seg
	var d := aim - here
	if d.length() < 0.3:
		return current
	return atan2(-d.x, -d.y)


## The world angle (degrees, 0 along +x, 90 along +z) that a direction on screen points to from
## `at`: the screen line through the ball cast onto the ground at the ball's height, so the shot
## follows the finger's line as drawn, foreshortening included.
func world_angle(screen_direction: Vector2, at: Vector3) -> float:
	var from := unproject_position(at)
	var a: Variant = _on_plane(from, at.y)
	var b: Variant = _on_plane(from + screen_direction.normalized() * 40.0, at.y)
	if a == null or b == null or (b - a).length() < 0.0001:
		var right := global_basis.x
		var forward := -global_basis.z
		right.y = 0.0
		forward.y = 0.0
		var flat := right.normalized() * screen_direction.x + forward.normalized() * -screen_direction.y
		return rad_to_deg(atan2(flat.z, flat.x))
	var d: Vector3 = b - a
	return rad_to_deg(atan2(d.z, d.x))


func _on_plane(screen: Vector2, height: float) -> Variant:
	var origin := project_ray_origin(screen)
	var ray := project_ray_normal(screen)
	if ray.y > -0.0001:
		return null
	return origin + ray * ((height - origin.y) / ray.y)
