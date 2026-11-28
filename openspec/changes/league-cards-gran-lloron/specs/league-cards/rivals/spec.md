# Delta: league-cards/rivals (new capability)

The league's seven, each run by the computer according to its TOC: the market habit that makes
it recognisable.

- **Source:** `engine/league-cards/game/` (`tocs.gd`, `chat.gd`)
- **Verified by:** `engine/league-cards/tests/`

## ADDED Requirements

### Requirement: Each TOC plays the market its own way

Each rival SHALL have one TOC, and its market turn and tactics SHALL follow that TOC's rule:

- **farmer**: early; buys the free star rising fastest, raises its clauses most rounds
- **hunter**: late; buys out the best star of the leader (the squad worth most at the start of
  the round) when it can pay; shields only its own best
- **speculator**: early; buys or sells almost every round, now and then one big buyout
- **patient**: almost never trades; shields every star
- **last-minute**: late only; targets the star the player just bought or shielded least
- **collector**: early; buys its favourite stars (deck data) when free or affordable, over
  their value, and never sells one
- **arsonist**: early; starts buyouts; after its buyout the others are more likely to buy out
  in that round's late moment

The habits are the joke the league recognises, and the only thing that makes one rival play
differently from another.

#### Scenario: habits over 200 tournaments
- **WHEN** the rivals' market logs of 200 tournaments are counted **THEN** the farmer's signings come earlier than anyone's, the hunter's buyouts target the leader more than any other, the speculator trades the most, the patient one the least, the last-minute one never acts early, the collector holds its favourites more than anyone holds any star, and late buyouts by others are more frequent in rounds where the arsonist bought out early
- *Verifies:* `test_the_farmer_buys_rising_stars_early`, `test_the_hunter_goes_for_the_leaders_best_star`,
  `test_the_speculator_trades_almost_every_round`, `test_the_patient_one_almost_never_trades`,
  `test_the_last_minute_one_acts_only_late`, `test_the_collector_keeps_its_favourites`,
  `test_the_arsonists_buyout_sets_off_others`

### Requirement: No TOC dominates

With the eighth seat played by the careful strategy, over 200 tournaments, no TOC SHALL win
more than a quarter.

#### Scenario: balance between rivals
- **WHEN** 200 tournaments are played by the seven TOCs and the careful strategy **THEN** no TOC wins more than 50
- *Verifies:* `test_no_toc_dominates`

### Requirement: The chat tells the round, and does not repeat until it runs out

After each round the group chat, after the reporter's chronicle, SHALL carry the round's buyouts
and the rivals' lines, chosen by
their TOC and the round's result; a line SHALL not repeat within a tournament until its pool is
used up, and placeholders `{rival}`, `{star}`, `{victim}` and `{round}` SHALL be
filled.

#### Scenario: chat
- **WHEN** two rounds' chats are generated from a pool of four lines for 20 seeds **THEN** the four lines appear once across them, with the placeholders replaced
- **WHEN** a rival buys out a star of the player **THEN** that round's chat names the rival and the star
- *Verifies:* `test_chat_lines_do_not_repeat_and_placeholders_are_filled`,
  `test_a_buyout_is_told_in_the_chat`
