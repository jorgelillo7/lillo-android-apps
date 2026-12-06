## Stars earned per mode and level, kept between sessions; a level opens once the one before it
## has been won.
class_name SummandosProgress
extends RefCounted


static func stars(mode: SummandosLevel.Mode, number: int, path := LilloSettings.PATH) -> int:
	var earned: Array = LilloSettings.read("stars_%d" % mode, [], path)
	return earned[number - 1] if number - 1 < earned.size() else 0


## Keeps the best result: a worse run never takes stars away.
static func record(mode: SummandosLevel.Mode, number: int, earned: int, path := LilloSettings.PATH) -> void:
	var all: Array = LilloSettings.read("stars_%d" % mode, [], path)
	while all.size() < number:
		all.append(0)
	all[number - 1] = maxi(all[number - 1], earned)
	LilloSettings.write("stars_%d" % mode, all, path)


static func unlocked(mode: SummandosLevel.Mode, number: int, path := LilloSettings.PATH) -> bool:
	return number == 1 or stars(mode, number - 1, path) > 0


## The furthest open level of `mode`, within that mode's own level count: the one its map opens on
## and whose boss the menu shows.
static func next_to_play(mode: SummandosLevel.Mode, path := LilloSettings.PATH) -> int:
	var next := 1
	while next < SummandosLevel.level_count(mode) and unlocked(mode, next + 1, path):
		next += 1
	return next


## The level of the next boss the player meets in `mode`: the first fifth level from the next one
## to play.
static func next_boss(mode: SummandosLevel.Mode, path := LilloSettings.PATH) -> int:
	return ceili(next_to_play(mode, path) / 5.0) * 5


## Endless mode opens once every rank's last level has been won, or through the secret taps on the
## menu's crossbowman (unlock_endless).
static func endless_unlocked(path := LilloSettings.PATH) -> bool:
	if LilloSettings.read("endless_open", false, path):
		return true
	for mode in SummandosLevel.Mode.values():
		if stars(mode, SummandosLevel.level_count(mode), path) == 0:
			return false
	return true


## The most endless levels won in one run.
static func endless_best(path := LilloSettings.PATH) -> int:
	return LilloSettings.read("endless_best", 0, path)


## Keeps `cleared` as the endless record if it beats it; true when it does.
static func record_endless(cleared: int, path := LilloSettings.PATH) -> bool:
	if cleared <= endless_best(path):
		return false
	LilloSettings.write("endless_best", cleared, path)
	return true


## Opens endless mode without finishing the ranks.
static func unlock_endless(path := LilloSettings.PATH) -> void:
	LilloSettings.write("endless_open", true, path)


## The stars won on the daily level of `day` (0 when not won that day).
static func daily_stars(day: int, path := LilloSettings.PATH) -> int:
	return LilloSettings.read("daily_stars", 0, path) if LilloSettings.read("daily_day", -1, path) == day else 0


## Keeps the best stars of `day`'s daily level; the first win of a day counts one more day won.
static func record_daily(day: int, earned: int, path := LilloSettings.PATH) -> void:
	var before := daily_stars(day, path)
	if earned > 0 and before == 0:
		LilloSettings.write("daily_wins", daily_wins(path) + 1, path)
	LilloSettings.write("daily_day", day, path)
	LilloSettings.write("daily_stars", maxi(before, earned), path)


## How many days' daily levels have been won, the daily record.
static func daily_wins(path := LilloSettings.PATH) -> int:
	return LilloSettings.read("daily_wins", 0, path)
