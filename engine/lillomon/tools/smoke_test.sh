#!/usr/bin/env bash
# Exports the APK (arm64), installs it clean on the running emulator and plays the opening on the
# real screens: the title, a new game, the hero, the letter, the walk to Aunt Tere, the choice of
# a lillomon, the fight with the rival and the team screen; then the game is killed and started
# again, and "Continue" must bring the farm back, upright and sideways.
# Fails on a crash, the process gone, the game not in front, or any error Godot logs (a script
# error, a resource the export left out). Run it before sending a build to anybody: the editor
# and the tests never run the exported one. Read the screenshots too: a tap that misses still passes.
#
# Godot draws everything itself and its launcher passes no command-line options, so taps go by
# position, as fractions of the screen, on the upright 1080x2424 layout of the Pixel_9_API_37 AVD
# (scripts/emulator.sh). An arm64 emulator is needed.
#
# Usage: engine/lillomon/tools/smoke_test.sh [--no-export]
set -euo pipefail
source "$(dirname "$0")/../../../scripts/smoke_lib.sh"   # ROOT, ADB, shot, at, engine_smoke_start, smoke_finish
ENGINE_EXPORT_OPTS=--arm64
engine_smoke_start lillomon com.jorgelillo.lillomon 12 "$@"
engine_game_on_top "first start after the install"
shot title
at 0.50 0.933         # Play
shot games
at 0.40 0.437 2       # the first game, empty
shot hero
"$ADB" shell input keyevent KEYCODE_BACK; sleep 2   # back from a new game is the title, not the way out
engine_game_on_top "back from the hero choice"
shot title_after_back
at 0.50 0.933         # Play
at 0.40 0.437 2       # the first game, still empty
at 0.31 0.622 2       # Girl
shot difficulty
at 0.50 0.478 5       # Normal
shot letter
# Holds a point of the pad, given as fractions of the upright screen, for $3 milliseconds.
hold() { "$ADB" shell input swipe "$(px "$1")" "$(py "$2")" "$(px "$1")" "$(py "$2")" "$3"; sleep 1; }
a_button() { at 0.857 0.908 "${1:-1.5}"; }
# $1 lines of a talk: each is left to write itself out, since a tap before that only finishes it.
talk() { local i; for i in $(seq 1 "$1"); do sleep "${2:-4}"; a_button 0.5; done; }
talk 4                # their mother, and the letter's two pages
talk 1 8              # the controls
shot home
hold 0.242 0.938 2000 # down to the wall, three tiles right of the door
for _ in 1 2 3; do hold 0.112 0.880 60; done
shot door
hold 0.242 0.938 600  # out of the door: the farm
sleep 3
shot tere
talk 1                # into her introduction
sleep 3
shot welcome
talk 6
sleep 3
shot tere_again
talk 4
sleep 1
shot choose
at 0.200 0.470 2      # the first lillomon
shot chosen
at 0.50 0.698 3       # "You are coming with me!", lower once the chosen one's lines are written
talk 1                # Aunt Tere, and then the rival walks in
sleep 4
talk 4
sleep 6
shot fight
"$ADB" shell settings put system user_rotation 1; sleep 3
shot fight_sideways
"$ADB" shell settings put system user_rotation 0; sleep 3
shot fight_upright_again
# The first technique, then whatever the fight or the people say next, until it is over.
for _ in $(seq 1 22); do at 0.256 0.860 1.2; a_button 1.2; done
shot after_fight
# Whatever is still being said is finished, then a step to the left: turned away from Aunt Tere, the
# action no longer starts her talk again. Two presses of the pad, since one may only pass a line.
for _ in 1 2 3 4; do a_button 1.2; hold 0.112 0.880 60; hold 0.112 0.880 60; done
at 0.857 0.826        # Team
shot team
"$ADB" shell input keyevent KEYCODE_BACK; sleep 2   # back closes the team screen
shot farm
"$ADB" shell am force-stop "$PKG"
engine_launch 4
engine_game_on_top "second start"
shot title_again
at 0.50 0.933         # Play
shot games_again
at 0.40 0.437 5       # the first game, now kept
shot continued
"$ADB" shell settings put system user_rotation 1
sleep 3
shot continued_sideways
"$ADB" shell settings put system user_rotation 0
sleep 2

engine_godot_errors
smoke_finish "$([ "$GODOT_ERRORS" = 0 ] && echo 1 || echo 0)" "Godot errors logged: $GODOT_ERRORS"
