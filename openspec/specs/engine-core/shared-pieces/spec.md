# Capability: shared-pieces

What the shared Godot addon guarantees to every engine game beyond the maths: saved
settings, the back button, sound switches, the level map, colour checks for colour blindness, crowd
formations and figures, the day daily content is drawn from, and the About card.

- **Source:** `engine/core/addons/lillo_core/` (`save/`, `ui/`, `crowd/`, `dev/`, `render/`)
- **Verified by:** `engine/core/tests/`; each scenario names its tests, and `scripts/check_specs.py` checks that they exist

---

### Requirement: Settings and sound switches are kept

A setting SHALL read back what was written and its fallback when never written. A settings file
that cannot be read SHALL be set aside under a numbered name before the next write, never
overwritten (when it cannot be set aside, the write SHALL leave it as it is); a write whose new
contents cannot be saved SHALL leave the old file as it is, and no temporary file behind. Several keys
SHALL be saved in one go, all of them or none, and keys SHALL be erased by the same safe way. The file
SHALL be parsed once and again only when it changed on disk, and what is read SHALL be the caller's own
to change. The file as it stood before a write SHALL be kept in `.bak` once it is a minute old, waiting
in `.bak.next` until then, so a game that saves all the time has a backup a couple of minutes old at most: a file found missing, empty or unreadable is read from it, and the broken one is set
aside, once, when a whole one has taken its place, so there is never no file. A file cut exactly at
the end of a value still parses and SHALL be read as it is. An empty or unreadable backup is none.
What is erased SHALL leave both too, whether or not the file still had it. The files of released games SHALL load unchanged. The sound,
music and vibration switches SHALL be saved; no effect SHALL play with sound off, and the
same effect SHALL not repeat inside its minimum gap. A game SHALL be able to stop the music for a
silent scene, and the next track asked for, the same one included, SHALL play. A game SHALL load its effects by name from
its sounds folder in one call. A debug run SHALL use the settings file named on its command line
in place of the player's own, which it never opens; a released build SHALL ignore that option.

#### Scenario: settings and audio
- **WHEN** a key was never written **THEN** it reads its fallback; once written, it reads the value
- **WHEN** the settings file cannot be parsed and a key is written **THEN** the broken file is kept whole as `.unreadable.1` (a second one as `.unreadable.2`) and the key reads back
- **WHEN** the broken file cannot be set aside, or the new contents cannot be saved **THEN** the file at the settings path keeps its bytes
- **WHEN** a file is empty or cannot be parsed and there is a backup **THEN** the broken file is set aside whole, the backup's values are read and the file is good again
- **WHEN** the file is missing and there is a backup **THEN** its values are read, and the next write keeps them
- **WHEN** nothing can be saved **THEN** the broken file stays in its place with no copies of it, the backup is read, and once there is room everything is there
- **WHEN** the backup is empty or broken **THEN** it is not used
- **WHEN** a write is cut off between moving the old file aside and putting the new one in place **THEN** the old one is read, not the older backup
- **WHEN** a key is erased and the file is lost later **THEN** the key does not come back
- **WHEN** an erase is cut half-way and asked for again **THEN** the backups forget the key too
- **WHEN** a game saves every few seconds and its file is lost **THEN** the backup has all but the last ones
- **WHEN** there is no backup **THEN** its keys read their fallbacks and the file stays until the first write
- **WHEN** a file of a released game is read, and then another key written **THEN** every value is there and the rest of the file keeps its bytes
- **WHEN** the file is read many times **THEN** it is parsed once; changed or deleted on disk, it is read again
- **WHEN** a debug run names its own settings file **THEN** reads and writes go to it and the player's file keeps its bytes; a released build ignores the name
- **WHEN** sound, music and vibration are switched off **THEN** all three are saved off
- **WHEN** an effect is played twice at once, or with sound off **THEN** the second is skipped, or none plays
- **WHEN** a test points the settings at a file of its own **THEN** the player's file keeps its bytes
- **WHEN** a tune is looped, plain or imported compressed **THEN** its loop ends at its last sample
- **WHEN** effects are loaded by name from a folder **THEN** each name holds its wav, ready for the audio to play by name
- **WHEN** a tune is asked for by name, and again while it plays **THEN** it loops from its file, and goes on without starting over; a tune with no file is known as missing
- **WHEN** the music is stopped and the same track is asked for again **THEN** there is silence, and then it plays
- *Verifies:* `test_the_music_stops_until_a_track_is_asked_for_again`, `test_a_tune_plays_by_name_and_goes_on_when_asked_for_again`, `test_an_unset_key_reads_its_fallback`, `test_a_written_key_reads_back`,
  `test_a_debug_run_may_name_its_own_settings_file_and_a_released_one_may_not`,
  `test_an_unreadable_file_is_set_aside_not_overwritten`, `test_a_second_unreadable_file_does_not_replace_the_first`,
  `test_a_write_leaves_no_temporary_file`, `test_an_unreadable_file_that_cannot_be_set_aside_is_left_whole`,
  `test_a_failed_save_never_touches_the_saved_file`,
  `test_an_empty_or_unreadable_file_is_set_aside_and_read_from_its_backup`,
  `test_a_missing_file_is_read_from_its_backup`, `test_an_empty_or_broken_backup_is_no_backup`,
  `test_with_no_room_to_save_a_broken_file_stays_and_the_backup_is_read`,
  `test_what_was_erased_does_not_come_back_from_the_backup`,
  `test_an_erase_cut_half_way_is_finished_by_asking_again`,
  `test_only_a_file_old_enough_becomes_the_backup_and_the_newer_one_is_the_last_resort`,
  `test_a_broken_file_waiting_never_takes_the_backup_s_place`,
  `test_a_write_cut_off_between_its_two_moves_goes_on_from_the_newest_file`,
  `test_a_game_that_never_stops_saving_has_a_recent_backup`,
  `test_an_unreadable_file_with_no_backup_reads_its_fallbacks_and_waits_for_a_write`,
  `test_a_released_file_loads_unchanged_and_keeps_every_key_when_another_is_written`,
  `test_a_file_is_parsed_once_however_many_reads`, `test_a_file_changed_or_deleted_by_somebody_else_is_read_again`,
  `test_what_is_read_or_written_is_the_caller_s_own`, `test_several_keys_are_saved_in_one_go`,
  `test_erased_keys_are_gone_and_the_rest_stays`, `test_erasing_from_an_unreadable_file_leaves_it_whole`,
  `test_switches_are_saved`, `test_an_effect_is_throttled`, `test_nothing_plays_with_sound_off`,
  `test_effects_load_by_name_from_a_folder`, `test_a_redirect_keeps_the_real_settings_untouched`,
  `test_a_looped_tune_ends_its_loop_at_its_last_sample_whatever_its_compression`

### Requirement: Back steps back one screen, then leaves

`LilloBack` SHALL run the first step of its ladder whose condition holds on a back request, and
quit (or run the game's own `on_first_screen`) when none does; any other notification SHALL be
left alone.

#### Scenario: back ladder
- **WHEN** back is pressed while paused, and then on the map **THEN** the first resumes, the second goes to the menu
- **WHEN** back is pressed where no step applies **THEN** the game leaves
- **WHEN** another notification arrives **THEN** nothing runs
- *Verifies:* `test_back_runs_the_first_step_that_applies`, `test_back_on_the_first_screen_leaves_the_game`,
  `test_other_notifications_are_ignored`

### Requirement: Every game draws with the same two typefaces

`LilloTheme` SHALL hold the title face and the body face every game uses, two different fonts with
glyphs, so a change of typeface stays inside the core.

#### Scenario: typefaces
- **WHEN** a game asks the theme for its title and body fonts **THEN** they are two different fonts, and the title face draws text
- *Verifies:* `test_the_title_and_body_faces_are_two_different_fonts`

### Requirement: Settings and About words are written once

`LilloTexts` SHALL give every game the words of its Settings and About screens (Settings, About,
Close, Version, the privacy link, How to play and the state of each switch) in Spanish and English,
the same keys in both, English for any other language, as a copy the game can extend.

#### Scenario: shared words
- **WHEN** the shared words are asked in both languages **THEN** both carry the same keys and the same placeholders
- **WHEN** Spanish is asked **THEN** Spanish comes back; any other language gets English
- **WHEN** a switch is read **THEN** its on and off texts name its state, and the version takes a number
- *Verifies:* `test_both_languages_carry_the_same_keys`, `test_spanish_is_asked_for_and_anything_else_gets_english`,
  `test_a_switch_says_its_state`

### Requirement: Command-line options are read the same way in every game

`LilloArgs` SHALL read a `--name=value` option as everything after its first equals sign, the last
one when it is repeated, a given fallback when it is absent, and tell an option with a value from
a bare flag.

#### Scenario: options
- **WHEN** `--seed=7` and `--url=a=b` are given **THEN** the values are 7 and `a=b`
- **WHEN** `--lang=es` and then `--lang=en` are given **THEN** the value is en
- **WHEN** an option is absent, or only a bare flag **THEN** the fallback comes back and `has` is false
- *Verifies:* `test_a_value_is_what_follows_the_equals_sign`, `test_the_last_of_a_repeated_option_wins`,
  `test_a_missing_option_gives_the_fallback`, `test_has_tells_an_option_with_a_value_from_a_bare_flag`

### Requirement: The level map opens where the player left off

The map SHALL point at the last open level as the next to play and open on its page; pages
SHALL stay in range; a tile SHALL emit its number, and a locked tile SHALL be disabled.

#### Scenario: level map
- **WHEN** 7 levels are open **THEN** the next to play is 7, and level 11's tile is disabled
- **WHEN** 18 are open and the map opens **THEN** it shows the second page
- **WHEN** the map is turned before the first or past the last page **THEN** it stays on the first or last
- **WHEN** tile 1 is pressed **THEN** the map emits `picked(1)`
- **WHEN** the map opens on a phone either way round or on a foldable's screens **THEN** the tiles, the arrows and the way back are all on the screen
- *Verifies:* `test_the_next_level_to_play_is_the_last_open_one`,
  `test_it_opens_on_the_page_of_the_next_level`, `test_pages_stay_in_range`, `test_a_tile_emits_its_number`,
  `test_the_whole_map_stays_on_every_screen`

### Requirement: Colour differences account for colour blindness

The colour difference SHALL be zero for a colour against itself, and the worst difference
over every kind of vision SHALL be large for black and white; red and green SHALL come out
much closer for deuteranopia than for normal vision, so palette tests catch them.

#### Scenario: colour checks
- **WHEN** teal is compared with itself, and black with white **THEN** ΔE is 0, and above 90 for everyone
- **WHEN** the contrast of a colour with itself and of black with white is asked **THEN** it is 1 and 21
- **WHEN** a red and a green are compared **THEN** ΔE is above 50 normally and under half that for deuteranopia
- *Verifies:* `test_a_colour_does_not_differ_from_itself`, `test_black_and_white_are_far_apart_for_everyone`,
  `test_red_and_green_merge_for_red_green_blindness`, `test_contrast_runs_from_one_to_twenty_one`

### Requirement: A crowd stands on the track without overlapping

A formation SHALL give one place per member, the leader's for a lone member, every place
within the track and behind the leader, no two members closer than their spacing; a scatter
SHALL be stable for its seed and bounded.

#### Scenario: formations
- **WHEN** formations of 0, 1 and 250 are made **THEN** they have 0, 1 and 250 places, the single one at the leader
- **WHEN** 1,000 stand on a 6 m track **THEN** all are within 3 m of the middle and behind the leader
- **WHEN** 60 stand with 0.5 spacing **THEN** no two are closer than 0.49
- **WHEN** 40 are scattered twice with seed 7 **THEN** both are the same and each moved at most 0.2
- *Verifies:* `test_one_offset_per_member`, `test_a_lone_member_stands_on_the_leader`,
  `test_a_big_crowd_never_spills_off_the_track`, `test_members_do_not_overlap`,
  `test_scatter_is_stable_and_bounded`

### Requirement: A drawn crowd places and turns each member

A crowd SHALL draw each member at its point, scaled by its own scale and turned about the
vertical by its own yaw from facing -z; a member with neither SHALL stand unturned at its size.

#### Scenario: placing members
- **WHEN** a member is placed at (1, 1, 1) with scale 2 and a quarter turn **THEN** it faces -x, is twice as tall and stands at its point; with no scale or yaw its basis is the identity
- **WHEN** ten members are shown over four poses **THEN** each is drawn once, and each pose draws its share
- **WHEN** time goes by **THEN** the step changes as often as the poses do, so nothing is placed again in between; a crowd of one pose stands still
- **WHEN** another clip is played **THEN** its poses are drawn and those of the one before are hidden
- *Verifies:* `test_a_member_turns_to_its_yaw_and_keeps_its_scale`, `test_members_spread_over_the_poses`,
  `test_the_step_changes_as_often_as_the_poses`, `test_a_single_pose_behaves_like_a_still_crowd`,
  `test_play_switches_clip_and_hides_the_other`

### Requirement: A baked crowd can have bigger heads

A character baked into crowd poses SHALL keep the asked height, and a bone asked to grow (the
head, so a crowd reads from further away) SHALL be that much bigger in every pose, grown once
per pose, never once more for each pose baked before it.

#### Scenario: growing a bone
- **WHEN** a character with a head half as wide as its body is baked with its head grown twice, over three poses **THEN** every pose is the asked height, the head is as wide as the body, and the three poses are the same size
- *Verifies:* `test_a_grown_bone_bakes_bigger_and_only_once`

### Requirement: A baked crowd figure keeps to its triangle budget

A character baked into crowd poses with a triangle budget SHALL come out with at most about that
many triangles, at its size, so a crowd of hundreds stays light on a slow phone's graphics. A
budget of 0, or one the figure already fits, SHALL leave it whole; a part the simplifier cannot
take that low SHALL keep the smallest shape it can make, never lose triangles it needs.

#### Scenario: a triangle budget
- **WHEN** a sphere of about 4,000 triangles is held to 300 **THEN** it has between 50 and 300, at its size; with a budget of 0 or 100,000 it is the same mesh
- **WHEN** a sphere whose every triangle has its own patch of texture is held to 300 **THEN** it keeps every triangle; held to 1, a plain sphere keeps its smallest level, never nothing
- **WHEN** a figure of two parts with their own materials is held to 600 **THEN** each part keeps about half and its own material
- *Verifies:* `test_a_simplified_mesh_stays_within_its_budget_and_its_shape`,
  `test_each_part_keeps_its_share_of_the_budget_and_its_material`,
  `test_a_budget_below_every_level_gets_the_smallest_one`,
  `test_a_mesh_with_no_budget_or_within_it_is_kept`,
  `test_a_mesh_that_cannot_reach_its_budget_keeps_every_triangle_it_must`

### Requirement: A world sits in a painted sky with fog that leaves it clear

`LilloSky` SHALL give a 3D world an environment whose sky runs from the top colour to the horizon
colour with no seam at the horizon and the given colour below it, flat ambient light in the game's
colour and energy, and fog in the game's colour that never veils the sky itself; the sun disc and
the ground curve SHALL be Godot's own unless the game changes them.

#### Scenario: sky environment
- **WHEN** an environment is made with a top, horizon and ground colour **THEN** the sky material carries them, the horizon colour above and below the horizon line
- **WHEN** no sun disc or ground curve is given **THEN** they are Godot's own; when given, they are the given ones
- **WHEN** an ambient and a fog colour are given **THEN** the ambient light and the fog take them, and the fog leaves the sky clear
- *Verifies:* `test_the_sky_runs_from_the_top_colour_to_the_horizon_and_below`,
  `test_the_sun_disc_and_ground_curve_default_to_godots_and_can_be_changed`,
  `test_ambient_light_and_fog_come_in_the_games_colours_without_veiling_the_sky`

### Requirement: Cartoon outlines and impact bursts

An outlined material SHALL be the same material with a rim pass of the given colour and pixel
width behind it. An impact burst SHALL stand where it was asked, flash once, spray its stars once
and free itself when done. A rising text SHALL draw over a burst, and its outline SHALL fade with
its letters, so no dark ghost of the number stays behind.

#### Scenario: cartoon effects
- **WHEN** a material is outlined in black at 0.05 **THEN** the same material comes back with a next pass carrying that colour and width
- **WHEN** a burst is spawned at (1, 2, 3) **THEN** it stands there with one flash and a one-shot spray of stars, and it is gone once its time is up
- **WHEN** a rising text is shown **THEN** it draws above a burst, and once it has faded its outline is gone too
- *Verifies:* `test_an_outlined_material_draws_its_rim_as_a_next_pass`, `test_a_burst_flashes_sprays_stars_and_frees_itself`,
  `test_a_rising_text_draws_over_bursts_and_fades_whole`

### Requirement: The About card links the privacy policy; About and How to play are set at 24 px or more

An About card given a privacy policy SHALL show a link named for it (opening its address in
the browser) after the credits' links; without one it SHALL show only the credits' links. No text
on the About card or on How to play's card (`LilloInfoCard`) SHALL be set under 24 px; the About
card may shrink to fit a short or narrow screen.

#### Scenario: privacy link
- **WHEN** a card is made with ["Privacy policy", an address] **THEN** its links read the credit's address, then "Privacy policy"
- **WHEN** a card is made without one **THEN** its only link is the credit's address
- **WHEN** an About card and a How to play card are drawn **THEN** no text on either is set under 24 px (the card may shrink to fit a short screen)
- **WHEN** a credit has an empty "who" and "licence" **THEN** the card shows no blank line for them
- **WHEN** an About card is freed while it waits a frame to fit **THEN** nothing resumes on the freed card
- *Verifies:* `test_the_privacy_policy_link_shows_its_name`, `test_without_a_privacy_policy_only_the_credits_link`,
  `test_no_text_on_the_about_or_help_card_is_under_24_px`, `test_an_empty_who_or_licence_takes_no_line`,
  `test_an_about_card_freed_while_it_waits_to_fit_leaves_no_error`

### Requirement: Glossy skins and a stat chart in any colour

A skin SHALL be tinted to the colour asked, baked once per skin and colour, and keep its 9-slice
margins; a dressed button SHALL have a skin for every state. A stat chart SHALL draw both sides of
each stat on a common scale, stop a value past the scale at its end, and draw a preview as a gain
behind the player's bar.

#### Scenario: skins and chart
- **WHEN** the button skin is asked twice in orange **THEN** the same texture comes back, warm in the middle, and another colour gives another
- **WHEN** the panel skin is boxed **THEN** its slice and content margins are the skin's
- **WHEN** a button is dressed **THEN** normal, hover, pressed, disabled and focus all have a skin
- **WHEN** a row has 3 against 1.5 with a preview of 4.5 on a scale of 6 **THEN** the bars fill half and a quarter, the gain three quarters; a 9 fills the whole bar
- *Verifies:* `test_a_skin_is_tinted_baked_once_and_cached`, `test_a_skin_box_keeps_the_slice_margins`,
  `test_dress_gives_every_button_state_a_skin`,
  `test_the_chart_draws_both_sides_on_the_scale_and_a_preview_as_a_gain`

### Requirement: Choices to earn and a trail behind a moving thing

`LilloUnlockRow` SHALL show a row of choices drawn by the game, ring the chosen one, and put a
padlock on each one not earned: tapping it emits `locked_picked` and never changes the choice.
`LilloRibbonTrail` SHALL draw a ribbon through its head's last places, narrowing and fading
towards the tail in the colours the game gives along it, nothing once faded out; a rainbow runs
through the hues.

#### Scenario: unlock row and ribbon
- **WHEN** an earned choice is tapped **THEN** it is picked; a locked one is not, and says so; a tap out of range does nothing
- **WHEN** the row is drawn **THEN** every choice is drawn by the game and only locked ones wear a padlock, dimmed
- **WHEN** the head moves **THEN** the ribbon follows its last places, narrowing and fading in the game's colours
- **WHEN** the trail is faded out **THEN** nothing is drawn
- *Verifies:* `test_an_earned_choice_is_picked`, `test_a_choice_not_earned_is_never_picked`,
  `test_every_choice_is_drawn_and_only_locked_ones_wear_a_padlock`, `test_a_moving_head_leaves_a_ribbon_of_its_last_places`,
  `test_nothing_is_drawn_while_it_is_faded_out`, `test_it_fades_and_narrows_towards_the_tail_in_the_games_colours`,
  `test_a_rainbow_runs_through_the_hues`

### Requirement: The safe area follows the window and lets go of a freed screen

`LilloSafeArea` SHALL give a container margins clear of cutouts and system bars, at least
`MINIMUM`, refit them on every resize, and stop listening once the container is freed, so a screen
built again never leaves a listener on a freed one.

#### Scenario: safe area
- **WHEN** a container is attached **THEN** it gets margins and listens to the window
- **WHEN** attached containers are freed **THEN** no listener is left behind and a resize raises no error
- *Verifies:* `test_an_attached_container_gets_margins_and_follows_resizes`, `test_a_freed_container_is_never_refitted`

### Requirement: A card too tall for the screen moves up, then shrinks

A card hung from the top of the screen (`LilloFit.hang`) SHALL stay where it was put when it fits,
move up when that is enough, and else shrink about its middle until it ends inside the screen; it
SHALL follow a turn of the phone.

#### Scenario: fitting
- **WHEN** a card has room, is a little too tall, or is taller than the screen **THEN** it stays, moves up at its own size, or shrinks between both margins
- **WHEN** the screen grows again **THEN** the card is back at its size and place
- **WHEN** a card centred on the screen (`LilloFit.centre`) is too tall or too wide **THEN** it shrinks about the middle; with room it keeps its size
- **WHEN** a hung card is wider than the screen **THEN** it shrinks to its margins as far down as it was put, and goes back when it fits again
- *Verifies:* `test_a_card_wider_than_the_screen_shrinks_in_the_middle_and_goes_back`, `test_a_centred_card_shrinks_about_the_middle_only_when_it_must`, `test_a_card_with_room_stays_where_it_was_put`, `test_a_card_a_little_too_tall_moves_up_at_its_own_size`,
  `test_a_card_taller_than_the_screen_shrinks_and_follows_a_turn`, `test_a_card_freed_before_its_fit_leaves_no_error`

### Requirement: The same day for everybody

`LilloDaily` SHALL give the days since 1970-01-01 of a calendar date, the phone's own date for today, so
that whatever is drawn from it (a level, a round, a day's visit) is the same for everybody on the same
date.

#### Scenario: day numbers
- **WHEN** a date is asked for **THEN** its number is the same everywhere, 0 for 1970-01-01, and the next date's is one more
- **WHEN** today is asked for **THEN** it is the number of the phone's date
- *Verifies:* `test_a_date_gives_the_same_day_number_everywhere`, `test_today_is_the_phone_date`

### Requirement: Figures and materials made by code

`LilloFigure` SHALL make a cartoon figure, a monster and a streak with no model file: a figure stands on
the ground at the height asked, in the colours given, as one surface, so a crowd of them is one draw call.
`LilloMaterials` SHALL make the plain, see-through, glowing, banded, badge and team materials in the
colours given.

#### Scenario: figures
- **WHEN** a figure is made **THEN** its feet are on the ground, it is about as tall as asked, and it has its colours in one surface
- **WHEN** a monster of the same height is made **THEN** it is at least half as wide again; a streak lies along the way it flies
- *Verifies:* `test_a_figure_stands_on_the_ground_at_its_height`, `test_a_figure_carries_its_colours`,
  `test_a_monster_is_wider_than_a_figure_of_its_height`, `test_a_streak_points_along_z`

#### Scenario: materials
- **WHEN** a material is made **THEN** it carries the colours, the texture and the period it was given
- *Verifies:* `test_flat_materials_are_plain_see_through_or_glowing`, `test_shader_materials_carry_their_colours`,
  `test_a_team_material_carries_its_texture_and_colour`

### Requirement: Taps that unlock, and what only a phone has

`LilloSecretTaps` SHALL count quick taps towards an unlock and say how many are left; a pause starts the
count again. `LilloAndroid` SHALL answer nothing, with no error, where there is no Android.

#### Scenario: taps and links
- **WHEN** the taps come quickly **THEN** the last one unlocks, and the count starts again
- **WHEN** a tap comes after a long pause **THEN** it is the first of a new run
- **WHEN** a game asks for its link or shares off Android **THEN** there is no link and nothing is shared
- *Verifies:* `test_seven_quick_taps_unlock_and_count_down_on_the_way`, `test_a_pause_starts_the_count_again`,
  `test_off_android_there_is_no_link_and_nothing_is_shared`

### Requirement: Menus are driven by a controller or a keyboard

`LilloKeys` SHALL keep one button of the screen on top in focus, with a ring round it, while a controller
or a keyboard is in use, and put it away on a touch.

#### Scenario: the focus follows the device and the screen
- **WHEN** a button, a key or a stick pushed past half way is used **THEN** the first button takes the focus; a touch lets go of it, and a stick barely moved does nothing
- **WHEN** a screen opens over another, or closes **THEN** the focus goes to the one on top
- **WHEN** a button is marked to lead **THEN** it goes first; one switched off never takes the focus
- **WHEN** a talk with nothing to press is on top **THEN** nothing under it takes the focus
- **WHEN** a controller's buttons are set up, even twice **THEN** A accepts and B cancels, tied once
- *Verifies:* `test_a_controller_or_a_keyboard_wakes_the_focus_and_a_touch_puts_it_away`,
  `test_the_screen_on_top_takes_the_focus`, `test_the_button_marked_to_lead_goes_first_and_one_switched_off_never`,
  `test_a_talk_with_nothing_to_press_keeps_the_focus_off_what_is_under_it`,
  `test_a_controller_s_buttons_accept_and_cancel_once_each`

### Requirement: The change of scene is covered

`LilloTransition` SHALL cover the screen with flashes and closing bars, or with a fade, so that the scene
behind can change unseen.

#### Scenario: bars and fade
- **WHEN** the bars close or the screen darkens **THEN** it is all covered when the wait ends, and clear once opened
- **WHEN** a transition is on the screen **THEN** it fills the window and takes no touch
- *Verifies:* `test_the_bars_close_the_screen_and_open_it_again`, `test_a_fade_covers_the_screen_and_clears_it`,
  `test_it_never_takes_a_touch_and_covers_whatever_the_window_is`
