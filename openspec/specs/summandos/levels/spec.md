# Capability: levels

Every level is generated from its mode and number: rows of two choices (maths gates or a
weapon crate), enemy waves down the lanes and, every fifth level, a boss. Four modes:
Recruit, Soldier and Captain with 30 levels each, Legend with 10; and the endless run, opened
by winning every mode's last level.

- **Source:** `engine/summandos/game/level.gd` (`SummandosLevel`), gates and puzzles from
  `engine/core/addons/lillo_core/maths/`; the menu's and result card's lines: `engine/summandos/game/cards.gd`
- **Verified by:** `engine/summandos/tests/` (`test_levels`, `test_levels_ahead`, `test_play`, `test_extras`, `test_gate_text`,
  `test_gate_signs`, `test_endless`, `test_daily`, `test_cards`), `engine/core/tests/test_secret_taps.gd`

---

### Requirement: A level is the same every time and grows with its number

Generating the same mode and number SHALL give the same rows, labels, pauses and reference (the
soldiers that best play keeps). A later level SHALL have more rows than an earlier one. A level tapped
on the map before it is made SHALL be made in the background, its tile beating, and start as soon as
it is there.

Players retry a level to beat their stars; a level that changed between tries would make
the stars meaningless.

#### Scenario: same level, longer later
- **WHEN** Soldier level 7 is generated twice **THEN** both have the same rows, gate labels on both sides, pauses and reference
- **WHEN** Recruit level 1 and level 30 are compared **THEN** level 30 has more rows
- **WHEN** a level is made ahead on a worker thread and then taken twice **THEN** it matches the generated one and the second take is the same level
- *Verifies:* `test_a_level_is_the_same_every_time`, `test_later_levels_are_longer`,
  `test_a_level_made_ahead_is_the_generated_one_and_is_kept`

#### Scenario: tapping a level not made yet
- **WHEN** such a level is tapped **THEN** the tap returns at once and the run starts when the level is made; one made already starts at once
- **WHEN** another level is tapped meanwhile **THEN** only its tile beats, and the one before goes back to how it was
- **WHEN** the player leaves the map meanwhile **THEN** no run starts
- *Verifies:* `test_a_level_tapped_before_it_is_made_starts_once_it_is`, `test_only_the_level_tapped_last_beats`, `test_leaving_the_map_drops_the_level_waited_for`

### Requirement: Each mode asks for its own maths

Recruit gates SHALL show plain numbers and only +, −, ×2 and ÷2. Captain SHALL write some
operands as puzzles (powers, roots, equations) and stop the run to think before at least one
row of every level (one to three). Legend SHALL be 10 levels where every gate is a two-step sum
(no percentages, which never become puzzles), every row pauses for 5 seconds, there are no
weapon crates, and taking the worse gate SHALL lose the level at once.

The point of the game is the sum: harder modes must make the player work it out, and the
thinking pause is what makes working it out fair on a running track.

#### Scenario: plain, puzzles and Legend
- **WHEN** every Recruit level is generated **THEN** no gate shows a puzzle, and every gate is +, −, ×2 or ÷2
- **WHEN** Captain level 20 is generated **THEN** more than two gates show puzzles and one to three rows pause to think
- **WHEN** every Captain level is generated **THEN** each has at least one row that pauses to think
- **WHEN** Legend is counted and every level generated **THEN** there are 10 levels, strict, pausing 5 s at every row, with a two-step sum on both sides of every row (two operations, such as `2³−5` or `√144÷3`, or x on both sides of its equation)
- **WHEN** the worse gate of Legend level 1 is taken **THEN** the run is lost at the first row, and the other gate would have left more soldiers
- *Verifies:* `test_easy_gates_are_plain_and_adult_ones_are_puzzles`,
  `test_expert_is_ten_levels_of_two_step_sums_with_a_pause_at_every_gate`,
  `test_in_expert_the_worse_gate_loses_at_once`

### Requirement: Every row is a choice worth working out

Both gates of a row SHALL go the same way: both add soldiers, or both take them (about a quarter
of the rows after the first, where the choice is the lesser loss). Two gates showing plain numbers
SHALL be different operations, so a row is never won at a glance by the plus sign or the bigger
number (+20 against ×2, −15 against ÷2; never +5 against +20). No gate is ×100 %.

A plus beside a minus is taken without reading either, and the sum, which is the game, is skipped.

#### Scenario: no gate wins at a glance
- **WHEN** every level of every mode and the first endless levels are generated **THEN** at every row both gates grow the squad or both shrink it, plain gates differ in operation, and more than 20 rows ask for the lesser loss
- *Verifies:* `test_both_gates_of_a_row_go_the_same_way_and_differ`

### Requirement: The best choices win, and still cost soldiers

Every level SHALL be won, with three stars, by taking the better side at every row, and that
play SHALL never leave the squad below its floor: the starting squad in Recruit; in the other
modes the starting squad or what the gates alone bring it down to, and never under 3. A level
whose gates cannot keep it SHALL draw other gates. The waves SHALL be sized so that even the best
play loses part of the squad (a larger share in harder modes), so the choices matter all the way.

Playtesting found a Recruit level that good maths could not win (the squad fell to one soldier
between waves) and one that best play lost outright.

#### Scenario: winnable but not free
- **WHEN** every level of every mode is played with the best sides **THEN** it is won with three stars and the squad never falls below its floor (in Recruit, below the soldiers it started with)
- **WHEN** Recruit and Captain level 10 are played with the best sides **THEN** they are won with fewer soldiers than the same gates without waves leave, and Captain keeps the smaller share
- *Verifies:* `test_every_level_can_be_won_with_the_best_choices`,
  `test_the_best_choices_lose_a_share_of_the_squad_and_more_in_harder_modes`

### Requirement: One wrong gate is forgiven in the easy modes, not in the hard ones

With one row's gate the wrong one and best play everywhere else, at least 75 % of those runs
SHALL still win in Recruit, 50 % in Soldier and 25 % in Captain; a level short of that SHALL ease
its waves and boss until it gets there. In Legend a wrong gate loses at once.

Playtesting found one slip lost the level in every mode, Recruit included.

#### Scenario: forgiveness by mode
- **WHEN** every Recruit, Soldier and Captain level is played with one wrong gate at each row in turn **THEN** each level wins at least its mode's share, and Recruit forgives more than Soldier, Soldier more than Captain
- *Verifies:* `test_one_wrong_gate_is_forgiven_more_in_easier_modes`

### Requirement: Every gate text fits its gate

Every text a generated level puts on a gate (the operation and the equation under it, on the
gate's sign; a weapon's name over its crate) SHALL fit inside its sign at a readable size, in
Spanish and English; a long equation SHALL shrink and a short label SHALL stay at full size.

#### Scenario: texts fit
- **WHEN** every gate of every rank's levels, of endless levels 1, 5, 10, 20, 30 and 40 and of a week of daily levels is measured in both languages **THEN** none is wider than its gate
- **WHEN** `+x  3x+4=x+18` and `+5` are fitted **THEN** the equation gets a smaller size and `+5` keeps the largest, on a sign too
- *Verifies:* `test_every_gate_text_fits_its_gate`,
  `test_a_long_equation_shrinks_and_a_short_one_stays_big`

### Requirement: Gates are read by their text, near and far

A gate's meaning SHALL never rest on colour alone: in Recruit, where a sign is teal when it grows
the squad and purple when it shrinks it, every sign SHALL start with its operation (+, −, ×, ÷)
followed by a plain number, in white text with a contrast of at least 4.5:1 on either colour. On a
small upright phone (540 px wide) a plain sign's operation SHALL stand at least 16 px tall even far
ahead, and the next row's operations SHALL stand clear above the row in front.

#### Scenario: text, not colour
- **WHEN** every Recruit level is generated **THEN** each gate's sign starts with +, −, × or ÷ and a plain number, and white on both sign colours contrasts at least 4.5:1 in both themes
- **WHEN** two rows 28 m apart are drawn on a 540x960 phone, the camera close or back **THEN** the far row's operations are above the near row's signs, and a far sign's letters are at least 16 px tall
- *Verifies:* `test_recruit_gates_say_their_operation_not_only_their_colour`,
  `test_far_signs_read_over_the_row_in_front_on_a_small_phone`

### Requirement: The endless run opens after every rank and goes on until a level is lost

Once the last level of Recruit, Soldier, Captain and Legend has been won, or the menu's
crossbowman has been tapped seven times in a row (a hidden shortcut, like Android's developer
options), the menu SHALL offer Endless with the record underneath; until then its button SHALL
show dimmed, saying under its name how to open it, and a tap SHALL explain it instead of
starting a run. The store description and the How to play card SHALL mention it too, saying it
gets tougher until it hits full strength at level 30. It SHALL play generated levels one after another, each the
same every time, with Captain's gates, waves and enemies that grow past Captain's last level up to endless level
30 and stay there after, and a boss every fifth level that grows in size up to level 45; every one SHALL be winnable with the best choices. A won level SHALL
lead to the next; the first lost one SHALL end the run, and the levels cleared SHALL be kept as
the record when they beat it. Each next level SHALL be generated while the current one is played.

#### Scenario: opening and the record
- **WHEN** the last level of each rank is won in turn **THEN** Endless opens only after the fourth; a run of 7 sets the record and a later run of 4 keeps it
- *Verifies:* `test_endless_opens_once_every_rank_is_finished_and_keeps_the_record`

#### Scenario: the secret way in
- **WHEN** the menu's crossbowman is tapped seven times in quick succession (under 1.5 s apart) **THEN** the last three taps say how many are left, the seventh opens Endless without finishing the ranks and says so; once open, seven taps say it already is
- **WHEN** a pause longer than 1.5 s breaks the taps **THEN** the count starts again
- *Verifies:* `test_the_secret_taps_open_endless_without_finishing_the_ranks`,
  `test_seven_quick_taps_unlock_and_count_down_on_the_way`, `test_a_pause_starts_the_count_again`

#### Scenario: the record on the card
- **WHEN** endless levels 1 to 14 are won after a record of 12 **THEN** the record is saved at 13 and 14 as they are won, so leaving the run keeps it, and losing level 15 saves nothing new; the result card of every endless level shows the levels cleared and the record, or "New record" once the run has beaten it
- **WHEN** 4 levels are cleared against a record of 12, the run stands on a new record of 13, or it equals the record of 12 **THEN** the card reads "4 levels cleared · record: 12", "New record: 13 levels!" and "12 levels cleared · record: 12"
- *Verifies:* `test_an_endless_run_saves_its_record_at_every_level_won`, `test_the_endless_result_line_says_the_record`

#### Scenario: the menu's Endless line
- **WHEN** Endless is locked **THEN** its button is dimmed, the line under it says to clear all 4 ranks, and a tap says how to open it; open, the line gives the record and a tap starts the run
- **WHEN** the How to play card's Endless section is read in either language **THEN** it names level 30, where the generator stops making levels harder
- *Verifies:* `test_the_menu_lines_say_how_to_open_endless_and_todays_daily`,
  `test_how_to_play_says_endless_grows_harder_up_to_level_30`

#### Scenario: winnable, harder and repeatable
- **WHEN** endless levels 1, 2, 5, 10, 15, 20, 30, 40 and 60 are played with the best choices **THEN** each is won and the squad never falls below its floor
- **WHEN** levels 30 to 34 are compared with levels 1 to 5 **THEN** the best choices keep a smaller share of their soldiers; level 12 has the same row count and reference twice and level 10 has a boss
- **WHEN** an endless level is made ahead **THEN** it is the one generated on the spot
- *Verifies:* `test_every_endless_level_can_be_won_with_the_best_choices`,
  `test_endless_levels_get_harder_and_are_the_same_every_time`, `test_endless_levels_are_made_ahead`

### Requirement: A daily level, the same for everybody that day

The menu SHALL offer a daily level: one generated from the date, the same all day and another the
next, with Soldier's gates and a boss, winnable by the best choices and generated ahead on a worker
thread. Its button SHALL say "new today" until it is won that day, then that day's best stars and
the days won. A day SHALL keep its best stars; the first win of a day SHALL count one more day won
(the daily record), shown on the result card.

After the 100 levels and Endless there was nothing to come back for each day.

#### Scenario: today's level
- **WHEN** the daily level of a day is generated twice and the next day's once **THEN** the first two match and the third differs; every one of 14 days has a boss and is won by the best choices; made ahead it is the same
- **WHEN** a day is lost, won with 2 stars, then with 1, and the next day won **THEN** the first day keeps 2 stars, and 2 days are won
- **WHEN** today's level is not won yet, then won with 2 stars on the 6th day won **THEN** the line under the button reads "new today!", then "today 2/3 · 6 days"
- **WHEN** a daily line drawn for one day is checked on the next **THEN** it is stale, and the line redrawn for the new day offers its level (the menu's resume and 30 s check that call this are not covered by a test)
- *Verifies:* `test_the_daily_level_is_the_same_all_day_and_winnable`, `test_the_daily_line_is_redone_when_the_day_changes`,
  `test_the_daily_level_keeps_its_stars_and_counts_days_won`, `test_the_menu_lines_say_how_to_open_endless_and_todays_daily`

### Requirement: The daily level keeps a streak and can be sent

Winning the daily level on days in a row SHALL count a streak, shown from two days on, under the
menu's button and on the result; it stands until a day ends without a win. A save from before the
streak SHALL start with one day when it won the last one it played. A win on a day no later than the
last one won (the phone's clock went back) SHALL change neither the streak nor the days won. A won daily level's card SHALL
send the result as text: the day, the stars, the soldiers, the streak and the game's page on Play.

#### Scenario: days in a row
- **WHEN** a released save that won day 100 loses and then wins day 101 **THEN** the streak goes 1, 1, 2, and a replay adds nothing
- **WHEN** day 102 goes by without a win **THEN** the streak is over, and the next win starts at one
- **WHEN** a daily level is won **THEN** it can be sent; a lost one, or a rank's level, cannot
- **WHEN** the clock goes back and days already behind are won again **THEN** the streak and the days won stay, and the next new day goes on
- *Verifies:* `test_a_clock_that_goes_back_changes_no_streak_and_counts_no_win_twice`, `test_days_in_a_row_count_and_a_released_save_starts_with_one`,
  `test_the_daily_is_shared_as_text_and_its_line_tells_the_streak`, `test_only_a_won_daily_can_be_sent`

### Requirement: Practice draws the operations the player picks

The Practice card SHALL ask what to practise beside adding and taking away (×÷, percentages, or
both) and how the numbers are written (plain, as small sums, or as powers, roots and equations), and
remember it. Its levels SHALL follow one another as the endless run's do, hold only those operations,
at least a third of the gates the ones asked for, and be winnable by the best choices. A lost level
SHALL be tried again. Practice SHALL keep no stars and no record, each go SHALL draw its own levels, and
no other mode's level SHALL change.

Adding and taking away are always there: two gates that only multiply are compared at a glance, with
no sum to do.

#### Scenario: a go of practice
- **WHEN** each of the nine choices is generated at levels 1, 5 and 24 **THEN** every gate is one of those operations, written as asked, and the best choices win
- **WHEN** a level is won, and the next lost **THEN** Next leads on, Again tries the lost one, no star is kept, and the next go has other levels
- *Verifies:* `test_practice_draws_only_what_is_asked_and_can_be_won`, `test_a_practice_go_is_its_own_and_keeps_no_stars`,
  `test_the_practice_choice_is_remembered`
