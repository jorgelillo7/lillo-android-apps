# Shared frame of every app's tools/capture_store_screenshots.sh: raw Play Store screenshots,
# upright, demo status bar (fixed clock, full battery). Source it, then:
#
#   capture_start <app-folder> <package>   (CAPTURE_DEVICE=tablet: as a 10" tablet) clean install of the debug build (a release build from a
#                                          smoke test has another signature), demo mode on; on exit,
#                                          even after a failed step: the
#                                          app's language back to the phone's, demo off, clock back
#                                          (CAPTURE_GRADLE_ARGS: extra arguments for that build)
#   capture_date MMDDhhmmYYYY              optional: a fixed date (scripts/emulator.sh date)
#   look dark|light                        the phone's look; captures start in the light one and
#                                          go back to it on exit
#   for locale in $CAPTURE_LOCALES; do     en-US es-ES, or LOCALES="es-ES" to redo one
#     capture_open "$locale" [wait] [keep] clean data (not with keep), the locale, launch (with
#                                          CAPTURE_START_ARGS, if set, as the launch's extras)
#     ... tap / type_in / swipe_up / back / shot "$locale" <name>, the app's own steps ...
#     shot_folded <shape> "$locale" <name>   the screen on show, in one of the shapes Play asks for on
#                                          foldables, into store/raw-foldable/<locale>/; then the phone
#                                          again. fold <shape> and unfold do it by hand, for a screen
#                                          that has to start in its shape
#   done
#
# Shapes, named as in scripts/engine-shot.sh: foldable (a square inner screen), foldable-wide (a 4:3
# inner screen, for apps), foldable-tall (the same upright, for games) and foldable-cover (the 10:16 outer
# screen). Play wants three: the square one, a 4:3 or 3:4 one and the outer one.
#
# The script's own --foldables argument takes only those (the same steps, but shot saves nothing); without it,
# a phone run takes both sets and a tablet run (CAPTURE_DEVICE=tablet) only its own.
#
# Then tools/generate_store_assets.py frames them into the listing graphics.

source "$(dirname "${BASH_SOURCE[0]}")/ui_lib.sh"   # ROOT, tap, type_in, hide_keyboard, swipe_up, back

CAPTURE_LOCALES="${LOCALES:-en-US es-ES}"

# CAPTURE_DEVICE=tablet: the emulator turned into a 10" landscape tablet (2560x1600, 320 dpi) for
# the listing's tablet screenshots, into store/raw-tablet/ (put back on exit).
CAPTURE_DEVICE="${CAPTURE_DEVICE:-phone}"

ONLY_FOLDABLES=
case " $* " in *" --foldables "*) ONLY_FOLDABLES=1 ;; esac
if [ -n "$ONLY_FOLDABLES" ] && [ "$CAPTURE_DEVICE" = tablet ]; then
  echo "--foldables is for the phone emulator: run it without CAPTURE_DEVICE=tablet" >&2
  exit 1
fi

# shot <locale> <name>: store/raw/<locale>/<name>.png
shot() {
  [ -z "$ONLY_FOLDABLES" ] || return 0
  "$ROOT/scripts/screenshot.sh" "$RAW/$1/$2.png" >/dev/null
  echo "shot $1/$2"
}

# fold <shape>: the emulator's screen takes that shape, and the app is laid out again as on a real fold.
fold() {
  local size density
  case "$1" in
    foldable)       size=2106x2106 density=390 ;;   # 864x864 dp
    foldable-wide)  size=2688x2016 density=440 ;;   # 977x733 dp
    foldable-tall)  size=2016x2688 density=440 ;;   # 733x977 dp
    foldable-cover) size=1260x2016 density=480 ;;   # 420x672 dp
    *) echo "unknown shape $1" >&2; return 1 ;;
  esac
  "$ADB" shell wm size "$size"
  "$ADB" shell wm density "$density"
  sleep 4
  clean_status_bar
}

unfold() {
  "$ADB" shell wm size reset
  "$ADB" shell wm density reset
  sleep 4
  clean_status_bar
}

# A change of screen size leaves the demo status bar with the Wi-Fi icon drawn three times.
clean_status_bar() { "$ROOT/scripts/emulator.sh" demo on; }

# save_folded <locale> <name>: the screen as it is, into store/raw-foldable/<locale>/<name>.png.
save_folded() {
  "$ROOT/scripts/screenshot.sh" "$ROOT/apps/$APP/store/raw-foldable/$1/$2.png" >/dev/null
  echo "shot $1/$2 (foldable)"
}

# shot_folded <shape> <locale> <name>
shot_folded() {
  [ "$CAPTURE_DEVICE" != tablet ] || return 0
  fold "$1"
  save_folded "$2" "$3"
  unfold
}

capture_start() {
  APP="$1"
  PKG="$2"
  RAW="$ROOT/apps/$APP/store/raw"
  if [ "$CAPTURE_DEVICE" = tablet ]; then
    RAW="$ROOT/apps/$APP/store/raw-tablet"
    "$ADB" shell wm size 2560x1600
    "$ADB" shell wm density 320
  fi
  "$ADB" uninstall "$PKG" >/dev/null 2>&1 || true
  # CAPTURE_GRADLE_ARGS: extra Gradle arguments for the build captured.
  # shellcheck disable=SC2086
  (cd "$ROOT" && ./gradlew -q ":apps:$APP:app:installDebug" ${CAPTURE_GRADLE_ARGS:-})
  trap capture_finish EXIT
  if [ "$CAPTURE_DEVICE" != tablet ]; then
    for locale in $CAPTURE_LOCALES; do rm -f "$ROOT/apps/$APP/store/raw-foldable/$locale"/*.png; done
  fi
  "$ROOT/scripts/emulator.sh" demo on
  look light
}

# look dark|light: the phone's dark theme off or on; the app follows it (activity recreated).
look() {
  if [ "$1" = dark ]; then "$ADB" shell cmd uimode night yes >/dev/null; else "$ADB" shell cmd uimode night no >/dev/null; fi
  sleep 3
}

capture_date() {
  "$ROOT/scripts/emulator.sh" date "$1"
  CAPTURE_DATE_SET=1
}

capture_open() {
  local locale="$1" wait="${2:-4}"
  [ "${3:-}" = keep ] || "$ADB" shell pm clear "$PKG" >/dev/null
  "$ADB" shell cmd locale set-app-locales "$PKG" --locales "$locale"
  "$ADB" shell am force-stop "$PKG"
  # CAPTURE_START_ARGS: extras for the launch (e.g. "--ez demo true" for an app's fixed demo runs).
  # shellcheck disable=SC2086
  "$ADB" shell am start -W -n "$PKG/.MainActivity" ${CAPTURE_START_ARGS:-} >/dev/null
  sleep "$wait"
}

capture_finish() {
  "$ADB" shell wm size reset
  "$ADB" shell wm density reset
  "$ADB" shell cmd locale set-app-locales "$PKG" --locales ""
  look light
  "$ROOT/scripts/emulator.sh" demo off
  if [ -n "${CAPTURE_DATE_SET:-}" ]; then "$ROOT/scripts/emulator.sh" date auto; fi
  echo "Raw screenshots in $RAW and store/raw-foldable. Check them before generating the store graphics; status bars at a glance: .venv/bin/python scripts/status_bar_sheet.py $APP"
}
