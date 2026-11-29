# Delta: league-cards/trophies

- **Source:** `engine/league-cards/game/progress.gd`
- **Verified by:** `engine/league-cards/tests/`

## REMOVED Requirements

### Requirement: Achievements unlock once, from choices, gambles or the end
**Reason:** no cards to choose or gamble on; replaced by divisions, records against each friend
and endings below.

## ADDED Requirements

### Requirement: Divisions, records against friends and endings

A title SHALL move the player up one of five divisions (Tercera to Champions) and the Gran Llorón
SHALL move them down one, never below Tercera. Every tournament SHALL record its ending as seen,
the final won against which friend, and who knocked the player out; the nemesis SHALL be the
friend who knocked them out most. The jornada's table SHALL keep only this week's codes.

Progress the player sees is the reason to come back, with no currencies or timers.

#### Scenario: progress
- **WHEN** the player wins a title, then is el Gran Llorón twice **THEN** they go up to Segunda B, then back to Tercera and stay there
- **WHEN** Fabio knocked the player out twice and Javi once **THEN** the nemesis is Fabio, twice
- **WHEN** a code of a new week is added **THEN** last week's codes are gone
- *Verifies:* `test_a_title_climbs_a_division_and_the_gran_lloron_drops_one`,
  `test_the_nemesis_is_who_knocked_you_out_most`, `test_a_new_week_starts_an_empty_table`

### Requirement: A 1.x player keeps their record

Reading the 1.x save (`design.md` § 11) SHALL keep seasons played, titles and the endings seen,
and SHALL drop a season under way, saying so once on the home. A 1.x file that cannot be read
SHALL be left untouched.

The app is live: an update must never wipe what a player collected. Not built in the prototype;
it is part of the release task.

#### Scenario: migration
- **WHEN** a 1.x save (a fixture copied from a real 1.8 install) is read **THEN** the record is kept, the season under way is dropped, and the notice shows once
- **WHEN** the 1.x file is corrupt **THEN** it is not changed and the game starts with an empty record
- *Verifies:* `test_a_1x_save_keeps_its_record_and_drops_the_season`,
  `test_an_unreadable_1x_save_is_left_alone`
