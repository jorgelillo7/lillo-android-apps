#!/usr/bin/env bash
# Exports the release APK (slim engine, arm64), installs it clean on the running emulator and plays
# through the real screens: "¿Quién eres?" (Rubén), the home, a tournament's draw, the shop and two
# asaltos in the arena. Fails on a crash, the process gone, or any error Godot logs (a script error,
# a missing resource the export left out). Run it before every Play upload: the editor and the tests
# never run the exported build.
#
# Godot draws everything itself (no accessibility tree to tap by text), so taps go by position, as
# fractions of the screen, on the upright 1080x2424 layout of the Pixel_9_API_37 AVD
# (scripts/emulator.sh). An arm64 emulator is needed.
#
# Usage: engine/league-cards/tools/smoke_test.sh [--no-export]
set -euo pipefail
source "$(dirname "$0")/../../../scripts/smoke_lib.sh"   # ROOT, ADB, shot, smoke_finish
PKG=com.jorgelillo.leaguecards
OUT="$ROOT/build/smoke-test/league-cards"
APK="$ROOT/engine/league-cards/export/league-cards.apk"
mkdir -p "$OUT"

[ "${1:-}" = "--no-export" ] || "$ROOT/scripts/engine-export.sh" --arm64 engine/league-cards >/dev/null
# Godot's export restarts adb, which leaves the emulator offline for a few seconds.
"$ADB" wait-for-device
until [ "$("$ADB" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do sleep 1; done
read -r width height < <("$ADB" shell wm size | sed -n 's/.*: \([0-9]*\)x\([0-9]*\)/\1 \2/p' | tail -1)
# Taps a point given as fractions of the upright screen.
at() { "$ADB" shell input tap "$(awk "BEGIN{print int($1*$width)}")" "$(awk "BEGIN{print int($2*$height)}")"; sleep "${3:-3}"; }

"$ADB" uninstall "$PKG" >/dev/null 2>&1 || true
"$ADB" install -r "$APK" | tail -1
"$ADB" shell settings put system accelerometer_rotation 0
"$ADB" shell settings put system user_rotation 0
"$ADB" logcat -c
"$ADB" shell am start -W -n "$PKG/com.godot.game.GodotAppLauncher" >/dev/null
sleep 10
shot who
at 0.29 0.40 4        # rubenTodoONada
shot home
at 0.50 0.449 4       # TORNEO
shot draw
at 0.50 0.319 5       # AL MERCADO
shot shop
at 0.76 0.93 25       # ¡A LA ARENA!: the asalto plays, then the next shop opens
shot asalto_1
at 0.76 0.93 25       # the second asalto
shot asalto_2
alive="$("$ADB" shell pidof "$PKG" | tr -d '\r')"

errors="$("$ADB" logcat -d | grep -cE "(E|W) godot +: (ERROR|SCRIPT ERROR|USER ERROR|USER SCRIPT ERROR)" || true)"
[ "$errors" = 0 ] || "$ADB" logcat -d | grep -E "(E|W) godot +: " | head -20
smoke_finish "$([ "$errors" = 0 ] && [ -n "$alive" ] && echo 1 || echo 0)" \
  "Godot errors logged: $errors · still running: $([ -n "$alive" ] && echo yes || echo NO)"
