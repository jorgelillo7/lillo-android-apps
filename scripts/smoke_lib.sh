# Shared start and finish of every app's tools/smoke_test.sh. Source it, then:
#
#   smoke_start <app-folder> <package> [wait-seconds]   build + clean install of the RELEASE apk
#   ... tap / type_in / swipe_up / back / shot / $ADB, the app's own steps ...
#   smoke_finish [extra-check-ok] [extra-message]       crashes + process alive → PASSED/FAILED
#
# Release only: R8 only affects release builds. The app is uninstalled first (a debug build on the
# emulator has another signature) and runs in English, so the steps can tap English labels.
#
# An engine game (Godot draws everything, so taps go by position) starts and ends with:
#
#   engine_smoke_start <game> <package> <wait-seconds> "$@"   export (unless --no-export), clean
#                                         install, upright, launched; sets width and height
#   engine_launch <seconds>               starts the game again and waits for its first screen
#   px / py / at                          fractions of the upright screen, and a tap there
#   engine_godot_errors                   counts Godot's logged errors into GODOT_ERRORS, shows them
#   engine_game_on_top <step>             fails unless the game is on top, once (not Android's
#                                         "Open with" chooser in front of a link, not a second copy)

# shellcheck disable=SC2034  # OUT/PKG are used by the calling script
source "$(dirname "${BASH_SOURCE[0]}")/ui_lib.sh"   # ROOT, tap, type_in, hide_keyboard, swipe_up, back

shot() { "$ROOT/scripts/screenshot.sh" "$OUT/$1.png" >/dev/null; echo "screen: $1"; }

smoke_start() {
  local app="$1"
  PKG="$2"
  OUT="$ROOT/build/smoke-test/$app"
  (cd "$ROOT" && ./gradlew -q ":apps:$app:app:assembleRelease")
  "$ADB" uninstall "$PKG" >/dev/null 2>&1 || true
  "$ADB" install -r "$ROOT/apps/$app/app/build/outputs/apk/release/app-release.apk" | tail -1
  "$ADB" shell cmd locale set-app-locales "$PKG" --locales en-US
  "$ADB" logcat -c
  "$ADB" shell am start -W -n "$PKG/.MainActivity" >/dev/null
  sleep "${3:-4}"
}

smoke_finish() {
  local extra_ok="${1:-1}" extra_msg="${2:-}"
  local crashes pid
  crashes="$("$ADB" logcat -d -b crash | grep -c "Process: $PKG" || true)"   # this app's, not uiautomator's
  pid="$("$ADB" shell pidof "$PKG" || true)"
  "$ADB" shell cmd locale set-app-locales "$PKG" --locales ""
  [ -n "$extra_msg" ] && echo "$extra_msg"
  echo "crashes: $crashes"
  echo "screenshots: $OUT"
  if [ -n "$pid" ] && [ "$crashes" = 0 ] && [ "$extra_ok" = 1 ]; then
    echo "SMOKE TEST PASSED"
  else
    echo "SMOKE TEST FAILED"
    exit 1
  fi
}

# A fraction of the upright screen's width or height, in pixels.
px() { awk "BEGIN{print int($1*$width)}"; }
py() { awk "BEGIN{print int($1*$height)}"; }
# Taps a point given as fractions of the upright screen, then waits (3 s by default).
at() { "$ADB" shell input tap "$(px "$1")" "$(py "$2")"; sleep "${3:-3}"; }

# ENGINE_EXPORT_OPTS: extra options for scripts/engine-export.sh (league-cards: --arm64).
engine_smoke_start() {
  local game="$1" wait="$3"
  PKG="$2"
  OUT="$ROOT/build/smoke-test/$game"
  mkdir -p "$OUT"
  rm -f "$OUT"/*.png   # a screen this run does not reach must not show the last one's
  # shellcheck disable=SC2086  # options split on purpose
  [ "${4:-}" = "--no-export" ] || "$ROOT/scripts/engine-export.sh" ${ENGINE_EXPORT_OPTS:-} "engine/$game" >/dev/null
  # Godot's export restarts adb, which leaves the emulator offline for a few seconds.
  "$ADB" wait-for-device
  until [ "$("$ADB" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do sleep 1; done
  read -r width height < <("$ADB" shell wm size | sed -n 's/.*: \([0-9]*\)x\([0-9]*\)/\1 \2/p' | tail -1)
  "$ADB" uninstall "$PKG" >/dev/null 2>&1 || true
  "$ADB" install -r "$ROOT/engine/$game/export/$game.apk" | tail -1
  "$ADB" shell settings put system accelerometer_rotation 0
  "$ADB" shell settings put system user_rotation 0
  sleep 2
  "$ADB" logcat -c
  engine_launch "$wait"
}

# Starts the engine game $PKG from its icon and waits until it draws its own screen, then $1 seconds
# for that screen to settle. The first start after an install can take over half a minute on the
# emulator, and a tap on the boot logo still passes a test that only looks for errors.
engine_launch() {
  local tries=0
  "$ADB" shell am start -W -n "$PKG/com.godot.game.GodotAppLauncher" >/dev/null
  sleep 3   # the launcher is still on screen for a moment
  while engine_booting; do
    tries=$((tries + 1))
    if [ "$tries" -gt 60 ]; then
      echo "$PKG has not drawn its first screen after two minutes. If every engine game stays black, the"
      echo "emulator's graphics are stuck: scripts/emulator.sh stop, then start"
      echo "SMOKE TEST FAILED"
      exit 1
    fi
    sleep 2
  done
  sleep "$1"
}

# True while a point halfway down the left side is the boot logo's grey or black.
engine_booting() {
  local pixel
  pixel="$("$ADB" exec-out screencap | python3 -c '
import struct, sys
data = sys.stdin.buffer.read()
width, height = struct.unpack_from("<II", data)
print(data[16 + 4 * (height // 2 * width + width // 18):][:3].hex())')"
  [ "$pixel" = 242424 ] || [ "$pixel" = 000000 ]
}

engine_godot_errors() {
  GODOT_ERRORS="$("$ADB" logcat -d | grep -cE "(E|W) godot +: (ERROR|SCRIPT ERROR|USER ERROR|USER SCRIPT ERROR)" || true)"
  [ "$GODOT_ERRORS" = 0 ] || "$ADB" logcat -d | grep -E "(E|W) godot +: " | head -20
}

engine_game_on_top() {
  local activities top copies
  activities="$("$ADB" shell dumpsys activity activities)"
  top="$(grep -m1 -E "topResumedActivity=|mResumedActivity:" <<<"$activities" || true)"
  copies="$(grep -cE "Hist +#[0-9]+: ActivityRecord\{[^}]* $PKG/" <<<"$activities" || true)"
  if ! grep -q " $PKG/" <<<"$top" || [ "$copies" != 1 ]; then
    echo "$1: the game should be on top, once. On top: ${top:-nothing}; the game's activities: $copies"
    echo "SMOKE TEST FAILED"
    exit 1
  fi
}
