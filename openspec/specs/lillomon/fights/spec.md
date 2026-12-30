# Capability: fights

Turn-based fights between the player's team and a wild creature or a trainer's team: ten elements,
breath spent by techniques, states, treats that make a beaten wild creature join, and what a win
teaches.

- **Source:** `engine/lillomon/game/battle.gd`, `engine/lillomon/game/elements.gd`,
  `engine/lillomon/game/techniques.gd`, `engine/lillomon/game/items.gd`, `engine/lillomon/view/battle_view.gd`
- **Verified by:** `engine/lillomon/tests/`; each scenario names its tests, and `scripts/check_specs.py` checks that they exist

---

### Requirement: Elements and temperaments

A technique SHALL hit a creature of an element it beats harder and one it is weak to softer. Against
a creature of two elements the two effects multiply, never beyond half or double, and one strong
with one weak SHALL read as neither. A technique of any of its user's own elements hits harder. A
temperament adds a little against the one it beats. The whole chart, each element with the ones it
hits hard and the ones that hit it hard, and the three temperaments as a triangle with an
arrow from each to the one it beats, SHALL be on one page, opened
from the team screen, from a fight's help and by touching the foe's plate. Over a fight the rows of
the foe's elements SHALL stand out and a line over the chart
says which elements hit it hard.

#### Scenario: the chart, two elements and temperaments
- **WHEN** water hits fire and rock **THEN** the hit is doubled, and no more
- **WHEN** fire hits plant and water **THEN** it reads as neither strong nor weak
- **WHEN** the three starters meet at the same level **THEN** each beats one and loses to another
- **WHEN** the chart is opened from the team or from a fight **THEN** every element shows what the rules say, and back closes it
- **WHEN** the foe's plate is touched on the player's turn **THEN** the chart opens on the release with the foe's rows marked and what hits it hard over them, and nothing opens while a turn is told
- **WHEN** the chart or the help is opened over a fight upright, sideways, near-square or on a short upright screen **THEN** all of it shows
- *Verifies:* `test_the_chart_and_the_help_fit_every_screen_over_a_fight`, `test_the_chart_of_elements_opens_from_the_team_and_from_a_fight`,
  `test_a_touch_on_the_foe_s_plate_opens_the_chart_with_its_elements_marked`, `test_each_element_beats_what_the_chart_says_and_is_weak_the_other_way`,
  `test_two_elements_multiply_within_bounds_and_both_count_as_the_user_s_own`,
  `test_the_three_starters_beat_each_other_in_a_ring`, `test_a_temperament_adds_a_little_against_the_one_it_beats`

### Requirement: Breath, rest and order

A technique SHALL cost breath by its rank and never be used without enough; resting goes first,
lets half the hit taken through, gives half the bar back and makes the creature's next hit land
half as hard again. A creature that comes in for another SHALL take that turn's hit as one resting does. Then a technique that always goes first acts,
then the faster creature. The faster creature SHALL land critical hits more often, within a cap.

A fight SHALL be in the hour of one temperament: the early birds' from 6 to 14, the nappers' from 14 to
20, the night owls' from 20 to 6, and always the night owls' where the map's sky is night. A creature of
that temperament, the player's or the foe's, SHALL get one more breath back each turn, and nothing else
changes for it. Its temperament is shown lit, with the breath it brings, on its side of the fight, and its
page says which hours are its own.

#### Scenario: paying, resting and going first
- **WHEN** a creature rests with no breath **THEN** it gets half its bar back and takes a softer hit
- **WHEN** a creature hits after resting **THEN** that hit, and only that one, lands half as hard again
- **WHEN** the player changes creature **THEN** the one coming in takes about half of the foe's hit
- **WHEN** a slowed creature uses a technique that goes first **THEN** it acts before a faster foe
- **WHEN** a faster creature attacks **THEN** its critical chance is above the plain one and under the cap
- *Verifies:* `test_a_technique_spends_aliento_and_rest_gives_it_back`,
  `test_a_rest_goes_first_softens_the_hit_and_breath_comes_back`,
  `test_the_hit_after_a_rest_lands_half_as_hard_again_and_only_that_one`,
  `test_a_creature_that_comes_in_takes_the_hit_as_one_resting`,
  `test_the_player_chooses_the_rank_and_never_pays_more_than_they_have`,
  `test_the_new_jobs_do_what_they_say`, `test_the_faster_creature_lands_more_critical_hits`

#### Scenario: in its hour
- **WHEN** the hour is 0, 5, 6, 13, 14, 19, 20 or 23 **THEN** it is the night owls', the night owls', the early birds', the early birds', the nappers', the nappers', the night owls' and the night owls'
- **WHEN** a fight is in the early birds' hour **THEN** an early bird gets one more breath a turn, whichever side it is on, and a night owl does not
- **WHEN** a fight begins at the fair by the lake at nine in the morning **THEN** it is in the night owls' hour
- *Verifies:* `test_a_creature_in_its_hour_gets_one_more_breath_a_turn_whoever_s_it_is`,
  `test_a_fight_is_in_the_hour_of_the_clock_and_always_the_night_s_under_a_night_sky`

### Requirement: A beaten wild creature can join

A wild creature beaten SHALL wait for a treat or to be let go, once; a better treat and a win with
nobody fallen make it likelier to join, and so does each treat its kind has eaten from the player
and left, which is saved by kind and adds fifteen points to the next offer, never past the cap, until one of the kind joins: that spends it.
The screen SHALL say, before the offer, whether nobody of the player's fell and whether the kind
has eaten before; a creature beaten with no treat in the bag has that said. A species whose figure
is 0 never joins and does not wait. Without treats, or against a trainer, it just falls. A
capture teaches half of what a win does. When the team is full the creature goes to the box, and the
game SHALL then ask whether to swap it in, but only for a species the player never had or a creature
above the lowest of the team, and never for one a dummy brought. The question says when it comes worn
out, and a yes opens the box with it picked up and a controller's focus on the team.

#### Scenario: the offer
- **WHEN** a wild creature reaches no health and the player holds a treat **THEN** the fight waits for the treat or for letting it go
- **WHEN** a creature eats the treat and goes **THEN** its kind is noted in the saved game, the next of its kind is told so and is fifteen points likelier to join
- **WHEN** one of a kind that has eaten joins **THEN** what its kind had gained is spent, and no other kind's
- **WHEN** a species' figure is 0 **THEN** its chance is none whatever the treat, the win or what it ate
- **WHEN** a wild creature is beaten with no treat in the bag **THEN** the player is told there is nothing to offer
- **WHEN** the player lets it go **THEN** the fight is won and no treat is spent
- **WHEN** the creature joins **THEN** the team earns half the experience
- **WHEN** it joins with the team full **THEN** the capture is saved, then the game asks: a yes opens the box, back returns to the world and the swap is saved; a no leaves it in the box
- **WHEN** it is a species already had and no higher than the lowest of the team **THEN** nothing is asked
- *Verifies:* `test_the_swap_is_offered_only_for_a_new_species_or_a_stronger_creature`,
  `test_a_controller_starts_on_the_team_with_a_newcomer_in_hand`, `test_a_capture_with_the_team_full_may_be_swapped_in_at_once`, `test_a_no_leaves_the_capture_in_the_box`,
  `test_a_beaten_wild_creature_waits_for_a_treat_or_to_be_let_go`,
  `test_a_kind_that_ate_and_left_trusts_the_next_offer_more_and_a_figure_of_none_never_joins`,
  `test_the_trust_a_kind_gained_is_spent_when_one_of_it_joins`,
  `test_a_beaten_creature_with_no_treat_to_offer_is_told_so`,
  `test_a_treat_eaten_for_nothing_is_remembered_and_said_at_the_next_offer`,
  `test_letting_a_beaten_creature_go_wins_the_fight_and_keeps_the_treats`,
  `test_a_better_treat_and_a_clean_win_make_a_creature_likelier_to_join`,
  `test_without_treats_or_against_a_trainer_a_beaten_creature_just_falls`,
  `test_a_capture_teaches_half_of_what_a_win_does`

### Requirement: A dummy brings a wild creature for the collection

A dummy (chupete), given to a wild creature before it is beaten, SHALL win it over at once, without
a fight and without the creature acting: it comes at level 1 with its own temperament, the fight is
won and it teaches nothing. The map's rare creature, a trainer's creature and a beaten creature do
not take it. Shops sell it dear, at 150 coins, in Coslada and San Fernando.

#### Scenario: a creature for the collection
- **WHEN** the player gives a dummy as a wild fight begins **THEN** the creature joins at level 1 and the team earns nothing
- **WHEN** the wild creature is the map's rare one, a trainer's, or already beaten **THEN** the dummy cannot be given and none is spent
- *Verifies:* `test_a_dummy_wins_a_wild_creature_over_at_once_at_level_1_and_teaches_nothing`,
  `test_a_dummy_is_not_for_the_rare_one_a_trainer_s_or_a_beaten_one`,
  `test_a_dummy_from_the_bag_brings_a_wild_creature_home_at_level_1`,
  `test_the_rare_one_does_not_take_a_dummy`

### Requirement: Rewards and difficulty

Experience SHALL grow with a foe above the creature's level and shrink with one two or more below.
A creature that fought and stands earns all of it; one that watched, or fought and fell, earns half, the same
on every difficulty; one that was down before the fight earns nothing. A fallen creature that rises a level stays down.
The difficulty (gentle, normal, tough) is saved with its game, cannot change once the game has started and moves
how often a foe picks its best technique; gentle also takes a level from a leader's team and softens every foe's hit to 85 in 100, never the player's; the champion, played as on tough whatever the difficulty, hits in full. A new game asks for normal or tough before it starts.
No creature SHALL rise more than three levels in one fight, whatever its foes were worth.

#### Scenario: foes far above the team
- **WHEN** a team beats foes far above it, as the champion's are **THEN** each creature stops three levels over the one it came with, whether it fought or stayed behind
- **WHEN** the foes are those of the route **THEN** the reward is all of what the level gap gives
- **WHEN** a creature that has risen that far wins **THEN** the win is told with a line of its own, and nobody is told they gain nothing
- *Verifies:* `test_a_fight_never_lifts_a_creature_more_than_three_levels`,
  `test_a_win_that_can_teach_no_more_says_so_instead_of_giving_nothing`

#### Scenario: the highest level
- **WHEN** a creature at the highest level wins **THEN** it is given no experience and keeps none, and the win says it is already at the highest level
- **WHEN** a creature reaches the highest level in a fight **THEN** it is given only what it lacked to get there
- *Verifies:* `test_a_creature_at_the_highest_level_takes_no_experience_and_keeps_none`

### Requirement: Foes that play with their head

A leader on any difficulty, and every trainer on tough, SHALL change creature when the one out is
weak to either of the player's elements and another is not (once; twice on tough), eat a bocata
when low, and on normal and tough spend a turn raising a figure of its own or lowering one of the
player's when that figure is not moved yet, it is over half its health and it cannot finish the
player's creature. On tough a trainer leads with the creature best matched against the player's.
A wild creature never plays so. Raised and lowered figures show in the fight box.

#### Scenario: brains, not levels
- **WHEN** a trainer who is no leader fights on normal **THEN** it leads with its first creature
- **WHEN** the same trainer fights on tough **THEN** the creature that beats the player's leads
- **WHEN** a foe with its head holds a technique that raises a figure not yet raised **THEN** it uses it most turns, never twice over, and never when it can finish the player's creature
- *Verifies:* `test_on_tough_every_trainer_plays_with_their_head_and_leads_with_a_counter`,
  `test_a_foe_with_its_head_works_on_the_figures_when_it_pays`

### Requirement: Figures that rise and fall by steps

Attack, defence and speed SHALL move up to six stages each way in a fight, each stage less than the
one before: up to 1.4, 1.8, 2.1, 2.4, 2.6 and 2.8 times the figure, and lowered by the same
division. An ordinary technique moves one stage and a big one (Rally, Bluff) two, so every use does
something until the sixth or the third. The box shows the change as a percentage, and the technique's card says how many times it can be used.

#### Scenario: repeated raises
- **WHEN** Rally is used three times **THEN** the attack rises each time, and the third line says it is as far as it goes
- **WHEN** it is used a fourth time **THEN** the line says it cannot rise any further
- **WHEN** a big raise is used one stage short of the limit **THEN** it moves that one stage
- **WHEN** both creatures show a state and three moved figures on a sideways or near-square screen **THEN** every button of the fight is whole on the screen and neither status box covers the other
- *Verifies:* `test_a_stat_that_can_go_no_further_says_so`,
  `test_the_buttons_of_a_fight_stay_on_every_sideways_screen_with_every_chip_up`,
  `test_each_stage_moves_a_stat_less_than_the_one_before`

### Requirement: A fight fits every screen

Every choice of a fight SHALL be whole on the screen and clear of the others, on a phone, a tablet and
a foldable, both ways round. On a screen too short to stack them (an unfolded foldable upright), the
techniques SHALL stand side by side as they do sideways.

#### Scenario: a foldable's screens
- **WHEN** a wild fight with every strength to choose from is shown on 1:1, 10:9, 4:3 and 16:10 screens, both ways round, in either language **THEN** every button is whole on the screen and none lies on another
- *Verifies:* `test_every_choice_of_a_fight_is_on_a_foldable_s_screens`

### Requirement: The floor behind a fight starts behind the far creature

Every picture behind a fight SHALL have a floor line, the share of its height from which there is only
ground. On any screen the picture SHALL be placed with that line behind the far creature's feet, so that
no creature stands on a wall or a piece of furniture: the picture moves up for it, and grows keeping its
shape when moving would leave the screen bare. It SHALL never be stretched and never leave a bare band
above the fight's base.

#### Scenario: every picture on every shape of screen
- **WHEN** the pictures of `assets/battle` are listed **THEN** each has its floor line and no line is of a picture that does not exist
- **WHEN** any of them is placed on an upright or sideways phone, a tablet either way or an unfolded foldable, with the far creature's feet anywhere from a fifth to half way down **THEN** its floor starts at or above those feet, it keeps its shape and its grain, and it covers the screen from the top down to the base and from side to side
- *Verifies:* `test_every_backdrop_has_its_floor_line_and_the_floor_starts_behind_the_far_creature`

### Requirement: Things explained when they first show

A fight SHALL explain breath, resting, the arrow on a technique, the choice of strength, a creature
in its hour, the spark of a reaction and a leader's called move the first time each shows, in one line, and never again in the same saved game. Each such line is
something Aunt Tere always says. The fight's help, under its techniques, SHALL say what the mark
beside a temperament means: up, it hits this foe a little harder; down, a little softer.
A technique's button SHALL attack wherever it is tapped; held down, it SHALL open that
technique's card instead.

#### Scenario: once each, in the turn that shows it
- **WHEN** a fight's turn is the first to show breath, an empty breath, an arrow, strengths or the player's creature in its hour **THEN** its line is the tip, and a tip already given is not given again
- *Verifies:* `test_a_fight_explains_each_thing_once_when_it_first_shows`

#### Scenario: a technique's own card
- **WHEN** a technique's button is tapped, anywhere on it **THEN** it attacks
- **WHEN** it is held down **THEN** that technique's card opens alone, and letting go attacks nothing; the fight's help says so
- **WHEN** a creature can choose its strength **THEN** the strengths are numbered 1, 2, 3 and the one chosen is marked; every other button of the fight is a whole finger tall
- **WHEN** the strengths are shown on a tall upright phone **THEN** they are a whole finger tall too, and only the chosen one is filled in gold
- *Verifies:* `test_a_technique_held_down_opens_its_card_and_a_tap_anywhere_on_it_attacks`,
  `test_the_strengths_are_a_finger_tall_upright_and_the_chosen_one_is_filled`

#### Scenario: lines as somebody would say them
- **WHEN** a figure rises or falls **THEN** English says "Cangrillo's attack rises!" and Spanish "¡El ataque de Cangrillo sube!"
- **WHEN** an item is given, chosen for somebody or held out **THEN** it has its article in both languages: "Le das un bocata a Cangrillo."
- *Verifies:* `test_fight_lines_read_as_somebody_would_say_them_in_both_languages`

#### Scenario: the marks beside the temperament
- **WHEN** the fight's help is opened **THEN** a line under the techniques shows both marks and what each means
- **WHEN** any tip is read, in either language **THEN** it opens with Aunt Tere always saying it
- *Verifies:* `test_the_fight_s_help_says_what_the_marks_beside_the_temperament_mean`

### Requirement: A choice says what it does before it is pressed

A technique's button SHALL say, under its name, what it does at the strength chosen: a hit's element as
a word and its power, then the state it leaves or that it goes first; what a technique that does not hit
raises or lowers. Upright the choices are four cards two by two, the three techniques and Rest, each
with the small picture of its element on a tile at its left, its cost at the top right and its line
shortened to element and power; the whole card stays behind a hold. Over them, in one row, the
strengths are round stamps, the chosen one in gold, and team, bag and flee are small signs in the
colours of the road's, each with its picture over its word. One press of a card plays it. Sideways the
line shows where three such buttons fit; a smaller screen keeps the one-line button. A hit's edge against the foe is an arrow, with the word strong or weak beside it
upright, from the first time a species is met; when both of the foe's elements count the same way it has a
word and a colour of its own, or two arrows where no word fits, and the line that tells the hit says so. A technique the
creature has no breath for SHALL say so in place of that line, on a button plainly spent. Rest wears the
mark of breath, and when no technique can be paid a controller starts on it.

The button never tells what the rules keep back: the damage a hit will do, or the foe's health or breath
in numbers.

#### Scenario: the card on the button
- **WHEN** a fight is shown on a tall upright phone or a wide sideways screen **THEN** each technique's button says its line, a hit's with its element as a word and its power at the strength chosen, and a lower strength its own power
- **WHEN** any technique's line is written at any strength, in either language **THEN** it fits its button
- **WHEN** the creature has breath for no technique **THEN** each button says so and cannot be pressed, and Rest leads; with breath again, the techniques lead
- **WHEN** a hit would be strong against the foe **THEN** its button shows an arrow up and the word, met before or not
- **WHEN** both elements of the foe fall to the hit, or both withstand it **THEN** the button has the word for it, clear of the technique's line
- **WHEN** the fight is shown on a phone upright and sideways, a tablet and a near-square screen, in either language **THEN** every button is whole and apart, a name keeps clear of its cost and its mark, and the boxes stay over the words
- **WHEN** any technique's name or line is written on a card half the screen wide, in either language **THEN** it fits, and the name ends before the cost
- **WHEN** a controller is used, upright or on a handheld's sideways screen **THEN** every choice takes the focus, is reached from the others and is whole on the screen
- **WHEN** the fight is shown upright **THEN** the grid holds three techniques and Rest two by two, every card a finger tall with its picture, each of the eleven elements has a picture, and the small signs are a finger wide
- *Verifies:* `test_a_technique_s_button_says_its_element_its_power_and_what_it_does`,
  `test_upright_the_choices_are_four_cards_two_by_two_with_their_pictures`,
  `test_every_name_and_line_fits_a_card_half_the_screen_wide`,
  `test_a_controller_reaches_every_choice_of_a_fight`,
  `test_every_technique_s_line_fits_its_button_in_both_languages`,
  `test_a_technique_that_cannot_be_paid_says_so_on_its_button`,
  `test_a_hit_s_edge_is_told_with_a_word_the_first_time_a_foe_is_met`,
  `test_the_fight_s_buttons_fit_a_phone_upright_and_sideways_in_both_languages`

### Requirement: The boxes tell both teams and the player's own numbers

Each bar of a status box SHALL have its mark in front, a heart for health and a gust for breath, so
that no bar is told by its colour alone. The player's own health and breath are written in numbers
beside their bars and follow them; the foe's bars have none. A team of more than one SHALL be counted
in a slim row over its creature's name, the player's as well as a trainer's, so the name is whole with a team of six (on a screen laid out in rows they share the name's line while they fit), in seals with a paw: whole for one
standing, grey and split for one fallen, a ring round the one that is out. The player's own seals
also tell one under half its health, with a bite out of it, and one with a state, with a dot in the
state's colour; a foe's tell only standing, out and fallen. A hit's number is larger with an arrow up when it read as
strong, and smaller with an arrow down when weak.

#### Scenario: marks, numbers and seals
- **WHEN** teams of one, two, four and six with the longest names, a state and every figure moved meet, wild and with a trainer, in either language, on three upright screens, three wide sideways ones, a 16:10 tablet and a fold **THEN** each name is whole, no plate is over the other, over a creature's face or the trainer's, and every choice keeps the margins at both sides and at the foot; on a sideways screen under 1000 wide the trainer's figure is not drawn, and the plates have its room
- **WHEN** a pair of trainers, or one drawn from the walking sheet, brings six against six on a tablet, a wide sideways screen and upright **THEN** the figure is whole on the screen and no plate is over a face
- **WHEN** a controller is used on a fold, a tablet, a wide sideways screen and upright **THEN** every choice is reached by the neighbours set for it, and right of the last strength is the next choice of its row
- **WHEN** the screen is laid out again while a turn is told **THEN** the choices stay resting
- **WHEN** a trainer's fight is shown upright or sideways **THEN** both health bars and both breath bars have their marks, the player's box says its health and breath in numbers and the foe's says none
- **WHEN** the player brings three creatures, one of them fallen **THEN** three seals stand on the plate, one grey and split; a creature alone, and a wild one, are not counted
- **WHEN** both teams hold one hurt, one with a state and one fallen **THEN** the player's seals show all four shapes and the foe's only standing and fallen
- **WHEN** the player's health bar goes down **THEN** its number goes down with it
- **WHEN** a hit reads as strong, weak or plain **THEN** its number has an arrow up, an arrow down or none
- **WHEN** a child brings a creature taller than them on a sideways screen **THEN** their head and chest are seen beside it, or in front of it where the screen has no room beside; a grown trainer stays behind, head over the creature
- **WHEN** a pair brings a creature that would cover the second of them on a sideways screen **THEN** the first stays where they stand and the second steps out to the creature's other side, or in front of its far end where the screen has no room beside, as tall and on the same line; upright, and with one trainer alone, the picture is one as it was
- **WHEN** the creature before a pair changes in mid-fight **THEN** the two part before one that would cover the second and are one picture again before one that does not
- *Verifies:* `test_the_boxes_count_both_teams_and_number_only_the_player_s_own_bars`,
  `test_the_teams_are_counted_in_seals_and_only_the_player_s_tell_who_is_hurt`,
  `test_full_teams_fit_every_screen_in_spanish`, `test_full_teams_fit_every_screen_in_english`,
  `test_a_controller_walks_to_every_choice_by_the_neighbours_set`,
  `test_laid_out_again_in_mid_turn_the_choices_stay_resting`,
  `test_a_pair_and_a_trainer_from_the_walking_sheet_stand_whole_with_full_teams`,
  `test_a_child_is_seen_head_and_chest_beside_a_creature_taller_than_them_on_a_sideways_screen`,
  `test_both_faces_of_a_pair_are_seen_beside_a_creature_taller_than_them_on_a_sideways_screen`,
  `test_the_pair_parts_and_joins_again_as_the_creature_before_them_changes`,
  `test_a_strong_hit_s_number_carries_a_mark_and_a_plain_one_none`

### Requirement: A fight is staged near and far

Upright, the player's creature SHALL stand near, at the lower left and seen from behind, and the foe
far, at the upper right, with its trainer behind it and the ground reaching from one to the other;
the far one's feet stand about the middle of the scene and never further over the near one's head than a fifth of it, so the two face each other and the spare height is shared by sky and ground. Each status box is a plate on a post beside its
creature: the foe's, in the blue of the road's signs, at the left of the foe, and the player's, on
paper, at the right of their own. A leader's call is a yellow warning sign on the foe's plate.
Sideways, on a screen at least one and a half times as wide as it is tall, the fight is staged the
same way over the whole screen, floor included: the near creature at the left with its feet over the
words, the far one up at the right over the four cards with its trainer behind, each plate beside its
creature, the strengths and the small signs in one row over the cards. On a sideways screen nearer
square each plate hangs over its creature and the buttons lie in rows. A creature is drawn by its
class (see creatures), larger near than far, in whole screen pixels. No plate SHALL cover any part of a creature or a
trainer's face, and no creature is cut by the screen or stands over the other: one that would is
moved aside while there is room and gives up a pixel at a time when there is not.

The trainer steps in behind their creature, the plates, the words and the buttons come up after the
creatures, and the screen gives a little with each hit. None of it holds a choice up, and none of it
plays when effects are hurried.

#### Scenario: plates, sizes and the entrance
- **WHEN** a trainer's fight with every chip up is shown upright on a long, a usual and a short screen, in either language, between the smallest and the largest creatures and between two giants **THEN** the foe's plate is at the left and the player's lower at the right, both whole, both creatures are whole, no plate covers a creature or the trainer's face, and the near one does not stand over the far
- **WHEN** a trainer's fight with every chip up is shown on a wide sideways screen, in either language, between small and giant creatures **THEN** the scene reaches the foot of the screen, the near creature is at the left, lower than the far and over the words, the far one is at the right over the choices, the player's plate is at the right of their creature and the foe's at the left of the foe, plates, creatures, words and buttons are whole, no plate covers a creature, the choices or the trainer's face
- **WHEN** a wild or a trainer's fight is shown upright on a long, a usual and a short screen, between small and giant creatures **THEN** the far one's feet are about the middle of the scene, the near one's at its foot, the bare ground between the near one's head and the far one's feet is under a fifth of the scene, and the far one and its plate are whole
- **WHEN** a fight with three strengths and every sign is shown upright on four heights, or sideways on a wide screen, with and without a cutout **THEN** every choice keeps the margins, and sideways the block of choices is as wide and ends at the same margin as with few signs
- **WHEN** each tip, and then one word, is said on a wide sideways screen and upright, in either language **THEN** it takes three lines at most sideways and four upright, the strip of words keeps its height up to three lines and the near creature is where it was once one word is said
- **WHEN** the same fights are shown sideways on a nearer-square screen **THEN** each creature is whole and clear of its own plate, and neither stands over the other; on a folded screen this holds without the chips of states and figures, and not for a picture on the larger grid
- **WHEN** the same creature stands near and far **THEN** it is larger near; a hand-long one near is still smaller than a wall far; a picture pixel takes a whole number of screen pixels; what is aimed at a creature lands on its drawn part, and its shadow is as wide as it
- **WHEN** a fight is left alone, and after its words grow to three lines and back to one **THEN** no creature changes size or place from one moment to the next
- **WHEN** a fight arrives at the usual speed **THEN** a choice can be made at once and everything is in place in well under a second
- *Verifies:* `test_upright_each_plate_stands_beside_its_creature_and_covers_neither`,
  `test_sideways_every_creature_stands_whole_under_its_own_plate`,
  `test_sideways_the_scene_takes_the_whole_screen_and_the_plates_stand_beside`,
  `test_upright_the_two_face_each_other_with_little_bare_ground_between`,
  `test_upright_every_choice_keeps_the_bottom_margin_on_every_screen`,
  `test_sideways_the_choices_keep_their_width_and_their_margin_whatever_they_hold`,
  `test_the_words_of_a_fight_fit_a_strip_that_keeps_its_height`,
  `test_a_creature_is_drawn_by_its_metres_and_larger_near_than_far`,
  `test_a_creature_keeps_its_size_from_one_moment_to_the_next`,
  `test_a_fight_arriving_never_holds_a_choice_up`

### Requirement: Whoever decides the fight is left standing

Once the last creature of one side has fallen the fight is decided: what is still due in that turn, the
recoil of the blow that did it or a burn, SHALL be paid as always but SHALL leave the last creature of the
other side with 1 health at least. When both last creatures burn, the foe's burn SHALL come first. So the
two sides are never down together, and whoever landed the deciding blow, player or foe, wins. While the
fight goes on, or with somebody left on the bench, recoil and burns knock out as ever.

#### Scenario: the last blow
- **WHEN** the blow that knocks out the foe's last creature would knock out its user, the player's last, by recoil **THEN** the user is left with 1 health and the fight is won
- **WHEN** the foe's last creature does the same to the player's **THEN** it is left with 1 health and the fight is lost
- **WHEN** the winner's last creature burns at the end of that turn **THEN** it is left with 1 health
- **WHEN** both last creatures burn **THEN** the foe falls first and the player wins
- **WHEN** another foe is to come, or somebody is on the bench **THEN** recoil knocks out its user
- *Verifies:* `test_the_recoil_of_the_blow_that_wins_leaves_its_user_standing`,
  `test_the_recoil_of_the_foe_s_winning_blow_leaves_it_standing_too`,
  `test_a_burn_never_takes_the_last_one_standing_once_the_fight_is_decided`,
  `test_when_both_last_ones_burn_the_foe_falls_first_and_the_player_wins`,
  `test_recoil_and_burns_still_knock_out_while_the_fight_goes_on`, `test_random_fights_never_break_the_rules`

### Requirement: States that work on the fight

Besides burnt, soaked, tangled and stunned, a creature SHALL be able to be winded (three turns:
no breath back at the end of the turn, and half of a rest's), spooked (two turns: its highest
unlocked strength is out of reach, which is nothing to a creature with one), dazzled (two
turns: its hits are never strong by element and never critical) or marked (three turns: the next
hit it takes counts double, and that spends the mark). A creature holds one state at a time, a
wedge of tortilla clears any of them, and each has its name, what it does and its colour in
both languages.

#### Scenario: the four
- **WHEN** a winded creature rests **THEN** it gets half of a rest's breath and none at the end of the turn
- **WHEN** a spooked creature of three strengths is told to use the third **THEN** it uses the second
- **WHEN** a dazzled creature hits a foe weak to its element **THEN** the hit counts as plain, and is never critical
- **WHEN** a marked creature is hit **THEN** the hit counts double, the fight says it was marked and not that the hit was critical, and the mark is gone; unhit, it goes in three turns
- *Verifies:* `test_a_winded_creature_gets_no_breath_back_and_half_a_rest`,
  `test_a_spooked_creature_cannot_reach_its_highest_rank`,
  `test_a_dazzled_creature_hits_plain_and_never_critical`,
  `test_a_marked_creature_takes_one_critical_hit`, `test_every_state_has_its_words_and_its_chip`

### Requirement: Support techniques that leave a sure mark

Seven techniques SHALL be support ones: a soft hit that always leaves its state on a creature
that has none. Six go by rank (power 35, 50 and 70, breath 2, 3 and 5): Rociada / Soaking (water,
soaked), Chamusquina / Singe (fire, burnt), Enredo / Tangle (plant, tangled), Secarral / Dry
Waste (earth, winded), Contraluz / Backlight (light, dazzled) and El Coco / Bogeyman (darkness,
spooked). Fichar / Single Out (no element, power 20, breath 2) goes first and leaves its target
marked. A support technique is never one of a creature's two main hits, neither left to itself
nor trained, and never counts as its hardest hit; a creature that knows three others uses it
only when the player picks it on its page, so no foe carries one unless its team says so. Each
starter's line learns one at level 6 (Cangrillo's Rociada, Chispín's and Lagarroca's Fichar) and
the other lines of those elements theirs at 14.

#### Scenario: a mark that never fails
- **WHEN** any support technique hits a creature with no state, at any strength **THEN** the creature has that state
- **WHEN** the four new states are looked for **THEN** a technique gives each
- **WHEN** a slower creature uses Fichar **THEN** it acts first and the foe is marked
- *Verifies:* `test_a_sure_mark_always_leaves_its_state`,
  `test_single_out_goes_first_and_spends_its_mark_on_the_next_hit`

#### Scenario: said in whole phrases
- **WHEN** a technique that always leaves its state is read on a creature's page **THEN** it says it always leaves it, with no odds, in both languages
- **WHEN** what a state does is read in English **THEN** each phrase has its own subject, and the mascot's temperament reads "is an early bird"
- **WHEN** the names of techniques and dons are compared **THEN** none is shared
- *Verifies:* `test_a_technique_s_page_says_what_its_state_does_in_a_whole_phrase`

#### Scenario: it is a choice
- **WHEN** any creature at any level is left to itself or trained **THEN** it keeps two main hits when it knows two, and no support technique while it knows three others
- **WHEN** a starter reaches level 6 **THEN** it learns one support technique, keeps the three it used, and can be given the new one
- *Verifies:* `test_a_support_technique_never_takes_a_main_hit_s_place`,
  `test_each_starter_learns_a_support_technique_at_level_six`

#### Scenario: a foe marks once
- **WHEN** a foe that plays with its head faces a creature with no state that it cannot finish **THEN** it may open with its support technique
- **WHEN** that creature has a state, or has been marked already in this fight **THEN** the foe does not use it
- **WHEN** a mark would spook a creature of one strength **THEN** it is not worth using
- *Verifies:* `test_a_foe_with_its_head_opens_with_a_mark_when_it_pays`

### Requirement: A state reacts with the element that beats its own

Every state but marked SHALL belong to an element, whose colour its chip wears: burnt to fire, soaked
to water, tangled to plant, stunned to lightning, winded to earth, dazzled to light, spooked to
darkness, ruffled to wind, cornered to rock and dented to metal. A hit of an element that beats the
state's own SHALL land half as hard again and end the state. While a technique would react, its
button shows a spark; the turn's line says the state is gone.

#### Scenario: lightning on a soaked creature
- **WHEN** a lightning hit lands on a soaked creature **THEN** it does half as much again and the creature is no longer soaked
- **WHEN** fire or metal hits a tangled one **THEN** it reacts; water on a soaked one does not, and nothing reacts with a mark
- **WHEN** a technique of the creature that is out would react for the first time **THEN** the turn's tip says what the spark means
- *Verifies:* `test_a_hit_that_beats_the_element_of_a_state_reacts`, `test_a_reaction_ends_the_state_and_the_turn_says_which`,
  `test_every_state_but_the_mark_belongs_to_an_element_and_wears_its_colour`, `test_the_first_technique_that_would_react_brings_its_tip`

### Requirement: Marks of wind, rock, lightning and metal

Four more support techniques SHALL leave a sure state, each learnt at level 14 by the lines of its
element and used only when picked: Despeine / Bad Hair Day (wind) leaves its target ruffled for three
turns, its don and its temperament's gift doing nothing; Corral / Rock Pen (rock) leaves it cornered
for three turns, unable to be changed for another unless it falls; Abollón / Big Dent (metal) leaves
it dented for three turns, hit as if it neither rested nor had raised its defence; Calambrazo / Buzzer
(lightning) leaves it stunned, and is not worth using on one that cannot be stunned.

#### Scenario: the three new states
- **WHEN** a ruffled creature's don is asked for **THEN** it has none until it gets over it
- **WHEN** the player asks to change a cornered creature **THEN** the change is refused, no turn passes and a line says why; one that has fallen is replaced as ever, and a cornered leader's creature stays out
- **WHEN** a dented creature with raised defence is hit **THEN** the raise does not count
- **WHEN** one of the three lands for the first time in a saved game **THEN** its line says what it does, and never again
- **WHEN** the team is asked for while the creature out is cornered **THEN** a line says why it stays and the team does not open
- *Verifies:* `test_wind_rock_lightning_and_metal_each_have_a_mark_their_lines_learn`, `test_no_creature_left_to_itself_uses_a_new_mark`,
  `test_a_ruffled_creature_s_gift_does_nothing_until_it_gets_over_it`, `test_a_cornered_creature_cannot_be_changed_for_another`,
  `test_a_dented_creature_takes_hits_through_its_rest_and_its_raised_defence`, `test_the_sure_stun_is_not_worth_using_on_one_that_cannot_be_stunned`,
  `test_the_fight_shows_a_called_move_a_spark_and_what_a_new_state_means`

### Requirement: A leader calls its move

In a leader's fight on gentle and normal, what the foe's creature does SHALL be settled a turn ahead and shown on its side
as a chip: a technique by name, a rest, a change or a snack. The chip stands out from the others, ink
with a gold edge, and upright it has a line of its own. The creature does what it called; a
technique it can no longer pay for becomes a rest, and a change is not made by a creature cornered
since. No other foe calls its moves, and on tough no leader does: knowing the play is worth
most where the foe plays best.

#### Scenario: called, then done
- **WHEN** a leader's creature has called a technique and can pay for it **THEN** it uses that technique on the next turn
- **WHEN** it called a change and has been cornered since **THEN** it does not change
- **WHEN** a trainer who is no leader fights, or a leader on tough **THEN** nothing is called
- **WHEN** a call is up on an upright phone beside a state and the other chips **THEN** no other chip shares its line and it is whole inside the box
- *Verifies:* `test_a_called_move_stands_on_a_line_of_its_own_upright`, `test_a_leader_s_creature_does_what_it_called_the_turn_before`, `test_only_a_leader_calls_its_moves_and_the_tip_comes_with_the_first`,
  `test_a_change_called_by_a_creature_cornered_since_is_not_made`, `test_the_fight_shows_a_called_move_a_spark_and_what_a_new_state_means`

### Requirement: A gift by temperament

Beside its line's don a creature SHALL have the gift of its temperament: an early bird acts first on
a fight's first turn (two early birds go by speed, and a rest still goes before); a napper's first
rest of a fight gives back 15 % of its health; a night owl left alone of a team of two or more hits
15 % harder. A ruffled creature has none. The creature's page says it beside its hour.

#### Scenario: the three gifts
- **WHEN** a slower early bird meets a faster napper **THEN** it acts first on the first turn, the turn says so, and from the second turn speed decides
- **WHEN** a napper rests for the first time in a fight **THEN** it gets health back, and not on its second rest
- **WHEN** a night owl's teammates have all fallen **THEN** it is marked as up late; one that came alone is not
- *Verifies:* `test_an_early_bird_acts_first_on_the_first_turn_and_only_then`, `test_a_napper_s_first_rest_of_a_fight_gives_health_back`,
  `test_a_night_owl_left_alone_of_its_team_hits_harder`

### Requirement: A turn is told as it happened

The fight SHALL tell a turn with the creatures that were out when each thing happened. A foe that
acts and falls in the same turn is named itself in its own line, and the next creature's name,
chips and bars SHALL wait until it comes out.

#### Scenario: acts, then falls
- **WHEN** a trainer's first creature acts and is knocked out in the same turn **THEN** its line names it, nothing names the second creature before "comes out", and the card stays the first one's until then
- *Verifies:* `test_a_foe_that_acts_and_falls_in_the_same_turn_is_named_itself_not_the_next_one`

### Requirement: Attacks on screen

Every element SHALL have its own attack drawn on screen, a launch sound and an impact sound, and
an attack never holds the fight for a second. A signature technique SHALL first send a wave in
its element's colours across the whole fight, itself under a second, which no other technique
does; with the fast text it is a flash and takes no time. The wave SHALL carry the front picture
of the creature whose signature it is. Sideways, where the status boxes sit close over the
creatures, an attack's arc SHALL stay under them.

#### Scenario: nothing missing
- **WHEN** any technique family is looked up **THEN** its element has colours and both sounds
- *Verifies:* `test_every_element_has_its_attack_its_colours_and_two_sounds`

#### Scenario: a signature's wave
- **WHEN** a signature is used **THEN** its wave crosses the fight before the attack flies, with its creature's picture in it, and is gone once the turn is over
- **WHEN** any other technique is used, or a signature with the fast text **THEN** no wave is drawn
- *Verifies:* `test_only_a_signature_sends_its_wave_across_the_fight_and_a_hurried_one_only_flashes`

#### Scenario: an arc under the boxes
- **WHEN** an attack is given a ceiling **THEN** the top of its arc is lowered to it and nothing of its path rises over it
- **WHEN** the fight is upright **THEN** there is no ceiling
- *Verifies:* `test_an_attack_s_arc_stays_under_the_status_boxes_when_told_a_ceiling`

Every creature SHALL have fighting poses of its own, shown in place of its picture as it winds
up, strikes and is hit.

#### Scenario: poses for all
- **WHEN** any creature of the bestiary is looked up **THEN** it has a strip of three poses the size of its picture
- *Verifies:* `test_every_creature_has_its_fighting_poses`

#### Scenario: a pose keeps the creature's size
- **WHEN** the figure drawn in each pose of any creature is measured against its still picture, from the front and from behind **THEN** it is between six tenths and fourteen tenths as tall, so the creature does not shrink or swell as it attacks or is hurt
- *Verifies:* `test_a_pose_is_as_big_as_the_picture_it_replaces_from_the_front_and_from_behind`

#### Scenario: feet on the ground
- **WHEN** a creature whose picture is drawn above the foot of its frame is shown in a fight, from the front or from behind **THEN** it is moved down by the clear rows under its feet, so it stands on its shadow like its poses do
- *Verifies:* `test_a_creature_drawn_above_the_foot_of_its_frame_stands_on_the_ground_in_a_fight`

Each foe SHALL pay as it falls, once, so a creature can level up and evolve in the middle of a
fight and go on in its new form.

A new game reads its fight lines fast; a saved game keeps the speed it had.

#### Scenario: who earns what
- **WHEN** the first of two foes falls **THEN** its reward is given then, the creature that is out can evolve before the second comes, and the end of the fight pays only the rest
- **WHEN** two creatures sat out a won fight, on any difficulty **THEN** each earns half the reward
- **WHEN** a creature came out and fell in a won fight **THEN** it earns half, and if that lifts it a level it stays down
- **WHEN** a creature three levels under the foe fights **THEN** it earns more than the plain reward
- **WHEN** a saved game names an unknown difficulty **THEN** it loads as normal
- **WHEN** the same foe lands the same hit on gentle and on normal **THEN** on gentle it takes 85 in 100 of it, and the player's own hit is the same on both
- *Verifies:* `test_the_party_shares_the_reward_by_who_fought_and_by_the_level_gap`,
  `test_the_difficulty_is_saved_and_an_unknown_one_is_normal`,
  `test_each_foe_pays_as_it_falls_and_never_twice`,
  `test_a_creature_grows_and_evolves_as_a_foe_falls_not_after_the_fight`,
  `test_a_new_game_reads_fast_and_an_old_one_keeps_its_speed`,
  `test_on_gentle_a_foe_hits_softer_and_the_player_as_hard_as_ever`

### Requirement: What a level raises is seen

While the line that says the player's creature has risen a level is up, a card SHALL show its health, breath,
attack, defence and speed, each with a bar and what it gained; a figure that did not move is muted and one that
fell says by how much. Several levels at once are one card, from the first to the last. The card stands beside the
creature, takes no press, asks for none and goes with the line, which stays up twice its usual time, never under 1.6 seconds, or until a press.
It SHALL cover no creature, no plate, none of the words and none of the choices. A new form comes after the
card of the level, and has a card of its own of what the form raised.

A creature of the team that is not out SHALL have its level said in one line, with no figures, and one that
grows SHALL have a scene over the fight: its shape turns white, wavers between the two forms and stays the new
one, and a card says all that the win raised in it. The second to grow after the same win goes twice as fast, a
press cuts the wavering short, and with effects hurried nothing moves.

#### Scenario: the card of a level
- **WHEN** the creature that is out rises a level **THEN** one card says the level it left, the one it reached and what each figure gained, and it is gone with the line; experience that brings no level shows none
- **WHEN** it rises three levels at once **THEN** one card goes from the first to the last
- **WHEN** nobody presses **THEN** the line and its card go by themselves, later than a plain line does; **WHEN** somebody does **THEN** that one press sends both on
- **WHEN** a figure stays or falls **THEN** it says nothing, or how much it fell
- **WHEN** a level brings a new form **THEN** the first card counts the levels in the old form and the second what the new form raised, and the plate ends with the health of the new form
- **WHEN** the card is up on a phone upright or sideways, or on a wide screen, beside small and large creatures, with and without a trainer **THEN** it is whole on the screen and clear of the creature, both plates, the words and the choices
- *Verifies:* `test_the_figures_of_a_creature_are_those_of_its_form_and_level`,
  `test_a_level_shows_one_card_of_what_it_raised`,
  `test_the_line_of_a_card_waits_to_be_read_and_a_press_sends_it_on`,
  `test_several_levels_at_once_show_one_card_from_the_first_to_the_last`,
  `test_a_figure_that_falls_or_stays_is_said_so`,
  `test_a_new_form_tells_its_own_rise_after_the_level_s`,
  `test_the_card_covers_no_creature_no_plate_and_no_words`,
  `test_the_card_s_words_are_there_in_both_languages`

#### Scenario: one of the team that is not out
- **WHEN** one of the team that stayed behind rises a level **THEN** a line says so and no card comes up
- **WHEN** one of them grows **THEN** it has its scene and one card of all it rose, and whoever is out stays as it was
- **WHEN** two grow after the same win and the player keeps pressing **THEN** both have their scene and the fight goes on in a few seconds
- *Verifies:* `test_one_of_the_team_that_is_not_out_says_its_level_in_a_line_and_grows_in_a_scene`,
  `test_two_that_grow_after_a_fight_have_a_scene_each_and_a_press_cuts_them_short`

### Requirement: Leaders

A leader's strongest creature SHALL stand at level 11 plus 4 for each stamp the player holds, the
rest of its team keeping their steps and grown into their later forms. A leader changes creature
once when badly matched (twice on tough) and feeds its strongest a bocata when nearly down (two
on tough), except on gentle and, on normal, the first leader a player meets. Each of these plays on screen.
The player's change goes first: a foe that had planned its own on the same turn answers the creature
that has come in or, with no better answer, sends the one it had planned.

#### Scenario: a leader with its head
- **WHEN** the player holds three stamps **THEN** the leader's ace is at level 23
- **WHEN** the leader's creature is weak to the player's **THEN** it changes creature first, once
- **WHEN** its ace is nearly down and the player holds a stamp **THEN** it eats a bocata, once
- **WHEN** both sides change creature on the same turn **THEN** each has a creature out and the fight goes on
- *Verifies:* `test_a_leader_grows_with_the_stamps_held_and_plays_with_its_head`,
  `test_a_foe_and_the_player_may_change_creature_on_the_same_turn`,
  `test_random_fights_never_break_the_rules`,
  `test_a_leader_s_change_bocata_and_a_drained_breath_play_on_screen`

### Requirement: A leader met for a stamp is harder on normal and tough

A leader MAY bring, to the fight for its stamp on normal and on tough, a team so many levels over
the one of the requirement above: a number written with the leader for each of the two
difficulties, its strongest creature by a number of its own, and every creature grown into what it
is by then. The third to the ninth do, but the seventh; the third brings a tin snail in the place
of his alley cat on those two. The first two are as they were: a small team reaches them, and a
level more for them is a wall for it. Gentle SHALL bring the same team it did before, and a leader fought
again (a trial of the board, the Last Stage) the one written for it. Nothing follows the player's
level: a team that has trained more meets the same leader.

#### Scenario: more levels where the fight was never lost
- **WHEN** a game on gentle meets any leader **THEN** the team is the one it would be with nothing added
- **WHEN** a leader carries two more levels and one more for its strongest on normal **THEN** its team is two levels up and that one three, in their later forms
- **WHEN** a leader carries another team for the harder fight **THEN** it is brought on the difficulties named and the written one is kept for the rest
- *Verifies:* `test_a_leader_made_harder_is_the_same_on_gentle`,
  `test_a_leader_made_harder_brings_more_levels_on_normal_and_tough`,
  `test_a_leader_made_harder_can_bring_another_team_and_keeps_the_written_one`

### Requirement: Trials on the board of the Single Counter

Once the Lillostela is won, the Single Counter in the square of the Casa de los Sellos SHALL open and its
sign SHALL show a board of trials: fights already won, fought again under one condition for a fixed prize
written on the board. The conditions are: the bag shut; only the first two, three or four of the team; only creatures
that can grow and have never grown (which leaves out those of one form and the Wayfarers); the creatures
of one element left at home; a number of turns, after which a fight still on is lost. The foes stand one
level under the best creature that comes, never under their written levels, and play as leaders with their
own plans.

The last trial of the board is a row: every special trainer as they come back after the Lillostela,
each with their star alone, one after another with no rest between and under no other
condition. It polishes nobody's pin. Its card SHALL say no number, and a diploma won when the row
was shorter SHALL be kept, its prize paid once.

A trial SHALL be fought with rested copies of the creatures that come and with a bag of its own, and SHALL
teach nothing: won or lost, the player's team, bag and coins are as they were, nobody is sent to wake, and
there is no stake of any kind. The prize (coins, sometimes food, and a diploma) SHALL be given the first
time a trial is won and never again; a trial can be fought as often as wished. The board SHALL say, for
each trial, which of the player's creatures would come, and a trial nobody can come to cannot be picked,
though the focus of a controller passes over its row.

A fight MAY instead be lent creatures of the player's own, picked for it, with a bag of its own: then
only those fight, they are the creatures of the team and not copies, they learn, the mask counts and
the coins they put aside are paid, as in any fight, and the player's bag is not touched.

#### Scenario: what each condition lets in
- **WHEN** only first forms come **THEN** a creature that can grow and has not comes at any level, and a grown one, one of a single form and a Wayfarer do not
- **WHEN** an element stays at home **THEN** every creature with it, as first or second element, stays; with three coming, the first three of the team's order come
- **WHEN** the team for a trial is made **THEN** it is rested copies, and what happens to a copy happens to no creature of the player's; a shut bag is empty, and an open one is a copy without treats or what is only for the road
- *Verifies:* `test_first_forms_are_those_that_can_grow_and_have_not`,
  `test_an_element_stays_at_home_three_come_in_the_teams_order_and_the_rest_come_whole`,
  `test_a_trial_is_fought_with_rested_copies_and_a_bag_of_its_own`

#### Scenario: turns that run out, and nothing learnt
- **WHEN** a fight with a turn limit reaches it with a foe standing **THEN** it is over and lost; sending a creature in for a fallen one is not a turn, a fight won on its last turn is won, and a fight with no limit has none
- **WHEN** a fight teaches nothing **THEN** it gives no experience, as each foe falls or at its end
- *Verifies:* `test_a_fight_with_a_turn_limit_is_lost_when_the_turns_run_out`,
  `test_a_fight_that_teaches_nothing_gives_no_experience`, `test_a_trial_with_a_turn_limit_ends_when_they_run_out`

#### Scenario: the board
- **WHEN** the trials are listed **THEN** there are ten to twelve, each against people who exist and have a team, under one condition, with a prize, named and worded in both languages, and no word of them is of a game of chance
- **WHEN** the counter's sign is read without the Lillostela **THEN** it says it is closed and shows no board; with it, the board opens
- **WHEN** the board is shown **THEN** each trial says which creatures would come and why the others stay, and one nobody can come to cannot be picked
- **WHEN** teams are made for a small team and for one at the highest level **THEN** the foes are as written with their plans for the first, and one level under the best for the second
- **WHEN** the row is fought **THEN** as many fights follow as there are special trainers in the maps, each trainer with their star, the card naming no number, what a creature has lost in one it has lost in the next, and at the end the player's own are as they were
- *Verifies:* `test_every_trial_is_a_fight_that_exists_under_one_condition_with_a_prize_and_its_words`,
  `test_the_row_brings_the_whole_gang_one_after_another_with_no_rest`,
  `test_a_diploma_of_the_row_won_before_the_gang_grew_is_kept`,
  `test_the_counter_opens_with_the_lillostela_and_not_before`,
  `test_the_board_says_who_would_come_and_a_trial_nobody_can_come_to_cannot_be_picked`,
  `test_the_foes_stand_one_under_the_best_that_comes_and_never_under_what_is_written`

#### Scenario: a trial leaves only its prize
- **WHEN** a trial is won **THEN** its prize is given and saved once, and the team (health, experience, levels), the bag and the place are as before; a game closed during the fight has no prize; winning it again gives nothing
- **WHEN** a trial is lost **THEN** nothing is given or taken, nobody wakes anywhere else and the trial can be tried again
- *Verifies:* `test_a_trial_won_gives_its_prize_once_and_changes_nothing_else`,
  `test_a_trial_lost_leaves_the_game_as_it_was`, `test_a_prize_is_given_once`

#### Scenario: a fight lent the player's own creatures
- **WHEN** a fight is lent two creatures of the team as its own **THEN** only they fight, with the bag lent, the one that gains a level is the same creature the team and the saved game hold, whoever stayed out learns nothing, the mask counts and the coins put aside are paid
- **WHEN** a fight is lent creatures without that **THEN** they learn nothing, wear no mask, no coins put aside are paid and the team is as it was
- *Verifies:* `test_a_lent_fight_with_the_player_s_own_creatures_teaches_them_and_pays_as_any_fight`,
  `test_a_lent_fight_without_own_teaches_nothing_and_pays_nothing`

### Requirement: What a turn does from the first fight on

The chart of ten elements SHALL be fair: each loses to as many as it beats, and light and darkness only
touch each other. A technique SHALL be able to miss and to land a critical hit, and to leave a state
that wears off: a burn hurts at the end of the turn, a soaked creature is half as fast, a stunned one
loses its next turn and cannot be stunned again at once. Changing creature and using something from the
bag SHALL cost the turn; sending one in for a fallen one SHALL not, and nothing else can be done first.
The fight is lost only with the whole team down. An even fight SHALL last a few turns at every level,
and the first one, against the rival's better element, SHALL nearly always be won when played well.

#### Scenario: the chart and the hit
- **WHEN** the ten elements are read **THEN** each beats as many as it loses to, none beats itself, and light and darkness hit the other eight as anything does
- **WHEN** a creature hits one its element beats **THEN** it does over twice the harm it does to one that resists it
- **WHEN** a technique that lands 85 times in 100 is used many times **THEN** some miss, and a few are critical
- *Verifies:* `test_the_wheel_beats_two_and_loses_to_two_and_light_and_darkness_stand_apart`,
  `test_the_strong_element_hits_harder`, `test_a_technique_can_miss_and_can_land_a_critical_hit`

#### Scenario: states
- **WHEN** a creature burns **THEN** it is hurt at the end of the turn, until the burn wears off
- **WHEN** a creature is soaked **THEN** its speed is half
- **WHEN** a creature is stunned, by a quicker one or by a slower one **THEN** it loses one turn, comes round, and cannot be stunned for the next few
- **WHEN** a creature raises its defence **THEN** it takes less for that fight and as much as ever after it
- *Verifies:* `test_a_technique_can_leave_a_state_that_wears_off`, `test_a_soaked_creature_is_slow`,
  `test_a_stunned_creature_loses_its_turn`, `test_a_stun_from_the_slower_side_takes_the_next_turn`,
  `test_a_creature_cannot_be_stunned_twice_in_a_row`, `test_guard_raises_defence_for_the_fight_only`

#### Scenario: the team and the bag in a fight
- **WHEN** the player changes creature, or uses food or water **THEN** the foe still acts that turn
- **WHEN** a creature falls and others stand **THEN** one of them has to be sent in before anything else, for nothing, and a leader calls its move again for the one that comes in
- **WHEN** the last of the team falls **THEN** the fight is lost, a wild creature is offered nothing, and the save remembers the fight as fought
- **WHEN** one of the player's falls before a wild creature gives in **THEN** the win is not a clean one
- *Verifies:* `test_changing_creature_costs_the_turn_and_a_fallen_one_must_be_replaced`,
  `test_food_and_water_restore_and_cost_the_turn`,
  `test_a_call_is_made_again_for_the_creature_that_comes_in_for_one_that_fell`,
  `test_the_fight_is_lost_only_when_the_whole_party_is_down`,
  `test_a_creature_that_falls_to_a_burn_yields_too_and_a_lost_fight_offers_nothing`,
  `test_a_fallen_creature_of_the_player_s_spoils_the_clean_win`, `test_a_lost_fight_is_remembered_as_fought`

#### Scenario: how long a fight lasts
- **WHEN** two creatures of one level fight at 5, 12, 30 and 45 **THEN** it lasts between three and eight turns on average
- **WHEN** the first fight is played well with any starter **THEN** it is won at least eight times in ten, in a few turns
- *Verifies:* `test_fights_last_about_four_turns_at_every_level`, `test_the_first_fight_can_be_won_and_lasts_a_few_turns`

#### Scenario: a fight on any screen
- **WHEN** the phone turns in the middle of a fight **THEN** it is laid out again for the new shape, every button on it
- **WHEN** a creature carries every mark at once **THEN** they wrap inside its card, and the card keeps to its half
- **WHEN** a beaten wild creature waits with every choice open, or a called move and a creature up late are said, on any sideways screen **THEN** all of it is on the screen
- **WHEN** a button has one line **THEN** its mark, its spark and its name keep clear of each other
- **WHEN** a fight begins, or a button goes, while a step of the last attack or a held press is still to come **THEN** that step does nothing and no error is logged
- *Verifies:* `test_a_fight_is_laid_out_again_when_the_phone_turns`,
  `test_a_status_card_full_of_chips_wraps_and_stays_in_its_half`,
  `test_the_offer_to_a_beaten_wild_one_fits_every_sideways_screen`,
  `test_a_fight_with_a_called_move_and_a_night_owl_up_late_fits_every_sideways_screen`,
  `test_a_one_line_button_keeps_its_mark_clear_of_the_spark`,
  `test_a_step_of_one_fight_s_attack_does_nothing_in_the_next_fight`,
  `test_a_technique_button_gone_before_its_hold_ends_logs_no_error`
