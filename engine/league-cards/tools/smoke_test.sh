#!/usr/bin/env bash
# Exports the release APK (slim engine, arm64), installs it clean on the running emulator and plays
# through a tournament: the home, TORNEO, "¿Quién eres?" (Rubén), the bracket, the pack (keep the
# middle card and confirm), which leads straight to the quarter-final: three kicks (a shooter picked from
# the hand, a drag to the goal) and three saves (a tap on a side, which is what the rival waits for). Then two players: managers, packs, a shot behind the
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
source "$(dirname "$0")/../../../scripts/smoke_lib.sh"   # ROOT, ADB, shot, at, engine_smoke_start, smoke_finish
ENGINE_EXPORT_OPTS=--arm64
engine_smoke_start league-cards com.jorgelillo.leaguecards 10 "$@"
# Picks the card of the hand at x fraction $1 (one not used yet) and drags from the ball to the
# goal point ($2, $3).
kick() {
  at "$1" 0.92 1
  "$ADB" shell input swipe "$(px 0.5)" "$(py 0.66)" "$(px "$2")" "$(py "$3")" 400
  sleep 6
}
shot home
at 0.50 0.761 4       # TORNEO
shot who
at 0.30 0.350 4       # RubenTodoONada
shot bracket
at 0.50 0.425 5       # ABRIR EL SOBRE (Lloriquín's tip above may take one line or two)
shot pack
at 0.50 0.272 2       # the middle card
at 0.50 0.607 6       # ME QUEDO ESTA, and to the shootout
shot shootout
for corner in "0.50 0.78 0.47" "0.18 0.24 0.50" "0.82 0.70 0.55"; do
  kick $corner          # the player shoots
  at 0.12 0.50 8        # the rival shoots: dive left
done
shot after_three
# Two players on the same phone, from a fresh launch. The force-stop cuts the shootout short, so
# the home offers CONTINUAR TORNEO and shows the left-midway notice, which lifts the buttons:
# both pick a manager and a card, then one shot, the curtain and the dive.
"$ADB" shell am force-stop "$PKG"
"$ADB" shell am start -W -n "$PKG/com.godot.game.GodotAppLauncher" >/dev/null
sleep 9
shot duo_home
at 0.50 0.739 3       # 2 JUGADORES (measured on the home with the notice, 1080x2424)
at 0.30 0.233 3       # player 1: ManuPodcast
at 0.30 0.233 4       # player 2: the first left, LlorosFabio
at 0.50 0.272 2       # player 1 marks the middle card
at 0.50 0.607 4       # ME QUEDO ESTA
at 0.50 0.272 2       # player 2 marks the middle card
at 0.50 0.607 5       # ME QUEDO ESTA
shot duo
at 0.50 0.92 1
"$ADB" shell input swipe "$(px 0.5)" "$(py 0.66)" "$(px 0.78)" "$(py 0.47)" 400
sleep 2
shot duo_curtain
at 0.50 0.613 2       # SOY …: A PARAR
at 0.14 0.50 7        # dive left
shot duo_after_kick
alive="$("$ADB" shell pidof "$PKG" | tr -d '\r')"

engine_godot_errors
smoke_finish "$([ "$GODOT_ERRORS" = 0 ] && [ -n "$alive" ] && echo 1 || echo 0)" \
  "Godot errors logged: $GODOT_ERRORS · still running: $([ -n "$alive" ] && echo yes || echo NO)"
