# Capability: progress-and-look

What the player keeps between runs (stars per level, which levels are open) and the colours
everybody must be able to tell apart: their squad against the enemies, bosses and track.

- **Source:** `engine/summandos/game/progress.gd` (`SummandosProgress`),
  `engine/summandos/game/run.gd` (`stars`), `engine/summandos/game/palette.gd` (`SummandosPalette`)
- **Verified by:** `engine/summandos/tests/` (`test_levels`, `test_palette`, `test_soldiers`, `test_toys`, `test_texts`, `test_cards`, `test_play`, `test_extras`)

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
- **WHEN** a save written by a released build is read **THEN** its stars, leader, squad colour, daily streak and endless record are all there
- *Verifies:* `test_progress_keeps_the_best_stars_and_opens_the_next_level`,
  `test_a_lost_level_does_not_open_the_next`, `test_a_released_save_loads_whole`

### Requirement: The squad is told apart by everyone

Every squad colour the player can pick SHALL stay at least `MIN_DIFFERENCE` (ΔE) from the
enemies' ink and the ruler, in both themes and under simulated protanopia,
deuteranopia and tritanopia. Picking a squad colour SHALL change only the squad, and an
unknown choice SHALL fall back to the default.

A shooter where you cannot see your own squad against the horde is unplayable; colour
blindness is common enough to design for.

#### Scenario: colours apart
- **WHEN** every squad colour is compared in every theme with the ink and the ruler **THEN** the worst ΔE over every kind of vision is above the minimum
- **WHEN** a pencil's lead and painted band are compared with its bare wood, in every squad colour **THEN** they stand apart too
- **WHEN** orange is picked, or a colour that does not exist **THEN** only the squad changes, or nothing does
- *Verifies:* `test_ink_stays_apart_from_every_squad_and_the_ruler_for_everyone`,
  `test_the_ruler_stays_apart_from_every_squad_for_everyone`, `test_lead_band_and_wood_stand_apart_beside_every_squad`,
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

### Requirement: Stars earn leaders for the squad

The stars of every rank SHALL add up to earn who runs in front: the plain pencil always, the one with a
feather with 30, the sailor with 90 and the wizard with 180. Only looks change. What is earned SHALL follow from
the stars already kept, a choice not earned SHALL draw the plain pencil, and one still locked SHALL say
its price. A level that earns one SHALL say so.

#### Scenario: earning a leader
- **WHEN** a player has 90 stars **THEN** the feather and the sailor's cap are theirs, whenever they were won
- **WHEN** the leader kept is not earned or does not exist **THEN** the plain pencil leads
- **WHEN** the wizard is tapped with no stars **THEN** nothing is picked and the card says 180
- *Verifies:* `test_leaders_come_with_stars_and_the_first_is_always_there`, `test_a_locked_leader_says_its_price`

### Requirement: The bosses have a page

The menu's monster sticker SHALL open a page with the seven bosses, weakest first: a beaten one with its
portrait, its name and the rank and level where it fell; one not beaten as a silhouette, with where it
first waits. It SHALL be worked out from the stars.

#### Scenario: the page
- **WHEN** only Soldier level 5 is won **THEN** the rubber is beaten there, the scissors wait at Recruit level 10 and the compasses at Captain level 30
- **WHEN** the leaders, the bosses, practice and the fullest result card are shown upright, sideways and on short upright screens (720x864, 720x800) **THEN** each fits the screen, shrunk by a quarter at most, and the cards follow a turn of the phone
- *Verifies:* `test_a_card_follows_a_turn_of_the_phone`, `test_the_boss_page_tells_where_each_fell_or_waits`, `test_every_new_card_fits_both_ways_round`
