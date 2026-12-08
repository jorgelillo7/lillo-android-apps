## The three courses and their holes, as data (the text form is explained in MinigolfHole).
## Medal times are in ticks (60 a second); each solution is the reference run the tests replay.
class_name MinigolfCourses
extends RefCounted

## Hole in one's ladder, easiest first: the holes without movers whose widest one-shot window
## (`tools/ace_window.gd`) is at least about 2° and 0.1 of power (or reaches full power) and still
## drops off by 1° or 0.02 of power, widest first. Each ladder hole's `ace` shot is the middle of
## that window.
const ACE_LADDER := ["meadow-1", "sierra-1", "meadow-2", "sierra-3", "coast-3", "meadow-3", "coast-2", "coast-1"]
## Normal ends a hole after this many strokes come to rest outside the cup, scoring one more.
const MAX_STROKES := 6

const COURSES := [
	{"id": "meadow", "name": {"es": "Pradera", "en": "Meadow"}, "holes": [
		{"id": "meadow-1", "name": {"es": "Primer golpe", "en": "First putt"}, "hint": "pull",
			"rows": ["0g", "0g", "0g", "0g", "0g"],
			"tee": [0.5, 4.5], "cup": [0.5, 0.5],
			"props": [["tree", -0.6, 1.0], ["tree", 1.7, 3.2], ["flowers", -0.5, 3.6], ["rock", 1.6, 0.4]],
			"medals": [210, 330, 480], "ace": [64.0, 0.845], "par": 2, "solution": [[247.5, 0.72]]},
		{"id": "meadow-2", "name": {"es": "A la banda", "en": "Bank shot"}, "hint": "bank",
			"rows": ["0g 0g 0g", ".. .. 0g", ".. .. 0g", ".. .. 0g"],
			"tee": [2.5, 3.5], "cup": [0.5, 0.5],
			"props": [["tree", 0.6, 2.4], ["tree", 1.2, 3.6], ["windmill", -0.9, 0.2]],
			"medals": [210, 330, 480], "ace": [229.1, 0.89], "par": 2, "solution": [[228, 1]]},
		{"id": "meadow-3", "name": {"es": "La loma", "en": "The hill"}, "hint": "clock",
			"rows": ["1g 1g", "1g 1g", "0N 0N", "0g 0g", "0g 0g"],
			"tee": [1.0, 4.5], "cup": [1.0, 0.5],
			"props": [["tree", -0.6, 3.5], ["tree", 2.6, 1.0], ["flowers", 2.5, 4.0]],
			"medals": [210, 330, 480], "ace": [59.8, 0.915], "par": 2, "solution": [[248, 0.67]]},
		{"id": "meadow-4", "name": {"es": "Tambores", "en": "Drums"},
			"rows": ["0g 0g 0g", "0g 0g 0g", "0g 0g 0g", "0g 0g 0g", "0g 0g 0g"],
			"tee": [1.5, 4.5], "cup": [1.5, 0.5],
			"bumpers": [[1.5, 2.4, 0.22], [0.75, 1.4, 0.18], [2.25, 1.4, 0.18]],
			"props": [["tree", -0.7, 2.0], ["tree", 3.7, 3.0], ["bandstand", 3.9, 0.6]],
			"medals": [240, 360, 540], "par": 2, "solution": [[117.5, 0.71]]},
		{"id": "meadow-5", "name": {"es": "La ese", "en": "S-bend"},
			"rows": ["0g 0g 0g .. ..", ".. .. 0g .. ..", ".. .. 0g 0g 0g", ".. .. .. .. 0g"],
			"tee": [4.5, 3.5], "cup": [0.5, 0.5],
			"props": [["tree", 0.8, 2.2], ["tree", 4.0, 1.0], ["flowers", 3.4, 3.6]],
			"medals": [450, 690, 1020], "par": 3, "solution": [[320, 1], [164, 0.34]]},
		{"id": "meadow-6", "name": {"es": "El molino", "en": "The windmill"},
			"rows": ["0g 0g 0g", "0g 0g 0g", ".. 0g ..", ".. 0g ..", ".. 0g ..", ".. 0g .."],
			"tee": [1.5, 5.5], "cup": [1.5, 0.5],
			"movers": [{"kind": "windmill", "at": [1.5, 3.5], "length": 0.45, "blades": 2, "period": 200, "phase": 0.0}],
			"props": [["windmill_house", 2.75, 3.5], ["tree", 0.2, 4.6], ["tree", 2.9, 2.4]],
			"medals": [570, 870, 1260], "par": 3, "solution": [[309.5, 0.55], [152.5, 0.85]]},
	]},
	{"id": "coast", "name": {"es": "Costa", "en": "Coast"}, "holes": [
		{"id": "coast-1", "name": {"es": "Búnker", "en": "Sand trap"},
			"rows": ["0g 0g 0g", "0g 0s 0g", "0s 0s 0s", "0g 0s 0g", "0g 0g 0g"],
			"tee": [1.5, 4.5], "cup": [1.5, 0.5],
			"props": [["palm", -0.6, 2.5], ["parasol", 3.6, 1.5], ["palm", 3.7, 4.2]],
			"medals": [210, 330, 480], "ace": [66.5, 0.935], "par": 2, "solution": [[230.5, 0.8]]},
		{"id": "coast-2", "name": {"es": "La pasarela", "en": "Boardwalk"}, "hint": "edge",
			"rows": ["0g 0g 0g", ".. 0g ..", ".. 0g ..", ".. 0g ..", "0g 0g 0g"],
			"open": ["1,1,W", "1,1,E", "1,2,W", "1,2,E", "1,3,W", "1,3,E"],
			"tee": [1.5, 4.5], "cup": [1.5, 0.5],
			"props": [["palm", -0.5, 0.2], ["buoy", 0.3, 2.5], ["parasol", 3.5, 4.4]],
			"medals": [270, 420, 600], "ace": [270.0, 0.54], "par": 2, "solution": [[232, 0.45]]},
		{"id": "coast-3", "name": {"es": "Turbo", "en": "Boost"},
			"rows": ["1g 1g", "1g 1g", "0N 0N", "0^ 0^", "0g 0g", "0g 0g"],
			"tee": [1.0, 5.5], "cup": [0.6, 0.5],
			"props": [["lighthouse", 2.9, 0.8], ["palm", -0.6, 4.4]],
			"medals": [240, 360, 540], "ace": [264.0, 0.393], "par": 2, "solution": [[264, 0.47]]},
		{"id": "coast-4", "name": {"es": "El salto", "en": "The jump"}, "hint": "jump",
			"rows": ["0g 0g", "0g 0g", ".. ..", "0N 0N", "0g 0g", "0g 0g"],
			"open": ["0,3,N", "1,3,N", "0,1,S", "1,1,S"],
			"tee": [1.0, 5.5], "cup": [1.0, 0.5],
			"props": [["palm", 2.7, 0.6], ["beach_bar", -1.0, 4.6]],
			"medals": [240, 360, 540], "par": 2, "solution": [[76, 0.84]]},
		{"id": "coast-5", "name": {"es": "El faro", "en": "Lighthouse"},
			"rows": ["0g 0g 0g", "0g 0g 0g", "0g 0g 0g", "0g 0g 0g", "0g 0g 0g"],
			"tee": [1.5, 4.5], "cup": [1.5, 0.5],
			"bumpers": [[1.5, 2.5, 0.4]],
			"walls": [[0.0, 1.5, 1.0, 1.5], [2.0, 3.5, 3.0, 3.5]],
			"props": [["lighthouse", 1.5, 2.5], ["palm", -0.6, 0.8]],
			"medals": [330, 510, 750], "par": 2, "solution": [[224, 0.9]]},
		{"id": "coast-6", "name": {"es": "La compuerta", "en": "Sluice gate"},
			"rows": ["0g 0g 0g", "0g 0g 0g", "0s 0g 0s", ".. 0g ..", ".. 0g ..", ".. 0g .."],
			"tee": [1.5, 5.5], "cup": [1.5, 0.5],
			"movers": [{"kind": "gate", "at": [0.2, 3.5], "to": [2.8, 3.5], "width": 0.25, "period": 180, "phase": 0.0}],
			"props": [["palm", -0.5, 1.0], ["buoy", 2.6, 4.6], ["parasol", 3.5, 0.5]],
			"medals": [210, 330, 480], "par": 2, "solution": [[84.5, 0.99]]},
	]},
	{"id": "sierra", "name": {"es": "Sierra", "en": "Sierra"}, "holes": [
		{"id": "sierra-1", "name": {"es": "Pista de hielo", "en": "Ice rink"}, "hint": "ice",
			"rows": ["0g 0g 0g", "0i 0i 0i", "0i 0i 0i", ".. .. 0i", ".. .. 0g"],
			"tee": [2.5, 4.5], "cup": [0.5, 0.5],
			"props": [["pine", 0.8, 3.6], ["pine", -0.6, 2.0], ["cable_car", 3.5, 0.2]],
			"medals": [210, 330, 480], "ace": [333.8, 0.768], "par": 2, "solution": [[216, 0.9]]},
		{"id": "sierra-2", "name": {"es": "Bancales", "en": "Terraces"},
			"rows": ["0g 0g 0g", "1g 1g 1g", "2g 2g 2g", "2g 2g 2g"],
			"walls": [[0.0, 1.0, 2.0, 1.0], [1.0, 2.0, 3.0, 2.0]],
			"tee": [1.5, 3.5], "cup": [2.5, 0.5],
			"props": [["pine", -0.6, 3.0], ["pine", 3.6, 0.6], ["rock", 3.5, 2.8]],
			"medals": [240, 360, 540], "par": 2, "solution": [[225.5, 0.93]]},
		{"id": "sierra-3", "name": {"es": "Gran salto", "en": "Big jump"},
			"rows": ["0g 0g", "0g 0g", ".. ..", "0N 0N", "0i 0i", "0g 0g", "0g 0g"],
			"open": ["0,3,N", "1,3,N", "0,1,S", "1,1,S"],
			"tee": [1.0, 6.5], "cup": [1.0, 0.5],
			"props": [["pine", 2.7, 1.0], ["pine", -0.6, 5.0], ["cable_car", -0.8, 0.6]],
			"medals": [240, 360, 540], "ace": [255.0, 0.615], "par": 2, "solution": [[79, 0.99]]},
		{"id": "sierra-4", "name": {"es": "Puerta helada", "en": "Frozen gate"},
			"rows": ["0g 0g 0g", "0i 0i 0i", "0i 0i 0i", "0i 0i 0i", "0g 0g 0g"],
			"movers": [{"kind": "gate", "at": [0.2, 2.5], "to": [2.8, 2.5], "width": 0.3, "period": 150, "phase": 0.25}],
			"tee": [1.5, 4.5], "cup": [1.5, 0.5],
			"props": [["pine", -0.6, 1.0], ["pine", 3.6, 3.6]],
			"medals": [240, 360, 540], "par": 2, "solution": [[238, 0.55]]},
		{"id": "sierra-5", "name": {"es": "Zigzag", "en": "Switchbacks"},
			"rows": ["2g 2g 1W 1g", ".. .. .. 1g", "0g 0E 1g 1g"],
			"tee": [0.5, 2.5], "cup": [0.5, 0.5],
			"props": [["pine", 1.5, 1.5], ["rock", -0.6, 2.0], ["cable_car", 1.0, -0.8]],
			"medals": [450, 690, 1020], "par": 3, "solution": [[325, 0.92], [179.5, 0.64]]},
		{"id": "sierra-6", "name": {"es": "La cumbre", "en": "Summit"},
			"rows": ["1g 1g 1g", "1g 1g 1g", ".. 0N ..", ".. 0i ..", "0i 0i 0i", "0g 0g 0g"],
			"movers": [{"kind": "windmill", "at": [1.5, 1.2], "length": 0.4, "blades": 2, "period": 160, "phase": 0.1}],
			"tee": [1.5, 5.5], "cup": [1.5, 0.4],
			"props": [["windmill_house", 3.7, 1.0], ["pine", -0.6, 4.0], ["pine", 3.6, 5.0]],
			"medals": [300, 450, 660], "par": 2, "solution": [[260, 0.55]]},
	]},
]

static var _cache := {}


static func course_count() -> int:
	return COURSES.size()


static func hole_count(course: int) -> int:
	return COURSES[course].holes.size()


## Hole `number` (from 1) of `course` (from 0), built once.
static func hole(course: int, number: int) -> MinigolfHole:
	var key := "%d-%d" % [course, number]
	if not _cache.has(key):
		var data: Dictionary = COURSES[course].holes[number - 1].duplicate()
		data.course = course
		data.number = number
		_cache[key] = MinigolfHole.from_data(data)
	return _cache[key]


static func by_id(id: String) -> MinigolfHole:
	for c in COURSES.size():
		for n in COURSES[c].holes.size():
			if COURSES[c].holes[n].id == id:
				return hole(c, n + 1)
	return null


## The hole `id` flipped left to right (MinigolfHole.mirror_data), built once; null for no such hole.
static func mirrored(id: String) -> MinigolfHole:
	var key := "mirrored-" + id
	if not _cache.has(key):
		var base := by_id(id)
		if base == null:
			return null
		_cache[key] = MinigolfHole.from_data(MinigolfHole.mirror_data(base.data))
	return _cache[key]


static func all_holes() -> Array:
	var out := []
	for c in COURSES.size():
		for n in COURSES[c].holes.size():
			out.append(hole(c, n + 1))
	return out


static func course_name(course: int, language: String) -> String:
	var names: Dictionary = COURSES[course].name
	return names.get(language, names.en)
