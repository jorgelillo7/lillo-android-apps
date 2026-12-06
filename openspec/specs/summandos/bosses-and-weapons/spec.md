# Capability: bosses-and-weapons

A boss ends every fifth level, and weapon crates (pistols ×2, a bazooka ×3) multiply the
squad's damage. A boss is a real fight: it eats soldiers on contact instead of being traded
away, and the mage, the Necromancer and the dragon throw fireballs the player can dodge.

- **Source:** `engine/summandos/game/run.gd`, `engine/summandos/game/level.gd`,
  `engine/summandos/view/models.gd` (`SummandosModels`), `engine/summandos/game/progress.gd` (`next_boss`)
- **Verified by:** `engine/summandos/tests/` (`test_run`, `test_levels`, `test_models`,
  `test_palette`, `test_boss_camera`, `test_cards`, `test_portraits`)

---

### Requirement: A boss is a fight that lasts and that a weapon shortens

A boss SHALL NOT die on contact: it SHALL strike as it reaches the squad, eating its `slam` on
top of a second's `bite`, then strike every second while it touches the squad, and it SHALL
stand until its health is shot away; a squad that cannot shoot it down is eaten. A generated boss
SHALL be sized for the squad the best choices bring within range of it: it holds several seconds
of that squad's fire, no more than BOSS_MAX_SECONDS, and a weapon SHALL bring it down sooner.

Playtesting found bosses that vanished on contact, then bosses that only stood there while the
squad shot them; a boss the player does not notice is not a boss.

#### Scenario: biting and lasting
- **WHEN** a boss that bites 5 a second meets 30 soldiers for 3 s **THEN** it is still standing, 13 to 20 soldiers are left and its health bar is below full
- **WHEN** a boss with a slam of 10 and a bite of 5 reaches 30 soldiers it cannot be shot down by **THEN** its first blow leaves 15, and within 4 s the run is lost
- **WHEN** a squad with damage 2 and one with damage 1 fight the same boss for 3 s **THEN** the armed run is won and the other is still fighting
- **WHEN** Recruit level 5 is generated **THEN** its boss holds more than 3 s of the reference squad's fire
- *Verifies:* `test_a_boss_is_not_traded_away_on_contact_but_eats_soldiers`,
  `test_a_boss_strikes_as_it_arrives_and_can_eat_the_squad`,
  `test_a_weapon_brings_a_boss_down_sooner`, `test_a_boss_takes_seconds_of_fire`

### Requirement: Fireballs land where the squad stood

The mage, the Necromancer and the dragon, and no other boss, SHALL throw fireballs while awake
and out of contact. A fireball SHALL aim at where the squad stands when thrown and burn soldiers only if
the squad is still within its ring when it lands.

#### Scenario: burning and dodging
- **WHEN** the squad stays put under a mage **THEN** one fireball lands on it and burns 4 soldiers
- **WHEN** the squad moves 3 m aside while a fireball flies **THEN** no soldier burns
- **WHEN** the six bosses of Recruit are generated **THEN** only the mage's (level 20) and the Necromancer's (level 30) waves are ranged and burn
- *Verifies:* `test_a_mage_fireball_burns_the_squad_where_it_stood_unless_it_moves`,
  `test_only_the_mage_the_necromancer_and_the_dragon_throw_fireballs`

### Requirement: Bosses climb to each rank's strongest, each bigger, none alike

A boss every fifth level SHALL climb from the weakest to the rank's strongest: Recruit and
Soldier minion, rogue, warrior, mage, Golem, Necromancer; Captain rogue, warrior, mage, Golem,
Necromancer and the dragon at level 30; Legend the Necromancer at 5 and the dragon at 10; the
endless run minion, warrior, mage, Golem, Necromancer and the dragon at level 30, then round
again. Each boss SHALL be bigger than the last in its mode up to the size of the ninth (in the
endless run, level 45 on keeps that size), and no two bosses of a rank, nor of the endless run's
first 36 (to level 180), SHALL share both model and colour. The Golem and the Necromancer come from a bought pack that is not in
the repo; without it a free stand-in (warrior, mage) SHALL be drawn and the fight SHALL be the
same. The dragon is built by our own script from a CC0 model and committed, so it is in every
build.

#### Scenario: looks and stand-ins
- **WHEN** every boss of every mode is looked up **THEN** no model and colour pair repeats, heights grow, and the level carries that look
- **WHEN** a boss model is missing on this machine **THEN** its stand-in is drawn (the Golem as a warrior, the Necromancer as a mage), and a stand-in is never itself a bought model
- **WHEN** a bought model's committed .import file is there without the model **THEN** the model counts as missing, so the level map, the menu and the run draw its stand-in instead of failing to load it
- **WHEN** the bosses of every rank and of the endless run are looked up **THEN** each climbs as above to its strongest, the endless run's second round is bigger, the dragon breathes fire, and the dragon is there without fetching anything
- **WHEN** the endless run's bosses to level 180 are looked up **THEN** they grow up to level 45 and keep that 9 m after it, and no model and colour pair repeats
- **WHEN** every Legend level is won, or Captain is open to level 23 **THEN** the menu shows level 10's boss, or level 25's, counted within that rank's own levels whatever map was open last
- *Verifies:* `test_no_two_bosses_in_a_mode_look_alike_and_each_is_bigger`,
  `test_endless_bosses_grow_to_a_cap_and_do_not_repeat_for_36_bosses`, `test_the_menu_shows_the_next_boss_of_the_saved_rank`,
  `test_a_missing_bought_model_falls_back_to_a_free_one`, `test_an_import_file_without_its_model_is_not_a_model`,
  `test_bosses_climb_to_the_strongest_in_every_mode`

### Requirement: A fighting boss is seen whole

While a boss fights the squad, the camera SHALL keep its whole figure on screen, its top below
the HUD's plate and its sides inside the screen even at the peak of its lunge, with the squad's
front still showing, on phones and tablets, upright and sideways, for every boss and size the
game puts on the track. The camera SHALL move back and tilt no more than that takes.

The purple dragon of Captain 30 once fought with only its belly and legs on screen, its head and
wings behind the HUD.

#### Scenario: framing the fight
- **WHEN** every rank's bosses and the endless run's up to the size cap are framed for a phone and a tablet, upright and sideways **THEN** each one's top is under the HUD, its sides are on screen and the squad's front shows
- **WHEN** each boss whose own model is on this machine walks and strikes **THEN** its top and half-width match the table the camera frames it by, within 6 % of its height
- *Verifies:* `test_every_boss_fight_fits_under_the_hud`, `test_screen_points_follow_the_camera`,
  `test_boss_extents_match_the_models`

### Requirement: Weapons show as what they are

A ×2 crate SHALL show a pair of pistols and a ×3 crate a bazooka, each scaled to the asked
length and standing on the crate.

#### Scenario: weapon models
- **WHEN** the ×2 and ×3 weapons are built at 1.5 m **THEN** the ×2 has two pistols, the ×3 one bazooka 1.5 m long, standing at height 0
- *Verifies:* `test_weapons_show_as_pistols_or_a_bazooka`

### Requirement: Every boss has its own name

A boss SHALL be named after its model, in the player's language, over its head while it walks in
and beside its portrait on the boss bar. A bought model drawn by its free stand-in SHALL take the
stand-in's name with "II", so two bosses of a mode never share a name.

#### Scenario: names
- **WHEN** the warrior boss is named **THEN** it is "Rompehuesos" in Spanish and "Bonebreaker" in English; the dragon is "Alanegra" and "Duskwing"
- **WHEN** the Golem is named on a machine without the bought pack **THEN** it is "Rompehuesos II"; with the pack, "Gólem de Hueso"
- **WHEN** the screen that asked for a boss portrait is freed before it renders **THEN** the portrait is dropped and its request is not left waiting
- *Verifies:* `test_every_boss_has_its_own_name`, `test_a_portrait_whose_host_is_freed_before_it_renders_is_dropped`
