# Delta: league-cards/rivals (new capability)

The league's seven, each run by the computer according to its TOC: one visible rule for how it
plays the market, plus its real lines.

- **Source:** `engine/league-cards/game/` (`ai.gd`, `catalog.gd`, `tournament.gd`)
- **Verified by:** `engine/league-cards/tests/`

## ADDED Requirements

### Requirement: Each TOC shows one rule in play

Each rival SHALL have one TOC, announced at the draw with its rule, and its shop SHALL follow it:

- **farmer**: loves stars and shields every star it holds
- **hunter**: buys out only the leader's best star (the squad worth most)
- **speculator**: sells its weakest unit and rebuys every shop; never shields
- **patient**: never buys out; shields everything
- **last-minute**: shops after the player and goes for the star the player just bought or shielded
- **collector**: pays anything for its two favourite stars
- **arsonist**: its buyout opens the veda (every manager buys out more readily that asalto), and
  every star it buys out arrives injured and sits out until the next round

The habits are the joke the league recognises, and the only thing that makes one rival play
differently from another.

#### Scenario: habits
- **WHEN** the patient one shops against a rival with an affordable star, over 30 seeds **THEN** it never buys out
- **WHEN** the hunter shops with a leader and another manager holding stars **THEN** every buyout is the leader's
- **WHEN** the collector can afford a favourite **THEN** it buys it out about a third of the time, even at the lowest skill
- **WHEN** the player has just bought one star and holds another **THEN** the last-minute one goes for the new one more than three times as often
- **WHEN** the speculator shops **THEN** it sells a unit
- **WHEN** the farmer holds a star with a low clause **THEN** it shields it
- **WHEN** the arsonist buys out a star **THEN** the star is injured in its squad and the veda opens
- *Verifies:* `test_the_patient_one_never_buys_out`, `test_the_hunter_goes_only_for_the_leader`,
  `test_the_collector_pays_anything_for_his_favourites`,
  `test_the_last_minute_one_prefers_what_you_just_touched`,
  `test_the_speculator_sells_every_shop`, `test_the_farmer_shields_his_stars`,
  `test_lillogafes_buyouts_arrive_injured_and_open_the_veda`

### Requirement: The whole league keeps trading

Every rival SHALL keep its income and shop after being knocked out, and its buyouts SHALL reach
any manager, the player included.

#### Scenario: the league market
- **WHEN** a manager is out after the semis **THEN** its money or squad still changes in the next asalto
- *Verifies:* `test_the_whole_league_keeps_trading_after_being_knocked_out`

### Requirement: A real line is said once a tournament

Each rival's lines SHALL come from `deck-selection.md` by moment (draw, buyout, win, lose), and
a line SHALL be said at most once a tournament; when a rival runs out, the reporter speaks.

#### Scenario: lines
- **WHEN** a rival's only losing line has been said **THEN** asking again gives nothing
- *Verifies:* `test_a_line_is_said_once_a_tournament`
