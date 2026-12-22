# Capability: holes-and-ball

A hole is data on a 2 m grid; the ball is our own fixed-step simulation on that data (not the
engine's physics, `docs/decisions.md`). The player pulls back anywhere on the screen to shoot,
the clock counts physics ticks from the first putt until the ball drops, and every hole ships with
a reference run that proves it can be finished within its gold time, and a par.

- **Source:** `engine/minigolf/game/hole.gd`, `engine/minigolf/sim/ball_sim.gd`,
  `engine/minigolf/game/shot.gd`, `engine/minigolf/game/courses.gd`
- **Verified by:** `engine/minigolf/tests/` (`test_holes`, `test_sim`, `test_shot`, `test_twist`)

---

### Requirement: Hole data is checked and builds its own walls

Every hole SHALL have its tee and cup on flat track, every cell reachable from the tee, its
obstacles on the track, three rising medal times, a reference run and a par of one more than that
run's shots (2 or 3; 39 over the 18 holes), never fewer than its shots. Rails SHALL be built from
the data round every side without a neighbour (except edges listed as open), merged into long
walls so the ball never meets a joint; a higher neighbour SHALL be a cliff face and a lower one a
drop.

#### Scenario: sound data
- **WHEN** every hole of the three courses is read **THEN** there are 18 and none has a problem
- **WHEN** a hole has its tee on a ramp, its cup off the track, a cell cut off, a bumper off the track, falling medals and no run **THEN** each is reported
- **WHEN** each hole's par is read **THEN** it is one more than its reference run's shots, 39 in all, and a par below the run's shots is reported
- *Verifies:* `test_every_hole_is_sound`, `test_broken_hole_data_is_reported`, `test_every_hole_has_a_par_its_reference_run_makes`

#### Scenario: the text form and the walls
- **WHEN** cells are read **THEN** a level digit and a kind give grass, sand, ice, a ramp rising one level or a boost strip, and ".." no cell
- **WHEN** a lane of four cells is built **THEN** it has four walls, one per side
- **WHEN** a cell stands one level above its neighbour **THEN** the neighbour has a cliff face that reaches up to it
- *Verifies:* `test_cells_read_level_surface_ramp_and_boost`, `test_a_ramp_rises_one_level_across_its_cell`,
  `test_rails_are_merged_into_long_walls_with_no_joints`, `test_a_higher_neighbour_is_a_cliff_and_a_lower_one_a_drop`

### Requirement: The ball rolls honestly and the same way every time

The ball SHALL roll on the hole's height field with a steady resistance per surface, follow
ramps without hopping at any join, roll back down a slope it cannot climb, never come to rest on
a slope, stay put at rest on flat ground, and repeat a shot exactly on the same build. A shot
SHALL be possible again as soon as the ball is slower than 0.3 m/s, before it fully stops. Every shot
SHALL end: a ball held in place without resting (a ramp and a boost strip pushing it from both
sides) for a second is reported as stalled, which ends a last stroke as coming to rest does and
changes nothing of how the ball rolls.

#### Scenario: feel and repeatability
- **WHEN** the same shots are played twice **THEN** the results are identical
- **WHEN** a ball is rolled at three powers over flat, ramp, sand, ice and boost cells side by side **THEN** it never leaves the ground and gains no vertical speed beyond the slope's
- **WHEN** a slow ball climbs a ramp **THEN** it comes back down to the flat and rests there
- **WHEN** a ball rests on flat ground for five seconds **THEN** it has not moved and is ready
- **WHEN** a rolling ball slows below the ready speed **THEN** it can be shot again before it has stopped
- **WHEN** a ball rolls back off Turbo's ramp onto the boost strip under it **THEN** it is reported as stalled once, and rolls exactly as it did
- **WHEN** shots are fired at random on every hole, plain, icy and mirrored **THEN** each one rests, drops, falls off or stalls within 40 seconds
- *Verifies:* `test_the_same_shot_gives_the_same_result_every_time`,
  `test_a_ball_held_between_a_ramp_and_a_boost_strip_says_so_once_and_rolls_as_before`, `test_every_shot_ends`,
  `test_a_ball_rolled_across_every_kind_of_join_never_hops`,
  `test_a_slow_ball_rolls_back_down_a_slope_it_cannot_climb`, `test_a_ball_at_rest_on_flat_stays`,
  `test_the_ball_can_be_shot_again_once_it_is_slow`

### Requirement: The rules of a hole

The cup SHALL be a rule, not a pit: a ball passing within its radius slower than the capture
speed drops in; a faster one lips out with a small deflection. A ball that leaves the island
SHALL return to where it was last shot from, with 2 seconds (120 ticks) added to the clock and
no stroke limit. The clock SHALL read 0 until the first shot and count from it, so lining up the
first putt costs no time; movers SHALL stand where their data puts them at each tick since the hole
began, the same for everybody, and every blade the ball can hit SHALL be drawn. Play starts as the
hole shows, with no countdown.

#### Scenario: cup, falling off and movers
- **WHEN** a ball reaches the cup slowly **THEN** it drops; **WHEN** it arrives at full power **THEN** it lips out
- **WHEN** a ball rolls off an open edge **THEN** it is back at its last shot and the clock is 120 ticks ahead of the ticks played
- **WHEN** five seconds pass before the first shot **THEN** the clock still reads 0, movers have run on, and the run's time is the same as with no wait
- **WHEN** a windmill and a gate are asked where they are at given ticks **THEN** a quarter period turns the blade a quarter and half a period carries the gate across
- **WHEN** a windmill with two blades is drawn **THEN** the drawing reaches as far across as along, a cross like the bars the ball bounces off
- *Verifies:* `test_the_cup_takes_a_slow_ball_and_a_fast_one_lips_out`,
  `test_off_the_island_the_ball_returns_to_its_last_shot_with_two_seconds_more`, `test_the_clock_starts_at_the_first_shot`,
  `test_movers_stand_where_the_data_says_at_each_tick`, `test_a_windmill_draws_every_blade_the_ball_can_hit`

### Requirement: Every hole can be finished within gold

Each hole's reference run SHALL hole out within its gold time, and SHALL still hole out when
every shot is nudged by 0.15° or 0.6 % of power (the nudges `tools/solve.gd` checks), a margin
against a last-bit difference between two CPUs; CI replays them on Linux x86 as the Mac does on ARM. The simulation SHALL run at least ten times faster than real time headless.

#### Scenario: reference runs
- **WHEN** every reference run is replayed **THEN** each holes out under its gold time
- **WHEN** every shot of every run is nudged four ways **THEN** each still holes out
- **WHEN** all eighteen runs are replayed **THEN** it takes under a tenth of their playing time
- *Verifies:* `test_every_reference_run_holes_out_within_its_gold_time`,
  `test_every_reference_run_still_holes_out_when_nudged`, `test_a_reference_run_simulates_much_faster_than_real_time`

### Requirement: The pull-back shot

A drag from anywhere SHALL aim opposite to itself; its length SHALL set the power, the first half
of the drag giving a third of it; a drag ending near its start SHALL cancel, and so SHALL one Android
takes away (a back swipe, the notification shade); the phone SHALL
tick at one third, two thirds and full. The aim dots SHALL show the power by colour too: the
look's aim colour when soft, yellow at half, red at full.

#### Scenario: the gesture as a model
- **WHEN** the finger drags down **THEN** the shot goes up the screen
- **WHEN** half the full drag is pulled **THEN** the power is a third
- **WHEN** the finger comes back within the cancel zone **THEN** no shot is made
- **WHEN** the drag grows **THEN** the steps reach 1, 2 and 3 at a third, two thirds and full
- **WHEN** the power is none, half and full **THEN** the dots are the aim colour, yellow and red
- **WHEN** a drag is released **THEN** the ball is putted; **WHEN** Android cancels the touch, or the ball rolls again before the release **THEN** no stroke is played
- *Verifies:* `test_a_pull_back_and_a_release_putt_the_ball`, `test_a_pull_back_brought_home_is_no_shot`,
  `test_a_touch_android_takes_away_is_no_shot`, `test_a_release_once_the_ball_is_no_longer_ready_is_no_shot`,
  `test_the_shot_goes_opposite_to_the_drag`, `test_the_first_half_of_the_drag_gives_a_third_of_the_power`,
  `test_dragging_back_to_the_start_cancels`, `test_the_phone_ticks_at_a_third_two_thirds_and_full`,
  `test_the_aim_dots_warm_from_white_to_yellow_to_red_with_power`

### Requirement: The chase camera

While a hole is played the camera SHALL sit close behind and above the ball looking along the
track towards the cup, framing the cup when it is near; it SHALL turn only while the ball rests
and never during a drag, and pull out towards the whole hole while the finger is down. The shot
SHALL go where the drawn line points on screen, whatever the camera's pose or the screen's shape.
"Calm camera" keeps the still view of the whole hole, which shows a tall landmark whole or not at
all, never cut at the frame's edge, and shows the hole's own landmark whole, clear of the clock,
the hole's name and the back button.

#### Scenario: following the ball
- **WHEN** a drag is made in any direction, upright, sideways or on a tablet, close or pulled out **THEN** the shot's direction drawn on screen is the drag's reverse
- **WHEN** the finger drags straight down at the tee of a straight hole **THEN** the shot goes at the cup
- **WHEN** the ball rests at the tee of a short hole **THEN** the cup shows ahead, below the clock, and the camera is close behind the ball
- **WHEN** the ball rests before a bend **THEN** the camera looks down the leg it is on, and after the bend down the next
- **WHEN** a drag is held while the ball's way turns **THEN** the camera does not turn until it ends
- **WHEN** the ball rests just past the lighthouse **THEN** the camera turns or tilts so the tower does not hide it
- **WHEN** the ball rests on any of the 18 holes upright, at the tee, halfway or a short putt from the cup **THEN** the ball sits between 70 and 86 % down the screen, the camera looks no farther than the islet, the rail behind the ball is at most a thin edge (a low curb behind the tee), the track's sides stay inside the frame, the way ahead shows below the clock and open sky is at most a sliver
- *Verifies:* `test_the_shot_follows_the_line_drawn_on_screen`, `test_dragging_down_shoots_up_the_track_towards_the_cup`,
  `test_the_chase_frames_the_cup_ahead_on_a_short_hole`, `test_on_a_bend_the_chase_looks_down_the_leg_the_ball_is_on`,
  `test_the_camera_never_turns_during_a_drag`, `test_the_chase_sees_the_ball_past_the_lighthouse`,
  `test_upright_the_chase_frames_every_hole_at_the_tee_midway_and_by_the_cup`

#### Scenario: the still view
- **WHEN** any Sierra hole, plain or mirrored, is seen whole upright on a phone or a tablet, or sideways on a tablet **THEN** each cable car is all inside the frame or all outside it
- **WHEN** any of the 18 holes, plain or mirrored, is seen whole on a phone or a tablet, upright or sideways **THEN** the landmark on its islet is all inside the frame and clear of the clock, the hole's name and the back button, and the track keeps a little air at the sides and stays below the clock
- **WHEN** the clock, the widest hole name and the strokes are laid out upright or sideways, in Spanish or English, under a status bar **THEN** they stay inside the room the still view leaves them
- *Verifies:* `test_the_overview_never_cuts_a_cable_car_at_the_frame_edge`,
  `test_the_overview_shows_every_hole_landmark_whole_and_clear_of_the_hud`,
  `test_the_hud_stays_where_the_overview_leaves_it_room`

### Requirement: Twists change the hole's data and the simulation, never the camera

A mirrored hole SHALL be built from the hole's data flipped left to right (tiles, slopes,
arrows, walls, bumpers, movers, props, the tee and the cup), its windmills turning the other way
and its reference run's angles flipped. Ice SHALL halve the rolling resistance and the small cup
SHALL take a radius of 0.2 m, both as parameters of the same simulation; replays take the same
parameters. Every hole SHALL still be holed on every twist.

#### Scenario: twisted holes
- **WHEN** a hole is mirrored **THEN** its tiles, walls, tee and cup sit at the flipped places
- **WHEN** a hole is mirrored **THEN** its bumpers, movers and props sit at the flipped places
- **WHEN** a mirrored hole's reference run is replayed **THEN** it holes out
- **WHEN** a windmill is mirrored **THEN** it turns the other way
- **WHEN** the same shot is played on ice **THEN** it rolls further
- **WHEN** a ball the usual cup takes reaches the small cup **THEN** it rolls past
- **WHEN** each hole is played on each twist **THEN** it can be holed
- *Verifies:* `test_a_mirrored_hole_is_the_same_hole_flipped`, `test_a_mirrored_hole_flips_its_bumpers_movers_and_props`, `test_every_mirrored_reference_run_still_holes_out`,
  `test_a_mirrored_windmill_turns_the_other_way`, `test_ice_lets_the_same_shot_roll_further`,
  `test_the_small_cup_turns_away_a_ball_the_usual_cup_takes`, `test_every_hole_can_still_be_holed_on_every_twist`
