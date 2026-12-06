#!/usr/bin/env bash
# Exports the release APK (slim engine, arm64), installs it clean on the running emulator and plays
# through the real screens: the first launch's first hole (a putt up the lane that holes in one),
# its result card, the Meadow hole map, the menu, today's round (a putt on its first hole, so the
# share code and ghosts run on the phone's own engine), the day's table, the menu turned
# sideways, then a friend's challenge opened by link: warm, the same link again, and cold. Fails on a crash, the process gone, or any error Godot logs (a script error, a
# resource the export left out, the share code's self-check at start). Run it before every upload.
#
# Godot draws everything itself and its launcher passes no options, so taps go by position, as
# fractions of the upright 1080x2424 screen of the Pixel_9_API_37 AVD (scripts/emulator.sh).
#
# Usage: engine/minigolf/tools/smoke_test.sh [--no-export]
set -euo pipefail
source "$(dirname "$0")/../../../scripts/smoke_lib.sh"   # ROOT, ADB, shot, smoke_finish
PKG=com.jorgelillo.minigolf
OUT="$ROOT/build/smoke-test/minigolf"
APK="$ROOT/engine/minigolf/export/minigolf.apk"
mkdir -p "$OUT"

[ "${1:-}" = "--no-export" ] || "$ROOT/scripts/engine-export.sh" engine/minigolf >/dev/null
# Godot's export restarts adb, which leaves the emulator offline for a few seconds.
"$ADB" wait-for-device
until [ "$("$ADB" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do sleep 1; done
read -r width height < <("$ADB" shell wm size | sed -n 's/.*: \([0-9]*\)x\([0-9]*\)/\1 \2/p' | tail -1)
px() { awk "BEGIN{print int($1*$2)}"; }
# Taps a point given as fractions of the upright screen.
at() { "$ADB" shell input tap "$(px "$1" "$width")" "$(px "$2" "$height")"; sleep "${3:-3}"; }
# A pull back of `fraction` of the screen's width, straight down from the middle: a putt up the screen.
putt() {
  "$ADB" shell input swipe "$((width / 2))" "$(px 0.62 "$height")" "$((width / 2))" \
    "$(( $(px 0.62 "$height") + $(px "$1" "$width") ))" 700
}

"$ADB" uninstall "$PKG" >/dev/null 2>&1 || true
"$ADB" install -r "$APK" | tail -1
"$ADB" shell settings put system accelerometer_rotation 0
"$ADB" shell settings put system user_rotation 0
"$ADB" logcat -c
"$ADB" shell am start -W -n "$PKG/com.godot.game.GodotAppLauncher" >/dev/null
sleep 14              # the first launch is the first hole: its 3, 2, 1, go
shot first_hole
putt 0.213
sleep 7
shot holed
at 0.50 0.688 4       # the result card's fourth button: the hole map
shot map
"$ADB" shell input keyevent KEYCODE_BACK; sleep 2   # map -> courses
"$ADB" shell input keyevent KEYCODE_BACK; sleep 3   # courses -> menu
shot menu
at 0.50 0.455 3       # Today's round: its card with the holes and the twist
shot round_intro
at 0.50 0.625 14      # the card's Play (ui.gd keeps it at one height on every twist), then the countdown
putt 0.15
sleep 6
shot daily
"$ADB" shell input keyevent KEYCODE_BACK; sleep 3   # the round -> menu
at 0.50 0.715 3       # the day's table
shot table
"$ADB" shell input keyevent KEYCODE_BACK; sleep 2
"$ADB" shell settings put system user_rotation 1
sleep 4
shot menu_sideways
"$ADB" shell settings put system user_rotation 0
sleep 2
# A friend's challenge by link (its own id, so never the player's): brought back with it, the same
# link again, and started by it. Each opening shows the challenge's card once.
link() { "$ADB" shell am start -W -a android.intent.action.VIEW -d "$CHALLENGE" "$PKG" >/dev/null; sleep "$1"; }
CHALLENGE="puttdash://g/PD1eABVIatHeJx9xNENQDAUQNHblgh2MIsVxAp8iVjBAGYxW6tf3iMR9e_m5Nq2gwLI-3mZRuvAYMyOaRjcuvFfxNf4imAJJ0cSvwuZUCaXIPpS5VacUj49UiIf"
link 4
shot link_warm
"$ADB" shell input keyevent KEYCODE_BACK; sleep 3   # the challenge's card -> menu
link 4
shot link_again
"$ADB" shell am force-stop "$PKG"
link 10
shot link_cold

errors="$("$ADB" logcat -d | grep -cE "(E|W) godot +: (ERROR|SCRIPT ERROR|USER ERROR|USER SCRIPT ERROR)" || true)"
[ "$errors" = 0 ] || "$ADB" logcat -d | grep -E "(E|W) godot +: " | head -20
smoke_finish "$([ "$errors" = 0 ] && echo 1 || echo 0)" "Godot errors logged: $errors"
