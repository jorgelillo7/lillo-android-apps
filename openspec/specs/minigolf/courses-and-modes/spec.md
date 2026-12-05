# Capability: courses-and-modes

Three courses of six holes (Meadow, Coast, Sierra) with bronze, silver and gold times; Stroll
plays any hole without the clock; pass and play takes 2 to 4 players round the holes in turn.

- **Source:** `engine/minigolf/game/score.gd`, `engine/minigolf/game/progress.gd`,
  `engine/minigolf/game/party.gd`, `engine/minigolf/game/palette.gd`, `engine/minigolf/main.gd`
- **Verified by:** `engine/minigolf/tests/` (`test_score`, `test_progress`, `test_party`, `test_palette`)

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
Stroll, and rank the least first, ties in turn order.

#### Scenario: turns and the scorecard
- **WHEN** three players play two holes **THEN** turns go round each hole and the standings sort by total time
- **WHEN** five names are given in Stroll **THEN** four play and the fewest strokes rank first
- *Verifies:* `test_each_player_takes_the_hole_in_turn_then_the_next_hole`,
  `test_stroll_counts_strokes_and_a_party_has_at_most_four`

### Requirement: Colours carry no rule alone

The course stripes SHALL stay apart from each other and from the white rail, and sand, ice,
boost strips, the cup and every ball colour SHALL stand out from the fairway, under every kind of
colour vision, in the day and dusk looks.

#### Scenario: palette checks
- **WHEN** the palette is checked with LilloColours **THEN** every pair above is more than 12 ΔE apart
- *Verifies:* `test_course_stripes_stay_apart_from_each_other_and_the_rail`,
  `test_surfaces_and_the_ball_stand_out_from_the_fairway`
