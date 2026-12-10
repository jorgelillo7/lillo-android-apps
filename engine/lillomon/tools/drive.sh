#!/bin/bash
# Plays the game on the emulator from the terminal: drive.sh <action>...
#   up|down|left|right  one step on the touch pad      a  the A button      back  the back key
#   key NAME            a key as a controller sends it: DPAD_UP, DPAD_DOWN, DPAD_LEFT, DPAD_RIGHT, ENTER, ESCAPE
#   tap X Y             a tap (1080x2424)      wait N  seconds      shot FILE  a screenshot
# The emulator passes keyboard keys to Godot, not gamepad buttons: a real controller is tested on a device.
set -euo pipefail
source "$(dirname "$0")/../../../scripts/env.sh" >/dev/null 2>&1
while [ $# -gt 0 ]; do
  case $1 in
    up) "$ADB" shell input swipe 190 2104 190 2104 120 ;;
    down) "$ADB" shell input swipe 190 2290 190 2290 120 ;;
    left) "$ADB" shell input swipe 100 2196 100 2196 120 ;;
    right) "$ADB" shell input swipe 280 2196 280 2196 120 ;;
    a) "$ADB" shell input tap 925 2201 ;;
    back) "$ADB" shell input keyevent KEYCODE_BACK ;;
    key) "$ADB" shell input keyevent "$2"; shift ;;
    tap) "$ADB" shell input tap "$2" "$3"; shift 2 ;;
    wait) sleep "$2"; shift ;;
    shot) "$ADB" exec-out screencap -p > "$2"; shift ;;
    *) echo "unknown action: $1" >&2; exit 2 ;;
  esac
  sleep 0.9
  shift
done
