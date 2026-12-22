# Capability: race

Today's round is three holes drawn from the date, the same for everybody. The first finished
round of the day is the official time; its code (time, strokes and ghost per hole) goes to the
group's chat as a link, and friends' codes pasted back join the day's table and race on the hole
as ghosts. No server: a code is untrusted data and is checked before it is kept.

- **Source:** `engine/minigolf/game/daily.gd`, `engine/minigolf/game/share_code.gd`,
  `engine/minigolf/game/ghost.gd`, `engine/minigolf/game/progress.gd`, `engine/minigolf/game/twist.gd`,
  `engine/minigolf/game/cosmetics.gd`, `engine/minigolf/game/held_links.gd`, `engine/minigolf/main.gd`
- **Verified by:** `engine/minigolf/tests/` (`test_score`, `test_share_code`, `test_progress`, `test_twist`, `test_cosmetics`, `test_screens`, `test_held_links`, `test_android_export`),
  `engine/core/tests/test_android.gd`

---

### Requirement: Today's round is the same for everybody

The round of a day SHALL be three different holes drawn by `hash("minigolf-daily-<day>")` over
every hole, in course order; known days are pinned, since players on different versions must get
the same round. A game left open past midnight SHALL move to the new day and its twist when the
menu, the round's card or a friend's code next comes up, or when it is brought back; a round
already under way, or its result still on screen, SHALL end and be shared under its own day.

#### Scenario: the round from the date
- **WHEN** 2 and 3 December 2026 are drawn **THEN** they give the pinned rounds
- **WHEN** sixty days are drawn **THEN** each is three different holes in course order
- *Verifies:* `test_todays_round_is_the_same_for_everybody_and_pinned`,
  `test_a_round_is_three_different_holes_in_course_order`

#### Scenario: a game left open overnight
- **WHEN** the clock passes midnight with no round under way **THEN** the game plays the new day; **WHEN** a round of the day before is on **THEN** it keeps that day
- **WHEN** a round's card drawn before midnight is played after it **THEN** the card is drawn again with the new day's round and twist
- *Verifies:* `test_the_day_moves_on_unless_a_round_of_the_kept_day_is_on`, `test_a_round_card_drawn_on_another_day_is_stale`
  (the rules; their wiring in main.gd is checked by hand)

### Requirement: A code carries a run and nothing else gets in

A code SHALL hold the day, the player's id, name (12 characters), avatar and ball colour, and per
hole the time, strokes and ghost (the ball ten times a second from the first putt, to 5 cm, the first two minutes: past that the ghost rests where it was and leaves two seconds later), deflated in URL-safe
base64 after "PD1". Decoding SHALL refuse a code longer than 12,000 characters, one whose
inflated size is not what it says or above 32 KB, one cut short, tampered or with bytes left
over, and any field out of range (avatar, ball, holes, a time of 0 or over ten minutes, strokes
of 0 or over 99, a ghost off its hole, longer than its time or with no sample, a challenge with a
twist). Names SHALL be cleaned to printable characters, without bidi or zero-width controls.
Every code in a pasted chat SHALL be found, each once.

#### Scenario: round trip and size
- **WHEN** a round is encoded and decoded **THEN** day, id, name, avatar, ball and every hole's time and strokes come back, and every ghost point within 5 cm
- **WHEN** three 25-second holes are encoded **THEN** the code is under 4,000 characters
- **WHEN** a hole took over ten minutes or 99 strokes **THEN** the game's own code keeps it at the limit and reads back, a round's and a challenge's alike
- **WHEN** a hole takes longer than two minutes **THEN** its ghost keeps the first 1,200 samples, rests at the last and the code reads back
- **WHEN** a run has a fall **THEN** its ghost is as long as its clock, penalty included, and its code is one a released game reads; a player who falls sees the ghosts two seconds further on
- **WHEN** a player waits five seconds before the first putt **THEN** the ghost starts at the tee as the ball is struck, plays from 0 on the clock, and the code is good
- *Verifies:* `test_a_ghost_waits_the_penalty_of_a_fall_and_released_games_still_read_it`,
  `test_a_fall_puts_the_player_two_seconds_behind_the_best_run`, `test_a_ghost_starts_with_the_first_shot`, `test_a_ghost_keeps_two_minutes_and_rests_at_its_last_sample`, `test_a_code_carries_the_whole_run`, `test_a_ghost_comes_back_within_five_centimetres`,
  `test_a_day_of_long_holes_still_fits_a_chat_link`, `test_a_run_over_ten_minutes_reads_back_at_the_limit`

#### Scenario: hostile codes
- **WHEN** a code is cut short, has a character changed, carries foreign characters or another prefix **THEN** it is refused
- **WHEN** a code is longer than the limit, or inflates to far more than it says **THEN** it is refused
- **WHEN** an avatar, a time, the strokes or a ghost is out of range **THEN** the code is refused
- **WHEN** a name has control characters or is too long **THEN** it is cleaned and cut
- **WHEN** a name carries bidi, zero-width or C1 controls **THEN** they are dropped, and accents and emoji (joined ones too) stay
- **WHEN** a chat holds two codes, one twice **THEN** both are found once
- **WHEN** a code with a true checksum has a byte left over, an unknown version, an empty or overlong name, a colour or pattern the game lacks, no holes or four, a hole the game lacks, a time over ten minutes, 100 strokes, a ghost over 1,200 samples or a size other than the one it states **THEN** it is refused
- **WHEN** such a code is cut anywhere from its 12th byte on (shorter is refused by its stated size) **THEN** it is refused
- *Verifies:* `test_cut_short_or_tampered_codes_are_refused`, `test_oversized_codes_and_inflation_bombs_are_refused`,
  `test_codes_out_of_range_are_refused`, `test_names_are_cleaned_and_cut`, `test_names_lose_bidi_and_zero_width_controls`, `test_every_code_is_found_in_a_pasted_chat`,
  `test_well_formed_codes_with_a_bad_field_are_refused`, `test_a_code_cut_anywhere_is_refused_even_with_a_true_checksum`

### Requirement: Format 2 carries what a code is

A version 2 code SHALL also hold the player's trail and flag, the kind (the day's round, or a
challenge on one hole) and the day's twist, each refused when the game does not know it; a
challenge SHALL hold exactly one hole. Version 1 codes SHALL still decode, read as a day's round
with no twist and no cosmetics.

#### Scenario: versions and kinds
- **WHEN** a version 2 code is encoded and decoded **THEN** trail, flag, twist and kind come back
- **WHEN** a code written by version 1 is decoded **THEN** it is a day's round with every extra at 0
- **WHEN** a trail, flag, twist or kind is unknown, or a challenge holds three holes **THEN** the code is refused
- **WHEN** a challenge carries a twist, or a ghost holds no sample **THEN** the code is refused
- *Verifies:* `test_a_version_2_code_carries_kind_twist_and_cosmetics`, `test_a_version_1_code_still_decodes`,
  `test_unknown_kinds_twists_and_cosmetics_are_refused`, `test_a_challenge_with_a_twist_or_a_ghost_of_no_samples_is_refused`

### Requirement: Challenges on any hole

After a course hole the player SHALL be able to send it as a challenge: its time, strokes and
ghost. A friend's challenge, opened from its link or pasted, SHALL start that hole against the
ghost after a card with the friend's face, the time to beat, the hole and its course, and how to
shoot; the HUD keeps the time to beat. It SHALL end on who won with both times, and offer to send
one's own time back. A challenge SHALL
never join the day's table nor change the courses' progress; the player's own challenge is not
played against. "Reply" is offered after a win or a tie; after a loss the card shows the gap and
"Again" leads.

#### Scenario: a challenge
- **WHEN** a challenge code is received **THEN** it holds its one hole and the day's table refuses it
- **WHEN** a hole is finished in a challenge, Normal, Hole in one or local play **THEN** no course best changes
- *Verifies:* `test_a_challenge_carries_one_hole_and_never_joins_the_table`, `test_only_a_course_hole_or_a_round_that_counts_sets_a_best`

#### Scenario: the challenge's end
- **WHEN** the friend's time is beaten **THEN** the card offers "Reply"; **WHEN** the player is slower **THEN** it shows the gap, offers no "Reply" and "Again" leads
- **WHEN** the times are equal **THEN** the card says it is a tie and "Reply" leads
- *Verifies:* `test_a_won_challenge_offers_reply_and_a_lost_one_leads_with_again`, `test_a_tied_challenge_offers_reply`

### Requirement: Links open the game

Sending SHALL go through Android's share sheet, and through the clipboard where there is none. The
game SHALL answer the shared `https://jorgelillo7.github.io/g/#<code>` (a verified App Link) and
`puttdash://g/<code>` (the `/g/` page's "Open in the game"), at start and when
brought back, acting on each opening once; tapping the same link again opens it again. A link
opened while a hole is being played, or between pass-and-play turns, SHALL be kept, with a toast,
and acted on once the player leaves play, so the round is never thrown away; only the latest four
are kept, and a link too long to hold a code is dropped. A text is read for at most 32 codes in
its first 96,000 characters. Each link SHALL be answered by one component of the app, so it opens
the game straight away and never Android's "Open with" chooser.

#### Scenario: one target per link
- **WHEN** the game is exported **THEN** both links are declared on one activity alias of Godot's activity, and none through the hook Godot copies onto two components
- *Verifies:* `test_links_go_on_one_alias_and_never_through_the_activity_hook` (on the built APK or bundle: scripts/check_link_targets.py, run by every engine export; on the phone: the smoke test fails unless each link lands on the game, once)

#### Scenario: an opened link
- **WHEN** the game runs off Android **THEN** there is no link and nothing is shared, so the clipboard is used
- *Verifies:* `test_off_android_there_is_no_link_and_nothing_is_shared` (on the phone: the game's smoke test opens a challenge link warm, again and cold)

#### Scenario: a link opened mid-hole
- **WHEN** a link comes in while a hole is on **THEN** it waits, and is acted on once when the player is done
- **WHEN** a link is too long, or more than four come in **THEN** the long one is dropped and the latest four are kept
- **WHEN** a text holds forty codes, or a code past its first 96,000 characters **THEN** only the first 32 are read, and nothing past that point
- *Verifies:* `test_a_link_opened_while_playing_waits_and_is_acted_on_once`, `test_an_overlong_link_is_dropped_and_only_the_latest_are_kept`,
  `test_a_hostile_text_is_read_only_so_far` (the hold's wiring in main.gd is checked by hand and by the smoke test)

### Requirement: The day's table

The first finished round of a day SHALL be kept as the official one; later rounds are practice.
A friend's code of today or yesterday's round SHALL join that day's table under the friend's id,
and its ghosts SHALL race on those holes, the eight fastest on each. A ghost SHALL be drawn on the
player's clock, falls included, and wait two seconds where its ball came back from each fall, so it
arrives at the time it stands for (a ghost from a version before this does not wait). It plays its path
as recorded, whatever the movers do now: it may roll through a closed windmill. A table SHALL hold 24 friends:
one more takes the slowest one's place, or is refused when it beats none of them. A text with a challenge
among day results SHALL add every result before the challenge starts. A code carrying the player's own id SHALL be refused
and SHALL never change the player's own results; codes of other days or rounds are refused.
Tables older than yesterday are tidied away. A player who has friends on today's table but has not played yet SHALL be
offered today's round there first. The menu SHALL show the days in a row today's round has been
finished, from two on, and before today's is played ask to keep them.

#### Scenario: receiving codes
- **WHEN** two rounds are kept on the same day **THEN** the first stays official
- **WHEN** two friends' codes are pasted **THEN** both are in the standings, fastest first, and both ghosts are on each hole
- **WHEN** the player's own code comes back **THEN** it is refused and the official run and table are untouched
- **WHEN** a code is three days old, of another round or empty **THEN** it is refused; yesterday's is kept
- **WHEN** a full table gets a run no faster than its slowest, a faster one and a friend already on it **THEN** the first is refused, the second replaces the slowest and the third changes that friend's row
- **WHEN** a message holds a result, a challenge and another result **THEN** both results are on the table and the challenge's card shows
- **WHEN** a day passes **THEN** the table from two days back is gone
- *Verifies:* `test_a_full_table_keeps_the_fastest_and_races_a_few_ghosts`,
  `test_a_message_with_a_challenge_still_adds_the_day_results_in_it`, `test_the_first_round_of_the_day_is_the_official_one`, `test_a_friends_code_joins_the_table_and_the_standings`,
  `test_a_received_code_never_replaces_the_players_own_results`, `test_codes_from_another_day_or_round_are_refused`,
  `test_old_tables_are_tidied_away`

#### Scenario: friends on the table before the player has played
- **WHEN** the menu is shown with three days in a row, today's round played or not **THEN** it says so, or asks to play to keep them; with one it says nothing
- **WHEN** the table has a friend and the player has not played today **THEN** it names the friend to beat and offers today's round; **WHEN** the player has played **THEN** it does not
- *Verifies:* `test_the_menu_shows_the_days_in_a_row`, `test_the_table_offers_todays_round_to_a_player_who_has_not_played`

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

### Requirement: Some days bring a twist

From 14 December 2026 (day 20801) each block of eight days SHALL hold four plain days and each
twist once (mirrored, icy, small cup, night), shuffled by `hash("minigolf-twists-<block>-<try>")`:
the first try that never gives the same twist two days running nor more than two twist days in a
row, across the block's edges too, and whose first twist ever is mirrored or night; known days are
pinned. A twist is part of the day: it SHALL be named on the menu, on the round's card before it
starts and on the HUD, and a friend's code SHALL carry its day's twist and be refused when it does
not match. Mirrored, icy and small-cup times SHALL earn no medals nor course bests (night only
changes the picture): the round's result and the shared message show the twist's tag or badge
instead of medals, and the card says "No medals or bests today"; the official round and the day's
table keep the times. Courses, Normal, Hole in one, local play and challenges are always played plain.

#### Scenario: the day's twist
- **WHEN** the days from 20801 are drawn **THEN** they give the pinned twists, and every block holds each twist once
- **WHEN** 120 blocks are drawn **THEN** no twist falls on two days running, no more than two twist days come in a row, and the first twist is mirrored or night
- **WHEN** a friend's code carries another twist than its day's **THEN** it is refused
- **WHEN** a twisted round is the player's official one **THEN** it stays on the table, but sets no course best
- **WHEN** an icy, small-cup or mirrored round is shared **THEN** the message has the twist's badge, not medals; a plain or night round has a medal per hole
- **WHEN** an icy, small-cup or mirrored round ends **THEN** its card says "No medals or bests today"; a plain or night one does not
- **WHEN** a challenge is sent on a twisted day **THEN** it carries no twist, decodes, and is played on the plain hole
- *Verifies:* `test_twists_are_drawn_from_the_date_and_pinned`, `test_the_twists_never_repeat_or_pile_up_and_open_gently`,
  `test_a_friends_code_must_be_of_the_days_twist`,
  `test_the_players_own_twisted_round_stays_on_the_table`, `test_a_twisted_time_never_stands_as_a_course_best`, `test_only_a_course_hole_or_a_round_that_counts_sets_a_best`,
  `test_a_twisted_round_is_shared_with_its_badge_not_medals`, `test_a_challenge_is_played_plain_on_a_twisted_day`,
  `test_a_round_on_a_day_that_earns_no_medals_says_so`

### Requirement: Codes carry the player's cosmetics

A code SHALL carry the ball as one byte, colour + 16 × pattern, so a plain ball keeps its format 1
id, plus the trail and flag; the format stays 2. Sending SHALL wear only what the player has
earned. A ghost whose ball flew off the island and came back SHALL still decode (a 20 m margin
round the hole).

#### Scenario: cosmetics in a code
- **WHEN** a code with a patterned ball, a trail and a flag is decoded **THEN** all three come back, and an unknown pattern is refused
- **WHEN** a round is shared **THEN** it wears the player's chosen and earned cosmetics
- **WHEN** a ghost leaves the hole's bounds in flight **THEN** the code still decodes
- **WHEN** full-power shots are played from every tee in eight directions, plain, mirrored and on ice **THEN** every ghost decodes
- *Verifies:* `test_a_code_carries_the_ball_pattern_trail_and_flag`, `test_a_shared_code_wears_the_players_cosmetics`,
  `test_a_ghost_that_flies_off_the_island_still_decodes`, `test_full_power_shots_from_every_tee_still_decode`
