#!/usr/bin/env bash
# Starts, stops and prepares the Android emulator for testing and store screenshots.
#
#   scripts/emulator.sh start [--headless] [avd]
#                                          boot (default AVD: Pixel_9_API_37) and wait until ready;
#                                          --headless: no window (smoke tests, screenshots still work)
#   scripts/emulator.sh stop               shut the emulator down
#   scripts/emulator.sh date MMDDhhmmYYYY  freeze the clock at a date (e.g. 121210002026 = 12 Dec 2026 10:00)
#   scripts/emulator.sh date auto          restore the automatic clock
#   scripts/emulator.sh demo on|off        clean status bar for screenshots (12:25, full battery and signal)
#
# The machine has little RAM: close Chrome before booting, and stop the emulator before long builds.
# The emulator draws with the Mac's GPU (-gpu host): software rendering kept the CPU busy and made
# System UI stop responding.
set -euo pipefail
source "$(dirname "$0")/env.sh"

# wait_boot <pid>: until the emulator is ready, or fails with the reason if its process ends first
# (no disk space left, a broken image), instead of waiting for a device that will never come.
wait_boot() {
  until [ "$("$ADB" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do
    if ! kill -0 "$1" 2>/dev/null; then
      echo "The emulator ended before it was ready (/tmp/emulator.log):" >&2
      grep -E 'FATAL|ERROR|Error' /tmp/emulator.log | tail -3 >&2 || tail -3 /tmp/emulator.log >&2
      return 1
    fi
    sleep 3
  done
}

demo() { "$ADB" shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }

case "${1:-}" in
  start)
    shift
    window=()
    if [ "${1:-}" = --headless ]; then window=(-no-window); shift; fi
    avd="${1:-Pixel_9_API_37}"
    nohup "$EMULATOR" -avd "$avd" -no-boot-anim -no-snapshot-save -gpu host ${window[@]+"${window[@]}"} >/tmp/emulator.log 2>&1 &
    wait_boot $!
    echo "Emulator ready ($avd)"
    ;;
  stop)
    "$ADB" emu kill >/dev/null 2>&1 || true
    ;;
  date)
    "$ADB" root >/dev/null; sleep 2; "$ADB" wait-for-device
    if [ "${2:-}" = auto ]; then
      "$ADB" shell settings put global auto_time 1
    else
      "$ADB" shell settings put global auto_time 0
      "$ADB" shell date "${2}.00" >/dev/null
    fi
    "$ADB" shell date
    ;;
  demo)
    if [ "${2:-on}" = on ]; then
      "$ADB" shell settings put global sysui_demo_allowed 1
      # The first demo session after a boot draws the Wi-Fi icon twice; a second one draws it once.
      for pass in 1 2; do
        demo enter
        demo clock -e hhmm 1225
        demo battery -e level 100 -e plugged false
        # Wi-Fi alone: with the mobile signal shown, API 37 draws a second Wi-Fi icon and "3G".
        demo network -e wifi show -e level 4 -e fully true -e mobile hide -e sims 0 -e nosim hide
        demo status -e vpn hide -e location hide -e alarm hide -e bluetooth hide -e mute hide -e volume hide
        demo notifications -e visible false
        if [ "$pass" = 1 ]; then demo exit; sleep 3; fi
      done
    else
      demo exit
    fi
    ;;
  *)
    sed -n '2,15p' "$0"; exit 1
    ;;
esac
