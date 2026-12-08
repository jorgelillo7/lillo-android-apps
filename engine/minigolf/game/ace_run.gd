## Hole in one: the ladder (MinigolfCourses.ACE_LADDER), one putt per hole, easiest first. A putt
## that does not drop ends the run; `holed` counts the holes made in a row.
class_name MinigolfAceRun
extends RefCounted

var holed := 0
var over := false


func current_hole() -> MinigolfHole:
	return null if finished() else MinigolfCourses.by_id(MinigolfCourses.ACE_LADDER[holed])


func finished() -> bool:
	return over or perfect()


## Every hole of the ladder holed in one.
func perfect() -> bool:
	return holed >= MinigolfCourses.ACE_LADDER.size()


## The putt on the current hole: holed in one moves up the ladder, anything else ends the run.
func record(holed_in_one: bool) -> void:
	if finished():
		return
	if holed_in_one:
		holed += 1
	else:
		over = true


static func length() -> int:
	return MinigolfCourses.ACE_LADDER.size()
