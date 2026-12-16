# ADDED Requirements

### Requirement: The opening at home

A new game SHALL start in the player's room in Coslada, not on the farm: the mother is there, gives
the letter, and the goal becomes the farm. Leaving home before the first lillomon SHALL go straight
to the farm, since the streets between are no place without one. On the first arrival Aunt Tere
SHALL introduce the lillomon in a full-screen scene before she greets the player. A game already
saved SHALL continue where it was, without the opening.

#### Scenario: at home
- **WHEN** a new game begins **THEN** the player stands in their room with their mother, who gives the letter, and the goal names the farm
- *Verifies:* `test_a_new_game_starts_at_home_with_the_letter`

#### Scenario: out to the farm
- **WHEN** the player leaves home with no lillomon **THEN** they arrive at the farm, not in Valleaguado
- **WHEN** the player leaves home with one **THEN** they are on their doorstep, as before
- *Verifies:* `test_leaving_home_the_first_time_goes_to_the_farm`

#### Scenario: the introduction
- **WHEN** the player first arrives at the farm **THEN** Aunt Tere introduces the lillomon once, in the words for a girl or a boy
- *Verifies:* `test_aunt_tere_introduces_the_lillomon_once`

#### Scenario: a game from before
- **WHEN** a game saved before the opening existed is continued **THEN** it goes on from its place, with no opening
- *Verifies:* `test_a_saved_game_skips_the_opening`
