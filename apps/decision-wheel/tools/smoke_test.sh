#!/usr/bin/env bash
# Installs the release APK on the running emulator and checks the core flow: open a wheel, spin,
# accept the result, history, create a wheel, change an option while the phone is turned. Run it before every Play upload (R8 only affects
# release builds). Taps go by test tag (testTagsAsResourceId).
#
# Usage: apps/decision-wheel/tools/smoke_test.sh
set -euo pipefail
source "$(dirname "$0")/../../../scripts/smoke_lib.sh"
smoke_start decision-wheel com.jorgelillo.decisionwheel

shot home
tap favorite_preset-dinner 2; shot favorite
tap wheel_preset-eat-out 5; shot wheel
tap spin 1; shot spinning
sleep 7; shot result
tap accept 3
tap history 3; shot history
back 2
tap back 3
tap new_wheel 3
tap name 1; "$ADB" shell input text "Smoke"
tap new_option 1
for option in One Two Three; do "$ADB" shell input text "$option"; "$ADB" shell input keyevent KEYCODE_ENTER; sleep 1; done
hide_keyboard
tap save 5; shot new-wheel
back 2
tap more 2; tap restore_presets 3; shot restored

# An option typed in three goes, the phone turned between them: the focus and the caret stay, and sideways
# the field is as tall as upright, so whole above the keyboard.
high() { local t b; read -r _ t _ b <<<"$(bounds option_text)"; echo "$((b - t))"; }
auto_rotate="$("$ADB" shell settings get system accelerometer_rotation | tr -d '\r')"
trap '"$ADB" shell settings put system user_rotation 0; "$ADB" shell settings put system accelerometer_rotation "$auto_rotate"' EXIT
turn upright
tap wheel_preset-eat-out 4
tap edit 3
before="$(text_of option_5)"
tap option_5 3
"$ADB" shell input text one; sleep 1
upright_height="$(high)"
turn sideways
"$ADB" shell input text two; sleep 1; shot option-sideways
sideways_height="$(high)"
turn upright
"$ADB" shell input text three; sleep 1; shot option-upright
typed="$(text_of option_text)"
option_ok=1
[ "$typed" = "${before}onetwothree" ] && [ "$sideways_height" -ge "$upright_height" ] || option_ok=0

smoke_finish "$option_ok" "option typed while turning: \"$typed\" (from \"$before\"), field $upright_height px high upright and $sideways_height sideways"
