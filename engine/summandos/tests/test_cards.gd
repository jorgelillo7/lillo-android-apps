extends GutTest

const PATH := "user://test_cards.cfg"
const EN := "en"


func after_each() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


## The menu shows the boss of the next level to play in the saved rank, counted within that rank's
## own levels: Legend has 10, Captain 30.
func test_the_menu_shows_the_next_boss_of_the_saved_rank() -> void:
	var legend := SummandosLevel.Mode.EXPERT
	var captain := SummandosLevel.Mode.ADULT
	assert_eq(SummandosProgress.next_boss(legend, PATH), 5, "nothing won: Legend's first boss")
	for number in range(1, SummandosLevel.level_count(legend) + 1):
		SummandosProgress.record(legend, number, 2, PATH)
	assert_eq(SummandosProgress.next_to_play(legend, PATH), 10, "Legend's map stops at its 10 levels")
	assert_eq(SummandosProgress.next_boss(legend, PATH), 10, "every Legend level won: level 10's dragon")
	for number in range(1, 23):
		SummandosProgress.record(captain, number, 1, PATH)
	assert_eq(SummandosProgress.next_to_play(captain, PATH), 23)
	assert_eq(SummandosProgress.next_boss(captain, PATH), 25, "Captain at level 23: level 25's boss")


## How to play has an icon for every section.
func test_every_how_to_play_section_has_an_icon() -> void:
	for language in ["es", "en"]:
		assert_eq(SummandosUi.HELP_ICONS.size(), SummandosTexts.for_language(language).help_sections.size(), language)
	for name in SummandosUi.HELP_ICONS:
		assert_true(ResourceLoader.exists("res://assets/art/%s.png" % name), name)


## The endless line on the result card: levels cleared and the record, or "New record" once the run
## has beaten it and stands on it.
func test_the_endless_result_line_says_the_record() -> void:
	var texts := SummandosTexts.for_language(EN)
	assert_eq(SummandosCards.endless_result(texts, 4, false, 12), "4 levels cleared · record: 12")
	assert_eq(SummandosCards.endless_result(texts, 13, true, 13), "New record: 13 levels!")
	assert_eq(SummandosCards.endless_result(texts, 12, false, 12), "12 levels cleared · record: 12",
		"equalling the record is not a new one")


## The menu's lines under Endless and the daily level, and the locked Endless button dimmed.
func test_the_menu_lines_say_how_to_open_endless_and_todays_daily() -> void:
	var texts := SummandosTexts.for_language(EN)
	assert_eq(SummandosCards.endless_line(texts, false, 0), "clear all 4 ranks to open it")
	assert_eq(SummandosCards.endless_line(texts, true, 7), "record: 7 levels")
	assert_lt(SummandosCards.LOCKED_ALPHA, 1.0, "a locked Endless button shows dimmed")
	assert_eq(SummandosCards.endless_notice(texts, false),
		"Win the last level of all four ranks to open Endless mode", "a tap on it says how to open it")
	assert_eq(SummandosCards.endless_notice(texts, true), "", "open, a tap starts the run")
	assert_eq(SummandosCards.daily_line(texts, 0, 5), "new today!")
	assert_eq(SummandosCards.daily_line(texts, 2, 6), "today 2/3 · 6 days")


## On the pause card of an endless run, Again plays the same level again and the run goes on; on a
## lost level's card it starts a new run, and a won level's card has no Again. The second button says Menu where it leads there (endless
## and daily runs) and Levels after a rank's level.
func test_the_cards_buttons_lead_where_they_say() -> void:
	var State := SummandosRun.State
	assert_eq(SummandosCards.endless_again(State.RUNNING, 8), 8, "paused on endless level 8: level 8 again")
	assert_eq(SummandosCards.endless_again(State.LOST, 8), 1, "lost: a new run")
	assert_eq(SummandosCards.endless_again(State.WON, 8), 8, "won: never throws the run away")
	assert_false(SummandosCards.result_has_again(true, true), "a won endless card offers Next level, not Again")
	assert_true(SummandosCards.result_has_again(true, false), "a lost endless card offers a new run")
	assert_true(SummandosCards.result_has_again(false, true))
	assert_true(SummandosCards.result_has_again(false, false))
	var texts := SummandosTexts.for_language(EN)
	assert_true(SummandosCards.leaves_to_menu(true, false))
	assert_true(SummandosCards.leaves_to_menu(false, true))
	assert_false(SummandosCards.leaves_to_menu(false, false))
	assert_eq(SummandosCards.leave_label(texts, true, false), "Menu")
	assert_eq(SummandosCards.leave_label(texts, false, true), "Menu")
	assert_eq(SummandosCards.leave_label(texts, false, false), "Levels")


## The How to play card says where Endless stops getting harder, as the generator does.
func test_how_to_play_says_endless_grows_harder_up_to_level_30() -> void:
	var plateau := roundi((SummandosLevel.ENDLESS_MAX_D - 1.0) / SummandosLevel.ENDLESS_STEP)
	assert_eq(plateau, 30)
	for language in ["es", "en"]:
		var endless: Dictionary = SummandosTexts.for_language(language).help_sections[8]
		assert_string_contains(endless.body, str(plateau), language)
