# Delta: league-cards/tournament (new capability)

El Gran Llorón: you, an eighth manager, against the league's seven in a knockout drawn from the
seed; each round a market turn, then a duel in the arena.

- **Source:** `engine/league-cards/game/` (`bracket.gd`, `market.gd`, `arena.gd`, `reporter.gd`,
  `deck.gd`, `progress.gd`)
- **Verified by:** `engine/league-cards/tests/`

## ADDED Requirements

### Requirement: The deck is data, validated, and public

The deck SHALL have no problems. Validation SHALL report a rival with no TOC, a collector without
favourites, a star of an unknown team or with no role, a team without three stars, an action of
an unknown kind, a reporter who is also a rival, a situation without a chronicle, and an ending
key without a text.

A broken deck must fail in a test, not mid-tournament on a phone.

#### Scenario: validation
- **WHEN** the deck is validated **THEN** the list of problems is empty
- **WHEN** a rival has no TOC, a star names team "nobody" and an action kind "steal" **THEN** the problems include each of them
- **WHEN** the endings are listed **THEN** every key has a non-blank text
- *Verifies:* `test_the_deck_is_valid`, `test_problems_catch_broken_references`,
  `test_every_ending_has_a_text`

### Requirement: A knockout of eight with a repesca

A tournament SHALL draw eight managers into quarter-finals from its seed; winners SHALL go on to
the semi-finals and the final. The four quarter-final losers SHALL play the repesca (semi-finals
and final); the loser of the repesca final SHALL be el Gran Llorón. A duel SHALL be won by the
side that keeps a heart when the other has none.

Nobody is out after one duel, and el Gran Llorón is a single, real loser.

#### Scenario: bracket
- **WHEN** two tournaments use the same seed **THEN** the draw is the same; with different seeds it differs in some of 20 tries
- **WHEN** a tournament is played to its end **THEN** there is one champion, one Gran Llorón, and each manager played two or three duels
- **WHEN** the player loses the quarter-final and both repesca duels **THEN** the ending is el Gran Llorón
- *Verifies:* `test_the_draw_follows_the_seed`, `test_everyone_plays_two_or_three_duels`,
  `test_losing_the_repesca_final_is_el_gran_lloron`

### Requirement: Stars move only through the market, and a buyout cannot be refused

Each team SHALL have eight base units and three stars, each star with a value, a clause and a
role. A star SHALL change team only by a signing, a sale or a buyout. A buyout SHALL pay the
clause to the owner and move the star at once. A shield SHALL raise a clause and cost part of the
rise. Money SHALL never go below zero; a card the player cannot pay SHALL not be playable. Every
manager SHALL trade every round, in the bracket or out of it. The fichaje estelar SHALL sign the
best free star for nothing, once a tournament.

#### Scenario: market
- **WHEN** the player buys out a rival's star **THEN** the rival's money grows by the clause, the player's falls by it, and the star lines up for the player in that round's duel
- **WHEN** the player's money is below a star's clause **THEN** the buyout of that star is not offered
- **WHEN** the fichaje estelar is used **THEN** the best free star joins at no cost and it cannot be used again
- **WHEN** the player plays a card **THEN** the early movers acted before it and the late movers act after it
- **WHEN** a manager is out of the bracket **THEN** it still trades in later rounds
- *Verifies:* `test_a_star_moves_only_through_the_market`,
  `test_a_buyout_pays_the_clause_and_cannot_be_refused`,
  `test_the_fichaje_estelar_works_once`, `test_the_late_movers_see_the_players_move`,
  `test_managers_out_of_the_bracket_still_trade`

### Requirement: A duel is a clash simulated into an event log

Each XI SHALL line up in rows by position; each star SHALL have its role's ability (wall,
striker, winger, keeper). An asalto SHALL be simulated into an event log and end when one side
has no unit standing, within a bounded number of ticks; its loser SHALL lose one of two hearts.
A tactic SHALL change only the asalto it is played for. The view SHALL only replay the log.

#### Scenario: an asalto
- **WHEN** an asalto is simulated **THEN** it ends within the tick limit with one side standing, and its loser has one heart less
- **WHEN** a striker star is in the XI **THEN** the log shows its big hit on the first clash
- **WHEN** a wall star stands in the front row **THEN** the first hits on its row are absorbed
- **WHEN** a tactic is played for asalto 2 **THEN** asaltos 1 and 3 are as without it
- *Verifies:* `test_an_asalto_ends_and_costs_the_loser_a_heart`,
  `test_a_striker_hits_hard_on_the_first_clash`, `test_a_wall_absorbs_the_first_hits`,
  `test_a_tactic_changes_only_its_asalto`

### Requirement: The same seed and moves give the same tournament

Every random draw SHALL come from the tournament's seed and where it happens (round, asalto,
side, unit), so a saved tournament resumes exactly.

#### Scenario: determinism
- **WHEN** a seed and a rule of moves are played twice, once saved and resumed halfway **THEN** the tournaments and every asalto's log are equal
- *Verifies:* `test_same_seed_and_moves_give_the_same_tournament`,
  `test_a_saved_tournament_resumes_exactly`

### Requirement: The reporter narrates the tournament

The reporter SHALL not be a rival. Before each market he SHALL give one true tip naming a late
mover's target; each round's chat SHALL open with his headline and chronicle, chosen by the
round's most notable fact; the end SHALL have his final chronicle, naming the champion and el
Gran Llorón, which is the text shared. A template SHALL not repeat in a tournament until its
situation's pool is used up.

#### Scenario: narration
- **WHEN** the reporter tips that a rival goes for a star **THEN** that rival's late move targets that star, unless the player's move made it impossible
- **WHEN** the player's star is bought out in a round **THEN** that round's chronicle is the buyout's
- **WHEN** a tournament ends **THEN** the final chronicle names the champion and el Gran Llorón
- **WHEN** two rounds have the same situation and its pool has two templates **THEN** they use different ones
- *Verifies:* `test_the_reporters_tip_is_true`, `test_the_chronicle_tells_the_rounds_main_fact`,
  `test_the_final_chronicle_names_the_champion_and_the_gran_lloron`,
  `test_chronicles_do_not_repeat_until_they_run_out`

### Requirement: The rules are open for a new player, folded for a returning one

The home SHALL show the rules to a player with nothing played or under way (a 1.x season moved
over counting as played), and fold them behind "¿Cómo se juega?" otherwise.

#### Scenario: the rules
- **WHEN** nothing has been played, a tournament is under way, one was played, or only a 1.x record was moved over **THEN** the player is new only in the first case
- *Verifies:* `test_a_player_is_new_until_something_is_played`

### Requirement: The game is balanced against the seven

Over 200 tournaments, a careful player SHALL win at least one in five and be el Gran Llorón in
fewer than one in twenty; a player who always passes SHALL win fewer than one in sixteen.

#### Scenario: balance
- **WHEN** a careful and a passive player each play 200 tournaments **THEN** the careful one wins at least 40 and is el Gran Llorón fewer than 10 times, the passive one wins fewer than 13
- *Verifies:* `test_a_careful_player_wins_sometimes_and_a_passive_one_rarely`
