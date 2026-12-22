## Normal: the 18 holes in course order without the clock, each scored in strokes against its par.
## A hole ends when the ball drops, or once MinigolfCourses.MAX_STROKES strokes have come to rest
## outside the cup, scored one more. `scores` holds the holes played so far, in order.
class_name MinigolfNormalRound
extends RefCounted

var scores: Array = []


func _init(played: Array = []) -> void:
	for s in played.slice(0, hole_ids().size()):
		scores.append(clampi(int(s), 1, MinigolfCourses.MAX_STROKES + 1))


## Every hole's id, Meadow's first, then Coast's and Sierra's.
static func hole_ids() -> Array:
	return MinigolfCourses.all_holes().map(func(h: MinigolfHole) -> String: return h.id)


## The hole to play next, from 0; equal to the hole count once the round is over.
func index() -> int:
	return scores.size()


func finished() -> bool:
	return scores.size() >= hole_ids().size()


func current_hole() -> MinigolfHole:
	return null if finished() else MinigolfCourses.by_id(hole_ids()[index()])


## The score a hole gets: its strokes when holed, one over the limit when it was picked up.
static func score(strokes: int, holed: bool) -> int:
	return strokes if holed else MinigolfCourses.MAX_STROKES + 1


## True when no more strokes may be played on a hole: the limit is reached outside the cup.
static func out_of_strokes(strokes: int) -> bool:
	return strokes >= MinigolfCourses.MAX_STROKES


func record(strokes: int) -> void:
	if not finished():
		scores.append(strokes)


func total() -> int:
	var sum := 0
	for s in scores:
		sum += int(s)
	return sum


## The par of the holes played so far (all 18 once finished).
func par_so_far() -> int:
	var sum := 0
	for i in scores.size():
		sum += MinigolfCourses.by_id(hole_ids()[i]).par
	return sum


## Strokes over par so far: negative under par.
func to_par() -> int:
	return total() - par_so_far()


## The holes played as marks for a shared message, a line per course of six: under par, par, over par
## and picked up.
func marks() -> String:
	var lines := PackedStringArray()
	for i in scores.size():
		if i % 6 == 0:
			lines.append("")
		var over := int(scores[i]) - MinigolfCourses.by_id(hole_ids()[i]).par
		var mark := "❌" if scores[i] > MinigolfCourses.MAX_STROKES else ("🟢" if over < 0 else ("⚪" if over == 0 else "🟠"))
		lines[lines.size() - 1] += mark
	return "\n".join(lines)


## "+3", "-2", or "E" (even) in English and "Par" in Spanish.
static func to_par_text(over: int, language: String) -> String:
	if over == 0:
		return "Par" if language == "es" else "E"
	return ("+%d" % over) if over > 0 else ("−%d" % -over)
