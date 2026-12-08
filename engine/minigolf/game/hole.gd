## One hole as data: the track's cells on a 2 m grid with their level, surface or ramp, the tee, the
## cup, extra walls, bumpers, movers, decoration, medal times and the reference run. Read by sim/
## (where the ball can go), view/ (what to draw) and the tests. Built from the compact text form in
## MinigolfCourses: each row is space-separated two-character cells, a level digit then a kind
## (g grass, s sand, i ice, N E S W a ramp rising one level towards that side, ^ > v < a boost
## strip pushing that way), ".." for no cell. Points are in cell units (x along a row, z down rows).
class_name MinigolfHole
extends RefCounted

const CELL := 2.0
const LEVEL := 0.5
const RAIL_HEIGHT := 0.25
const RAIL_HALF := 0.08
const WALL_HEIGHT := 0.4
## The rail straight behind the tee is drawn as a low curb this high (the ball still meets the full
## rail): from behind the tee the chase camera looks over it, and a full rail would lie across the
## bottom of the screen.
const TEE_CURB_HEIGHT := 0.07
const DIRS := {"N": Vector2i(0, -1), "E": Vector2i(1, 0), "S": Vector2i(0, 1), "W": Vector2i(-1, 0)}
const BOOSTS := {"^": "N", ">": "E", "v": "S", "<": "W"}
const SURFACES := {"g": "grass", "s": "sand", "i": "ice"}

var id := ""
var course := 0
var number := 1
var names := {}
## Vector2i(column, row) -> {level, surface, ramp ("" or N/E/S/W), boost ("" or N/E/S/W)}
var cells := {}
var columns := 0
var rows := 0
## Edges without a rail, "c,r,D".
var open := {}
var tee := Vector2.ZERO
var cup := Vector2.ZERO
var extra_walls: Array = []
var bumpers: Array = []
var movers: Array = []
var props: Array = []
var medals: Array = []
var solution: Array = []
## Strokes a good player takes (Normal's scorecard).
var par := 0
## The middle of the hole's widest one-shot window, [angle, power], on Hole in one's ladder only.
var ace: Array = []
var hint := ""
var walls: Array = []
## The data the hole was built from.
var data := {}
var _near := {}


## The hole described by `data`, its walls built.
static func from_data(data: Dictionary) -> MinigolfHole:
	var hole := MinigolfHole.new()
	hole.data = data
	hole.id = data.get("id", "")
	hole.course = data.get("course", 0)
	hole.number = data.get("number", 1)
	hole.names = data.get("name", {})
	hole.hint = data.get("hint", "")
	var lines: Array = data.get("rows", [])
	hole.rows = lines.size()
	for r in lines.size():
		var tokens: PackedStringArray = String(lines[r]).split(" ", false)
		hole.columns = maxi(hole.columns, tokens.size())
		for c in tokens.size():
			var cell := parse_cell(tokens[c])
			if not cell.is_empty():
				hole.cells[Vector2i(c, r)] = cell
	for edge in data.get("open", []):
		hole.open[edge] = true
	hole.tee = _point(data.get("tee", [0.5, 0.5]))
	hole.cup = _point(data.get("cup", [0.5, 0.5]))
	hole.extra_walls = data.get("walls", [])
	hole.bumpers = data.get("bumpers", [])
	hole.movers = data.get("movers", [])
	hole.props = data.get("props", [])
	hole.medals = data.get("medals", [])
	hole.solution = data.get("solution", [])
	hole.par = int(data.get("par", 0))
	hole.ace = data.get("ace", [])
	hole._build_walls()
	return hole


## `source` flipped left to right: every row read backwards, east and west swapped on ramps,
## boosts and open edges, every point's x taken from the far side, a windmill turning the other
## way and the reference run's angles mirrored. The id stays: a ghost recorded on the mirrored
## hole stays inside the same bounds.
static func mirror_data(source: Dictionary) -> Dictionary:
	var out := source.duplicate(true)
	var lines: Array = source.get("rows", [])
	var width := 0
	for line in lines:
		width = maxi(width, String(line).split(" ", false).size())
	var flip_kind := {"E": "W", "W": "E", ">": "<", "<": ">"}
	var rows := []
	for line in lines:
		var tokens := Array(String(line).split(" ", false))
		while tokens.size() < width:
			tokens.append("..")
		tokens.reverse()
		rows.append(" ".join(PackedStringArray(tokens.map(func(t: String) -> String:
			return t[0] + flip_kind.get(t[1], t[1]) if t.length() == 2 else t))))
	out.rows = rows
	var flip_dir := {"E": "W", "W": "E", "N": "N", "S": "S"}
	out.open = source.get("open", []).map(func(edge: String) -> String:
		var parts := edge.split(",")
		return "%d,%s,%s" % [width - 1 - int(parts[0]), parts[1], flip_dir[parts[2]]])
	for key in ["tee", "cup"]:
		if source.has(key):
			out[key] = [width - float(source[key][0]), source[key][1]]
	out.walls = source.get("walls", []).map(func(w: Array) -> Array:
		return [width - float(w[0]), w[1], width - float(w[2]), w[3]])
	out.bumpers = source.get("bumpers", []).map(func(b: Array) -> Array: return [width - float(b[0]), b[1], b[2]])
	out.props = source.get("props", []).map(func(p: Array) -> Array: return [p[0], width - float(p[1]), p[2]])
	out.movers = source.get("movers", []).map(func(m: Dictionary) -> Dictionary:
		var flipped := m.duplicate(true)
		flipped.at = [width - float(m.at[0]), m.at[1]]
		if m.has("to"):
			flipped.to = [width - float(m.to[0]), m.to[1]]
		if m.kind == "windmill":
			flipped.turn = -float(m.get("turn", 1.0))
		return flipped)
	out.solution = source.get("solution", []).map(func(shot: Array) -> Array:
		var flipped := shot.duplicate()
		flipped[0] = fposmod(180.0 - float(shot[0]), 360.0)
		return flipped)
	return out


## {level, surface, ramp, boost} for a two-character token, or {} for "..".
static func parse_cell(token: String) -> Dictionary:
	if token.length() != 2 or token[0] == ".":
		return {}
	var level := int(token[0])
	var kind := token[1]
	var cell := {"level": level, "surface": "grass", "ramp": "", "boost": ""}
	if DIRS.has(kind):
		cell.ramp = kind
	elif BOOSTS.has(kind):
		cell.boost = BOOSTS[kind]
	elif SURFACES.has(kind):
		cell.surface = SURFACES[kind]
	else:
		return {}
	return cell


static func _point(p: Array) -> Vector2:
	return Vector2(float(p[0]), float(p[1]))


func name_in(language: String) -> String:
	return names.get(language, names.get("en", id))


## The cell under a point in metres, or {}.
func cell_at(x: float, z: float) -> Dictionary:
	return cells.get(Vector2i(floori(x / CELL), floori(z / CELL)), {})


## Ground height at a point in metres, NAN off the track.
func height_at(x: float, z: float) -> float:
	var key := Vector2i(floori(x / CELL), floori(z / CELL))
	if not cells.has(key):
		return NAN
	var cell: Dictionary = cells[key]
	var h := float(cell.level) * LEVEL
	if cell.ramp != "":
		var fx := x / CELL - key.x
		var fz := z / CELL - key.y
		var t: float = {"E": fx, "W": 1.0 - fx, "S": fz, "N": 1.0 - fz}[cell.ramp]
		h += t * LEVEL
	return h


## The ground's slope (rise per metre along x and z) at a point; zero off the track.
func gradient_at(x: float, z: float) -> Vector2:
	var cell := cell_at(x, z)
	if cell.is_empty() or cell.ramp == "":
		return Vector2.ZERO
	return Vector2(DIRS[cell.ramp]) * (LEVEL / CELL)


## A point in cell units as metres on the ground, y at the surface.
func to_world(p: Vector2) -> Vector3:
	var x := p.x * CELL
	var z := p.y * CELL
	var h := height_at(x, z)
	return Vector3(x, 0.0 if is_nan(h) else h, z)


func lowest_level() -> int:
	var low := 99
	for key in cells:
		low = mini(low, cells[key].level)
	return low


func highest_level() -> int:
	var high := 0
	for key in cells:
		high = maxi(high, cells[key].level + (1 if cells[key].ramp != "" else 0))
	return high


## The track's extent in metres: Rect2(x, z, width, depth).
## True for the rail straight behind the tee: on the tee cell's edge opposite `heading`, the way
## play leaves the tee (the chase camera's view from the tee, `MinigolfCameraRig.tee_heading`).
func is_behind_tee(wall: Dictionary, heading: Vector2i) -> bool:
	if wall.kind != "rail":
		return false
	var dir := ""
	for d in DIRS:
		if DIRS[d] == -heading:
			dir = d
	if wall.dir != dir:
		return false
	var towards := (cup - tee).sign() * 0.001
	var cell := Vector2(floorf(tee.x + towards.x), floorf(tee.y + towards.y))
	var edge := (cell + Vector2(0.5, 0.5) + Vector2(DIRS[dir]) * 0.5) * CELL
	return Geometry2D.get_closest_point_to_segment(edge, wall.a, wall.b).distance_to(edge) < 0.3


func bounds() -> Rect2:
	var low := Vector2(INF, INF)
	var high := Vector2(-INF, -INF)
	for key in cells:
		low = low.min(Vector2(key) * CELL)
		high = high.max(Vector2(key + Vector2i.ONE) * CELL)
	return Rect2(low, high - low)


## Walls that can touch a ball in the cell under a point (indices into `walls`).
func walls_near(x: float, z: float) -> Array:
	return _near.get(Vector2i(floori(x / CELL), floori(z / CELL)), [])


## Heights of a cell's edge facing `dir`, at its two ends (in metres).
func _edge_heights(key: Vector2i, dir: String) -> Array:
	var ends := _edge_ends(key, dir)
	var inward := -Vector2(DIRS[dir]) * 0.001
	var along: Vector2 = (ends[1] - ends[0]) * 0.0005
	var a: Vector2 = ends[0] + along + inward
	var b: Vector2 = ends[1] - along + inward
	return [height_at(a.x, a.y), height_at(b.x, b.y)]


func _edge_ends(key: Vector2i, dir: String) -> Array:
	var x0 := key.x * CELL
	var z0 := key.y * CELL
	var x1 := x0 + CELL
	var z1 := z0 + CELL
	match dir:
		"N": return [Vector2(x0, z0), Vector2(x1, z0)]
		"S": return [Vector2(x0, z1), Vector2(x1, z1)]
		"W": return [Vector2(x0, z0), Vector2(x0, z1)]
		_: return [Vector2(x1, z0), Vector2(x1, z1)]


## Rails round the track's open sides (unless an edge is listed in `open`), a cliff face where a
## neighbour stands higher, the data's extra walls; collinear pieces merged into long walls so the
## ball never meets a joint, then indexed by cell.
func _build_walls() -> void:
	var pieces := []
	for key in cells:
		for dir in DIRS:
			var other: Vector2i = key + DIRS[dir]
			var ends := _edge_ends(key, dir)
			var mine := _edge_heights(key, dir)
			# Rails and cliffs sit on the cell's own side of the edge.
			var inset := -Vector2(DIRS[dir]) * RAIL_HALF
			if not cells.has(other):
				if open.has("%d,%d,%s" % [key.x, key.y, dir]):
					continue
				pieces.append({"a": ends[0] + inset, "b": ends[1] + inset, "bottom": minf(mine[0], mine[1]),
					"top": maxf(mine[0], mine[1]) + RAIL_HEIGHT, "half": RAIL_HALF, "kind": "rail", "dir": dir})
				continue
			var opposite: String = {"N": "S", "S": "N", "E": "W", "W": "E"}[dir]
			var theirs := _edge_heights(other, opposite)
			var rise := maxf(theirs[0] - mine[0], theirs[1] - mine[1])
			var drop := maxf(mine[0] - theirs[0], mine[1] - theirs[1])
			if rise > 0.01 and drop > 0.01:
				pieces.append({"a": ends[0] + inset, "b": ends[1] + inset, "bottom": minf(mine[0], mine[1]),
					"top": maxf(maxf(mine[0], mine[1]), maxf(theirs[0], theirs[1])) + RAIL_HEIGHT,
					"half": RAIL_HALF, "kind": "rail", "dir": dir})
			elif rise > 0.01:
				pieces.append({"a": ends[0], "b": ends[1], "bottom": minf(mine[0], mine[1]),
					"top": maxf(theirs[0], theirs[1]), "half": 0.0, "kind": "cliff", "dir": dir})
	walls = _merge(pieces)
	for w in extra_walls:
		var a := Vector2(w[0], w[1]) * CELL
		var b := Vector2(w[2], w[3]) * CELL
		var ground := height_at((a.x + b.x) / 2.0, (a.y + b.y) / 2.0)
		ground = 0.0 if is_nan(ground) else ground
		walls.append({"a": a, "b": b, "bottom": ground, "top": ground + WALL_HEIGHT, "half": 0.14,
			"kind": "wall", "dir": ""})
	_index()


static func _merge(pieces: Array) -> Array:
	var merged := []
	var used := {}
	for i in pieces.size():
		if used.has(i):
			continue
		var w: Dictionary = pieces[i].duplicate()
		used[i] = true
		var grew := true
		while grew:
			grew = false
			for j in pieces.size():
				if used.has(j):
					continue
				var o: Dictionary = pieces[j]
				if o.kind != w.kind or o.dir != w.dir or absf(o.top - w.top) > 0.001 or absf(o.bottom - w.bottom) > 0.001:
					continue
				if o.a.is_equal_approx(w.b):
					w.b = o.b
				elif o.b.is_equal_approx(w.a):
					w.a = o.a
				else:
					continue
				used[j] = true
				grew = true
		merged.append(w)
	return merged


func _index() -> void:
	_near.clear()
	var reach := 0.5
	for i in walls.size():
		var w: Dictionary = walls[i]
		var low: Vector2 = w.a.min(w.b) - Vector2(reach, reach)
		var high: Vector2 = w.a.max(w.b) + Vector2(reach, reach)
		for c in range(floori(low.x / CELL), floori(high.x / CELL) + 1):
			for r in range(floori(low.y / CELL), floori(high.y / CELL) + 1):
				var key := Vector2i(c, r)
				if not _near.has(key):
					_near[key] = []
				_near[key].append(i)


## The cell next to `at` towards `dir`, or across a gap of up to two cells when the edge is open
## (a jump, a boardwalk's far end).
func _neighbours(at: Vector2i, dir: String) -> Array:
	var next: Vector2i = at + DIRS[dir]
	if cells.has(next):
		return [next]
	if open.has("%d,%d,%s" % [at.x, at.y, dir]):
		for step in [2, 3]:
			var far: Vector2i = at + DIRS[dir] * step
			if cells.has(far):
				return [far]
	return []


## Problems with the data, empty when the hole is sound: tee and cup on the track and on flat
## ground, every cell reachable from the tee, movers and bumpers on the track, medals rising, a par
## no lower than the reference run's shots.
func problems() -> Array:
	var found := []
	for point in [["tee", tee], ["cup", cup]]:
		var key := Vector2i(floori(point[1].x), floori(point[1].y))
		if not cells.has(key):
			found.append("%s is off the track" % point[0])
		elif cells[key].ramp != "":
			found.append("%s is on a ramp" % point[0])
	var start := Vector2i(floori(tee.x), floori(tee.y))
	if cells.has(start):
		var seen := {start: true}
		var queue := [start]
		while not queue.is_empty():
			var at: Vector2i = queue.pop_back()
			for dir in DIRS:
				for next in _neighbours(at, dir):
					if not seen.has(next):
						seen[next] = true
						queue.append(next)
		if seen.size() != cells.size():
			found.append("%d cells cannot be reached from the tee" % (cells.size() - seen.size()))
	var middles := movers.map(func(m: Dictionary) -> Array:
		return m.at if not m.has("to") else [(m.at[0] + m.to[0]) / 2.0, (m.at[1] + m.to[1]) / 2.0])
	for thing in bumpers + middles:
		if not cells.has(Vector2i(floori(thing[0]), floori(thing[1]))):
			found.append("an obstacle at %s is off the track" % [thing])
	if medals.size() != 3 or not (medals[0] < medals[1] and medals[1] < medals[2]):
		found.append("medals must be three rising times")
	if par < maxi(1, solution.size()):
		found.append("par must be at least the reference run's shots")
	if solution.is_empty():
		found.append("no reference run")
	return found
