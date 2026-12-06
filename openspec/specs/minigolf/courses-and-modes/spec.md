# Capability: courses-and-modes

Three courses of six holes (Meadow, Coast, Sierra) with bronze, silver and gold times; Stroll
plays any hole without the clock; pass and play takes 2 to 4 players round the holes in turn.

- **Source:** `engine/minigolf/game/score.gd`, `engine/minigolf/game/progress.gd`,
  `engine/minigolf/game/party.gd`, `engine/minigolf/game/palette.gd`, `engine/minigolf/game/cosmetics.gd`, `engine/minigolf/main.gd`
- **Verified by:** `engine/minigolf/tests/` (`test_score`, `test_progress`, `test_party`, `test_palette`, `test_cosmetics`, `test_texts`, `test_screens`, `test_back`)

---

### Requirement: Medals and progress

A hole's medal times SHALL be its reference run plus 1.5 s of aiming per shot, rounded up to half
seconds (gold), then ×1.5 (silver) and ×2.2 (bronze). A finished hole earns at least one star; a
slower round SHALL never take a best time away. Holes SHALL open in order inside a course, and a
course SHALL open once every hole of the one before has been finished: gold is never needed.

#### Scenario: medals, stars and unlocking
- **WHEN** a run of 100 ticks in one shot sets the medals **THEN** they are 210, 330 and 480 ticks
- **WHEN** times are given against [300, 450, 660] **THEN** 300 is gold, 301 silver, 660 bronze and 661 no medal but one star
- **WHEN** a hole is played in 300, 400 and 250 ticks **THEN** its best is 250
- **WHEN** every hole of Meadow is finished slowly **THEN** Coast opens and Sierra stays shut
- *Verifies:* `test_medals_add_aiming_time_and_rise`, `test_a_time_earns_the_best_medal_it_beats`,
  `test_a_slower_round_never_takes_a_best_time_away`, `test_holes_and_courses_open_in_order`

### Requirement: The first launch plays, later launches open the menu

The game's very first launch SHALL open straight on the first hole, with no menu before playing.
Every later launch SHALL open on the menu, whether or not that first hole was finished; a player
who already has a time on any hole SHALL never be dropped into it.

#### Scenario: where the game opens
- **WHEN** the game opens on a fresh install **THEN** it is the first hole; **WHEN** it opens again with that hole unfinished **THEN** it is the menu
- **WHEN** the player has a time on any hole **THEN** the game opens on the menu
- *Verifies:* `test_only_the_very_first_launch_opens_on_the_first_hole`,
  `test_a_player_with_a_time_on_any_hole_opens_on_the_menu`

### Requirement: Pass and play

Pass and play SHALL take 2 to 4 players (a fifth is left out); each plays the current hole in
turn, then the first player starts the next hole. The scorecard SHALL sum times, or strokes in
Stroll, and rank the least first, ties in turn order. On a twist day, today's holes are played plain in pass
and play, and its card SHALL say so.

#### Scenario: turns and the scorecard
- **WHEN** three players play two holes **THEN** turns go round each hole and the standings sort by total time
- **WHEN** five names are given in Stroll **THEN** four play and the fewest strokes rank first
- **WHEN** players tie on time (or strokes in Stroll) **THEN** they rank in turn order
- **WHEN** pass and play is opened on a twist day **THEN** its card says today's holes are played plain; on a plain day it says nothing
- *Verifies:* `test_each_player_takes_the_hole_in_turn_then_the_next_hole`,
  `test_stroll_counts_strokes_and_a_party_has_at_most_four`, `test_pass_and_play_says_todays_holes_are_played_plain_on_a_twist_day`,
  `test_equal_totals_rank_in_turn_order`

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
once. Something not earned SHALL show a padlock that tells how to earn it and how far the player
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
- **WHEN** something not earned is saved **THEN** the first of its kind is worn instead
- **WHEN** a ball id is built **THEN** its colour and pattern come back from it
- **WHEN** a padlock is tapped **THEN** its goal reads with the player's progress, never past the goal
- **WHEN** a result crosses a goal **THEN** the item is news until the locker is opened, and "Wear it" puts it on, never something not earned
- **WHEN** one result crosses two goals **THEN** each item gets its card in turn, and the last one leads back to the result
- *Verifies:* `test_the_first_of_each_is_always_there`, `test_medals_and_cups_unlock_patterns_and_flags`,
  `test_a_finish_slower_than_bronze_counts_for_no_medal_or_cup`,
  `test_days_in_a_row_unlock_trails_and_the_best_streak_is_kept`, `test_keeping_the_days_official_round_counts_the_day_once`,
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

No text on the game's own cards (menu, courses, results, challenges, the round's card, the table,
profile, locker, unlock card, pass and play, Settings) SHALL be smaller than 24 px.

#### Scenario: the smallest text
- **WHEN** every card of the game is built **THEN** no label or button on it is under 24 px
- *Verifies:* `test_no_card_of_the_game_has_text_under_24_px`

### Requirement: Back steps back one screen, then leaves

On a hole of a course the Android back button SHALL show that course's map, on a map the courses,
on any other screen the menu, and on the menu it SHALL leave the game.

#### Scenario: back ladder
- **WHEN** back is pressed on a hole of a course, and then on its map **THEN** the first shows the map, the second the courses
- **WHEN** back is pressed on the courses, on a hole outside a course, or on Settings **THEN** the menu shows
- **WHEN** back is pressed on the menu **THEN** the game leaves
- *Verifies:* `test_back_from_a_hole_of_a_course_goes_to_its_map_and_from_the_map_to_the_courses`,
  `test_back_from_the_courses_a_daily_hole_and_other_screens_goes_to_the_menu`, `test_back_on_the_menu_leaves_the_game`
