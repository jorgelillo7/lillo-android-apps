#!/usr/bin/env bash
# Exports the release APK (slim engine, arm64), installs it clean on the running emulator and plays
# through the real screens: menu, Recruit's level map, level 1 (paused on the way: it must stand
# still, and the back button carries on) to its result card, "Again", the level map again, then
# the menu turned sideways. Fails on a crash, the process gone, or any
# error Godot logs (a script error, a missing resource the export left out). Run it before every
# Play upload: the editor and the tests never run the exported build.
#
# Godot draws everything itself (no accessibility tree to tap by text) and its launcher passes no
# command-line options, so taps go by position, as fractions of the screen, on the upright
# 1080x2424 layout of the Pixel_9_API_37 AVD (scripts/emulator.sh). An arm64 emulator is needed.
#
# Usage: engine/summandos/tools/smoke_test.sh [--no-export]
set -euo pipefail
source "$(dirname "$0")/../../../scripts/smoke_lib.sh"   # ROOT, ADB, shot, at, engine_smoke_start, smoke_finish
engine_smoke_start summandos com.jorgelillo.summandos 8 "$@"
shot menu
at 0.50 0.49          # Recruit
shot levels
at 0.27 0.24 4        # level 1
shot run
# A drag steers to the right, through whichever gate of level 1's first row is on that side;
# the test does not need a win.
"$ADB" shell input swipe "$((width / 2))" "$((height * 3 / 4))" "$((width * 2 / 3))" "$((height * 3 / 4))" 400
sleep 3
at 0.09 0.08 5        # the pause button, top left; its card has settled by then
"$ADB" shell screencap -p /sdcard/paused-a.png; sleep 3; "$ADB" shell screencap -p /sdcard/paused-b.png
shot paused
still="$("$ADB" shell 'cmp -s /sdcard/paused-a.png /sdcard/paused-b.png && echo 1 || echo 0' | tr -d '\r')"
"$ADB" shell rm -f /sdcard/paused-a.png /sdcard/paused-b.png
"$ADB" shell input keyevent KEYCODE_BACK; sleep 1   # on the pause card, back carries on
sleep 45              # long enough for level 1 to end, won or lost
shot result
at 0.50 0.61 4        # Again on a lost card, Next level on a won one (the first button)
shot run_again
sleep 45
shot result_again
at 0.50 0.665 3       # the second button: Levels on a lost card, Again on a won one
"$ADB" shell input keyevent KEYCODE_BACK; sleep 2   # once, back to the menu (on the menu it leaves the game)
shot after_result
"$ADB" shell settings put system user_rotation 1
sleep 3
shot menu_sideways
"$ADB" shell settings put system user_rotation 0
sleep 2

engine_godot_errors
smoke_finish "$([ "$GODOT_ERRORS" = 0 ] && [ "$still" = 1 ] && echo 1 || echo 0)" \
  "Godot errors logged: $GODOT_ERRORS · paused run stood still: $([ "$still" = 1 ] && echo yes || echo NO)"
