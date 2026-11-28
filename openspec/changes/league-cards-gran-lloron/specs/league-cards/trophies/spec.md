# Delta: league-cards/trophies

- **Source:** `engine/league-cards/game/progress.gd`, `engine/league-cards/game/legacy.gd`
- **Verified by:** `engine/league-cards/tests/`

## REMOVED Requirements

### Requirement: Achievements unlock once, from choices, gambles or the end
**Reason:** no cards to choose or gamble on; replaced by the requirement below.

## ADDED Requirements

### Requirement: Achievements and endings unlock once, from the market, the arena or the end

An achievement tied to an action, the arena or a rival (buy out a hunter's star, win an asalto
with one unit standing, beat your own character) SHALL unlock after its count, be reported as
just unlocked once, and stay unlocked. At the end of a tournament the built-in achievements
(reach the final, champion, champion without the fichaje estelar) SHALL unlock and be saved, and
the tournament SHALL be recorded once in the history with its ending marked as seen. The history
SHALL keep the last 30, newest first. An ending not yet seen SHALL show locked (🔒, "???").

The endings SHALL be: champion, runner-up, semi-finalist, repesca winner, out in the repesca
semi, el Gran Llorón, bankrupt champion, and beaten in the final by each TOC.

#### Scenario: unlocking
- **WHEN** an achievement of count 2 gets one qualifying move, then a second, then a third **THEN** it is unlocked only after the second and reported only then
- **WHEN** a tournament is played to its end and saved at each step **THEN** the built-in achievements are unlocked, one tournament is recorded, and the ending is marked as seen
- **WHEN** 31 tournaments are played **THEN** all count and the history keeps the last 30, newest first
- **WHEN** one ending has been seen and another has not **THEN** the trophies screen lists the first and keeps the second locked
- *Verifies:* `test_an_achievement_unlocks_after_its_count_once`,
  `test_the_end_unlocks_the_built_in_achievements_once`,
  `test_the_history_keeps_the_last_30_newest_first`, `test_an_ending_stays_locked_until_seen`

### Requirement: A 1.x player keeps their record

If the spike of `design.md` § 11 shows the 1.x save can be read: reading it SHALL keep seasons
played, titles, best position, the history, the endings seen and the achievements unlocked, shown
as a "Clásico" group, and SHALL drop a season under way, saying so once on the home. A 1.x file
that cannot be read SHALL be left untouched.

The app is live: an update must never wipe what a player collected.

#### Scenario: migration
- **WHEN** a 1.x save (a fixture copied from a real 1.8 install) is read **THEN** the record and trophies are kept, the season under way is dropped, and the notice shows once
- **WHEN** the 1.x file is corrupt **THEN** it is not changed and the game starts with an empty record
- *Verifies:* `test_a_1x_save_keeps_its_record_and_drops_the_season`,
  `test_an_unreadable_1x_save_is_left_alone`
