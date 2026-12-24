#!/usr/bin/env bash
# Captures the raw Play Store screenshots (store/raw/es-ES/): the page as the app shows it, at a
# table of five with a round called, ordered and paid. The page is in Spanish only, so there is one
# set, and generate_store_assets.py puts each listing's headlines over it.
# Needs a running emulator with Chrome; scripts/capture_lib.sh installs the app and does the rest.
# Then run: .venv/bin/python apps/penultima/tools/generate_store_assets.py
#
# Each run opens one table on the live page (it allows 30 new ones a day, for everybody), and
# clears Chrome's data on the emulator so that the start page lists that table alone: Chrome
# starts there as new afterwards, welcome screens included.
# Chrome shows the page full screen only to an app the page's assetlinks.json names; the debug
# build is not there, so the run tells the emulator's Chrome to skip that check, and undoes it.
# The phone is in its dark look: the page has one look, and on a wide screen Chrome draws the
# status bar in the phone's.
#
# Usage: apps/penultima/tools/capture_store_screenshots.sh
#        CAPTURE_DEVICE=tablet apps/penultima/tools/capture_store_screenshots.sh   the tablet set
#        --foldables: only the foldable set (store/raw-foldable/es-ES/), which a phone run takes too
set -euo pipefail
source "$(dirname "$0")/../../../scripts/capture_lib.sh"
PKG=com.jorgelillo.penultima
CHROME=com.android.chrome
FLAGS=/data/local/tmp/chrome-command-line
STATE="$(mktemp)"
locale=es-ES

# The page's own texts and labels, which have no test tags: is one on screen, and where.
node() {
  "$ADB" shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  "$ADB" shell cat /sdcard/ui.xml | grep -o -E "(text|content-desc)=\"$1[^\"]*\"[^>]*bounds=\"[^\"]*\"" | head -1
}
page_shows() {
  for _ in $(seq 1 "${2:-40}"); do [ -z "$(node "$1")" ] || return 0; sleep 1; done
  echo "the page never showed: $1" >&2
  return 1
}
# tap_start <start of a text or label>: for a label that ends in an amount.
tap_start() {
  local box
  read -r -a box <<<"$(node "$1" | sed -E 's/.*bounds="\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\]"/\1 \2 \3 \4/')"
  "$ADB" shell input tap $(((box[0] + box[2]) / 2)) $(((box[1] + box[3]) / 2))
  sleep 3
}

friends() { python3 "$(dirname "$0")/demo_table.py" --state "$STATE" "$1"; }

restore() {
  "$ADB" shell rm -f "$FLAGS"
  "$ADB" shell cmd locale set-app-locales "$CHROME" --locales ""
  "$ADB" shell am force-stop "$CHROME"
  rm -f "$STATE"
  capture_finish
}

capture_start penultima "$PKG"
trap restore EXIT
look dark
"$ADB" shell pm clear "$CHROME" >/dev/null
"$ADB" shell "echo 'chrome --disable-fre --disable-digital-asset-link-verification-for-url=\"https://penultima.jorgelillo.workers.dev\"' > $FLAGS"
# Chrome in the page's language: it does not offer to translate it.
"$ADB" shell cmd locale set-app-locales "$CHROME" --locales "$locale"

link="$(friends open)"
"$ADB" shell cmd locale set-app-locales "$PKG" --locales "$locale"
"$ADB" shell am start -W -a android.intent.action.VIEW -d "$link" -n "$PKG/.MainActivity" >/dev/null
page_shows "Tu nombre" 60
# Chrome's own line the first time an app shows a page with it ("Running in Chrome").
if [ -n "$(node "Entendido")" ]; then tap "Entendido" 2; fi
type_in "Tu nombre" "Ana"
"$ADB" shell input keyevent KEYCODE_ENTER
page_shows "¡Otra ronda!" 20; sleep 2
shot "$locale" 01-table
shot_folded foldable-cover "$locale" 01-table

friends call
# The page flashes when a round is called: wait for it to settle.
page_shows "Caña" 60; sleep 12
shot "$locale" 02-order
shot_folded foldable "$locale" 02-order
tap "Caña" 2
friends order
sleep 10
tap "Voy yo a la barra" 3
if [ -n "$(node "Me voy a la barra")" ]; then tap "Me voy a la barra" 3; fi
# A tap can be lost on a wide screen: the ticket has to be there before the shot.
page_shows "¿Quién paga?" 5 || tap "Voy yo a la barra" 3
page_shows "¿Quién paga?" 20
shot "$locale" 03-bar

friends pay
page_shows "Cuentas: debes" 60
tap_start "Cuentas"
tap "Ver el detalle" 2
shot "$locale" 04-bill
shot_folded foldable-wide "$locale" 04-bill

"$ADB" shell am start -W -n "$PKG/.MainActivity" >/dev/null
page_shows "Tus mesas" 30; sleep 2
shot "$locale" 05-tables
