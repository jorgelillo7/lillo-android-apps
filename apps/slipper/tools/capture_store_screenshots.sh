#!/usr/bin/env bash
# Captures the raw Play Store screenshots (store/raw/<locale>/) of ¿Te pilla la chancla?: home (day
# and night), a run at two moments, the result, the run of the day. The debug build is launched with
# its demo extra: a fixed run played by the app's autopilot (domain Demo), standing still at fixed
# run times until a tap, so every capture is the same picture and never a stumble. Needs a running
# emulator; taps go by test tag. Then: .venv/bin/python apps/slipper/tools/generate_store_assets.py
#
# Usage: apps/slipper/tools/capture_store_screenshots.sh   (CAPTURE_DEVICE=tablet for the tablet ones)
set -euo pipefail
source "$(dirname "$0")/../../../scripts/capture_lib.sh"
export CAPTURE_START_ARGS="--ez demo true"

# Waits for the demo to stand still at its next stop, then takes the screenshot.
shot_at_stop() {
  wait_for demo_hold 60 || { echo "the demo never stopped for $2" >&2; exit 1; }
  shot "$1" "$2"
}

capture_start slipper com.jorgelillo.slipper
for locale in $CAPTURE_LOCALES; do
  capture_open "$locale" 4
  tap sound 1 # silent emulator
  shot "$locale" 01-home
  look dark; shot "$locale" 01b-night; look light   # grandma's house with the lamps on
  tap play 1
  shot_at_stop "$locale" 02-run   # Demo.STOPS[0]
  tap game 1
  shot_at_stop "$locale" 03-run   # Demo.STOPS[1]
  tap game 1                      # the autopilot lets go at Demo.PILOT_UNTIL: she catches him
  wait_for final_score
  sleep 1
  shot "$locale" 04-result
  tap home 2
  tap daily 1
  shot_at_stop "$locale" 05-daily
  tap game 1
  wait_for demo_hold 60 && tap game 1
  wait_for final_score
done
