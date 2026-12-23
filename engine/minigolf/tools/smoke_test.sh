#!/usr/bin/env bash
# Exports the release APK (slim engine, arm64), installs it clean on the running emulator and plays
# through the real screens: the first launch's first hole (a putt up the lane that holes in one),
# its result card, the Meadow hole map, the menu, today's round (a putt on its first hole, so the
# share code and ghosts run on the phone's own engine), Normal's first hole and its card, Hole in
# one's first putt and its card, the local-play card, the day's table, the menu turned
# sideways, then a friend's challenge opened by link: warm, the same link again, and cold. Fails on a crash, the process gone, a link that does not land in the game once and on top (a
# second copy of the game, or Android's "Open with" chooser, which only a root caller such as
# `adb root` would see; scripts/check_link_targets.py guards the manifest itself), or any error Godot logs (a script error, a
# resource the export left out, the share code's self-check at start). Run it before every upload.
#
# Godot draws everything itself and its launcher passes no options, so taps go by position, as
# fractions of the upright 1080x2424 screen of the Pixel_9_API_37 AVD (scripts/emulator.sh).
#
# Usage: engine/minigolf/tools/smoke_test.sh [--no-export]
set -euo pipefail
source "$(dirname "$0")/../../../scripts/smoke_lib.sh"   # ROOT, ADB, shot, at, engine_smoke_start, smoke_finish
engine_smoke_start minigolf com.jorgelillo.minigolf 12 "$@"   # the first launch is the first hole
# A pull back of `fraction` of the screen's width, straight down from the middle: a putt up the screen.
putt() {
  "$ADB" shell input swipe "$((width / 2))" "$(py 0.62)" "$((width / 2))" "$(( $(py 0.62) + $(px "$1") ))" 700
}
shot first_hole
putt 0.213
sleep 7
shot holed
at 0.50 0.688 4       # the result card's fourth button: the hole map
shot map
"$ADB" shell input keyevent KEYCODE_BACK; sleep 2   # map -> courses
"$ADB" shell input keyevent KEYCODE_BACK; sleep 3   # courses -> menu
shot menu
at 0.50 0.43 3        # Today's round: its card with the holes and the twist
shot round_intro
at 0.50 0.625 6       # the card's Play (ui.gd keeps it at one height on every twist)
putt 0.15
sleep 6
shot daily
"$ADB" shell input keyevent KEYCODE_BACK; sleep 2   # the round begun -> asks before it is lost
shot leave_round
at 0.50 0.59 3        # the question's second button: Leave -> menu
at 0.50 0.52 6        # Normal: its first hole, the same putt as the first launch's
putt 0.213
sleep 7
shot normal_hole
"$ADB" shell input keyevent KEYCODE_BACK; sleep 3   # Normal's card -> menu
at 0.50 0.63 6        # Hole in one: the same first hole, one putt
putt 0.213
sleep 7
shot ace_hole
"$ADB" shell input keyevent KEYCODE_BACK; sleep 2   # a hole made -> asks before the run is lost
shot leave_run
at 0.50 0.59 3        # Leave -> menu
at 0.50 0.685 3       # Local play: its card with the clock switch
shot local_play
"$ADB" shell input keyevent KEYCODE_BACK; sleep 2   # local play -> menu
at 0.50 0.74 3        # the day's table
shot table
"$ADB" shell input keyevent KEYCODE_BACK; sleep 2
"$ADB" shell settings put system user_rotation 1
sleep 4
shot menu_sideways
"$ADB" shell settings put system user_rotation 0
sleep 2
# A friend's challenge by link (its own id, so never the player's): brought back with it, the same
# link again, and started by it. Each opening shows the challenge's card once, straight in the game:
# with two components answering the link, Android would ask which one first.
link() {
  "$ADB" shell am start -W -a android.intent.action.VIEW -d "$CHALLENGE" "$PKG" >/dev/null
  sleep "$1"
  engine_game_on_top "link $2"
}
CHALLENGE="puttdash://g/PD1eABVIatHeJx9xNENQDAUQNHblgh2MIsVxAp8iVjBAGYxW6tf3iMR9e_m5Nq2gwLI-3mZRuvAYMyOaRjcuvFfxNf4imAJJ0cSvwuZUCaXIPpS5VacUj49UiIf"
link 4 warm
shot link_warm
"$ADB" shell input keyevent KEYCODE_BACK; sleep 3   # the challenge's card -> menu
link 4 again
shot link_again
"$ADB" shell am force-stop "$PKG"
link 10 cold
shot link_cold
# The launcher icon after a link: the same game comes back, never a second copy.
"$ADB" shell am start -W -n "$PKG/com.godot.game.GodotAppLauncher" >/dev/null
sleep 3
engine_game_on_top "launcher after a link"
shot launcher_after_link

engine_godot_errors
smoke_finish "$([ "$GODOT_ERRORS" = 0 ] && echo 1 || echo 0)" "Godot errors logged: $GODOT_ERRORS"
