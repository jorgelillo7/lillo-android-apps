#!/usr/bin/env bash
# Captures the raw Play Store screenshots (store/raw/<locale>/) for every locale, from the real
# feed: a match tomorrow (also in the dark look, and on the day itself), a quiet day, a match with
# its day not fixed yet, and a final (a concert when none is announced). capture_days.py picks those
# days from the published feed. The app downloads the events once at the real date; then the
# emulator's clock is moved to each day (moving it first would break HTTPS with a far-off date).
# Needs a running emulator with internet; taps go by test tag. Then run:
#   .venv/bin/python apps/stadium-events/tools/generate_store_assets.py
#
# Usage: apps/stadium-events/tools/capture_store_screenshots.sh   (CAPTURE_DEVICE=tablet for tablets)
#        --foldables: only the foldable set (store/raw-foldable/<locale>/), which a phone run takes too
set -euo pipefail
source "$(dirname "$0")/../../../scripts/capture_lib.sh"

restart() {
  "$ADB" shell am force-stop "$PKG"
  "$ADB" shell am start -W -n "$PKG/.MainActivity" >/dev/null
  sleep "${1:-4}"
}

# shot_on <MMDDhhmmYYYY> <locale> <name>: the screen as it looks on that day.
shot_on() {
  capture_date "$1" >/dev/null
  restart 4
  shot "$2" "$3"
}

# Before anything touches the emulator: a feed without one of these days stops the capture here.
days="$(python3 "$(dirname "$0")/capture_days.py")"
read -r BUSY TODAY CALM MAYBE FINAL <<<"$days"
echo "clock settings: busy $BUSY, today $TODAY, calm $CALM, maybe $MAYBE, final $FINAL"

capture_start stadium-events com.jorgelillo.stadiumevents
first=1
for locale in $CAPTURE_LOCALES; do
  if [ "$first" = 1 ]; then
    # Clean install at the real date: grant notifications (no system dialog over the screen) and
    # let it download the feed.
    capture_open "$locale" 2
    "$ADB" shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS
    restart 2
    wait_for answer 120    # the first download on a fresh install can take a while
    first=0
  else
    capture_open "$locale" 4 keep    # same downloaded events, another language
  fi
  shot_on "$BUSY" "$locale" 01-busy      # tomorrow: a match, with its time
  shot_folded foldable "$locale" 01-busy
  look dark; shot "$locale" 01b-night; look light   # the same answer in the dark look
  shot_on "$TODAY" "$locale" 01c-today   # the match day: today first, then tomorrow
  shot_on "$CALM" "$locale" 02-calm      # tomorrow: nothing at the stadium
  shot_folded foldable-cover "$locale" 02-calm
  shot_on "$MAYBE" "$locale" 03-maybe    # tomorrow or another day, not fixed yet
  shot_on "$FINAL" "$locale" 04-final    # tomorrow: a final or a concert
  shot_folded foldable-wide "$locale" 04-final
done
