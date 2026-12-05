# Capability: cards

- **Source:** `engine/league-cards/game/pen_progress.gd`, `engine/league-cards/game/pen_cards.gd`
- **Verified by:** `engine/league-cards/tests/test_penalties.gd`

---

### Requirement: A side is its five best shooters and its best keeper

A repeated card SHALL level up, up to the cap. A side SHALL line up its five best shooters and
its best keeper. A rival side SHALL have five shooters and its manager's own legend. A side's
stats SHALL be the shooters' average power and aim and the keeper's reach and reflexes, which the
chart compares with the rival's.

#### Scenario: sides
- **WHEN** the player keeps a card they already have **THEN** it goes up a level, never past the cap
- **WHEN** the team has more cards than places **THEN** the best five shooters and the best keeper play
- **WHEN** a rival side is drawn **THEN** it has five shooters and its own legend
- **WHEN** the stats of a side are read **THEN** power and aim are the shooters' averages and reach and reflexes the keeper's
- *Verifies:* `test_a_repeated_card_levels_up_to_the_cap`,
  `test_the_lineup_is_the_five_best_shooters_and_the_best_keeper`,
  `test_a_rival_side_has_five_shooters_and_their_own_legend`,
  `test_side_stats_average_the_shooters_and_read_the_keeper`
