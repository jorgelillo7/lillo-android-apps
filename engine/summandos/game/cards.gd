## What the menu's Endless and daily lines and the result card's endless line say, and where the
## pause and result cards' buttons lead; `texts` is SummandosTexts.for_language(...).
class_name SummandosCards
extends RefCounted

## How see-through the Endless button is while it is still locked.
const LOCKED_ALPHA := 0.6


## The line under the menu's Endless button: the record once open, how to open it before.
static func endless_line(texts: Dictionary, open: bool, best: int) -> String:
	return texts.endless_hint % best if open else texts.endless_locked


## The line under the menu's daily button: "new today" until today's level is won, then today's
## stars and the days won.
static func daily_line(texts: Dictionary, stars: int, wins: int) -> String:
	return texts.daily_new if stars == 0 else texts.daily_done % [stars, wins]


## The endless line on a result card: "New record" once this run has beaten the record (`beat`)
## and stands on it, else the levels cleared and the record.
static func endless_result(texts: Dictionary, cleared: int, beat: bool, best: int) -> String:
	if beat and cleared == best:
		return texts.endless_record % cleared
	return texts.endless_over % [cleared, best]


## The endless level "Again" starts, by the run's state: the same level from the pause card
## (RUNNING: the run goes on), level 1 from a lost level's card (a new run). A won level's card has
## no Again (result_has_again); asked anyway, it plays the same level.
static func endless_again(state: SummandosRun.State, number: int) -> int:
	return 1 if state == SummandosRun.State.LOST else number


## Whether the result card offers Again: not after a won endless level, where Next level carries
## the run on and Again would throw it away.
static func result_has_again(endless: bool, won: bool) -> bool:
	return not (endless and won)


## What a tap on the menu's Endless button says instead of starting a run: how to open it while
## locked, nothing once open.
static func endless_notice(texts: Dictionary, open: bool) -> String:
	return "" if open else texts.endless_how


## The cards' second button: the menu after an endless or daily run, the level map after a rank's
## level.
static func leaves_to_menu(endless: bool, daily: bool) -> bool:
	return endless or daily


static func leave_label(texts: Dictionary, endless: bool, daily: bool) -> String:
	return texts.to_menu if leaves_to_menu(endless, daily) else texts.menu
