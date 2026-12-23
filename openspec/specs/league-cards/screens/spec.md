# Capability: screens

- **Source:** `engine/league-cards/penalties.gd`, `engine/league-cards/view/penalty_view.gd`
- **Verified by:** `engine/league-cards/tests/test_screens.gd`

---

### Requirement: The Android back gesture steps back one screen

Back SHALL leave the game from the home and step up one screen from any other: the team and
the tournament's pack lead to the bracket; the bracket, the manager picker, a two-player pack and
the end of a shootout lead to the home. During a shootout back SHALL pause it under a question instead of throwing it away; back
again, or "SEGUIR JUGANDO", SHALL close the question and the shootout goes on. Leaving a
tournament shootout SHALL count as a lost try, so the retry is a different shootout and leaving
never previews the one to come; leaving a two-player shootout SHALL go home. A kick in flight
when the player leaves SHALL never land in the next shootout.

#### Scenario: back
- **WHEN** back is used on the home **THEN** the game closes
- **WHEN** back is used on the team, the pack, the bracket or the manager picker **THEN** the screen above it shows
- **WHEN** back is used during a shootout **THEN** it pauses under a question, and back again resumes it
- **WHEN** the player leaves a tournament shootout **THEN** the bracket shows and the try counts as lost
- **WHEN** the players leave a two-player shootout, even behind the curtain **THEN** the home shows and the curtain goes
- **WHEN** the player leaves during or just after a kick **THEN** the next shootout has only its own kicks
- **WHEN** back is used after the deciding kick **THEN** nothing happens: the end screen follows
- **WHEN** sudden death runs long **THEN** each side's row of kicks shows the last eight, so it stays on screen
- **WHEN** the final is won with a kick **THEN** the scoreboard over the end screen still names both managers
- *Verifies:* `test_winning_the_final_with_a_kick_keeps_both_managers_on_the_scoreboard`,
  `test_back_on_the_home_leaves_the_game`, `test_back_steps_up_one_screen`,
  `test_back_in_a_shootout_asks_before_leaving_it`,
  `test_leaving_a_tournament_shootout_counts_as_a_lost_try`,
  `test_leaving_a_two_player_shootout_goes_home`, `test_leaving_mid_kick_leaves_nothing_behind`,
  `test_leaving_after_a_kick_drops_its_pending_turn`,
  `test_back_after_the_deciding_kick_waits_for_the_end_screen`,
  `test_a_long_sudden_death_keeps_the_scoreboard_on_screen`

### Requirement: Every screen follows a turn of the phone

A screen SHALL be laid out for the way the phone is held at every moment, not only when it was
built: a turn SHALL build the screen on show again for the new way round, keeping what the player
had marked on it.

#### Scenario: turn
- **WHEN** the phone turns on the home **THEN** it is laid out sideways at once
- **WHEN** the phone turns on the pack with a card marked **THEN** the pack is laid out again with that card still marked
- **WHEN** the phone turns on the end of a shootout **THEN** the score stays right: upright the scoreboard keeps the final score, sideways the card carries it and the scoreboard hides under it
- **WHEN** a card's name is longer than its face **THEN** it wraps between words and shrinks until each word fits, never breaking mid-word
- **WHEN** a manager's name is drawn **THEN** the title face (card faces, scoreboard, headings, the end card, big buttons) shows it in capitals and the body face (sentences, lists, small buttons) as stored
- **WHEN** the sound switch is flipped outside the demo **THEN** it is saved for the next launch
- *Verifies:* `test_a_turn_of_the_phone_lays_the_screen_out_again`,
  `test_the_end_screen_keeps_the_final_score_and_follows_a_turn`,
  `test_card_names_shrink_to_fit_instead_of_breaking`,
  `test_a_name_shows_in_capitals_in_the_title_face_and_as_stored_in_sentences`,
  `test_the_scoreboard_shows_names_in_capitals`, `test_the_sound_switch_is_kept_between_launches`

### Requirement: Every screen fits a short one

On a screen too short for it (an upright tablet, an unfolded foldable, a phone sideways) a card, or
the home, SHALL move up and then shrink (core `LilloFit`) until all of it shows, its buttons included.

#### Scenario: short screens
- **WHEN** the home, the manager picker, the bracket, the team, the pack and the end of a shootout are shown on 16:10, 3:2, 4:3, square and almost square screens, upright and sideways **THEN** each one ends inside the screen, below and at the right
- *Verifies:* `test_every_screen_fits_a_short_one_and_a_foldable`

### Requirement: The aim shows what the card can do

While the player drags, a circle on the goal SHALL show where the shot can fall: twice the spread of
the shooter chosen, the one the rules use, gold on the goal and red outside it, with four ticks round
it that show past the finger; under the goal line it stays whole on the ground, and it is dim wherever
lifting the finger would not shoot. The ball SHALL cross the goal's face where the kick went: into the net only on a
goal, and past the outside of the post or over the bar on a wide one. Once the ball is on its way the circle SHALL stay, dimmed, and a mark
SHALL show where the ball crossed, which may not be where it was aimed, until the ball is back on the
spot. The rival's aim SHALL not be shown, nor a second player's before the ball is struck. A goal, a save, the post
and a shot off target SHALL sound different.

#### Scenario: the circle and the mark
- **WHEN** another shooter is chosen **THEN** the circle takes that shooter's spread
- **WHEN** the ball has crossed the goal's face **THEN** the mark is where it went and the circle is still there; both go with the next kick
- **WHEN** the finger is under the goal line **THEN** the circle is whole, on the ground
- **WHEN** a shot goes wide **THEN** the ball is outside the post, or over the bar, all the way past the goal
- **WHEN** a saved kick is repeated by the reglamento **THEN** the ball is seen saved
- **WHEN** a kick ends in a goal, a save, off the post or wide **THEN** each has its own sound
- *Verifies:* `test_the_circle_is_as_wide_as_the_chosen_shooter_s_shots_spread_and_the_ball_leaves_its_mark`,
  `test_with_a_finger_under_the_goal_line_the_circle_stays_a_circle_on_the_ground`,
  `test_the_ball_crosses_the_goal_s_face_where_the_kick_went_and_a_wide_one_stays_out`,
  `test_a_repeated_kick_remembers_how_the_ball_ended`,
  `test_a_goal_a_save_and_a_miss_sound_different`

### Requirement: Straight to the kick, with no clock

The strongest shooter left SHALL be chosen when the player's turn comes, and a tap on another card
changes it; only a shooter already used in the round SHALL look spent. Keeping a card of the tournament's pack SHALL lead to the shootout. The chart SHALL be on
the pack, where there is something to choose, and not on the bracket. The rival SHALL shoot only once
the player has picked where to dive, as with two players; the pick is made as the finger lifts, and a
touch Android takes away picks nothing.

#### Scenario: fewer steps
- **WHEN** the player's turn comes **THEN** the strongest shooter left is chosen and the line says to drag
- **WHEN** a card of the tournament's pack is kept **THEN** the shootout starts
- **WHEN** it is the rival's kick **THEN** nothing happens until a side is picked, and then the kick plays once
- *Verifies:* `test_the_strongest_shooter_is_chosen_already_and_another_tap_changes_it`,
  `test_a_card_that_can_be_chosen_never_looks_like_a_spent_one`,
  `test_a_touch_taken_away_picks_no_dive`,
  `test_the_pack_leads_straight_to_the_shootout`, `test_the_rival_waits_until_the_player_picks_a_side`

### Requirement: A card says what it does

The marked card of a pack SHALL say its trick in a sentence, and so SHALL the chosen shooter over the
shootout, once tapped and from a side's second kick on; the first asks for the drag. The manager
picker SHALL show each manager's trick under the name. Lloriquín's tip SHALL be whole on the bracket
and in halves in the shootout: how the rival's keeper dives while the player shoots, and where the
rival shoots, for those with a favourite side, while the player keeps. The lines SHALL fit the dark band
behind them, which every shootout has, the retry of a lost one included: smaller, and then without the tip,
when they need more room.

#### Scenario: words where they serve
- **WHEN** a card is marked in the pack **THEN** its trick is on screen, and nothing for a card with none
- **WHEN** the manager picker opens **THEN** each button has the manager's name and trick
- **WHEN** a card is tapped, or its side has kicked before **THEN** its trick takes the place of how to shoot
- **WHEN** any rival's tip meets any trick and the phone turns with them on **THEN** the lines fit the band, and sideways the tip is there
- **WHEN** the phone turns on the result **THEN** no line of the shootout comes back
- **WHEN** a shootout is retried or a rematch starts **THEN** the band is behind its scoreboard
- **WHEN** the player keeps against PabloChanchus **THEN** the line says he nearly always shoots to the right
- *Verifies:* `test_the_marked_card_says_its_trick_and_every_manager_shows_theirs`,
  `test_a_trick_is_said_from_the_second_kick_on_or_once_tapped`,
  `test_the_shot_and_the_save_each_have_their_half_of_the_tip`,
  `test_the_lines_over_the_shootout_fit_the_band_whoever_plays`,
  `test_a_turn_on_the_result_brings_no_old_line_back`,
  `test_the_band_behind_the_scoreboard_is_there_in_every_shootout`

### Requirement: One finger takes the shot

A shot SHALL be aimed and taken by the finger that started the drag: another touch SHALL neither move
the aim nor shoot, and a touch Android takes away SHALL take no shot. Lifting the finger SHALL shoot
when the aim is on the goal, or close to it, and the finger was dragged or held there for a quarter of a
second: a tap shoots nothing and a line saying to drag is added to those there. A touch lifted in the first
moments of a turn, such as the second tap of a double one, SHALL do nothing; one still down after them
aims from then on. A lift that never comes, under a question or with the app in the background, SHALL
block no later touch.

#### Scenario: touches
- **WHEN** a second finger touches, moves and lifts during a drag **THEN** the aim stays and nothing is shot
- **WHEN** Android cancels the drag **THEN** nothing is shot and the aim goes; the next drag shoots, whichever finger
- **WHEN** the goal is tapped, or a drag ends away from it, or a touch comes as the turn starts **THEN** nothing is shot
- **WHEN** a finger is held on the goal and lifted **THEN** it shoots
- **WHEN** a finger comes down as the turn starts and stays **THEN** the circle shows once the turn is calm
- **WHEN** a question or the background takes the screen from a finger **THEN** the next tap picks the dive
- *Verifies:* `test_only_the_finger_that_aims_shoots_and_a_cancelled_touch_does_not`,
  `test_a_stray_tap_takes_no_shot`, `test_a_finger_down_as_the_turn_starts_aims_once_it_is_calm`,
  `test_a_lift_lost_under_a_question_or_in_the_background_blocks_nothing`

### Requirement: The home and the shootout say what will happen

The home SHALL name the manager the player is playing with: during a tournament, the one it
started with, and a manager changed since SHALL be named as the one for the next tournament. With
two players, a shooter who picks a card whose trick reads the AI keeper (the pillo, the audio)
SHALL be told it only works against the machine, and on their first kick how to shoot as well. "Nuevo torneo" SHALL ask before it drops a
tournament under way.

#### Scenario: honest lines
- **WHEN** the manager is changed during a tournament **THEN** the home says the tournament keeps its manager and the new one plays from the next
- **WHEN** a second player is keeping and the shooter picks the pillo or the audio **THEN** the shooter is told it only works against the AI
- **WHEN** "Nuevo torneo" is pressed during a tournament **THEN** a question shows and the tournament is kept until "EMPEZAR OTRO"
- *Verifies:* `test_a_new_tournament_asks_before_dropping_the_one_under_way`,
  `test_a_manager_changed_during_a_tournament_plays_from_the_next_one`,
  `test_two_players_are_told_a_trick_only_works_against_the_ai`

### Requirement: Sound and About from the home

The home SHALL carry a sound switch that says which way it is and is kept between launches
(`LilloAudio`), and an About card (core `LilloAbout`) with the version, the credits of the
footballers, the animations, the type and the engine, and the privacy policy; back or "Cerrar"
SHALL go home.

#### Scenario: sound and About
- **WHEN** the sound switch is pressed **THEN** the sound flips and the home says which way it is
- **WHEN** About is opened and back is used **THEN** the home shows
- *Verifies:* `test_the_home_has_a_sound_switch_and_an_about_card`

### Requirement: Two players pass the phone

With two players, the shooter's aim SHALL be hidden behind a curtain that names the keeper; the
keeper SHALL pick a side only after taking the phone, and the kick SHALL be the one the shooter
aimed.

#### Scenario: the curtain
- **WHEN** the shooter lets go of the aim **THEN** a curtain asks to pass the phone to the keeper by name
- **WHEN** the keeper takes the phone and picks a side **THEN** the hidden shot is taken against it
- *Verifies:* `test_two_players_pass_the_phone_behind_a_curtain`
