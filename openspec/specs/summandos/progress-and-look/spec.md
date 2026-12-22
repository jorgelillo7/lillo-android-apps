# Capability: progress-and-look

What the player keeps between runs (stars per level, which levels are open) and the colours
everybody must be able to tell apart: their squad against the enemies, bosses and track.

- **Source:** `engine/summandos/game/progress.gd` (`SummandosProgress`),
  `engine/summandos/game/run.gd` (`stars`), `engine/summandos/game/palette.gd` (`SummandosPalette`)
- **Verified by:** `engine/summandos/tests/` (`test_levels`, `test_palette`, `test_texts`, `test_cards`, `test_play`)

---

### Requirement: Stars keep the best result and open the next level

A win SHALL earn 1 to 3 stars by the soldiers left against the level's reference (3 at 75 %,
2 at 40 %), one fewer at most for each wrong gate taken (one that left fewer soldiers than the
other side would have), and never fewer than 1. The saved stars SHALL be the best ever earned, and winning a level SHALL open the
next one, and only that one.

#### Scenario: stars for a win
- **WHEN** a won run keeps 75, 74, 40 or 39 of a reference of 100 **THEN** it earns 3, 2, 2 or 1 stars, and a lost run earns none
- **WHEN** a run takes +10 where ×3 was beside it and still keeps all of the reference **THEN** it earns 2 stars; with three wrong gates, 1
- *Verifies:* `test_stars_follow_the_share_of_the_reference`, `test_a_wrong_gate_costs_a_star`

#### Scenario: best stars, next level
- **WHEN** Captain level 1 is won with 2 stars and then with 1 **THEN** it keeps 2, level 2 is open and level 3 is not
- **WHEN** Recruit level 1 is lost **THEN** it has no stars and level 2 stays shut until a win
- *Verifies:* `test_progress_keeps_the_best_stars_and_opens_the_next_level`,
  `test_a_lost_level_does_not_open_the_next`

### Requirement: The squad is told apart by everyone

Every squad colour the player can pick SHALL stay at least `MIN_DIFFERENCE` (ΔE) from the
enemies, every boss colour and the track, in both themes and under simulated protanopia,
deuteranopia and tritanopia. Picking a squad colour SHALL change only the squad, and an
unknown choice SHALL fall back to the default.

A shooter where you cannot see your own squad against the horde is unplayable; colour
blindness is common enough to design for.

#### Scenario: colours apart
- **WHEN** every squad colour is compared in every theme with enemies, boss and track **THEN** the worst ΔE over every kind of vision is above the minimum
- **WHEN** every boss colour is compared with every squad and track **THEN** the worst ΔE is above the minimum
- **WHEN** orange is picked, or a colour that does not exist **THEN** only the squad changes, or nothing does
- **WHEN** the squad colours as painted (plain with the night glow, with the hoods' top light, and the bodies painted darker than the hoods) meet the skeletons as painted (a third brighter) **THEN** the worst ΔE is above the minimum
- *Verifies:* `test_every_squad_colour_stays_apart_from_enemies_and_track_for_everyone`,
  `test_painted_squad_and_enemies_stay_apart_for_everyone`,
  `test_boss_colours_stay_apart_from_every_squad_and_track`,
  `test_picking_a_squad_colour_changes_only_the_squad`

### Requirement: Every word is in English and Spanish

Every text the game shows SHALL exist in English and Spanish, with the same entries and the same
placeholders, so neither language misses a line or breaks a format; Spanish phones get Spanish
and every other language English.

#### Scenario: both languages
- **WHEN** the English and Spanish texts are compared **THEN** they have the same keys, lists of the same length and the same `%d`/`%s` in every text
- **WHEN** a French phone asks for its texts **THEN** it gets English
- *Verifies:* `test_english_and_spanish_carry_the_same_words`, `test_another_language_gets_english`

### Requirement: How to play shows a picture for every section

Every section of the How to play card SHALL carry one of the game's drawn pictures, so no section
reads as missing its icon.

#### Scenario: icons
- **WHEN** the How to play sections and their icons are counted in both languages **THEN** there are as many icons as sections, and every icon's picture exists
- *Verifies:* `test_every_how_to_play_section_has_an_icon`

### Requirement: The settings card fits sideways

Sideways the settings card SHALL set its switches beside its other buttons, so all of it shows with
room to spare on a phone held sideways, whatever the cutouts; upright it is one column.

#### Scenario: both ways round
- **WHEN** the card is shown upright, sideways and on an almost square screen **THEN** at least 160 units of height are left free
- *Verifies:* `test_the_settings_card_fits_with_room_both_ways_round`
