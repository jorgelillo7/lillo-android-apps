## The pull-back shot as a model, without a screen: a drag from anywhere aims opposite to itself,
## its length sets the power (fine at the low end: the first half of the drag gives a third of
## the power), and dragging back near the start cancels. Lengths are fractions of the screen's
## short side, so the gesture is the same on a phone and a tablet.
class_name MinigolfShot
extends RefCounted

## A drag this long (of the short side) is full power.
const FULL_DRAG := 0.3
## Within this of the start the shot is cancelled.
const CANCEL := 0.05
## Drag fractions where the phone ticks: one third, two thirds and full.
const STEPS := [1.0 / 3.0, 2.0 / 3.0, 1.0]


## Power from 0 to 1 for a drag `fraction` (0 to 1 of FULL_DRAG).
static func power_for(fraction: float) -> float:
	var f := clampf(fraction, 0.0, 1.0)
	if f <= 0.5:
		return f * (2.0 / 3.0)
	return 1.0 / 3.0 + (f - 0.5) * (4.0 / 3.0)


## The shot a drag from `start` to `now` (pixels) would make on a screen whose short side is
## `short_side`: {cancelled, power, direction (unit, on screen, opposite to the drag), step (0 to
## 3 haptic steps reached), fraction}.
static func aim(start: Vector2, now: Vector2, short_side: float) -> Dictionary:
	var drag := now - start
	var length := drag.length() / maxf(short_side, 1.0)
	var fraction := clampf((length - CANCEL) / (FULL_DRAG - CANCEL), 0.0, 1.0)
	var step := 0
	for s in STEPS:
		if fraction >= s - 0.0001:
			step += 1
	return {"cancelled": length < CANCEL, "power": power_for(fraction),
		"direction": -drag.normalized() if drag.length() > 0.0 else Vector2.ZERO, "step": step,
		"fraction": fraction}
