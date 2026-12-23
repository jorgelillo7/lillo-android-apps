# Capability: courses-and-modes

Three ways to play the 18 holes: Normal (all 18 in a row, no clock, against par), Against the
clock (three courses of six holes, Meadow, Coast and Sierra, with bronze, silver and gold times)
and Hole in one (one putt a hole up a ladder, a miss ends the run); local play takes 2 to 4 players
round the holes in turn on one phone, with the clock or counting strokes.

- **Source:** `engine/minigolf/game/score.gd`, `engine/minigolf/game/progress.gd`,
  `engine/minigolf/game/normal_round.gd`, `engine/minigolf/game/ace_run.gd`, `engine/minigolf/tools/ace_window.gd`,
  `engine/minigolf/game/party.gd`, `engine/minigolf/game/palette.gd`, `engine/minigolf/game/cosmetics.gd`, `engine/minigolf/main.gd`
- **Verified by:** `engine/minigolf/tests/` (`test_score`, `test_progress`, `test_modes`, `test_modes_play`, `test_party`, `test_palette`, `test_cosmetics`, `test_texts`, `test_screens`, `test_back`)

---

### Requirement: Medals and progress

A hole's medal times SHALL be its reference run plus 1.5 s of aiming per shot, rounded up to half
seconds (gold), then ×1.5 (silver) and ×2.2 (bronze). A finished hole earns at least one star; a
slower round SHALL never take a best time away. The time SHALL be kept as the ball drops, so leaving
before its card loses nothing, and what it unlocked is told on the menu. The path of the best run SHALL
be kept with its time and race along as a ghost, "Your best", when the hole is played against the
clock again. The hole's card SHALL say how far the next medal up was and by how much a new best beat
the old one, and offer "Again" first when that medal was under a second away. Holes SHALL open in order inside a course, and a
course SHALL open once every hole of the one before has been finished: gold is never needed.

#### Scenario: medals, stars and unlocking
- **WHEN** a run of 100 ticks in one shot sets the medals **THEN** they are 210, 330 and 480 ticks
- **WHEN** times are given against [300, 450, 660] **THEN** 300 is gold, 301 silver, 660 bronze and 661 no medal but one star
- **WHEN** a hole is played in 300, 400 and 250 ticks **THEN** its best is 250
- **WHEN** every hole of Meadow is finished slowly **THEN** Coast opens and Sierra stays shut
- **WHEN** a course's hole is holed and left before its card **THEN** its time is kept, the next hole is open and the menu tells what it unlocked
- **WHEN** a hole with a best run is played against the clock **THEN** its ghost races along; a best set before paths were kept, or a broken one, has none; no other mode shows it
- **WHEN** gold is missed by half a second **THEN** the card says so and Again leads; at 1.7 s Next leads; with gold it says nothing
- *Verifies:* `test_the_best_run_keeps_its_path_to_race_against`, `test_against_the_clock_the_best_run_races_along`,
  `test_a_run_says_how_far_the_next_medal_was`, `test_a_medal_just_missed_puts_again_first`,
  `test_a_course_hole_left_before_its_card_keeps_its_time_and_its_news`,
  `test_a_course_hole_shows_its_card_with_the_new_best`, `test_medals_add_aiming_time_and_rise`, `test_a_time_earns_the_best_medal_it_beats`,
  `test_a_slower_round_never_takes_a_best_time_away`, `test_holes_and_courses_open_in_order`

### Requirement: Normal is the 18 holes against par

Normal SHALL play the 18 holes in course order (Meadow, Coast, Sierra), every hole open whatever
the courses' progress, with no clock. A hole SHALL end when the ball drops, or when the sixth
stroke comes to rest (or falls off) outside the cup, which scores 7; no seventh stroke can be
played. Each hole's card SHALL show its strokes against its par and the round's total against par
so far; the 18th leads to the scorecard (both nines, par and strokes, the total against par and the
best round), which can be sent to the group as a text with the total and a mark per hole. The round SHALL be kept stroke by stroke: a hole's score is kept as soon as it is
decided, and strokes already played on a hole still count when the player leaves and comes back (the ball
where it stopped, or where it was putted from if it was still rolling; a hole left after its sixth
stroke ends at 7 on return).
The menu says which hole the round is on, and Normal then asks to carry on there or start a new
round; a finished round SHALL keep the fewest strokes as
the best, a worse one never taking it away.

#### Scenario: a round of Normal
- **WHEN** a round is played to the end **THEN** it took the 18 holes in course order, and par on each makes 39, even
- **WHEN** a hole is not in after six strokes **THEN** it scores 7; holed on the sixth it scores 6
- **WHEN** two holes are played and the round is left **THEN** it comes back on the third hole with its total
- **WHEN** rounds of 54 and then 72 are finished **THEN** the best stays 54 and no round is under way
- **WHEN** a stroke is played, the player leaves and picks Normal again **THEN** a card offers to carry on or start a new round, and carrying on keeps the stroke; a hole holed and left before its card is kept
- **WHEN** a hole is left after its sixth stroke, before the ball rests, and Normal carries on **THEN** the hole ends at 7 at once
- **WHEN** six strokes on a hole come to rest in the game **THEN** no seventh can be played, the hole's card shows, 7 is kept and Normal starts again on the next hole
- **WHEN** the scorecard is sent **THEN** the text has a line per course with a mark for each hole under par, on par, over par or picked up
- *Verifies:* `test_a_round_is_sent_as_a_mark_per_hole`, `test_normal_plays_the_eighteen_holes_in_order`, `test_after_six_strokes_a_hole_scores_seven`,
  `test_a_normal_round_left_halfway_carries_on`, `test_a_finished_normal_round_keeps_the_best_total`,
  `test_normal_ends_a_hole_at_seven_after_six_strokes_and_carries_on`, `test_leaving_a_normal_hole_keeps_its_strokes_its_ball_and_its_score`,
  `test_a_normal_hole_left_while_the_ball_rolls_comes_back_where_it_was_putted`,
  `test_a_normal_hole_left_after_its_sixth_stroke_ends_at_seven_on_return`

### Requirement: Hole in one is one putt a hole

Hole in one SHALL play a fixed ladder of eight holes, easiest first: holes without movers (where
movers stand when the player putts depends on the player) whose widest one-shot window, found by
sweeping every direction and power (`tools/ace_window.gd`), is at least about 2° and 0.1 of power or
reaches full power. Each SHALL still drop in one when its `ace` shot, the middle of that window, is
off by 1° or 0.02 of power, since a thumb is not a solver. One putt
SHALL be played on each hole; a putt that comes to rest, stalls or falls off without dropping SHALL end
the run. The card SHALL show how many holes were made in a row and the best run; the best run
SHALL be kept with every hole made, so leaving a run keeps it, and shown on the menu. A run of the
whole ladder is perfect.

#### Scenario: the ladder
- **WHEN** each ladder hole's ace shot is nudged by 1° or 0.02 of power **THEN** it still drops in one; every ladder hole is there once, has no movers, and only ladder holes have an ace shot
- **WHEN** two holes are made and the third missed **THEN** the run ends on two, and nothing counts after it; **WHEN** all are made **THEN** it is perfect
- **WHEN** runs of 3, 2, 3 and 5 end **THEN** the best is 3, then 5
- **WHEN** a hole is made and the player leaves before its card **THEN** the best run is one
- **WHEN** a putt stops short, or falls off the island, in the game **THEN** no second putt can be played and the run ends on its card
- **WHEN** a putt, or the last stroke of a Normal hole, is held between Turbo's ramp and its boost strip **THEN** the run, or the hole, ends
- *Verifies:* `test_a_hole_in_one_putt_held_between_a_ramp_and_a_boost_strip_ends_the_run`,
  `test_a_last_stroke_held_between_a_ramp_and_a_boost_strip_ends_the_hole`, `test_every_ladder_hole_holes_in_one_with_room_to_spare`, `test_a_miss_ends_the_hole_in_one_run`,
  `test_the_best_hole_in_one_run_is_kept`, `test_a_hole_in_one_putt_that_stops_short_ends_the_run`,
  `test_a_hole_in_one_putt_off_the_island_ends_the_run`, `test_a_hole_made_in_one_is_kept_as_the_best_run_even_if_the_player_leaves`

### Requirement: Normal and Hole in one keep only their own scores

Neither mode SHALL change a course's best times, open a hole or a course, or count towards a medal,
cup or day for unlocks.

#### Scenario: no course progress
- **WHEN** holes are finished in Normal and Hole in one and their rounds are kept **THEN** the courses' bests, openings and unlock counts are as before
- *Verifies:* `test_normal_and_hole_in_one_change_no_course_progress`

### Requirement: The first launch plays, later launches open the menu

The game's very first launch SHALL open straight on the first hole, with no menu before playing.
Every later launch SHALL open on the menu, whether or not that first hole was finished; a player
who already has a time on any hole SHALL never be dropped into it.

#### Scenario: where the game opens
- **WHEN** the game opens on a fresh install **THEN** it is the first hole; **WHEN** it opens again with that hole unfinished **THEN** it is the menu
- **WHEN** the player has a time on any hole **THEN** the game opens on the menu
- *Verifies:* `test_only_the_very_first_launch_opens_on_the_first_hole`,
  `test_a_player_with_a_time_on_any_hole_opens_on_the_menu`

### Requirement: Local play

Local play ("Partida local") SHALL take 2 to 4 players on one phone (a fifth is left out); each
plays the current hole in turn, then the first player starts the next hole. A switch on its card
SHALL play it with the clock (the default) or without, remembered for next time; without the clock
there is no clock on the HUD, strokes are the score and a hole ends after six strokes, scored 7, as
in Normal. The scorecard SHALL sum times, or strokes, and rank the least first, ties in turn order; its
last card SHALL name every player on the best total, as a tie when there is more than one.
On a twist day, today's holes are played plain in local play, and its card SHALL say so.

#### Scenario: turns and the scorecard
- **WHEN** three players play two holes **THEN** turns go round each hole and the standings sort by total time
- **WHEN** five names are given to a party counting strokes **THEN** four play and the fewest strokes rank first
- **WHEN** players tie on time (or strokes) **THEN** they rank in turn order
- **WHEN** two players share the best total **THEN** both are named the winners
- **WHEN** the clock is switched off and a course round started **THEN** the party counts strokes, the switch is remembered, the HUD has no clock and six strokes end a hole at 7
- **WHEN** local play is opened on a twist day **THEN** its card says today's holes are played plain; on a plain day it says nothing
- *Verifies:* `test_each_player_takes_the_hole_in_turn_then_the_next_hole`,
  `test_counting_strokes_ranks_the_fewest_first_and_a_party_has_at_most_four`, `test_pass_and_play_says_todays_holes_are_played_plain_on_a_twist_day`,
  `test_equal_totals_rank_in_turn_order`, `test_local_play_without_the_clock_counts_strokes`,
  `test_a_tie_on_top_names_every_winner`

### Requirement: Colours carry no rule alone

The course stripes SHALL stay apart from each other and from the white rail, and sand, ice,
boost strips, the cup and every ball colour SHALL stand out from the fairway, under every kind of
colour vision, in the day and dusk looks.

#### Scenario: palette checks
- **WHEN** the palette is checked with LilloColours **THEN** every pair above is more than 12 ΔE apart
- *Verifies:* `test_course_stripes_stay_apart_from_each_other_and_the_rail`,
  `test_surfaces_and_the_ball_stand_out_from_the_fairway`

### Requirement: Cosmetics are earned by playing and never change a shot

The ball's pattern, its trail and the flag SHALL be picked in Settings ("Ball, trail and flag")
among what is earned; the first of each is always there. Patterns come with medals (3, 12) and a
course all in gold; flags with each course's cup and 18 golds; only a hole with bronze or better
counts towards medals and cups (a slower finish opens the next hole but earns none); trails with days played (3), a
best run of days in a row (5) and golds (9). Keeping a day's official round SHALL count the day
once. With the phone's date a day or two behind the last day counted (a flight west, a corrected clock) the
days in a row SHALL stay as they were, and a round played then SHALL neither add a day nor start them again;
further behind, the day counts as any other. Something not earned SHALL show a padlock that tells how to earn it and how far the player
is ("Gold on 9 holes (7/9)"), and SHALL never be worn or kept; an earned one is put on as it is
tapped. A hole or round result that unlocks something SHALL show each item on its own "New!" card with "Wear
it", one after another, and a dot SHALL mark the gear and the locker until the locker is opened. The day's leader
flies their flag on the day's table. They are drawn only; the simulation never reads them.

#### Scenario: unlocking
- **WHEN** a player starts **THEN** the first pattern, trail and flag are theirs
- **WHEN** medals and cups are won **THEN** the patterns and flags of their rules open
- **WHEN** every hole of a course is finished slower than bronze **THEN** no medal or cup counts, though the next course opens
- **WHEN** days are played in a row **THEN** the trails open and the best run is kept after a gap
- **WHEN** the day's round is kept twice **THEN** the day counts once
- **WHEN** the date goes back one or two days and that day's round is played **THEN** the days in a row and the days played do not change, and the next day goes on from the last one counted; three days back they start again
- **WHEN** something not earned is saved **THEN** the first of its kind is worn instead
- **WHEN** a ball id is built **THEN** its colour and pattern come back from it
- **WHEN** a padlock is tapped **THEN** its goal reads with the player's progress, never past the goal
- **WHEN** a result crosses a goal **THEN** the item is news until the locker is opened, and "Wear it" puts it on, never something not earned
- **WHEN** one result crosses two goals **THEN** each item gets its card in turn, and the last one leads back to the result
- *Verifies:* `test_the_first_of_each_is_always_there`, `test_medals_and_cups_unlock_patterns_and_flags`,
  `test_a_finish_slower_than_bronze_counts_for_no_medal_or_cup`,
  `test_days_in_a_row_unlock_trails_and_the_best_streak_is_kept`, `test_keeping_the_days_official_round_counts_the_day_once`,
  `test_a_date_set_back_keeps_the_streak_and_adds_nothing`,
  `test_nothing_unearned_is_worn_or_kept`, `test_a_ball_id_carries_colour_and_pattern`,
  `test_a_locked_item_says_how_far_the_player_is`, `test_a_result_that_crosses_a_goal_is_news_until_the_locker_is_opened`,
  `test_several_unlocks_from_one_hole_each_get_a_card_in_turn`

### Requirement: Words in both languages, colours told apart at night

Spanish and English SHALL hold the same words, with a name for every twist, pattern, trail, flag
and unlock rule. The night world SHALL keep sand, ice, boost strips, the cup, the rail and every
ball apart from the fairway like the other looks; a ball's pattern SHALL stand out from its
colour and a flag's band from its cloth.

#### Scenario: texts and night colours
- **WHEN** the two languages are compared **THEN** they have the same keys and every twist and cosmetic is named
- **WHEN** the night palette is checked **THEN** every pair is more than 12 ΔE apart
- *Verifies:* `test_spanish_and_english_hold_the_same_words`, `test_every_twist_and_cosmetic_has_a_name_in_both_languages`,
  `test_the_night_world_keeps_what_must_be_told_apart`, `test_a_balls_pattern_and_a_flags_band_show_on_them`

### Requirement: Cards are readable

No text on the game's own cards (menu, courses, results, Normal's hole card and scorecard, Hole in
one's card, challenges, the round's card, the table, profile, locker, unlock card, local play,
Settings) SHALL be smaller than 24 px as drawn on a phone held upright; the name card keeps that
sideways too.

#### Scenario: the smallest text
- **WHEN** every card of the game is built **THEN** no label or button on it is drawn under 24 px
- **WHEN** the name card is shown upright and sideways **THEN** all of it shows and its text is drawn at 24 px or more
- *Verifies:* `test_no_card_of_the_game_has_text_under_24_px`, `test_the_name_card_is_readable_and_whole_both_ways_round`

### Requirement: The menu fits every screen

On a phone, a tablet and either screen of a foldable, both ways round, the menu's card SHALL be whole
and clear of the sound, help and settings buttons at the top right.

#### Scenario: a square foldable
- **WHEN** the menu is shown on phone, 1:1, 10:9, 4:3 and 16:10 screens, upright and sideways **THEN** its card is whole on screen and touches none of the corner buttons
- *Verifies:* `test_the_menu_is_whole_and_clear_of_its_corner_buttons_on_every_screen`

### Requirement: Back steps back one screen, then leaves

On a hole of a course the Android back button SHALL show that course's map, on a map the courses,
on any other screen the menu, and on the menu it SHALL leave the game. Once something has been played
in local play or in today's round, or a hole has been made in a run of Hole in one, back, the arrow on
the hole and Hole in one's Menu SHALL ask first, the game paused, since none of them is kept half-way
(Hole in one keeps only its best); back again carries on. The name card's own Back SHALL
return to the screen that asked for the name and send nothing, then or later.

#### Scenario: back ladder
- **WHEN** back is pressed on a hole of a course, and then on its map **THEN** the first shows the map, the second the courses
- **WHEN** back is pressed on the courses, on a hole outside a course (today's round, Normal, Hole in one), or on Settings **THEN** the menu shows
- **WHEN** back is pressed on the menu **THEN** the game leaves
- **WHEN** the name asked for by a challenge is not given **THEN** Back shows the result again, and a name saved later from Settings sends nothing
- **WHEN** back or the arrow is pressed with a local game or today's round begun, or a run of Hole in one with a hole made, **THEN** a card asks, the game stands still and a link still waits; "Keep playing" or back carries on, "Leave" shows the menu
- **WHEN** nothing has been played yet, or the local game or the run is over **THEN** the menu shows at once
- *Verifies:* `test_leaving_hole_in_one_asks_once_a_hole_is_made`,
  `test_leaving_local_play_or_todays_round_asks_once_something_is_played`,
  `test_a_finished_local_game_is_left_at_once`, `test_the_name_card_goes_back_where_it_was_asked_and_forgets_what_it_was_for`,
  `test_back_from_a_hole_of_a_course_goes_to_its_map_and_from_the_map_to_the_courses`,
  `test_back_from_the_courses_a_daily_hole_and_other_screens_goes_to_the_menu`, `test_back_on_the_menu_leaves_the_game`
