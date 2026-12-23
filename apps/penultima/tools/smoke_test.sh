#!/usr/bin/env bash
# Installs the release APK on the running emulator and checks what the wrapper itself does: with no
# connection it says so and goes on by itself when it is back; then the page opens in the phone's
# browser, or, on an emulator with no browser (CI's image), the notice saying one is missing; and a
# table's link reaches the app. Run it before every Play upload (R8 only affects release builds).
#
# It opens no table: the link it sends names one that does not exist, which the page answers itself.
# The full screen (no address bar), the notifications and the App Links need the page's
# assetlinks.json to name this build's signature: OPERATIONS.md, "The page and the app name each other".
#
# Usage: apps/penultima/tools/smoke_test.sh
set -euo pipefail
source "$(dirname "$0")/../../../scripts/smoke_lib.sh"
PKG=com.jorgelillo.penultima
NO_TABLE="https://penultima.jorgelillo.workers.dev/m/SmokeTestNoSuchTable00"

airplane() { "$ADB" shell cmd connectivity airplane-mode "$1"; }
trap 'airplane disable' EXIT

# The step's verdict: the notice is up, or the page went to an app that opens web links. Sets WHERE.
# CI's image has one stand-in app as its home screen and as an answer to web links, so the home
# screen on top counts as the page handed over only when it is one of those apps.
HOME_APP="$("$ADB" shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -1 | cut -d/ -f1 | tr -d '\r')"
WEB_APPS="$("$ADB" shell cmd package query-activities --brief -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d https://example.com/ | tr -d '\r' | grep / | cut -d/ -f1 | tr -d ' ' | sort -u | tr '\n' ' ')"
where() {
  local top
  if on_screen notice_no_browser; then WHERE=notice; return; fi
  top="$("$ADB" shell dumpsys activity activities | grep -m1 -E "topResumedActivity=|mResumedActivity:" | sed -E 's/.* ([^ ]+)\/[^ ]+ .*/\1/' || true)"
  case "$top" in
    "$PKG"|"") WHERE="nowhere (on top: ${top:-nothing})"; return ;;
  esac
  case " $WEB_APPS " in
    *" $top "*) WHERE=browser; return ;;
  esac
  if [ "$top" = "$HOME_APP" ]; then WHERE="nowhere (on top: the home screen, $top)"; else WHERE=browser; fi
}

airplane enable; sleep 3
smoke_start penultima "$PKG" 3
offline_ok=1
wait_for notice_offline 20 || offline_ok=0
shot offline
airplane disable
# Back by itself, with nobody tapping: the notice goes once the network is up again.
gone=0
for _ in $(seq 1 60); do on_screen notice_offline || { gone=1; break; }; sleep 1; done
sleep 8
where; shot start
start="$WHERE"

"$ADB" shell am start -W -a android.intent.action.VIEW -c android.intent.category.BROWSABLE \
  -d "$NO_TABLE" -n "$PKG/.MainActivity" >/dev/null
sleep 8
where; shot table-link
link="$WHERE"

if [ "$link" = notice ]; then tap try_again 4; where; shot try-again; link="$WHERE"; fi

# From the icon once more, with the page still open: the process is checked alive below.
"$ADB" shell am start -W -n "$PKG/.MainActivity" >/dev/null
sleep 4

ok=1
[ "$offline_ok" = 1 ] && [ "$gone" = 1 ] || ok=0
case "$start" in notice|browser) ;; *) ok=0 ;; esac
case "$link" in notice|browser) ;; *) ok=0 ;; esac
smoke_finish "$ok" "offline notice: $offline_ok, gone when back online: $gone, from the icon: $start, from a table's link: $link (web links go to: ${WEB_APPS:-nobody}; home: $HOME_APP)"
