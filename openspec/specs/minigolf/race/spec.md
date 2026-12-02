# Capability: race

Today's round is three holes drawn from the date, the same for everybody. The first finished
round of the day is the official time; its code (time, strokes and ghost per hole) goes to the
group's chat as a link, and friends' codes pasted back join the day's table and race on the hole
as ghosts. No server: a code is untrusted data and is checked before it is kept.

- **Source:** `engine/minigolf/game/daily.gd`, `engine/minigolf/game/share_code.gd`,
  `engine/minigolf/game/ghost.gd`, `engine/minigolf/game/progress.gd`
- **Verified by:** `engine/minigolf/tests/` (`test_score`, `test_share_code`, `test_progress`)

---

### Requirement: Today's round is the same for everybody

The round of a day SHALL be three different holes drawn by `hash("minigolf-daily-<day>")` over
every hole, in course order; known days are pinned, since players on different versions must get
the same round.

#### Scenario: the round from the date
- **WHEN** 2 and 3 December 2026 are drawn **THEN** they give the pinned rounds
- **WHEN** sixty days are drawn **THEN** each is three different holes in course order
- *Verifies:* `test_todays_round_is_the_same_for_everybody_and_pinned`,
  `test_a_round_is_three_different_holes_in_course_order`

### Requirement: A code carries a run and nothing else gets in

A code SHALL hold the day, the player's id, name (12 characters), avatar and ball colour, and per
hole the time, strokes and ghost (the ball ten times a second, to 5 cm), deflated in URL-safe
base64 after "PD1". Decoding SHALL refuse a code longer than 12,000 characters, one whose
inflated size is not what it says or above 32 KB, one cut short, tampered or with bytes left
over, and any field out of range (avatar, ball, holes, a time of 0 or over ten minutes, strokes
of 0 or over 99, a ghost off its hole or longer than its time). Names SHALL be cleaned to
printable characters. Every code in a pasted chat SHALL be found, each once.

#### Scenario: round trip and size
- **WHEN** a round is encoded and decoded **THEN** day, id, name, avatar, ball and every hole's time and strokes come back, and every ghost point within 5 cm
- **WHEN** three 25-second holes are encoded **THEN** the code is under 4,000 characters
- *Verifies:* `test_a_code_carries_the_whole_run`, `test_a_ghost_comes_back_within_five_centimetres`,
  `test_a_day_of_long_holes_still_fits_a_chat_link`

#### Scenario: hostile codes
- **WHEN** a code is cut short, has a character changed, carries foreign characters or another prefix **THEN** it is refused
- **WHEN** a code is longer than the limit, or inflates to far more than it says **THEN** it is refused
- **WHEN** an avatar, a time, the strokes or a ghost is out of range **THEN** the code is refused
- **WHEN** a name has control characters or is too long **THEN** it is cleaned and cut
- **WHEN** a chat holds two codes, one twice **THEN** both are found once
- *Verifies:* `test_cut_short_or_tampered_codes_are_refused`, `test_oversized_codes_and_inflation_bombs_are_refused`,
  `test_codes_out_of_range_are_refused`, `test_names_are_cleaned_and_cut`, `test_every_code_is_found_in_a_pasted_chat`

### Requirement: The day's table

The first finished round of a day SHALL be kept as the official one; later rounds are practice.
A friend's code of today or yesterday's round SHALL join that day's table under the friend's id,
and its ghosts SHALL race on those holes. A code carrying the player's own id SHALL be refused
and SHALL never change the player's own results; codes of other days or rounds are refused.
Tables older than yesterday are tidied away.

#### Scenario: receiving codes
- **WHEN** two rounds are kept on the same day **THEN** the first stays official
- **WHEN** two friends' codes are pasted **THEN** both are in the standings, fastest first, and both ghosts are on each hole
- **WHEN** the player's own code comes back **THEN** it is refused and the official run and table are untouched
- **WHEN** a code is three days old, of another round or empty **THEN** it is refused; yesterday's is kept
- **WHEN** a day passes **THEN** the table from two days back is gone
- *Verifies:* `test_the_first_round_of_the_day_is_the_official_one`, `test_a_friends_code_joins_the_table_and_the_standings`,
  `test_a_received_code_never_replaces_the_players_own_results`, `test_codes_from_another_day_or_round_are_refused`,
  `test_old_tables_are_tidied_away`

### Requirement: The race clock

Every time SHALL read in the player's language with its unit, a decimal comma in Spanish ("1,8 s")
and a point in English ("1.8 s"), on the clock, the cards, the day's table and the shared message.
The clock SHALL sit inside its plate in dark ink, readable on it, and turn red only while a medal
is about to be lost, beating while it does. The HUD (clock, plate, hole name, strokes) SHALL grow
with a tall screen, stay inside the safe area and keep the hole's name clear of the back button.

#### Scenario: reading a time
- **WHEN** a time is shown in Spanish or English **THEN** it has the language's decimal mark and "s"
- **WHEN** the clock shows any time in either look **THEN** its digits stay inside the plate and read at 4.5:1 or more
- **WHEN** the clock nears the best medal still in reach **THEN** it warns; otherwise it does not
- **WHEN** the game is drawn on a small or a store-size phone upright, or a tablet either way **THEN** the plate sits in the safe area clear of the back button, its digits inside it, the longest hole name in either language clear of the back button, and a tall phone's clock is bigger
- *Verifies:* `test_times_read_with_a_comma_in_spanish_and_a_point_in_english`, `test_the_clock_digits_sit_inside_their_plate`,
  `test_the_clock_reads_against_its_plate`, `test_the_clock_warns_only_as_a_medal_is_about_to_slip`,
  `test_the_hud_scales_with_the_screen_and_stays_in_the_safe_area`
