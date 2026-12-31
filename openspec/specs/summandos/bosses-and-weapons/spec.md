# Capability: bosses-and-weapons

A boss ends every fifth level, and weapon crates (a stapler ×2, a ballpoint pen ×3) multiply the
squad's damage. A boss is a real fight: it eats soldiers on contact instead of being traded
away, and the highlighter, the glue and the compasses throw balls of ink the player can dodge.

- **Source:** `engine/summandos/game/run.gd`, `engine/summandos/game/level.gd`,
  `engine/summandos/view/cast.gd` (`SummandosCast`), `engine/summandos/game/progress.gd` (`next_boss`)
- **Verified by:** `engine/summandos/tests/` (`test_run`, `test_levels`, `test_bosses`,
  `test_toys`, `test_boss_camera`, `test_cards`, `test_portraits`)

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

### Requirement: Balls of ink land where the squad stood

The highlighter, the glue and the compasses, and no other boss, SHALL throw balls of ink while awake
and out of contact. A ball SHALL aim at where the squad stands when thrown and burn soldiers only if
the squad is still within its ring when it lands.

#### Scenario: burning and dodging
- **WHEN** the squad stays put under the highlighter **THEN** one ball lands on it and burns 4 soldiers
- **WHEN** the squad moves 3 m aside while a ball flies **THEN** no soldier burns
- **WHEN** the six bosses of Recruit are generated **THEN** only the highlighter's (level 20) and the glue's (level 30) waves are ranged and burn
- *Verifies:* `test_a_ball_of_ink_burns_the_squad_where_it_stood_unless_it_moves`,
  `test_only_three_bosses_throw_ink`

### Requirement: Bosses climb to each rank's strongest, each bigger

A boss every fifth level SHALL climb from the weakest to the rank's strongest: Recruit and
Soldier rubber, scissors, sharpener, highlighter, stapler, glue; Captain scissors, sharpener,
highlighter, stapler, glue and the compasses at level 30; Legend the glue at 5 and the compasses at
10; the endless run rubber, sharpener, highlighter, stapler, glue and the compasses at level 30, then
round again. Each boss SHALL be bigger than the last in its mode up to the size of the ninth (in the
endless run, level 45 on keeps that size), and no rank SHALL repeat a boss. Each SHALL have a colour
of its own, apart from the squad's, the ink and the ruler. The code keeps the bosses' first ids
(`Skeleton_Minion.glb` and so on), which name levels and texts but no file.

#### Scenario: looks
- **WHEN** every boss of every rank is looked up **THEN** none repeats, heights grow, and the level carries that look
- **WHEN** the bosses of every rank and of the endless run are looked up **THEN** each climbs as above to its strongest and the endless run's second round is bigger
- **WHEN** the endless run's bosses to level 180 are looked up **THEN** they grow up to level 45 and keep that 9 m after it
- **WHEN** the bosses' colours are compared with the squads, the ink and the ruler for every kind of vision **THEN** each stands apart (the highlighter and the glue, which pale and orange squads come near, are held to the ink and the ruler only)
- **WHEN** every Legend level is won, or Captain is open to level 23 **THEN** the menu shows level 10's boss, or level 25's, counted within that rank's own levels whatever map was open last
- *Verifies:* `test_no_two_bosses_in_a_mode_are_the_same_and_each_is_bigger`,
  `test_endless_bosses_grow_to_a_cap`, `test_the_menu_shows_the_next_boss_of_the_saved_rank`,
  `test_each_boss_has_a_colour_of_its_own`, `test_bosses_climb_to_the_strongest_in_every_mode`

### Requirement: A fighting boss is seen whole

While a boss fights the squad, the camera SHALL keep its whole figure on screen, its top below
the HUD's plate and its sides inside the screen even at the peak of its lunge, with the squad's
front still showing, on phones and tablets, upright and sideways, for every boss and size the
game puts on the track. The camera SHALL move back and tilt no more than that takes.

A boss that fights with its head behind the HUD is only a pair of legs.

#### Scenario: framing the fight
- **WHEN** every rank's bosses and the endless run's up to the size cap are framed for a phone and a tablet, upright and sideways **THEN** each one's top is under the HUD, its sides are on screen and the squad's front shows
- **WHEN** each boss walks and strikes **THEN** its top and half-width match the table the camera frames it by, within 6 % of its height
- *Verifies:* `test_every_boss_fight_fits_under_the_hud`, `test_screen_points_follow_the_camera`,
  `test_boss_extents_match_the_models`

### Requirement: Weapons show as what they are

A ×2 crate SHALL show a stapler and a ×3 crate a ballpoint pen, with their name on one line, and
each SHALL fire shots of its own on a streak of the squad's colour: staples, paper darts, and small pencils
with no weapon.

#### Scenario: weapons
- **WHEN** each weapon is taken **THEN** its shots differ from the others' and its name fits its sign in both languages
- *Verifies:* `test_each_weapon_has_its_shots_and_its_name_fits`

### Requirement: Every boss has its own name

A boss SHALL be named after what it is, in the player's language, over its head while it walks in
and beside its portrait on the boss bar, and no two SHALL share a name.

#### Scenario: names
- **WHEN** the seven bosses are named in English and in Spanish **THEN** no name repeats and every one is there; the sharpener is "Pencil Muncher" and "Muerdelápices"
- **WHEN** the screen that asked for a boss portrait is freed before it renders **THEN** the portrait is dropped and its request is not left waiting
- *Verifies:* `test_every_boss_has_a_name_of_its_own_in_every_language`, `test_a_portrait_whose_host_is_freed_before_it_renders_is_dropped`
