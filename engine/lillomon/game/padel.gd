## The Big Match, played: what a stroke is worth by how far off the bounce it comes, and who takes
## each point.
class_name LillomonPadel
extends RefCounted

## The side that gets here first wins the set.
const POINTS := 3
## Strokes given back in one rally that leave the other side without an answer.
const RALLY := 3
## Seconds off the bounce, early or late, that still make a clean stroke, and a good one.
const CLEAN := 0.11
const GOOD := 0.28
## Seconds the ball takes to come, and how much less with each stroke of the rally.
const FLIGHT := 1.5
const QUICKER := 0.2

var mine := 0
var theirs := 0
## Strokes given back in the rally under way.
var strokes := 0


## What a stroke `off` seconds from the bounce is: "clean", "good" or "miss".
static func stroke(off: float) -> String:
	return "clean" if absf(off) <= CLEAN else ("good" if absf(off) <= GOOD else "miss")


## Seconds the next ball takes to reach the player's side.
func flight() -> float:
	return FLIGHT - QUICKER * strokes


## Counts a stroke of `kind` and says who takes the point with it: "mine", "theirs", or "" when the
## rally goes on.
func play(kind: String) -> String:
	if kind == "miss":
		theirs += 1
		strokes = 0
		return "theirs"
	strokes += 1
	if kind == "good" and strokes < RALLY:
		return ""
	mine += 1
	strokes = 0
	return "mine"


func over() -> bool:
	return mine >= POINTS or theirs >= POINTS


func won() -> bool:
	return mine >= POINTS
