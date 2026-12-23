#!/usr/bin/env bash
# Captures the raw Play Store screenshots (store/raw/<locale>/) for every locale.
# Needs a running emulator; scripts/capture_lib.sh installs the app and does the rest. The curtain
# and the drawing are measured on their elements (bounds/in_box), so phones and tablets both work.
# The gallery follows the file names: 01-reveal (the impostor's card), 02-modes (night look),
# 03-vote, 04-result, 05-drawing, 06-podium (a three-round match the impostor wins by naming the
# word), 07-packs, 08-home. A locale's old raws are deleted first: generate_store_assets.py needs a
# headline for every file there.
# Then run: .venv/bin/python apps/whos-lying/tools/generate_store_assets.py
#
# Usage: apps/whos-lying/tools/capture_store_screenshots.sh   (LOCALES="es-ES" for one)
#        --foldables: only the foldable set (store/raw-foldable/<locale>/), which a phone run takes too
set -euo pipefail
source "$(dirname "$0")/../../../scripts/capture_lib.sh"

ui() { "$ADB" shell uiautomator dump /sdcard/ui.xml >/dev/null && "$ADB" shell cat /sdcard/ui.xml; }

# ASCII names only: `adb shell input text` can't type accents (macOS bash 3.2: no associative arrays).
names() {
  case "$1" in
    en-US) PLAYERS=(Alex Sam Jordan Maya Leo) ;;
    es-ES) PLAYERS=(Pablo Marta Dani Sara Hugo) ;;
  esac
}

# Holds the curtain up (the word only shows while the finger is down), runs "$@", then lets go.
peek() {
  local box x y
  box="$(bounds tap_to_reveal)"
  read -r x y <<<"$(in_box "$box" 500 850)"
  "$ADB" shell input motionevent DOWN "$x" "$y"
  for f in 750 650 550 450 350; do
    read -r x y <<<"$(in_box "$box" 500 "$f")"
    "$ADB" shell input motionevent MOVE "$x" "$y"
  done
  sleep 0.5
  "$@"
  "$ADB" shell input motionevent UP "$x" "$y"
  sleep 1
}

# Lifts the curtain as high as it goes (85% of its box), so the whole card shows, portrait included.
peek_full() {
  local box x y
  box="$(bounds tap_to_reveal)"
  read -r x y <<<"$(in_box "$box" 500 950)"
  "$ADB" shell input motionevent DOWN "$x" "$y"
  for f in 800 650 500 350 200 60; do
    read -r x y <<<"$(in_box "$box" 500 "$f")"
    "$ADB" shell input motionevent MOVE "$x" "$y"
  done
  sleep 1
  "$@"
  "$ADB" shell input motionevent UP "$x" "$y"
  sleep 1
}

# Empty when the player got no word (blind impostor, drawing mode).
secret_word() { ui | grep -o 'text="[^"]*" resource-id="secret_word"' | sed 's/text="\([^"]*\)".*/\1/' || true; }

# Every player looks at their card; WORDS[i] is what player i saw ("" if they got no word).
# With "shoot", the impostor's card (Original: no word, the masked portrait) is shot whole.
reveal_all() {
  local shoot="${1:-}"
  WORDS=()
  for i in "${!PLAYERS[@]}"; do
    sleep 1
    word=""
    capture() { word="$(secret_word)"; }
    peek capture
    if [ -z "$word" ] && [ -n "$shoot" ]; then
      peek_full shot "$locale" 01-reveal
      shoot=""
    fi
    WORDS+=("$word")
    tap hide 2
  done
}

# The civilians' word: the one more than one player saw.
civilian_word() {
  for w in "${WORDS[@]}"; do
    same=0
    for v in "${WORDS[@]}"; do [ "$v" = "$w" ] && same=$((same + 1)); done
    [ -n "$w" ] && [ "$same" -gt 1 ] && { echo "$w"; return; }
  done
}

# What `adb shell input text` can type: no accents (the guess ignores them anyway), %s for spaces.
typable() {
  python3 -c 'import sys, unicodedata; s = unicodedata.normalize("NFD", sys.argv[1]); print("".join(c for c in s if not unicodedata.combining(c)).replace(" ", "%s"))' "$1"
}

# Setup scrolls: bring <tag> into view (from the top), then tap it.
tap_in_setup() {
  swipe_down; swipe_down
  for _ in 1 2 3 4 5; do on_screen "$1" && break; swipe_up 0.7 0.4; done
  tap "$1" "${2:-1}"
}

# Debate, then vote the impostor out; leaves the exposing countdown running.
vote_impostor() {
  local after="${1:-}"
  sleep 6
  tap go_vote 2
  tap "vote_$(impostor)" 1
  [ -z "$after" ] || "$after"
  tap confirm_vote 1
  sleep 3.5
}
shot_vote() {
  shot "$locale" 03-vote
  shot_folded foldable-cover "$locale" 03-vote
}

# The player whose word differs from everyone else's (classic mode, one impostor).
impostor() {
  for i in "${!WORDS[@]}"; do
    same=0
    for w in "${WORDS[@]}"; do [ "$w" = "${WORDS[$i]}" ] && same=$((same + 1)); done
    [ "$same" = 1 ] && { echo "${PLAYERS[$i]}"; return; }
  done
  echo "${PLAYERS[0]}"
}

# A little house with a sun, drawn on the shared canvas (thousandths of the canvas).
stroke() {
  local x1 y1 x2 y2
  read -r x1 y1 <<<"$(in_box "$CANVAS" "$1" "$2")"
  read -r x2 y2 <<<"$(in_box "$CANVAS" "$3" "$4")"
  "$ADB" shell input swipe "$x1" "$y1" "$x2" "$y2" "$5"
}
draw_house() {
  CANVAS="$(bounds canvas)"
  stroke 285 705 285 457 300     # walls
  stroke 285 457 716 457 300
  stroke 716 457 716 705 300
  stroke 285 705 716 705 300
  tap ink_6 1
  stroke 254 465 501 284 300     # roof
  stroke 501 284 747 465 300
  tap ink_4 1
  stroke 459 705 459 581 200     # door
  stroke 459 581 542 581 200
  stroke 542 581 542 705 200
  tap ink_1 1
  for d in "-72 0" "72 0" "0 -58" "0 58" "-51 -41" "51 41" "-51 41" "51 -41"; do   # sun
    set -- $d
    stroke 254 333 $((254 + $1)) $((333 + $2)) 150
  done
}

capture_start whos-lying com.jorgelillo.whoslying
# Out of every season: the listing stays up all year, so no Christmas note or tile in it.
capture_date 061512002026
for locale in $CAPTURE_LOCALES; do
  names "$locale"
  [ -n "$ONLY_FOLDABLES" ] || rm -f "$RAW/$locale"/*.png
  capture_open "$locale" 4
  tap welcome_ok 2   # first-launch welcome note
  shot "$locale" 08-home   # no group yet: Play and the sample round

  tap play 2
  for name in "${PLAYERS[@]}"; do
    tap player_name 1; "$ADB" shell input text "$name"; "$ADB" shell input keyevent KEYCODE_ENTER; sleep 1
  done
  hide_keyboard
  tap continue 2      # 5 players: 5 min of discussion

  # The three modes on one sheet, in the night look (the menus' other look, once in the gallery).
  look dark
  tap modes_info 2
  shot "$locale" 02-modes
  back
  look light

  tap_in_setup rounds_row 2
  tap rounds_option_3 2   # the shortest match: three games up to the podium
  tap_in_setup choose_packs 2
  shot "$locale" 07-packs
  # The games on the listing play everyday packs only: no brand or real person may show up as the word.
  tap clear_packs 1
  for pack in food places animals home jobs sports; do tap "pack_$pack" 1; done
  tap packs_done 2

  # Game 1, Original: the impostor's card, the vote, the result. Back from a result is setup.
  tap_in_setup start 3
  reveal_all shoot
  vote_impostor shot_vote
  shot "$locale" 04-result
  back

  # Game 2, drawing mode.
  tap_in_setup drawing 1
  tap_in_setup start 3
  reveal_all
  sleep 6
  draw_house
  sleep 1
  shot "$locale" 05-drawing
  shot_folded foldable "$locale" 05-drawing
  tap go_vote 2
  tap "vote_$(impostor)" 1
  tap confirm_vote 1
  sleep 3.5
  back

  # Game 3: drawing off, the impostor's last guess on; voted out, they name the word and win the
  # match alone (15 points against 10 at most), so the podium has one winner.
  tap_in_setup drawing 1
  tap_in_setup last_guess 1
  tap_in_setup start 3
  reveal_all
  vote_impostor
  type_in guess_text "$(typable "$(civilian_word)")" hide
  tap guess 3
  tap see_winner 3
  sleep 2
  shot "$locale" 06-podium
  shot_folded foldable-tall "$locale" 06-podium
done
