## Stars earned per mode and level, kept between sessions; a level opens once the one before it
## has been won.
class_name SummandosProgress
extends RefCounted


static func stars(mode: SummandosLevel.Mode, number: int, path := LilloSettings.PATH) -> int:
	var earned: Array = LilloSettings.read("stars_%d" % mode, [], path)
	return earned[number - 1] if number - 1 < earned.size() else 0


## Every star earned in the four ranks.
static func total_stars(path := LilloSettings.PATH) -> int:
	var total := 0
	for mode in SummandosLevel.Mode.values():
		for earned in LilloSettings.read("stars_%d" % mode, [], path):
			total += int(earned)
	return total


## Every boss model there is, weakest first, and where the ranks put it: [{model, mode, number, look,
## beaten}]. `mode` and `number` are the first boss level won against it, or the first one it waits on.
static func bosses(path := LilloSettings.PATH) -> Array:
	var out := []
	for model in SummandosLevel.BOSS_MODELS:
		var entry := {}
		for mode in SummandosLevel.Mode.values():
			for number in range(5, SummandosLevel.level_count(mode) + 1, 5):
				var look := SummandosLevel.boss_look(mode, number)
				var beaten := stars(mode, number, path) > 0
				if look.model == model and (entry.is_empty() or (beaten and not entry.beaten)):
					entry = {"model": model, "mode": mode, "number": number, "look": look, "beaten": beaten}
		out.append(entry)
	return out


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


## Keeps the best stars of `day`'s daily level; the first win of a day later than the last one won
## counts one more day won.
static func record_daily(day: int, earned: int, path := LilloSettings.PATH) -> void:
	var before := daily_stars(day, path)
	var last := _last_day_won(path)
	if earned > 0 and before == 0 and day > last:
		LilloSettings.write("daily_wins", daily_wins(path) + 1, path)
		LilloSettings.write("daily_streak", int(LilloSettings.read("daily_streak", 1, path)) + 1 if last == day - 1 else 1, path)
		LilloSettings.write("daily_won_day", day, path)
	elif last >= 0:
		# A loss, or a day already behind the last one won (the phone's clock went back), counts nothing,
		# and would write over daily_day and daily_stars, all an older save knows of that last day.
		LilloSettings.write("daily_won_day", last, path)
	LilloSettings.write("daily_day", day, path)
	LilloSettings.write("daily_stars", maxi(before, earned), path)


## The last day whose daily level was won, -1 for none.
static func _last_day_won(path: String) -> int:
	var known: int = LilloSettings.read("daily_day", -1, path) if int(LilloSettings.read("daily_stars", 0, path)) > 0 else -1
	return maxi(known, LilloSettings.read("daily_won_day", -1, path))


## Days in a row the daily level has been won, up to `today`: a run that ended yesterday still counts
## until today is over.
static func daily_streak(today: int, path := LilloSettings.PATH) -> int:
	var last := _last_day_won(path)
	return LilloSettings.read("daily_streak", 1, path) if last >= 0 and last >= today - 1 else 0


## How many days' daily levels have been won, the daily record.
static func daily_wins(path := LilloSettings.PATH) -> int:
	return LilloSettings.read("daily_wins", 0, path)
