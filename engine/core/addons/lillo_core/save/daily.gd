## Day numbers for daily content: the same day number everywhere on the same calendar date, by
## the phone's own date, so everybody's "today" picks the same level or round.
class_name LilloDaily
extends RefCounted


## Days since 1970-01-01 for the phone's local date.
static func today() -> int:
	return day_of(Time.get_date_string_from_system())


## Days since 1970-01-01 for a "YYYY-MM-DD" date.
static func day_of(date: String) -> int:
	return int(Time.get_unix_time_from_datetime_string(date) / 86400)
