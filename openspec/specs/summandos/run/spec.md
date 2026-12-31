# Capability: run

One run of a level, without drawing: the squad runs forward, the player steers it left or
right through gates, it shoots the waves coming down the lanes, and the run ends won at the
finish or lost when no soldier is left. Stepped by the time it is given: the game passes each
frame's, the generator and the tests a fixed 1/30 or 1/60 s, so a fixed step replays the same run.

- **Source:** `engine/summandos/game/run.gd` (`SummandosRun`), `engine/summandos/game/steer.gd` (`SummandosSteer`); pausing and the back button:
  `main.gd` (its `back`, core's `LilloBack`), `view/ui.gd`, `game/cards.gd` (`SummandosCards`)
- **Verified by:** `engine/summandos/tests/` (`test_run`, `test_levels`, `test_boss_camera`,
  `test_gate_feel`, `test_tutorial`, `test_cards`, `test_back`, `test_steer`, `test_play`, `test_extras`); pausing:
  `engine/summandos/tools/smoke_test.sh` on the emulator

---

### Requirement: The side the squad is on picks the gate

Passing a row SHALL apply the gate on the squad's side to the squad; a weapon crate SHALL
multiply the squad's damage and apply no gate. The squad SHALL never leave the track, however far
it is steered.

#### Scenario: gates, crates and the track edge
- **WHEN** 10 soldiers pass `+10 | ×3` on the left **THEN** there are 20, and on the right 30
- **WHEN** 10 soldiers pass `weapon ×2 | +30` on the left **THEN** they are still 10, with damage 2
- **WHEN** the squad is steered to 99 **THEN** it stands at the track's edge
- **WHEN** a single finger drags **THEN** the squad is steered as before: once, by the touch and not again by the mouse motion Godot emulates from it, and a mouse drag steers as far as a finger
- **WHEN** a second finger drags **THEN** it steers by the same reach (Godot emulates the mouse for the first finger only, so it steers twice as far as it once did)
- *Verifies:* `test_the_side_the_squad_is_on_picks_the_gate`,
  `test_taking_a_weapon_skips_the_gate_next_to_it`, `test_the_squad_never_leaves_the_track`,
  `test_a_finger_steers_once_not_as_a_touch_and_again_as_its_emulated_mouse`, `test_a_mouse_steers_as_far_as_a_finger`,
  `test_a_second_finger_steers_by_the_same_reach`, `test_any_finger_steers_the_squad`

### Requirement: Waves are fought by aiming at their lane

Shots SHALL hit a wave only while the squad stands in front of its lane. A wave in range
SHALL wake and edge towards the squad. A big enough squad SHALL shoot a wave down before it
arrives; a wave that reaches the squad SHALL trade soldiers for enemies and can overrun it.
A stronger weapon SHALL kill sooner. Once a run is over the squad SHALL fire no more, whatever is
still in range.

Steering has two jobs, gates and aim; that tension is the game.

#### Scenario: aiming, waking, winning and losing
- **WHEN** a wave comes down lane 3.5 **THEN** a squad at 3.5 aims fully and kills, and one at −3.5 aims at nothing and kills nothing
- **WHEN** a wave at lane 3 is awake and the squad is at −3 **THEN** within a second the wave has moved towards it
- **WHEN** 50 soldiers meet a wave of 20 single-hit enemies **THEN** the run is won with all 50 and 20 kills
- **WHEN** 3 soldiers meet 200 tough enemies **THEN** the run is lost with none left
- **WHEN** a Legend level is lost at a gate with a wave in range **THEN** no shot sounds or flies under its result card
- **WHEN** a squad with damage 3 and one with damage 1 fire at the same tough target for 2 s **THEN** the armed one kills it first
- *Verifies:* `test_shots_only_land_when_aimed_at_the_wave`,
  `test_an_awake_wave_edges_towards_the_squad`, `test_a_big_squad_shoots_a_wave_down_before_it_arrives`,
  `test_a_small_squad_is_overrun`, `test_a_stronger_weapon_kills_faster`, `test_a_run_that_is_over_fires_no_more`

### Requirement: A small squad is filmed close

The run's camera SHALL stand lower and nearer behind a small squad, so a handful of soldiers fills
the frame as hundreds do, and SHALL pull back smoothly as the squad grows, never closer for more
soldiers, up to the full rig at 60 soldiers. A boss fight's camera is worked out from the full rig
whatever the squad's size.

The squad of the first levels read as a cluster of hoods with the bottom third of the screen empty.

#### Scenario: close and pulling back
- **WHEN** the camera rig is worked out for 5 soldiers and for 60 **THEN** for 5 it is lower and nearer and the leader stands at least 30 % taller on screen; for 60 it is the full rig; in between it only moves back
- *Verifies:* `test_a_small_squad_is_filmed_closer`

### Requirement: A squad of thousands costs no more than what is drawn

The squad SHALL be drawn as at most 1,600 soldiers, and as many as the screen shows, and only those SHALL be worked out each frame; its
count SHALL show the real number.

#### Scenario: a huge squad
- **WHEN** a squad of 56,560 is drawn **THEN** no more than 1,600 soldiers are placed and the count reads 56560
- *Verifies:* `test_a_squad_of_thousands_places_only_the_soldiers_it_draws`

### Requirement: Taking a gate is felt

When the squad passes a gate its count SHALL run from the old number to the new one in under half
a second, fast first and never past it, and flash a gain colour or a loss colour (with a puff
of chalk and the gate's operation rising over it); the phone SHALL give a short tick for a
gain and a longer one for a loss, unless Vibration is off in the settings.

#### Scenario: count-up and flash
- **WHEN** the squad goes from 8 to 27 **THEN** the count shows 8, passes halfway within the first third of the time and ends on 27; from 54 to 27 it only counts down; gain and loss colours differ in both themes
- *Verifies:* `test_the_count_runs_up_to_the_new_number_and_flashes_gain_or_loss`

### Requirement: Thinking pauses stop the run until the player is ready

A row marked to think SHALL stop the run before it for the level's think time (5 s), with
nothing moving, and then go on by itself; the player SHALL be able to end the pause early, and a
touch Android takes away SHALL not end it.
Either way the row is then taken as usual.

#### Scenario: a think row
- **WHEN** the squad reaches a think row **THEN** the run is thinking, its position does not change for 4.9 s, and by 5.2 s it moves again
- **WHEN** the player is done thinking early **THEN** the run moves on and takes the row
- **WHEN** a touch is cancelled during the pause **THEN** the pause goes on; a lift ends it
- *Verifies:* `test_a_think_row_stops_the_run_for_five_seconds`,
  `test_a_lift_ends_the_thinking_pause_and_a_cancelled_touch_does_not`

### Requirement: Recruit level 1 teaches the two verbs on its first play

Recruit level 1 SHALL open on an obvious gate pair (the better gate leaves at least 1.5 times the
other's soldiers). On the first play of that level, and only then, the run SHALL show a hint with a
finger sliding towards the better gate until the first row is taken, then a hint pointing at the
first wave's lane, to stand in front of it, while that wave stands and no row of gates is left
between the squad and it. Once that play is over, won or lost, the save SHALL remember it; a player who already has
stars on the level SHALL see no hints.

"How to play" is text behind a tap; a first-time player learns by doing.

#### Scenario: teaching once
- **WHEN** Recruit level 1 is generated **THEN** its first pair's better gate leaves at least 1.5 times the other's soldiers
- **WHEN** Recruit level 1 is played for the first time **THEN** the steer hint points at the better gate until the first row, then the aim hint points at the first wave's lane, only with no row between the squad and the wave, then no hint, never steering again
- **WHEN** another level or mode is played, the first play has finished, or level 1 already has stars **THEN** no hint shows
- *Verifies:* `test_the_first_gate_pair_is_obvious`, `test_level_one_teaches_steering_then_aiming`,
  `test_hints_show_only_on_the_first_play_of_recruit_level_one`

### Requirement: The result says which gate cost most

After any level with a wrong gate, won or lost, the result card SHALL name the one that cost the
biggest share of the squad: both gates as they were written, an x with its equation, and what each
left or would have left. A Legend level lost at a gate keeps its own words.

The game is about the sum: a player who loses a star should learn on which one.

#### Scenario: the costliest gate
- **WHEN** 10 soldiers take +10 where ×4 was there, and later 20 take +100 where +150 was there **THEN** the first is named: 20 against 40
- **WHEN** no wrong gate was taken **THEN** the card says nothing of it
- **WHEN** the level is lost **THEN** the line takes the stars' empty place
- *Verifies:* `test_the_gate_that_cost_the_biggest_share_is_kept`, `test_a_result_card_shows_the_gate_that_cost_most`

### Requirement: A run can be paused

A run in progress SHALL stop where it stands, the squad, the waves, the boss and the thinking
countdown, when the player taps the pause button, presses back, or leaves the game (a call, the
home button, the notification shade), and show a card to carry on, start the level again or leave.
Back on that card SHALL carry on. A run that is over SHALL not pause.

In an endless run the pause card SHALL offer Resume and Menu, no Again: an endless level is the
same every time and its gates never lose at once, so Again would undo a bad gate for free. Again on
a lost endless level's result card SHALL start a new run from level 1; a won level's result card
SHALL offer Next level and Menu, no Again, since Again there would throw the run away. Rank and
daily levels keep Again on both cards. The second
button of the pause and result cards SHALL go to the level map after a rank's level, and to the
menu after an endless or daily level, and say so ("Levels" or "Menu").

#### Scenario: pausing on the phone
- **WHEN** the pause button is tapped during level 1 on the emulator **THEN** two screens taken 3 s apart are the same, and back carries on to the result card

- **WHEN** a run is paused **THEN** the clock its drawings sway and hop by stops too
- *Verifies:* `test_a_paused_run_stands_still_to_its_drawings`

> **GAP — no GUT test that the screen of a paused run stands still.** Pausing stops the whole scene
> tree, GUT's runner with it, so GUT checks the drawings' clock and that back pauses the tree and
> carries on (below); the emulator smoke test (`engine/summandos/tools/smoke_test.sh`) checks the
> frozen frames. Where the buttons lead is decided by `SummandosCards`, which is tested.

#### Scenario: where the cards' buttons lead
- **WHEN** an endless level is paused **THEN** its card has no Again; a paused rank or daily level's card has it
- **WHEN** an endless level is won or lost **THEN** the won card has no Again and the lost card's Again starts a new run; every other result card has Again
- **WHEN** an endless, a daily or a rank's level is paused or over **THEN** the second button says Menu, Menu or Levels, and leads there
- *Verifies:* `test_the_cards_buttons_lead_where_they_say`

### Requirement: The Android back button steps back one screen

Back SHALL pause a run in progress, carry on from the pause card, and leave a result card as its
second button does: to the level map after a rank's level, to the menu after an endless or daily
one. Away from a run, back on About, the squad colours or the leaders SHALL go to Settings; on
Settings, How to play, the bosses, practice or the level map, to the menu; on the menu it SHALL leave the game.

#### Scenario: back from each screen
- **WHEN** back is pressed during a run **THEN** the run pauses on its card; back again carries on
- **WHEN** back is pressed on a rank level's result card **THEN** the level map shows; on an endless or daily level's, the menu
- **WHEN** back is pressed on About or the colours **THEN** Settings shows; on Settings, How to play or the level map, the menu
- **WHEN** back is pressed on the menu **THEN** the game closes
- *Verifies:* `test_back_pauses_a_run_and_on_the_pause_card_carries_on`,
  `test_back_after_a_rank_level_goes_to_the_level_map`,
  `test_back_after_an_endless_or_daily_level_goes_to_the_menu`,
  `test_back_on_about_and_the_colours_goes_to_settings`,
  `test_back_on_settings_how_to_play_and_the_level_map_goes_to_the_menu`,
  `test_back_on_the_menu_leaves_the_game`, `test_back_leaves_the_new_cards`
