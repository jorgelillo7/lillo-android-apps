# Capability: cards

- **Source:** `engine/league-cards/game/pen_progress.gd`, `engine/league-cards/game/pen_cards.gd`,
  `engine/league-cards/game/shootout.gd` (tricks)
- **Verified by:** `engine/league-cards/tests/test_penalties.gd`

---

### Requirement: A side is its five best shooters and its best keeper

A repeated card SHALL level up, up to the cap: one more of each stat, up to 6, but for a stat its
trick makes useless (RubenTodoONada's aim, LilloGafe's power), which SHALL stay as it is. A side SHALL line up its five best shooters and
its best keeper. A rival side SHALL have five shooters and its manager's own legend. A side's
stats SHALL be the shooters' average power and aim and the keeper's reach and reflexes, which the
chart compares with the rival's.

#### Scenario: sides
- **WHEN** the player keeps a card they already have **THEN** it goes up a level, never past the cap
- **WHEN** RubenTodoONada or LilloGafe goes up a level **THEN** the stat his trick makes useless reads the same
- **WHEN** the team has more cards than places **THEN** the best five shooters and the best keeper play
- **WHEN** a rival side is drawn **THEN** it has five shooters and its own legend
- **WHEN** the stats of a side are read **THEN** power and aim are the shooters' averages and reach and reflexes the keeper's
- *Verifies:* `test_a_repeated_card_levels_up_to_the_cap`,
  `test_a_level_never_raises_a_stat_its_trick_makes_useless`,
  `test_the_lineup_is_the_five_best_shooters_and_the_best_keeper`,
  `test_a_rival_side_has_five_shooters_and_their_own_legend`,
  `test_side_stats_average_the_shooters_and_read_the_keeper`

### Requirement: The tricks of four legends, El Gato and El Bisonte do what their cards say

These tricks SHALL tip the kick the way their line on the card says (`pen_cards.gd` TRICKS),
read by `game/shootout.gd`: todo o nada aims perfectly but sometimes sends it over; the gafe
either trips the keeper (a shot on target goes in, one off target is just a miss) or slips; the 9:47 audio holds the AI keeper in the centre; lo ve
clarísimo reaches higher when the keeper's side is behind; the adivino senses the shot's side
some of the time, never the wrong one; the pillo sees where the AI keeper will go on his own kick,
always true and said in words, and choosing another shooter brings the keeper back to the middle.

#### Scenario: tricks
- **WHEN** RubenTodoONada shoots **THEN** the ball goes exactly where aimed, or about one time in five over the bar
- **WHEN** LilloGafe shoots on target **THEN** either the keeper trips and it goes in, or he slips and it goes over; off target the line never tells of a tripping keeper
- **WHEN** ManuPodcast shoots against the AI **THEN** the keeper stays in the centre far more often
- **WHEN** NostraJavi keeps and his side is behind **THEN** he saves shots he would not save level
- **WHEN** El Bisonte is chosen against the AI **THEN** the help line says where the keeper will go and he steps that way; with another card chosen he is back in the middle
- **WHEN** the last card left, chosen by itself, is El Bisonte, or with two players one that only works against the machine **THEN** its line is on screen as if it had been tapped
- **WHEN** El Gato keeps **THEN** the hint names the shot's side some of the time and never the other side
- *Verifies:* `test_todo_o_nada_shoots_exactly_where_aimed_or_into_the_clouds`,
  `test_the_gafe_either_trips_the_keeper_or_slips`, `test_the_audio_keeps_the_rival_keeper_in_the_centre`,
  `test_lo_ve_clarisimo_reaches_higher_when_his_side_is_behind`,
  `test_the_pillo_is_told_where_the_keeper_goes_and_another_card_brings_him_back`,
  `test_the_last_card_left_says_its_own_line_though_nobody_tapped_it`,
  `test_the_adivino_names_the_right_side_or_nothing`

### Requirement: Names follow one style

Each manager SHALL be one PascalCase word (ManuPodcast, ExcelLucen); the guest is El Invitado; a
legend card carries its manager's name; every other card is in Spanish title case, small words
(de, del, la, el, y) in lower case after the first. A save SHALL keep ids, never names, so a
renamed manager still loads.

#### Scenario: names
- **WHEN** every manager and card is read **THEN** each name follows its style
- **WHEN** a run is saved **THEN** it holds ids and no manager's name
- *Verifies:* `test_every_name_follows_its_style`, `test_a_saved_run_holds_ids_never_names`
