# Capability: creatures

The lillomon: their figures, growth, the techniques they learn and use, their dons, and the
bestiary and box that keep them.

- **Source:** `engine/lillomon/game/bestiary.gd`, `engine/lillomon/game/monster.gd`,
  `engine/lillomon/game/techniques.gd`, `engine/lillomon/game/save.gd`, `engine/lillomon/game/texts.gd`
- **Verified by:** `engine/lillomon/tests/`; each scenario names its tests, and `scripts/check_specs.py` checks that they exist

---

### Requirement: Growth

A creature SHALL gain levels with experience: each level asks for more than the one before, by the
square of the level up to level 32 and by the same step from there on, so the last levels ask for about
as many fights each as level 32 did. It SHALL grow into its line's next form at that line's own
level; lines do not all grow at the same levels, and five grow another way (below). The mascot (Parlotín) SHALL grow into
a middle form (Parlanchón) at level 16 whatever its temperament, and that one into the form of its
temperament at level 32: Pregonal for an early bird, Siestal for a napper, Chulapal for a night owl (its id stays `verbenal`, so saved games and its pictures are untouched).
A game saved before the middle form existed SHALL load as it was: a Parlotín already past 16 grows
at its next level, and a form that grew at 16 stays grown.
A trainer MAY be worth a share of the usual coins and experience (`pays`), so that one added to a road
already in balance keeps the walk alive without making its leader easier.
One line caught before the first stamp (Cigüín) SHALL grow at level 10, within the demo's reach; the
first leader's team SHALL hold none of that line's grown forms.

Five creatures of the player's SHALL grow by something done with them and never by level, however
high they go: a Raposín when the lonely man of the Cerros swaps it for a stone and at once swaps it
back (it never leaves the team, and nothing is traded); a Maletín when it is checked in at a
station's counter, which loses it and gives it back grown on any other day, at either counter; a
Cuartillo when the librarian of Alcalá binds it; a Churrín when it drinks a cup of hot chocolate,
sold at the fair; a Garabato when it paints, by night, the wall the neighbours of Palomeras lent
for painting. Each page of the album says so, somebody beside each place says so, and none is
used up: a second creature grows the same way. A counter SHALL not take the only creature of the
team able to fight, and takes one case at a time; the case is in the save from the moment it is
handed over, and comes back to the box when the team is full. The chocolate does nothing for any
other creature and is not drunk in a fight. Leaders, trainers and the wild bring the grown forms as
before, and a beaten trainer's creature still grows by level along its line. One that grows by a scene out in
the world is shown as one that grows after a fight is (see fights), its card of figures beside it.

#### Scenario: growing
- **WHEN** a creature reaches its line's level **THEN** it becomes the next form and keeps its don
- **WHEN** a Cigüín caught in the wetland reaches level 10 **THEN** it is a Cigoña
- *Verifies:* `test_one_line_caught_early_grows_before_the_first_stamp`, `test_a_creature_grows_and_evolves`, `test_a_line_is_known_by_its_first_form_and_grows_with_level`

#### Scenario: growing out in the world
- **WHEN** a Raposín is swapped and swapped back **THEN** its scene shows it turn into a Raposal, with one card of what each figure gained
- *Verifies:* `test_a_creature_that_grows_out_in_the_world_tells_what_it_raised`

#### Scenario: a trainer worth a share
- **WHEN** a trainer who pays a share is beaten **THEN** the coins and the experience are that share of what their team would give
- *Verifies:* `test_a_trainer_who_pays_a_share_gives_that_share_of_coins_and_experience`

#### Scenario: the curve bends
- **WHEN** the experience each level asks for is listed **THEN** it rises with the square of the level below level 32 and by one same step from there to the highest level
- *Verifies:* `test_a_level_asks_for_more_each_time_up_to_a_point_and_the_same_from_there`

#### Scenario: five that never grow by level
- **WHEN** one of the five reaches the top level **THEN** it is still its first form, and can still grow its own way
- **WHEN** any of the five is seen in the album **THEN** its page says how it grows, in both languages
- **WHEN** the player has none of them **THEN** the neighbour of each place tells how, at any time of the game
- **WHEN** the lonely man is told yes **THEN** the first Raposín of the team is a Raposal, the same creature, and the next one grows the same way
- **WHEN** a Maletín is checked in **THEN** it leaves the team and the save holds it; the same day no counter has it; on another day, even an earlier one, either counter gives back an Extravión, to the box with the team full
- **WHEN** the Maletín is the only one of the team on its feet **THEN** it is not taken; nor a second one while the first is lost
- **WHEN** a Churrín is given the cup from the bag **THEN** it is a Porrazo and the bag says so; any other creature, or a fight, leaves the cup unused
- **WHEN** a Garabato is before the free wall by day **THEN** it does not paint; by night, asked and told yes, it is a Grafitón
- *Verifies:* `test_the_five_never_grow_by_level_and_everybody_else_still_does`, `test_each_of_the_five_says_how_on_its_page_in_both_languages`, `test_somebody_nearby_tells_how_and_can_be_walked_up_to`, `test_a_raposin_is_swapped_and_swapped_back_and_never_leaves`, `test_a_maletin_checked_in_is_lost_and_back_grown_the_next_day`, `test_a_clock_set_back_does_not_strand_the_case_and_a_full_team_sends_it_to_the_box`, `test_a_maletin_is_not_taken_from_whoever_would_be_left_with_nobody_standing`, `test_a_cuartillo_is_bound_at_the_library_of_alcala`, `test_a_cup_of_chocolate_grows_a_churrin_and_nobody_else`, `test_the_bag_says_a_churrin_has_grown`, `test_a_garabato_paints_the_free_wall_by_night_only`, `test_what_leaders_and_the_wild_bring_grown_is_as_it_was`

#### Scenario: the mascot's three steps
- **WHEN** a Parlotín reaches level 16 **THEN** it is a Parlanchón, of plant, with the family's don, stronger than a Parlotín and weaker than any last form, and it is listed right after Parlotín
- **WHEN** a Parlanchón reaches level 32 **THEN** it becomes the form of its temperament
- **WHEN** an older game holds a Parlotín past level 16 **THEN** it loads as a Parlotín and becomes a Parlanchón at its next level
- **WHEN** an older game holds a last form under level 32 **THEN** it stays that form
- *Verifies:* `test_the_mascot_grows_into_a_form_of_its_temperament`,
  `test_a_mascot_saved_before_its_middle_form_existed_still_loads_and_grows`

### Requirement: Techniques learnt and used

Every element SHALL have two technique families with different jobs. A creature learns more
techniques than the three it uses; its trainer picks them from its page at any time (one to three it has learnt, one of them a
hit), the choice is saved and survives growing. Untouched, it uses the hardest hit it knows (by
power and accuracy, more for its own element, never one with recoil), its newest hit of its own
element when that one is not, its newest other hit and the newest of the rest; this holds for the
player's creatures and for a rival's alike, and a choice its trainer made is never changed. Every
technique explains itself in both languages. A technique learnt in a fight is announced, and once the creature knows more than it
uses the game says where to choose.

#### Scenario: picking three
- **WHEN** four techniques are picked, or none that hits, or one not learnt **THEN** the choice is refused and nothing changes
- **WHEN** nothing was picked **THEN** the creature uses three, two of them hits, one of its own element when it has learnt one
- **WHEN** nothing was picked, at any level **THEN** one of the three is the hardest hit it knows that does not hurt its user
- **WHEN** three were picked and the creature's level has since brought more **THEN** it still uses those three
- **WHEN** a creature learns its fourth technique in a fight **THEN** the technique is named and its page is pointed to
- *Verifies:* `test_a_creature_learns_more_than_it_uses_and_its_trainer_picks_three`,
  `test_a_new_technique_is_announced_and_the_page_is_named_once_it_knows_too_many`,
  `test_every_element_has_two_families_with_different_jobs_and_names_in_both_languages`,
  `test_every_technique_explains_itself`, `test_a_technique_gains_a_rank_with_level`,
  `test_the_usual_three_keep_the_hardest_hit_and_never_one_that_hurts_its_user`

### Requirement: Common techniques by element

Besides what is written for its line, every creature SHALL learn the common techniques of its
elements, the first and the second alike, at the level each has (`LillomonTechniques.BY_ELEMENT`):
Light's second hit at 22 and one late technique an element from 38 to 47. No two of them come at
the same level, so a creature's two never arrive together, and a creature added later takes its
own with nothing written for it. None costs as much as a last form's own technique or hits as hard
as the one of its element. What a creature knows is worked out from its level and never saved: a
game saved before these techniques loads with them already known, and is told so once, with a
word more when a creature nobody picked techniques for now uses another three.

#### Scenario: the common ones
- **WHEN** a creature of an element reaches that element's level **THEN** it knows the element's technique, and not the level before
- **WHEN** the common techniques are listed **THEN** every element has its own and no two share a level
- **WHEN** a last form's own technique is set beside the common ones of its element **THEN** it hits harder at every rank
- **WHEN** a game saved before them is loaded with a creature that knows one **THEN** it is told once, and never again
- *Verifies:* `test_every_creature_learns_the_common_techniques_of_its_elements_at_their_levels`,
  `test_a_game_saved_before_the_common_techniques_is_told_of_them_once`

### Requirement: Several hits

A technique MAY deal its power in several hits (`times`, by rank). Each hit SHALL have its own
roll and its own chance of a direct hit and be covered by a rest on its own; what one hit spends
(a mark, a state that reacts, the strength of a rest) the first one spends. The hits stop when
their target falls, the fight shows one number for all of them and says how many landed when two
or more did, and the
damage a creature expects of it is that of all its hits together.

#### Scenario: Tembleque
- **WHEN** it is used at its third rank **THEN** it lands three hits worth its power together, told as one number and "3 hits"
- **WHEN** its target is marked **THEN** the first hit spends the mark
- **WHEN** its target falls to the first hit **THEN** no more land
- *Verifies:* `test_a_technique_of_several_hits_deals_its_power_in_them_and_spends_a_mark_once`

### Requirement: A name for each rank

A technique family that hits SHALL have a name of its own for each of its three ranks, rising in
tone, in both languages; a family that does no damage keeps one. The rank's name is what is
shown wherever the technique is named: the fight's buttons, its lines, the creature's page, the
picker and the help. No name is shared by two techniques or by a technique and a creature, and
every name fits a fight button at its narrowest. A creature whose level opens a new rank in a
fight is told what its hits are called now. Ids do not change with the names, so a saved choice
of techniques still loads.

#### Scenario: the names
- **WHEN** a family that hits is named at ranks 0, 1 and 2 **THEN** it has three different names, none with a "+"
- **WHEN** a family that does no damage, or a signature, is named at any rank **THEN** the name is the same
- **WHEN** every name in a language is listed with the creatures' **THEN** none appears twice
- **WHEN** any name is written at the fight button's size **THEN** it fits between the breath it costs and the mark at the other end, three buttons side by side
- **WHEN** the screen is sideways but near square, a handheld's second screen 800 across **THEN** the buttons are written smaller and every name still fits
- **WHEN** a creature reaches level 8 in a fight **THEN** a line names its hits at their new rank
- *Verifies:* `test_a_technique_gains_a_rank_with_level`,
  `test_a_family_that_hits_has_a_name_for_each_rank_and_no_name_is_said_twice`,
  `test_every_technique_name_fits_its_fight_button`,
  `test_growing_into_a_last_form_is_told_with_its_own_technique_and_a_new_rank_with_its_names`

### Requirement: Signature techniques

Every last form of a line SHALL know one technique no other species learns: a hit of one of its
elements that costs more breath than any family at every rank, hits harder than its other hits
of that element (one with recoil aside) and does something of its own. The creature has it for
being that form, whatever its level: it is announced in the fight where it grows into the form,
and a creature saved in that form before the technique existed has it to choose, what was chosen
for it left as it was. A creature that grows into nothing and from nothing has none. No two own
techniques do the same but for their element, and the three neutral hits by body (beak, claw and
bite) each do something the others do not.

#### Scenario: the last form's own
- **WHEN** the species are listed **THEN** exactly those something grows into and that grow no further have a signature, each a different one, none in any species' list
- **WHEN** a creature grows into its last form in a fight **THEN** "has learnt its own technique" names it
- **WHEN** a saved last form with three techniques chosen is loaded **THEN** it uses those three and may choose its signature
- **WHEN** Derrumbe, Trasnochada, Siestón or Pregón is used **THEN** its user's defence rises, it goes first, its user heals, the foe's attack falls
- **WHEN** Magosto, Vareo, Aguadilla, Rapiña, Rasante or Gatuperio is used **THEN** its user heals, the foe's defence falls, its own speed rises, the foe loses breath, it goes first, the foe's attack falls
- *Verifies:* `test_every_last_form_of_a_line_has_a_technique_nobody_else_learns`,
  `test_a_creature_gets_its_signature_on_growing_into_its_last_form_and_an_old_one_has_it_to_choose`,
  `test_each_signature_does_what_its_card_says`,
  `test_the_signatures_of_the_second_and_third_stamps_do_what_their_cards_say`,
  `test_growing_into_a_last_form_is_told_with_its_own_technique_and_a_new_rank_with_its_names`,
  `test_no_two_techniques_of_one_species_do_the_same`

### Requirement: A form added to a line that was whole

The hare's line SHALL have three forms: Liebarro grows into Barrizal at 19 and Barrizal into the meadow
hare (`praderon`) at 36. Its figures SHALL follow the other lines of three: the middle form worth what
their middle forms are, the last what their last forms are, grown as many levels after the first time
as they are, and no figure nor its metres falling along the line. The line's own technique (Atasco)
SHALL be its last form's alone, so the washed-out path of the gullies is filled by the last form and
no longer by the one before it.

A game saved before the form existed SHALL load as it was. A Barrizal already past 36 SHALL grow at its
next level, and one at the highest level, which earns no more experience, at the end of the next fight
it earns from, shown as any growth is; this holds for any creature that stands at the highest level in a
form its line has grown past by level. What had been chosen for it stays chosen: the technique that is
now the last form's is left out until it grows and is back, after the others, once it has. If nothing left
of the choice hits, the creature fights with its usual ones until then.

The name the game shows for the last form SHALL be written in one place, the bestiary: no line of text
spells it, and the hint before the washed-out path takes it from there.

#### Scenario: the third form
- **WHEN** the line is grown **THEN** it is Liebarro, Barrizal at 19 and the meadow hare at 36, each figure and the metres rising, the middle and last forms within what the other lines of three give theirs, and the last form is drawn from the front and from behind with its poses
- **WHEN** the techniques are read **THEN** Atasco is the last form's and Barrizal has none of its own
- *Verifies:* `test_the_meadow_hare_is_a_third_form_on_the_curve_of_the_lines_of_three`,
  `test_every_last_form_of_a_line_has_a_technique_nobody_else_learns`

#### Scenario: a Barrizal kept from before
- **WHEN** a saved Barrizal past 36 with Atasco among its chosen techniques is loaded **THEN** it is a Barrizal still, fights with the others it had chosen, grows at its next level and then uses all three again
- **WHEN** a saved Barrizal at the highest level earns from a fight **THEN** it grows with no experience, once, keeping its share of health
- **WHEN** a last form, a form under its level, or a creature that grows another way stands at any level **THEN** it owes no form and does not grow
- *Verifies:* `test_a_barrizal_kept_from_before_grows_at_its_next_level_and_at_the_top_after_its_next_win`

#### Scenario: the name in one place
- **WHEN** every text of both languages is read **THEN** none spells the last form's name, its page is written in both, and the hint before the washed-out path names it and its technique from the bestiary
- **WHEN** a Barrizal and a meadow hare stand before the washed-out path **THEN** only the hare fills it
- *Verifies:* `test_the_meadow_hare_s_shown_name_is_written_in_one_place`

### Requirement: A line that is given, not met

The line of Regalín (Lazadín at 16, Navileón at 34) SHALL be met in no grass: its first form is
handed over by a trainer. Its last form SHALL be no stronger than a first creature's last form and
has its own technique, Espumillón, a hit of light that may dazzle.

#### Scenario: the gift box
- **WHEN** the line is grown **THEN** Regalín is Lazadín at 16 and Navileón at 34, each stronger than the one before and the last no stronger than any first creature's last form
- **WHEN** the maps' grass is listed **THEN** none of it holds the line
- *Verifies:* `test_the_gift_box_grows_into_a_lion_no_stronger_than_the_other_last_forms`

### Requirement: Every creature named is a creature of the game

Every creature a map's grass, a water or a team names SHALL be one the game has, with its
pictures: there are no stand-ins. A team that grows with the stamps or for a rematch grows each
creature along its own line by level, including the five the player's own only grow another way,
and the levels an easier difficulty takes off a leader do not take a form back.

#### Scenario: nothing named is missing
- **WHEN** the grass of every map and every team, as a trainer, a leader at any number of stamps or a rematch brings it, is listed **THEN** all of it exists
- **WHEN** the fifth or the sixth leader is met on easy **THEN** he brings the creatures he brings on normal, one level lower
- **WHEN** a beaten trainer with a Raposín asks for a rematch high enough **THEN** it is a Raposal
- *Verifies:* `test_whatever_a_map_or_a_team_names_is_a_creature_of_the_game`

#### Scenario: figures by place in the game
- **WHEN** the figures are added up **THEN** the mascot's three last forms are worth the same, more than its middle form and less than any first creature's last form, and the three Wayfarers are worth the same, more than any creature met in the grass or in a team
- *Verifies:* `test_the_mascot_s_forms_and_the_wayfarers_stand_where_their_place_in_the_game_puts_them`

#### Scenario: a gift is what its giver says
- **WHEN** somebody hands a creature over **THEN** it is the species written for them, and no line of theirs, in either language, names another creature
- **WHEN** the girl with the hose in Vallecas is beaten **THEN** she names Cubillo and a Cubillo joins
- *Verifies:* `test_a_creature_handed_over_is_the_one_its_giver_names`

### Requirement: Dons

Every line SHALL have one don, the same for all its forms, that bends breath, rest, states or
temperament and nothing else. A don SHALL wake at level 40, whoever the creature belongs to, and do
more from then on: bellows bring back two more breath a turn where they brought one; siesta fills the
bar at the first two rests; shake-off cuts a state by two turns, never under one; character counts the
temperament's edge three times; head start makes the first two techniques free; a shell lets a fifth of
a hit through while resting, where it let a third; and a steadfast creature cannot have its speed
lowered either. The creature's page says what the don does now and, before, at what level it wakes; the
fight says so in a line when it wakes.

#### Scenario: the seven dons
- **WHEN** a creature with Siesta rests for the first time in a fight **THEN** its bar fills, and only that once
- **WHEN** a creature with Head start uses its first technique **THEN** it costs no breath
- *Verifies:* `test_each_don_bends_aliento_rest_states_or_temperament`

#### Scenario: a don wakes
- **WHEN** a creature of each don is at level 39 and at level 40 **THEN** at 39 its don does what it always did and at 40 what it does awake, and each don has its words for it in both languages
- **WHEN** a technique would lower the speed of a steadfast creature at 40 **THEN** its speed stays and the fight says it is steadfast
- **WHEN** a hit that may slow lands on it, or a foe looks for a figure to lower **THEN** the fight says it is steadfast too, and the foe does not spend its turn on a trip that cannot slow it
- *Verifies:* `test_a_don_wakes_at_level_40_and_does_more_from_then_on`

### Requirement: The order of the bestiary

The pages of the bestiary SHALL be numbered from one order, held in one place: the three starters each
with its line, then the other ordinary creatures line by line with the two given at the bar last, then
those that are found once and live wild nowhere, then the six Old Ones and, closing it, the
legendaries: the three Wayfarers and the one of the lists. Every form SHALL stand right after the line it grows
from. The numbers SHALL be the same whether or not the Old Ones are shown, and a saved game, which
keeps creatures by id, SHALL hold what it saw and caught whatever the numbers are.

#### Scenario: the sections and the lines
- **WHEN** the order is read **THEN** the first nine pages are the starters' lines, 123 and 124 the two of the bar, 125 and 126 the rag rabbit and its king, 127 the dummy, 128 to 135 the eight of one form that somebody carries, 136 and 137 the princess's rabbit and its queen, 138 the tortoise of the museum, 139 and 140 the two of the archive, 141 to 146 the Old Ones, 147 to 149 the three Wayfarers and 150 the wheat whale, each species once
- **WHEN** a form is added to a line **THEN** it takes the page after that line and the later pages move by one
- **WHEN** any creature that grows is read **THEN** only its own line stands between it and what it grows into
- **WHEN** a game saved with creatures seen and caught is read again **THEN** it holds the same ones
- *Verifies:* `test_the_pages_of_the_bestiary_go_starters_ordinary_found_once_old_ones_and_legendaries`,
  `test_every_grown_form_stands_beside_its_line_in_the_bestiary`,
  `test_a_game_saved_before_the_pages_moved_keeps_what_it_saw_and_caught`,
  `test_their_pages_open_those_found_once_after_the_two_of_the_bar`


### Requirement: The rabbit of the princess of the Port

Patty (light) SHALL grow at 36 into Pattyreina (light and plant), a line of two that lives in no
grass or water, is in nobody's team but its owner's and is never put up in the back room. The queen's
figures SHALL add up to what the king of the rag rabbits' do, her pair of elements is not his, and
Clover Shower is her own technique: a hit of plant that may lower the foe's attack. Their pages SHALL
come after the eight of one form, 136 and 137. The bestiary reaches
both in one game: the small one is handed over and the queen grows from it, and a diploma signed
before they came stays signed.

#### Scenario: the line and its pages
- **WHEN** the line is read **THEN** it is of two, of one element and then two with the first kept, the queen's figures add up to the king's with another pair of elements, only she has a technique of her own, neither lives on any map and the dealer has neither
- **WHEN** the pages are numbered **THEN** theirs are 136 and 137, after the eight's and before the tortoise's
- **WHEN** what one game can have is worked out **THEN** both are in it for every first creature, the clue of the small one is that of a gift whose giver must be beaten, and a diploma signed before stays signed and is not signed twice
- *Verifies:* `test_the_line_is_of_two_and_the_queen_stands_with_the_king_of_blankets`,
  `test_their_pages_come_after_the_eight_and_before_the_old_ones`,
  `test_the_bestiary_reaches_both_and_a_diploma_already_signed_is_kept`

### Requirement: The tortoise of the museum and the papers of the archive

Tortugón (rock and earth) SHALL have one form, and Legajín (darkness) SHALL grow at 34 into Legajón (darkness
and light). None of them lives in grass or water or is put up in the back room, nobody of the road
carries one, and only their own two friends bring them to a friendly. Tortugón's figures add up to what the
others of one form that somebody hands over do, and the line of two to what the princess's rabbit and its queen
do. The last forms SHALL have a technique of their own each: Spare Bone, of rock, which may raise
its own defence, and Red Tape, of darkness, which may slow the foe. Their pages come after the
queen's: 138, 139 and 140. How each is had is in the story spec ("The fossil of the museum and its file").
The page never met of Tortugón and of Legajín SHALL have a clue of its own once their town was visited: the museum, and
the archive by the station. A bestiary completed before they existed SHALL keep everything, its diploma too, show the
three as missing, and be signed no second time.

#### Scenario: the three and their pages
- **WHEN** their data are read **THEN** the figures, elements, techniques and pages are those above, none lives on any map, the dealer has none, each has its pictures, and one game can have them all
- *Verifies:* `test_the_two_lines_live_nowhere_and_stand_with_their_peers`,
  `test_the_pages_of_the_bestiary_go_starters_ordinary_found_once_old_ones_and_legendaries`,
  `test_every_last_form_of_a_line_has_a_technique_nobody_else_learns`

#### Scenario: their clues, and a bestiary completed before them
- **WHEN** the pages are opened with none of them met **THEN** the first two say the museum and the archive of Alcalá once visited and only that somebody has it before, and Legajón's that it grows from Legajín once that one was met
- **WHEN** a game with every other page and the diploma is opened **THEN** only the three are missing, the diploma stays, and aunt Tere does not sign again, neither then nor with the three had
- *Verifies:* `test_the_pages_never_met_say_where_to_look_for_each_of_the_three`,
  `test_a_bestiary_completed_before_them_keeps_it_all_and_is_signed_no_second_time`

### Requirement: Eight creatures of one form that somebody carries

Eight creatures SHALL have one form and no home in any grass or water: Pelotazo (earth and wind),
Derrapón (fire and metal), Encajón (rock and light), Tumbón (earth), Relatón (lightning and wind),
Palosaurio (plant and rock), Algodogo (light) and Piruetina (wind and lightning). Each stands with the
last forms of the lines in its figures and has a technique of its own, of one of its elements, that
costs and hits as every own technique does. Their pages come after the dummy's, in that order,
and before the line of the princess's rabbit.

#### Scenario: the eight
- **WHEN** the bestiary is read **THEN** the eight are of one form, live nowhere, are not legendary, add up to what a last form does, each has its own technique and its page in both languages, and their pages stand together among those found once
- *Verifies:* `test_eight_creatures_of_one_form_live_nowhere_and_have_their_pages_among_those_found_once`,
  `test_every_last_form_of_a_line_has_a_technique_nobody_else_learns`

### Requirement: Pages, bestiary and box

Every species SHALL have a name, figures, a picture and a bestiary page in both languages. The
bestiary keeps what was met and what was had; the box opens anywhere and never takes the last
creature able to fight. The page of a creature of two elements SHALL say what either of them beats,
and what beats it with both taken together. The page of a creature met or had SHALL say where it
lives: each place, and whether it only comes out by night or rarely there. The page of one never met
SHALL open on its number, its shape in flat ink and one line that says where to look, and never on its
name, its element or its figures: a place it lives in and whether by night, rarely or fishing, only
once the player has been to such a place, and otherwise that it lives where the player has not been;
for one that somebody hands over, that somebody of that town carries one, the town named only once
visited, that whoever carries it must be beaten where that is so, and, while the Lillostela is not
won, that it waits for it where it does (the first creatures not chosen, the one of the back room,
the stars of those who fight again after it, the lost one of the Jousts); with more than one giver
the clue is of the one met first; one handed over at the end of an errand says in a line of its own what to look for; for a grown form that lives nowhere the player has been, that it comes from another one, named with
the temperament it takes where the line branches, once that one was met; while it was not, one that
also lives wild reads as living where the player has not been, and one that only grows as coming
from another. A legendary, the one that swims under the wheat and an
Old One SHALL keep their shape hidden and have a line of their own. The box SHALL also open straight
from a capture with the team full.

#### Scenario: whole and kept
- **WHEN** any species is read **THEN** it has every field, a page in Spanish and English and a don
- **WHEN** the page of a creature of wind and light is open **THEN** it beats earth and darkness and loses to rock and darkness
- **WHEN** the page of a creature met but never had is open **THEN** it says its places, "by night" or "rarely" where so; one that only bites says its waters ("fishing"); one that lives in neither says that
- **WHEN** the page of a creature never met is open **THEN** it shows a shape and a clue and no name; the clue names only a place the player has been to and a form the player has met
- **WHEN** the page is of one handed over only after the Lillostela **THEN** before it the clue says it waits for the Lillostela, and after it the clue drops that and says only whether its giver must be beaten
- **WHEN** the last standing creature is sent to the box **THEN** it stays in the team
- *Verifies:* `test_a_bestiary_page_says_where_a_creature_lives_and_only_for_one_met`,
  `test_a_page_never_met_opens_on_its_shape_and_a_clue_and_never_names_it`,
  `test_the_clue_of_a_gift_says_what_it_waits_for_and_whether_its_giver_must_be_beaten`,
  `test_one_that_only_bites_is_sent_to_its_water`,
  `test_every_creature_is_whole`, `test_every_species_has_a_bestiary_page_in_both_languages`,
  `test_both_languages_have_the_same_texts`, `test_the_bestiary_keeps_what_was_met_and_what_was_had`,
  `test_a_page_reads_both_elements_of_a_creature_together`,
  `test_a_bestiary_page_shows_what_both_elements_say`,
  `test_the_box_opens_anywhere_and_never_takes_the_last_fighter`

### Requirement: A bestiary that can be completed

Every page SHALL be within reach of one single game, whichever creature it began with, one retired
from the first choice included: each species lives wild (in the grass of a map that has such grass,
or in a water that is fished), is handed over by somebody of a map, grows from one of those, is a
legendary or the one given at the Jousts, or is an Old One, which counts as had once the six are
beaten. A line that branches by temperament SHALL have every branch only from a kind that can be had
more than once. `LillomonAlbum` holds where each comes from, and the clues of the pages read the
same lists. The bestiary SHALL say how many pages are still missing, the Old Ones among them, and
that none is. With none missing, aunt Tere SHALL sign a diploma, once, and the pass shows it.

#### Scenario: every page, in one game
- **WHEN** what a game begun with any first creature can come by is worked out from the maps and the story's lists **THEN** it holds every page
- **WHEN** a first form is taken out of those lists, or one handed over once stands alone before a branch **THEN** it, or the branches, are out of reach
- **WHEN** the lists of what is handed over are read **THEN** each names a map, and the one handed out for ever is never put up in the back room
- *Verifies:* `test_every_page_can_be_had_in_one_game_whatever_it_began_with`,
  `test_a_species_with_no_source_or_only_one_of_its_branches_is_told_apart`,
  `test_what_the_grass_does_not_hold_is_handed_over_by_somebody_of_a_map`

#### Scenario: what is missing, and the diploma
- **WHEN** the bestiary is open **THEN** it says how many pages are missing, or that none is
- **WHEN** every page is had and the Old Ones are beaten **THEN** aunt Tere signs the diploma at the next talk, once, it is saved, and the pass shows it
- *Verifies:* `test_the_bestiary_counts_what_is_missing_and_aunt_tere_signs_a_diploma_for_all_of_it`

### Requirement: How large a creature is

Every species SHALL carry its size in metres (`m`), and `across` as `length` or `wingspan` where the
figure is not its height. The metres SHALL never fall along a line. From them the species has a class
(XS under 0.25 m, S under 0.6, M under 1.1, L under 1.7, XL under 3, XXL from 3), and the class gives
the screen pixels each pixel of its picture takes: far 4 to 7 by its class, near two more and never under 7, and a
picture of the usual grid never more than 8, unless it is an Old One; near is always more than far. A scale for a given number of
pixels SHALL keep every picture pixel a whole number of screen pixels, at least two, on any screen.
The page of a creature the player has had SHALL show a row, `Height`, with the hero and the creature as
flat silhouettes to one scale and the figure in words ("Altura 20 cm", "Largo 1,2 m", "Envergadura
90 cm"; "Height", "Length", "Wingspan" in English): centimetres under a metre, metres with one decimal
from it. A creature only seen has no row.

#### Scenario: the figures
- **WHEN** any species is read **THEN** it has metres over 0, and along each line a form is never smaller than the one before it
- **WHEN** the class of Cangrillo (0.12 m) and of Sietelomas (30 m) is asked **THEN** it is XS and XXL
- **WHEN** a scale is asked for 4 to 9 pixels on a screen whose unit is 1, 1.5 or 2 **THEN** a picture pixel takes a whole number of screen pixels of at least 2
- *Verifies:* `test_every_species_has_its_metres`, `test_metres_never_fall_along_a_line`,
  `test_the_grain_is_a_whole_number_of_screen_pixels_of_at_least_two`,
  `test_near_is_larger_than_far_and_a_usual_picture_never_passes_eight`,
  `test_the_smallest_is_extra_small_and_the_largest_extra_extra_large`

#### Scenario: the bestiary page
- **WHEN** the page of a creature the player has had is open **THEN** it has the `Height` row, which reads the species' metres in the language of the game, and the row and the back button fit 720x1560 and 1280x720
- **WHEN** the page of a creature only seen is open **THEN** it has no `Height` row
- *Verifies:* `test_the_page_of_a_creature_had_shows_its_height_and_one_only_seen_does_not`,
  `test_the_height_row_reads_the_metres_of_the_species_in_both_languages`,
  `test_the_height_row_leaves_the_page_and_its_back_button_on_the_screen`

### Requirement: The raccoons of La Subterránea

Mapillo SHALL grow into Mapachorro, of darkness and then of darkness and earth. They SHALL live in
the far end of La Subterránea by day and by night, and at night in San Fernando and on the Cañada.
Mapachorro's own technique, Mangazo, SHALL take breath from the foe and give the same to whoever
uses it.

#### Scenario: the line, its homes and its technique
- **WHEN** the line is read **THEN** Mapillo grows into Mapachorro, whose own technique is Mangazo; a hit with it takes breath from the foe
- **WHEN** the night lists of San Fernando and the Cañada are read **THEN** Mapillo is in them, and it is in the far end's pool at any hour
- *Verifies:* `test_mangazo_takes_the_foe_s_breath_and_keeps_it`,
  `test_la_subterranea_opens_with_san_fernando_s_stamp_and_leads_to_the_den`

### Requirement: The lines of the drove road and the wheat

Five lines SHALL live on the Way where their animals do. Vellocín (earth, Trashumón of earth and wind
at 33), a sheep, on the drove road by Meco: its last form has more health than anything else of the grass. Duquín (darkness,
Granducón of darkness and fire at 32), an eagle owl, only by night: Los Cerros, the gullies and the
drove road, and grown on the gypsum cliffs. Sisillo (wind, Sisonazo of wind and plant at 28), a little
bustard, in the wheat of El Avalón, and grown on the plains. Taludín (lightning, Abejarrayo of
lightning and earth at 30), a bee-eater, on the slope of Paracuellos, and grown by the Jarama. Mastuelo
(metal, Carlancón at 32), a mastiff, SHALL be met in no grass: the shepherd of the drove road
hands it over once beaten.

Their last forms' own techniques: Trashumancia takes breath from the foe, Carlancazo may leave it
dented, Ojos de brasa may scare it, Pedorreta goes first and may ruffle it, Avispero heals its user.

#### Scenario: homes, growth and techniques
- **WHEN** the lines and the lists of those places are read **THEN** each creature is where it is said to be, grows at its level and has its own technique
- **WHEN** the shepherd of the drove road is beaten **THEN** a Mastuelo joins, once
- *Verifies:* `test_the_lines_of_the_drove_road_and_the_wheat_live_grow_and_hit_as_written`,
  `test_a_creature_handed_over_is_the_one_its_giver_names`,
  `test_every_last_form_of_a_line_has_a_technique_nobody_else_learns`

### Requirement: The wheat whale

Ballenares SHALL be a legendary of one form, of water and plant, which no other legendary or Old One
is: health 124, attack 84, defence 96 and speed 60, worth what each Wayfarer is and less than any Old
One, and slower than all of them. Its don is the shell, it is eighteen metres long, and once beaten it
takes a treat as readily as a Wayfarer does. It SHALL know seven techniques from the start, all of them
ones other creatures learn (hits of water, of plant and of no element, one that fills its breath, one
that heals it, a guard and a soaking), and one of its own, Whale Hug, of water, which may leave the foe
penned as often as a Wayfarer's own technique leaves its state. Like every creature it takes the
common techniques of its two elements at their levels.

It SHALL live in no grass, be in nobody's team, be put up by nobody and have no place of its own on
any map: the lists of Hita are what brings it, and they are named as that in one place. The Wayfarers
SHALL stay three wherever they are counted or named, whatever a game holds, and its page SHALL be the
last of the legendaries', with words that call it no Wayfarer. A game saved before it existed SHALL load,
and one that holds it SHALL be read back as saved, in the same format.

#### Scenario: its figures, its techniques and its pictures
- **WHEN** its row is read **THEN** it has those figures, elements, don and length, one form, the legendaries' mark and a total equal to each Wayfarer's and under every Old One's, and every other legendary and Old One is faster and of other elements
- **WHEN** its techniques are read **THEN** they are seven that exist, known from the start, none of them anybody's own, with water, plant and no element among them, one that sets the fight up and one that only steadies it; met at its level it has learnt eight, its own last, and fights with three
- **WHEN** Whale Hug is read **THEN** it is named in both languages, is of water with the strength and cost written, may pen the foe, and every technique that leaves a state says how often
- **WHEN** its pictures and page are looked for **THEN** it has its picture on the legendaries' grid, its poses and both from behind, and its page in both languages
- *Verifies:* `test_the_wheat_whale_is_a_legendary_of_water_and_plant_worth_what_a_wayfarer_is`,
  `test_the_whale_knows_seven_techniques_that_exist_from_the_start_and_they_are_those_of_a_sturdy_one`,
  `test_the_whale_hug_is_its_own_and_pens_whoever_it_hugs`,
  `test_the_whale_has_its_pictures_and_its_page_in_both_languages`,
  `test_every_technique_name_fits_its_fight_button`

#### Scenario: counted apart from the three
- **WHEN** the legendaries of the maps are read **THEN** they are the three Wayfarers, and a game that holds the whale, with any flag, counts no fourth
- **WHEN** the pages are read **THEN** the whale's is the last of the legendaries, after the three, and every creature marked as a legendary has a page among theirs
- **WHEN** every species is read **THEN** one is a legendary only with a place of its own on a map or with the lists to bring it, and the whale has no such place
- **WHEN** the grass, the teams, what is given, what is put up and the dealer's stock are read **THEN** the whale is in none, and it comes to no trial of first forms
- *Verifies:* `test_the_wayfarers_stay_three_and_the_whale_is_counted_apart`,
  `test_the_whale_is_met_only_through_the_lists`,
  `test_every_legendary_has_a_place_its_words_and_its_pictures`,
  `test_the_pages_of_the_bestiary_go_starters_ordinary_found_once_old_ones_and_legendaries`

#### Scenario: games from before it
- **WHEN** a game saved before the whale is read **THEN** it loads with what it held and without the whale; with the whale added and saved again it is read back the same, in the same format
- *Verifies:* `test_a_game_saved_before_the_whale_loads_and_one_that_holds_it_is_read_back`

### Requirement: The rag rabbit and its king

Dudú SHALL be a creature of light, a quarter of a metre tall, that grows at level 32, when the other
lines of two that are handed over do, into Dudurrey, of light and darkness and a little over a metre:
health 52, attack 40, defence 54 and speed 44, then 88, 74, 82 and 56. The king SHALL be worth what
the last form of a line of two is and less than Navileón and than any starter's last form. Both
have the don of the nap and one list of techniques, all of them ones other creatures learn, and take
the common techniques of their elements at their levels: the small one those of light, the king
those of darkness too. Once beaten they take a treat as readily as a creature that is handed over.

Dudurrey's own technique SHALL be Cape of Stars, a hit of light that gives its user back part of what
it takes and ends its user's state: no other technique does both, and no other creature's own
technique cleans its user.

The line SHALL live in no grass, be handed over by nobody, be put up by nobody and be in no dealer's
stock, and it is nobody's on the road. Its two pages SHALL come right after the two of the
bar, and it is written among the species after everybody older, so
that nobody's place in that list moves. A game saved before the line existed SHALL load, and one that holds it
SHALL be read back as saved, in the same format.

#### Scenario: the line and its figures
- **WHEN** the two rows are read **THEN** they have those names, sizes, figures, elements and don, one list between them, and the small one grows into the king at 32 and the king into nothing
- **WHEN** their totals are read **THEN** the king is worth what the eagle owl is, between the mastiff and the raccoon with the trolley, and less than the lion of the gift box and than every starter's last form
- **WHEN** their techniques are read **THEN** the seven written exist and are nobody's own; the small one at 30 has the common hit of light and not the king's own, and the king at 50 has the common ones of light and of darkness, its own last
- *Verifies:* `test_the_rag_rabbit_grows_into_its_king_at_the_level_of_a_line_of_two`,
  `test_the_king_is_worth_what_a_last_form_of_a_line_of_two_is_and_less_than_the_lion`,
  `test_the_line_learns_light_first_and_the_common_ones_of_its_elements`

#### Scenario: Cape of Stars
- **WHEN** the technique is read **THEN** it is named in both languages, is the king's alone, of light, with the strength and cost written, heals and cleans, and no other technique does both nor any other creature's own cleans
- **WHEN** a burnt king at half its health uses it **THEN** the burn is gone, its health is higher and the foe is hurt
- **WHEN** a Dudú one point from level 32 gains it **THEN** it is a Dudurrey that has learnt Cape of Stars
- *Verifies:* `test_the_cape_of_stars_is_the_king_s_own_and_heals_and_cleans_whoever_wears_it`,
  `test_every_technique_name_fits_its_fight_button`

#### Scenario: pictures, pages and where it is not
- **WHEN** their pictures and pages are looked for **THEN** each has its picture on everybody's grid, its poses and both from behind, and its page in both languages, the king's with no word of fierceness
- **WHEN** the pages are numbered **THEN** theirs are 125 and 126, right after the two of the bar
- **WHEN** the grass, the teams of the road, what is handed over, what is put up and the dealer's stock are read **THEN** neither is in any
- **WHEN** a game saved before the line is read **THEN** it loads with what it held; with a Dudú added and saved again it is read back the same, in the same format
- *Verifies:* `test_the_two_have_their_pictures_and_their_pages_in_both_languages`,
  `test_their_pages_open_those_found_once_after_the_two_of_the_bar`,
  `test_the_line_lives_in_no_grass_and_nobody_puts_it_up_or_hands_it_over`,
  `test_a_game_saved_before_the_line_loads_and_one_that_holds_it_is_read_back`

### Requirement: The dummy that is a creature

Chupetoso SHALL be a creature of one form, of darkness alone, a tenth of a metre, with the don of the nap
and figures worth what the last form of a short line is (296). It SHALL live in no grass, be in nobody's
team and be given once, by the errand of the house in Meco. Its own technique, Hush, of darkness, SHALL
hit harder than any other of darkness it learns and may leave the foe winded, which is the state that
gets no breath back. Like every creature it takes the common techniques of its element at their levels.
Its page SHALL come after the rag rabbit's king's. A dummy shown in the bag out of a fight while it leads the
team SHALL say that it wears its own, and the dummy stays in the bag.

#### Scenario: what it is
- **WHEN** its data are read **THEN** it is of darkness with no second element, does not grow, is given nowhere wild and carried by nobody, its figures add up to 296, Hush is its own and leaves the foe winded six, seven and eight times in ten, at fifty it knows Hush and the late technique of darkness, and its page follows the king's
- **WHEN** the dummy in the bag is pressed with Chupetoso first in the team **THEN** it says it wears its own; with another first, what a dummy is for
- *Verifies:* `test_chupetoso_is_a_gentle_dark_one_of_one_form_with_its_own_hush_and_a_dummy_it_will_not_take`,
  `test_the_pages_of_the_bestiary_go_starters_ordinary_found_once_old_ones_and_legendaries`

### Requirement: A technique keeps its place

The techniques a creature uses SHALL keep the place each had before it last grew, by level or by
deed: one it still uses stays where it was and a new one takes the place left free. What the player
picks stands in the order picked. The places are saved with the creature; one saved without them
uses the order learnt.

#### Scenario: growing
- **WHEN** any creature rises a level, or grows into its next form, and one of its techniques gives way to a new one **THEN** the others stay where they were
- **WHEN** a creature saved before places were kept is loaded **THEN** its techniques are in the order learnt
- *Verifies:* `test_a_technique_keeps_its_place_when_a_creature_grows`, `test_a_technique_keeps_its_place_through_a_growth_by_deed_and_a_saved_game`,
  `test_a_creature_saved_before_places_were_kept_uses_its_usual_order`

### Requirement: A technique from a master

A creature SHALL be able to hold one technique of a master's style (`LillomonDojos.STYLES`), beside
all it learns by itself, and only one: another takes its place, and the one before is no longer
known. Any creature can be taught any technique of any master, except those its own forms, now or
later, learn by themselves: no hidden figure decides. It takes the place of one of the three in use,
which stays known, or a place free; where a master's technique is already in use, the new one takes
that place. It has the ranks, the power and the element it has for anybody else.

It is never dropped by a level, a growth or a set of techniques chosen by the game: while its
trainer has picked nothing it is the last of the three. It goes wherever the creature goes: the box,
the back room and back, a trial. It opens what yields to its element at the strength any other
technique needs, and no obstacle that asks for a signature technique. Its page and the list of its
techniques SHALL say that it is a master's and whose.

The saved creature has the field `taught` only when it holds one. A game saved without it loads as
it was, and a value that is no technique of a master, or one the creature learns by itself, is
read as none.

#### Scenario: what can be taught
- **WHEN** a creature is offered a technique it knows, or that it or a later form of it learns alone **THEN** it cannot be taught it, and every creature has at least two to choose from in every style
- **WHEN** a second technique is taught **THEN** it stands where the first did, and the first is no longer known
- *Verifies:* `test_a_creature_is_not_taught_what_it_learns_by_itself_now_or_later`, `test_teaching_puts_it_in_the_place_picked_and_keeps_the_others`,
  `test_one_taught_technique_at_a_time_and_the_new_one_takes_its_place`, `test_with_a_place_free_nothing_is_left`,
  `test_a_taught_one_left_out_by_its_trainer_stays_known_and_a_new_one_takes_any_place`

#### Scenario: it lasts
- **WHEN** the creature rises to the last level, grows, or is given its techniques by the game **THEN** the taught one is still among them
- **WHEN** it is saved, put in the box, put up in the back room or copied for a trial **THEN** it keeps it
- **WHEN** a game from before the masters is loaded, or the field makes no sense **THEN** the creature is whole and has none
- *Verifies:* `test_growing_and_learning_never_drop_it`, `test_left_to_itself_or_trained_it_keeps_the_taught_one_beside_its_hits`,
  `test_it_goes_wherever_the_creature_goes`, `test_the_saved_game_keeps_it_in_one_field_only_when_there_is_one`,
  `test_a_field_that_makes_no_sense_leaves_the_creature_whole`, `test_the_card_says_who_taught_it`

#### Scenario: the ways it opens
- **WHEN** every creature within reach is taught everything the masters met so far teach **THEN** no place of the road opens before its stage
- **WHEN** a creature is taught a technique of an element an obstacle yields to **THEN** it opens it at the strength the obstacle asks, and the back room does not take the last one that can
- *Verifies:* `test_what_a_master_teaches_opens_no_place_before_its_stage`, `test_a_taught_technique_opens_what_yields_to_its_element_and_asks_the_same_strength`,
  `test_two_of_a_kind_are_told_apart_when_only_one_was_taught_what_opens_a_way`
