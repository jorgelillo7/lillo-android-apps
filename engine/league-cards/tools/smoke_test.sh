#!/usr/bin/env bash
# Exports the release APK (slim engine, arm64), installs it clean on the running emulator and plays
# through a tournament: the home, TORNEO, "¿Quién eres?" (Rubén), the bracket, the pack (keep the
# middle card and confirm), then the quarter-final: three kicks (a shooter picked from the hand, a drag to the
# goal) and three saves (a tap on a side). Then two players: managers, packs, a shot behind the
# curtain and the dive. Fails on a crash, the process gone, or any error Godot logs
# (a script error, a missing resource the export left out). Run it before every Play upload: the
# editor and the tests never run the exported build.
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
px() { awk "BEGIN{print int($1*$width)}"; }
py() { awk "BEGIN{print int($1*$height)}"; }
# Taps a point given as fractions of the upright screen.
at() { "$ADB" shell input tap "$(px "$1")" "$(py "$2")"; sleep "${3:-3}"; }
# Picks the card of the hand at x fraction $1 (one not used yet) and drags from the ball to the
# goal point ($2, $3).
kick() {
  at "$1" 0.92 1
  "$ADB" shell input swipe "$(px 0.5)" "$(py 0.66)" "$(px "$2")" "$(py "$3")" 400
  sleep 6
}

"$ADB" uninstall "$PKG" >/dev/null 2>&1 || true
"$ADB" install -r "$APK" | tail -1
"$ADB" shell settings put system accelerometer_rotation 0
"$ADB" shell settings put system user_rotation 0
sleep 2
"$ADB" logcat -c
"$ADB" shell am start -W -n "$PKG/com.godot.game.GodotAppLauncher" >/dev/null
sleep 10
shot home
at 0.50 0.804 4       # TORNEO
shot who
at 0.30 0.350 4       # rubenTodoONada
shot bracket
at 0.50 0.606 5       # ABRIR EL SOBRE (Lloriquín's tip above may take one line or two)
shot pack
at 0.50 0.272 2       # the middle card
at 0.50 0.568 4       # ME QUEDO ESTA
shot bracket_after_pack
at 0.50 0.606 5       # ¡A LOS PENALTIS!
shot shootout
for corner in "0.50 0.78 0.47" "0.18 0.24 0.50" "0.82 0.70 0.55"; do
  kick $corner          # the player shoots
  at 0.12 0.50 8        # the rival shoots: dive left
done
shot after_three
# Two players on the same phone, from a fresh launch (the home now offers CONTINUAR TORNEO too):
# both pick a manager and a card, then one shot, the curtain and the dive.
"$ADB" shell am force-stop "$PKG"
"$ADB" shell am start -W -n "$PKG/com.godot.game.GodotAppLauncher" >/dev/null
sleep 9
shot duo_home
at 0.50 0.860 3       # 2 JUGADORES
at 0.30 0.233 3       # player 1: ManuPodcast
at 0.30 0.233 4       # player 2: the first left, LlorosFabio
at 0.50 0.272 2       # player 1 marks the middle card
at 0.50 0.568 4       # ME QUEDO ESTA
at 0.50 0.272 2       # player 2 marks the middle card
at 0.50 0.568 5       # ME QUEDO ESTA
shot duo
at 0.50 0.92 1
"$ADB" shell input swipe "$(px 0.5)" "$(py 0.66)" "$(px 0.78)" "$(py 0.47)" 400
sleep 2
shot duo_curtain
at 0.50 0.613 2       # SOY …: A PARAR
at 0.14 0.50 7        # dive left
shot duo_after_kick
alive="$("$ADB" shell pidof "$PKG" | tr -d '\r')"

errors="$("$ADB" logcat -d | grep -cE "(E|W) godot +: (ERROR|SCRIPT ERROR|USER ERROR|USER SCRIPT ERROR)" || true)"
[ "$errors" = 0 ] || "$ADB" logcat -d | grep -E "(E|W) godot +: " | head -20
smoke_finish "$([ "$errors" = 0 ] && [ -n "$alive" ] && echo 1 || echo 0)" \
  "Godot errors logged: $errors · still running: $([ -n "$alive" ] && echo yes || echo NO)"
