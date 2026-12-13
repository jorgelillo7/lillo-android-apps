# Capability: creatures

The lillomon: their figures, growth, the techniques they learn and use, their dons, and the
bestiary and box that keep them.

- **Source:** `engine/lillomon/game/bestiary.gd`, `engine/lillomon/game/monster.gd`,
  `engine/lillomon/game/techniques.gd`, `engine/lillomon/game/save.gd`, `engine/lillomon/game/texts.gd`
- **Verified by:** `engine/lillomon/tests/test_rules.gd`

---

### Requirement: Growth

A creature SHALL gain levels with experience and grow into its line's next form at that line's own
level; lines do not all grow at the same levels. The mascot (Parlotín) SHALL grow into
a middle form (Parlanchón) at level 16 whatever its temperament, and that one into the form of its
temperament at level 32: Pregonal for an early bird, Siestal for a napper, Chulapal for a night owl (its id stays `verbenal`, so saved games and its pictures are untouched).
A game saved before the middle form existed SHALL load as it was: a Parlotín already past 16 grows
at its next level, and a form that grew at 16 stays grown.
One line caught before the first stamp (Cigüín) SHALL grow at level 10, within the demo's reach; the
first leader's team SHALL hold none of that line's grown forms.

#### Scenario: growing
- **WHEN** a creature reaches its line's level **THEN** it becomes the next form and keeps its don
- **WHEN** a Cigüín caught in the wetland reaches level 10 **THEN** it is a Cigoña
- *Verifies:* `test_one_line_caught_early_grows_before_the_first_stamp`, `test_a_creature_grows_and_evolves`, `test_a_line_is_known_by_its_first_form_and_grows_with_level`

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
hit), the choice is saved and survives growing. Untouched, it uses its newest hit of its own
element, its newest other hit and the newest of the rest. Every technique explains itself in both
languages. A technique learnt in a fight is announced, and once the creature knows more than it
uses the game says where to choose.

#### Scenario: picking three
- **WHEN** four techniques are picked, or none that hits, or one not learnt **THEN** the choice is refused and nothing changes
- **WHEN** nothing was picked **THEN** the creature uses three, two of them hits, one of its own element when it has learnt one
- **WHEN** a creature learns its fourth technique in a fight **THEN** the technique is named and its page is pointed to
- *Verifies:* `test_a_creature_learns_more_than_it_uses_and_its_trainer_picks_three`,
  `test_a_new_technique_is_announced_and_the_page_is_named_once_it_knows_too_many`,
  `test_every_element_has_two_families_with_different_jobs_and_names_in_both_languages`,
  `test_every_technique_explains_itself`, `test_a_technique_gains_a_rank_with_level`

### Requirement: Dons

Every line SHALL have one don, the same for all its forms, that bends breath, rest, states or
temperament and nothing else.

#### Scenario: the seven dons
- **WHEN** a creature with Siesta rests for the first time in a fight **THEN** its bar fills, and only that once
- **WHEN** a creature with Head start uses its first technique **THEN** it costs no breath
- *Verifies:* `test_each_don_bends_aliento_rest_states_or_temperament`

### Requirement: Pages, bestiary and box

Every species SHALL have a name, figures, a picture and a bestiary page in both languages. The
bestiary keeps what was met and what was had; the box opens anywhere and never takes the last
creature able to fight.

#### Scenario: whole and kept
- **WHEN** any species is read **THEN** it has every field, a page in Spanish and English and a don
- **WHEN** the last standing creature is sent to the box **THEN** it stays in the team
- *Verifies:* `test_every_creature_is_whole`, `test_every_species_has_a_bestiary_page_in_both_languages`,
  `test_both_languages_have_the_same_texts`, `test_the_bestiary_keeps_what_was_met_and_what_was_had`,
  `test_the_box_opens_anywhere_and_never_takes_the_last_fighter`
