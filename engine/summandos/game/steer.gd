## How a drag moves the squad: a share of the track's width for a share of the screen's.
class_name SummandosSteer
extends RefCounted

## Track widths moved per screen width dragged.
const REACH := 2.8


## How far `event` moves the squad sideways, in track units; 0 for anything that does not steer.
## A finger arrives as a touch drag and again as the mouse motion Godot emulates from it; only the
## touch counts, so a phone is steered once.
static func shift(event: InputEvent, dragging: bool, screen_width: float, track_width: float) -> float:
	var relative := Vector2.ZERO
	if event is InputEventScreenDrag:
		relative = event.relative
	elif event is InputEventMouseMotion and dragging and event.device != InputEvent.DEVICE_ID_EMULATION:
		relative = event.relative
	return relative.x / screen_width * track_width * REACH
