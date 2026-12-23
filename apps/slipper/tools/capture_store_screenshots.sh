#!/usr/bin/env bash
# Captures the raw Play Store screenshots (store/raw/<locale>/) of ¿Te pilla la chancla?: home (day
# and night), a run at two moments, the result, the run of the day. The debug build is launched with
# its demo extra: a fixed run played by the app's autopilot (domain Demo), standing still at fixed
# run times until a tap, so every capture is the same picture and never a stumble. Needs a running
# emulator; taps go by test tag. Then: .venv/bin/python apps/slipper/tools/generate_store_assets.py
#
# Usage: apps/slipper/tools/capture_store_screenshots.sh   (CAPTURE_DEVICE=tablet for the tablet ones)
#        --foldables: only the foldable set (store/raw-foldable/<locale>/), which a phone run takes too
set -euo pipefail
source "$(dirname "$0")/../../../scripts/capture_lib.sh"
export CAPTURE_START_ARGS="--ez demo true"

# shot_at_stop <locale> <name> <n>: waits for the demo to stand still at its n-th stop (each stop
# has its own tag, so a stale UI dump from the previous one can't match), then the screenshot.
shot_at_stop() {
  wait_for "demo_hold_$3" 60 || { echo "the demo never stopped for $2" >&2; exit 1; }
  shot "$1" "$2"
}

# A tap in the middle of the screen (phone or tablet): the demo goes on to its next stop.
go_on() {
  local size
  size="$("$ADB" shell wm size | tail -1 | sed 's/.*: //' | tr -d '\r')"
  "$ADB" shell input tap $(( ${size%x*} / 2 )) $(( ${size#*x} / 2 ))
  sleep 1
}

framed_set() {
  capture_open "$locale" 4
  tap sound 1 # silent emulator
  shot "$locale" 01-home
  look dark; shot "$locale" 01b-night; look light   # grandma's house with the lamps on
  tap play 1
  shot_at_stop "$locale" 02-run 1   # Demo.STOPS[0]
  go_on
  shot_at_stop "$locale" 03-run 2   # Demo.STOPS[1]
  go_on                             # the autopilot lets go at Demo.PILOT_UNTIL: she catches him
  wait_for final_score
  sleep 1
  shot "$locale" 04-result
  tap home 2
  tap daily 1
  shot_at_stop "$locale" 05-daily 1
  go_on
  wait_for demo_hold_2 60 && go_on
  wait_for final_score
}

# The run starts in its shape: one folded half-way would show the pause.
foldable_set() {
  fold foldable
  capture_open "$locale" 4
  tap sound 1
  tap play 1
  wait_for demo_hold_1 60
  save_folded "$locale" 02-run
  go_on
  wait_for demo_hold_2 60 && go_on
  wait_for final_score
  shot_folded foldable-cover "$locale" 04-result
  tap home 2
  shot_folded foldable-tall "$locale" 01-home
}

capture_start slipper com.jorgelillo.slipper
for locale in $CAPTURE_LOCALES; do
  [ -n "$ONLY_FOLDABLES" ] || framed_set
  [ "$CAPTURE_DEVICE" = tablet ] || foldable_set
done
