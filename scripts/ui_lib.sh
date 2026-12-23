# Shell side of scripts/ui_lib.py, shared by every app's smoke test (smoke_lib.sh) and store
# screenshot capture (capture_lib.sh). Source it; taps go by text or test tag, never coordinates.
#
#   tap <text|tag> [wait]          type_in <tag> <text> [hide]   (%s for spaces in the text)
#   hide_keyboard                  swipe_up [start end] / swipe_down [start end]  (fractions of the height)
#   back [wait]                    turn sideways|upright    text_of <tag>   (what that element reads)
#   on_screen <tag>                true if an element with that test tag is on screen now
#   wait_for <tag> [seconds]       waits for it (default 90 s, once a second); false if it never comes
#   bounds <tag>                   its "left top right bottom" in screen pixels (empty if not there)
#   in_box "<bounds>" <x‰> <y‰>    a point inside those bounds, in thousandths: "x y" pixels. Gestures
#                                  measured on the element, not the screen, work on phones and tablets
#   swipe_in <tag> <from‰> <to‰>   drags vertically inside that element (thousandths of its height):
#                                  scrolls one pane of a two-pane screen

# shellcheck disable=SC2034  # ROOT is used by the scripts that source this one
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/scripts/env.sh"

tap() { "$ROOT/scripts/tap-text.sh" "$@"; }
hide_keyboard() { python3 "$ROOT/scripts/ui_lib.py" hide-keyboard; }
type_in() {
  tap "$1" 1
  "$ADB" shell input text "$2"
  if [ "${3:-}" = hide ]; then hide_keyboard; fi
}
swipe_up() { python3 "$ROOT/scripts/ui_lib.py" swipe-up "${1:-0.75}" "${2:-0.25}"; sleep 1; }
swipe_down() { swipe_up "${1:-0.25}" "${2:-0.75}"; }
turn() { python3 "$ROOT/scripts/ui_lib.py" turn "$1"; sleep 3; }
text_of() { python3 "$ROOT/scripts/ui_lib.py" text "$1"; }
back() { "$ADB" shell input keyevent KEYCODE_BACK; sleep "${1:-2}"; }
on_screen() {
  "$ADB" shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  [[ "$("$ADB" shell cat /sdcard/ui.xml)" == *"resource-id=\"$1\""* ]]
}
# One UI dump for several checks: read_screen once, then `shown <id>` as often as needed (each
# dump takes one to two seconds on a CI emulator, so a loop should not dump per check).
read_screen() {
  "$ADB" shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  SCREEN="$("$ADB" shell cat /sdcard/ui.xml)"
}
shown() { [[ "${SCREEN:-}" == *"resource-id=\"$1\""* ]]; }
wait_for() {
  local _
  for _ in $(seq 1 "${2:-90}"); do on_screen "$1" && return 0; sleep 1; done
  return 1
}
bounds() {
  "$ADB" shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  "$ADB" shell cat /sdcard/ui.xml | grep -o "resource-id=\"$1\"[^>]*bounds=\"[^\"]*\"" | head -1 |
    sed -E 's/.*bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]".*/\1 \2 \3 \4/'
}
swipe_in() {
  local box from to
  box=$(bounds "$1")
  read -r -a from <<<"$(in_box "$box" 500 "$2")"
  read -r -a to <<<"$(in_box "$box" 500 "$3")"
  "$ADB" shell input swipe "${from[0]}" "${from[1]}" "${to[0]}" "${to[1]}" 400; sleep 1
}
in_box() {
  local l t r b
  read -r l t r b <<<"$1"
  echo "$((l + (r - l) * $2 / 1000)) $((t + (b - t) * $3 / 1000))"
}
