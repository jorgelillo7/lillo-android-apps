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
const CHASE_PITCH_UPRIGHT := 62.0
const CHASE_FOV_UPRIGHT := 44.0
const OVERVIEW_FOV_UPRIGHT := 64.0
const FOV_SIDEWAYS := 50.0
## Chase distance from its look point, metres: closest and farthest.
const CHASE_NEAR := 7.5
const CHASE_FAR := 13.0
## Upright: the chase's closest distance, the margin kept at the frame's sides, how wide a view
## the chase keeps at least each side of the ball, how far it looks for the track's edge (and how
## much rail and grass it keeps beyond it), how far along a bend it frames the way ahead, and how
## far past the track's bounds it may look (the islet reaches RIM beyond them, so this stays on it).
const CHASE_CLOSEST_UPRIGHT := 4.0
const SIDE_MARGIN := 0.04
const SIDE_MIN := 3.0
const SIDE_FLOOR := 2.2
## Sideways, how far down the screen the cup ahead stays at least: below the clock, the hole's name
## and the strokes, which take more of a short screen.
const CUP_TOP_SIDEWAYS := 0.36
const SIDE_REACH := 4.5
const RAIL_OUT_VIEW := 0.45
const GOAL_AHEAD := 8.0
const LOOK_SLACK := 2.5
const RAIL_CLOSE := 2.5
## How far a rail's foot reaches outwards from the track, and the share of the screen's height a
## rail just behind the ball may take.
const RAIL_FOOT := 0.3
const RAIL_EDGE := 0.018
## Upright, where the ball sits down the screen (shares of its height): where the chase puts it,
## and the band it never leaves.
const BALL_Y_UPRIGHT := 0.84
const BALL_Y_HIGHEST := 0.70
const BALL_Y_LOWEST := 0.86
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
## Props tall enough to hide the ball, and how high the chase may tilt to see past them (a
## landmark's at least its model's top; the windmill's with its sails turned diagonal).
const TALL := {"lighthouse": 3.7, "windmill_house": 3.4, "windmill": 3.4, "bandstand": 2.3, "beach_bar": 2.1,
	"cable_car": 3.0, "fountain": 1.85, "palm": 2.2, "pine": 2.1, "tree": 2.1, "parasol": 2.0}
const STEEPEST := 72.0
## The still overview also frames the hole's landmark islet whole, clear of the HUD. Round the
## landmark's top it keeps a small ring (a cap, a dome); its reach round the middle is measured from
## the model (landmark_reach). The cable car's cabin hangs this far from its pylon.
const LANDMARK_TOP_REACH := 0.5
const CABIN_REACH := 4.4
## How far the look point may slide from the track's middle for the landmark (each metre weighed as
## SLIDE_COST of the distance), and how much farther back the camera may stand than the track alone
## needs. RISE_COST: _landmark_cost.
const LOOK_SLIDE := 12.0
const SLIDE_COST := 0.02
const LANDMARK_PULL_OUT := 2.2
const RISE_COST := 3.0
## The HUD, as shares of the screen: upright a band across the top (the clock, the hole's name, the
## strokes); sideways the top's middle and the back button, both with room for a status bar above
## them. tests/test_camera.gd checks them against the HUD's layout.
const HUD_BAND_UPRIGHT := 0.19
const HUD_SIDEWAYS := Rect2(0.31, 0.0, 0.38, 0.29)
const BACK_SIDEWAYS := Rect2(0.0, 0.0, 0.08, 0.17)
## The edge the frame keeps round the landmark, and round a cable car by the track when it shows;
## sideways the slid view lets the track reach nearer the sides than the plain overview.
const FRAME_EDGE := 0.02
const CABLE_CAR_EDGE := 0.02
const MARGIN_SIDEWAYS_SLID := 0.92
## Parts that turn about their pivot's z (a windmill's sails) reach their full length every way.
const TURNING := ["sails"]
## Landmark kinds drawn from another kind's model.
const MODEL_OF := {"windmill_house": "windmill"}

var hole: MinigolfHole
var calm := false
var chasing := false
var _overview_yaw := 0.0
var _yaw := 0.0
var _goal_yaw := 0.0
var _centre := Vector3.ZERO
var _overview_distance := 20.0
## Where the still overview looks: the track's middle, or slid towards the landmark.
var _overview_look := Vector3.ZERO
## The landmark framings worked out so far, by hole, screen and pose.
static var _landmark_fits := {}
static var _reaches := {}
## How far down the screen the plain overview has the track's near end (shares of the height).
var _plain_lowest := 1.0
## What the landmark's framing keeps in its limits besides the landmark: _measure_track.
var _track_corners := PackedVector3Array()
var _spots := PackedVector3Array()
## Outlines of the cable cars standing by the track (not the one on the landmark's islet).
var _prop_cable_cars: Array[PackedVector3Array] = []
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
var _tee_heading := Vector2i(0, -1)
## Upright, how far ahead of the ball the chase looks, fitted with its distance.
var _look := 3.0
## The last fit (distance, look ahead, pitch) and the focus and yaw it was made for.
var _fit := Vector3.ZERO
var _fitted_at := Vector4.INF
var _overview_pitch := OVERVIEW_PITCH
## The resting ball the chase last turned for, and the overview's distance as last fitted for a
## pull-out with the yaw it was for: searches whose answer holds until the ball, the hole or the
## screen changes.
var _turned_for := Vector3.INF
var _pulled_yaw := INF
var _pulled_distance := 0.0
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
	return Vector2(CHASE_CLOSEST_UPRIGHT, CHASE_FAR_UPRIGHT) if _upright else Vector2(CHASE_NEAR, CHASE_FAR)


## The overview of `on_hole`: the yaw that puts the cup at the far end, then the distance that
## fits it and its landmark. Stops chasing.
func frame(on_hole: MinigolfHole) -> void:
	_frame(on_hole, true)


## The overview's fit for `on_hole`; `still` when it is to be shown (the landmark's framing is
## worked out only then: the chase does not need it).
func _frame(on_hole: MinigolfHole, still: bool) -> void:
	hole = on_hole
	chasing = false
	_pull = 0.0
	_pull_goal = 0.0
	_held_pull = 0.0
	_overview_yaw = overview_yaw(hole)
	_tee_heading = tee_heading(hole)
	var bounds := hole.bounds()
	var middle := bounds.get_center()
	var height := (hole.lowest_level() + hole.highest_level()) * MinigolfHole.LEVEL / 2.0
	_centre = Vector3(middle.x, height, middle.y)
	_columns = tall_columns(hole)
	_focus = _centre
	_fitted_for = Vector2.ZERO
	_refit()
	if still:
		_frame_landmark()
	_pitch = _base_pitch()
	fov = _wide_fov
	_apply(_overview_pose(_overview_yaw + _sideways_turn(), _overview_distance, _overview_look))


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
			_frame_landmark()
			_apply(_overview_pose(_overview_yaw + _sideways_turn(), _overview_distance, _overview_look))


## Starts chasing the ball at `ball` on `on_hole`, already in place (no easing in).
func chase(on_hole: MinigolfHole, ball: Vector3) -> void:
	_frame(on_hole, calm)
	if calm:
		return
	chasing = true
	_focus = _ground_focus(ball, ball)
	_goal_yaw = _unblocked_yaw(_focus, yaw_towards_track(hole, ball, _overview_yaw))
	_yaw = _goal_yaw
	_pitch = _clear_pitch(_focus, _yaw, _chase_range().x)
	_fitted_at = Vector4.INF
	var fit := _fit_chase(_focus, _yaw)
	_chase_distance = fit.x
	_look = fit.y
	_pitch = fit.z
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
	_turned_for = Vector3.INF
	_pulled_yaw = INF
	_lens(size)
	var yaw := _overview_yaw + _sideways_turn()
	# Tilt up past anything tall standing between the overview and the track.
	_overview_pitch = OVERVIEW_PITCH
	_overview_look = _centre
	while true:
		_overview_distance = _fit_overview(yaw)
		if _overview_pitch >= STEEPEST or not _overview_blocked(_overview_pose(yaw, _overview_distance).origin):
			break
		_overview_pitch += 4.0


## Points round the hole's landmark the still overview keeps in frame: rings at its foot and up to
## its widest (a windmill's sails), a small one at its top, and for the cable car round the cabin too.
static func landmark_points(on_hole: MinigolfHole) -> PackedVector3Array:
	var spot := MinigolfWorld.landmark_spot(on_hole)
	var at: Vector2 = spot.at
	var foot: float = spot.foot
	var top := foot + float(TALL.get(spot.kind, 2.0)) * MinigolfWorld.LANDMARK_SCALE
	var reach := landmark_reach(spot.kind)
	var middles := [at]
	if spot.kind == "cable_car":
		middles.append(at + (at - on_hole.bounds().get_center()).normalized() * CABIN_REACH)
	var out := PackedVector3Array()
	for c: Vector2 in middles:
		for k in 8:
			var a := TAU * k / 8.0
			for ring: Vector2 in [Vector2(reach, foot), Vector2(reach, lerpf(foot, top, 0.6)),
					Vector2(LANDMARK_TOP_REACH, top)]:
				out.append(Vector3(c.x + cos(a) * ring.x, ring.y, c.y + sin(a) * ring.x))
	return out


## How far a landmark of `kind`, as placed on its islet, reaches sideways from its foot: its
## model's widest point, a turning part at its full length (the cable car's cabin hangs elsewhere).
static func landmark_reach(kind: String) -> float:
	if not _reaches.has(kind):
		var model: String = MODEL_OF.get(kind, kind)
		var reach := 0.0
		for part_name: String in MinigolfLandmarkKit.parts(model):
			if part_name == "cabin":
				continue
			var part: Dictionary = MinigolfLandmarkKit.parts(model)[part_name]
			var pivot: Transform3D = part.pivot
			for p: Vector3 in part.points:
				if part_name in TURNING:
					var hub := Vector2(pivot.origin.x, pivot.origin.z).length()
					reach = maxf(reach, hub + Vector2(p.x, p.y).length())
				else:
					var at := pivot * p
					reach = maxf(reach, Vector2(at.x, at.z).length())
		_reaches[kind] = reach * MinigolfWorld.LANDMARK_SCALE
	return _reaches[kind]


## Slides the still overview's look point and backs it off, as little as it can, until the hole's
## landmark stands whole in the frame clear of the HUD while the track keeps its own limits; keeps
## the plain overview when that takes too far a pull-out or a tall prop would stand in the way.
## Remembered per hole, screen and pose: the search takes a moment.
func _frame_landmark() -> void:
	var size := get_viewport().get_visible_rect().size
	var yaw := _overview_yaw + _sideways_turn()
	# The data, not the id: a mirrored hole keeps its id.
	var key := "%s %s %s %.3f" % [hole.id, hash(hole.data), size, yaw]
	if not _landmark_fits.has(key):
		var fit := [_overview_pitch, _overview_distance, _centre]
		# From the plain overview's own tilt up, as far as a tall prop in the way of the slid
		# view needs: farther back, it may see over what blocked the plain one.
		_overview_pitch = OVERVIEW_PITCH
		_overview_distance = _fit_overview(yaw)
		while true:
			var found := _landmark_fit(yaw)
			# At the steepest tilt it stands as the plain overview does, blocked or not.
			if found[2] and (_overview_pitch >= STEEPEST
					or not _overview_blocked(_overview_pose(yaw, found[0], found[1]).origin)):
				fit = [_overview_pitch, found[0], found[1]]
				break
			if _overview_pitch >= STEEPEST:
				break
			_overview_pitch += 4.0
			_overview_distance = _fit_overview(yaw)
		_landmark_fits[key] = fit
	var fit: Array = _landmark_fits[key]
	_overview_pitch = fit[0]
	_overview_distance = fit[1]
	_overview_look = fit[2]


## [distance, look point, whether it is within the pull-out allowed] of the still overview along
## `yaw` that frames the landmark.
func _landmark_fit(yaw: float) -> Array:
	var points := landmark_points(hole)
	var base := _overview_distance
	var forward := Vector3(-sin(yaw), 0, -cos(yaw))
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	var keep := transform
	var keep_fov := fov
	fov = _wide_fov
	var look := _centre
	_measure_track()
	_plain_lowest = _track_lowest(yaw, base)
	var best := _landmark_distance(yaw, look, base, points)
	var cost := _landmark_cost(yaw, look, best, base)
	# A start from a coarse grid of looks (a fit often needs a slide before it exists at all),
	# then a finer search round it.
	var start := look
	for a in range(-2, 3):
		for b in range(-2, 3):
			if a == 0 and b == 0:
				continue
			var tried: Vector3 = _centre + forward * (3.0 * a) + right * (3.0 * b)
			var distance := _landmark_distance(yaw, tried, base, points)
			var c := _landmark_cost(yaw, tried, distance, base)
			if c < cost - 0.001:
				cost = c
				best = distance
				start = tried
	look = start
	for step in [2.0, 1.0, 0.5]:
		var moved := true
		while moved:
			moved = false
			for d in [forward, -forward, right, -right]:
				var tried: Vector3 = look + d * step
				var slide := Vector2(tried.x - _centre.x, tried.z - _centre.z).length()
				if slide > LOOK_SLIDE:
					continue
				var distance := _landmark_distance(yaw, tried, base, points)
				var c := _landmark_cost(yaw, tried, distance, base)
				if c < cost - 0.001:
					cost = c
					best = distance
					look = tried
					moved = true
	transform = keep
	fov = keep_fov
	return [best, look, best <= base * LANDMARK_PULL_OUT]


## The closest distance, from `base` out, at which the overview looking at `look` frames the
## landmark's `points` and keeps the track inside its limits; INF when none does.
func _landmark_distance(yaw: float, look: Vector3, base: float, points: PackedVector3Array) -> float:
	# The search reaches past the pull-out allowed, so it can slide downhill from a look point
	# that needs more.
	if not _frames_landmark(yaw, look, base * LANDMARK_PULL_OUT * 2.0, points):
		return INF
	if _frames_landmark(yaw, look, base, points):
		return base
	var low := base
	var high := base * LANDMARK_PULL_OUT * 2.0
	for i in 8:
		var mid := (low + high) / 2.0
		if _frames_landmark(yaw, look, mid, points):
			high = mid
		else:
			low = mid
	return high


func _frames_landmark(yaw: float, look: Vector3, distance: float, points: PackedVector3Array) -> bool:
	var size := get_viewport().get_visible_rect().size
	var upright := size.x < size.y
	_apply(_overview_pose(yaw, distance, look))
	# The landmark first: it is what most tries miss.
	var frame := Rect2(Vector2.ONE * FRAME_EDGE, Vector2.ONE * (1.0 - 2.0 * FRAME_EDGE))
	for c in points:
		if is_position_behind(c):
			return false
		var p := unproject_position(c) / size
		if not frame.has_point(p) or not landmark_clear_of_hud(p, upright):
			return false
	# Sideways the track may reach nearer the sides than the plain overview lets it: the camera
	# never comes closer than that overview, so the foreground stays as it was.
	var margin := MARGIN if upright else MARGIN_SIDEWAYS_SLID
	for c in _track_corners:
		if is_position_behind(c):
			return false
		var p := unproject_position(c) / size
		if p.x < (1.0 - margin) / 2.0 or p.x > (1.0 + margin) / 2.0 or p.y < 0.13 or p.y > 0.94:
			return false
	# Sideways the tee and the cup stay clear of the HUD (upright the track's top limit keeps them
	# below it).
	if not upright:
		for c in _spots:
			if not landmark_clear_of_hud(unproject_position(c) / size, upright):
				return false
	# A cable car standing by the track shows whole, with air from the edge, or not at all.
	var whole := Rect2(Vector2.ONE * CABLE_CAR_EDGE, Vector2.ONE * (1.0 - 2.0 * CABLE_CAR_EDGE))
	for outline in _prop_cable_cars:
		var inside := 0
		var seen := 0
		for c in outline:
			if is_position_behind(c):
				continue
			var p := unproject_position(c) / size
			inside += 1 if whole.has_point(p) else 0
			seen += 1 if Rect2(0, 0, 1, 1).has_point(p) else 0
		if inside != outline.size() and seen > 0:
			return false
	return true


## The track's bounding corners and, round the tee and the cup, the points kept clear of the HUD
## (a ring and the flag's top).
func _measure_track() -> void:
	_track_corners = PackedVector3Array()
	var b := hole.bounds()
	for x in [b.position.x, b.end.x]:
		for z in [b.position.y, b.end.y]:
			for y in [hole.lowest_level() * MinigolfHole.LEVEL, hole.highest_level() * MinigolfHole.LEVEL + 0.4]:
				_track_corners.append(Vector3(x, y, z))
	_prop_cable_cars.clear()
	for p in hole.props:
		if String(p[0]) == "cable_car":
			var at := Vector2(p[1], p[2]) * MinigolfHole.CELL
			var y := hole.height_at(at.x, at.y)
			y = hole.lowest_level() * MinigolfHole.LEVEL if is_nan(y) else y
			var foot := MinigolfWorld.cable_car_foot(hole, Transform3D(Basis(), Vector3(at.x, y, at.y)))
			_prop_cable_cars.append(MinigolfWorld.cable_car_outline(foot))
	_spots = PackedVector3Array()
	for cell in [hole.tee, hole.cup]:
		var spot := hole.to_world(cell)
		for corner in [Vector3(-0.6, 0, -0.6), Vector3(0.6, 0, -0.6), Vector3(-0.6, 0, 0.6), Vector3(0.6, 0, 0.6),
				Vector3(0, 1.3, 0)]:
			_spots.append(spot + corner)


## What a framing costs: its distance in plain overviews, plus SLIDE_COST for each metre the look
## point slides and, upright, RISE_COST for each share of the screen the track's near end rises
## above where the plain overview has it (open sky would show under it). INF when it does not frame.
func _landmark_cost(yaw: float, look: Vector3, distance: float, base: float) -> float:
	if distance == INF:
		return INF
	var cost := distance / base + SLIDE_COST * Vector2(look.x - _centre.x, look.z - _centre.z).length()
	var size := get_viewport().get_visible_rect().size
	if size.x < size.y:
		cost += RISE_COST * maxf(0.0, _plain_lowest - _track_lowest(yaw, distance, look))
	return cost


## How far down the screen the track's lowest corner stands in the overview at `distance`.
func _track_lowest(yaw: float, distance: float, look := Vector3.INF) -> float:
	var size := get_viewport().get_visible_rect().size
	_apply(_overview_pose(yaw, distance, look))
	var lowest := 0.0
	for c in _track_corners:
		lowest = maxf(lowest, unproject_position(c).y / size.y)
	return lowest


## True when a point at `p` (shares of the screen) is clear of the HUD over the overview (the
## landmark's, the tee's and the cup's).
static func landmark_clear_of_hud(p: Vector2, upright: bool) -> bool:
	if upright:
		return p.y >= HUD_BAND_UPRIGHT
	return not HUD_SIDEWAYS.has_point(p) and not BACK_SIDEWAYS.has_point(p)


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


func _overview_pose(yaw: float, distance: float, look := Vector3.INF) -> Transform3D:
	var basis := Basis.from_euler(Vector3(deg_to_rad(-_overview_pitch), yaw, 0))
	return Transform3D(basis, (_centre if look == Vector3.INF else look) + basis.z * distance)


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
func _fit_chase(focus: Vector3, yaw: float) -> Vector3:
	# The fit is a search: done again only once the ball or the view has moved a little.
	var key := Vector4(focus.x, focus.y, focus.z, yaw)
	if _fitted_at != Vector4.INF and (key - _fitted_at).length() < 0.03:
		return _fit
	_fitted_at = key
	if _upright:
		_fit = _fit_upright(focus, yaw)
	else:
		var sideways := _fit_sideways(focus, yaw)
		_fit = Vector3(sideways.x, sideways.y, _clear_pitch(focus, yaw, _chase_distance))
	return _fit


func _fit_sideways(focus: Vector3, yaw: float) -> Vector2:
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
		elif cup_ahead and (is_position_behind(cup) or unproject_position(cup).y < size.y * CUP_TOP_SIDEWAYS):
			ok = false
		if ok:
			high = mid
		else:
			low = mid
	transform = keep
	fov = keep_fov
	return Vector2(high, _look)


## Upright, one rule frames the chase. The look ahead puts the ball at BALL_Y_UPRIGHT (lower with a
## rail just behind it) but never looks past the track's bounds, and keeps the ball no higher than
## BALL_Y_HIGHEST. The distance is the closest at which the way ahead (the cup, or the point
## GOAL_AHEAD metres along a bend) and a view at least SIDE_MIN wide each side of the ball fit with
## margins; nearer if standing back that far would look past the track's bounds or show a rail
## behind the ball as more than a thin edge, but never so near that the track's own sides (or a
## view SIDE_FLOOR wide each side) touch the frame.
func _fit_upright(focus: Vector3, yaw: float) -> Vector3:
	var keep_pitch := _pitch
	_pitch = _clear_pitch(focus, yaw, _chase_distance)
	var size := get_viewport().get_visible_rect().size
	var forward := Vector2(-sin(yaw), -cos(yaw))
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	var keep := transform
	var keep_fov := fov
	var keep_look := _look
	fov = _chase_fov
	var goal_at: Variant = track_point(hole, focus, GOAL_AHEAD)
	var goal := Vector3.ZERO
	var goal_ahead := false
	if goal_at != null:
		var g: Vector2 = goal_at
		goal = Vector3(g.x, focus.y, g.y)
		goal_ahead = (g - Vector2(focus.x, focus.z)).dot(forward) > 0.5
	# The track's own edges level with the ball (when within reach), and a wider comfortable view.
	var edges: Array[Vector3] = []
	var comfort: Array[Vector3] = []
	var rail: Variant = _rail_close_behind(focus, forward)
	# With a rail just behind (on a bend, at a slant) the camera may come closer than the floor to
	# keep that rail a thin edge; the track's own sides still stay in frame.
	var floor_side := SIDE_FLOOR if rail == null else 0.0
	for sign in [-1.0, 1.0]:
		var side := _track_side(focus, right * sign)
		var lift := Vector3(0, MinigolfHole.RAIL_HEIGHT, 0)
		# Never closer than a view SIDE_FLOOR wide each side: a close camera warps the scenery.
		var shown := maxf(side, floor_side) if side > 0.0 else floor_side
		if shown > 0.0:
			edges.append(focus + right * sign * shown + lift)
		comfort.append(focus + right * sign * maxf(SIDE_MIN, side) + lift)
	var reach := _look_reach(focus, forward)
	# A full rail just behind the ball sits a little lower, mostly past the bottom edge.
	var ball_y := BALL_Y_LOWEST if rail != null else BALL_Y_UPRIGHT
	var shows := func(distance: float, points: Array[Vector3]) -> bool:
		_look = _framed_look(focus, yaw, distance, size.y, reach, ball_y)
		transform = _chase_pose(focus, yaw, distance)
		for p in points:
			if is_position_behind(p):
				return false
			var x := unproject_position(p).x
			if x < size.x * SIDE_MARGIN or x > size.x * (1.0 - SIDE_MARGIN):
				return false
		if goal_ahead:
			if is_position_behind(goal):
				return false
			var at := unproject_position(goal)
			if at.y < size.y * 0.17 or at.x < size.x * SIDE_MARGIN or at.x > size.x * (1.0 - SIDE_MARGIN):
				return false
		return true
	# Too far back, the ball would only stay low enough by looking past the track's bounds.
	var in_bounds := func(distance: float) -> bool:
		return _look_for(focus, yaw, distance, size.y * BALL_Y_HIGHEST) <= reach
	var closest := _search(func(d: float) -> bool: return shows.call(d, edges), true)
	var comfortable := _search(func(d: float) -> bool: return shows.call(d, comfort), true)
	var farthest := _search(in_bounds, false)
	if rail != null:
		# Nearer, the rail behind the ball drops past the bottom edge: no farther than a thin edge.
		var edge: Vector2 = rail
		var top := Vector3(edge.x, focus.y + MinigolfHole.RAIL_HEIGHT, edge.y) \
			+ Vector3(forward.x, 0, forward.y) * MinigolfHole.RAIL_HALF * 2.0
		var foot := Vector3(edge.x, focus.y, edge.y) - Vector3(forward.x, 0, forward.y) * MinigolfCameraRig.RAIL_FOOT
		var thin := func(distance: float) -> bool:
			_look = _framed_look(focus, yaw, distance, size.y, reach, ball_y)
			transform = _chase_pose(focus, yaw, distance)
			var ys := []
			for q in [top, foot]:
				ys.append(2.0 if is_position_behind(q) else unproject_position(q).y / size.y)
			return minf(1.0, maxf(ys[0], ys[1])) - minf(1.0, minf(ys[0], ys[1])) <= RAIL_EDGE
		farthest = minf(farthest, _search(thin, false))
		# Where the track's sides keep the camera too far back for that (a rail at a slant on a
		# bend), it looks down more steeply instead, which flattens the rail.
		while not thin.call(maxf(closest, minf(comfortable, farthest))) and _pitch < STEEPEST:
			_pitch = minf(STEEPEST, _pitch + 3.0)
			closest = _search(func(d: float) -> bool: return shows.call(d, edges), true)
			comfortable = _search(func(d: float) -> bool: return shows.call(d, comfort), true)
			farthest = minf(_search(in_bounds, false), _search(thin, false))
	var high := maxf(closest, minf(comfortable, farthest))
	var look := _framed_look(focus, yaw, high, size.y, reach, ball_y)
	var pitch := _pitch
	transform = keep
	fov = keep_fov
	_look = keep_look
	_pitch = keep_pitch
	return Vector3(high, look, pitch)


## The chase distance at the edge of `holds` between the closest and the farthest: the smallest
## that holds when `from_near` (it holds from there on), else the largest.
func _search(holds: Callable, from_near: bool) -> float:
	var low := CHASE_CLOSEST_UPRIGHT
	var high := CHASE_FAR_UPRIGHT
	for i in 12:
		var mid := (low + high) / 2.0
		if holds.call(mid) == from_near:
			high = mid
		else:
			low = mid
	return high if from_near else low


## The look ahead at `distance`: the one that puts the ball at `ball_y`, pulled back to `reach`
## so the camera never looks past the track's bounds, but never so far back that the ball rises above
## BALL_Y_HIGHEST.
func _framed_look(focus: Vector3, yaw: float, distance: float, height: float, reach: float, ball_y: float) -> float:
	var look := minf(_look_for(focus, yaw, distance, height * ball_y), reach)
	return maxf(look, _look_for(focus, yaw, distance, height * BALL_Y_HIGHEST))


## How far from `focus` the track runs along `direction` (with the rail and a strip of grass beyond
## it), up to SIDE_REACH; 0 when it runs on past that.
func _track_side(focus: Vector3, direction: Vector3) -> float:
	var walked := 0.0
	while walked < SIDE_REACH:
		var p := focus + direction * (walked + 0.1)
		if not hole.cells.has(Vector2i(floori(p.x / MinigolfHole.CELL), floori(p.z / MinigolfHole.CELL))):
			return walked + 0.1 + RAIL_OUT_VIEW
		walked += 0.1
	return 0.0


## Where the track ends behind `focus` at a full rail (not the tee's low curb) within RAIL_CLOSE
## metres, or null.
func _rail_close_behind(focus: Vector3, forward: Vector2) -> Variant:
	var p := Vector2(focus.x, focus.z)
	var walked := 0.0
	while walked < RAIL_CLOSE:
		var next := p - forward * 0.1
		if not hole.cells.has(Vector2i(floori(next.x / MinigolfHole.CELL), floori(next.y / MinigolfHole.CELL))):
			for w in hole.walls:
				if w.kind == "rail" and not hole.is_behind_tee(w, _tee_heading) \
						and Geometry2D.get_closest_point_to_segment(p, w.a, w.b).distance_to(p) < 0.35:
					return p
			return null
		p = next
		walked += 0.1
	return null


## How far ahead of `focus` the camera may look before its look point leaves the track's bounds.
func _look_reach(focus: Vector3, forward: Vector2) -> float:
	var bounds := hole.bounds().grow(LOOK_SLACK)
	var p := Vector2(focus.x, focus.z)
	var reach := 0.0
	while reach < 14.0 and bounds.has_point(p + forward * (reach + 0.1)):
		reach += 0.1
	return reach


## Upright, the look ahead at `distance` that puts the ball at screen height `y`.
func _look_for(focus: Vector3, yaw: float, distance: float, y: float) -> float:
	var low := -2.0
	var high := 14.0
	for i in 11:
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
	if _yaw != _pulled_yaw:
		_pulled_yaw = _yaw
		_pulled_distance = _fit_overview(_yaw)
	var out := _overview_pose(_yaw, _pulled_distance)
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
	if resting and not aiming and not looking and ball != _turned_for:
		_turned_for = ball
		_goal_yaw = _unblocked_yaw(goal, yaw_towards_track(hole, ball, _goal_yaw))
	if not aiming and not looking:
		_yaw = lerp_angle(_yaw, _goal_yaw, clampf(delta * TURN_RATE, 0.0, 1.0))
	var fit := _fit_chase(_focus, _yaw)
	_pitch = lerpf(_pitch, fit.z, clampf(delta * 3.0, 0.0, 1.0))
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
	var aim: Variant = track_point(on_hole, ball, LOOK_AHEAD)
	if aim == null:
		return current
	var d: Vector2 = aim - here
	if d.length() < 0.3:
		return current
	return atan2(-d.x, -d.y)


## The axis the chase looks along from the tee, as a grid step.
static func tee_heading(on_hole: MinigolfHole) -> Vector2i:
	var tee := on_hole.to_world(on_hole.tee)
	var yaw := yaw_towards_track(on_hole, tee, overview_yaw(on_hole))
	var forward := Vector2(-sin(yaw), -cos(yaw))
	if absf(forward.x) > absf(forward.y):
		return Vector2i(signi(roundi(signf(forward.x))), 0)
	return Vector2i(0, signi(roundi(signf(forward.y))))


## The point `metres` along the way from `ball` to the cup (straight at it when it is in plain sight
## along the track; the cup itself when nearer than that), on the ground; null off the track or with
## no way there.
static func track_point(on_hole: MinigolfHole, ball: Vector3, metres: float) -> Variant:
	var cup := on_hole.to_world(on_hole.cup)
	var here := Vector2(ball.x, ball.z)
	var start := Vector2i(floori(ball.x / MinigolfHole.CELL), floori(ball.z / MinigolfHole.CELL))
	var goal := Vector2i(floori(on_hole.cup.x), floori(on_hole.cup.y))
	if not on_hole.cells.has(start):
		return null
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
		return here.lerp(cup_at, minf(1.0, metres / maxf(0.001, here.distance_to(cup_at))))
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
		return null
	var cells := [goal]
	while cells[0] != start:
		cells.push_front(came[cells[0]])
	var points := [here]
	for i in range(1, cells.size() - 1):
		points.append((Vector2(cells[i]) + Vector2(0.5, 0.5)) * MinigolfHole.CELL)
	points.append(cup_at)
	var left := metres
	for i in points.size() - 1:
		var seg: float = points[i].distance_to(points[i + 1])
		if seg >= left:
			return points[i].lerp(points[i + 1], left / seg)
		left -= seg
	return points[points.size() - 1]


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
