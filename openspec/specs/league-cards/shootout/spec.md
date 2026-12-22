# Capability: shootout

- **Source:** `engine/league-cards/game/shootout.gd`
- **Verified by:** `engine/league-cards/tests/test_penalties.gd`

---

### Requirement: A kick is decided by the aim, the dive and the cards

A shot aimed outside the goal SHALL miss. A keeper diving to the wrong side SHALL let any shot
on target in; a keeper who stays SHALL save a shot down the middle; a low shot to the side the
keeper dives SHALL be saved, while a top corner SHALL beat an ordinary keeper even when he
guesses right. A shooter with better aim SHALL land nearer where the player aimed, at every point
of aim from 1 to 6.

The player must be able to read why a kick went in or not: where they aimed and where the
keeper went decide it, and the cards only tip it.

#### Scenario: kicks
- **WHEN** a shot is aimed outside the posts **THEN** it misses
- **WHEN** the keeper dives the other way **THEN** a shot on target goes in
- **WHEN** the keeper stays **THEN** a shot down the middle is saved
- **WHEN** a low shot goes to the side the keeper dives **THEN** it is saved
- **WHEN** a top-corner shot meets an ordinary keeper who guessed right **THEN** it goes in
- **WHEN** two shooters aim at the same spot **THEN** the one with better aim lands nearer, aim 6 nearer than aim 5
- *Verifies:* `test_aiming_outside_the_goal_misses`,
  `test_a_dive_to_the_wrong_side_lets_any_shot_on_target_in`,
  `test_a_keeper_who_stays_saves_down_the_middle`,
  `test_a_low_shot_to_the_side_the_keeper_dives_is_saved`,
  `test_a_top_corner_beats_an_ordinary_keeper_who_guesses_right`,
  `test_better_aim_lands_nearer_the_target`, `test_every_point_of_aim_lands_nearer_than_the_one_below`

### Requirement: Real shootout rules

A shootout SHALL be five kicks each, over as soon as one side cannot be caught, then sudden
death with no limit, so every shootout has a winner. Each shooter SHALL kick once per round of five. The same seed SHALL give the same
shootout. A manager's trick SHALL repeat one missed kick per shootout.

#### Scenario: rules
- **WHEN** one side leads by more than the other has kicks left **THEN** the shootout ends there
- **WHEN** it is level after five each **THEN** it goes on one kick each until a round is won
- **WHEN** it is still level after many sudden-death pairs **THEN** it goes on; it never ends in a draw
- **WHEN** five kicks are taken **THEN** each of the five shooters took one
- **WHEN** a shootout is played twice from the same seed **THEN** it plays the same
- **WHEN** a side with the reglamento trick misses twice **THEN** only the first miss is retaken
- *Verifies:* `test_five_kicks_each_then_sudden_death_and_it_stops_once_decided`,
  `test_sudden_death_goes_on_until_a_pair_is_won`,
  `test_each_shooter_kicks_once_per_round_of_five`, `test_the_same_seed_gives_the_same_shootout`,
  `test_the_reglamento_repeats_one_miss_a_shootout`

### Requirement: Hints about the rival

A keeper card's trick SHALL be able to tell the side of the rival's shot. The rival's keeper
SHALL learn the player's favourite side over a shootout. The hint SHALL read the keeper of the
side that is keeping, the AI or a second player. Where the rival's keeper dives SHALL be drawn for
the shooter who takes the kick, so what one shooter is told about it is worth nothing to another.

#### Scenario: hints
- **WHEN** the keeper has the trick that reads the shot **THEN** the hint names its side every time
- **WHEN** the player shoots to the same side again and again **THEN** the rival keeper leans that way
- **WHEN** one shooter is told the keeper's dive and another takes the kick **THEN** the dive agrees with what was told no more often than chance
- **WHEN** the second side keeps **THEN** the hint reads that side's keeper
- *Verifies:* `test_info_always_tells_the_side_of_the_rival_shot`,
  `test_the_dive_belongs_to_the_shooter_who_takes_the_kick`,
  `test_a_keeper_learns_the_players_favourite_side`, `test_hint_reads_the_keeping_side`
