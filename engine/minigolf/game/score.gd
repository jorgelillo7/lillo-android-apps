## Medals and times: a hole's three medal times from its reference run, the medal a time earns,
## and how a time in ticks reads on screen.
class_name MinigolfScore
extends RefCounted

enum Medal { NONE, BRONZE, SILVER, GOLD }

## Time a player needs to aim each shot, on top of the ball's own travel.
const AIM_TICKS := 90


## [gold, silver, bronze] in ticks for a reference run of `ticks` with `shots` shots: the run plus
## aiming time, rounded up to half seconds.
static func medals_for(ticks: int, shots: int) -> Array:
	var gold := int(ceil((ticks + AIM_TICKS * shots) / 30.0)) * 30
	return [gold, int(ceil(gold * 1.5 / 30.0)) * 30, int(ceil(gold * 2.2 / 30.0)) * 30]


static func medal(ticks: int, medals: Array) -> Medal:
	if ticks <= 0:
		return Medal.NONE
	if ticks <= medals[0]:
		return Medal.GOLD
	if ticks <= medals[1]:
		return Medal.SILVER
	if ticks <= medals[2]:
		return Medal.BRONZE
	return Medal.NONE


## A finished hole always earns at least a bronze in the course's star count: medals are 1 to 3
## stars on the map, and finishing counts.
static func stars(ticks: int, medals: Array) -> int:
	if ticks <= 0:
		return 0
	return maxi(1, int(medal(ticks, medals)))


## "12.4" seconds, one decimal, for a time in ticks; Spanish writes the decimal comma ("12,4").
static func seconds(ticks: int, language := "en") -> String:
	var text := "%.1f" % (ticks / 60.0)
	return text.replace(".", ",") if language == "es" else text


## A time to read, with its unit: "12,4 s" in Spanish, "12.4 s" in English.
static func time(ticks: int, language: String) -> String:
	return "%s s" % seconds(ticks, language)


## What separates a run from the next medal up: {medal, ticks (rounded up to a tenth of a second)};
## {} with gold.
static func to_next_medal(ticks: int, medals: Array) -> Dictionary:
	var next := int(medal(ticks, medals)) + 1
	if next > Medal.GOLD:
		return {}
	return {"medal": next, "ticks": ceili((ticks - int(medals[Medal.GOLD - next])) / 6.0) * 6}


## True when the clock is within `margin` ticks of passing the best medal a run can still earn:
## the time to show it running out.
static func medal_slipping(ticks: int, medals: Array, margin := 90) -> bool:
	for limit in medals:
		if ticks <= int(limit):
			return int(limit) - ticks <= margin
	return false
