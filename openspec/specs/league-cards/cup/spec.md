# Capability: cup

- **Source:** `engine/league-cards/game/cup.gd`
- **Verified by:** `engine/league-cards/tests/test_penalties.gd`

---

### Requirement: A tournament from scratch, a pack per match, a retry after a loss

A tournament SHALL put the player's manager with the other seven seats (El Invitado filling the
eighth) in a random knockout: quarter-finals, semi-final, final. The player SHALL start with the
youth team and their manager's legend card. Before each match a pack SHALL offer three different
options, never a youth card nor a card the team already has at the top level: a card, or training that levels the shooters or the keeper; the
player keeps one. A lost match SHALL be retried with the same team as a new shootout. Winning the
final SHALL make the player champion; nothing SHALL carry over to the next tournament. The chart
SHALL be able to preview what a card would bring without keeping it.

Simple to pick up and worth coming back to: one choice per match, and a loss never throws the
run away.

#### Scenario: a run
- **WHEN** a tournament starts **THEN** there are eight teams and the player has the youth team and their legend
- **WHEN** a pack is opened **THEN** it shows three different options and no youth card
- **WHEN** the team already has a card at the top level **THEN** no pack offers it
- **WHEN** the player keeps a card or a training **THEN** the team has that card, or its shooters or keeper go up a level
- **WHEN** the player loses a match **THEN** the retry keeps the team and plays a different shootout
- **WHEN** the player wins three matches **THEN** they are champion
- **WHEN** a card is marked in the pack **THEN** the chart shows the gain and the team is unchanged
- *Verifies:* `test_cup_starts_with_eight_the_youth_team_and_your_legend`,
  `test_cup_pack_offers_three_different_options_and_never_the_youth_cards`,
  `test_cup_pack_never_offers_a_card_already_at_the_top_level`,
  `test_cup_take_keeps_one_card_or_trains_the_team`,
  `test_cup_a_retry_keeps_the_team_and_plays_a_new_shootout`,
  `test_cup_three_wins_make_the_champion`, `test_cup_preview_shows_a_card_without_keeping_it`
