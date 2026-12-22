# Capability: cup

- **Source:** `engine/league-cards/game/cup.gd`, `engine/league-cards/penalties.gd` (the end of a match)
- **Verified by:** `engine/league-cards/tests/test_penalties.gd`, `engine/league-cards/tests/test_screens.gd`

---

### Requirement: A tournament from scratch, a pack per match, a retry after a loss

A tournament SHALL put the player's manager with the other seven seats (El Invitado filling the
eighth) in a random knockout: quarter-finals, semi-final, final. The player SHALL start with the
youth team and their manager's legend card. Before each match a pack SHALL offer three different
options, never a youth card nor one that would change no number of the team (a card at the top
level or that no longer grows, a training that raises nobody): a card, or training that levels the shooters or the keeper; the
player keeps one. A lost match SHALL be retried with the same team as a new shootout. Winning the
final SHALL make the player champion; nothing SHALL carry over to the next tournament. The chart
SHALL be able to preview what a card would bring without keeping it.

Simple to pick up and worth coming back to: one choice per match, and a loss never throws the
run away.

#### Scenario: a run
- **WHEN** a tournament starts **THEN** there are eight teams and the player has the youth team and their legend
- **WHEN** a pack is opened **THEN** it shows three different options and no youth card
- **WHEN** the team already has a card at the top level, or one a level more would not change **THEN** no pack offers it
- **WHEN** a training is kept **THEN** only the cards a level more changes go up
- **WHEN** the player keeps a card or a training **THEN** the team has that card, or its shooters or keeper go up a level
- **WHEN** the player loses a match **THEN** the retry keeps the team and plays a different shootout
- **WHEN** the player wins three matches **THEN** they are champion
- **WHEN** a card is marked in the pack **THEN** the chart shows the gain and the team is unchanged
- *Verifies:* `test_cup_starts_with_eight_the_youth_team_and_your_legend`,
  `test_cup_pack_offers_three_different_options_and_never_the_youth_cards`,
  `test_cup_pack_never_offers_a_card_already_at_the_top_level`,
  `test_no_pack_offers_what_would_change_no_number`, `test_a_training_raises_only_the_cards_that_grow`,
  `test_cup_take_keeps_one_card_or_trains_the_team`,
  `test_cup_a_retry_keeps_the_team_and_plays_a_new_shootout`,
  `test_cup_three_wins_make_the_champion`, `test_cup_preview_shows_a_card_without_keeping_it`

### Requirement: The tournament is kept between launches

The seat, the tournament under way and the cups won SHALL be kept between launches and read back
exactly, so the next pack is the one it would have been. The manager picked in the 2.x card game
SHALL carry over when no seat is saved; nothing else from 2.x does, and an unreadable save SHALL
start afresh. Winning the final SHALL add a cup and end the tournament; the next one SHALL start
from the youth team and the legend. Giving up after a loss SHALL end the tournament. A tournament
shootout SHALL be saved as on when it starts and settled at its deciding kick; one still on when the
app closed SHALL count as a lost try on the next launch, changing only that shootout's seed, and the
home and bracket SHALL say so once. A save without the flag SHALL read as no shootout on.

#### Scenario: keeping the run
- **WHEN** the game is relaunched mid-tournament **THEN** the run reads back and the next pack is the same
- **WHEN** a 2.x player opens 3.0 for the first time **THEN** their manager is picked and nothing else carries over
- **WHEN** the player wins the final **THEN** the cups go up by one and the next tournament starts from the youth team
- **WHEN** the player gives up after a loss **THEN** the tournament ends and the home shows
- **WHEN** the app is closed mid-shootout and opened again **THEN** one try is spent, the rival, pack and other matches stay, and only the retried shootout changes
- **WHEN** an older save has no flag **THEN** nothing is spent
- **WHEN** a shootout is won, lost or left **THEN** the flag is cleared; the deciding kick settles and saves the result before the end screen
- **WHEN** a try was spent by closing the app **THEN** the home and the bracket say why, on a dark panel, until the next shootout of any kind
- *Verifies:* `test_a_saved_run_reads_back_with_the_same_pack`,
  `test_the_2x_manager_carries_over_and_nothing_else_does`,
  `test_winning_the_final_adds_a_cup_and_the_next_tournament_starts_from_scratch`,
  `test_giving_up_ends_the_tournament`,
  `test_a_shootout_cut_short_by_closing_the_app_costs_one_try_and_changes_only_that_shootout`,
  `test_a_save_without_the_flag_reads_as_no_shootout_on`, `test_a_won_or_lost_shootout_clears_the_flag`,
  `test_a_tournament_shootout_is_flagged_while_on_and_leaving_clears_it`,
  `test_the_deciding_kick_settles_the_result_before_the_end_screen`,
  `test_a_try_spent_by_closing_the_app_is_explained_once`,
  `test_a_two_player_game_is_also_the_next_shootout_for_the_notice`
