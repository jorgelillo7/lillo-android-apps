# Capability: trophies

- **Source:** `engine/league-cards/game/progress.gd`
- **Verified by:** `engine/league-cards/tests/`

---

### Requirement: Divisions, records against friends and endings

A title SHALL move the player up one of five divisions (Tercera to Champions) and the Gran Llorón
SHALL move them down one, never below Tercera. Every tournament SHALL record its ending as seen,
the final won against which friend, and who knocked the player out; the nemesis SHALL be the
friend who knocked them out most. The jornada's table SHALL keep only this week's codes.

Progress the player sees is the reason to come back, with no currencies or timers.

#### Scenario: progress
- **WHEN** the player wins a title, then is el Gran Llorón twice **THEN** they go up to Segunda B, then back to Tercera and stay there
- **WHEN** Fabio knocked the player out twice and Javi once **THEN** the nemesis is Fabio, twice
- **WHEN** a code of a new week is added **THEN** last week's codes are gone
- **WHEN** LlorosFabio is el Gran Llorón **THEN** the ending does not have him cede the title to himself
- *Verifies:* `test_a_title_climbs_a_division_and_the_gran_lloron_drops_one`,
  `test_the_nemesis_is_who_knocked_you_out_most`, `test_a_new_week_starts_an_empty_table`,
  `test_fabio_as_gran_lloron_does_not_cede_the_title_to_himself`
