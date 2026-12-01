# Capability: tournament

El Gran Llorón: eight seats (the league's seven and a guest, one of them the player's) in a
knockout drawn from the seed, with a repesca and a final del llanto; a shop before every asalto,
then a clash in the arena.

- **Source:** `engine/league-cards/game/` (`catalog.gd`, `tournament.gd`, `market.gd`,
  `arena.gd`, `ai.gd`, `chronicle.gd`, `progress.gd`)
- **Verified by:** `engine/league-cards/tests/`

---

### Requirement: A knockout of eight with a repesca and a final del llanto

A tournament SHALL draw its eight seats into quarter-finals from its seed, the same draw whoever
the player is. Winners SHALL go on to the semi-finals and the final. The four quarter-final
losers SHALL play the repesca; its winners are saved, and its two losers SHALL play the final
del llanto, whose loser SHALL be el Gran Llorón. A duel SHALL be won by the side that keeps a
heart when the other has none (two each, at most five asaltos).

Nobody is out after one duel, and el Gran Llorón is whoever lost most.

#### Scenario: bracket
- **WHEN** two tournaments use the same seed **THEN** the draw is the same, also for players in different seats; with another seed it differs
- **WHEN** the quarter-finals end **THEN** their four losers make up the repesca's two duels
- **WHEN** the repesca ends **THEN** its two losers meet in the final del llanto and its loser is el Gran Llorón
- **WHEN** a tournament is played to its end **THEN** every seat played two or three duels and there is one champion, one runner-up, two semi-finalists, two saved, one escaped and one Gran Llorón
- *Verifies:* `test_the_draw_follows_the_seed`, `test_the_draw_is_the_same_whoever_plays`,
  `test_quarter_final_losers_go_to_the_repesca`,
  `test_losing_twice_puts_you_in_the_final_del_llanto_and_its_loser_is_el_gran_lloron`,
  `test_everyone_plays_two_or_three_duels_and_gets_one_result`

### Requirement: The shop, fusion, selling and clauses

Before every asalto the player SHALL get five cards; basic units SHALL be unlimited and each
star SHALL exist once in the league. No card SHALL show twice in one shop. Besides single players
and stars, a shop SHALL offer pairs (two of one type for less than two singles) and promesas (a
cheap canterano who SHALL play as a bought player from the asalto after the one he joins for, and
SHALL stay over a plain canterano when the squad is full); keepers SHALL come single. Three alike of level 1 SHALL fuse into one of level 2, with
canteranos filling the freed places, and the squad SHALL be stronger after. Selling SHALL give
half back and leave a canterano. A shield SHALL raise a star's clause. A buyout SHALL pay the
clause and move the star at once; its money SHALL reach the victim at their next shop. In the
asalto after a buyout the star SHALL play at half strength without its ability (unless lillogafe's
jinx fires it up), and the canterano
in the victim's gap SHALL play as strong as a bought player; both SHALL end at the next shop. Every
reroll in a shop SHALL cost one more; interest SHALL be capped.

#### Scenario: market
- **WHEN** three level-1 defenders are bought **THEN** they become one level-2 defender, the squad keeps seven, and it is stronger than before
- **WHEN** a star is owned **THEN** nobody else can buy it until it is sold
- **WHEN** a star is bought out **THEN** the thief pays its clause, the victim's money arrives as pending and the victim gets a canterano
- **WHEN** a star has just been bought out **THEN** it plays the coming asalto at half strength without its ability, the canterano in the gap plays it as a bought player, and both are back to normal at the next shop
- **WHEN** a unit is sold **THEN** half its cost comes back and a canterano takes its place
- **WHEN** a star is injured **THEN** it cannot be bought out
- **WHEN** a full squad takes a new unit **THEN** a canterano of its biggest type leaves, so the front line stays
- **WHEN** a shop is drawn **THEN** no card shows twice, keepers come single, and over many shops singles, pairs and promesas all turn up
- **WHEN** a pair of defenders is bought **THEN** two level-1 defenders join for less than two singles, and a third defender fuses them
- **WHEN** a promesa joins a full squad **THEN** a plain canterano leaves instead, he plays as a canterano until the next shop opens and then as a bought player; he can be sold
- *Verifies:* `test_three_alike_fuse_and_canteranos_fill_the_gap`,
  `test_a_shop_never_shows_the_same_card_twice`,
  `test_a_pair_brings_two_for_less_and_can_complete_a_fusion`,
  `test_a_promesa_is_cheap_and_plays_as_bought_from_his_second_asalto`, `test_a_promesa_can_be_sold`,
  `test_a_fusion_makes_the_squad_stronger`, `test_each_star_exists_once_in_the_league`,
  `test_a_buyout_pays_the_clause_and_the_money_arrives_next_shop`,
  `test_a_debuting_star_plays_at_half_without_its_ability`, `test_the_canterano_in_the_gap_steps_up`,
  `test_a_buyouts_debut_and_step_up_last_one_asalto`,
  `test_a_shield_raises_the_clause_beyond_a_rivals_money`,
  `test_selling_gives_half_back_and_leaves_a_canterano`,
  `test_rerolls_get_dearer_and_interest_is_capped`, `test_an_injured_star_cannot_be_bought_out`,
  `test_a_full_squad_drops_a_canterano_of_its_biggest_type_first`

### Requirement: An asalto is a clash simulated into an event log

Squads SHALL fight by the triangle (defender › forward › winger › defender): with the same money,
a squad of one type SHALL beat a squad of the type it counters most of the time. Injured units
SHALL sit out. Stars SHALL have their role's ability (wall, ram, double, saves). The same squads
and seed SHALL give the same log; the view SHALL only replay it. Mixes of bought players SHALL give
the whole squad a synergy (two wingers and a forward, two defenders and two forwards, one of each
field type); one type alone SHALL give none. Each side SHALL have one rally an asalto (¡VAMOS!):
its standing players heal and hit harder for two turns; a rival calls it when its team falls
behind, the player when they tap it, and the asalto SHALL then be played again from the same seed,
the turns before the rally unchanged, and settled once.

#### Scenario: an asalto
- **WHEN** an asalto is simulated twice with the same squads and seed **THEN** the logs are equal
- **WHEN** 40 M of a type meet 40 M of the type it beats, over 100 seeds **THEN** the first wins more than 65
- **WHEN** a squad has an injured star **THEN** the log never shows it attacking or being hit
- **WHEN** a keeper star is knocked down **THEN** it gets up twice at full strength
- **WHEN** a wall star is hit **THEN** its first four hits are halved
- **WHEN** three bought units of a type are in a squad **THEN** that type sings; canteranos do not
- **WHEN** a squad has two bought wingers and a forward **THEN** it has the wing synergy; a squad of wingers alone has none
- **WHEN** a rally is called at turn 3 **THEN** turns 0 to 2 are the same as without it; with no rally, none is recorded
- **WHEN** a side falls behind **THEN** it calls its rally by itself
- **WHEN** the player rallies the asalto just fought **THEN** it is played again with the rally, counted once, costs at most one heart, and cannot be rallied twice
- *Verifies:* `test_same_seed_gives_the_same_asalto`,
  `test_a_mixed_squad_gets_its_synergies_and_one_type_gets_none`,
  `test_a_rally_leaves_the_turns_before_it_alone_and_heals`,
  `test_a_side_falling_behind_calls_its_rally_by_itself`,
  `test_the_players_rally_plays_the_asalto_again_and_settles_it_once`,
  `test_each_type_beats_the_one_it_counters_with_the_same_money`, `test_an_injured_unit_sits_out`,
  `test_a_keeper_star_gets_up_twice_at_full_strength`, `test_the_wall_halves_its_first_four_hits`,
  `test_three_bought_units_of_a_type_sing_and_canteranos_do_not`

### Requirement: Random streams of their own

The draw, each shop, each rival's turn and each battle SHALL draw from their own stream of the
tournament's seed, so one more reroll changes neither the bracket nor the battles.

#### Scenario: determinism
- **WHEN** two equal tournaments differ only by one reroll **THEN** the first asalto's battle is the same
- *Verifies:* `test_one_more_reroll_does_not_change_the_bracket_or_the_battles`

### Requirement: The first tournament teaches by playing, and the tips are true

A player's first tournament SHALL put them against LlorosFabio (ManuPodcast when the player is
Fabio), who SHALL not shop before the first asalto. Its first shop SHALL deal a pair and a single
of the type that answers the rival's biggest one and SHALL walk the player through it one control
at a time: buy the pair, buy the single (three alike fuse), then go to the arena; a step whose card
is gone or too dear SHALL give way to the next, and the walk-through SHALL end with that shop. The
player MAY skip it, and the skip SHALL be kept as the tutorial being done. The CONTRA tag and the reporter's tip SHALL
name the answer to the rival's single biggest type only when the type that beats that answer is
under 40% of the rival's squad; a tie SHALL give no tip.

#### Scenario: onboarding and tips
- **WHEN** the tutorial tournament starts **THEN** the rival is Fabio, leaning on forwards so there is a type to counter, and still has its starting money after the first shop opens
- **WHEN** the first shop opens **THEN** the walk-through points at the defenders' pair, then at one more defender, which fuses the three, then at the arena, and it is gone in the next shop
- **WHEN** the player rerolls the first shop away and cannot pay for another defender **THEN** the walk-through points at the arena
- **WHEN** the player skips the walk-through **THEN** the saved progress has the tutorial done and the jornada opens
- **WHEN** the rival has 4 forwards, 1 defender, 1 winger **THEN** the tip is defenders; with 3 forwards and 3 wingers there is none; with 4 forwards and 3 wingers there is none
- *Verifies:* `test_the_tutorial_puts_you_against_fabio_who_does_not_shop_first`,
  `test_the_tutorial_rival_has_a_type_to_counter`,
  `test_the_first_shop_walks_through_buy_fuse_and_arena`,
  `test_the_walk_through_gives_way_when_its_card_is_gone`,
  `test_skipping_the_walk_through_is_kept_and_opens_the_jornada`,
  `test_the_counter_tip_answers_the_biggest_type_only_when_it_is_safe`

### Requirement: The chronicle, the share and the weekly jornada

At the end the chronicle's front page SHALL mock el Gran Llorón and the shared text SHALL carry
#NOALOSCLAUSULAZOS and the Gran Llorón's line. A jornada SHALL be the ISO week, and only its
first run SHALL be official. A jornada code SHALL carry the week, the seat, the result and the squads
played, with a check that refuses a changed code. The table SHALL rank the week's codes by
result, and a pasted code SHALL bring that friend's squads back as a ghost team; pasting a copied
chat SHALL add every code in it, and coming back to the game with this week's codes copied SHALL
add them by itself, as SHALL opening the game from a jornada link (granlloron://jornada/<codes>). Each week's jornada SHALL have one odd rule for everyone
(promesas, no keepers, stars, pairs), which bends the shop.

#### Scenario: the group
- **WHEN** a tournament ends **THEN** the headline names el Gran Llorón
- **WHEN** a code is encoded and decoded **THEN** week, seat, result and squads come back; a code with its result changed is refused
- **WHEN** the table has a champion's and a Gran Llorón's code **THEN** the champion is first
- **WHEN** a tournament has a ghost for a seat **THEN** that seat plays the recorded squad and its stars leave the pool
- **WHEN** a whole shared message is pasted **THEN** the code inside it is found
- **WHEN** a chat with two codes, one of them twice, is pasted **THEN** both codes are found once each; a link with two codes after a comma gives both
- **WHEN** a week without keepers is played **THEN** no keeper, basic or star, turns up in its shops; the same week gives the same rule
- **WHEN** a jornada is shared **THEN** the text links to its page, `jorgelillo7.github.io/j/#<code>`, and pasting the text back still finds the code
- **WHEN** a date is turned into a jornada **THEN** it is its ISO week, and only the first run of the week is official
- *Verifies:* `test_the_front_page_mocks_the_gran_lloron`,
  `test_a_jornada_code_round_trips_with_the_squads`, `test_a_tampered_code_is_refused`,
  `test_the_table_puts_the_champion_first`, `test_a_ghost_plays_its_recorded_squads`,
  `test_ghost_stars_leave_the_pool`, `test_a_code_is_found_inside_a_pasted_message`,
  `test_a_pasted_chat_gives_every_code_in_it_once`,
  `test_each_week_has_an_odd_rule_and_a_week_without_keepers_deals_none`,
  `test_the_jornada_is_the_iso_week_and_one_official_run`

### Requirement: The game rewards playing well

Over the same 40 tournaments in the first division, a careful player SHALL be champion more often
than a random buyer, and a player who never buys SHALL never be champion.

#### Scenario: balance
- **WHEN** a careful, a random and a passive player each play the same 40 tournaments **THEN** the careful one wins more titles than the random one, and the passive one wins none
- *Verifies:* `test_a_careful_player_wins_more_than_a_random_one_and_a_passive_one_never`
