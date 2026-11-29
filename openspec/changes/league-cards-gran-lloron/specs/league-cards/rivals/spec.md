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
- **arsonist**: its buyout opens the veda (every manager buys out more readily that asalto)

The habits are the joke the league recognises, and the only thing that makes one rival play
differently from another.

#### Scenario: habits
- **WHEN** the patient one shops against a rival with an affordable star, over 30 seeds **THEN** it never buys out
- **WHEN** the hunter shops with a leader and another manager holding stars **THEN** every buyout is the leader's
- **WHEN** the collector can afford a favourite **THEN** it buys it out about a third of the time, even at the lowest skill
- **WHEN** the player has just bought one star and holds another **THEN** the last-minute one goes for the new one more than three times as often
- **WHEN** the speculator shops **THEN** it sells a unit
- **WHEN** the farmer holds a star with a low clause **THEN** it shields it
- **WHEN** the arsonist buys out a star **THEN** the veda opens
- *Verifies:* `test_the_patient_one_never_buys_out`, `test_the_hunter_goes_only_for_the_leader`,
  `test_the_collector_pays_anything_for_his_favourites`,
  `test_the_last_minute_one_prefers_what_you_just_touched`,
  `test_the_speculator_sells_every_shop`, `test_the_farmer_shields_his_stars`,
  `test_the_arsonists_buyouts_open_the_veda`

### Requirement: Each seat has a power, whoever sits there

Each of the eight seats SHALL have a power from its deck character, shown at "¿Quién eres?", the
draw and the plates, and it SHALL hold for whoever sits there, the player included. A power's
boost SHALL apply to the squads as they play an asalto, never to the managers' squads, and every
draw SHALL come from its own stream.

- **ManuPodcast**: his rival's shop has one card fewer.
- **LlorosFabio**: before each asalto, the strongest unit of the rival goes partying (−30%) about
  70% of the time; otherwise his own does.
- **excelLucen**: each asalto, his biggest field type gets +20% in both teams.
- **pabloChanchus**: +4 M every shop; about one asalto in five, one of his bought units sits out.
- **rubenTodoONada**: a coin each duel, TODO (+15%) or NADA (−12% and 8 M more each asalto).
- **Nostrajavi**: −5% when he is the favourite, +15% when he is the underdog.
- **lillogafe**: each star he buys out is injured for the coming asalto or fired up (+50%) for
  the rest of the duel, half and half.
- **El Invitado**: +1 M every shop.

#### Scenario: powers
- **WHEN** a seat is listed **THEN** it has a power with a good side
- **WHEN** a unit is fired up **THEN** its hit points and attack grow by the same factor
- **WHEN** the player sits as Pablo, or as the guest **THEN** the shop opens with that seat's bonus
- **WHEN** the player's rival is Manu **THEN** the player's shop has four cards; otherwise five
- **WHEN** Fabio plays 100 asaltos **THEN** exactly one unit, on one side, goes partying each time, the rival's between 55 and 85 times
- **WHEN** Lucen holds mostly wingers **THEN** wingers in both teams get the cup and nobody else
- **WHEN** Pablo plays 100 asaltos **THEN** at most one unit sits out each time, 8 to 35 in all, and his own squad is untouched
- **WHEN** Rubén's coin is tossed over 30 tournaments **THEN** both sides come up and his whole team plays at that factor
- **WHEN** Javi is much stronger than his rival **THEN** he plays at −5%; much weaker, at +15%
- **WHEN** the player sits as lillogafe and buys out a star, over 40 tournaments **THEN** it is either injured, and back for the next asalto, or fired up, about half and half; anyone else's buyout is plain
- *Verifies:* `test_every_seat_has_a_power`, `test_a_form_scales_a_units_strength`,
  `test_a_power_belongs_to_the_seat_whoever_sits_there`, `test_manus_rival_gets_four_cards`,
  `test_fabios_tip_off_is_usually_right`, `test_lucens_cup_lifts_one_type_for_both_teams`,
  `test_pablo_is_sometimes_sanctioned`, `test_rubens_coin_is_todo_or_nada`,
  `test_javi_plays_worse_as_favourite_and_better_as_underdog`,
  `test_a_gafe_buyout_either_injures_the_star_for_an_asalto_or_fires_it_up`, `test_anyone_elses_buyout_is_plain`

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
