# Capability: screens

- **Source:** `engine/league-cards/penalties.gd`, `engine/league-cards/view/penalty_view.gd`
- **Verified by:** `engine/league-cards/tests/test_screens.gd`

---

### Requirement: The Android back gesture steps back one screen

Back SHALL leave the game from the home and step up one screen from any other: the team and
the tournament's pack lead to the bracket; the bracket, the manager picker, a two-player pack and
the end of a shootout lead to the home. During a shootout back SHALL pause it under a question instead of throwing it away; back
again, or "SEGUIR JUGANDO", SHALL close the question and the shootout goes on. Leaving a
tournament shootout SHALL count as a lost try, so the retry is a different shootout and leaving
never previews the one to come; leaving a two-player shootout SHALL go home. A kick in flight
when the player leaves SHALL never land in the next shootout.

#### Scenario: back
- **WHEN** back is used on the home **THEN** the game closes
- **WHEN** back is used on the team, the pack, the bracket or the manager picker **THEN** the screen above it shows
- **WHEN** back is used during a shootout **THEN** it pauses under a question, and back again resumes it
- **WHEN** the player leaves a tournament shootout **THEN** the bracket shows and the try counts as lost
- **WHEN** the players leave a two-player shootout, even behind the curtain **THEN** the home shows and the curtain goes
- **WHEN** the player leaves during or just after a kick **THEN** the next shootout has only its own kicks
- *Verifies:* `test_back_on_the_home_leaves_the_game`, `test_back_steps_up_one_screen`,
  `test_back_in_a_shootout_asks_before_leaving_it`,
  `test_leaving_a_tournament_shootout_counts_as_a_lost_try`,
  `test_leaving_a_two_player_shootout_goes_home`, `test_leaving_mid_kick_leaves_nothing_behind`,
  `test_leaving_after_a_kick_drops_its_pending_turn`

### Requirement: Every screen follows a turn of the phone

A screen SHALL be laid out for the way the phone is held at every moment, not only when it was
built: a turn SHALL build the screen on show again for the new way round, keeping what the player
had marked on it.

#### Scenario: turn
- **WHEN** the phone turns on the home **THEN** it is laid out sideways at once
- **WHEN** the phone turns on the pack with a card marked **THEN** the pack is laid out again with that card still marked
- *Verifies:* `test_a_turn_of_the_phone_lays_the_screen_out_again`
