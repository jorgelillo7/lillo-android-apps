# Capability: look

- **Source:** `engine/league-cards/game/palette.gd`, `engine/league-cards/view/models.gd`
- **Verified by:** `engine/league-cards/tests/test_palette.gd`, `engine/league-cards/tests/test_footballer.gd`

---

### Requirement: Kits and text read for everyone

Every seat SHALL have a kit; every kit SHALL stand out on the pitch; the two teams of any match
SHALL look apart for every kind of colour vision; white text SHALL read on every seat's fill.

#### Scenario: colours
- **WHEN** any seat is drawn **THEN** it has a kit that stands out on the grass
- **WHEN** any two seats meet **THEN** their kits look apart, also with colour-blindness
- **WHEN** white text sits on a seat's colour **THEN** it meets the contrast floor
- *Verifies:* `test_every_seat_has_a_kit`, `test_every_kit_stands_out_on_the_pitch`,
  `test_both_teams_of_any_duel_look_apart_for_everyone`, `test_white_text_reads_on_every_seat_fill`,
  `test_type_colours_stay_apart_for_everyone`, `test_a_stars_cap_stands_out_on_every_kit`

### Requirement: The footballer moves as asked

The footballer SHALL carry its clips with the right ones looping, stand as tall as asked, and the
kick SHALL send the right foot forward at contact and bring it home.

#### Scenario: footballer
- **WHEN** the footballer is built **THEN** idle, run, celebrate, cry and cheer loop and the rest play once
- **WHEN** it is asked for a height **THEN** it stands that tall
- **WHEN** it kicks **THEN** the right foot is forward at contact and back at the end
- *Verifies:* `test_the_footballer_has_its_clips_and_the_right_ones_loop`,
  `test_a_footballer_stands_as_tall_as_asked`,
  `test_the_kick_sends_the_right_foot_forward_at_contact_and_brings_it_home`
